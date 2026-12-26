#!/usr/bin/env python3
# machinerie/quadlet.py — traduit le docker-compose.yml d'ArrMada en unités Quadlet (Podman ≥ 4.4) : un fichier
# .container par appli, un .network pour le réseau, une cible arrmada-stack.target qui les regroupe. systemd démarre,
# surveille et relance alors chaque appli lui-même : plus de podman-compose entre les deux.
#
#   quadlet.py COMPOSE ENV DOSSIER [--reprise] [--sain]   (--sain : Podman ≥ 5, le VPN n'est prêt qu'une fois sain)
#   quadlet.py COMPOSE ENV DOSSIER [--reprise]   écrit les unités dans DOSSIER (que lui seul gère) et affiche celles
#                                                 retirées (une par ligne) ; --reprise : chaque appli démarre après
#                                                 arrmada-reprise.service (versions d'avant remises après une coupure) ;
#   quadlet.py --images COMPOSE ENV               les images à télécharger, une par ligne ;
#   quadlet.py --empreintes DOSSIER [SURVEILLÉ…]  une empreinte par appli (unité + fichiers surveillés montés) et
#                                                 l'appli dont elle emprunte le réseau : relancer seulement ce qui change ;
#   quadlet.py --verifier COMPOSE ENV             compare son interpolation à celle de podman-compose.
#
# Le compose reste la source : les options du script (version légère, sans téléchargements…) le retouchent
# avant, et rien d'autre ne change. Une clé que ce traducteur ne connaît pas l'arrête net (code 3) : le script
# garde alors podman-compose, plutôt que de lancer une appli à moitié configurée.
import json, os, re, sys

import yaml

CIBLE = "arrmada-stack.target"
RESEAU_NOM = "containers_media_net"   # le nom que podman-compose lui donnait : rien à recréer à la bascule


class Inconnu(Exception):
    pass


def lire_env(chemin):
    """Comme python-dotenv (qu'utilise podman-compose) pour ce que le script écrit : CLE=valeur, guillemets ôtés."""
    env = {}
    for ligne in open(chemin, encoding="utf-8"):
        ligne = ligne.rstrip("\n")
        if not ligne.strip() or ligne.lstrip().startswith("#") or "=" not in ligne:
            continue
        cle, val = ligne.split("=", 1)
        cle = cle.strip().removeprefix("export ").strip()
        if len(val) >= 2 and val[0] == val[-1] and val[0] in "\"'":
            val = val[1:-1]
            if ligne.split("=", 1)[1][0] == '"':
                val = val.replace('\\"', '"').replace("\\\\", "\\")
        env[cle] = val
    return env


VAR = re.compile(r"\$\$|\$\{([A-Za-z_][A-Za-z0-9_]*)(?:(:?[-?])((?:[^{}]|\{[^{}]*\})*))?\}|\$([A-Za-z_][A-Za-z0-9_]*)")


def interpoler(v, env):
    if isinstance(v, str):
        def rempl(m):
            if m.group(0) == "$$":
                return "$"
            nom = m.group(1) or m.group(4)
            op, defaut = m.group(2), m.group(3)
            val = env.get(nom)
            if op in (":-", ":?") and not val or op in ("-", "?") and val is None:
                if op.endswith("?"):
                    raise Inconnu(f"variable {nom} obligatoire et vide")
                return interpoler(defaut or "", env)
            return val or ""
        return VAR.sub(rempl, v)
    if isinstance(v, list):
        return [interpoler(x, env) for x in v]
    if isinstance(v, dict):
        return {k: interpoler(x, env) for k, x in v.items()}
    return v


def mot(s):
    """Un argument pour les clés que Quadlet découpe en mots (Exec, Environment, Label, PodmanArgs…)."""
    s = str(s).replace("\\", "\\\\").replace('"', '\\"').replace("%", "%%").replace("$", "$$").replace("\n", "\\n")
    return f'"{s}"'


def brut(s):
    """Une valeur prise telle quelle (Volume, PublishPort…) : seuls % (spécificateurs systemd) et $ sont à doubler."""
    s = str(s)
    if "\n" in s:
        raise Inconnu("valeur sur plusieurs lignes")
    return s.replace("%", "%%").replace("$", "$$")


def duree(v):
    m = re.fullmatch(r"(?:(\d+)m)?(?:(\d+)s)?", str(v).strip())
    if not m or not any(m.groups()):
        raise Inconnu(f"durée {v!r}")
    return int(m.group(1) or 0) * 60 + int(m.group(2) or 0)


def unite(nom, s, racine, reseaux, reprise, passagers=(), journaux=None, sain=False):
    c, u, svc = [], [f"PartOf={CIBLE}"], []
    s = dict(s)
    c.append(f"Image={brut(s.pop('image'))}")
    cnom = s.pop("container_name", nom)
    c.append(f"ContainerName={brut(cnom)}")
    pol = s.pop("restart", "no")
    svc.append("Restart=" + {"no": "no", "on-failure": "on-failure", "always": "always", "unless-stopped": "always"}[pol])
    env = s.pop("environment", None) or {}
    if isinstance(env, list):
        env = dict(x.split("=", 1) if "=" in x else (x, os.environ.get(x, "")) for x in env)
    for k, v in env.items():
        c.append(f"Environment={mot(f'{k}={'' if v is None else v}')}")
    for v in s.pop("volumes", None) or []:
        if not isinstance(v, str):
            raise Inconnu(f"{nom} : volume au format long")
        src = v.split(":", 1)[0]
        if src.startswith("."):
            v = os.path.normpath(os.path.join(racine, src)) + v[len(src):]
            # podman-compose crée le dossier d'un volume ./xxx absent ; podman (Quadlet) refuse de démarrer (« statfs :
            # no such file »). Même comportement : créé au démarrage s'il manque (jamais pour un fichier déjà là).
            if not os.path.isfile(v.split(":", 1)[0]):
                svc.append(f"ExecStartPre=-/usr/bin/mkdir -p {brut(v.split(':', 1)[0])}")
        elif not src.startswith("/"):
            raise Inconnu(f"{nom} : volume nommé {src}")
        c.append(f"Volume={brut(v)}")
    for p in s.pop("ports", None) or []:
        c.append(f"PublishPort={brut(p)}")
    nets = s.pop("networks", None)
    mode = s.pop("network_mode", None)
    if mode:
        m = re.fullmatch(r"(?:container|service):([a-z0-9_.-]+)", mode)
        if not m:
            raise Inconnu(f"{nom} : network_mode {mode}")
        c.append(f"Network={m.group(1)}.container")
    else:
        if not nets:   # compose lui créerait un réseau à part ; le réseau par défaut de Podman ne serait pas le même
            raise Inconnu(f"{nom} : ni réseau ni network_mode")
        for n in (nets if isinstance(nets, list) else list(nets or {})):
            if n not in reseaux:
                raise Inconnu(f"{nom} : réseau {n} non déclaré")
            c.append(f"Network={n}.network")
            if nom != cnom:
                c.append(f"NetworkAlias={nom}")
    for k, v in (s.pop("labels", None) or {}).items():
        c.append(f"Label={mot(f'{k}={v}')}")
    dep = s.pop("depends_on", None) or []
    for d in (dep if isinstance(dep, list) else list(dep)):   # comme compose : l'ordre de démarrage, pas plus
        u += [f"Wants={d}.service", f"After={d}.service"]
    hc = s.pop("healthcheck", None)
    sante = bool(hc) and not (hc.get("disable") or hc.get("test") in ("NONE", ["NONE"]))
    if hc:
        hc = dict(hc)
        t = hc.pop("test")
        if hc.pop("disable", False) or t in ("NONE", ["NONE"]):
            c.append("HealthCmd=none")
        else:
            if isinstance(t, list) and t[0] == "CMD-SHELL":
                t = " ".join(t[1:])
            elif isinstance(t, list) and t[0] == "CMD":
                t = json.dumps(t[1:])
            c.append(f"HealthCmd={brut(t)}")
        for k, q in (("interval", "HealthInterval"), ("timeout", "HealthTimeout"), ("start_period", "HealthStartPeriod")):
            if k in hc:
                c.append(f"{q}={brut(hc.pop(k))}")
        if "retries" in hc:
            c.append(f"HealthRetries={int(hc.pop('retries'))}")
        if hc:
            raise Inconnu(f"{nom} : healthcheck {list(hc)}")
    args = []
    if "command" in s:
        cmd = s.pop("command")
        if isinstance(cmd, str):
            import shlex
            cmd = shlex.split(cmd)
        c.append("Exec=" + " ".join(mot(x) for x in cmd))
    if "entrypoint" in s:
        e = s.pop("entrypoint")
        args.append("--entrypoint=" + (json.dumps(e) if isinstance(e, list) else e))
    if "mem_limit" in s:
        args.append(f"--memory={s.pop('mem_limit')}")
    if "cpus" in s:
        args.append(f"--cpus={s.pop('cpus')}")   # Whisper : plafond de cœurs (sans lui, l'appli refusait Quadlet)
    if "cpu_shares" in s:
        args.append(f"--cpu-shares={int(s.pop('cpu_shares'))}")
    if "user" in s:
        args.append(f"--user={s.pop('user')}")
    if s.pop("read_only", False):
        c.append("ReadOnly=true")
    for t in s.pop("tmpfs", None) or []:
        c.append(f"Tmpfs={brut(t)}")
    for d in s.pop("devices", None) or []:
        c.append(f"AddDevice={brut(d)}")
    for g in s.pop("group_add", None) or []:
        c.append(f"GroupAdd={brut(g)}")
    for k in s.pop("cap_add", None) or []:
        c.append(f"AddCapability={k}")
    for k in s.pop("cap_drop", None) or []:
        c.append(f"DropCapability={k}")
    for o in s.pop("security_opt", None) or []:
        if o in ("no-new-privileges", "no-new-privileges:true"):
            c.append("NoNewPrivileges=true")
        else:
            args.append(f"--security-opt={o}")
    if "stop_signal" in s:
        args.append(f"--stop-signal={s.pop('stop_signal')}")   # pas la clé StopSignal= : inconnue de Podman 4 (Ubuntu 24.04)
    if "stop_grace_period" in s:
        args.append(f"--stop-timeout={duree(s.pop('stop_grace_period'))}")   # idem StopTimeout=, inconnue de Podman 4
    if "hostname" in s:
        c.append(f"HostName={brut(s.pop('hostname'))}")
    if s.pop("init", False):
        c.append("RunInit=true")
    if s:
        raise Inconnu(f"{nom} : clé(s) {', '.join(sorted(s))}")
    if journaux:
        args.append("--rm=false")   # voir ExecStopPost plus bas
    if args:
        c.append("PodmanArgs=" + " ".join(mot(a) for a in args))
    if reprise:
        u.append("After=arrmada-reprise.service")
    svc.append("SuccessExitStatus=143")   # arrêtée par SIGTERM : un arrêt normal, pas un échec
    if journaux:
        # Quadlet supprime le conteneur à chaque arrêt, et son journal avec : ses dernières lignes sont gardées avant
        # (le conteneur n'est plus supprimé dès sa sortie, seulement par Quadlet juste après), plantage compris.
        svc.append(f'ExecStopPost=-/bin/sh -c "cd {journaux} && {{ [ ! -f {cnom}.log ] || mv -f {cnom}.log {cnom}.precedent.log; '
                   f'/usr/bin/podman logs --tail 300 {cnom} > {cnom}.log 2>&1; }}"')
    if passagers:
        # Ses passagers vivent dans son réseau (le VPN pour qBittorrent…) : tant qu'ils tournent, Podman refuse de
        # recréer son conteneur, et un réseau neuf les laisserait sur l'ancien. S'il tombe, arrmada-relance@ attend
        # 10 s, arrête les passagers (sans réseau entre-temps : rien ne fuit), puis le relance ; à chaque démarrage,
        # il relance lui-même ses passagers.
        u.append("OnFailure=arrmada-relance@%N.service")
        if sain and sante:
            # Prêt seulement quand son contrôle de santé passe (le VPN connecté) : les passagers démarrent après lui, hors
            # du pic de démarrage, et un plantage pendant sa mise en route ne trouve aucun passager à déloger.
            c.append("Notify=healthy")
        svc.append("ExecStartPost=-/usr/bin/systemctl --user --no-block start " + " ".join(f"{p}.service" for p in passagers))
    # Sortie propre inattendue : relancé par systemd ; plantage : par arrmada-relance@ (OnFailure), avec ses passagers
    svc[0] = f"Restart={'on-success' if passagers else svc[0].split('=', 1)[1]}"
    svc.append("RestartSec=10")   # une appli qui plante en boucle : relancée toutes les 10 s, sans buter sur la limite de systemd
    # la première fois, l'image se télécharge pendant le démarrage ; un VPN qui attend d'être sain : 5 min au plus
    svc.append("TimeoutStartSec=" + ("300" if sain and sante and passagers else "900"))
    return ("# Généré par machinerie/quadlet.py depuis docker-compose.yml : ne pas modifier ici.\n"
            "[Unit]\n" + "\n".join(u) + "\n\n[Container]\n" + "\n".join(c) + "\n\n[Service]\n" + "\n".join(svc)
            + f"\n\n[Install]\nWantedBy={CIBLE}\n")


def traduire(compose, envf):
    doc = yaml.safe_load(open(compose, encoding="utf-8"))
    doc = interpoler(doc, lire_env(envf))
    reste = set(doc) - {"version", "services", "networks"}
    if reste:
        raise Inconnu(f"clé(s) {', '.join(sorted(reste))} au premier niveau")
    return doc


def ecrire(compose, envf, dossier, reprise, sain=False):
    doc = traduire(compose, envf)
    racine = os.path.dirname(os.path.abspath(compose))
    reseaux = doc.get("networks") or {}
    fichiers = {}
    for n, r in reseaux.items():
        r = dict(r or {})
        lignes = [f"NetworkName={RESEAU_NOM if n == 'media_net' else n}", f"Driver={r.pop('driver', 'bridge')}"]
        for sous in ((r.pop("ipam", None) or {}).get("config") or []):
            lignes.append(f"Subnet={sous['subnet']}")
        if r:
            raise Inconnu(f"réseau {n} : {list(r)}")
        fichiers[f"{n}.network"] = "# Généré par machinerie/quadlet.py.\n[Network]\n" + "\n".join(lignes) + "\n"
    passagers = {}
    for n, s in (doc.get("services") or {}).items():
        m = re.fullmatch(r"(?:container|service):([a-z0-9_.-]+)", s.get("network_mode") or "")
        if m:
            passagers.setdefault(m.group(1), []).append(n)
    for n, s in (doc.get("services") or {}).items():
        if not re.fullmatch(r"[a-z0-9][a-z0-9_.-]*", n):
            raise Inconnu(f"nom d'appli {n!r}")
        fichiers[f"{n}.container"] = unite(n, s, racine, reseaux, reprise, passagers.get(n, ()), os.path.join(racine, "journaux"), sain)
    os.makedirs(dossier, mode=0o700, exist_ok=True)
    os.chmod(dossier, 0o700)
    partis = []
    for f in sorted(os.listdir(dossier)):
        if f.endswith((".container", ".network")) and f not in fichiers:
            os.remove(os.path.join(dossier, f))
            partis.append(f.rsplit(".", 1)[0] + (".service" if f.endswith(".container") else "-network.service"))
    for f, contenu in fichiers.items():
        chemin = os.path.join(dossier, f)
        try:
            if open(chemin, encoding="utf-8").read() == contenu:
                continue
        except OSError:
            pass
        if os.path.lexists(chemin + ".tmp"):
            os.remove(chemin + ".tmp")
        # mots de passe en clair : créé d'emblée en 600 (O_EXCL : jamais à travers un lien posé d'avance), comme le compose
        with os.fdopen(os.open(chemin + ".tmp", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w", encoding="utf-8") as o:
            o.write(contenu)
        os.replace(chemin + ".tmp", chemin)
    print("\n".join(partis))


def empreintes(dossier, surveilles):
    """Une ligne par appli : « nom empreinte hôte ». L'empreinte couvre son fichier d'unité (réglages, variables,
    image) et les fichiers surveillés qu'elle monte (pages lues au démarrage…) ; l'hôte est l'appli dont elle
    emprunte le réseau (passagers du VPN), « - » sinon. Sert à ne relancer que les applis qui ont changé."""
    import hashlib

    def fichiers(chemin):
        if os.path.isfile(chemin):
            yield chemin
        for r, ds, fs in os.walk(chemin):
            ds[:] = sorted(d for d in ds if d != "__pycache__")
            for f in sorted(fs):
                if not f.endswith(".pyc"):
                    yield os.path.join(r, f)

    def dedans(a, b):   # a est b, ou sous b
        return a == b or a.startswith(b.rstrip("/") + "/")

    for f in sorted(os.listdir(dossier)):
        if not f.endswith(".container"):
            continue
        texte = open(os.path.join(dossier, f), encoding="utf-8").read()
        h = hashlib.sha256(texte.encode())
        sources = [l.split("=", 1)[1].split(":", 1)[0] for l in texte.splitlines() if l.startswith("Volume=/")]
        for w in surveilles:
            if any(dedans(w, s) or dedans(s, w) for s in sources):
                for x in fichiers(w):
                    h.update(x.encode() + b"\0")
                    try:
                        h.update(open(x, "rb").read())
                    except OSError:
                        pass
        m = re.search(r"^Network=([a-z0-9_.-]+)\.container$", texte, re.M)
        print(f[:-len(".container")], h.hexdigest(), m.group(1) if m else "-")


def verifier(compose, envf):
    """Compare, sans rien afficher de secret, l'interpolation d'ici et celle de podman-compose."""
    import subprocess
    moi = traduire(compose, envf)
    ref = yaml.safe_load(subprocess.run(["podman-compose", "--env-file", envf, "-f", compose, "config"], check=True,
                                        capture_output=True, text=True).stdout)
    ecarts = 0
    for n, s in moi["services"].items():
        r = (ref.get("services") or {}).get(n)
        if r is None:
            print(f"{n} : absent chez podman-compose"); ecarts += 1; continue
        for k in sorted(set(s) | set(r)):
            a, b = s.get(k), r.get(k)
            if k == "environment" and isinstance(b, list):
                b = dict(x.split("=", 1) for x in b)
            if k == "environment" and isinstance(a, list):
                a = dict(x.split("=", 1) for x in a)
            if k == "depends_on":
                a, b = sorted(a or []), sorted(b or [])
            if k == "command":
                import shlex
                a, b = (shlex.split(x) if isinstance(x, str) else x for x in (a, b))
            if a != b and not (k == "labels" and isinstance(b, list) and a == dict(x.split("=", 1) for x in b)):
                print(f"{n} : « {k} » diffère"); ecarts += 1
    print(f"{len(moi['services'])} applis, {ecarts} écart(s)")
    return ecarts == 0


if __name__ == "__main__":
    a = sys.argv[1:]
    try:
        if a[:1] == ["--verifier"] and len(a) == 3:
            sys.exit(0 if verifier(a[1], a[2]) else 1)
        if a[:1] == ["--empreintes"] and len(a) >= 2:
            empreintes(a[1], a[2:])
            sys.exit(0)
        if a[:1] == ["--images"] and len(a) == 3:
            print("\n".join(sorted({s["image"] for s in (traduire(a[1], a[2]).get("services") or {}).values()})))
            sys.exit(0)
        reprise = "--reprise" in a
        if reprise:
            a.remove("--reprise")
        sain = "--sain" in a   # Podman ≥ 5 : Notify=healthy compris
        if sain:
            a.remove("--sain")
        if len(a) != 3:
            sys.exit("usage : quadlet.py COMPOSE ENV DOSSIER [--reprise] | --images COMPOSE ENV | --verifier COMPOSE ENV | --empreintes DOSSIER [SURVEILLÉ…]")
        ecrire(a[0], a[1], a[2], reprise, sain)
    except (Inconnu, KeyError, TypeError, ValueError, AttributeError, IndexError) as e:   # compose inattendu : podman-compose gardé
        print(f"quadlet.py : {e}", file=sys.stderr)
        sys.exit(3)

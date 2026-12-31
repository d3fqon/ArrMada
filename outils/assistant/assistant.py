#!/usr/bin/env python3
# Assistant de premier lancement d'ArrMada : petite page web temporaire, servie le temps de répondre aux questions
# essentielles. Écrit /etc/arrmada/reglages.conf (même format et mêmes contrôles que la page Réglages) puis s'arrête.
# Usage : assistant.py DOSSIER PORT CONF NOM
#   DOSSIER : assistant.html, schema.json, valeurs.json, en.json ; DOSSIER/fait est créé une fois les réglages enregistrés.
#   Le mot de passe du capitaine n'est jamais demandé : le script l'invente (jeu de mots solide), affiché à la fin.
import json, os, re, sys, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

DOSSIER, PORT, CONF, NOM = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
PAGE = open(os.path.join(DOSSIER, "assistant.html"), "rb").read()
SCHEMA = json.load(open(os.path.join(DOSSIER, "schema.json"), encoding="utf-8"))
try: FUSEAU = os.path.realpath("/etc/localtime").split("zoneinfo/", 1)[1]   # signalétique des âges (anglais : BBFC ou MPA)
except (OSError, IndexError): FUSEAU = ""
VALEURS = json.load(open(os.path.join(DOSSIER, "valeurs.json"), encoding="utf-8"))
try: EN = json.load(open(os.path.join(DOSSIER, "en.json"), encoding="utf-8"))   # libellés anglais des réglages
except (OSError, ValueError): EN = {}
try: RESEAU = json.load(open(os.path.join(DOSSIER, "reseau.json"), encoding="utf-8"))   # adresse actuelle, conseillée
except (OSError, ValueError): RESEAU = {}
try: NAVIRES = json.load(open(os.path.join(DOSSIER, "navires.json"), encoding="utf-8"))   # noms de la flotte
except (OSError, ValueError): NAVIRES = {}
RE_NAVIRE = re.compile(r"^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$")   # nom de machine (RFC 1123), qui donne <nom>.local


def renommer(nom):
    """Nouveau nom de machine : hostname, ligne 127.0.1.1 de /etc/hosts, annonce .local (le script suit ensuite)."""
    import subprocess
    ancien = os.uname().nodename
    subprocess.run(["hostnamectl", "set-hostname", nom], check=True, timeout=30)
    try:   # 127.0.1.1 jollyroger01.home jollyroger01 → 127.0.1.1 blackpearl.home blackpearl (domaine gardé)
        lignes = open("/etc/hosts", encoding="utf-8").read().splitlines()
        lignes = ["\t".join([l.split()[0]] + [nom + m[len(ancien):] if m == ancien or m.startswith(ancien + ".") else m for m in l.split()[1:]])
                  if l.startswith("127.0.1.1") else l for l in lignes]
        if not any(l.startswith("127.0.1.1") for l in lignes): lignes.append("127.0.1.1\t" + nom)
        open("/etc/hosts", "w", encoding="utf-8").write("\n".join(lignes) + "\n")
    except OSError: pass
    try: os.remove("/etc/arrmada/navire-tire")
    except OSError: pass
    for c in (["systemctl", "try-restart", "avahi-daemon"], ["/sbin/agetty", "--reload"]):   # .local, et l'écran du serveur
        try: subprocess.run(c, timeout=30)
        except (OSError, subprocess.SubprocessError): pass
OPTS = {o["cle"]: o for g in SCHEMA for o in g["options"]}
# Réglages que l'assistant peut écrire (les autres restent à la page Réglages) ; obligatoires : sans eux, pas de VPN
CLES = ["LANGUE", "VPN_PROVIDER", "VPN_USER", "VPN_PASSWORD", "JELLYFIN_PROFILES", "FAMILLE_MEMBRES", "SOURDS_MALENTENDANTS", "SOURDS_PROFILS_JELLYFIN",
        "OPENSUBTITLES_USER", "OPENSUBTITLES_PASSWORD", "WEATHER_CITY", "HOMER_LOGO", "PLEX", "AIRSONIC",
        "ALERTES_NTFY", "CAPITAINE_EMAIL", "SMTP_SERVEUR", "SMTP_COMPTE", "SMTP_MOT_DE_PASSE", "AUTO_DOWNLOAD", "BLOCKBUSTERS_ENABLED", "BLOCKBUSTERS_MIN_VOTES", "BLOCKBUSTERS_MIN_RATING",
        "LIDARR_ARTISTS", "BINDERY_AUTEURS", "PONT_LIVRES", "PONT_MUSIQUE", "DEMO_MODE", "CATALOGUE_LIBRE", "TELECHARGEMENTS", "LIGHT_MODE", "TAILSCALE_ENABLED", "TAILSCALE_AUTHKEY",
        "ADRESSAGE_IP", "IP_FIXE", "AVERT_IP_VU"]
REQUIS = ["VPN_USER", "VPN_PASSWORD"]
# Reprise d'un navire existant (facultatif) : sauvegardes trouvées sur les disques USB (import.json, écrit par le script)
try: IMPORT = json.load(open(os.path.join(DOSSIER, "import.json"), encoding="utf-8"))
except (OSError, ValueError): IMPORT = {"depots": [], "neuf": False, "script_dir": ""}
# Propres à une machine : jamais repris pour un nouveau navire (deux serveurs ne partagent pas un dossier d'appoint)
EXCLUS = {"STOCKAGE_NAS", "STOCKAGE_NAS_SEUL", "STOCKAGE_NAS_PLACE", "STOCKAGE_NAS_UTILISATEUR", "STOCKAGE_NAS_MOT_DE_PASSE", "SAUVEGARDE_DISTANTE"}
INFOS = None
# Easter egg (musique de l'abordage) : pistes téléchargées en tâche de fond par le script, voir abordage_telecharger
ABORDAGE = "/run/arrmada-abordage"
ABORDAGE_TYPES = {"m4a": "audio/mp4", "webm": "audio/webm", "opus": "audio/ogg", "mp3": "audio/mpeg"}
LOGOS = {"/logos/logo.svg": "image/svg+xml", "/logos/logo-anime.webp": "image/webp", "/logos/logo-anime.svg": "image/svg+xml"}


def ok(o, v):  # mêmes règles que arrmada-reglages
    if not isinstance(v, str) or len(v) > 600 or any(ord(c) < 32 or ord(c) == 127 for c in v): return False
    t = o["type"]
    if t == "bool": return v in ("true", "false")
    if t == "choix": return v in [c[0] for c in o["choix"]]
    if t == "entier": return re.fullmatch(r"\d{1,6}", v) is not None and o["min"] <= int(v) <= o["max"]
    if t == "decimal": return re.fullmatch(r"\d{1,3}(\.\d{1,2})?", v) is not None and o["min"] <= float(v) <= o["max"]
    if t == "plage":
        m = re.fullmatch(r"(\d{1,2})-(\d{1,2})", v)
        return m is not None and int(m[1]) <= 24 and int(m[2]) <= 24 and m[1] != m[2]
    if t == "dateheure":
        if v == "": return True
        try: return time.mktime(time.strptime(v, "%Y-%m-%dT%H:%M")) > time.time()
        except (ValueError, OverflowError): return False
    if t in ("texte", "secret"): return re.fullmatch(o.get("motif", r"[^\n\r]{0,200}"), v) is not None
    return False


def restic(depot, *args, timeout=120):
    import subprocess
    env = dict(os.environ, RESTIC_CACHE_DIR="/run/arrmada-import/cache")
    return subprocess.run(["restic", "-r", depot, "--insecure-no-password", "--no-lock", *args],
                          capture_output=True, text=True, timeout=timeout, env=env)


def infos():
    # Dernière sauvegarde de chaque dépôt trouvé : machine, date, identifiant
    global INFOS
    if INFOS is None:
        INFOS = []
        for d in IMPORT.get("depots", []):
            try:
                s = json.loads(restic(d["chemin"], "snapshots", "--json", "--tag", "arrmada").stdout or "[]")
            except Exception:
                s = []
            if s:
                x = max(s, key=lambda y: y["time"])
                INFOS.append({"disque": d["disque"], "chemin": d["chemin"], "machine": x.get("hostname", "?"),
                              "date": x["time"][:16].replace("T", " "), "id": x["short_id"]})
    return INFOS


def lire_conf():
    cur = {}
    try:
        for l in open(CONF, encoding="utf-8"):
            k, s, v = l.rstrip("\n").partition("=")
            if s and k in OPTS: cur[k] = v
    except OSError:
        pass
    return cur


def ecrire_conf(cur, origine):
    os.makedirs(os.path.dirname(CONF), exist_ok=True)
    tmp = CONF + ".tmp"
    with open(os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), "w", encoding="utf-8") as fh:
        fh.write("# Réglages de la page web « Réglages » (arrmada-reglages). Prioritaires sur les valeurs écrites dans le script.\n")
        fh.write("# Premiers réglages : " + origine + ", " + time.strftime("%Y-%m-%d %H:%M") + ".\n")
        for k in sorted(cur): fh.write(f"{k}={cur[k]}\n")
    os.replace(tmp, CONF)


def importer(texte):
    # Réglages d'un autre navire : chaque valeur revérifiée ; propres à une machine et valeurs non permises écartés
    pris, ecartes = {}, []
    for l in texte.splitlines():
        if l.startswith("#") or "=" not in l: continue
        k, _, v = l.partition("=")
        if k not in OPTS or k in EXCLUS or v == "": continue
        if ok(OPTS[k], v): pris[k] = v
        else: ecartes.append(OPTS[k]["label"])
    if pris:
        cur = lire_conf(); cur.update(pris); ecrire_conf(cur, "repris d'un autre navire (assistant)")
        for k in CLES:
            if k in pris:
                VALEURS[k] = {"v": "", "deja": True} if OPTS[k]["type"] == "secret" else {"v": pris[k]}
    return {"pris": len(pris), "ecartes": ecartes, "valeurs": VALEURS}


def visible(o, vals):  # condition « si » du schéma : au moins une alternative vraie
    si = o.get("si")
    if not si: return True
    return any(all((vals.get(k, "") != "") if att == "*" else (vals.get(k, "") in att) for k, att in alt.items()) for alt in si)


class H(BaseHTTPRequestHandler):
    server_version = "ArrMada-assistant"
    sys_version = ""

    def log_message(self, *a): pass

    def send(self, code, obj=None, body=None, ctype="application/json; charset=utf-8"):
        body = body if body is not None else json.dumps(obj, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-ArrMada-Assistant", "1")
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if self.command != "HEAD": self.wfile.write(body)

    def do_HEAD(self):   # la page demande si la musique de l'abordage est arrivée
        return self.do_GET()

    def do_GET(self):
        p = self.path.split("?")[0]
        if p == "/": return self.send(200, body=PAGE, ctype="text/html; charset=utf-8")
        m = re.fullmatch(r"/avatars/([a-z0-9-]{1,40}\.svg|catalogue\.json|galerie\.js)", p)
        if m:   # galerie des avatars (comptes à préparer)
            try: return self.send(200, body=open(os.path.join(DOSSIER, "avatars", m.group(1)), "rb").read(),
                                   ctype={"svg": "image/svg+xml", "json": "application/json", "js": "text/javascript; charset=utf-8"}[m.group(1).rsplit(".", 1)[1]])
            except OSError: return self.send(404, {"erreur": "introuvable"})
        if p in LOGOS:   # aperçus des logos de l'accueil
            try: return self.send(200, body=open(os.path.join(DOSSIER, "logos", p.rsplit("/", 1)[1]), "rb").read(), ctype=LOGOS[p])
            except OSError: return self.send(404, {"erreur": "introuvable"})
        if p.startswith("/abordage/"):   # 404 tant que la piste n'est pas arrivée : la page réessaie
            l = p[len("/abordage/"):]
            if l in ("fr", "en", "de", "es", "it", "pt-BR"):
                for ext, ty in ABORDAGE_TYPES.items():
                    try: return self.send(200, body=open(os.path.join(ABORDAGE, l + "." + ext), "rb").read(), ctype=ty)
                    except OSError: pass
            return self.send(404, {"erreur": "pas encore là"})
        if p == "/api/sauvegardes":
            return self.send(200, {"depots": [{k: v for k, v in x.items() if k != "chemin"} for x in infos()], "neuf": IMPORT.get("neuf", False)})
        if p == "/api/schema":
            return self.send(200, {"schema": [g for g in SCHEMA if any(o["cle"] in CLES for o in g["options"])],
                                   "cles": CLES, "requis": REQUIS, "valeurs": VALEURS, "nom": NOM, "machine": os.uname().nodename, "reseau": RESEAU, "navires": NAVIRES, "fuseau": FUSEAU,
                                   "en": {"options": {k: v for k, v in EN.get("options", {}).items() if k in CLES}}})
        self.send(404, {"erreur": "introuvable"})

    def lire(self):
        n = max(0, int(self.headers.get("Content-Length") or 0))
        if n > 60000: raise ValueError("trop long")
        d = json.loads(self.rfile.read(n) or b"{}")
        if not isinstance(d, dict): raise ValueError("forme")
        return d

    def do_POST(self):
        try:
            d = self.lire()
        except Exception:
            return self.send(400, {"erreur": "demande illisible"})
        if self.path == "/api/importer":   # fichier de réglages exporté depuis la page Réglages d'un autre navire
            texte = d.get("texte")
            if not isinstance(texte, str): return self.send(400, {"erreur": "demande illisible"})
            r = importer(texte)
            return self.send(200 if r["pris"] else 422, r if r["pris"] else {"erreur": "aucun réglage reconnu dans ce fichier"})
        if self.path == "/api/reprendre":   # depuis une sauvegarde trouvée sur un disque USB
            try: x = infos()[int(d.get("depot"))]
            except (TypeError, ValueError, IndexError): return self.send(400, {"erreur": "sauvegarde inconnue"})
            if d.get("mode") == "reglages":
                r = restic(x["chemin"], "dump", x["id"], "/etc/arrmada/reglages-en-vigueur.conf")   # valeurs en vigueur
                if r.returncode != 0: r = restic(x["chemin"], "dump", x["id"], "/etc/arrmada/reglages.conf")   # sauvegarde ancienne
                if r.returncode != 0: return self.send(422, {"erreur": "réglages introuvables dans cette sauvegarde"})
                r = importer(r.stdout)
                return self.send(200 if r["pris"] else 422, r if r["pris"] else {"erreur": "aucun réglage reconnu"})
            if d.get("mode") == "complet" and IMPORT.get("neuf"):
                # Tout remettre (même serveur réinstallé) : sauf le script et les manuels (on garde ceux du jour)
                args = ["restore", x["id"], "--target", "/"]
                if IMPORT.get("script_dir"): args += ["--exclude", IMPORT["script_dir"]]
                try: r = restic(x["chemin"], *args, timeout=3600)
                except Exception: return self.send(500, {"erreur": "restauration interrompue"})
                if r.returncode not in (0, 3):
                    return self.send(500, {"erreur": "restauration ratée : " + (r.stderr.strip().splitlines() or ["?"])[-1][:200]})
                with open(os.path.join(DOSSIER, "fait"), "w") as fh: fh.write("restaure " + x["machine"] + " " + x["date"] + "\n")
                self.send(200, {"ok": True})
                threading.Timer(1.0, self.server.shutdown).start()
                return
            return self.send(400, {"erreur": "mode inconnu"})
        if self.path != "/api/terminer":
            return self.send(404, {"erreur": "introuvable"})
        vals = d.get("valeurs", {})
        if not isinstance(vals, dict):
            return self.send(400, {"erreur": "demande illisible"})
        erreurs = {}
        propre = {}
        for k, v in vals.items():
            if k not in CLES or k not in OPTS: continue
            if not ok(OPTS[k], v): erreurs[k] = "valeur non permise"
            else: propre[k] = v
        complet = {k: VALEURS.get(k, {}).get("v", "") for k in CLES}
        complet.update(propre)
        for k in REQUIS:
            deja = VALEURS.get(k, {}).get("deja", False)
            if not propre.get(k) and not deja and visible(OPTS[k], complet): erreurs[k] = "obligatoire"
        navire = str(d.get("navire") or os.uname().nodename).strip().lower()
        if not RE_NAVIRE.match(navire) or navire in ("localhost", "debian", "arrmada", "ubuntu"):
            erreurs["@NAVIRE"] = "nom de navire non valable"
        if erreurs:
            return self.send(422, {"erreurs": erreurs})
        if navire != os.uname().nodename:
            try: renommer(navire)
            except Exception: return self.send(500, {"erreur": "renommage impossible"})
        # Réglages déjà enregistrés (ou repris d'un autre navire) gardés ; les secrets laissés vides ne remplacent rien
        cur = lire_conf()
        for k, v in propre.items():
            if OPTS[k]["type"] == "secret" and v == "": continue
            cur[k] = v
        ecrire_conf(cur, "assistant de premier lancement")
        open(os.path.join(DOSSIER, "fait"), "w").close()
        self.send(200, {"ok": True})
        threading.Timer(1.0, self.server.shutdown).start()


srv = ThreadingHTTPServer(("0.0.0.0", PORT), H)
try:
    srv.serve_forever()
except KeyboardInterrupt:
    sys.exit(130)
sys.exit(0 if os.path.exists(os.path.join(DOSSIER, "fait")) else 1)

#!/usr/bin/env python3
# Routes de Traefik, tirées des étiquettes (labels) du docker-compose.yml : Traefik lit ce fichier au lieu d'interroger
# Podman. Avant, chaque contrôle de santé d'un conteneur (~30 par minute) lui faisait relire la fiche de tous les
# conteneurs par la socket de Podman (~100 requêtes/s, ~14 % d'un cœur, journal saturé), et la socket donnait à Traefik
# la main sur tous les conteneurs. Les étiquettes restent la seule source : rien d'autre à tenir à jour.
# Usage : traefik-routes.py COMPOSE ENV SORTIE
import json, os, re, sys, tempfile
import yaml

COMPOSE, ENV, SORTIE = sys.argv[1:4]
env = {}
for l in open(ENV, encoding="utf-8"):
    if "=" in l and not l.lstrip().startswith("#"):
        k, v = l.rstrip("\n").split("=", 1)
        env[k.strip()] = v

def interpoler(s):   # comme docker/podman-compose : $$, ${VAR}, ${VAR:-défaut}, ${VAR-défaut}, $VAR
    def r(m):
        if m.group(0) == "$$": return "$"
        nom = m.group(1) or m.group(4)
        if m.group(2):
            d = m.group(3) or ""
            if m.group(2) == ":-": return env.get(nom) or d
            return env.get(nom, d)
        return env.get(nom, "")
    return re.sub(r"\$\$|\$\{(\w+)(?:(:?-)([^}]*))?\}|\$(\w+)", r, s)

# Noms d'options : les étiquettes sont en minuscules, le fichier de Traefik attend la casse de ses options
CASSE = {k.lower(): k for k in """loadBalancer entryPoints forwardAuth trustForwardHeader authResponseHeaders customRequestHeaders
customResponseHeaders replacePathRegex replacePath redirectScheme basicAuth removeHeader includedContentTypes headers compress
encodings errors status service query plugin middlewares rule priority tls servers url passHostHeader users realm regex
replacement path scheme permanent address routers services server port stripPrefix prefixes""".split()}
LISTES = {"entryPoints", "middlewares", "encodings", "includedContentTypes", "authResponseHeaders", "status", "users", "prefixes"}

def fournisseur(v):   # « x@docker » devient « x@file » (les références @internal restent)
    return re.sub(r"@docker\b", "@file", v)

compose = yaml.safe_load(open(COMPOSE, encoding="utf-8"))
http = {"routers": {}, "services": {}, "middlewares": {}}
for nom, s in (compose.get("services") or {}).items():
    labels = s.get("labels") or {}
    if isinstance(labels, list):
        labels = dict(x.split("=", 1) for x in labels if "=" in x)
    labels = {k: interpoler(str(v)) for k, v in labels.items()}
    if labels.get("traefik.enable", "").lower() != "true":
        continue
    ctn = s.get("container_name") or nom
    hote = ctn
    reseau = str(s.get("network_mode") or "")
    if reseau.startswith(("container:", "service:")):   # derrière le VPN : joignable par le nom de gluetun
        hote = reseau.split(":", 1)[1]
    propres = {"routers": {}, "services": {}, "middlewares": {}}
    for k, v in labels.items():
        p = k.split(".")
        if len(p) < 5 or p[0] != "traefik" or p[1] != "http" or p[2] not in propres:
            continue
        sorte, objet, chemin = p[2], p[3], p[4:]
        d = propres[sorte].setdefault(objet, {})
        if sorte == "middlewares" and chemin[0] == "plugin":   # options du module : telles quelles
            chemin = ["plugin"] + chemin[1:]
        else:
            chemin = [CASSE.get(c.lower(), c) for c in chemin]
        for c in chemin[:-1]:
            d = d.setdefault(c, {})
        f = chemin[-1]
        v = fournisseur(v)
        if f in LISTES:
            d[f] = [x.strip() for x in v.split(",") if x.strip()]
            if f == "status": d[f] = [x for x in d[f]]
        elif f == "priority":
            d[f] = int(v)
        elif v.lower() in ("true", "false") and f in ("permanent", "trustForwardHeader", "removeHeader", "passHostHeader", "tls"):
            d[f] = v.lower() == "true"
        else:
            d[f] = v
    # Services : port de l'étiquette, adresse = nom du conteneur sur le réseau interne
    for sn, sd in propres["services"].items():
        lb = sd.get("loadBalancer", {})
        port = (lb.get("server") or {}).get("port")
        if not port:
            sys.exit(f"{nom} : service {sn} sans port")
        http["services"][sn] = {"loadBalancer": {"servers": [{"url": f"http://{hote}:{port}"}], "passHostHeader": True}}
    # Routeur sans service désigné : le seul service du conteneur (comme le faisait Traefik avec les étiquettes)
    for rn, rd in propres["routers"].items():
        if "service" not in rd:
            if len(propres["services"]) != 1:
                sys.exit(f"{nom} : routeur {rn} sans service, et {len(propres['services'])} services")
            rd["service"] = next(iter(propres["services"]))
        if rd.get("tls") is True:
            rd["tls"] = {}
        http["routers"][rn] = rd
    http["middlewares"].update(propres["middlewares"])

http = {k: v for k, v in http.items() if v}
os.makedirs(os.path.dirname(SORTIE), exist_ok=True)
fd, tmp = tempfile.mkstemp(dir=os.path.dirname(SORTIE), prefix=".routes-")
with os.fdopen(fd, "w", encoding="utf-8") as fh:
    fh.write("# Généré par le script d'ArrMada depuis les étiquettes du docker-compose.yml : ne pas modifier à la main.\n")
    yaml.safe_dump({"http": http}, fh, allow_unicode=True, sort_keys=True, default_flow_style=False)
os.chmod(tmp, 0o600)
os.replace(tmp, SORTIE)   # remplacement d'un coup : Traefik ne lit jamais un fichier à moitié écrit
print(json.dumps({k: len(v) for k, v in http.items()}))

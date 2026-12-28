#!/usr/bin/env python3
"""Vérifications de cohérence du script (sans réseau) : appelées par la CI.
1. Schéma de la page Réglages : mêmes clés en français et en anglais ; tout texte/secret a un motif
   (sans motif, le programme root refusait toute demande sur la clé).
2. docker-compose.yml : chaque ${VAR} est dans .env.generated, a une valeur par défaut, ou est remplacée par un sed
   (sinon podman-compose la laisse vide sans rien dire).
3. Les manuels annoncent la version du script.
4. Les liens relatifs des README mènent à un fichier du dépôt.
5. Chaque message simple du bilan du serveur a son gabarit de traduction (BILAN_EN).
6. Paliers d'âge : même signalétique (pastilles, âges, notes Jellyfin) dans les pages et dans arrmada-equipage.
Les pages web (traductions, démo, syntaxe JavaScript) : verif_pages.py."""
import glob, json, os, re, sys, urllib.parse
_principal = sys.argv[1] if len(sys.argv) > 1 else "Projet_ArrMada_deploy-stack.sh"
_dossier = os.path.dirname(os.path.abspath(_principal))
# Le script et ses étapes (lib/, etapes/), lus comme un seul texte ; le schéma des réglages est dans outils/reglages/.
src = "\n".join(open(f, encoding="utf-8").read() for f in [_principal] + sorted(glob.glob(os.path.join(_dossier, "lib", "*.sh")))
                + sorted(glob.glob(os.path.join(_dossier, "etapes", "*.sh"))))
L = src.split("\n")
erreurs = []

def heredoc(debut, fin):
    i = next(n for n, l in enumerate(L) if re.search(debut, l))
    j = next(n for n in range(i + 1, len(L)) if L[n] == fin)
    return "\n".join(L[i + 1:j])

fr = json.load(open(os.path.join(_dossier, "outils", "reglages", "schema.json"), encoding="utf-8"))
en = json.load(open(os.path.join(_dossier, "outils", "reglages", "en.json"), encoding="utf-8"))
def options(x):
    if isinstance(x, dict):
        if "cle" in x and "type" in x: yield x
        for v in x.values(): yield from options(v)
    elif isinstance(x, list):
        for v in x: yield from options(v)
opts = list(options(fr))
cles_en = set(en.get("options", {}))
for o in opts:
    if o["type"] in ("texte", "secret") and "motif" not in o:
        erreurs.append(f"schéma : {o['cle']} ({o['type']}) sans motif")
    if cles_en and o["cle"] not in cles_en:
        erreurs.append(f"schéma : {o['cle']} sans traduction anglaise")
# Page Réglages : chaque réglage a son icône (« icone », ou au début du libellé), sauf les suites « … » et les comptes de trackers
page_reglages = open(os.path.join(_dossier, "outils", "appareils", "reglages.html"), encoding="utf-8").read()
dessinees = set(re.findall(r"([A-Z0-9_]+): ", re.search(r"ICONE_CLE_R = \{(.*?)\}", page_reglages).group(1)))
for o in opts:
    if not o.get("icone") and o["cle"] not in dessinees and re.match(r"\w", o["label"]) and not re.match(r"(RU)?TRACKER_", o["cle"]):
        erreurs.append(f"schéma : {o['cle']} sans icône")

compose = heredoc(r"docker-compose\.yml\" <<'COMPOSE'$", "COMPOSE")
env = heredoc(r'^cat > "(\$ENV_FILE|\$\{ENV_FILE\}\.tmp)" <<EOF$', "EOF")
dans_env = set(re.findall(r"^([A-Za-z_][A-Za-z0-9_]*)=", env, re.M))
par_sed = set(re.findall(r"s\|\\\$\{([A-Za-z_][A-Za-z0-9_]*)\}\|", src))
for v in sorted(set(re.findall(r"\$\{([A-Za-z_][A-Za-z0-9_]*)\}", compose)) - dans_env - par_sed):
    erreurs.append(f"compose : ${{{v}}} ni dans .env.generated, ni remplacée par sed (vide au démarrage)")

# 3. Manuels : la version annoncée (pied de page du PDF) suit ARRMADA_VERSION.
version = re.search(r'^ARRMADA_VERSION="([^"]+)"', src, re.M).group(1)
racine = os.path.dirname(os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "Projet_ArrMada_deploy-stack.sh"))
for m in sorted(glob.glob(os.path.join(racine, "ArrMada_Manuel_*.md"))):
    tete = open(m, encoding="utf-8").read(2000)
    v = re.search(r"^version:.*\(v([^)]+)\)", tete, re.M)
    if v and v.group(1) != version:
        erreurs.append(f"{os.path.basename(m)} : version v{v.group(1)}, le script est en {version}")

# 4. README : chaque lien relatif mène à un fichier du dépôt (les vidéos et PDF des releases sont des liens absolus).
for r in sorted(glob.glob(os.path.join(racine, "README*.md"))):
    texte = open(r, encoding="utf-8").read()
    for cible in re.findall(r"\]\(([^)\s]+)\)|(?:src|href)=\"([^\"]+)\"", texte):
        c = next(x for x in cible if x)
        if re.match(r"[a-z]+:|#|//", c):
            continue
        chemin = urllib.parse.unquote(c.split("#")[0].split("?")[0])
        if chemin and not os.path.exists(os.path.join(racine, chemin)):
            erreurs.append(f"{os.path.basename(r)} : lien relatif cassé « {c} »")

# 5. Bilan du serveur : chaque message ou remède simple d'arrmada-doctor-doctor a son gabarit dans BILAN_EN (page
# Réglages), sinon il s'affiche en français dans toutes les langues. Variantes ($(…), ${x:+…}) : écrites à la main.
def gabarit(x):   # ${…}, $(…) imbriqués et $var -> {0}, {1}…
    out, i, n = "", 0, 0
    while i < len(x):
        if x.startswith(("${", "$("), i):
            o = x[i + 1]; c = "}" if o == "{" else ")"; d, j = 0, i + 1
            while j < len(x):
                d += (x[j] == o) - (x[j] == c)
                if d == 0: break
                j += 1
            out += "{%d}" % n; n += 1; i = j + 1
        elif x[i] == "$" and re.match(r"[A-Za-z_]", x[i + 1:i + 2]):
            v = re.match(r"\$[A-Za-z_]\w*", x[i:]).group(0); out += "{%d}" % n; n += 1; i += len(v)
        else:
            out += x[i]; i += 1
    return out
page = open(os.path.join(racine, "outils/appareils/reglages.html"), encoding="utf-8").read()
bilan = json.loads(re.search(r"^const BILAN_EN = (\{.*?\});$", page, re.S | re.M).group(1))
doc = open(os.path.join(racine, "outils/sbin/arrmada-doctor-doctor"), encoding="utf-8").read().replace("\\\n", " ")
# commandes identiques dans toutes les langues, ou textes couverts par un gabarit plus large
SANS_GABARIT = {"timedatectl set-ntp true", "arrmada-appli restart pihole", "répond (accueil.{0} → {1})"}
ARG = r'"(?:[^"\\$]|\\.|\$\((?:[^()]|\([^()]*\))*\)|\$)*"'
for m in re.finditer(rf"\b(?:ok|att|ko) {ARG}\s+({ARG})(?:\s+({ARG}))?", doc):
    for g in m.groups():
        if not g or "$(" in g or ":+" in g:
            continue
        t = gabarit(g[1:-1])
        if t not in bilan and t not in SANS_GABARIT and not re.fullmatch(r"(\{\d+\})*", t):
            erreurs.append(f"arrmada-doctor-doctor : « {t} » sans gabarit dans BILAN_EN (outils/appareils/reglages.html)")

# 6. Signalétique des paliers d'âge : pages (outils/web/icones.js) et comptes Jellyfin (arrmada-equipage)
def _sig(chemin, motif):
    m = re.search(motif, open(os.path.join(_dossier, chemin), encoding="utf-8").read(), re.M)
    return {p: {t: {c: x.get(c) for c in ("logo", "age", "note", "sous")} for t, x in v["types"].items()}
            for p, v in json.loads(m.group(1)).items()} if m else None
_s1 = _sig("outils/web/icones.js", r"^const SIGNALETIQUE = (\{.*\});$")
_s2 = _sig("outils/sbin/arrmada-equipage", r"^SIGNALETIQUE = (\{.*\})$")
if not _s1 or _s1 != _s2:
    erreurs.append("SIGNALETIQUE : outils/web/icones.js et outils/sbin/arrmada-equipage ne disent pas la même chose")

print("\n".join(erreurs) or "cohérence : OK")
sys.exit(1 if erreurs else 0)

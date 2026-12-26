#!/usr/bin/env python3
"""Vérifications de cohérence du script (sans réseau) : appelées par la CI.
1. Schéma de la page Réglages : mêmes clés en français et en anglais ; tout texte/secret a un motif
   (sans motif, le programme root refusait toute demande sur la clé).
2. docker-compose.yml : chaque ${VAR} est dans .env.generated, a une valeur par défaut, ou est remplacée par un sed
   (sinon podman-compose la laisse vide sans rien dire).
3. Les manuels annoncent la version du script.
4. Les liens relatifs des README mènent à un fichier du dépôt."""
import json, re, sys

import glob, os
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

compose = heredoc(r"docker-compose\.yml\" <<'COMPOSE'$", "COMPOSE")
env = heredoc(r'^cat > "(\$ENV_FILE|\$\{ENV_FILE\}\.tmp)" <<EOF$', "EOF")
dans_env = set(re.findall(r"^([A-Za-z_][A-Za-z0-9_]*)=", env, re.M))
par_sed = set(re.findall(r"s\|\\\$\{([A-Za-z_][A-Za-z0-9_]*)\}\|", src))
for v in sorted(set(re.findall(r"\$\{([A-Za-z_][A-Za-z0-9_]*)\}", compose)) - dans_env - par_sed):
    erreurs.append(f"compose : ${{{v}}} ni dans .env.generated, ni remplacée par sed (vide au démarrage)")

# 3. Manuels : la version annoncée (pied de page du PDF) suit ARRMADA_VERSION.
import glob, os, urllib.parse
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

print("\n".join(erreurs) or "cohérence : OK")
sys.exit(1 if erreurs else 0)

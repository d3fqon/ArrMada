#!/usr/bin/env python3
"""Vérifications de cohérence du script (sans réseau) : appelées par la CI.
1. Schéma de la page Réglages : mêmes clés en français et en anglais ; tout texte/secret a un motif
   (sans motif, le programme root refusait toute demande sur la clé).
2. docker-compose.yml : chaque ${VAR} est dans .env.generated, a une valeur par défaut, ou est remplacée par un sed
   (sinon podman-compose la laisse vide sans rien dire)."""
import json, re, sys

src = open(sys.argv[1] if len(sys.argv) > 1 else "Projet_ArrMada_deploy-stack.sh", encoding="utf-8").read()
L = src.split("\n")
erreurs = []

def heredoc(debut, fin):
    i = next(n for n, l in enumerate(L) if re.search(debut, l))
    j = next(n for n in range(i + 1, len(L)) if L[n] == fin)
    return "\n".join(L[i + 1:j])

fr = json.loads(heredoc(r"<<'REGLAGES_JSON'$", "REGLAGES_JSON"))
en = json.loads(heredoc(r"<<'REGLAGES_EN_JSON'$", "REGLAGES_EN_JSON"))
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
env = heredoc(r'^cat > "\$ENV_FILE" <<EOF$', "EOF")
dans_env = set(re.findall(r"^([A-Za-z_][A-Za-z0-9_]*)=", env, re.M))
par_sed = set(re.findall(r"s\|\\\$\{([A-Za-z_][A-Za-z0-9_]*)\}\|", src))
for v in sorted(set(re.findall(r"\$\{([A-Za-z_][A-Za-z0-9_]*)\}", compose)) - dans_env - par_sed):
    erreurs.append(f"compose : ${{{v}}} ni dans .env.generated, ni remplacée par sed (vide au démarrage)")

print("\n".join(erreurs) or "cohérence : OK")
sys.exit(1 if erreurs else 0)

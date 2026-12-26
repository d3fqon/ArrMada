"""Vérifications des pages web (CI) :
1. fichiers de traductions (traductions-*.js, assistant/traductions.js) : JSON valide, mêmes clés dans chaque langue ;
2. démo : aucun repère /*@…@*/ (seul sur sa ligne) ni __X__ resté (demo/fabriquer.py doit suivre ce que fait le script) ;
3. avec un dossier en argument : y écrit chaque script de page (blocs <script> sans src) en .js, pour node --check.
"""
import glob, json, os, re, sys

ICI = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(ICI, "..")
LANGS = ["de", "es", "it", "pt-BR"]
TRAD = ["outils/appareils/traductions-reglages.js", "outils/appareils/traductions-appareils.js", "outils/assistant/traductions.js"]
PAGES = ["outils/appareils/reglages.html", "outils/appareils/index.html", "outils/assistant/assistant.html",
         "outils/homer/appareil.html", "pont/web/index.html"] + sorted(os.path.relpath(f, R) for f in glob.glob(os.path.join(R, "demo", "*.html")))
err = []


def cles(v, pre=""):   # clés à plat (sections imbriquées), listes : nombre d'éléments
    if isinstance(v, dict):
        return {k2 for k, x in v.items() for k2 in cles(x, f"{pre}/{k}")} or {pre + "/"}
    if isinstance(v, list):
        return {f"{pre}[{len(v)}]"}
    return {pre}


for f in TRAD:
    t = "\n".join(l for l in open(os.path.join(R, f), encoding="utf-8").read().splitlines() if not l.startswith("//"))
    m = re.match(r"\s*(?:const|var|let)\s+\w+\s*=\s*(.*);\s*$", t, re.S)
    try:
        d = json.loads(m.group(1)) if m else None
    except ValueError as e:
        d = None; err.append(f"{f} : JSON invalide ({e})")
    if d is None:
        if m is None: err.append(f"{f} : forme attendue « const TR = {{…}}; » introuvable")
        continue
    ref = cles(d.get(LANGS[0], {}))
    for lg in LANGS[1:]:
        c = cles(d.get(lg, {}))
        for k in sorted(ref - c)[:5]: err.append(f"{f} : {lg} : manque {k}")
        for k in sorted(c - ref)[:5]: err.append(f"{f} : {lg} : en trop (absent en {LANGS[0]}) {k}")

for f in glob.glob(os.path.join(R, "demo", "*.html")):
    for m in re.finditer(r"^/\*@[A-Z_]+@\*/$|__[A-Z][A-Z_]*__", open(f, encoding="utf-8").read(), re.M):
        err.append(f"{os.path.relpath(f, R)} : repère {m.group(0)} non remplacé (relancer demo/fabriquer.py, ou l'adapter)")

if len(sys.argv) > 1:
    os.makedirs(sys.argv[1], exist_ok=True)
    n = 0
    for f in PAGES:
        h = open(os.path.join(R, f), encoding="utf-8").read()
        for i, m in enumerate(re.finditer(r"<script(?![^>]*\bsrc=)([^>]*)>(.*?)</script>", h, re.S)):
            if re.search(r'type="(application/(ld\+)?json|module)"', m.group(1)): continue
            n += 1
            open(os.path.join(sys.argv[1], f.replace("/", "_") + f".{i}.js"), "w", encoding="utf-8").write(m.group(2))
    print(f"{n} scripts de page extraits dans {sys.argv[1]}")

for e in err: print("ERREUR :", e)
print("pages :", "OK" if not err else f"{len(err)} erreur(s)")
sys.exit(1 if err else 0)

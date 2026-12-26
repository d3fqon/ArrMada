#!/usr/bin/env python3
"""Fabrique pont/demo/pont-demo.html : le Pont en UN fichier (feuille de style, polices, script et données fictives
embarqués), à ouvrir directement dans un navigateur. Sert à voir et à faire valider l'interface sans serveur.
    python3 -I pont/demo/build_demo.py"""
import base64, json, os, re, sys
ICI = os.path.dirname(os.path.abspath(__file__))
WEB = os.path.join(ICI, "..", "web")
sys.path.insert(0, os.path.join(ICI, ".."))
os.environ["PONT_CONFIG"] = "/nonexistent"
import app  # noqa: E402

app.CFG = {"services": {"jellyfin": {}, "seerr": {}, "radarr": {}, "sonarr": {}, "lidarr": {}, "navidrome": {}, "prowlarr": {}, "calibreweb": {}, "torrent": {"kind": "qbittorrent"}}}
catalogue = json.dumps(app.catalogue(), ensure_ascii=False)
lire = lambda *p: open(os.path.join(*p), encoding="utf-8").read()
css = lire(WEB, "pont.css")
for nom in ("Bitter", "DMSans"):
    b64 = base64.b64encode(open(os.path.join(WEB, "fonts", nom + ".woff2"), "rb").read()).decode()
    css = css.replace(f'url("/fonts/{nom}.woff2")', f'url("data:font/woff2;base64,{b64}")')
html = lire(WEB, "index.html")
html = html.replace('<link rel="stylesheet" href="/pont.css">', "<style>\n" + css + "\n</style>")
html = re.sub(r'<link rel="manifest"[^>]*>\n', "", html).replace('<link rel="icon" href="/favicon.svg" type="image/svg+xml">\n', "")
par = os.path.join(ICI, "..", "..", "demo", "parodies.json")   # faux blockbusters (demo/parodies.py) ; absent : les classiques du domaine public
parodies = json.dumps(json.load(open(par, encoding="utf-8")), ensure_ascii=False) if os.path.exists(par) else "null"
scripts = f"<script>window.PONT_DEMO = true; window.PONT_DEMO_PARODIES = {parodies}; window.PONT_DEMO_CATALOG = {catalogue};</script>\n<script>\n{lire(ICI, 'demo.js')}\n</script>\n<script>\n{lire(WEB, 'pont.js')}\n</script>"
html = html.replace('<script src="/pont.js"></script>', scripts)
html = html.replace("</body>", '<script src="../../demo/visite.js"></script>\n</body>', 1)   # visite « Premiers pas » de la démo
sortie = os.path.join(ICI, "pont-demo.html")
open(sortie, "w", encoding="utf-8").write(html)
print(sortie, len(html) // 1024, "Ko")

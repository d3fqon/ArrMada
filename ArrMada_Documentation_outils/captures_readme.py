#!/usr/bin/env python3
"""Captures de la vitrine (README GitHub) et des manuels, avec les VRAIES données du navire, en thème sombre :
accueil classique, Le Pont (une par langue), page Réglages, Seerr (« Découvrir »). Rien n'est flouté ; seuls sont remplacés le nom du
navire et ses adresses (jollyroger01, 192.168.1.10), toute autre adresse IP (203.0.113.25), la ville de la météo (Paris) et le nom du tracker privé.

Usage (root, sur le serveur) : python3 -I captures_readme.py DOSSIER_IMAGES [accueil accueil-en le-pont le-pont-en … reglages seerr]
Le Pont et Réglages sont ouverts par leur adresse de secours (ports 8120 et 8112, compte admin lu dans .env.generated).
"""
import base64, json, os, sys, time
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By

OUT = sys.argv[1]
NOM = os.uname().nodename
NUM = NOM[-2:] if NOM[-2:].isdigit() else "07"
PW = ""
for l in open("/srv/containers/.env.generated", encoding="utf-8"):
    if l.startswith("AUTHENTIK_BOOTSTRAP_PASSWORD="): PW = l.split("=", 1)[1].strip().strip('"')
IP = os.popen("ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i==\"src\"){print $(i+1); exit}}'").read().strip()
try: VILLE = json.load(open("/srv/containers/pont/data/services.json", encoding="utf-8")).get("ville", "") or ""
except (OSError, ValueError): VILLE = ""
AUTH = "Basic " + base64.b64encode(f"admin:{PW}".encode()).decode()

o = webdriver.ChromeOptions(); o.binary_location = "/usr/bin/chromium"
for a in ["--headless=new", "--no-sandbox", "--disable-gpu", "--lang=fr-FR", "--force-device-scale-factor=1", "--hide-scrollbars",
          f"--host-resolver-rules=MAP {NOM}.local 127.0.0.1, MAP *.{NOM}.home 127.0.0.1"]:
    o.add_argument(a)
o.add_experimental_option("prefs", {"intl.accept_languages": "fr-FR,fr"})
d = webdriver.Chrome(service=Service("/usr/bin/chromedriver"), options=o)
d.execute_cdp_cmd("Emulation.setEmulatedMedia", {"features": [{"name": "prefers-color-scheme", "value": "dark"}]})
d.execute_cdp_cmd("Network.enable", {})

ANON = r"""
const rep = [[/Jolly Roger %s/g, 'Jolly Roger 01'], [/%s/g, 'jollyroger01'], [/%s\b/g, '192.168.1.10'], [/Tracker c411(\.org)?/g, 'Tracker privé']%s];
const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT); let n;
while (n = w.nextNode()) { let t = n.nodeValue; for (const [a, b] of rep) t = t.replace(a, b); if (t !== n.nodeValue) n.nodeValue = t; }
for (const i of document.querySelectorAll('input')) for (const [a, b] of rep) i.value = i.value.replace(a, b);
const ip = /\b(?!192\.168\.1\.10\b)\d{1,3}(\.\d{1,3}){3}\b/g, w2 = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
while (n = w2.nextNode()) if (ip.test(n.nodeValue)) { ip.lastIndex = 0; n.nodeValue = n.nodeValue.replace(ip, '203.0.113.25'); }
for (const r of document.querySelectorAll('.opt[data-cle]')) {
  const c = r.dataset.cle, i = r.querySelector('input[type=text]');
  if (i && i.value && /(_USER|UTILISATEUR|_KEY|AUTHKEY)$/.test(c)) i.value = c === 'VPN_USER' ? 'p1234567' : c.endsWith('KEY') ? '••••••••' : 'arrmada';
}
""" % (NUM, NOM, IP.replace(".", r"\."), (", [/%s/g, 'Paris']" % json.dumps(VILLE)[1:-1]) if VILLE else "")


def vue(w, h):
    d.execute_cdp_cmd("Emulation.setDeviceMetricsOverride", {"width": w, "height": h, "deviceScaleFactor": 1, "mobile": False})


def entetes(auth):
    d.execute_cdp_cmd("Network.setExtraHTTPHeaders", {"headers": {"Authorization": AUTH} if auth else {}})


def shot(nom, attente=3):
    time.sleep(attente); d.execute_script(ANON); time.sleep(0.3)
    d.save_screenshot(os.path.join(OUT, nom)); print("ok", nom)
    if VILLE and VILLE in d.page_source.replace("Paris", ""):
        print("  ATTENTION : la ville apparaît encore dans le code de", nom)


def homer(langue, page="", nom=None, taille=(1170, 787)):
    entetes(False); vue(*taille)
    d.get(f"http://{NOM}.local/"); d.add_cookie({"name": "arrmada_lang", "value": langue, "path": "/"})
    d.get(f"http://{NOM}.local/{page}"); time.sleep(5)
    shot(nom or ("accueil.png" if langue == "fr" else f"accueil-{langue}.png"))


def pont(langue):
    # Le vrai Pont, compte admin : reprises, affiches et fonds de la bibliothèque Jellyfin, bandeau d'état
    entetes(True); vue(1366, 860)
    d.get(f"http://{IP}:8120/")
    d.execute_script("localStorage.setItem('pont_lang', arguments[0]); localStorage.setItem('pont_theme', 'sombre')", langue)
    d.get(f"http://{IP}:8120/#/accueil"); time.sleep(8)
    d.execute_script("""document.querySelectorAll('img').forEach(i => i.loading = 'eager')""")
    shot("le-pont.png" if langue == "fr" else f"le-pont-{langue}.png", 4)


def reglages(groupe="Films et séries", nom="reglages.png"):
    entetes(True); vue(1000, 737)
    d.get(f"http://{IP}:8112/"); d.execute_script("localStorage.setItem('reglages-mode', 'auto')")
    d.add_cookie({"name": "arrmada_lang", "value": "fr", "path": "/"}); d.refresh(); time.sleep(4)
    g = d.find_element(By.CSS_SELECTOR, f'details.grp[data-groupe="{groupe}"]')
    d.execute_script("arguments[0].open = true; arguments[0].scrollIntoView({block: 'start'}); scrollBy(0, -12)", g)
    shot(nom, 1)


def seerr():
    # Seerr par son adresse de secours (8105) : session ouverte par l'API avec le compte Jellyfin admin, puis « Découvrir »
    import urllib.request, http.cookiejar
    jar = http.cookiejar.CookieJar(); op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))
    op.open(urllib.request.Request(f"http://{IP}:8105/api/v1/auth/jellyfin", json.dumps({"username": "admin", "password": PW}).encode(),
                                   {"Content-Type": "application/json"}), timeout=30)
    entetes(False); vue(1400, 760)
    d.get(f"http://{IP}:8105/login")
    for c in jar: d.add_cookie({"name": c.name, "value": c.value, "path": "/"})
    d.get(f"http://{IP}:8105/"); time.sleep(10)
    shot("seerr-decouvrir.png", 3)


PAGES = {"accueil": lambda: homer("fr"), "accueil-en": lambda: homer("en"),
         "administration": lambda: homer("fr", "#admin", "administration.png", (1440, 557)),
         "aide": lambda: homer("fr", "#aide", "aide.png", (1170, 880)), "reglages": reglages, "reglages-vpn": lambda: reglages("VPN des téléchargements", "reglages-vpn.png"), "seerr": seerr,
         **{("le-pont" if l == "fr" else f"le-pont-{l}"): (lambda l=l: pont(l)) for l in ("fr", "en", "de", "es", "it", "pt-BR")}}
for nom in sys.argv[2:] or PAGES:
    try: PAGES[nom]()
    except Exception as e: print("ECHEC", nom, type(e).__name__, str(e)[:200])
d.quit()

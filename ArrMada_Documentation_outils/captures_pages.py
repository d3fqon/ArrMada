#!/usr/bin/env python3
"""Captures des pages d'ArrMada pour les manuels : accueil, page Administration, Aide rapide, page Réglages (vue
générale et rubrique VPN). En français, nom du navire et adresse IP remplacés (jollyroger01, 192.168.1.10), mot de passe
jamais affiché (le bandeau le masque déjà ; la page Réglages ne renvoie jamais un secret).

Usage (root, sur le serveur) : python3 -I captures_pages.py DOSSIER_IMAGES [accueil accueil-en administration aide reglages reglages-vpn]
La page Réglages est ouverte par son adresse de secours (port 8112, compte admin lu dans .env.generated).
"""
import base64, os, sys, time
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By

OUT = sys.argv[1]
NOM = os.uname().nodename                    # ex. jollyroger07
PW = ""
for l in open("/srv/containers/.env.generated", encoding="utf-8"):
    if l.startswith("AUTHENTIK_BOOTSTRAP_PASSWORD="): PW = l.split("=", 1)[1].strip().strip('"')
IP = os.popen("ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i==\"src\"){print $(i+1); exit}}'").read().strip()
NUM = NOM[-2:] if NOM[-2:].isdigit() else "07"

o = webdriver.ChromeOptions(); o.binary_location = "/usr/bin/chromium"
for a in ["--headless=new", "--no-sandbox", "--disable-gpu", "--lang=fr-FR", "--force-device-scale-factor=1", "--hide-scrollbars",
          f"--host-resolver-rules=MAP {NOM}.local 127.0.0.1, MAP *.{NOM}.home 127.0.0.1"]:
    o.add_argument(a)
o.add_experimental_option("prefs", {"intl.accept_languages": "fr-FR,fr"})
d = webdriver.Chrome(service=Service("/usr/bin/chromedriver"), options=o)
ANON = r"""
const rep = [[/Jolly Roger %s/g, 'Jolly Roger 01'], [/%s/g, 'jollyroger01'], [/%s\b/g, '192.168.1.10']];
const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT); let n;
while (n = w.nextNode()) { let t = n.nodeValue; for (const [a, b] of rep) t = t.replace(a, b); if (t !== n.nodeValue) n.nodeValue = t; }
for (const i of document.querySelectorAll('input')) for (const [a, b] of rep) i.value = i.value.replace(a, b);
// Toute autre adresse IP (sortie du VPN, box…) : adresse de documentation
const ip = /\b(?!192\.168\.1\.10\b)\d{1,3}(\.\d{1,3}){3}\b/g, w2 = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
while (n = w2.nextNode()) if (ip.test(n.nodeValue)) { ip.lastIndex = 0; n.nodeValue = n.nodeValue.replace(ip, '203.0.113.25'); }
// Identifiants saisis sur la page Réglages (VPN, RuTracker, NAS…) : valeurs d'exemple, jamais les vrais
for (const r of document.querySelectorAll('.opt[data-cle]')) {
  const c = r.dataset.cle, i = r.querySelector('input[type=text]');
  if (i && i.value && /(_USER|UTILISATEUR|_KEY|AUTHKEY)$/.test(c)) i.value = c === 'VPN_USER' ? 'p1234567' : c.endsWith('KEY') ? '••••••••' : 'arrmada';
}
""" % (NUM, NOM, IP.replace(".", r"\."))


def vue(w, h):
    d.execute_cdp_cmd("Emulation.setDeviceMetricsOverride", {"width": w, "height": h, "deviceScaleFactor": 1, "mobile": False})


def shot(nom, attente=3):
    time.sleep(attente); d.execute_script(ANON); time.sleep(0.3)
    d.save_screenshot(os.path.join(OUT, nom)); print("ok", nom)


def homer(page, langue="fr"):
    d.get(f"http://{NOM}.local/"); d.add_cookie({"name": "arrmada_lang", "value": langue, "path": "/"})
    d.get(f"http://{NOM}.local/{page}"); time.sleep(5)


def accueil():
    vue(1170, 787); homer("")
    shot("accueil.png")


def accueil_en():
    # Accueil en anglais, pour la page principale du dépôt (README.md, en anglais)
    vue(1170, 787); homer("", "en")
    shot("accueil-en.png")


def administration():
    vue(1440, 557); homer("#admin")
    shot("administration.png")


def aide():
    vue(1170, 880); homer("#aide")
    shot("aide.png")


def reglages_ouvrir():
    d.execute_cdp_cmd("Network.enable", {})
    d.execute_cdp_cmd("Network.setExtraHTTPHeaders", {"headers": {"Authorization": "Basic " + base64.b64encode(f"admin:{PW}".encode()).decode()}})
    d.get(f"http://{IP}:8112/"); d.execute_script("localStorage.setItem('reglages-mode', 'auto')")
    d.add_cookie({"name": "arrmada_lang", "value": "fr", "path": "/"}); d.refresh(); time.sleep(4)


def reglages():
    # Mode Automatique, rubrique « Films et séries » ouverte : les valeurs réglées par le script, en gris sous les options
    vue(1000, 737); reglages_ouvrir()
    g = d.find_element(By.CSS_SELECTOR, 'details.grp[data-groupe="Films et séries"]')
    d.execute_script("arguments[0].open = true; arguments[0].scrollIntoView({block: 'start'}); scrollBy(0, -12)", g)
    shot("reglages.png", 1)


def reglages_vpn():
    vue(1000, 737); reglages_ouvrir()
    g = d.find_element(By.CSS_SELECTOR, 'details.grp[data-groupe="VPN des téléchargements"]')
    d.execute_script("arguments[0].open = true; arguments[0].scrollIntoView({block: 'start'}); scrollBy(0, -12)", g)
    shot("reglages-vpn.png", 1)


PAGES = {"accueil": accueil, "accueil-en": accueil_en, "administration": administration, "aide": aide, "reglages": reglages, "reglages-vpn": reglages_vpn}
for nom in sys.argv[2:] or PAGES:
    try: PAGES[nom]()
    except Exception as e: print("ECHEC", nom, type(e).__name__, str(e)[:200])
d.quit()

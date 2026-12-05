import time, sys, os
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
from selenium.webdriver.common.action_chains import ActionChains
from selenium.webdriver.support.ui import WebDriverWait as W
from selenium.webdriver.support import expected_conditions as EC
NOM = os.uname().nodename                    # nom du navire, remplacé à l'image par jollyroger01
NUM = NOM[-2:] if NOM[-2:].isdigit() else "07"
IP = os.popen("ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i==\"src\"){print $(i+1); exit}}'").read().strip()
OUT=sys.argv[1]
o = webdriver.ChromeOptions(); o.binary_location = "/usr/bin/chromium"
for a in ["--headless=new","--no-sandbox","--lang=fr-FR","--hide-scrollbars","--force-device-scale-factor=1",f"--host-resolver-rules=MAP *.{NOM}.home 127.0.0.1"]: o.add_argument(a)
o.add_experimental_option("prefs", {"intl.accept_languages": "fr-FR,fr"})
o.set_capability("goog:loggingPrefs", {"browser": "ALL"})
d = webdriver.Chrome(service=Service("/usr/bin/chromedriver"), options=o)
d.execute_cdp_cmd("Emulation.setDeviceMetricsOverride", {"width": 1050, "height": 640, "deviceScaleFactor": 1, "mobile": False})
ANON = r"""const rep=[[/Jolly Roger @NUM@/g,'Jolly Roger 01'],[/@NOM@/g,'jollyroger01'],[/@IPRE@\b/g,'192.168.1.10']];
const w=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);let n;while(n=w.nextNode()){let t=n.nodeValue;for(const[a,b]of rep)t=t.replace(a,b);if(t!==n.nodeValue)n.nodeValue=t;}""".replace("@NUM@", NUM).replace("@NOM@", NOM).replace("@IPRE@", IP.replace(".", r"\."))
def etat(nom):
    r = d.execute_script("const a=document.getElementById('arrmada-pavillon'); return a? getComputedStyle(a).display+' href='+a.getAttribute('href') : 'ABSENT'")
    csp=[l['message'][:140] for l in d.get_log('browser') if 'Content Security Policy' in l['message']]
    print(nom, r, 'CSP:', csp[:2])
def shot(nom): d.execute_script(ANON); time.sleep(0.3); d.save_screenshot(os.path.join(OUT,nom)); print("ok", nom)
if "seul-jf" not in sys.argv:
  pass
# 1. Navidrome par le port de secours (pas d'Authentik), avec la souris sur la languette
d.get(f"http://{IP}:8102/app/#/login"); time.sleep(4)
d.find_element(By.NAME,"username").send_keys("profil1"); p=d.find_element(By.NAME,"password"); p.send_keys("profil1"); p.send_keys(Keys.ENTER)
time.sleep(4); d.refresh(); time.sleep(3); d.get(f"http://{IP}:8102/app/#/album/all?sort=random"); time.sleep(5)
etat("navidrome-secours")
ActionChains(d).move_to_element(d.find_element(By.ID,"arrmada-pavillon")).perform(); time.sleep(0.6)
shot("bouton-accueil.png")
# 2. Jellyfin par son adresse habituelle : menu latéral
d.get(f"http://jellyfin.{NOM}.home/web/#/login.html"); time.sleep(5)
etat("jellyfin")
W(d,40).until(EC.element_to_be_clickable((By.CSS_SELECTOR, ".cardBox, button.card"))).click()
pw=W(d,40).until(EC.visibility_of_element_located((By.ID,"txtManualPassword"))); pw.submit(); time.sleep(6)
d.get(f"http://jellyfin.{NOM}.home/web/#/home.html"); time.sleep(6)
d.find_element(By.CSS_SELECTOR, ".mainDrawerButton").click(); time.sleep(1.5)
print("menu:", [e.text for e in d.find_elements(By.CSS_SELECTOR, ".navMenuOption") if e.text][:12])
shot("jellyfin-menu-accueil.png")
d.quit()

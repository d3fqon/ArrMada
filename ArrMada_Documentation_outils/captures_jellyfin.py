import time, sys, os
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait as W
from selenium.webdriver.support import expected_conditions as EC
NOM = os.uname().nodename                    # nom du navire, remplacé à l'image par jollyroger01
NUM = NOM[-2:] if NOM[-2:].isdigit() else "07"
IP = os.popen("ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i==\"src\"){print $(i+1); exit}}'").read().strip()
OUT = sys.argv[1]; MATRIX = sys.argv[2]
BASE = f"http://jellyfin.{NOM}.home"
o = webdriver.ChromeOptions(); o.binary_location = "/usr/bin/chromium"
for a in ["--headless=new", "--no-sandbox", "--disable-gpu", "--lang=fr-FR", "--force-device-scale-factor=1",
          f"--host-resolver-rules=MAP *.{NOM}.home 127.0.0.1", "--hide-scrollbars"]:
    o.add_argument(a)
o.add_experimental_option("prefs", {"intl.accept_languages": "fr-FR,fr"})
d = webdriver.Chrome(service=Service("/usr/bin/chromedriver"), options=o)
def vue(w, h):
    d.execute_cdp_cmd("Emulation.setDeviceMetricsOverride", {"width": w, "height": h, "deviceScaleFactor": 1, "mobile": False})
ANON = r"""
const rep=[[/Jolly Roger @NUM@/g,'Jolly Roger 01'],[/@NOM@/g,'jollyroger01'],[/@IPRE@\b/g,'192.168.1.10']];
const w=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);let n;
while(n=w.nextNode()){let t=n.nodeValue;for(const[a,b]of rep)t=t.replace(a,b);if(t!==n.nodeValue)n.nodeValue=t;}
document.querySelectorAll('input').forEach(i=>{for(const[a,b]of rep)i.value=i.value.replace(a,b)});
document.title=document.title.replace(/07/,'01');
""".replace("@NUM@", NUM).replace("@NOM@", NOM).replace("@IPRE@", IP.replace(".", r"\."))
def shot(nom, attente=2.5):
    time.sleep(attente); d.execute_script(ANON); time.sleep(0.3)
    d.save_screenshot(os.path.join(OUT, nom)); print("ok", nom)
w = W(d, 40)
vue(900, 700); d.get(BASE + "/web/#/login.html")
tuile = w.until(EC.element_to_be_clickable((By.CSS_SELECTOR, ".cardBox, button.card")))
shot("jellyfin-profils.png", 4)
tuile.click()
pw = w.until(EC.visibility_of_element_located((By.ID, "txtManualPassword")))
vue(880, 540)
cb = d.find_element(By.CSS_SELECTOR, ".chkRememberLogin")
if not cb.is_selected(): d.execute_script("arguments[0].click()", cb)
pw.click()
shot("jellyfin-mot-de-passe-vide.png", 1.5)
pw.submit()
try:
    W(d,40).until(lambda x: "home" in x.current_url)
except Exception:
    d.save_screenshot(os.path.join(OUT,"debug.png")); print("URL", d.current_url); raise
time.sleep(3); vue(1050, 640); d.get(BASE + "/web/#/home.html")
W(d,40).until(lambda x: x.execute_script("return [...document.querySelectorAll('.homeSectionsContainer .card')].filter(c=>c.offsetParent).length")>3)
shot("jellyfin-accueil.png", 5)
vue(1050, 700); d.get(BASE + "/web/#/details?id=" + MATRIX)
w.until(EC.visibility_of_element_located((By.CSS_SELECTOR, "select.selectAudio")))
time.sleep(4)
print("audio choisi :", d.execute_script("const s=document.querySelector('select.selectAudio');return s.options[s.selectedIndex].text"))
shot("jellyfin-film-audio.png", 1)
d.quit()

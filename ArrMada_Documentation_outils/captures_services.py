import time, sys, os, base64
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys
NOM = os.uname().nodename                    # nom du navire, remplacé à l'image par jollyroger01
NUM = NOM[-2:] if NOM[-2:].isdigit() else "07"
IP = os.popen("ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<NF;i++) if($i==\"src\"){print $(i+1); exit}}'").read().strip()
OUT = sys.argv[1]
PW = ""
for l in open("/srv/containers/.env.generated"):
    if l.startswith("AUTHENTIK_BOOTSTRAP_PASSWORD="): PW = l.split("=",1)[1].strip().strip('"')
o = webdriver.ChromeOptions(); o.binary_location = "/usr/bin/chromium"
for a in ["--headless=new","--no-sandbox","--disable-gpu","--lang=fr-FR","--force-device-scale-factor=1","--hide-scrollbars",
          f"--host-resolver-rules=MAP *.{NOM}.home 127.0.0.1"]:
    o.add_argument(a)
o.add_experimental_option("prefs", {"intl.accept_languages": "fr-FR,fr"})
d = webdriver.Chrome(service=Service("/usr/bin/chromedriver"), options=o)
def vue(w, h): d.execute_cdp_cmd("Emulation.setDeviceMetricsOverride", {"width": w, "height": h, "deviceScaleFactor": 1, "mobile": False})
ANON = r"""
const rep=[[/Jolly Roger @NUM@/g,'Jolly Roger 01'],[/@NOM@/g,'jollyroger01'],[/@IPRE@\b/g,'192.168.1.10']];
const w=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);let n;
while(n=w.nextNode()){let t=n.nodeValue;for(const[a,b]of rep)t=t.replace(a,b);if(t!==n.nodeValue)n.nodeValue=t;}
""".replace("@NUM@", NUM).replace("@NOM@", NOM).replace("@IPRE@", IP.replace(".", r"\."))
def shot(nom, attente=3):
    time.sleep(attente); d.execute_script(ANON); time.sleep(0.3); d.save_screenshot(os.path.join(OUT, nom)); print("ok", nom, d.current_url.replace(IP,"IP"))
def etape(f):
    try: f()
    except Exception as e: print("ECHEC", f.__name__, type(e).__name__, str(e)[:200])
quoi = sys.argv[2:] or ["navidrome","invidious","calibre","bindery"]
def navidrome():
    vue(1050, 640); d.get(f"http://{IP}:8102/app/#/login"); time.sleep(3)
    d.find_element(By.NAME, "username").send_keys("profil1"); p = d.find_element(By.NAME, "password"); p.send_keys("profil1"); p.send_keys(Keys.ENTER)
    time.sleep(4); d.refresh(); time.sleep(4); d.get(f"http://{IP}:8102/app/#/album/all?sort=random"); shot("navidrome-albums.png", 6)
    d.get(f"http://{IP}:8102/app/#/radio"); shot("navidrome-radios.png", 5)
def invidious():
    vue(1050, 640); d.get(f"http://{IP}:8104/feed/popular"); shot("invidious.png", 5)
def calibre():
    vue(1050, 640); d.get(f"http://{IP}:8103/login"); time.sleep(3)
    d.find_element(By.ID, "username").send_keys("admin"); p = d.find_element(By.ID, "password"); p.send_keys(PW); p.send_keys(Keys.ENTER)
    time.sleep(3); d.get(f"http://{IP}:8103/"); shot("calibreweb.png", 4)
def bindery():
    vue(1050, 640)
    d.execute_cdp_cmd("Network.enable", {})
    d.execute_cdp_cmd("Network.setExtraHTTPHeaders", {"headers": {"Authorization": "Basic " + base64.b64encode(f"admin:{PW}".encode()).decode()}})
    d.get(f"http://{IP}:8110/"); time.sleep(8); print("bindery:", d.find_element(By.TAG_NAME,"body").text[:200].replace(chr(10)," | ")); shot("bindery.png", 1)
for q in quoi: etape(globals()[q])
d.quit()

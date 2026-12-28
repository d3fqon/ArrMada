#!/usr/bin/env python3
"""Captures où l'on voit des œuvres (Le Pont, Jellyfin, Seerr, Navidrome, Invidious, Bindery) : les vraies applis, mais
avec les parodies de la démo (demo/parodies.json) à la place des affiches, titres, résumés, pochettes et portraits, pour
ne publier aucune image protégée. Le nom du navire et ses adresses sont remplacés aussi.

Usage : ARRMADA_MDP=… python3 -I captures_parodies.py DOSSIER_IMAGES [ADRESSE_DU_NAVIRE] [pont jellyfin navidrome seerr invidious bindery]
ADRESSE_DU_NAVIRE : défaut, cette machine. ARRMADA_MDP : mot de passe admin ; défaut, lu dans .env.generated.
Le Pont est pris sur sa démo (pont/demo/pont-demo.html), une image par langue.
"""
import base64, http.cookiejar, http.server, io, json, os, re, sys, threading, time, urllib.request
from functools import partial
from PIL import Image
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.common.action_chains import ActionChains
from selenium.webdriver.common.by import By
from selenium.webdriver.common.keys import Keys

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = sys.argv[1]
reste = sys.argv[2:]
IP = reste.pop(0) if reste and re.fullmatch(r"[\d.]+", reste[0]) else os.popen("hostname -I").read().split()[0]
PW = os.environ.get("ARRMADA_MDP", "")
if not PW and os.access("/srv/containers/.env.generated", os.R_OK):
    for l in open("/srv/containers/.env.generated", encoding="utf-8"):
        if l.startswith("AUTHENTIK_BOOTSTRAP_PASSWORD="): PW = l.split("=", 1)[1].strip().strip('"')
P = json.load(open(os.path.join(RACINE, "demo/parodies.json"), encoding="utf-8"))
FILMS = {x["id"]: x for x in P["films"] + P["series"]}


def uri(chemin):
    t = "webp" if chemin.endswith("webp") else "jpeg"
    return f"data:image/{t};base64," + base64.b64encode(open(os.path.join(RACINE, chemin), "rb").read()).decode()


def fiche(i):
    x = FILMS[i]
    return {"titre": x["titre"]["fr"], "titre_en": x["titre"]["en"], "annee": str(x["annee"]), "note": x["note"], "resume": x["resume"]["fr"], "genre": x["genre"]["fr"],
            "affiche": uri("demo/" + x["image"]), "fond": uri("demo/" + x["fond"])}


def mosaique():
    """Fond des pages de connexion de Jellyfin : les affiches des parodies, inclinées et assombries comme les siennes."""
    v = [Image.open(os.path.join(RACINE, "demo", x["image"])).convert("RGB").resize((200, 300)) for x in FILMS.values()]
    g = Image.new("RGB", (200 * 12, 300 * 8))
    for n in range(96): g.paste(v[(n * 7 + n // 12) % len(v)], ((n % 12) * 200, (n // 12) * 300))
    g = g.rotate(12, resample=Image.BICUBIC).crop((300, 500, 2100, 1900))
    g = Image.blend(g, Image.new("RGB", g.size), .72); b = io.BytesIO(); g.save(b, "JPEG", quality=80)
    return "data:image/jpeg;base64," + base64.b64encode(b.getvalue()).decode()


o = webdriver.ChromeOptions(); o.binary_location = "/usr/bin/chromium"
for a in ("--headless=new", "--no-sandbox", "--disable-gpu", "--lang=fr-FR", "--force-device-scale-factor=1", "--hide-scrollbars"): o.add_argument(a)
o.add_experimental_option("prefs", {"intl.accept_languages": "fr-FR,fr"})
d = webdriver.Chrome(service=Service("/usr/bin/chromedriver"), options=o)
d.execute_cdp_cmd("Network.enable", {})
ANON = r"""
const rep = [[/Black Pearl|Executor|Jolly Roger \d+/g, 'Jolly Roger 01'], [/\bblackpearl|\bexecutor/g, 'jollyroger01'], [/\b(?!192\.168\.1\.10\b)\d{1,3}(\.\d{1,3}){3}\b/g, '192.168.1.10']];
const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT); let n;
while (n = w.nextNode()) { if (/SCRIPT|STYLE/.test(n.parentNode.tagName)) continue; let t = n.nodeValue; for (const [a, b] of rep) t = t.replace(a, b); if (t !== n.nodeValue) n.nodeValue = t; }
"""
# Contrôle : plus aucune image visible qui ne vienne ni des parodies (data:), ni des dessins de l'appli elle-même
CONTROLE = r"""
return [...document.querySelectorAll('*')].filter(e => { const r = e.getBoundingClientRect(); return r.width > 44 && r.height > 44 && r.top < innerHeight && r.bottom > 0 && r.left < innerWidth && r.right > 0 && getComputedStyle(e).visibility !== 'hidden'; })
  .map(e => e.tagName === 'IMG' ? e.currentSrc || e.src : (getComputedStyle(e).backgroundImage.match(/url\("(.*?)"\)/) || [])[1]).filter(u => u && !u.startsWith('data:') && !/\.svg|android-icon|logo|favicon|demo\/affiches\//i.test(u)).map(u => u.slice(0, 120));
"""


def vue(w, h): d.execute_cdp_cmd("Emulation.setDeviceMetricsOverride", {"width": w, "height": h, "deviceScaleFactor": 1, "mobile": False})


def shot(nom, js="", *args, attente=.8):
    if js: d.execute_script(js, *args)
    d.execute_script(ANON); time.sleep(attente)
    r = d.execute_script(CONTROLE)
    d.save_screenshot(os.path.join(OUT, nom)); print("ok" if not r else f"IMAGES D'ORIGINE RESTANTES {r}", nom)


def pont():
    s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), partial(type("M", (http.server.SimpleHTTPRequestHandler,), {"log_message": lambda *a: None}), directory=RACINE))
    threading.Thread(target=s.serve_forever, daemon=True).start()
    u = f"http://127.0.0.1:{s.server_port}/pont/demo/pont-demo.html"; vue(1366, 860)
    for l in ("fr", "en", "de", "es", "it", "pt-BR"):
        d.get(u); d.execute_script("localStorage.setItem('pont_lang', arguments[0]); localStorage.setItem('pont_theme', 'sombre')", l)
        d.get("about:blank"); d.get(u + "#/accueil"); time.sleep(3)   # page rechargée en entier : sinon la langue d'avant reste affichée
        assert d.execute_script("return document.documentElement.lang || localStorage.getItem('pont_lang')").lower().startswith(l[:2].lower())
        shot("le-pont.png" if l == "fr" else f"le-pont-{l}.png", """
          const g = [...document.querySelectorAll('img')].find(x => /cosmos-laundromat/.test(x.src)); if (g) { g.src = arguments[0]; g.srcset = ''; }
        """, uri("demo/" + FILMS["dunette"]["image" if l == "fr" else "image_en"]))


def jellyfin():
    b = f"http://{IP}:8096/web/#"; fond = mosaique()
    splash = "document.querySelectorAll('.backdropImage').forEach(e => { e.style.backgroundImage = `url(${arguments[0]})`; e.style.backgroundSize = 'cover'; });"
    vue(900, 700); d.get(b + "/login.html"); time.sleep(7)
    une = splash + "const c = [...document.querySelectorAll('.cardBox')]; c.slice(1).forEach(e => (e.closest('.card') || e).remove()); document.querySelectorAll('.card .cardImageContainer').forEach(e => { if (/Primary/.test(e.style.backgroundImage)) e.style.backgroundImage = `url(${arguments[1]})`; });"
    shot("jellyfin-profils.png", une, fond, uri("ArrMada_Documentation_images/logo.svg").replace("image/jpeg", "image/svg+xml"))
    d.find_element(By.CSS_SELECTOR, ".cardBox").click(); time.sleep(2); vue(880, 540)
    pw = d.find_element(By.ID, "txtManualPassword"); cb = d.find_element(By.CSS_SELECTOR, ".chkRememberLogin")
    if not cb.is_selected(): d.execute_script("arguments[0].click()", cb)
    pw.click(); shot("jellyfin-mot-de-passe-vide.png", splash, fond)
    pw.submit(); time.sleep(6); vue(1050, 592); d.get(b + "/home.html"); time.sleep(7)
    shot("jellyfin-accueil.png", """
      const [biblio, reprise, films] = arguments, vus = new Set();
      const img = (c, u) => { const a = c.querySelector('.cardImageContainer'); a.style.backgroundImage = `url(${u})`; c.querySelectorAll('canvas').forEach(x => x.remove()); return a; };
      const lignes = [...document.querySelectorAll('.homeSectionsContainer .verticalSection')].map(s => [...s.querySelectorAll('.card')]).filter(l => l.length);
      lignes[0].forEach(c => { const n = c.querySelector('.cardImageContainer').getAttribute('aria-label'); if (/libres/i.test(n)) return c.remove();
        const u = /film/i.test(n) ? biblio[0] : /s.rie/i.test(n) ? biblio[1] : null; if (!u) return;
        const a = img(c, u); a.innerHTML = `<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;background:#0008;color:#fff;font:700 38px Noto Sans,sans-serif">${/film/i.test(n) ? 'Films' : 'Séries'}</div>`; });
      const l2 = lignes[1], modele = l2[0].cloneNode(true); while (l2.length < reprise.length) { const c = modele.cloneNode(true); l2.at(-1).after(c); l2.push(c); }
      const texte = (c, a, b) => { const t = c.querySelectorAll('.cardText'); t[0].textContent = a; if (t[1]) t[1].textContent = b; };
      l2.forEach((c, i) => { const f = reprise[i]; if (!f) return c.remove(); img(c, f.fond); texte(c, f.titre, f.sous || f.annee);
        const p = c.querySelector('.itemProgressBarForeground'); if (p) p.style.width = [35, 62, 18, 80][i % 4] + '%'; });
      lignes.slice(2).flat().forEach((c, i) => { const f = films[i % films.length]; img(c, f.affiche); texte(c, f.titre, f.annee); });
    """, [fiche("jurassic-parking")["fond"], fiche("trone-fourchettes")["fond"]],
         [fiche("futon"), {**fiche("breaking-baguette"), "sous": "S1:E3 - Croûte que croûte"}, fiche("dunette"), fiche("reine-glacons")],
         [fiche(i) for i in ("etoiles-mer", "vengeurs-dimanche", "titanouille", "pottier", "dents-baignoire", "indiana-jaune")])
    # un film à plusieurs bandes son, dont la fiche devient celle de « La Matrice de Mamie »
    r = d.execute_async_script("""const f = arguments[0]; ApiClient.getItems(ApiClient.getCurrentUserId(), {Recursive: true, IncludeItemTypes: 'Movie', Limit: 400, Fields: 'MediaStreams'})
      .then(r => f(r.Items.map(i => [i.Id, (i.MediaStreams || []).filter(s => s.Type === 'Audio').length])))""")
    vue(1050, 700); d.get(b + "/details?id=" + max(r, key=lambda x: x[1])[0]); time.sleep(6)
    shot("jellyfin-film-audio.png", """
      const f = arguments[0], p = document.querySelector('#itemDetailPage:not(.hide)'), q = s => p.querySelector(s), met = (s, t) => { const e = q(s); if (e) e.textContent = t; };
      document.querySelectorAll('.backdropImage, .itemBackdrop').forEach(e => e.style.backgroundImage = `url(${f.fond})`);
      p.querySelectorAll('.detailImageContainer .cardImageContainer').forEach(e => { e.style.backgroundImage = `url(${f.affiche})`; }); p.querySelectorAll('canvas, .detailLogo').forEach(e => e.remove());
      p.querySelectorAll('.itemTags, .tagsGroup, .itemExternalLinks').forEach(e => e.remove());
      const equipe = ['Ginette Delapelote', 'Raymond Dutricot'], studios = ['Pelote Blanche Production'];
      p.querySelectorAll('.itemDetailsGroup .detailsGroupItem').forEach(g => { const noms = /studio/i.test(g.className + g.textContent.slice(0, 12)) ? studios : equipe, l = [...g.querySelectorAll('a')];
        if (/genre/i.test(g.className)) return; const z = g.children[1]; if (!z || !l[0]) return; const m = l[0].cloneNode(true); z.innerHTML = ''; noms.forEach((x, i) => { const a = m.cloneNode(true); a.textContent = x; if (i) z.append(', '); z.append(a); }); });
      met('.itemName', f.titre); met('.originalTitle', f.titre_en); met('.tagline', 'Suivez la pelote blanche.'); met('.overview', f.resume);
      const an = q('.itemMiscInfo-primary .mediaInfoItem, .itemMiscInfo .mediaInfoItem'); if (an) an.textContent = f.annee;
      const s = q('select.selectAudio'), vf = [...s.options].find(o => /fre|fran/i.test(o.text)); if (vf) s.value = vf.value;
    """, fiche("grandmatrice"))


CC = {"satie": ("Gnossiennes", "Erik Satie"), "faure": ("Requiem", "Gabriel Fauré"), "bach": ("Variations Goldberg", "Jean-Sébastien Bach"), "grieg": ("Peer Gynt", "Edvard Grieg"),
      "vivaldi": ("Les Quatre Saisons", "Antonio Vivaldi"), "ravel": ("Boléro", "Maurice Ravel")}   # portraits du domaine public (pont/demo/img/CREDITS.md)


def navidrome():
    albums = [[a["titre"], a["artiste"], uri("demo/" + a["image"])] for a in P["albums"]] + [[t, a, uri(f"pont/demo/img/{i}.jpg")] for i, (t, a) in CC.items()]
    vue(1050, 640); d.get(f"http://{IP}:8102/app/#/login"); time.sleep(4)
    d.find_element(By.NAME, "username").send_keys("profil1"); p = d.find_element(By.NAME, "password"); p.send_keys("profil1"); p.send_keys(Keys.ENTER)
    time.sleep(4); d.refresh(); time.sleep(3); d.get(f"http://{IP}:8102/app/#/album/all?sort=random"); time.sleep(6)
    js = """
      const [al, k] = arguments; document.querySelectorAll('.MuiGridListTile-root').forEach((t, i) => { const a = al[(i + k) % al.length]; if (i >= al.length) return t.remove();
        const g = t.querySelector('img'); g.src = a[2]; g.style.objectFit = 'cover'; g.alt = g.title = a[0];
        // deux lignes sous la pochette : on ne touche qu'aux textes, le style de l'appli reste
        const w = document.createTreeWalker(t, NodeFilter.SHOW_TEXT), l = []; let n; while (n = w.nextNode()) if (n.nodeValue.trim()) l.push(n); l.forEach((x, j) => x.nodeValue = a[j] && j < 2 ? a[j] : ''); });"""
    shot("navidrome-albums.png", js, albums, 0)
    m = d.find_elements(By.ID, "arrmada-pavillon")
    if m: ActionChains(d).move_to_element(m[0]).perform()
    else: print("ATTENTION : languette au pavillon absente")
    shot("bouton-accueil.png", js, albums, 6)


def seerr():
    jar = http.cookiejar.CookieJar(); op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))
    op.open(urllib.request.Request(f"http://{IP}:8105/api/v1/auth/jellyfin", json.dumps({"username": "admin", "password": PW}).encode(), {"Content-Type": "application/json"}), timeout=30)
    vue(1400, 760); d.get(f"http://{IP}:8105/login")
    for c in jar: d.add_cookie({"name": c.name, "value": c.value, "path": "/"})
    d.get(f"http://{IP}:8105/"); time.sleep(9)
    ids = list(FILMS)
    shot("seerr-decouvrir.png", """
      const [f, qui, s] = arguments; const rq = [...document.querySelectorAll('[data-testid=request-card]')];
      const pos = (c, u) => { c.src = u; c.srcset = ''; };
      rq.forEach((c, i) => { const serie = /Saison/.test(c.textContent), x = serie ? s[i % s.length] : f[(i + 16) % f.length], im = [...c.querySelectorAll('img')].filter(g => /tmdb/.test(g.src)); im.forEach(g => pos(g, g.closest('.absolute') ? x.fond : x.affiche));
        const t = c.querySelector('[data-testid=request-card-title]'); t.children[0].textContent = x.annee; t.children[1].textContent = x.titre;
        const u = c.querySelector('a[href^="/users/"] .truncate'); if (u) u.textContent = qui[i % qui.length]; });
      [...document.querySelectorAll('img')].filter(g => /tmdb/.test(g.src)).forEach((g, i) => pos(g, f[i % f.length].affiche));
    """, [fiche(i) for i in ids], ["Camille", "Jack", "Anne"], [fiche(x["id"]) for x in P["series"]], attente=1.5)
    vue(1400, 700); d.get(f"http://{IP}:8105/movie/10331"); time.sleep(6)   # un film quelconque : toute sa fiche est réécrite
    shot("seerr-film.png", """
      const [f, g2] = arguments, p = document.querySelector('.media-page'), q = s => p.querySelector(s);
      const im = [...p.querySelectorAll('img')].filter(g => /tmdb/.test(g.src)); im.forEach(g => { g.srcset = ''; g.src = g.closest('.media-poster') ? f.affiche : g.closest('.media-page-bg-image') ? f.fond : g2.fond; });
      const h = q('h1'); h.innerHTML = ''; h.append(f.titre + ' '); const s = document.createElement('span'); s.className = 'media-year'; s.textContent = `(${f.annee})`; h.append(s);
      const at = q('.media-attributes'); const li = at.querySelectorAll('a'); li.forEach((a, i) => a.textContent = ['Action', 'Comédie'][i] || ''); 
      q('.tagline').textContent = 'Vous allez prendre votre pied.'; q('.media-overview-left p').textContent = f.resume.replace(' Vous allez prendre votre pied.', '').replace(/ ([?!])/g, '\\u00a0$1');
      const noms = ['Colette Duplumage', 'Gaspard Lergot', 'Colette Duplumage', 'Honoré Coquelet', 'Aimé Lomelette', 'Gaspard Lergot']; p.querySelectorAll('.crew-name').forEach((a, i) => a.textContent = noms[i % noms.length]);
      const saga = [...p.querySelectorAll('.media-overview-right a')].find(a => a.querySelector('img')); if (saga) { const w = document.createTreeWalker(saga, NodeFilter.SHOW_TEXT); let n; while (n = w.nextNode()) if (/saga|collection|mort|dead/i.test(n.nodeValue)) n.nodeValue = 'La Saga du Poulailler'; }
      p.querySelectorAll('.media-fact').forEach(x => { const l = x.children[0]?.textContent || '', v = x.children[1]; if (!v) return;
        if (/titre original|original title/i.test(l)) v.textContent = f.titre_en; if (/date/i.test(l)) v.textContent = '10 février 2016'; if (/studio/i.test(l)) v.textContent = 'Cocorico Pictures'; });
    """, fiche("deadpoule"), fiche("deadpoule"), attente=1.5)


VIDEOS = [("La potion qui fait des bulles (sans rien brûler)", "Le Labo du Mardi", "top-gourde"), ("On a traversé le bassin en pédalo", "Cap sur la Mare", "titanouille"), ("Concert de triangle, intégrale", "Orchestre de Poche", "napception"),
          ("Tailler un dinosaure dans une haie", "Jardin Jurassique", "jurassic-parking"), ("Pourquoi les étoiles de mer ne votent pas", "Science & Marée", "etoiles-mer"), ("Réussir ses oignons frits à tous les coups", "La Friteuse d'Or", "anneaux-oignon"),
          ("Visite guidée d'un château de beurre", "Moyen Âge Facile", "kaamelotte"), ("Restaurer un canapé des années 80", "Atelier Futon", "futon")]


def invidious():
    vue(1050, 640); d.get(f"http://{IP}:8104/feed/popular"); time.sleep(4)
    shot("invidious.png", """
      const v = arguments[0]; [...document.querySelectorAll('.pure-u-1.pure-u-md-1-4')].filter(c => c.querySelector('img.thumbnail')).forEach((c, i) => { const x = v[i]; if (!x) return c.remove();
        c.querySelector('img.thumbnail').src = x[2]; c.querySelector('img.thumbnail').style.cssText = 'aspect-ratio:16/9;object-fit:cover'; c.querySelector('.video-card-row p').textContent = x[0]; c.querySelector('.channel-name').textContent = x[1]; });
    """, [[t, c, fiche(i)["fond"]] for t, c, i in VIDEOS])


def bindery():
    auteurs = [["Jules Verne", "vingt-mille", "Embarque ses lecteurs sous la mer, dans les airs et au centre de la Terre."], ["Alexandre Dumas", "trois-mousquetaires", "Ses mousquetaires étaient trois, donc quatre."],
               ["Victor Hugo", "misérables", "A donné un nom à Cosette, à Gavroche et à beaucoup d'avenues."], ["Gustave Flaubert", "", "Cherchait le mot juste, et le trouvait."],
               ["Émile Zola", "", "Vingt romans pour raconter une seule famille."], ["Gaston Leroux", "", "Chambres closes et fantômes d'opéra."]]
    livres = {x["id"]: uri("demo/" + x["image"]) for x in P["livres"]}
    vue(1050, 640); d.execute_cdp_cmd("Network.setExtraHTTPHeaders", {"headers": {"Authorization": "Basic " + base64.b64encode(f"admin:{PW}".encode()).decode()}})
    d.get(f"http://{IP}:8110/"); time.sleep(7)
    shot("bindery.png", """
      const a = arguments[0]; document.querySelectorAll('[data-testid=author-card]').forEach((c, i) => { const x = a[i]; if (!x) return c.remove();
        c.querySelector('h3').textContent = x[0]; const l = c.querySelector('a.flex'), r = l.firstElementChild;
        if (x[1]) { const g = document.createElement('img'); g.src = x[1]; g.className = 'w-16 h-16 rounded-full object-cover flex-shrink-0'; r.replaceWith(g); }
        else { const v = document.createElement('div'); v.className = 'w-16 h-16 rounded-full bg-slate-200 dark:bg-zinc-800 flex items-center justify-center flex-shrink-0 text-xl font-bold text-fg-muted'; v.textContent = x[0][0]; r.replaceWith(v); }
        const p = c.querySelector('h3').parentElement; [...p.children].slice(1).forEach(e => e.remove()); const t = document.createElement('p'); t.className = 'text-xs text-fg-muted mt-1 line-clamp-2'; t.textContent = x[2]; p.append(t); });
      const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT); let n; while (n = w.nextNode()) if (/^\\s*\\d+ (authors|auteurs)/i.test(n.nodeValue)) n.nodeValue = n.nodeValue.replace(/\\d+/, a.length);
    """, [[n, livres.get(i, ""), t] for n, i, t in auteurs])


echecs = 0
for f in reste or ["pont", "jellyfin", "navidrome", "seerr", "invidious", "bindery"]:
    try: globals()[f]()
    except Exception as e: echecs += 1; print("ECHEC", f, type(e).__name__, str(e)[:300])
d.quit()
sys.exit(1 if echecs else 0)

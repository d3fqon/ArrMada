# Interface web de la commande « appareils » (Projet_ArrMada_deploy-stack.sh). Aucun droit sur la machine : elle lit etat.json et
# dépose des demandes que le serveur revérifie avant de toucher au pare-feu (appareils traiter, déclenché par systemd).
import base64, hashlib, html, json, os, re, secrets, signal, sys, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

DATA = "/data"
TOKEN = os.environ["APPAREILS_TOKEN"]          # ajouté par Traefik : prouve que la requête est passée par Authentik
ADMIN_GROUP = os.environ.get("ADMIN_GROUP", "authentik Admins")
PAGE = open(os.path.join(os.path.dirname(__file__), "index.html"), "rb").read()
MAC = re.compile(r"^([0-9a-f]{2}:){5}[0-9a-f]{2}$")


def favicon(k):
    # Interrupteur dessiné à l'étape k (0 = off, gris, bouton à gauche ; 6 = on, vert, bouton à droite)
    t = k / 6
    def mix(a, b):
        return "#" + "".join(f"{round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t):02x}" for i in (1, 3, 5))
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">'
            f'<rect x="0" y="5" width="32" height="22" rx="11" fill="{mix("#8b93a1", "#16a34a")}"/>'
            f'<circle cx="{11 + 10 * t:.1f}" cy="16" r="8" fill="#fff"/></svg>').encode()


ICONES = {f"/favicon/{k}.svg": favicon(k) for k in range(7)}
# Page « Réglages » (même conteneur, reconnue à son adresse reglages.<domaine>) : icône = curseurs de table de mixage
ICONES["/favicon-reglages.svg"] = (b'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32"><rect width="32" height="32" rx="7" fill="#2563eb"/>'
    b'<g stroke="#fff" stroke-width="2.4" stroke-linecap="round"><path d="M9 7v18M16 7v18M23 7v18"/></g>'
    b'<g fill="#2563eb" stroke="#fff" stroke-width="2.4"><circle cx="9" cy="20" r="3.2"/><circle cx="16" cy="11" r="3.2"/><circle cx="23" cy="17" r="3.2"/></g></svg>')
REGL = "/reglages"
AVATARS = os.path.join(os.path.dirname(__file__), "avatars")
LOGOS = os.path.join(os.path.dirname(__file__), "logos")   # icônes des applis (onglet Santé), posées par le script
RE_LOGO = re.compile(r"^/logos/([a-z0-9-]{1,40}\.(?:svg|webp))$")
RE_AVATAR = re.compile(r"^/(?:avatars/([a-z0-9-]{1,40}\.svg|catalogue\.json|galerie\.js)|avatar-membre/([a-z0-9][a-z0-9._-]{0,31}))$")
RE_B64 = re.compile(r"^[A-Za-z0-9+/]+={0,2}$")
PAGE_REGLAGES = open(os.path.join(os.path.dirname(__file__), "reglages.html"), "rb").read()
# Vignettes des thèmes de la page de connexion (apercu/<thème>.webp), lues une fois : absentes = pas d'aperçu
APERCUS = {}
_d = os.path.join(os.path.dirname(__file__), "themes")
for _f in (os.listdir(_d) if os.path.isdir(_d) else []):
    if re.fullmatch(r"[a-z]{2,20}\.webp", _f):
        APERCUS["/apercu/" + _f] = open(os.path.join(_d, _f), "rb").read()


def lire(chemin, defaut):
    try:
        return json.load(open(chemin, encoding="utf-8"))
    except (OSError, ValueError):
        return defaut
ACTIONS = {"autorise", "bloque", "nommer", "oublier"}


# ============ Mot de passe oublié (reglages.<domaine>/oubli) : SANS Authentik, par définition ============
# La page de connexion (lien « Mot de passe oublié ? » d'Authentik) mène ici. Un bouton dépose une demande ; l'hôte
# (arrmada-password link, root) limite les envois, tire un jeton et envoie le lien aux téléphones abonnés aux
# alertes et par e-mail au capitaine. Le jeton n'est rangé ici que sous forme d'empreinte (SHA-256), avec le mot de
# passe, pour 15 minutes et une seule ouverture. Traefik ne laisse passer que /oubli sans Authentik.
OUBLI = os.path.join(REGL, "oubli")
JETON = re.compile(r"^/oubli/([A-Za-z0-9_-]{43})$")
OUBLI_TXT = {
    "fr": {"titre": "Mot de passe oublié", "intro": "Le mot de passe d'administration (compte <b>admin</b>) est le même partout. "
           "Le bouton ci-dessous envoie au capitaine un lien à usage unique, valable 15 minutes, à ouvrir depuis la maison : "
           "sur les téléphones abonnés aux alertes (appli ntfy) et, s'il est réglé, par e-mail.",
           "bouton": "Envoyer le lien au capitaine", "envoi": "Envoi en cours…", "lent": "Pas de réponse du serveur : réessayer dans une minute.",
           "ssh": "Autre chemin, en root sur le serveur (SSH, ou clavier et écran) : <code>arrmada-password</code>",
           "retour": "Retour à la connexion", "mdp": "Le mot de passe d'administration", "ident": "Identifiant",
           "copier": "Copier", "copie": "Copié ✓", "unique": "Ce lien ne sert qu'une fois : noter le mot de passe maintenant (un gestionnaire de mots de passe fait très bien l'affaire).",
           "changer": "Pour en changer : en root sur le serveur, <code>arrmada-password change</code> (ou <code>generate</code> pour en faire inventer un).",
           "perime": "Ce lien a déjà servi ou a expiré (15 minutes). En demander un nouveau :", "nouveau": "Nouveau lien"},
    "en": {"titre": "Forgotten password", "intro": "The administration password (<b>admin</b> account) is the same everywhere. "
           "The button below sends the captain a one-time link, valid for 15 minutes, to open from home: "
           "on the phones subscribed to the alerts (ntfy app) and, if set up, by e-mail.",
           "bouton": "Send the link to the captain", "envoi": "Sending…", "lent": "No answer from the server: try again in a minute.",
           "ssh": "Another way, as root on the server (SSH, or keyboard and screen): <code>arrmada-password</code>",
           "retour": "Back to the login page", "mdp": "The administration password", "ident": "User name",
           "copier": "Copy", "copie": "Copied ✓", "unique": "This link only works once: write the password down now (a password manager does the job nicely).",
           "changer": "To change it: as root on the server, <code>arrmada-password change</code> (or <code>generate</code> to have one made up).",
           "perime": "This link has already been used or has expired (15 minutes). Ask for a new one:", "nouveau": "New link"},
}
OUBLI_CSS = ("body{font:16px/1.5 system-ui,sans-serif;background:#0f172a;color:#e2e8f0;margin:0;display:flex;min-height:100vh;align-items:center;justify-content:center}"
             "main{max-width:520px;margin:20px;padding:26px 28px;background:#1e293b;border-radius:16px;box-shadow:0 20px 50px rgba(0,0,0,.4)}"
             "h1{font-size:1.4em;margin:0 0 12px}button,a.b{font:inherit;background:#2563eb;color:#fff;border:0;border-radius:10px;padding:10px 16px;cursor:pointer;text-decoration:none;display:inline-block}"
             "button:disabled{opacity:.6}#msg{margin:14px 0 0;min-height:1.5em}.mdp{font:600 1.25em ui-monospace,monospace;background:#0f172a;padding:10px 12px;border-radius:8px;word-break:break-all;margin:6px 0 10px}"
             "small,.note{color:#94a3b8;font-size:.9em}code{background:#0f172a;padding:1px 5px;border-radius:4px}a{color:#93c5fd}")


def oubli_langue(h):
    c = h.get("Cookie", "")
    m = re.search(r"arrmada_lang=([a-zA-Z-]+)", c)
    lang = (m.group(1) if m else h.get("Accept-Language", "fr")).lower()
    return "fr" if lang.startswith("fr") else "en"


def oubli_page(lang, corps):
    t = OUBLI_TXT[lang]
    return (f'<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            f'<meta name="referrer" content="no-referrer"><meta name="robots" content="noindex">'
            f'<title>{t["titre"]}</title><style>{OUBLI_CSS}</style></head><body><main><h1>🔑 {t["titre"]}</h1>{corps}</main></body></html>').encode()


def oubli_accueil(lang):
    t = OUBLI_TXT[lang]
    js = ("const b=document.getElementById('b'),m=document.getElementById('msg');"
          "b.onclick=async()=>{b.disabled=true;m.textContent=" + json.dumps(t["envoi"]) + ";const t0=Date.now()/1000-2;"
          "try{await fetch('/oubli/demande',{method:'POST',headers:{'Content-Type':'application/json','X-Requested-With':'oubli'},body:'{}'});}catch(e){}"
          "for(let i=0;i<20;i++){await new Promise(r=>setTimeout(r,1000));"
          "try{const e=await (await fetch('/oubli/etat',{cache:'no-store'})).json();if(e.maj>=t0&&e.message){m.textContent=" + ("(e.message_en||e.message)" if lang == "en" else "e.message") + ";b.disabled=false;return;}}catch(e){}}"
          "m.textContent=" + json.dumps(t["lent"]) + ";b.disabled=false;};")
    return oubli_page(lang, f'<p>{t["intro"]}</p><button id="b">{t["bouton"]}</button><p id="msg" role="status"></p>'
                            f'<p class="note">{t["ssh"]}</p><p><a href="/">{t["retour"]}</a></p><script>{js}</script>')


def oubli_jeton(lang, jeton):
    t = OUBLI_TXT[lang]
    f = os.path.join(OUBLI, "jetons", hashlib.sha256(jeton.encode()).hexdigest() + ".json")
    try:
        d = json.load(open(f, encoding="utf-8"))
        os.remove(f)   # une seule ouverture
        ok = d.get("expire", 0) >= time.time() and d.get("mdp")
    except (OSError, ValueError, AttributeError):
        ok = False
    if not ok:
        return oubli_page(lang, f'<p>{t["perime"]}</p><p><a class="b" href="/oubli">{t["nouveau"]}</a></p>')
    mdp = html.escape(d["mdp"])
    js = ("document.getElementById('c').onclick=async e=>{const v=document.getElementById('v').textContent;"
          "try{await navigator.clipboard.writeText(v);}catch(x){const r=document.createRange();r.selectNodeContents(document.getElementById('v'));"
          "const s=getSelection();s.removeAllRanges();s.addRange(r);document.execCommand('copy');}e.target.textContent=" + json.dumps(t["copie"]) + ";};")
    return oubli_page(lang, f'<p>{t["ident"]} : <b>admin</b></p><p>{t["mdp"]} :</p><div class="mdp" id="v">{mdp}</div>'
                            f'<button id="c">{t["copier"]}</button><p class="note">{t["unique"]}</p><p class="note">{t["changer"]}</p>'
                            f'<p><a href="/">{t["retour"]}</a></p><script>{js}</script>')


class H(BaseHTTPRequestHandler):
    server_version = "appareils"
    timeout = 30   # une connexion muette ne garde pas son fil d'exécution indéfiniment

    def log_message(self, *a):
        pass

    def send(self, code, body, ctype="application/json; charset=utf-8", cache="no-store"):
        if isinstance(body, (dict, list)):
            body = json.dumps(body, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", cache)
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("Content-Security-Policy", "default-src 'self'; style-src 'unsafe-inline'; script-src 'self' 'unsafe-inline'; img-src 'self' data:")
        self.end_headers()
        self.wfile.write(body)

    def admin(self):
        # en octets : un en-tête non ASCII ferait lever compare_digest sur des str (connexion coupée sans réponse)
        if not secrets.compare_digest(self.headers.get("X-Appareils-Token", "").encode("utf-8", "replace"), TOKEN.encode()):
            return False
        return ADMIN_GROUP in self.headers.get("X-authentik-groups", "").split("|")

    def reglages(self):
        return self.headers.get("Host", "").split(":")[0].startswith("reglages.")

    def do_GET(self):
        # Paramètres d'adresse ignorés (?v=bilan des cartes Bilan et Disques du Pont et de l'accueil) : la page les lit elle-même
        self.path = self.path.split("?", 1)[0]
        if self.path == "/sante":
            return self.send(200, b"ok", "text/plain")
        if self.path in ICONES:   # icône d'onglet : rien de sensible, en cache 1 jour (sinon 8 requêtes par seconde)
            return self.send(200, ICONES[self.path], "image/svg+xml", "public, max-age=86400")
        if self.reglages() and (self.path == "/oubli" or self.path.startswith("/oubli/")):   # mot de passe oublié : sans Authentik
            lang = oubli_langue(self.headers)
            if self.path == "/oubli":
                return self.send(200, oubli_accueil(lang), "text/html; charset=utf-8")
            if self.path == "/oubli/etat":
                return self.send(200, lire(os.path.join(REGL, "oubli.json"), {"maj": 0, "message": ""}))
            m = JETON.match(self.path)
            return self.send(200, oubli_jeton(lang, m.group(1)), "text/html; charset=utf-8") if m else self.send(404, {"erreur": "introuvable"})
        if not self.admin():
            return self.send(403, "Réservé aux administrateurs (groupe « authentik Admins », ex. le compte admin).".encode(), "text/plain; charset=utf-8")
        if self.reglages():
            if self.path == "/":
                return self.send(200, PAGE_REGLAGES, "text/html; charset=utf-8")
            if self.path in APERCUS:
                return self.send(200, APERCUS[self.path], "image/webp", "public, max-age=86400")
            m = RE_LOGO.match(self.path)
            if m:
                try:
                    return self.send(200, open(os.path.join(LOGOS, m.group(1)), "rb").read(), "image/webp" if m.group(1).endswith("webp") else "image/svg+xml", "private, max-age=86400")
                except OSError:
                    return self.send(404, {"erreur": "introuvable"})
            m = RE_AVATAR.match(self.path)   # galerie des avatars, et vignette de l'avatar d'un membre (tirée de Jellyfin)
            if m:
                f = os.path.join(AVATARS, m.group(1)) if m.group(1) else os.path.join(REGL, "avatars", m.group(2) + ".jpg")
                try:
                    corps = open(f, "rb").read()
                except OSError:
                    return self.send(404, {"erreur": "introuvable"})
                ext = os.path.splitext(f)[1]
                return self.send(200, corps, {".svg": "image/svg+xml", ".json": "application/json", ".js": "text/javascript; charset=utf-8"}.get(ext, "image/jpeg"),
                                 "private, max-age=86400")
            if self.path == "/api/export":   # réglages exportés (une seule fois, effacés aussitôt)
                fx = os.path.join(REGL, "export", "arrmada-reglages.conf")
                try:
                    corps = open(fx, "rb").read(); os.remove(fx)
                except OSError:
                    return self.send(404, {"erreur": "export introuvable : le refaire"})
                return self.send(200, corps, "text/plain; charset=utf-8")
            if self.path == "/api/equipage":   # fenêtre « Équipage » : la liste seule (aucun mot de passe), relue pendant une demande
                return self.send(200, lire(os.path.join(REGL, "equipage.json"), {}))
            if self.path == "/api/reglages":
                d = lire(os.path.join(REGL, "reglages.json"), {"maj": 0, "schema": [], "valeurs": {}})
                d["etat"] = lire(os.path.join(REGL, "etat.json"), {})
                d["stockage"] = lire(os.path.join(REGL, "stockage.json"), {})
                d["alimentation"] = lire(os.path.join(REGL, "alimentation.json"), {})
                d["bilan"] = lire(os.path.join(REGL, "bilan.json"), {})
                d["navire_pause"] = lire(os.path.join(REGL, "navire-pause.json"), {})
                d["inscriptions"] = lire(os.path.join(REGL, "inscriptions.json"), {})
                d["ratio_compte"] = lire(os.path.join(REGL, "ratio-compte.json"), {})
                d["c411"] = lire(os.path.join(REGL, "c411-profil.json"), {})   # compte C411 lu par son API (partage-ratio)
                d["fl_priorite"] = lire(os.path.join(REGL, "freeleech-priorite.json"), {})   # trackers en freeleech et mis de côté
                d["torrentleech"] = lire(os.path.join(REGL, "torrentleech-profil.json"), {})   # compte TorrentLeech lu sur sa page de profil
                try: d["logos"] = sorted(f[:-4] for f in os.listdir(LOGOS) if f.endswith(".svg"))
                except OSError: d["logos"] = []
                d["miseajour"] = m = lire(os.path.join(REGL, "maj.json"), {})
                # « en cours » écrit avant le dernier démarrage (coupure de courant) ou vieux de 12 h : la mise à jour est
                # morte, sans cela le bouton « Installer » restait grisé jusqu'au dimanche suivant
                try: demarre = time.time() - float(open("/proc/uptime").read().split()[0])
                except (OSError, ValueError, IndexError): demarre = 0
                if isinstance(m, dict) and m.get("en_cours") and (m.get("maj", 0) < demarre or time.time() - m.get("maj", 0) > 43200):
                    m["en_cours"] = False
                d["entretien"] = lire(os.path.join(REGL, "entretien.json"), {})
                d["menage"] = lire(os.path.join(REGL, "menage.json"), {})
                d["arrivages"] = lire(os.path.join(REGL, "arrivages.json"), {})   # « Faire entrer sa collection »
                d["reprise"] = lire(os.path.join(REGL, "reprise.json"), {})   # « Reprendre une installation existante » (sans clé)
                d["orphelins"] = lire(os.path.join(REGL, "orphelins.json"), {})
                d["sites"] = lire(os.path.join(REGL, "sites.json"), {})   # sites de Prowlarr (langue, privé ou public)   # copies orphelines, fichiers illisibles
                d["quotas"] = lire(os.path.join(REGL, "quotas.json"), {})
                d["sauvegarde"] = lire(os.path.join(REGL, "sauvegarde.json"), {})
                d["navire"] = lire(os.path.join(REGL, "navire.json"), {})
                d["equipage"] = lire(os.path.join(REGL, "equipage.json"), {})
                d["nas"] = lire(os.path.join(REGL, "nas.json"), {})
                d["reseau"] = lire(os.path.join(REGL, "reseau.json"), {})
                d["partage"] = lire(os.path.join(REGL, "partage.json"), {})
                d["gratuits"] = lire(os.path.join(REGL, "gratuits.json"), {})   # torrents gratuits : place prise (partage-ratio)
                d["partage_etat"] = lire(os.path.join(REGL, "partage-etat.json"), {})
                d["politique"] = lire(os.path.join(REGL, "politique.json"), {})
                d["export"] = os.path.exists(os.path.join(REGL, "export", "arrmada-reglages.conf"))
                return self.send(200, d)
            return self.send(404, {"erreur": "introuvable"})
        if self.path == "/":
            return self.send(200, PAGE, "text/html; charset=utf-8")
        if self.path == "/api/etat":
            try:
                etat = json.load(open(os.path.join(DATA, "etat.json"), encoding="utf-8"))
            except (OSError, ValueError):
                etat = {"maj": 0, "message": "", "appareils": []}
            etat["client"] = self.headers.get("X-Real-Ip") or self.headers.get("X-Forwarded-For", "").split(",")[0].strip()
            return self.send(200, etat)
        self.send(404, {"erreur": "introuvable"})

    def do_POST(self):
        if self.reglages() and self.path == "/oubli/demande":   # mot de passe oublié : sans Authentik, l'hôte limite les envois
            if self.headers.get("X-Requested-With") != "oubli" or not self.headers.get("Content-Type", "").startswith("application/json"):
                return self.send(403, {"erreur": "refusé"})
            os.makedirs(OUBLI, exist_ok=True)
            if any(n.endswith(".req") for n in os.listdir(OUBLI)):   # une demande attend déjà : l'hôte les traite d'un bloc
                return self.send(202, {"ok": True})
            tmp = os.path.join(OUBLI, secrets.token_hex(8))
            with open(tmp + ".tmp", "w", encoding="utf-8") as f:
                f.write("lien\n")
            os.replace(tmp + ".tmp", tmp + ".req")
            return self.send(202, {"ok": True})
        # En-tête maison + JSON : un autre site ne peut pas déclencher d'action avec la session de l'admin (CSRF).
        if not self.admin() or self.headers.get("X-Requested-With") != ("reglages" if self.reglages() else "appareils") \
                or not self.headers.get("Content-Type", "").startswith("application/json"):
            return self.send(403, {"erreur": "refusé"})
        if self.reglages():
            if self.path == "/api/alimentation":
                return self.post_alimentation()
            if self.path == "/api/entretien":
                return self.post_entretien()
            if self.path == "/api/nas":
                return self.post_nas()
            if self.path == "/api/equipage":
                return self.post_equipage()
            return self.post_stockage() if self.path == "/api/stockage" else self.post_reglages()
        if self.path != "/api/action":
            return self.send(404, {"erreur": "introuvable"})
        try:
            n = min(max(0, int(self.headers.get("Content-Length", 0))), 4096)
            d = json.loads(self.rfile.read(n))
            action, mac = d["action"], d["mac"].lower()
            nom = re.sub(r'[|"\\`$<>{}\r\n]', "", str(d.get("nom", "")))[:40].strip()
        except (ValueError, KeyError, AttributeError, TypeError):
            return self.send(400, {"erreur": "demande invalide"})
        if action not in ACTIONS or not MAC.match(mac) or (action == "nommer" and not nom):
            return self.send(400, {"erreur": "demande invalide"})
        os.makedirs(os.path.join(DATA, "demandes"), exist_ok=True)
        tmp = os.path.join(DATA, "demandes", secrets.token_hex(8))
        with open(tmp + ".tmp", "w", encoding="utf-8") as f:
            f.write(f"{action}|{mac}|{nom}\n")
        os.replace(tmp + ".tmp", tmp + ".req")   # le .req n'apparaît qu'entier : c'est lui que systemd surveille
        self.send(202, {"ok": True})

    def post_alimentation(self):
        # Boutons « Éteindre » / « Redémarrer » : arrmada-alimentation (root) revérifie et refuse pendant une installation.
        try:
            n = min(max(0, int(self.headers.get("Content-Length", 0))), 256)
            action = json.loads(self.rfile.read(n))["action"]
        except (ValueError, KeyError, TypeError, AttributeError):
            action = ""
        if action not in ("eteindre", "redemarrer"):
            return self.send(400, {"erreur": "action inconnue"})
        os.makedirs(os.path.join(REGL, "alimentation"), exist_ok=True)
        tmp = os.path.join(REGL, "alimentation", secrets.token_hex(8))
        with open(tmp + ".tmp", "w", encoding="utf-8") as f:
            f.write(action + "\n")
        os.replace(tmp + ".tmp", tmp + ".req")
        self.send(202, {"ok": True})

    def post_entretien(self):
        # Carte « Santé du navire » : refaire le bilan (arrmada-bilan.path, root), ou installer la version qui attend d'une
        # appli en mode dégradé (stack-maj-demande.path) ; seul un conteneur que maj.json met en mode dégradé est accepté.
        try:
            n = min(max(0, int(self.headers.get("Content-Length", 0))), 65536)   # (les choix d'« Arrivages » : une ligne par titre)
            d = json.loads(self.rfile.read(n))
        except (ValueError, TypeError):
            d = {}
        if not isinstance(d, dict):
            d = {}
        if d.get("bilan") is True:
            dossier, ligne = "bilan", "bilan\n"
        elif d.get("action") == "tests":
            # Tests complets : relance du script avec les tests (arrmada-reglages, comme le bouton « Appliquer »)
            os.makedirs(os.path.join(REGL, "demandes"), exist_ok=True)
            tmp = os.path.join(REGL, "demandes", secrets.token_hex(8))
            with open(tmp + ".tmp", "w", encoding="utf-8") as f:
                json.dump({"tests": True}, f)
            os.replace(tmp + ".tmp", tmp + ".json")
            return self.send(202, {"ok": True})
        elif d.get("action") == "navire-verifier":
            # Recherche d'une nouvelle version d'ArrMada à la demande (arrmada-navire.path, root)
            if lire(os.path.join(REGL, "navire.json"), {}).get("etat") in ("en_cours", "attente"):
                return self.send(400, {"erreur": "une mise à jour d'ArrMada est en cours"})
            dossier, ligne = "navire", "verifier\n"
        elif d.get("action") in ("navire-maj", "navire-retour"):
            # Mise à jour d'ArrMada lui-même, ou retour à la version d'avant (arrmada-navire.path, root, qui revérifie)
            n = lire(os.path.join(REGL, "navire.json"), {})
            if n.get("dev") or n.get("etat") in ("en_cours", "attente") \
                    or (d["action"] == "navire-maj" and not n.get("disponible")) or (d["action"] == "navire-retour" and not n.get("precedente")):
                return self.send(400, {"erreur": "rien à faire"})
            dossier, ligne = "navire", ("mettre-a-jour" if d["action"] == "navire-maj" else "retour") + "\n"
        elif d.get("action") == "navire-pause":
            # « ⏸️ Suspendre » l'installation automatique d'ArrMada : durée en secondes (au plus un an), -1 = reprendre.
            # arrmada-navire auto (root) lit « jusqu » dans ce fichier ; rien d'autre à lancer.
            duree = d.get("duree")
            if type(duree) is not int or not (duree == -1 or 0 < duree <= 366 * 86400):
                return self.send(400, {"erreur": "durée non permise"})
            chemin = os.path.join(REGL, "navire-pause.json")
            with open(chemin + ".tmp", "w", encoding="utf-8") as f:
                json.dump({} if duree == -1 else {"jusqu": int(time.time()) + duree}, f)
            os.replace(chemin + ".tmp", chemin)
            return self.send(202, {"ok": True})
        elif d.get("action") == "ratio-compte":
            # Ratio réel du compte sur un tracker, lu par l'utilisateur sur le site (crédit de départ, bonus, Zen achetés…) :
            # remplace, 30 jours, le ratio calculé sur les seuls torrents du navire dans l'avertissement. null = effacer.
            nom, ratio = d.get("tracker"), d.get("ratio")
            if not isinstance(nom, str) or not re.fullmatch(r"[A-Za-z0-9+ ._-]{1,40}", nom) \
                    or not (ratio is None or (type(ratio) in (int, float) and 0 <= ratio <= 1000)):
                return self.send(400, {"erreur": "valeur non permise"})
            chemin = os.path.join(REGL, "ratio-compte.json")
            rc = {k: v for k, v in lire(chemin, {}).items() if isinstance(v, dict)}
            if ratio is None: rc.pop(nom, None)
            else: rc[nom] = {"ratio": round(float(ratio), 2), "date": int(time.time())}
            with open(chemin + ".tmp", "w", encoding="utf-8") as f:
                json.dump(rc, f)
            os.replace(chemin + ".tmp", chemin)
            return self.send(202, {"ok": True})
        elif d.get("action") == "navire-installer":
            # Version précise choisie dans la liste déroulante (plus ancienne ou plus récente) : seulement une de navire.json
            n, v = lire(os.path.join(REGL, "navire.json"), {}), d.get("version")
            if n.get("dev") or n.get("etat") in ("en_cours", "attente") or not isinstance(v, str) or v == n.get("installee") \
                    or not re.fullmatch(r"[0-9]+(\.[0-9]+){1,3}", v) or not any(isinstance(x, dict) and x.get("v") == v for x in n.get("versions", [])):
                return self.send(400, {"erreur": "version non installable"})
            dossier, ligne = "navire", f"installer {v}\n"
        elif d.get("action") == "arrivages-importer":
            # « Faire entrer » : pour chaque titre de la dernière analyse, l'identifiant TMDb/TVDB choisi parmi ses fiches
            # proposées (null = laissé dans « Arrivages ») ; arrmada-arrivages (root) ne reprend que ces titres-là.
            an, ch = lire(os.path.join(REGL, "arrivages.json"), {}), d.get("choix")
            if not isinstance(ch, dict):
                return self.send(400, {"erreur": "choix manquants"})
            propre = {}
            for g in ("films", "series"):
                ids = {x.get("cle"): {c.get("id") for c in x.get("candidats", [])} for x in an.get(g, []) if isinstance(x, dict)}
                v = ch.get(g) or {}
                if not isinstance(v, dict) or any(k not in ids or (i is not None and (type(i) is not int or i not in ids[k])) for k, i in v.items()):
                    return self.send(400, {"erreur": "choix non permis"})
                propre[g] = {k: i for k, i in v.items() if i is not None}
            if not propre["films"] and not propre["series"]:
                return self.send(400, {"erreur": "aucun titre choisi"})
            chemin = os.path.join(REGL, "arrivages-choix.json")
            with open(chemin + ".tmp", "w", encoding="utf-8") as f:
                json.dump(propre, f)
            os.replace(chemin + ".tmp", chemin)
            dossier, ligne = "entretien", "arrivages-importer\n"
        elif d.get("action") in ("reprise-tester", "reprise-lancer"):
            # « Reprendre une installation existante » : adresse et clé de l'ancien Radarr, Sonarr, Lidarr, Jellyfin. Les clés ne
            # passent que par un fichier 600, lu puis effacé par arrmada-reprise (root) ; reprise.json n'en garde aucune.
            apps, propre = d.get("apps"), {}
            if not isinstance(apps, dict):
                return self.send(400, {"erreur": "applis manquantes"})
            for a, v in apps.items():
                if a not in ("radarr", "sonarr", "lidarr", "jellyfin") or not isinstance(v, dict):
                    return self.send(400, {"erreur": "appli inconnue"})
                url, cle = str(v.get("url", "")).strip().rstrip("/"), str(v.get("cle", "")).strip()
                if not url and not cle:
                    continue
                if not re.fullmatch(r"https?://[A-Za-z0-9.-]{1,100}(:[0-9]{1,5})?(/[A-Za-z0-9._~/-]{0,80})?", url) or not re.fullmatch(r"[A-Za-z0-9]{16,64}", cle):
                    return self.send(400, {"erreur": f"adresse ou clé de {a} non valable"})
                propre[a] = {"url": url, "cle": cle}
            if not propre:
                return self.send(400, {"erreur": "aucune appli remplie"})
            chemin = os.path.join(REGL, "reprise-demande.json")
            fd = os.open(chemin + ".tmp", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
            with os.fdopen(fd, "w", encoding="utf-8") as f:
                json.dump({"apps": propre, "chercher": d.get("chercher") is True}, f)
            os.replace(chemin + ".tmp", chemin)
            dossier, ligne = "entretien", d["action"] + "\n"
        elif d.get("action") in ("sauvegarde", "vpn", "menage-apercu", "menage", "export", "arrivages-analyse"):
            # Gestes à la demande (arrmada-entretien.path, root) : sauvegarder, changer de serveur VPN, ménage
            dossier, ligne = "entretien", d["action"] + "\n"
        elif d.get("action") == "gratuits-nettoyer":
            # Torrents gratuits : tous, ou une seule famille (étiquette « gratuit-… » de qBittorrent, liste fermée)
            f = d.get("famille", "tout")
            if f not in ("tout", "films", "series", "musique", "audio", "livres", "presse", "jeux", "applications", "formation",
                         "spectacles", "sport", "emissions", "adulte", "autre"):
                return self.send(400, {"erreur": "catégorie inconnue"})
            dossier, ligne = "entretien", f"gratuits-nettoyer {f}\n"
        elif "reparer" in d:
            # Bouton « Réparer » d'une ligne du bilan : seul le code part ; arrmada-doctor-doctor (root) relit la réparation
            c = d.get("reparer")
            lignes = lire(os.path.join(REGL, "bilan.json"), {}).get("lignes", [])
            if not (isinstance(c, str) and re.fullmatch(r"[A-Z0-9-]{2,30}", c)
                    and any(isinstance(l, dict) and l.get("code") == c and l.get("reparation") for l in lignes)):
                return self.send(400, {"erreur": "pas de réparation automatique pour ce code"})
            dossier, ligne = "entretien", f"reparer {c}\n"
        elif d.get("action") == "ignorer":
            # « 🔕 Ignorer » une ligne du bilan (liste fermée) : pour une durée en secondes, 0 = pour toujours, -1 = réactiver.
            # arrmada-doctor-doctor (root) relit bilan-ignores.json au bilan qui suit, et refait un bilan à l'échéance.
            c, duree = d.get("code"), d.get("duree")
            if c not in ("ALERTES-ABSENTES",) or type(duree) is not int or not -1 <= duree <= 366 * 86400:
                return self.send(400, {"erreur": "avertissement ou durée non permis"})
            chemin = os.path.join(REGL, "bilan-ignores.json")
            ig = lire(chemin, {})
            ig = ig if isinstance(ig, dict) else {}
            if duree == -1:
                ig.pop(c, None)
            else:
                ig[c] = 0 if duree == 0 else int(time.time()) + duree
            with open(chemin + ".tmp", "w", encoding="utf-8") as f:
                json.dump(ig, f)
            os.replace(chemin + ".tmp", chemin)
            dossier, ligne = "bilan", "bilan\n"
        else:
            nom = d.get("accepter")
            retenus = {c for f in lire(os.path.join(REGL, "maj.json"), {}).get("figees", []) for c in str(f.get("conteneurs", "")).split()}
            if not (isinstance(nom, str) and re.fullmatch(r"[a-z0-9_.-]{1,40}", nom) and (nom in retenus or (nom == "tout" and retenus))):
                return self.send(400, {"erreur": "aucune appli en mode dégradé à ce nom"})
            dossier, ligne = "maj", f"accepter {nom}\n"
        os.makedirs(os.path.join(REGL, dossier), exist_ok=True)
        tmp = os.path.join(REGL, dossier, secrets.token_hex(8))
        with open(tmp + ".tmp", "w", encoding="utf-8") as f:
            f.write(ligne)
        os.replace(tmp + ".tmp", tmp + ".req")
        self.send(202, {"ok": True})

    def post_nas(self):
        # Rubrique NAS : « Chercher les partages du réseau » et « Tester » ; arrmada-nas-sonde (root) revérifie tout.
        # Le mot de passe à essayer (tapé mais pas encore appliqué) ne passe que par un fichier 600, effacé à la lecture.
        try:
            n = min(max(0, int(self.headers.get("Content-Length", 0))), 2048)
            d = json.loads(self.rfile.read(n))
        except (ValueError, TypeError):
            d = None
        if not isinstance(d, dict) or d.get("action") not in ("chercher", "tester"):
            return self.send(400, {"erreur": "demande invalide"})
        etat = lire(os.path.join(REGL, "nas.json"), {})
        if any(isinstance(etat.get(k), dict) and etat[k].get("etat") == "en_cours" and time.time() - etat[k].get("maj", 0) < 300
               for k in ("recherche", "test")):
            return self.send(409, {"erreur": "une recherche ou un essai est déjà en cours"})
        req = {"action": d["action"], "id": secrets.token_hex(8)}
        if d["action"] == "tester":
            c, u, m = d.get("cible"), d.get("utilisateur"), d.get("mot_de_passe")
            if not (isinstance(c, str) and 0 < len(c) <= 512) or not (u is None or (isinstance(u, str) and len(u) <= 64)) \
                    or not (m is None or (isinstance(m, str) and len(m) <= 128)):
                return self.send(400, {"erreur": "demande invalide"})
            req.update(cible=c, utilisateur=u, mot_de_passe=m, appoint=d.get("appoint") is True)
        os.makedirs(os.path.join(REGL, "nas"), mode=0o700, exist_ok=True)
        tmp = os.path.join(REGL, "nas", req["id"])
        with os.fdopen(os.open(tmp + ".tmp", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w", encoding="utf-8") as f:
            json.dump(req, f)
        os.replace(tmp + ".tmp", tmp + ".req")
        self.send(202, {"ok": True, "id": req["id"]})

    def post_equipage(self):
        # Fenêtre « Équipage » : créer, modifier, désactiver, supprimer un membre ; arrmada-equipage (root) revérifie tout.
        # Le mot de passe ne passe que par un fichier 600, effacé à la lecture ; il n'est jamais écrit ailleurs.
        try:
            n = min(max(0, int(self.headers.get("Content-Length", 0))), 1_000_000)   # une image (avatar) au plus
            d = json.loads(self.rfile.read(n))
        except (ValueError, TypeError):
            d = None
        ident = re.compile(r"[a-z0-9][a-z0-9._-]{0,31}")
        if not isinstance(d, dict) or d.get("action") not in ("etat", "enregistrer", "desactiver", "supprimer", "temps_bonus"):
            return self.send(400, {"erreur": "demande invalide"})
        req = {"action": d["action"], "id": secrets.token_hex(8)}
        if d["action"] != "etat":
            i = d.get("identifiant")
            if not (isinstance(i, str) and ident.fullmatch(i)) or i in ("admin", "akadmin", "pont"):
                return self.send(400, {"erreur": "identifiant invalide"})
            req["identifiant"] = i
        if d["action"] == "enregistrer":
            nom, ty, m, an, lg, nai = d.get("nom"), d.get("type"), d.get("mot_de_passe"), d.get("ancien"), d.get("langues"), d.get("naissance")
            if not (isinstance(nom, str) and 0 < len(nom.strip()) <= 40 and not re.search(r"[\x00-\x1f<>]", nom)) or ty not in ("adulte", "grand_ado", "ado", "enfant", "petit") \
                    or not (nai is None or (type(nai) is int and 1900 <= nai <= time.localtime().tm_year)) \
                    or not (m in (None, "") or (isinstance(m, str) and 8 <= len(m) <= 128 and m == m.strip())) \
                    or not (an in (None, "") or (isinstance(an, str) and ident.fullmatch(an.lower()) and an.lower() not in ("admin", "akadmin", "pont"))) \
                    or not (lg is None or (isinstance(lg, dict) and set(lg) == {"audio", "st", "st_langue"} and lg["st"] in ("auto", "toujours", "jamais")
                                           and all(isinstance(lg[k], str) and re.fullmatch(r"navire|origine|[a-z]{3}", lg[k]) for k in ("audio", "st_langue")))) \
                    or not (d.get("temps") is None or (type(d["temps"]) is int and 0 <= d["temps"] <= 720)) \
                    or d.get("temps_fin") not in (None, "finir", "couper"):
                return self.send(400, {"erreur": "demande invalide"})
            req.update(nom=nom.strip(), type=ty, mot_de_passe=m or "", ancien=an or "")
            if lg is not None:
                req["langues"] = lg
            for k in ("naissance", "temps", "temps_fin"):
                if k in d: req[k] = d[k]
            av = d.get("avatar")   # JPEG ou PNG en base64 (dessin de la galerie ou photo, préparé par le navigateur)
            if av is not None:
                if not (isinstance(av, str) and 100 < len(av) <= 900_000 and RE_B64.match(av)
                        and base64.b64decode(av[:16])[:3] in (b"\xff\xd8\xff", b"\x89PN")):
                    return self.send(400, {"erreur": "image invalide"})
                req["avatar"] = av
        if d["action"] == "temps_bonus":
            if not (type(d.get("minutes")) is int and 0 < d["minutes"] <= 240):
                return self.send(400, {"erreur": "demande invalide"})
            req["minutes"] = d["minutes"]
        os.makedirs(os.path.join(REGL, "equipage"), mode=0o700, exist_ok=True)
        tmp = os.path.join(REGL, "equipage", req["id"])
        with os.fdopen(os.open(tmp + ".tmp", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), "w", encoding="utf-8") as f:
            json.dump(req, f)
        os.replace(tmp + ".tmp", tmp + ".req")
        self.send(202, {"ok": True, "id": req["id"]})

    def post_stockage(self):
        # Bouton « Éjecter » : seulement un disque USB que l'état dit éjectable ; arrmada-stockage revérifie en root.
        try:
            n = min(max(0, int(self.headers.get("Content-Length", 0))), 1024)
            nom = json.loads(self.rfile.read(n))["ejecter"]
            ok = isinstance(nom, str) and re.fullmatch(r"[A-Za-z0-9_-]{1,32}", nom) is not None \
                and any(x.get("id") == nom and x.get("ejectable") for x in lire(os.path.join(REGL, "stockage.json"), {}).get("disques", []))
        except (ValueError, KeyError, TypeError, AttributeError):
            ok = False
        if not ok:
            return self.send(400, {"erreur": "disque inconnu ou non éjectable"})
        os.makedirs(os.path.join(REGL, "ejecter"), exist_ok=True)
        tmp = os.path.join(REGL, "ejecter", secrets.token_hex(8))
        with open(tmp + ".tmp", "w", encoding="utf-8") as f:
            f.write(nom + "\n")
        os.replace(tmp + ".tmp", tmp + ".req")
        self.send(202, {"ok": True})

    def post_reglages(self):
        # Premier tri (forme, noms connus) ; la vraie vérification des valeurs est refaite en root par arrmada-reglages.
        if self.path != "/api/reglages":
            return self.send(404, {"erreur": "introuvable"})
        cles = {o["cle"] for g in lire(os.path.join(REGL, "reglages.json"), {}).get("schema", []) for o in g["options"]}
        try:
            n = max(0, int(self.headers.get("Content-Length", 0)))
            if n > 32768:
                raise ValueError
            d = json.loads(self.rfile.read(n))
            changer, retirer = d.get("changer", {}), d.get("retirer", [])
            ok = isinstance(changer, dict) and isinstance(retirer, list) and (changer or retirer) \
                and all(k in cles and isinstance(v, str) and len(v) <= 600 for k, v in changer.items()) \
                and all(isinstance(k, str) and k in cles for k in retirer)
        except (ValueError, AttributeError, TypeError):
            ok = False
        if not ok:
            return self.send(400, {"erreur": "demande invalide"})
        os.makedirs(os.path.join(REGL, "demandes"), exist_ok=True)
        tmp = os.path.join(REGL, "demandes", secrets.token_hex(8))
        with open(tmp + ".tmp", "w", encoding="utf-8") as f:
            json.dump({"changer": changer, "retirer": retirer}, f, ensure_ascii=False)
        os.replace(tmp + ".tmp", tmp + ".json")   # le .json n'apparaît qu'entier : c'est lui que systemd surveille
        self.send(202, {"ok": True})


signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))   # PID 1 du conteneur : arrêt immédiat (sinon 10 s puis SIGKILL)
ThreadingHTTPServer(("0.0.0.0", 8080), H).serve_forever()

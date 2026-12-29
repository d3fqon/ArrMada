#!/usr/bin/env python3
"""Démo en ligne d'ArrMada (GitHub Pages) : les pages Réglages et Appareils, telles que le script les écrit, avec des données
fictives (demo/donnees/*.json : un vrai navire rendu anonyme, médias du domaine public, famille et appareils imaginaires).
Rien n'est enregistré : les demandes restent dans le navigateur. Le Pont a sa propre démo (pont/demo/pont-demo.html).

    python3 -I demo/fabriquer.py [DOSSIER_APPLI]     (défaut : /srv/containers/appareils/app, écrit par le script)
Sorties : demo/reglages.html, demo/appareils.html (index.html, la page d'accueil de la démo, est écrite à la main)."""
import glob, json, os, re, sys

ICI = os.path.dirname(os.path.abspath(__file__))
APP = sys.argv[1] if len(sys.argv) > 1 else "/srv/containers/appareils/app"
NOM = os.uname().nodename
lire = lambda *p: open(os.path.join(*p), encoding="utf-8").read()
donnees = {n: json.loads(lire(ICI, "donnees", n + ".json")) for n in ("reglages", "equipage", "appareils")}

# Le faux serveur : répond aux appels de la page depuis les données ci-dessus. Les changements vivent le temps de la visite.
SHIM = r"""<script>
(() => {
const D = __DONNEES__, EN = !/^fr/i.test((navigator.languages && navigator.languages[0]) || navigator.language || "") && !/arrmada_lang=fr/.test(document.cookie);
const MSG = EN ? "Demo: nothing is saved, it's all make-believe 😉" : "Démo : rien n'est enregistré, c'est pour de faux 😉";
const rep = (corps, code = 200) => Promise.resolve(new Response(JSON.stringify(corps), {status: code, headers: {"Content-Type": "application/json"}}));
const vrai = window.fetch.bind(window);
window.fetch = (url, opt = {}) => {
  const u = String(url).replace(/^.*?api\//, "api/").split("?")[0], post = (opt.method || "GET").toUpperCase() === "POST";
  if (!/^api\//.test(u)) return vrai(url, opt);
  if (!post) {
    if (u === "api/reglages") return rep(D.reglages);
    if (u === "api/equipage") return rep(D.equipage);
    if (u === "api/etat") return rep(D.appareils);
    return rep({});
  }
  let c = {}; try { c = JSON.parse(opt.body || "{}"); } catch (e) {}
  if (u === "api/action") {   // page Appareils : la décision s'applique pour de vrai… dans ce navigateur
    const a = D.appareils.appareils.find(x => x.mac === c.mac);
    if (a) {
      if (c.action === "autorise" || c.action === "bloque") { a.decision = c.action; a.origine = "manuel"; }
      else if (c.action === "oublier") a.origine = "auto: MAC privée";
      else if (c.action === "nommer" && c.nom) a.nom = c.nom;
      D.appareils.maj = (D.appareils.maj || 0) + 1; D.appareils.message = EN ? "Done (demo)." : "C'est fait (démo).";
    }
    return rep({ok: true});
  }
  return rep({erreur: MSG}, 403);
};
document.addEventListener("DOMContentLoaded", () => {
  const b = document.createElement("div");
  b.setAttribute("style", "position:sticky;top:0;z-index:40;background:linear-gradient(90deg,#1d4ed8,#0369a1);color:#fff;text-align:center;font:600 14px/1.4 system-ui,sans-serif;padding:8px 12px");
  b.innerHTML = (EN ? "🧪 Live demo: made-up data, nothing is saved. " : "🧪 Démo en ligne : données fictives, rien n'est enregistré. ")
    + `<a href="index.html" style="color:#fff;text-decoration:underline;display:inline-block;padding:4px 0">${EN ? "All demo pages" : "Toutes les pages de la démo"}</a>`;
  document.body.prepend(b);
});
})();
</script>
"""


SCRIPT = os.path.join(ICI, "..", "Projet_ArrMada_deploy-stack.sh")
# le script et ses étapes, lus comme un seul texte
S = "\n".join(open(f, encoding="utf-8").read() for f in [SCRIPT] + sorted(glob.glob(os.path.join(ICI, "..", "lib", "*.sh")))
               + sorted(glob.glob(os.path.join(ICI, "..", "etapes", "*.sh"))))
bloc = lambda debut, fin: S.split(debut, 1)[1].split("\n" + fin + "\n", 1)[0].lstrip("\n")
outil = lambda rel: open(os.path.join(ICI, "..", "outils", rel), encoding="utf-8").read()
tableau = lambda nom: [l.strip().strip('"').split("|") for l in re.search(r"^" + nom + r"=\(\n(.*?)\n\)", S, re.S | re.M).group(1).splitlines() if l.strip().startswith('"')]


def page(src, sortie, donnees_js):
    h = lire(APP, src)
    tr = os.path.join(ICI, "..", "outils", "appareils", "traductions-" + ("appareils" if src == "index.html" else "reglages") + ".js")
    h = re.sub(r"(?m)^/\*@PAGES_TR@\*/$", lambda _: lire(tr).rstrip("\n"), h)   # appli déployée avant ces traductions : repère encore là
    h = h.replace("/*@QR_JS@*/", outil("web/qr.js").rstrip("\n")).replace("/*@ICONES_JS@*/", outil("web/icones.js").rstrip("\n"))
    flotte = {"fr": tableau("NAVIRES_FR"), "autres": tableau("NAVIRES_EN"), "machine": "blackpearl"}
    h = h.replace("/*@FLOTTE_JS@*/", "const FLOTTE = " + json.dumps(flotte, ensure_ascii=False) + ";")
    h = h.replace(f"http://{NOM}.local/", "index.html").replace("http://__NODE__.local/", "index.html").replace(NOM, "blackpearl")
    h = h.replace('"/avatars/', '"../avatars/').replace("`/avatars/", "`../avatars/")
    h = h.replace("`/avatar-membre/${encodeURIComponent(String(ident).toLowerCase())}?v=${encodeURIComponent(tag)}`", "`../avatars/${encodeURIComponent(tag)}.svg`")
    h = h.replace("`/logos/", "`logos/")
    h = h.replace("`apercu/", "`../ArrMada_Documentation_images/themes/")
    h = re.sub(r'<link rel="icon"[^>]*>', '<link rel="icon" href="../pont/web/favicon.svg" type="image/svg+xml">', h)
    h = h.replace('h.split(".").length < 3 ? ""', 'true ? ""')   # github.io : pas de cookie pour tout le domaine (refusé)
    h = h.replace('<meta charset="utf-8">', '<meta charset="utf-8">\n' + SHIM.replace("__DONNEES__", donnees_js), 1)   # après le charset : il doit rester dans les 1024 premiers octets
    if re.search(r"__[A-Z][A-Z_]*__", h):
        sys.exit(f"{src} : {re.search(r'__[A-Z][A-Z_]*__', h).group(0)} non remplacé (posé par le script, pas par fabriquer.py)")
    if re.search(r"^/\*@[A-Z_]+@\*/$", h, re.M):
        sys.exit(f"{src} : repère {re.search(r'^/[*]@[A-Z_]+@[*]/$', h, re.M).group(0)} non remplacé (fabriquer.py ne suit plus 04-arborescence.sh)")
    if NOM in h or re.search(r"\b(?!192\.168\.1\.)\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}\b", h.split("</script>", 1)[1]):
        sys.exit(f"{src} : adresse du vrai navire restée dans la page")
    open(os.path.join(ICI, sortie), "w", encoding="utf-8").write(h)
    print(sortie, len(h) // 1024, "Ko")


js = lambda *n: json.dumps({k: donnees[k] for k in n}, ensure_ascii=False).replace("</", "<\\/")
page("reglages.html", "reglages.html", js("reglages", "equipage"))
page("index.html", "appareils.html", js("appareils"))

# ───── L'assistant de premier lancement : pris dans outils/assistant/, servi par un faux serveur, installation simulée ─────
html = outil("assistant/assistant.html")
html = html.replace("/*@QR_JS@*/", outil("web/qr.js").rstrip("\n"))
html = html.replace("/*@ICONES_JS@*/", outil("web/icones.js").rstrip("\n"))
html = html.replace("/*@ASSISTANT_TR@*/", outil("assistant/traductions.js").rstrip("\n"))
apy = outil("assistant/assistant.py")
schema = json.loads(outil("reglages/schema.json"))
en = json.loads(outil("reglages/en.json"))
liste = lambda nom: json.loads(re.search(nom + r" = (\[.*?\])", apy, re.S).group(1).replace("\n", " "))
CLES, REQUIS = liste("CLES"), liste("REQUIS")
opts = {o["cle"]: o for g in schema for o in g["options"]}
val_demo = donnees["reglages"]["valeurs"]
valeurs = {}
for k in CLES:
    if opts.get(k, {}).get("type") == "secret": valeurs[k] = {"v": "", "deja": False}
    elif k in ("VPN_USER", "OPENSUBTITLES_USER", "CAPITAINE_EMAIL", "SMTP_COMPTE", "SMTP_SERVEUR", "ALERTES_NTFY", "TAILSCALE_AUTHKEY"): valeurs[k] = {"v": ""}
    else: valeurs[k] = {"v": str((val_demo.get(k) or {}).get("v", ""))}
valeurs["LANGUE"] = {"v": "fr", "defaut": True}
valeurs["VPN_USER"], valeurs["VPN_PASSWORD"] = {"v": "p1234567"}, {"v": "", "deja": True}   # démo : déjà rempli
API_ASSISTANT = {"schema": [g for g in schema if any(o["cle"] in CLES for o in g["options"])], "cles": CLES, "requis": REQUIS, "valeurs": valeurs,
                 "nom": "Black Pearl", "machine": "blackpearl", "reseau": donnees["reglages"].get("reseau", {}),
                 "navires": {"fr": tableau("NAVIRES_FR"), "autres": tableau("NAVIRES_EN"), "tire": True},
                 "en": {"options": {k: v for k, v in en.get("options", {}).items() if k in CLES}}}
# Les étapes affichées pendant l'installation simulée (celles du vrai script, en raccourci)
ETAPES = [("Mise à jour et installation des paquets système", "Updating and installing system packages"),
 ("Pare-feu : rien depuis Internet, seuls les appareils de confiance de la maison", "Firewall: nothing from the Internet, only trusted devices at home"),
 ("Mémoire compressée, disques ménagés, journaux limités", "Compressed memory, gentle disks, capped logs"),
 ("Podman sans droits root, services qui tiennent sans session", "Rootless Podman, services that stay up without a session"),
 ("Clés des applis générées (32 caractères chacune)", "App keys generated (32 characters each)"),
 ("Annuaire de la maison (Pi-hole) : *.blackpearl.home", "Home directory (Pi-hole): *.blackpearl.home"),
 ("Accueil, menu, météo et statut en direct", "Home page, menu, weather and live status"),
 ("Un service systemd par appli (Quadlet, 30 au total)", "One systemd service per app (Quadlet, 30 in all)"),
 ("Mises à jour des applis : dimanche 4 h, vérifiées avant", "App updates: Sunday 4 am, checked first"),
 ("Ménage du disque : quotas par sorte de média", "Disk clean-up: quotas per kind of media"),
 ("Films rangés par genre, sous leur titre français", "Movies sorted by genre, under their French title"),
 ("Partage et ratio des trackers privés", "Private tracker sharing and ratio"),
 ("Priorité à la maison sur les petites connexions", "The home comes first on small connections"),
 ("Garde-fou du VPN : rien ne sort sans lui", "VPN safeguard: nothing goes out without it"),
 ("Bilan de santé chaque matin", "Health check every morning"),
 ("Téléchargement des images des applis", "Downloading the app images"),
 ("Démarrage des 30 applis", "Starting the 30 apps"),
 ("Branchement de Radarr, Sonarr, Lidarr et Prowlarr", "Wiring Radarr, Sonarr, Lidarr and Prowlarr"),
 ("Jellyfin : profils, bibliothèques, transcodage matériel", "Jellyfin: profiles, libraries, hardware transcoding"),
 ("TV en direct par Internet (chaînes gratuites)", "Live TV over the Internet (free channels)"),
 ("Sous-titres (Bazarr), français d'abord", "Subtitles (Bazarr), French first"),
 ("Seerr : demandes de films et séries, acceptées d'office", "Seerr: movie and show requests, accepted at once"),
 ("Un seul compte pour tout (Authentik)", "One account for everything (Authentik)"),
 ("Le Pont : l'accueil de la famille", "The Deck: the family's home"),
 ("Tests de bout en bout : 30/30 ✅", "End-to-end tests: 30/30 ✅")]
FIN = r"""<script>
// Démo : à la place d'attendre le vrai serveur, l'installation défile (une étape par seconde), puis la suite de la visite
attendre = function () {
  const E = __ETAPES__, anglais = typeof en === "function" && en(), f = document.getElementById("fin");
  const ligne = document.createElement("div"), barre = document.createElement("div"), passer = document.createElement("button");
  barre.setAttribute("style", "height:10px;border-radius:6px;background:rgba(127,127,127,.25);overflow:hidden;margin:18px auto 8px;max-width:480px");
  barre.innerHTML = '<i style="display:block;height:100%;width:0;background:linear-gradient(90deg,#2563eb,#7c3aed);transition:width .6s"></i>';
  ligne.setAttribute("style", "min-height:3em;font-size:15px"); passer.className = "btn"; passer.textContent = anglais ? "⏩ Skip" : "⏩ Passer";
  f.append(barre, ligne, passer);
  let i = 0;
  const finir = () => {
    clearInterval(tic);
    f.innerHTML = `<div class="gros">🏴‍☠️</div><h2>${anglais ? "The ship is afloat!" : "Le navire est à flot !"}</h2>
      <p class="sous">${anglais ? "Installation done in 17 minutes (here: 30 seconds). The captain's password is shown on the server's screen; the family logs in with its own accounts."
        : "Installation finie en 17 minutes (ici : 30 secondes). Le mot de passe du capitaine s'affiche sur l'écran du serveur ; la famille se connecte avec ses propres comptes."}</p>
      <p><a class="btn p" href="connexion.html">${anglais ? "⚓ Board the ship" : "⚓ Monter à bord"}</a></p>`;
  };
  const tic = setInterval(() => {
    if (i >= E.length) return finir();
    const [fr, en_] = E[i++]; ligne.textContent = `[${i}/${E.length}] ${anglais ? en_ : fr}…`;
    barre.firstChild.style.width = Math.round(i / E.length * 100) + "%";
  }, 1100);
  passer.onclick = finir;
};
</script>
"""
SHIM_A = r"""<script>
(() => {
const A = __API__, vrai = window.fetch.bind(window);
const rep = (corps, code = 200) => Promise.resolve(new Response(JSON.stringify(corps), {status: code, headers: {"Content-Type": "application/json"}}));
window.fetch = (url, opt = {}) => {
  const u = String(url).split("?")[0], post = (opt.method || "GET").toUpperCase() === "POST";
  if (u.endsWith("/api/schema")) return rep(A);
  if (u.endsWith("/api/sauvegardes")) return rep({depots: [], neuf: true});
  if (u.endsWith("/api/terminer") && post) return rep({ok: true});
  if (/\/api\//.test(u)) return rep({erreur: "Démo : pas de sauvegarde à reprendre ici."}, 400);
  if (/\/abordage\//.test(u)) return rep({}, 404);
  return vrai(url, opt);
};
})();
</script>
"""
logos = os.path.join(ICI, "logos"); os.makedirs(logos, exist_ok=True)
for f in ("logo.svg", "logo-anime.webp", "logo-anime.svg"):
    src = os.path.join("/srv/containers/homer/icons", f)
    if os.path.exists(src): open(os.path.join(logos, f), "wb").write(open(src, "rb").read())
html = html.replace("/logos/", "logos/").replace('"/avatars/', '"../avatars/').replace("`/avatars/", "`../avatars/")
html = html.replace('<meta charset="utf-8">', '<meta charset="utf-8">\n' + SHIM_A.replace("__API__", json.dumps(API_ASSISTANT, ensure_ascii=False).replace("</", "<\\/")), 1)
html = html.replace("</body>", FIN.replace("__ETAPES__", json.dumps(ETAPES, ensure_ascii=False)) + "<script>(() => {\nconst EN = !/^fr/i.test((navigator.languages && navigator.languages[0]) || navigator.language || \"\") && !/arrmada_lang=fr/.test(document.cookie);\n" + SHIM.split("document.addEventListener", 1)[1].join(["document.addEventListener", ""]) + "</body>", 1)
html = html.replace("</body>", '<script src="visite.js"></script>\n</body>', 1)   # visite « Premiers pas » (demo/visite.js)
if NOM in html: sys.exit("assistant : nom du vrai navire resté dans la page")
open(os.path.join(ICI, "assistant.html"), "w", encoding="utf-8").write(html)
print("assistant.html", len(html) // 1024, "Ko")

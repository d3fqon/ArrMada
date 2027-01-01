#!/usr/bin/env python3
# Généré par __SCRIPT__ : torrents gratuits de C411, une catégorie après l'autre (C411_GRATUITS_VARIES), lancé par
# partage-ratio.sh toutes les 15 min pendant un freeleech de tout le site, dans le réseau des conteneurs.
#   c411-varie.py ADRESSE_IP classer : pose l'étiquette de famille (« gratuit-jeux »…) des torrents gratuits qui n'en ont pas
#   c411-varie.py ADRESSE_IP chasse GO_PAR_JOUR ADULTE(true|false) : en Turbo, les petits torrents très demandés et peu
#       partagés (catégorie « chasse », gratuits ou non), dans la limite du téléchargement du jour
#   c411-varie.py ADRESSE_IP PAR_JOUR TAILLE_MAX_GO PLACE_RESTANTE_GO ADULTE(true|false) [essai]
# Seulement les catégories que la bibliothèque ne prend pas d'elle-même (ni films, ni séries, ni musique, ni livres).
# Places du jour = PAR_JOUR moins les torrents gratuits déjà ajoutés depuis minuit ; elles vont aux catégories les moins
# servies jusqu'ici, une chacune avant d'en reprendre une. Dans une catégorie : le torrent le plus demandé et le plus
# populaire ; rien si personne n'en veut (INTERET_MIN), la place va à la catégorie suivante.
import json, os, re, sys, time, urllib.parse, urllib.request, uuid
import xml.etree.ElementTree as ET

ETAT = "__BASE__/debit/c411-varie.json"
ENV = "__ENV__"
HABITUELLES = {102000, 102010, 102030, 102060, 102070, 103000, 103010, 105000, 105070, 107000, 107020, 107030}
INTERET_MIN = 20
PAR_PASSAGE = 4   # le reste des places aux passages suivants

# Famille d'une catégorie (C411 : 10xxxx ; sinon Torznab), la première qui convient ; mêmes noms dans app.py et reglages.html
FAMILLES = (("adulte", 106000, 107000), ("adulte", 6000, 7000), ("jeux", 101000, 102000), ("jeux", 104050, 104051),
            ("formation", 104040, 104041), ("applications", 104000, 105000), ("spectacles", 102050, 102051),
            ("spectacles", 102080, 102100), ("films", 102000, 103000), ("audio", 103030, 103051), ("musique", 103000, 104000),
            ("sport", 105060, 105061), ("emissions", 105080, 105081), ("series", 105000, 106000), ("presse", 107010, 107011),
            ("livres", 107000, 108000), ("autre", 108000, 109000), ("jeux", 1000, 2000), ("jeux", 4050, 4051),
            ("applications", 4000, 5000), ("films", 2000, 3000), ("audio", 3030, 3031), ("musique", 3000, 4000),
            ("sport", 5060, 5061), ("series", 5000, 6000), ("presse", 7010, 7011), ("livres", 7000, 8000))

# Chasse à la demande : au moins tant de personnes qui attendent, au plus tant de sources, fichier petit
ATTENTE_MIN, SOURCES_MAX, CHASSE_TAILLE_MAX, CHASSE_PASSAGE = 8, 5, 10 * 10**9, 5
ip, classer, mode_chasse = sys.argv[1], sys.argv[2] == "classer", sys.argv[2] == "chasse"
if mode_chasse:
    budget, adulte = int(sys.argv[3]) * 10**9, sys.argv[4] == "true"
elif not classer:
    par_jour, taille_max, place = int(sys.argv[2]), int(sys.argv[3]) * 10**9, int(sys.argv[4]) * 2**30
    adulte, essai = sys.argv[5] == "true", sys.argv[6:] == ["essai"]
QB, PROWLARR, NOM = f"http://{ip}:8080/api/v2", f"http://{ip}:9696", "gluetun:9696"   # Prowlarr n'accepte que son nom, pas l'adresse IP
with open(ENV, encoding="utf-8") as f:
    cle = next((l.split("=", 1)[1].strip() for l in f if l.startswith("PROWLARR_API_KEY=")), "")


def log(m):
    print(f"[c411-varie] {m}", flush=True)


def lire(url, **k):
    with urllib.request.urlopen(urllib.request.Request(url, **k), timeout=90) as r:
        return r.read()


def prowlarr(chemin):
    return lire(PROWLARR + chemin, headers={"X-Api-Key": cle, "Host": NOM})


def famille(cats):
    # Catégories du site (10xxxx) d'abord : plus précises que les Torznab, données avec elles
    for c in sorted(cats, key=lambda c: -c):
        for nom, a, b in FAMILLES:
            if a <= c < b:
                return nom
    return "autre"


EXTENSIONS = {"musique": "mp3 flac m4a ogg opus wav ape", "audio": "m4b", "livres": "epub pdf cbz cbr mobi azw3", "autre": "stl 3mf obj",
              "jeux": "nsp xci pkg nsz rvz wbfs cia 3ds nds gba nes sfc iso", "applications": "exe msi apk dmg ipa deb appimage"}


def deviner(t):
    """D'après le plus gros fichier et le nom, quand le site ne le retrouve pas."""
    fichiers = json.loads(lire(QB + "/torrents/files?hash=" + t["hash"]))
    gros = max(fichiers, key=lambda f: f["size"], default={"name": ""})["name"].lower()
    ext = gros.rsplit(".", 1)[-1]
    if re.search(r"(?:^|[^a-z])xxx(?:[^a-z]|$)", (t["name"] + " " + gros).lower()):
        return "adulte"
    for f, liste in EXTENSIONS.items():
        if ext in liste.split():
            return f
    if ext in ("mkv", "mp4", "avi", "ts", "m4v", "wmv"):
        return "series" if re.search(r"s\d\d(?:e\d\d)?(?:[^a-z0-9]|$)", (t["name"] + " " + gros).lower()) else "films"
    return "autre"


def etiqueter():
    """Torrents gratuits sans étiquette de famille : pris par autobrr, qui ne dit pas la catégorie. Retrouvés sur les
    trackers privés (même nom ou même taille à l'octet), sinon devinés ; étiquette à changer dans qBittorrent si besoin."""
    sans = [t for t in json.loads(lire(QB + "/torrents/info?category=freeleech")) if "gratuit-" not in t["tags"]]
    if not sans:
        return
    sites = [i["id"] for i in json.loads(prowlarr("/api/v1/indexer")) if i.get("enable") and i.get("privacy") != "public"]
    cle_nom = lambda n: re.sub(r"[^a-z0-9]", "", re.sub(r"\.(mkv|mp4|avi|iso|zip|rar|pdf|epub)$", "", n.lower()))
    for t in sans[:10]:
        num = [int(x) for x in t["tags"].replace(" ", "").split(",") if x.isdigit()]
        if not num:
            q = urllib.parse.urlencode([("query", " ".join(re.findall(r"\w+", t["name"])[:12])), ("type", "search")] + [("indexerIds", i) for i in sites])
            res = json.loads(prowlarr("/api/v1/search?" + q))
            num = next(([c["id"] for c in x.get("categories", [])] for x in res
                        if x.get("size") == t["size"] or cle_nom(x.get("title", "")) == cle_nom(t["name"])), [])
            time.sleep(1)
        f = famille(num) if num else deviner(t)
        lire(QB + "/torrents/addTags", data=urllib.parse.urlencode({"hashes": t["hash"], "tags": "gratuit-" + f}).encode())
        log(f"étiquette « gratuit-{f} » : {t['name'][:80]}")


def interet(attendent, sources, prises):
    """Ceux qui attendent le fichier comptent le plus (c'est à eux qu'on envoie) ; la popularité est plafonnée : mille
    sources déjà là ne laissent rien à envoyer."""
    return 5 * attendent + min(sources, 200) + 2 * min(prises, 100)


def annonces(site, cat):
    """Dernières annonces de la catégorie : (attendent, sources, prises, facteur de décompte, titre, taille, lien, identifiant)."""
    lus = []
    for it in ET.fromstring(prowlarr(f"/{site}/api?t=search&cat={cat}")).iter("item"):
        a = {x.get("name"): x.get("value") for x in it if x.tag.endswith("attr")}
        enc = it.find("enclosure")
        lus.append((int(a.get("seeders") or 0), int(a.get("peers") or 0), int(a.get("grabs") or it.findtext("grabs") or 0),
                    float(a.get("downloadvolumefactor") or 1), it.findtext("title") or "?", int(it.findtext("size") or 0),
                    (enc.get("url") if enc is not None else None) or it.findtext("link") or "", it.findtext("guid") or ""))
    # Prowlarr compte deux fois les sources de C411 dans « peers » (sources + ce que C411 donne, sources comprises) :
    # retirées deux fois, sauf si une ligne montre que ce n'est plus le cas.
    fois = 2 if all(p >= 2 * s for s, p, *_ in lus) else 1
    return [(max(pairs - fois * sources, 0), sources, prises, facteur, titre, taille, lien, ident or lien)
            for sources, pairs, prises, facteur, titre, taille, lien, ident in lus
            if sources and lien.startswith(f"http://{NOM}/")]   # liens donnés par Prowlarr (il va chercher le fichier par le VPN) seulement


def offres(site, cat):
    """Torrents gratuits de la catégorie : (intérêt, attendent, sources, titre, taille, lien, identifiant), le meilleur d'abord."""
    res = [(interet(a, s, p), a, s, titre, taille, lien, ident) for a, s, p, facteur, titre, taille, lien, ident in annonces(site, cat)
           if facteur == 0 and interet(a, s, p) >= INTERET_MIN and 0 < taille <= taille_max]
    return sorted(res, key=lambda r: -r[0])   # à égalité : l'ordre du site


def ajouter(lien, cat, categorie="freeleech", etiquettes=None):
    torrent = prowlarr(lien.removeprefix(f"http://{NOM}"))
    if not torrent.startswith(b"d"):
        raise ValueError("le site n'a pas donné de fichier torrent")
    b = uuid.uuid4().hex
    corps = b"".join(f'--{b}\r\nContent-Disposition: form-data; name="{n}"\r\n\r\n{v}\r\n'.encode() for n, v in (
        ("category", categorie), ("savepath", f"/data/downloads/{categorie}"), ("tags", etiquettes or f"c411-varie,{cat},gratuit-{famille([cat])}")))
    corps += f'--{b}\r\nContent-Disposition: form-data; name="torrents"; filename="t.torrent"\r\nContent-Type: application/x-bittorrent\r\n\r\n'.encode()
    corps += torrent + f"\r\n--{b}--\r\n".encode()
    rep = lire(QB + "/torrents/add", data=corps, headers={"Content-Type": f"multipart/form-data; boundary={b}"}).decode(errors="replace")
    if rep.startswith("Fails"):
        raise ValueError("refusé par qBittorrent (déjà présent ?)")


def indexeur():
    return next((i for i in json.loads(prowlarr("/api/v1/indexer")) if i.get("enable") and str(i.get("definitionName", "")).lower() == "c411"), None)


def chasser():
    """Petits torrents très attendus et peu partagés : le plus de personnes par source d'abord, le plus petit à égalité."""
    try:
        with open(ETAT, encoding="utf-8") as f:
            etat = json.load(f)
    except (OSError, ValueError):
        etat = {}
    vus = etat.setdefault("vus", [])
    torrents = json.loads(lire(QB + "/torrents/info"))
    j = time.localtime()
    minuit = time.mktime((j.tm_year, j.tm_mon, j.tm_mday, 0, 0, 0, 0, 0, -1))
    chasse = [t for t in torrents if t["category"] == "chasse"]
    reste = budget - sum(t["size"] for t in chasse if t["added_on"] >= minuit)
    site = indexeur() if reste > 0 else None
    if not site:
        return
    noms = {t["name"].lower() for t in torrents}
    choix, rates = {}, 0
    for cat in [2000, 5000, 3000, 7000, 4000, 1000] + ([6000] if adulte else []):
        try:
            for a, s, _, facteur, titre, taille, lien, ident in annonces(site["id"], cat):
                if a >= ATTENTE_MIN and s <= SOURCES_MAX and 0 < taille <= CHASSE_TAILLE_MAX and ident not in vus and titre.lower() not in noms:
                    choix[ident] = (-a / (s + 1), taille, titre, lien, facteur)
        except (OSError, ET.ParseError, ValueError) as e:
            log(f"chasse : recherche ratée ({type(e).__name__}).")
            rates += 1
            if rates >= 3:
                break
        time.sleep(1)
    pris = 0
    for ident, (note, taille, titre, lien, facteur) in sorted(choix.items(), key=lambda c: c[1][:2]):
        if pris >= CHASSE_PASSAGE:
            break
        if taille > reste:
            continue
        try:
            ajouter(lien, 0, "chasse", "chasse")
        except (OSError, ValueError) as e:
            log(f"chasse : « {titre[:60]} » non ajouté ({type(e).__name__}).")
            vus.append(ident)
            continue
        pris += 1
        reste -= taille
        vus.append(ident)
        log(f"chasse : « {titre[:80]} » ({taille / 1e9:.1f} Go)")
    if pris:
        log(f"chasse, bilan : {len(chasse)} torrent(s) déjà en partage, {sum(t['downloaded'] for t in chasse) / 1e9:.1f} Go pris, "
            f"{sum(t['uploaded'] for t in chasse) / 1e9:.1f} Go envoyés.")
    etat["vus"] = vus[-5000:]
    with open(ETAT + ".tmp", "w", encoding="utf-8") as f:
        json.dump(etat, f)
    os.replace(ETAT + ".tmp", ETAT)


def main():
    try:
        with open(ETAT, encoding="utf-8") as f:
            etat = json.load(f)
    except (OSError, ValueError):
        etat = {}
    servies, vus = etat.setdefault("servies", {}), etat.setdefault("vus", [])
    torrents = json.loads(lire(QB + "/torrents/info"))
    j = time.localtime()
    minuit = time.mktime((j.tm_year, j.tm_mon, j.tm_mday, 0, 0, 0, 0, 0, -1))
    reste = par_jour - sum(t["category"] == "freeleech" and t["added_on"] >= minuit for t in torrents)
    if essai:
        reste = par_jour
    if reste <= 0:
        return
    site = next((i for i in json.loads(prowlarr("/api/v1/indexer")) if i.get("enable") and str(i.get("definitionName", "")).lower() == "c411"), None)
    if not site:
        return
    cats = {c["id"]: c["name"] for c in site["capabilities"]["categories"]
            if c["id"] >= 100000 and c["id"] not in HABITUELLES and not 106000 <= c["id"] < 107000}
    if adulte:   # les catégories adultes comptent pour une seule
        cats[6000] = "Adulte"
    noms = {t["name"].lower() for t in torrents}
    libre, pris, rates, but = place, 0, 0, min(reste, 100 if essai else PAR_PASSAGE)
    for cat in sorted(cats, key=lambda c: (servies.get(str(c), [0, 0]), c < 100000, c)):   # moins servie, puis servie il y a le plus longtemps ; adulte en dernier
        if pris >= but:
            break
        if rates >= 3:   # site injoignable : on n'insiste pas sur les autres catégories
            log("C411 injoignable : nouvel essai au prochain passage.")
            break
        try:
            choix = [o for o in offres(site["id"], cat) if o[6] not in vus and o[3].lower() not in noms and o[4] <= libre]
        except (OSError, ET.ParseError, ValueError) as e:
            log(f"{cats[cat]} : recherche ratée ({type(e).__name__}).")
            rates += 1
            time.sleep(1)
            continue
        rates = 0
        for _, attendent, sources, titre, taille, lien, ident in choix[:3]:
            if essai:
                log(f"essai : {cats[cat]} : {titre[:70]} ({taille / 1e9:.1f} Go, {attendent} en attente, {sources} source(s))")
                pris += 1
                break
            vus.append(ident)   # un essai par torrent, même raté
            try:
                ajouter(lien, cat)
            except (OSError, ValueError) as e:
                log(f"{cats[cat]} : un torrent non ajouté ({e if type(e) is ValueError else type(e).__name__}).")
                continue
            servies[str(cat)] = [servies.get(str(cat), [0, 0])[0] + 1, int(time.time())]
            libre -= taille
            pris += 1
            log(f"{cats[cat]} : {titre} ({taille / 1e9:.1f} Go, {attendent} en attente, {sources} source(s)) ; {reste - pris} place(s) restante(s) aujourd'hui.")
            break
        time.sleep(1)   # ménage le site
    if not essai:
        etat["vus"] = vus[-3000:]
        with open(ETAT + ".tmp", "w", encoding="utf-8") as f:
            json.dump(etat, f, ensure_ascii=False)
        os.replace(ETAT + ".tmp", ETAT)


try:
    etiqueter() if classer else chasser() if mode_chasse else main()
except (OSError, ValueError, KeyError) as e:   # jamais l'adresse (elle porte la clé)
    log(f"passage reporté ({type(e).__name__}).")

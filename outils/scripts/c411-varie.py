#!/usr/bin/env python3
# Généré par __SCRIPT__ : torrents gratuits de C411, une catégorie après l'autre (C411_GRATUITS_VARIES), lancé par
# partage-ratio.sh toutes les 15 min pendant un freeleech de tout le site, dans le réseau des conteneurs.
#   c411-varie.py ADRESSE_IP PAR_JOUR TAILLE_MAX_GO PLACE_RESTANTE_GO ADULTE(true|false) [essai]
# Seulement les catégories que la bibliothèque ne prend pas d'elle-même (ni films, ni séries, ni musique, ni livres).
# Places du jour = PAR_JOUR moins les torrents gratuits déjà ajoutés depuis minuit ; elles vont aux catégories les moins
# servies jusqu'ici, une chacune avant d'en reprendre une.
import json, os, sys, time, urllib.request, uuid
import xml.etree.ElementTree as ET

ETAT = "__BASE__/debit/c411-varie.json"
ENV = "__ENV__"
HABITUELLES = {102000, 102010, 102030, 102060, 102070, 103000, 103010, 105000, 105070, 107000, 107020, 107030}
PAR_PASSAGE = 4   # le reste des places aux passages suivants

ip, par_jour, taille_max, place = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]) * 10**9, int(sys.argv[4]) * 2**30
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


def offres(site, cat):
    """Torrents gratuits de la catégorie : (demandeurs, date, titre, taille, lien, identifiant), le plus demandé d'abord."""
    res = []
    for it in ET.fromstring(prowlarr(f"/{site}/api?t=search&cat={cat}")).iter("item"):
        a = {x.get("name"): x.get("value") for x in it if x.tag.endswith("attr")}
        enc = it.find("enclosure")
        lien = (enc.get("url") if enc is not None else None) or it.findtext("link") or ""
        taille, sources = int(it.findtext("size") or 0), int(a.get("seeders") or 0)
        # Liens donnés par Prowlarr (il va chercher le fichier par le VPN) seulement
        if float(a.get("downloadvolumefactor") or 1) == 0 and sources and 0 < taille <= taille_max and lien.startswith(f"http://{NOM}/"):
            res.append((max(int(a.get("peers") or 0) - sources, 0), it.findtext("title") or "?", taille, lien, it.findtext("guid") or lien))
    return sorted(res, key=lambda r: -r[0])   # à égalité : l'ordre du site


def ajouter(lien, cat):
    torrent = prowlarr(lien.removeprefix(f"http://{NOM}"))
    if not torrent.startswith(b"d"):
        raise ValueError("le site n'a pas donné de fichier torrent")
    b = uuid.uuid4().hex
    corps = b"".join(f'--{b}\r\nContent-Disposition: form-data; name="{n}"\r\n\r\n{v}\r\n'.encode() for n, v in (
        ("category", "freeleech"), ("savepath", "/data/downloads/freeleech"), ("tags", f"c411-varie,{cat}")))
    corps += f'--{b}\r\nContent-Disposition: form-data; name="torrents"; filename="t.torrent"\r\nContent-Type: application/x-bittorrent\r\n\r\n'.encode()
    corps += torrent + f"\r\n--{b}--\r\n".encode()
    rep = lire(QB + "/torrents/add", data=corps, headers={"Content-Type": f"multipart/form-data; boundary={b}"}).decode(errors="replace")
    if rep.startswith("Fails"):
        raise ValueError("refusé par qBittorrent (déjà présent ?)")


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
    libre, pris, but = place, 0, min(reste, 100 if essai else PAR_PASSAGE)
    for cat in sorted(cats, key=lambda c: (servies.get(str(c), [0, 0]), c < 100000, c)):   # moins servie, puis servie il y a le plus longtemps ; adulte en dernier
        if pris >= but:
            break
        try:
            choix = [o for o in offres(site["id"], cat) if o[4] not in vus and o[1].lower() not in noms and o[2] <= libre]
        except (OSError, ET.ParseError, ValueError) as e:
            log(f"{cats[cat]} : recherche ratée ({type(e).__name__}).")
            continue
        for demandeurs, titre, taille, lien, ident in choix[:3]:
            if essai:
                log(f"essai : {cats[cat]} : {titre[:70]} ({taille / 1e9:.1f} Go, {demandeurs} demandeur(s))")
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
            log(f"{cats[cat]} : {titre} ({taille / 1e9:.1f} Go) ; {reste - pris} place(s) restante(s) aujourd'hui.")
            break
        time.sleep(1)   # ménage le site
    if not essai:
        etat["vus"] = vus[-3000:]
        with open(ETAT + ".tmp", "w", encoding="utf-8") as f:
            json.dump(etat, f, ensure_ascii=False)
        os.replace(ETAT + ".tmp", ETAT)


try:
    main()
except (OSError, ValueError, KeyError) as e:   # jamais l'adresse (elle porte la clé)
    log(f"passage reporté ({type(e).__name__}).")

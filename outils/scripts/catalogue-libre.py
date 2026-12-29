#!/usr/bin/env python3
# catalogue-libre — œuvres libres de droit ajoutées petit à petit à la médiathèque. Généré par __SCRIPT__ ; lancé chaque
# nuit par catalogue-libre.timer (à la main : systemctl --user start catalogue-libre ; journal :
# journalctl _SYSTEMD_USER_UNIT=catalogue-libre.service). Uniquement des sources légales, sans compte ni clé :
#   - films et courts métrages : le catalogue de WikiFlix, c'est-à-dire Wikidata (films du domaine public, vidéo sur
#     Wikimedia Commons ou Internet Archive), les plus connus d'abord -> bibliothèque Jellyfin « Films libres » ;
#   - musique : albums sous licence Creative Commons des labels en ligne (Internet Archive, collection netlabels),
#     les plus écoutés d'abord -> Navidrome (musique/Libre) ;
#   - livres : classiques du domaine public en français (Projet Gutenberg, via Gutendex) -> Calibre-Web.
# Garde-fous : une limite de place (CATALOGUE_LIBRE_GO), et jamais au-delà de SEUIL % du disque (sous le seuil du ménage,
# pour ne jamais pousser au ménage les films de la famille). Chaque œuvre est marquée (.arrmada-libre, avec sa source et
# sa licence) ; une œuvre déjà proposée n'est jamais reprise, même supprimée à la main.
# Usage : catalogue-libre.py [ajouter|etat|retirer]   (CATALOGUE_LIBRE_ESSAI=1 : montre sans rien télécharger)
import json, os, re, shutil, subprocess, sys, time, urllib.error, urllib.parse, urllib.request

MEDIA = "__MEDIA__"
BASE = "__BASE__"
GO_MAX = float(os.environ.get("CATALOGUE_LIBRE_GO", "__GO__"))
SEUIL = int(os.environ.get("CATALOGUE_LIBRE_SEUIL", "__SEUIL__"))
ESSAI = os.environ.get("CATALOGUE_LIBRE_ESSAI") == "1"
PAR_PASSAGE = {k: int(os.environ.get("CATALOGUE_LIBRE_" + k.upper(), v)) for k, v in (("films", "6"), ("albums", "4"), ("livres", "10"))}
FILM_MAX = 4e9                     # un film plus gros (4K de restauration…) est sauté : place et débit
ALBUM_MAX = 6e8
FILMS = os.path.join(MEDIA, "libres", "films")
MUSIQUE = os.path.join(MEDIA, "musique", "Libre")
ETAT_F = os.path.join(BASE, "catalogue-libre", "etat.json")
MARQUE = ".arrmada-libre"
UA = "ArrMada-catalogue-libre/1.0 (mediatheque familiale, logiciel libre)"


def log(m): print("[catalogue-libre] " + m, flush=True)


def lire(url, delai=60, donnees=None):
    req = urllib.request.Request(url, data=donnees, headers={"User-Agent": UA, "Accept": "application/json"})
    with urllib.request.urlopen(req, timeout=delai) as r:
        return r.read()


def jlire(url, delai=60):
    return json.loads(lire(url, delai))


def definitif(x):
    """Échec qui ne se réglera pas tout seul (fichier absent, trop gros, vide) : l'œuvre est écartée pour de bon.
    Les autres (site en panne, délai dépassé) sont réessayés une autre nuit."""
    if isinstance(x, ValueError): return True
    return isinstance(x, urllib.error.HTTPError) and 400 <= x.code < 500 and x.code != 429


def etat():
    try: return json.load(open(ETAT_F))
    except (OSError, ValueError): return {"films": {}, "albums": {}, "livres": {}, "page_albums": 0}


def sauver(e):
    os.makedirs(os.path.dirname(ETAT_F), exist_ok=True)
    t = ETAT_F + ".tmp"; json.dump(e, open(t, "w"), ensure_ascii=False, indent=0); os.replace(t, ETAT_F)


def taille(d):
    n = 0
    for r, _, fs in os.walk(d):
        for f in fs:
            try: n += os.path.getsize(os.path.join(r, f))
            except OSError: pass
    return n


def place_ok(octets):
    """Vrai si on peut ajouter « octets » : sous la limite du catalogue ET sous SEUIL % du disque."""
    if taille(FILMS) + taille(MUSIQUE) + octets > GO_MAX * 1e9: return False
    s = os.statvfs(MEDIA); total = s.f_blocks * s.f_frsize; libre = s.f_bavail * s.f_frsize
    return (total - libre + octets) / total * 100 < SEUIL


def nom_sur(t):
    t = re.sub(r'[\\/:*?"<>|\x00-\x1f]', " ", t).strip().rstrip(".")
    return re.sub(r"\s+", " ", t)[:120] or "Sans titre"


def telecharger(url, dest, maxi):
    part = dest + ".part"
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=120) as r, open(part, "wb") as f:
        n = 0
        while True:
            b = r.read(1 << 20)
            if not b: break
            n += len(b)
            if n > maxi: raise ValueError("trop gros")
            f.write(b)
    if n < 100000: os.remove(part); raise ValueError("fichier vide")
    os.replace(part, dest)
    return n


# --- Films (Wikidata : ce que montre WikiFlix) -------------------------------------------------------------------
REQUETE = """SELECT ?f ?fr ?en ?annee ?video ?ia ?tmdb ?liens WHERE {
  VALUES ?type { wd:Q11424 wd:Q24862 }
  ?f wdt:P31 ?type ; wdt:P6216 wd:Q19652 ; wikibase:sitelinks ?liens .
  { ?f wdt:P10 ?video } UNION { ?f wdt:P724 ?ia }
  OPTIONAL { ?f wdt:P577 ?d . BIND(YEAR(?d) AS ?annee) }
  OPTIONAL { ?f wdt:P4947 ?tmdb }
  OPTIONAL { ?f rdfs:label ?fr FILTER(LANG(?fr) = "fr") }
  OPTIONAL { ?f rdfs:label ?en FILTER(LANG(?en) = "en") }
} ORDER BY DESC(?liens) LIMIT 4000"""


def catalogue_films():
    url = "https://query.wikidata.org/sparql?" + urllib.parse.urlencode({"query": REQUETE, "format": "json"})
    films = {}
    for b in jlire(url, 180)["results"]["bindings"]:
        q = b["f"]["value"].rsplit("/", 1)[1]
        v = lambda k: b.get(k, {}).get("value", "")
        f = films.setdefault(q, {"q": q, "titre": (v("fr") or v("en")) if "__L__" == "fr" else (v("en") or v("fr")), "annee": v("annee"), "tmdb": v("tmdb"), "commons": "", "ia": []})
        if v("video") and not f["commons"]: f["commons"] = urllib.parse.unquote(v("video").rsplit("/", 1)[1])
        if v("ia") and v("ia") not in f["ia"]: f["ia"].append(v("ia"))
    return [f for f in films.values() if f["titre"] and not re.fullmatch(r"Q\d+", f["titre"])]


def source_commons(nom):
    r = jlire("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(
        {"action": "query", "titles": "File:" + nom, "prop": "imageinfo", "iiprop": "size|url", "format": "json"}))
    for p in r.get("query", {}).get("pages", {}).values():
        for i in p.get("imageinfo", []):
            return i["url"], i.get("size", 0), "https://commons.wikimedia.org/wiki/File:" + urllib.parse.quote(nom), "Wikimedia Commons"
    return None


def source_ia(ident):
    m = jlire("https://archive.org/metadata/" + urllib.parse.quote(ident))
    vids = [f for f in m.get("files", []) if re.search(r"\.(mp4|mkv|webm|ogv|avi|mpe?g)$", f.get("name", ""), re.I) and f.get("size")]
    if not vids: return None
    orig = [f for f in vids if f.get("source") == "original" and int(f["size"]) <= FILM_MAX]
    deriv = [f for f in vids if f.get("source") != "original" and int(f["size"]) <= FILM_MAX and "h.264" in f.get("format", "").lower()]
    f = max(orig or deriv or [{"size": "0"}], key=lambda x: int(x["size"]))
    if not f.get("name"): return None
    return ("https://archive.org/download/%s/%s" % (urllib.parse.quote(ident), urllib.parse.quote(f["name"])), int(f["size"]),
            "https://archive.org/details/" + ident, "Internet Archive")


def ajouter_films(e):
    n = 0
    try: films = catalogue_films()
    except Exception as x: log(f"Films : Wikidata injoignable ({x}), essai à la prochaine nuit."); return
    for f in films:
        if n >= PAR_PASSAGE["films"]: break
        if f["q"] in e["films"]: continue
        try:
            src = source_commons(f["commons"]) if f["commons"] else None
            # bande-annonce ou extrait relié au film par Wikidata : pas le film lui-même
            if src and (src[1] < 4e7 or re.search(r"trailer|bande.annonce|teaser|extrait|scene", f["commons"], re.I)): src = None
            for ident in ([] if src else f["ia"][:3]):
                src = source_ia(ident)
                if src: break
        except Exception as x:
            log(f"Films : « {f['titre']} » : source injoignable ({x})"); continue      # pas noté : réessayé plus tard
        if not src: e["films"][f["q"]] = "sans fichier"; continue
        url, octets, page, hote = src
        if octets > FILM_MAX: e["films"][f["q"]] = "trop gros"; continue
        if not place_ok(octets): log("Films : limite de place atteinte, rien de plus pour l'instant."); return
        nom = nom_sur(f"{f['titre']} ({f['annee']})" if f["annee"] else f["titre"])
        dossier = os.path.join(FILMS, nom + (f" [tmdbid-{f['tmdb']}]" if f["tmdb"] else ""))
        ext = os.path.splitext(urllib.parse.urlparse(url).path)[1].lower() or ".mp4"
        if ESSAI: log(f"Essai : film « {nom} » ({octets / 1e9:.1f} Go, {hote})"); n += 1; continue
        neuf = not os.path.isdir(dossier)   # dossier déjà là (déposé à la main) : jamais effacé
        try:
            os.makedirs(dossier, exist_ok=True)
            telecharger(url, os.path.join(dossier, nom + ext), FILM_MAX)
            with open(os.path.join(dossier, MARQUE), "w") as m:
                m.write(f"Œuvre du domaine public (Wikidata {f['q']}, https://www.wikidata.org/wiki/{f['q']}).\nSource : {page}\n")
            e["films"][f["q"]] = "ok"; n += 1; log(f"Film ajouté : « {nom} » ({octets / 1e9:.1f} Go, {hote})")
        except Exception as x:
            if neuf: shutil.rmtree(dossier, ignore_errors=True)
            log(f"Films : « {nom} » non téléchargé ({x})")
            if definitif(x): e["films"][f["q"]] = "échec"
            else: return   # source en panne : la suite une autre nuit
        sauver(e)


# --- Musique (labels en ligne sous Creative Commons, Internet Archive) ------------------------------------------
def ajouter_albums(e):
    n, essais = 0, 0
    while n < PAR_PASSAGE["albums"] and essais < 3:
        essais += 1
        q = "collection:netlabels AND mediatype:audio AND licenseurl:*creativecommons*"
        url = "https://archive.org/advancedsearch.php?" + urllib.parse.urlencode(
            [("q", q), ("fl[]", "identifier"), ("fl[]", "title"), ("fl[]", "creator"), ("fl[]", "licenseurl"),
             ("sort[]", "downloads desc"), ("rows", "50"), ("page", str(e.get("page_albums", 0) + 1)), ("output", "json")])
        try: docs = jlire(url)["response"]["docs"]
        except Exception as x: log(f"Musique : Internet Archive injoignable ({x})."); return
        if not docs: return
        for d in docs:
            if n >= PAR_PASSAGE["albums"]: break
            i = d["identifier"]
            if i in e["albums"]: continue
            try: m = jlire("https://archive.org/metadata/" + urllib.parse.quote(i))
            except Exception as x: log(f"Musique : {i} injoignable ({x})"); continue
            pistes = [f for f in m.get("files", []) if f.get("format") in ("VBR MP3", "MP3", "320Kbps MP3", "256Kbps MP3") and f.get("size")]
            vu, uniques = set(), []
            for p in sorted(pistes, key=lambda x: x["name"]):      # une seule version de chaque piste
                cle = re.sub(r"(_vbr)?\.mp3$", "", p["name"], flags=re.I)
                if cle not in vu: vu.add(cle); uniques.append(p)
            octets = sum(int(p["size"]) for p in uniques)
            if not uniques or octets > ALBUM_MAX: e["albums"][i] = "sans pistes" if not uniques else "trop gros"; continue
            if not place_ok(octets): log("Musique : limite de place atteinte."); return
            un = lambda x: (x[0] if isinstance(x, list) and x else x) or ""
            art = nom_sur(str(un(d.get("creator")) or un(m.get("metadata", {}).get("creator")) or "Artistes divers"))
            alb = nom_sur(str(un(d.get("title")) or i))
            dossier = os.path.join(MUSIQUE, art, alb)
            if ESSAI: log(f"Essai : album « {alb} » de {art} ({len(uniques)} pistes, {octets / 1e6:.0f} Mo)"); n += 1; e["albums"][i] = "essai"; continue
            neuf = not os.path.isdir(dossier)
            try:
                os.makedirs(dossier, exist_ok=True)
                for p in uniques:
                    telecharger("https://archive.org/download/%s/%s" % (urllib.parse.quote(i), urllib.parse.quote(p["name"])),
                                os.path.join(dossier, nom_sur(os.path.basename(p["name"]))), ALBUM_MAX)
                img = [f for f in m.get("files", []) if f.get("format") in ("JPEG", "PNG", "Item Image") and int(f.get("size", 0) or 0) < 5e6]
                if img:
                    try: telecharger("https://archive.org/download/%s/%s" % (urllib.parse.quote(i), urllib.parse.quote(img[0]["name"])),
                                     os.path.join(dossier, "folder" + os.path.splitext(img[0]["name"])[1].lower()), 5e6)
                    except Exception: pass
                with open(os.path.join(dossier, MARQUE), "w") as f:
                    f.write(f"Licence : {d.get('licenseurl', '?')}\nSource : https://archive.org/details/{i}\nArtiste : {art}\n")
                e["albums"][i] = "ok"; n += 1; log(f"Album ajouté : « {alb} » de {art} ({len(uniques)} pistes)")
            except Exception as x:
                if neuf: shutil.rmtree(dossier, ignore_errors=True)
                log(f"Musique : « {alb} » non téléchargé ({x})")
                if definitif(x): e["albums"][i] = "échec"
                else: return
            sauver(e)
        else:
            e["page_albums"] = e.get("page_albums", 0) + 1   # page épuisée : la suivante au prochain tour
            continue
        break


# --- Livres (Projet Gutenberg, en français) ---------------------------------------------------------------------
def ajouter_livres(e):
    n, url = 0, "https://gutendex.com/books/?languages=__L__&sort=popular&mime_type=application%2Fepub"
    while url and n < PAR_PASSAGE["livres"]:
        try: r = jlire(url, 120)
        except Exception as x: log(f"Livres : Gutendex injoignable ({x})."); return
        for b in r.get("results", []):
            if n >= PAR_PASSAGE["livres"]: break
            gid = str(b["id"])
            if gid in e["livres"]: continue
            titre = re.sub(r"\s*\$[a-z]\s*", " ", b.get("title", "?"))[:80]
            if ESSAI: log(f"Essai : livre « {titre} »"); n += 1; e["livres"][gid] = "essai"; continue
            try:
                dl, err = b"", None
                for u in (f"https://www.gutenberg.org/cache/epub/{gid}/pg{gid}-images-3.epub",      # site, puis son miroir officiel
                          f"https://gutenberg.pglaf.org/cache/epub/{gid}/pg{gid}-images-3.epub"):
                    try: dl = urllib.request.urlopen(urllib.request.Request(u, headers={"User-Agent": UA}), timeout=120).read(); break
                    except Exception as x: err = x
                if not dl: raise err
                if len(dl) < 20000: raise ValueError("fichier vide")
                subprocess.run(["podman", "exec", "-i", "-u", "abc", "calibreweb", "sh", "-c", 'cat > "$1"', "_",
                                f"/cwa-book-ingest/arrmada-libre-{gid}.epub"], input=dl, check=True, timeout=120)
                e["livres"][gid] = "ok"; n += 1; log(f"Livre ajouté : « {titre} »")
            except Exception as x:
                log(f"Livres : « {titre} » non ajouté ({x})")
                if definitif(x): e["livres"][gid] = "échec"
                else: sauver(e); return   # Gutenberg en panne : la suite une autre nuit
            sauver(e)
            time.sleep(2)   # Gutenberg demande de ne pas enchaîner les téléchargements
        url = r.get("next")


def rafraichir():
    """Jellyfin et Navidrome voient les nouveautés (sinon : à leur prochain passage)."""
    try:
        cle = [l.split("=", 1)[1].strip() for l in open(os.path.join(BASE, ".env.generated")) if l.startswith("JELLYFIN_API_KEY=")]
        if cle and cle[0]:
            urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:8096/Library/Refresh", data=b"", method="POST",
                                   headers={"Authorization": f'MediaBrowser Token="{cle[0]}"'}), timeout=30)
    except Exception: pass


SORTES = ("films", "musique", "livres")
TYPES = set(os.environ.get("CATALOGUE_TYPES", " ".join(SORTES)).split())   # sortes voulues (réglages CATALOGUE_FILMS…)
CLE_ETAT = {"films": "films", "musique": "albums", "livres": "livres"}


def present(e, k):
    if k == "livres": return any(v == "ok" for v in e["livres"].values())
    d = FILMS if k == "films" else MUSIQUE
    return any(MARQUE in fs for r, ds, fs in os.walk(d))


def retirer_dossier(d):
    for r, ds, fs in os.walk(d, topdown=False):
        if MARQUE in fs: shutil.rmtree(r, ignore_errors=True)
    for r, ds, fs in os.walk(d, topdown=False):
        if r != d and os.path.isdir(r) and not os.listdir(r): os.rmdir(r)


def retirer_livres(e):
    """Classiques du catalogue retirés de Calibre-Web, reconnus à leur adresse Gutenberg. Rend le nombre retiré."""
    gids = sorted(g for g, v in e["livres"].items() if v == "ok")
    if not gids: return 0
    code = ("import sqlite3, sys\nc = sqlite3.connect('file:/calibre-library/metadata.db?mode=ro', uri=True)\ng = set(sys.argv[1].split(','))\n"
            "print(','.join(str(b) for b, v in c.execute(\"select book, val from identifiers where type = 'url' and val like '%gutenberg.org/%'\") "
            "if v.rstrip('/').rsplit('/', 1)[-1] in g))")
    try:
        r = subprocess.run(["podman", "exec", "calibreweb", "/lsiopy/bin/python3", "-c", code, ",".join(gids)], capture_output=True, text=True, timeout=120)
        ids = r.stdout.strip()
        if r.returncode: return -1
        if ids and subprocess.run(["podman", "exec", "-u", "abc", "calibreweb", "calibredb", "remove", ids, "--permanent", "--with-library",
                                   "/calibre-library"], capture_output=True, timeout=900).returncode: return -1
        return len(ids.split(",")) if ids else 0
    except (OSError, subprocess.TimeoutExpired): return -1


def retirer(e, sortes):
    """Retire ces sortes du catalogue et oublie leur historique : recochées, elles reviennent depuis le début."""
    fait = []
    if "films" in sortes: retirer_dossier(FILMS); fait.append("films")
    if "musique" in sortes: retirer_dossier(MUSIQUE); fait.append("musique")
    if "livres" in sortes:
        n = retirer_livres(e)
        if n < 0: log("Livres : Calibre-Web injoignable, retrait remis au prochain passage."); sortes = sortes - {"livres"}
        else: fait.append(f"{n} livre(s)")
    for k in sortes:
        e[CLE_ETAT[k]] = {}
        if k == "musique": e["page_albums"] = 0
    if not ESSAI: sauver(e)
    if fait: log("Catalogue libre : retiré(s) : " + ", ".join(fait) + ".")
    rafraichir()


def main():
    action = sys.argv[1] if len(sys.argv) > 1 else "ajouter"
    e = etat()
    if action == "etat":
        for k in ("films", "albums", "livres"):
            ok = sum(1 for v in e[k].values() if v == "ok")
            print(f"{k} : {ok} ajouté(s), {len(e[k]) - ok} écarté(s) ou en échec")
        print(f"place : films {taille(FILMS) / 1e9:.1f} Go, musique {taille(MUSIQUE) / 1e9:.1f} Go (limite {GO_MAX:.0f} Go, disque < {SEUIL} %)")
        return
    if action == "retirer":   # « retirer [films] [musique] [livres] » : ces sortes (toutes, sans précision)
        voulu = set(sys.argv[2:]) & set(SORTES) or set(SORTES)
        reste = {k for k in voulu if present(e, k)}
        if reste: retirer(e, reste)
        else: log("Catalogue libre : rien à retirer.")
        return
    # Sortes décochées (CATALOGUE_FILMS, _MUSIQUE, _LIVRES) : ce qui en reste est retiré, rien n'en est ajouté
    off = {k for k in SORTES if k not in TYPES and present(e, k)}
    if off: retirer(e, off)
    os.makedirs(FILMS, exist_ok=True); os.makedirs(MUSIQUE, exist_ok=True)
    if not place_ok(0):
        log(f"Place : limite atteinte ({GO_MAX:.0f} Go ou disque à {SEUIL} %), rien à ajouter cette nuit."); return
    if "films" in TYPES: ajouter_films(e); sauver(e)
    if "musique" in TYPES: ajouter_albums(e); sauver(e)
    if "livres" in TYPES: ajouter_livres(e); sauver(e)
    if not ESSAI: rafraichir()


if __name__ == "__main__":
    main()

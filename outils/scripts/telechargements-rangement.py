#!/usr/bin/env python3
# Généré par __SCRIPT__ : « _Rangé », dans les téléchargements : les mêmes fichiers, classés par catégorie, en raccourcis
# (liens symboliques relatifs : rien n'est déplacé, le partage continue et aucune place n'est prise). Lancé par
# partage-ratio.sh, la liste des torrents de qBittorrent sur l'entrée standard.
import json, os, re, sys

DL = "__DL__"
FR = "__L__" == "fr"
RANGE = "_Rangé" if FR else "_Sorted"
SOUS_DOSSIERS = ("freeleech", "chasse")   # leur contenu est classé comme le reste
NOMS = {"films": ("Films", "Movies"), "series": ("Séries", "Shows"), "musique": ("Musique", "Music"), "livres": ("Livres", "Books"),
        "audio": ("Livres audio", "Audiobooks"), "jeux": ("Jeux", "Games"), "applications": ("Logiciels", "Software"),
        "formation": ("Formations", "Courses"), "presse": ("Presse", "Press"), "spectacles": ("Spectacles", "Live shows"),
        "sport": ("Sport", "Sport"), "emissions": ("Émissions", "TV programmes"), "adulte": ("Adulte", "Adult"), "autre": ("Divers", "Other")}
EXTENSIONS = {"musique": "mp3 flac m4a ogg opus wav ape", "audio": "m4b", "livres": "epub pdf cbz cbr mobi azw3",
              "jeux": "nsp xci pkg nsz rvz wbfs cia 3ds nds gba nes sfc", "applications": "exe msi apk dmg ipa deb appimage iso"}


def plus_gros(chemin):
    if os.path.isfile(chemin):
        return os.path.basename(chemin)
    fichiers = [(os.path.getsize(p), n) for r, _, fs in os.walk(chemin) for n in fs for p in [os.path.join(r, n)] if os.path.isfile(p)]
    return max(fichiers, default=(0, ""))[1]


def famille(chemin, torrent):
    if torrent:
        etiquette = re.search(r"gratuit-([a-z]+)", torrent.get("tags", ""))
        if etiquette and etiquette[1] in NOMS and etiquette[1] != "autre":
            return etiquette[1]
        cat = torrent.get("category", "")
        for debut, f in (("radarr", "films"), ("tv-sonarr", "series"), ("sonarr", "series"), ("lidarr", "musique")):
            if cat.startswith(debut):
                return f
    gros = plus_gros(chemin).lower()
    ext, tout = gros.rsplit(".", 1)[-1], os.path.basename(chemin).lower() + " " + gros
    if re.search(r"(?:^|[^a-z])xxx(?:[^a-z]|$)", tout):
        return "adulte"
    for f, liste in EXTENSIONS.items():
        if ext in liste.split():
            return f
    if ext in ("mkv", "mp4", "avi", "ts", "m4v", "wmv"):
        return "series" if re.search(r"s\d\d(?:e\d\d)?(?:[^a-z0-9]|$)", tout) else "films"
    return "livres" if torrent and torrent.get("category") == "books" else "autre"


def ranger(torrents):
    connus, incomplets = {}, set()
    for t in torrents:
        p = t.get("content_path", "")
        if p.startswith("/data/downloads/"):
            rel = p[len("/data/downloads/"):]
            connus[rel] = t
            if t.get("progress", 0) < 1:
                incomplets.add(rel)
    voulus = {}
    for sous in ("",) + SOUS_DOSSIERS:
        base = os.path.join(DL, sous)
        if not os.path.isdir(base):
            continue
        for nom in sorted(os.listdir(base)):
            rel = os.path.join(sous, nom)
            chemin = os.path.join(DL, rel)
            if nom.startswith(".") or nom.endswith(".!qB") or os.path.islink(chemin) or rel in incomplets \
                    or (not sous and nom in SOUS_DOSSIERS + ("cross-seed", RANGE)):
                continue
            dossier = NOMS[famille(chemin, connus.get(rel))][0 if FR else 1]
            lien = os.path.join(dossier, nom)
            if lien in voulus:
                lien = os.path.join(dossier, f"{nom} ({sous})")
            voulus[lien] = os.path.join("..", "..", rel)
    racine = os.path.join(DL, RANGE)
    os.makedirs(racine, exist_ok=True)
    # Seuls des raccourcis sont retirés, jamais un fichier
    for dossier in os.listdir(racine):
        d = os.path.join(racine, dossier)
        if os.path.isdir(d) and not os.path.islink(d):
            for nom in os.listdir(d):
                p = os.path.join(d, nom)
                if os.path.islink(p) and voulus.get(os.path.join(dossier, nom)) != os.readlink(p):
                    os.remove(p)
    for lien, cible in voulus.items():
        p = os.path.join(racine, lien)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        if not os.path.lexists(p):
            os.symlink(cible, p)
    for dossier in os.listdir(racine):
        d = os.path.join(racine, dossier)
        if os.path.isdir(d) and not os.listdir(d):
            os.rmdir(d)
    return len(voulus)


if __name__ == "__main__":
    try:
        ranger(json.load(sys.stdin))
    except (OSError, ValueError) as e:
        print(f"[rangement] téléchargements : passage reporté ({type(e).__name__}).")

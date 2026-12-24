#!/usr/bin/env python3
"""Avatars des profils (avatars/ à côté du script) : la galerie proposée par la page Réglages et Le Pont.

Deux sources :
  - les dessins d'ArrMada (pirate.svg, perroquet.svg…), faits à la main, déjà dans avatars/ : ce script n'y touche pas ;
  - des emojis Noto de Google (Apache 2.0, voir NOTICE), posés sur un fond de couleur : téléchargés une fois
    (cache /var/tmp/noto-avatars), puis assemblés ici.
Écrit avatars/<id>.svg et avatars/catalogue.json (catégories, dans l'ordre d'affichage).
Usage : python3 ArrMada_Documentation_outils/generer_avatars.py [dossier du dépôt]
"""
import json, os, re, sys, urllib.request
import xml.etree.ElementTree as ET

DEPOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SORTIE = os.path.join(DEPOT, "avatars")
CACHE = "/var/tmp/noto-avatars"
NOTO = "https://raw.githubusercontent.com/googlefonts/noto-emoji/main/2D/svg/emoji_u{}.svg"

# Catégorie : titres (6 langues), fonds (tournent), avatars. Un avatar = (id, code Noto) ou (id, None) pour un dessin maison.
CATEGORIES = [
 ("animaux", {"fr": "Animaux", "en": "Animals", "de": "Tiere", "es": "Animales", "it": "Animali", "pt-BR": "Animais"},
  ["#ffd6a5", "#caffbf", "#9bf6ff", "#ffc6ff", "#fdffb6"],
  [("chat", None), ("renard", None), ("lion", "1f981"), ("tigre", "1f42f"), ("panda", "1f43c"), ("koala", "1f428"), ("ours", "1f43b"),
   ("lapin", "1f430"), ("chien", "1f436"), ("grenouille", "1f438"), ("singe", "1f435"), ("raton", "1f99d"), ("hibou", "1f989"),
   ("elephant", "1f418"), ("girafe", "1f992"), ("herisson", "1f994"), ("poussin", "1f425"), ("papillon", "1f98b"), ("escargot", "1f40c"),
   ("abeille", "1f41d"), ("trex", "1f996"), ("diplodocus", "1f995")]),
 ("mer", {"fr": "Mer et pirates", "en": "Sea and pirates", "de": "Meer und Piraten", "es": "Mar y piratas", "it": "Mare e pirati", "pt-BR": "Mar e piratas"},
  ["#a0c4ff", "#9bf6ff", "#bde0fe", "#caf0f8"],
  [("pirate", None), ("perroquet", None), ("pieuvre", None), ("baleine", None), ("requin", None), ("crabe", None), ("tortue", None),
   ("manchot", None), ("pavillon", "1f3f4_200d_2620"), ("ara", "1f99c"), ("dauphin", "1f42c"), ("poisson", "1f420"), ("fugu", "1f421"),
   ("sirene", "1f9dc"), ("vague", "1f30a"), ("cachalot", "1f433"), ("grand-requin", "1f988"), ("poulpe", "1f419")]),
 ("fantastique", {"fr": "Fantastique", "en": "Fantasy", "de": "Fantasy", "es": "Fantasía", "it": "Fantasy", "pt-BR": "Fantasia"},
  ["#cdb4db", "#ffc8dd", "#bde0fe", "#e2ece9"],
  [("fantome", None), ("licorne", "1f984"), ("dragon", "1f409"), ("tete-dragon", "1f432"), ("magicien", "1f9d9"), ("fee", "1f9da"),
   ("vampire", "1f9db"), ("zombie", "1f9df"), ("genie", "1f9de"), ("elfe", "1f9dd"), ("revenant", "1f47b"), ("princesse", "1f478"),
   ("prince", "1f934"), ("super-heros", "1f9b8"), ("super-mechant", "1f9b9"), ("ninja", "1f977")]),
 ("espace", {"fr": "Espace et robots", "en": "Space and robots", "de": "Weltraum und Roboter", "es": "Espacio y robots", "it": "Spazio e robot", "pt-BR": "Espaço e robôs"},
  ["#22223b", "#3a0ca3", "#14213d", "#2b2d42"],
  [("robot", None), ("astronaute", "1f9d1_200d_1f680"), ("extraterrestre", "1f47d"), ("envahisseur", "1f47e"), ("robot-emoji", "1f916"),
   ("fusee", "1f680"), ("planete", "1fa90"), ("lune", "1f31d"), ("soucoupe", "1f6f8")]),
 ("sports", {"fr": "Sports", "en": "Sports", "de": "Sport", "es": "Deportes", "it": "Sport", "pt-BR": "Esportes"},
  ["#b9fbc0", "#98f5e1", "#fbf8cc", "#ffcfd2"],
  [("foot", "26bd"), ("basket", "1f3c0"), ("tennis", "1f3be"), ("football-americain", "1f3c8"), ("rugby", "1f3c9"), ("volley", "1f3d0"),
   ("surf", "1f3c4"), ("ski", "26f7"), ("boxe", "1f94a"), ("skate", "1f6f9"), ("trophee", "1f3c6")]),
 ("gourmandises", {"fr": "Gourmandises", "en": "Treats", "de": "Leckereien", "es": "Golosinas", "it": "Golosità", "pt-BR": "Gostosuras"},
  ["#ffe5ec", "#fff1e6", "#fde2e4", "#e2f0cb"],
  [("pizza", "1f355"), ("burger", "1f354"), ("donut", "1f369"), ("glace", "1f366"), ("cookie", "1f36a"), ("cupcake", "1f9c1"),
   ("fraise", "1f353"), ("avocat", "1f951"), ("pasteque", "1f349"), ("croissant", "1f950"), ("fromage", "1f9c0"), ("sucette", "1f36d")]),
 ("nature", {"fr": "Nature et météo", "en": "Nature and weather", "de": "Natur und Wetter", "es": "Naturaleza y tiempo", "it": "Natura e meteo", "pt-BR": "Natureza e clima"},
  ["#d8f3dc", "#caf0f8", "#fefae0", "#e9edc9"],
  [("cactus", "1f335"), ("tournesol", "1f33b"), ("champignon", "1f344"), ("arc-en-ciel", "1f308"), ("soleil", "2600"), ("bonhomme-neige", "26c4"),
   ("sapin", "1f332"), ("hibiscus", "1f33a"), ("erable", "1f341"), ("eclair", "26a1"), ("feu", "1f525")]),
 ("loisirs", {"fr": "Musique et loisirs", "en": "Music and hobbies", "de": "Musik und Hobbys", "es": "Música y aficiones", "it": "Musica e hobby", "pt-BR": "Música e passatempos"},
  ["#ffd6ff", "#e7c6ff", "#c8b6ff", "#b8c0ff"],
  [("guitare", "1f3b8"), ("casque", "1f3a7"), ("manette", "1f3ae"), ("palette", "1f3a8"), ("appareil-photo", "1f4f7"), ("piano", "1f3b9"),
   ("batterie", "1f941"), ("clap", "1f3ac"), ("livres", "1f4da"), ("de", "1f3b2"), ("puzzle", "1f9e9"), ("micro", "1f3a4")]),
 ("visages", {"fr": "Têtes rigolotes", "en": "Funny faces", "de": "Lustige Gesichter", "es": "Caras divertidas", "it": "Facce buffe", "pt-BR": "Carinhas engraçadas"},
  ["#90e0ef", "#f4acb7", "#b5e48c", "#cdb4db"],
  [("lunettes-noires", "1f60e"), ("intello", "1f913"), ("cowboy", "1f920"), ("fete", "1f973"), ("etoiles", "1f929"), ("sourire", "1f60a"),
   ("grimace", "1f61c"), ("calin", "1f917"), ("clown", "1f921"), ("amoureux", "1f60d"), ("deguise", "1f978"), ("fou-rire", "1f92a"), ("dodo", "1f634")]),
 ("metiers", {"fr": "Métiers", "en": "Jobs", "de": "Berufe", "es": "Oficios", "it": "Mestieri", "pt-BR": "Profissões"},
  ["#e9ecef", "#ffddd2", "#d0f4de", "#e4c1f9"],
  [("cuisinier", "1f9d1_200d_1f373"), ("pompier", "1f9d1_200d_1f692"), ("soignant", "1f9d1_200d_2695"), ("scientifique", "1f9d1_200d_1f52c"),
   ("artiste", "1f9d1_200d_1f3a8"), ("informaticien", "1f9d1_200d_1f4bb"), ("detective", "1f575"), ("garde", "1f482"),
   ("fermier", "1f9d1_200d_1f33e"), ("ouvrier", "1f477"), ("policier", "1f46e"), ("professeur", "1f9d1_200d_1f3eb")]),
]


def noto(code):
    os.makedirs(CACHE, exist_ok=True)
    f = os.path.join(CACHE, code + ".svg")
    if not os.path.isfile(f):
        with urllib.request.urlopen(NOTO.format(code), timeout=30) as r:
            open(f, "wb").write(r.read())


SVG, XLINK = "http://www.w3.org/2000/svg", "http://www.w3.org/1999/xlink"
ET.register_namespace("", SVG); ET.register_namespace("xlink", XLINK)


def composer(code, fond, ident):
    """Emoji Noto sur un fond de couleur. Passe par un vrai lecteur XML : certains fichiers sortent d'Illustrator
    (DTD, entités, métadonnées Adobe), retirés ici ; les ids sont préfixés (plusieurs avatars sur une même page)."""
    noto(code)
    racine = ET.fromstring(open(os.path.join(CACHE, code + ".svg"), "rb").read())
    vb = racine.get("viewBox") or "0 0 128 128"
    def propre(e):
        for k in [k for k in e.attrib if k.startswith("{http://ns.adobe.com") or k.startswith("{http://www.inkscape") or k.startswith("{http://sodipodi")]:
            del e.attrib[k]
        if e.get("id"): e.set("id", f"{ident}-{e.get('id')}")
        for k, v in list(e.attrib.items()):
            if "url(#" in v: e.set(k, re.sub(r"url\(#([^)]+)\)", lambda m: f"url(#{ident}-{m.group(1)})", v))
            if k in (f"{{{XLINK}}}href", "href") and v.startswith("#"): e.set(k, f"#{ident}-{v[1:]}")
        for c in list(e):
            if not c.tag.startswith(f"{{{SVG}}}") or c.tag in (f"{{{SVG}}}metadata", f"{{{SVG}}}title", f"{{{SVG}}}desc"): e.remove(c)
            else: propre(c)
    propre(racine)
    corps = "".join(ET.tostring(c, encoding="unicode") for c in racine)
    corps = corps.replace(f' xmlns="{SVG}"', "").replace(f' xmlns:xlink="{XLINK}"', "")
    return (f'<svg xmlns="{SVG}" xmlns:xlink="{XLINK}" viewBox="0 0 200 200" width="200" height="200">'
            f'<rect width="200" height="200" fill="{fond}"/><svg x="30" y="30" width="140" height="140" viewBox="{vb}">{corps}</svg></svg>\n')


catalogue = []
for cle, titres, fonds, avatars in CATEGORIES:
    ids = []
    for i, (ident, code) in enumerate(avatars):
        if code:
            open(os.path.join(SORTIE, ident + ".svg"), "w", encoding="utf-8").write(composer(code, fonds[i % len(fonds)], ident))
        elif not os.path.isfile(os.path.join(SORTIE, ident + ".svg")):
            sys.exit(f"dessin maison manquant : {ident}.svg")
        ids.append(ident)
    catalogue.append({"id": cle, "titre": titres, "avatars": ids})
tous = [a for c in catalogue for a in c["avatars"]]
assert len(tous) == len(set(tous)), "identifiant en double"
json.dump(catalogue, open(os.path.join(SORTIE, "catalogue.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(f"{len(tous)} avatars, {len(catalogue)} catégories")

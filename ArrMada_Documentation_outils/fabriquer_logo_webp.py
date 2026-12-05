#!/usr/bin/env python3
# Fabrique logo-anime.webp : le pavillon d'ArrMada (cassette et tibias) qui ondule au vent, accroché à un morceau de mât.
# Image animée calculée d'avance (le navigateur n'a qu'à l'afficher : presque rien pour le processeur, contrairement à
# un SVG animé). Chaque image : le drapeau à plat est dessiné en grand (rsvg-convert), puis chaque colonne de pixels est
# décalée verticalement selon une vague qui part du mât (nulle au mât, où le tissu est tenu, maximale à la pointe) ;
# tissu ET emblème ondulent ensemble. Les plis (ombre et lumière) suivent la pente de la vague. Réduction finale en
# 2x la taille d'affichage (écrans haute densité).
# Usage : python3 -I fabriquer_logo_webp.py logo.svg sortie.webp [dossier_de_travail]
import math, os, re, subprocess, sys, tempfile
import numpy as np
from PIL import Image

LOGO, SORTIE = sys.argv[1], sys.argv[2]
TRAVAIL = sys.argv[3] if len(sys.argv) > 3 else tempfile.mkdtemp()
d = re.search(r' d="([^"]+)"', open(LOGO).read()).group(1)

VB = (9, 1, 106, 92)                       # cadrage final (unités du dessin)
X0, X1, Y0, Y1 = 21.0, 112.0, 15.0, 79.0   # drapeau à plat
T, L, AMP = 2.4, 62.0, 4.2                 # période (s), longueur d'onde, amplitude verticale à la pointe
IMAGES = 48                                # 48 images sur 2,4 s = 20 images/s
GRAND = 8                                  # pixels par unité pour le calcul (réduit ensuite)
LARGEUR_FINALE = 132                       # 2x les 66 px du bandeau de Homer
s = 0.052; tx = 66 - (84 + 510.5) * s; ty = 47 - (156 + 430) * s


def rendu(svg, nom):
    f = os.path.join(TRAVAIL, nom)
    open(f + ".svg", "w").write(svg)
    subprocess.run(["rsvg-convert", "-w", str(VB[2] * GRAND), "-h", str(VB[3] * GRAND), "-o", f + ".png", f + ".svg"], check=True)
    return np.asarray(Image.open(f + ".png").convert("RGBA")).astype(np.float32) / 255


entete = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB[0]} {VB[1]} {VB[2]} {VB[3]}">'
# Le drapeau à plat (sans plis : ils sont calculés d'après la pente de la vague)
plat = rendu(entete + f'''<rect x="{X0}" y="{Y0}" width="{X1 - X0}" height="{Y1 - Y0}" fill="#0b0b0d"/>
<g transform="translate({tx:.2f} {ty:.2f}) scale({s})"><path transform="translate(0,1180) scale(1,-1)" fill="#dee6e7" fill-rule="evenodd" d="{d}"/></g></svg>''', "plat")
# Le mât (dessous) et la gaine avec ses attaches (dessus)
mat = rendu(entete + '''<defs><linearGradient id="bois" x1="0" x2="1"><stop offset="0" stop-color="#5c3a1e"/><stop offset=".45" stop-color="#a0703f"/><stop offset="1" stop-color="#4a2e17"/></linearGradient>
<radialGradient id="pomme" cx=".35" cy=".35" r=".7"><stop offset="0" stop-color="#ffe9a8"/><stop offset=".6" stop-color="#d4a437"/><stop offset="1" stop-color="#7a5a14"/></radialGradient></defs>
<rect x="14" y="8" width="7" height="112" rx="2" fill="url(#bois)"/><circle cx="17.5" cy="7" r="5" fill="url(#pomme)"/></svg>''', "mat")
gaine = rendu(entete + f'''<path d="M{X0} {Y0} V{Y1}" stroke="#2a2a2e" stroke-width="2"/>
<path d="M21 16 h3 M21 78 h3" stroke="#c9b48a" stroke-width="2.4" stroke-linecap="round"/></svg>''', "gaine")

H, W = plat.shape[:2]
xs = VB[0] + (np.arange(W) + .5) / GRAND                    # abscisse (unités) de chaque colonne
u = np.clip((xs - X0) / (X1 - X0), 0, 1)
amp = AMP * u ** 1.1                                         # amplitude par colonne
tenu = np.clip((xs - X0) / 16, 0, 1)                         # plis estompés près du mât
lignes = np.arange(H, dtype=np.float32)


def par_dessus(fond, haut):   # composition « haut » sur « fond » (RGBA non prémultiplié)
    a = haut[..., 3:4] + fond[..., 3:4] * (1 - haut[..., 3:4])
    rgb = (haut[..., :3] * haut[..., 3:4] + fond[..., :3] * fond[..., 3:4] * (1 - haut[..., 3:4])) / np.maximum(a, 1e-6)
    return np.concatenate([rgb, a], axis=-1)


images = []
for k in range(IMAGES):
    t = T * k / IMAGES
    phase = 2 * np.pi * (t / T - (xs - X0) / L)
    dy = amp * np.sin(phase) * GRAND                         # décalage vertical de chaque colonne, en pixels
    pente = -amp * np.cos(phase) * 2 * np.pi / L             # pente du tissu : lumière ou ombre
    # Décalage fractionnaire colonne par colonne (interpolation linéaire entre deux lignes), sur pixels prémultipliés
    src = lignes[:, None] - dy[None, :]
    i0 = np.floor(src).astype(int); f = (src - i0)[..., None]
    i0c, i1c = np.clip(i0, 0, H - 1), np.clip(i0 + 1, 0, H - 1)
    cols = np.arange(W)[None, :]
    pm = plat.copy(); pm[..., :3] *= pm[..., 3:4]
    hors = ((i0 < 0) | (i0 + 1 > H - 1))[..., None]
    v = pm[i0c, cols] * (1 - f) + pm[i1c, cols] * f
    v = np.where(hors, 0, v)
    # Plis : éclaircir ou assombrir selon la pente (ombre plus marquée que la lumière, comme sur un vrai tissu)
    # (sur du noir, assombrir ne se voit pas : la lumière est un reflet ajouté, l'ombre un assombrissement)
    k_pli = (np.clip(pente * 2.2, -1, 1) * tenu)[None, :, None]
    lumiere, ombre = np.clip(k_pli, 0, 1), np.clip(-k_pli, 0, 1)
    v[..., :3] = np.clip(v[..., :3] * (1 - .5 * ombre) + .2 * lumiere * v[..., 3:4], 0, 1)
    rgb = v[..., :3] / np.maximum(v[..., 3:4], 1e-6)
    drapeau = np.concatenate([rgb, v[..., 3:4]], axis=-1)
    img = par_dessus(par_dessus(mat, drapeau), gaine)
    im = Image.fromarray((np.clip(img, 0, 1) * 255 + .5).astype(np.uint8), "RGBA")
    hf = round(LARGEUR_FINALE * VB[3] / VB[2])
    images.append(im.resize((LARGEUR_FINALE, hf), Image.LANCZOS))

images[0].save(SORTIE, save_all=True, append_images=images[1:], duration=round(1000 * T / IMAGES), loop=0,
               lossless=False, quality=90, method=6)
images[0].save(os.path.splitext(SORTIE)[0] + "-fixe.png")
print(f"{SORTIE} : {IMAGES} images, {os.path.getsize(SORTIE)} octets")

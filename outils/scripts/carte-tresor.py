#!/usr/bin/env python3
# Carte au trésor (fond de la page de connexion Authentik) : parchemin, une île par service avec son icône Homer.
# Usage : carte.py DOSSIER_ICONES SORTIE.svg
import base64, math, random, sys, os

ICONES, SORTIE = sys.argv[1], sys.argv[2]
W, H = 1920, 1080
random.seed(1588)          # l'Invincible Armada : même carte à chaque génération
ENCRE, TERRE, MER = "#3a230c", "#bf9b58", "#957341"

def icone(nom):
    p = os.path.join(ICONES, nom)
    return "data:image/svg+xml;base64," + base64.b64encode(open(p, "rb").read()).decode() if os.path.exists(p) else None

def ile(cx, cy, r, pts=14, irr=.2):
    a0 = random.random() * 6.28
    pp = []
    for i in range(pts):
        a = a0 + i * 2 * math.pi / pts
        rr = r * (1 + random.uniform(-irr, irr))
        pp.append((cx + rr * math.cos(a) * 1.25, cy + rr * math.sin(a) * .85))
    # courbe lissée (Catmull-Rom -> Bézier)
    d = "M%.1f %.1f" % pp[0]
    n = len(pp)
    for i in range(n):
        p0, p1, p2, p3 = pp[i - 1], pp[i], pp[(i + 1) % n], pp[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += " C%.1f %.1f %.1f %.1f %.1f %.1f" % (c1 + c2 + p2)
    return d + "Z"

# (icône, nom sur la carte, x, y, taille de l'île)
ILES = [
    ("jellyfin.svg",     "Île de Jellyfin",        255, 420, 100),
    ("bindery.svg",      "Îlot de Bindery",         470, 560, 52),
    ("navidrome.svg",    "Récif de Navidrome",      235, 650, 72),
    ("calibre-web.svg",  "Baie des Livres",         480, 815, 64),
    ("radarr.svg",       "Radarr",                 1450, 635, 46),
    ("sonarr.svg",       "Sonarr",                 1590, 590, 46),
    ("lidarr.svg",       "Lidarr",                 1730, 670, 46),
    ("qbittorrent.svg",  "Port de la Cale",        1680, 835, 58),
]

o = []
o.append(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" preserveAspectRatio="xMidYMid slice">')
o.append(f'''<defs>
  <radialGradient id="vieilli" cx="50%" cy="50%" r="75%">
    <stop offset="0" stop-color="#c9a76c"/><stop offset=".45" stop-color="#b8935a"/>
    <stop offset=".75" stop-color="#8d6430"/><stop offset="1" stop-color="#36200a"/>
  </radialGradient>
  <filter id="grain" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency=".9" numOctaves="3" seed="7"/>
    <feColorMatrix values="0 0 0 0 .25  0 0 0 0 .14  0 0 0 0 .04  0 0 0 .45 0"/>
  </filter>
  <filter id="taches" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency=".004" numOctaves="4" seed="3"/>
    <feColorMatrix values="0 0 0 0 .45  0 0 0 0 .28  0 0 0 0 .1  0 0 0 1.4 -.55"/>
  </filter>
  <filter id="brulures" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency=".012" numOctaves="5" seed="11"/>
    <feColorMatrix values="0 0 0 0 .25  0 0 0 0 .14  0 0 0 0 .04  0 0 0 2.2 -1.25"/>
  </filter>
  <filter id="bord" x="-5%" y="-5%" width="110%" height="110%">
    <feTurbulence type="fractalNoise" baseFrequency=".02" numOctaves="4" seed="9"/>
    <feDisplacementMap in="SourceGraphic" scale="38"/><feGaussianBlur stdDeviation="6"/>
  </filter>
  <linearGradient id="pliV" x1="0" x2="1" y1="0" y2="0">
    <stop offset="0" stop-color="#3a220c" stop-opacity="0"/><stop offset=".46" stop-color="#3a220c" stop-opacity=".28"/>
    <stop offset=".5" stop-color="#2a1806" stop-opacity=".45"/><stop offset=".53" stop-color="#fff3d6" stop-opacity=".35"/>
    <stop offset="1" stop-color="#fff3d6" stop-opacity="0"/>
  </linearGradient>
  <linearGradient id="pliH" x1="0" x2="0" y1="0" y2="1">
    <stop offset="0" stop-color="#3a220c" stop-opacity="0"/><stop offset=".46" stop-color="#3a220c" stop-opacity=".28"/>
    <stop offset=".5" stop-color="#2a1806" stop-opacity=".45"/><stop offset=".53" stop-color="#fff3d6" stop-opacity=".35"/>
    <stop offset="1" stop-color="#fff3d6" stop-opacity="0"/>
  </linearGradient>
  <radialGradient id="usure"><stop offset="0" stop-color="#2a1806" stop-opacity=".35"/><stop offset="1" stop-color="#2a1806" stop-opacity="0"/></radialGradient>
  <filter id="taches2" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency=".025" numOctaves="3" seed="21"/>
    <feColorMatrix values="0 0 0 0 .3  0 0 0 0 .17  0 0 0 0 .05  0 0 0 3 -1.9"/>
  </filter>
  <linearGradient id="seerrTete" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#b18cf2"/><stop offset=".55" stop-color="#8d61eb"/><stop offset="1" stop-color="#6786d1"/></linearGradient>
  <linearGradient id="seerrTent" gradientUnits="userSpaceOnUse" x1="0" y1="830" x2="0" y2="1000"><stop offset="0" stop-color="#6786d1"/><stop offset=".6" stop-color="#7a4bd0"/><stop offset="1" stop-color="#502d95"/></linearGradient>
  <filter id="flou"><feGaussianBlur stdDeviation="2.5"/></filter>
  <filter id="plume"><feTurbulence type="fractalNoise" baseFrequency=".05" numOctaves="2" seed="5"/>
    <feDisplacementMap in="SourceGraphic" scale="3"/></filter>
</defs>''')
# Parchemin : dégradé vieilli, grandes taches, grain
o.append(f'<rect width="{W}" height="{H}" fill="url(#vieilli)"/>')
o.append(f'<rect width="{W}" height="{H}" filter="url(#taches)" opacity="1"/>')
o.append(f'<rect width="{W}" height="{H}" filter="url(#taches2)" opacity=".7"/>')
o.append(f'<rect width="{W}" height="{H}" filter="url(#brulures)" opacity=".8"/>')
o.append(f'<rect width="{W}" height="{H}" filter="url(#grain)"/>')

# Vagues dispersées, loin des îles et du centre (la boîte de connexion)
def loin(x, y):
    if 600 < x < 1320 and 110 < y < 780: return False
    return all(math.hypot(x - ix, y - iy) > r * 1.6 + 40 for _, _, ix, iy, r in ILES)
vg = []
for _ in range(900):
    x, y = random.uniform(30, W - 30), random.uniform(30, H - 30)
    if loin(x, y) and len(vg) < 120:
        vg.append(f'<path d="M{x:.0f} {y:.0f} q9 -8 18 0 t18 0" />')
o.append(f'<g fill="none" stroke="{ENCRE}" stroke-width="2" stroke-linecap="round" opacity=".38">' + "".join(vg) + '</g>')

# Lignes de rhumb depuis la rose des vents
RX, RY = 960, 70
o.append(f'<g stroke="{ENCRE}" stroke-width="1" opacity=".16">' +
         "".join(f'<line x1="{RX}" y1="{RY}" x2="{RX + 2400 * math.cos(a):.0f}" y2="{RY + 2400 * math.sin(a):.0f}"/>' for a in [i * math.pi / 16 for i in range(0, 9)]) + '</g>')

# Chemin du trésor (pointillés rouges) : de la demande au trésor, en passant par la vigie et la cale
chemin = "M330 765 C 600 640, 1100 760, 1250 905 S 1480 945, 1600 900 S 1670 860, 1680 835 S 1750 740, 1730 705 S 1610 645, 1590 625 S 1470 685, 1450 670 S 900 470, 700 440 S 420 400, 330 395"
o.append(f'<path d="{chemin}" fill="none" stroke="#9b2318" stroke-width="4" stroke-dasharray="2 12" stroke-linecap="round" opacity=".75"/>')

# Îles, médaillons, icônes, noms
for ic, nom, x, y, r in ILES:
    d = ile(x, y, r)
    o.append(f'<path d="{d}" fill="{MER}" opacity=".55" transform="translate({x} {y}) scale(1.18) translate({-x} {-y})"/>')
    o.append(f'<path d="{d}" fill="{TERRE}" stroke="{ENCRE}" stroke-width="2.5" filter="url(#plume)"/>')
    o.append(f'<path d="{d}" fill="none" stroke="{ENCRE}" stroke-width="1" stroke-dasharray="3 6" opacity=".5" transform="translate({x} {y}) scale(.82) translate({-x} {-y})"/>')
    m = min(44, r * .47)
    o.append(f'<circle cx="{x}" cy="{y}" r="{m}" fill="#f6ead0" stroke="{ENCRE}" stroke-width="2"/>')
    src = icone(ic)
    if src:
        s = m * 1.3
        o.append(f'<image x="{x - s / 2:.1f}" y="{y - s / 2:.1f}" width="{s:.1f}" height="{s:.1f}" href="{src}"/>')
    ty = y + r * .85 + 30
    o.append(f'<text x="{x}" y="{ty:.0f}" text-anchor="middle" font-family="Georgia, \'Palatino Linotype\', \'Book Antiqua\', serif" '
             f'font-style="italic" font-size="{22 if r > 50 else 19}" fill="{ENCRE}" stroke="#cfae6e" stroke-width="5" paint-order="stroke">{nom}</text>')

# Détails des îles : palmiers (penchés au vent, noix de coco), collines hachurées sur les plus grandes
def palmier(px, py, h, sens=1):
    tx, ty = px + sens * h * .28, py - h
    o.append(f'<path d="M{px:.0f} {py:.0f} Q{px + sens * h * .02:.0f} {py - h * .55:.0f} {tx:.0f} {ty:.0f}" fill="none" stroke="{ENCRE}" stroke-width="{max(3, h / 11):.1f}" stroke-linecap="round"/>')
    for k in (.25, .5, .72):
        cx = px + sens * h * .28 * k * k; cy = py - h * k
        o.append(f'<path d="M{cx - 3:.0f} {cy:.0f} h6" stroke="#e2c98f" stroke-width="1.2"/>')
    for ang, l in [(-160, .55), (-125, .5), (-90, .38), (-55, .5), (-20, .55), (15, .42), (-195, .42)]:
        a1 = math.radians(ang); L = h * l
        ex, ey = tx + L * math.cos(a1), ty + L * math.sin(a1) + L * .35
        mx, my = tx + L * .55 * math.cos(a1), ty + L * .55 * math.sin(a1) - L * .18
        o.append(f'<path d="M{tx:.0f} {ty:.0f} Q{mx:.0f} {my:.0f} {ex:.0f} {ey:.0f} Q{(mx + ex) / 2:.0f} {(my + ey) / 2 + L * .12:.0f} {tx:.0f} {ty:.0f}Z" '
                 f'fill="#5f6a2c" stroke="{ENCRE}" stroke-width="1.6" stroke-linejoin="round"/>')
    for dx in (-4, 4):
        o.append(f'<circle cx="{tx + dx:.0f}" cy="{ty + 6:.0f}" r="{max(2.5, h / 20):.1f}" fill="#5a3a16" stroke="{ENCRE}" stroke-width="1"/>')
def colline(cx, cy, s):
    o.append(f'<path d="M{cx - 22 * s:.0f} {cy:.0f} L{cx - 4 * s:.0f} {cy - 24 * s:.0f} L{cx + 6 * s:.0f} {cy - 10 * s:.0f} L{cx + 12 * s:.0f} {cy - 16 * s:.0f} L{cx + 26 * s:.0f} {cy:.0f}" fill="#b08a4c" stroke="{ENCRE}" stroke-width="1.8" stroke-linejoin="round"/>')
    o.append(f'<path d="M{cx - 2 * s:.0f} {cy - 18 * s:.0f} l4 {8 * s:.0f} M{cx + 2 * s:.0f} {cy - 13 * s:.0f} l4 {8 * s:.0f} M{cx + 14 * s:.0f} {cy - 11 * s:.0f} l3 {6 * s:.0f}" stroke="{ENCRE}" stroke-width="1.2"/>')
for ic, sens in (("navidrome.svg", -1), ("qbittorrent.svg", 1)):
    _, _, x, y, r = next(e for e in ILES if e[0] == ic)
    palmier(x + sens * r * .8, y + r * .2, r * .8, sens)
palmier(168, 462, 62, -1); palmier(196, 392, 72, -1)     # l'île du trésor : deux palmiers côté ouest

# Coffre au trésor, à moitié enterré sous le X
o.append(f'<g transform="translate(338 402)" stroke="{ENCRE}" stroke-width="2" stroke-linejoin="round">'
         f'<rect x="-17" y="-6" width="34" height="18" fill="#7a4c1c"/><path d="M-17 -6 Q0 -22 17 -6 Z" fill="#8f5b24"/>'
         f'<path d="M-17 2 H17 M-10 -14 V12 M10 -14 V12" fill="none" stroke="#c9a14a" stroke-width="2"/>'
         f'<rect x="-3" y="-4" width="6" height="7" fill="#e0b84e" stroke-width="1"/></g>')

# Le maelström de Pi-hole : les publicités y sombrent
MX, MY = 690, 895
o.append(f'<ellipse cx="{MX}" cy="{MY}" rx="98" ry="62" fill="#5a3a16" opacity=".18" filter="url(#flou)"/>')
o.append(f'<ellipse cx="{MX}" cy="{MY}" rx="44" ry="28" fill="#2a1806" opacity=".45" filter="url(#flou)"/>')
for k in range(5):
    pts = []
    for i in range(95):
        th = i * .105
        rr = 18 + th * 7.4
        a = -th + k * 2 * math.pi / 5
        pts.append((MX + rr * math.cos(a) * 1.3, MY + rr * math.sin(a) * .78))
    o.append('<path d="M' + " L".join("%.1f %.1f" % p for p in pts) + f'" fill="none" stroke="{ENCRE}" stroke-width="2.4" stroke-linecap="round" opacity=".8"/>')
# des tonneaux « PUB » aspirés par le tourbillon
for px, py, rot, sc in [(772, 858, 28, 1.1), (610, 932, -35, .9)]:
    o.append(f'<g transform="translate({px} {py}) rotate({rot}) scale({sc})" stroke="{ENCRE}" stroke-width="1.6" stroke-linejoin="round">'
             f'<path d="M-11 -15 Q-16 0 -11 15 L11 15 Q16 0 11 -15 Z" fill="#8a5a2b"/>'
             f'<path d="M-4 -15 Q-6 0 -4 15 M4 -15 Q6 0 4 15" fill="none" stroke="#5a3a16" stroke-width="1"/>'
             f'<path d="M-13.6 -9 h27.2 M-13.6 9 h27.2" stroke="#3a2a1a" stroke-width="2.4"/>'
             f'<ellipse cx="0" cy="-15" rx="11" ry="3" fill="#a87a45" stroke-width="1.3"/>'
             f'<text y="3.5" text-anchor="middle" font-family="Georgia, serif" font-weight="bold" font-size="9" fill="#f0e2c0" stroke="none">PUB</text></g>')
o.append(f'<circle cx="{MX}" cy="{MY}" r="22" fill="#f6ead0" stroke="{ENCRE}" stroke-width="2"/>')
_src = icone("pi-hole.svg")
if _src:
    o.append(f'<image x="{MX - 15}" y="{MY - 15}" width="30" height="30" href="{_src}"/>')
o.append(f'<text x="{MX}" y="{MY + 78}" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="20" fill="{ENCRE}" stroke="#cfae6e" stroke-width="5" paint-order="stroke">Maelström Pi-hole</text>')
o.append(f'<text x="{MX}" y="{MY + 97}" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="14" fill="{ENCRE}" stroke="#cfae6e" stroke-width="4" paint-order="stroke">où sombrent les pubs</text>')

o.append(f'<text x="1590" y="530" text-anchor="middle" font-family="Georgia, serif" font-size="21" letter-spacing="3" fill="{ENCRE}" stroke="#cfae6e" stroke-width="5" paint-order="stroke">ARCHIPEL DES *ARR</text>')

# Tortuga, le repaire des pirates (Authentik) : une île dont la silhouette rappelle une tortue (d'où son nom)
TX, TY = 1480, 185
def forme_tortue(cx, cy):
    pp = []
    for i in range(36):
        a = i * 2 * math.pi / 36
        b = 0
        for c, h, w in ((0, 46, .2), (math.pi / 4, 30, .17), (-math.pi / 4, 30, .17), (3 * math.pi / 4, 28, .17), (-3 * math.pi / 4, 28, .17), (math.pi, 16, .14)):
            dd = math.atan2(math.sin(a - c), math.cos(a - c))
            b += h * math.exp(-(dd / w) ** 2)
        rr = 1 + random.uniform(-.03, .03)
        pp.append((cx + (100 + b) * math.cos(a) * rr, cy + (64 + b * .8) * math.sin(a) * rr))
    d = "M%.1f %.1f" % pp[0]
    n = len(pp)
    for i in range(n):
        p0, p1, p2, p3 = pp[i - 1], pp[i], pp[(i + 1) % n], pp[(i + 2) % n]
        c1 = (p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6)
        c2 = (p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6)
        d += " C%.1f %.1f %.1f %.1f %.1f %.1f" % (c1 + c2 + p2)
    return d + "Z"
dt = forme_tortue(TX, TY)
o.append(f'<path d="{dt}" fill="{MER}" opacity=".55" transform="translate({TX} {TY}) scale(1.12) translate({-TX} {-TY})"/>')
o.append(f'<path d="{dt}" fill="{TERRE}" stroke="{ENCRE}" stroke-width="2.5" filter="url(#plume)"/>')
o.append(f'<path d="{dt}" fill="none" stroke="{ENCRE}" stroke-width="1" stroke-dasharray="3 6" opacity=".5" transform="translate({TX} {TY}) scale(.84) translate({-TX} {-TY})"/>')
o.append(f'<circle cx="{TX - 30}" cy="{TY}" r="26" fill="#f6ead0" stroke="{ENCRE}" stroke-width="2"/>')
_src = icone("authentik.svg")
if _src:
    o.append(f'<image x="{TX - 47}" y="{TY - 17}" width="34" height="34" href="{_src}"/>')
# Jack : tricorne, bandana, dreadlocks à perles, redingote à revers, une main sur la hanche, l'autre tendant son compas
PJ, MANT, MANT2 = "#c98e62", "#4a2f16", "#6e4826"
def manche(d):
    return (f'<path d="{d}" fill="none" stroke="{ENCRE}" stroke-width="6"/><path d="{d}" fill="none" stroke="{MANT}" stroke-width="4.2"/>')
o.append(f'<g transform="translate({TX + 38} {TY + 60}) scale(2)" stroke="{ENCRE}" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">'
         # bottes à revers et pantalon
         f'<path d="M-7 0 v-12 h5.5 v12 z M1.5 0 v-12 h5.5 v12 z" fill="#2e1c0c"/><path d="M-7.6 -12 h6.6 v-2.4 h-6.6 z M1 -12 h6.6 v-2.4 h-6.6 z" fill="#4a3018"/>'
         f'<path d="M-6.6 -14.4 L-6 -27 L6 -27 L6.6 -14.4 h-5 l-1.6 -8 l-1.6 8 z" fill="#5b4a36"/>'
         # pan arrière de la redingote, visible entre les jambes
         f'<path d="M-9 -30 Q-12 -18 -10 -9 L10 -9 Q12 -18 9 -30 Z" fill="#3a2410"/>'
         # chemise, gilet bordeaux, ceinture rouge à pans
         f'<path d="M-4 -48 L-4 -28 L4 -28 L4 -48 Z" fill="#7a2420"/><path d="M-3.2 -48 L0 -41 L3.2 -48 Z" fill="#f2ead8"/>'
         f'<path d="M-.4 -40 v1 M-.4 -36.5 v1 M-.4 -33 v1" stroke="#d6a12e" stroke-width="1.2"/>'
         f'<path d="M-6 -30.5 h12 v3.6 h-12 z" fill="#b5301e"/><path d="M3 -27 l1.6 7 l2.2 -.6 l-1.2 -6.4 z" fill="#b5301e" stroke-width=".8"/>'
         # redingote : deux pans évasés, revers clairs, boutons dorés
         f'<path d="M-1.6 -48.5 L-10 -47 Q-13.5 -40 -11.5 -31 Q-15 -20 -16.5 -9 L-6 -11.5 L-4.2 -28 L-3.4 -40 Z" fill="{MANT}"/>'
         f'<path d="M1.6 -48.5 L10 -47 Q13.5 -40 11.5 -31 Q15 -20 16.5 -9 L6 -11.5 L4.2 -28 L3.4 -40 Z" fill="{MANT}"/>'
         f'<path d="M-1.8 -48 L-7 -45.5 L-3.6 -37 Z M1.8 -48 L7 -45.5 L3.6 -37 Z" fill="{MANT2}" stroke-width=".9"/>'
         f'<path d="M-11 -30 Q-8 -29 -5 -30 M11 -30 Q8 -29 5 -30" fill="none" stroke-width=".8"/>'
         + "".join(f'<circle cx="{s * 5.6}" cy="{y}" r=".8" fill="#d6a12e" stroke-width=".4"/>' for s in (-1, 1) for y in (-33, -29.5, -26, -22.5))
         # manches : main gauche sur la hanche, bras droit tendu, manchettes retournées
         + manche("M-9.5 -45.5 Q-18 -38 -11 -31") + manche("M9.5 -45.5 Q18 -44 24.5 -45.5")
         + f'<path d="M-15.5 -36 l3.6 3.6 l-2 2 l-3.4 -3.4 z" fill="{MANT2}" stroke-width=".8"/><path d="M21 -48 h4 v5 h-4 z" fill="{MANT2}" stroke-width=".8"/>'
         f'<circle cx="27.4" cy="-45.5" r="2" fill="{PJ}" stroke-width=".8"/>'
         f'<circle cx="31" cy="-47.2" r="3.6" fill="#c9a14a" stroke-width="1"/><path d="M28 -50 q3 -4 7 -1" fill="none" stroke-width="1"/><path d="M31 -47.2 l1.6 -2.2" stroke="#9b2318" stroke-width="1"/>'
         # cou, dreadlocks à perles, visage
         f'<path d="M-1.5 -50 h3 v-2 h-3 z" fill="{PJ}" stroke-width=".6"/>'
         f'<path d="M-5 -55 q-3 8 -4 14 M-3.5 -53 q-2 8 -2.5 13 M4 -53 q3 8 3 13 M5.5 -55 q2.5 7 3.5 12" fill="none" stroke="#2a1a0c" stroke-width="1.8"/>'
         f'<circle cx="-9" cy="-41" r="1" fill="#c0392b" stroke="none"/><circle cx="-6" cy="-40" r="1" fill="#d6a12e" stroke="none"/><circle cx="7" cy="-40" r="1" fill="#2e6fd0" stroke="none"/><circle cx="9" cy="-43" r="1" fill="#c0392b" stroke="none"/>'
         f'<ellipse cx="0" cy="-56" rx="5.6" ry="6.6" fill="{PJ}"/>'
         f'<ellipse cx="-2.2" cy="-57" rx="1.3" ry=".9" fill="#1a1008" stroke="none"/><ellipse cx="2.2" cy="-57" rx="1.3" ry=".9" fill="#1a1008" stroke="none"/>'
         f'<path d="M-3 -52.5 q3 -1.6 6 0" fill="none" stroke="#2a1a0c" stroke-width="1"/><path d="M-.8 -51 v3.4 M.8 -51 v3.4" stroke="#2a1a0c" stroke-width=".9"/>'
         f'<path d="M-5.8 -60 Q0 -63.5 5.8 -60 L5.8 -58.4 L-5.8 -58.4 Z" fill="#b5301e" stroke-width=".8"/><path d="M5.6 -59.5 l3 2.5 l-.6 1.6 z" fill="#b5301e" stroke-width=".6"/>'
         # tricorne : calotte, bord relevé en trois cornes (pointe avant vers le bas), galon
         f'<path d="M-7.5 -63.5 C -8.5 -70 -4.5 -74 0 -74 C 4.5 -74 8.5 -70 7.5 -63.5 Z" fill="#1e140a"/>'
         f'<path d="M-17.5 -68 C -14.5 -61.5 -8 -59.5 0 -58 C 8 -59.5 14.5 -61.5 17.5 -68 C 13.5 -64.6 9.5 -64 6 -65 Q0 -63.2 -6 -65 C -9.5 -64 -13.5 -64.6 -17.5 -68 Z" fill="#241809"/>'
         f'<path d="M-17.5 -68 C -13.5 -64.6 -9.5 -64 -6 -65 Q0 -63.2 6 -65 C 9.5 -64 13.5 -64.6 17.5 -68" fill="none" stroke="#9a8256" stroke-width=".9"/></g>')
o.append(f'<path d="M{TX - 82} {TY - 30} V{TY - 74}" stroke="{ENCRE}" stroke-width="2.5"/>'
         f'<path d="M{TX - 81} {TY - 74} h28 l-6 9 l6 9 h-28 z" fill="#1e1206" stroke="{ENCRE}" stroke-width="1.5"/>'
         f'<circle cx="{TX - 69}" cy="{TY - 67}" r="3" fill="#efe0b8"/><path d="M{TX - 75} {TY - 61} l12 -4 M{TX - 75} {TY - 65} l12 4" stroke="#efe0b8" stroke-width="1.4"/>')
o.append(f'<text x="{TX}" y="{TY + 100}" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="22" fill="{ENCRE}" stroke="#cfae6e" stroke-width="5" paint-order="stroke">Tortuga</text>')
o.append(f'<text x="{TX}" y="{TY + 119}" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="14" fill="{ENCRE}" stroke="#cfae6e" stroke-width="4" paint-order="stroke">le repaire (Authentik), escale du capitaine Jack</text>')

# Rose des vents
pts = []
for i in range(16):
    a = i * math.pi / 8 - math.pi / 2
    rr = 85 if i % 4 == 0 else (52 if i % 2 == 0 else 34)
    pts.append((RX + rr * math.cos(a), RY + rr * math.sin(a)))
    a2 = a + math.pi / 16
    pts.append((RX + 12 * math.cos(a2), RY + 12 * math.sin(a2)))
o.append(f'<circle cx="{RX}" cy="{RY}" r="62" fill="none" stroke="{ENCRE}" stroke-width="1.5" opacity=".7"/>')
o.append(f'<polygon points="{" ".join("%.1f,%.1f" % p for p in pts)}" fill="#ead6a4" stroke="{ENCRE}" stroke-width="2"/>')
o.append(f'<circle cx="{RX}" cy="{RY}" r="6" fill="{ENCRE}"/>')

# Le X du trésor, sur l'île de Jellyfin
X, Y = 305, 370
o.append(f'<g stroke="#9b2318" stroke-width="9" stroke-linecap="round"><line x1="{X-20}" y1="{Y-20}" x2="{X+20}" y2="{Y+20}"/><line x1="{X+20}" y1="{Y-20}" x2="{X-20}" y2="{Y+20}"/></g>')

# La mention de rigueur
o.append(f'<text x="{W - 40}" y="962" text-anchor="end" font-family="Georgia, serif" font-style="italic" font-size="18" fill="{ENCRE}" opacity=".75">Hic sunt dracones… et des films en VF</text>')
# Le kraken : il sort des flots en bas de la carte et enlace un navire imprudent
CHAIR, CHAIR2 = "url(#seerrTete)", "url(#seerrTent)"
def tentacule(d, w=15):
    o.append(f'<path d="{d}" fill="none" stroke="{ENCRE}" stroke-width="{w + 5}" stroke-linecap="round"/>')
    o.append(f'<path d="{d}" fill="none" stroke="{CHAIR2}" stroke-width="{w}" stroke-linecap="round"/>')
TENT = ["M905 985 C 860 970, 820 930, 835 885 C 845 855, 878 858, 878 880 C 878 895, 862 897, 858 888",
        "M925 965 C 905 915, 930 870, 900 835 C 885 815, 860 822, 866 840",
        "M995 965 C 1015 915, 990 870, 1030 840 C 1050 825, 1075 840, 1062 858",
        "M1015 985 C 1065 975, 1100 930, 1085 890 C 1076 866, 1050 870, 1054 888 C 1057 900, 1072 898, 1072 888",
        "M960 975 C 955 930, 975 900, 958 870 C 950 856, 936 860, 940 872"]
o.append('<g transform="translate(-790 -50)">')
for d in TENT:
    tentacule(d)
# navire saisi : coque, mât, voile, pavillon
o.append(f'<g transform="translate(1138 872) rotate(-16) scale(1.35)" stroke="{ENCRE}" stroke-width="2.5" stroke-linejoin="round">'
         f'<path d="M-34 0 L34 0 L24 14 L-26 14 Z" fill="#7a5226"/><path d="M0 0 V-46" fill="none"/>'
         f'<path d="M2 -42 Q22 -28 2 -10 Z" fill="#eedcb0"/><path d="M0 -46 l12 4 l-12 4 z" fill="{ENCRE}"/></g>')
tentacule("M1020 990 C 1095 1005, 1165 965, 1160 905 C 1157 878, 1128 874, 1128 892 C 1128 904, 1144 904, 1146 894", 13)
# ventouses
for x, y in [(842, 905), (850, 930), (868, 950), (905, 900), (918, 875), (1002, 900), (1012, 875), (1080, 905), (1072, 930), (1052, 952), (962, 905), (960, 930)]:
    o.append(f'<circle cx="{x}" cy="{y}" r="3.2" fill="#e6cf9c" stroke="{ENCRE}" stroke-width="1.2"/>')
# tête : le dôme de Seerr, avec son œil unique
o.append(f'<path d="M880 1000 C 868 900, 1052 900, 1040 1000 C 1010 990, 910 990, 880 1000 Z" fill="{CHAIR}" stroke="{ENCRE}" stroke-width="3"/>')
o.append(f'<ellipse cx="968" cy="958" rx="30" ry="25" fill="#f3eefc" stroke="{ENCRE}" stroke-width="2.5"/>')
o.append('<circle cx="974" cy="961" r="16" fill="#0d1f5c"/><path d="M962 952 a10 10 0 0 1 12 -6" fill="none" stroke="#fff" stroke-width="3.5" stroke-linecap="round"/>')
# écume
o.append(f'<path d="M860 1000 q12 -10 24 0 t24 0 t24 0 t24 0 t24 0 t24 0 t24 0 t24 0 t24 0 t24 0 t24 0 t24 0" fill="none" stroke="{ENCRE}" stroke-width="3" stroke-linecap="round"/>')
o.append(f'<text x="960" y="1022" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="18" fill="{ENCRE}" stroke="#cfae6e" stroke-width="5" paint-order="stroke">Le Kraken des Demandes</text>')
o.append('</g>')

# Le Léviathan (clin d'œil à Léviator) : anneaux bleus au ventre crème, ailerons blancs, crête, gueule béante, moustaches
BLEU, VENTRE, BLANC = "#3d6fb0", "#e8d48a", "#f1ead8"
o.append(f'<g transform="translate(1585 448) scale(.88)" stroke="{ENCRE}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">')
o.append(f'<path d="M-6 2 q-16 -26 -40 -30 q10 14 6 26 q-18 -8 -30 0 q20 4 34 14 Z" fill="{BLANC}"/>')                      # queue
for x in (0, 62, 124):
    o.append(f'<path d="M{x} 2 q28 -76 56 0 Z" fill="{BLEU}"/>')
    o.append(f'<path d="M{x + 12} 2 q16 -46 32 0" fill="none" stroke="{VENTRE}" stroke-width="7"/>')
    o.append(f'<path d="M{x + 20} -34 l6 -22 l10 18 Z" fill="{BLANC}" stroke-width="2"/>')                                # aileron
# cou dressé vers la tête
o.append(f'<path d="M186 2 C 196 -60, 160 -110, 214 -160" fill="none" stroke="{ENCRE}" stroke-width="38"/>')
o.append(f'<path d="M186 2 C 196 -60, 160 -110, 214 -160" fill="none" stroke="{BLEU}" stroke-width="31"/>')
o.append(f'<path d="M178 0 C 186 -58, 150 -106, 202 -152" fill="none" stroke="{VENTRE}" stroke-width="9"/>')
o.append(f'<path d="M196 -70 l20 -6 l-8 18 Z M182 -118 l20 -4 l-10 16 Z" fill="{BLANC}" stroke-width="2"/>')
# tête : crâne, crête, gueule ouverte, crocs, moustaches, œil furieux
o.append(f'<path d="M200 -168 l-14 -34 l22 16 l4 -32 l16 30 l18 -24 l-2 36 Z" fill="#5b8fd0"/>')                           # crête
o.append(f'<path d="M262 -150 L316 -170 L308 -134 L258 -140 Z" fill="#5e1010"/>')                                             # intérieur de la gueule
o.append(f'<path d="M272 -142 Q288 -150 302 -140 Q290 -138 272 -142 Z" fill="#c4545a" stroke-width="1.2"/>')                        # langue
o.append(f'<path d="M196 -150 Q198 -196 236 -198 Q268 -198 284 -180 L318 -172 Q314 -164 304 -164 L266 -154 Q244 -144 214 -142 Z" fill="{BLEU}"/>')   # crâne et mâchoire du haut
o.append(f'<path d="M212 -140 Q236 -138 258 -141 L308 -134 Q302 -116 262 -110 Q228 -110 208 -126 Z" fill="{BLANC}"/>')              # mâchoire du bas
o.append(f'<path d="M274 -157 l3 9 l3 -10 Z M286 -160 l3 9 l3 -10 Z M298 -163 l2.5 8 l3 -9 Z M270 -141 l3 -8 l3 8.5 Z M283 -139.5 l3 -8 l3 8.5 Z M296 -137.5 l2.5 -7 l3 7.5 Z" fill="{BLANC}" stroke-width="1.2"/>')  # crocs
o.append(f'<path d="M284 -182 q22 -26 50 -16 q10 6 4 16" fill="none" stroke="{ENCRE}" stroke-width="6"/><path d="M284 -182 q22 -26 50 -16 q10 6 4 16" fill="none" stroke="{BLANC}" stroke-width="3"/>')
o.append(f'<path d="M274 -186 q6 -30 32 -36 q12 -1 15 9" fill="none" stroke="{ENCRE}" stroke-width="5"/><path d="M274 -186 q6 -30 32 -36 q12 -1 15 9" fill="none" stroke="{BLANC}" stroke-width="2.5"/>')
o.append(f'<path d="M232 -182 l20 6" fill="none" stroke-width="3.5"/><circle cx="244" cy="-174" r="4.5" fill="#c0392b" stroke-width="1.5"/>')
o.append(f'<path d="M-36 8 q10 -8 20 0 t20 0 t20 0 t20 0 t20 0 t20 0 t20 0 t20 0 t20 0 t20 0 t20 0 t20 0" fill="none"/>')
o.append('</g>')
o.append(f'<text x="1560" y="376" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="19" fill="{ENCRE}" stroke="#cfae6e" stroke-width="4" paint-order="stroke">Léviathan</text>')

# Poséidon façon roi des mers : torse musclé, chevelure et barbe blanches, haute couronne d'or, trident doré
PEAU2, OR = "#e0ac80", "#e3b23c"
o.append(f'<g transform="translate(960 926) scale(.78)" stroke="{ENCRE}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">')
o.append(f'<path d="M-26 -50 Q-40 -16 -34 10 L34 10 Q40 -16 26 -50 Z" fill="#f4f1ea"/>')                                       # chevelure
# queue de triton qui sort de l'eau, à gauche
o.append(f'<path d="M-96 40 Q-112 18 -104 0 Q-100 -8 -94 -4 Q-100 10 -92 22 Q-84 30 -80 40 Z" fill="#3f8f7a"/>')
o.append(f'<path d="M-104 0 Q-122 -10 -126 -22 Q-112 -18 -102 -10 Q-98 -24 -86 -30 Q-88 -14 -94 -4 Z" fill="#5fb39a"/>')
# torse en V : épaules larges, taille fine, pectoraux et abdominaux
o.append(f'<path d="M-50 -14 Q-44 -28 -22 -30 L22 -30 Q44 -28 50 -14 Q46 0 32 10 Q24 26 22 44 L-22 44 Q-24 26 -32 10 Q-46 0 -50 -14 Z" fill="{PEAU2}"/>')
o.append(f'<path d="M-30 -10 Q-16 2 -2 -6 M30 -10 Q16 2 2 -6 M0 -4 V40 M-12 12 Q-6 15 -2 12 M12 12 Q6 15 2 12 M-12 24 Q-6 27 -2 24 M12 24 Q6 27 2 24 M-38 -16 Q-46 -6 -42 4 M38 -16 Q46 -6 42 4" fill="none" stroke-width="1.6"/>')
for d, biceps in (("M-46 -18 Q-66 -14 -74 -44", (-62, -22)), ("M46 -18 Q62 -20 70 -56", (60, -26))):                         # bras musclés
    o.append(f'<path d="{d}" fill="none" stroke="{ENCRE}" stroke-width="17"/><path d="{d}" fill="none" stroke="{PEAU2}" stroke-width="12"/>')
    o.append(f'<ellipse cx="{biceps[0]}" cy="{biceps[1]}" rx="9" ry="7" fill="{PEAU2}" stroke-width="1.6"/>')
o.append(f'<path d="M-72 -34 l-8 3 M66 -42 l8 3" fill="none" stroke="{OR}" stroke-width="7"/>')                                   # bracelets d'or
o.append(f'<path d="M76 -134 V44" fill="none" stroke="{ENCRE}" stroke-width="6"/><path d="M76 -134 V44" fill="none" stroke="{OR}" stroke-width="3.5"/>')
o.append(f'<path d="M58 -118 V-146 M76 -134 V-160 M94 -118 V-146 M58 -118 Q76 -104 94 -118" fill="none" stroke="{ENCRE}" stroke-width="5.5"/>'
         f'<path d="M58 -118 V-146 M76 -134 V-160 M94 -118 V-146 M58 -118 Q76 -104 94 -118" fill="none" stroke="{OR}" stroke-width="3"/>')
o.append(f'<path d="M58 -146 l-4 8 h8 z M76 -160 l-4 8 h8 z M94 -146 l-4 8 h8 z" fill="{OR}" stroke-width="1.5"/>')
o.append(f'<ellipse cx="74" cy="-58" rx="9" ry="8" fill="{PEAU2}"/><ellipse cx="-76" cy="-46" rx="8" ry="8" fill="{PEAU2}"/>')    # mains
o.append(f'<circle cx="0" cy="-48" r="18" fill="{PEAU2}"/>')                                                                      # tête
o.append(f'<path d="M-19 -46 Q-28 -4 0 16 Q28 -4 19 -46 Q12 -32 0 -34 Q-12 -32 -19 -46 Z" fill="#f4f1ea"/>')                     # barbe
o.append(f'<path d="M-10 -36 Q0 -30 10 -36" fill="none" stroke-width="3" stroke="#d8d4ca"/>')                                      # moustache
o.append(f'<path d="M-13 -55 l10 3 M3 -52 l10 -3" fill="none" stroke="#f4f1ea" stroke-width="4"/><path d="M-8 -48 h3 M5 -48 h3" fill="none" stroke-width="2.5"/>')
o.append(f'<path d="M-18 -62 L-24 -92 L-11 -72 L-5 -100 L0 -74 L5 -100 L11 -72 L24 -92 L18 -62 Z" fill="{OR}"/>')                 # couronne
o.append(f'<path d="M-104 42 q13 -11 26 0 t26 0 t26 0 t26 0 t26 0 t26 0 t26 0 t26 0" fill="#957341"/>')
o.append('</g>')
o.append(f'<text x="960" y="988" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="19" fill="{ENCRE}" stroke="#cfae6e" stroke-width="4" paint-order="stroke">Poséidon</text>')

# La sirène sur son rocher : longue chevelure rouge, coquillages violets, queue verte à double nageoire
PEAU = "#f2cfae"
o.append(f'<g transform="translate(1425 842) scale(1.9)" stroke="{ENCRE}" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round">')
o.append(f'<path d="M-46 30 Q-40 8 -12 4 Q22 0 40 14 Q50 24 46 30 Z" fill="#7b6f62"/>')                                           # rocher
o.append(f'<path d="M-5 -2 C -8 10 -20 15 -33 12 C -40 10 -44 6 -49 7 L-48 12 C -42 12 -38 17 -32 19 C -16 22 5 14 7 -2 Z" fill="#2f9e6e"/>')  # queue
o.append(f'<path d="M-24 13 l3 -3 M-16 14 l3 -3 M-8 12 l3 -3 M0 8 l3 -3" fill="none" stroke="#1f6e4c" stroke-width="1"/>')
o.append(f'<path d="M-48 9 Q-58 -2 -64 -2 Q-58 6 -60 10 Q-58 14 -64 22 Q-56 20 -48 11 Z" fill="#4cbf8a"/>')                         # nageoire
o.append(f'<path d="M-6 -46 C -16 -48 -19 -32 -16 -16 C -14 -4 -19 8 -12 16 C -6 6 -4 -8 -2 -22 Z" fill="#d9301c"/>')                # chevelure (dos)
o.append(f'<path d="M-5 -32 C -8 -22 -7 -12 -5 -2 L7 -2 C 8 -12 7 -22 4 -32 Z" fill="{PEAU}"/>')                                    # buste
o.append(f'<ellipse cx="-2.6" cy="-23" rx="3.2" ry="2.6" fill="#8e5fc2" stroke-width="1"/><ellipse cx="3.6" cy="-23" rx="3.2" ry="2.6" fill="#8e5fc2" stroke-width="1"/>')
for d in ("M-4 -29 Q-11 -17 -9 -5", "M5 -29 Q11 -18 12 -6"):
    o.append(f'<path d="{d}" fill="none" stroke="{ENCRE}" stroke-width="3.4"/><path d="{d}" fill="none" stroke="{PEAU}" stroke-width="1.9"/>')
o.append(f'<circle cx="0" cy="-39" r="7" fill="{PEAU}"/>')
o.append(f'<path d="M-7 -41 C -9 -52 5 -55 9 -46 C 11 -41 9 -37 7 -34 C 6 -39 2 -43 -3 -42 C -5 -41 -6 -40 -7 -41 Z" fill="#e0301e"/>') # frange en vague
o.append(f'<circle cx="-1.6" cy="-39" r=".9" fill="#2a5db0" stroke="none"/><circle cx="3" cy="-39" r=".9" fill="#2a5db0" stroke="none"/><path d="M-1 -35.5 q1.5 1 3 0" fill="none" stroke-width=".8"/>')
o.append('</g>')
# le poisson : jaune, rayures et nageoires bleues
o.append(f'<g transform="translate(1520 795) scale(1.4)" stroke="{ENCRE}" stroke-width="1.4" stroke-linejoin="round">'
         f'<path d="M10 0 l10 -9 v18 z" fill="#2e6fd0"/><path d="M-4 -9 l6 -7 l6 7 z M-4 9 l6 6 l5 -6 z" fill="#2e6fd0"/>'
         f'<ellipse cx="-2" cy="0" rx="14" ry="10" fill="#f5cf1f"/>'
         f'<path d="M-2 -9.6 q3 9.6 0 19.2 M5 -8 q2 8 0 16" fill="none" stroke="#2e6fd0" stroke-width="3"/>'
         f'<circle cx="-9" cy="-2" r="2.4" fill="#fff" stroke-width="1"/><circle cx="-9.5" cy="-2" r="1.1" fill="{ENCRE}" stroke="none"/></g>')
o.append(f'<text x="1420" y="918" text-anchor="middle" font-family="Georgia, serif" font-style="italic" font-size="18" fill="{ENCRE}" stroke="#cfae6e" stroke-width="4" paint-order="stroke">La Sirène</text>')

# Taches en plus : auréoles de tasse (rhum ?), éclaboussures d'encre, traces de doigts graisseux, accrocs sur les bords
for cx, cy, r in [(1560, 260, 85), (300, 880, 70), (860, 150, 60), (1830, 990, 75)]:
    o.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#6b4318" opacity=".10" filter="url(#flou)"/>')
    o.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="#5a3510" stroke-width="5" opacity=".38" filter="url(#flou)"/>')
    o.append(f'<path d="M{cx - r * .9:.0f} {cy + r * .3:.0f} A{r} {r} 0 0 1 {cx + r * .6:.0f} {cy - r * .75:.0f}" fill="none" stroke="#4a2a0a" stroke-width="2.5" opacity=".35"/>')
for cx, cy, s in [(1150, 120, 1), (180, 560, .8), (1590, 1025, .8), (1250, 1000, .6)]:
    o.append(f'<g fill="#1e1206" opacity=".55" transform="translate({cx} {cy}) scale({s})">'
             + "".join(f'<circle cx="{random.uniform(-45, 45):.0f}" cy="{random.uniform(-30, 30):.0f}" r="{random.choice([2, 3, 4, 6, 9]) }"/>' for _ in range(14))
             + '<ellipse rx="16" ry="12"/></g>')
for cx, cy, r in [(980, 330, 120), (420, 980, 140), (1700, 120, 110), (90, 300, 130), (1300, 700, 150)]:
    o.append(f'<ellipse cx="{cx}" cy="{cy}" rx="{r}" ry="{r * .7:.0f}" fill="#4a2c0c" opacity=".16" filter="url(#flou)"/>')
for x, y, w, h in [(0, 210, 26, 60), (0, 760, 22, 48), (1894, 300, 26, 70), (700, 0, 70, 22), (1400, 1058, 80, 22), (1894, 840, 26, 50)]:
    o.append(f'<path d="M{x} {y} l{w} {h * .3:.0f} l{-w * .4:.0f} {h * .3:.0f} l{w * .6:.0f} {h * .4:.0f} L{x} {y + h} Z" fill="#1a0e03" opacity=".85" filter="url(#flou)"/>')

# Plis du parchemin (plié en 6) : ombre d'un côté, reflet de l'autre, usure aux croisements ; bords brûlés
for x in (640, 1280):
    o.append(f'<rect x="{x - 36}" y="0" width="72" height="{H}" fill="url(#pliV)"/>')
    o.append(f'<path d="M{x} 0 L{x + 3} {H * .35:.0f} L{x - 2} {H * .7:.0f} L{x + 1} {H}" stroke="#2a1806" stroke-width="1.6" fill="none" opacity=".55"/>')
o.append(f'<rect x="0" y="{H / 2 - 36:.0f}" width="{W}" height="72" fill="url(#pliH)"/>')
o.append(f'<path d="M0 {H / 2:.0f} L{W * .3:.0f} {H / 2 + 3:.0f} L{W * .65:.0f} {H / 2 - 2:.0f} L{W} {H / 2 + 1:.0f}" stroke="#2a1806" stroke-width="1.6" fill="none" opacity=".55"/>')
for x in (640, 1280):
    o.append(f'<circle cx="{x}" cy="{H / 2:.0f}" r="70" fill="url(#usure)"/>')
    o.append(f'<circle cx="{x}" cy="{H / 2:.0f}" r="9" fill="#f3e2b6" opacity=".5"/>')
o.append(f'<rect x="-10" y="-10" width="{W + 20}" height="{H + 20}" fill="none" stroke="#1e1004" stroke-width="95" filter="url(#bord)" opacity=".95"/>')
o.append('</svg>')
open(SORTIE, "w").write("\n".join(o))
print(SORTIE, os.path.getsize(SORTIE) // 1024, "Ko")

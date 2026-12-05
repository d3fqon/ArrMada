# Fabrique le SVG animé du pavillon (logo-anime.svg) depuis le logo fixe, sans dépendance.
# Usage : python3 -I ArrMada_Documentation_outils/fabriquer_logo_svg.py logo.svg logo-anime.svg
# Drapeau ArrMada animé en SVG (SMIL) à partir du logo fixe : le drapeau à plat (tissu, emblème, plis) est découpé en
# 60 bandes verticales ; chaque bande suit une vague qui part du mât. Net à toute taille, mais le navigateur recalcule
# chaque image : gourmand (version WebP conseillée). Usage : python3 -I - logo.svg sortie.svg
import math, re, sys
d = re.search(r' d="([^"]+)"', open(sys.argv[1]).read()).group(1)
X0, X1, Y0, Y1 = 21.0, 112.0, 15.0, 79.0
N, T, L, AMP, PAS = 60, 2.4, 62.0, 4.2, 16
w = (X1 - X0) / N
clips, bandes = [], []
for i in range(N):
    xa, xb = X0 + i * w, X0 + (i + 1) * w
    xc = (xa + xb) / 2
    a = AMP * ((xc - X0) / (X1 - X0)) ** 1.1
    ph = (xc - X0) / L
    vals = ";".join(f"0 {a * math.sin(2 * math.pi * (k / PAS - ph)):.2f}" for k in range(PAS + 1))
    clips.append(f'<clipPath id="b{i}"><rect x="{xa:.3f}" y="0" width="{xb - xa + (0 if i == N - 1 else .45):.3f}" height="100"/></clipPath>')
    bandes.append(f'<g clip-path="url(#b{i})"><g opacity=".999"><use href="#plat"><animateTransform attributeName="transform" type="translate" dur="{T}s" repeatCount="indefinite" values="{vals}"/></use></g></g>')
s = 0.052; tx = 66 - (84 + 510.5) * s; ty = 47 - (156 + 430) * s
nl = "\n"
open(sys.argv[2], "w").write(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="9 1 106 92" width="256" height="222"><title>ArrMada</title>
<defs>
<linearGradient id="plis" gradientUnits="userSpaceOnUse" x1="{X0 + L / 4}" y1="0" x2="{X0 + L / 4 + L}" y2="0" spreadMethod="repeat"><stop offset="0" stop-color="#fff" stop-opacity=".16"/><stop offset=".5" stop-color="#000" stop-opacity=".4"/><stop offset="1" stop-color="#fff" stop-opacity=".16"/><animateTransform attributeName="gradientTransform" type="translate" from="0 0" to="{L} 0" dur="{T}s" repeatCount="indefinite"/></linearGradient>
<linearGradient id="tenu" gradientUnits="userSpaceOnUse" x1="{X0}" x2="{X0 + 16}"><stop offset="0" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#fff"/></linearGradient>
<mask id="plis-masque"><rect x="{X0}" y="{Y0}" width="{X1 - X0}" height="{Y1 - Y0}" fill="url(#tenu)"/></mask>
<linearGradient id="bois" x1="0" x2="1"><stop offset="0" stop-color="#5c3a1e"/><stop offset=".45" stop-color="#a0703f"/><stop offset="1" stop-color="#4a2e17"/></linearGradient>
<radialGradient id="pomme" cx=".35" cy=".35" r=".7"><stop offset="0" stop-color="#ffe9a8"/><stop offset=".6" stop-color="#d4a437"/><stop offset="1" stop-color="#7a5a14"/></radialGradient>
<g id="plat"><rect x="{X0}" y="{Y0}" width="{X1 - X0}" height="{Y1 - Y0}" fill="#0b0b0d"/><g transform="translate({tx:.2f} {ty:.2f}) scale({s})"><path transform="translate(0,1180) scale(1,-1)" fill="#dee6e7" fill-rule="evenodd" d="{d}"/></g><rect x="{X0}" y="{Y0}" width="{X1 - X0}" height="{Y1 - Y0}" fill="url(#plis)" mask="url(#plis-masque)"/></g>
{nl.join(clips)}
</defs>
<rect x="14" y="8" width="7" height="112" rx="2" fill="url(#bois)"/><circle cx="17.5" cy="7" r="5" fill="url(#pomme)"/>
{nl.join(bandes)}
<path d="M{X0} {Y0} V{Y1}" stroke="#2a2a2e" stroke-width="2"/><path d="M21 16 h3 M21 78 h3" stroke="#c9b48a" stroke-width="2.4" stroke-linecap="round"/>
</svg>
''')

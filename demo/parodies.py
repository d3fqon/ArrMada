#!/usr/bin/env python3
"""Catalogue parodique de la démo : faux blockbusters, séries, albums et livres, avec titre, résumé (fr, en) et une jaquette
dessinée ici même (formes, dégradés, typographie ; aucune image reprise d'une œuvre). Clins d'œil assumés, rien de copié.

    python3 -I demo/parodies.py [deadpoule …]   → demo/affiches/*.webp et demo/parodies.json"""
import json, math, os, random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ICI, "affiches")
F = "/usr/share/fonts/opentype/"
POL = {"noir": F + "inter/InterDisplay-Black.otf", "serif": F + "urw-base35/C059-Bold.otf", "etroit": F + "urw-base35/NimbusSansNarrow-Bold.otf",
       "rond": "/usr/share/fonts/truetype/lato/Lato-Black.ttf", "gothique": F + "urw-base35/URWGothic-Demi.otf", "livre": F + "urw-base35/P052-Bold.otf"}

# id, type, titre fr, titre en, année, note, genre fr/en, motif, palette (fond haut, fond bas, accent), police, résumé fr, résumé en
FILMS = [
 ("pottier", "movie", "Harry Pottier et la Coupe de Feu de Camp", "Barry Plotter and the Campfire Cup", 2001, 7.6, ("Fantastique", "Fantasy"), "chateau", ("#1b1440", "#3b2a6b", "#f2c14e"), "serif",
  "Un jeune apprenti potier découvre qu'il est sorcier… de l'argile. Entre deux tours de main, il doit sauver l'école d'un vase maléfique.",
  "A young apprentice potter learns he is a wizard… of clay. Between two spins of the wheel, he must save the school from an evil vase."),
 ("etoiles-mer", "movie", "La Guerre des Étoiles de Mer", "Star Warts", 1977, 8.1, ("Science-fiction", "Sci-fi"), "planete", ("#020617", "#0f2a4a", "#ffe066"), "noir",
  "Il y a bien longtemps, dans un aquarium très, très lointain, une étoile de mer rebelle affronte l'Empire des Oursins.",
  "A long time ago, in an aquarium far, far away, a rebel starfish takes on the Sea Urchin Empire."),
 ("anneaux-oignon", "movie", "Le Seigneur des Anneaux d'Oignon", "The Lord of the Onion Rings", 2001, 8.8, ("Aventure", "Adventure"), "anneau", ("#2b1a0e", "#6b4a1f", "#f4c430"), "serif",
  "Neuf compagnons traversent la Terre du Milieu de la cuisine pour jeter l'Anneau d'Oignon dans la friteuse de la Montagne du Destin.",
  "Nine companions cross the Middle-earth of the kitchen to throw the Onion Ring into the deep fryer of Mount Doom."),
 ("titanouille", "movie", "Titanouille", "Tidanic", 1997, 7.9, ("Romance", "Romance"), "bateau", ("#0b1d3a", "#1f4e79", "#f7f1e3"), "serif",
  "Le plus grand pédalo du monde, réputé insubmersible, croise un glaçon de soda. Une histoire d'amour qui tient (presque) sur une planche.",
  "The world's biggest pedalo, said to be unsinkable, meets an ice cube from a soda. A love story that (almost) fits on a plank."),
 ("jurassic-parking", "movie", "Jurassic Parking", "Jurassic Parking", 1993, 8.2, ("Aventure", "Adventure"), "dino", ("#0d2b1d", "#2e6b3f", "#ffb627"), "noir",
  "Un milliardaire ouvre un parking géant gardé par des dinosaures. Ce qui pourrait mal tourner ? Les places handicapés, déjà.",
  "A billionaire opens a giant car park guarded by dinosaurs. What could go wrong? The disabled spaces, for a start."),
 ("vengeurs-dimanche", "movie", "Les Vengeurs du Dimanche", "The Sunday Avengers", 2012, 8.0, ("Action", "Action"), "heros", ("#3a0a0a", "#8b1e1e", "#ffd23f"), "noir",
  "Six super-héros à la retraite se réunissent chaque dimanche pour sauver le monde… et le gigot de mamie.",
  "Six retired superheroes meet every Sunday to save the world… and grandma's roast."),
 ("dents-baignoire", "movie", "Les Dents de la Baignoire", "Bathtub Jaws", 1975, 8.1, ("Frisson", "Thriller"), "requin", ("#062a3a", "#0c5d7a", "#ffffff"), "noir",
  "Cet été, plus personne n'ose prendre son bain. Un canard en plastique a vu quelque chose sous la mousse.",
  "This summer, nobody dares take a bath. A rubber duck saw something under the foam."),
 ("grandmatrice", "movie", "La Matrice de Mamie", "The Grandmatrix", 1999, 8.7, ("Science-fiction", "Sci-fi"), "code", ("#000000", "#06260f", "#39ff6a"), "etroit",
  "Pilule bleue : tu retournes au salon. Pilule rouge : mamie te montre jusqu'où va le tricot.",
  "Blue pill: back to the living room. Red pill: grandma shows you how deep the knitting goes."),
 ("indiana-jaune", "movie", "Indiana Jaune et le Temple Perdu de Vue", "Indiana Bones and the Temple Out of Sight", 1981, 8.4, ("Aventure", "Adventure"), "chapeau", ("#3b2410", "#a4622a", "#ffe8b0"), "serif",
  "Un archéologue au chapeau mou cherche un temple perdu… qu'il avait juste garé derrière la dune.",
  "An archaeologist in a soft hat looks for a lost temple… that he'd just parked behind the dune."),
 ("futon", "movie", "Retour vers le Futon", "Back to the Futon", 1985, 8.5, ("Comédie", "Comedy"), "voiture", ("#1a0f3d", "#ff5e3a", "#ffd166"), "noir",
  "Un adolescent remonte le temps à bord d'un canapé-lit modifié. Il doit pousser ses parents à se rencontrer… dans un magasin de meubles.",
  "A teenager travels back in time on a souped-up sofa bed. He has to get his parents to meet… in a furniture shop."),
 ("parrain-bapteme", "movie", "Le Parrain de Baptême", "The Godmother-in-Law", 1972, 9.2, ("Drame", "Drama"), "rose", ("#0a0a0a", "#2b2b2b", "#c9a227"), "serif",
  "On ne refuse rien au parrain : ni ses dragées, ni ses discours de quarante minutes.",
  "Nobody says no to the godfather: not to his sugared almonds, nor to his forty-minute speeches."),
 ("pirates-douche", "movie", "Pirates des Caraïbes de Douche", "Pirates of the Car Wash", 2003, 8.0, ("Aventure", "Adventure"), "crane", ("#08182b", "#1d3f5e", "#e8d8a8"), "gothique",
  "Le capitaine Jack Sparadrap court les mers de la salle de bains à la recherche du savon maudit.",
  "Captain Jack Sticking-plaster sails the bathroom seas in search of the cursed soap."),
 ("reine-glacons", "movie", "La Reine des Glaçons", "Frozen Peas", 2013, 7.4, ("Animation", "Animation"), "flocon", ("#0b3c6b", "#7fc8f8", "#ffffff"), "rond",
  "Une princesse au pouvoir de tout transformer en glaçons ouvre le bar à cocktails le plus froid du royaume.",
  "A princess who turns everything into ice cubes opens the coldest cocktail bar in the kingdom."),
 ("roi-lionel", "movie", "Le Roi Lionel", "The Lyin' King", 1994, 8.5, ("Animation", "Animation"), "lion", ("#5a1e02", "#f08c00", "#ffe066"), "rond",
  "Simba-Lionel, comptable dans la savane, apprend que le cycle de la vie comprend aussi les impôts.",
  "Simba-Lionel, a savannah accountant, learns that the circle of life includes taxes too."),
 ("toy-storage", "movie", "Toy Histoire de Grenier", "Toy Storage", 1995, 8.3, ("Animation", "Animation"), "etoile", ("#0e4c92", "#5ab0f2", "#ffcc00"), "rond",
  "Quand les enfants grandissent, les jouets montent au grenier. Là-haut, une grande évasion se prépare.",
  "When the kids grow up, the toys go up to the attic. Up there, a great escape is being planned."),
 ("napception", "movie", "Incepsieste", "Napception", 2010, 8.8, ("Science-fiction", "Sci-fi"), "spirale", ("#101820", "#3a506b", "#e0e0e0"), "noir",
  "Une équipe d'élite s'infiltre dans les rêves pendant la sieste. Problème : la toupie ne s'arrête jamais de tourner.",
  "An elite team sneaks into dreams during nap time. Problem: the spinning top never stops."),
 ("intersteak", "movie", "Intersteak", "Intersteak", 2014, 8.7, ("Science-fiction", "Sci-fi"), "trou-noir", ("#000000", "#14112b", "#ff9f43"), "noir",
  "Pour sauver le barbecue de l'humanité, un équipage traverse un trou noir… et découvre que la cuisson y dure sept ans.",
  "To save humanity's barbecue, a crew flies through a black hole… and finds that cooking takes seven years in there."),
 ("mission-improbable", "movie", "Mission Improbable", "Mission Improbable", 1996, 7.7, ("Action", "Action"), "meche", ("#1c1c1c", "#4a0d0d", "#ff3b30"), "noir",
  "Votre mission, si vous l'acceptez : retrouver la télécommande avant le début du film. Ce message s'autodétruira dans cinq secondes.",
  "Your mission, should you choose to accept it: find the remote before the film starts. This message will self-destruct in five seconds."),
 ("top-gourde", "movie", "Top Gourde", "Top Gum", 1986, 7.0, ("Action", "Action"), "avion", ("#e76f51", "#264653", "#f4f1de"), "noir",
  "Les meilleurs pilotes de la base aérienne s'affrontent… au concours de la plus grosse bulle de chewing-gum.",
  "The best pilots on the air base compete… in the biggest bubble-gum bubble contest."),
 ("homme-araignee", "movie", "L'Homme-Araignée du Grenier", "Spider-Gran", 2002, 7.4, ("Action", "Action"), "toile", ("#0c1445", "#b3001b", "#ffffff"), "noir",
  "Mordue par une araignée en rangeant le grenier, une grand-mère tisse des toiles… et des pulls pour tout le quartier.",
  "Bitten by a spider while tidying the attic, a grandmother spins webs… and jumpers for the whole neighbourhood."),
 ("dunette", "movie", "Dunette", "Dune-ette", 2021, 8.0, ("Science-fiction", "Sci-fi"), "dune", ("#3d1f0b", "#d98e04", "#fff1c1"), "gothique",
  "Sur la planète Plage, l'épice la plus précieuse est le sable dans le sandwich. Celui qui contrôle la glacière contrôle l'univers.",
  "On the planet Beach, the most precious spice is the sand in your sandwich. Whoever controls the cool box controls the universe."),
 ("lents-tranquilles", "movie", "Lents et Tranquilles", "Slow & Serene", 2001, 6.9, ("Action", "Action"), "volant", ("#111111", "#ff6b00", "#ffffff"), "etroit",
  "Dom ne vit que pour la vitesse… limitée à 30 km/h. La famille, c'est sacré ; le clignotant aussi.",
  "Dom lives for speed… capped at 30 km/h. Family is sacred; so is the indicator."),
 ("gladiateur-petanque", "movie", "Gladiateur de Pétanque", "Bocciator", 2000, 8.5, ("Péplum", "Epic"), "casque", ("#2a1a0a", "#8c5a2b", "#e8c07d"), "serif",
  "Trahi par l'empereur, un général devient le plus grand pointeur de l'arène. Il va tirer… ou il va pointer ?",
  "Betrayed by the emperor, a general becomes the arena's greatest boules player. Will he shoot… or will he point?"),
 ("oppenhamster", "movie", "Oppenhamster", "Oppenhamster", 2023, 8.3, ("Drame", "Drama"), "hamster", ("#1a1a1a", "#7a2e0e", "#ffb347"), "serif",
  "L'histoire vraie (ou presque) du hamster qui inventa la roue la plus puissante du monde.",
  "The true (ish) story of the hamster who invented the world's most powerful wheel."),
]
SERIES = [
 ("trone-fourchettes", "tv", "Le Trône de Fourchettes", "Game of Scones", 2011, 9.2, ("Fantastique", "Fantasy"), "couronne", ("#14161a", "#4a4e57", "#d9d9d9"), "serif",
  "Sept familles se disputent le Trône de Fourchettes. L'hiver arrive ; le dessert, jamais.", "Seven houses fight over the Iron Fork Throne. Winter is coming; dessert never does."),
 ("breaking-baguette", "tv", "Breaking Baguette", "Breaking Baguette", 2008, 9.5, ("Drame", "Drama"), "baguette", ("#2d5016", "#c9a227", "#fff8dc"), "noir",
  "Un professeur de chimie devient le boulanger le plus redouté d'Albuquerque. Sa recette : 99,1 % de pureté beurre.",
  "A chemistry teacher becomes Albuquerque's most feared baker. His recipe: 99.1% pure butter."),
 ("choses-etranges", "tv", "Choses Étranges au Club de Tricot", "Stranger Strings", 2016, 8.7, ("Frisson", "Thriller"), "laine", ("#0a0a0a", "#5c0a0a", "#ff2a2a"), "serif",
  "Années 80. Un club de tricot découvre qu'une maille à l'envers ouvre un passage vers un monde parallèle.",
  "The 80s. A knitting club finds that a purl stitch opens a gateway to a parallel world."),
 ("casa-papier-peint", "tv", "La Casa de Papier Peint", "Wallpaper Heist", 2017, 8.2, ("Policier", "Crime"), "masque", ("#3a0000", "#b30000", "#ffffff"), "noir",
  "Huit braqueurs en combinaison rouge s'enferment dans un magasin de bricolage pour refaire toute la déco.",
  "Eight robbers in red overalls lock themselves in a DIY store to redo all the decor."),
 ("bureau-patinoire", "tv", "Le Bureau sur Glace", "The Off-Ice", 2005, 8.9, ("Comédie", "Comedy"), "agrafeuse", ("#dfe7ef", "#8aa1b8", "#1f2d3d"), "etroit",
  "Le quotidien d'une entreprise de papier installée, on ne sait pourquoi, au milieu d'une patinoire.",
  "Everyday life at a paper company that, for some reason, sits in the middle of an ice rink."),
 ("kaamelotte", "tv", "Kaamelotte de Beurre", "Butterlot", 2005, 8.6, ("Comédie", "Comedy"), "epee", ("#3b1d0f", "#7a4b23", "#f2d16b"), "gothique",
  "Le roi Arthur et ses chevaliers cherchent le Graal. Ils trouvent surtout le beurre, et c'est déjà pas mal.",
  "King Arthur and his knights seek the Grail. Mostly they find butter, which is not bad either."),
]
# Ajouts : après les séries, pour ne pas décaler les accroches tirées dans l'ordre ; accroche propre (fr, en) dans ACCROCHES
AJOUTS = [
 ("deadpoule", "movie", "Deadpoule", "Dead Poultry", 2016, 8.0, ("Comédie d'action", "Action comedy"), "poule", ("#2a0508", "#a3121c", "#ffffff"), "noir",
  "Une poule masquée, bavarde et increvable, traque le renard qui a ruiné son poulailler. Elle parle au public, casse des œufs et marche sur les pieds de tout le monde. Vous allez prendre votre pied.",
  "A masked, chatty, unkillable hen hunts the fox who wrecked her coop. She talks to the audience, breaks eggs and treads on everyone's toes. You'll get a real kick out of it."),
]
ACCROCHES = {"deadpoule": ("Vous allez prendre votre pied", "You'll get a real kick out of it")}
ALBUMS = [
 ("daft-pink", "Random Access Mammouths", "Daft Pink", 2013, "disque", ("#0d0d0d", "#e0b0ff", "#ffffff"), "noir"),
 ("queen-mary", "Une Nuit à l'Opéra de Quatre Sous", "Queen Mary", 1975, "couronne", ("#1a0033", "#c0a060", "#ffffff"), "serif"),
 ("rolling-scones", "Sticky Fingers de Confiture", "The Rolling Scones", 1971, "scone", ("#ffffff", "#d00000", "#111111"), "noir"),
 ("nirvanille", "Nevermind the Biscuits", "Nirvanille", 1991, "vague", ("#00507a", "#4fc3f7", "#ffffff"), "etroit"),
 ("abbaguette", "Super Trouper de Boulangerie", "ABBAguette", 1980, "etoile", ("#ff9ec7", "#ffd6e7", "#3a0ca3"), "rond"),
 ("led-zepplin", "Escalier pour le Grenier", "Led Zepline", 1971, "escalier", ("#2b2b2b", "#8a8a8a", "#f2e9d8"), "gothique"),
 ("pink-floyd", "La Face Cachée de la Lune de Miel", "Pink Flamand", 1973, "flamant", ("#1b1033", "#3d1f5c", "#ffd1e8"), "noir"),
 ("beyonsaie", "Lemonade de Grand-Mère", "Beyonsaie", 2016, "citron", ("#2b2b2b", "#f9d71c", "#ffffff"), "serif"),
]
LIVRES = [
 ("monte-crisco", "Le Comte de Monte-Crisco", "Alexandre Dumasse", "livre", ("#3a1c0a", "#8b4a1c", "#f2d16b"), "livre"),
 ("petit-prince-belair", "Le Petit Prince de Bel-Air", "Antoine de Saint-Expéry-Mental", "planete", ("#0b2545", "#5d8bf4", "#ffd166"), "livre"),
 ("vingt-mille", "Vingt Mille Lieues sous les Mères", "Jules Vernis", "requin", ("#03263b", "#0b6e99", "#e0fbfc"), "livre"),
 ("misérables", "Les Mise-à-Rables", "Victor Hugo-Boss", "chateau", ("#1c1c1c", "#5a5a5a", "#e0d6c3"), "livre"),
 ("tour-monde", "Le Tour du Monde en 80 Siestes", "Phileas Flemme", "avion", ("#0f4c5c", "#e36414", "#fbf8cc"), "livre"),
 ("trois-mousquetaires", "Les Trois Mousse-quetaires", "Alexandre Dumasse", "epee", ("#4a0e0e", "#a4161a", "#f5cb5c"), "livre"),
]


def hexa(h): h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def mix(a, b, t): return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def degrade(w, h, haut, bas):
    im = Image.new("RGB", (w, h)); d = ImageDraw.Draw(im)
    for y in range(h): d.line([(0, y), (w, y)], fill=mix(haut, bas, y / max(1, h - 1)))
    return im


def motif(d, nom, w, h, acc, sombre, rnd):
    """Une silhouette simple au centre de l'affiche (aplats, pas de détail)."""
    cx, cy = w / 2, h * (0.36 if h > w * 1.2 else 0.43); s = min(w, h) / 300
    A, S = acc, sombre
    def poly(pts, f): d.polygon([(cx + x * s, cy + y * s) for x, y in pts], fill=f)
    def ell(x0, y0, x1, y1, f=None, o=None, wd=1): d.ellipse([cx + x0 * s, cy + y0 * s, cx + x1 * s, cy + y1 * s], fill=f, outline=o, width=int(wd * s))
    def rect(x0, y0, x1, y1, f): d.rectangle([cx + x0 * s, cy + y0 * s, cx + x1 * s, cy + y1 * s], fill=f)
    if nom == "chateau":
        ell(-110, -150, -50, -90, A)
        rect(-90, -20, 90, 90, S)
        for x in (-90, -30, 30, 70):
            rect(x, -60, x + 22, 90, S); poly([(x - 4, -60), (x + 11, -95), (x + 26, -60)], S)
        for x in (-60, 0, 45): rect(x, 20, x + 10, 34, A)
    elif nom == "planete":
        for _ in range(60): x, y = rnd.uniform(-150, 150), rnd.uniform(-160, 160); ell(x, y, x + 2.2, y + 2.2, (255, 255, 255))
        ell(-70, -70, 70, 70, A); d.arc([cx - 115 * s, cy - 28 * s, cx + 115 * s, cy + 28 * s], 160, 380, fill=(255, 255, 255), width=int(5 * s))
        poly([(0, -30), (8, -8), (30, -8), (12, 6), (18, 28), (0, 15), (-18, 28), (-12, 6), (-30, -8), (-8, -8)], (255, 120, 90))
    elif nom == "anneau":
        ell(-80, -80, 80, 80, None, A, 22); ell(-58, -58, 58, 58, None, mix(A, (255, 255, 255), .4), 6)
        for k in range(10): a = k / 10 * 2 * math.pi; ell(110 * math.cos(a) - 4, 110 * math.sin(a) - 4, 110 * math.cos(a) + 4, 110 * math.sin(a) + 4, A)
    elif nom == "bateau":
        ell(-60, -130, 60, -10, mix(A, S, .3))
        poly([(-120, 40), (120, 40), (95, 85), (-95, 85)], S); rect(-80, 5, 70, 40, A)
        for x in (-50, -5, 40): rect(x, -45, x + 22, 5, S); rect(x, -55, x + 22, -45, (200, 40, 40))
        for k in range(4): d.arc([cx - 150 * s, cy + (95 + k * 12) * s, cx + 150 * s, cy + (115 + k * 12) * s], 200, 340, fill=A, width=int(2 * s))
    elif nom == "dino":
        ell(-120, -120, 120, 120, A)
        poly([(-90, 70), (-60, 10), (-20, -10), (10, -60), (45, -75), (70, -60), (60, -45), (30, -40), (35, 0), (60, 20), (40, 25), (25, 10), (20, 40), (40, 75), (15, 75), (0, 45), (-30, 45), (-40, 75), (-65, 75), (-60, 45)], S)
        ell(48, -66, 54, -60, A)
    elif nom == "heros":
        for k in range(16):
            a = k / 16 * 2 * math.pi; poly([(0, 0), (200 * math.cos(a), 200 * math.sin(a)), (200 * math.cos(a + .2), 200 * math.sin(a + .2))], mix(S, A, .25))
        poly([(0, -95), (75, -55), (60, 55), (0, 100), (-60, 55), (-75, -55)], A); poly([(0, -60), (40, -35), (32, 30), (0, 55), (-32, 30), (-40, -35)], S)
        poly([(0, -38), (9, -12), (36, -12), (14, 4), (22, 30), (0, 14), (-22, 30), (-14, 4), (-36, -12), (-9, -12)], A)
    elif nom == "requin":
        for k in range(5): d.arc([cx - 160 * s, cy + (30 + k * 18) * s, cx + 160 * s, cy + (70 + k * 18) * s], 200, 340, fill=A, width=int(3 * s))
        poly([(-40, 50), (10, -80), (30, 50)], A)
        ell(70, -110, 110, -70, (255, 214, 0)); poly([(105, -95), (125, -88), (105, -82)], (255, 140, 0))
    elif nom == "code":
        f = ImageFont.truetype(POL["etroit"], int(14 * s))
        for col in range(18):
            x = -150 + col * 17
            for row in range(rnd.randint(6, 22)):
                d.text((cx + x * s, cy + (-170 + row * 16) * s), rnd.choice("0110<>{}#$"), font=f, fill=mix(S, A, rnd.uniform(.3, 1)))
        ell(-28, -18, 28, 18, (40, 90, 255)); ell(-28 + 70, -18, 28 + 70, 18, (230, 30, 30))
    elif nom == "chapeau":
        ell(-150, 20, 150, 120, mix(S, A, .3))
        poly([(-110, 10), (110, 10), (130, 25), (-130, 25)], S); poly([(-65, 10), (-55, -60), (55, -60), (65, 10)], S); rect(-60, -12, 60, 0, A)
    elif nom == "voiture":
        for k in range(8): rect(-150, 40 + k * 7, 150, 42 + k * 7, mix(A, S, k / 8))
        poly([(-110, 30), (-80, -10), (40, -10), (75, 10), (115, 15), (115, 35), (-110, 35)], S); rect(-60, -2, 30, 10, A)
        ell(-85, 20, -45, 60, (30, 30, 30)); ell(50, 20, 90, 60, (30, 30, 30))
        for y in (-5, 8, 21): d.line([(cx - 150 * s, cy + y * s), (cx - 115 * s, cy + y * s)], fill=A, width=int(3 * s))
    elif nom == "rose":
        ell(-60, -90, 60, 30, (150, 15, 25)); ell(-35, -70, 35, 0, (190, 25, 40))
        d.line([(cx, cy + 25 * s), (cx + 10 * s, cy + 130 * s)], fill=(40, 90, 40), width=int(5 * s)); poly([(5, 70), (40, 55), (12, 85)], (40, 90, 40))
        d.line([(cx - 150 * s, cy - 120 * s), (cx + 150 * s, cy - 120 * s)], fill=A, width=int(2 * s))
    elif nom == "crane":
        ell(-60, -90, 60, 20, A); rect(-35, 5, 35, 40, A); ell(-35, -55, -8, -25, S); ell(8, -55, 35, -25, S); poly([(0, -20), (-8, -5), (8, -5)], S)
        for k in range(-2, 3): rect(k * 12 - 4, 22, k * 12 + 4, 38, S)
        d.line([(cx - 95 * s, cy + 50 * s), (cx + 95 * s, cy + 105 * s)], fill=A, width=int(14 * s)); d.line([(cx + 95 * s, cy + 50 * s), (cx - 95 * s, cy + 105 * s)], fill=A, width=int(14 * s))
    elif nom == "flocon":
        for k in range(6):
            a = k / 6 * 2 * math.pi; x, y = 100 * math.cos(a), 100 * math.sin(a)
            d.line([(cx, cy), (cx + x * s, cy + y * s)], fill=A, width=int(8 * s))
            for t in (.5, .75):
                for sg in (-1, 1):
                    b = a + sg * .6; d.line([(cx + x * t * s, cy + y * t * s), (cx + (x * t + 30 * math.cos(b)) * s, cy + (y * t + 30 * math.sin(b)) * s)], fill=A, width=int(5 * s))
        ell(-14, -14, 14, 14, A)
    elif nom == "lion":
        for k in range(24): a = k / 24 * 2 * math.pi; poly([(0, 0), (105 * math.cos(a - .14), 105 * math.sin(a - .14)), (125 * math.cos(a), 125 * math.sin(a)), (105 * math.cos(a + .14), 105 * math.sin(a + .14))], mix(S, A, .5))
        ell(-70, -70, 70, 70, A); ell(-35, -25, -15, -5, S); ell(15, -25, 35, -5, S); poly([(-14, 15), (14, 15), (0, 30)], S)
        poly([(-90, -50), (-65, -95), (-45, -60)], (255, 210, 0)); poly([(90, -50), (65, -95), (45, -60)], (255, 210, 0))
    elif nom == "etoile":
        for r, c in ((120, mix(S, A, .3)), (90, A)):
            poly([(r * (1 if k % 2 == 0 else .45) * math.cos(-math.pi / 2 + k * math.pi / 5), r * (1 if k % 2 == 0 else .45) * math.sin(-math.pi / 2 + k * math.pi / 5)) for k in range(10)], c)
        for _ in range(14): x, y = rnd.uniform(-140, 140), rnd.uniform(-150, 150); ell(x, y, x + 5, y + 5, (255, 255, 255))
    elif nom == "spirale":
        pts = [(cx + (4 + t * 2.1) * math.cos(t * .35) * s, cy + (4 + t * 2.1) * math.sin(t * .35) * s) for t in range(0, 70)]
        d.line(pts, fill=A, width=int(6 * s)); poly([(-18, 105), (18, 105), (0, 145)], A); rect(-3, 85, 3, 105, A)
    elif nom == "trou-noir":
        for k in range(12, 0, -1): ell(-15 * k, -5 * k, 15 * k, 5 * k, mix(S, A, (12 - k) / 12))
        ell(-45, -45, 45, 45, (0, 0, 0)); d.arc([cx - 70 * s, cy - 70 * s, cx + 70 * s, cy + 70 * s], 180, 360, fill=A, width=int(6 * s))
    elif nom == "meche":
        pts = [(cx + (-150 + i * 6) * s, cy + (60 + 25 * math.sin(i / 4)) * s) for i in range(40)]
        d.line(pts, fill=(220, 220, 220), width=int(3 * s)); ell(80, 30, 110, 95, A); ell(88, 40, 102, 65, (255, 230, 120))
        rect(-120, -110, 120, -20, mix(S, (0, 0, 0), .3)); d.text((cx - 105 * s, cy - 92 * s), "00:05", font=ImageFont.truetype(POL["etroit"], int(56 * s)), fill=A)
    elif nom == "avion":
        ell(-140, -140, 140, 140, mix(A, S, .55))
        poly([(-110, 0), (90, -8), (120, 0), (90, 8)], A); poly([(-10, -4), (-50, -70), (-25, -70), (30, -4)], A); poly([(-10, 4), (-50, 70), (-25, 70), (30, 4)], A)
        poly([(-100, -2), (-120, -30), (-105, -30), (-85, -2)], A)
    elif nom == "toile":
        for k in range(10):
            a = k / 10 * 2 * math.pi; d.line([(cx, cy), (cx + 170 * math.cos(a) * s, cy + 170 * math.sin(a) * s)], fill=A, width=int(2 * s))
        for r in range(25, 180, 25):
            d.line([(cx + r * math.cos(k / 10 * 2 * math.pi) * s, cy + r * math.sin(k / 10 * 2 * math.pi) * s) for k in range(11)], fill=A, width=int(2 * s))
        ell(-20, 30, 20, 70, (20, 20, 20)); d.line([(cx, cy - 170 * s), (cx, cy + 30 * s)], fill=(20, 20, 20), width=int(2 * s))
    elif nom == "dune":
        ell(30, -120, 110, -40, A)
        for k, c in enumerate([mix(S, A, .2), mix(S, A, .45), mix(S, A, .7)]):
            d.pieslice([cx - (220 - k * 30) * s, cy + (0 + k * 35) * s, cx + (260 - k * 70) * s, cy + (260 + k * 35) * s], 180, 360, fill=c)
        for i in range(3): ell(-120 + i * 18, 45, -112 + i * 18, 53, (20, 10, 0))
    elif nom == "volant":
        ell(-100, -100, 100, 100, None, A, 16); ell(-22, -22, 22, 22, A)
        for a in (90, 210, 330): r = math.radians(a); d.line([(cx, cy), (cx + 90 * math.cos(r) * s, cy + 90 * math.sin(r) * s)], fill=A, width=int(14 * s))
        d.text((cx - 22 * s, cy + 110 * s), "30", font=ImageFont.truetype(POL["noir"], int(40 * s)), fill=(255, 255, 255))
    elif nom == "casque":
        ell(-130, -130, 130, 130, mix(S, A, .25))
        poly([(-70, 60), (-75, -20), (-40, -70), (40, -70), (75, -20), (70, 60), (25, 60), (25, 0), (-25, 0), (-25, 60)], A)
        for k in range(9): rect(-45 + k * 10, -110 + abs(k - 4) * 6, -38 + k * 10, -70, (180, 20, 20))
        ell(80, 70, 125, 115, (170, 170, 175)); ell(-125, 75, -95, 105, (170, 170, 175))
    elif nom == "hamster":
        ell(-110, -110, 110, 110, None, A, 10)
        for k in range(12): a = k / 12 * 2 * math.pi; d.line([(cx, cy), (cx + 105 * math.cos(a) * s, cy + 105 * math.sin(a) * s)], fill=mix(S, A, .6), width=int(3 * s))
        ell(-45, -10, 45, 70, (230, 170, 100)); ell(-30, -40, 30, 15, (230, 170, 100)); ell(-20, -48, -6, -34, (230, 170, 100)); ell(6, -48, 20, -34, (230, 170, 100))
        ell(-14, -20, -6, -12, (0, 0, 0)); ell(6, -20, 14, -12, (0, 0, 0))
    elif nom == "couronne":
        poly([(-90, 40), (-100, -50), (-50, 0), (0, -70), (50, 0), (100, -50), (90, 40)], A); rect(-90, 40, 90, 62, A)
        for x in (-50, 0, 50): ell(x - 9, 45, x + 9, 58, (180, 20, 40))
        for k in range(-3, 4): d.line([(cx + k * 30 * s, cy + 80 * s), (cx + k * 34 * s, cy + 150 * s)], fill=mix(S, A, .5), width=int(6 * s))
    elif nom == "baguette":
        for k in range(10): ell(-150 + k * 30, 90, -120 + k * 30, 120, mix(S, A, .3))
        d.line([(cx - 110 * s, cy + 60 * s), (cx + 110 * s, cy - 60 * s)], fill=(200, 140, 60), width=int(36 * s))
        for k in range(-3, 4): d.line([(cx + (k * 26 - 10) * s, cy + (-k * 14 + 8) * s), (cx + (k * 26 + 10) * s, cy + (-k * 14 - 8) * s)], fill=(240, 210, 150), width=int(4 * s))
    elif nom == "laine":
        ell(-70, -40, 70, 100, (200, 30, 30))
        for k in range(6): d.arc([cx - 70 * s, cy + (-40 + k * 12) * s, cx + 70 * s, cy + (100 - k * 12) * s], 0, 360, fill=(120, 0, 0), width=int(2 * s))
        d.line([(cx - 60 * s, cy - 120 * s), (cx + 20 * s, cy + 10 * s)], fill=A, width=int(5 * s)); d.line([(cx + 60 * s, cy - 120 * s), (cx - 20 * s, cy + 10 * s)], fill=A, width=int(5 * s))
        for _ in range(20): x, y = rnd.uniform(-150, 150), rnd.uniform(-170, -60); ell(x, y, x + 3, y + 3, (255, 60, 60))
    elif nom == "masque":
        ell(-80, -100, 80, 90, (245, 240, 230)); poly([(-50, -30), (-15, -25), (-20, -10), (-50, -15)], S); poly([(50, -30), (15, -25), (20, -10), (50, -15)], S)
        d.arc([cx - 40 * s, cy + 10 * s, cx + 40 * s, cy + 60 * s], 20, 160, fill=S, width=int(5 * s)); poly([(-40, 0), (-10, 15), (-40, 12)], S); poly([(40, 0), (10, 15), (40, 12)], S)
    elif nom == "poule":   # poule masquée, deux cuillères en bois croisées dans le dos, patte tendue vers le spectateur
        s *= .84; cx += 14 * s; cy += 16 * s   # tout tient dans l'affiche, sous l'accroche
        bois, rouge, fonce, noir, jaune = (176, 120, 62), (208, 28, 40), (150, 14, 26), (22, 18, 20), (255, 183, 40)
        for c in (-1, 1):
            d.line([(cx - 70 * c * s, cy + 70 * s), (cx + 92 * c * s, cy - 118 * s)], fill=bois, width=int(9 * s)); ell(92 * c - 17, -142, 92 * c + 17, -98, bois); ell(92 * c - 9, -134, 92 * c + 9, -108, (140, 90, 42))
        poly([(48, 30), (128, -28), (120, 6), (142, 14), (118, 36), (132, 56), (60, 78)], fonce)                    # queue
        ell(-72, -22, 78, 112, rouge); poly([(30, 0), (84, 14), (70, 26), (80, 36), (62, 40), (34, 34)], fonce)                       # corps, aile
        for x, y in ((-24, -112), (0, -122), (24, -110)): ell(x - 15, y - 15, x + 15, y + 17, (255, 70, 60))         # crête
        ell(-50, -104, 50, 0, rouge)                                                                               # tête
        poly([(-50, -66), (50, -66), (62, -78), (56, -56), (50, -38), (0, -44), (-50, -38), (-56, -56), (-62, -78)], noir)   # loup de bandit
        poly([(-36, -52), (-10, -48), (-14, -60), (-32, -64)], (255, 255, 255)); poly([(36, -52), (10, -48), (14, -60), (32, -64)], (255, 255, 255))
        poly([(-13, -38), (13, -38), (0, -16)], jaune); ell(-8, -20, 8, 6, (255, 70, 60))                           # bec, barbillon
        poly([(-60, 58), (72, 46), (74, 58), (-58, 71)], noir); ell(-12, 48, 12, 72, jaune); ell(-6, 54, 6, 66, noir)        # ceinture
        d.line([(cx + 34 * s, cy + 104 * s), (cx + 40 * s, cy + 150 * s)], fill=jaune, width=int(9 * s))              # patte d'appui
        for x in (18, 42, 64): d.line([(cx + 40 * s, cy + 146 * s), (cx + x * s, cy + 160 * s)], fill=jaune, width=int(7 * s))
        d.line([(cx - 40 * s, cy + 92 * s), (cx - 92 * s, cy + 62 * s)], fill=jaune, width=int(13 * s))              # le pied, en gros plan
        for x, y in ((-146, 44), (-128, 4), (-92, -6)): d.line([(cx - 96 * s, cy + 60 * s), (cx + x * s, cy + y * s)], fill=jaune, width=int(17 * s)); ell(x - 9, y - 9, x + 9, y + 9, jaune)
        d.line([(cx - 96 * s, cy + 60 * s), (cx - 100 * s, cy + 88 * s)], fill=jaune, width=int(13 * s)); ell(-116, 40, -76, 80, jaune)
    elif nom == "agrafeuse":
        rect(-120, 40, 120, 52, mix(A, S, .4))
        poly([(-90, 30), (80, 0), (95, 10), (95, 30)], A); poly([(-90, 30), (95, 30), (95, 40), (-90, 40)], mix(A, (0, 0, 0), .3))
        for k in range(5): ell(-140 + k * 60, -120, -110 + k * 60, -90, (255, 255, 255))
    elif nom == "epee":
        poly([(-8, -150), (8, -150), (10, 50), (0, 70), (-10, 50)], (220, 220, 230)); rect(-55, 50, 55, 62, A); rect(-8, 62, 8, 110, (110, 60, 20)); ell(-14, 106, 14, 130, A)
        ell(-120, -40, -60, 20, mix(S, A, .3)); ell(60, -80, 130, -10, mix(S, A, .3))
    elif nom == "disque":
        ell(-110, -110, 110, 110, (15, 15, 15))
        for r in range(30, 110, 10): ell(-r, -r, r, r, None, (45, 45, 45), 1)
        ell(-38, -38, 38, 38, A); ell(-5, -5, 5, 5, (0, 0, 0))
        poly([(-60, -20), (-40, -50), (40, -50), (60, -20), (60, 10), (-60, 10)], (230, 230, 240)); rect(-50, -20, 50, -5, (20, 20, 20))
    elif nom == "levres":
        poly([(-100, 0), (-60, -40), (0, -25), (60, -40), (100, 0), (60, 45), (0, 55), (-60, 45)], A)
        poly([(-80, 0), (0, 12), (80, 0), (0, 22)], (255, 255, 255)); poly([(-20, 15), (20, 15), (25, 90), (0, 110), (-25, 90)], (220, 0, 0))
    elif nom == "vague":
        for k in range(6): d.arc([cx - 170 * s, cy + (-40 + k * 25) * s, cx + 170 * s, cy + (40 + k * 25) * s], 190, 350, fill=A, width=int(4 * s))
        ell(-30, -100, 30, -40, (255, 220, 160)); poly([(-25, -75), (25, -75), (0, -30)], (255, 190, 80))
    elif nom == "escalier":
        for k in range(8): rect(-120 + k * 30, 100 - k * 28, 150, 100 - k * 28 + 28, mix(S, A, k / 8))
        ell(60, -150, 120, -90, A)
    elif nom == "prisme":
        d.line([(cx - 150 * s, cy + 20 * s), (cx - 35 * s, cy - 5 * s)], fill=(255, 255, 255), width=int(4 * s))
        cols = [(255, 0, 0), (255, 140, 0), (255, 230, 0), (0, 200, 80), (0, 120, 255), (130, 0, 220)]
        for k, c in enumerate(cols): poly([(35, -12 + k * 3), (150, -20 + k * 14), (150, -8 + k * 14), (35, -9 + k * 3)], c)
        poly([(0, -70), (65, 50), (-65, 50)], None); d.line([(cx, cy - 70 * s), (cx + 65 * s, cy + 50 * s), (cx - 65 * s, cy + 50 * s), (cx, cy - 70 * s)], fill=(255, 255, 255), width=int(5 * s))
    elif nom == "citron":
        ell(-80, -60, 80, 70, A); ell(-60, -40, 60, 50, (255, 245, 170))
        for k in range(8): a = k / 8 * 2 * math.pi; d.line([(cx, cy + 5 * s), (cx + 58 * math.cos(a) * s, cy + (5 + 43 * math.sin(a)) * s)], fill=A, width=int(3 * s))
    elif nom == "scone":
        ell(-90, -20, 90, 80, (222, 184, 135)); ell(-80, -50, 80, 40, (240, 205, 160)); ell(-60, -60, 60, -10, (180, 20, 40))
        for k in range(5): ell(-50 + k * 22, -45, -40 + k * 22, -35, (230, 60, 80))
    elif nom == "flamant":
        ell(-150, 60, 150, 140, mix(S, A, .25))
        ell(-60, -10, 50, 50, (255, 120, 170)); d.line([(cx + 40 * s, cy + 10 * s), (cx + 55 * s, cy - 80 * s), (cx + 30 * s, cy - 110 * s)], fill=(255, 120, 170), width=int(12 * s))
        ell(15, -125, 45, -95, (255, 120, 170)); poly([(15, -110), (-5, -95), (12, -100)], (40, 40, 40))
        d.line([(cx - 5 * s, cy + 45 * s), (cx - 5 * s, cy + 130 * s)], fill=(255, 120, 170), width=int(4 * s))
    elif nom == "livre":
        poly([(-90, -70), (0, -55), (90, -70), (90, 70), (0, 85), (-90, 70)], A); d.line([(cx, cy - 55 * s), (cx, cy + 85 * s)], fill=S, width=int(3 * s))
        for k in range(5): d.line([(cx - 75 * s, cy + (-40 + k * 20) * s), (cx - 15 * s, cy + (-32 + k * 20) * s)], fill=S, width=int(2 * s)); d.line([(cx + 15 * s, cy + (-32 + k * 20) * s), (cx + 75 * s, cy + (-40 + k * 20) * s)], fill=S, width=int(2 * s))


def texte_ajuste(d, txt, pol, largeur, taille_max, taille_min=14):
    """Coupe le titre en lignes et choisit la plus grande taille qui tient."""
    for t in range(taille_max, taille_min - 1, -2):
        f = ImageFont.truetype(POL[pol], t); mots, lignes, cur = txt.split(), [], ""
        for m in mots:
            essai = (cur + " " + m).strip()
            if d.textlength(essai, font=f) <= largeur: cur = essai
            else:
                if cur: lignes.append(cur)
                cur = m
        lignes.append(cur)
        if all(d.textlength(l, font=f) <= largeur for l in lignes) and len(lignes) <= 4: return f, lignes
    return ImageFont.truetype(POL[pol], taille_min), [txt]


def affiche(w, h, titre, sous, motif_nom, pal, pol, graine, credits=True, carre=False):
    rnd = random.Random(graine); haut, bas, acc = (hexa(x) for x in pal)
    im = degrade(w, h, haut, bas); d = ImageDraw.Draw(im)
    sombre = mix(haut, (0, 0, 0), .35)
    calque = Image.new("RGB", (w, h)); calque.paste(im); dc = ImageDraw.Draw(calque)
    motif(dc, motif_nom, w, h if not carre else int(h * 1.05), acc, sombre, rnd)
    im = calque.filter(ImageFilter.SMOOTH)
    # vignette et grain : l'air d'une vraie affiche imprimée
    v = Image.new("L", (w, h), 0); dv = ImageDraw.Draw(v)
    for k in range(40): dv.ellipse([-w * .3 + k * w * .01, -h * .25 + k * h * .008, w * 1.3 - k * w * .01, h * 1.25 - k * h * .008], fill=int(k * 6.4))
    im = Image.composite(im, Image.new("RGB", (w, h), (0, 0, 0)), v.filter(ImageFilter.GaussianBlur(w / 12)))
    g = Image.effect_noise((w, h), 18).convert("RGB"); im = Image.blend(im, g, .06)
    if not carre and titre:   # bas assombri : le titre se lit quel que soit le dessin
        ov = Image.new("L", (w, h), 0); do = ImageDraw.Draw(ov)
        for y in range(int(h * .5), h): do.line([(0, y), (w, y)], fill=int(200 * min(1, (y - h * .5) / (h * .22))))
        im = Image.composite(Image.new("RGB", (w, h), (8, 8, 12)), im, ov)
    d = ImageDraw.Draw(im)
    marge = w * .08
    if carre:   # pochette d'album : nom du groupe en haut, titre en bas
        f = ImageFont.truetype(POL[pol], int(w * .085)); d.text((marge, marge * .8), sous.upper(), font=f, fill=acc)
        f2, lignes = texte_ajuste(d, titre, pol, w - 2 * marge, int(w * .09), 12)
        y = h - marge - len(lignes) * f2.size * 1.1
        for l in lignes: d.text((marge, y), l, font=f2, fill=(255, 255, 255)); y += f2.size * 1.1
        return im
    f, lignes = texte_ajuste(d, titre.upper() if pol in ("noir", "etroit") else titre, pol, w - 2 * marge, int(w * .13))
    hl = f.size * 1.08; y = h * .84 - len(lignes) * hl
    for l in lignes:
        lw = d.textlength(l, font=f); x = (w - lw) / 2
        d.text((x + w * .006, y + w * .006), l, font=f, fill=(0, 0, 0)); d.text((x, y), l, font=f, fill=acc if pol != "noir" and sum(acc) / 765 > .55 else (255, 255, 255)); y += hl
    if sous:
        if credits: sous = sous.upper()
        fs = ImageFont.truetype(POL["etroit"], int(w * .045)); sw = d.textlength(sous, font=fs)
        d.text(((w - sw) / 2, h * .035 if credits else h * .84 - len(lignes) * hl - w * .075), sous, font=fs, fill=(235, 235, 235))
    if credits:   # le bloc de générique, illisible exprès
        fc = ImageFont.truetype(POL["etroit"], max(7, int(w * .024)))
        for k, l in enumerate(["UN FILM DE CAPITAINE PERROQUET  AVEC MOUSSE ET MATELOT  MUSIQUE DE LA CORNE DE BRUME",
                               "IMAGE OEIL-DE-LYNX  MONTAGE CISEAUX D'OR  PRODUIT PAR LA CALE SÈCHE  © ARRMADA DÉMO"]):
            lw = d.textlength(l, font=fc); d.text(((w - lw) / 2, h * .9 + k * fc.size * 1.3), l, font=fc, fill=(200, 200, 200))
    return im


def main():
    """Sans argument : tout. Avec des identifiants : seulement ces affiches-là (le grain des autres n'est pas retiré au sort)."""
    seuls = set(sys.argv[1:]); os.makedirs(OUT, exist_ok=True)
    def enreg(im, nom, q):
        if not seuls or nom.removesuffix("-en").removesuffix("-fond") in seuls: im.save(os.path.join(OUT, nom + ".webp"), quality=q)
    cat = {"films": [], "series": [], "albums": [], "livres": []}
    accroches = {"fr": ["Le film événement", "Ils n'auraient jamais dû", "Une aventure plus grande que nature", "D'après une histoire presque vraie",
                        "Le retour qu'on n'attendait plus", "Prix du jury de mamie"], "en": ["The event movie", "They never should have", "An adventure bigger than life",
                        "Based on an almost true story", "The comeback nobody expected", "Grandma's jury prize"]}
    for i, (ident, typ, fr, en, an, note, genre, mot, pal, pol, rfr, ren) in enumerate(FILMS + SERIES + AJOUTS):
        sous, sous_en = ACCROCHES.get(ident, (accroches["fr"][i % 6], accroches["en"][i % 6]))
        enreg(affiche(300, 450, fr, sous, mot, pal, pol, ident), ident, 82)
        if en != fr:   # une affiche par langue quand le titre change (le visiteur anglophone voit « Back to the Futon »)
            enreg(affiche(300, 450, en, sous_en, mot, pal, pol, ident), ident + "-en", 82)
        fond = affiche(1280, 720, "", "", mot, pal, pol, ident, credits=False)
        enreg(fond, ident + "-fond", 78)
        (cat["films"] if typ == "movie" else cat["series"]).append({"id": ident, "type": typ, "titre": {"fr": fr, "en": en}, "annee": an, "note": note,
            "genre": {"fr": genre[0], "en": genre[1]}, "resume": {"fr": rfr, "en": ren}, "image": f"affiches/{ident}.webp", "image_en": f"affiches/{ident}{'-en' if en != fr else ''}.webp", "fond": f"affiches/{ident}-fond.webp"})
    for ident, titre, groupe, an, mot, pal, pol in ALBUMS:
        enreg(affiche(300, 300, titre, groupe, mot, pal, pol, ident, credits=False, carre=True), ident, 82)
        cat["albums"].append({"id": ident, "titre": titre, "artiste": groupe, "annee": an, "image": f"affiches/{ident}.webp"})
    for ident, titre, auteur, mot, pal, pol in LIVRES:
        enreg(affiche(300, 450, titre, auteur, mot, pal, pol, ident, credits=False), ident, 82)
        cat["livres"].append({"id": ident, "titre": titre, "auteur": auteur, "image": f"affiches/{ident}.webp"})
    json.dump(cat, open(os.path.join(ICI, "parodies.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print({k: len(v) for k, v in cat.items()}, sum(os.path.getsize(os.path.join(OUT, f)) for f in os.listdir(OUT)) // 1024, "Ko")


if __name__ == "__main__":
    main()

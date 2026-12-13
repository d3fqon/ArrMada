# Télécharge les visuels de la démo depuis Wikimedia Commons (vignettes), les recadre au format affiche, et écrit les crédits.
import json, sys, os, io, re, time, html, urllib.request, urllib.parse
from PIL import Image
UA = {'User-Agent': 'ArrMada-demo-builder/1.0 (open-source demo; contact via GitHub)'}
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
L = [  # clé, fichier Commons, forme (affiche 2:3 / carre / fond 16:9), largeur
 ('nosferatu', 'Film Nosferatu (van F, SFA008003709.jpg', 'affiche'),
 ('nosferatu-fond', 'Nosferatu (1922) - Count Orlok Standing In A Wooden Doorway.png', 'fond'),
 ('dernier-des-hommes', 'The Last Laugh-restored.jpg', 'affiche'),
 ('caligari', 'Das Kabinett des Doktor Caligari 1920 Poster.jpg', 'affiche'),
 ('cosmos-laundromat', 'CosmosLaundromatPoster.jpg', 'affiche'),
 ('spring', 'Spring2019AlphaPosterBlender.jpg', 'affiche'),
 ('voyage-lune', 'Le voyage dans la lune drawing.jpg', 'affiche', .62),
 ('faust', 'Faust-1926-Poster-MGM.jpg', 'affiche'),
 ('aurore', 'Sunrise - A Song of Two Humans.jpg', 'affiche'),
 ('big-buck-bunny', 'Big buck bunny poster big.jpg', 'affiche'),
 ('greve', "Sergei Eisensteins 'Streik'. Filmplakat von Mihály Bíró.jpg", 'affiche'),
 ('sintel', 'Sintel poster.jpg', 'affiche'),
 ('tears-of-steel', 'Tos-poster.png', 'affiche'),
 ('nanouk', 'Nanook of the north.jpg', 'affiche'),
 ('potemkine', 'Vintage Potemkin.jpg', 'affiche'),
 ('voyage-impossible', "Méliès, Le voyage a travers l'impossible1904 colorizée 20.jpg", 'affiche'),
 ('fantomas', 'Fantômas - Louis Feuillade (1913).jpg', 'affiche'),
 ('vampires', 'Les Vampires - Tamagno.jpg', 'affiche'),
 ('judex', 'Cappiello affiche Judex 1916.jpg', 'affiche', 0),
 ('satie', 'Suzanne Valadon - Portrait d\'Erik Satie.jpg', 'carre'),
 ('faure', 'Gabriel Fauré - Ch. Reutlinger, Paris - btv1b8417644r.jpg', 'carre'),
 ('bach', 'Johann Sebastian Bach.jpg', 'carre'),
 ('grieg', 'Edvard Grieg portrait (4655767324).jpg', 'carre'),
 ('vivaldi', 'Antonio Vivaldi portrait.jpg', 'carre'),
 ('ravel', 'Maurice Ravel 1925.jpg', 'carre'),
 ('livre-tour-du-monde', "'Around the World in Eighty Days' by Neuville and Benett 07.jpg", 'affiche'),
 ('livre-vingt-mille-lieues', "'Twenty Thousand Leagues Under the Sea' by Neuville and Riou 027.jpg", 'affiche'),
 ('livre-trois-mousquetaires', 'Maurice Leloir - Les Trois Mousquetaires - La lettre dérobée.jpg', 'affiche'),
 ('livre-miserables', 'Emile Bayard - Cosette.jpg', 'affiche'),
 ('livre-bovary', 'MadameBovary02.jpg', 'affiche'),
 ('livre-germinal', 'LIRE DANS GIL BLAS LE 25 NOVEMBRE GERMINAL par EMILE ZOLA, AFF2694.jpg', 'affiche'),
 ('livre-fantome-opera', "Gaston Leroux - Le Fantôme de l'Opéra.jpg", 'affiche'),
]
FORME = {'affiche': (300, 450), 'carre': (300, 300), 'fond': (1280, 720)}
def get(u, binary=False):
    for k in range(6):
        try:
            time.sleep(1.5); r = urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=60).read()
            return r if binary else json.loads(r)
        except urllib.error.HTTPError as e:
            if e.code != 429: raise
            time.sleep(20 * (k + 1))
    raise SystemExit('rate limited')
txt = lambda s: re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]+>', '', s or ''))).strip().replace('Unknown authorUnknown author', 'Auteur inconnu').replace('AnonymousUnknown author', 'Anonyme')
credits = []
for key, title, forme, *ax in L:
    ax = ax[0] if ax else .5
    W, H = FORME[forme]
    q = {'action': 'query', 'format': 'json', 'titles': 'File:' + title, 'prop': 'imageinfo', 'iiprop': 'url|extmetadata|size', 'iiurlwidth': W * 2 if forme != 'fond' else W}
    pg = list(get('https://commons.wikimedia.org/w/api.php?' + urllib.parse.urlencode(q))['query']['pages'].values())[0]
    if 'imageinfo' not in pg: print('MANQUE', key, title); continue
    ii = pg['imageinfo'][0]; m = ii['extmetadata']
    im = Image.open(io.BytesIO(get(ii['thumburl'], True))).convert('RGB')
    # recadrage centré au bon rapport (un peu plus haut que le centre pour les portraits : on garde le visage)
    r = W / H; w, h = im.size
    if w / h > r: nw = int(h * r); x0 = int((w - nw) * ax); box = (x0, 0, x0 + nw, h)
    else:
        nh = int(w / r); top = int((h - nh) * (0.2 if forme == 'carre' else 0.5)); box = (0, top, w, top + nh)
    im.crop(box).resize((W, H), Image.LANCZOS).save(os.path.join(OUT, key + '.jpg'), quality=82, optimize=True, progressive=True)
    credits.append({'fichier': key + '.jpg', 'source': ii['descriptionurl'], 'titre': title, 'auteur': txt(m.get('Artist', {}).get('value')) or 'inconnu',
                    'licence': txt(m.get('LicenseShortName', {}).get('value')), 'licence_url': m.get('LicenseUrl', {}).get('value', '')})
    print(key, credits[-1]['licence'], '|', credits[-1]['auteur'][:60])
json.dump(credits, open(os.path.join(OUT, 'credits.json'), 'w'), ensure_ascii=False, indent=1)

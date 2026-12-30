#!/usr/bin/env python3
# Version anglaise des pages de l'accueil (Homer) et du bandeau d'état : traduction par expressions, des plus longues
# aux plus courtes. Usage : traduire-en.py ENTRÉE SORTIE. Ce qui n'est pas dans la liste reste en français.
import sys
T = {
 # Menus, titres
 '"Films, musique, livres et bien plus encore"': '"Movies, music, books and much more"',
 'name: "Accueil"': 'name: "Home"', 'name: "Administration"': 'name: "Administration"', 'name: "Aide rapide"': 'name: "Quick help"',
 'name: "Manuel en ligne"': 'name: "Online manual (FR)"', 'name: "Manuel PDF"': 'name: "PDF manual (FR)"',
 'name: "Manuel du capitaine"': 'name: "Captain\'s manual (FR)"', 'name: "PDF du capitaine"': 'name: "Captain\'s PDF (FR)"',
 'name: "Soutenir ArrMada"': 'name: "Support ArrMada"',
 'subtitle: "Administration"': 'subtitle: "Administration"', 'subtitle: "Aide rapide"': 'subtitle: "Quick help"',
 'title: "État des applications"': 'title: "App status"', '"Chargement du statut…"': '"Loading status…"',
 'Pour soutenir le projet ArrMada, c&#8217;est par <a href="assets/soutien.html" target="_blank">ici</a>':
   'To support the ArrMada project, click <a href="assets/soutien.html" target="_blank">here</a>',
 # Groupes
 '"Multimédia"': '"Media"', '"Demandes et téléchargements"': '"Requests and downloads"', '"Pilotage"': '"Control"',
 '"Surveillance"': '"Monitoring"', '"Coulisses des téléchargements"': '"Behind the downloads"',
 '"Premiers pas"': '"First steps"', '"Applis mobiles et liseuses"': '"Mobile apps and e-readers"', '"Bon à savoir"': '"Good to know"',
 # Cartes
 'Jellyfin – Films et séries': 'Jellyfin – Movies & TV', 'Navidrome – Musique': 'Navidrome – Music', 'Calibre-Web – Livres': 'Calibre-Web – Books',
 'Plex – Films et séries': 'Plex – Movies & TV', 'Airsonic – Musique': 'Airsonic – Music', 'Jellyfin – Moteur': 'Jellyfin – Engine', 'Navidrome – Moteur': 'Navidrome – Engine',
 'Films et séries avec Plex (compte plex.tv).': 'Movies and TV shows with Plex (plex.tv account).',
 'Écouter la musique avec Airsonic-Advanced.': 'Listen to music with Airsonic-Advanced.',
 'Le moteur des films : demandes, ménage, TV en direct': 'The movie engine: requests, clean-up, live TV',
 'Le moteur de la musique : découvertes, paroles, radios': 'The music engine: discoveries, lyrics, radios',
 'MeTube – Télécharger': 'MeTube – Download', 'Seerr – Demandes': 'Seerr – Requests', 'Lidarr – Musique': 'Lidarr – Music',
 'Bindery – Livres': 'Bindery – Books', 'Radarr – Films': 'Radarr – Movies', 'Sonarr – Séries': 'Sonarr – TV shows',
 'Bazarr – Sous-titres': 'Bazarr – Subtitles', 'autobrr – Ratio': 'autobrr – Ratio', 'Réglages – Options': 'Settings – Options', 'Appareils – Réseau': 'Devices – Network',
 'Stockage – Disques': 'Storage – Disks', 'Santé du navire – Bilan du matin': 'Ship\'s health – Morning check-up', 'Portainer – Conteneurs': 'Portainer – Containers', 'Prowlarr – Indexeurs': 'Prowlarr – Indexers',
 'qBittorrent – Torrents': 'qBittorrent – Torrents',
 'Films, séries et TV en direct, comme un Netflix maison.': 'Movies, TV shows and live TV, like a home Netflix.',
 'Écouter de la musique, comme sur Spotify, et les radios en direct.': 'Listen to music, like on Spotify, and live radio.',
 'Lire des livres dans le navigateur ou sur une liseuse.': 'Read books in the browser or on an e-reader.',
 'YouTube sans publicité ni compte Google.': 'YouTube without ads or a Google account.',
 'Télécharger une vidéo, ou seulement sa musique.': 'Download a video, or just its music.',
 'Pour demander un film ou une série.': 'Request a movie or a TV show.',
 'Pour demander une discographie, un album ou un single.': 'Request a discography, an album or a single.',
 'Suivre un auteur ou chercher un livre : il arrive dans Calibre-Web.': 'Follow an author or look for a book: it arrives in Calibre-Web.',
 'Les coulisses des films. Rien à y faire au quotidien.': 'Behind the scenes for movies. Nothing to do here day to day.',
 'Les coulisses des séries. Rien à y faire au quotidien.': 'Behind the scenes for TV shows. Nothing to do here day to day.',
 "Sous-titres français, réglés d'office": 'French subtitles, set up out of the box',
 'Torrents gratuits des trackers privés': 'Free torrents from private trackers',
 'Peer-to-Peer – Partage': 'Peer-to-Peer – Seeding', 'Trackers privés, partage, ratio de chaque site': 'Private trackers, seeding, each site\'s ratio',
 'Tous les réglages du navire, en quelques clics': 'Every setting of the ship, in a few clicks',
 'Autoriser ou bloquer un appareil': 'Allow or block a device', 'Un seul compte pour tous les services': 'One account for every service',
 'Place libre, part de chaque sorte de média, ménage, disques USB et NAS': 'Free space, share of each kind of media, clean-up, USB disks and NAS',
 'Bilan refait chaque matin, mises à jour, sauvegarde, arrêt du serveur': 'Check-up run every morning, updates, backup, server shutdown',
 'Teste chaque service toutes les minutes': 'Checks every service every minute', 'Redémarrer, voir les journaux': 'Restart, read the logs',
 'Bloque les pubs pour toute la maison': 'Blocks ads for the whole house', 'Les sites où chercher films, séries et musique': 'The sites where movies, shows and music are searched',
 'Téléchargements, toujours via le VPN': 'Downloads, always through the VPN',
 # Aide rapide
 '"1. Régler la box"': '"1. Set up the router"', '. Régler la box"': '. Set up the router"', '. Se connecter une fois"': '. Sign in once"', '. Se connecter"': '. Sign in"',
 '. Demander un film"': '. Request a movie"', '. Regarder"': '. Watch"', '. Demander un livre"': '. Request a book"',
 '. Télécharger depuis YouTube"': '. Download from YouTube"', '. Regarder la TV"': '. Watch TV"',
 'Mettre ': 'Set ', 'Dans la box (ou sur chaque appareil), indiquer ': 'In the router (or on each device), enter ', ' comme « serveur DNS » : les adresses *.': ' as the « DNS server »: the *.',
 ' marchent alors partout. Sinon, pas de panique : ouvert par http://': ' addresses then work everywhere. Otherwise, don\'t panic: opened from http://',
 ', l\'accueil passe seul par des adresses de secours (connexion à faire dans chaque appli)': ', the home page switches to backup addresses on its own (sign in to each app)',
 'Page de connexion : utilisateur admin et le mot de passe affichés en haut de l\'accueil (masqué : ••••) : un clic sur l\'un ou l\'autre le copie, il n\'y a plus qu\'à coller. Une fois suffit pour tous les services':
   'Sign-in page: user admin and the password shown at the top of the home page (hidden: ••••): one click copies it, then just paste. Once is enough for every service',
 'Dans Seerr (': 'In Seerr (', ') : il est téléchargé puis apparaît tout seul dans Jellyfin': '): it is downloaded, then shows up in Jellyfin on its own',
 'profil famille, sans mot de passe': 'family profile, no password', 'avec son compte Jellyfin personnel': 'with your own Jellyfin account',
 'Jellyfin : cliquer sur le profil « famille », laisser le mot de passe vide, puis Se connecter (cocher Se souvenir de moi : plus rien à faire ensuite)':
   'Jellyfin: click the « famille » profile, leave the password empty, then Sign in (tick Remember me: nothing more to do afterwards)',
 'Dans Bindery : suivre un auteur ou chercher un titre ; le livre arrive seul dans Calibre-Web': 'In Bindery: follow an author or look for a title; the book arrives in Calibre-Web on its own',
 'Dans MeTube (en anglais) : coller le lien de la vidéo, choisir Type « Video » (ou « Audio » pour la musique seule), puis « Download ». Une fois dans « Completed », cliquer sur le titre pour récupérer le fichier ; la musique arrive aussi toute seule dans Navidrome':
   'In MeTube: paste the video link, choose Type « Video » (or « Audio » for the music only), then « Download ». Once in « Completed », click the title to get the file; the music also arrives in Navidrome on its own',
 'Dans Jellyfin, rubrique « TV en direct » : les chaînes de la TNT diffusées par la Freebox, avec le programme du moment et des jours suivants (Guide). TF1 et M6 n\'y sont pas : Free ne les partage pas sur le réseau de la maison':
   'In Jellyfin, « Live TV »: the free-to-air channels broadcast by the Freebox, with the program guide (Guide). TF1 and M6 are missing: Free does not share them on the home network',
 'Dans Jellyfin, rubrique « TV en direct » : les grandes chaînes gratuites, reçues par Internet, avec le programme (Guide). Liste refaite chaque matin : une chaîne absente ne répondait pas':
   'In Jellyfin, « Live TV »: the main free channels, received over the Internet, with the program guide (Guide). List rebuilt every morning: a missing channel was not answering',
 '"📲 Installer sur cet appareil"': '"📲 Install on this device"',
 '"Raccourci sur le bureau ou l\'écran d\'accueil, applis Jellyfin et musique réglées en deux gestes, radios et toute la musique dans VLC"':
   '"Shortcut on the desktop or home screen, Jellyfin and music apps set up in two steps, radios and all the music in VLC"',
 '"Films et séries : Jellyfin"': '"Movies & TV: Jellyfin"', '"Musique : appli Subsonic"': '"Music: Subsonic app"',
 '"YouTube sans pub : Invidious"': '"Ad-free YouTube: Invidious"', '"Livres : liseuse OPDS"': '"Books: OPDS e-reader"',
 '"Livres : Kobo"': '"Books: Kobo"', '"Livres : déposer depuis un ordinateur"': '"Books: drop them from a computer"',
 'Appli « Jellyfin » (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) ou Swiftfin (Apple TV). Le serveur apparaît souvent tout seul (« serveurs trouvés ») ; sinon, taper simplement ':
   'The « Jellyfin » app (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) or Swiftfin (Apple TV). The server often shows up on its own (« servers found »); otherwise just type ',
 'Symfonium (Android), Amperfy (iPhone) ou Substreamer (Android, iPhone). Serveur : ': 'Symfonium (Android), Amperfy (iPhone) or Substreamer (Android, iPhone). Server: ',
 ', login admin. Radios (France Inter, RTL, franceinfo, NRJ, Skyrock… 13 en tout) : menu Radios': ', admin login. Radio stations (France Inter, RTL, franceinfo, NRJ, Skyrock… 13 in all): Radios menu',
 'YouTube sans publicité, sans compte. Pour ouvrir une vidéo YouTube : dans le lien, remplacer www.youtube.com par ': 'YouTube without ads or account. To open a YouTube video: in the link, replace www.youtube.com with ',
 '. Pour la garder : copier son lien dans MeTube (étape 6). Applis : Clipious (Android), Yattee (iPhone)': '. To keep it: paste its link into MeTube. Apps: Clipious (Android), Yattee (iPhone)',
 'KOReader, Moon+ Reader… ajouter le catalogue ': 'KOReader, Moon+ Reader… add the catalog ', ' avec le login Calibre-Web': ' with the Calibre-Web login',
 'Calibre-Web : Admin › Configuration › activer la synchro Kobo, puis copier l\'adresse du Profil dans Kobo eReader.conf': 'Calibre-Web: Admin › Configuration › enable Kobo sync, then copy the Profile address into Kobo eReader.conf',
 'Glisser les livres (epub, pdf, mobi, cbz…) dans le dossier réseau ': 'Drag books (epub, pdf, mobi, cbz…) into the network folder ',
 ' (Windows : barre d\'adresse de l\'Explorateur) ou ': ' (Windows: Explorer address bar) or ', ' (Mac : Finder › Aller › Se connecter au serveur). Identifiant admin et le mot de passe affiché en haut. Ils arrivent seuls dans Calibre-Web, en 1 à 2 min. Pour piocher un livre : dossier « Bibliothèque », même adresse, rangé par genre puis auteur':
   ' (Mac: Finder › Go › Connect to Server). User admin and the password shown at the top. They arrive in Calibre-Web on their own within 1 to 2 min. To grab a book: « Bibliothèque » folder, same address, sorted by genre then author',
 '"Couleur des voyants"': '"Status light colors"', 'Vert : en ligne · orange : démarrage en cours · rouge : en panne (mis à jour chaque minute)': 'Green: online · orange: starting · red: down (updated every minute)',
 'Les téléchargements passent par le VPN, qui cache l\'adresse de la maison. S\'il est coupé, ils se mettent en pause tout seuls': 'Downloads go through the VPN, which hides the home address. If it drops, they pause on their own',
 '"Mises à jour"': '"Updates"', 'Automatiques le dimanche vers 4 h : courte coupure possible': 'Automatic on Sunday around 4 am: short outage possible',
 '"Les films sur le serveur"': '"Movies on the server"', '"La musique sur le serveur"': '"Music on the server"',
 '"Invidious : page d\'accueil"': '"Invidious: home page"', '"Adresse en https:// ?"': '"https:// address?"', '"C\'est lent ?"': '"Is it slow?"', '"Un service en rouge ?"': '"A service in red?"',
 '"Manuel de l\'équipage"': '"Crew manual (FR)"',
 'Le serveur fonctionne en http:// (réseau local). https:// est renvoyé vers http:// ; si le navigateur prévient d\'un certificat, accepter ou retaper l\'adresse en http://':
   'The server uses http:// (local network). https:// is redirected to http://; if the browser warns about a certificate, accept or retype the address with http://',
 'Prévenir l\'administrateur au moment où c\'est lent (pas après) : il pourra voir tout de suite ce qui ralentit': 'Tell the administrator while it is slow (not afterwards): they can see right away what slows it down',
 'Attendre 2 à 3 minutes (il est peut-être en train de redémarrer). Si ça dure, prévenir l\'administrateur': 'Wait 2 to 3 minutes (it may be restarting). If it lasts, tell the administrator',
 'Le mode d\'emploi complet de la famille, en ligne ou en PDF (menus Manuel en ligne et Manuel PDF). Celui du capitaine est sur la page Administration':
   'The full family guide, online or as a PDF (in French for now). The captain\'s manual is on the Administration page',
 '« Populaire » montre la dernière vidéo des chaînes suivies sur ce serveur': '« Popular » shows the latest video of the channels followed on this server',
 '. Pour en ajouter : se connecter (admin ou son propre compte) et s\'abonner, ou importer ses abonnements YouTube (Préférences › Importer)': '. To add more: sign in (admin or your own account) and subscribe, or import your YouTube subscriptions (Preferences › Import)',
 'compte admin : ': 'admin account: ',
 'Films, séries, musique, demandes et téléchargements au même endroit.': 'Movies, shows, music, requests and downloads in one place.',
 'Les artistes suivis arrivent en FLAC, qualité CD (un MP3 en attendant), les autres en MP3 de bonne qualité. Les vidéos YouTube passées en musique par MeTube y sont aussi':
   'Followed artists arrive in FLAC, CD quality (an MP3 in the meantime), others as good-quality MP3. YouTube videos turned into music by MeTube are there too',
 # Bandeau d'état
 'Tout fonctionne': 'All systems go', 'Démarrage en cours': 'Starting', ' prêts)': ' ready)', 'service(s) en panne': 'service(s) down',
 'Se connecter :': 'Sign in:', ' utilisateur ': ' user ', ', mot de passe ': ', password ', '👆 clic = copié': '👆 click = copied',
 'Cliquer sur le profil pour le copier': 'Click the profile to copy it', 'Profil Jellyfin / Seerr :': 'Jellyfin / Seerr profile:',
 ', sans mot de passe': ', no password', 'chacun avec son compte personnel, allumé par les parents': 'everyone with their own account, enabled by the parents',
 ' en ordre · ': ' in order · ', ' en ordre"': ' in order"', '· ⚠️ Alertes': '· ⚠️ Alerts',
 'Inscriptions ouvertes : ': 'Open signups: ',
 'C411 est entièrement gratuit : le Turbo peut valoir le coup': 'C411 is entirely free: Turbo may be worth it', '(il fait sauter les limites et le bridage des heures de pointe ; page Réglages, Partage et ratio)': '(it removes the limits and the peak-hour throttling; Settings page, Sharing and ratio)',
 'Freeleech terminé, Turbo encore actif': 'Freeleech over, Turbo still on', '(bande passante non préservée aux heures de pointe ; page Réglages, Partage et ratio)': '(bandwidth not kept free at peak hours; Settings page, Sharing and ratio)', '(page Réglages, Trackers privés)': '(Settings page, Private trackers)',
 'VPN actif': 'VPN on', 'VPN <b>coupé</b>': 'VPN <b>down</b>', 'Disque <b>à surveiller</b>': 'Disk <b>to watch</b>', 'Disque ': 'Disk ',
 ' utilisés, ': ' used, ', ' libres': ' free', 'Mémoire : ': 'Memory: ', 'utilisée': 'used', 'santé : ': 'health: ',
 'Ciel dégagé': 'Clear sky', 'Éclaircies': 'Sunny spells', 'Couvert': 'Overcast', 'Brouillard': 'Fog', 'Bruine': 'Drizzle',
 'Pluie': 'Rain', 'Neige': 'Snow', 'Orage': 'Thunderstorm', 'débranché': 'unplugged', 'écriture refusée': 'write denied',
 'dossier pas dédié': 'folder not dedicated', 'injoignable': 'unreachable', 'Disque du serveur : ': 'Server disk: ', ' libres sur ': ' free of ',
}
# Textes de l'aide qui dépendent des réglages (qualité, langue, films à succès, ménage, musique)
T.update({
 '"En haute définition (720p, 1080p quand il n\'existe rien d\'autre)': '"In high definition (720p, 1080p when nothing else exists)',
 '"En haute définition (720p à 1080p)': '"In high definition (720p to 1080p)', '"En haute définition (720p)': '"In high definition (720p)',
 '"En qualité DVD (720p quand il n\'existe rien d\'autre': '"In DVD quality (720p when nothing else exists', ', 1080p en dernier recours': ', 1080p as a last resort',
 ', en version française uniquement (un film pas encore traduit attend sa version française)': ', French version only (a movie not yet dubbed waits for its French version)',
 ', en version française de préférence, sinon en version originale (un film pas encore traduit attend sa version française)': ', French version preferred, otherwise the original version',
 ', en version allemande uniquement (un film pas encore traduit attend sa version allemande)': ', German version only (a movie not yet dubbed waits for its German version)',
 ', en version allemande de préférence, sinon en version originale (un film pas encore traduit attend sa version allemande)': ', German version preferred, otherwise the original version',
 ', en version espagnole uniquement (un film pas encore traduit attend sa version espagnole)': ', Spanish version only (a movie not yet dubbed waits for its Spanish version)',
 ', en version espagnole de préférence, sinon en version originale (un film pas encore traduit attend sa version espagnole)': ', Spanish version preferred, otherwise the original version',
 ', en version italienne uniquement (un film pas encore traduit attend sa version italienne)': ', Italian version only (a movie not yet dubbed waits for its Italian version)',
 ', en version italienne de préférence, sinon en version originale (un film pas encore traduit attend sa version italienne)': ', Italian version preferred, otherwise the original version',
 ', en version brésilienne uniquement (un film pas encore traduit attend sa version brésilienne)': ', Brazilian Portuguese version only (a movie not yet dubbed waits for its Brazilian Portuguese version)',
 ', en version brésilienne de préférence, sinon en version originale (un film pas encore traduit attend sa version brésilienne)': ', Brazilian Portuguese version preferred, otherwise the original version',
 ', en version originale': ', in the original version',
 'Les gros succès du moment arrivent tout seuls dès leur sortie en VOD ; les autres films se demandent dans Seerr': 'Current blockbusters arrive on their own as soon as they are out on VOD; other movies are requested in Seerr',
 'Seuls les films demandés dans Seerr sont téléchargés': 'Only movies requested in Seerr are downloaded',
 'Pour garder de la place, le serveur supprime tout seul': 'To save space, the server deletes on its own',
 ' les films jamais regardés au bout de ': ' movies never watched after ', ' les films mal notés jamais vus au bout de ': ' badly rated movies never watched after ',
 ' jours,': ' days,', ' et les moins regardés si le disque se remplit ; les grands classiques sont toujours gardés': ' and the least watched ones if the disk fills up; great classics are always kept',
 'Aucun film n\'est supprimé automatiquement': 'No movie is ever deleted automatically',
 'Les artistes suivis arrivent ': 'Followed artists arrive ', ', les autres ': ', the others ', 'en FLAC, qualité CD (un MP3 en attendant)': 'in FLAC, CD quality (an MP3 in the meantime)',
 'en MP3 de bonne qualité': 'as good-quality MP3', '. Les vidéos YouTube passées en musique par MeTube y sont aussi': '. YouTube videos turned into music by MeTube are there too',
 '"Sous-titres"': '"Subtitles"',
 'Chaque film et épisode reçoit tout seul un sous-titre français, de préférence pour sourds et malentendants (SDH : bruits, musique, qui parle). Dans Jellyfin, bouton CC pendant la lecture pour choisir la piste ;': 'Every movie and episode gets a French subtitle on its own, preferably for the deaf and hard of hearing (SDH: noises, music, who is speaking). In Jellyfin, the CC button during playback picks the track;',
})
# Page « Soutenir ArrMada »
T.update({
 '<html lang="fr">': '<html lang="en">', '<title>Soutenir ArrMada</title>': '<title>Support ArrMada</title>',
 '>Soutenir ArrMada</h1>': '>Support ArrMada</h1>', "🏠 Retour à l'accueil": '🏠 Back to home',
 '« Tais-toi et prends mon argent ! »': '« Shut up and take my money! »',
 "ArrMada est gratuit et libre. S'il vous rend service, un petit coup de pouce l'aide à vivre dans la durée.": 'ArrMada is free and open source. If it helps you, a small boost keeps it alive in the long run.',
 '<h2>Faire un don</h2>': '<h2>Make a donation</h2>', '💳 Don mensuel': '💳 Monthly donation',
 'Montant libre, chaque mois ou une seule fois. Le mensuel est le plus utile, même 1 ou 2 €.': 'Any amount, monthly or one-off. Monthly helps the most, even 1 or 2 €.',
 'Donner avec PayPal': 'Donate with PayPal', '☕ Un café': '☕ A coffee',
 'Un petit geste ponctuel, en quelques secondes, sans compte.': 'A small one-off gesture, in a few seconds, no account needed.',
 '<h2>Ou en cryptomonnaie</h2>': '<h2>Or in cryptocurrency</h2>',
 "Scanner le QR code avec son portefeuille, ou cliquer sur l'adresse pour la copier.": 'Scan the QR code with your wallet, or click the address to copy it.',
 "Copier l'adresse": 'Copy the address',
 "Aucun paiement n'est jamais fait par le serveur : ces liens ouvrent simplement la page du service choisi.": 'The server never makes any payment: these links simply open the page of the chosen service.',
 'Pas encore de lien de don en place. En attendant, un « merci capitaine ! » fait aussi plaisir.': 'No donation link yet. In the meantime, a « thank you, captain! » is always welcome.',
 "le dépôt du projet": 'the project repository', 'Une étoile sur ': 'A star on ', ', un signalement de bug ou une idée : ça aide aussi.': ', a bug report or an idea: it helps too.',
})
src = open(sys.argv[1], encoding="utf-8").read()
for k in sorted(T, key=len, reverse=True):
    src = src.replace(k, T[k])
open(sys.argv[2], "w", encoding="utf-8").write(src)

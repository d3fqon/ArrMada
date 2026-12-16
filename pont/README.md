# Le Pont

Interface unifiée d'ArrMada, sombre et façon plateforme de streaming : un seul endroit pour les films, séries, musique et les applis de la maison, **par-dessus** les applications existantes ; téléchargements, agenda et état des applis restent à portée dans le menu « Plus », avec l'**Aide** (l'« Aide rapide » de Homer, adaptée à ce qui est installé, et les manuels) et, pour l'administrateur, l'**Administration** (les cartes de la page Administration de Homer, écrites par le script dans `services.json`, clé `admin` ; manuels : clé `manuels`). Mise en page pensée de 320 px à la 4K. Rien n'est recodé : Le Pont les interroge par leurs API et ne remplace aucune d'elles. L'accueil classique (Homer, une carte par appli) reste disponible.

## Choisir son interface

- **Par défaut du serveur** : Réglages > Famille > « Interface » (`INTERFACE=classique|unifie|sans`). `unifie` est le défaut : Le Pont prend aussi la place d'Homer sur l'adresse nue. `classique` : l'accueil ne change pas et Le Pont est joignable à part sur `pont.<domaine>`. `sans` n'installe rien. Pas en version légère (l'identité des membres vient d'Authentik).
- **Adresse** : en mode `unifie`, Le Pont répond aussi sur l'adresse nue du domaine (`http://<domaine>/`), à la place d'Homer. Homer reste joignable sur l'adresse IP du serveur (`http://<IP>/`) et sur `<nom>.local`, qui sont aussi le lien « accueil classique » du Pont. En mode `classique`, rien ne change : Homer garde l'adresse nue et Le Pont reste sur `pont.<domaine>`.
- **Par appareil** : Mes préférences (menu Plus du Pont) > Interface. Le choix est gardé dans un cookie (`pont_ui`) et vaut pour cet appareil seulement. `?ui=unifie` ou `?ui=classique` dans l'adresse le règle aussi.

## Ce que Le Pont lit

| Page | Source |
|---|---|
| Accueil | Jellyfin (grande affiche du film à reprendre, reprendre, films et séries récents), Navidrome (albums récents), applis « Regarder, écouter, lire » (Jellyfin, Plex, Navidrome, Airsonic, Calibre-Web, Invidious) puis, plus discrètes, « Demander un contenu » (Seerr, Lidarr, Bindery, MeTube), carte « Soutenir ArrMada » (page de dons de l'accueil classique, si les dons sont actifs), météo |
| Films, Séries, Musique, Livres | Bibliothèque Jellyfin (avec le compte de chacun), albums et artistes Navidrome, livres de la bibliothèque Calibre (`metadata.db` en lecture seule, monté sous `/livres`), triés (récents, A à Z, année, artiste ou auteur, au hasard), par pages de 60 |
| Lecture | Jellyfin : `PlaybackInfo` avec le compte de la personne, flux relayé sous `/lecture/<id>/…` (lecture directe, ou HLS converti par Jellyfin et lu par hls.js), sous-titres WebVTT, position rendue par `/UserItems/<id>/UserData` |
| Musique | Fiche de l'album (titres), lecteur en bas de page qui suit la navigation et l'écran verrouillé (Media Session) : piste relayée sous `/musique/<id>` depuis Navidrome (`stream`), fichier d'origine si le navigateur sait le lire, sinon MP3 192 kb/s converti par Navidrome |
| Livres | Fiche du livre (auteurs, résumé, formats) ; fichier servi sous `/livre/<id>/<FORMAT>` depuis la bibliothèque Calibre (PDF et TXT ouverts dans le navigateur, EPUB, KEPUB, AZW3, MOBI, CBZ, CBR, FB2 téléchargés) |
| Découvrir | Seerr (recherche, demande en un geste), et mes demandes |
| En cours (menu Plus) | Client torrent (qBittorrent, Transmission ou Deluge) croisé avec les files Radarr/Sonarr/Lidarr |
| Calendrier (menu Plus) | Radarr, Sonarr, Lidarr (14 jours) |
| État (menu Plus) | Une sonde par application |
| Mes préférences | Catalogue des applications et alternatives, thème, langue, interface |

## Alternatives prises en charge

Le catalogue (page Réglages > Applications reliées) distingue quatre niveaux, pour ne rien promettre de plus que ce qui existe :

- **installé** : déployé par ArrMada (Jellyfin, Navidrome, qBittorrent, Seerr, Prowlarr, Calibre-Web…).
- **script** : déjà au choix dans les Réglages d'ArrMada (Plex, Airsonic-Advanced).
- **pont** : Le Pont sait lire ce logiciel s'il tourne déjà quelque part (Transmission, Deluge). **Le script, lui, n'installe toujours que qBittorrent** : choisir un autre client demande de l'installer à part, puis de renseigner `PONT_TORRENT_KIND` et `PONT_TORRENT_URL`.
- **idée** : piste, rien n'est branché (Emby, Gonic, rTorrent, Jackett, Kavita, Audiobookshelf).

## Sécurité

- Les clés d'API restent côté serveur, dans `pont/data/services.json` (droits 600, monté en lecture seule). Le navigateur ne les voit jamais ; les images passent par un relais aux identifiants strictement filtrés.
- Lecture : le relais `/lecture/<id>/…` n'ouvre un titre qu'après avoir vérifié que **ce compte** Jellyfin le voit (sinon 404), n'accepte que des chemins simples sous `/Videos/<id>/`, et retire toute clé des listes de lecture renvoyées au navigateur.
- `web/vendor/hls.light.min.js` : [hls.js](https://github.com/video-dev/hls.js) 1.7.5 (Apache-2.0, licence dans `web/vendor/LICENSE-hls.js.txt`), servi par Le Pont lui-même, chargé seulement au premier film à convertir.
- Le nom et le groupe viennent d'Authentik, et ne sont crus que si Traefik ajoute le jeton `X-Appareils-Token` (comme pour la page Appareils). Sans jeton, la requête est anonyme et ne voit rien de personnel.
- Un membre sans compte Jellyfin du même nom ne voit aucun profil par défaut (pas de repli sur un autre compte, pour protéger les comptes enfants).
- **Invité** (`INVITE`, page Réglages > Famille) : le bouton « Entrer comme invité » de la page de connexion (une source SAML d'Authentik, `arrmada-invite`, qui ne fait que renvoyer le navigateur) mène à `/invite`, qui pose le cookie `arrmada_invite` (HttpOnly). Avec lui, Traefik passe par la route `pont-invite`, **sans Authentik** ni jeton : Le Pont n'y répond qu'à la liste `API_INVITE` (accueil, bibliothèques, fiches, lecture), refuse tout le reste (403), n'écrit aucune position dans Jellyfin et ne montre, parmi les applis, que la tuile Invidious (hors Authentik). La bibliothèque est vue avec le compte Jellyfin « Invité » préparé par le script (masqué, mot de passe aléatoire jeté ; contrôle parental possible). `/invite/sortir` efface le cookie. Coupé d'office sur un ArrMageddOn exposé.
- Toute action (POST) exige l'en-tête `X-Pont: 1` et une origine identique à l'hôte. Pause, reprise et suppression d'un téléchargement : administrateurs seulement.
- Pas de ressource externe (polices, scripts et images embarqués) : la page ne contacte pas Internet, en-têtes CSP stricts, rendu par `textContent` uniquement.
- Navidrome : Le Pont utilise un compte dédié `pont`, non administrateur, au mot de passe aléatoire (`navidrome/.pont-mdp`, droits 600), créé par le script.

## Fichiers

- `app.py` : serveur (bibliothèque standard de Python, aucun paquet à installer), exécuté dans `python:3.13-alpine`.
- `web/` : page, styles, JavaScript, polices Bitter et DM Sans (SIL OFL 1.1, textes de licence joints).
- `tests/` : 37 tests contre de fausses applications (`python3 -I -m unittest discover -s pont/tests`).
- `demo/` : aperçu autonome avec de fausses données du domaine public (`python3 -I pont/demo/build_demo.py`). En ligne : https://d3fqon.github.io/ArrMada/pont/demo/pont-demo.html. Pour imiter au plus près une vraie installation, « Lecture » y joue la même œuvre depuis YouTube (sans cookie, `youtube-nocookie.com`) : domaine public ou licence libre, lecture intégrée vérifiée depuis la France. Hors ligne (ouverte comme simple fichier), YouTube refuse la lecture intégrée : la page doit être servie par un site web. Affiches, portraits et illustrations : `demo/img/`, tirés de Wikimedia Commons (domaine public, ou CC BY pour les films de la Blender Foundation) ; auteurs et licences dans `demo/img/CREDITS.md`, `python3 -I pont/demo/img/fabriquer.py pont/demo/img` les refait.

Le dossier `pont/` doit être posé à côté du script (et donc inclus dans `ArrMada.tar.gz`). Sans lui, le script prévient et n'installe pas Le Pont.

## Suite possible

Déployer d'autres clients torrent depuis le script (commande de port du VPN, étiquettes, branchement automatique dans les *Arr, ménage, bilan de santé), et brancher Emby, Gonic ou Kavita.

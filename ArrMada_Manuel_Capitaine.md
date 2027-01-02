---
titre: ArrMada
sous-titre: Manuel du capitaine
description: L'installation, les coulisses et l'entretien du navire
version: 31 décembre 2026 (v1.25.0)
contexte: Un PC transformé en media center autonome
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · Podman rootless
---

# Introduction

ArrMada est un serveur multimédia familial : films, séries, musique, livres et YouTube sans pub, avec un seul compte, sur une machine Debian, Ubuntu, Fedora ou AlmaLinux et un seul script d'installation (`Projet_ArrMada_deploy-stack.sh`).

> ⚓ **Un manuel qui parle marin.** Le serveur est un **navire** (chaque machine, un *Jolly Roger* de la flotte), l'administrateur son **capitaine**, la famille l'**équipage**, le disque la **cale**, le VPN un **pavillon**, les pannes des **avaries**. Le terme exact est toujours donné à côté, et le glossaire (annexe C) explique le reste.

Ce manuel est celui du **capitaine**, qui installe et entretient le serveur. La famille a le sien, plus court et sans jargon : le *Manuel de l'équipage* (menu *Manuel en ligne* de l'accueil), résumé au chapitre 1. L'annexe D compare ArrMada à HolyArrs, un projet voisin.

> Les adresses de ce manuel sont écrites pour un navire type, `jollyrogerNN` (le vôtre s'appelle peut-être `blackpearl` ou `executor` : 4.9), d'adresse IP `192.168.1.X`. Sur votre serveur, remplacer `jollyrogerNN` par son nom (commande `hostname`) et `192.168.1.X` par son adresse IP (`hostname -I`, rappelée aussi par le message d'accueil à chaque connexion).

## D'où vient le mot « pirate » ?

« Pirate » vient du grec *peiratês*, formé sur *peira*, « l'essai, la tentative », la racine d'**expérience** et d'**expert**. Le *peiratês* était d'abord l'audacieux qui tente sa chance. Vers 1700, les États qui sécurisent leurs routes commerciales en font un brigand des mers, alors que son cousin le **corsaire** faisait le même métier, avec une autorisation. Le sens d'audace a survécu dans les romans, puis au XX<sup>e</sup> siècle : radios pirates, et informaticiens qui « piratent » une machine pour lui faire faire mieux.

> L'ArrMada n'aborde aucun galion. Sa seule tentative, au sens grec, c'est de faire beaucoup avec peu : un simple PC, un seul script et une famille entière à bord.

Le nom d'ArrMada et ses navires *Jolly Roger* sont racontés au début du *Manuel de l'équipage*.

## Le journal de bord : d'où vient l'idée

**Vers 2017, une bouteille à la mer.** Le capitaine découvre Jellyfin, qui fait presque tout : il ne lui manque qu'un matelot pour aller chercher seul les sorties du moment. L'idée est notée, puis oubliée ; ces matelots existaient déjà, c'est la famille des \*Arr.

**2026, la carte retrouvée.** Cette fois, le capitaine a un second : une intelligence artificielle, qui l'aide à affiner le plan, à trouver les outils et à écrire le script, mis à l'épreuve sur un vrai navire à chaque escale. Des films qui arrivent seuls dans Jellyfin, l'idée est devenue une trentaine de matelots : musique, livres, YouTube sans pub, bloqueur de pub, pare-feu, connexion unique, disques et NAS, mises à jour surveillées, et une page de réglages pour ne plus ouvrir le script. La comparaison avec HolyArrs (annexe D) a rapporté cinq idées de plus à bord.

## Le code des pirates : la licence

> « Le code, c'est plutôt des lignes de conduite qu'un véritable règlement. » — *Pirates des Caraïbes*

Le capitaine avait un faible pour la **WTFPL**, la licence la plus courte du monde (« faites-en ce que vous voulez »). Il en reste ce clin d'œil, sans valeur officielle :

> **LICENCE DU PAVILLON NOIR.** *Article 0.* Tu fais ce que tu veux de ce script. *Article 1.* Le capitaine décline toute responsabilité si ton serveur coule ou si le perroquet répète ton mot de passe. *Article 2.* Si ça t'a servi, un « Arrr ! » sur le dépôt fait toujours plaisir.

Mais un pavillon trop libre laisse n'importe qui repeindre le navire et partir avec. Les licences réelles :

- **le script : GNU GPL v3** (`LICENSE`) : libre d'utiliser, modifier et partager, mais une version redistribuée reste sous GPL, sources comprises. Elle dit aussi noir sur blanc que le logiciel est fourni « tel quel », sans garantie (l'article 1 du pavillon noir, version juridique) ;
- **les manuels et schémas : CC BY-SA 4.0** (`LICENSE-DOCS`). Les captures d'écran montrent des applis et des affiches qui restent à leurs auteurs ;
- **trois conditions de plus** (article 7 de la GPL, fichier `NOTICE`) : garder la mention de l'auteur (d3fqon) et afficher « Basé sur ArrMada, créé par d3fqon » avec le lien du projet ; signaler une version modifiée ; ne pas reprendre le nom ni le logo pour un fork.

Les applis installées (Jellyfin, Radarr, Traefik…) gardent leur propre licence. Soutenir le projet : chapitre 8.

**Avertissement.** ArrMada n'est pas un logiciel de téléchargement : il installe, règle et relie des briques libres et légales publiées par leurs auteurs (Jellyfin, Navidrome, Radarr, Prowlarr, qBittorrent, Calibre…). Il ne fournit, n'héberge ni ne référence aucune œuvre. Le **mode libre de droits** (sans VPN ni torrents) est légal d'office : vos propres fichiers, et les œuvres du domaine public ou sous licence libre que le catalogue libre ajoute seul (4.7). Les **téléchargements par torrents** sont une option, sous votre seule responsabilité : à vous de n'y laisser que ce que vous avez le droit de télécharger, y compris ce que le navire va chercher seul (films à succès, artistes et auteurs suivis). Télécharger ou partager une œuvre protégée sans accord est **illégal** en France (Code de la propriété intellectuelle, Arcom) comme dans la plupart des pays ; un torrent partage aussi ce qu'il reçoit, la copie privée ne couvre pas une source illicite, et un VPN protège la vie privée sans rendre légal ce qui ne l'est pas.

## L'équipage

Chaque service a son poste à bord. La famille ne croise en général que la salle de projection, le tambour de bord et la bibliothèque.

Tableau : L'équipage d'ArrMada

| À bord | Service | Ce qu'il fait vraiment |
|---|---|---|
| La passerelle | Homer | La page d'accueil : tout le navire d'un coup d'œil |
| Le maître d'armes | Authentik | Un seul compte pour tous les services |
| La salle de projection | Jellyfin | Films et séries, sur la TV, le PC ou le téléphone |
| Le registre des demandes | Seerr | On demande un film, l'équipage fait le reste |
| La vigie | Prowlarr | Cherche films, séries, albums et livres sur les sites |
| Les quartiers-maîtres | Radarr, Sonarr, Lidarr, Bindery | Commandent, vérifient la qualité et rangent |
| La cale | qBittorrent | Charge les téléchargements |
| Le pavillon de complaisance | Gluetun (VPN) | Votre adresse n'apparaît jamais |
| Le tambour de bord | Navidrome | Donne la cadence : musique et radios |
| La bibliothèque du bord | Calibre-Web | Les livres, en ligne ou sur liseuse |
| Le quai de chargement | Samba (dossiers « Livres », « Bibliothèque » et « Musique ») | On y dépose des livres depuis un ordinateur, et on y pioche ceux du bord et la musique |
| L'interprète | Bazarr | Sous-titres français, sourds et malentendants d'abord |
| Le subrécargue | cross-seed, autobrr | Soignent le ratio sur les trackers privés (4.13) |
| La longue-vue | Invidious | YouTube sans pub ni pistage |
| Le mousse | MeTube | Ramène à bord une vidéo ou sa musique |
| Le chasseur de mouettes | Pi-hole | Fait taire les pubs sur tout le réseau |
| Le médecin de bord | Uptime Kuma | Prend le pouls de chaque service |
| Le charpentier | Portainer | Redémarre ou inspecte un service |
| Le garde de la coupée | Appareils | Choisit les appareils admis à bord |

## Le navire en coupe

Un navire, c'est comme un iceberg : on n'en voit que le dessus. Sur **le pont**, l'équipage : l'accueil, les films, la musique, les livres. Dans **la cale**, une petite troupe travaille jour et nuit sans jamais réclamer de rhum : elle cherche, télécharge, range, sous-titre, surveille et fait le ménage.

![Le navire en coupe. En haut, ce que voit l'équipage ; en bas, les coulisses. En rouge, le voyage d'un film : (1) demandé dans Seerr, (2) commandé par Radarr, (3) cherché par Prowlarr, (4) téléchargé par qBittorrent sous pavillon neutre (VPN), (5) rangé sur le disque, (6) prêt à regarder dans Jellyfin. La musique et les livres suivent le même chemin vers Navidrome et Calibre-Web.](ArrMada_Documentation_images/navire-en-coupe.svg "Le navire en coupe : le pont et la cale")

## Sous le pont : tout ce que le script fait pour vous

Installer une trentaine de services, c'est facile ; les faire **travailler ensemble** coûte d'ordinaire des soirées entières. ArrMada le fait seul :

- **Un équipage qui se connaît déjà** : chaque service est installé, réglé et présenté aux autres, de la recherche à l'arrivée dans Jellyfin, Navidrome ou Calibre-Web. Rien n'est à cliquer.
- **Un seul compte** pour tous les services, des profils famille sans mot de passe dans Jellyfin ; le mot de passe change partout d'une commande (5.4).
- **Toujours synchronisé** : relancé autant de fois qu'on veut, le script **vérifie, complète et corrige**, sans rien casser ni doublonner. On change un réglage, toute la flotte suit.
- **La page Réglages** (4.10) rassemble les options en interrupteurs et relance l'installation en montrant l'avancement ; le pare-feu se pilote appareil par appareil (4.2).
- **Un navire qui s'entretient seul** : films à l'affiche, ménage en commençant par les nanars jamais vus, disques auscultés chaque matin (4.4 à 4.6), mises à jour **passées à la douane**, avec retour arrière automatique si un service ne redémarre pas (5.2).
- **Un médecin de bord** : un bilan de santé chaque matin, et une alerte sur le téléphone, par e-mail, Telegram ou Discord quand quelque chose cloche (5.5).
- **Adapté à la machine et au disque** : version légère sur un vieux PC, conversion vidéo matérielle sur une machine récente, réglages selon la taille du disque (4.5) ; mode **sourds et malentendants**, **mode démo** en œuvres libres.
- **Un chemin secret** pour le capitaine seul, depuis n'importe où (Tailscale, 3.7), et des **adresses de secours** pour l'appareil dont la box impose ses DNS.
- **Free, la box 1337** (*leet* : l'élite, en langage de hacker) : un réglage dans Freebox OS, et la pub est bloquée partout, les adresses marchent sur tous les appareils et la **TV en direct** arrive dans Jellyfin (3.6). Ailleurs, tout fonctionne aussi, la TV de la box en moins.
- **Une cale qui s'agrandit** : un disque USB ou un dossier de NAS la rejoint en quelques secondes (4.11).
- **Et il se teste lui-même** : chaque lancement finit par une trentaine de tests avec de vrais contenus libres, puis efface tout (annexe B). Si le capitaine dort tranquille, c'est que le navire a déjà fait ses essais en mer.

# Le guide du capitaine

Bonne nouvelle : **presque tout se fait tout seul**. Au quotidien, il suffit de la page **Réglages** (4.10) pour changer une option, et du **bandeau de l'accueil** pour voir si tout va bien. Le reste de ce manuel sert à installer, puis à comprendre ou réparer. Une règle avant tout : **en cas de doute, relancer le script**. Il vérifie et répare tout, sans jamais rien casser.

## 1. Le pont : ce que voit l'équipage

La famille a son manuel, ouvert par les menus **Manuel en ligne** et **Manuel PDF** de l'accueil (la page Administration propose celui-ci). L'accueil et les deux manuels existent aussi en anglais (affichés d'office si le navigateur est en anglais, ou par la liste des langues à côté du bouton du thème) ; celui de l'équipage est aussi traduit en allemand, espagnol, italien et portugais du Brésil, ouvert selon la langue des préréglages (`LANGUE`).

Tableau : Le manuel de l'équipage et ce qu'en règle le capitaine

| Chapitre de l'équipage | Ce qu'on y apprend | Ce que règle le capitaine |
|---|---|---|
| 1. Ouvrir l'accueil | l'adresse unique, mode normal et mode de secours | le DNS de la box ou des appareils (3.6) |
| 2. La page d'accueil | cartes, voyants, bandeau d'état, menus, Le Pont | la page Réglages (4.10), l'interface (1.3) |
| 3. Se connecter | le compte unique, changer son mot de passe | comptes et mots de passe (4.8, 5.4) |
| 4. Jellyfin | profils, applis, sous-titres, TV en direct | comptes personnels (4.8), sous-titres (4.7), TV Freebox (3.6) |
| 5. Seerr | demander un film, ce qui se passe ensuite | qualité et langue (4.3) |
| 6. Navidrome | musique, radios, applis, découvertes | artistes suivis, qualité, analyse sonore (4.7) |
| 7. Livres | lire, demander, déposer ses livres, auteurs suivis | auteurs suivis (4.7), synchro Kobo, livres d'un NAS (4.11) |
| 8. Invidious | YouTube sans pub | chaînes préréglées, inscriptions (4.7) |
| 9. MeTube | garder une vidéo ou sa musique | rien |
| 10. Depuis l'extérieur | emporter ses films en vacances | Tailscale, pour lui seul (3.7) |
| 11. Ça ne marche pas ? | les pannes courantes | le dépannage complet (6) |

### 1.1 La page Administration et le compte du capitaine

Le menu **Administration** de l'accueil range à part les outils du capitaine (Réglages, Appareils, Authentik, Pi-hole, bilan, disques, supervision, Prowlarr, qBittorrent, Bazarr, autobrr), avec les mêmes voyants que l'accueil. La carte **Bilan** résume le dernier bilan de santé et ouvre la carte 🩺 Santé du navire de la page Réglages. La carte **Authentik** ouvre le tableau de bord ; son propre compte est à un clic (bouton *User interface*).

![Le menu Administration : les outils du capitaine, rangés par thème, avec les mêmes voyants que l'accueil.](ArrMada_Documentation_images/administration.png "La page Administration")

### 1.2 Ce que l'équipage ne voit pas

- **Le rangement sur le disque.** Chaque film est rangé dans le dossier de son genre, sous son titre français : `films/Animation/Le Voyage de Chihiro (2001)/Le Voyage de Chihiro (2001) - Bluray-1080p.mkv`, au lieu des `[ Torrent9.red ] Le.Brio.2017.FRENCH.720p…` qui traînaient dans la cale comme des tonneaux mal arrimés. Les séries : `Bref. (2011)/Saison 01/Bref. - S01E05 - …mkv`. Dans Jellyfin, une seule bibliothèque « Films », filtrable par genre.
- **Les plugins de Navidrome** se règlent dans Navidrome, menu **Plugins** (compte admin) ; un réglage fait à la main y reste.
- **L'analyse sonore (AudioMuse-AI)** n'est installée que si la machine en a les moyens : AVX2, 4 cœurs, 12 Go de mémoire (`AUDIOMUSE`, mode Expert : `auto`, `true` pour forcer, `false`).
- **Les vidéos de MeTube** restent sur le serveur, dans `/srv/media/youtube`.

### 1.3 Le Pont : l'interface unifiée

À ne pas confondre avec le pont du navire : **Le Pont**, avec une majuscule, est une interface sombre façon plateforme de streaming. Son accueil met en avant le film à reprendre, les nouveautés, puis les applis de la maison ; les onglets Films, Séries, Musique et Livres parcourent la bibliothèque, Découvrir cherche et demande. Le menu « Plus » range le suivi du serveur (téléchargements, agenda, état des applis), l'**Aide** (premiers pas, applis mobiles, manuels) et, pour le capitaine seulement, l'**Administration** (les cartes de la page Administration et ce manuel). Il s'adapte du petit téléphone à la télé 4K, et reprend logo, météo et jauges de l'accueil classique.

Le Pont lit Jellyfin, Navidrome, Seerr, les \*Arr et le client torrent par leurs API, avec le compte Jellyfin de chacun (contrôle parental compris). Un film se lit dans Le Pont même : il relaie le flux sans jamais donner de clé au navigateur, convertit si besoin et rend la position à Jellyfin. Un album se joue avec une barre de lecture qui reste en bas ; un livre PDF s'ouvre dans le navigateur, les autres formats se téléchargent. Navidrome et Calibre-Web restent là pour le reste (playlists, liseuse, OPDS).

**Un souci avec ce titre ?** Sur la fiche d'un film ou d'un épisode, chacun répare seul, sans vous : **Ce n'est pas la bonne fiche** demande à Jellyfin les fiches qui pourraient correspondre (le vieux Blanche-Neige à la place du nouveau…) et pose celle qu'on choisit, affiche comprise ; **La vidéo ne va pas** met cette version sur la liste noire de Radarr ou Sonarr, l'efface et en cherche une autre, qui arrive comme une demande (seulement pour un fichier qu'ils ont téléchargé ; une demande par titre toutes les 10 minutes) ; **Autre chose** vous envoie un message court sur le téléphone, si les alertes ntfy sont en place (5.5).

Tableau : Le réglage `INTERFACE` (rubrique Famille)

| Valeur | Ce que voit la famille |
|---|---|
| `unifie` (par défaut) | Le Pont, sur http://pont.jollyrogerNN.home et sur l'adresse nue http://jollyrogerNN.home. L'accueil Homer reste sur http://jollyrogerNN.local et sur l'adresse IP |
| `classique` | l'accueil Homer partout ; Le Pont reste joignable par sa carte et son adresse |
| `sans` | pas de Pont du tout |

- **Par appareil**, chacun choisit *Le Pont* ou *Classique* dans les réglages du Pont (gardé dans le navigateur).
- **Les comptes** viennent d'Authentik : chacun voit son propre Jellyfin (même nom requis ; sans compte du même nom, aucun profil, pour protéger ceux des enfants). Seuls les administrateurs peuvent mettre en pause ou supprimer un téléchargement.
- **Les clés** des applis restent sur le serveur (`pont/data/services.json`).
- **En mode de secours** (DNS non réglé), Le Pont répond sur le port 8120, derrière la fenêtre de connexion du navigateur.
- **Pas en version légère** (il a besoin d'Authentik). Le dossier `pont/` doit être posé à côté du script.
- **Autre client torrent** : Le Pont sait lire un Transmission ou un Deluge installé à part (`PONT_TORRENT_KIND`, `PONT_TORRENT_URL`, mode Expert).

**L'Invité, pour les amis de passage.** Réglage `INVITE` (rubrique Famille, allumé par défaut) : un bouton **🧭 Entrer comme invité** sur la page de connexion ouvre Le Pont sans mot de passe, pour regarder, écouter et lire ce qui est déjà à bord, rien de plus : ni demandes, ni suivi du serveur, ni réglages, et rien n'est retenu. Fermé côté serveur, pas seulement caché : l'Invité n'a pas de compte Authentik, et Le Pont ne répond qu'aux lectures sur sa route ; aucune autre appli n'a de telle route (seule la carte d'Invidious lui est montrée, puisqu'il s'ouvre sans connexion depuis la maison). Par l'adresse de secours : `http://IP-du-serveur:8120/invite`. Ce qu'il voit passe par un compte Jellyfin « Invité » : pour cacher des films aux amis des enfants, lui mettre un contrôle parental. `INVITE=false` retire le bouton et la route.

**Les livres et la musique dans Le Pont.** Réglage `PONT_LIVRES` (rubrique Famille, allumé par défaut, demandé par l'assistant de premier lancement à l'étape « La cargaison ») : l'onglet **Livres** du Pont, avec les cartes Calibre-Web et Bindery. Éteint, la famille (et l'Invité) ne voit plus que films, séries et musique ; les livres restent dans Calibre-Web, la liseuse continue de les recevoir, et l'**État des applications** garde un œil dessus. Même chose pour la musique avec `PONT_MUSIQUE` : l'onglet **Musique** et les cartes Navidrome et Lidarr ; éteint, la musique reste dans Navidrome. À l'accueil du Pont, chaque rangée d'affiches tient sur deux lignes, et **Tout afficher +** montre le reste.

**La page de connexion change de tenue.** `THEME_CONNEXION` (rubrique Famille) : douze thèmes, de *Navire* (la carte au trésor d'origine) à *OLED* (noir profond), dont quatre animés : *Aurore* (aurore boréale derrière une carte en verre dépoli), *Matrix* (pluie de lettres vertes), *Neige* et *Citrouille*. La page Réglages montre une vignette du thème avant de l'appliquer. Avec `THEME_SAISONS` (activé d'office), la page met d'elle-même la neige du 1er décembre au 6 janvier (guettez le ciel : un traîneau passe de temps en temps, bien en avance sur sa tournée) et les citrouilles du 24 octobre au 2 novembre (une sorcière les survole sur son balai, des chauves-souris tournent autour de la lune) ; le 1er avril, un poisson en papier se retrouve scotché dans le dos de la carte de connexion pendant qu'un banc de ses complices fait des bulles au loin, et personne au conseil d'équipage ne sait qui l'a mis là. Puis elle reprend le thème choisi : la minuterie `arrmada-theme-saison` s'en charge la nuit, sans relancer le script. Les animations s'arrêtent sur un appareil réglé pour réduire les mouvements. Une feuille de style mise à la main dans Authentik reste prioritaire.

## 2. Architecture

### 2.1 Vue d'ensemble

![Vue d'ensemble : les points d'entrée, Traefik qui répartit le trafic web, les trois familles de services (accès libre, derrière Authentik, derrière le VPN), le DNS Pi-hole et l'entretien automatique.](ArrMada_Documentation_images/architecture.svg "Architecture d'ArrMada")

Quatre idées suffisent pour comprendre le navire :

- **Chaque service vit dans sa boîte** (un *conteneur*), qui appartient à l'utilisateur `user`, pas à root : les commandes qui les touchent se tapent en `user` (5.1).
- **Un aiguilleur reçoit toutes les adresses web** (Traefik) et envoie chacune au bon service, d'après les routes que le script lui écrit (`/srv/containers/traefik/dynamique`) : il n'a aucun accès au moteur des conteneurs. Les services sensibles passent d'abord par le **contrôle d'identité** (Authentik) : une connexion ouvre toutes les portes.
- **Les téléchargements sortent par le VPN.** qBittorrent, Prowlarr et Bindery n'ont pas d'autre accès à Internet : si le VPN tombe, ils s'arrêtent au lieu de sortir à découvert.
- **Le serveur est l'annuaire de la maison** (Pi-hole) : il donne l'adresse des services et jette les publicités.

### 2.2 Services

Tableau : Liste des services et de leurs adresses

| Service | Adresse | Rôle |
|---|---|---|
| Homer | http://jollyrogerNN.local | Page d'accueil, état des services |
| Le Pont | http://pont.jollyrogerNN.home | Interface unifiée (1.3) |
| Authentik | http://auth.jollyrogerNN.home | Comptes et connexion unique |
| Jellyfin | http://jellyfin.jollyrogerNN.home | Films, séries, TV en direct |
| Seerr | http://seerr.jollyrogerNN.home | Demandes de films et de séries |
| Navidrome | http://navidrome.jollyrogerNN.home | Musique et radios |
| Plex, Airsonic *(facultatifs)* | http://plex. / airsonic.jollyrogerNN.home | Autres lecteurs (4.7) |
| Calibre-Web | http://calibreweb.jollyrogerNN.home | Livres |
| Invidious / MeTube | http://invidious. / metube.jollyrogerNN.home | YouTube sans pub / garder une vidéo |
| Radarr / Sonarr / Lidarr / Bindery | http://radarr. / sonarr. / lidarr. / bindery.jollyrogerNN.home | Films / séries / musique / livres |
| Prowlarr / qBittorrent / autobrr | http://prowlarr. / qbittorrent. / autobrr.jollyrogerNN.home | Sites de recherche, téléchargements, torrents gratuits (4.13) |
| Uptime Kuma / Portainer | http://kuma. / portainer.jollyrogerNN.home | Surveillance / redémarrer un service |
| Pi-hole | http://pihole.jollyrogerNN.home/admin/ | Annuaire et blocage des pubs |
| Appareils / Réglages | http://appareils. / reglages.jollyrogerNN.home | Qui entre (4.2) / les options (4.10) |

Jellyfin et Invidious s'ouvrent sans connexion depuis la maison ; les outils du capitaine sont réservés aux administrateurs.

**Adresses de secours.** Pour un appareil qui n'utilise pas le serveur comme annuaire (manuel de l'équipage, 1), l'accueil ouvre les services par `http://192.168.1.X:81xx`, sans réglage mais sans connexion unique (chaque service demande son mot de passe `admin`). L'accueil s'en charge ; les ports sont en annexe A.

### 2.3 Emplacements

Tableau : Emplacements des fichiers sur le serveur

| Dossier | Ce qu'il contient |
|---|---|
| `/srv/media/` | **Les médias** : `films` (par genre), `series`, `musique`, `livres` (rangé par Calibre, n'y touchez pas), `livres-par-genre`, `youtube`, et `downloads` (téléchargements en cours). Avec des disques d'appoint (4.11), il montre tous les disques réunis |
| `/srv/containers/` | **La configuration** de chaque service, et `.env.generated`, les mots de passe et clés générés (à sauvegarder, à ne jamais publier) |
| `/etc/arrmada/` | **Les réglages faits sur la page Réglages**, et les identifiants du NAS (root seul) |

### 2.4 La carte du script : le plan de construction du navire

Le script fait plus de 20 000 lignes, lues de haut en bas en 13 parties, chacune ouverte par un bandeau numéroté (`grep -n '^# [0-9]' Projet_ArrMada_deploy-stack.sh` les liste).

![Le script en coupe. En bleu, il prépare la machine ; en vert, il écrit les fichiers et les tâches ; en rouge, il démarre et règle les applis ; en gris, il vérifie et rend compte. Les deux plus grosses parties sont les tâches automatiques (6) et le réglage des applis par leurs API (8).](ArrMada_Documentation_images/carte-script.svg "Le script en coupe")

Tableau : Les parties du script, et où regarder quand quelque chose cloche

| Partie | Ce qu'elle fait | Si ça cloche |
|---|---|---|
| 0. Réglages | Schéma de la page Réglages et CONFIG (chaque option, son défaut, son explication) ; les choix de la page (`/etc/arrmada/reglages.conf`) passent devant | `/var/log/arrmada-reglages.log` |
| 1. Système | Paquets, mDNS, pare-feu, mémoire compressée, réseau, journaux | `appareils` (4.2) |
| 2-3. Compte `user`, dossiers et secrets | Mots de passe et clés (créés une fois), page Réglages, Tailscale | — |
| 3b. Stockage | Disques USB, NAS, cale réunie (mergerfs), partages Samba | `arrmada-stockage`, `arrmada-nas etat` |
| 4. Préconfiguration | qBittorrent, Pi-hole, message du terminal, accueil Homer | relancer, puis Ctrl+F5 |
| 5. Le plan des conteneurs | `docker-compose.yml` : services, dossiers, ports, réseau ; traduit par `machinerie/quadlet.py` en un service systemd par appli (`~user/.config/containers/systemd/arrmada/`) | `podman logs <service>`, `systemctl --user status <service>` |
| 6. Les tâches automatiques | Les petits scripts qui travaillent ensuite seuls, et leurs minuteries (annexe A) | `systemctl --user list-timers` |
| 7. Lancement | Images, démarrage de la stack | — |
| 8. Réglage des applis | Chaque appli réglée et reliée aux autres par son API | le résumé de fin |
| 8b. Tests de bout en bout | Une trentaine d'essais avec de vraies œuvres libres | annexe B |
| 9. Résumé final | Adresses, mot de passe, avertissements | — |

Il **vérifie avant d'agir** et ne fait que la différence ; quelques réglages ne sont posés qu'une fois, pour respecter les retouches faites à la main (`/etc/arrmada/*.fait`). Les scripts qu'il écrit se lisent et se corrigent sur place, mais le prochain passage les réécrit. Un seul passage à la fois (verrou `/run/arrmada-deploy.pid`). Une erreur l'arrête avec le fichier, la ligne et la commande en cause ; un souci sans gravité devient un `[WARN]`, repris dans le résumé. Sans savoir quoi regarder : `arrmada-doctor` (5.5). Chaque partie est un fichier du dossier `etapes/` (`01-config.sh`, `07-compose.sh`…, les fonctions communes dans `lib/`) ; les scripts et pages qu'il pose sur le navire sont rangés dans `outils/`. Pour retrouver un réglage ou un script : `grep -rn 'MOT' /opt/ArrMada/etapes /opt/ArrMada/outils` ; chacun est précédé d'un commentaire qui explique quoi et pourquoi.

## 3. Installation

### 3.1 Prérequis

- Un PC avec 4 Go de mémoire (8 conseillés), relié à Internet **par un câble** de préférence.
- Testé sur **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** et **AlmaLinux 10** (leurs dérivées devraient convenir, sans garantie ; famille Fedora/RHEL : `docs/compatibilite-rhel.md`), avec un compte utilisateur (il fera tourner les services) et un nom de machine définitif, par exemple `blackpearl` : toutes les adresses en dérivent. Laissé à `debian` (ou `localhost`), le script tire au sort un navire de la flotte (4.9).
- **Une Freebox, idéalement.** ArrMada a été pensé et testé derrière une Freebox, aux réglages bien plus avancés que les autres box. Ailleurs, la TV en direct, le blocage de la pub sur tout le réseau et les adresses des services ne sont pas garantis (3.6) ; un routeur du commerce derrière une box trop bridée contourne ses limites, sauf pour la TV.
- Facultatif : un abonnement **VPN** (PIA conseillé, 4.12), sans quoi le navire tourne en mode libre seulement ; un compte **Tailscale** (3.7).

#### Choisir le matériel : la seconde vie d'un PC

ArrMada a été pensé pour un **PC de récupération** : la tour qui dort au grenier, ou mieux, un **mini PC** reconditionné, de ceux que les entreprises renouvellent par palettes. Ils ne coûtent presque rien, ne font pas de bruit, et leur processeur Intel convertit plusieurs films à la fois (*Quick Sync*).

> Le bon navire n'est pas le plus gros, c'est celui qui tient la mer sans réveiller tout l'équipage la nuit. Une ancienne tour de jeu à trois ventilateurs à LED fait aussi l'affaire, mais elle vous le fera entendre (et payer).

**Regarder un film ne coûte presque rien au serveur** : les appareils récents lisent les films tels quels, le serveur envoie juste le fichier. Il ne travaille vraiment que pour un appareil trop ancien, en convertissant à la volée.

Tableau : Matériel conseillé

| | Minimum | Recommandé (famille de 4) |
|---|---|---|
| Processeur | Testé sur un Intel de 2017 (Pentium G4560T) | Intel de 8e à 10e génération (i5-8500T…) ou mini PC N100 |
| Mémoire | 4 Go (version légère) | 8 Go |
| Disques | SSD 120 Go + 1 To pour les médias (moins : palier Mini, 4.5) | SSD 256 Go + 2 To ou plus |
| Films en même temps | 1 à 2 | 4 sans effort |
| Exemples | n'importe quel PC de bureau de 2017 | Dell OptiPlex Micro, HP ProDesk Mini, Lenovo ThinkCentre Tiny |
| Budget | ce qui traîne au grenier | ~100 à 200 €, hors disques |

- **La place** : un film pèse 1 à 4 Go, une saison 5 à 10 Go ; le ménage (4.5) fait de la place seul, et un disque USB agrandit la cale en deux minutes (4.11).
- **Le SSD** du système est le meilleur investissement : les applis détestent les disques lents.
- **La consommation** : un mini PC coûte ~15 à 35 € d'électricité par an, une vieille tour de jeu ~90 à 175 €.
- **ARM** (Raspberry Pi 5…) : non testé ; en 64 bits avec 8 Go et un SSD, ça devrait marcher, avec une conversion des films lente. ARM 32 bits : incompatible. VM de Freebox : trop juste sur l'Ultra ; sur une Delta passée à 8 Go, 6 Go et 2 cœurs devraient suffire, sans garantie.

### 3.2 Préparer le script

Rien à préparer : la commande ci-dessous télécharge la dernière version (script, manuels et images) dans `/opt/ArrMada`, et le script copie les manuels sur l'accueil. Rien à modifier non plus : les réglages se font dans un **assistant**.

### 3.3 Lancer

Sur le serveur, copier-coller **une seule ligne** dans le terminal.

**Debian** (mot de passe de root demandé) :

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** et dérivées, ou un Debian sans mot de passe de root (votre propre mot de passe demandé) :

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, Rocky Linux, RHEL (votre propre mot de passe demandé ; SELinux peut rester actif) :

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Ensuite, le bouton **⬆️ Mettre à jour maintenant** de la page Réglages fait mieux : sauvegarde d'abord, retour arrière en cas d'échec (5.2). Installation à la main : décompresser `ArrMada.tar.gz` de la [page des versions](https://github.com/d3fqon/ArrMada/releases/latest) et lancer `bash Projet_ArrMada_deploy-stack.sh` en root depuis ce dossier, qui doit rester à demeure (la page Réglages relance le script de là).

#### L'assistant de premier lancement

Au premier lancement, le script affiche une adresse, par exemple `http://192.168.1.X/`. Ouverte depuis n'importe quel appareil de la maison, elle présente quelques étapes, en français, anglais, allemand, espagnol, italien ou portugais du Brésil (liste en haut à droite, sans perdre les réponses). Les pages Réglages et Appareils parlent les mêmes six langues.

Tableau : Les questions de l'assistant

| Étape | Ce qu'on y règle |
|---|---|
| 🧭 Cap | Œuvres libres de droit (cochées d'office) et, en option, téléchargements d'œuvres protégées : avertissement, VPN à prendre soi-même, responsabilité à confirmer d'une case |
| 🔒 VPN | Avec les téléchargements seulement : fournisseur, identifiant et mot de passe **OpenVPN** (pour PIA : `p1234567`, pas l'e-mail) |
| 🏠 Équipage | Profil partagé et comptes personnels (4.8), mode sourds et malentendants (au moins un compte à cocher : qui voit les sous-titres), météo, logo, sujet ntfy des alertes (5.5) |
| 🎬 Cargaison | Version complète ou légère, mode démo, téléchargements automatiques, Tailscale (3.7) |
| 📍 Adresse du navire | Prêtée par la box, ou **fixe** (conseillé, 3.5) : l'assistant en propose une |

Le mot de passe `admin`, commun à tout le navire, n'est pas demandé : le navire l'invente (un jeu de mots facile à retenir) et l'affiche à la fin (oublié ? `arrmada-password` sur le serveur, en root, le réaffiche ; voir aussi 5.4). Les réponses vont dans `/etc/arrmada/reglages.conf`, le fichier de la page Réglages (4.10), où tout se change ensuite.

**🎵 Clin d'œil.** Cocher les téléchargements hisse le pavillon : l'assistant joue le refrain de « Hissons nos couleurs » (*Pirates des Caraïbes*), avec un petit panneau pour régler ou couper le son. À bord, il se lit autrement : 👑 la reine emprisonnée, c'est l'Arcom ; ⏰ l'heure qui sonne, le lancement du script ; 🏴‍☠️ les couleurs, le pavillon d'ArrMada ; 🤝 les frères, les autres équipages ; 🕊️ la liberté qui jamais ne mourra, le VPN et toute la flibuste. Que la loi, elle, réprouve : relire l'avertissement de l'introduction avant de hisser le pavillon noir.

**♻️ Déjà un navire ?** La première page propose de repartir :

- **d'une sauvegarde sur disque USB** (5.3), trouvée seule : *Reprendre les réglages* (un nouveau navire préréglé comme l'autre) ou *Tout remettre* (le même serveur réinstallé : comptes, historique, réglages des applis, livres ; films et musique se retéléchargent ou reviennent avec leur disque) ;
- **d'un fichier de réglages** exporté par l'autre navire (carte 🩺 Santé du navire, *Exporter les réglages*). ⚠️ Il contient les mots de passe en clair : l'effacer après usage.

Le dossier d'appoint d'un NAS et la copie hors de la maison ne sont jamais repris.

> Sans navigateur, ou pour toute une flotte : écrire soi-même `/etc/arrmada/reglages.conf` (une ligne `NOM=valeur` ; pour les torrents, `TELECHARGEMENTS=true`, `VPN_USER=`, `VPN_PASSWORD=`) avant de lancer : l'assistant ne se montre que sur une machine neuve sans ce fichier. `ARRMADA_ASSISTANT=non` l'interdit, `oui` le force.

#### Installation 100 % automatique

- **Clé USB** (un PC vide, sans Linux) : `ArrMada-USB.iso`, jointe à chaque version, copiée sur une clé avec balenaEtcher (ou Rufus en mode DD). C'est l'installateur officiel de Debian 13, dressé à ne poser aucune question : on choisit sa langue au menu, ⚠️ le disque est effacé (s'il y en a plusieurs, l'installateur demande lequel, il ne tire jamais au sort), réseau par câble obligatoire. Le navire reçoit un nom tiré au sort dans la langue du menu (`blackpearl`, `executor`, `atlantis`… : 4.9), modifiable dans l'assistant. Au redémarrage, l'écran affiche son adresse, par exemple `http://blackpearl.local` : l'assistant attend là. Aucun démarrage automatique depuis la clé : oubliée dans le PC, elle ne réinstalle rien, son menu propose « Démarrer le système déjà installé ». Pour la fabriquer soi-même : `bash usb/fabriquer-cle.sh`.
- **Machine virtuelle prête à importer**, jointe à chaque version : `ArrMada-VM.qcow2` (TrueNAS SCALE, Unraid, Proxmox VE, virt-manager) et `ArrMada-VM.ova` (VMware ESXi, Workstation, VirtualBox). Debian 13 officiel, disque de 64 Go qui ne pèse que ce qu'il contient ; 4 cœurs et 8 Go de mémoire conseillés, réseau en mode pont (en NAT, la maison ne la verrait pas). Au premier démarrage, elle tire au sort son nom de navire (4.9), agrandit son disque à la taille donnée à l'import, télécharge ArrMada et affiche sur sa console l'adresse de l'assistant. Aucun mot de passe système : tout se fait par le web, comme un vrai navire de croisière. Pour les fabriquer soi-même : `bash vm/fabriquer-images.sh`.
- **Proxmox VE** : dans le shell de l'hôte, `bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"` crée la machine virtuelle (Debian 13 vérifiée, UEFI, Secure Boot ; nom de navire tiré au sort, à changer en réglages avancés), la démarre et affiche l'adresse de l'assistant. Une VM plutôt qu'un conteneur LXC : Podman sans root, le pare-feu et Tailscale y demanderaient des privilèges qui annulent l'isolation.
- **Machine virtuelle créée par vos soins** : l'installation reconnaît l'hyperviseur et ajoute toute seule ses outils invités (agent QEMU, VMware, VirtualBox, Hyper-V) : l'hôte voit l'adresse et éteint la machine proprement. Sous Proxmox, cocher aussi VM > Options > QEMU Guest Agent.
- **cloud-init** (toute machine virtuelle) : `cloud-init/arrmada.yaml` du dépôt, rempli (nom, fuseau, VPN, famille, clés Tailscale et SSH) et donné comme *user data* à une image *cloud* de Debian 13, installe tout au premier démarrage, sans assistant (suivi : `journalctl -fu arrmada-premier-demarrage`). ⚠️ Il contient des mots de passe.

Compter 20 à 40 minutes la première fois : le script installe tout, relie les services, puis **se teste lui-même** (annexe B) et affiche les adresses, l'identifiant `admin` et le mot de passe commun. **Il peut être relancé autant de fois qu'on veut** : il vérifie et corrige, et ne relance que les applis dont quelque chose a changé (réglages, page, nouvelle version) : les autres restent disponibles. `ARRMADA_REDEMARRER=oui` relance tout.

### 3.4 Après l'installation (une seule fois)

1. **Garder une adresse qui ne change jamais** (3.5).
2. **Régler l'annuaire (DNS) dans la box**, si elle le permet (3.6) : toute la maison passe en mode normal.
3. **Créer les comptes de la famille** (4.8).
4. **Recevoir les alertes** : installer l'appli ntfy et s'abonner au sujet rappelé sur la page Réglages, rubrique 🔔 Alertes (5.5).
5. **Tailscale** : ajouter le serveur comme DNS dans la console Tailscale (3.7).
6. **Fermer les inscriptions d'Invidious** une fois les comptes créés : page Réglages, rubrique *Famille*.

### 3.5 Une adresse qui ne change jamais : fixe, ou réservée dans la box

Un navire qui change de mouillage à chaque marée, plus personne ne le retrouve. La box prête au serveur une adresse, mais peut lui en donner **une autre** après une coupure ou un changement de box. Or le navire est aussi l'**annuaire (DNS)** de la maison : les services, la box (3.6) et les applis des téléviseurs ne le trouveraient plus. Deux façons de jeter l'ancre.

**Adresse fixe, posée par ArrMada (conseillé).** Dans l'assistant ou sur la page Réglages (rubrique 📍 **Réseau**), choisir **Fixe** : ArrMada propose une adresse du même réseau, en haut de la plage (…240), là où les box n'en distribuent presque jamais, et libre au moment du choix. On peut en taper une autre ; une adresse prise est refusée. La nouvelle répond dès la fin du script, l'ancienne reste active jusqu'au prochain redémarrage (ni la session SSH ni la page ouverte ne sont coupées). Si le DNS de la box ou d'appareils pointait déjà sur l'ancienne, le changer ensuite : mieux vaut donc choisir l'adresse fixe **dès l'assistant**. Le réglage est écrit là où le système l'attend (NetworkManager, netplan, `interfaces` ou systemd-networkd), avec une copie des fichiers d'origine dans `/etc/arrmada/reseau-avant/` ; revenir à **Donnée par la box** remet tout comme avant. En root : `arrmada-adresse etat`, `arrmada-adresse fixe 192.168.1.240`, `arrmada-adresse dhcp`. Une adresse déjà fixée à la main n'est jamais touchée.

**Ou réserver l'adresse dans la box.** Le message d'accueil du serveur (écran ou SSH) affiche son **adresse IP** et son **adresse MAC**. Les ajouter dans la box (« bail statique », « réservation d'adresse », tableau du 3.6), puis taper en root `ip-reservee` : l'avertissement jaune devient un ✓ vert.

**Filet de sécurité.** Si l'adresse change quand même (rien de réglé, box remplacée), le serveur s'en aperçoit tout seul en 5 à 10 minutes et se remet à jour avec la nouvelle (`arrmada-adresse-veille`) : Pi-hole, les adresses des services et l'accès à distance suivent. Les appareils qui avaient noté l'ancienne adresse comme DNS, eux, sont à corriger à la main : d'où l'intérêt d'une adresse qui ne bouge pas.

Tant que l'adresse vient de la box, l'assistant et la rubrique Réseau le rappellent, avec un bouton **📌 Passer en adresse fixe** ; **J'ai compris, ne plus afficher** le fait taire pour de bon. Si l'adresse change malgré tout, le message d'accueil l'affiche en rouge : relancer le script, il remet tout à jour.

### 3.6 Réglages selon votre box (Free, Orange, SFR, Bouygues)

Deux réglages de la box comptent : **réserver l'adresse du serveur** (3.5, sauf adresse fixe) et **donner le serveur comme annuaire (DNS)** à tous les appareils, pour que toute la maison soit en mode normal (manuel de l'équipage, 1).

Tableau : Box des principaux opérateurs (novembre 2026)

| Box | Aide officielle (les menus changent souvent) | Mots à chercher | DNS modifiable ? | TV dans Jellyfin ? |
|---|---|---|---|---|
| **Freebox** (Free) | [assistance.free.fr](https://assistance.free.fr/) | « baux statiques », « DNS » | **Oui** | **Oui** |
| **Livebox** (Orange) | [assistance.orange.fr](https://assistance.orange.fr/) | « adresse IP fixe », « bail DHCP statique » | Non | Non |
| **Box SFR** | [assistance.sfr.fr](https://assistance.sfr.fr/) | « adresse IP fixe », « DHCP » | Non | Non |
| **Bbox** (Bouygues) | [assistance.bouyguestelecom.fr](https://www.assistance.bouyguestelecom.fr/) | « adresse IP fixe », « DHCP » | Non | Non |

**Avec une Freebox**, tout est prévu : régler le DNS sur l'adresse du serveur, en IPv4 **et** en IPv6 (sinon certains appareils contournent le serveur et les pubs reviennent).

**Avec une autre box**, les appareils restent en **mode de secours** et tout fonctionne depuis l'accueil. Pour aller plus loin, deux solutions de bricoleur :

- **régler le DNS appareil par appareil** sur `192.168.1.X` : Windows ([aide de Microsoft](https://support.microsoft.com/fr-fr/windows/paramètres-et-tâches-réseau-essentiels-dans-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9)), Mac ([aide d'Apple](https://support.apple.com/fr-fr/guide/mac-help/mh14127/mac)), iPhone (*Réglages → Wi-Fi →* (i) *→ Configurer le DNS → Manuel*) ; sur Android, il faut aussi fixer l'adresse du téléphone. ⚠️ Sur un **portable**, ce réglage le suit partout : hors de la maison, plus aucun site ne s'ouvrirait, jusqu'à le remettre en « automatique ». Dans le doute, le mode de secours marche très bien ;
- **ajouter son propre routeur Wi-Fi** derrière la box : la plupart laissent choisir le DNS qu'ils distribuent.

### 3.7 Tailscale : la clé permanente

Tailscale est le chemin secret du capitaine : rejoindre le serveur depuis n'importe où, sans rien ouvrir sur Internet. Les clés ordinaires expirent au bout de 90 jours ; la **clé permanente** n'expire jamais, sert pour tous les serveurs, et le serveur qu'elle fait entrer ne se déconnecte plus.

**La créer (une fois, dix minutes, dans la console https://login.tailscale.com/admin)** :

1. **Access controls** → **JSON editor** : ajouter ces lignes juste après la première accolade `{`, puis **Save** :

```json
"tagOwners":     { "tag:arrmada": ["autogroup:admin"] },
"autoApprovers": { "routes": { "192.168.0.0/16": ["tag:arrmada"], "10.0.0.0/8": ["tag:arrmada"], "172.16.0.0/12": ["tag:arrmada"] } },
```

   puis, dans le bloc `"ssh": [ … ]` déjà présent, ajouter cette règle (suivie d'une virgule s'il y en a d'autres après) :

```json
{ "action": "accept", "src": ["autogroup:member"], "dst": ["tag:arrmada"], "users": ["root", "autogroup:nonroot"] }
```

2. **Settings** → **Trust credentials** → **Generate** : cocher **Auth Keys** en écriture, choisir l'étiquette `tag:arrmada`, générer.
3. Copier le secret (`tskey-client-…`, affiché une seule fois) dans la page **Réglages**, rubrique 🛰️ **Accès à distance**, puis **Appliquer**.

Le serveur apparaît alors avec l'étiquette `tag:arrmada` et « Expiry disabled ». Reste à le donner comme DNS dans la console (*DNS → Nameservers → Custom* : son adresse, limitée au domaine `jollyrogerNN.home`) ; un serveur réinstallé : supprimer l'ancienne machine du même nom. Une clé perdue ne déconnecte personne : en créer une nouvelle pour les prochaines installations.

**Partager son stockage avec un second ArrMada.** À quoi ça sert : un ArrMada installé ailleurs (chez un proche, sur un serveur loué) enregistre ses films sur le stockage d'ici, à travers Tailscale, au lieu de payer du stockage en ligne ou d'acheter un disque. Avec un seul ArrMada, rien à faire. Les deux navires sont reliés au même compte Tailscale. Ici : rubrique 🛰️ **Accès à distance**, **Partager le stockage de cette instance**, avec l'adresse IP de l'appareil de stockage, un NAS le plus souvent (les disques montés dans le serveur ne sont pas partagés ; route approuvée d'office avec la clé permanente). Sur le NAS, un **dossier à part** et un compte qui peut y écrire ; sur l'autre navire, ce dossier en **dossier d'appoint** (4.11), puis **🧪 Tester**. Seuls passent les ports de partage (SMB, NFS v4, SFTP), vers les seules adresses prêtées, depuis Tailscale. **Un dossier par navire** : deux Radarr qui rangent les mêmes films se contrediraient ; pour voir les films de l'autre, les mettre en **collection** (lecture seule). Le débit est celui de l'envoi de la box : la fibre suffit largement, l'ADSL non.

## 4. Configuration et réglages supplémentaires

**Le plus simple : la page Réglages** (4.10), qui relance le script toute seule. Chaque option y a son aide ; ce chapitre explique ce qui demande plus qu'une ligne. Les noms en `MAJUSCULES` sont ceux de la section **CONFIG** du script et de `/etc/arrmada/reglages.conf`.

### 4.1 Réseau et accès

Rien à régler d'ordinaire : le script détecte le réseau et choisit les adresses. `SSO_DOMAIN` (défaut `<nom de la machine>.home`) donne la fin des adresses des services ; `ADMIN_PASSWORD`, renseigné, change le mot de passe `admin` partout (5.4).

**Pourquoi deux sortes d'adresses ?** Le serveur s'annonce seul sur le réseau sous son nom, `jollyrogerNN.local` : ça marche partout sans réglage, mais avec un seul nom par machine. Chaque service a donc en plus sa propre adresse en `.home` (`jellyfin.jollyrogerNN.home`), que seul l'annuaire du serveur connaît.

![À gauche, le navire crie son nom sur le quai : aucun réglage, mais un seul nom. À droite, l'annuaire du port donne l'adresse de chaque service : il faut que l'appareil le consulte (DNS), et chaque service a alors sa propre adresse.](ArrMada_Documentation_images/local-home.svg ".local ou .home")

Tableau : Adresses en .local et en .home

| | `jollyrogerNN.local` | `<service>.jollyrogerNN.home` |
|---|---|---|
| Ce que c'est | le **serveur** lui-même | **un service** à bord |
| Exemples | l'accueil, `\\jollyrogerNN.local\Livres`, `ssh root@jollyrogerNN.local` | `http://jellyfin.jollyrogerNN.home` |
| Réglage nécessaire | **aucun** | l'appareil doit utiliser le serveur comme DNS |
| Connexion unique | non | **oui** |

En cas de doute, `http://jollyrogerNN.local` : l'accueil s'occupe du reste.

### 4.2 Pare-feu par appareil — commande `appareils`

Le serveur n'ouvre ses portes qu'aux appareils **autorisés**. Les nouveaux venus sont triés chaque minute d'après leur fabricant : un téléphone ou un PC est autorisé, un objet connecté (TV, prise, caméra) n'a droit qu'à l'annuaire, un fabricant inconnu est marqué « À vérifier ». Pour corriger : la page **Appareils** (http://appareils.jollyrogerNN.home), un bouton Autorisé / Bloqué par appareil. Les inconnus ont accès en attendant : un bandeau les rappelle en tête, et **✅ Ils sont tous à moi** les confirme d'un clic. Adresses et fabricants restent cachés derrière **🔎 Détails techniques** ; les appareils absents depuis plus d'une semaine sont rangés, repliés, en bas (💤), et ceux absents depuis un mois s'effacent seuls de la liste (réglage *Appareils absents*, rubrique 📍 Réseau : une semaine, un mois, trois mois ou jamais) ; s'ils reviennent, ils sont triés comme des nouveaux. Ceux bloqués à la main restent bloqués.

![La page Appareils : filtres en haut, un bouton Autorisé / Bloqué par appareil. « À vérifier » = fabricant inconnu, à trancher à la main.](ArrMada_Documentation_images/appareils.png "La page Appareils (pare-feu par appareil)")

En root : `appareils` (la liste), `appareils autoriser 192.168.1.50 "PC salon"`, `appareils bloquer 192.168.1.60`.

### 4.3 Qualité et langue des téléchargements

**Films et séries** : en **français**, dans une qualité qui suit la **taille du disque** (4.5) : 720p léger sur les plus petits, 720p sous 2 To, jusqu'en 1080p au-delà. Plus le disque est petit, plus les fichiers sont légers, pour garder **beaucoup de films**. Jamais de 4K ni de version filmée au cinéma.

Tableau : Réglages de qualité (rubrique *Films et séries*)

| Variable | Défaut | Effet |
|---|---|---|
| `QUALITY_ALLOW_1080P` | `auto` | `auto` : selon la taille du disque. `leger` : 720p HDLight ou x265 (~1 à 2,5 Go par film), qualité DVD à défaut. `false` : 720p (~1,5 à 4 Go). `true` : jusqu'en 1080p (~4 à 10 Go). `sd` : qualité DVD (~1 Go) |
| `QUALITE_SECOURS_1080P` | `true` | Mieux vaut un gros fichier que pas de film : le 1080p est pris en **dernier recours** quand la qualité choisie est introuvable, puis remplacé une fois si elle sort |
| `TAILLE_FICHIERS` | `auto` | Tailles maximales dans Radarr et Sonarr : en Mini (ou 720p léger), ~2,6 Go pour un film de 2 h et ~1 Go l'épisode ; en Économe, ~4,2 Go par film. `non` : tailles d'origine (jusqu'à ~12 Go pour un 720p). Mode Expert |
| `PREFER_HEVC` | `true` | Préfère le HEVC : 40 % plus léger à qualité égale, lu par tous les appareils récents |
| `VF_ONLY` | `true` | Uniquement les versions françaises (VFF de préférence) ; jamais de VOSTFR |
| `DEUX_LANGUES` | `auto` | À qualité égale, préfère les versions à deux bandes son : dès qu'un membre écoute la VO ou une autre langue (`auto`, 4.8), toujours (`true`) ou jamais (`false`) |
| `SERIES_VO_SECOURS` | `true` | Une série sans aucun épisode en VF au bout de 21 jours (`SERIES_VO_JOURS`) passe en VO sous-titrée (profil « ArrMada VO ») ; la VF la remplace d'elle-même à sa sortie |

![Radarr, Paramètres → Profils : le profil « ArrMada VF » (720p ; 1080p en plus si activé, ou en dernier recours).](ArrMada_Documentation_images/radarr-profils.png "Radarr : profil de qualité « ArrMada VF »")

**Musique** : les artistes suivis arrivent en **qualité CD** (FLAC, ~350 Mo l'album ; MP3 en Mini), les autres en **MP3 de bonne qualité** (~100 Mo) : `MUSIQUE_QUALITE_SUIVIS`, `MUSIQUE_QUALITE_AUTRES`.

### 4.4 Films et séries automatiques

**Les films à succès** (liste « populaires » de TMDb, bien notés et très votés) arrivent seuls dès leur sortie en VOD ou Blu-ray (`BLOCKBUSTERS_ENABLED`). Votes et note minimum suivent la taille du disque (4.5) : 8000 votes et 7,3/10 sur le plus petit, 1000 et 5,5 sur le plus grand, plus la liste « IMDb Popular » à partir du palier Généreux (4 To). Quand la place manque (seuil du ménage atteint, ou films à leur quota), la liste se met en pause, et repart seule quand la place revient. Un film supprimé par le ménage ne revient jamais.

**Les séries à succès** sont **préparées mais pas activées** (`SERIES_POPULAIRES`) : une série pèse vite 10 à 40 Go. Cochées, elles font chercher chaque matin les **nouvelles** séries (moins de 3 ans) très regardées et bien notées (note 7,5, popularité 90), deux par semaine au plus, **première saison seulement** : si la famille accroche, elle demande la suite dans Seerr.

Elles ont droit à une part du disque, 20 % par défaut (`SERIES_POPULAIRES_PLACE`), et à leur propre ménage toutes les deux heures : une série que **personne n'a commencée** au bout de 30 jours repart ; au-delà du plafond, les **moins regardées** partent, jusqu'à 90 % du plafond. Jamais une série regardée ces 14 derniers jours, arrivée depuis moins d'une semaine, ou **demandée** (Seerr, ajout à la main). Pour en garder une : retirer son étiquette `serie-auto` dans Sonarr. État, en `user` : `python3 /srv/containers/scripts/series-menage.py etat`.

> Vous restez responsable de ce que vous téléchargez : selon le pays, télécharger des œuvres protégées sans autorisation est illégal.

### 4.5 Ménage automatique du disque

#### La taille du disque règle tout

Le script mesure les disques des médias et en déduit un **palier**, sur *Automatique* par défaut (onglet **🗄️ Stockage**, rubrique **🥧 Quotas du disque**, *Stockage selon la taille du disque*). Ce palier règle d'un coup la qualité (4.3), les films à succès (4.4), le ménage et les quotas ci-dessous, et aussi le partage des trackers privés (*Politique de partage*, 4.13, mêmes paliers). Sur un petit disque, des fichiers plus légers et des films à succès **moins nombreux mais mieux notés**, pour garder un choix aussi vaste que possible ; sur un grand, de la belle image et beaucoup plus de titres. Tout réglage changé à la main l'emporte ; « remettre par défaut » le rend au palier.

Tableau : Les paliers selon la taille des disques

| Palier | Disques | Qualité | Films à succès (votes, note) | Ménage (seuil, intensité) |
|---|---|---|---|---|
| Mini | moins de 450 Go | 720p léger (~1,4 Go par film), DVD à défaut | 8000 votes, 7,3/10 | 80 %, ferme |
| Économe | 450 Go à 2 To | 720p | 5000 votes, 7/10 | 85 %, ferme |
| Normal | 2 à 4 To | jusqu'en 1080p | 3000 votes, 6,5/10 | 85 %, normale |
| Généreux | 4 à 8 To | jusqu'en 1080p | 2000 votes, 6/10, + IMDb Popular | 88 %, douce |
| Archive | 8 To et plus | jusqu'en 1080p | 1000 votes, 5,5/10, + IMDb Popular | 90 %, douce |

Tailles « du commerce » : un disque vendu 4 To (~3,9 To une fois formaté) compte bien comme 4 To. **Mini** pense aux vieux portables et petits SSD (120 à 450 Go), où un seul film pèse vite 2 % du disque : marge plus large, catalogue libre limité à 10 % du disque, et ni gros fichiers ni bouillie : du **720p léger** (HDLight ou x265, la HD dans la place d'un DVD), la qualité DVD seulement à défaut, et la musique des artistes suivis en MP3 320 (trois fois moins que le FLAC, sans différence sur des enceintes de portable). Un navire qui tient dans un sac à dos, mais un navire quand même.

#### Le ménage

Toutes les deux heures, quand le disque dépasse le **seuil** du palier, le serveur fait de la place jusqu'à repasser sous la **cible** (5 à 10 points plus bas), dans cet ordre : les **nanars** jamais regardés (films mal notés), puis les films **jamais regardés depuis longtemps**, puis les **moins regardés**. S'il reste plein au-delà de 95 %, une alerte part (5.5). Les films très bien notés reçoivent l'étiquette **classique** dans Radarr et ne sont **jamais** supprimés ; on peut la poser à la main sur un film à garder (elle protège aussi une série dans Sonarr, un artiste dans Lidarr).

Tableau : Intensités du ménage (selon le palier, ou réglée à la main)

| Intensité | Films jamais vus partis au bout de | Nanars : note sous | … au bout de | Suppressions au plus par passage | Jamais un film de moins de |
|---|---|---|---|---|---|
| Ferme | 60 jours | 6/10 | 14 jours | 10 | 21 jours |
| Normale | 90 jours | 5,5/10 | 21 jours | 5 | 30 jours |
| Douce | 240 jours | 5/10 | 45 jours | 3 | 60 jours |

Chaque ménage (place, jamais regardés, nanars) a son interrupteur, rubrique **🧹 Ménage du disque**. Le ménage ne passe que par Radarr, Sonarr et Lidarr : il ne supprime **que ce qu'ils gèrent**, jamais un fichier posé à côté ni la collection d'un NAS. Les séries automatiques ont leur propre ménage (4.4).

**Supprimer, c'est vraiment libérer.** Un film téléchargé existe deux fois sous le même nom (lien physique) : dans la bibliothèque et dans les téléchargements, d'où il partage. Le ménage le retire donc **avec son torrent** ; tant que ce torrent doit encore partager (tracker privé), il garde le film et passe au suivant, puisque le supprimer ne libérerait rien.

**Les copies orphelines.** À chaque passage, le navire cherche ce qui occupe les téléchargements **sans être dans la bibliothèque** (film retiré, import bloqué, fichier qu'aucun torrent ne tient plus). Il essaie d'abord de le **remettre dans la bibliothèque**, sinon il le retire, jamais avant la fin d'un partage obligatoire ni une copie de la réserve d'archive (4.13).

**Les fichiers illisibles.** Chaque film, épisode et morceau est lu une fois, puis de nouveau s'il change : un fichier vide, coupé ou à l'en-tête cassé deux passages de suite est retiré par son appli, qui en cherche une autre version. Le bilan des deux s'affiche dans la case **Maintenant** du ménage.

**Tout sur le NAS** (4.11) : le ménage compare la place des médias à la **place accordée** à ArrMada sur le NAS (le NAS garde aussi les photos de la famille) ; sans place accordée, il ne supprime rien pour faire de la place.

> **Voir avant de supprimer** : bouton **🔍 Aperçu** en haut de la rubrique 🧹 Ménage du disque : la liste de ce qui partirait, la place gagnée, et le remplissage face aux seuils. **Lancer le ménage** le fait pour de vrai, après confirmation. Le **mode essai** rend tous les passages automatiques « à blanc ».

#### Les quotas : une part du disque par sorte

Chaque sorte de média a **son quota**, réglé par un **curseur** (rubrique **🥧 Quotas du disque**). Les quatre curseurs sont **liés** (en monter un reprend la place aux autres), avec l'équivalent en Go et une **estimation de ce qui y tient** selon la qualité en vigueur (« ≈ 169 Go · ~120 films »). **↺ Valeurs conseillées** remet ceux du palier. Au palier Normal, en % du disque : films 35 %, séries 35 % (une série complète pèse vite 40 à 60 Go), musique 13 %, livres 2 %. Le total égale toujours le **seuil du ménage** du palier (ici 85 %) : sur un autre palier, films et séries se partagent ce qui reste ; au-dessus du seuil, c'est la marge. Sur un petit disque, musique et livres gardent un minimum (au plus 20 % et 4 % du disque) ; sur un très grand, ils sont plafonnés (1,5 To et 150 Go). Réglage avancé : quotas en Go, chacun seul.

Les quotas sont **souples** : rien n'est bloqué tant que le disque a de la place. Ils servent à deux moments :

- **À 90 % de son quota**, ce qui n'est pas encore téléchargé arrive en **qualité réduite** (films et séries en qualité DVD, profil « ArrMada Économe » ; musique en MP3), jusqu'à redescendre sous 75 %. Rien de déjà téléchargé n'est remplacé.
- **Disque au-delà du seuil**, le ménage retire d'abord dans les sortes qui **dépassent leur quota** : **séries** jamais commencées, puis saisons entièrement vues depuis plus d'un mois (jamais la saison en cours) ; **albums** jamais écoutés, arrivés depuis plus de 90 jours (jamais ceux des artistes suivis) ; **films** selon les règles ci-dessus ; **livres** jamais (un millier tient dans 1 à 3 Go). Ce qui est retiré n'est plus surveillé, et ne revient donc pas seul. Disque critique : les films repassent au ménage habituel, quel que soit leur quota.

En haut de la rubrique, un tableau montre la place de chaque sorte face à son quota. En `user` : `python3 /srv/containers/scripts/quotas.py etat`.

**Quand la place revient, tout repart seul** : la qualité normale, la liste des films à succès (4.4), les découvertes musicales, les torrents gratuits (4.13). Rien ne reste coupé une fois le disque redescendu.

### 4.6 Torrents : partage et ménage

Un torrent ne fait pas que télécharger : il **partage** aussi ce qu'il a reçu. ArrMada suit la règle de politesse la plus répandue : **téléchargement** par le VPN (le film est aussitôt rangé dans la bibliothèque, sans prendre deux fois la place), **partage** jusqu'à avoir rendu autant que reçu (ratio 1) **ou 7 jours**, puis **retrait**. Les **trackers privés** ont des règles plus généreuses (4.13).

**Combien à la fois ?** Selon la ligne, mesurée chaque semaine : de 2 téléchargements sous 30 Mb/s à 8 sur la fibre. Les torrents **au point mort** (sans source, ou finis que personne ne réclame) ne comptent pas. Une limite changée à la main dans qBittorrent est ensuite respectée.

**Qui passe devant ?** Les films et séries **demandés** (Seerr, ou ajoutés à la main) démarrent tout de suite ; les téléchargements **automatiques** (films et séries à succès, découvertes, livres de Bindery) se rangent en fin de file. À la main : clic droit → *Priorité de file d'attente → Mettre en haut*. Les torrents ajoutés à la main dans qBittorrent ne sont jamais retirés automatiquement.

### 4.7 Musique, profils, divers

Tableau : Réglages musique, profils et divers

| Variable | Défaut | Effet |
|---|---|---|
| `LIDARR_ARTISTS` | *(vide)* | Artistes suivis, discographie complète (séparés par `\|`) |
| `BINDERY_AUTEURS` | 14 auteurs (manuel de l'équipage, 7) | Auteurs suivis : toute l'œuvre des contemporains, les œuvres d'au moins 40 éditions pour les grands classiques. Un auteur retiré dans Bindery n'est pas remis |
| `DECOUVERTES`, `DECOUVERTES_PAR_SEMAINE` | `true`, `2` | Artistes découverts par personne et par semaine (manuel de l'équipage, 6) |
| `AUDIOMUSE` | `auto` | Analyse sonore de la musique : installée avec AVX2, 4 cœurs et 12 Go de mémoire |
| `FILMS_PAR_GENRE` | `true` | Films rangés par genre, sous leur titre français (`films/Animation/Coco (2017)/`). Animation, Documentaires, Horreur, Science-fiction, Western ou Guerre l'emportent, sinon le premier genre de TMDb. Un film rangé ne bouge plus (dépannage, 6) |
| `NAVIDROME_RADIOS`, `INVIDIOUS_CHANNELS` | 13 radios, 8 chaînes | Radios (`Nom\|flux\|site\|logo`) et chaînes YouTube suivies |
| `LANGUE` | `fr` | Langue des films, séries et applis (ci-dessous) |
| `PLEX`, `AIRSONIC` | `non` | Lecteurs en renfort (ci-dessous) |
| `TV_FREEBOX`, `TV_INTERNET` | `auto` | TV en direct dans Jellyfin : par la Freebox si elle est détectée, sinon par Internet (ci-dessous) |
| `BOUTON_ACCUEIL` | `true` | Languette « retour à l'accueil » au bord des pages des applis (manuel de l'équipage, 2), et lien « Accueil ArrMada » dans le menu de Jellyfin |
| `HOMER_LOGO` | `anime` | Logo de l'accueil : `anime`, `fixe`, ou `anime-svg` (plus net, mais gourmand sur un vieux PC ou une télé) |
| `JELLYFIN_PROFILES`, `FAMILLE_MEMBRES` | `famille`, `Profil1:adulte … Profil4:enfant` | Profils Jellyfin sans mot de passe ; comptes personnels (4.8 ; paliers : adulte, grand_ado, ado, enfant, petit ; avatar facultatif en 3e, un dessin de la galerie : `Lea:enfant:licorne`) |
| `ALERTES_NTFY` | vide | Alertes sur les téléphones (5.5) |
| `CAPITAINE_EMAIL`, `SMTP_*` | vide | E-mail du capitaine : « Mot de passe oublié ? » part aussi par e-mail (5.4). Serveur trouvé d'après l'adresse |
| `AUTO_DOWNLOAD` | `true` | Téléchargements automatiques (films et séries à succès, discographies, découvertes, auteurs). `false` = seulement ce qui est demandé |
| `CATALOGUE_LIBRE` | `true` | Œuvres libres de droit chaque nuit (ci-dessous) |
| `TELECHARGEMENTS` | `false` | Téléchargements d'œuvres protégées (exige votre propre abonnement VPN) : VPN, qBittorrent, Prowlarr, Radarr, Sonarr, Lidarr, Bindery, Seerr, Bazarr. `false` : rien de tout cela (leurs données restent sur le disque) |
| `DEMO_MODE` | `true` | Œuvres libres de démonstration (~1,7 Go). Hors démo, ArrMada ne fournit aucune œuvre : vous choisissez ce qui entre à bord, et en êtes responsable (« Le code des pirates ») |
| `LIGHT_MODE` | `auto` | **Version légère** des PC à moins de ~5,5 Go de mémoire : sans Authentik, Le Pont, Invidious ni Uptime Kuma, Byparr au lieu de FlareSolverr. Rien à voir avec la qualité « 720p léger » (4.5) |
| `JELLYFIN_TRANSCODE_RAM` | `auto` | Films convertis à la volée par Jellyfin : morceaux gardés en mémoire vive plutôt que sur le disque (taille selon la mémoire : 1 Go de 6 à 12 Go, 2, 4 puis 8 Go au-delà ; rien sous 6 Go) ; `false` : sur le disque |
| `DEBIT_PRIORITE` | `auto` | Sur une petite connexion, les torrents cèdent la place aux heures de pointe et se rattrapent la nuit |
| `SOURDS_MALENTENDANTS` | `false` | Sous-titres sur chaque film et épisode (Bazarr), adaptés quand ils existent ; compte opensubtitles.com préréglé (`OPENSUBTITLES_*`). Qui les voit d'office : membre par membre dans 👥 Équipage (4.8), sinon `SOURDS_PROFILS_JELLYFIN` (vide = tout le monde) |
| `WHISPER` | `auto` | Sous-titres écrits par le serveur en dernier recours (ci-dessous) |

**Réglé une fois, puis à vous.** Sans variable : Radarr nomme les films en français (`Titre (année) - Bluray-1080p.mkv`), Sonarr range `Série (année)/Saison 01/…`, Lidarr un dossier par album avec sa pochette (sans retoucher les fichiers, ce qui abîmerait le torrent), et Jellyfin joue la piste audio de la langue quand elle existe, sinon la VO. Un choix fait ensuite dans l'appli est gardé.

**Le catalogue libre** (chaque nuit, 2 h 40) : films du domaine public, les plus connus d'abord (WikiFlix : Wikidata, Wikimedia Commons, Internet Archive) dans la bibliothèque « Films libres », albums Creative Commons dans `musique/Libre`, classiques du Projet Gutenberg dans Calibre-Web. Jamais au-delà de 100 Go (`CATALOGUE_LIBRE_GO`) ni de 10 % d'un disque Mini, ni du seuil du ménage moins 10 points : il ne fait jamais supprimer un film de la famille. Une case par sorte (`CATALOGUE_FILMS`, `_MUSIQUE`, `_LIVRES`) : décochée, ce qu'elle avait ajouté est **retiré**. En `user` : `catalogue-libre.py etat`, ou `retirer [films] [musique] [livres]`.

#### Whisper : le serveur qui tend l'oreille

Certains films n'ont **aucun sous-titre**, nulle part. En mode sourds et malentendants, Bazarr fait alors écouter les dialogues à **Whisper** (reconnaissance de la parole), qui écrit le sous-titre lui-même, sur la machine : le son ne sort jamais de la maison, seul le modèle est téléchargé une fois (0,5 à 1,5 Go). **Dernier recours** seulement, quand aucun site n'a rien ; dans la **langue des dialogues** (il ne traduit que vers l'anglais), paroles seules, sans bruits décrits. **Long** : à peu près la durée du film sur 4 cœurs récents, bien plus sur un vieux PC, mais bridé pour qu'un film regardé ne saccade pas. Installé (`auto`) sur une version complète avec AVX2, 4 cœurs et 12 Go (16 avec AudioMuse) ; sinon le bilan dit pourquoi. Modèle (`WHISPER_MODELE`, Expert) : `medium` avec 8 cœurs et 16 Go, sinon `small`.

#### Langue des films, séries et applis : le pavillon de l'équipage

Par défaut, tout est réglé pour un foyer francophone. `LANGUE` (rubrique Modes, ou première question de l'assistant) bascule les préréglages en `en`, `de`, `es`, `it` ou `pt-BR`.

Tableau : Ce que change LANGUE

| Domaine | `fr` *(défaut)* | `de`, `es`, `it`, `pt-BR` | `en` |
|---|---|---|---|
| Films et séries | profil « ArrMada VF » : VF préférée (ou obligatoire, `VF_ONLY`), VO sous-titrée en secours pour les séries | profil « ArrMada DE » (ES, IT, BR) : version doublée repérée au nom (`GERMAN`, `CASTELLANO`, `ITA`, `DUBLADO`…), VO sous-titrée en secours pour les séries. Pas de `MULTi` (presque toujours français + anglais) | profil « ArrMada » : qualité seule |
| Lecture, sous-titres | français | dans la langue | anglais |
| Interfaces | Jellyfin, Seerr, Radarr, Calibre-Web, qBittorrent… dans la langue | idem, plus Sonarr et Prowlarr | anglais |
| Sélection de départ | radios, chaînes TV, auteurs et classiques francophones | radios et chaînes TV du pays (Deutschlandfunk, Cadena SER, Rai, Antena 1…), auteurs et chaînes YouTube de la sélection anglaise | BBC, NPR, KEXP…, sélection anglaise |
| Sites de recherche | publics français et anglais, trackers privés français | publics anglais et de la langue, trackers privés de la langue | publics anglais |
| Comptes, météo | « famille », `Profil1`…, Paris | `Familie`, `familia`… | « family », météo à choisir |

Les sites des autres langues s'ajoutent à part : *Sites publics dans les autres langues aussi* et, en mode Expert, *Trackers privés des autres langues aussi* (4.13). Le **pays** (régions de Seerr, chaînes de TV) se déduit du fuseau horaire : Belgique, Suisse, Québec, Autriche, Mexique, Portugal… Le Pont, l'assistant et les pages Réglages et Appareils parlent six langues (français, anglais, allemand, espagnol, italien, portugais du Brésil) : celle du navigateur au départ, puis celle choisie en haut de la page ; l'accueil classique suit le navigateur (français, sinon anglais) ; le journal du script reste en français. **À choisir à l'installation** : changer plus tard vaut pour ce qui arrive ensuite ; ce qui est déjà là garde sa langue.

#### La TV en direct par Internet : la vigie sans Freebox

Sans Freebox, Jellyfin reçoit quand même les **grandes chaînes gratuites du pays** (l'équivalent de la TNT), avec logo et programme : France, Belgique, Suisse, Luxembourg, Québec, Canada, Allemagne, Autriche, Espagne, Italie, Brésil, Portugal, Irlande, États-Unis, Australie, Nouvelle-Zélande. La liste est faite à la main : jamais de chaîne payante. Les flux viennent du recensement public **iptv-org**, essayés chaque matin ; ceux des chaînes elles-mêmes (Arte, France 24, ARD, RTVE, Rai…) d'abord. TF1, France 2 ou M6 n'ont pas de flux officiel ouvert : elles ne viennent que par des **rediffusions par des tiers**, moins stables et non autorisées par les chaînes (`TV_INTERNET_TIERS`, Expert ; sans elles, la France garde 6 à 9 chaînes). Avec une Freebox, sa TV reste la meilleure ; `TV_INTERNET=true` ajoute celles d'Internet à côté.

**🦻 Des chaînes sous-titrées (avec une Freebox).** En *mode sourds et malentendants*, ou dès qu'un membre a ses sous-titres « Toujours affichés », chaque chaîne qui a des sous-titres existe en double dans Jellyfin : la normale, et « France 2 **sous-titrée** » (numéro + 100, groupe *TNT sous-titrée*). Ce sont les sous-titres du télétexte, page « sourds et malentendants » d'abord, avec leurs couleurs (blanc : on voit qui parle ; jaune : hors champ ; rouge : bruits ; magenta : musique ; cyan : pensées ; vert : langue étrangère). Ils sont incrustés dans l'image par le relais, car Jellyfin ne garde aucune piste de sous-titres en direct : ça marche sur tous les appareils, au prix d'un peu de calcul pendant qu'on regarde (carte graphique si elle sait faire, sinon moins d'un cœur, en 720p). Case cochée pour un membre après coup : relancer le script (**Appliquer**). Les chaînes reçues par Internet n'ont pas de version sous-titrée.

#### Plex et Airsonic : les corsaires en renfort

Jellyfin et Navidrome restent les lecteurs **conseillés** : libres, sans compte en ligne, réglés dans les moindres détails. Pour une famille habituée à d'autres applis, **Plex** (films, séries) et **Airsonic-Advanced** (musique) peuvent monter à bord (rubrique Famille, ou l'assistant) : `complement` ajoute leur carte sur l'accueil, `remplace` la met à la place de Jellyfin (ou Navidrome), qui passe dans la page Administration. **Remplacer ne veut pas dire débarquer** : Jellyfin et Navidrome restent installés, car Seerr, le ménage, la TV, les découvertes et les tests s'appuient sur eux. Les deux lecteurs lisent les mêmes fichiers, sans rien copier. Ni l'un ni l'autre en version légère. Repasser à `non` retire le conteneur ; ses données restent dans `/srv/containers/plex` ou `airsonic`.

**Plex, le corsaire à lettre de marque** : gratuit mais propriétaire. Il exige un **compte plex.tv** pour chacun (Plex > Paramètres > Utilisateurs > Gérer la maison) ; l'accélération matérielle et la lecture hors de la maison demandent le Plex Pass. Son accès par Internet reste **coupé** (7), et il n'est pas derrière la connexion unique. Première visite **depuis la maison** : **http://plex.jollyrogerNN.home/web**, se connecter, « revendiquer » le serveur (ou code de https://plex.tv/claim puis `arrmada-plex lier claim-XXXX`, root). `arrmada-plex` crée alors les bibliothèques Films, Séries et Films libres, et les dossiers du NAS déjà montés. État : `arrmada-plex etat`.

**Airsonic, le vieux loup de mer** : libre, interface plus classique, podcasts, mêmes applis « Subsonic », mais plus lourd (Java, ~400 Mo). Compte `admin` au mot de passe commun (l'`admin`/`admin` d'origine est supprimé), et un compte par membre de la famille, comme Navidrome. Découvertes, paroles, radios et mix restent l'apanage de Navidrome.

### 4.8 Comptes de la famille

Un seul compte pour toute la famille, c'est la guerre du « Reprendre la lecture ». Le script **prépare** donc un compte personnel par membre, dans Jellyfin (films) et Navidrome (musique). Ils restent **cachés** tant que les parents ne les ont pas activés : rien à décider avant l'installation.

Tableau : Comptes préparés par le script

| Compte | Pensé pour | Limite d'âge conseillée |
|---|---|---|
| Profil1 | un adulte | aucune |
| Profil2 | un adulte | aucune |
| Profil3 | un ado | « -12 ans » |
| Profil4 | un enfant | « tous publics » à « -10 ans » |

**La fenêtre 👥 Équipage (page Réglages, rubrique Famille, bouton « 👥 Gérer l'équipage »).** Elle montre tout le monde : les membres actifs, les profils préparés qui attendent leur matelot, ceux qu'on a désactivés. Un assistant en cinq étapes (qui, son avatar, quel âge, mot de passe, on vérifie) fait tout d'un coup, sans quitter la page :

- **➕ Nouveau membre**, ou **Activer** un profil préparé : prénom (l'identifiant se propose tout seul, `helene-dupre`), adulte, ado ou enfant, puis un mot de passe. L'assistant en invente un facile à dicter (`Ancre-Mouette-42`) si on n'a pas d'idée. À la fin, il affiche l'identifiant et le mot de passe, avec **Copier** : c'est le moment de les noter, ils ne seront plus montrés.
- **🖼️ L'avatar**, le visage du profil dans Jellyfin (sur la télé aussi) et dans Le Pont : un dessin de la galerie, rangé par catégories (animaux, mer et pirates, fantastique, espace et robots, sports, gourmandises, nature, musique et loisirs, têtes rigolotes, métiers : 136 en tout), ou une photo importée, recadrée en carré (glisser pour placer, curseur pour zoomer). Sans choix, un dessin est tiré au sort, toujours le même pour un prénom. Chacun peut ensuite changer le sien dans Le Pont (**Mes préférences → Mon avatar**), ou dans Jellyfin. L'avatar suit dans Authentik (page de connexion, « Mon compte » ; Gravatar n'est plus utilisé, il envoyait sur Internet une empreinte de l'e-mail) et, si Airsonic est installé, sur les comptes de la famille qu'il a créés (sauf si leur mot de passe y a été changé) : recopié dans les 10 minutes. Navidrome et Plex n'affichent pas d'avatar (Navidrome ne connaît que Gravatar, Plex celui du compte plex.tv) : la galerie le rappelle.
- **Un seul identifiant et un seul mot de passe partout** : la page de connexion (Authentik), les films (Jellyfin) et la musique (Navidrome).
- **🌍 Langues** (étape *Langues*), pour ce membre seul :
  - **la bande son** lancée d'office : langue du navire, **version originale** (la langue du tournage de chaque film) ou une langue précise. Si le film ne l'a pas, il joue celle qu'il a ;
  - **les sous-titres** : seulement si besoin (quand l'audio est dans une autre langue), toujours ou jamais, et leur langue. Une langue autre que celle du navire est aussitôt cherchée en plus par Bazarr, s'il est installé (4.3, 4.7) ;
  - **deux bandes son dans les fichiers** : dès qu'un membre écoute la VO ou une autre langue, Radarr et Sonarr préfèrent aussitôt, à qualité égale, les versions à deux bandes son (« MULTi », « DUAL »…) et celles qui annoncent sa langue (`DEUX_LANGUES`, 4.3). La langue du navire passe toujours avant, et ce qui est déjà là n'est pas repris : pour changer un vieux film, le chercher à la main dans Radarr.
- **🦻 Toujours affichés**, à la même étape : pour un membre sourd ou malentendant, ses films s'ouvrent sous-titrés ; le reste de la famille n'est pas concerné. Avec le *mode sourds et malentendants* (rubrique Sous-titres), un sous-titre est en plus cherché pour chaque film ; s'il est coupé, l'assistant propose de l'activer à la fin (puis **Appliquer**).
- **L'âge fait le reste**, en cinq paliers, alignés sur la signalétique du pays du navire (d'après sa langue et son fuseau : un navire en allemand suit la FSK, en anglais la MPA américaine, ou la BBFC avec le fuseau de Londres ou de Dublin). Chaque palier voit les films et séries jusqu'à sa classification, et passe au suivant à l'âge où le pays ouvre la classification suivante ; l'adulte voit tout. Les pages montrent la pastille de chaque palier, aux couleurs du pays (un dessin, pas le logo officiel) :

  Tableau : Paliers d'âge de l'équipage selon le pays

  | Pays (signalétique) | 🧸 Tout-petit | 🧒 Enfant | 🧑‍🎓 Ado | 🎧 Grand ado |
  |---|---|---|---|---|
  | France (Arcom, CNC) | « TP », moins de 10 ans | « -10 », 10 à 11 ans | « -12 », 12 à 15 ans | « -16 », 16 à 17 ans |
  | Allemagne (FSK) | « FSK 0 », moins de 6 ans | « FSK 6 », 6 à 11 ans | « FSK 12 », 12 à 15 ans | « FSK 16 », 16 à 17 ans |
  | Espagne (ICAA) | « TP », moins de 7 ans | « 7 », 7 à 11 ans | « 12 », 12 à 15 ans | « 16 », 16 à 17 ans |
  | Italie (MiC, 2021) | « T », moins de 6 ans | « 6+ », 6 à 13 ans | « 14+ », 14 à 17 ans | — (pas de palier 16) |
  | Brésil (ClassInd) | « L », moins de 10 ans | « 10 », 10 à 11 ans | « 12 », 12 à 15 ans | « 16 », 16 à 17 ans |
  | États-Unis (MPA) | « G », moins de 10 ans | « PG », 10 à 12 ans | « PG-13 », 13 à 16 ans | « R », 17 ans |
  | Royaume-Uni, Irlande (BBFC) | « U », moins de 8 ans | « PG », 8 à 11 ans | « 12 », 12 à 14 ans | « 15 », 15 à 17 ans |

  L'Italie n'a pas de classification 16 ans : le palier « Grand ado » n'y existe pas, un ado de 14 ans y voit les « 14+ » jusqu'à 18 ans. Au Brésil, le « 14 » n'est pas utilisé : l'ado y reste aux « 12 » jusqu'à 16 ans (pour lui ouvrir les « 14 », choisir le palier à la main, sans année de naissance). Les autres pays suivent la signalétique de leur langue (Belgique, Suisse romande et Canada francophone : la française). Tout-petits et enfants ne voient rien de ce qui n'a pas de classification, et leur profil de films n'a pas de mot de passe : ils cliquent sur leur carte, comme les grands.

- **L'année de naissance (facultative)** choisit le palier toute seule, puis le fait évoluer : chaque nuit, celui qui a l'âge passe au palier suivant (âge atteint dans l'année) et le capitaine en est prévenu. Sans année, le palier choisi reste tel quel.
- **⏱️ Temps d'écran**, à la même étape : films et séries par jour (de 30 min à 4 h, ou sans limite), comptés pendant la lecture seulement, de 4 h du matin à 4 h du matin. Le temps écoulé, au choix : **laisser finir** le film ou l'épisode en cours (le suivant ne démarre pas), ou **couper tout de suite**, avec un message à l'écran. La lecture revient le lendemain matin. Sur la carte du membre : le temps du jour, et **➕ 30 min** pour une soirée exceptionnelle. La musique et les livres ne sont pas comptés.
- **Modifier** (prénom, identifiant, âge) et **Mot de passe** pour les membres actifs. **Désactiver** bloque le compte sans rien effacer (ses « Reprendre la lecture » l'attendent) ; **Réactiver** le rouvre avec un nouveau mot de passe ; **Supprimer**, seulement après l'avoir désactivé, efface pour de bon les trois comptes.

Les mots de passe ne passent que par un fichier lisible par root seul, effacé dès sa lecture : ils ne restent nulle part, ni dans les journaux.

**À la main, sans la fenêtre (version 1.10 et avant).** Se connecter à Jellyfin avec le compte `admin` (*Connexion manuelle*), puis *Tableau de bord → Utilisateurs →* le compte :

1. **Le renommer** (onglet *Profil*) : « Hélène », c'est plus chaleureux que « Profil1 ».
2. **Un mot de passe pour les adultes** (onglet *Mot de passe*) : un code à 4 chiffres suffit. Sans lui, n'importe qui peut cliquer sur la carte d'un adulte.
3. **Une limite d'âge pour les enfants** (onglet *Contrôle parental*) : la classification maximale, et cocher *Bloquer les éléments sans classification* pour les films et les séries.
4. **L'activer** (onglet *Profil*) : décocher *Désactiver cet utilisateur*, puis *Enregistrer*. Sa carte apparaît aussitôt.

Le profil partagé **« famille »** reste toujours sans mot de passe ni limite : si les enfants s'en servent seuls, lui appliquer aussi une limite d'âge. Dans Navidrome, rien à faire : chacun se connecte avec le nom de son compte en minuscules, comme identifiant et comme mot de passe (`profil1`…). C'est le nom d'origine : renommer le compte dans Jellyfin ne le change pas dans Navidrome.

Le script ne touche plus jamais à un compte une fois créé : le renommer ou le régler ne casse rien. Pour plus ou moins de comptes, modifier `FAMILLE_MEMBRES`, puis relancer le script. Seule exception, l'avatar d'un profil préparé : le dessin choisi pour lui (bouton 🎲 de l'assistant de premier lancement ou de la page Réglages) est posé, et reposé si on en choisit un autre ; sans choix, un dessin est tiré d'après son nom (les profils qui avaient encore le logo d'ArrMada en reçoivent un aussi).

### 4.9 Changer de pavillon : renommer la machine

Toutes les adresses viennent du nom de la machine. À l'installation (clé USB, machine virtuelle, Proxmox, ou Debian laissé à `debian`), le navire reçoit un nom de la flotte tiré au sort, dans la langue choisie : la version française d'Albator pilote l'Atlantis, la version internationale l'Arcadia. L'assistant le montre dès la première page, avec 🎲 pour en tirer un autre ; on peut aussi choisir un navire dans la liste, ou écrire n'importe quel autre nom (minuscules, chiffres, tirets).

Tableau : Les navires de la flotte

| Nom (français) | Nom (autres langues) | À qui il appartient |
|---|---|---|
| `jollyroger` | `jollyroger` | Peter Pan : le navire du capitaine Crochet |
| `blackpearl` | `blackpearl` | Pirates des Caraïbes : Jack Sparrow |
| `hollandaisvolant` | `flyingdutchman` | Pirates des Caraïbes : Davy Jones |
| `queenannesrevenge` | `queenannesrevenge` | le vrai navire de Barbe Noire (1717), repris dans Pirates des Caraïbes |
| `executor` | `executor` | Star Wars : Dark Vador, Super Destroyer stellaire |
| `devastator` | `devastator` | Star Wars : Dark Vador, Destroyer stellaire |
| `atlantis` | `arcadia` | Albator (Captain Harlock) |
| `belem` | `belem` | trois-mâts français de 1896, il navigue toujours |
| `hermione` | `hermione` | la frégate de La Fayette, réplique qui navigue |

Le **numéro est facultatif** : `blackpearl02` pour un deuxième navire du même nom (chez les grands-parents), affiché « Black Pearl 02 ». Deux écritures : le **nom affiché** prend majuscules et espaces (« Black Pearl 02 ») ; le **nom de la machine** (hostname) s'écrit en minuscules, sans espace ni accent (`blackpearl02`), car il sert aux adresses. Dans l'assistant et la page Réglages, chaque navire porte une petite icône de son thème : pavillon pirate, chapeau de Peter Pan, vaisseau de Dark Vador, Albator, ou trois-mâts pour les navires qui ont vraiment existé.

Pour rebaptiser un navire déjà installé : page **Réglages**, rubrique **Réseau**, **Nom du navire**, puis « Appliquer ». Ou, au terminal :

```
hostnamectl set-hostname blackpearl02
bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh
```

Le script met tout à jour seul. Reste à faire côté équipage : mettre à jour les **favoris** des navigateurs et l'adresse du serveur dans les **applis musique**, et **se reconnecter** une fois. Dans la console Tailscale, supprimer l'ancienne machine si elle y est restée.

### 4.10 Réglages en ligne : la passerelle du capitaine

La page **Réglages** (http://reglages.jollyrogerNN.home, ou les cartes du menu **Administration**) rassemble les options du serveur, sans ouvrir le script.

**Deux modes d'affichage, en haut de la page.** **✨ Automatique** (par défaut) n'affiche que les choix de tous les jours ; les **réglages avancés** (seuils du ménage, parts de la ligne, débit minimal du VPN…) sont choisis par le script selon la machine et la connexion, et leur valeur s'affiche **en gris sous l'option** (« Réglé par le script : au bout de 90 jours »). **🛠️ Expert** affiche tout, avec une étiquette « avancé ». Un réglage avancé changé à la main reste appliqué en mode Automatique, et **tout remettre en automatique** rend la main au script. À ne pas confondre avec la valeur `auto` de certains réglages (`WHISPER`, `LIGHT_MODE`, `TV_INTERNET`…) : elle veut dire « selon la machine », quel que soit le mode d'affichage.

La petite liste en haut à droite passe la page en anglais ; les messages du serveur restent en français.

![La page Réglages en mode Automatique, rubrique « Films et séries » : le sommaire à gauche, une icône par réglage et, en gris sous les options, les valeurs que le navire règle lui-même.](ArrMada_Documentation_images/reglages.png "La page Réglages")

**Quatre vues, quatre onglets**, chacune avec sa carte sur la page Administration :

- **⚙️ Réglages** : Modes (téléchargements, œuvres libres, version légère, démo), Famille, Films et séries, Musique, Livres, Sous-titres, Connexion Internet, Réseau (3.5), Accès à distance (3.7), VPN (4.12) ;
- **🩺 Santé** (carte *Santé du navire*) : un tableau de bord — un bandeau vert, orange ou rouge résume le dernier bilan, les points en panne passent en tête avec un remède, un bouton **⚙️ Régler** qui ouvre la bonne rubrique pour chaque point et un bouton **🔧 Réparer** quand c'est possible (5.5) — et, pour « aucune alerte réglée », un bouton **🔕 Ignorer** (30 minutes, un jour, une ou deux semaines, un mois, ou pour toujours : le capitaine qui aime vivre dangereusement est libre ; **🔔 Signaler à nouveau** le rallume), puis quatre grandes tuiles lisibles par tous (📺 les applis, 🌐 Internet et VPN, 💾 les disques, 🖥️ le serveur), chacune de la couleur de son pire point, et sous **🔍 Le détail** les seize points un par un (avec une jauge pour l'espace et les avertissements mis en sourdine) ; la fiche **⛵ ArrMada** (version, nouveautés, **⬆️ Mettre à jour maintenant**, mise à jour automatique) ; les nouvelles versions qui attendent votre accord et leur bouton **⬆️ Installer** ; les **🧰 gestes à la demande** (*Sauvegarder maintenant* 5.3, *Changer de serveur VPN* 4.12, *Lancer les tests*, *Exporter les réglages* 3.3) ; les rubriques Alertes (5.5) et Entretien (5.2) ; **🔌 Éteindre** et **Redémarrer** (pour rallumer : un appui bref sur le bouton marche ; l'option du BIOS « Restore on AC power loss » le rallume seul après une coupure) ;
- **🗄️ Stockage** : la place de chaque disque, **⏏️ Éjecter** pour les disques USB, et les rubriques Quotas, Ménage (4.5), Plus de place et NAS (4.11) ;
- **🔁 Peer-to-Peer** : Sites de recherche, Trackers privés, Partage et ratio (4.13).

**Mode d'emploi.** Sur grand écran, les rubriques sont dans le sommaire à gauche et une seule s'affiche à la fois ; sur téléphone, elles se déplient l'une sous l'autre. On ouvre une rubrique, on change, puis **Appliquer** : la page relance le script et montre l'avancement (quelques minutes). Les services ne sont coupés que si le changement les touche (VPN, comptes, applis ajoutées ou retirées) : évitez alors la séance de cinéma familiale. Les options sans objet restent cachées ; une valeur changée porte la mention **modifié ici**, que **remettre par défaut** efface. **↺ Valeurs par défaut de cette rubrique**, en bas de chacune, et **↺ Tout remettre par défaut**, tout en bas, montrent d'abord ce qui changera ; la langue, le réseau, le stockage et les mots de passe ne sont jamais remis : on ne coupe pas la branche sur laquelle on est assis.

**Plus besoin d'ouvrir le script.** Seuls y restent les réglages dont une erreur couperait l'accès à la page (nom de la machine, dossiers, réseau, mot de passe admin) et les listes préréglées de radios et de chaînes. La page ne fait que demander : un programme root revérifie chaque demande et refuse tout ce qui sort des clous.

### 4.11 Stockage et partages : le quai de chargement et le port d'attache

Trois façons d'ajouter de la place ou des médias (rubriques **🗄️ Plus de place** et **📚 NAS**) : un **disque USB** ; un **NAS** ; les **dossiers réseau** du bord. Un NAS peut servir de **deux façons très différentes**, à ne pas confondre :

Tableau : Les deux usages d'un NAS

| | Collection du NAS (le coffre) | NAS d'appoint (la soute) |
|---|---|---|
| Réglage | `NAS_FILMS`, `NAS_SERIES`, `NAS_MUSIQUE`, `NAS_LIVRES` | `STOCKAGE_NAS` (et *Tout sur le NAS*) |
| Le serveur peut | seulement lire | lire, ranger et supprimer |
| Agrandit la place ? | non | **oui** |
| Dossier à indiquer | celui de votre collection | un dossier **dédié** et vide |

#### Plus de place sans changer de disque : les cales d'appoint

Le disque est plein ? On lui ajoute un **disque d'appoint** : ArrMada le réunit au disque du serveur en une seule grande cale, et les applis ne voient qu'**un seul dossier**, plus grand.

![Trois disques, une seule cale : les nouveaux fichiers remplissent d'abord le disque n° 1 jusqu'à sa marge, puis le n° 2, puis le n° 3. Les applis ne voient qu'un seul dossier.](ArrMada_Documentation_images/cale-reunie.svg "La cale réunie")

**Ajouter un disque USB** : sur n'importe quel ordinateur, créer un dossier **`ArrMada`** à sa racine (son laissez-passer : un disque sans lui, la clé d'un invité, n'est **jamais** touché), puis le brancher sur le serveur ; la carte *Disques* le montre en quelques secondes. Disque dur ou SSD seulement : les **clés USB sont refusées** (elles s'usent vite, et finissent un jour dans la poche d'un invité avec la moitié des films). Formats : **ext4** (conseillé), exFAT ou NTFS, pas FAT32. Des films déjà dessus ? Les ranger avant dans `ArrMada/films`, `ArrMada/series`, `ArrMada/musique`.

> ⚠️ **Deux règles d'or** : toujours **⏏️ Éjecter** avant de débrancher ; ne jamais réorganiser le dossier `ArrMada` depuis un autre ordinateur (les applis perdraient la trace des fichiers). Débranché, le disque est simplement absent : ses films reviennent quand on le rebranche.

**Les autres disques internes** (de 120 Go et plus) sont pris à chaque passage du script : un disque **vide** est préparé (ext4) et ajouté ; une partition vide, ou portant un dossier `ArrMada`, est ajoutée sans être effacée ; un disque qui **contient autre chose** ou porte le système n'est **jamais** effacé : le bilan donne la commande `arrmada-stockage initialiser /dev/sdX`, qui montre le contenu et demande de taper `EFFACER-sdX`. Pour les ignorer : *Autres disques internes* (Expert).

**Un dossier d'appoint sur un NAS** marche pareil : un dossier **dédié et vide** (`//nas.local/partage/ArrMada`) et un compte du NAS qui peut y écrire (rubrique **📚 NAS** ; un *autre compte* en mode Expert ; inutile en NFS). Le serveur y range et y supprime comme sur ses disques : jamais le dossier de votre collection. Un compte qui ne peut pas écrire est signalé (« ⛔ écriture refusée »).

**Qui se remplit en premier ?** Le disque du serveur, puis les disques ajoutés dans l'ordre d'arrivée, puis le NAS, chacun gardant 30 Go de marge (réglables). En root : `arrmada-stockage` (état), `… ejecter NOM`, `… adopter /dev/sdX1`, `… oublier NOM` (disque qui ne reviendra pas).

#### Les dossiers réseau « Livres », « Bibliothèque » et « Musique »

Dans **Livres**, on glisse des livres depuis un ordinateur : ils rejoignent la bibliothèque seuls (manuel de l'équipage, 7). **Bibliothèque** montre tous les livres du bord, en lecture seule (`admin` et le mot de passe commun). **Musique** montre toute la musique, en lecture seule, avec le compte `famille` / `famille`, qu'utilise le fichier **ArrMada-Musique** pour VLC de la page **📲 Installer sur cet appareil**. Rien d'autre n'est partagé ; `PARTAGE_LIVRES=false` et `PARTAGE_MUSIQUE=false` les arrêtent.

#### La collection du NAS, en lecture seule

Des années de films, de musique ou de livres sur un NAS ? ArrMada les **montre dans ses applis sans jamais les modifier** : films et séries dans Jellyfin, musique dans Navidrome, livres **copiés** dans Calibre-Web (un millier en quatre heures environ). Adresses : SMB (`\\NAS\partage` s'écrit `//NAS/partage`), NFS (`nas:/chemin`) ou SFTP (`sftp://nas/chemin`), avec `NAS_UTILISATEUR` et `NAS_MOT_DE_PASSE`. Rien n'est écrit sur le NAS, le ménage n'y touche pas ; NAS éteint, ses médias disparaissent des applis et reviennent avec lui. Revers : **Radarr et Sonarr ignorent la collection**, et un film du NAS devenu « film à succès » (4.4) peut être téléchargé une seconde fois ; le ménage ne retirera que la copie du serveur.

#### La longue-vue : trouver les partages et essayer un accès

Rubrique **NAS** : **🔎 Chercher les partages du réseau** trouve en une dizaine de secondes NAS, box et ordinateurs qui partagent en SMB ou NFS, chacun avec sa liste **Utiliser pour…** (films, séries, musique, livres, dossier d'appoint). **🧪 Tester**, à côté de chaque dossier, essaie l'accès **avant** d'appliquer (et l'écriture pour l'appoint, avec un dossier d'essai aussitôt effacé), et dit **où ça coince**, avec quoi faire : nom inconnu (mettre l'IP), NAS muet, partage non activé, identifiant ou mot de passe refusé (le NAS ne dit jamais lequel), compte inconnu entré comme invité, droits du dossier, faute dans le chemin (l'essai liste les partages visibles), adresse refusée en NFS, SMB1 seulement, écriture refusée, NAS NFS qui enregistre tout sous un autre compte (l'écriture est essayée sous l'identité des applis). **Droits à donner** : lecture sur les dossiers de la collection ; lecture, écriture et suppression sur le dossier d'appoint. SMB : un compte, ou invité si le NAS l'autorise ; SFTP : toujours un compte ; NFS : pas de compte, mais l'adresse du serveur autorisée, et pour l'appoint un partage **sans mappage** (Synology : Squash = « Aucun mappage » ; TrueNAS : Mapall vide) et un dossier ouvert en écriture. Le NAS éteint, le dossier d'appoint sort du stockage et revient seul, la collection reste dans Jellyfin. En root : `arrmada-nas-sonde chercher`, `arrmada-nas-sonde tester //nas/video/Films [appoint]`, `arrmada-nas etat`.

#### Tout sur le NAS : le navire ne garde que la barre

Un NAS spacieux, un serveur au petit disque ? Indiquer le dossier d'appoint, puis cocher **Tout sur le NAS** : films, séries, musique et vidéos YouTube y partent ; le serveur ne garde que la configuration et les applis, les **livres** (la base Calibre supporte mal un partage réseau) et les **téléchargements en cours** (comptez 100 à 200 Go libres ; le film fini est copié sur le NAS, la copie du serveur part à la fin du partage, 4.6).

- Ce qui est déjà sur le serveur **part seul** en arrière-plan, sans rien couper (une heure pour 300 à 400 Go en filaire), et reprend où il en était s'il est interrompu (`journalctl -fu arrmada-stockage-migration`, root).
- Le ménage se règle sur la **place accordée** à ArrMada (4.5).
- **Revenir en arrière** : décocher ; les médias restent sur le NAS. Ne **jamais** vider l'adresse du NAS d'appoint tant que des médias y sont.

**Pas de bêtises dans les cales voisines.** Le dossier d'appoint doit être vide (ou ne contenir que `films`, `series`, `musique`) à sa première utilisation, sinon il est refusé (« ⛔ pas un dossier dédié ») ; les applis ne voient que lui, la collection est montée à part en lecture seule. Le plus sûr : un compte `arrmada` qui écrit **uniquement** dans le dossier d'appoint et lit seulement la collection (Synology : *Panneau de configuration → Utilisateur → Créer*, puis *Autorisations* du dossier ; QNAP : *Utilisateurs → Créer*, puis *Droits sur les dossiers partagés*).

#### Le dossier « Telechargements » : les jeux et le reste

Ce que la bibliothèque n'affiche pas (jeux, logiciels, formations…) se prend dans le dossier réseau **Telechargements** (`\\jollyrogerNN.local\Telechargements` sous Windows, `smb://jollyrogerNN.local/Telechargements` ailleurs), en lecture seule, avec le compte admin. L'adresse est rappelée sur la page Réglages, rubrique du partage. Copiez sans déplacer : les fichiers restent partagés. Pour vous y retrouver, ouvrez **_Rangé** : les mêmes fichiers classés par catégorie (Films, Séries, Musique, Livres, Jeux, Logiciels…), en raccourcis qui ne prennent pas de place, mis à jour toutes les 15 minutes.

#### Le dossier « Arrivages » : une collection entre en trois clics

Des films ou des séries sur un vieux disque, un ordinateur, une clé ? Avec les téléchargements, le navire ouvre un dossier réseau **Arrivages** (`\\jollyrogerNN.local\Arrivages` sous Windows, `smb://jollyrogerNN.local/Arrivages` sur Mac, compte admin), avec deux sous-dossiers : **Films** et **Series**.

1. **Copier** les films dans `Films` (un fichier ou un dossier par film), les séries dans `Series` (un dossier par série, les épisodes dedans).
2. Page Réglages, rubrique **🎬 Films et séries**, **Faire entrer sa collection** → **🔍 Analyser** : chaque titre est reconnu, avec sa fiche la plus probable et les autres possibles. Les titres **à vérifier** (nom trop court, année absente ou qui ne colle pas) sont en tête : choisir la bonne fiche, ou **Le laisser dans « Arrivages »**. Un film déjà dans la bibliothèque est laissé de côté par défaut ; une série déjà là reçoit les épisodes qui lui manquent.
3. **📥 Faire entrer** : les fiches sont ajoutées à Radarr et Sonarr avec l'étiquette **classique** (protégées du ménage), **sans rien télécharger** ; les fichiers quittent « Arrivages », renommés proprement, puis rangés par genre dans le quart d'heure.

Ce que Radarr ou Sonarr refusent (fichier illisible, copie déjà aussi bonne) reste dans « Arrivages », intact, avec la raison sous la liste. Un nom illisible ? Le renommer `Titre (année)`, puis relancer l'analyse.

#### Reprendre une installation existante : le déménagement sans cartons

Un ancien Radarr, Sonarr, Lidarr ou Jellyfin tournait déjà sur une autre machine ? Page Réglages, rubrique **🎬 Films et séries**, **Reprendre une installation existante** : pour chacun, son **adresse** (`http://192.168.1.20:7878`) et sa **clé API** (survoler le champ pour savoir où la trouver ; laisser vide ce qu'on n'avait pas).

1. **🔌 Tester** : chaque appli répond « ✅ version, nombre de titres » ou dit pourquoi elle boude (adresse injoignable, clé refusée).
2. **🧳 Reprendre** : les films, séries et artistes **suivis** entrent dans les Radarr, Sonarr et Lidarr du navire (ce qui y est déjà est laissé tel quel), **sans rien télécharger**, sauf si la case **Aller chercher tout de suite** est cochée (attention à la place sur le disque).
3. Côté Jellyfin, les comptes sont rapprochés **par leur nom** (accents et majuscules ignorés) et chacun retrouve ses **« vu »**. Un compte sans jumeau ? Le créer dans l'Équipage, puis relancer. Un titre vu mais pas encore là ? Son « vu » attend, et se pose tout seul (vérifié chaque heure) quand le fichier arrive.

Rien n'est effacé ni modifié sur l'ancienne machine ; les clés ne sont pas gardées. Les fichiers eux-mêmes passent par **Arrivages**, juste au-dessus. Les demandes de l'ancien Seerr ne sont pas reprises : ce qu'elles avaient obtenu est déjà dans les listes suivies.

#### Faire entrer sa collection dans la cale (NAS en écriture)

Une collection peut aussi être **renommée, rangée par genre et confiée à Radarr et Sonarr**, une fois pour toutes : de coffre, elle devient une partie de la soute.

> ⚠️ **Avant de larguer les amarres** : une **sauvegarde** d'abord (les anciens noms sont perdus) ; l'étiquette **classique** (étape 3) pour la protéger du ménage ; la **musique** reste en lecture seule (Lidarr reconnaît mal une collection existante).

1. **Ouvrir un dossier d'appoint** `ArrMada` vide **sur le même partage que la collection** (`//nas.local/video/ArrMada` pour `//nas.local/video/Films`) ; attendre qu'il apparaisse sur la carte *Disques*.
2. **Y déplacer la collection depuis le NAS lui-même** (instantané) : `ArrMada/films`, `ArrMada/series`, chaque film dans son dossier `Titre (année)`. Vider `NAS_FILMS` et `NAS_SERIES`.
3. **Radarr** : *Films → Importer → /data/films*, vérifier les titres douteux (remakes, titres courts), profil « ArrMada », étiquette **classique**, sans les dossiers de genre. *Importer*.
4. **Sonarr** : *Série → Importer bibliothèque → /data/series*, même vérification.
5. **Renommer** : *Éditeur de films* (ou *de la série*) → *Tout sélectionner* → *Organiser*, qui montre chaque nouveau nom avant.

Dans le quart d'heure, les films sont rangés par genre ; Jellyfin les retrouve par leur identifiant TMDb, ce qui a été vu le reste (à vérifier sur quelques films). Ensuite, ne plus rien réorganiser à la main.

### 4.12 Le VPN : choisir son pavillon

Avec les téléchargements (`TELECHARGEMENTS`, 4.7), tout sort par un VPN : vus de l'extérieur, ils viennent d'un autre pays, jamais de la maison. Si le VPN tombe, rien ne sort, les téléchargements attendent. Fournisseur et identifiants : rubrique **🔒 VPN des téléchargements**.

![Les téléchargements sortent de la maison par un tunnel chiffré et ressortent à l'étranger, sous le pavillon du VPN. Si le tunnel tombe, rien ne sort.](ArrMada_Documentation_images/vpn-pavillon.svg "Le VPN, pavillon de complaisance")

**Le critère qui compte : la redirection de port**, une porte d'entrée au bout du tunnel pour que les autres puissent partager avec le serveur. Sans elle, les torrents vont plus lentement.

Tableau : Fournisseurs VPN compatibles (novembre 2026)

| Fournisseur | Redirection de port | Pour qui ? |
|---|---|---|
| **Private Internet Access** ⭐ | ✅ automatique | **le choix conseillé** (et par défaut), appareils illimités, petit prix |
| **Proton VPN** ⭐ | ✅ (offre Plus) | le plus protecteur ; l'offre gratuite interdit les torrents |
| PrivateVPN | ✅ automatique | petit budget |
| Surfshark, NordVPN, ExpressVPN | ❌ | fonctionnent, torrents moins efficaces |
| Windscribe, FastestVPN, VPN Unlimited | ❌ ou manuelle | non conseillés ici |

![La rubrique VPN de la page Réglages : le fournisseur conseillé est marqué d'une étoile, chaque champ explique où trouver la bonne valeur ; en gris, les réglages avancés choisis par le script.](ArrMada_Documentation_images/reglages-vpn.png "Réglages : la rubrique VPN")

**Quel identifiant ?** Rarement l'e-mail : les identifiants **OpenVPN** du fournisseur. PIA : l'identifiant `p1234567` et le mot de passe du compte ; Proton : *account.proton.me → VPN → OpenVPN / IKEv2 username* ; NordVPN : *Identifiants de service* ; Surfshark : *Configuration manuelle → Identifiants*. **Pays** en anglais (`Netherlands,Germany`), régions pour PIA (`DE Frankfurt`) ; un pays proche est plus rapide. Identifiants refusés : bandeau « VPN coupé » sur l'accueil, « AUTH_FAILED » dans le bilan.

**Un serveur saturé ?** Toutes les 30 minutes, ArrMada mesure le débit **dans le tunnel**. Sous `VPN_DEBIT_MINI` (25 Mb/s, au plus 30 % de la ligne ; `0` = pas de contrôle) deux fois de suite, le VPN redémarre sur un autre serveur des régions choisies (une minute de coupure), au plus deux essais par passage et 6 par jour ; si rien n'y fait, une alerte part (5.5) : essayer d'autres régions. Au même passage, une **redirection de port** en panne depuis 10 minutes fait redémarrer le VPN (au plus toutes les 2 heures), après avoir remis à jour la liste des serveurs du fournisseur (PIA les rebaptise : « certificate is valid for… » dans le journal de Gluetun). En `user` : `/srv/containers/scripts/vpn-debit.sh mesure` ou `… changer` ; historique dans `/srv/containers/debit/vpn-mesures.txt`.

### 4.13 Les sites de recherche (Prowlarr) : la carte des comptoirs

Prowlarr sait sur quels sites chercher un film, une série, un album ou un livre, et tient sa liste à jour seul : chaque lundi, les nouveaux sites publics sont ajoutés, ceux en panne depuis deux semaines retirés, sauf les **sites toujours gardés** (`PROWLARR_SITES_VOULUS`, d'office `EZTV,LimeTorrents,YTS,Torrent9`). Rubriques **🔎 Sites de recherche**, **🎟️ Trackers privés** et **🔁 Partage et ratio**, dans l'onglet **🔁 Peer-to-Peer** de la page Réglages.

**Le passe-Cloudflare.** Certains sites demandent de prouver qu'on est humain ; un petit navigateur automatique le fait à la place de Prowlarr (`PASSE_CLOUDFLARE`) : **FlareSolverr** passe partout mais occupe ~530 Mo, **Byparr** est 4 fois plus léger et plus rapide mais bute sur quelques sites. `auto` prend Byparr en version légère, FlareSolverr sinon ; si des recherches échouent souvent, essayer l'autre. Un site qui ne passe pas est mis **en attente** (grisé), retenté chaque lundi. Ce contrôle coûte 90 secondes de navigateur à plein régime : les sites qui en ont besoin perdent la **veille** des nouveautés toutes les 15 minutes (profil « ArrMada recherches seulement ») mais restent interrogés à chaque recherche, et la retrouvent après 14 jours sans contrôle (liste : `/srv/containers/scripts/prowlarr-cloudflare.txt`).

**Selon la langue.** Les sites publics suivent la langue du navire : anglais, plus ceux de la langue (4.7). **Sites publics dans les autres langues aussi** ajoute ceux des six langues, et les retire quand on le décoche (sauf les sites toujours gardés). La rubrique liste les sites publics en service avec leur drapeau ; ceux d'une autre langue portent l'étiquette « surtout en allemand », « surtout en italien »… (l'anglais, base de tous, n'en porte pas). Un site grisé est injoignable pour l'instant, et réessayé chaque semaine. À qualité égale, Radarr et Sonarr préfèrent un site public à un tracker privé (priorité 40 contre 25) : un film trouvable ailleurs n'entame pas la marge.

#### Les trackers privés : les comptoirs sur invitation

Un tracker **privé** n'accepte que ses membres : moins de faux fichiers, de meilleures versions (VF, HD, FLAC), des téléchargements rapides. En échange, il faut **partager** et garder un bon **ratio** (envoyé divisé par reçu). Rubrique **🎟️ Trackers privés** : remplir le champ d'un tracker où l'on a un compte, et il rejoint Prowlarr seul. Les champs sont facultatifs et jamais réaffichés. La rubrique montre les trackers internationaux 🌍 et ceux de la langue, plus tout compte déjà renseigné ; en mode Expert, **Trackers privés des autres langues aussi** les montre tous, avec leur drapeau et la même étiquette « surtout en … » : un tracker allemand sert le cinéma allemand, beaucoup moins la VF.

**Inscriptions ouvertes.** Presque tous les trackers privés sont sur invitation, et s'ouvrent parfois quelques jours, sans prévenir. Le navire lit **toutes les 6 heures** la page d'inscription publique de chaque tracker connu (*Signaler les inscriptions ouvertes*, activé d'office) : en tête de la rubrique 🎟️ Trackers privés, ceux qui sont ouverts, avec leur lien, et à côté de chaque tracker une pastille (*inscriptions ouvertes ↗*, *sur invitation*, *état inconnu*). Quand s'ouvre un tracker de votre langue (ou international) où vous n'avez pas encore de compte : une **alerte**, une puce 🎟️ dans **Le Pont** pour le capitaine et une ligne sur l'accueil classique. Les adresses passent par un DNS chiffré (Cloudflare) : les box françaises bloquent certains trackers, C411 compris. La lecture d'une page n'est pas infaillible (un site peut afficher un formulaire puis refuser) : le lien mène à la page, à vous de voir. Et toujours : une invitation ne s'achète ni ne s'échange, c'est le bannissement assuré.

#### Combien de temps un torrent privé partage-t-il ?

Les trackers privés sanctionnent le *hit and run* (télécharger puis disparaître). Partager ne prend **aucune place en plus** tant que le film est dans la bibliothèque : c'est le même fichier sur le disque (lien physique). D'où cette règle, vérifiée toutes les 15 minutes, dans l'ordre :

1. **Partage minimum.** Chaque torrent privé partage au moins le **plus long** des deux : le *Partage minimum* de la politique (14 jours ou plus) et la règle du site (tableau plus bas). Il est **démarré de force** : seul le temps passé à partager compte.
2. **Ensuite, s'il est encore dans la bibliothèque**, il partage **sans fin** quand *Partage au plus* vaut 0 (« sans fin », d'office à partir du palier Normal), ou quand son tracker récompense le temps de partage (C411 et ses **Zen**, trackers à **points de bonus** : réglages *Partage permanent…*, automatiques, même en Mini ou Économe). Sinon, il partage jusqu'au **ratio visé** ou jusqu'à **Partage au plus** jours, le premier atteint.
3. **Sorti de la bibliothèque** (film supprimé, ou remplacé par une meilleure version), sa copie prend de la place : elle reprend la règle 2 sans le « sans fin », sauf si elle entre dans la **réserve d'archive**, puis Radarr, Sonarr, Lidarr ou Bindery la retirent.
4. **Tracker bloqué** (marge épuisée) : tout ce qui vient de lui partage **sans limite**, démarré de force, pour rendre la marge (protection du ratio, plus bas).

**La politique de partage** (rubrique 🔁 Partage et ratio) donne ces valeurs selon la taille des disques : mêmes paliers que la politique de stockage (4.5), sur *Automatique* d'office ; on peut en imposer un. Valeurs retenues et état du partage (torrents, envoyé, reçu, réserve) s'affichent en tête de la rubrique.

Tableau : Les paliers de la politique de partage

| Palier | Disques | Partage minimum | Ratio visé | Au plus | Réserve d'archive |
|---|---|---|---|---|---|
| Mini | moins de 450 Go | 14 jours | 1 | 21 jours | aucune |
| Économe | 450 Go à 2 To | 14 jours | 2 | 30 jours | aucune |
| Normal | 2 à 4 To | 14 jours | 2 | sans fin | 5 % des disques |
| Généreux | 4 à 8 To | 21 jours | 3 | sans fin | 10 % des disques |
| Archive | 8 To et plus | 30 jours | 5 | sans fin | 15 % des disques |

**Sur mesure** (Expert) rend chaque valeur modifiable (un champ vide reprend celle du palier, en grisé). Le bouton **✏️ Régler chaque tracker**, sous le tableau des trackers (il passe en mode Expert), le rend modifiable tracker par tracker (partage minimum, jamais sous la règle du site ; ratio visé ; sans fin *auto/oui/non*) : réglage `TRACKERS_PERSO`, valeurs marquées ✎ ; **↺** remet un tracker aux valeurs communes.

**La réserve d'archive** garde en partage, sans limite, les copies sorties de la bibliothèque, tant qu'elles tiennent dans sa part du disque : d'abord celles des **trackers prioritaires** (Expert, `c411` d'office), puis les **moins partagées par les autres** (là où chaque envoi compte). Elle **cède d'elle-même** quand le disque dépasse le seuil du ménage moins 5 % : jamais un film de la bibliothèque n'est sacrifié pour elle.

**C411 et ses Zen.** C411 verse chaque nuit des **Zen** selon le nombre de torrents seedés, la part de la journée où ils l'ont été, leur taille et le peu de seeders ; sa boutique les échange contre du crédit de téléchargement (1 Zen = 1 Go). Les autres trackers à **points de bonus** (Blutopia, Aither, ShareIsland, HD-Olimpo, MyAnonamouse…) font de même. D'où le partage sans fin de la règle 2. L'achat de crédit reste à faire sur le site : ArrMada ne dépense jamais rien à votre place.

**Partage croisé (cross-seed).** Chaque jour, cross-seed cherche sur vos trackers privés les fichiers que vous avez déjà, et les y partage aussi : de l'envoi en plus, sans rien télécharger ni prendre de place (catégorie `cross-seed`), jamais là où c'est interdit (ShareIsland). C'est le meilleur moyen de gagner des Zen pendant un blocage.

Tableau : Quantité de torrents gratuits, selon la taille des disques

| Palier | Disques | Par jour | Taille de chacun, au plus | Place en tout |
|---|---|---|---|---|
| Mini | moins de 450 Go | 2 | 4 Go | 5 % des disques (5 Go au moins) |
| Économe | 450 Go à 2 To | 3 | 10 Go | 2 % (20 Go au moins) |
| Normal | 2 à 4 To | 4 | 15 Go | 3 % |
| Généreux | 4 à 8 To | 6 | 30 Go | 4 % |
| Archive | 8 à 16 To | 10 | 60 Go | 5 % |
| Intensif | 16 à 32 To | 20 | 60 Go | 6 % |
| Maximum | 32 To et plus | 40 | 60 Go | 7,5 % |
| Turbo | au choix, pendant un freeleech | 100 | 200 Go | 30 % (20 To au plus) |

Réglage **Quantité de torrents gratuits**, sur *Automatique* d'office : il suit la taille des disques, ou la politique de partage si vous en avez imposé une. On peut choisir un autre palier (une vingtaine par jour suffit pour toucher à toutes les catégories de C411), ou *Sur mesure* (Expert) pour fixer le nombre, la taille et la place à la main. Ces nombres sont ceux du navire, pas une limite des trackers : vérifiez les règles de chaque site avant de monter.

**qBittorrent suit le même palier**, et le **Turbo** fait tout sauter. Réglage **Limites de qBittorrent** : *Automatique* (il suit les torrents gratuits, rabaissé sur une petite ligne et, sur une machine de moins de 8 Go de mémoire, pas au-delà de *Normal*), un palier choisi, ou *Sur mesure* (mode Expert). Une limite retouchée dans qBittorrent est gardée tant que le palier ne change pas.

**La nuit**, pendant les heures creuses (rubrique *Connexion Internet*, de 1 h à 8 h d'origine), qBittorrent passe de lui-même aux limites Turbo, puis retrouve au matin celles du jour, retouches comprises. Réglage **Turbo la nuit** : *Automatique* (limites de qBittorrent automatiques, connexion rapide, au moins 8 Go de mémoire), *Toutes les nuits* ou *Jamais*.

**Turbo temporaire** (utile surtout en vacances ou pendant une absence prévue, quand la connexion ne sert guère au trafic habituel) : **Turbo pendant** (3 heures à 1 semaine) ou **Turbo jusqu'au** (une date et une heure, prioritaire sur la durée). Tout est débridé jusque-là, sans changer vos réglages ; à l'échéance, le navire y revient de lui-même. La date de fin est affichée dans **Partage et ratio**. Les torrents gratuits pris entre-temps suivent ensuite la règle de conservation habituelle.

**Chasse à la demande** (`CHASSE_DEMANDE_GO`, *Jamais* d'origine) : le navire prend sur C411 de petits torrents (10 Go au plus) que beaucoup attendent et que peu partagent, pour envoyer davantage et gagner des Zen. Sans freeleech, ils comptent dans le « reçu » : plafond de 5 à 50 Go par jour, et plus rien de nouveau quand le ratio du compte passe sous 4. Comme le Turbo, elle peut s'arrêter seule : **Chasse pendant** (3 heures à 1 semaine, *Sans limite* d'origine) ou **Chasse jusqu'au** (date et heure).

**Priorité aux trackers en freeleech** : quand un tracker privé rend tout gratuit (lu par l'API pour C411 ; pour les autres, reconnu à ses derniers torrents), il passe devant dans les recherches, et s'il y en a plusieurs, tous passent devant. Les autres trackers privés reculent ; en Turbo, ils ne sont plus interrogés que par une recherche à la main (choix *Exclusif* : les publics aussi). Tout est remis à la fin du freeleech, et rien n'est écarté si le tracker en freeleech est bloqué ou en panne.

Tableau : Limites de qBittorrent, selon le palier

| Palier | Téléchargements | Torrents envoyés | Connexions | Personnes servies |
|---|---|---|---|---|
| Mini | 2 | 4 | 150 | 15 |
| Économe | 3 | 6 | 200 | 20 |
| Normal | 5 | 10 | 300 | 40 |
| Généreux | 8 | 15 | 400 | 60 |
| Archive | 8 | 30 | 500 | 80 |
| Intensif | 12 | 60 | 600 | 100 |
| Maximum | 15 | 100 | 800 | 150 |
| Turbo | 40 | 200 | 2000 | 500 |

Le **Turbo** fait sauter les limites et le bridage qui préserve la bande passante aux heures de pointe (rubrique *Connexion Internet*) : la maison n'est plus prioritaire. Choisi pour les torrents gratuits, il garde aussi le flux des nouveautés de C411 à côté des catégories variées. Quand C411 est entièrement gratuit, les accueils (Le Pont et l'accueil classique) et la page Réglages le suggèrent au capitaine, puis préviennent s'il reste actif après le freeleech.

**Torrents gratuits (autobrr).** Les *freeleech* ne comptent pas dans le reçu, mais l'envoi, si. autobrr (carte du menu **Administration**, `admin` et le mot de passe d'administration) les prend dès leur sortie, quand il y a le plus de monde à qui envoyer, dans les limites de leur palier (tableau ci-dessus), rangés à part hors bibliothèque (`downloads/freeleech`) et retirés après leur partage. Il se met en pause quand leur place est pleine ou que le disque approche du seuil du ménage, d'où une liste parfois vide. Réglage **C411 tout gratuit : varier les catégories** : quand tout C411 est gratuit (lu par sa clé API), les torrents du jour viennent des catégories que la bibliothèque ne prend pas (jeux, applications, sport, presse, spectacles, livres audio...), une de chaque avant d'en reprendre une, le plus demandé et le plus populaire d'abord (rien si personne n'en veut) ; le nombre par jour, la taille et la place restent ceux du palier. Personne ne les a vérifiés : ne lancez ni jeu ni application. Réglage **Garder les torrents gratuits** : règle commune du palier, au moins 3 mois, 6 mois ou 1 an, jusqu'à la place pleine (les plus inactifs cèdent alors la place), ou toujours. La rubrique **Partage et ratio** montre la place prise par catégorie (films, jeux, presse…), celle à prévoir pour chaque durée, et nettoie tout ou une seule catégorie (partage minimum toujours respecté). Bouton **📥 Vers Jellyfin** des films, séries, spectacles et émissions : la liste s'ouvre dans « Faire entrer sa collection », rien n'est coché d'avance ; ce qu'on choisit entre dans la bibliothèque sans place en plus, et le torrent reste en partage. Sans le réglage des catégories variées, les torrents gratuits prennent tout ce que le tracker offre, contenu pour adultes compris (jamais dans la bibliothèque, invisible dans les applis) ; réglage **Contenu pour adultes** sur « Écarté partout » pour l'écarter aussi d'ici (catégorie adulte du tracker et noms en XXX). Ce qui est déjà là reste jusqu'à la fin de son partage. En décembre, la page Réglages rappelle le **calendrier de l'Avent** de C411 et de TorrentLeech, s'ils sont dans vos trackers : le cadeau du jour s'ouvre à la main, sur le site ; pour TorrentLeech, le rappel disparaît une fois le cadeau pris, et le réglage « ouvrir le cadeau du jour tout seul » s'en charge pour vous (sur C411, le navire sait beaucoup de choses, mais pas ouvrir une petite porte en carton). **Compte TorrentLeech :** le site n'a pas d'API, le navire lit donc votre page de profil quatre fois par jour (ratio, points, « hit and run ») et l'affiche dans « Partage et ratio ». Rien n'y est changé, sauf l'ouverture du cadeau du jour si vous l'activez ; si le site change sa page, c'est dit, et aucun faux chiffre n'est montré.

**Quand un tracker bloque.** Marge ou ratio épuisé, un tracker peut refuser les téléchargements en laissant le partage continuer ; qBittorrent n'affiche qu'un trompeur « timed out ». ArrMada lit le vrai motif (toutes les 6 heures au plus) et l'affiche dans le bilan (« Marge epuisee : telechargement bloque »). La **Protection du ratio** (automatique) prend alors le relais : ses téléchargements sont **mis en pause** (étiquette `tracker-bloque`), ceux qui n'ont rien reçu **rendus après 12 heures** pour être cherchés ailleurs (un seul gardé, en témoin) ; ses **recherches automatiques sont coupées** (profil « ArrMada ratio en pause », la recherche manuelle reste possible) jusqu'à **24 heures après le déblocage** ; et tout son partage continue sans limite (règle 4). Rien à réparer : le partage rétablit le compte, et le site dit combien il manque.

> ⚠️ **Jamais de faux envoi.** Les logiciels qui annoncent un envoi imaginaire (RatioMaster et consorts) sont interdits partout, et repérés : le tracker recoupe ce que chacun dit avoir envoyé avec ce que les autres disent avoir reçu. Un ratio s'obtient en partageant pour de vrai : c'est tout ce que fait ArrMada.

#### Les trackers pris en charge

En tête de la rubrique 🔁 Partage et ratio, **une tuile par tracker** donne le ratio de ses torrents face au ratio visé, celui du compte quand il est connu, et ce qui a été envoyé et reçu : chaque site compte à part, un ratio global n'aurait pas de sens. La tuile « Autres sources » réunit les torrents marqués privés qui ne viennent d'aucun de vos trackers. Dessous, un tableau montre pour chaque tracker renseigné le partage minimum appliqué, celui qu'exige le site, son ratio minimum et le **ratio de vos torrents** ; un avertissement s'affiche s'il passe sous le minimum du site. Ce ratio-là ne compte que les torrents du navire : le compte, lui, a souvent du crédit en plus (crédit de départ, bonus, Zen changés en boutique). Lire le vrai ratio sur le site et le donner avec **✏️ Indiquer le ratio du compte** : il remplace le calcul dans l'avertissement pendant 30 jours (le temps de le relire), **↺ Effacer** revient au calcul. Ce n'est qu'un affichage : ni le partage ni la protection du ratio n'en dépendent.

**C411 se lit tout seul**, si sa clé API a le droit « Profil (lecture) » (à cocher à la création de la clé, sur c411.org, page Intégrations API, avec « Torznab/RSS » ; le droit d'une clé ne se change plus ensuite). Toutes les 15 minutes, par le VPN (certaines box bloquent c411.org ; l'adresse de secours c411.tw prend le relais si la principale ne répond pas), le navire lit le compte : vrai ratio (crédit compris), Zen à dépenser et gagnés, téléchargement permis ou bloqué, téléchargements gratuits en cours sur le site. La ligne « 🇫🇷 Compte C411 » de la rubrique les montre, et ce ratio remplace la saisie à la main. Si C411 bloque le téléchargement (solde insuffisant), ses téléchargements sont mis en pause et ses recherches automatiques coupées (protection du ratio), jusqu'au déblocage ; le partage continue, et c'est lui qui rétablit le compte. Une clé sans ce droit, ou refusée, est signalée avec la marche à suivre. Le navire ajoute aussi à chaque torrent C411 l'adresse de secours du tracker (tk.c411.tw), qui ne sert que si c411.org ne répond plus. Les « DL gratuits » du site ne sont pas dépensés par le navire : C411 ne documente pas encore cette partie de son API.

Les règles ci-dessous viennent des règlements et des revues de la communauté (relevées le 20/12/2026), arrondies au-dessus ; le règlement de chacun fait foi. Le partage minimum de la politique (14 jours au moins) les couvre déjà toutes.

Tableau : Trackers privés pris en charge

| Tracker | Pour quoi | À indiquer | Règles du site |
|---|---|---|---|
| 🇫🇷 C411 | généraliste français | clé API (*Intégrations API*) | 14 j (ou ratio 1), ratio 0,8, Zen |
| 🇫🇷 The Old School | généraliste français, gratuit | clé API | 7 j * |
| 🇫🇷 Generation-Free | généraliste français, repart de zéro | clé API | 3 j |
| 🇫🇷 ABN (Abnormal) | films et séries HD/4K, VF et MULTi | clé API | 5 j |
| 🇫🇷 HD-Forever | HD et 4K seulement | clé API | 7 j * |
| 🇫🇷 YggReborn | l'héritier de YggTorrent | passkey | 4 j, ratio 0,75 |
| 🇩🇪 TorrentSyndikat, Das Unerwartete | généralistes allemands | clé API | 7 j * |
| 🇪🇸 HD-Olimpo | films et séries HD, en castillan | clé API | 5 j, bonus |
| 🇪🇸 Torrenteros | généraliste espagnol | clé API | 7 j * |
| 🇮🇹 ShareIsland | généraliste italien, le plus gros | clé API | 7 j, ratio 0,4, bonus, pas de partage croisé |
| 🇮🇹 ItaTorrents | généraliste italien | clé API | 7 j * |
| 🇧🇷 Amigos Share Club, CapybaraBR | généralistes brésiliens | clé API | 7 j * |
| 🌍 TorrentLeech | généraliste, très rapide, peu de VF | identifiant, mot de passe (et le jeton « Alt 2FA » du profil, si la double authentification est activée) | 10 j (ou ratio 1), ratio 1 |
| 🌍 FileList | généraliste roumain, énorme | identifiant, passkey | 3 j |
| 🌍 IPTorrents | énorme catalogue | cookie du navigateur | 3 j |
| 🌍 Blutopia | films et séries HD/4K, très exigeant | clé API | 8 j, bonus |
| 🌍 Aither | généraliste HD | clé API | 7 j *, bonus |
| 🌍 BeyondHD | HD et 4K, remux | clé API, clé RSS | 6 j (ou ratio 1), ratio 0,1, bonus |
| 🌍 OnlyEncodes+ | encodages légers (x265), petits disques | clé API | 7 j * |
| 📚 MyAnonamouse | livres et livres audio, le meilleur pour Bindery | `mam_id` d'une session verrouillée par ASN | 4 j, ratio 1, bonus |
| 🎵 Orpheus | musique en FLAC, le meilleur pour Lidarr | clé API | 3 j |
| 🎵 Redacted | musique, la référence | clé API | 3 j |
| 🇷🇺 RuTracker | musique et vieux films, souvent sans VF | identifiant et mot de passe | 7 j * |

\* règle prudente, faute de règle publiée.

Dans la page Réglages, chaque site a sa carte (icône, communauté, état du compte) : la toucher pour l'ouvrir et saisir la clé, ou l'identifiant et le mot de passe. Vos comptes sont rangés en premier.

**Comment y entrer.** Vérifié le 30 novembre 2026 : **tous sont fermés**, sur invitation, sauf **RuTracker** (compte gratuit) et l'entretien d'admission de **MyAnonamouse** (en anglais, ouvert à tous ; Orpheus en a un aussi) : les plus accessibles pour commencer. Les ouvertures ponctuelles (TorrentLeech, Blutopia, Aither, OnlyEncodes+, The Old School lors d'un recrutement…) s'annoncent sur leur page d'accueil et sur des calendriers comme [TrackerSignup](https://trackersignup.org/). Une invitation vient d'un membre qui se porte garant de vous : **ne jamais en acheter ni en échanger**, c'est interdit partout et souvent une arnaque. Un tracker refusé (identifiants faux, compte désactivé) est signalé à la fin du script et dans le bilan.

> Un site de la liste, c'est un comptoir, pas une permission : vous restez responsable de ce que vous téléchargez.

## 5. Maintenance

### 5.1 Commandes de base

Le serveur s'entretient seul. Ces commandes servent seulement à regarder de plus près ou à dépanner. Les services appartiennent à l'utilisateur `user` : se connecter en `user` (`su - user`) pour les commandes `podman`. Chaque appli est un service systemd à elle (Quadlet) : systemd la démarre dans l'ordre et la relance si elle tombe.

```bash
podman ps -a                                  # état des services
podman logs --tail 50 sonarr                  # journal d'un service
arrmada-appli restart jellyfin                # redémarrer un service (aussi en root)
arrmada-appli restart tout                    # redémarrer tous les services
systemctl --user status jellyfin              # ce que systemd en sait (démarrages, plantages)
```

Pour arrêter ou redémarrer une appli, passer par `arrmada-appli` (ou `systemctl --user`) plutôt que `podman stop` : systemd la relancerait aussitôt. Sur Debian 12 (Podman sans Quadlet), les applis restent lancées par podman-compose, et `arrmada-appli` s'en accommode tout seul.

**Quadlet ou podman-compose ?** Les deux lancent les mêmes applis, avec les mêmes réglages et les mêmes données. Le choix se fait dans Réglages > Entretien > *Façon de lancer les applis* (mode Expert) ; changer arrête et redémarre toutes les applis (~5 min), sans rien perdre.

Tableau : Les deux façons de lancer les applis

| | Quadlet (conseillé) | podman-compose |
|---|---|---|
| Un réglage change | Seule l'appli concernée redémarre (et les passagers du VPN si c'est lui) : le reste ne coupe pas | Toutes les applis redémarrent (~5 min) |
| Une appli plante | systemd la relance seule (toutes les 10 s) | Podman la relance, le garde-fou rattrape le reste en une minute environ |
| Le VPN redémarre | Ses passagers (qBittorrent…) partent avec lui et reviennent seuls dès que le tunnel est rétabli (une minute environ), jamais avant : pas de fuite hors VPN | Ils restent sur l'ancien réseau jusqu'au passage du garde-fou (une minute environ) |
| Journal | `podman logs`, plus `systemctl --user status jellyfin` ; les dernières lignes avant chaque arrêt, plantage compris, restent dans `/srv/containers/journaux/<appli>.log` | `podman logs` |
| `podman stop` à la main | Défait aussitôt : passer par `arrmada-appli` | Fonctionne |
| Recul | Plus récent dans ArrMada ; la voie que suit Podman | Rodé par toutes les versions d'ArrMada ; projet peu suivi |


Et en root :

```bash
arrmada-doctor-doctor  # bilan de santé : OK / ATTENTION / PANNE, et quoi faire (5.5)
arrmada-maj         # mises à jour : en attente, vérifier, accepter (5.2)
stack-diag          # diagnostic d'une lenteur (5.6)
appareils           # qui a le droit d'entrer (4.2)
arrmada-stockage    # état des disques (4.11)
```

À chaque connexion au serveur, un **message d'accueil** résume tout : adresses, état des services, place libre et adresse IP.

### 5.2 Mises à jour

Tout est automatique :

- **Debian** : correctifs de sécurité installés chaque matin, Tailscale compris. Ceux du noyau demandent un redémarrage : le serveur **redémarre seul la nuit suivante, à 3 h 15**, et seulement dans ce cas (trois minutes de coupure). Il repousse d'une nuit si une installation, une mise à jour (d'ArrMada ou des applis), une sauvegarde ou un déplacement vers le NAS est en cours, ou si quelqu'un regarde un film (un film en pause dans un onglet oublié ne compte pas), sept nuits au plus. Heure réglable, ou redémarrage à la main : page Réglages, rubrique 🔄 Mises à jour. Pas d'alerte pendant ce redémarrage.
- **Les services** : en mode **dernière version automatique**, mis à jour chaque **dimanche vers 4 h** après un passage à la douane (ci-dessous) ; une sauvegarde encore en cours est attendue jusqu'à sa fin. Une coupure de courant en plein téléchargement ne laisse rien à moitié : au redémarrage, chaque appli reprend sa version d'avant.
- **Les sites de recherche** : liste revue chaque **lundi** matin (4.13).
- **ArrMada lui-même** (le script et les manuels) : nouvelle version cherchée chaque nuit, installée **toute seule une semaine après sa sortie** (délai réglable), ou tout de suite sur votre demande (ci-dessous, « Changer de navire sans quitter le port »).
- **Le script** : à relancer après une modification de la CONFIG, ou dès que quelque chose cloche.

#### La douane du dimanche

Les services suivent la dernière version publiée (`latest`) : c'est voulu, les correctifs de sécurité arrivent ainsi dans la semaine. Mais une nouvelle version peut aussi changer ses réglages, et casser une appli qui tournait très bien. Chaque dimanche, avant de laisser monter à bord une nouvelle version, le serveur la compare donc à celle en service. L'appli quitte le mode **dernière version automatique** pour le **mode dégradé** si :

- sa **version majeure** change (Radarr 7 → 8, par exemple) : c'est là que les réglages changent ;
- l'image change de **ports**, de **dossiers de données**, de **compte utilisateur** ou de **commande de démarrage** ;
- ses **notes de version** (lues sur GitHub) parlent de *breaking change*, d'*action required* ou d'intervention manuelle.

En mode dégradé, rien ne change : l'appli garde sa version et tout continue de tourner, seulement sans les nouveautés. Une alerte prévient (« radarr en mode dégradé »), la carte **🩺 Santé du navire** de la page Réglages l'affiche avec la raison, et le message d'accueil du terminal la rappelle. On lit les notes de version, puis on clique **⬆️ Installer** sur la page, ou on tape `arrmada-maj accepter radarr` dans un terminal, sur le serveur : l'appli repasse en dernière version automatique. La même version n'est plus jamais re-signalée ; la suivante repasse à la douane.

Les autres versions s'installent seules, avec un **filet** :

1. les applis concernées ont leurs **réglages sauvegardés** juste avant, stack arrêtée (quelques Mo par appli : images et caches exclus) ;
2. après le redémarrage, chacune doit tourner, et être « en bonne santé » quand elle sait le dire, après 90 secondes de marche ;
3. une appli qui ne repart pas **revient seule à sa version d'avant, avec ses réglages d'avant**, et passe en mode dégradé (une base déjà convertie par la nouvelle version ne gênera donc pas l'ancienne). Une alerte le dit. Cette version n'est pas retentée seule : bouton **Réessayer** sur la page Réglages.

Tableau : La commande arrmada-maj (root ou user)

| Commande | Effet |
|---|---|
| `arrmada-maj` | Applis en mode dégradé, avec leurs raisons, et dernière mise à jour |
| `arrmada-maj verifier` | Ce qui serait installé, ou passerait en mode dégradé, aujourd'hui, **sans rien installer** |
| `arrmada-maj accepter radarr` | Installe la version qui attend et remet Radarr en dernière version automatique, en arrière-plan (`tout` : toutes) |
| `arrmada-maj lancer` | Mise à jour complète tout de suite, comme le dimanche |
| `arrmada-maj journal` | Les 40 dernières lignes du journal (`/srv/containers/scripts/maj/journal.txt`) |

- **« Appliquer » sur la page Réglages ne met plus rien à jour en douce** : le script ne télécharge que les images qui manquent (nouvelle appli, première installation). Les nouvelles versions passent toutes par la douane.
- **Les trois dernières sauvegardes de réglages** restent dans `/srv/containers/scripts/maj/sauvegardes/`.
- **Pour tout laisser passer sans vérifier** : décocher la vérification (rubrique 🔄 Mises à jour). Le filet du retour en arrière reste tendu.
- **Les limites de la douane** : elle juge sur des indices. Une version qui casse sans prévenir, avec le même numéro majeur et sans un mot dans ses notes, passera : c'est alors le filet qui la rattrape, si l'appli ne redémarre pas. Une appli qui redémarre mais fonctionne de travers, elle, se voit au bilan de santé du lendemain (5.5).

#### Changer de navire sans quitter le port : la mise à jour d'ArrMada

ArrMada lui-même évolue aussi : nouvelles applis, corrections, manuels revus. Chaque nuit, le serveur demande à GitHub quelle est la **dernière version publiée** (jamais une pré-version d'essai). Une version neuve est d'abord signalée : point orange au bilan et sur la carte de l'accueil, puce « ⬆️ ArrMada … disponible » dans Le Pont pour le capitaine. Vous pouvez l'installer quand vous voulez ; sinon, elle **s'installe toute seule la nuit, une semaine après sa sortie** (jamais le dimanche, jour des applis) : le temps qu'une version ratée soit corrigée avant d'arriver chez vous. Ce délai se règle (rubrique Entretien, `ARRMADA_MAJ_AUTO` : une semaine, un mois, ou jamais) et se met en pause d'un clic (**⏸️ Suspendre** : une semaine, un mois, trois mois). Couper pour de bon est possible mais déconseillé : un navire qui ne se met plus à jour garde ses défauts et ses failles, comme un bateau qu'on ne carène plus. Une version qui a échoué n'est pas réessayée toute seule : on attend la suivante. Tout se pilote depuis la fiche **⛵ ArrMada** de la carte **🩺 Santé du navire** (page Réglages) : en tête, la version en place et son nom, une pastille (✅ à jour, ⬆️ nouvelle version, ⏳ en cours) et **🔎 Vérifier**, qui repose la question à GitHub sans attendre la nuit. Quand une version sort, un encadré bleu « ✨ Nouveau » la présente (nom, date, premières nouveautés) avec le gros bouton **⬆️ Mettre à jour maintenant** ; pendant l'installation, une barre de progression ; si ça a coincé, un encadré rouge le dit. Juste dessous, la ligne **🔄 Mise à jour automatique** annonce la date à laquelle elle s'installera d'elle-même, avec **⏸️ Suspendre** et ⚙️ pour régler le délai. Tout en bas, **📜 Autres versions** déroule la liste des versions publiées, chacune avec son nom de baptême, sa date et le début de ses notes : choisir puis **⬆️ Installer la …** pour remonter le temps (la version d'avant la dernière mise à jour a même son bouton direct **↩️ Revenir à la …** ; ou `arrmada-navire installer 1.9.0`, en root ; `arrmada-navire versions` pour la liste). Même filet de sécurité qu'une mise à jour : sauvegarde d'abord, et retour tout seul si ça coince. Le passé n'avait pas tous les boutons d'aujourd'hui, mais **⬆️ Mettre à jour** y ramène toujours au présent (ou `arrmada-navire mettre-a-jour`, en root). La suite se fait seule, en 10 à 30 minutes :

1. **téléchargement vérifié** : l'archive de la version et son empreinte SHA-256 viennent de GitHub ; si l'empreinte ne correspond pas (fichier abîmé ou trafiqué en route), rien n'est installé ;
2. **copie de la version en place** (dossier `/opt/ArrMada` et réglages de `/etc/arrmada`), pour pouvoir revenir en arrière sans rien télécharger ;
3. **sauvegarde complète** (5.3), si elle est en service ; ratée ou remise à plus tard, la mise à jour est annulée ;
4. la nouvelle version prend la place de l'ancienne, puis **le script tourne** (applis coupées quelques minutes seulement si besoin) ;
5. si le script **échoue**, l'ancienne version revient **toute seule**, avec ses réglages, et le script est relancé : le navire repart comme avant, et la carte Santé du navire dit ce qui s'est passé.

Après une mise à jour réussie, le bouton **↩️ Revenir à la 1.1.0** (ou `arrmada-navire retour`) remet la version d'avant, si la nouvelle déplaît ; les choix faits depuis (page Réglages, NAS, liseuses, copie hors de la maison) sont gardés. Une seule marche en arrière est gardée. Si une appli a perdu ses réglages en route, la sauvegarde faite juste avant les remet (5.3).

Tableau : La commande arrmada-navire (root)

| Commande | Effet |
|---|---|
| `arrmada-navire` | Version installée, dernière version publiée, dernière opération |
| `arrmada-navire verifier` | Demande tout de suite à GitHub la dernière version (fait seul chaque nuit) |
| `arrmada-navire mettre-a-jour` | Installe la dernière version, avec sauvegarde et retour automatique en cas d'échec |
| `arrmada-navire retour` | Revient à la version d'avant la dernière mise à jour |
| `arrmada-navire journal` | Les 40 dernières lignes du journal (`/var/log/arrmada-navire.log`, rangé chaque mois, six mois gardés, comme `arrmada-password.log`) |

- **La ligne d'installation du README** marche toujours pour mettre à jour, mais sans ce filet : ni sauvegarde avant, ni retour automatique.
- **Une copie de développement** (dossier git) n'est jamais mise à jour par `arrmada-navire` : `git pull`, puis relancer le script.
- **Vérifier soi-même un téléchargement** : chaque version publie un fichier `SHA256SUMS` avec ses empreintes. Dans le dossier du téléchargement : `sha256sum -c SHA256SUMS --ignore-missing`.

### 5.3 Sauvegarde

**Tout seul, chaque nuit à 2 h 30** (`arrmada-sauvegarde`, Réglages > Entretien ; bouton *Sauvegarder maintenant* sur la carte Santé du navire ; si une sauvegarde tourne déjà, le bouton le dit au lieu d'en lancer une seconde). Une copie (restic) de tout ce qui ne se retélécharge pas : comptes, historique de visionnage, réglages et bases des applis (`/srv/containers` sans journaux ni caches), `/etc/arrmada`, `/var/lib/arrmada`, la bibliothèque de livres, le script et les manuels. Les films et la musique n'y sont pas.

- **Où ?** Sur le premier disque USB d'appoint branché, sinon sur le NAS d'appoint, sinon sur le disque du serveur. Ce dernier cas protège des erreurs et des mises à jour ratées, pas d'une panne du disque : le bilan le signale. Disque USB ou NAS choisi mais absent une nuit : la sauvegarde se fait quand même sur le disque du serveur, et la carte Santé du navire le dit. Le dépôt s'appelle `.arrmada-sauvegarde` (dossier caché à la racine du disque USB ou du dossier du NAS), ou `/var/backups/arrmada/depot`.
- **Combien de temps ?** 7 jours, 4 semaines et 6 mois. ~2 Go la première fois, puis quelques Mo par nuit.
- **Sans rien arrêter.** Les applis sont figées une à deux minutes (`podman pause`), le temps d'une photo cohérente de leurs bases, puis reprennent où elles en étaient. Jellyfin n'est jamais figé pendant un film.
- **Hors de la maison** (facultatif, contre l'incendie ou le cambriolage) : Réglages > Entretien > Seconde copie. Exemple avec une Storage Box Hetzner :
  - indiquer `sftp://u123456@u123456.your-storagebox.de:23/arrmada` ;
  - autoriser sur la Storage Box la clé donnée par `arrmada-sauvegarde cle-ssh`.

  Les sauvegardes de la maison y sont recopiées chaque nuit, **chiffrées**, puisqu'elles sortent de chez soi.

- **Contrôles.** Le bilan affiche la date de la dernière sauvegarde et alerte après un échec. Le 1er du mois, une partie des données est relue pour vérifier le dépôt, et un fichier de réglages en est vraiment ressorti : une sauvegarde qu'on ne sait pas relire se voit tout de suite.

> **Pas de clé à retenir.** Les sauvegardes de la maison ne sont pas chiffrées : une clé rangée à côté ne protégerait rien, et on restaure sans avoir rien noté. En contrepartie, le disque d'appoint contient tous les mots de passe des applis : **il se garde comme un trousseau de clés**. Seule la copie hors de la maison est chiffrée. Sa clé (`arrmada-sauvegarde cle`, en root) est elle-même dans les sauvegardes de la maison ; on la note à part seulement si l'on veut pouvoir tout relire après un incendie.

Tableau : Commandes de la sauvegarde (en root)

| Commande | Rôle |
|---|---|
| `arrmada-sauvegarde` | sauvegarder maintenant |
| `arrmada-sauvegarde etat` | dernière sauvegarde, destination, copie hors de la maison |
| `arrmada-sauvegarde cle` | clé de la copie hors de la maison, à noter à part |
| `arrmada-sauvegarde liste` | les sauvegardes gardées |
| `arrmada-sauvegarde restaurer` | marche à suivre, avec les chemins de cette machine |
| `arrmada-sauvegarde restaurer tout` | remet toute la configuration de la dernière sauvegarde, en une fois (`restaurer tout ID` : une autre) |

**Récupérer un fichier ou un dossier** (rien n'est écrasé) :

```bash
restic -r /chemin/du/depot --insecure-no-password restore latest --target /var/tmp/restauration --include /srv/containers/radarr
```

puis recopier ce qu'il faut à sa place, applis arrêtées.

**Tout remettre d'un coup**, sur le même serveur (une mise à jour qui a tout chamboulé, une fausse manœuvre) :

```bash
arrmada-sauvegarde liste              # les sauvegardes gardées, avec leur numéro (ID)
arrmada-sauvegarde restaurer tout     # la dernière ; ou : arrmada-sauvegarde restaurer tout 4f2a9c1e
```

Après confirmation (« oui »), les applis s'arrêtent, la configuration actuelle est **mise de côté** (`/srv/containers.avant-restauration-<date>`, et de même pour `/etc/arrmada` et `/var/lib/arrmada`), celle de la sauvegarde est remise, puis le script est relancé. Films, séries, musique et livres ne sont pas touchés. Quand tout tourne, effacer la configuration mise de côté (la commande donne les lignes à taper).

**Restaurer sur une machine neuve** :

1. Réinstaller Debian avec le **même nom de machine**, puis installer restic (`apt install restic`).
2. Brancher le disque USB (ou monter le NAS) et restaurer :

   ```bash
   restic -r <dépôt> --insecure-no-password restore latest --target /
   ```

   Depuis la copie hors de la maison, remplacer `--insecure-no-password` par `--password-file <clé>`.

3. Relancer le script.

À la main, une archive complète reste possible, services arrêtés :

```bash
arrmada-appli stop tout
tar czf /chemin/sauvegarde/arrmada-$(date +%F).tgz /srv/containers /etc/arrmada /var/lib/arrmada /etc/stack-appareils.txt /opt/ArrMada
arrmada-appli start tout
```

Ces sauvegardes contiennent toute la configuration et les mots de passe : **à ne jamais publier**.

### 5.4 Comptes et mots de passe

- **Un seul compte d'administration partout : `admin`**, avec le même mot de passe sur tous les services. Il est affiché sur le bandeau de l'accueil (un clic le copie).
- **Oublié ?** Pas de panique, la clé est dans la cale. Deux chemins.
- **Depuis la page de connexion** : le lien **« Mot de passe oublié ? »** mène à une page qui envoie au capitaine un **lien à usage unique**, valable 15 minutes, à ouvrir depuis la maison. Il arrive sur les téléphones abonnés aux alertes (appli ntfy, 5.5) et, si l'e-mail du capitaine est réglé (assistant, étape Équipage, ou page Réglages, rubrique Alertes), par e-mail. Le lien ouvert affiche le mot de passe une seule fois. Au plus un envoi toutes les 2 minutes et 5 par heure : un plaisantin de la maison ne peut pas inonder le téléphone du capitaine. ⚠️ Tous les téléphones abonnés aux alertes reçoivent le lien : n'y abonner que des personnes de confiance. Version légère (sans Authentik) : pas de lien sur la fenêtre de connexion du navigateur, ouvrir directement `http://reglages.<machine>.home/oubli`.
- **L'e-mail, sans serveur de messagerie à gérer** : le navire écrit par la boîte du capitaine elle-même, comme le ferait son téléphone. Il suffit de donner l'adresse et le mot de passe pour l'envoi ; le serveur est trouvé tout seul. Un e-mail d'essai part à chaque changement (le résultat est dans le résumé du script ; à la main : `arrmada-password mail-test`).
- **Les livres sur les liseuses** : la même boîte sert au bouton **📧 Envoyer à ma liseuse** du Pont (Kindle, PocketBook). Chacun donne une fois l'adresse de sa liseuse ; pour un Kindle, ajouter l'adresse du capitaine aux **e-mails approuvés** d'Amazon (Contenus et appareils, Préférences, Paramètres des documents personnels). EPUB ou PDF, 18 Mo au plus, 20 envois par jour et par personne. Les adresses des liseuses restent sur le serveur (root seul) ; à la main : `arrmada-liseuse maj` rafraîchit l'état. Sans e-mail du capitaine, le bouton n'apparaît pas.

Tableau : Quel mot de passe donner, selon la boîte

| Boîte | Mot de passe à donner |
|---|---|
| Gmail | un « mot de passe d'application » : myaccount.google.com/apppasswords (la validation en deux étapes doit être activée) |
| Yahoo, AOL | un « mot de passe d'application » : Sécurité du compte |
| iCloud | un « mot de passe pour app » : account.apple.com, Connexion et sécurité |
| Orange, Free, SFR, La Poste, Libero | le mot de passe habituel |
| GMX, WEB.DE | le mot de passe habituel, une fois l'accès POP3/IMAP autorisé dans leurs réglages |
| Outlook, Hotmail, Live | impossible : Microsoft n'accepte plus l'envoi par mot de passe ; prendre une adresse Gmail |
| Proton | seulement avec un jeton SMTP (offres payantes) : serveur et compte du jeton dans les options expert |
| Autre | le serveur d'envoi (SMTP) et le compte, dans les options expert de la page Réglages |

- **En root sur le serveur** (par SSH, ou clavier et écran branchés) :

```bash
arrmada-password                  # affiche le mot de passe actuel
arrmada-password change           # en demande un nouveau, puis le pose partout
arrmada-password generate         # le navire en invente un nouveau (jeu de mots), puis le pose partout
arrmada-password mail-test        # envoie un e-mail d'essai au capitaine
arrmada-password help             # l'aide (l'outil parle anglais, comme les commandes)
```

  Pour `change` et `generate`, le script repasse dans chaque service (10 à 20 min) en montrant l'étape en cours ; à la fin, la commande affiche le mot de passe en vigueur. 12 caractères minimum, sans espace, guillemet, ni `` ` \ & < > { } ``. Même chose à l'ancienne : `ADMIN_PASSWORD='MonNouveauMotDePasse' bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh`.

- Ne pas changer ce mot de passe **à la main dans une seule appli** : les tests du script échoueraient pour elle.

### 5.5 Surveillance

- **Le bandeau de l'accueil**, mis à jour toutes les deux minutes : VPN, disque, processeur, mémoire, et un voyant par service.
- **Uptime Kuma** vérifie chaque service toutes les deux minutes (assez pour alerter, deux fois moins d'écritures sur le disque).
- **La santé du disque** est vérifiée chaque matin : le bandeau affiche **Disque à surveiller** ou **Disque en panne** si besoin (un disque qui ne répond pas en 60 s est signalé « ne répond pas », sans bloquer la vérification des autres). C'est souvent la pièce qui lâche en premier sur un vieux PC. Chaque dimanche à 3 h 30, chaque disque se teste aussi lui-même : un test court, et le premier dimanche du mois un test long qui relit toute la surface (quelques heures, sans couper le service). Un disque qui s'aggrave (plus de secteurs défectueux qu'hier, test raté) déclenche une nouvelle alerte, même s'il était déjà « à surveiller ».

**Recevoir les alertes sur son téléphone** (gratuit, sans compte) :

1. installer l'appli **ntfy** (Android, iPhone) ;
2. inventer un nom de sujet difficile à deviner, par exemple `arrmada-k7f2q9xw` ;
3. dans l'appli, **s'abonner** à ce sujet. Sur Android, plus simple : scanner avec l'appareil photo le **QR code** affiché sous le sujet (assistant et page Réglages), l'appli s'abonne toute seule. Sur iPhone : un clic sur le nom affiché à côté le copie (« ✓ copié »), puis le coller dans l'appli ;
4. le saisir sur la page **Réglages**, rubrique 🔔 Alertes, puis **Appliquer** : un message de test arrive aussitôt.

Le téléphone sonne alors pour un service en panne (puis rétabli), un VPN coupé, un disque plein ou fatigué, une appli passée en mode dégradé, une mise à jour annulée. Pas de fausse alerte pendant les mises à jour du dimanche ni pendant un passage du script.

**Par e-mail, Telegram, Discord…** En mode **Expert**, la rubrique 🔔 Alertes propose aussi **Autres canaux**. On y met jusqu'à cinq adresses au format [Apprise](https://github.com/caronc/apprise/wiki), séparées par des espaces. Les mêmes alertes y partent, en plus de ntfy ou à sa place :

Tableau : Quelques adresses d'alerte (format Apprise)

| Canal | Adresse à saisir |
|---|---|
| E-mail (Gmail) | `mailto://moi:mot-de-passe-d-application@gmail.com` |
| Telegram | `tgram://JETON_DU_BOT/ID_DU_CHAT` |
| Discord | `discord://ID_DU_WEBHOOK/JETON_DU_WEBHOOK` |
| Gotify, Pushover | `gotify://serveur/JETON`, `pover://CLE_UTILISATEUR@JETON` |
| Webhook (domotique…) | `json://serveur/chemin` |

Ces adresses contiennent des jetons : elles ne sont jamais réaffichées et restent dans un fichier lisible par `user` seul.

#### Le bilan de santé : la visite du médecin de bord

Le bandeau et Uptime Kuma disent **si** un service tourne ; le **bilan de santé** dit **ce qui cloche et quoi faire**. Il passe chaque matin vers 7 h, au démarrage, et à la demande (bouton **Refaire le bilan** de la carte 🩺 Santé du navire, ou `arrmada-doctor-doctor` en root). Il ne change rien : il regarde. Chaque point à revoir porte un **code** stable (`APP-ARRET`, `VPN-COUPE`, `DNS-KO`, `PLACE-HAUTE`…), pratique pour chercher de l'aide ou noter une panne. Quand la panne a un remède sûr, un bouton **🔧 Réparer** apparaît sur sa ligne : relancer l'appli arrêtée, rebrancher le VPN ou changer de serveur, relancer une tâche de fond, remettre l'heure à l'heure, faire une sauvegarde, préparer un aperçu du ménage (rien n'est effacé sans votre accord). Le navire ne fait que des gestes connus d'avance, sur une liste fermée ; la page n'envoie que le code, et le médecin de bord relit lui-même le remède dans son propre bilan, puis refait le bilan pour montrer le résultat. Pas de bouton ? C'est que la décision vous revient (tracker qui bloque, disque qui s'use, alertes à régler) : suivre le conseil de la ligne. En ligne de commande : `arrmada-doctor-doctor reparer CODE` (root).

> 🎸 *Doctor Doctor*, la chanson d'UFO que la sono joue avant chaque concert d'Iron Maiden : quand elle retentit, l'équipage sait que le spectacle commence. Ici, c'est le médecin de bord qui passe dans les coursives.

Tableau : Ce que vérifie le bilan de santé

| Point vérifié | Signalé quand… |
|---|---|
| Applis | une appli est arrêtée ou « malade » |
| Tâches de fond | une minuterie ou un montage a échoué |
| VPN | il est coupé, qBittorrent sort avec l'adresse de la maison (fuite), ou il n'y a plus de port redirigé |
| Sonarr, Radarr, Lidarr, Prowlarr | leur propre bilan contient une erreur |
| Adresse, DNS, accueil | l'adresse du serveur a changé, Pi-hole ou la page d'accueil ne répondent plus |
| Place et santé des disques, NAS | disque à 90 % (à 97 % : panne), SMART inquiet, NAS d'appoint absent ou refusé |
| Mises à jour | une version attend votre accord, la dernière a échoué, rien depuis plus de 15 jours |
| Mises à jour, suite | une appli est en mode dégradé (sinon : « dernière version automatique, pour toutes ») |
| Système | un correctif attend un redémarrage qui n'est pas automatique, ou qui a été reporté trois nuits de suite ; l'horloge n'est pas à l'heure ; la mémoire est pleine |
| Alertes | aucun canal n'est réglé : personne ne serait prévenu |

Chaque ligne dit **OK**, **ATTENTION** ou **PANNE** ; chaque ATTENTION ou PANNE est suivie du remède (« → … »). Le message d'accueil du terminal rappelle le résumé quand tout n'est pas vert. `arrmada-doctor` en est le raccourci.

![Uptime Kuma : le résumé (17 sondes en ligne) et, à gauche, la disponibilité de chaque service.](ArrMada_Documentation_images/kuma.png "Uptime Kuma : supervision des services")

### 5.6 Performances

Si le serveur rame, lancer `stack-diag` (root) **pendant** la lenteur : il mesure le processeur, le disque et la mémoire, et dit d'où vient le problème. Le remède le plus efficace est presque toujours le même : **un SSD pour le système** (`/srv/containers`), le disque dur gardant les médias. Le script le rappelle à chaque lancement quand `/srv/containers` est sur un disque à plateaux.

Les applis gourmandes ont un **plafond de mémoire** (FlareSolverr 1,5 Go, qBittorrent 2 Go, Jellyfin 3 Go…) : une appli qui s'emballe redémarre seule au lieu d'envoyer tout le serveur dans le fichier d'échange. Pour ménager le disque, les contrôles de santé des conteneurs passent toutes les minutes (le VPN toutes les 30 s), et les bases PostgreSQL n'attendent plus le disque à chaque écriture : une coupure de courant peut perdre la dernière fraction de seconde, jamais la base. Le journal du disque système (ext4) n'écrit plus que toutes les 60 s (`commit=60` dans `/etc/fstab`, sauf réglage déjà fait) : au pire, la dernière minute de fichiers ordinaires perdue sur coupure, jamais la cohérence du disque. Les films que Jellyfin convertit à la volée (téléphone, connexion lente) passent par la mémoire vive et non plus par le disque (`JELLYFIN_TRANSCODE_RAM`, 4.7) : de 1 à 8 Go selon la mémoire du serveur, moins s'il en reste peu ; les morceaux déjà vus sont effacés au bout de 2 minutes. Sonarr, Radarr, Lidarr et Prowlarr ne recopient plus leur journal dans leur base (page *Système > Événements* vide, fichiers `logs/*.txt` complets ; `LogDbEnabled` dans leur `config.xml` pour le remettre), et qBittorrent enregistre la reprise des torrents toutes les 2 h.

## 6. Avaries et voies d'eau (dépannage)

Même le meilleur navire prend l'eau un jour. Deux réflexes : **regarder le bandeau de l'accueil** (une carte rouge, c'est un « homme à la mer »), puis **relancer le script**, qui répare la plupart des avaries. Sinon, les tableaux ci-dessous donnent la piste.

Tableau : Avaries : services, réseau et accès (administrateur)

| Problème | Que faire |
|---|---|
| « Homme à la mer » : un service en rouge | Attendre 3 minutes (démarrage lent). Sinon, relancer le script. Pour voir l'erreur : `podman logs --tail 50 <service>` (en `user`). |
| Les adresses `.home` ne marchent plus, d'un coup | L'adresse du serveur a changé après une coupure : le message d'accueil l'affiche en rouge. Relancer le script, puis passer en adresse fixe ou la réserver dans la box (3.5). |
| Les adresses `.home` ne marchent pas sur un appareil | Il n'utilise pas le serveur comme DNS : normal, il passe en mode de secours (manuel de l'équipage, 1). |
| « Le VPN hisse les voiles » (ou « Bad Gateway ») sur qBittorrent, Prowlarr ou Bindery ; bandeau « VPN (Gluetun), qBittorrent… en panne » | Le VPN a redémarré sans ses passagers, ou ils se sont arrêtés. Le garde-fou `vpn-voisins` les relance en une minute, puis relance les recherches. Sinon : `arrmada-appli restart gluetun` (ses passagers redémarrent avec lui). |
| Demandes Seerr « en cours » mais qBittorrent vide | Les recherches ont échoué pendant une coupure du VPN. Les relancer, en `user` : `/srv/containers/scripts/vpn-voisins.sh recherche` (ou Radarr/Sonarr → *Manquant → Tout rechercher*). |
| « Pas de port redirigé » dans le bilan | Réparé seul en 30 min au plus (`vpn-debit`, 4.12). Sinon : `vpn-debit.sh changer`. |
| Téléchargements très lents | Serveur VPN saturé : `vpn-debit` en change seul (4.12 ; journal : `journalctl _SYSTEMD_USER_UNIT=vpn-debit.service`). Sinon, essayer d'autres régions. |
| qBittorrent : torrents « en file d'attente » alors que rien ne bouge | Limite changée à la main dans qBittorrent, donc plus ajustée (4.6) : *Options → BitTorrent → File d'attente*. |
| Téléchargements bloqués, « Téléchargements à l'arrêt (VPN coupé) » | Identifiants ou pays du VPN : page Réglages, rubrique VPN des téléchargements. Détail : `podman logs gluetun`. |
| Un film ne se télécharge pas | Radarr → le film → *Recherche interactive* : la raison du refus s'affiche (souvent : pas de version française). |
| Un film dans le « mauvais » genre | Le genre vient de TMDb. Radarr → le film → *Éditer* → *Chemin* : `/data/films/<Genre>/<Titre (année)>`, puis déplacer les fichiers ; `films-rangement` n'y touche plus (4.7). |
| Radarr, *Films → Importer* : des dossiers « Action », « Animation »… proposés | Ce sont les dossiers de genre, pas des films : ne pas les importer (4.11, « Faire entrer sa collection dans la cale »). |
| Carte *Disques* : NAS « ⛔ pas un dossier dédié » | Le dossier d'appoint n'est pas vide : en indiquer un créé pour l'occasion (4.11). |
| Tout sur le NAS : « déplacement vers le NAS en cours » depuis longtemps | Normal pour une grosse bibliothèque (la vitesse du réseau). Suivi en root : `journalctl -fu arrmada-stockage-migration`. |
| Un livre absent du dossier « Bibliothèque » | Il arrive dans la demi-heure ; à la main, en `user` : `systemctl --user start livres-rangement`. |
| Un appareil n'a plus accès | Page **Appareils** : l'autoriser. |
| Connexion qui tourne en boucle | Effacer les cookies du navigateur pour `jollyrogerNN.home`. |
| Page Réglages : « Rien n'a été appliqué » ou « Échec » | Une valeur refusée (rien n'a changé), ou le script s'est arrêté : le détail est dans `/var/log/arrmada-reglages.log` (root). |
| Aucune alerte sur le téléphone | Vérifier le sujet ntfy et les adresses des autres canaux. Test (root) : `/srv/containers/scripts/alerte.sh test "Bonjour"` ; erreur d'un autre canal : `apprise -vv -b essai --config /srv/containers/scripts/alertes-apprise.txt`. |
| « … en mode dégradé » | La douane a arrêté une nouvelle version (5.2). Rien ne presse : lire ses notes, puis **Installer** (page Réglages) ou `arrmada-maj accepter NOM`. |
| Le serveur a redémarré dans la nuit | Redémarrage de nuit pour un correctif du système (5.2) ; le bilan de santé en donne la date. |
| « Mise à jour annulée » | La nouvelle version ne redémarrait pas : l'appli est revenue seule en arrière. Rien à faire ; détail : `arrmada-maj journal`. |
| Quelque chose cloche, mais quoi ? | `arrmada-doctor-doctor` (root) : chaque point du navire, avec le remède (5.5). |
| C'est lent | `stack-diag` pendant la lenteur (5.6). |
| « Invalid Hostname » dans Radarr, Sonarr, Lidarr ou Prowlarr | Après un changement de nom de machine : relancer le script. |
| Tailscale : `ssh root@jollyrogerNN` refusé ou vers une autre machine | Règle SSH absente (3.7, étape 1), ou ancienne machine du même nom à supprimer dans la console Tailscale. |
| L'accueil s'affiche mal après une mise à jour | Relancer le script, puis recharger la page avec Ctrl+F5. |
| Bouton « Éteindre » refusé | Une installation est en cours : attendre la fin. |

Tableau : Avaries : disques, NAS, livres, TV et vidéo (administrateur)

| Problème | Que faire |
|---|---|
| Bandeau : « Disque à surveiller » ou « en panne » | **Sauvegarder tout de suite** (5.3), puis remplacer le disque. Détail au survol, ou `disque-sante` (root). |
| Disque USB branché mais pas adopté | Clé USB (refusée, 4.11), pas de dossier `ArrMada` à la racine, ou FAT32. NTFS refusé : le rebrancher sur Windows et l'éjecter proprement. État : `arrmada-stockage`. |
| « Éjecter » répond « disque occupé » | Un film est en cours de lecture sur ce disque : l'arrêter, puis réessayer. |
| Films d'un disque USB absents après son retour | Jellyfin → *Tableau de bord → Bibliothèques → Analyser*. |
| NAS : médias absents, « injoignable » ou « écriture refusée » | NAS éteint, adresse ou identifiants faux ; « écriture refusée » : droit d'écrire à donner au compte, ou indiquer le compte qui peut écrire (Réglages, NAS ; l'accès invité est souvent en lecture seule). Bouton **🧪 Tester** de la rubrique NAS : la cause exacte. État : `arrmada-nas etat` (root). |
| Applis figées quelques secondes | Souvent un NAS qui vient de disparaître : il est retiré en deux minutes. |
| Dossier « Livres » : accès refusé | Identifiant `admin` (pas l'e-mail) et le mot de passe commun. Sous Windows, effacer l'ancien identifiant : `net use * /delete` dans une invite de commandes. |
| Livre déposé mais absent de Calibre-Web | Format non reconnu, fichier abîmé, ou livre déjà présent. |
| TV en direct absente (Freebox) | Option TV du forfait, ou « multiposte » désactivé dans Freebox OS. Puis relancer le script. |
| TV par Internet : chaîne absente | Elle ne répondait pas ce matin (flux coupé, réservé à un autre pays) : retour automatique le lendemain si elle remarche. `journalctl -u tv-internet` ; relancer : `systemctl start tv-internet` |
| Chaîne TV qui tourne dans le vide | Relancer le script. Trop de télés allumées : la box limite le nombre de chaînes en même temps. |
| « Erreur de lecture » sur les films à convertir | Redémarrer le serveur. |

## 7. Sécurité

**Le code des pirates.** Contrairement à leur légende, les équipages de l'âge d'or signaient un règlement écrit en montant à bord, comme les **articles de Bartholomew Roberts** (vers 1720). ArrMada en suit encore quelques-uns, à sa façon :

Tableau : Le code de Bartholomew Roberts, version ArrMada

| Article du code (vers 1720) | À bord d'ArrMada |
|---|---|
| Chaque homme a une voix dans les décisions importantes. | Chacun son compte (4.8), mais un seul capitaine, `admin`. |
| Garder pistolets et sabre propres et prêts à servir. | Mises à jour vérifiées, bilan de santé chaque matin, tests à chaque lancement. |
| Pas de bagarre à bord : les querelles se règlent à terre. | Chaque service vit dans sa boîte étanche : une appli en panne ne coule pas les autres. |
| Une part du butin pour qui est blessé au service de l'équipage. | Les sauvegardes (5.3) : si un disque tombe au combat, rien n'est perdu. |

Pour le reste, la sécurité du navire tient en quelques règles simples :

- **Rien n'est ouvert sur Internet.** Les services ne répondent qu'à la maison ; de l'extérieur, seul le capitaine passe, par Tailscale.
- **Seuls les appareils autorisés entrent** (4.2) ; les objets connectés n'ont droit qu'à l'annuaire. Pour SSH, préférer une clé à un mot de passe.
- **Les téléchargements ne sortent que par le VPN.** S'il tombe, ils s'arrêtent.
- **Ne partagez pas le script tel quel** s'il contient vos identifiants en clair. Ceux saisis sur la page Réglages sont rangés à part, lisibles par root seul.
- **Disques et NAS protégés** : un disque USB sans dossier `ArrMada` n'est jamais touché, la collection du NAS jamais modifiée.
- **Seuls « Livres », « Bibliothèque » et « Musique » sont partagés** sur le réseau, avec mot de passe (« Musique » : compte `famille`, en lecture seule).

#### Ne jamais l'exposer sur Internet

ArrMada est un navire **de port** : il a été pensé pour rester à l'abri, derrière la box, au service d'une famille. Ce choix est **volontaire**, pour des raisons techniques et d'usage. **N'ouvrez aucun port** vers lui dans la box, et ne l'installez pas tel quel sur un serveur loué en ligne (VPS).

- **Côté technique** : à la maison, les pages passent en simple HTTP, sans certificat ; plusieurs portes ne sont gardées que par un mot de passe simple ou par le tri des appareils de la maison (4.2), qui n'a aucun sens face à Internet ; Pi-hole répond à tout le réseau. Rien de tout cela ne résisterait aux robots qui balaient Internet jour et nuit.
- **Côté usage** : une famille, quelques appareils connus, un seul capitaine. Ouvrir le navire au grand large, c'est accueillir des inconnus, et répondre de ce qu'ils y feraient.

Pour regarder ou administrer depuis l'extérieur, la bonne passerelle existe déjà : **Tailscale** (3.7), un tunnel privé que seuls vos appareils empruntent. Une version faite pour le grand large, c'est-à-dire exposée sur Internet, chez soi comme sur un serveur loué, reste une idée pour plus tard : nom de code **ArrMageddOn** ☄️.

#### Qui le navire hèle au large

Un serveur discret doit pouvoir dire à qui il parle. Liste complète (destinataire, raison, état, comment le couper) : `arrmada-doctor-doctor contacts` (root). En résumé :

Tableau : Ce que le serveur contacte sur Internet

| Destinataire | Pourquoi | Pour le couper |
|---|---|---|
| Debian | correctifs de sécurité chaque matin | déconseillé |
| docker.io, ghcr.io, lscr.io, quay.io, api.github.com | nouvelles versions des applis et leurs notes (5.2) | déconseillé |
| serveur du VPN, puis sites de recherche et torrents | téléchargements et recherches, **uniquement par le VPN** | décocher les téléchargements (Réglages, Modes) |
| Google DNS (8.8.8.8), liste de blocage de Pi-hole | annuaire des appareils de la maison | Pi-hole > Settings > DNS (ex. Quad9) |
| TMDb, Servarr, MusicBrainz, Open Library… | fiches, affiches et pochettes | aucun : indispensable |
| Apple Music, Deezer, Last.fm, ListenBrainz | photos et biographies d'artistes (Navidrome) | vider `ND_AGENTS` |
| YouTube | Invidious et MeTube | version légère |
| Wikidata, Wikimedia Commons, Internet Archive, Gutenberg | œuvres libres de droit, la nuit | décocher les œuvres libres (Réglages, Modes) |
| plex.tv | comptes, applis et métadonnées de Plex, s'il est choisi | `PLEX=non` |
| api.github.com, github.com | nouvelle version d'ArrMada ? (chaque nuit ; installée toute seule après le délai d'`ARRMADA_MAJ_AUTO`) | aucun réglage |
| huggingface.co | modèle de Whisper, une seule fois, s'il est installé | `WHISPER=false` |
| ntfy, Apprise, Open-Meteo, Tailscale, sous-titres ; ipinfo.io, ipify | seulement s'ils sont réglés ; vérification d'adresse pendant un test ou un bilan | la rubrique correspondante de la page Réglages |

## 8. Soutenir le projet

ArrMada est gratuit et le restera. Derrière chaque carte de l'accueil, il y a des centaines d'heures d'essais, de nuits blanches et de rhum (avec modération). S'il rend service à votre équipage, le plus utile est un **petit don mensuel**, même de 1 ou 2 € : c'est ce qui le fait vivre dans la durée. Un don ponctuel fait aussi très plaisir :

<!-- @@DONS@@ -->

Les mêmes liens sont sur la page **Soutenir ArrMada** de l'accueil (lien « Pour soutenir le projet ArrMada, c'est par ici », tout en bas de l'accueil), avec un QR code par cryptomonnaie. Rien n'est jamais payé ni envoyé par le serveur : ces liens ouvrent simplement la page du service choisi.

Pas de monnaie sonnante ? Une étoile sur [le dépôt du projet](https://github.com/d3fqon/ArrMada), un bug signalé, une idée ou un mot à un ami aident tout autant.

# Annexes

## A. Fichiers et tâches programmées

Pour les curieux : la liste de tout ce que le script installe. Inutile au quotidien, utile pour dépanner en profondeur.

Tableau : Ports des adresses de secours (`http://192.168.1.X:port`)

| Port | Service | Port | Service |
|---|---|---|---|
| 8096 / 32400 | Jellyfin / Plex | 8109 | Lidarr |
| 8102 | Navidrome | 8110 | Bindery |
| 8103 | Calibre-Web | 8111 | Bazarr |
| 8104 | Invidious | 8112 | Réglages |
| 8105 | Seerr | 8113 | Appareils |
| 8106 | MeTube | 8114 | Uptime Kuma |
| 8107 | Radarr | 8115 | Portainer |
| 8108 | Sonarr | 8116 | Pi-hole |
| 8117 | Prowlarr | 8118 | Airsonic |
| 8080 | qBittorrent | 8120 | Le Pont |

Tableau : Tâches programmées installées par le script

| Tâche | Quand | Ce qu'elle fait |
|---|---|---|
| `arrmada-stack.target` | au démarrage | Démarre tous les services, un service systemd par appli (`podman-compose-stack` sur Debian 12) |
| `stack-status` | toutes les 2 minutes | Bandeau de l'accueil |
| `appareils-scan` (root) | chaque minute | Tri des nouveaux appareils (4.2) |
| `vpn-voisins` | chaque minute | Rebranche qBittorrent, Prowlarr, FlareSolverr et Bindery sur le VPN s'il a redémarré sans eux, relance ceux (Gluetun compris) arrêtés sans raison, puis relance les recherches (6) |
| `arrmada-plex` (root) | toutes les 10 min, si Plex est choisi | Finit de régler Plex une fois le serveur relié à un compte plex.tv : accès sans compte refermé, bibliothèques créées (4.7) |
| `vpn-debit` | toutes les 30 min | Débit du VPN ; autre serveur s'il est anormalement lent ; redirection de port réparée, liste des serveurs rafraîchie chaque semaine (4.12) |
| `prowlarr-rss` | toutes les heures | Veille retirée aux sites protégés par Cloudflare, pour ménager FlareSolverr (4.13) |
| `arrmada-stockage-verif` (root) | toutes les 2 min et à chaque branchement USB | Disques d'appoint et NAS d'appoint (4.11) |
| `arrmada-nas` (root) | toutes les 10 min | Collection du NAS : montage, copie des livres (4.11) |
| `debit-auto` | toutes les 10 min | Part de la ligne laissée aux torrents ; nombre de téléchargements à la fois (4.6) |
| `cleanup-by-space` | toutes les 2 h | Ménage du disque (4.5) |
| `series-menage` | toutes les 2 h | Ménage des séries automatiques (4.4) |
| `catalogue-libre` | chaque nuit, 2 h 40 | Œuvres libres de droit : films, musique, livres (4.7) |
| `series-populaires` | chaque matin, 5 h 40 | Séries à succès du moment, si elles sont activées (4.4) |
| `series-vo` | chaque matin, 6 h 20 | Séries sans VF passées en VO sous-titrée (4.3) |
| `films-rangement` | toutes les 15 min | Films rangés par genre, sous leur titre français (4.7) |
| `arrmada-stockage-migration` (root) | à la demande | Tout sur le NAS : déplacement des médias du serveur vers le NAS (4.11) |
| `livres-rangement` | toutes les 30 min | Genres des livres en français ; dossier Bibliothèque par genre puis auteur (manuel de l'équipage, 7) |
| `torrents-menage` | chaque jour, 6 h 15 | Retrait des torrents finis de partager (4.6) |
| `partage-ratio` | toutes les 15 min | Partage minimum et ratio visé des trackers privés ; pause d'autobrr si la place manque (4.13) |
| `decouvertes-musique` | chaque jour, 6 h 40 | Découvertes musicales (manuel de l'équipage, 6) |
| `disque-sante` (root) | chaque jour, 7 h | Santé des disques (5.5) |
| `disque-test` (root) | dimanche, 3 h 30 | Test court des disques ; test long le premier dimanche du mois (5.5) |
| `stack-update` | dimanche, 4 h | Mise à jour des services, vérifiée, avec retour en arrière (5.2) |
| `arrmada-sauvegarde` (root) | chaque nuit, 2 h 30 | Sauvegarde de la configuration (5.3) |
| `arrmada-navire-verifier` (root) | chaque nuit, entre 3 h 30 et 4 h | Nouvelle version d'ArrMada ? Installée toute seule après le délai d'`ARRMADA_MAJ_AUTO` (une semaine par défaut ; jamais le dimanche, ni pendant une pause) (5.2) |
| `arrmada-theme-saison` (root) | chaque jour à 0 h 05 et 12 h 05 | Thème de saison de la page de connexion : neige, citrouilles, poisson d'avril, puis le thème choisi (`THEME_SAISONS`) |
| `arrmada-redemarrage-nuit` (root) | chaque nuit, 3 h 15 | Redémarre le serveur, seulement si un correctif du système l'exige (5.2) |
| `arrmada-bilan` (root) | chaque jour, 7 h, et au démarrage | Bilan de santé pour la carte Santé du navire (5.5) |
| `debit-auto-mesure` | lundi, 3 h 40 | Mesure du débit de la ligne |
| `prowlarr-entretien` | lundi, 5 h 30 | Liste des sites de recherche (4.13) |
| `arrmada-reglages`, `arrmada-alimentation`, `arrmada-stockage-demande`, `arrmada-nas-sonde`, `arrmada-bilan`, `arrmada-navire` (root), `stack-maj-demande` | à la demande | Boutons de la page Réglages : appliquer, éteindre, éjecter, refaire le bilan, installer une mise à jour, mettre ArrMada à jour ou revenir en arrière |
| `tv-freebox` (root) | en permanence | TV en direct, avec une Freebox |
| `tv-internet` (root) | chaque matin, 5 h 20 | TV en direct par Internet : liste des chaînes, essais, guide |

Les tâches sans mention « root » appartiennent à `user` : `systemctl --user list-timers` (en `user`) les liste.

Tableau : Commandes et fichiers installés par le script

| Élément | Rôle |
|---|---|
| `appareils`, `arrmada-doctor-doctor` (raccourci `arrmada-doctor`), `arrmada-maj`, `arrmada-navire`, `arrmada-redemarrage-nuit`, `arrmada-sauvegarde`, `stack-diag`, `arrmada-stockage`, `arrmada-nas`, `disque-sante`, `ip-reservee` | Commandes du capitaine (root), dans `/usr/local/sbin/` |
| `/srv/containers/scripts/alerte.sh` | Envoie une alerte sur tous les canaux réglés : `alerte.sh "Titre" "Message"` |
| `/srv/containers/scripts/alertes-apprise.txt` | Adresses des autres canaux d'alerte (`user` seul) |
| `/srv/containers/scripts/maj/` | Mises à jour : journal, applis en mode dégradé, trois dernières sauvegardes de réglages |
| `/etc/arrmada/` | Réglages de la page Réglages, du stockage et du NAS (identifiants : root seul) |
| `/var/lib/arrmada/` | Disques USB adoptés, livres déjà copiés du NAS |
| `/var/log/arrmada-reglages.log` | Journal de la page Réglages (root seul) |
| `/var/log/arrmada-shellcheck.log` | Relecture du code à chaque lancement (shellcheck) : les scripts générés (le script entier est relu par GitHub, trop gourmand en mémoire pour un petit PC) ; vide quand tout va bien |
| `/srv/containers/homer/` | Pages de l'accueil, icônes, et copie des deux manuels (`doc/`) |
| `/etc/samba/smb.conf` | Dossiers réseau « Livres », « Bibliothèque » et « Musique » (réécrit à chaque passage du script) |
| `/etc/update-motd.d/20-arrmada`, `/etc/issue` | Message d'accueil du terminal et écran de connexion |

## B. Tests de bout en bout

Chaque test fait passer une **vraie œuvre libre** dans la chaîne complète et vérifie qu'elle en ressort avec ses métadonnées. Rien n'est simulé : une source injoignable (site d'œuvres libres en panne) ne fait pas échouer le test : il est marqué ⏭️ « sauté » et compté à part, car le serveur n'y est pour rien. Les œuvres sont ensuite supprimées, sauf celles déjà dans la bibliothèque.

Tableau : Tests de bout en bout et œuvres libres utilisées

| Chaîne testée | Œuvre | Licence | Vérifications |
|---|---|---|---|
| VPN et téléchargement | *Big Buck Bunny* (Blender Foundation, 2008), torrent | CC-BY | qBittorrent sort par l'IP du VPN (pas de fuite) ; données réellement reçues |
| Jellyfin | *Elephants Dream* (Blender Foundation, 2006), 480p, 99 Mo | CC-BY 2.5 | scan, lecture du fichier, identification en ligne (fiche TMDb, année 2006, résumé) |
| Navidrome | *Monkeys Spinning Monkeys* (Kevin MacLeod) | CC-BY 4.0 | scan et lecture via l'API Subsonic, tags (album, année, genre, durée), infos de l'artiste en ligne |
| Calibre-Web | *Le tour du monde en quatre-vingts jours* (Jules Verne), Projet Gutenberg n° 800 | domaine public | dépôt par le dossier réseau « Livres », import automatique, auteur et langue lus dans l'EPUB, présence dans le catalogue OPDS |
| Invidious | *Big Buck Bunny* sur la chaîne YouTube de Blender | CC-BY | flux 1080p proposé et téléchargé à bon débit |
| MeTube | *Big Buck Bunny* sur la chaîne YouTube de Blender | CC-BY | téléchargement en MP3, titre, artiste et pochette dans le fichier, arrivée dans Navidrome |

**YouTube est ménagé.** Trop sollicité, il prend l'adresse de la maison pour un robot et coupe Invidious et MeTube pour tout l'équipage. Ces deux tests ne partent donc qu'une fois par jour au plus, réussis ou non, même avec le bouton « Tests complets » ; après un essai réussi, ils ne repartent que si MeTube ou Invidious a changé de version. Pour forcer un nouvel essai : `sudo rm /var/lib/arrmada/essai-youtube`.

S'y ajoutent d'autres contrôles, sans œuvre à faire voyager :

- **la collection du NAS**, s'il y en a une : chaque dossier est monté, en lecture seule, et visible dans Jellyfin ou Navidrome ;
- **le stockage** : chaque disque d'appoint fait partie de la cale, un fichier écrit arrive sur le disque prioritaire ;
- **FlareSolverr et la recherche Prowlarr**, la santé des \*Arr et les liens de Seerr ;
- **la page Réglages** : options servies, demande forgée refusée, surveillance active (sans vraie demande, qui relancerait le script).

Les adresses des œuvres se règlent en tête de la section 8b du script (`E2E_FILM_URL`, `E2E_MUSIC_URL`, `E2E_BOOK_URL`, `E2E_METUBE_URL`).

## C. Glossaire

Les termes techniques de ce manuel, en mots de tous les jours.

**A – C**

- **Adresse de secours** : une adresse de service qui marche sans DNS, de la forme `http://192.168.1.X:81xx`. L'accueil s'en sert tout seul quand un appareil n'utilise pas le serveur comme DNS.
- **Adresse IP** : le « numéro de rue » d'un appareil sur le réseau (`192.168.1.10`), donné par la box.
- **Adresse MAC** : le numéro de série de la carte réseau, gravé en usine. Le pare-feu s'en sert pour reconnaître un appareil dont l'adresse IP change.
- **Apprise** : un facteur polyglotte : une adresse (`mailto://…`, `tgram://…`, `discord://…`), et il porte le message par e-mail, Telegram, Discord ou une centaine d'autres messageries.
- **API** : la porte qu'un logiciel ouvre aux autres logiciels ; c'est par là que les services se parlent.
- **\*Arr** (Radarr, Sonarr, Lidarr, Prowlarr, Bazarr) : les matelots de l'ombre qui cherchent, téléchargent, renomment et rangent films, séries, musique et sous-titres. Leur nom en « arr » est le cri du pirate, d'où le nom du navire.
- **Authentik** : le gardien de la passerelle. Il vérifie qui vous êtes une seule fois, puis vous ouvre tous les services (voir *SSO*).
- **Bilan de santé** : la visite quotidienne du médecin de bord (`arrmada-doctor-doctor`, clin d'œil à Iron Maiden) : chaque point du serveur, OK, à surveiller ou en panne, avec le remède.
- **Cale réunie** (*pool*) : le disque du serveur et les **disques d'appoint** (disques USB, dossier d'un NAS), vus par les applis comme un seul grand dossier grâce à **mergerfs** (4.11). Chaque fichier vit sur un disque précis, sans qu'on ait à savoir lequel.
- **Capitaine** : dans ce manuel, la personne qui installe et entretient le serveur. L'**équipage**, c'est le reste de la famille.
- **Cloudflare** : un vigile devant de nombreux sites, qui filtre les robots (« Vérifions que vous êtes humain ») et bloque donc Prowlarr, sauf avec **FlareSolverr**, un navigateur sans écran qui passe le contrôle à sa place (4.13).
- **Conteneur** : une boîte étanche où tourne un service avec tout ce dont il a besoin. Si un service fait naufrage, les autres naviguent.

**D – I**

- **Debian** : le système d'exploitation du serveur, gratuit et réputé pour sa solidité.
- **DHCP** : le service de la box qui donne une adresse IP (et un DNS) à chaque appareil. Un **bail statique** (réservation) donne toujours la même au serveur.
- **DNS** : l'annuaire du réseau, qui traduit un nom (`jellyfin.jollyrogerNN.home`) en adresse IP. Celui du serveur refuse en plus les adresses des publicités.
- **Flux** (*stream*) : une vidéo ou une musique envoyée au fur et à mesure qu'on la regarde.
- **Gluetun** : le portier du VPN : les téléchargements sortent par le tunnel, et s'arrêtent net s'il tombe.
- **`.home`** : la fin d'adresse des **services** (`jellyfin.jollyrogerNN.home`…), répondue par le DNS du serveur : l'appareil doit l'utiliser (manuel de l'équipage, 1), et gagne un nom par service et la connexion unique.
- **Homer** : la page d'accueil, avec ses cartes et leurs voyants vert, orange ou rouge.
- **Hostname** : le nom de la machine (`jollyrogerNN`), dont dérivent toutes ses adresses.
- **Indexeur** : un catalogue en ligne qui sait où trouver un film, une série ou un album ; Prowlarr les interroge pour les autres services.
- **IPv4 / IPv6** : deux générations d'adresses IP (`192.168.1.10`, ou une longue suite de chiffres et de lettres). Elles cohabitent, et l'IPv6 fait parfois des siennes (3.6).

**L – P**

- **LAN** (réseau local) : les appareils branchés sur la box, en Wi-Fi ou par câble. Le contraire : Internet, le grand large.
- **Lecture seule** : on regarde, sans jamais modifier ni supprimer. C'est ainsi qu'est montée la collection d'un NAS.
- **Léger** : trois sens à ne pas mélanger. La **version légère** (`LIGHT_MODE`, 4.7) retire des applis aux PC à petite mémoire ; le **720p léger** est la qualité des films du palier Mini (4.5) ; la **qualité réduite** est celle qui prend le relais près d'un quota plein (profil « ArrMada Économe », 4.5).
- **Lien physique** : une deuxième étiquette sur le même fichier, sans copie. Un film rangé ainsi ne prend sa place qu'une fois, même pendant qu'il est partagé.
- **Liseuse** : une tablette à encre électronique faite pour lire des livres (Kobo, Kindle…).
- **`.local`** : le nom qu'une machine annonce elle-même sur le réseau de la maison (**mDNS**, ou *Bonjour* ; Avahi sur le serveur). `jollyrogerNN.local`, c'est le navire en personne (accueil, dossier Livres, SSH) : aucun réglage, mais un seul nom par machine.
- **Métadonnées** : ce qui décrit une œuvre : titre, année, affiche, résumé, pochette, auteur.
- **Mode Automatique / Expert** : l'affichage de la page Réglages (4.10), qui cache ou montre les réglages avancés. Rien à voir avec la valeur `auto` d'un réglage, qui veut dire « selon la machine ».
- **Mode dégradé** : une appli qui garde sa version, la nouvelle attendant votre accord (5.2).
- **Monter / éjecter un disque** : le rattacher au serveur pour lire son contenu (ouvrir le tiroir) ; le détacher proprement avant de le débrancher. Débrancher sans éjecter, c'est sauter du bateau sans prévenir l'équipage.
- **Multiposte** : le service de la Freebox qui partage les chaînes de télé sur le réseau : la TV en direct de Jellyfin.
- **NAS** : un boîtier de stockage (ou un PC) qui partage ses disques sur le réseau (Synology, QNAP, la Freebox…).
- **NFS** : le partage de fichiers des machines Linux et de la plupart des NAS, léger et rapide ; un « export NFS » est un dossier partagé ainsi.
- **OPDS** : un catalogue de livres que liseuses et applis de lecture parcourent pour télécharger directement depuis le serveur.
- **OpenVPN / WireGuard** : deux « langages » de tunnel VPN. ArrMada utilise OpenVPN, proposé partout avec un simple identifiant et mot de passe.
- **Pair** (*peer*) : un autre ordinateur qui partage le même torrent ; on échange des morceaux avec lui.
- **Palier** : Mini, Économe, Normal, Généreux ou Archive, choisi d'après la taille des disques. Le même palier règle la politique de stockage (qualité, ménage, quotas, 4.5) et la politique de partage des trackers privés (4.13).
- **Pare-feu** : le garde de la passerelle, qui décide quels appareils entrent, et par quelle porte (voir *Port*).
- **Pi-hole** : le DNS du serveur, qui jette les publicités par-dessus bord avant qu'elles n'arrivent sur vos écrans.
- **Podman** : le logiciel qui fait tourner les conteneurs, ici *rootless* : sans droits d'administrateur, une précaution de plus.
- **Port** : une porte numérotée d'une machine : une seule adresse IP, plein de portes (`8096` pour Jellyfin).

**R – S**

- **Ratio** : pour un torrent, ce qu'on a renvoyé divisé par ce qu'on a reçu ; 1 = « j'ai rendu autant que j'ai pris ».
- **Redirection de port** : une porte ouverte au bout du tunnel VPN, par laquelle les autres pairs viennent partager. Sans elle, les torrents vont moins vite.
- **Retour en arrière** (*rollback*) : remettre une appli à sa version et ses réglages d'avant, quand la nouvelle ne démarre pas.
- **Root** : le compte administrateur de Linux, qui a tous les droits.
- **Sans journaux** (*no-log*) : un VPN qui ne garde aucune trace de ses clients ; certains l'ont prouvé (tribunal, audit), d'autres le déclarent.
- **Script** : une liste d'instructions exécutées à la suite. Ici, un seul script installe et met à jour tout le navire.
- **SDH** : sous-titres « pour sourds et malentendants » : les dialogues, mais aussi les bruits, la musique et qui parle (« [porte qui claque] »).
- **SFTP** : le partage de fichiers à travers SSH, chiffré ; l'un des trois langages qu'ArrMada parle avec un NAS, avec SMB et NFS.
- **SMB / Samba** : le partage de fichiers de Windows, compris par les Mac et les NAS ; « Livres », « Bibliothèque » et « Musique » sont des partages SMB, servis par Samba.
- **SSD** : un disque rapide et silencieux, sans pièce mobile : idéal pour le système ; les films préfèrent un grand disque.
- **SSH** : un moyen de piloter le serveur à distance en tapant des commandes, depuis un autre ordinateur.
- **SSO** (*Single Sign-On*, connexion unique) : un identifiant et un mot de passe pour tous les services.
- **Système de fichiers** : la façon dont un disque range ses fichiers : **ext4** (Linux, conseillé), **exFAT** et **NTFS** (lisibles sur Windows et Mac), **FAT32** (ancien, 4 Go par fichier au plus).

**T – V**

- **Tailscale** : le chemin secret du capitaine, un tunnel privé et chiffré pour entretenir le serveur à distance, sans rien ouvrir sur Internet.
- **Timer** : un réveil qui lance une tâche à heure fixe (ménage, découvertes musicales…).
- **Torrent** : un téléchargement en petits morceaux reçus de plein de gens à la fois, et repartagés à son tour ; le **tracker** les met en relation.
- **Traefik** : l'aiguilleur du port : toutes les adresses `*.jollyrogerNN.home` arrivent chez lui, et il envoie chacune au bon service.
- **Transcodage** : la conversion d'une vidéo, à la volée, dans un format que l'écran sait lire ; la carte graphique s'en charge.
- **VPN** : un tunnel chiffré vers un serveur lointain ; les torrents passent par là, et ne semblent pas venir de chez vous.

## D. ArrMada et HolyArrs : deux navires, deux façons de naviguer

*État au 20 novembre 2026.* [HolyArrs](https://github.com/HolyArrs/HolyArrs) vise le même but qu'ArrMada (un serveur qui trouve, télécharge et range seul films, séries et musique), mais autrement :

- **HolyArrs est une appli** : un seul programme, écrit en Go, remplace Sonarr, Radarr, Lidarr, Bazarr, Prowlarr et Seerr. Il se branche sur ce qu'on a déjà : téléchargeur, Jellyfin ou Plex, VPN.
- **ArrMada est un navire complet** : un PC sous Debian, un script, et toute la maison numérique réglée d'avance, avec des applis éprouvées depuis des années.

![À gauche, ArrMada : un seul PC, tout réglé par le script. À droite, HolyArrs : une appli qui se branche sur ce que vous avez déjà ; les cadres en pointillé sont à fournir soi-même.](ArrMada_Documentation_images/arrmada-holyarrs.svg "ArrMada et HolyArrs")

Tableau : ArrMada et HolyArrs en bref

| | ArrMada | HolyArrs |
|---|---|---|
| Installation | Un script sur un PC dédié (Debian, Ubuntu, Fedora ou AlmaLinux), tout se règle seul | Un conteneur (Docker, Unraid, Synology…), puis un assistant |
| Ressources | Une trentaine de conteneurs, 8 Go de RAM conseillés (version légère en dessous) | Environ 100 Mo de RAM annoncés |
| En plus des *Arr | VPN sans fuite, bloqueur de pub, pare-feu, connexion unique, Jellyfin, Navidrome, livres, YouTube, disques d'appoint, ménage, accueil et page Réglages pour la famille | À fournir soi-même ; musique en chantier |
| Entretien | Mises à jour vérifiées et retour arrière automatique, bilan de santé quotidien, tests à chaque lancement | Commande `doctor`, retour arrière en une commande |
| Points forts | Tout est relié dès l'installation ; aucune dépendance à un serveur tiers | Essai en cinq minutes, versions signées, 44 langues, une vraie communauté |
| Maturité | Projet personnel, un seul capitaine, en français | 2 400 étoiles, jeune et très actif (neuf versions en cinq jours) |

Chiffres de HolyArrs : son dépôt GitHub. **Les limites d'ArrMada** : 24 000 lignes de Bash liées à leur capitaine, une machine entière, une trentaine de conteneurs, et la dépendance aux applis d'origine.

**Lequel choisir ?** HolyArrs si vous avez déjà un NAS, Plex ou Jellyfin et un téléchargeur, ou pour essayer en cinq minutes. ArrMada si vous partez de zéro avec un PC et voulez toute la maison numérique prête à l'emploi, VPN compris, que la famille utilise sans aide. Et si HolyArrs mûrit, il pourrait un jour remplacer les \*Arr à bord.

---
titre: ArrMada
sous-titre: Manuel du capitaine
description: L'installation, les coulisses et l'entretien du navire
version: 20 décembre 2026 (v1.9.0)
contexte: Un PC transformé en media center autonome
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13 (Trixie) · Podman rootless
---

# Introduction

ArrMada est un serveur multimédia familial : films, séries, musique, livres et YouTube sans pub, avec un seul compte, sur une machine Debian 13 et un seul script d'installation (`Projet_ArrMada_deploy-stack.sh`).

> ⚓ **Un manuel qui parle marin.** Comme celui de l'équipage, ce manuel file la métaphore de la mer : le serveur est un **navire** (chaque machine, un *Jolly Roger* de la flotte), l'administrateur son **capitaine**, la famille l'**équipage**, le disque la **cale**, le VPN un **pavillon**, les pannes des **avaries**.
>
> Ces images rendent les notions techniques plus faciles à imaginer, sans rien enlever à la précision : le terme exact est toujours donné à côté, et le glossaire (annexe C) les explique. L'origine du mot « pirate » est racontée juste après.

Ce manuel est celui du **capitaine**, la personne qui installe et entretient le serveur : l'architecture, l'installation, les réglages, l'entretien, le dépannage et la sécurité. La famille, l'**équipage**, a son propre manuel, plus court et sans jargon : le *Manuel de l'équipage* (menu *Manuel en ligne* de l'accueil). Le chapitre 1 en fait le résumé. Un mot vous échappe ? Le **glossaire** (annexe C) l'explique. Et pour situer ArrMada parmi les autres projets du même genre, l'annexe D le compare à HolyArrs.

> Les adresses de ce manuel sont écrites pour un navire type, `jollyrogerNN`, d'adresse IP `192.168.1.X`. Sur votre serveur, remplacer `jollyrogerNN` par son nom (commande `hostname`, par ex. `jollyroger01`) et `192.168.1.X` par son adresse IP (commande `hostname -I`, aussi rappelée par le message d'accueil à chaque connexion).

## D'où vient le mot « pirate » ?

**Un mot qui veut dire « essayer ».** « Pirate » vient du latin *pirata*, lui-même tiré du grec *peiratês*, formé sur *peira*, « l'essai, la tentative ». La même racine a donné **expérience**, **expert** et **empirique**. À l'origine, le *peiratês* porte une valeur presque noble, presque héroïque : c'est l'audacieux, le preux entrepreneur qui défie le destin, prend des risques immenses et affronte le danger pour forcer sa chance. Une figure de l'initiative face à l'ordre établi.

**Un sens qui s'est retourné.** Vers 1700, le mot bascule. Les États ont besoin de sécuriser leurs empires coloniaux et leurs routes commerciales : ils font de ces aventuriers des criminels, et « pirate » devient synonyme de brigand des mers. Leur cousin en règle, le **corsaire**, faisait pourtant le même métier, mais avec une autorisation officielle.

**Une trace du sens d'origine.** La culture populaire en a gardé quelque chose. Le pirate des romans et du cinéma, celui de *L'Île au trésor* ou de *Pirates des Caraïbes*, fascine justement parce qu'il incarne encore la liberté absolue, l'insoumission et le goût de l'aventure, loin du conformisme. Au XX<sup>e</sup> siècle, le mot retrouve même son sens d'audace : radios pirates, partis pirates, et informaticiens qui « piratent » une machine pour lui faire faire mieux.

> L'ArrMada n'aborde aucun galion. Sa seule tentative, au sens grec du terme, c'est de faire beaucoup avec peu : un simple PC, un seul script et une famille entière à bord.

Le nom même d'ArrMada, ses clins d'œil et ses navires *Jolly Roger* sont racontés au début du *Manuel de l'équipage* (« Pourquoi « ArrMada » ? ») : toute la famille en profite.

## Le journal de bord : d'où vient l'idée

**Vers 2017-2018, une bouteille à la mer.** Le capitaine découvre Jellyfin. Le logiciel fait déjà presque tout : il range les films, les montre sur tous les écrans de la maison, retient qui a vu quoi et où chacun s'est arrêté. Il ne lui manque qu'un matelot : quelqu'un qui aille chercher tout seul les sorties cinéma du moment. L'idée est notée, puis oubliée au fond de la cale. Le capitaine ignore alors que ces matelots existent déjà : c'est la famille des \*Arr.

**2026, la carte retrouvée.** L'idée remonte à la surface. Cette fois, le capitaine a un second à bord : une intelligence artificielle. Elle l'aide à affiner le plan, à découvrir les outils qui existent déjà, à écrire le script et à le mettre à l'épreuve sur un vrai navire, escale après escale. Chaque nouveauté passe par la même routine : idée, script, essai en mer, correction.

**Ce qui a changé en route.** L'idée de départ tenait en une ligne : des films qui arrivent tout seuls dans Jellyfin. Le navire compte aujourd'hui une trentaine de matelots : la musique, les livres, YouTube sans pub, un bloqueur de pub pour toute la maison, un pare-feu, la connexion unique, les disques et le NAS, les mises à jour surveillées, et une page de réglages pour ne plus jamais ouvrir le script.

**Fin 2026, un autre pavillon à l'horizon.** Des collègues du capitaine repèrent HolyArrs, un projet récent né du même rêve, mais construit tout autrement. La comparaison est en annexe D. Elle a déjà rapporté cinq idées à bord : le bilan de santé, les alertes sur d'autres canaux, la liste des contacts extérieurs, les mises à jour surveillées et le redémarrage de nuit.

## Le code des pirates : la licence

> « Le code, c'est plutôt des lignes de conduite qu'un véritable règlement. » — *Pirates des Caraïbes*

Au départ, le capitaine avait un faible pour la **WTFPL** (*Do What The F\*ck You Want To Public License*), la licence la plus courte et la plus franche du monde : « faites-en ce que vous voulez ». Il en reste ce clin d'œil, qui n'a aucune valeur officielle :

> **LICENCE DU PAVILLON NOIR — « Fais-en ce que tu veux, moussaillon »**
>
> **Article 0.** Tu fais ce que tu veux de ce script : le copier, le modifier, le partager, le hisser en haut du mât.
>
> **Article 1.** Le capitaine décline toute responsabilité si ton serveur coule, si ton disque prend l'eau ou si le perroquet répète ton mot de passe.
>
> **Article 2.** Si ça t'a servi, un « Arrr ! » sur le dépôt fait toujours plaisir.

Mais un pavillon trop libre laisse n'importe qui repeindre le navire et partir avec. Le choix final est donc plus solide :

- **le script : GNU GPL version 3** (fichier `LICENSE`). Chacun peut l'utiliser, le modifier et le partager, mais une version modifiée et redistribuée reste sous GPL, sources comprises : les améliorations ne disparaissent pas dans un coin, elles restent visibles et peuvent revenir à bord ;
- **les manuels et les schémas : CC BY-SA 4.0** (fichier `LICENSE-DOCS`), avec la même logique : réutilisables, en citant leur origine et sous la même licence. Les captures d'écran montrent des applis et des affiches de films qui, elles, restent à leurs auteurs ;
- **trois conditions de plus**, permises par l'article 7 de la GPL (fichier `NOTICE`) : garder la mention de l'auteur (d3fqon), afficher « Basé sur ArrMada, créé par d3fqon » avec le lien du projet dans un fork, et garder la mention « ArrMada » là où elle s'affiche (pied de page de l'accueil, résumé de fin, page Soutenir) ; signaler une version modifiée comme telle ; et ne pas reprendre le nom ArrMada ni son logo pour un fork, qui prend un autre nom en citant son origine.

Pourquoi ce choix :

1. **Pas de garantie, noir sur blanc** : la GPL dit clairement que le logiciel est fourni « tel quel » (articles 15 et 16), ce que la WTFPL ne dit pas. Article 1 du pavillon noir, version juridique ;
2. **La mention de l'auteur** reste obligatoire ;
3. **Pas de navire pirate déguisé** : aucune licence libre n'interdit de copier le projet, mais une copie publique doit rester ouverte, changer de nom et citer ArrMada. Le capitaine préfère de loin les retours, les idées et les corrections proposées sur le dépôt : c'est comme ça que le projet s'améliore.

Les applis qu'ArrMada installe (Jellyfin, Radarr, Traefik…) gardent chacune leur propre licence.

**Soutenir le projet** : voir le chapitre 8.

**Avertissement.** ArrMada n'est pas un logiciel de téléchargement : c'est un script d'installation et de réglage. Il ne fournit, n'héberge ni ne référence aucune œuvre, et n'invente aucun logiciel : il installe des briques libres et légales publiées par leurs auteurs (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), les pré-règle et les fait travailler ensemble. Le **mode libre de droits** (sans VPN ni torrents) est légal d'office : vos propres disques et fichiers, et les œuvres du domaine public ou sous licence libre (Creative Commons, Projet Gutenberg, Internet Archive…), que le catalogue libre ajoute tout seul (4.7). Les **téléchargements par torrents** sont une option, sous votre seule responsabilité : activés, ils récupèrent ce que la famille demande et, avec les téléchargements automatiques, les nouveautés que le navire va chercher seul (films à succès, artistes et auteurs suivis), à vous de n'y laisser que ce que vous avez le droit de télécharger. Télécharger ou partager une œuvre protégée sans l'accord de ses ayants droit est **illégal** en France (Code de la propriété intellectuelle, contrôles de l'Arcom) comme dans la plupart des pays ; un torrent partage aussi ce qu'il reçoit (mise à disposition), la copie privée ne couvre pas une source illicite, et un VPN protège la vie privée sans rendre légal ce qui ne l'est pas. Le logiciel est fourni « tel quel », sans garantie.

## L'équipage

Chaque service a son poste à bord. Pas besoin de tous les connaître : la famille ne croise en général que la salle de projection, le tambour de bord et la bibliothèque.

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

Un navire, c'est comme un iceberg : on n'en voit que le dessus. Sur **le pont**, l'équipage : l'accueil, les films, la musique, les livres. Dans **la cale**, une petite troupe travaille jour et nuit sans jamais réclamer de pause ni de rhum : elle cherche, télécharge, range, sous-titre, surveille et fait le ménage.

![Le navire en coupe. En haut, ce que voit l'équipage ; en bas, les coulisses. En rouge, le voyage d'un film : (1) demandé dans Seerr, (2) commandé par Radarr, (3) cherché par Prowlarr, (4) téléchargé par qBittorrent sous pavillon neutre (VPN), (5) rangé sur le disque, (6) prêt à regarder dans Jellyfin. La musique et les livres suivent le même chemin vers Navidrome et Calibre-Web.](ArrMada_Documentation_images/navire-en-coupe.svg "Le navire en coupe : le pont et la cale")

Pour regarder un film, l'équipage n'a besoin que du pont : on le demande, on va se faire un café, et il s'affiche dans Jellyfin. Pour qui veut descendre dans la cale, le chapitre 2 en fait la visite guidée (2.1).

## Sous le pont : tout ce que le script fait pour vous

Installer une trentaine de services, c'est facile. Les faire **travailler ensemble** coûte d'ordinaire des soirées entières : relier chaque appli aux autres, créer dix fois les mêmes comptes, régler chaque option. ArrMada fait tout cela seul. Tour d'horizon sans jargon ; les détails suivent, chapitre par chapitre.

**Un équipage qui se connaît déjà.** Le script installe chaque service, le règle et le présente aux autres : recherche, téléchargement derrière le VPN, rangement, arrivée dans Jellyfin, Navidrome ou Calibre-Web. Films en français, musique de qualité, radios, chaînes YouTube : rien n'est à cliquer.

**Un seul compte, une seule clé.** Un compte et une connexion pour **tous** les services, des profils famille sans mot de passe dans Jellyfin. Le mot de passe change partout d'une seule commande (5.4).

**Tout reste synchronisé.** Relancé autant de fois qu'on veut, le script **vérifie, complète et corrige**, sans rien casser ni doublonner. Rebaptiser le serveur, ajouter un membre de la famille, passer en 1080p : on change le réglage, et **toute la flotte suit**.

**Des réglages à portée de clic.** La page **Réglages** (4.10) rassemble les options en interrupteurs et menus, vérifie chaque demande et relance l'installation en affichant l'avancement. Le pare-feu se pilote de même, appareil par appareil (4.2).

**Un navire qui s'entretient seul.** Il ajoute les films à l'affiche, fait le ménage en commençant par les nanars jamais regardés et ausculte ses disques chaque matin (4.4 à 4.6). Mises à jour : Debian chaque matin, les services chaque dimanche, après un passage **à la douane** ; au moindre doute, l'appli garde sa version et attend votre feu vert, et celle qui ne redémarre pas revient seule en arrière (5.2).

**Un médecin de bord.** Chaque matin, un **bilan de santé** dit ce qui va et ce qui cloche, avec le remède. Si quelque chose ne va pas, une **alerte arrive** sur le téléphone, par e-mail, Telegram ou Discord (5.5).

**Adapté à la machine.** Sur un vieux PC, le script choisit seul une **version légère** ; sur une machine récente, il active la conversion vidéo matérielle. Un mode **sourds et malentendants** ajoute les sous-titres français partout, et un **mode démo** remplit le serveur d'œuvres libres de droit pour le faire visiter.

**Un chemin secret qui ne rouille pas.** Le capitaine, et lui seul, rejoint le navire depuis n'importe où (Tailscale). Pas une porte dérobée : la coursive privée du capitaine, d'où il inspecte la coque et prévient les avaries sans semer la panique sur le pont.

**Un plan B pour chaque appareil.** Une box qui impose ses DNS, un téléphone mal réglé ? L'accueil s'en aperçoit, appareil par appareil, et passe par des adresses de secours, jusqu'à ce que l'appareil soit bien réglé.

**Free, la box 1337.** En langage de hacker, « 1337 » se lit *leet* : l'élite. Derrière une Freebox, ArrMada donne tout : un seul réglage dans Freebox OS, et **la pub est bloquée sur tous les appareils**, **les adresses des services marchent partout** (3.6), et la **TV en direct** arrive dans Jellyfin, programme compris, sans antenne ni abonnement. Ailleurs, tout fonctionne aussi : la TV en moins, et un petit détour pour le DNS.

**Une cale qui s'agrandit.** Disque plein ? Un disque USB marqué d'un dossier `ArrMada`, ou un dossier d'un NAS, rejoint la cale en quelques secondes ; les applis voient une seule grande bibliothèque. On éjecte d'un clic, et on éteint le serveur d'un bouton, sans écran ni clavier (4.11).

**Et il se teste lui-même.** Chaque lancement finit par **une trentaine de tests** avec de vrais contenus libres de droit : un torrent passe par le VPN sans trahir la maison, un film arrive dans Jellyfin, un album dans Navidrome… puis tout est effacé (annexe B). Le code est relu par shellcheck. Si le capitaine dort tranquille, c'est que le navire a déjà fait ses essais en mer.

# Le guide du capitaine

Bonne nouvelle : **presque tout se fait tout seul**. Au quotidien, le capitaine n'a besoin que de deux choses :

- la page **Réglages** (4.10), pour changer une option d'un clic, sans ouvrir le script ;
- le **bandeau de l'accueil**, pour voir d'un coup d'œil si tout va bien.

Le reste de ce manuel sert à installer le serveur une première fois, puis à comprendre ou réparer quand quelque chose cloche. Une règle à retenir avant tout : **en cas de doute, relancer le script**. Il vérifie et répare tout, sans jamais rien casser.

## 1. Le pont : ce que voit l'équipage

La famille a son manuel, le *Manuel de l'équipage*, ouvert par les menus **Manuel en ligne** et **Manuel PDF** de l'accueil (la page Administration, elle, propose celui-ci). Il tient en onze courts chapitres. Voici ce qu'ils racontent, et ce que le capitaine y règle. L'accueil existe aussi **en anglais** : affiché d'office si le navigateur est réglé en anglais, et basculé à la main par la liste des langues, à côté du bouton du thème (choix retenu un an sur l'appareil). Les deux manuels existent aussi en anglais : l'accueil anglais y renvoie. Celui de l'équipage est aussi traduit en allemand, espagnol, italien et portugais du Brésil : avec ces préréglages (`LANGUE`), l'accueil anglais, celui que voient les navigateurs qui ne sont pas en français, ouvre le manuel dans la langue de l'équipage.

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

Le menu **Administration** de l'accueil range à part les outils du capitaine (Réglages, Appareils, Authentik, Pi-hole, bilan, disques, supervision, Prowlarr, qBittorrent, et Bazarr ou autobrr quand ils sont installés), avec les mêmes voyants que l'accueil : l'accueil reste celui de la famille. La carte **Bilan** donne d'un coup d'œil le résultat du dernier bilan de santé (voyant vert, orange ou rouge, points à voir) et ouvre la carte 🩺 Santé du navire de la page Réglages. Son menu propose ce manuel, en ligne et en PDF, à la place de celui de l'équipage.

![Le menu Administration : les outils du capitaine, rangés par thème, avec les mêmes voyants que l'accueil.](ArrMada_Documentation_images/administration.png "La page Administration")

La carte **Authentik** du menu **Administration** ouvre le tableau de bord ; son propre compte est à un clic (bouton *User interface*).

### 1.2 Ce que l'équipage ne voit pas

Le manuel de l'équipage reste volontairement simple. Les détails qu'il passe sous silence :

- **Le rangement sur le disque.** Chaque film est rangé dans le dossier de son genre, sous son titre français : `films/Animation/Le Voyage de Chihiro (2001)/Le Voyage de Chihiro (2001) - Bluray-1080p.mkv`. Fini les `[ Torrent9.red ] Le.Brio.2017.FRENCH.720p…` qui traînaient dans la cale comme des tonneaux mal arrimés. Les séries suivent le même ordre : `Bref. (2011)/Saison 01/Bref. - S01E05 - …mkv`. Dans Jellyfin, rien ne change : une seule bibliothèque « Films », où l'on filtre par genre comme avant.
- **Les plugins de Navidrome.** Leurs réglages sont dans Navidrome, menu **Plugins** (compte admin). Un plugin désactivé ou réglé à la main y reste comme on l'a laissé.
- **L'analyse sonore (AudioMuse-AI).** Le script l'installe tout seul si la machine en a les moyens : processeur avec AVX2, 4 cœurs, 12 Go de mémoire (8 pour l'analyse, le reste pour les autres services). Sinon, il s'en passe et le dit dans son bilan. Réglage `AUDIOMUSE` (page Réglages, rubrique Musique, mode Expert) : `auto`, `true` (forcé, même sans AVX2 : expérimental et lent) ou `false`. Le plugin d'humeur n'est pas proposé : il faut construire soi-même son service d'analyse, et les playlists par ambiance d'AudioMuse-AI font le même travail.
- **Les vidéos de MeTube** restent sur le serveur, dans `/srv/media/youtube`.

### 1.3 Le Pont : l'interface unifiée

À ne pas confondre avec le pont du navire : **Le Pont**, avec une majuscule, est une interface sombre, façon plateforme de streaming, qui réunit ce que la famille regarde et écoute. L'accueil met en avant le film à reprendre (grande affiche), les films, séries et albums récents, puis les applis de la maison (Jellyfin, Navidrome, Calibre-Web, Invidious, MeTube, Seerr, Bindery) ; les onglets Films, Séries, Musique (albums ou artistes) et Livres (bibliothèque Calibre, montée en lecture seule) parcourent toute la bibliothèque, Découvrir cherche et demande. Le suivi du serveur (téléchargements, agenda, état des applis) est rangé dans le menu « Plus », avec l'**Aide** (l'aide rapide de l'accueil classique : premiers pas, applis mobiles et liseuses avec les adresses à copier, manuels de l'équipage dans toutes leurs langues) et, pour le capitaine seulement (groupe « authentik Admins »), l'**Administration** : les mêmes cartes que la page Administration de Homer (Réglages, Appareils, Authentik, Pi-hole, Bilan, Disques, Uptime Kuma, Portainer, Prowlarr, qBittorrent, autobrr, Bazarr, plus Radarr et Sonarr) et le manuel du capitaine. Le Pont s'adapte à tous les écrans, du petit téléphone (320 px) à la télé 4K (tout y grossit un peu). Logo, titre du navire, météo et jauges du serveur (VPN, disque, CPU, RAM, mises à jour chaque minute ; en rouge au-delà de 90 % ou VPN coupé ; invités exceptés) sont ceux de l'accueil classique. Le Pont lit Jellyfin, Navidrome, Seerr, Radarr, Sonarr, Lidarr et le client torrent par leurs API, avec le compte Jellyfin de chacun (le contrôle parental s'applique). « Lecture » lance le film dans Le Pont même, en plein écran : Le Pont demande à Jellyfin comment le lire avec le compte de la personne (contrôle parental compris), relaie le flux sans jamais donner la clé au navigateur, convertit si le navigateur ne sait pas lire le fichier, et rend la position à Jellyfin. « Voir la fiche » ouvre Jellyfin. Un album se joue aussi dans Le Pont : une petite barre de lecture reste en bas pendant qu'on navigue (et sur l'écran verrouillé du téléphone) ; Le Pont relaie le fichier depuis Navidrome, ou un MP3 converti si le navigateur ne sait pas lire l'original. Un livre a sa fiche : le PDF s'ouvre dans le navigateur, l'EPUB et les autres formats se téléchargent pour l'appli de lecture. Navidrome et Calibre-Web restent là pour tout le reste (playlists, liseuse, OPDS), et l'équipage peut toujours revenir aux cartes.

Réglage `INTERFACE` (page Réglages, rubrique *Famille*) :

Tableau : Les trois réglages de l'interface

| Valeur | Ce que voit la famille |
|---|---|
| `unifie` (par défaut) | Le Pont, sur http://pont.jollyrogerNN.home et sur l'adresse nue http://jollyrogerNN.home. L'accueil Homer reste sur http://jollyrogerNN.local et sur l'adresse IP |
| `classique` | l'accueil Homer partout ; Le Pont reste joignable par sa carte et son adresse |
| `sans` | pas de Pont du tout (rien d'installé) |

- **Par appareil**, chacun choisit dans les réglages du Pont (*Interface : Unifiée ou Classique*) ; le choix est gardé dans le navigateur.
- **Les comptes** viennent d'Authentik : chacun voit son Jellyfin à lui (même nom requis). Un membre sans compte Jellyfin du même nom ne voit aucun profil : pas de repli sur un autre compte, pour protéger ceux des enfants. Seuls les administrateurs peuvent mettre en pause ou supprimer un téléchargement.
- **Les clés** des applis restent sur le serveur (`pont/data/services.json`) ; le navigateur ne les voit jamais. Pour Navidrome, le script crée un compte `pont`, non administrateur, au mot de passe aléatoire.
- **En mode de secours** (DNS non réglé), Le Pont répond sur le port 8120, derrière la fenêtre de connexion du navigateur (compte admin).
- **Pas en version légère** : il a besoin d'Authentik. Le dossier `pont/` doit être posé à côté du script (il est dans l'archive des versions) ; sans lui, le script prévient et passe son chemin.
- **Autre client torrent** : ArrMada n'installe que qBittorrent, mais Le Pont sait lire un Transmission ou un Deluge installé à part (`PONT_TORRENT_KIND`, `PONT_TORRENT_URL`, mode Expert).

**L'Invité : pour les amis de passage.** Réglage `INVITE` (rubrique *Famille*, allumé par défaut) : un bouton **🧭 Entrer comme invité** sous le formulaire de la page de connexion ouvre Le Pont sans mot de passe. L'Invité regarde les films et séries, écoute la musique et lit les livres déjà à bord, rien de plus : ni Découvrir ni demandes, ni suivi du serveur, ni réglages, ni Aide ; parmi les applis, seulement Invidious (hors Authentik de toute façon) ; et rien n'est retenu (pas de « Reprendre », aucune position notée dans Jellyfin, chaque film repart du début). Le bouton **Se connecter**, en haut à droite, ramène à la connexion normale.

- **Comment c'est fermé.** L'Invité n'a pas de compte Authentik : le bouton le renvoie vers `pont.jollyrogerNN.home/invite`, où Le Pont pose un cookie ; avec lui, Traefik passe par une route du Pont sans Authentik, et Le Pont n'y répond qu'aux lectures (le reste est refusé par le serveur, pas seulement caché). Aucune autre appli n'a de telle route : Jellyfin, Seerr, Radarr, qBittorrent… restent fermés à l'Invité. L'appareil ne connaît pas le domaine (box qui impose ses DNS) ? Même porte par l'adresse de secours : `http://IP-du-serveur:8120/invite`, sans mot de passe, toujours en lecture seule. Le reste du port 8120 demande, lui, le mot de passe commun, et ouvre alors Le Pont en `admin` : ne pas l'enregistrer dans le navigateur d'un appareil prêté.
- **Ce qu'il voit** passe par un compte Jellyfin à part, « Invité » (masqué de l'écran de connexion, mot de passe aléatoire jeté aussitôt) : pour cacher des films aux amis des enfants, lui mettre un contrôle parental dans Jellyfin, comme à un enfant.
- **Seulement à la maison.** Sur ArrMageddOn exposé à Internet, `INVITE` est coupé d'office. `INVITE=false` retire le bouton, la route et désactive le compte Jellyfin (sans l'effacer).

**La page de connexion change de tenue.** Réglage `THEME_CONNEXION` (rubrique *Famille*) : huit thèmes pour la page Authentik, de *Navire* (la carte au trésor d'origine) à *OLED* (noir profond), en passant par *Brume*, *Lanterne*, *Minuit*, *Braise*, *Forêt* et *Épure*. Appliqué au prochain passage du script. Une feuille de style mise à la main dans Authentik reste prioritaire.

## 2. Architecture

### 2.1 Vue d'ensemble

![Vue d'ensemble : les points d'entrée, Traefik qui répartit le trafic web, les trois familles de services (accès libre, derrière Authentik, derrière le VPN), le DNS Pi-hole et l'entretien automatique.](ArrMada_Documentation_images/architecture.svg "Architecture d'ArrMada")

Quatre idées suffisent pour comprendre le navire :

- **Chaque service vit dans sa boîte** (un *conteneur*). Toutes les boîtes appartiennent à l'utilisateur `user`, pas à root : les commandes qui les touchent se tapent donc en `user` (5.1).
- **Un aiguilleur reçoit toutes les adresses web** (Traefik) et envoie chacune vers le bon service. Les services sensibles passent d'abord par le **contrôle d'identité** (Authentik) : on se connecte une fois, toutes les portes s'ouvrent.
- **Les téléchargements sortent par le VPN.** qBittorrent, Prowlarr et Bindery n'ont pas d'autre accès à Internet : si le VPN tombe, ils s'arrêtent au lieu de sortir à découvert.
- **Le serveur est l'annuaire de la maison** (Pi-hole) : il donne l'adresse des services et jette les publicités.

### 2.2 Services

Tableau : Liste des services et de leurs adresses

| Service | Adresse | Rôle |
|---|---|---|
| Homer | http://jollyrogerNN.local | Page d'accueil, état des services |
| Le Pont | http://pont.jollyrogerNN.home | Interface unifiée : films, séries, musique, applis de la maison ; suivi du serveur dans « Plus » (1.3) |
| Authentik | http://auth.jollyrogerNN.home | Comptes et connexion unique |
| Jellyfin | http://jellyfin.jollyrogerNN.home | Films, séries, TV en direct (Freebox ou Internet) |
| Seerr | http://seerr.jollyrogerNN.home | Demandes de films et de séries |
| Navidrome | http://navidrome.jollyrogerNN.home | Musique et radios |
| Plex *(facultatif)* | http://plex.jollyrogerNN.home | Films et séries, avec un compte plex.tv (4.7) |
| Airsonic *(facultatif)* | http://airsonic.jollyrogerNN.home | Musique, interface classique (4.7) |
| Calibre-Web | http://calibreweb.jollyrogerNN.home | Livres |
| Invidious | http://invidious.jollyrogerNN.home | YouTube sans pub |
| MeTube | http://metube.jollyrogerNN.home | Télécharger une vidéo ou sa musique |
| Radarr / Sonarr / Lidarr | http://radarr. / sonarr. / lidarr.jollyrogerNN.home | Films / séries / musique |
| Bindery | http://bindery.jollyrogerNN.home | Livres (suivi d'auteurs) |
| Prowlarr | http://prowlarr.jollyrogerNN.home | Sites de recherche (4.13) |
| qBittorrent | http://qbittorrent.jollyrogerNN.home | Téléchargements, par le VPN |
| autobrr | http://autobrr.jollyrogerNN.home | Torrents gratuits pour le ratio (4.13) |
| Uptime Kuma | http://kuma.jollyrogerNN.home | Surveillance |
| Portainer | http://portainer.jollyrogerNN.home | Redémarrer ou inspecter un service |
| Pi-hole | http://pihole.jollyrogerNN.home/admin/ | Annuaire et blocage des pubs |
| Appareils | http://appareils.jollyrogerNN.home | Qui a le droit d'entrer (4.2) |
| Réglages | http://reglages.jollyrogerNN.home | Les options du serveur (4.10) |

Jellyfin et Invidious s'ouvrent sans connexion depuis la maison. Les outils du capitaine (Réglages, Appareils, Radarr…) sont réservés aux administrateurs.

**Adresses de secours.** Quand un appareil n'utilise pas le serveur comme annuaire (manuel de l'équipage, 1), l'accueil ouvre les services par une adresse de secours, de la forme `http://192.168.1.X:81xx`. Elles marchent sans aucun réglage, mais sans connexion unique : chaque service demande son mot de passe (`admin`). Le capitaine n'a pas à les retenir, l'accueil s'en charge.

Tableau : Adresses de secours (sans DNS)

| Port | Service |
|---|---|
| 8096 / 32400 | Jellyfin / Plex *(facultatif)* |
| 8102 / 8103 / 8104 / 8105 | Navidrome / Calibre-Web / Invidious / Seerr |
| 8106 / 8107 / 8108 / 8109 | MeTube / Radarr / Sonarr / Lidarr |
| 8110 / 8111 / 8117 / 8118 | Bindery / Bazarr / Prowlarr / Airsonic *(facultatif)* |
| 8112 / 8113 | Réglages / Appareils |
| 8114 / 8115 / 8116 | Uptime Kuma / Portainer / Pi-hole |
| 8080 | qBittorrent |

### 2.3 Emplacements

Trois dossiers suffisent à s'y retrouver :

Tableau : Emplacements des fichiers sur le serveur

| Dossier | Ce qu'il contient |
|---|---|
| `/srv/media/` | **Les médias** : `films` (par genre), `series`, `musique`, `livres` (rangé par Calibre, n'y touchez pas), `livres-par-genre` (le même, par genre puis auteur), `youtube`, et `downloads` pour les téléchargements en cours. Avec des disques d'appoint (4.11), ce dossier montre tous les disques réunis |
| `/srv/containers/` | **La configuration** de chaque service, et `.env.generated`, qui contient les mots de passe et clés générés (à sauvegarder, à ne jamais publier) |
| `/etc/arrmada/` | **Les réglages faits sur la page Réglages**, et les identifiants du NAS (root seul) |

La liste complète des fichiers installés est en annexe A.

### 2.4 La carte du script : le plan de construction du navire

Le script fait plus de 13 000 lignes. Inutile de les garder en tête : il suffit de savoir **dans quel ordre il travaille** et **où chercher**. Il se lit de haut en bas, en 13 parties, chacune ouverte par un bandeau numéroté (`# 6. SERVICE SYSTEMD UTILISATEUR`…) ; `grep -n '^# [0-9]' Projet_ArrMada_deploy-stack.sh` les liste.

![Le script en coupe. En bleu, il prépare la machine ; en vert, il écrit les fichiers et les tâches ; en rouge, il démarre et règle les applis ; en gris, il vérifie et rend compte. Les deux plus grosses parties sont les tâches automatiques (6) et le réglage des applis par leurs API (8).](ArrMada_Documentation_images/carte-script.svg "Le script en coupe")

Tableau : Les 13 parties du script, dans l'ordre où elles s'exécutent

| Partie | Ce qu'elle fait | Ce qu'elle laisse derrière elle |
|---|---|---|
| 0. Réglages | Le schéma de la page Réglages, puis la CONFIG : chaque option avec sa valeur par défaut et son explication. Les valeurs choisies sur la page (`/etc/arrmada/reglages.conf`) passent devant | Rien : tout est lu à chaque lancement |
| 1. Système | Paquets Debian, mDNS (`.local`), pare-feu, mémoire compressée, réseau, disques, journaux | Le pare-feu et la commande `appareils` |
| 2. Podman sans root | Prépare le compte `user`, qui fait tourner tous les conteneurs | — |
| 3. Arborescence et secrets | Dossiers de `/srv/containers`, mots de passe et clés API (créés une fois, puis gardés), page Réglages et ses boutons, Tailscale | `.env.generated`, `arrmada-reglages`, `arrmada-alimentation` |
| 3b. Stockage | Disques USB, NAS d'appoint, collection d'un NAS, cale réunie (mergerfs), partages « Livres » et « Bibliothèque » | `arrmada-stockage`, `arrmada-nas`, `/etc/samba/smb.conf` |
| 4. Préconfiguration | Réglages de qBittorrent et de Pi-hole avant leur premier démarrage, message d'accueil du terminal, page d'accueil Homer | `/srv/containers/homer/`, `/etc/update-motd.d/20-arrmada` |
| 5. Le plan des conteneurs | Écrit `docker-compose.yml` : chaque service, ses dossiers, ses ports, son réseau (VPN ou non) | `/srv/containers/docker-compose.yml` |
| 6. Les tâches automatiques | Écrit les petits scripts qui travaillent ensuite seuls, avec leurs minuteries : mises à jour, ménage, rangements, découvertes, garde-fous du VPN, bandeau, alertes, santé des disques, bilan de santé | `/srv/containers/scripts/`, `/usr/local/sbin/`, minuteries (annexe A) |
| 7. Lancement | Télécharge les images manquantes, démarre la stack | Les conteneurs en marche |
| 8. Réglage des applis | Parle à chaque appli par son API : comptes, liaisons (Prowlarr vers les \*Arr, \*Arr vers Jellyfin…), bibliothèques, profils, TV, Seerr, Uptime Kuma, puis Authentik | Les applis prêtes à servir |
| 8b. Tests de bout en bout | Une trentaine d'essais avec de vraies œuvres libres (annexe B) | Le verdict, dans le résumé |
| 8z. Démo | Pose ou retire les œuvres de démonstration | — |
| 9. Résumé final | Adresses, mot de passe, avertissements, relecture du code | Le résumé à l'écran et dans le journal |

**Cinq règles qui valent partout :**

- **Il vérifie avant d'agir** et ne fait que la différence : jamais de doublon. Quelques réglages ne sont posés qu'une fois, pour respecter les retouches faites à la main (noté dans `/etc/arrmada/*.fait`). Il ne redémarre la stack que si ce que lisent les conteneurs a changé.
- **Il écrit d'autres scripts** (22 aujourd'hui), avec leurs minuteries : ce sont eux qui font le travail quotidien. On peut les lire et les corriger sur place, mais le prochain passage les réécrit.
- **Un seul passage à la fois**, grâce au verrou `/run/arrmada-deploy.pid`.
- **Il ne se tait jamais sur une erreur** : il s'arrête en donnant la ligne et la commande en cause. Les soucis sans gravité deviennent des avertissements (`[WARN]`), repris dans le résumé.
- **Il montre où il en est** : `[23/50 ~46%]`, à l'écran comme sur la page Réglages.

Tableau : Où regarder quand quelque chose cloche

| Le souci | La partie | Le bon réflexe |
|---|---|---|
| Une option manque ou se comporte mal sur la page Réglages | 0, puis `arrmada-reglages` | `/var/log/arrmada-reglages.log` (root) |
| Un appareil n'accède à rien | 1 | `appareils` (4.2) |
| Un disque ou le NAS n'apparaît pas | 3b | `arrmada-stockage etat`, `arrmada-nas etat` |
| L'accueil ou le message du terminal s'affichent mal | 4 | Relancer le script, puis Ctrl+F5 |
| Un service ne démarre pas, un dossier manque dans un conteneur | 5 | `docker-compose.yml`, `podman logs <service>` |
| Une tâche de nuit n'a pas tourné | 6 | `systemctl --user list-timers` (en `user`), annexe A |
| Une appli est mal réglée ou mal reliée aux autres | 8 | Le résumé de fin, puis l'appli elle-même |
| Un test de fin échoue | 8b | Le message du test dit quoi regarder (annexe B) |
| Quelque chose cloche, sans savoir quoi | — | `arrmada-doctor-doctor` (5.5) |

> Pour retrouver une fonction ou un réglage : `grep -n 'MOT' Projet_ArrMada_deploy-stack.sh`. Les noms des réglages (`MAJ_SURVEILLEES`…) et des scripts générés (`films-rangement.sh`…) sont les meilleurs points d'entrée ; chacun est précédé d'un commentaire qui explique quoi et pourquoi.

## 3. Installation

### 3.1 Prérequis

- Un PC avec 4 Go de mémoire (8 conseillés), relié à Internet, **par un câble** de préférence : le Wi-Fi marche aussi, mais un film en haute qualité y passe moins bien. Voir *Choisir le matériel* ci-dessous.
- Testé sur **Debian 13** (une distribution proche, comme Ubuntu et ses dérivées, devrait aussi convenir, sans garantie), installée avec un compte utilisateur (celui créé à l'installation : il fera tourner les services) et un nom de machine définitif, par exemple `jollyroger01` : toutes les adresses en dérivent.
- **Une Freebox, idéalement.** ArrMada a d'abord été pensé, développé et testé pour un usage personnel, en France, derrière une Freebox, qui offre des réglages nettement plus avancés que les box des autres fournisseurs. Beaucoup d'adaptations ont été faites pour le rendre public, mais avec une autre box, certaines fonctions (TV en direct, blocage de la pub sur tout le réseau, adresses des services) ne sont pas garanties (voir 3.6). Si votre box est trop bridée, un routeur du commerce branché derrière elle devrait permettre de contourner ses limites ; seule la TV en direct reste réservée à la Freebox.
- Facultatif : un abonnement **VPN** (PIA conseillé, 4.12). Sans VPN, le navire tourne en mode libre uniquement.
- Facultatif : un compte **Tailscale** (accès à distance, 3.7).

#### Choisir le matériel : la seconde vie d'un PC

ArrMada a été pensé pour un **PC de récupération** : la tour de bureau qui dort au grenier, ou mieux, un **mini PC** reconditionné, ces petits boîtiers que les entreprises renouvellent par palettes entières. Ils ne coûtent presque rien, ne font pas de bruit, et leur processeur Intel sait convertir plusieurs films à la fois (*Quick Sync*).

> Le bon navire n'est pas le plus gros, c'est celui qui tient la mer sans réveiller tout l'équipage la nuit. Une ancienne tour de jeu avec trois ventilateurs à LED fait aussi l'affaire, mais elle vous le fera entendre (et payer).

**Rassurant : regarder un film ne coûte presque rien au serveur.** Les TV, téléphones et tablettes récents lisent les films tels quels : le serveur se contente d'envoyer le fichier. Quatre films en même temps, c'est quelques pour cent de son processeur. Il ne travaille vraiment que pour un appareil trop ancien, qui ne sait pas lire le fichier : il doit alors le convertir à la volée.

Tableau : Matériel conseillé

| | Minimum | Recommandé (famille de 4) |
|---|---|---|
| Processeur | Testé sur un Intel de 2017 (Pentium G4560T) ; plus ancien, voir ci-dessous | Intel de 8e à 10e génération (i5-8500T…) ou mini PC Intel N100 |
| Mémoire | 4 Go (le script installe alors une version légère) | 8 Go |
| Disques | SSD 120 Go + 1 To pour les médias | SSD 256 Go + 2 To ou plus pour les médias |
| Films en même temps | 1 à 2 | 4 sans effort |
| Exemples | n'importe quel PC de bureau de 2017 ou à peu près | Dell OptiPlex Micro, HP ProDesk Mini, Lenovo ThinkCentre Tiny, ou un mini PC N100 neuf |
| Budget | ce qui traîne au grenier | ~100 à 200 €, hors disques |

Quelques repères :

- **La place** : un film pèse 1 à 4 Go, une saison de série 5 à 10 Go. Avec 2 To, la famille a de quoi voir venir, d'autant que le ménage automatique (4.5) fait de la place tout seul. Plus tard, un disque USB agrandit la cale en deux minutes (4.11).
- **Le SSD** pour le système est le meilleur investissement de la liste : les applis détestent les disques lents.
- **La consommation** : un mini PC coûte ~15 à 35 € d'électricité par an, une vieille tour de jeu ~90 à 175 €. Le PC « gratuit » du grenier peut coûter un abonnement de streaming par an.
- **Un PC plus ancien** devrait aussi faire l'affaire. Sa seule limite, convertir les films pour les appareils qui ne savent pas les lire directement, est facultative.
- **Processeur ARM** (Raspberry Pi 5, mini PC ARM) : non testé. En 64 bits, avec 8 Go de mémoire et un SSD (pas de carte SD, qui s'use vite), ça devrait fonctionner ; mais la conversion des films s'y fait par le processeur, donc lentement. Les systèmes ARM 32 bits (Raspberry Pi 3, ou Pi 4 en 32 bits) ne sont pas compatibles. Machine virtuelle de Freebox : celle de l'Ultra (2 Go de mémoire au plus) est trop juste, et les Ultra les plus récentes n'ont même plus de machines virtuelles ; sur une **Delta** dont la barrette de mémoire a été remplacée par une de 8 Go (manipulation que Free ne prend pas en charge), la VM peut recevoir 6 Go et 2 cœurs : ça devrait passer, sans garantie et sans conversion rapide des films.

### 3.2 Préparer le script

Rien à préparer à la main : la commande de l'étape suivante télécharge la dernière version (le script, les manuels en français et en anglais, celui de l'équipage aussi en allemand, espagnol, italien et portugais, avec leurs images) dans `/opt/ArrMada`. Le script copie les manuels sur l'accueil : celui de l'équipage s'ouvre par les menus **Manuel en ligne** et **Manuel PDF** des pages de la famille ; celui du capitaine par les menus **Manuel du capitaine** et **PDF du capitaine** de la page Administration. L'accueil anglais ouvre les manuels anglais (fichiers `-en`).

Rien à modifier dans le script non plus : les réglages se font dans un **assistant**, à l'étape suivante.

### 3.3 Lancer

Sur le serveur, copier-coller **une seule ligne** dans le terminal, selon le système :

**Debian** (mot de passe de root demandé) :

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** et ses dérivées (Linux Mint, Pop!_OS…), ou un Debian installé sans mot de passe de root (votre propre mot de passe demandé) :

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Pour les mises à jour suivantes, le bouton **Mettre à jour** de la page Réglages fait mieux : sauvegarde d'abord, retour automatique en cas d'échec (5.2). Pour installer à la main : décompresser l'archive `ArrMada.tar.gz` de la [page des versions](https://github.com/d3fqon/ArrMada/releases/latest) et lancer `bash Projet_ArrMada_deploy-stack.sh` en root, depuis le dossier obtenu (le script et les manuels doivent rester ensemble, et à demeure : la page Réglages relance le script depuis ce dossier).

#### L'assistant de premier lancement

Au tout premier lancement, le script s'arrête un instant et affiche une adresse, par exemple :

```
   Depuis un ordinateur ou un téléphone de la maison, ouvrez :
      http://192.168.1.X/
```

Ouvrir cette adresse depuis n'importe quel appareil de la maison : une page en quelques étapes demande l'essentiel. Elle parle français ou anglais : elle suit la langue du navigateur, et une liste en haut à droite permet d'en changer à tout moment sans perdre les réponses déjà données.

Tableau : Les questions de l'assistant

| Étape | Ce qu'on y règle |
|---|---|
| 🧭 Cap | Les deux sources, cumulables et comparées sur la page : œuvres libres de droit (cochées d'office) et téléchargements d'œuvres protégées (torrents, en option). Cocher les torrents affiche un avertissement : abonnement VPN à prendre soi-même (ArrMada n'en fournit pas), et responsabilité de l'utilisateur seul, à confirmer par une case pour continuer. Sans téléchargements, l'étape VPN est sautée |
| 🔒 VPN | Avec les téléchargements seulement. Fournisseur (4 proposés, les autres sur la page Réglages), identifiant et mot de passe **OpenVPN** (pour PIA : `p1234567`, pas l'e-mail). Pays de sortie : page Réglages (4.12) |
| 🏠 Équipage | Profil partagé « famille » et comptes personnels, chacun avec son intérêt et son impact (au moins l'un des deux, 4.8) ; mode sourds et malentendants ; météo ; logo de l'accueil (avec aperçu) ; sujet ntfy des alertes, tiré au sort d'avance (5.5) |
| 🎬 Cargaison | Version de la stack (complète ou légère), mode démo, téléchargements automatiques (films à succès, artistes et auteurs suivis), Tailscale (3.7) |
| 📍 Adresse du navire | Adresse prêtée par la box (DHCP, le défaut) ou **fixe** (conseillé : le navire sert d'annuaire DNS à la maison). L'assistant explique pourquoi et propose une adresse fixe calculée d'après celle que la box a prêtée ; on peut en taper une autre. Une case « J'ai compris » fait taire l'avertissement pour de bon (3.5) |

Le mot de passe `admin`, commun à tout le navire, n'est pas demandé : le navire l'invente (un jeu de mots solide et facile à retenir) et l'affiche à la fin de l'installation. Une fois la dernière étape validée, la page se ferme, le script reprend tout seul, et la page prévient quand l'accueil répond.

Les réponses sont rangées dans `/etc/arrmada/reglages.conf`, le même fichier que la page Réglages (4.10), lisible par root seul. Tout se change ensuite sur cette page, sans relancer l'assistant.

**🎵 Clin d'œil.** Cocher les téléchargements (donc le VPN) hisse le pavillon : l'assistant joue en fond le refrain de « Hissons nos couleurs », avec un petit panneau en bas à droite pour régler le volume, couper le son ou arrêter. Le morceau (dans la langue choisie, s'il existe) n'est téléchargé que le temps de l'assistant, puis effacé. La chanson vient du film *Pirates des Caraïbes*, mais à bord elle se lit autrement (le pavillon 🏴‍☠️🎵 du panneau le rappelle en infobulle) :

- 👑 **la reine emprisonnée**, c'est l'Arcom ;
- ⏰ **quand sonne l'heure** : le lancement du script ;
- 🏴‍☠️ **les couleurs qu'on hisse** : le pavillon d'ArrMada ;
- 🤝 **les frères** : tous les autres équipages qui naviguent sous ArrMada ;
- 🕊️ **la liberté et l'âme des pirates qui jamais ne mourra** : le VPN, les torrents et toute la flibuste. Que la loi, elle, réprouve : relire l'avertissement de l'introduction avant de hisser le pavillon noir.

**♻️ Déjà un navire ? (facultatif).** La première page de l'assistant propose de reprendre un navire existant :

- **Une sauvegarde sur un disque USB** (5.3) : branchée avant de lancer le script, elle est trouvée toute seule (machine et date affichées). Deux choix :
  - **Reprendre les réglages** : un *nouveau* navire, sur la base de l'autre. Les réglages de sa page Réglages (VPN, comptes, trackers privés, choix de films…) préremplissent les étapes suivantes : on les vérifie, on change ce qu'on veut ;
  - **Tout remettre (même serveur)** : le serveur *réinstallé* redevient celui de la sauvegarde : comptes, historique de visionnage, réglages des applis, livres. Proposé seulement sur une machine neuve ; le script et les manuels du jour sont gardés. Les films et la musique se retéléchargent, ou reviennent avec leur disque.
- **Un fichier de réglages** : bouton *Exporter les réglages* de la carte 🩺 Santé du navire de l'autre navire (page Réglages). Le plus simple pour monter les serveurs de la famille. ⚠️ Ce fichier contient les mots de passe en clair : l'effacer après usage.

Ce qui est propre à une machine n'est jamais repris : le dossier d'appoint d'un NAS (deux navires ne doivent pas le partager) et la copie hors de la maison.

> Pas de navigateur sous la main, ou installation de toute une flotte ? `Ctrl+C`, écrire soi-même `/etc/arrmada/reglages.conf` (une ligne `NOM=valeur` par réglage ; `LANGUE=fr` suffit pour les œuvres libres seules, qui sont le défaut ; pour les torrents, `TELECHARGEMENTS=true`, `VPN_USER=` et `VPN_PASSWORD=`), puis relancer : l'assistant ne se montre que sur une machine neuve sans ce fichier, ou s'il manque les identifiants du VPN. `ARRMADA_ASSISTANT=non` l'interdit, `ARRMADA_ASSISTANT=oui` le force (refaire les premiers réglages).

#### Installation 100 % automatique (cloud-init)

Sur **Proxmox VE**, plus court encore : dans le shell de l'hôte, `bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"` crée la machine virtuelle (Debian 13 vérifiée, UEFI avec Secure Boot, agent QEMU), la démarre et affiche l'adresse de l'assistant. Ses réglages avancés acceptent aussi un fichier cloud-init rempli (ci-dessous). Une VM plutôt qu'un conteneur LXC : Podman sans root, le pare-feu et Tailscale y demanderaient des privilèges qui annulent l'isolation.

Pour une **machine virtuelle** (Proxmox, VirtualBox, Multipass…), le fichier `cloud-init/arrmada.yaml` du dépôt (`arrmada-en.yaml` en anglais) fait tout au premier démarrage, sans assistant. On y remplit le nom de la machine, le fuseau horaire, le VPN, les prénoms de la famille et, si on veut, une clé Tailscale et une clé SSH. On le donne comme *user data* (Proxmox : onglet Cloud-Init, ou `qm set … --cicustom`) avec une image *cloud* de Debian 13. La machine télécharge alors la dernière version, vérifie son empreinte, écrit `/etc/arrmada/reglages.conf` et lance le script avec `ARRMADA_ASSISTANT=non`. Suivre l'installation : `journalctl -fu arrmada-premier-demarrage`. ⚠️ Ce fichier contient des mots de passe : Proxmox le garde dans ses *snippets*, ne pas le publier.

Compter ensuite 20 à 40 minutes la première fois. Le script installe tout, relie les services entre eux, puis **se teste lui-même** avec de vrais contenus libres de droit (annexe B). À la fin, il affiche les adresses, l'identifiant `admin` et le mot de passe commun à tous les services.

**Le script peut être relancé autant de fois qu'on veut** : il ne recrée rien qui existe déjà, il vérifie et corrige. Si rien de ce que lisent les services n'a changé (réglages, versions) et que tout tourne, il ne les redémarre même pas : la famille peut continuer son film. `ARRMADA_REDEMARRER=oui` force le redémarrage complet.

### 3.4 Après l'installation (une seule fois)

1. **Garder une adresse qui ne change jamais** : adresse fixe (assistant, ou page Réglages, rubrique 📍 Réseau) ou réservation dans la box (3.5).
2. **Régler l'annuaire (DNS) dans la box**, si elle le permet (3.6) : toute la maison passe alors en mode normal (manuel de l'équipage, 1).
3. **Créer les comptes de la famille** dans Authentik (http://auth.jollyrogerNN.home → *Annuaire → Utilisateurs*), et activer les profils Jellyfin (4.8).
4. **Recevoir les alertes** sur son téléphone : installer l'appli ntfy et s'abonner au sujet tiré au sort par l'assistant (5.5), rappelé sur la page Réglages, rubrique 🔔 Alertes.
5. **Tailscale** : avec la clé permanente (3.7), il reste juste à ajouter le serveur comme DNS dans la console Tailscale (*DNS → Nameservers → Custom* : l'adresse du serveur, limitée au domaine `jollyrogerNN.home`). Si le serveur a été réinstallé, supprimer l'ancienne machine du même nom dans la console.
6. **Fermer les inscriptions d'Invidious**, une fois les comptes de la famille créés : page Réglages, rubrique *Famille*.

### 3.5 Une adresse qui ne change jamais : fixe, ou réservée dans la box

Un navire qui change de mouillage à chaque marée, plus personne ne le retrouve. La box prête au serveur une adresse (par exemple `192.168.1.10`), mais elle peut lui en donner **une autre** après une coupure de courant ou un changement de box. Or le navire sert aussi d'**annuaire (DNS)** à la maison : les adresses des services, l'annuaire réglé dans la box (3.6) et les applis des téléviseurs ne le trouveraient plus, jusqu'à la relance du script. Deux façons de jeter l'ancre, au choix.

#### Adresse fixe, posée par ArrMada (conseillé)

Dans l'assistant (étape 📍 *L'adresse du navire*) ou sur la page Réglages (rubrique 📍 **Réseau**), choisir **Fixe**. ArrMada propose une adresse :

- dans le **même réseau** que celle prêtée par la box (par exemple `192.168.1.240` quand la box a prêté `192.168.1.4`) ;
- **en haut de la plage** (…240, ou juste en dessous), là où les box ne distribuent presque jamais d'adresses ;
- **libre** : personne ne répond à cette adresse au moment du choix.

On peut en taper une autre ; une adresse déjà prise par un autre appareil est refusée. En mode Expert, la passerelle (la box) et les annuaires du serveur lui-même se changent aussi (vides : ceux d'aujourd'hui).

**Sans coupure.** La nouvelle adresse répond dès la fin du script ; l'ancienne reste active jusqu'au prochain redémarrage, pour ne couper ni la session SSH ni la page ouverte. Si l'annuaire (DNS) de la box ou d'appareils a déjà été réglé sur l'ancienne adresse, le changer ensuite. Le mieux est donc de choisir l'adresse fixe **dès l'assistant**, avant de régler la box.

Le réglage est écrit là où le système l'attend (NetworkManager, netplan, `/etc/network/interfaces` ou systemd-networkd), avec une copie des fichiers d'origine dans `/etc/arrmada/reseau-avant/`. Revenir à **Donnée par la box (DHCP)** remet tout comme avant, au prochain redémarrage. En ligne de commande (root) : `arrmada-adresse etat`, `arrmada-adresse fixe 192.168.1.240`, `arrmada-adresse dhcp`.

> Une adresse déjà fixée à la main sur le serveur n'est jamais touchée : la rubrique Réseau l'affiche, sans avertissement.

#### Réserver l'adresse dans la box

On garde l'adresse prêtée par la box, et on lui demande de **toujours donner la même** au serveur :

1. Se connecter au serveur (écran ou SSH) : le message d'accueil affiche son **adresse IP** et son **adresse MAC**, avec un avertissement jaune tant que l'adresse n'est pas réservée.
2. Dans l'interface de la box, chercher « bail statique », « réservation d'adresse » ou « IP fixe » (tableau du 3.6), et y ajouter l'adresse MAC et l'adresse IP du serveur.
3. Sur le serveur, taper en root `ip-reservee` : l'avertissement devient un ✓ vert.

**L'avertissement.** Tant que l'adresse vient de la box, l'assistant et la rubrique Réseau de la page Réglages le rappellent, avec un bouton **📌 Passer en adresse fixe** (adresse conseillée préremplie). Une fois la réservation faite, ou le risque assumé, **J'ai compris, ne plus afficher** le fait taire pour de bon, sans relancer le script. Pour le faire revenir : réglage avancé *Avertissement sur l'adresse donnée par la box : lu*, à décocher.

Si un jour l'adresse change malgré tout, le message d'accueil l'affiche en rouge : relancer le script, il remet tout à jour.

### 3.6 Réglages selon votre box (Free, Orange, SFR, Bouygues)

Deux réglages de la box comptent : **réserver l'adresse du serveur** (3.5, sauf si elle est fixe) et **donner le serveur comme annuaire (DNS)** à tous les appareils, pour que toute la maison soit en mode normal (manuel de l'équipage, 1).

Tableau : Box des principaux opérateurs et aide officielle

| Box | Aide officielle (les menus changent souvent) | Mots à chercher | DNS modifiable ? *(novembre 2026)* | TV dans Jellyfin ? |
|---|---|---|---|---|
| **Freebox** (Free) | [assistance.free.fr](https://assistance.free.fr/) | « baux statiques », « DNS » | **Oui** | **Oui** |
| **Livebox** (Orange) | [assistance.orange.fr](https://assistance.orange.fr/) | « adresse IP fixe », « bail DHCP statique » | Non | Non |
| **Box SFR** | [assistance.sfr.fr](https://assistance.sfr.fr/) | « adresse IP fixe », « DHCP » | Non | Non |
| **Bbox** (Bouygues) | [assistance.bouyguestelecom.fr](https://www.assistance.bouyguestelecom.fr/) | « adresse IP fixe », « DHCP » | Non | Non |

**Avec une Freebox**, tout est prévu : ArrMada a été mis au point avec elle. Régler le DNS sur l'adresse du serveur, en IPv4 **et** en IPv6 (sinon certains appareils contournent le serveur et les pubs reviennent).

**Avec une autre box**, le DNS ne peut pas être changé. Ce n'est pas grave : les appareils restent en **mode de secours** et tout fonctionne depuis l'accueil (manuel de l'équipage, 1). Pour aller plus loin, deux solutions, à réserver aux bricoleurs :

- **régler le DNS appareil par appareil**, en lui donnant comme « DNS » l'adresse `192.168.1.X` :
  - **Windows** : [aide de Microsoft](https://support.microsoft.com/fr-fr/windows/paramètres-et-tâches-réseau-essentiels-dans-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9) ; **Mac** : [aide d'Apple](https://support.apple.com/fr-fr/guide/mac-help/mh14127/mac) ;
  - **iPhone, iPad** : *Réglages → Wi-Fi →* (i) *→ Configurer le DNS → Manuel* ;
  - **Android** : plus délicat : il faut aussi fixer l'adresse du téléphone (*Wi-Fi → réseau → Paramètres IP : Statique*), en choisissant une adresse que la box ne distribue pas.

  > ⚠️ **Attention aux ordinateurs portables.** Réglé à la main, le DNS les suit partout : au travail, à l'hôtel ou chez des amis, plus aucun site ne s'ouvrirait. Il faut alors le remettre en « automatique ». Dans le doute, ne touchez à rien : le mode de secours marche très bien. Sur un téléphone, le réglage ne concerne que le Wi-Fi de la maison.
- **ajouter son propre routeur Wi-Fi** derrière la box : la plupart laissent choisir le DNS qu'ils distribuent.

Si la box ne sait même pas réserver une adresse : adresse fixe posée par ArrMada (3.5).

### 3.7 Tailscale : la clé permanente

Tailscale est le chemin secret du capitaine : il lui permet de rejoindre le serveur depuis n'importe où, sans rien ouvrir sur Internet. Pour faire entrer un serveur, il faut une **clé**. Les clés ordinaires expirent au bout de 90 jours ; la **clé permanente**, elle, n'expire jamais, sert pour tous les serveurs, et le serveur qu'elle fait entrer ne se déconnecte plus.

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

Dans la console, le serveur apparaît alors avec l'étiquette `tag:arrmada` et « Expiry disabled ». Si la clé est un jour perdue, les serveurs déjà connectés le restent : il suffit d'en créer une nouvelle pour les prochaines installations.

#### Prêter le NAS à un autre navire

Le stockage en ligne coûte cher ; le disque d'un NAS, beaucoup moins. L'ArrMada d'une autre maison (ou demain un serveur loué, avec la future version ArrMageddOn : chapitre 7) peut ranger ses films sur le NAS de la maison, à travers Tailscale :

1. Ici, page **Réglages**, rubrique 🛰️ **Accès à distance** : **Prêter le NAS à un autre navire**, avec l'adresse IP du NAS (ex. `192.168.1.20`). Avec la clé permanente ci-dessus, la route est approuvée d'office (`autoApprovers`) ; sinon : console Tailscale → **Machines** → ce serveur → **Edit route settings**.
2. Sur le NAS : un dossier **à part** pour l'autre navire (ex. `arrmageddon`), et un compte qui peut y écrire.
3. Sur l'autre navire : **dossier d'appoint** `//192.168.1.20/arrmageddon` (ou **Tout sur le NAS**), puis **🧪 Tester**. Il accepte la route tout seul : l'adresse du NAS est hors de son propre réseau.

Ce qui passe : les seuls ports de partage (SMB, NFS v4, SFTP) vers les seules adresses prêtées, et seulement depuis Tailscale. Le reste du réseau de la maison reste fermé. Le NAS voit ce serveur-ci : en NFS, c'est son adresse qu'il faut autoriser.

**Un dossier par navire.** Deux Radarr qui rangent les mêmes films se contrediraient (doublons, renommages, ménage). Chacun garde son dossier ; pour **voir** les films de l'autre, il les met en **Collection** (lecture seule, 4.11).

**Le débit, c'est la box.** Un film regardé depuis le serveur loué part du NAS par l'envoi (*upload*) de la box : la fibre suffit largement (une vidéo 4K, c'est 25 à 40 Mb/s), l'ADSL non. La configuration et les téléchargements en cours restent sur le serveur loué ; seuls les films finis voyagent.

## 4. Configuration et réglages supplémentaires

**Le plus simple : la page Réglages** (4.10). Elle rassemble les options courantes avec des interrupteurs et des menus, et relance le script toute seule. Les tableaux de ce chapitre donnent, pour les curieux, le nom de chaque option dans la section **CONFIG** du script ; on peut aussi les y modifier, puis relancer le script.

### 4.1 Réseau et accès

Rien à régler d'ordinaire : le script détecte le réseau de la maison et choisit les adresses tout seul.

Tableau : Réglages réseau et accès

| Variable | Défaut | Effet |
|---|---|---|
| `SSO_DOMAIN` | `<nom de la machine>.home` | Fin des adresses des services |
| `ADMIN_PASSWORD` | vide (généré) | Mot de passe du compte `admin` ; le renseigner le change partout (5.4) |
| `TAILSCALE_ENABLED` | `true` | Accès à distance (3.7) |

**Pourquoi deux sortes d'adresses ?** Le serveur s'annonce lui-même sur le réseau sous son nom, `jollyrogerNN.local` : ça marche partout sans réglage, mais ce mécanisme ne connaît qu'un nom par machine. Chaque service a donc en plus sa propre adresse en `.home` (`jellyfin.jollyrogerNN.home`…), que seul l'annuaire du serveur connaît.

![Le DNS du serveur répond aux noms des services et laisse les publicités sans réponse.](ArrMada_Documentation_images/dns-annuaire.svg "Le DNS, l'annuaire du bord")

Tableau : Adresses en .local et en .home

| | `jollyrogerNN.local` | `<service>.jollyrogerNN.home` |
|---|---|---|
| Ce que c'est | le **serveur** lui-même | **un service** à bord |
| Exemples | l'accueil, le dossier `\\jollyrogerNN.local\Livres`, `ssh root@jollyrogerNN.local` | `http://jellyfin.jollyrogerNN.home` |
| Réglage nécessaire | **aucun** | l'appareil doit utiliser le serveur comme DNS (manuel de l'équipage, 1) |
| Connexion unique | non | **oui** |

![À gauche, le navire crie son nom sur le quai : aucun réglage, mais un seul nom. À droite, l'annuaire du port donne l'adresse de chaque service : il faut que l'appareil le consulte (DNS), et chaque service a alors sa propre adresse.](ArrMada_Documentation_images/local-home.svg ".local ou .home")

En cas de doute, `http://jollyrogerNN.local` : l'accueil s'occupe du reste.

### 4.2 Pare-feu par appareil — commande `appareils`

Le serveur n'ouvre ses portes qu'aux appareils **autorisés** de la maison. Les nouveaux venus sont triés tout seuls, chaque minute, d'après leur fabricant : un téléphone ou un PC est autorisé, un objet connecté (TV, prise, caméra) n'a droit qu'à l'annuaire, un fabricant inconnu est marqué « À vérifier ».

Pour corriger le tri : la page **Appareils** (http://appareils.jollyrogerNN.home), un bouton Autorisé / Bloqué par appareil.

![La page Appareils : filtres en haut, un bouton Autorisé / Bloqué par appareil. « À vérifier » = fabricant inconnu, à trancher à la main.](ArrMada_Documentation_images/appareils.png "La page Appareils (pare-feu par appareil)")

La même chose en ligne de commande (root) :

```bash
appareils                                   # la liste
appareils autoriser 192.168.1.50 "PC salon"
appareils bloquer   192.168.1.60
```

### 4.3 Qualité et langue des téléchargements

**Films et séries** : en **français**, dans une qualité qui suit la **taille du disque** (politique de stockage, 4.5) : 720p léger sous 500 Go, 720p sous 2 To, jusqu'en 1080p au-delà. Sur un petit disque, des fichiers plus légers gardent **beaucoup plus de films** ; sur un grand, l'image est plus belle. Jamais de 4K ni de version filmée au cinéma. Page Réglages, rubrique *Films et séries*.

**Mieux vaut un gros fichier que pas de film du tout** : quand aucune version n'existe dans la qualité choisie (fréquent pour les documentaires et les films d'auteur), le 1080p est pris en **dernier recours**. Si la qualité choisie sort plus tard, le fichier est remplacé une fois par cette version plus légère : le disque récupère sa place, et personne n'a attendu pour voir le film. Les 1080p sont classés tout en bas du profil « ArrMada VF », sous les 720p.

Tableau : Réglages de qualité et de langue des téléchargements

| Variable | Défaut | Effet |
|---|---|---|
| `QUALITY_ALLOW_1080P` | `auto` | `auto` : selon la politique de stockage (720p léger sous 500 Go, 720p sous 2 To, 1080p au-delà). `leger` : 720p HDLight ou x265, plafonné (~1 à 2,5 Go par film), qualité DVD à défaut. `false` : 720p (~1,5 à 4 Go par film). `true` : jusqu'en 1080p (~4 à 10 Go). `sd` : qualité DVD (~1 Go) |
| `QUALITE_SECOURS_1080P` | `true` | 1080p en dernier recours quand la qualité choisie (720p ou DVD) est introuvable, remplacé ensuite si elle sort. `false` : attendre la qualité choisie, quitte à ne jamais rien télécharger |
| `PREFER_HEVC` | `true` | Préfère les fichiers HEVC : 40 % plus légers à qualité égale, lus par tous les appareils récents |
| `VF_ONLY` | `true` | Uniquement les versions françaises (VFF de préférence) ; jamais de VOSTFR |
| `SERIES_VO_SECOURS` | `true` | Une série sans aucun épisode en VF au bout de `SERIES_VO_JOURS` jours (21) passe en VO sous-titrée français (profil « ArrMada VO », sous-titres par Bazarr, affichés seulement quand l'audio n'est pas en français). La VF reste préférée : à sa sortie, elle remplace la VO d'elle-même |

![Radarr, Paramètres → Profils : le profil « ArrMada VF » (720p ; 1080p en plus si activé, ou en dernier recours).](ArrMada_Documentation_images/radarr-profils.png "Radarr : profil de qualité « ArrMada VF »")

**Musique** : les artistes suivis arrivent en **qualité CD** (FLAC), les autres en **MP3 de bonne qualité**, qui ménage le disque.

Tableau : Réglages de qualité de la musique

| Variable | Défaut | Effet |
|---|---|---|
| `MUSIQUE_QUALITE_SUIVIS` | `flac` (`mp3` en Mini) | Artistes suivis : `flac` (qualité CD, ~350 Mo par album) ou `mp3` |
| `TAILLE_FICHIERS` | `auto` | `auto` : fichiers plafonnés en Mini (et en 720p léger : ~2,6 Go au plus pour un film de 2 h, ~1 Go l'épisode) et en Économe (~4,2 Go par film) ; `non` : tailles d'origine de Radarr et Sonarr (jusqu'à ~12 Go pour un 720p). Mode Expert |
| `MUSIQUE_QUALITE_AUTRES` | `mp3` | Les autres artistes : `mp3` (~100 Mo par album) ou `flac` |

### 4.4 Films et séries automatiques

Le serveur ajoute tout seul les **gros succès** du moment (liste « populaires » de TMDb, bien notés et très votés), dès leur sortie en VOD ou Blu-ray. Un film supprimé par le ménage ne revient jamais.

Tableau : Réglages des films automatiques (blockbusters)

| Variable | Défaut | Effet |
|---|---|---|
| `BLOCKBUSTERS_ENABLED` | `true` | Ajout automatique des gros succès |
| `BLOCKBUSTERS_MIN_VOTES` | selon la politique | Nombre de votes minimum (plus haut = seulement les très gros succès) : 5000 sur un petit disque, 1000 sur un très grand (4.5) |
| `BLOCKBUSTERS_MIN_RATING` | selon la politique | Note minimale sur 10 : de 7 sur un petit disque à 5,5 sur un très grand |
| `BLOCKBUSTERS_IMDB_POPULAR` | selon la politique | Ajoute la liste « IMDb Popular » (100 films, sans filtre) : seulement à partir de 3,5 To |

**Les séries à succès**, elles, sont **préparées mais pas activées** : une série pèse vite 10 à 40 Go, bien plus qu'un film. Une fois cochées (page Réglages, rubrique *Films et séries*), le serveur regarde chaque matin les séries diffusées ces deux dernières semaines (d'après TVmaze, un site public) et ne retient que les **nouvelles** séries (lancées il y a moins de 3 ans : pas les 37 saisons des Simpson), **très regardées et bien notées**. Seule la **première saison** est cherchée : si la famille accroche, elle demande la suite dans Seerr.

Tableau : Réglages des séries automatiques

| Variable | Défaut | Effet |
|---|---|---|
| `SERIES_POPULAIRES` | `false` | Ajout automatique des séries à succès |
| `SERIES_POPULAIRES_NOTE` | `7.5` | Note minimale sur 10 |
| `SERIES_POPULAIRES_POPULARITE` | `90` | Popularité minimale sur 100 (plus haut = seulement les séries dont tout le monde parle) |
| `SERIES_POPULAIRES_PAR_SEMAINE` | `2` | Nouvelles séries par semaine, au plus |
| `SERIES_POPULAIRES_PLACE` et `_UNITE` | `20` `%` | Place maximale des séries automatiques, en % du disque des médias (90 au plus) ou en Go |
| `SERIES_POPULAIRES_MENAGE` | `true` | Ménage des séries automatiques (ci-dessous) |
| `SERIES_POPULAIRES_JOURS` | `30` | Une série jamais commencée repart au bout de N jours |

**Une place plafonnée, et son propre ménage.** Les séries automatiques ont droit à une part du disque, 20 % par défaut (ou un nombre de Go). Quand il reste moins de 20 Go sous ce plafond, plus aucune nouvelle série n'arrive. Toutes les deux heures, un ménage (`series-menage`) passe sur ces seules séries :

1. une série que **personne n'a commencée** au bout de 30 jours repart ;
2. si le plafond est dépassé (les épisodes continuent d'arriver), les **moins regardées** partent : jamais commencées d'abord, puis celles abandonnées depuis le plus longtemps, jusqu'à redescendre à 90 % du plafond, trois au plus par passage.

Une série regardée ces 14 derniers jours, ou arrivée depuis moins d'une semaine, n'est jamais supprimée ; si toutes sont dans ce cas et que le plafond est largement dépassé, une alerte le dit. Les séries **demandées** (Seerr, ajout à la main) ne sont jamais touchées. Pour garder une série automatique, retirer son étiquette `serie-auto` dans Sonarr. Le **mode essai** du ménage des films (4.5) vaut aussi ici. État détaillé, en `user` : `python3 /srv/containers/scripts/series-menage.py etat`.

Chaque série n'est proposée à Sonarr que deux semaines : supprimée ensuite, elle ne revient pas. Pour en supprimer une avant, cocher *Ajouter une exclusion de liste* dans la fenêtre de suppression de Sonarr.

> Vous restez responsable de ce que vous téléchargez : selon le pays, télécharger des œuvres protégées sans autorisation est illégal.

### 4.5 Ménage automatique du disque

Toutes les deux heures, le serveur fait de la place, dans cet ordre :

1. il supprime les **nanars** jamais regardés (films mal notés) ;
2. puis les films **jamais regardés depuis longtemps** ;
3. si le disque est encore trop plein, les films **les moins regardés**, jusqu'à retrouver de la marge. S'il est presque plein malgré tout, une alerte part sur les téléphones (5.5).

Les séries automatiques ont leur propre ménage (4.4). Les films très bien notés reçoivent l'étiquette **classique** dans Radarr : ceux-là ne sont **jamais** supprimés. On peut la poser à la main sur un film qu'on veut garder. Seuils et délais : page Réglages, rubrique *Ménage du disque*, ou variables `CLEANUP_*` du script. La page **Aide** de l'accueil rappelle les règles en vigueur.

**Ménage actif d'emblée, plus ou moins ferme.** Le ménage automatique est allumé dès l'installation. Son **intensité** (réglage *Intensité du ménage*) suit la politique de stockage : **ferme** sur un petit disque, où la place doit tourner pour laisser entrer des nouveautés, **douce** sur un grand, où l'on garde. Elle donne leurs valeurs par défaut aux réglages avancés de la rubrique ; un réglage changé à la main l'emporte. En haut de la rubrique, un encadré rappelle l'intensité en vigueur.

Tableau : Intensités du ménage

| Intensité | Films jamais vus partis au bout de | Nanars : note sous | … au bout de | Suppressions au plus par passage | Jamais un film de moins de |
|---|---|---|---|---|---|
| Ferme | 60 jours | 6/10 | 14 jours | 10 | 21 jours |
| Normale | 90 jours | 5,5/10 | 21 jours | 5 | 30 jours |
| Douce | 240 jours | 5/10 | 45 jours | 3 | 60 jours |

**Chaque ménage est une option**, qu'on active ou non sur la page Réglages (rubrique *Ménage du disque*) : le ménage quand le disque se remplit, la suppression des films jamais regardés, celle des nanars. Le ménage ne passe que par Radarr, Sonarr et Lidarr : il ne supprime **que ce qu'ils gèrent**, jamais un fichier posé à côté, jamais la collection d'un NAS en lecture seule.

**Supprimer, c'est vraiment libérer.** Un film téléchargé par torrent existe deux fois sous le même nom (lien physique) : dans la bibliothèque et dans le dossier des téléchargements, d'où il continue à partager. Le retirer de la bibliothèque seul ne rendrait donc rien au disque. Le ménage retire le film **avec son torrent** ; et tant que ce torrent doit encore partager (partage minimum d'un tracker privé), il garde le film et passe au suivant, puisque le supprimer ne libérerait rien. *(Avant la version 1.9, disque plein, le ménage pouvait ainsi vider la bibliothèque sans gagner un octet.)*

**Les copies orphelines.** À chaque passage, même ménage désactivé, le navire cherche ce qui occupe le dossier des téléchargements **sans être dans la bibliothèque** : torrent dont le film, l'épisode ou l'album a été retiré, import bloqué ou en échec, fichier qu'aucun torrent ne tient plus. D'abord, il essaie de le **remettre dans la bibliothèque** (Radarr, Sonarr ou Lidarr le reconnaissent s'ils l'attendent) ; sinon, il le retire, jamais avant la fin du partage minimum d'un tracker privé, ni une copie de la réserve d'archive (4.13). Réglage *Copies orphelines* (rubrique 🧹 Ménage du disque).

**Les fichiers illisibles.** Chaque film, épisode et morceau est lu une fois, puis de nouveau s'il change (environ 400 par passage) : un fichier vide, coupé avant la fin (téléchargement interrompu) ou à l'en-tête cassé deux passages de suite est retiré par son appli, qui en cherche une autre version. Un fichier qu'aucune appli ne suit est seulement signalé. Réglage *Fichiers illisibles*. Le bilan des deux (remis, retirés, en attente, illisibles) s'affiche dans la case **Maintenant** du ménage, avec le détail.

**Tout sur le NAS** (4.11) : « plein » ne veut plus dire « NAS plein », car le NAS garde aussi les photos et les documents de la famille. Le ménage compare ce qu'occupent les médias d'ArrMada à la **place accordée** à ArrMada sur le NAS (réglage *Place accordée à ArrMada sur le NAS*). Sans place accordée (0), il ne supprime rien pour faire de la place ; les deux autres ménages suivent leurs propres réglages.

> **Voir avant de supprimer** : page Réglages, onglet **🗄️ Disques**, rubrique **🧹 Ménage du disque** : en haut, bouton **🔍 Aperçu** ; les règles sont juste en dessous. Le ménage fait un passage à blanc et affiche la liste des films qui partiraient, la place gagnée pour chacun et au total, et le remplissage du disque face aux seuils. **Lancer le ménage** le fait pour de vrai, après confirmation (« Supprimer 12 films, environ 85 Go ? »), même en mode essai. Les ménages automatiques qui suppriment quelque chose s'y affichent aussi. Le **mode essai** (même rubrique) rend tous les passages automatiques « à blanc » : la liste s'affiche en haut de la rubrique, rien n'est supprimé.

#### Politique de stockage : tout suit la taille du disque

Le script mesure les disques des médias et choisit une **politique de stockage** (onglet **🗄️ Disques**, rubrique **🥧 Quotas du disque**, réglage *Politique de stockage*, sur *Automatique* par défaut). Elle règle d'un coup la qualité des téléchargements (4.3), les films à succès (4.4), le seuil et l'intensité du ménage, et les quotas ci-dessous. L'idée : sur un petit disque, des fichiers plus légers et des films à succès **moins nombreux mais mieux notés**, pour garder un choix de films aussi vaste que possible ; sur un grand, de la belle image et beaucoup plus de titres. On peut forcer une autre politique, et tout réglage changé à la main l'emporte (« remettre par défaut » le rend à la politique).

Tableau : Politiques de stockage selon la taille des disques

| Politique | Disques | Qualité | Films à succès (votes, note) | Ménage (seuil, intensité) |
|---|---|---|---|---|
| Mini | moins de 500 Go | 720p léger (~1,4 Go par film), DVD à défaut | 8000 votes, 7,3/10 | 80 %, ferme |
| Économe | 500 Go à 2 To | 720p | 5000 votes, 7/10 | 85 %, ferme |
| Normal | 2 à 4 To | jusqu'en 1080p | 3000 votes, 6,5/10 | 85 %, normale |
| Généreux | 4 à 8 To | jusqu'en 1080p | 2000 votes, 6/10, + IMDb Popular | 88 %, douce |
| Archive | 8 To et plus | jusqu'en 1080p | 1000 votes, 5,5/10, + IMDb Popular | 90 %, douce |

Les seuils sont en To « du commerce » : un disque vendu 4 To affiche un peu moins (~3,9 To) une fois formaté, et compte bien comme 4 To. Un encadré en haut de la rubrique montre la taille mesurée, la politique conseillée, ce qu'elle règle, et le tableau des cinq politiques. **Mini** pense aux vieux portables et petits SSD reconvertis (120 à 500 Go) : un seul film y pèse vite 2 % du disque, d'où une marge plus large (ménage dès 80 %), des films à succès triés sur le volet, et un catalogue libre ramené à 10 % du disque. Côté qualité, ni gros fichiers ni bouillie : du **720p léger** (les versions HDLight ou x265, la HD dans la place d'un DVD : ~1,4 Go visé, 2,6 Go au plus pour un film de 2 h, ~0,5 Go l'épisode), la qualité DVD seulement quand rien d'autre n'existe, remplacée dès qu'un 720p sort ; et la musique des artistes suivis en MP3 320 (~100 Mo l'album, trois fois moins que le FLAC, sans différence sur des enceintes de portable). Les tailles maximales s'appliquent aussi en Économe, plus larges (~4,2 Go par film). Sans elles, Radarr accepterait jusqu'à 12 Go pour un simple 720p. Un navire qui tient dans un sac à dos, mais un navire quand même.

#### Quotas de place pour les films, les séries, la musique et les livres

Chaque sorte de média a **son quota de place sur le disque**, réglé dans l'onglet **🗄️ Disques**, rubrique **🥧 Quotas du disque**, avec un **curseur** par sorte. Les quatre curseurs sont **liés** : en monter un reprend la place aux trois autres, au prorata, sans changer le total ; le champ chiffré à côté permet d'être précis, avec l'équivalent en Go et une **estimation de ce qui y tient**, selon la qualité en vigueur : « ≈ 169 Go · ~170 films » en qualité DVD, ~70 en 720p, ~35 en 1080p ; pour les séries en saisons de 10 épisodes, pour la musique en albums (de FLAC à MP3), pour les livres en livres. Le survol de l'estimation rappelle les tailles moyennes retenues. Une barre montre la répartition, et **↺ Valeurs conseillées** remet tout comme le conseille la politique. Par défaut, en % du disque des médias, pour s'adapter seul à n'importe quelle taille de disque :

Tableau : Quotas du disque par défaut

| Sorte | Quota | Sur un disque de 500 Go | Sur un disque de 2 To |
|---|---|---|---|
| 🎬 Films | 35 % | 175 Go | 700 Go |
| 📺 Séries | 35 % | 175 Go | 700 Go |
| 🎵 Musique | 13 % | 65 Go | 260 Go |
| 📖 Livres | 2 % | 10 Go | 40 Go |

Les séries ont autant que les films, car une série complète pèse vite 40 à 60 Go ; la musique a de quoi garder ~200 albums en FLAC (300 à 400 Mo chacun) sur 500 Go. Le total fait 85 %, le seuil du ménage : le reste sert de marge aux téléchargements en cours et aux œuvres libres. Sur un petit disque, la musique et les livres gardent un minimum (60 Go et 10 Go, sans dépasser 20 % et 4 % du disque : 25 Go et 5 Go sur un vieux portable de 128 Go) ; sur un très grand, ils sont plafonnés (1,5 To et 150 Go) et films et séries prennent le reste : 40 % chacun sur 16 To en politique Archive. On peut aussi régler les quotas en Go (réglage avancé *unité des quotas*) : chaque quota se règle alors seul, sans curseur.

Les quotas sont **souples** : rien n'est jamais bloqué. Une sorte peut dépasser son quota tant que le disque a de la place. Ils servent à deux moments :

- **À l'approche de son quota (90 %)**, ce qui n'est pas encore téléchargé arrive **plus léger** : films et séries en qualité DVD (profil « ArrMada Économe » dans Radarr et Sonarr, 720p à défaut), musique en MP3. Rien de déjà téléchargé n'est remplacé. Sous 75 %, la qualité normale revient. Réglage *Qualité plus légère à l'approche de la part*.
- **Quand le disque se remplit** (au-delà du seuil du ménage), le ménage retire d'abord dans les sortes qui **dépassent leur quota**, et laisse tranquilles celles qui sont dedans :
  - **séries** : celles que personne n'a commencées (après le délai des films jamais regardés), puis les saisons entièrement vues depuis plus d'un mois, les plus anciennes d'abord. Jamais la saison en cours de diffusion. La saison n'est plus surveillée dans Sonarr, elle ne revient donc pas toute seule ;
  - **musique** : les albums que personne n'a jamais écoutés dans Navidrome, arrivés depuis plus de 90 jours. Jamais ceux des artistes suivis. L'album n'est plus surveillé dans Lidarr ;
  - **films** : les règles habituelles (ci-dessus), mais seulement si les films dépassent leur quota ;
  - **livres** : jamais supprimés. Un millier de livres tient dans 1 à 3 Go, leur quota ne sert que d'indication.

Si le disque devient **critique** (95 %), les films repassent au ménage habituel, quel que soit leur quota. Chaque sorte a son interrupteur (*Ménage des séries au-delà de leur quota*, etc.), dans la rubrique **🧹 Ménage du disque** : ils n'agissent que si le ménage automatique est activé. L'étiquette **classique** protège aussi une série dans Sonarr, ou un artiste dans Lidarr.

En haut de la rubrique, un tableau montre la place de chaque sorte face à son quota, mise à jour toutes les deux heures. L'**🔍 Aperçu** du ménage liste aussi les séries et albums qui partiraient. En ligne de commande : `python3 scripts/quotas.py etat` (en `user`, dans le dossier de la pile).

### 4.6 Torrents : partage et ménage

Un torrent ne fait pas que télécharger : il **partage** aussi ce qu'il a reçu. ArrMada suit la règle de politesse la plus répandue, puis range tout seul :

1. **Téléchargement**, toujours par le VPN. Le film est aussitôt rangé dans la bibliothèque, sans prendre deux fois la place.
2. **Partage** jusqu'à avoir rendu autant que reçu (**ratio de 1**) **ou pendant 7 jours**.
3. **Retrait** du torrent, fini de partager.

**Combien à la fois ?** Ça dépend de la ligne, mesurée chaque semaine : 2 téléchargements à la fois sous 30 Mb/s, 3 jusqu'à 100 Mb/s, 5 jusqu'à 300 Mb/s, 8 au-delà (la fibre). Les torrents **au point mort** (moins de 2 Ko/s pendant une minute : sans source, ou finis que personne ne réclame) ne comptent pas, et le plafond global de torrents actifs est large (15 à 40 selon la ligne) : une poignée de torrents sans source ne bloque plus ceux qui en ont, ni les partages utiles au ratio. Une limite changée à la main dans qBittorrent est ensuite respectée.

**Qui passe devant ?** Au-delà de cette limite, les torrents attendent leur tour dans une file :

- les films et séries **demandés** (Seerr, ou ajoutés à la main dans Radarr/Sonarr) passent **en tête** et démarrent tout de suite ;
- les téléchargements **automatiques** (blockbusters, séries à succès, découvertes musicales, livres de Bindery) se rangent **en fin de file**.

Les blockbusters ont leur propre client dans Radarr, *qBittorrent (automatique)*, réservé aux films étiquetés `blockbuster-auto` (catégorie `radarr-auto` dans qBittorrent) ; les séries à succès, le leur dans Sonarr, réservé aux séries étiquetées `serie-auto`. Pour faire passer un torrent devant à la main : clic droit → *Priorité de file d'attente → Mettre en haut*.

Les torrents ajoutés à la main dans qBittorrent ne sont jamais retirés automatiquement. Les torrents des **trackers privés** suivent des règles plus généreuses, pour le ratio : voir *Partage et ratio* (4.13).

### 4.7 Musique, profils, divers

Tableau : Réglages musique, profils et divers

| Variable | Défaut | Effet |
|---|---|---|
| `LIDARR_ARTISTS` | *(vide)* | Artistes suivis, discographie complète. Séparés par `\|`, vide = aucun |
| `BINDERY_AUTEURS` | 14 auteurs (manuel de l'équipage, 7) | Auteurs suivis par Bindery (`\|`, vide = aucun) : toute l'œuvre des contemporains ; pour les grands classiques, seules les œuvres d'au moins 40 éditions. Chaque auteur n'est ajouté qu'une fois : retiré dans Bindery, il n'est pas remis. Coupé par `AUTO_DOWNLOAD=false` |
| `DECOUVERTES` | `true` | Découvertes musicales de la semaine (manuel de l'équipage, 6) |
| `DECOUVERTES_PAR_SEMAINE` | `2` | Nombre d'artistes découverts par personne et par semaine |
| `AUDIOMUSE` | `auto` | Analyse sonore de la musique (manuel de l'équipage, 6) : installée si la machine a AVX2, 4 cœurs et 12 Go de mémoire |
| *(non réglable)* | — | Lidarr range un dossier par album (`Album (année)/Artiste - Album - 05 - Titre`) avec sa pochette `folder.jpg`, sans retoucher les fichiers (un morceau en partage abîmerait le torrent). Réglé une fois : un choix fait ensuite dans Lidarr est gardé |
| `FILMS_PAR_GENRE` | `true` | Films rangés par genre, sous leur titre français (`films/Animation/Coco (2017)/`), toutes les 15 min. Animation, Documentaires, Horreur, Science-fiction, Western ou Guerre l'emportent ; sinon le premier genre de TMDb. Un film rangé ne bouge plus ; pour changer son genre, voir le dépannage (6). `false` = tous dans `films/` |
| *(non réglable)* | — | Radarr nomme les films en français (`Titre (année) - Bluray-1080p.mkv`) ; Sonarr range `Série (année)/Saison 01/Série - S01E05 - Titre.mkv`. Réglé une fois : un choix fait ensuite est gardé |
| `NAVIDROME_RADIOS` | 13 radios (manuel de l'équipage, 6) | Radios de Navidrome, au format `Nom\|flux\|site\|logo` |
| `INVIDIOUS_CHANNELS` | 8 chaînes (manuel de l'équipage, 8) | Chaînes YouTube suivies sur Invidious |
| `LANGUE` | `fr` | Langue des préréglages : `fr`, `en`, `de`, `es`, `it` ou `pt-BR`. Voir ci-dessous |
| `PLEX` | `non` | Plex en plus de Jellyfin (`complement`) ou à sa place sur l'accueil (`remplace`). Voir ci-dessous |
| `AIRSONIC` | `non` | Airsonic-Advanced en plus de Navidrome (`complement`) ou à sa place sur l'accueil (`remplace`). Voir ci-dessous |
| `TV_FREEBOX` | `auto` | TV en direct dans Jellyfin si une Freebox est détectée |
| `TV_INTERNET` | `auto` | TV en direct par Internet : `auto` = sans Freebox, `true` = en plus de la Freebox, `false` = jamais. Voir ci-dessous |
| `TV_INTERNET_TIERS` | `true` | … y compris, en secours, les rediffusions par des tiers |
| `BOUTON_ACCUEIL` | `true` | Languette « retour à l'accueil » au bord des pages des applis (manuel de l'équipage, 2), posée par un petit module local de Traefik (`pavillon`), sans JavaScript, sur les seules pages HTML; en interface unifiée, elle ramène au Pont et n'est pas posée sur Le Pont lui-même. Jellyfin reçoit aussi un lien « Accueil ArrMada » dans son menu (`jellyfin/lien-accueil.sh`). `false` = pages d'origine |
| `HOMER_LOGO` | `anime` | Logo de l'accueil : `anime` (pavillon au vent, image animée légère), `fixe`, ou `anime-svg` (plus net en grand, mais gourmand : à éviter sur un vieux PC ou une télé) |
| `JELLYFIN_PROFILES` | `famille` | Profils Jellyfin sans mot de passe. Les comptes de la famille reçoivent une fois le logo ArrMada en image de profil (une photo choisie ensuite est gardée) |
| `FAMILLE_MEMBRES` | `Profil1:adulte … Profil4:enfant` | Comptes personnels (4.8). Vide = aucun |
| `ALERTES_NTFY` | vide | Alertes sur les téléphones (5.5) |
| `CAPITAINE_EMAIL`, `SMTP_SERVEUR`, `SMTP_COMPTE`, `SMTP_MOT_DE_PASSE` | vide | E-mail du capitaine et mot de passe de sa boîte : le lien « Mot de passe oublié ? » part aussi par e-mail (5.4). Serveur et compte : trouvés d'après l'adresse, à donner seulement pour un fournisseur inconnu |
| `AUTO_DOWNLOAD` | `true` | Téléchargements automatiques (blockbusters, séries à succès, discographies, découvertes, auteurs suivis). `false` = seulement ce qui est demandé |
| `CATALOGUE_LIBRE` | `true` | Œuvres libres de droit ajoutées chaque nuit (2 h 40) : films et courts métrages du domaine public, les plus connus d'abord (catalogue de WikiFlix : Wikidata, vidéos de Wikimedia Commons et Internet Archive) dans la bibliothèque Jellyfin « Films libres » ; albums Creative Commons (Internet Archive) dans `musique/Libre` ; classiques français du Projet Gutenberg dans Calibre-Web. Jamais au-delà de `CATALOGUE_LIBRE_GO` (100 Go) ni du seuil du ménage moins 10 points : il ne fait jamais supprimer un film de la famille. Chaque œuvre porte sa source et sa licence (`.arrmada-libre`). Une case par sorte (`CATALOGUE_FILMS`, `CATALOGUE_MUSIQUE`, `CATALOGUE_LIVRES`) : décochée, ce que le catalogue en avait ajouté est **retiré** (livres compris, reconnus à leur adresse Gutenberg) et plus rien n'en vient. `false` : tout le catalogue est retiré de même, au prochain « Appliquer ». À la main, en `user` : `catalogue-libre.py retirer [films] [musique] [livres]` ; état : `catalogue-libre.py etat` |
| `TELECHARGEMENTS` | `false` | Téléchargements d'œuvres protégées (exige votre propre abonnement VPN, non fourni) : VPN, qBittorrent, Prowlarr, Radarr, Sonarr, Lidarr, Bindery, Seerr, Bazarr. `false` : rien de tout cela, ni VPN (leurs données restent sur le disque) ; restent vos fichiers, le NAS et les œuvres libres. Cumulable avec `CATALOGUE_LIBRE` |
| `DEMO_MODE` | `true` | Films, musique et livres libres de droit pour la démonstration (~1,7 Go). `false` les retire. Hors démo, ArrMada ne fournit aucune œuvre : vous choisissez ce qui entre à bord, et en êtes responsable (avertissement : « Le code des pirates ») |
| `LIGHT_MODE` | `auto` | Version légère pour les PC à moins de ~5,5 Go de mémoire : sans Authentik, Le Pont, Invidious ni Uptime Kuma, et Byparr au lieu de FlareSolverr |
| `DEBIT_PRIORITE` | `auto` | Sur une petite connexion, les torrents laissent la place à la maison aux heures où tout le monde est en ligne, et se rattrapent la nuit |
| *(non réglable)* | — | Jellyfin joue la **piste audio française** quand elle existe, même si le fichier marque l'anglais par défaut ; sinon la VO. Réglé une fois par compte : un compte repassé en VO garde son choix |
| `SOURDS_MALENTENDANTS` | `false` | Sous-titres français sur chaque film et épisode (Bazarr), adaptés aux sourds et malentendants quand ils existent |
| `OPENSUBTITLES_USER` / `_PASSWORD` | compte préréglé | Compte gratuit opensubtitles.com, la meilleure source de ces sous-titres |
| `WHISPER` | `auto` | Sous-titres écrits par le serveur en dernier recours (ci-dessous) : installé en mode sourds et malentendants, si la machine a AVX2, 4 cœurs et 12 Go de mémoire |

#### Whisper : le serveur qui tend l'oreille

Certains films et épisodes n'ont **aucun sous-titre**, nulle part : un vieux film français, une série peu connue. En mode sourds et malentendants, le serveur peut alors l'écrire **lui-même** : Bazarr fait écouter les dialogues à **Whisper** (reconnaissance de la parole), qui en tire un sous-titre. Tout se passe sur la machine : le son des films ne sort jamais de la maison, seul le modèle est téléchargé une fois (0,5 à 1,5 Go, depuis huggingface.co).

- **Dernier recours seulement** : Whisper n'est appelé que si aucun site n'a rien trouvé, lors des recherches automatiques de Bazarr.
- **Dans la langue des dialogues** : un film en VF reçoit un sous-titre français ; Whisper ne sait traduire que vers l'anglais. Pas de bruits ni de musique décrits, comme dans un vrai sous-titre SDH : seulement les paroles.
- **Long** : de l'ordre de la durée du film avec le modèle `small` sur 4 cœurs récents, plusieurs fois plus sur une vieille machine. Whisper est bridé (une partie des cœurs, priorité la plus basse) : un film regardé pendant ce temps ne saccade pas. Le modèle quitte la mémoire après 10 minutes sans travail.
- **Selon la machine** (`WHISPER=auto`) : installé en mode sourds et malentendants, sur une version complète avec processeur AVX2, 4 cœurs et 12 Go de mémoire (16 avec l'analyse sonore AudioMuse). Sinon, le script s'en passe et dit pourquoi dans son bilan. `true` le force, `false` l'écarte. Modèle (`WHISPER_MODELE`, mode Expert) : `medium` avec 8 cœurs et 16 Go, sinon `small` ; `base` est plus rapide mais approximatif.

#### Langue des préréglages : le pavillon de l'équipage

ArrMada est né en France et vise d'abord les foyers francophones : par défaut, tout est réglé pour la VF. Pour un autre équipage, le réglage `LANGUE` (page Réglages, rubrique Modes, ou première question de l'assistant, qui propose d'office la langue du navigateur) bascule les préréglages : `en` (anglais), `de` (allemand), `es` (espagnol), `it` (italien) ou `pt-BR` (portugais du Brésil).

Tableau : Ce que change LANGUE=en

| Domaine | `fr` *(défaut)* | `en` |
|---|---|---|
| Films et séries | profil « ArrMada VF » : VF préférée (ou obligatoire), VO sous-titrée en secours pour les séries | profil « ArrMada » : qualité seule, toute langue (VF obligatoire et secours VO masqués) |
| Lecture (Jellyfin) | piste française d'abord, sous-titres français | piste anglaise d'abord, sous-titres anglais |
| Sous-titres (Bazarr, mode sourds) | français | anglais |
| Fiches et interfaces | Jellyfin, Seerr, Radarr, Calibre-Web, Navidrome, qBittorrent, Invidious, Plex en français | en anglais |
| Sélection de départ | 13 radios françaises, chaînes YouTube et auteurs francophones, classiques français (Gutenberg) | 11 radios britanniques et américaines (BBC, NPR, KEXP…), chaînes et auteurs anglophones, classiques anglais |
| Sites de recherche | publics français et anglais | publics anglais |
| Comptes et météo | profil « famille », `Profil1`…, météo de Paris | profil « family », `Profile1`…, météo masquée tant qu'aucune ville n'est choisie |

**Allemand, espagnol, italien, portugais du Brésil** : même logique que le français, transposée.

Tableau : Ce que change LANGUE=de, es, it ou pt-BR

| Domaine | Réglage |
|---|---|
| Films et séries | profil « ArrMada DE » (ES, IT, BR) : version doublée préférée, ou obligatoire (`VF_ONLY`), repérée dans le nom de la sortie (`GERMAN`, `CASTELLANO`/`LATINO`, `ITA`, `DUBLADO`/`DUAL`…) ; VO sous-titrée (`SUBBED`, `VOSE`, `SUB ITA`, `LEGENDADO`) refusée, sauf en secours pour les séries (profil « ArrMada VO »). Pas de `MULTi` : sur les sites publics, c'est presque toujours français + anglais |
| Lecture et sous-titres | piste et sous-titres dans la langue (Jellyfin, Bazarr ; sites de sous-titres sans compte en plus : subf2m, et subtitulamostv en espagnol) |
| Fiches et interfaces | Jellyfin, Seerr, Radarr, Sonarr, Prowlarr, Calibre-Web, qBittorrent, Invidious dans la langue ; titres des dossiers de films dans la langue |
| Radios | 9 radios allemandes (Deutschlandfunk, Bayern 3, 1LIVE…), 6 espagnoles (Cadena SER, LOS40…), 7 italiennes (Rai Radio 1 à 3, RTL 102.5…), 4 brésiliennes (Antena 1, CBN…) |
| Sites de recherche | publics anglais et ceux de la langue ; trackers privés de la langue (les autres : *Sites publics dans les autres langues aussi* et, en mode Expert, *Trackers privés des autres langues aussi*) |
| Le reste | chaînes YouTube, auteurs et livres libres de la sélection anglaise ; profils `Familie`, `familia`, `famiglia`… |

Le **pays** (régions de Seerr et d'Invidious, fiches de Jellyfin, chaînes de la TV par Internet) se déduit du fuseau horaire de la machine : Royaume-Uni, Irlande, Canada, Australie… en anglais, Belgique, Suisse ou Québec en français, Autriche ou Suisse en allemand, Mexique ou Argentine en espagnol, Portugal en portugais. Les pages d'ArrMada (accueil, Réglages, assistant) suivent la langue du navigateur : français, sinon anglais (pas encore de pages en allemand, espagnol, italien ni portugais) ; le journal du script et ses commandes restent en français.

**À choisir à l'installation.** Changer de langue plus tard vaut pour les films demandés ensuite et pour les réglages que le script pose encore ; ce qui est déjà là (films, comptes, réglages faits à la main) garde sa langue.

#### La TV en direct par Internet : la vigie sans Freebox

Sans Freebox, Jellyfin reçoit quand même la TV (`TV_INTERNET`, automatique) : les **grandes chaînes gratuites du pays**, l'équivalent de la TNT, par Internet, avec leur logo et le programme (Guide). Le pays vient de la langue des préréglages et du fuseau horaire : France, Belgique, Suisse, Luxembourg, Québec, Canada, Allemagne, Autriche, Espagne, Italie, Brésil, Portugal, Irlande, États-Unis, Australie, Nouvelle-Zélande. Pas encore de chaînes pour le Royaume-Uni, ni pour l'Amérique latine hors Brésil.

- **Une liste faite à la main par pays** : les chaînes payantes (Canal+, Ciné+, Disney…) n'y sont jamais, même si un flux circule.
- **Les flux** viennent du recensement public **iptv-org**. Chaque matin, `tv-internet` essaie chacun ; une chaîne qui ne répond pas est laissée de côté jusqu'au lendemain.
- **Flux officiels d'abord** : ceux des chaînes elles-mêmes (Arte, BFM TV, France 24, TV5Monde, ARD, ZDF, RTVE, Rai, Mediaset…) et de leurs distributeurs sous licence. Les grandes chaînes françaises (TF1, France 2, M6…) n'ont pas de flux officiel ouvert : leurs applis passent par des jetons. Elles ne viennent alors que par des **rediffusions par des tiers**, gardées en secours (`TV_INTERNET_TIERS`, réglage expert) : moins stables, et non autorisées par les chaînes. Désactivé, la France garde 6 à 9 chaînes.
- **Le programme** : xmltvfr.fr en France, epgshare01 ailleurs, rapprochés par le nom des chaînes.

Avec une Freebox, la TV de la box reste la meilleure (image de la box, aucun tiers) ; `TV_INTERNET=true` ajoute les chaînes d'Internet à côté.

#### Plex et Airsonic : les corsaires en renfort

Jellyfin et Navidrome sont les lecteurs **conseillés**, et ceux par défaut : libres, sans compte en ligne, et réglés dans les moindres détails par le script (profils, contrôle parental, TV de la Freebox, découvertes, paroles, radios). Pour une famille déjà habituée à d'autres applis, deux renforts peuvent monter à bord (page Réglages, rubrique Famille, ou l'assistant de premier lancement) :

- **Plex** à côté de Jellyfin, pour les films et séries ;
- **Airsonic-Advanced** à côté de Navidrome, pour la musique.

Chacun a trois positions :

Tableau : Les trois positions de PLEX et d'AIRSONIC

| Valeur | Ce qui change |
|---|---|
| `non` *(défaut, conseillé)* | Rien : Jellyfin et Navidrome seuls |
| `complement` | Une carte de plus sur l'accueil : chacun choisit son lecteur |
| `remplace` | Sa carte prend la place de Jellyfin (ou de Navidrome) sur l'accueil, qui passe dans la page Administration |

**Remplacer ne veut pas dire débarquer.** Même en `remplace`, Jellyfin et Navidrome restent installés : Seerr, le ménage du disque, la TV de la Freebox, les découvertes musicales, les paroles et les tests s'appuient sur eux. Ils deviennent la salle des machines ; l'équipage, lui, ne voit plus que le renfort. Les deux lecteurs lisent **les mêmes fichiers**, en lecture seule : rien n'est copié, rien n'est déplacé.

**Plex, le corsaire à lettre de marque.** Plex Media Server est gratuit mais propriétaire, et il ne navigue que sous la bannière de plex.tv :

- un **compte plex.tv** est obligatoire, pour le capitaine comme pour chaque membre de la famille (Plex > Paramètres > Utilisateurs > Gérer la maison) ;
- l'accélération matérielle, le téléchargement dans les applis et la lecture hors de la maison demandent un abonnement (**Plex Pass**) ; le serveur fonctionne sans, en calculant avec le processeur ;
- l'accès depuis Internet par plex.tv reste **coupé**, comme pour tout ArrMada (7) ; Tailscale (3.7) reste la seule passerelle ;
- Plex n'est pas derrière la connexion unique : ses applis de télé et de téléphone ne sauraient pas passer la page de connexion.

Première visite, à faire **depuis la maison** : ouvrir **http://plex.jollyrogerNN.home/web** (ou `http://192.168.1.X:32400/web`), se connecter à son compte plex.tv, puis accepter de « revendiquer » le serveur. Sans navigateur sous la main : prendre un code sur https://plex.tv/claim (valable 4 minutes) et taper `arrmada-plex lier claim-XXXX` (root). Dans les 10 minutes qui suivent, `arrmada-plex` referme l'accès sans compte ouvert pour cette première visite, puis crée les bibliothèques **Films**, **Séries** (et **Films libres**) en français. Les dossiers du NAS (4.11) y sont ajoutés s'ils sont montés à ce moment-là ; un NAS branché plus tard s'ajoute à la main (bibliothèque > *Modifier* > *Ajouter des dossiers*, sous `/media/nas`). Une bibliothèque supprimée dans Plex n'est jamais recréée. Où on en est : `arrmada-plex etat`.

Plex ne connaît pas Seerr, mais peu importe : un film demandé arrive dans Plex comme dans Jellyfin, dès que Plex voit le fichier (il surveille ses dossiers en direct, et refait le tour toutes les heures).

**Airsonic, le vieux loup de mer.** Airsonic-Advanced est libre, comme Navidrome, avec une interface plus classique, des podcasts et les mêmes applis « Subsonic » sur téléphone. Il est plus lourd (Java, environ 400 Mo de mémoire) et avance plus lentement. Le script lui pose le compte `admin` au mot de passe commun et supprime le `admin`/`admin` d'origine, qu'Airsonic gardait valable en douce. Chaque membre de la famille reçoit son compte, comme dans Navidrome : identifiant = mot de passe = nom en minuscules (`profil1`). La musique est analysée au démarrage puis à intervalle régulier par Airsonic lui-même. Les découvertes, paroles, radios et mix d'AudioMuse restent l'apanage de Navidrome.

**Ni l'un ni l'autre en version légère** : il n'y a pas assez de mémoire (Jellyfin et Navidrome restent). Repasser à `non` retire le conteneur et sa carte ; ses données restent sur le disque (`/srv/containers/plex`, `/srv/containers/airsonic`) pour un éventuel retour. Les sauvegardes gardent leurs réglages et comptes, mais pas leurs caches ni leurs images, qu'ils refont seuls.

### 4.8 Comptes de la famille

Un seul compte pour toute la famille, c'est la guerre du « Reprendre la lecture ». Le script **prépare** donc un compte personnel par membre, dans Jellyfin (films) et Navidrome (musique). Ils restent **cachés** tant que les parents ne les ont pas activés : rien à décider avant l'installation.

Tableau : Comptes préparés par le script

| Compte | Pensé pour | Limite d'âge conseillée |
|---|---|---|
| Profil1 | un adulte | aucune |
| Profil2 | un adulte | aucune |
| Profil3 | un ado | « -12 ans » |
| Profil4 | un enfant | « tous publics » à « 9+ » |

**Activer un compte Jellyfin (5 minutes, une seule fois).** Se connecter à Jellyfin avec le compte `admin` (*Connexion manuelle*), puis *Tableau de bord → Utilisateurs →* le compte :

1. **Le renommer** (onglet *Profil*) : « Hélène », c'est plus chaleureux que « Profil1 ».
2. **Un mot de passe pour les adultes** (onglet *Mot de passe*) : un code à 4 chiffres suffit. Sans lui, n'importe qui peut cliquer sur la carte d'un adulte.
3. **Une limite d'âge pour les enfants** (onglet *Contrôle parental*) : la classification maximale, et cocher *Bloquer les éléments sans classification* pour les films et les séries.
4. **L'activer** (onglet *Profil*) : décocher *Désactiver cet utilisateur*, puis *Enregistrer*. Sa carte apparaît aussitôt.

Le profil partagé **« famille »** reste toujours sans mot de passe ni limite : si les enfants s'en servent seuls, lui appliquer aussi une limite d'âge. Dans Navidrome, rien à faire : chacun se connecte avec le nom de son compte en minuscules, comme identifiant et comme mot de passe (`profil1`…).

Le script ne touche plus jamais à un compte une fois créé : le renommer ou le régler ne casse rien. Pour plus ou moins de comptes, modifier `FAMILLE_MEMBRES`, puis relancer le script.

### 4.9 Changer de pavillon : renommer la machine

Toutes les adresses viennent du nom de la machine. Pour rebaptiser le navire :

```
hostnamectl set-hostname jollyroger02
bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh
```

Le script met tout à jour seul. Reste à faire côté équipage : mettre à jour les **favoris** des navigateurs et l'adresse du serveur dans les **applis musique**, et **se reconnecter** une fois. Dans la console Tailscale, supprimer l'ancienne machine si elle y est restée.

### 4.10 Réglages en ligne : la passerelle du capitaine

La page **Réglages** (http://reglages.jollyrogerNN.home, ou la carte *Réglages* du menu **Administration**) rassemble les options du serveur, sans ouvrir le script.

**Deux modes, en haut de la page :**

- **✨ Automatique** (par défaut) : seuls les choix de tous les jours sont affichés. Les **réglages avancés** (seuils du ménage, parts de la ligne, qualité de la musique, débit minimal du VPN, sites gardés…) sont choisis par le script, selon la machine et la connexion ;
- **🛠️ Expert** : tout est affiché, avec une étiquette « avancé » sur ces réglages.

En mode Automatique, rien n'est caché pour autant : la valeur que le script a choisie s'affiche **en gris sous l'option concernée** (« Réglé par le script : au bout de 90 jours »), et le titre de chaque rubrique annonce ce qu'il garde pour le mode Expert (« + 11 réglages avancés »).

Un réglage avancé changé à la main reste appliqué en mode Automatique : la rubrique le signale, et **tout remettre en automatique** rend la main au script.

**En anglais** : la petite liste en haut à droite (à côté de *← Accueil*) passe la page en anglais. Elle suit le choix fait sur l'accueil, ou à défaut la langue du navigateur. Les messages du serveur lui-même (étapes de l'installation, bilan de santé) restent en français.

![La page Réglages en mode Automatique, rubrique « Films et séries » ouverte : sous les options, en gris, les valeurs que le script règle lui-même ; dans le titre, le nombre de réglages avancés réservés au mode Expert.](ArrMada_Documentation_images/reglages.png "La page Réglages")

Tableau : Rubriques de la page Réglages

| Rubrique | Ce qu'on y règle |
|---|---|
| 🧭 Modes | téléchargements (et téléchargements automatiques), œuvres libres de droit (films, musique, livres : une case chacun), version complète ou légère, petit échantillon de démo |
| 🏠 Famille | comptes de chacun, profils partagés de Jellyfin, bouton « retour à l'accueil », inscriptions sur Invidious, dossiers réseau « Livres » et « Bibliothèque », météo, logo de l'accueil |
| 🎬 Films et séries | téléchargements automatiques, qualité (et 1080p de secours), VF, séries en VO sous-titrée si la VF tarde, films à succès, TV en direct (Freebox) |
| 🎵 Musique | artistes suivis, qualité, découvertes |
| 📖 Livres | auteurs suivis dans Bindery (manuel de l'équipage, 7) |
| 💬 Sous-titres | mode sourds et malentendants |
| 🔔 Alertes | alertes sur les téléphones (ntfy), et en mode Expert : e-mail, Telegram, Discord… (5.5) |
| 🧰 Entretien | vérifier chaque nouvelle version avant de l'installer, redémarrage de nuit (5.2), sauvegarde (5.3), tests complets à chaque installation |
| 🥧 Quotas du disque | quota de place de chaque sorte de média, qualité plus légère (4.5) |
| 🧹 Ménage du disque | aperçu et lancement à la main, interrupteur de chaque sorte (films, séries, musique), seuils et délais du ménage, films mal notés, classiques protégés, copies orphelines, fichiers illisibles, alerte disque plein (4.5) |
| 🗄️ Plus de place | disques USB d'appoint, ordre de rangement, marge gardée libre (4.11) |
| 📚 NAS | collection déjà rangée (lecture seule), dossier d'appoint (écriture), tout sur le NAS et place accordée au ménage, compte du NAS ; un autre compte pour le dossier d'appoint en mode Expert (4.11) |
| 🔒 VPN des téléchargements | fournisseur, identifiants, pays (4.12) |
| 🔎 Sites de recherche | sites gardés dans Prowlarr, sites des autres langues, passe-Cloudflare (4.13) |
| 🎟️ Trackers privés | comptes C411, The Old School, MyAnonamouse, RuTracker… (ceux de la langue, plus les internationaux) : chacun avec sa note d'accès (4.13) |
| 🔁 Partage et ratio | règles et ratio de chaque tracker (réglables un par un en mode Expert), politique de partage selon la place, réserve d'archive, partage croisé, torrents gratuits (4.13) |
| 📶 Connexion Internet | priorité à la maison sur une petite connexion |
| 📍 Réseau | adresse du serveur : prêtée par la box (DHCP) ou fixe, adresse conseillée, avertissement et « J'ai compris » (3.5) |
| 🛰️ Accès à distance | Tailscale oui ou non, et sa clé (3.7) |

**Mode d'emploi.** On ouvre une rubrique, on change ce qu'on veut, puis **Appliquer** : la page relance le script et affiche l'avancement (quelques minutes). Les services ne sont coupés que si le changement les touche (VPN, comptes, applis ajoutées ou retirées) : évitez alors la séance de cinéma familiale. Un réglage des tâches de fond (ménage, alertes…) ne coupe rien. Les options sans objet restent cachées ; une valeur changée porte la mention **modifié ici**, que **remettre par défaut** efface. En bas de chaque rubrique, **↺ Valeurs par défaut de cette rubrique** remet d'un coup tous ses réglages changés ; tout en bas, **↺ Tout remettre par défaut** fait de même pour toutes les rubriques. La liste de ce qui change s'affiche avant, et rien ne bouge avant **Appliquer**. La langue, le réseau (VPN, adresses), le stockage et les mots de passe ne sont jamais remis : on ne coupe pas la branche sur laquelle on est assis.

**Quatre vues, quatre onglets.** La page se partage en quatre vues, chacune avec sa carte sur la page Administration de l'accueil, et des onglets en haut pour passer de l'une à l'autre :

- **⚙️ Réglages** (carte *Réglages*) : les rubriques de tous les jours, de la famille aux modes ;
- **🩺 Santé du navire** (carte *Bilan*) : le bilan, les gestes à la demande, l'arrêt du serveur, et les rubriques *Alertes* et *Entretien* ;
- **🗄️ Disques** (carte *Disques*) : la place de chaque disque, et les rubriques *Quotas du disque* (tableau de la place de chaque sorte), *Ménage du disque* (aperçu, lancement à la main et règles réunis), *Plus de place* et *NAS* ;
- **🔁 Trackers et ratio** (carte *Trackers et ratio*, page Administration, coulisses des téléchargements) : les rubriques *Sites de recherche*, *Trackers privés* et *Partage et ratio*, sorties des réglages de tous les jours.

Les cartes pratiques de ces vues :

- **🩺 Santé du navire** : le dernier bilan de santé, avec un remède pour chaque point à revoir (et un bouton **🔧 Réparer** quand la réparation peut se faire toute seule, 5.5) ; les applis en mode dégradé et leur bouton **Installer** ; le redémarrage de nuit prévu ; le bouton **Refaire le bilan** (5.2, 5.5) ; et les **🧰 gestes à la demande** : *Sauvegarder maintenant* (5.3), *Changer de serveur VPN* (4.12), *Lancer les tests* (le script se relance avec ses tests de bout en bout), *Exporter les réglages*, pour monter un autre navire sur la même base (3.3). La carte **Bilan** de la page Administration y mène directement ;
- **🗄️ Disques** : la place libre de chaque disque, et le bouton **⏏️ Éjecter** des disques USB (4.11) ;
- **⏻ Serveur** (vue Santé) : **Éteindre** et **Redémarrer**. Pour rallumer : un appui bref sur le bouton marche ; tout revient en trois minutes. Astuce : l'option du BIOS « Restore on AC power loss » sur *Power On* le rallume seul après une coupure de courant.

**Plus besoin d'ouvrir le script.** Seuls y restent les réglages dont une erreur couperait l'accès à la page (nom de la machine, dossiers, réseau, mot de passe admin) et les listes de radios et de chaînes préréglées (on en ajoute d'autres dans Navidrome et Invidious). La page ne fait que demander : un programme root revérifie chaque demande et refuse tout ce qui sort des clous.

### 4.11 Stockage et partages : le quai de chargement et le port d'attache

Trois façons d'ajouter de la place ou des médias, toutes réglables sur la page Réglages, rubriques **🗄️ Plus de place** et **📚 NAS** :

- **un disque USB**, pour plus de place ;
- **un NAS**, pour plus de place, ou pour y lire une collection déjà rangée ;
- les **dossiers réseau « Livres »** et **« Bibliothèque »**, pour déposer des livres depuis un ordinateur et y piocher ceux du bord.

#### Plus de place sans changer de disque : les cales d'appoint

Le disque est plein ? Pas besoin de le changer : on lui ajoute un **disque d'appoint**. ArrMada le réunit au disque du serveur en une seule grande cale. Les applis ne voient qu'**un seul dossier**, plus grand : rien d'autre ne change.

![Trois disques, une seule cale : les nouveaux fichiers remplissent d'abord le disque n° 1 jusqu'à sa marge, puis le n° 2, puis le n° 3. Les applis ne voient qu'un seul dossier.](ArrMada_Documentation_images/cale-reunie.svg "La cale réunie")

**Ajouter un disque USB :**

1. Sur n'importe quel ordinateur, créer un dossier nommé **`ArrMada`** à la racine du disque. C'est son laissez-passer : un disque sans ce dossier (la clé USB d'un invité, les photos de vacances) n'est **jamais** touché.
2. Brancher le disque sur le serveur. En quelques secondes, il est adopté : la carte *Disques* de la page Réglages le montre.

**Un disque, pas une clé.** Disque dur ou SSD externe seulement : les **clés USB sont refusées** (support « amovible » ou de moins de 120 Go). Ce n'est pas un usage pérenne : les écritures continues l'usent vite, et elle finit un jour dans la poche d'un invité, avec la moitié des films dessus.

Formats : **ext4** (conseillé), **exFAT** ou **NTFS** ; pas de FAT32 (limité à 4 Go par fichier). Un disque déjà plein de films ? Les ranger avant le premier branchement dans `ArrMada/films`, `ArrMada/series` et `ArrMada/musique` : ils apparaissent dans les bibliothèques. Pour qu'ils soient aussi renommés et connus de Radarr, suivre les étapes 3 à 5 de « Faire entrer sa collection dans la cale », plus bas.

> ⚠️ **Deux règles d'or pour un disque USB adopté :**
> 1. **Toujours l'éjecter avant de le débrancher** : bouton **⏏️ Éjecter** de la page Réglages.
> 2. **Ne jamais réorganiser son dossier `ArrMada` depuis un autre ordinateur.** Les applis savent où est rangé chaque film : un fichier déplacé ou renommé leur fait perdre sa trace.

Débranché, le disque est simplement absent : ses films disparaissent des applis, sans être effacés ni retéléchargés, et reviennent quand on le rebranche.

**Les autres disques internes** (deuxième disque d'un serveur loué, disque ajouté dans le PC) sont pris en charge à chaque passage du script, autant qu'il y en a :

- un disque **vide** (aucune partition, aucune trace d'un système de fichiers ou d'un RAID) est préparé tout seul (une partition ext4 sur tout le disque) et ajouté ;
- une partition **vide**, ou qui porte un dossier `ArrMada` à sa racine, est ajoutée **sans être effacée** (par exemple la grande partition laissée libre à l'installation d'un serveur loué) ;
- un disque qui **contient déjà autre chose** n'est **jamais** touché : le bilan le signale, avec la commande pour l'effacer et l'ajouter, `arrmada-stockage initialiser /dev/sdX`. Elle montre son contenu, puis demande de taper `EFFACER-sdX` pour confirmer ;
- un disque qui porte le système, même en partie (miroir du système sur deux disques), n'est jamais effacé, mais ses autres partitions vides sont prises.

Les disques de moins de 120 Go sont ignorés. Pour ne jamais regarder les disques internes : page Réglages, rubrique *Plus de place*, mode Expert, *Autres disques internes* (`STOCKAGE_DISQUES_INTERNES=false`).

**Un dossier d'appoint sur un NAS** fonctionne de la même façon : indiquer un dossier **dédié et vide** du NAS (par exemple `//nas.local/partage/ArrMada`), avec un compte du NAS qui a le droit d'y écrire. Le serveur y range et y supprime des films comme sur ses propres disques : ne jamais lui donner le dossier de votre collection personnelle.

**Le compte du dossier d'appoint.** Sur un NAS, un dossier partagé n'est pas forcément ouvert à tous : le plus sûr est de le **réserver à un compte**, le seul à pouvoir y écrire. Rubrique **📚 NAS**, indiquer l'identifiant et le mot de passe de ce compte : il sert à la collection comme au dossier d'appoint. Si le dossier d'appoint est réservé à un autre compte, le mode Expert propose *Dossier d'appoint : autre compte*. Sans compte, c'est l'accès invité, qui n'a presque jamais le droit d'écrire. Le compte change ? Le dossier est remonté avec le nouveau en deux minutes. Un compte qui peut lire mais pas écrire est signalé sur la carte *Disques* (« ⛔ écriture refusée ») et dans le journal, avec son nom. Inutile en NFS, où le NAS autorise le serveur par son adresse.

**Qui se remplit en premier ?** Par défaut, le disque du serveur, puis les disques ajoutés (autres disques internes et disques USB, dans l'ordre où ils sont arrivés), puis le NAS. Chaque disque garde 30 Go de marge. Ordre et marge se changent sur la page Réglages.

L'état des disques s'affiche sur la carte **Disques**, la page Réglages et le message d'accueil du serveur. En ligne de commande (root) :

Tableau : Commandes des disques d'appoint (root)

| Commande | Effet |
|---|---|
| `arrmada-stockage` | État de chaque disque |
| `arrmada-stockage ejecter NOM` | Éjecter un disque USB (comme le bouton de la page Réglages) |
| `arrmada-stockage adopter /dev/sdX1` | Créer le dossier `ArrMada` sur un disque et l'ajouter |
| `arrmada-stockage oublier NOM` | Oublier un disque qui ne reviendra pas (ses fichiers restent dessus) |
| `arrmada-stockage initialiser /dev/sdX` | **Effacer** un disque interne qui contient des données, puis l'ajouter (confirmation à taper) |

#### Les dossiers réseau « Livres », « Bibliothèque » et « Musique »

Dans le dossier réseau **Livres**, on glisse des livres depuis n'importe quel ordinateur : ils rejoignent la bibliothèque seuls (manuel de l'équipage, 7). **Bibliothèque** montre tous les livres du bord, par genre puis auteur, en lecture seule. Connexion : `admin` et le mot de passe commun. **Musique** montre toute la musique du bord, en lecture seule, avec un compte à part : `famille`, mot de passe `famille` (Windows refuse les invités ; ce compte ne peut rien modifier, ni rien voir d'autre). C'est lui qu'utilise le fichier **ArrMada-Musique** pour VLC, sur la page **📲 Installer sur cet appareil** (Aide de l'accueil classique et du Pont), qui propose aussi raccourci, applis et radios pour chaque appareil. Rien d'autre du serveur n'est partagé ; `PARTAGE_LIVRES=false` (Réglages, Famille) arrête les deux premiers, `PARTAGE_MUSIQUE=false` le troisième.

#### La collection du NAS, en lecture seule

Des années de films, de musique ou de livres sur un NAS ? ArrMada les **affiche dans ses applis sans jamais les modifier** (lecture seule).

Tableau : Dossiers d'un NAS ajoutés aux applis

| Réglage | Exemple | Où ça apparaît |
|---|---|---|
| `NAS_FILMS` | `//nas.local/video/Films` | Jellyfin, avec les autres films |
| `NAS_SERIES` | `//nas.local/video/Series` | Jellyfin, avec les autres séries |
| `NAS_MUSIQUE` | `//nas.local/music` | Navidrome |
| `NAS_LIVRES` | `//nas.local/livres` | Calibre-Web (les livres y sont **copiés**) |
| `NAS_UTILISATEUR`, `NAS_MOT_DE_PASSE` | `arrmada` | Compte du NAS qui peut lire ces dossiers |

Adresses acceptées : partage Windows (**SMB**, proposé par tous les NAS : `\\NAS\partage` s'écrit `//NAS/partage`), **NFS** (`nas:/chemin`) ou **SFTP** (`sftp://nas/chemin`).

**Garanti :** rien n'est écrit sur le NAS, et le ménage n'y touche pas. NAS éteint, ses médias disparaissent des applis sans rien effacer, et reviennent avec lui. Les nouveautés apparaissent dans la journée ; les livres sont copiés par petits lots (un millier en quatre heures environ).

**Ne pas confondre les deux usages d'un NAS :**

Tableau : Les deux usages d'un NAS

| | Collection du NAS (le coffre) | NAS d'appoint (la soute) |
|---|---|---|
| Réglage | `NAS_FILMS`, `NAS_SERIES`… | `STOCKAGE_NAS` |
| Le serveur peut | seulement lire | lire, ranger et supprimer |
| Agrandit la place ? | non | **oui** |
| Dossier à indiquer | celui de votre collection | un dossier **dédié** et vide |

#### La longue-vue : trouver les partages et essayer un accès

Plus besoin de connaître l'adresse exacte d'un dossier. Dans la rubrique **NAS** de la page Réglages :

- **🔎 Chercher les partages du réseau** passe la maison à la longue-vue (une dizaine de secondes) : NAS, box (Freebox…), ordinateurs qui partagent des dossiers en SMB ou en NFS. Chaque partage trouvé a sa liste déroulante **Utiliser pour…** (films, séries, musique, livres, dossier d'appoint), et les champs des dossiers le proposent en suggestion. Un NAS qui cache ses partages SMB aux inconnus est signalé : renseigner son identifiant, appliquer, puis chercher à nouveau.
- **🧪 Tester**, à côté de chaque dossier, essaie l'accès **avant** d'appliquer, avec l'identifiant et le mot de passe tels qu'ils sont à l'écran (mot de passe non retapé : celui enregistré). Le dossier d'appoint est aussi essayé en écriture (un dossier d'essai créé puis effacé ; rien d'autre n'est touché).

Le résultat dit **où ça coince**, étape par étape, avec quoi faire :

Tableau : Ce que dit l'essai d'accès

| Message | Cause | Que faire |
|---|---|---|
| Nom inconnu sur le réseau | le nom du NAS ne se résout pas | mettre son adresse IP |
| Ne répond pas | NAS éteint, autre réseau, pare-feu | l'allumer, vérifier le réseau |
| Répond, mais pas en SMB / NFS | partage non activé | l'activer dans le NAS |
| Identifiant ou mot de passe refusé | l'un des deux est faux | le NAS ne dit jamais lequel (exprès) : vérifier les deux |
| Compte inconnu du NAS (entré comme invité) | identifiant mal écrit ou absent du NAS | le corriger, ou créer le compte |
| Compte accepté, mais pas le droit d'ouvrir le partage | droits du dossier | donner la lecture (et l'écriture pour l'appoint) au compte |
| Compte désactivé, bloqué, mot de passe expiré | état du compte sur le NAS | le régler dans l'administration du NAS |
| Partage inconnu, dossier introuvable | faute dans le chemin | l'essai liste les partages visibles |
| Le NAS refuse cette machine (NFS) | adresse non autorisée | ajouter l'adresse du serveur, affichée, au partage NFS |
| SMB trop ancien | NAS en SMB1 seulement | activer SMB2 ou SMB3 |
| Écriture refusée | compte en lecture seule | donner l'écriture, ou indiquer un autre compte pour l'appoint |

Pour un compte inconnu, la plupart des NAS (Samba : Synology, QNAP, TrueNAS…) font entrer le visiteur comme **invité** au lieu de le refuser : l'essai le repère et le dit. Sans cette habitude, le NAS répond seulement « identifiant ou mot de passe refusé ».

En console (root) : `arrmada-nas-sonde chercher`, `arrmada-nas-sonde tester //nas/video/Films` (ajouter `appoint` pour le compte et l'essai d'écriture du dossier d'appoint).

Commande utile (root) : `arrmada-nas etat` montre l'état de chaque dossier du NAS.

#### Tout sur le NAS : le navire ne garde que la barre

Un NAS spacieux, un serveur au petit disque ? Le serveur confie tout au NAS et ne garde que **la barre et les cartes** (configuration et applis) : rubrique **📚 NAS**, indiquer le dossier d'appoint, puis cocher **Tout sur le NAS**.

Tableau : Ce qui va où, tout sur le NAS

| Sur le NAS | Sur le serveur |
|---|---|
| Films, séries, musique, vidéos YouTube | La configuration et les applis |
| | Les livres : la bibliothèque Calibre est une base de données, qu'un partage réseau peut abîmer. Quelques Go à peine |
| | Les téléchargements en cours : qBittorrent écrit vite, par petits morceaux, et ne s'arrête pas si le NAS s'éteint. Le film fini est copié sur le NAS ; la copie du serveur part à la fin du partage (4.6). Comptez 100 à 200 Go libres |

- **Ce qui est déjà sur le serveur part seul sur le NAS**, en arrière-plan, sans rien couper (une heure pour 300 à 400 Go en filaire). Suivi : message d'accueil, `arrmada-stockage`, ou `journalctl -fu arrmada-stockage-migration` (root). Interrompu, il reprend où il en était.
- **NAS éteint** : les médias disparaissent des applis sans être effacés ; les téléchargements attendent son retour pour s'y ranger.
- **Le ménage** se règle sur la place accordée à ArrMada sur le NAS (4.5).
- **Revenir en arrière** : décocher *Tout sur le NAS* ; les médias restent sur le NAS, les nouveaux arrivent sur le serveur. Ne **jamais** vider l'adresse du NAS d'appoint tant que des médias y sont : ils disparaîtraient des applis (rapatriement : à la main).

**Pas de bêtises dans les cales voisines.** Trois verrous empêchent les applis de toucher à ce qui ne les regarde pas :

1. **Un dossier dédié, vérifié.** À sa première utilisation, le dossier d'appoint doit être vide (ou ne contenir que `films`, `series`, `musique`) ; sinon, il est refusé (carte *Disques* : « ⛔ pas un dossier dédié »). Accepté, il est marqué d'un fichier `.arrmada-stockage`.
2. **Les applis ne voient que lui**, jamais le reste du NAS ; la collection est montée à part, en lecture seule.
3. **Des comptes du NAS à droits limités** (conseillé) : un utilisateur `arrmada` qui écrit **uniquement** dans le dossier d'appoint et lit seulement la collection ; ou deux comptes, l'un pour lire la collection (rubrique *NAS*), l'autre pour écrire dans le dossier d'appoint (même rubrique, *autre compte*, en mode Expert). Synology : *Panneau de configuration → Utilisateur → Créer*, puis *Autorisations* du dossier partagé ; QNAP : *Utilisateurs → Créer*, puis *Droits sur les dossiers partagés*.

En NFS, le serveur écrit au nom des applis : rien n'appartient à root, ce qui évite les fichiers « orphelins » sur un NAS qui transforme root en invité (*root squash*).

**Lecture seule et rangement automatique font bon ménage.** Renommage, rangement par genre et ménage ne concernent que ce que le serveur gère (Radarr, Sonarr, Lidarr, Calibre-Web). La collection du NAS garde ses noms et son rangement, et Jellyfin et Navidrome la montrent avec le reste. Deux conséquences :

- **les livres font exception** : copiés dans Calibre-Web, ils reçoivent leurs genres en français et rejoignent le dossier « Bibliothèque » comme les autres ;
- **Radarr et Sonarr ignorent la collection** : un film du NAS qui passe dans les « films à succès » (4.4) peut être téléchargé une seconde fois. Jellyfin montre alors les deux exemplaires ; le ménage pourra retirer la copie du serveur, jamais celle du NAS.

#### Faire entrer sa collection dans la cale (NAS en écriture)

Une collection sur un NAS où le serveur peut écrire peut être **renommée, rangée par genre et confiée à Radarr et Sonarr**, une fois pour toutes. Elle change alors de statut : de coffre en lecture seule, elle devient une partie de la cale, que le serveur range comme il l'entend.

> ⚠️ **Avant de larguer les amarres :**
> - **Une sauvegarde d'abord.** Le renommage est définitif : les anciens noms de fichiers sont perdus.
> - **La protéger du ménage** : sans l'étiquette « classique » (étape 3), le ménage automatique (4.5) peut supprimer les films jamais regardés de la collection, comme ceux du serveur.
> - **Musique : à laisser en lecture seule.** Lidarr reconnaît mal une collection existante (albums rares, compilations, rééditions) et peut la ranger de travers. Navidrome se fie aux informations des fichiers et n'a pas besoin d'elle rangée. Les livres, eux, sont déjà copiés : rien à faire.

1. **Ouvrir un dossier d'appoint sur le NAS** (rubrique **📚 NAS**) : un dossier `ArrMada` vide **sur le même dossier partagé que la collection** (par exemple `//nas.local/video/ArrMada` pour `//nas.local/video/Films`), avec un compte qui peut écrire. Attendre qu'il apparaisse sur la carte *Disques*.
2. **Y déplacer la collection depuis le NAS lui-même** (instantané sur le même partage) : films dans `ArrMada/films`, séries dans `ArrMada/series`, **chaque film dans son dossier**, idéalement `Titre (année)`. Puis vider `NAS_FILMS` et `NAS_SERIES`, pour éviter les doublons dans Jellyfin.
3. **Les présenter à Radarr** : *Films* → *Importer* → choisir `/data/films`. Radarr reconnaît chaque dossier et propose un film : vérifier les plus douteux (titres courts, remakes, même titre et autre année). Choisir le profil « ArrMada », et dans *Étiquettes*, mettre **classique**. **Ne pas importer** les dossiers de genre (Action, Animation…) s'ils sont proposés. Cliquer *Importer*.
4. **Les séries à Sonarr** : *Série* → *Importer bibliothèque* → `/data/series`, même vérification.
5. **Renommer** : dans Radarr, *Films* → *Éditeur de films* → *Tout sélectionner* → *Organiser* ; dans Sonarr, *Éditeur de la série* → *Tout sélectionner* → *Organiser*. Radarr et Sonarr montrent chaque nouveau nom avant de le donner.

Dans le quart d'heure, `films-rangement` range les films par genre, sous leur titre français. Jellyfin les retrouve par leur identifiant TMDb : ce qui a été vu le reste, en principe (à vérifier sur quelques films). Ensuite, **ne plus rien réorganiser à la main** dans le dossier `ArrMada` du NAS.

### 4.12 Le VPN : choisir son pavillon

Avec les téléchargements (`TELECHARGEMENTS`, 4.7), tout sort par un VPN ; sans eux, pas de VPN du tout. Vu de l'extérieur, ils viennent d'un autre pays, jamais de la maison. Si le VPN tombe, rien ne sort : les téléchargements attendent. Fournisseur et identifiants : page Réglages, rubrique **🔒 VPN des téléchargements**.

![Les téléchargements sortent de la maison par un tunnel chiffré et ressortent à l'étranger, sous le pavillon du VPN. Si le tunnel tombe, rien ne sort.](ArrMada_Documentation_images/vpn-pavillon.svg "Le VPN, pavillon de complaisance")

**Le critère qui compte : la redirection de port.** Elle ouvre une porte d'entrée au bout du tunnel, pour que les autres puissent partager avec le serveur. Sans elle, les torrents vont plus lentement. Seuls trois fournisseurs l'offrent automatiquement :

Tableau : Fournisseurs VPN compatibles (novembre 2026)

| Fournisseur | Redirection de port | Appareils | Pour qui ? |
|---|---|---|---|
| **Private Internet Access** ⭐ | ✅ automatique | illimités | **le choix conseillé** (et par défaut) : tout ce qu'il faut, à petit prix |
| **Proton VPN** ⭐ | ✅ (offre Plus) | 10 | le plus protecteur ; l'offre gratuite n'autorise pas les torrents |
| PrivateVPN | ✅ automatique | 10 | petit budget avec redirection |
| Surfshark, NordVPN, ExpressVPN | ❌ | 8 à illimités | fonctionnent, torrents moins efficaces |
| Windscribe, FastestVPN | ❌ ou manuelle | 10 à illimités | non conseillés ici |
| VPN Unlimited | ❌ | selon l'offre | demande des certificats posés à la main |

![La rubrique VPN de la page Réglages : le fournisseur conseillé est marqué d'une étoile, chaque champ explique où trouver la bonne valeur ; en gris, les réglages avancés choisis par le script.](ArrMada_Documentation_images/reglages-vpn.png "Réglages : la rubrique VPN")

**Quel identifiant ?** Rarement l'e-mail du compte : il faut les identifiants **OpenVPN** du fournisseur.

- **PIA** : l'identifiant `p1234567` et le mot de passe du compte.
- **Proton VPN** : *account.proton.me → VPN → OpenVPN / IKEv2 username*.
- **NordVPN** : *Nord Account → Identifiants de service*. **Surfshark** : *Configuration manuelle → Identifiants*.

**Pays** : en anglais (`Netherlands,Germany`) ; pour PIA, ce sont des régions (`Netherlands`, `DE Frankfurt`…). Un pays proche est plus rapide.

**Un serveur saturé ?** Ça arrive : certains soirs, un serveur VPN se traîne alors que la ligne va très bien. ArrMada le surveille :

- toutes les 30 minutes, il mesure le débit **dans le tunnel** (en comptant ce que reçoit qBittorrent au même moment) ;
- s'il reste sous `VPN_DEBIT_MINI` (25 Mb/s par défaut, au plus 30 % de la ligne mesurée) deux fois de suite, à 90 secondes d'écart, le VPN redémarre sur un autre serveur des régions choisies, puis remesure. Chaque essai coupe les téléchargements une minute environ ;
- au plus deux essais par passage, puis 2 heures de répit, et 6 essais par jour ;
- si rien n'y fait, une alerte part sur les téléphones (5.5) : essayer alors d'autres régions.

**La porte d'entrée claque ?** Au même passage, ArrMada vérifie la redirection de port. En panne depuis plus de 10 minutes, il redémarre le VPN, au plus une fois toutes les 2 heures. Cause la plus fréquente : la liste des serveurs du fournisseur a vieilli, car PIA rebaptise ses serveurs ; le journal de Gluetun dit alors « certificate is valid for… ». ArrMada la remet d'abord à jour. Il la rafraîchit aussi chaque semaine, par le tunnel.

À la main, en `user` : `/srv/containers/scripts/vpn-debit.sh mesure` (mesurer) ou `… changer` (changer de serveur). Historique : `/srv/containers/debit/vpn-mesures.txt`.

Tableau : Contrôle du débit du VPN

| Variable | Défaut | Effet |
|---|---|---|
| `VPN_DEBIT_MINI` | `25` | Débit minimal attendu du VPN, en Mb/s. En dessous, changement de serveur. `0` = pas de contrôle |

Après un changement, les téléchargements s'interrompent une minute. Si les identifiants sont refusés, le bandeau de l'accueil affiche « VPN coupé » et le bilan du script dit « AUTH_FAILED ».

### 4.13 Les sites de recherche (Prowlarr) : la carte des comptoirs

Prowlarr sait sur quels sites chercher un film, une série, un album ou un livre. Il tient sa liste à jour tout seul : chaque lundi, les nouveaux sites publics sont ajoutés, et ceux en panne depuis deux semaines retirés. Deux réglages complètent ce tri, rubrique **🔎 Sites de recherche** de la page Réglages :

Tableau : Réglages des sites de recherche

| Réglage | Défaut | Effet |
|---|---|---|
| `PROWLARR_SITES_VOULUS` | `EZTV,LimeTorrents,YTS,Torrent9` | Sites toujours gardés, même en panne passagère |

Certains sites demandent de prouver qu'on est humain (« Vérifions que vous êtes humain »). Un petit navigateur automatique, le **passe-Cloudflare**, passe ce contrôle à la place de Prowlarr. Deux au choix (Réglages > Sites de recherche, `PASSE_CLOUDFLARE`) : **FlareSolverr**, qui passe partout mais occupe ~530 Mo de mémoire, ou **Byparr**, 2 à 4 fois plus rapide et 4 fois plus léger (~120 Mo), mais qui bute sur quelques sites (TorrentByte, en novembre 2026). Par défaut (`auto`), le script prend Byparr en version légère et FlareSolverr sinon. Ils se remplacent sans rien changer d'autre et tournent sous le même nom de conteneur, `flaresolverr` : si des recherches échouent souvent avec l'un, essayer l'autre. Quand ça ne suffit pas, le site est mis **en attente** (grisé dans Prowlarr), et retenté chaque lundi.

Ce contrôle coûte cher : environ 90 secondes de navigateur à plein régime, à chaque fois. Or Radarr, Sonarr et Lidarr relisent les nouveautés de chaque site tous les quarts d'heure. Les sites qui passent par FlareSolverr perdent donc cette **veille** (profil Prowlarr « ArrMada recherches seulement »), mais restent interrogés à chaque recherche. Ils la retrouvent après 14 jours sans contrôle. Les sites voulus (`PROWLARR_SITES_VOULUS`) et showRSS gardent toujours la leur. Liste : `/srv/containers/scripts/prowlarr-cloudflare.txt`.

#### Les trackers privés : les comptoirs sur invitation

Un tracker **privé** n'accepte que ses membres : moins de faux fichiers, de meilleures versions (VF, HD, FLAC), des téléchargements rapides. En échange, il faut **partager** et garder un bon ratio. Rubrique **🎟️ Trackers privés** de la page Réglages : remplir le champ d'un tracker où l'on a un compte, et il rejoint Prowlarr tout seul (identifiants mis à jour s'ils changent). Tous les champs sont facultatifs et jamais réaffichés.

**Selon la langue.** Comme les profils de langue des films, la liste suit la langue du navire : les trackers internationaux (TorrentLeech, IPTorrents, Blutopia…) et ceux de la langue (en français C411, YggReborn, The Old School, ABN… ; en allemand TorrentSyndikat, Das Unerwartete ; en espagnol HD-Olimpo, Torrenteros ; en italien ShareIsland, ItaTorrents ; en portugais du Brésil Amigos Share Club, CapybaraBR). Un compte déjà renseigné reste toujours affiché. Pour un tracker d'une autre langue, le réglage avancé **Trackers privés des autres langues aussi** (en tête de la rubrique 🎟️ Trackers privés, mode Expert) les montre tous, chacun avec son drapeau et une étiquette « surtout en allemand », « surtout en italien »… : un tracker allemand a surtout des versions allemandes, utile pour le cinéma de ce pays ou pour qui parle la langue, beaucoup moins pour trouver une VF. Les sites publics, eux, ont leur interrupteur : **Sites publics dans les autres langues aussi** (rubrique 🔎 Sites de recherche) ajoute à Prowlarr ceux des six langues, et les retire quand on le décoche (sauf les *sites toujours gardés*). La rubrique liste les sites publics en service avec leur drapeau, et la même étiquette « surtout en … » pour ceux d'une autre langue ; l'anglais, base de tous, n'en porte pas. Un site grisé attend : injoignable pour l'instant, il est réessayé chaque semaine. Ces trois rubriques ont leur propre onglet, **🔁 Trackers et ratio**.

**Partage minimum.** Les trackers privés sanctionnent le *hit and run* (télécharger puis disparaître). Chaque torrent d'un tracker privé reste donc en partage **14 jours** au moins (21 ou 30 sur les gros disques, voir plus bas), quel que soit son ratio, et il est **démarré de force** pendant ce temps : il ne reste jamais coincé dans la file d'attente, car seul le temps passé à partager compte. Cela ne prend pas de place en plus : le fichier partagé et celui de la bibliothèque n'en font qu'un.

**Puis jusqu'au ratio visé.** Passé ce délai, il continue jusqu'au **ratio visé** (2 : deux fois sa taille envoyée), **30 jours** au plus, puis s'arrête, et Radarr, Sonarr, Lidarr ou Bindery le retirent. Ces valeurs suivent la *politique de partage* ci-dessous (rubrique **🔁 Partage et ratio** de la page Réglages) ; c'est vérifié toutes les 15 minutes (journal : `journalctl _SYSTEMD_USER_UNIT=partage-ratio.service`, en root).

**Ou sans fin.** Avec **Partage au plus = 0**, un torrent privé reste en partage tant que son film (ou épisode, album, livre) est dans la bibliothèque : c'est le même fichier sur le disque (lien physique), le partage ne prend donc aucune place. C'est le meilleur choix pour le ratio et pour les points de partage que certains trackers accordent au temps passé à partager (les ZEN de C411 par exemple) : même un film que personne ne demande rapporte. Si le film quitte la bibliothèque (ménage, suppression, remplacement par une meilleure version), sa copie reprend la règle des 30 jours, sauf place dans la réserve d'archive.

**Selon la place : la politique de partage.** Plus le disque est grand, plus on peut être généreux. Réglage **Politique de partage**, sur *Automatique* d'office : le navire mesure ses disques de médias (groupement de disques compris) et choisit le palier ; on peut aussi en imposer un. Les valeurs retenues, l'état du partage (torrents, envoyé, reçu, réserve d'archive) et le tableau des paliers s'affichent en tête de la rubrique.

Tableau : Les paliers de la politique de partage

| Palier | Disques | Partage minimum | Ratio visé | Au plus | Réserve d'archive | Torrents gratuits |
|---|---|---|---|---|---|---|
| Mini | moins de 500 Go | 14 jours | 1 | 21 jours | aucune | 5 % des disques (5 Go au moins), 2 par jour, 4 Go chacun |
| Économe | 500 Go à 2 To | 14 jours | 2 | 30 jours | aucune | 2 % des disques (20 Go au moins), 3 par jour, 10 Go chacun |
| Normal | 2 à 4 To | 14 jours | 2 | sans fin * | 5 % des disques | 3 %, 4 par jour, 15 Go chacun |
| Généreux | 4 à 8 To | 21 jours | 3 | sans fin * | 10 % des disques | 4 %, 6 par jour, 30 Go chacun |
| Archive | 8 To et plus | 30 jours | 5 | sans fin * | 15 % des disques | 5 %, 10 par jour, 60 Go chacun |

\* tant que le fichier est dans la bibliothèque. Un « 4 To » du commerce fait ~3,9 To une fois formaté : il compte bien comme 4 To. **Sur mesure** (mode Expert) rend chaque valeur modifiable ; un champ laissé vide reprend celle du palier conseillé, affichée en grisé. Des valeurs déjà réglées à la main avant cette version sont gardées (politique *Sur mesure*).

**La réserve d'archive.** Un torrent dont le fichier est dans la bibliothèque ne coûte rien. Seules les copies **sorties de la bibliothèque** (film remplacé par une meilleure version, ou supprimé) prennent de la place : au lieu de les effacer au bout de 30 jours, la réserve les garde en partage, sans limite, tant qu'elles y tiennent. Passent d'abord celles des **trackers prioritaires** (réglage expert, `c411` d'office : chaque torrent seedé y rapporte des Zen), puis les **moins partagées par les autres** (le moins de seeders : c'est là que chaque envoi compte). La réserve **cède d'elle-même** quand le disque dépasse le seuil du ménage moins 5 % : jamais un film de la bibliothèque n'est sacrifié pour elle. Les copies qui n'y tiennent plus reprennent la règle commune, puis partent.

**Les sites publics d'abord.** À qualité égale, Radarr et Sonarr prennent un site public plutôt qu'un tracker privé (priorité 40 au lieu de 25 dans Prowlarr) : un film trouvable ailleurs n'entame pas la marge. Une priorité changée à la main dans Prowlarr est respectée.

**Partage croisé (cross-seed).** Le même film se trouve souvent sur plusieurs trackers. Chaque jour, cross-seed cherche sur vos trackers privés les fichiers que vous avez déjà, et les y partage aussi : de l'envoi en plus, sans rien retélécharger ni prendre de place (liens physiques dans `downloads/cross-seed`). Ces torrents (catégorie `cross-seed` dans qBittorrent) suivent les mêmes règles, puis partent avec leurs liens. Automatique dès qu'un tracker privé est renseigné.

**Torrents gratuits (autobrr).** Les trackers privés offrent régulièrement des torrents *freeleech* : leur téléchargement ne compte pas dans le ratio, mais l'envoi, si. autobrr (carte du menu **Administration**) les prend dès leur sortie, quand il y a le plus de monde à qui envoyer : un nombre par jour, une taille et une place totale fixés par la politique de partage (sur 1 To : 3 par jour, 10 Go chacun, 20 Go en tout), rangés à part (`downloads/freeleech`, catégorie `freeleech`), hors bibliothèque, et retirés après leur partage. Il se met en pause quand leur place est pleine ou que le disque approche du seuil du ménage. Identifiant : `admin` et le mot de passe d'administration. *Vide ?* C'est normal tant que le filtre est en pause (disque proche du seuil) ou qu'aucun torrent gratuit n'est sorti : autobrr ne garde que les sorties qu'un filtre actif a examinées.

**Quand un tracker bloque.** Un tracker privé peut refuser les téléchargements (marge ou ratio épuisé) tout en laissant le partage continuer ; qBittorrent n'affiche alors qu'un trompeur « timed out » et les torrents restent à 0 %. ArrMada va lire le vrai motif (au plus toutes les 6 heures) et l'affiche dans le bilan de santé, par exemple « Marge epuisee : telechargement bloque ». Pendant ce temps, les téléchargements de ce tracker sont **mis en pause** (étiquette `tracker-bloque` dans qBittorrent) pour libérer la file, et repris tout seuls dès qu'il accepte à nouveau. Rien à réparer côté serveur : le partage en cours rétablit le compte, le site du tracker dit combien il manque.

**Protection du ratio.** Réglage **Protection du ratio** (rubrique 🔁 Partage et ratio), automatique dès qu'il y a un tracker privé. Tant qu'un tracker bloque : ses **recherches automatiques sont coupées** dans Prowlarr (profil « ArrMada ratio en pause » ; la recherche manuelle reste possible), si bien que Radarr, Sonarr… cherchent ailleurs au lieu d'entamer encore la marge ; ses téléchargements bloqués qui n'ont **encore rien reçu** sont **rendus au bout de 12 heures** (retirés de qBittorrent : l'appli les cherche sur un autre site ; un seul est gardé, pour savoir quand le tracker accepte de nouveau) ; ceux déjà commencés restent en pause ; et **tout ce qui vient de ce tracker reste en partage sans limite**, démarré de force, même un torrent déjà arrêté : c'est l'envoi qui rend la marge. Les recherches y reprennent **24 heures après le déblocage**. Les deux délais se règlent en mode Expert.

**Les règles de chaque tracker.** Chaque site a ses propres exigences : partage minimum contre le *hit and run* (de 3 jours chez FileList à 14 chez C411), ratio minimum du compte, parfois l'interdiction du partage croisé. ArrMada connaît celles des trackers pris en charge et s'y adapte tout seul : le partage minimum appliqué à un tracker est le plus long du réglage *Partage minimum* et de sa règle (dans Prowlarr comme dans qBittorrent, où chaque torrent est reconnu à l'adresse de son tracker), et le partage croisé n'est jamais fait là où il est interdit (ShareIsland). En tête de la rubrique **🔁 Partage et ratio**, un tableau montre pour chaque tracker renseigné le partage minimum appliqué, celui qu'exige le site, son ratio minimum, le **ratio de vos torrents** (envoyé sur reçu, compté dans qBittorrent) et ses particularités. Si ce ratio passe sous le minimum du site, un avertissement le dit : le compte peut avoir du crédit en plus (bonus, crédit de départ), à vérifier sur le site.

Tableau : Règles des trackers privés (relevées le 20/12/2026)

| Tracker | Partage minimum exigé | Ratio minimum | Particularités |
|---|---|---|---|
| C411 | 14 jours (ou ratio 1) | 0,8 | Zen |
| YggReborn | 4 jours | 0,75 | |
| ShareIsland | 7 jours | 0,4 | partage croisé interdit ; points de bonus |
| TorrentLeech | 10 jours (ou ratio 1) | 1 | |
| Blutopia | 8 jours | | points de bonus |
| HD-Olimpo | 5 jours | | points de bonus |
| ABN | 5 jours | | |
| BeyondHD | 6 jours (ou ratio 1) | 0,1 | points de bonus |
| MyAnonamouse | 4 jours (72 h en 30 jours) | 1 | points de bonus |
| FileList, IPTorrents, Orpheus, Redacted, Generation-Free | 3 jours | | |
| Les autres | 7 jours (règle prudente, faute de règle publiée) | | points de bonus pour la plupart |

Ces règles viennent des règlements et des revues de la communauté, arrondies au-dessus avec une marge : les sites les changent parfois, le règlement de chacun fait foi. Avec la politique de partage, le partage minimum (14 jours au moins) les couvre déjà toutes ; la règle du site ne joue que si l'on règle un partage minimum plus court.

**Tracker par tracker, à la main.** En mode **Expert**, le tableau des règles devient modifiable, tracker par tracker : partage minimum (jamais sous la règle du site : une valeur plus courte est relevée), ratio visé, et partage sans fin en bibliothèque (*auto*, *oui*, *non*), comme pour les Zen de C411. Un champ vide reprend la valeur commune ; « Appliquer » enregistre le tout (réglage `TRACKERS_PERSO`, « Nom=jours/ratio/sans fin »). De retour en mode Automatique, le signe ✎ marque les valeurs réglées à la main.

**Les points de bonus, comme les Zen.** Beaucoup de trackers (Blutopia, Aither, ShareIsland, HD-Olimpo, MyAnonamouse…) versent des points au temps de partage, échangeables contre du crédit de téléchargement. Réglage **Partage permanent sur les trackers à points de bonus** (automatique dès que l'un d'eux est renseigné) : leurs torrents encore dans la bibliothèque restent en partage sans fin, démarrés de force, même en politique Économe. Aucune place en plus.

**C411 et ses Zen.** C411 complète le ratio par une monnaie, le **Zen** : versé chaque nuit (peu après minuit) selon le **nombre de torrents seedés**, la **part de la journée** où ils l'ont été (12 h sur 24 = moitié moins), leur **taille** (un film de 4 Go compte pour un, un livre presque rien) et leur note (meilleure quand on seede longtemps et qu'il y a peu de seeders) ; la boutique du site l'échange contre du **crédit de téléchargement, 1 Zen = 1 Go**, qui remonte la marge aussitôt. Réglage **C411 : partage permanent pour les Zen** (automatique dès que C411 est renseigné) : tout torrent C411 dont le fichier est encore dans la bibliothèque reste **en partage sans fin, démarré de force** (toute la journée compte), quel que soit *Partage au plus* ; ses doublons du partage croisé aussi (le partage croisé ajoute des torrents C411 sans rien télécharger : c'est le meilleur moyen de gagner des Zen pendant un blocage). Aucune place en plus : c'est le même fichier sur le disque. L'achat de crédit reste à faire soi-même sur le site (« Mes Zen », boutique) : ArrMada ne dépense jamais rien à votre place.

> ⚠️ **Jamais de faux envoi.** Les logiciels qui annoncent un envoi imaginaire (RatioMaster et consorts) sont interdits partout, et repérés quels que soient leurs réglages : le tracker recoupe ce que chacun dit avoir envoyé avec ce que les autres disent avoir reçu. Un ratio s'obtient en partageant pour de vrai : c'est tout ce que fait ArrMada.

**Comment y entrer.** État vérifié le 30 novembre 2026 sur leurs pages d'inscription : **tous sont fermés**, sur invitation ou entretien. Les ouvertures ponctuelles s'annoncent sur leur page d'accueil et sur des calendriers comme [TrackerSignup](https://trackersignup.org/). Une invitation vient d'un membre qui se porte garant de vous : **ne jamais en acheter ni en échanger**. C'est interdit partout (toute la chaîne d'invitation est bannie) et c'est souvent une arnaque.

Tableau : Trackers privés pris en charge

| Tracker | Pour quoi | Entrée (30/11/2026) | À indiquer |
|---|---|---|---|
| 🇫🇷 C411 | généraliste français | invitation | clé API (*Intégrations API*) |
| 🇫🇷 The Old School | généraliste français, ~270 000 torrents, gratuit | invitation, ou candidature lors d'un recrutement | clé API |
| 🇫🇷 Generation-Free | généraliste français, repart de zéro depuis 2025 | invitation | clé API |
| 🇫🇷 ABN (Abnormal) | films et séries HD/4K, VF et MULTi | invitation | clé API |
| 🇫🇷 HD-Forever | HD et 4K seulement | invitation | clé API |
| 🇫🇷 YggReborn | généraliste français, l'héritier de YggTorrent | selon les ouvertures | passkey |
| 🇩🇪 TorrentSyndikat | généraliste allemand | invitation | clé API |
| 🇩🇪 Das Unerwartete | généraliste allemand | invitation | clé API |
| 🇪🇸 HD-Olimpo | films et séries HD, en castillan | invitation | clé API |
| 🇪🇸 Torrenteros | généraliste espagnol | invitation | clé API |
| 🇮🇹 ShareIsland | généraliste italien, le plus gros | invitation | clé API |
| 🇮🇹 ItaTorrents | généraliste italien | invitation | clé API |
| 🇧🇷 Amigos Share Club | généraliste brésilien, doublé et sous-titré | invitation | clé API |
| 🇧🇷 CapybaraBR | généraliste brésilien | invitation | clé API |
| 🌍 TorrentLeech | généraliste, très rapide, peu de VF | code d'invitation ; ouvre parfois | `identifiant:mot de passe` |
| 🌍 FileList | généraliste roumain, énorme | code d'invitation | `identifiant:passkey` |
| 🌍 IPTorrents | énorme catalogue | invitation | cookie du navigateur |
| 🌍 Blutopia | films et séries HD/4K, très exigeant | invitation ; ouvertures ponctuelles | clé API |
| 🌍 Aither | généraliste HD | invitation ; ouvertures ponctuelles | clé API |
| 🌍 BeyondHD | HD et 4K, remux | invitation | `clé API:clé RSS` |
| 🌍 OnlyEncodes+ | encodages légers (x265), pour petits disques | invitation ; ouvertures ponctuelles | clé API |
| 📚 MyAnonamouse | livres et livres audio, le meilleur pour Bindery | entretien d'admission (anglais, IRC), ouvert à tous | `mam_id` d'une session verrouillée par ASN |
| 🎵 Orpheus | musique en FLAC, le meilleur pour Lidarr | entretien d'admission (anglais, IRC) ou invitation | clé API |
| 🎵 Redacted | musique, la référence | invitation | clé API |
| 🇷🇺 RuTracker | musique et vieux films, souvent sans VF | compte gratuit, ouvert | identifiant et mot de passe |

Le plus accessible pour commencer : **MyAnonamouse** (l'entretien est ouvert à tous) et RuTracker. Un tracker refusé (identifiants faux, compte désactivé) est signalé à la fin du script et dans le bilan de Prowlarr.

> Un site de la liste, c'est un comptoir, pas une permission : vous restez responsable de ce que vous téléchargez.

## 5. Maintenance

### 5.1 Commandes de base

Le serveur s'entretient seul. Ces commandes servent seulement à regarder de plus près ou à dépanner. Les services appartiennent à l'utilisateur `user` : se connecter en `user` (`su - user`) pour les commandes `podman`.

```bash
podman ps -a                                  # état des services
podman logs --tail 50 sonarr                  # journal d'un service
podman restart jellyfin                       # redémarrer un service
systemctl --user restart podman-compose-stack # redémarrer tous les services
```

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

- **Debian** : correctifs de sécurité installés chaque matin. Ceux du noyau demandent un redémarrage : le serveur **redémarre seul la nuit suivante, à 3 h 15**, et seulement dans ce cas (trois minutes de coupure). Il repousse d'une nuit si une installation, une mise à jour ou un déplacement vers le NAS est en cours, ou si quelqu'un regarde un film (un film en pause dans un onglet oublié ne compte pas), sept nuits au plus. Heure réglable, ou redémarrage à la main : page Réglages, rubrique 🔄 Mises à jour. Pas d'alerte pendant ce redémarrage.
- **Les services** : en mode **dernière version automatique**, mis à jour chaque **dimanche vers 4 h** après un passage à la douane (ci-dessous).
- **Les sites de recherche** : liste revue chaque **lundi** matin (4.13).
- **ArrMada lui-même** (le script et les manuels) : nouvelle version cherchée chaque jour, installée **sur votre demande** (ci-dessous, « Changer de navire sans quitter le port »).
- **Le script** : à relancer après une modification de la CONFIG, ou dès que quelque chose cloche.

#### La douane du dimanche

Les services suivent la dernière version publiée (`latest`) : c'est voulu, les correctifs de sécurité arrivent ainsi dans la semaine. Mais une nouvelle version peut aussi changer ses réglages, et casser une appli qui tournait très bien. Chaque dimanche, avant de laisser monter à bord une nouvelle version, le serveur la compare donc à celle en service. L'appli quitte le mode **dernière version automatique** pour le **mode dégradé** si :

- sa **version majeure** change (Radarr 7 → 8, par exemple) : c'est là que les réglages changent ;
- l'image change de **ports**, de **dossiers de données**, de **compte utilisateur** ou de **commande de démarrage** ;
- ses **notes de version** (lues sur GitHub) parlent de *breaking change*, d'*action required* ou d'intervention manuelle.

En mode dégradé, rien ne change : l'appli garde sa version et tout continue de tourner, seulement sans les nouveautés. Une alerte prévient (« radarr en mode dégradé »), la carte **🩺 Santé du navire** de la page Réglages l'affiche avec la raison, et le message d'accueil du terminal la rappelle. On lit les notes de version, puis on clique **Installer la 8.0.0** sur la page, ou on tape `arrmada-maj accepter radarr` : l'appli repasse en dernière version automatique. La même version n'est plus jamais re-signalée ; la suivante repasse à la douane.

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

ArrMada lui-même évolue aussi : nouvelles applis, corrections, manuels revus. Chaque matin, le serveur demande à GitHub quelle est la **dernière version publiée** (jamais une pré-version d'essai). Il ne l'installe pas seul : c'est vous qui choisissez le moment. Quand une version sort, la carte **🩺 Santé du navire** de la page Réglages l'annonce, avec le lien vers ses notes de version et un bouton **Mettre à jour en 1.2.0** (ou `arrmada-navire mettre-a-jour`, en root). La suite se fait seule, en 10 à 30 minutes :

1. **téléchargement vérifié** : l'archive de la version et son empreinte SHA-256 viennent de GitHub ; si l'empreinte ne correspond pas (fichier abîmé ou trafiqué en route), rien n'est installé ;
2. **copie de la version en place** (dossier `/opt/ArrMada` et réglages de `/etc/arrmada`), pour pouvoir revenir en arrière sans rien télécharger ;
3. **sauvegarde complète** (5.3), si elle est en service ; ratée ou remise à plus tard, la mise à jour est annulée ;
4. la nouvelle version prend la place de l'ancienne, puis **le script tourne** (applis coupées quelques minutes seulement si besoin) ;
5. si le script **échoue**, l'ancienne version revient **toute seule**, avec ses réglages, et le script est relancé : le navire repart comme avant, et la carte Santé du navire dit ce qui s'est passé.

Après une mise à jour réussie, le bouton **↩️ Revenir à la 1.1.0** (ou `arrmada-navire retour`) remet la version d'avant et ses réglages, si la nouvelle déplaît. Une seule marche en arrière est gardée. Si une appli a perdu ses réglages en route, la sauvegarde faite juste avant les remet (5.3).

Tableau : La commande arrmada-navire (root)

| Commande | Effet |
|---|---|
| `arrmada-navire` | Version installée, dernière version publiée, dernière opération |
| `arrmada-navire verifier` | Demande tout de suite à GitHub la dernière version (fait seul chaque matin) |
| `arrmada-navire mettre-a-jour` | Installe la dernière version, avec sauvegarde et retour automatique en cas d'échec |
| `arrmada-navire retour` | Revient à la version d'avant la dernière mise à jour |
| `arrmada-navire journal` | Les 40 dernières lignes du journal (`/var/log/arrmada-navire.log`) |

- **La ligne d'installation du README** marche toujours pour mettre à jour, mais sans ce filet : ni sauvegarde avant, ni retour automatique.
- **Une copie de développement** (dossier git) n'est jamais mise à jour par `arrmada-navire` : `git pull`, puis relancer le script.
- **Vérifier soi-même un téléchargement** : chaque version publie un fichier `SHA256SUMS` avec ses empreintes. Dans le dossier du téléchargement : `sha256sum -c SHA256SUMS --ignore-missing`.

### 5.3 Sauvegarde

**Tout seul, chaque nuit à 2 h 30** (`arrmada-sauvegarde`, Réglages > Entretien ; bouton *Sauvegarder maintenant* sur la carte Santé du navire). Une copie (restic) de tout ce qui ne se retélécharge pas : comptes, historique de visionnage, réglages et bases des applis (`/srv/containers` sans journaux ni caches), `/etc/arrmada`, `/var/lib/arrmada`, la bibliothèque de livres, le script et les manuels. Les films et la musique n'y sont pas.

- **Où ?** Sur le premier disque USB d'appoint branché, sinon sur le NAS d'appoint, sinon sur le disque du serveur. Ce dernier cas protège des erreurs et des mises à jour ratées, pas d'une panne du disque : le bilan le signale. Le dépôt s'appelle `.arrmada-sauvegarde` (dossier caché à la racine du disque USB ou du dossier du NAS), ou `/var/backups/arrmada/depot`.
- **Combien de temps ?** 7 jours, 4 semaines et 6 mois. ~2 Go la première fois, puis quelques Mo par nuit.
- **Sans rien arrêter.** Les applis sont figées une à deux minutes (`podman pause`), le temps d'une photo cohérente de leurs bases, puis reprennent où elles en étaient. Jellyfin n'est jamais figé pendant un film.
- **Hors de la maison** (facultatif, contre l'incendie ou le cambriolage) : Réglages > Entretien > Seconde copie. Exemple avec une Storage Box Hetzner :
  - indiquer `sftp://u123456@u123456.your-storagebox.de:23/arrmada` ;
  - autoriser sur la Storage Box la clé donnée par `arrmada-sauvegarde cle-ssh`.

  Les sauvegardes de la maison y sont recopiées chaque nuit, **chiffrées**, puisqu'elles sortent de chez soi.
- **Contrôles.** Le bilan affiche la date de la dernière sauvegarde et alerte après un échec. Le 1er du mois, une partie des données est relue pour vérifier le dépôt.

> **Pas de clé à retenir.** Les sauvegardes de la maison ne sont pas chiffrées : une clé rangée à côté ne protégerait rien, et on restaure sans avoir rien noté. En contrepartie, le disque d'appoint contient tous les mots de passe des applis : **il se garde comme un trousseau de clés**. Seule la copie hors de la maison est chiffrée. Sa clé (`arrmada-sauvegarde cle`, en root) est elle-même dans les sauvegardes de la maison ; on la note à part seulement si l'on veut pouvoir tout relire après un incendie.

Tableau : Commandes de la sauvegarde (en root)

| Commande | Rôle |
|---|---|
| `arrmada-sauvegarde` | sauvegarder maintenant |
| `arrmada-sauvegarde etat` | dernière sauvegarde, destination, copie hors de la maison |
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
su - user -c 'systemctl --user stop podman-compose-stack'
tar czf /chemin/sauvegarde/arrmada-$(date +%F).tgz /srv/containers /etc/arrmada /var/lib/arrmada /etc/stack-appareils.txt /opt/ArrMada
su - user -c 'systemctl --user start podman-compose-stack'
```

Ces sauvegardes contiennent toute la configuration et les mots de passe : **à ne jamais publier**.

### 5.4 Comptes et mots de passe

- **Un seul compte d'administration partout : `admin`**, avec le même mot de passe sur tous les services. Il est affiché sur le bandeau de l'accueil (un clic le copie).
- **Oublié ?** Pas de panique, la clé est dans la cale. Deux chemins.
- **Depuis la page de connexion** : le lien **« Mot de passe oublié ? »** mène à une page qui envoie au capitaine un **lien à usage unique**, valable 15 minutes, à ouvrir depuis la maison. Il arrive sur les téléphones abonnés aux alertes (appli ntfy, 5.5) et, si l'e-mail du capitaine est réglé (assistant, étape Équipage, ou page Réglages, rubrique Alertes), par e-mail. Le lien ouvert affiche le mot de passe une seule fois. Au plus un envoi toutes les 2 minutes et 5 par heure : un plaisantin de la maison ne peut pas inonder le téléphone du capitaine. ⚠️ Tous les téléphones abonnés aux alertes reçoivent le lien : n'y abonner que des personnes de confiance. Version légère (sans Authentik) : pas de lien sur la fenêtre de connexion du navigateur, ouvrir directement `http://reglages.<machine>.home/oubli`.
- **L'e-mail, sans serveur de messagerie à gérer** : le navire écrit par la boîte du capitaine elle-même, comme le ferait son téléphone. Il suffit de donner l'adresse et le mot de passe pour l'envoi ; le serveur est trouvé tout seul. Un e-mail d'essai part à chaque changement (le résultat est dans le résumé du script ; à la main : `arrmada-password mail-test`).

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

- **Le bandeau de l'accueil**, mis à jour chaque minute : VPN, disque, processeur, mémoire, et un voyant par service.
- **Uptime Kuma** vérifie chaque service chaque minute.
- **La santé du disque** est vérifiée chaque matin : le bandeau affiche **Disque à surveiller** ou **Disque en panne** si besoin. C'est souvent la pièce qui lâche en premier sur un vieux PC. Chaque dimanche à 3 h 30, chaque disque se teste aussi lui-même : un test court, et le premier dimanche du mois un test long qui relit toute la surface (quelques heures, sans couper le service). Un disque qui s'aggrave (plus de secteurs défectueux qu'hier, test raté) déclenche une nouvelle alerte, même s'il était déjà « à surveiller ».

**Recevoir les alertes sur son téléphone** (gratuit, sans compte) :

1. installer l'appli **ntfy** (Android, iPhone) ;
2. inventer un nom de sujet difficile à deviner, par exemple `arrmada-k7f2q9xw` ;
3. dans l'appli, **s'abonner** à ce sujet ;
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

Si le serveur rame, lancer `stack-diag` (root) **pendant** la lenteur : il mesure le processeur, le disque et la mémoire, et dit d'où vient le problème. Le remède le plus efficace est presque toujours le même : **un SSD pour le système** (`/srv/containers`), le disque dur gardant les médias.

## 6. Avaries et voies d'eau (dépannage)

Même le meilleur navire prend l'eau un jour. Deux réflexes : **regarder le bandeau de l'accueil** (une carte rouge, c'est un « homme à la mer »), puis **relancer le script**, qui répare la plupart des avaries. Sinon, les tableaux ci-dessous donnent la piste.

Tableau : Avaries : services, réseau et accès (administrateur)

| Problème | Que faire |
|---|---|
| « Homme à la mer » : un service en rouge | Attendre 3 minutes (démarrage lent). Sinon, relancer le script. Pour voir l'erreur : `podman logs --tail 50 <service>` (en `user`). |
| Les adresses `.home` ne marchent plus, d'un coup | L'adresse du serveur a changé après une coupure : le message d'accueil l'affiche en rouge. Relancer le script, puis passer en adresse fixe ou la réserver dans la box (3.5). |
| Les adresses `.home` ne marchent pas sur un appareil | Il n'utilise pas le serveur comme DNS : normal, il passe en mode de secours (manuel de l'équipage, 1). |
| « Le VPN hisse les voiles » (ou « Bad Gateway ») sur qBittorrent, Prowlarr ou Bindery ; bandeau « VPN (Gluetun), qBittorrent… en panne » | Le VPN a redémarré sans ses passagers, ou ils se sont arrêtés. Le garde-fou `vpn-voisins` les relance en une minute, puis relance les recherches. Sinon, en `user` : `podman start gluetun`, puis `podman restart qbittorrent prowlarr flaresolverr bindery`. |
| Demandes Seerr « en cours » mais qBittorrent vide | Les recherches ont échoué pendant une coupure du VPN. Les relancer, en `user` : `/srv/containers/scripts/vpn-voisins.sh recherche` (ou Radarr/Sonarr → *Manquant → Tout rechercher*). |
| « Pas de port redirigé » dans le bilan | Réparé seul en 30 min au plus (`vpn-debit`, 4.12). Sinon : `vpn-debit.sh changer`. |
| Téléchargements très lents | Serveur VPN saturé : `vpn-debit` en change seul (4.12 ; journal : `journalctl _SYSTEMD_USER_UNIT=vpn-debit.service`). Sinon, essayer d'autres régions. |
| qBittorrent : torrents « en file d'attente » alors que rien ne bouge | Limite changée à la main dans qBittorrent, donc plus ajustée (4.6) : *Options → BitTorrent → File d'attente*. |
| Téléchargements bloqués, « VPN coupé » | Identifiants ou pays du VPN : page Réglages, rubrique VPN. Détail : `podman logs gluetun`. |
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
- **Seuls « Livres » et « Bibliothèque » sont partagés** sur le réseau, avec mot de passe.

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
| api.github.com, github.com | nouvelle version d'ArrMada ? (chaque matin ; rien n'est installé sans votre accord) | aucun réglage |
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

Tableau : Tâches programmées installées par le script

| Tâche | Quand | Ce qu'elle fait |
|---|---|---|
| `podman-compose-stack` | au démarrage | Démarre tous les services |
| `stack-status` | chaque minute | Bandeau de l'accueil |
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
| `films-rangement` | toutes les 15 min | Films rangés par genre, sous leur titre français (4.7) |
| `arrmada-stockage-migration` (root) | à la demande | Tout sur le NAS : déplacement des médias du serveur vers le NAS (4.11) |
| `livres-rangement` | toutes les 30 min | Genres des livres en français ; dossier Bibliothèque par genre puis auteur (manuel de l'équipage, 7) |
| `torrents-menage` | chaque jour, 6 h 15 | Retrait des torrents finis de partager (4.6) |
| `partage-ratio` | toutes les 15 min | Partage minimum et ratio visé des trackers privés ; pause d'autobrr si la place manque (4.13) |
| `decouvertes-musique` | chaque jour, 6 h 40 | Découvertes musicales (manuel de l'équipage, 6) |
| `disque-sante` (root) | chaque jour, 7 h | Santé des disques (5.5) |
| `disque-sante test` (root) | dimanche, 3 h 30 | Test court des disques ; test long le premier dimanche du mois (5.5) |
| `stack-update` | dimanche, 4 h | Mise à jour des services, vérifiée, avec retour en arrière (5.2) |
| `arrmada-sauvegarde` (root) | chaque nuit, 2 h 30 | Sauvegarde de la configuration (5.3) |
| `arrmada-navire-verifier` (root) | chaque matin, vers 7 h | Nouvelle version d'ArrMada ? Rien n'est installé sans votre accord (5.2) |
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
| `/var/log/arrmada-shellcheck.log` | Relecture du code à chaque lancement (shellcheck) : le script et tous les scripts qu'il génère ; vide quand tout va bien |
| `/srv/containers/homer/` | Pages de l'accueil, icônes, et copie des deux manuels (`doc/`) |
| `/etc/samba/smb.conf` | Dossier réseau « Livres » (réécrit à chaque passage du script) |
| `/etc/update-motd.d/20-arrmada`, `/etc/issue` | Message d'accueil du terminal et écran de connexion |

## B. Tests de bout en bout

Chaque test fait passer une **vraie œuvre libre** dans la chaîne complète et vérifie qu'elle en ressort avec ses métadonnées. Rien n'est simulé : une source injoignable donne un test « sauté ». Les œuvres sont ensuite supprimées, sauf celles déjà dans la bibliothèque.

Tableau : Tests de bout en bout et œuvres libres utilisées

| Chaîne testée | Œuvre | Licence | Vérifications |
|---|---|---|---|
| VPN et téléchargement | *Big Buck Bunny* (Blender Foundation, 2008), torrent | CC-BY | qBittorrent sort par l'IP du VPN (pas de fuite) ; données réellement reçues |
| Jellyfin | *Elephants Dream* (Blender Foundation, 2006), 480p, 99 Mo | CC-BY 2.5 | scan, lecture du fichier, identification en ligne (fiche TMDb, année 2006, résumé) |
| Navidrome | *Monkeys Spinning Monkeys* (Kevin MacLeod) | CC-BY 4.0 | scan et lecture via l'API Subsonic, tags (album, année, genre, durée), infos de l'artiste en ligne |
| Calibre-Web | *Le tour du monde en quatre-vingts jours* (Jules Verne), Projet Gutenberg n° 800 | domaine public | dépôt par le dossier réseau « Livres », import automatique, auteur et langue lus dans l'EPUB, présence dans le catalogue OPDS |
| Invidious | *Big Buck Bunny* sur la chaîne YouTube de Blender | CC-BY | flux 1080p proposé et téléchargé à bon débit |
| MeTube | *Big Buck Bunny* sur la chaîne YouTube de Blender | CC-BY | téléchargement en MP3, titre, artiste et pochette dans le fichier, arrivée dans Navidrome |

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
- **Lien physique** : une deuxième étiquette sur le même fichier, sans copie. Un film rangé ainsi ne prend sa place qu'une fois, même pendant qu'il est partagé.
- **Liseuse** : une tablette à encre électronique faite pour lire des livres (Kobo, Kindle…).
- **`.local`** : le nom qu'une machine annonce elle-même sur le réseau de la maison (**mDNS**, ou *Bonjour* ; Avahi sur le serveur). `jollyrogerNN.local`, c'est le navire en personne (accueil, dossier Livres, SSH) : aucun réglage, mais un seul nom par machine.
- **Métadonnées** : ce qui décrit une œuvre : titre, année, affiche, résumé, pochette, auteur.
- **Mode dégradé** : une appli qui garde sa version, la nouvelle attendant votre accord (5.2).
- **Monter / éjecter un disque** : le rattacher au serveur pour lire son contenu (ouvrir le tiroir) ; le détacher proprement avant de le débrancher. Débrancher sans éjecter, c'est sauter du bateau sans prévenir l'équipage.
- **Multiposte** : le service de la Freebox qui partage les chaînes de télé sur le réseau : la TV en direct de Jellyfin.
- **NAS** : un boîtier de stockage (ou un PC) qui partage ses disques sur le réseau (Synology, QNAP, la Freebox…).
- **NFS** : le partage de fichiers des machines Linux et de la plupart des NAS, léger et rapide ; un « export NFS » est un dossier partagé ainsi.
- **OPDS** : un catalogue de livres que liseuses et applis de lecture parcourent pour télécharger directement depuis le serveur.
- **OpenVPN / WireGuard** : deux « langages » de tunnel VPN. ArrMada utilise OpenVPN, proposé partout avec un simple identifiant et mot de passe.
- **Pair** (*peer*) : un autre ordinateur qui partage le même torrent ; on échange des morceaux avec lui.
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
| Installation | Un script sur un PC dédié (Debian 13), tout se règle seul | Un conteneur (Docker, Unraid, Synology…), puis un assistant |
| Ressources | Une trentaine de conteneurs, 8 Go de RAM conseillés (version légère en dessous) | Environ 100 Mo de RAM annoncés |
| En plus des *Arr | VPN sans fuite, bloqueur de pub, pare-feu, connexion unique, Jellyfin, Navidrome, livres, YouTube, disques d'appoint, ménage, accueil et page Réglages pour la famille | À fournir soi-même ; musique en chantier |
| Entretien | Mises à jour vérifiées et retour arrière automatique, bilan de santé quotidien, tests à chaque lancement | Commande `doctor`, retour arrière en une commande |
| Points forts | Tout est relié dès l'installation ; aucune dépendance à un serveur tiers | Essai en cinq minutes, versions signées, 44 langues, une vraie communauté |
| Maturité | Projet personnel, un seul capitaine, en français | 2 400 étoiles, jeune et très actif (neuf versions en cinq jours) |

Chiffres de HolyArrs : son dépôt GitHub. **Les limites d'ArrMada** : 13 000 lignes de Bash liées à leur capitaine, une machine entière, une trentaine de conteneurs, et la dépendance aux applis d'origine.

**Lequel choisir ?** HolyArrs si vous avez déjà un NAS, Plex ou Jellyfin et un téléchargeur, ou pour essayer en cinq minutes. ArrMada si vous partez de zéro avec un PC et voulez toute la maison numérique prête à l'emploi, VPN compris, que la famille utilise sans aide. Et si HolyArrs mûrit, il pourrait un jour remplacer les \*Arr à bord.

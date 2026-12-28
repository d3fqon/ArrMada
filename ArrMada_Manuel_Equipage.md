---
titre: ArrMada
sous-titre: Manuel de l'équipage
description: "Films, séries, musique, livres : le mode d'emploi de toute la famille"
version: 28 décembre 2026 (v1.24.0)
contexte: Un PC transformé en media center autonome
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · Podman rootless
---

# Bienvenue à bord

ArrMada est le serveur multimédia de la maison : films, séries, musique, livres et YouTube sans pub, au même endroit, pour toute la famille. Ce manuel est celui de l'**équipage** : il explique comment s'en servir, sans jargon et sans rien installer. La personne qui a monté le serveur et l'entretient, le **capitaine**, a le sien : le *Manuel du capitaine*.

> ⚓ **Un manuel qui parle marin.** Ici, le vocabulaire de la mer et des pirates rend les choses plus faciles à imaginer : le serveur est un **navire**, la famille son **équipage**, le disque sa **cale**, les applis des **matelots** qui ont chacun leur poste.
>
> C'est un clin d'œil au nom du projet, ArrMada (« Pourquoi « ArrMada » ? », plus bas), et à une ribambelle de références, de *Peter Pan* à *Pirates des Caraïbes*. Pas besoin d'avoir le pied marin : chaque image est expliquée la première fois qu'elle apparaît, et le petit lexique, à la fin, traduit les mots techniques en langage de terrien.

**Une seule adresse à retenir : http://jollyrogerNN.local.** Tout part de là : un clic sur une carte de l'accueil, et c'est parti. Le chapitre 1 explique comment l'ouvrir, le chapitre 11 quoi faire si quelque chose coince. Un mot inconnu ? Le petit lexique, à la fin, l'explique en une phrase.

> Dans ce manuel, `jollyrogerNN` est le nom du serveur et `192.168.1.X` son adresse. Chez vous, le capitaine vous donne les vrais (par exemple `blackpearl`) : il suffit de les remplacer.

## Pourquoi « ArrMada » ?

Le nom est un mot-valise, et derrière lui se cache toute une série de clins d'œil.

**« Arr »** d'abord. Les applications qui cherchent et rangent automatiquement les films, les séries et la musique ont toutes un nom en *-arr* : Sonarr, Radarr, Lidarr, Prowlarr… On les appelle la famille des « \*Arr ». Le suffixe est lui-même une blague : c'est le « Arrr ! » que poussent les pirates lors d'un abordage.

**« Armada »** ensuite : de l'espagnol *armada*, « flotte armée », comme l'« Invincible Armada » de 1588. Toute une flotte qui navigue ensemble, comme la trentaine de services de ce serveur.

Vu de la rive d'en face, ce « Arrr… » pourrait d'ailleurs être le dernier mot de l'Arcom (descendante d'Hadopi), en voyant cette ArrMada pointer à l'horizon : un baroud d'honneur, étranglé avant même d'avoir pu finir son propre nom.

**« Pirate », enfin, un mot qui veut dire « essayer ».** Du latin *pirata*, tiré du grec *peira* : « l'essai, la tentative », la racine d'**expérience** et d'**expert**. Le pirate est d'abord un audacieux qui tente sa chance ; vers 1700, les grandes puissances en font un bandit des mers, alors que son cousin le **corsaire** fait le même métier avec l'autorisation du roi.

Le mot a gardé un parfum d'aventure, de *L'Île au trésor* aux radios pirates. ArrMada n'aborde aucun galion : sa seule tentative, au sens grec, c'est de faire beaucoup avec peu, un simple PC et une famille entière à bord.

**Le logo** reprend le pavillon pirate : une cassette audio sur deux os croisés, né dans les années 1980 avec la campagne anti-copie britannique « *Home Taping Is Killing Music* », puis repris sur la voile de *The Pirate Bay*.

**Les navires, enfin**, portent le nom d'un bateau célèbre, tiré au sort à l'installation : le **Jolly Roger** (le drapeau pirate, et le bateau du capitaine Crochet dans *Peter Pan*), le **Black Pearl**, le **Hollandais volant** ou le **Queen Anne's Revenge** (*Pirates des Caraïbes*), l'**Executor** et le **Devastator** (les Destroyers de Dark Vador), l'**Atlantis** (Albator), ou deux vrais : le **Belem** et l'**Hermione**. Le capitaine d'ArrMada n'a pas de crochet ni de crocodile à ses trousses : seulement un tic-tac régulier, celui des mises à jour du dimanche à 4 h. Un numéro, s'il y en a un (« Black Pearl 02 »), évite que deux navires se disputent le même nom sur le réseau.

> Le pavillon est pirate, mais l'équipage reste dans les clous. ArrMada ne fournit aucune œuvre : il règle des logiciels existants. Sans téléchargements, le navire n'embarque que des œuvres libres et vos propres fichiers. Avec, il va chercher ce que l'équipage demande, et les nouveautés que le capitaine l'a autorisé à suivre : chacun reste responsable de ce qu'il demande, car télécharger ou partager un film, une musique ou un livre protégé sans l'accord de ses auteurs est illégal, même avec un VPN.

## L'équipage

Chaque service a son poste à bord. La famille n'en croise que quelques-uns, tous à un clic depuis l'accueil :

Tableau : Les services de l'équipage

| À bord | Service | À quoi il sert | Chapitre |
|---|---|---|---|
| La passerelle | Homer | La page d'accueil : tout le navire d'un coup d'œil | 2 |
| Le maître d'armes | Authentik | Un seul compte pour tous les services | 3 |
| La salle de projection | Jellyfin | Films, séries et TV, sur la TV, le PC ou le téléphone | 4 |
| Le registre des demandes | Seerr | On demande un film, l'équipage fait le reste | 5 |
| Le tambour de bord | Navidrome | Musique et radios | 6 |
| La bibliothèque du bord | Calibre-Web et Bindery | Les livres, en ligne ou sur liseuse, et ceux qu'on demande | 7 |
| La longue-vue | Invidious | YouTube sans pub ni pistage | 8 |
| Le mousse | MeTube | Ramène à bord une vidéo ou sa musique | 9 |

Dans les coulisses, une vingtaine d'autres matelots cherchent, téléchargent, rangent et surveillent, jour et nuit. Personne n'a besoin de les connaître : c'est l'affaire du capitaine.

## Tout est déjà prêt : le travail de l'ombre

Vous allumez la télé, vous ouvrez Jellyfin, et le film est là. Vous lancez la musique, et la pochette s'affiche, les paroles défilent. Ça a l'air tout simple. Ça ne l'est pas du tout.

D'ordinaire, monter un tel serveur prend des semaines à un passionné : installer chaque appli, la présenter aux autres, créer dix fois les mêmes comptes, régler des centaines d'options, souvent en anglais. Ici, tout tient dans un seul lancement :

- **Une trentaine d'applis qui se connaissent déjà** : elles se passent films, albums et livres, et se surveillent les unes les autres.
- **Un seul compte pour tout**, des profils sans mot de passe pour la famille, et des comptes personnels prêts à servir.
- **Tout en français** : films en VF, interfaces en français, biographies des artistes, genres des livres traduits (« Aventure » plutôt que « Submarines (Ships) -- Fiction »), sous-titres si besoin.
- **Un navire qui ne part pas à vide** : 13 radios, des chaînes YouTube, des artistes et des auteurs suivis, les films à succès du moment, et même la TV en direct.
- **Une cale bien rangée** : chaque film sous son titre français et dans son genre, chaque album avec sa pochette, chaque livre sur son étagère.
- **Une maison plus tranquille** : la pub bloquée sur tous les appareils, et des téléchargements qui passent par un tunnel discret (VPN).
- **Un navire qui s'entretient seul** : mises à jour vérifiées avant d'être installées, ménage du disque, bilan de santé chaque matin, alerte au capitaine si quelque chose cloche.

> **Un mot du bord.** Derrière chaque carte de l'accueil, il y a des heures d'essais et de pannes : un script d'installation devenu si gros qu'il a fallu le découper, comme on range une cale, en un court chef d'orchestre qui lit dans l'ordre dix-neuf étapes (réglages, système, disques, applis, comptes, tests…) et une cinquantaine d'outils posés sur le navire pour veiller sur lui au quotidien ; plus de 130 options, une trentaine de tests à chaque installation. Si vous n'avez rien à faire, c'est tout le travail du capitaine. Un merci, ou un verre de rhum, lui fera toujours plaisir.

**Le navire en coupe.** Un navire, c'est comme un iceberg : on n'en voit que le dessus. Sur **le pont**, la famille : l'accueil, les films, la musique, les livres. Dans **la cale**, une petite troupe travaille jour et nuit sans jamais réclamer de pause ni de rhum.

![Le navire en coupe. En haut, le pont : ce que voit la famille. En bas, la cale, où tout se fait tout seul. En rouge, le voyage d'un film : (1) demandé dans Seerr, (2) noté par les quartiers-maîtres, (3) cherché par la vigie, (4) téléchargé par le tunnel discret, (5) rangé dans le trésor, (6) prêt à regarder dans Jellyfin. La musique et les livres suivent le même chemin.](ArrMada_Documentation_images/navire-en-coupe-equipage.svg "Le navire en coupe, version équipage")

# Le mode d'emploi


## 1. Avant tout : ouvrir l'accueil

**Une seule adresse à retenir : http://jollyrogerNN.local.** Elle ouvre la page d'accueil sur n'importe quel ordinateur, téléphone ou tablette de la maison. Ensuite, un clic sur une carte suffit. Si elle ne s'ouvre pas, essayer `http://192.168.1.X` : le « X » est choisi par la box, il s'affiche sur l'écran du serveur et dans la liste des appareils connectés de la box.

> ✅ **Configuration recommandée : ne rien toucher.** Tout marche tel quel, sur tous les appareils. L'accueil s'adapte tout seul : vous n'avez aucun réglage à faire.

**Deux modes, choisis tout seuls.** Selon l'appareil, l'accueil ouvre les services de l'une de ces deux façons :

Tableau : Mode normal et mode de secours

| | Mode normal | Mode de secours |
|---|---|---|
| Quand ? | la box (ou l'appareil) a été réglée par le capitaine | rien n'a été réglé |
| Se connecter | une seule fois pour tous les services | chaque service demande son mot de passe |
| Publicités | bloquées | pas bloquées |

**Le secret du mode normal : l'annuaire du bord (le DNS).** Pour ouvrir une adresse comme `jellyfin.jollyrogerNN.home`, chaque appareil demande à un **annuaire**, le *DNS*, à quelle machine elle correspond. D'habitude, c'est la box qui répond, et elle n'a jamais entendu parler du navire. Quand l'appareil demande plutôt à l'annuaire **du serveur**, deux bonus arrivent d'un coup : chaque service a sa propre adresse, avec un seul mot de passe pour tous, et les adresses des publicités restent sans réponse : les pubs passent par-dessus bord, sur tous les appareils, même dans les applis.

![L'annuaire du serveur donne l'adresse des services et laisse les publicités sans réponse.](ArrMada_Documentation_images/dns-annuaire.svg "Le DNS, l'annuaire du bord")

**Pour aller plus loin (facultatif).** Le mode normal est un peu plus confortable. Le mieux : demander au capitaine, qui le règle **une fois pour toute la maison**, sur la box. Si la box ne le permet pas, on peut régler un appareil à la main, en lui donnant comme « DNS » l'adresse `192.168.1.X` :

- **Windows** : [aide de Microsoft](https://support.microsoft.com/fr-fr/windows/paramètres-et-tâches-réseau-essentiels-dans-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9) ; **Mac** : [aide d'Apple](https://support.apple.com/fr-fr/guide/mac-help/mh14127/mac) ;
- **iPhone, iPad** : *Réglages → Wi-Fi →* (i) *→ Configurer le DNS → Manuel* ;
- **Android** : plus délicat (il faut aussi fixer l'adresse du téléphone) : demander au capitaine.

> ⚠️ **Attention aux ordinateurs portables.** Réglé à la main, le DNS les suit partout : au travail, à l'hôtel ou chez des amis, plus aucun site ne s'ouvrirait. Il faut alors le remettre en « automatique ». Dans le doute, ne touchez à rien : le mode de secours marche très bien. Sur un téléphone, le réglage ne concerne que le Wi-Fi de la maison.

## 2. La page d'accueil

Ouvrir **http://jollyrogerNN.local**. On y trouve :

- une carte par service de la famille (films, musique, livres, demandes…), avec un voyant (vert = en ligne, orange = démarrage, rouge = en panne) ;
- en haut, le **bandeau d'état** : la météo, l'état du serveur et les identifiants à donner quand une page demande de se connecter (un clic les copie) ;
- le menu **Administration** : les outils du capitaine, rangés à part pour que l'accueil reste celui de la famille. Rien à y faire pour l'équipage ;
- le menu **Aide rapide**, qui reprend l'essentiel de ce guide sous forme de fiches ;
- la petite liste des langues, en haut à droite à côté du bouton du thème, passe l'accueil en anglais (**English**) ou le ramène en français, sans quitter la page. Un navigateur réglé en anglais l'affiche d'office en anglais ;
- les menus **Manuel en ligne** et **Manuel PDF**, qui ouvrent ce manuel.

![La page d'accueil : l'état du serveur en haut, puis une carte par service avec son voyant ; en haut à droite, la liste des langues. Cliquer sur l'identifiant ou le mot de passe du bandeau le copie (masqué sur cette capture).](ArrMada_Documentation_images/accueil.png "La page d'accueil Homer")

![La page Aide rapide : les premiers pas, les applis pour téléphone et liseuse, et ce qui est bon à savoir.](ArrMada_Documentation_images/aide.png "La page Aide rapide de l’accueil")

**Retour au port en un clic.** Dans chaque appli ouverte depuis l'accueil, une petite **languette au pavillon pirate**, au bord gauche de l'écran, ramène à l'accueil (avec Le Pont, elle ramène au Pont). Dans l'appli Jellyfin (téléphone, TV), c'est la ligne **Accueil ArrMada** du menu ☰.

![La languette au pavillon pirate, au bord gauche (ici dans Navidrome) : un clic ramène à l'accueil.](ArrMada_Documentation_images/bouton-accueil.png "Le bouton de retour à l'accueil")

**En bref.** ① Ouvrir **Le Pont** depuis l'accueil. ② Choisir un onglet : **Films**, **Séries**, **Musique** ou **Livres**. ③ Cliquer sur **Lecture**. Le reste, ci-dessous, est pour les curieux.

**Le Pont : tout au même endroit.** La carte **Le Pont** de l'accueil (ou http://pont.jollyrogerNN.home) ouvre une interface sombre, façon plateforme de streaming. En haut de l'accueil, une grande affiche propose de **Reprendre** le film en cours ; dessous, ce qu'on regardait, les films, séries et albums arrivés récemment, puis les applications pour **Regarder, écouter, lire** (Jellyfin, Navidrome, Calibre-Web, Invidious…), suivies, plus discrètes, de celles pour **Demander un contenu** (Seerr, Lidarr, Bindery, MeTube : le navire fait le reste tout seul) et, tout en bas, de quoi **soutenir ArrMada**. Son avatar se change dans **Mes préférences → Mon avatar** (ou d'un clic sur son nom, en haut à droite) : un dessin de la galerie, par catégories, ou une photo ; il suit sur la télé, dans Jellyfin. Les affiches tiennent sur deux lignes : **Tout afficher +** montre la suite. Les onglets **Musique** et **Livres** n'apparaissent que si le capitaine les a laissés allumés. Les onglets **Films**, **Séries**, **Musique** (par albums ou par **Artistes**) et **Livres** montrent toute la bibliothèque, triée comme on veut ; **Découvrir** sert à chercher et à demander un film ou une série d'un geste. Le suivi du serveur reste à portée dans le menu **Plus** : **En cours**, **Calendrier**, **État des applications**, **Aide** (premiers pas, applis pour le téléphone et la liseuse avec l'adresse à copier, manuels), **Mes préférences**. **Lecture** (ou **Reprendre**) lance le film tout de suite, en plein écran, à l'endroit où on s'était arrêté ; Jellyfin retient la position, on peut finir sur la télé. **Voir la fiche** ouvre le film dans Jellyfin (bandes-annonces, distribution, choix de la version). Une série reprend à l'épisode suivant. Un album se joue sur place : une petite barre de lecture reste en bas pendant qu'on se promène (et sur l'écran verrouillé du téléphone). Un livre ouvre sa fiche : **Lire** (PDF, dans le navigateur) ou **Télécharger** (EPUB, pour l'appli de lecture du téléphone). Navidrome, Calibre-Web et la liseuse restent là, et chaque appli garde sa carte. Sombre ou clair, en six langues : tout se règle dans les **Mes préférences**. On préfère les cartes ? **Mes préférences → Interface → Classique**, ou **Ouvrir l'accueil classique** dans le menu **Plus** : ce choix ne vaut que pour cet appareil. Un clic sur votre nom, en haut à droite : **Mon compte et mot de passe**, et **Se déconnecter** (de toutes les applis d'un coup).

## 3. Se connecter

Un **seul compte** (Authentik) ouvre tous les services, une fois par session :

- adresse de connexion : http://auth.jollyrogerNN.home
- votre identifiant vous est donné par le capitaine ; à cette même adresse, on change son mot de passe (bas de la page) et on se déconnecte (menu de l'avatar, en haut à droite) ;

![La page de connexion, sur la carte au trésor du navire : identifiant, puis mot de passe ; en dessous, la porte des amis de passage (🧭 Entrer comme invité). Une fois connecté, tous les services s'ouvrent sans redemander. Le capitaine Jack veille sur Tortuga, le Kraken des Demandes sur les commandes de films.](ArrMada_Documentation_images/connexion-authentik.png "La page de connexion Authentik")

![« Mon compte » : changer son mot de passe en bas de la page.](ArrMada_Documentation_images/mon-compte.png "« Mon compte » dans Authentik")

**Des amis de passage ?** Sous le formulaire, le bouton **🧭 Entrer comme invité** ouvre Le Pont sans compte ni mot de passe : films, séries, musique et livres déjà à bord, rien d'autre (ni demande, ni réglage ; parmi les applis, seulement Invidious, YouTube sans pub), et rien n'est retenu de ce qu'ils regardent. **Se connecter**, en haut à droite, ramène au formulaire.

Jellyfin et Invidious n'ont pas besoin de ce login depuis la maison. Navidrome, Calibre-Web, Seerr, Uptime Kuma et Portainer ont **en plus** leur propre écran de connexion.

## 4. Regarder un film ou une série — Jellyfin

- Navigateur : **http://jellyfin.jollyrogerNN.home** (ou la carte Jellyfin de l'accueil) → cliquer sur son profil, **laisser le mot de passe vide** et cliquer **Se connecter**. Cocher « Se souvenir de moi » : l'appareil reste ensuite connecté.
- TV / téléphone : appli **Jellyfin** (Android, Android TV, Fire TV), **Streamyfin** (iPhone, iPad) ou **Swiftfin** (Apple TV). Le serveur apparaît en général tout seul dans la liste des serveurs trouvés : le choisir. Sinon, taper simplement l'adresse du serveur (`192.168.1.X`, affichée sur l'accueil), sans rien d'autre : l'appli trouve le reste. Pour emporter des films hors de la maison : chapitre 10.
- **Le plus simple** : Le Pont → *Plus* → *Aide* → **📲 Installer sur cet appareil** (ou l'accueil classique → *Aide*). La page reconnaît l'appareil et propose, au choix : un raccourci ArrMada sur le bureau ou l'écran d'accueil, les bonnes applis Jellyfin et musique avec l'adresse du serveur à copier, et un QR code à scanner depuis le téléphone.
- **Sur la télé, pas à pas** : touche *Accueil* de la télécommande → le magasin d'applis (*Google Play* ou *Appstore*) → chercher « Jellyfin » → *Installer* → l'ouvrir : le serveur apparaît, le choisir, puis son profil. Une seule fois : ensuite, l'appli s'ouvre directement.
- **Envoyer depuis le téléphone (Chromecast, Google TV)** : dans l'appli Jellyfin du téléphone, le bouton *Caster* (petit écran en haut) envoie le film sur la télé. Si la télé a déjà l'appli Jellyfin, mieux vaut s'en servir : meilleure image, et la télécommande suffit.
- **Plusieurs écrans en même temps** : oui, chacun le sien. Quand une télé ne sait pas lire un film tel quel, le serveur le convertit en direct : un vieux PC en suit un ou deux à la fois, au-delà l'image peut saccader. Avec son propre compte, chacun retrouve sa reprise de lecture sur n'importe quel écran.

![1. Cliquer sur son profil (ici « famille », sous le pavillon ArrMada) : le mode d’emploi est rappelé juste en dessous.](ArrMada_Documentation_images/jellyfin-profils.png "Jellyfin : choix du profil")

![2. Laisser le mot de passe vide, cocher « Se souvenir de moi », puis « Se connecter ».](ArrMada_Documentation_images/jellyfin-mot-de-passe-vide.png "Jellyfin : connexion sans mot de passe")

![3. L’accueil de Jellyfin : films, séries et TV en direct, puis « Continuer de regarder » et, plus bas, les derniers films et séries ajoutés (la musique est dans Navidrome).](ArrMada_Documentation_images/jellyfin-accueil.png "Jellyfin : page d'accueil")

**Une cale bien rangée.** Chaque film arrive sous son titre français ; dans la bibliothèque « Films », on filtre par genre.

**Les trésors du domaine public.** La bibliothèque **Films libres** s'enrichit seule, quelques films par nuit : les grands classiques libres de droit (Chaplin, Keaton, *Metropolis*, *Le Cuirassé Potemkine*…) et des courts métrages, les plus connus d'abord. De la musique libre arrive de même dans Navidrome (dossier « Libre »), et des classiques de la littérature française dans la bibliothèque. Tout est légal, à regarder et partager sans arrière-pensée. Le capitaine peut aussi s'en tenir là : sans téléchargements, le navire vit de ces trésors et de vos propres fichiers, sans Seerr ni VPN.

**Son propre compte.** Le profil « famille » mélange tout : le « Reprendre » d'un parent côtoie le dessin animé du petit dernier. Le serveur prépare donc quatre comptes personnels (**Profil1** à **Profil4**), chacun avec sa liste « Reprendre », ses favoris et ce qu'il a déjà vu. Ils restent cachés tant que les parents ne les ont pas activés : c'est à eux de voir avec le capitaine. Le profil « famille », lui, est toujours là, sans mot de passe. Le capitaine crée ou active un compte en deux minutes (page Réglages, bouton **👥 Gérer l'équipage**) : un identifiant et un mot de passe, les mêmes pour la connexion, les films et la musique. Pour un enfant, il choisit aussi un **palier d'âge** (🧸 Tout-petit : « TP » seulement ; 🧒 Enfant : jusqu'à « -10 » ; 🧑‍🎓 Ado : « -12 » ; 🎧 Grand ado : « -16 » ; 🧑 Adulte : tout ; les paliers suivent la signalétique du pays du serveur) ; avec l'année de naissance, le palier monte tout seul avec l'âge. Il peut aussi fixer un **temps d'écran** par jour, de 30 minutes à 4 heures.

**En français, s'il vous plaît.** Quand un film existe en plusieurs langues, Jellyfin lance d'office la **version française** : plus besoin de supplier John Wick de parler la langue de Molière. Pour une autre langue, juste pour ce film : sur sa fiche, menu **Audio**, avant de lancer la lecture (ou l'icône ⚙️ pendant la lecture). Pour passer en VO **une fois pour toutes** : icône de profil → *Paramètres* → *Lecture* → *Langue audio préférée*. Un film sans VF reste, lui, dans sa langue d'origine.

![4. La fiche d’un film : la piste française (« French ») est déjà choisie ; le menu Audio propose les autres langues.](ArrMada_Documentation_images/jellyfin-film-audio.png "Jellyfin : choix de la langue audio")

**Chacun sa langue.** Le capitaine peut régler votre compte une fois pour toutes (*Réglages* → 👥 *Équipage* → *Langues*) : films en version originale ou dans une autre langue, sous-titres seulement si besoin, toujours ou jamais, et dans quelle langue. L'un regarde en VO sous-titrée, l'autre en français, sur le même fichier. Et pendant la lecture dans Le Pont, un menu en haut à droite change la **bande son** quand le film en a plusieurs : il reprend au même endroit. À noter : un film qui n'est arrivé qu'en français ne parlera pas japonais pour autant, même en insistant.

**Sous-titres (mode sourds et malentendants).** Si le capitaine l'a activé, chaque film et chaque épisode reçoit tout seul un sous-titre **français**, de préférence adapté aux sourds et malentendants (les dialogues, mais aussi *[porte qui claque]* ou *♪ musique inquiétante ♪*). Il s'affiche automatiquement, même sur un film en VF ; le bouton **CC** permet d'en choisir un autre ou de le masquer. Un film tout juste arrivé peut attendre son sous-titre quelques heures. Sur un serveur assez puissant, un film qui n'en a aucun nulle part reçoit même un sous-titre écrit par le serveur lui-même, en écoutant les dialogues : il arrive un ou deux jours plus tard, avec les paroles seulement, et parfois une petite faute d'oreille. Tout le monde n'est pas obligé d'en profiter : le capitaine peut réserver l'affichage automatique aux membres sourds ou malentendants (« 🦻 Toujours affichés », étape Langues de leur compte) ; chez les autres, les sous-titres restent à portée du bouton **CC**.

**La TV en direct.** Jellyfin propose aussi les chaînes gratuites, avec leur logo et le guide des programmes : rubrique **TV en direct**, onglets **Chaînes** et **Guide**. Derrière une Freebox, ce sont les chaînes de la TNT qu'elle diffuse (TF1, M6 et leurs chaînes sœurs n'y sont pas : Free ne les partage pas). En mode sourds et malentendants, chacune existe aussi en version **« … sous-titrée »**, juste après les autres : France 2 est la 2, France 2 sous-titrée la 102. Sans Freebox, ce sont les grandes chaînes gratuites du pays, reçues par Internet ; chaque matin le serveur essaie chaque chaîne, et celle qui ne répond pas disparaît jusqu'au lendemain. Les chaînes payantes n'y sont jamais.

**Et si l'accueil affiche Plex ?** Le capitaine peut ajouter **Plex**, une autre appli pour les mêmes films et séries, à côté de Jellyfin ou à sa place sur l'accueil. Il faut alors un compte gratuit sur plex.tv : le capitaine vous invite dans la « maison Plex », puis on se connecte avec ce compte, sur la carte Plex de l'accueil ou dans l'appli **Plex** de la télé ou du téléphone. Les films sont les mêmes : seule la façon de les regarder change.


## 5. Demander un film ou une série — Seerr

1. Ouvrir **http://seerr.jollyrogerNN.home**, se connecter avec le profil **famille** (mot de passe vide), comme dans Jellyfin.
2. Chercher le titre → **Demander**.
3. La demande est acceptée d'office. Le film est cherché puis téléchargé, et il apparaît seul dans Jellyfin, en général en quelques minutes à quelques heures : le temps de faire le pop-corn, ou de le laisser refroidir.

![Seerr, page Découvrir : tendances et films populaires, ou la barre de recherche en haut (films parodiques, inventés pour les captures).](ArrMada_Documentation_images/seerr-decouvrir.png "Seerr : page Découvrir")

![La fiche d'un film : le bouton « Demander » en haut à droite suffit.](ArrMada_Documentation_images/seerr-film.png "Seerr : fiche d'un film")

**Et ensuite, que se passe-t-il ?** Rien à faire : tout l'équipage s'active en coulisses, dans l'ordre ci-dessous. Le capitaine n'a même pas besoin d'être réveillé.

![Le voyage d'un film : de la demande dans Seerr à l'affiche dans Jellyfin, en six escales. La recherche et le téléchargement passent par le tunnel du VPN.](ArrMada_Documentation_images/voyage-film.svg "Le voyage d'un film")

Bon à savoir :

- les films arrivent en **version française** (VF : doublée en français ; VO : version originale), en qualité HD ;
- un film **sans VF disponible** reste « demandé » et sera téléchargé dès qu'une VF sortira. Une **série** sans VF au bout de trois semaines arrive en VO sous-titrée français, puis passe en VF d'elle-même quand elle sort ;
- un film encore au cinéma n'est téléchargé qu'à sa sortie en location ou en vente (VOD, Blu-ray) ;
- **vos demandes passent devant** les téléchargements automatiques et démarrent aussitôt.

## 6. Musique — Navidrome

- Navigateur : **http://navidrome.jollyrogerNN.home** (login Navidrome). Si elle s'affiche en anglais à la première visite : recharger la page (**F5**).
- **Radios** : menu **Radios**, 13 stations (France Inter, RTL, franceinfo, NRJ, Skyrock…) ; un clic pour écouter.

![Navidrome : toute la musique de la maison, chaque album avec sa pochette. Le menu de gauche mène aux artistes, aux titres, aux playlists et aux radios.](ArrMada_Documentation_images/navidrome-albums.png "Navidrome : les albums")

![Le menu Radios : un clic sur une station pour l'écouter.](ArrMada_Documentation_images/navidrome-radios.png "Navidrome : les radios")

- Téléphone : une appli « Subsonic » — Symfonium (Android, la plus complète), Amperfy (iPhone), Substreamer (Android, iPhone). Serveur : `http://navidrome.jollyrogerNN.home`. Identifiant et mot de passe : **le même mot**, celui de votre profil en minuscules (`profil1`, `profil2`…). À changer dans Navidrome (icône de profil → *Personnel*) si vous y tenez.
- **Sur un ordinateur, avec VLC** : la même page (📲 *Installer sur cet appareil*) donne **ArrMada-Radios** (toutes les radios du bord, sans passer par Navidrome) et **ArrMada-Musique** (toute la musique de la maison, via le dossier réseau **Musique**, compte `famille`, mot de passe `famille`, en lecture seule). Un double-clic, et VLC joue.
- **Chacun son compte** : vos playlists, vos favoris et vos « écoutés récemment » restent les vôtres. Fini les playlists « Sieste » de l'un envahies par le métal de l'autre (et inversement).
- **Découvertes** : chaque semaine, votre playlist « Découvertes » propose deux artistes proches de ce que vous écoutez et aimez (le cœur ♥). Plus vous mettez de cœurs, plus elle vise juste.
- **Biographies et paroles** : biographies des artistes en français, et paroles synchronisées pendant l'écoute.

- **Analyse sonore (AudioMuse-AI), sur les machines puissantes seulement.** Chaque nuit, la musique est « écoutée » pour en tirer son empreinte sonore. Ce qu'on y gagne :
  - dans Navidrome, **Mix instantané** sur un morceau : une file de titres qui *sonnent* pareil, quel que soit l'artiste ;
  - chaque dimanche, des **playlists par ambiance** ;
  - sur **http://audiomuse.jollyrogerNN.home** (compte admin) : recherche en texte libre (« piano calme »), carte de la musique, réglages.

  Seulement sur un serveur assez puissant : sinon, ces fonctions n'apparaissent pas.

**Et si l'accueil affiche Airsonic ?** Le capitaine peut ajouter **Airsonic**, une autre appli pour la même musique, à l'allure plus classique, avec des podcasts. Identifiant et mot de passe : les mêmes que pour Navidrome (votre profil en minuscules), et les mêmes applis « Subsonic » sur téléphone, avec l'adresse `http://airsonic.jollyrogerNN.home`. Découvertes, paroles et radios restent dans Navidrome.

## 7. Livres — Calibre-Web et Bindery


- Lire en ligne : **http://calibreweb.jollyrogerNN.home**.

![Calibre-Web, la « Bibliothèque de bord » : un clic sur une couverture pour lire en ligne ou télécharger le livre. Le menu de gauche trie par auteur, série ou catégorie.](ArrMada_Documentation_images/calibreweb.png "Calibre-Web : la bibliothèque")

- Liseuse (KOReader, Moon+ Reader…) : catalogue OPDS `http://calibreweb.jollyrogerNN.home/opds`.
- Kobo : la synchronisation se demande au capitaine, qui l'active une fois pour toutes (Calibre-Web → Admin → Configuration → synchro Kobo) ; ensuite, les livres arrivent seuls sur la liseuse.
- **Kindle ou PocketBook** : dans Le Pont, sur la fiche d'un livre, **📧 Envoyer à ma liseuse**. La première fois, donner l'adresse de la liseuse (…@kindle.com ou …@pbsync.com) ; la fiche explique où la trouver, et l'adresse à autoriser chez Amazon (celle du capitaine). Ensuite, un clic suffit : le livre arrive en quelques minutes. Possible seulement si le capitaine a réglé son e-mail.
- Demander un livre : **http://bindery.jollyrogerNN.home** → suivre un auteur ou chercher un titre ; il arrive seul dans Calibre-Web.

![Bindery : les auteurs suivis (« Surveillé »). Le bouton vert « Ajouter un auteur » en suit un nouveau ; ses livres arriveront seuls dans Calibre-Web.](ArrMada_Documentation_images/bindery.png "Bindery : les auteurs suivis")

- **Auteurs déjà suivis** : une quinzaine d'auteurs parmi les plus lus (Musso, Bussi, Dicker, Hugo, Verne…) : leurs livres arrivent seuls, et les nouveautés à leur sortie.
  - Un auteur qui ne plaît pas : le retirer dans Bindery. Certains livres arrivent en quelques minutes, d'autres en quelques jours.
- **Déposer ses propres livres depuis un ordinateur** : ouvrir le dossier réseau **Livres** et y glisser les fichiers (epub, pdf, mobi, azw3, cbz…), un par un ou par dossiers entiers. Ils sont convertis si besoin, rangés dans la bibliothèque en une à deux minutes, puis disparaissent du dossier : c'est normal, ils sont à bord.
  - Windows : dans la barre d'adresse de l'Explorateur, taper `\\jollyrogerNN.local\Livres` (la machine apparaît aussi dans *Réseau*).
  - Mac : Finder → *Aller* → *Se connecter au serveur* → `smb://jollyrogerNN.local/Livres`.
  - Linux : gestionnaire de fichiers → `smb://jollyrogerNN.local/Livres`. Android : une appli de fichiers qui sait ouvrir un partage SMB (CX Explorateur, Solid Explorer…).
  - Identifiant **admin** et le mot de passe affiché en haut de l'accueil ; cocher « mémoriser ».
- Un seul livre depuis le navigateur : dans Calibre-Web, compte admin, bouton **Téléverser** en haut de la page.
- Des centaines de livres déjà rangés sur un NAS : le capitaine les fait copier une fois pour toutes.
- **Genres en français** : chaque livre reçoit un ou deux genres simples (Aventure, Policier, Jeunesse…), menu **Catégories** de Calibre-Web.
- **La bibliothèque rangée comme sur une étagère** : le dossier réseau **Bibliothèque** (même adresse que *Livres*) montre chaque livre par genre puis par auteur, en lecture seule.

## 8. YouTube sans pub — Invidious

Invidious, c'est YouTube **sans aucune publicité**. Pas besoin de compte, et YouTube ne suit pas ce que vous regardez.

- **Ouvrir une vidéo** : **http://invidious.jollyrogerNN.home**, puis la barre de recherche. Pour une vidéo YouTube reçue par message, remplacer `www.youtube.com` par `invidious.jollyrogerNN.home` dans le lien.
- **Garder une vidéo ou sa musique** : copier son lien et le coller dans **MeTube** (section suivante). Invidious n'a volontairement pas de bouton « Télécharger » : MeTube s'en charge, en bien meilleure qualité.
- **La page d'accueil** (« Populaire ») montre les dernières vidéos des chaînes suivies sur le serveur. Pour en suivre d'autres : se connecter (en haut à droite) et s'abonner.
- **Applis** : Clipious (Android), Yattee (iPhone).

![Invidious : la page « Populaire » montre les dernières vidéos des chaînes suivies, et la barre de recherche trouve tout le reste. Aucune publicité.](ArrMada_Documentation_images/invidious.png "Invidious : YouTube sans pub")


## 9. Télécharger une vidéo ou sa musique — MeTube

MeTube récupère une vidéo YouTube (ou d'environ 1 800 autres sites) **en haute qualité avec le son**, ou **seulement sa musique**, en quelques secondes.

1. Ouvrir **http://metube.jollyrogerNN.home** (carte MeTube de l'accueil ; se connecter avec l'utilisateur `admin` si on le demande).
2. Coller le lien de la vidéo dans le grand champ.
3. Choisir **Type** : **Video**, ou **Audio** pour la musique seule.
4. Cliquer sur **Download**. Quand la ligne passe dans **Completed**, cliquer sur son titre pour récupérer le fichier sur l'ordinateur ou le téléphone.

![MeTube : coller le lien, choisir Video ou Audio, puis Download. Les fichiers terminés s'affichent dans Completed (l'interface est en anglais).](ArrMada_Documentation_images/metube.png "MeTube : télécharger une vidéo ou sa musique")

Bonus : la musique téléchargée arrive **toute seule dans Navidrome** (artiste, titre et pochette compris). Les vidéos, elles, restent dans MeTube : pour les garder, cliquer sur leur titre dans **Completed** et les enregistrer sur l'appareil.

> Ce que vous téléchargez reste pour la maison : ne rediffusez pas une vidéo ou une musique dont vous n'avez pas les droits. Comme pour le reste du serveur, l'équipage reste dans les clous.

## 10. Depuis l'extérieur

Le navire ne quitte pas le port : **les services ne s'utilisent qu'à la maison**, sur le réseau de la box. En vacances, chez des amis ou en 4G, l'accueil et les services restent introuvables, c'est voulu : rien n'est exposé sur Internet, et aucun pirate (un vrai, cette fois) ne peut venir frapper à la coupée.

Seul le capitaine connaît un chemin secret, **Tailscale** : une coursive sécurisée par laquelle il vient inspecter la coque, faire l'entretien et prévenir les avaries à distance, sans déranger l'équipage.

**Emporter des films en vacances.** Il suffit de faire ses provisions avant de larguer les amarres : dans l'appli Jellyfin du téléphone ou de la tablette, ouvrir le film ou l'épisode puis **Télécharger** (flèche vers le bas, ou menu ⋮). Il se regarde ensuite **hors ligne**, en avion, en camping ou au milieu de l'océan.

- **Android** : l'appli **Jellyfin** officielle sait le faire ; **Findroid** (gratuite) fait mieux, et note au retour à la maison ce qui a été vu hors ligne.
- **iPhone et iPad** : l'appli **Streamyfin** (gratuite), à connecter au serveur comme Jellyfin, avec le profil famille (chapitre 4).
- **Prévoir la place** : un film en 720p pèse 1 à 2 Go, un épisode quelques centaines de Mo.
- **La musique et les livres** voyagent aussi : les applis Symfonium et Amperfy gardent albums et playlists hors ligne (chapitre 6), et la liseuse emporte ses livres (chapitre 7).

## 11. Ça ne marche pas ?

Tableau : Problèmes courants et solutions (utilisateurs)

| Symptôme | À faire |
|---|---|
| `xxx.jollyrogerNN.home` introuvable | L'appareil n'est pas en mode normal (chapitre 1) : passer par l'accueil, `http://jollyrogerNN.local`. |
| Voyant orange | Démarrage en cours : attendre 2-3 minutes. |
| Le film demandé n'est toujours pas là | Patience, moussaillon : quelques heures pour un film courant, plus pour une rareté. Un film sans VF ou encore au cinéma attend sagement sa sortie (chapitre 5). |
| Un film a le mauvais titre ou la mauvaise affiche, ou la vidéo ne va pas (mauvais film, pas de son, image qui saute) | Dans Le Pont, ouvrir le film (ou l'épisode), puis **Un souci avec ce titre ?** : choisir la bonne fiche parmi celles proposées, ou **Chercher une autre version** (elle arrive toute seule, comme une demande). Pas besoin du capitaine. Un autre souci : **Autre chose** lui envoie un message court, sur son téléphone. |
| Voyant rouge | Prévenir le capitaine. |
| « Téléchargements à l'arrêt (VPN coupé) » dans le bandeau | Les téléchargements sont en pause (aucun risque) ; ils reprennent seuls. |
| Plus aucune adresse `xxx.jollyrogerNN.home` ne marche, d'un coup | L'adresse du serveur a peut-être changé (coupure de la box) : prévenir le capitaine. |
| Un appareil n'a plus accès | Il a pu être classé « objet connecté » : le capitaine l'autorise dans **Appareils**. |
| C'est lent | Prévenir le capitaine **au moment** de la lenteur : il pourra en trouver la cause. |
| L'accueil et tous les services ne répondent plus pendant une à deux minutes | Une installation est en cours (relance du script ou bouton **Appliquer** de la page Réglages) : Pi-hole et Traefik redémarrent. Patienter puis recharger la page. |
| Le navigateur parle de certificat ou de connexion non sécurisée | Normal : le serveur fonctionne en `http://`. Retaper l'adresse en commençant par `http://`. |
| L'accueil ne montre pas un changement annoncé | Recharger la page en forçant : **Ctrl+F5** (ou **Cmd+Maj+R** sur Mac). |
| Des films ou de la musique ont disparu d'un coup | Ils sont sans doute sur un disque USB d'appoint qui a été éjecté ou débranché : rien n'est perdu, ils reviennent quand le disque est rebranché. Sinon, prévenir le capitaine. |
| Un film ancien, que personne ne regardait plus, a disparu | Quand le disque se remplit, le serveur fait de la place en effaçant les films les moins regardés. Le redemander (chapitre 5) : il revient tout seul. |
| Mot de passe oublié | Demander au capitaine : il en donne un nouveau en un clic (fenêtre Équipage de sa page Réglages). |
| « Temps d'écran écoulé », plus de lecture possible | Le temps de films et séries du jour, réglé par les parents, est fini : tout revient demain matin. Une soirée spéciale ? Le capitaine peut ajouter 30 minutes (page Réglages, **👥 Gérer l'équipage**). La musique et les livres ne sont pas comptés. |
| Plus rien ne répond, même l'accueil, depuis longtemps | Le serveur est peut-être éteint (bouton « Éteindre » ou coupure de courant) : un appui **bref** sur le bouton marche du PC le rallume, tout revient seul en 3 minutes environ. |

## 12. Soutenir le projet

ArrMada, le logiciel qui fait tourner le navire, est gratuit et libre. S'il vous rend service, un **petit don mensuel**, même de 1 ou 2 €, aide son auteur à le faire vivre dans la durée (un don ponctuel aussi) :

<!-- @@DONS@@ -->

Les mêmes liens sont sur l'accueil, tout en bas : « Pour soutenir le projet ArrMada, c'est par ici ». Rien n'est payé tout seul : le lien ouvre simplement le site choisi.

# Annexe

## A. Petit lexique

Les mots un peu techniques croisés dans ce manuel, en mots de tous les jours.

- **Adresse IP** : le « numéro de rue » d'un appareil sur le réseau, par ex. `192.168.1.10`. Chaque appareil de la maison a le sien, donné par la box.
- **Box** : le boîtier de votre fournisseur d'accès (Freebox, Livebox…). Il relie la maison à Internet et distribue les adresses IP.
- **Capitaine** : dans ce manuel, la personne qui installe et entretient le serveur. L'**équipage**, c'est le reste de la famille.
- **DNS** : l'annuaire du réseau. Il traduit un nom facile à retenir (`jellyfin.jollyrogerNN.home`) en adresse IP. Celui du serveur sait en plus refuser les adresses des publicités.
- **Flux** (*stream*) : une vidéo ou une musique envoyée au fur et à mesure qu'on la regarde, sans attendre qu'elle soit entièrement téléchargée.
- **`.home`** : la fin d'adresse des **services** du serveur (`jellyfin.jollyrogerNN.home`…), répondue par le DNS du serveur. Il faut que l'appareil utilise ce DNS, et en échange : un nom par service et la connexion unique.
- **Homer** : la page d'accueil, avec ses cartes et leurs voyants vert, orange ou rouge.
- **Liseuse** : une tablette à encre électronique faite pour lire des livres (Kobo, Kindle…).
- **`.local`** : la fin d'adresse réservée au nom d'une machine qui s'annonce elle-même sur le réseau de la maison (mDNS, aussi appelé Bonjour). `jollyrogerNN.local`, c'est le navire en personne : l'accueil, le dossier Livres, SSH. Aucun réglage, mais un seul nom par machine.
- **Métadonnées** : tout ce qui décrit une œuvre sans en faire partie : titre, année, affiche, résumé, pochette d'album, nom de l'auteur.
- **NAS** : un boîtier de disques branché au réseau, qui garde des fichiers pour toute la maison. Le serveur peut y ranger ou y lire films, musique et livres.
- **OPDS** : un catalogue de livres que les liseuses et applis de lecture savent parcourir pour télécharger un livre directement depuis la bibliothèque du serveur.
- **SDH** : sous-titres « pour sourds et malentendants » : les dialogues, mais aussi les bruits, la musique et qui parle (« [porte qui claque] »).
- **Serveur** : un ordinateur qui reste allumé pour rendre des services aux autres appareils. Ici, le PC qui fait tourner ArrMada (un ancien fait très bien l'affaire).
- **SMB / Samba** : le langage de partage de fichiers de Windows, compris aussi par les Mac et les NAS. Les dossiers réseau « Livres » et « Bibliothèque » sont des partages SMB ; Samba est le logiciel qui le parle sur le serveur.
- **Sous-titres** : le texte des dialogues affiché en bas de l'image. Bazarr va les chercher tout seul, en français.
- **SSO** (*Single Sign-On*, connexion unique) : un seul identifiant et un seul mot de passe pour tous les services, au lieu d'un par logiciel.
- **Torrent** : une façon de télécharger un fichier en récupérant des petits morceaux chez plein de gens à la fois, et en partageant à son tour ce qu'on a déjà reçu.
- **Transcodage** : la conversion d'une vidéo, à la volée, dans un format ou une qualité que l'écran sait lire. Gourmand : la carte graphique du serveur s'en charge.
- **Uptime Kuma, Portainer** : deux outils du capitaine, l'un surveille que chaque service répond, l'autre gère les conteneurs. L'équipage peut les ignorer sans remords.
- **VF / VO** : version française (doublée) / version originale (dans la langue du tournage, souvent sous-titrée).
- **VPN** : un tunnel sécurisé vers un serveur à l'autre bout du monde. Les téléchargements de torrents passent par là : vu de l'extérieur, ils ne viennent pas de chez vous.

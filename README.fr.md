<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="Logo ArrMada : le pavillon qui flotte au vent" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Un script tout-en-un pour le serveur multimédia de toute la famille, et bien plus encore.</b><br>
  <sub>Auto-hébergé · Jellyfin / Plex · Sonarr · Radarr · Lidarr · Prowlarr · qBittorrent + VPN · Seerr · Navidrome · Authentik SSO · Pi-hole · Homelab : Proxmox, TrueNAS, Unraid</sub><br>
  Sur un simple PC, même ancien.<br>
  Films, séries, musique, livres, TV en direct et YouTube sans pub, avec un seul compte.<br>
  <i>Arr + armada : la flotte des applications « *Arr », sous pavillon pirate.</i>
</p>

<p align="center"><sub>ℹ️ Je sais que d'autres projets peuvent sembler proches, certains sous un nom presque identique. ArrMada en est assez différent et n'offre pas les mêmes fonctions : il installe et entretient tout le serveur de la maison (films, musique, livres, VPN, comptes de la famille, mises à jour…), et va sans doute plus loin sur ce terrain.</sub></p>

> 🧭 **Le Pont**, une interface unifiée par-dessus les applications (films, séries, musique et applis de la maison au même endroit, façon plateforme de streaming), installée par défaut. Les albums s'y écoutent et les livres s'y ouvrent sur place, et un bouton **Invité** sans mot de passe, sur la page de connexion, laisse les amis regarder, écouter et lire sans que rien ne soit retenu (`INVITE`, à la maison seulement). L'accueil classique reste à un clic, et le réglage `INTERFACE` le rend à tout le monde. Chacun choisit son avatar parmi 136 dessins rangés par thème (ou une photo), repris par Jellyfin, Authentik et Airsonic ; livres et musique peuvent être masqués (`PONT_LIVRES`, `PONT_MUSIQUE`). Voir [`pont/README.md`](pont/README.md) et le chapitre 1.3 du manuel du capitaine.

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Télécharger la dernière version</b></a> ·
  <a href="https://d3fqon.github.io/ArrMada/">🌐 Site</a> ·
  <a href="ArrMada_Manuel_Equipage.md">Manuel de l'équipage</a> ·
  <a href="ArrMada_Manuel_Capitaine.md">Manuel du capitaine</a>
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><img src="https://img.shields.io/github/v/release/d3fqon/ArrMada?label=version&color=2f62cf" alt="version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/d3fqon/ArrMada?color=blue" alt="GPL-3.0"></a>
  <img src="https://img.shields.io/badge/Debian%20%7C%20Ubuntu%20%7C%20Fedora%20%7C%20Alma-%E2%9C%93-A81D33?logo=linux&logoColor=white" alt="Debian | Ubuntu | Fedora | AlmaLinux">
  <img src="https://img.shields.io/badge/Podman-rootless-892CA0?logo=podman&logoColor=white" alt="Podman rootless">
  <img src="https://img.shields.io/badge/langues-6-success" alt="6 langues">
  <a href="https://github.com/d3fqon/ArrMada"><img src="https://img.shields.io/github/stars/d3fqon/ArrMada?style=social" alt="stars"></a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/MpDWEMJl1Wc"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="Voir la vidéo de présentation d'ArrMada (3 min)" width="780"></a><br>
  <sub>▶️ <a href="https://youtu.be/MpDWEMJl1Wc">Voir la présentation sur YouTube</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_fr.mp4">la télécharger</a> · <a href="https://youtu.be/bcIf04qg7aU">🇬🇧 English version</a></sub>
</p>

---

## ⚓ En deux mots

Vous avez un PC qui dort au grenier ? ArrMada en fait un **media center autonome** pour la maison :

**Pour toute la famille**

- 🎬 **Jellyfin** : films et séries sur la TV, le PC, la tablette ou le téléphone, chacun avec son profil ;
- 📡 **La TV en direct** dans Jellyfin : les grandes chaînes gratuites du pays par Internet, ou la TNT de la Freebox, avec logos et guide des programmes ;
- 🍿 **Plex**, en option : en plus de Jellyfin ou à sa place, pour ceux qui y ont leurs habitudes ;
- 🙋 **Seerr** : on demande un film, le navire va le chercher, le range et prévient quand il est prêt ;
- 🎵 **Navidrome** : musique et radios du pays, avec paroles et pochettes ;
- 🎧 **Airsonic-Advanced**, en option : en plus de Navidrome ou à sa place ;
- 📚 **Calibre-Web** : livres, en ligne ou sur liseuse ;
- 📺 **Invidious** : YouTube sans pub ni pistage.

**Sous le capot**

- 🔑 **Un seul compte (SSO)** : un identifiant et un mot de passe pour toutes les applis ; un clic sur son nom, dans Le Pont, pour changer de mot de passe ou se déconnecter de tout d'un coup ;
- 🛡️ **Moins de pubs** sur tous les appareils de la maison (Pi-hole) ;
- 📜 **Le mode libre de droits**, par défaut : sans VPN ni compte, 100 % légal. Chaque nuit, le navire embarque des œuvres libres : films du domaine public (Chaplin, Keaton…), musique sous licence libre, grands classiques de la littérature ;
- 🏴‍☠️ **Les téléchargements**, désactivés par défaut, facultatifs et cumulables avec le mode libre : ils exigent **votre propre abonnement VPN payant** (non fourni) et passent **toujours** par lui, jamais à découvert. Si le VPN tombe, ils s'arrêtent ;
- 🔧 **Une page Réglages** dans le navigateur, des mises à jour surveillées, une sauvegarde, un bilan de santé : **pas besoin de toucher au terminal** après l'installation ;
- 🌍 **Préréglages en six langues** : français, anglais, allemand, espagnol, italien et portugais du Brésil. Une question de l'assistant règle audio et sous-titres, radios, chaînes TV, genres des livres (**Le Pont**, l'assistant, la page Réglages et le manuel de l'équipage parlent les six langues ; l'accueil classique et le manuel du capitaine, français et anglais) ;
- ⛵ **ArrMada se met à jour en un clic** : sauvegarde d'abord, téléchargement vérifié, et retour tout seul à la version d'avant si la nouvelle échoue.

### 🧭 Deux interfaces, au choix de chacun

<table>
<tr>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/le-pont.png" alt="Le Pont, l'interface unifiée (conseillée) : films, séries, musique et livres au même endroit ; « Lecture » lance le film sur place"><br><b>🧭 Le Pont, l'interface unifiée (conseillée)</b><br><sub>films, séries, musique et livres au même endroit ; « Lecture » lance le film sur place</sub></td>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/accueil.png" alt="L'interface classique : une carte par application, pour qui préfère choisir la sienne"><br><b>🏠 L'interface classique</b><br><sub>une carte par application, pour qui préfère choisir la sienne</sub></td>
</tr>
</table>

Tout est installé et configuré par **un seul script Bash**, sans rien à modifier dedans : un assistant s'ouvre dans le navigateur au premier lancement.

### 📸 À bord

<p align="center">
  <a href="https://d3fqon.github.io/ArrMada/demo/"><b>▶ Essayer la démo en ligne</b> (Le Pont, Réglages, Appareils)</a><br>
  <sub><i>Démo : données fictives, sans serveur, pour imiter au plus près une vraie installation. Les films sont des œuvres libres (domaine public ou licence libre) lues depuis YouTube, avec les affiches et portraits d'époque de Wikimedia Commons (<a href="pont/demo/img/CREDITS.md">crédits</a>) ; chez vous, ils viennent de votre propre bibliothèque.</i></sub>
</p>

<table>
<tr>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/jellyfin-accueil.png" alt="Jellyfin : le cinéma de la famille"><br><sub>🎬 Jellyfin : le cinéma de la famille</sub></td>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/navidrome-albums.png" alt="Navidrome : musique et radio"><br><sub>🎵 Navidrome : musique et radio</sub></td>
</tr>
<tr>
<td align="center"><img src="ArrMada_Documentation_images/seerr-decouvrir.png" alt="Seerr : demander un film"><br><sub>🙋 Seerr : demander un film</sub></td>
<td align="center"><img src="ArrMada_Documentation_images/reglages.png" alt="La page Réglages, sans terminal"><br><sub>🔧 La page Réglages, sans terminal</sub></td>
</tr>
</table>

## 🏴‍☠️ Une seedbox ? Oui, et bien plus

En une phrase, pour les connaisseurs : **une seedbox et une stack *arr avec Jellyfin, montées en une commande, pour la maison.**

- **Comme une seedbox** (option pair-à-pair, avec votre propre abonnement VPN) : qBittorrent derrière le VPN, le partage sur les trackers privés avec gestion du ratio, les torrents gratuits (« freeleech ») pour monter le ratio, le partage croisé.
- **Pas comme une seedbox** : elle ne s'arrête pas au téléchargement, tout arrive jusqu'au canapé (Jellyfin, Le Pont, profils de la famille, sous-titres, TV en direct, livres, musique) ; elle tourne à la maison, sur votre matériel, vos disques et votre NAS, pas sur un serveur loué dans un datacenter ; elle est faite pour une famille qui ne veut pas savoir ce qu'est un tracker (un assistant, une page Réglages, des réparations toutes seules) ; et le pair-à-pair n'est qu'une option : le mode libre, par défaut, se passe de VPN et ne télécharge que des œuvres libres de droits, en toute légalité (en plus de vos fichiers et de votre NAS).
- **Et de pair avec une seedbox louée ?** Pas de vrai intérêt, quel que soit le montage (pair-à-pair confié à la seedbox, ou mélange des deux) : un VPN coûte quelques euros par mois, une seedbox 5 à 20 ; à la maison, la place est celle de vos disques (des dizaines de To), contre 1 à 4 To loués ; et ArrMada soigne déjà le ratio tout seul (partage gardé, torrents gratuits, partage croisé). La seule limite est la connexion du foyer : avec une ligne lente (ADSL, 4G) ou une box qui bride l'envoi, une seedbox peut encore aider le ratio sur les trackers privés exigeants.

## ✨ Bien plus que des préréglages

Brancher Radarr sur qBittorrent et recopier des clés d'API, beaucoup de projets le font. ArrMada, lui, **fait vivre le navire tout seul**, jour après jour, avec ce qu'un capitaine ferait à la main s'il avait le temps :

- 🛃 **La douane du dimanche** : avant d'installer une nouvelle version d'une appli, le serveur lit ses notes de version et compare ses ports, ses dossiers, sa version majeure. Au moindre doute, il la met de côté et attend votre accord. Une appli qui ne redémarre pas revient **toute seule** à sa version d'avant, réglages compris.
- 🔐 **Mot de passe oublié ?** Un lien à usage unique depuis la page de connexion, envoyé au capitaine (alertes et e-mail), et `arrmada-password` sur le serveur.
- 🩺 **Un bilan de santé chaque matin** (`arrmada-doctor-doctor`, clin d'œil à Iron Maiden) : VPN, disques, sauvegardes, mises à jour, chaque point avec quoi faire et un code d'erreur ; bouton **🔧 Réparer** quand le remède est sûr (relancer une appli, rebrancher le VPN…) ; alertes sur le téléphone (ntfy, e-mail, Telegram, Discord…).
- 💾 **Une sauvegarde chaque nuit**, applis figées une minute pour une copie cohérente, jamais pendant un film ; copie hors de la maison en option ; tout remettre d'une seule commande.
- 🧹 **Un ménage intelligent** : quand le disque se remplit, les films **les moins regardés** partent en premier (Jellyfin sait qui a vu quoi), avec un quota par type de média, réglé au curseur. Qualité, films à succès et fermeté du ménage s'adaptent seuls à la taille du disque : petit disque, fichiers légers et films mieux notés pour garder un vaste choix ; grand disque, 1080p et beaucoup plus de titres.
- 🎟️ **Les trackers privés ménagés** : quand un tracker bloque le téléchargement pour cause de ratio, le navire coupe ses recherches automatiques, rend les téléchargements bloqués et laisse partager sans limite tout ce qui vient de lui, jusqu'au retour à la normale. Pour C411, le partage reste permanent : ses Zen se gagnent à la journée seedée.
- 📦 **Un partage à la mesure des disques** : plus les disques sont grands, plus les torrents des trackers privés restent en partage longtemps (cinq paliers, de moins de 450 Go à 8 To et plus, ou sur mesure en mode Expert), avec une réserve d'archive qui garde en partage les copies sorties de la bibliothèque, C411 d'abord, et cède avant que le disque ne déborde.
- 🚀 **qBittorrent suit la cadence, et un Turbo** : ses limites s'adaptent à la machine et aux disques ; le **Turbo** les fait sauter, ainsi que le bridage des heures de pointe : pendant un freeleech (le navire le propose), la nuit, ou pour une durée (de 3 h à une semaine, ou jusqu'à une date ; idéal en vacances), après quoi vos réglages reviennent tout seuls. Un tracker en freeleech passe en premier.
- 🌍 **Les règles de chaque tracker** : les trackers privés proposés suivent la langue du navire (interrupteur pour les autres) ; partage minimum, ratio minimum et interdiction du partage croisé de chacun sont connus et appliqués, votre ratio sur chacun est affiché, et en mode Expert chaque tracker se règle à part, dans son onglet **🔁 Peer-to-Peer**.
- 🚦 **La maison d'abord** : sur une petite connexion, les téléchargements se font discrets aux heures où la famille est en ligne et se rattrapent la nuit. Le VPN est surveillé : serveur lent remplacé, redirection de port réparée.
- 💽 **Plus de place sans rien changer** : les autres disques internes de la machine, les disques USB et le NAS rejoignent la bibliothèque comme un seul grand disque (un disque interne vide est préparé tout seul, un disque qui contient des données n'est jamais touché sans votre accord) ; bouton « Éjecter » sur la page Réglages. La longue-vue trouve les partages du réseau et dit pourquoi l'un d'eux refuse l'accès ; le stockage réseau de la maison peut même accueillir les films d'un second ArrMada installé ailleurs, par Tailscale.
- 🎬 **Une cale bien rangée** : films classés par genre sous leur titre français, séries passées en VO sous-titrée si la VF tarde, films du moment qui montent à bord tout seuls, découvertes musicales, paroles qui défilent en rythme.
- 🦻 **Pour les sourds et malentendants** : sous-titres adaptés cherchés pour chaque film, et sur une machine puissante, écrits par le serveur lui-même s'il n'en existe aucun (Whisper).
- 🧠 **Il s'adapte à la machine** : version légère sous 5,5 Go de mémoire, analyse sonore de la musique et Whisper seulement si le processeur suit, redémarrage de nuit seulement si un correctif l'exige et si personne ne regarde un film.
- ✅ **Une trentaine de tests de bout en bout** à chaque installation (demande, recherche, téléchargement par le VPN, lecture…), et la liste de tout ce que le serveur contacte sur Internet (`arrmada-doctor-doctor contacts`).

### 🏴‍☠️ Pourquoi « Jolly Roger » ?

Le **Jolly Roger** est le pavillon des pirates, et le nom du navire du capitaine Crochet. Dans ArrMada, chaque serveur est un navire de la flotte et **bat son propre pavillon** : il porte le nom d'un navire célèbre, tiré au sort à l'installation et libre de changer dans l'assistant : `jollyroger` (Peter Pan), `blackpearl`, `hollandaisvolant` ou `queenannesrevenge` (Pirates des Caraïbes), `executor` et `devastator` (les Destroyers de Dark Vador), `atlantis` (Albator), ou les vrais `belem` et `hermione`. Tout ce qui lui est propre en découle tout seul : ses adresses (`jellyfin.blackpearl.home`, `blackpearl.local`), le nom affiché sur l'accueil, celui des appareils. Un deuxième serveur chez les grands-parents ? `blackpearl02`, et les deux navires ne se marchent jamais dessus. Le logo suit la même idée : une cassette et deux tibias, le pavillon pirate de la musique et des films de la maison.

## 🧭 Ce qu'il faut

| | |
|---|---|
| 💻 Matériel | Un PC avec 4 Go de mémoire (8 conseillés) et un SSD de 120 Go pour le système, relié à Internet. Pour les médias, 1 To ou plus est confortable ; un petit disque convient aussi (palier Mini, dès 120 Go environ). Testé sur un PC de 2017 ; un modèle plus ancien devrait aussi faire l'affaire. ARM 64 bits (Raspberry Pi 5…) : non testé. Sa seule limite, convertir les films pour les appareils qui ne savent pas les lire directement, est facultative |
| 🐧 Système | Testé sur **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** et **AlmaLinux 10** (SELinux actif). Devrait aussi fonctionner sur leurs dérivées (Linux Mint, Pop!_OS, Rocky Linux, RHEL…), sans garantie |
| 🏴‍☠️ VPN | Seulement pour les téléchargements. Sans VPN, le navire tourne en **mode libre de droits** : œuvres légales uniquement, rien à régler |

Le chapitre 3 du [manuel du capitaine](ArrMada_Manuel_Capitaine.md) aide à choisir le matériel.

### 🏠 Fait maison, à la française

ArrMada est né comme un projet perso : il a été pensé, développé et testé pour un **usage personnel**, sur un seul serveur, à la maison. Beaucoup d'adaptations ont été faites pour qu'il puisse servir à d'autres (assistant de premier lancement, six langues, détection automatique du réseau…), mais il garde l'accent de son port d'attache :

- il s'adresse d'abord aux **utilisateurs français** : messages du script en français, réglages pensés pour les films et séries en VF. Des **préréglages** existent aussi pour l'anglais, l'allemand, l'espagnol, l'italien et le portugais du Brésil (première question de l'assistant) : audio et sous-titres, radios, chaînes TV, auteurs et sites de la langue choisie ;
- il a été mis au point **derrière une Freebox**, qui permet des réglages et des options nettement plus avancés que les box des autres fournisseurs.

Avec une autre box, l'essentiel fonctionne, mais **certaines fonctions ne sont pas garanties** :

- la **TV en direct** de la TNT dans Jellyfin, qui passe par le multiposte de la Freebox : elle diffuse les flux des chaînes sur le réseau de la maison. Avec les autres box, une **solution de repli** prend le relais : les grandes chaînes gratuites du pays, reçues par Internet. Derrière une Freebox, ce repli peut aussi la compléter, pour quelques chaînes de plus (réglage « TV en direct par Internet » de la page Réglages) ;
- le **blocage de la pub sur tous les appareils** et les **adresses des services** (`jellyfin.blackpearl.home`…) partout dans la maison : il faut pouvoir régler le DNS de la box, et toutes ne le permettent pas.

Si votre box est trop bridée, un **routeur du commerce** branché derrière elle devrait permettre de contourner ses limites : il laisse régler le DNS, et le blocage de la pub comme les adresses des services fonctionnent alors. La TV de la Freebox, elle, ne se remplace pas : le repli par Internet donne un peu moins de chaînes.

## 🚀 Installation

**Le plus simple : la clé USB** (un PC à recycler, rien à savoir de Linux). Télécharger [`ArrMada-USB.iso`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-USB.iso), la copier sur une clé USB avec [balenaEtcher](https://etcher.balena.io), brancher le PC à la box par un câble et le démarrer sur la clé. Choisir sa langue dans le menu : ⚠️ **le disque du PC est effacé**, puis tout s'installe tout seul. Quand l'écran affiche l'adresse du navire (par exemple `http://blackpearl.local`), l'ouvrir depuis un téléphone ou un ordinateur de la maison : l'assistant prend le relais. Debian ou Ubuntu déjà installé ? La ligne ci-dessous fait la même chose.

**Machine virtuelle prête à importer** : [`ArrMada-VM.qcow2`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.qcow2) pour TrueNAS SCALE, Unraid et Proxmox VE, [`ArrMada-VM.ova`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.ova) pour VMware ESXi, VMware Workstation et VirtualBox. L'importer (4 cœurs et 8 Go de mémoire conseillés, réseau en mode pont), la démarrer : sa console affiche l'adresse de l'assistant. Le disque s'agrandit tout seul si on l'agrandit (64 Go par défaut).

Sur le serveur, copier-coller **une seule ligne** dans le terminal, selon le système :

**Debian** (mot de passe de root demandé) :

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** et ses dérivées (Linux Mint, Pop!_OS…), ou un Debian installé sans mot de passe de root (votre propre mot de passe demandé) :

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, **Rocky Linux**, **RHEL** (votre propre mot de passe ; SELinux peut rester actif, [détails](docs/compatibilite-rhel.md)) :

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Elle télécharge la dernière version (le script et les manuels) dans `/opt/ArrMada` et lance l'installation.

Le script affiche alors l'adresse d'un **assistant** à ouvrir depuis n'importe quel ordinateur de la maison : on y choisit les sources (œuvres libres, téléchargements), le VPN s'il y a lieu, les comptes de la famille, la langue… puis le navire se construit tout seul (20 à 40 minutes la première fois). À la fin, l'accueil est sur `http://<nom-de-la-machine>.local`.

**Mises à jour** : quand une nouvelle version sort, la page Réglages (carte 🩺 Santé du navire) propose un bouton **Mettre à jour**. Le serveur fait une sauvegarde, télécharge la version en vérifiant son empreinte, l'installe, et revient tout seul à l'ancienne si quelque chose échoue (manuel du capitaine, 5.2).

**Proxmox VE** : dans le shell de l'hôte Proxmox, une seule commande crée la machine virtuelle et lance l'installation, dans l'esprit des *Proxmox VE Helper Scripts* :

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

Il télécharge l'image Debian 13 et vérifie son empreinte, crée la VM (UEFI avec Secure Boot, 4 cœurs, 8 Go si l'hôte les a, disque alloué au fil de l'eau), la démarre, puis affiche l'adresse de l'**assistant**. Les réglages avancés proposent le numéro, la taille, le stockage, le pont réseau et le VLAN, ou un fichier cloud-init déjà rempli. Une VM plutôt qu'un conteneur LXC : ArrMada fait tourner Podman sans root, un pare-feu et Tailscale, qui demanderaient dans un LXC des privilèges annulant son isolation.

**Installation 100 % automatique (cloud-init)** : pour une machine virtuelle (Proxmox, VirtualBox, Multipass…), le fichier [`cloud-init/arrmada.yaml`](cloud-init/arrmada.yaml) fait tout au premier démarrage, sans assistant ni question. On y remplit quelques lignes (nom de la machine, VPN, prénoms de la famille), on le donne comme « user data », et la machine télécharge la dernière version, vérifie son empreinte et s'installe seule. Les autres réglages se changent ensuite sur la page Réglages.

> 💡 Pour installer à la main : télécharger `ArrMada.tar.gz` et `SHA256SUMS` sur la [page des versions](https://github.com/d3fqon/ArrMada/releases/latest), vérifier l'archive avec `sha256sum -c SHA256SUMS --ignore-missing` (réponse attendue : `ArrMada.tar.gz: OK`), la décompresser sur le serveur et lancer `bash Projet_ArrMada_deploy-stack.sh` en root, depuis le dossier obtenu.

## 📖 Les manuels

- **[Manuel de l'équipage](ArrMada_Manuel_Equipage.md)** : pour la famille, sans jargon. Regarder un film, demander une série, écouter de la musique…
- **[Manuel du capitaine](ArrMada_Manuel_Capitaine.md)** : pour celui ou celle qui installe et entretient le serveur. Architecture, réglages, dépannage, sécurité.

Les deux existent aussi en anglais et en PDF (dans l'archive de chaque version). Le manuel de l'équipage est aussi traduit en [allemand](ArrMada_Manuel_Equipage-de.md), [espagnol](ArrMada_Manuel_Equipage-es.md), [italien](ArrMada_Manuel_Equipage-it.md) et [portugais du Brésil](ArrMada_Manuel_Equipage-pt-BR.md) ; celui du capitaine suivra.

## 🗺️ Comment c'est fait

<p align="center">
  <img src=".github/readme/navire-en-coupe.svg" alt="Le navire en coupe : en haut ce que voit l'équipage, en bas les coulisses ; en rouge, le voyage d'un film de la demande au canapé" width="780">
</p>

Le navire en coupe : en haut, ce que voit l'équipage ; en bas, la cale, où tout se fait tout seul. En rouge, le voyage d'un film : (1) demandé dans Seerr, (2) commandé par Radarr, (3) cherché par Prowlarr, (4) téléchargé sous pavillon de complaisance (VPN), (5) rangé dans le trésor, (6) prêt à regarder dans Jellyfin.

<details>
<summary>🔧 Pour les curieux : le plan technique</summary>
<p align="center">
  <img src=".github/readme/architecture.svg" alt="Architecture d'ArrMada" width="780">
</p>
</details>

Chaque service vit dans son conteneur (**Podman rootless** : aucune application ne tourne en root), derrière **Traefik** qui aiguille les adresses web. Les services sensibles passent par le **SSO** (Authentik) ; les téléchargements ne sortent **que par le VPN** (Gluetun) : si le VPN tombe, ils s'arrêtent au lieu de sortir à découvert.

## ⚠️ Avertissement

ArrMada n'est pas un logiciel de téléchargement : c'est un **script d'installation et de réglage**. Il ne contient, n'héberge ni ne référence **aucune œuvre**, et n'invente aucun logiciel : il installe des briques libres et légales, publiées depuis des années par leurs auteurs (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), les pré-règle et les fait travailler ensemble. Comme un couteau suisse, tout dépend de ce qu'on en fait.

- ✅ **Légal d'office** : le **mode libre de droits** (sans VPN ni torrents) n'embarque que des œuvres du domaine public ou sous licence libre (WikiFlix, Creative Commons, Projet Gutenberg…), en plus de vos propres disques et fichiers.
- 🏴‍☠️ **Sous votre responsabilité** : les **téléchargements par torrents** sont une option, désactivée par défaut. Les cocher dans l'assistant affiche un avertissement et demande de confirmer que vous avez votre propre abonnement VPN et répondez seul de ce que vous téléchargez. Activés, ils récupèrent ce que la famille demande et, avec les téléchargements automatiques, des nouveautés que le navire va chercher seul (films à succès, artistes et auteurs suivis) : à vous de n'y laisser que ce que vous avez le droit de télécharger.
- ⚖️ **Ce que dit la loi** : télécharger ou partager une œuvre protégée sans l'accord de ses ayants droit est illégal en France (Code de la propriété intellectuelle, Arcom) comme dans la plupart des pays. Un torrent partage aussi ce qu'il reçoit, ce qui compte comme une mise à disposition. La copie privée ne couvre pas une source illicite, et un VPN protège la vie privée : il ne rend pas légal ce qui ne l'est pas.

Le logiciel est fourni « tel quel », sans garantie.

**Exportation et chiffrement (*export control*).** ArrMada est publié en source ouverte et n'invente aucun chiffrement : il installe des logiciels publics (VPN, authentification) qui utilisent des algorithmes standard. Il relève donc, à notre connaissance, des exemptions prévues pour les logiciels accessibles au public, en Europe comme aux États-Unis ([détails dans NOTICE](NOTICE)). Certains pays restreignent les VPN ou le chiffrement : à chacun de respecter les lois de son pays.

## 🔭 À l'horizon

Rien de promis, juste une idée qui trotte dans la tête du capitaine : une **version faite pour être exposée sur Internet**, accessible de partout sans tunnel privé. Qu'elle tourne à la maison, box ouverte vers l'extérieur, ou sur un serveur loué chez un hébergeur (VPS), pour ceux qui n'ont pas de PC à laisser allumé. Nom de code : **ArrMageddOn** ☄️ (*On* comme *Online*), la flotte qui quitte le port pour s'attaquer au grand large.

⚠️ En attendant, la version actuelle **ne doit pas être exposée sur Internet** (aucun port ouvert vers lui dans la box, pas d'installation telle quelle sur un serveur loué) : son architecture et sa sécurité ont volontairement été pensées pour la maison, pour des raisons techniques et d'usage. Pour y accéder de l'extérieur, le capitaine passe par Tailscale (manuel du capitaine, chapitre 7). Si ça vous intéresse, dites-le dans les [discussions](https://github.com/d3fqon/ArrMada/discussions) : ça aidera à fixer le cap.

## 🦜 Un bug, une idée, une question ?

ArrMada est écrit par un sysadmin, pas par une équipe de développeurs : **tous les retours sont précieux**.

- 🐛 Quelque chose ne marche pas ? [Ouvrir un signalement](https://github.com/d3fqon/ArrMada/issues/new/choose) (joindre la sortie de `arrmada-doctor-doctor`, lancé en root, aide beaucoup ; vérifier qu'elle ne contient aucun mot de passe).
- 💬 Une idée, une question, envie de raconter votre installation ? Les [discussions](https://github.com/d3fqon/ArrMada/discussions) sont faites pour ça.
- ⭐ Le projet vous plaît ? **Une étoile en haut de la page compte bien plus qu'il n'y paraît** : certains outils et certaines communautés exigent un nombre minimum d'étoiles pour qu'un projet puisse y être publié et présenté. Plus d'étoiles, c'est plus de monde qui découvre ArrMada, l'essaie et signale ce qui cloche : au bout du compte, un meilleur navire pour tous.

## ☕ Soutenir le projet

ArrMada est gratuit et le restera. Derrière chaque carte de l'accueil, il y a des centaines d'heures d'essais, de nuits blanches et de rhum (avec modération). S'il rend service à votre équipage, un petit geste aide à le faire vivre.

> 🔧 Un impact dans la coque plus petit qu'une pièce de 2 € ? Pas de panique : c'est justement avec une pièce de 2 € qu'on le rebouche, même une fois par mois.<br>
> 🎶 *Votre don répare, votre don remplace !* 🎶

<p align="center">
  <a href="https://github.com/sponsors/d3fqon"><b>💖 GitHub Sponsors</b></a> ·
  <a href="https://buymeacoffee.com/defqon"><b>☕ Buy Me a Coffee</b></a> ·
  <a href="https://www.paypal.com/donate/?hosted_button_id=C5ERRN9JH3QXN"><b>💳 PayPal</b></a>
</p>

<div align="center">
<table>
  <tr><th>Bitcoin</th><th>Ethereum</th><th>Litecoin</th></tr>
  <tr>
    <td><img src="ArrMada_Documentation_images/qr-bitcoin.svg" alt="QR code Bitcoin" width="150"></td>
    <td><img src="ArrMada_Documentation_images/qr-ethereum.svg" alt="QR code Ethereum" width="150"></td>
    <td><img src="ArrMada_Documentation_images/qr-litecoin.svg" alt="QR code Litecoin" width="150"></td>
  </tr>
</table>
</div>

- **Bitcoin** : `bc1qx6p8rsvcfa3hp4z0y6qw6vfalyfz0lladenwvw`
- **Ethereum** : `0x557c946aD0995565939f95C7087Ef885205F30a3`
- **Litecoin** : `ltc1qgrkteme9v48c9fsgcrpqnhpcss94pfz4nr34te`

Pas de monnaie sonnante ? Une ⭐ sur le dépôt, un bug signalé ou un mot à un ami aident tout autant.

## 📜 Licence

Au départ, le capitaine avait un faible pour la [WTFPL](https://www.wtfpl.net/), la licence la plus courte et la plus franche du monde. Il en reste un clin d'œil, sans aucune valeur officielle :

> 🏴‍☠️ **LICENCE DU PAVILLON NOIR — « Fais-en ce que tu veux, moussaillon »**
>
> **Article 0.** Tu fais ce que tu veux de ce script : le copier, le modifier, le partager, le hisser en haut du mât.<br>
> **Article 1.** Le capitaine décline toute responsabilité si ton serveur coule, si ton disque prend l'eau ou si le perroquet répète ton mot de passe.<br>
> **Article 2.** Si ça t'a servi, un « Arrr ! » sur le dépôt fait toujours plaisir.

Mais un pavillon trop libre laisse n'importe qui repeindre le navire et partir avec. La vraie licence, celle qui compte devant un juge (et devant un perroquet), est donc plus sérieuse :

- Le script et les outils : **GNU GPL v3** ([LICENSE](LICENSE)), avec des [conditions additionnelles](NOTICE) : un fork garde la mention de l'auteur, affiche « Basé sur ArrMada, créé par d3fqon » avec le lien du projet, se signale comme version modifiée et prend un autre nom.
- Les manuels, schémas et images : **CC BY-SA 4.0** ([LICENSE-DOCS](LICENSE-DOCS)).
- Les polices des manuels : SIL OFL 1.1 ([détails](ArrMada_Documentation_fonts/LICENSE-POLICES.txt)).

### 🙏 Les logiciels à bord

ArrMada ne serait rien sans eux. Il ne contient **aucune ligne de leur code** : à l'installation, il télécharge les images officielles de chaque projet, qui gardent **leur propre licence**. Merci à leurs auteurs !

<details>
<summary>Voir la liste et les licences</summary>

| Projet | À bord | Licence |
|---|---|---|
| [Homer](https://github.com/bastienwirtz/homer) | l'accueil | Apache-2.0 |
| [Dashboard Icons](https://github.com/homarr-labs/dashboard-icons) | les icônes de l'accueil et de l'onglet Santé | Apache-2.0 |
| [Jellyfin](https://github.com/jellyfin/jellyfin) | films, séries, TV | GPL-2.0 |
| [Plex Media Server](https://www.plex.tv/media-server-downloads/) *(facultatif)* | films et séries, autre lecteur | propriétaire (gratuit) |
| [Seerr](https://github.com/seerr-team/seerr) | demandes de films et séries | MIT |
| [Radarr · Sonarr · Lidarr · Prowlarr](https://github.com/Radarr/Radarr) | la cale | GPL-3.0 |
| [Bazarr](https://github.com/morpheus65535/bazarr) | sous-titres | GPL-3.0 |
| [Whisper ASR Webservice](https://github.com/ahmetoner/whisper-asr-webservice) *(selon la machine)* | sous-titres écrits par le serveur | MIT |
| [Bindery](https://github.com/vavallee/bindery) | livres | MIT |
| [qBittorrent](https://github.com/qbittorrent/qBittorrent) | téléchargements | GPL-2.0+ / GPL-3.0+ |
| [Gluetun](https://github.com/qdm12/gluetun) | VPN | MIT |
| [Navidrome](https://github.com/navidrome/navidrome) | musique | GPL-3.0 |
| [Airsonic-Advanced](https://github.com/airsonic-advanced/airsonic-advanced) *(facultatif)* | musique, autre lecteur | GPL-3.0 |
| [AudioMuse-AI](https://github.com/NeptuneHub/AudioMuse-AI) | playlists automatiques | AGPL-3.0 |
| [Calibre-Web Automated](https://github.com/crocodilestick/Calibre-Web-Automated) | bibliothèque de livres | GPL-3.0 |
| [Invidious](https://github.com/iv-org/invidious) | YouTube sans pub | AGPL-3.0 |
| [MeTube](https://github.com/alexta69/metube) | téléchargement de vidéos | AGPL-3.0 |
| [Pi-hole](https://github.com/pi-hole/pi-hole) | blocage de la pub | EUPL-1.2 |
| [Authentik](https://github.com/goauthentik/authentik) | un seul compte (SSO) | MIT (en partie) |
| [Traefik](https://github.com/traefik/traefik) | aiguillage des adresses | MIT |
| [Uptime Kuma](https://github.com/louislam/uptime-kuma) | surveillance | MIT |
| [Portainer CE](https://github.com/portainer/portainer) | conteneurs | Zlib |
| [FlareSolverr · Byparr](https://github.com/FlareSolverr/FlareSolverr) | passe-partout des indexeurs | MIT · GPL-3.0 |
| [autobrr · cross-seed](https://github.com/autobrr/autobrr) | partage | GPL-2.0 · Apache-2.0 |
| [hls.js](https://github.com/video-dev/hls.js) *(livré avec Le Pont)* | lecture des films dans le navigateur | Apache-2.0 |
| [Noto Emoji](https://github.com/googlefonts/noto-emoji) (Google) | dessins des avatars (`avatars/`) | Apache 2.0 |
| Images de [Wikimedia Commons](https://commons.wikimedia.org/) *(démo en ligne seulement)* | affiches, portraits, illustrations de livres | domaine public, CC BY ([crédits](pont/demo/img/CREDITS.md)) |
| [Bitter](https://github.com/solmatas/BitterPro) · [DM Sans](https://github.com/googlefonts/dm-fonts) *(livrées avec Le Pont)* | polices du Pont | OFL-1.1 |
| [Inter](https://github.com/rsms/inter) · [Inconsolata](https://github.com/googlefonts/Inconsolata) *(livrées avec ArrMada)* | polices des manuels | OFL-1.1 |

Plus Podman, Debian, PostgreSQL et Redis, et les icônes de l'accueil tirées de Dashboard Icons au moment de l'installation.

</details>

---

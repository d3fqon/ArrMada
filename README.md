<p align="center">
  <img src="ArrMada_Documentation_images/logo.svg" alt="Logo ArrMada" width="140">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Le serveur multimédia de toute la famille, sur un vieux PC, en un seul script.</b><br>
  Films, séries, musique, livres et YouTube sans pub, avec un seul compte.<br>
  <i>Arr + armada : la flotte des applications « *Arr », sous pavillon pirate.</i>
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Télécharger la dernière version</b></a> ·
  <a href="ArrMada_Manuel_Equipage.md">Manuel de l'équipage</a> ·
  <a href="ArrMada_Manuel_Capitaine.md">Manuel du capitaine</a> ·
  <a href="#-english">English</a>
</p>

<p align="center">
  <a href="https://youtu.be/hbnoI-gnlfA"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="Voir la vidéo de présentation d'ArrMada (3 min)" width="780"></a><br>
  <sub>▶️ <a href="https://youtu.be/hbnoI-gnlfA">Voir la présentation sur YouTube</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest">la télécharger en pleine qualité</a></sub>
</p>

---

## ⚓ En deux mots

Vous avez un PC qui dort au grenier ? ArrMada en fait un **media center autonome** pour la maison :

- 🎬 **Jellyfin** : films et séries sur la TV, le PC, la tablette ou le téléphone, chacun avec son profil ;
- 🙋 **Seerr** : on demande un film, le navire va le chercher, le range et prévient quand il est prêt ;
- 🎵 **Navidrome** : musique et radios ; 📚 **Calibre-Web** : livres, en ligne ou sur liseuse ;
- 📺 **Invidious** : YouTube sans pub ni pistage ; 🛡️ **Pi-hole** : moins de pubs sur tout le réseau ;
- 🔑 **Un seul compte** (Authentik) pour tout, et un **VPN** obligatoire pour les téléchargements ;
- 🔧 Une page **Réglages** dans le navigateur, des mises à jour surveillées, une sauvegarde, un bilan de santé : **pas besoin de toucher au terminal** après l'installation.

<p align="center">
  <img src="ArrMada_Documentation_images/accueil.png" alt="La page d'accueil d'ArrMada" width="780">
</p>

Tout est installé et configuré par **un seul script Bash**, sans rien à modifier dedans : un assistant s'ouvre dans le navigateur au premier lancement.

## 🧭 Ce qu'il faut

| | |
|---|---|
| 💻 Matériel | Un PC **x86-64** avec 4 Go de RAM minimum (8 conseillés), relié à la box, par câble de préférence (le Wi-Fi marche aussi). Testé sur un Intel de 7ᵉ génération (Pentium G4560T, 2017). Un processeur plus ancien (Intel 2ᵉ à 6ᵉ génération, vers 2011-2016) devrait aussi convenir : il peinera seulement à convertir les films récents (4K, HEVC) pour les appareils trop vieux pour les lire tels quels |
| 🐧 Système | Testé sur **Debian 13** (Trixie) fraîchement installée, avec un nom de machine définitif (ex. `jollyroger01`). Devrait aussi fonctionner sur une distribution proche qui utilise apt et systemd (Ubuntu récente…), sans garantie ; les autres (Fedora, Arch…) demanderaient des adaptations |
| 🏴‍☠️ VPN | Facultatif : seulement pour les téléchargements par torrents. Sans VPN, le navire tourne en mode libre uniquement (œuvres libres de droits) |

Le chapitre 3 du [manuel du capitaine](ArrMada_Manuel_Capitaine.md) aide à choisir le matériel (un mini PC reconditionné à ~100 € fait merveille).

## 🚀 Installation

Sur le serveur, en **root** :

```bash
su -
cd /home/<votre compte>
wget https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz
tar xzf ArrMada.tar.gz
cd ArrMada
bash Projet_ArrMada_deploy-stack.sh
```

Le script affiche alors l'adresse d'un **assistant** à ouvrir depuis n'importe quel ordinateur de la maison : on y choisit les sources (œuvres libres, téléchargements), le VPN s'il y a lieu, les comptes de la famille, la langue… puis le navire se construit tout seul (15 à 30 minutes la première fois). À la fin, l'accueil est sur `http://<nom-de-la-machine>.local`.

> 💡 L'archive de la [page des versions](https://github.com/d3fqon/ArrMada/releases/latest) contient tout : le script et les manuels déjà mis en page (web et PDF), que le script publie sur l'accueil. Télécharger seulement le script depuis le code marche aussi, mais sans les manuels sur l'accueil.

## 📖 Les manuels

- **[Manuel de l'équipage](ArrMada_Manuel_Equipage.md)** : pour la famille, sans jargon. Regarder un film, demander une série, écouter de la musique…
- **[Manuel du capitaine](ArrMada_Manuel_Capitaine.md)** : pour celui ou celle qui installe et entretient le serveur. Architecture, réglages, dépannage, sécurité.

Les deux existent aussi en anglais et en PDF (dans l'archive de chaque version).

## 🗺️ Comment c'est fait

<p align="center">
  <img src="ArrMada_Documentation_images/architecture.svg" alt="Architecture d'ArrMada" width="780">
</p>

Chaque service vit dans son conteneur (**Podman rootless** : rien ne tourne en root), derrière **Traefik** qui aiguille les adresses web. Les services sensibles passent par **Authentik** ; les téléchargements ne sortent **que par le VPN** (Gluetun) : si le VPN tombe, ils s'arrêtent au lieu de sortir à découvert.

## ⚠️ Avertissement

ArrMada est un outil d'installation et d'organisation. Il ne fournit, n'héberge ni ne référence **aucune œuvre**. Télécharger ou partager une œuvre protégée sans l'accord de ses ayants droit est illégal en France et dans la plupart des pays, VPN ou non : chacun choisit ce qu'il demande à son serveur et en porte seul la responsabilité. Le logiciel est fourni « tel quel », sans garantie.

## 🦜 Un bug, une idée, une question ?

ArrMada est écrit par un sysadmin, pas par une équipe de développeurs : **tous les retours sont précieux**.

- 🐛 Quelque chose ne marche pas ? [Ouvrir un signalement](https://github.com/d3fqon/ArrMada/issues/new/choose) (joindre la sortie de la commande `arrmada-diagnostic` aide beaucoup ; vérifier qu'elle ne contient aucun mot de passe).
- 💬 Une idée, une question, envie de raconter votre installation ? Les [discussions](https://github.com/d3fqon/ArrMada/discussions) sont faites pour ça.
- ⭐ Le projet vous plaît ? Une étoile en haut de la page, ça fait toujours plaisir au capitaine.

## ☕ Soutenir le projet

ArrMada est gratuit et le restera. S'il rend service à votre équipage, un petit geste aide à le faire vivre : [Buy Me a Coffee](https://buymeacoffee.com/defqon) · [PayPal](https://www.paypal.com/donate/?hosted_button_id=C5ERRN9JH3QXN) · crypto (adresses et QR codes au chapitre 8 du [manuel du capitaine](ArrMada_Manuel_Capitaine.md) et sur la page « Soutenir » de l'accueil).

## 📜 Licence

- Le script et les outils : **GNU GPL v3** ([LICENSE](LICENSE)), avec des [conditions additionnelles](NOTICE) : garder la mention « ArrMada » là où elle s'affiche, signaler une version modifiée, et donner un autre nom à un fork.
- Les manuels, schémas et images : **CC BY-SA 4.0** ([LICENSE-DOCS](LICENSE-DOCS)).
- Les polices des manuels : SIL OFL 1.1 ([détails](ArrMada_Documentation_fonts/LICENSE-POLICES.txt)). Chaque application installée garde sa propre licence.

---

## 🇬🇧 English

**ArrMada** turns an old PC into a self-contained **family media server**: Jellyfin, Seerr, the *Arr apps, Navidrome, Calibre-Web, Invidious, Pi-hole, with single sign-on (Authentik), a mandatory VPN for downloads (Gluetun) and a web settings page. Everything runs in **rootless Podman** on **Debian 13**, deployed by a **single Bash script** with a browser-based first-run wizard (available in English).

```bash
su -
cd /home/<your account>
wget https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz
tar xzf ArrMada.tar.gz && cd ArrMada
bash Projet_ArrMada_deploy-stack.sh
```

Presentation video (French, 3 min): https://youtu.be/hbnoI-gnlfA

Manuals in English: [crew manual](ArrMada_Manuel_Equipage-en.md) (family) and [captain's manual](ArrMada_Manuel_Capitaine-en.md) (admin). The project is French at heart: script messages and comments are in French, while the home page, the wizard and the manuals speak both languages. Issues and discussions in English are welcome.

Licence: GPL-3.0 with additional terms ([NOTICE](NOTICE)) for the code, CC BY-SA 4.0 for the docs. ArrMada provides, hosts and indexes **no content**; you alone are responsible for what you ask your server to fetch.

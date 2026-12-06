<p align="center">
  <img src="ArrMada_Documentation_images/logo.svg" alt="Logo ArrMada" width="140">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Le serveur multimédia de toute la famille, sur un simple PC (même ancien), en un seul script.</b><br>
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
| 💻 Matériel | Un PC avec 4 Go de mémoire (8 conseillés), relié à Internet. Testé sur un PC de 2017 ; un modèle plus ancien devrait aussi faire l'affaire. ARM 64 bits (Raspberry Pi 5…) : non testé. Sa seule limite, convertir les films pour les appareils qui ne savent pas les lire directement, est facultative |
| 🐧 Système | Testé sur **Debian 13**. Devrait aussi fonctionner sur une distribution proche, comme Ubuntu et ses dérivées, sans garantie |
| 🏴‍☠️ VPN | Facultatif : sans VPN, le navire tourne en mode libre uniquement |

Le chapitre 3 du [manuel du capitaine](ArrMada_Manuel_Capitaine.md) aide à choisir le matériel.

### 🏠 Fait maison, à la française

ArrMada est né comme un projet perso : il a été pensé, développé et testé pour un **usage personnel**, sur un seul serveur, à la maison. Beaucoup d'adaptations ont été faites pour qu'il puisse servir à d'autres (assistant de premier lancement, anglais, détection automatique du réseau…), mais il garde l'accent de son port d'attache :

- il s'adresse d'abord aux **utilisateurs français** : messages du script en français, réglages pensés pour les films et séries en VF ;
- il a été mis au point **derrière une Freebox**, qui permet des réglages et des options nettement plus avancés que les box des autres fournisseurs.

Avec une autre box, l'essentiel fonctionne, mais **certaines fonctions ne sont pas garanties** :

- la **TV en direct** dans Jellyfin, qui passe par le multiposte de la Freebox ;
- le **blocage de la pub sur tous les appareils** et les **adresses des services** (`jellyfin.jollyroger01.home`…) partout dans la maison : il faut pouvoir régler le DNS de la box, et toutes ne le permettent pas.

Si votre box est trop bridée, un **routeur du commerce** branché derrière elle devrait permettre de contourner ses limites : il laisse régler le DNS, et le blocage de la pub comme les adresses des services fonctionnent alors. Seule la TV en direct reste réservée à la Freebox.

## 🚀 Installation

Sur le serveur, copier-coller **cette seule ligne** dans le terminal, puis taper le mot de passe de root :

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Elle télécharge la dernière version (le script et les manuels) dans `/opt/ArrMada` et lance l'installation. Sur Ubuntu, où root n'a pas de mot de passe, remplacer `su - -c` par `sudo bash -c`. La même ligne sert plus tard à mettre ArrMada à jour.

Le script affiche alors l'adresse d'un **assistant** à ouvrir depuis n'importe quel ordinateur de la maison : on y choisit les sources (œuvres libres, téléchargements), le VPN s'il y a lieu, les comptes de la famille, la langue… puis le navire se construit tout seul (15 à 30 minutes la première fois). À la fin, l'accueil est sur `http://<nom-de-la-machine>.local`.

> 💡 Pour installer à la main : télécharger `ArrMada.tar.gz` sur la [page des versions](https://github.com/d3fqon/ArrMada/releases/latest), le décompresser sur le serveur et lancer `bash Projet_ArrMada_deploy-stack.sh` en root, depuis le dossier obtenu.

## 📖 Les manuels

- **[Manuel de l'équipage](ArrMada_Manuel_Equipage.md)** : pour la famille, sans jargon. Regarder un film, demander une série, écouter de la musique…
- **[Manuel du capitaine](ArrMada_Manuel_Capitaine.md)** : pour celui ou celle qui installe et entretient le serveur. Architecture, réglages, dépannage, sécurité.

Les deux existent aussi en anglais et en PDF (dans l'archive de chaque version).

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

Chaque service vit dans son conteneur (**Podman rootless** : aucune application ne tourne en root), derrière **Traefik** qui aiguille les adresses web. Les services sensibles passent par **Authentik** ; les téléchargements ne sortent **que par le VPN** (Gluetun) : si le VPN tombe, ils s'arrêtent au lieu de sortir à découvert.

## ⚠️ Avertissement

ArrMada est un outil d'installation et d'organisation. Il ne fournit, n'héberge ni ne référence **aucune œuvre**. Télécharger ou partager une œuvre protégée sans l'accord de ses ayants droit est illégal en France et dans la plupart des pays, VPN ou non : chacun choisit ce qu'il demande à son serveur et en porte seul la responsabilité. Le logiciel est fourni « tel quel », sans garantie.

**Exportation et chiffrement.** ArrMada est publié en source ouverte et n'invente aucun chiffrement : il installe des logiciels publics (VPN, authentification) qui utilisent des algorithmes standard. Il relève donc, à notre connaissance, des exemptions prévues pour les logiciels accessibles au public, en Europe comme aux États-Unis ([détails dans NOTICE](NOTICE)). Certains pays restreignent les VPN ou le chiffrement : à chacun de respecter les lois de son pays.

## 🔭 À l'horizon

Rien de promis, juste une idée qui trotte dans la tête du capitaine : une **version pour un serveur en ligne** (un VPS loué chez un hébergeur), pour ceux qui n'ont pas de PC à laisser allumé à la maison. Nom de code : **ArrMageddOn** ☄️ (*On* comme *Online*), la flotte qui quitte le port pour s'attaquer au grand large.

⚠️ En attendant, la version actuelle **ne doit pas être exposée sur Internet** (aucun port ouvert dans la box, pas d'installation telle quelle sur un VPS) : son architecture et sa sécurité ont volontairement été pensées pour la maison, pour des raisons techniques et d'usage. Pour y accéder de l'extérieur, le capitaine passe par Tailscale (manuel du capitaine, chapitre 7). Si ça vous intéresse, dites-le dans les [discussions](https://github.com/d3fqon/ArrMada/discussions) : ça aidera à fixer le cap.

## 🦜 Un bug, une idée, une question ?

ArrMada est écrit par un sysadmin avec l'aide de Claude ~~François~~, pas par une équipe de développeurs : **tous les retours sont précieux**.

- 🐛 Quelque chose ne marche pas ? [Ouvrir un signalement](https://github.com/d3fqon/ArrMada/issues/new/choose) (joindre la sortie de la commande `arrmada-doctor` (en root) aide beaucoup ; vérifier qu'elle ne contient aucun mot de passe).
- 💬 Une idée, une question, envie de raconter votre installation ? Les [discussions](https://github.com/d3fqon/ArrMada/discussions) sont faites pour ça.
- ⭐ Le projet vous plaît ? Une étoile en haut de la page, ça fait toujours plaisir au capitaine.

## ☕ Soutenir le projet

ArrMada est gratuit et le restera. Derrière chaque carte de l'accueil, il y a des centaines d'heures d'essais, de nuits blanches et de rhum (avec modération). S'il rend service à votre équipage, un petit geste aide à le faire vivre.

> 🔧 Un impact dans la coque plus petit qu'une pièce de 2 € ? Pas de panique : c'est justement avec une pièce de 2 € qu'on le rebouche, même une fois par mois.<br>
> 🎶 *Votre don répare, votre don remplace !* 🎶

<p align="center">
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
| [Dashboard Icons](https://github.com/homarr-labs/dashboard-icons) | les icônes de l'accueil | Apache-2.0 |
| [Jellyfin](https://github.com/jellyfin/jellyfin) | films, séries, TV | GPL-2.0 |
| [Seerr](https://github.com/seerr-team/seerr) | demandes de films et séries | MIT |
| [Radarr · Sonarr · Lidarr · Prowlarr](https://github.com/Radarr/Radarr) | la cale | GPL-3.0 |
| [Bazarr](https://github.com/morpheus65535/bazarr) | sous-titres | GPL-3.0 |
| [Bindery](https://github.com/vavallee/bindery) | livres | MIT |
| [qBittorrent](https://github.com/qbittorrent/qBittorrent) | téléchargements | GPL-2.0+ / GPL-3.0+ |
| [Gluetun](https://github.com/qdm12/gluetun) | VPN | MIT |
| [Navidrome](https://github.com/navidrome/navidrome) | musique | GPL-3.0 |
| [AudioMuse-AI](https://github.com/NeptuneHub/AudioMuse-AI) | playlists automatiques | AGPL-3.0 |
| [Calibre-Web Automated](https://github.com/crocodilestick/Calibre-Web-Automated) | bibliothèque de livres | GPL-3.0 |
| [Invidious](https://github.com/iv-org/invidious) | YouTube sans pub | AGPL-3.0 |
| [MeTube](https://github.com/alexta69/metube) | téléchargement de vidéos | AGPL-3.0 |
| [Pi-hole](https://github.com/pi-hole/pi-hole) | blocage de la pub | EUPL-1.2 |
| [Authentik](https://github.com/goauthentik/authentik) | un seul compte | MIT (en partie) |
| [Traefik](https://github.com/traefik/traefik) | aiguillage des adresses | MIT |
| [Uptime Kuma](https://github.com/louislam/uptime-kuma) | surveillance | MIT |
| [Portainer CE](https://github.com/portainer/portainer) | conteneurs | Zlib |
| [FlareSolverr · Byparr](https://github.com/FlareSolverr/FlareSolverr) | passe-partout des indexeurs | MIT · GPL-3.0 |
| [autobrr · cross-seed](https://github.com/autobrr/autobrr) | partage | GPL-2.0 · Apache-2.0 |

Plus Podman, Debian, PostgreSQL et Redis, et les icônes de l'accueil tirées de Dashboard Icons au moment de l'installation.

</details>

---

## 🇬🇧 English

**ArrMada** turns any PC (even an old one) into a self-contained **family media server**: Jellyfin, Seerr, the *Arr apps, Navidrome, Calibre-Web, Invidious, Pi-hole, with single sign-on (Authentik), a mandatory VPN for downloads (Gluetun) and a web settings page. Everything runs in **rootless Podman** on **Debian 13**, deployed by a **single Bash script** with a browser-based first-run wizard (available in English).

**🏠 Home-made, with a French accent.** ArrMada started as a personal project: designed, built and tested for **personal use**, on a single home server. A lot of work went into making it usable by others (first-run wizard, English, automatic network detection…), but it keeps the accent of its home port: it is mainly aimed at **French users**, and it was tuned **behind a Freebox** (a French ISP whose box offers far more advanced settings than others). With another router the essentials work, but some features are **not guaranteed**: **live TV** in Jellyfin (Freebox multiposte only), and **network-wide ad blocking** and **service addresses** across the house, which require setting the router's DNS (not every router allows it). If your ISP's router is too locked down, a standard **retail router** plugged in behind it should get around its limits by letting you set the DNS; only live TV stays Freebox-only.

Paste **this single line** into the server's terminal, then type the root password (on Ubuntu, replace `su - -c` with `sudo bash -c`):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

It downloads the latest version (script and manuals) into `/opt/ArrMada` and starts the installation. The same line updates ArrMada later.

Manuals in English: [crew manual](ArrMada_Manuel_Equipage-en.md) (family) and [captain's manual](ArrMada_Manuel_Capitaine-en.md) (admin). The project is French at heart: script messages and comments are in French, while the home page, the wizard and the manuals speak both languages. Issues and discussions in English are welcome. On the horizon (just an idea for now): a version for an online server (VPS), codenamed **ArrMageddOn** ☄️ (*On* as in *Online*) — tell us in the discussions if you would use it. Meanwhile, the current version **must not be exposed to the Internet** (no open port, no as-is VPS install): its architecture and security were deliberately designed for home use; for remote access, use Tailscale (captain's manual, chapter 7).

Licence: GPL-3.0 with additional terms ([NOTICE](NOTICE)) for the code, CC BY-SA 4.0 for the docs. ArrMada contains none of the third-party code it installs (Homer, Jellyfin, the *Arr apps…): it downloads each project's official image, which keeps its own licence (see the list above). Many thanks to their authors! ArrMada provides, hosts and indexes **no content**; you alone are responsible for what you ask your server to fetch. Export control: open source, publicly available, no cryptography of its own (it configures standard third-party VPN and authentication software); see [NOTICE](NOTICE). Some countries restrict VPNs or encryption: comply with your local laws.

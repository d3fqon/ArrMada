<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada, self-hosted family media server: the flag waving in the wind" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>An all-in-one script for the whole family's media server, and much more.</b><br>
  <sub>Self-hosted · Jellyfin / Plex · Sonarr · Radarr · Lidarr · Prowlarr · qBittorrent + VPN · Seerr · Navidrome · Authentik SSO · Pi-hole · Homelab: Proxmox, TrueNAS, Unraid</sub><br>
  On a simple PC, even an old one.<br>
  Movies, shows, music, books, live TV and ad-free YouTube, with a single account.<br>
  Six languages: French first, the others translated with a machine translation tool (<a href="#-french-by-default-five-more-languages-on-request">details</a>).<br>
  <i>Arr + armada: the fleet of « *Arr » apps, under a pirate flag.</i>
</p>

<p align="center"><sub>ℹ️ I know other projects may look similar, some under a nearly identical name. ArrMada is quite different and does not offer the same features: it installs and looks after the whole home server (movies, music, books, VPN, family accounts, updates…), and probably goes further in that area.</sub></p>

> 🧭 **The Deck ("Le Pont" in French)**, a unified interface on top of the apps (movies, shows, music and the household apps in one place, streaming-platform style), on by default. Albums play and books open right there, and a password-free **guest** button on the sign-in page lets friends watch, listen and read without anything being kept (`INVITE`, home only). The classic home page is one click away, and the `INTERFACE` setting brings it back for everyone. Everyone picks an avatar from 136 drawings sorted by theme (or a photo), picked up by Jellyfin, Authentik and Airsonic; books and music can be hidden (`PONT_LIVRES`, `PONT_MUSIQUE`). See [`pont/README.md`](pont/README.md) (French) and chapter 1.3 of the captain's manual.

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Download the latest version</b></a> ·
  <a href="https://d3fqon.github.io/ArrMada/">🌐 Website</a> ·
  <a href="ArrMada_Manuel_Equipage-en.md">Crew manual</a> ·
  <a href="ArrMada_Manuel_Capitaine-en.md">Captain's manual</a>
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><img src="https://img.shields.io/github/v/release/d3fqon/ArrMada?label=version&color=2f62cf" alt="version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/d3fqon/ArrMada?color=blue" alt="GPL-3.0"></a>
  <img src="https://img.shields.io/badge/Debian%20%7C%20Ubuntu%20%7C%20Fedora%20%7C%20Alma-%E2%9C%93-A81D33?logo=linux&logoColor=white" alt="Debian | Ubuntu | Fedora | AlmaLinux">
  <img src="https://img.shields.io/badge/Podman-rootless-892CA0?logo=podman&logoColor=white" alt="Podman rootless">
  <img src="https://img.shields.io/badge/languages-6-success" alt="6 languages">
  <a href="https://github.com/d3fqon/ArrMada"><img src="https://img.shields.io/github/stars/d3fqon/ArrMada?style=social" alt="stars"></a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/bcIf04qg7aU"><img src="ArrMada_Documentation_images/video-presentation-en.jpg" alt="Watch the ArrMada presentation video (3 min)" width="780"></a><br>
  <sub>▶️ <a href="https://youtu.be/bcIf04qg7aU">Watch the presentation on YouTube</a> · <a href="https://youtu.be/MpDWEMJl1Wc">French version</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_en.mp4">download it</a> · also in <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_de.mp4">🇩🇪</a> <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_es.mp4">🇪🇸</a> <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_it.mp4">🇮🇹</a> <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_pt-BR.mp4">🇧🇷</a></sub>
</p>

---

## ⚓ In a nutshell

Got a PC gathering dust in the attic? ArrMada turns it into a **self-contained media centre** for the home:

**For the whole family**

- 🎬 **Jellyfin**: movies and shows on the TV, PC, tablet or phone, everyone with their own profile;
- 📡 **Live TV** in Jellyfin: the main free channels of the country over the Internet (or French free-to-air TV, « TNT », through a Freebox), with logos and programme guide;
- 🍿 **Plex**, as an option: next to Jellyfin or instead of it, for those used to it;
- 🙋 **Seerr**: ask for a movie, the ship fetches it, stores it and lets you know when it's ready;
- 🎵 **Navidrome**: music and radio, with lyrics and covers;
- 🎧 **Airsonic-Advanced**, as an option: next to Navidrome or instead of it;
- 📚 **Calibre-Web**: books, online or on an e-reader;
- 📺 **Invidious**: YouTube without ads or tracking.

**Under the hood**

- 🔑 **One account (SSO)**: one login and one password for every app; click your name in the Deck to change your password or sign out of everything at once;
- 🛡️ **Fewer ads** on every device in the house (Pi-hole);
- 📜 **Copyright-free mode**, the default: no VPN, no account, 100% legal. Every night, the ship takes free works aboard: public-domain movies (Chaplin, Keaton…), freely licensed music, great literary classics;
- 🏴‍☠️ **Downloads**, off by default, optional and combinable with copyright-free mode: they need **your own paid VPN subscription** (not provided) and **always** go through it, never in the open. If the VPN drops, they stop;
- 🔧 **A settings page** in the browser, watched updates, backups, a health check: **no need to touch the terminal** after installation;
- 🌍 **Presets in six languages**: French, English, German, Spanish, Italian and Brazilian Portuguese. One wizard question sets audio and subtitles, radios, TV channels, book genres (most of ArrMada's own pages speak all six: [details](#-french-by-default-five-more-languages-on-request));
- ⛵ **ArrMada updates itself in one click**: backup first, checked download, and back to the previous version on its own if the new one fails.

### 🧭 Two interfaces, everyone picks their own

<table>
<tr>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/le-pont-en.png" alt="The Deck, the unified interface (recommended): movies, shows, music and books in one place; “Play” starts the movie right there"><br><b>🧭 The Deck, the unified interface (recommended)</b><br><sub>movies, shows, music and books in one place; “Play” starts the movie right there</sub></td>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/accueil-en.png" alt="The classic interface: one card per app, for those who prefer to pick theirs"><br><b>🏠 The classic interface</b><br><sub>one card per app, for those who prefer to pick theirs</sub></td>
</tr>
</table>

Everything is installed and configured by **a single Bash script**, with nothing to edit inside it: a wizard opens in the browser on first run.

### 📸 On board

<p align="center">
  <a href="https://d3fqon.github.io/ArrMada/demo/"><b>▶ Try the online demo</b> (the Deck, Settings, Devices)</a><br>
  <sub><i>Demo: made-up data, no server, built to mimic a real install as closely as possible. The movies are free works (public domain or open licence) played from YouTube, with period posters and portraits from Wikimedia Commons (<a href="pont/demo/img/CREDITS.md">credits</a>); at home they come from your own library.</i></sub>
</p>

<table>
<tr>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/jellyfin-accueil.png" alt="Jellyfin: the family cinema"><br><sub>🎬 Jellyfin: the family cinema</sub></td>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/navidrome-albums.png" alt="Navidrome: music and radio"><br><sub>🎵 Navidrome: music and radio</sub></td>
</tr>
<tr>
<td align="center"><img src="ArrMada_Documentation_images/seerr-decouvrir.png" alt="Seerr: ask for a movie"><br><sub>🙋 Seerr: ask for a movie</sub></td>
<td align="center"><img src="ArrMada_Documentation_images/reglages.png" alt="The settings page, no terminal needed"><br><sub>🔧 The settings page, no terminal needed</sub></td>
</tr>
</table>

## 🏴‍☠️ A seedbox? Yes, and much more

In one sentence for those in the know: **a seedbox and an *arr stack with Jellyfin, set up in one command, for the home.**

- **Like a seedbox** (peer-to-peer option, with your own VPN subscription): qBittorrent behind the VPN, seeding on private trackers with ratio management, free (« freeleech ») torrents to raise the ratio, cross-seeding.
- **Unlike a seedbox**: it doesn't stop at the download, everything ends up on the sofa (Jellyfin, the Deck, family profiles, subtitles, live TV, books, music); it runs at home, on your own hardware, disks and NAS, not on a server rented in a datacenter; it's made for a family that doesn't want to know what a tracker is (a setup assistant, a settings page, self-repair); and peer-to-peer is only an option: free mode, the default, needs no VPN and only downloads public-domain works, completely legal (plus your own files and your NAS).
- **And paired with a rented seedbox?** No real benefit, whatever the setup (peer-to-peer handed over to the seedbox, or a hybrid of both): a VPN costs a few euros a month against 5 to 20 for a seedbox; at home, the room is that of your disks (tens of TB) against 1 to 4 TB rented; and ArrMada already looks after the ratio by itself (seeding kept, free torrents, cross-seeding). The only limit is the home connection: on a slow line (ADSL, 4G) or a router that throttles upload, a seedbox can still help the ratio on demanding private trackers.

## ✨ Much more than presets

Plugging Radarr into qBittorrent and copying API keys around, many projects do that. ArrMada **keeps the ship sailing on its own**, day after day, doing what a captain would do by hand if they had the time:

- 🛃 **Sunday customs**: before installing an app's new version, the server reads its release notes and compares its ports, folders and major version. At the slightest doubt, it sets it aside and waits for your go-ahead. An app that does not restart goes back **on its own** to its previous version, settings included.
- 🔐 **Forgotten password?** A one-time link from the sign-in page, sent to the captain (alerts and e-mail), and `arrmada-password` on the server.
- 🩺 **A health check every morning** (`arrmada-doctor-doctor`, a nod to Iron Maiden): VPN, disks, backups, updates, each item with what to do and an error code; a **🔧 Repair** button when the remedy is safe (restart an app, reconnect the VPN…); alerts on your phone (ntfy, e-mail, Telegram, Discord…).
- 💾 **A backup every night**, apps frozen for a minute for a consistent copy, never during a movie; optional off-site copy; everything put back with a single command.
- 🧹 **Smart clean-up**: when the disk fills up, the **least-watched** movies go first (Jellyfin knows who watched what), with a quota for each type of media, set with sliders. Quality, popular movies and how firm the clean-up is adapt on their own to the disk size: small disk, light files and better-rated movies to keep a wide choice; big disk, 1080p and many more titles.
- 🎟️ **Private trackers looked after**: when a tracker blocks downloads over ratio, the ship stops its automatic searches, hands back the stuck downloads and seeds everything from that tracker without limit, until things are back to normal. For C411, seeding stays permanent: its Zen are earned per day seeded.
- 📦 **Seeding sized to the disks**: the bigger the disks, the longer private-tracker torrents keep seeding (five tiers, from under 450 GB to 8 TB and more, or custom in Expert mode), with an archive reserve that keeps seeding copies that left the library, C411 first, and gives way before the disk fills up.
- 🚀 **qBittorrent follows the pace, and a Turbo**: its limits follow the machine and the disks; **Turbo** lifts them, as well as the peak-hour throttling: during a freeleech (the ship suggests it), at night, or for a set period (from 3 h to a week, or until a date; ideal on holiday), after which your settings come back by themselves. A tracker in freeleech goes first.
- 🌍 **Each tracker's own rules**: the private trackers offered follow the ship's language (switch for the others); each one's minimum seeding, minimum ratio and ban on cross-seeding are known and applied, your ratio on each is shown, and in Expert mode each tracker is set on its own, in its **🔁 Peer-to-Peer** tab.
- 🚦 **The household comes first**: on a small connection, downloads keep a low profile when the family is online and catch up at night. The VPN is watched: slow server replaced, port forwarding repaired.
- 💽 **More space without changing anything**: the machine's other internal disks, USB disks and a NAS join the library as one big disk (an empty internal disk is prepared on its own, one that already holds data is never touched without your go-ahead); « Eject » button on the settings page. The spyglass finds the network shares and says why one refuses access; the home's network storage can even hold the movies of a second ArrMada installed elsewhere, over Tailscale.
- 🎬 **A tidy hold**: movies sorted by genre, shows switched to subtitled original audio if the dub is late, this week's hits coming aboard on their own, music discoveries, lyrics scrolling in time.
- 🦻 **For the deaf and hard of hearing**: suitable subtitles fetched for every movie and, on a powerful machine, written by the server itself when none exists (Whisper).
- 🧠 **It adapts to the machine**: light version under 5.5 GB of memory, sound analysis of the music and Whisper only if the processor can keep up, night reboot only when a patch needs it and nobody is watching a movie.
- ✅ **About thirty end-to-end tests** at every installation (request, search, download through the VPN, playback…), and the list of everything the server contacts on the Internet (`arrmada-doctor-doctor contacts`).

### 🏴‍☠️ Why « Jolly Roger »?

The **Jolly Roger** is the pirates' flag, and the name of Captain Hook's ship. In ArrMada, each server is a ship of the fleet and **flies its own flag**: it bears the name of a famous ship, drawn at random at installation and free to change in the wizard: `jollyroger` (Peter Pan), `blackpearl`, `flyingdutchman` or `queenannesrevenge` (Pirates of the Caribbean), `executor` and `devastator` (Darth Vader's Star Destroyers), `arcadia` (Captain Harlock), or the real `belem` and `hermione`. Everything specific to it follows on its own: its addresses (`jellyfin.blackpearl.home`, `blackpearl.local`), the name shown on the home page, the devices' names. A second server at the grandparents'? `blackpearl02`, and the two ships never get in each other's way. The logo follows the same idea: a cassette and crossbones, the pirate flag of the household's music and movies.

## 🧭 What you need

| | |
|---|---|
| 💻 Hardware | A PC with 4 GB of memory (8 recommended) and a 120 GB SSD for the system, connected to the Internet. For the media, 1 TB or more is comfortable; a small disk works too (Mini tier, from about 120 GB). Tested on a 2017 PC; an older one should do too. 64-bit ARM (Raspberry Pi 5…): untested. Its only limit, converting movies for devices that can't play them directly, is optional |
| 🐧 System | Tested on **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** and **AlmaLinux 10** (SELinux on). Should also work on their derivatives (Linux Mint, Pop!_OS, Rocky Linux, RHEL…), without guarantee |
| 🏴‍☠️ VPN | Only for downloads. Without a VPN, the ship sails in **copyright-free mode**: legal works only, nothing to set up |

Chapter 3 of the [captain's manual](ArrMada_Manuel_Capitaine-en.md) helps you choose the hardware.

### 🌍 French by default, five more languages on request

> 🗣️ **A word on languages.** The author speaks French and **mainly tests the French version**. Everything else, this page included, was **translated with the help of a machine translation tool** and checked as well as possible, but some wording may sound odd and a few presets (radios, channels, sites) are less battle-tested than the French ones. Corrections from native speakers are very welcome: [open an issue](https://github.com/d3fqon/ArrMada/issues) or a pull request.

ArrMada was born in France and is aimed first at French-speaking households. The **first question of the wizard** switches the presets to **English, German, Spanish, Italian or Brazilian Portuguese** (it suggests English on its own when your browser is in English; you can also change it later on the settings page):

- movies and shows dubbed in that language (or original audio in English), subtitles and metadata in that language in Jellyfin, Seerr and Radarr, apps in that language;
- that language's radios (BBC, Deutschlandfunk, Cadena SER, Rai Radio, Antena 1…), live TV channels, YouTube channels, followed authors, book genres, free classics (Project Gutenberg) and search sites;
- the country (Seerr and Invidious regions, Jellyfin metadata) is worked out from the machine's time zone.

**The Deck** (the family's home page), the wizard, the settings page and the crew manual speak all six languages; the classic home page (cards) and the captain's manual speak English and French. The script's own messages, comments and commands stay in French.

### 🏠 Home-made, with a French accent

ArrMada started as a personal project: designed, built and tested for **personal use**, on a single server, at home. A lot of work went into making it useful to others (first-run wizard, six languages, automatic network detection…), but it keeps the accent of its home port: it was tuned **behind a Freebox**, a French ISP router that allows far more advanced settings than most.

With another router the essentials work, but **some features are not guaranteed**:

- **live DTT TV** in Jellyfin, which uses the Freebox's multicast TV: it streams the channels over the home network. With other routers, a **fallback** takes over: the main free channels of the country, received over the Internet. Behind a Freebox, this fallback can also complement it with a few more channels (« Live TV over the Internet » setting on the settings page);
- **network-wide ad blocking** and the **service addresses** (`jellyfin.blackpearl.home`…) everywhere in the house: you need to be able to set the router's DNS, and not every router allows it.

If your router is too locked down, a standard **retail router** plugged in behind it should get around its limits: it lets you set the DNS, and ad blocking and service addresses then work. Freebox TV itself cannot be replaced: the Internet fallback offers a few fewer channels.

## 🚀 Installation

**The easiest: the USB stick** (a spare PC, no Linux knowledge needed). Download [`ArrMada-USB.iso`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-USB.iso), copy it to a USB stick with [balenaEtcher](https://etcher.balena.io), plug the PC into the router with a cable and start it from the stick. Choose your language in the menu: ⚠️ **the PC's disk is erased**, then everything installs on its own. When the screen shows the ship's address (for example `http://blackpearl.local`), open it from a phone or a computer at home: the wizard takes over. Debian or Ubuntu already installed? The single line below does the same.

**Virtual machine, ready to import**: [`ArrMada-VM.qcow2`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.qcow2) for TrueNAS SCALE, Unraid and Proxmox VE, [`ArrMada-VM.ova`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.ova) for VMware ESXi, VMware Workstation and VirtualBox. Import it (4 cores and 8 GB of RAM recommended, network in bridged mode), start it: its console shows the wizard's address. The disk grows on its own if you enlarge it (64 GB by default).

On the server, paste **a single line** into the terminal, depending on the system:

**Debian** (asks for the root password):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** and its derivatives (Linux Mint, Pop!_OS…), or a Debian installed without a root password (asks for your own password):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, **Rocky Linux**, **RHEL** (asks for your own password; SELinux can stay on, [details](docs/compatibilite-rhel.md)):

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

It downloads the latest version (script and manuals) into `/opt/ArrMada` and starts the installation.

The script then shows the address of a **wizard** to open from any computer in the house: choose the language, the sources (free works, downloads), the VPN if any, the family accounts… then the ship builds itself (20 to 40 minutes the first time). At the end, the home page is at `http://<machine-name>.local`.

**Updates**: when a new version comes out, the settings page (🩺 Ship's health card) offers an **Update** button. The server makes a backup, downloads the version while checking its fingerprint, installs it, and goes back to the old one on its own if anything fails (captain's manual, 5.2).

**Proxmox VE**: in the Proxmox host shell, a single command creates the virtual machine and starts the install, in the spirit of the *Proxmox VE Helper Scripts*:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

It downloads the Debian 13 image and checks its checksum, creates the VM (UEFI with Secure Boot, 4 cores, 8 GB if the host has them, thin-provisioned disk), starts it, then shows the address of the **wizard**. The advanced settings offer the ID, size, storage, network bridge and VLAN, or an already filled cloud-init file. A VM rather than an LXC container: ArrMada runs rootless Podman, a firewall and Tailscale, which inside an LXC would need privileges that defeat its isolation.

**Fully automatic install (cloud-init)**: for a virtual machine (Proxmox, VirtualBox, Multipass…), the file [`cloud-init/arrmada-en.yaml`](cloud-init/arrmada-en.yaml) does everything at first boot, with no wizard and no question. Fill in a few lines (machine name, VPN, family first names), give it as "user data", and the machine downloads the latest version, checks its fingerprint and installs itself. Every other setting can then be changed on the settings page.

> 💡 To install by hand: download `ArrMada.tar.gz` and `SHA256SUMS` from the [releases page](https://github.com/d3fqon/ArrMada/releases/latest), check the archive with `sha256sum -c SHA256SUMS --ignore-missing` (expected answer: `ArrMada.tar.gz: OK`), unpack it on the server and run `bash Projet_ArrMada_deploy-stack.sh` as root, from the unpacked folder.

## 📖 The manuals

- **[Crew manual](ArrMada_Manuel_Equipage-en.md)**: for the family, jargon-free. Watching a movie, requesting a show, listening to music…
- **[Captain's manual](ArrMada_Manuel_Capitaine-en.md)**: for whoever installs and looks after the server. Architecture, settings, troubleshooting, security.

Both also exist in French and as PDFs (in each release's archive). The crew manual is also translated into [German](ArrMada_Manuel_Equipage-de.md), [Spanish](ArrMada_Manuel_Equipage-es.md), [Italian](ArrMada_Manuel_Equipage-it.md) and [Brazilian Portuguese](ArrMada_Manuel_Equipage-pt-BR.md); the captain's manual will follow.

## 🗺️ How it's built

<p align="center">
  <img src=".github/readme/navire-en-coupe-en.svg" alt="The ship in cross-section: at the top what the crew sees, at the bottom behind the scenes; in red, a movie's voyage from the request to the sofa" width="780">
</p>

The ship in cross-section: at the top, what the crew sees; at the bottom, the hold, where everything happens on its own. In red, a movie's voyage: (1) requested in Seerr, (2) ordered by Radarr, (3) searched for by Prowlarr, (4) downloaded under a flag of convenience (VPN), (5) stored in the treasure, (6) ready to watch in Jellyfin.

<details>
<summary>🔧 For the curious: the technical plan</summary>
<p align="center">
  <img src=".github/readme/architecture-en.svg" alt="ArrMada architecture" width="780">
</p>
</details>

Each service lives in its own container (**rootless Podman**: no application runs as root), behind **Traefik**, which routes the web addresses. Sensitive services go through the **SSO** (Authentik); downloads only leave **through the VPN** (Gluetun): if the VPN drops, they stop instead of going out in the open.

## ⚠️ Disclaimer

ArrMada is not a download tool: it is an **installation and configuration script**. It contains, hosts and lists **no content**, and invents no software: it installs free and legal building blocks, published for years by their authors (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), presets them and makes them work together. Like a Swiss army knife, it all depends on what you do with it.

- ✅ **Legal out of the box**: the **copyright-free mode** (no VPN, no torrents) only brings aboard public-domain or freely licensed works (WikiFlix, Creative Commons, Project Gutenberg…), on top of your own disks and files.
- 🏴‍☠️ **Your responsibility**: **torrent downloads** are an option, off by default. Ticking them in the wizard shows a warning and asks you to confirm that you have your own VPN subscription and alone answer for what you download. Turned on, they fetch what the family asks for and, with automatic downloads, new releases the ship goes after on its own (hit movies, followed artists and authors): it is up to you to keep only what you have the right to download.
- ⚖️ **What the law says**: downloading or sharing a copyrighted work without its rights holders' permission is illegal in France (Intellectual Property Code, Arcom) and in most countries. A torrent also shares what it receives, which counts as making it available. Private copying does not cover an unlawful source, and a VPN protects privacy: it does not make legal what is not.

The software is provided "as is", without warranty.

**Export control and encryption.** ArrMada is published as open source and invents no cryptography: it installs public software (VPN, authentication) that uses standard algorithms. To our knowledge it therefore falls under the exemptions for publicly available software, in Europe as in the United States ([details in NOTICE](NOTICE)). Some countries restrict VPNs or encryption: comply with your local laws.

## 🔭 On the horizon

Nothing promised, just an idea on the captain's mind: a **version built to be exposed to the Internet**, reachable from anywhere without a private tunnel. Whether it runs at home, with the router open to the outside, or on a server rented from a host (VPS), for those who have no PC to leave running. Codename: **ArrMageddOn** ☄️ (*On* as in *Online*), the fleet leaving port for the open sea.

⚠️ Meanwhile, the current version **must not be exposed to the Internet** (no port opened to it on the router, no as-is install on a rented server): its architecture and security were deliberately designed for the home, for technical and practical reasons. For remote access, the captain uses Tailscale (captain's manual, chapter 7). If you're interested, say so in the [discussions](https://github.com/d3fqon/ArrMada/discussions): it will help set the course.

## 🦜 A bug, an idea, a question?

ArrMada is written by a sysadmin, not by a team of developers: **all feedback is precious**. English is welcome.

- 🐛 Something doesn't work? [Open an issue](https://github.com/d3fqon/ArrMada/issues/new/choose) (attaching the output of `arrmada-doctor-doctor`, run as root, helps a lot; check it contains no password).
- 💬 An idea, a question, want to tell us about your setup? The [discussions](https://github.com/d3fqon/ArrMada/discussions) are there for that.
- ⭐ Like the project? **A star at the top of the page matters more than it seems**: some tools and communities only list or let you announce a project once it has enough stars. More stars, more people who discover ArrMada, test it and report what goes wrong: in the end, a better ship for everyone.

## ☕ Support the project

ArrMada is free and will stay free. Behind every card on the home page are hundreds of hours of testing, sleepless nights and rum (in moderation). If it serves your crew well, a small gesture helps keep it alive.

> 🔧 A hole in the hull smaller than a 2 € coin? Don't panic: a 2 € coin is exactly what plugs it, even once a month.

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

- **Bitcoin**: `bc1qx6p8rsvcfa3hp4z0y6qw6vfalyfz0lladenwvw`
- **Ethereum**: `0x557c946aD0995565939f95C7087Ef885205F30a3`
- **Litecoin**: `ltc1qgrkteme9v48c9fsgcrpqnhpcss94pfz4nr34te`

No coins in your chest? A ⭐ on the repository, a reported bug or a word to a friend help just as much.

## 📜 Licence

At first, the captain had a soft spot for the [WTFPL](https://www.wtfpl.net/), the shortest and most candid licence in the world. A wink remains, with no official value whatsoever:

> 🏴‍☠️ **BLACK FLAG LICENCE — « Do what you want with it, shipmate »**
>
> **Article 0.** Do what you want with this script: copy it, change it, share it, hoist it to the top of the mast.<br>
> **Article 1.** The captain accepts no liability if your server sinks, your disk takes on water or the parrot repeats your password.<br>
> **Article 2.** If it helped you, an « Arrr! » on the repository is always appreciated.

But a flag that's too free lets anyone repaint the ship and sail off with it. The real licence, the one that counts before a judge (and a parrot), is therefore more serious:

- The script and tools: **GNU GPL v3** ([LICENSE](LICENSE)), with [additional terms](NOTICE): a fork keeps the author's notice, shows « Based on ArrMada, created by d3fqon » with the project link, marks itself as a modified version and takes another name.
- The manuals, diagrams and images: **CC BY-SA 4.0** ([LICENSE-DOCS](LICENSE-DOCS)).
- The manuals' fonts: SIL OFL 1.1 ([details](ArrMada_Documentation_fonts/LICENSE-POLICES.txt)).

### 🙏 The software on board

ArrMada would be nothing without them. It contains **not a single line of their code**: at installation, it downloads each project's official image, which keeps **its own licence**. Thanks to their authors!

<details>
<summary>See the list and licences</summary>

| Project | On board | Licence |
|---|---|---|
| [Homer](https://github.com/bastienwirtz/homer) | the home page | Apache-2.0 |
| [Dashboard Icons](https://github.com/homarr-labs/dashboard-icons) | the home page icons and those of the Health tab | Apache-2.0 |
| [Jellyfin](https://github.com/jellyfin/jellyfin) | movies, shows, TV | GPL-2.0 |
| [Plex Media Server](https://www.plex.tv/media-server-downloads/) *(optional)* | movies and shows, alternative player | proprietary (free) |
| [Seerr](https://github.com/seerr-team/seerr) | movie and show requests | MIT |
| [Radarr · Sonarr · Lidarr · Prowlarr](https://github.com/Radarr/Radarr) | the hold | GPL-3.0 |
| [Bazarr](https://github.com/morpheus65535/bazarr) | subtitles | GPL-3.0 |
| [Whisper ASR Webservice](https://github.com/ahmetoner/whisper-asr-webservice) *(depending on the machine)* | subtitles written by the server | MIT |
| [Bindery](https://github.com/vavallee/bindery) | books | MIT |
| [qBittorrent](https://github.com/qbittorrent/qBittorrent) | downloads | GPL-2.0+ / GPL-3.0+ |
| [Gluetun](https://github.com/qdm12/gluetun) | VPN | MIT |
| [Navidrome](https://github.com/navidrome/navidrome) | music | GPL-3.0 |
| [Airsonic-Advanced](https://github.com/airsonic-advanced/airsonic-advanced) *(optional)* | music, alternative player | GPL-3.0 |
| [AudioMuse-AI](https://github.com/NeptuneHub/AudioMuse-AI) | automatic playlists | AGPL-3.0 |
| [Calibre-Web Automated](https://github.com/crocodilestick/Calibre-Web-Automated) | book library | GPL-3.0 |
| [Invidious](https://github.com/iv-org/invidious) | YouTube without ads | AGPL-3.0 |
| [MeTube](https://github.com/alexta69/metube) | video downloads | AGPL-3.0 |
| [Pi-hole](https://github.com/pi-hole/pi-hole) | ad blocking | EUPL-1.2 |
| [Authentik](https://github.com/goauthentik/authentik) | single sign-on (SSO) | MIT (partly) |
| [Traefik](https://github.com/traefik/traefik) | address routing | MIT |
| [Uptime Kuma](https://github.com/louislam/uptime-kuma) | monitoring | MIT |
| [Portainer CE](https://github.com/portainer/portainer) | containers | Zlib |
| [FlareSolverr · Byparr](https://github.com/FlareSolverr/FlareSolverr) | indexer skeleton key | MIT · GPL-3.0 |
| [autobrr · cross-seed](https://github.com/autobrr/autobrr) | seeding | GPL-2.0 · Apache-2.0 |
| [hls.js](https://github.com/video-dev/hls.js) *(shipped with the Deck)* | movie playback in the browser | Apache-2.0 |
| [Noto Emoji](https://github.com/googlefonts/noto-emoji) (Google) | avatar drawings (`avatars/`) | Apache 2.0 |
| [Wikimedia Commons](https://commons.wikimedia.org/) images *(online demo only)* | posters, portraits, book illustrations | public domain, CC BY ([credits](pont/demo/img/CREDITS.md)) |
| [Bitter](https://github.com/solmatas/BitterPro) · [DM Sans](https://github.com/googlefonts/dm-fonts) *(shipped with the Deck)* | The Deck's fonts | OFL-1.1 |
| [Inter](https://github.com/rsms/inter) · [Inconsolata](https://github.com/googlefonts/Inconsolata) *(shipped with ArrMada)* | the manuals' fonts | OFL-1.1 |

Plus Podman, Debian, PostgreSQL and Redis, and the home page icons taken from Dashboard Icons at installation time.

</details>

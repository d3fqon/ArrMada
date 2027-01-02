---
titre: ArrMada
sous-titre: Captain's manual
description: Installing, running and maintaining the ship
version: 31 December 2026 (v1.25.0)
contexte: Turning a PC into a self-running media centre
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · rootless Podman
---

# Introduction

ArrMada is a family media server: movies, shows, music, books and ad-free YouTube, with a single account, on a Debian, Ubuntu, Fedora or AlmaLinux machine and with a single install script (`Projet_ArrMada_deploy-stack.sh`).

> 🦜 **A word from the parrot about this translation.** The author is not bilingual, though dreaming of chatting in every language of the seven seas. Only the French manuals come from the author's own quill: this English one is mostly a machine translation, partly proofread by the author, who, once again, is not fluent enough to vouch for every word. If a sentence sounds like a parrot repeating what it overheard in port, now you know why: corrections are most welcome on the project's repository.

> ⚓ **A manual that speaks sailor.** The server is a **ship** (each machine a *Jolly Roger* of the fleet), the administrator its **captain**, the family the **crew**, the disk the **hold**, the VPN a **flag**, breakdowns are **damage**. The exact term is always given alongside, and the glossary (appendix C) explains the rest.

> 🇫🇷 **A French ship.** ArrMada was born in France and is set up for a French-speaking home by default (the `LANGUE` setting switches the presets, 4.7). The setting names (`VPN_USER`, `TELECHARGEMENTS`…) and the server's own messages stay in French; this manual gives their meaning, and the Settings page shows every setting in English. Screenshots show the French interface.

This is the **captain's** manual, for the person who installs and maintains the server. The family has its own, shorter and without jargon: the *Crew manual* (*Online manual* menu of the home page), summed up in chapter 1. Appendix D compares ArrMada with HolyArrs, a neighbouring project.

> The addresses in this manual are written for a typical ship, `jollyrogerNN` (yours may be called `blackpearl` or `executor`: 4.9), with IP address `192.168.1.X`. On your server, replace `jollyrogerNN` with its name (command `hostname`) and `192.168.1.X` with its IP address (`hostname -I`, also shown by the welcome message at each login).

## Where does the word « pirate » come from?

« Pirate » comes from the Greek *peiratês*, built on *peira*, « the trial, the attempt », the root of **experience** and **expert**. The *peiratês* was first the daring one who tries his luck. Around 1700, states securing their trade routes turned him into a sea robber, while his cousin the **privateer** did the same job, with a licence. The sense of daring survived in novels, then in the 20th century: pirate radios, and computer people who « hack » a machine to make it do better.

> The ArrMada boards no galleon. Its only attempt, in the Greek sense, is to do a lot with little: a simple PC, a single script and a whole family aboard.

The story of ArrMada's name and its *Jolly Roger* ships is told at the start of the *Crew manual*.

## The logbook: where the idea came from

**Around 2017, a message in a bottle.** The captain discovers Jellyfin, which does almost everything: all it lacks is a sailor to fetch the latest releases on its own. The idea is jotted down, then forgotten; those sailors already existed, the \*Arr family.

**2026, the map found again.** This time the captain has a first mate: an artificial intelligence, which helps refine the plan, find the tools and write the script, put to the test on a real ship at every port of call. From movies arriving on their own in Jellyfin, the idea grew into some thirty sailors: music, books, ad-free YouTube, ad blocker, firewall, single sign-on, disks and NAS, supervised updates, and a settings page so the script never has to be opened. The comparison with HolyArrs (appendix D) brought five more ideas aboard.

## The pirates' code: the licence

> « The code is more what you'd call guidelines than actual rules. » — *Pirates of the Caribbean*

The captain had a soft spot for the **WTFPL**, the shortest licence in the world (« do what you want with it »). This wink remains, with no official value:

> **BLACK FLAG LICENCE.** *Article 0.* Do what you want with this script. *Article 1.* The captain declines all responsibility if your server sinks or the parrot repeats your password. *Article 2.* If it helped, an « Arrr! » on the repository is always welcome.

But too free a flag lets anyone repaint the ship and sail off with it. The real licences:

- **the script: GNU GPL v3** (`LICENSE`): free to use, modify and share, but a redistributed version stays under the GPL, sources included. It also says in black and white that the software comes « as is », without warranty (article 1 of the black flag, legal version);
- **the manuals and diagrams: CC BY-SA 4.0** (`LICENSE-DOCS`). Screenshots show apps and posters that remain their authors';
- **three extra conditions** (GPL article 7, `NOTICE` file): keep the author's credit (d3fqon) and show « Based on ArrMada, created by d3fqon » with the project link; flag a modified version; don't reuse the name or logo for a fork.

The installed apps (Jellyfin, Radarr, Traefik…) keep their own licence. Supporting the project: chapter 8.

**Disclaimer.** ArrMada is not download software: it installs, configures and connects free and legal building blocks published by their authors (Jellyfin, Navidrome, Radarr, Prowlarr, qBittorrent, Calibre…). It provides, hosts and lists no works. The **free-works mode** (no VPN or torrents) is legal from the start: your own files, and the public-domain or freely licensed works the free catalogue adds on its own (4.7). **Torrent downloads** are an option, at your sole responsibility: only let through what you have the right to download, including what the ship fetches on its own (hit movies, followed artists and authors). Downloading or sharing a protected work without permission is **illegal** in France (Code de la propriété intellectuelle, Arcom) as in most countries; a torrent also shares what it receives, private copying does not cover an illicit source, and a VPN protects privacy without making legal what is not.

## The crew

Each service has its post on board. The family usually only meets the screening room, the ship's drum and the library.

Table: ArrMada's crew

| On board | Service | What it really does |
|---|---|---|
| The bridge | Homer | The home page: the whole ship at a glance |
| The master-at-arms | Authentik | One account for every service |
| The screening room | Jellyfin | Movies and shows, on the TV, the PC or the phone |
| The request log | Seerr | Ask for a movie, the crew does the rest |
| The lookout | Prowlarr | Searches the sites for movies, shows, albums and books |
| The quartermasters | Radarr, Sonarr, Lidarr, Bindery | Order, check quality and file away |
| The hold | qBittorrent | Loads the downloads |
| The flag of convenience | Gluetun (VPN) | Your address never shows |
| The ship's drum | Navidrome | Sets the beat: music and radio |
| The ship's library | Calibre-Web | Books, online or on an e-reader |
| The loading dock | Samba (« Livres », « Bibliothèque » and « Musique » folders) | Drop books from a computer, and pick from the ship's own books and music |
| The interpreter | Bazarr | Subtitles, deaf and hard-of-hearing first |
| The supercargo | cross-seed, autobrr | Look after the ratio on private trackers (4.13) |
| The spyglass | Invidious | YouTube without ads or tracking |
| The cabin boy | MeTube | Brings a video or its music aboard |
| The seagull hunter | Pi-hole | Silences ads across the whole network |
| The ship's doctor | Uptime Kuma | Takes each service's pulse |
| The carpenter | Portainer | Restarts or inspects a service |
| The gangway guard | Appareils (devices) | Chooses which devices are allowed aboard |

## The ship in cross-section

A ship is like an iceberg: you only see the top. On **deck**, the crew: the home page, movies, music, books. In **the hold**, a small troop works day and night without ever asking for rum: it searches, downloads, files, subtitles, watches and cleans up.

![The ship in cross-section. At the top, what the crew sees; at the bottom, behind the scenes. In red, a movie's voyage: (1) requested in Seerr, (2) ordered by Radarr, (3) searched for by Prowlarr, (4) downloaded by qBittorrent under a neutral flag (VPN), (5) stored on the disk, (6) ready to watch in Jellyfin. Music and books follow the same path to Navidrome and Calibre-Web.](ArrMada_Documentation_images/navire-en-coupe-en.svg "The ship in cross-section: deck and hold")

## Below deck: everything the script does for you

Installing some thirty services is easy; making them **work together** usually costs whole evenings. ArrMada does it alone:

- **A crew that already knows each other**: each service is installed, configured and introduced to the others, from the search to the arrival in Jellyfin, Navidrome or Calibre-Web. Nothing to click.
- **One account** for every service, password-free family profiles in Jellyfin; the password changes everywhere with one command (5.4).
- **Always in sync**: run as often as you like, the script **checks, completes and fixes**, without breaking or duplicating anything. Change a setting, the whole fleet follows.
- **The Settings page** (4.10) gathers the options as switches and reruns the install while showing progress; the firewall is driven device by device (4.2).
- **A ship that maintains itself**: movies on the bill, clean-up starting with never-watched turkeys, disks checked every morning (4.4 to 4.6), updates **cleared through customs**, with automatic rollback if a service doesn't restart (5.2).
- **A ship's doctor**: a health check every morning, and an alert on the phone, by e-mail, Telegram or Discord when something's wrong (5.5).
- **Fitted to the machine and the disk**: light version on an old PC, hardware video conversion on a recent one, settings by disk size (4.5); **deaf and hard-of-hearing** mode, **demo mode** with free works.
- **A secret passage** for the captain alone, from anywhere (Tailscale, 3.7), and **fallback addresses** for the device whose router forces its DNS.
- **Free, the 1337 box** (*leet*: the elite, in hacker speak): one setting in Freebox OS, and ads are blocked everywhere, addresses work on every device and **live TV** arrives in Jellyfin (3.6). Elsewhere everything works too, minus the box's TV.
- **A hold that grows**: a USB disk or a NAS folder joins it in seconds (4.11).
- **And it tests itself**: each run ends with some thirty tests on real free content, then wipes everything (appendix B). If the captain sleeps soundly, it's because the ship has already done its sea trials.

# The captain's guide

Good news: **almost everything runs on its own**. Day to day, the **Settings** page (4.10) is enough to change an option, and the **home page banner** to see whether all is well. The rest of this manual is for installing, then understanding or fixing. One rule above all: **when in doubt, rerun the script**. It checks and repairs everything, without ever breaking anything.

## 1. The deck: what the crew sees

The family has its manual, opened by the **Online manual** and **PDF manual** menus of the home page (the Administration page offers this one). The home page and both manuals also exist in French (by the language list next to the theme button); the crew's is also translated into German, Spanish, Italian and Brazilian Portuguese, opened according to the presets language (`LANGUE`).

Table: The crew manual and what the captain sets

| Crew chapter | What it teaches | What the captain sets |
|---|---|---|
| 1. Opening the home page | the single address, normal and fallback modes | the router's or devices' DNS (3.6) |
| 2. The home page | cards, lights, status banner, menus, the Deck | the Settings page (4.10), the interface (1.3) |
| 3. Logging in | the single account, changing one's password | accounts and passwords (4.8, 5.4) |
| 4. Jellyfin | profiles, apps, subtitles, live TV | personal accounts (4.8), subtitles (4.7), Freebox TV (3.6) |
| 5. Seerr | asking for a movie, what happens next | quality and language (4.3) |
| 6. Navidrome | music, radio, apps, discoveries | followed artists, quality, sound analysis (4.7) |
| 7. Books | reading, requesting, dropping books, followed authors | followed authors (4.7), Kobo sync, books from a NAS (4.11) |
| 8. Invidious | ad-free YouTube | preset channels, sign-ups (4.7) |
| 9. MeTube | keeping a video or its music | nothing |
| 10. From outside | taking your movies on holiday | Tailscale, for the captain alone (3.7) |
| 11. Not working? | common breakdowns | full troubleshooting (6) |

### 1.1 The Administration page and the captain's account

The home page's **Administration** menu keeps the captain's tools apart (Settings, Appareils, Authentik, Pi-hole, health check, disks, supervision, Prowlarr, qBittorrent, Bazarr, autobrr), with the same lights as the home page. The **Bilan** (health check) card sums up the last health check and opens the 🩺 Ship's health card of the Settings page. The **Authentik** card opens the dashboard; its own account is one click away (*User interface* button).

![The Administration menu: the captain's tools, grouped by theme, with the same lights as the home page.](ArrMada_Documentation_images/administration.png "The Administration page")

### 1.2 What the crew does not see

- **Filing on the disk.** Each movie is filed in its genre's folder, under its French title: `films/Animation/Le Voyage de Chihiro (2001)/Le Voyage de Chihiro (2001) - Bluray-1080p.mkv`, instead of the `[ Torrent9.red ] Le.Brio.2017.FRENCH.720p…` that rolled around the hold like badly stowed barrels. Shows: `Bref. (2011)/Saison 01/Bref. - S01E05 - …mkv`. In Jellyfin, a single « Films » library, filterable by genre.
- **Navidrome's plugins** are set in Navidrome, **Plugins** menu (admin account); a manual setting stays there.
- **Sound analysis (AudioMuse-AI)** is only installed if the machine can afford it: AVX2, 4 cores, 12 GB of memory (`AUDIOMUSE`, Expert mode: `auto`, `true` to force, `false`).
- **MeTube's videos** stay on the server, in `/srv/media/youtube`.

### 1.3 The Deck: the unified interface

Not to be confused with the ship's deck: **the Deck**, capitalised, is a dark streaming-platform-style interface. Its home shows the movie to resume, the new arrivals, then the house apps; the Movies, Shows, Music and Books tabs browse the library, Discover searches and requests. The « More » menu holds server tracking (downloads, calendar, app status), **Help** (first steps, mobile apps, manuals) and, for the captain only, **Administration** (the Administration page cards and this manual). It adapts from a small phone to a 4K TV, and borrows the classic home page's logo, weather and gauges.

The Deck reads Jellyfin, Navidrome, Seerr, the \*Arr and the torrent client through their APIs, with each person's Jellyfin account (parental controls included). A movie plays in the Deck itself: it relays the stream without ever giving a key to the browser, converts if needed and hands the position back to Jellyfin. An album plays with a bar that stays at the bottom; a PDF book opens in the browser, other formats download. Navidrome and Calibre-Web stay for the rest (playlists, e-reader, OPDS).

**Something wrong with this title?** On a movie or episode card, anyone fixes it alone, without you: **It's the wrong info** asks Jellyfin for matching entries (the old Snow White instead of the new one…) and applies the chosen one, poster included; **The video is wrong** blocklists this version in Radarr or Sonarr, deletes it and searches for another, which arrives like a request (only for a file they downloaded; one request per title every 10 minutes); **Something else** sends you a short message on your phone, if ntfy alerts are set up (5.5).

Table: The `INTERFACE` setting (Family section)

| Value | What the family sees |
|---|---|
| `unifie` (default) | the Deck, on http://pont.jollyrogerNN.home and on the bare address http://jollyrogerNN.home. The Homer home page stays on http://jollyrogerNN.local and on the IP address |
| `classique` | the Homer home page everywhere; the Deck stays reachable by its card and address |
| `sans` | no Deck at all |

- **Per device**, everyone picks *The Deck* or *Classic* in the Deck's settings (kept in the browser).
- **Accounts** come from Authentik: everyone sees their own Jellyfin (same name required; with no account of the same name, no profile, to protect the children's). Only administrators can pause or delete a download.
- **The apps' keys** stay on the server (`pont/data/services.json`).
- **In fallback mode** (DNS not set), the Deck answers on port 8120, behind the browser's login window.
- **Not in the light version** (it needs Authentik). The `pont/` folder must sit next to the script.
- **Other torrent client**: the Deck can read a Transmission or Deluge installed separately (`PONT_TORRENT_KIND`, `PONT_TORRENT_URL`, Expert mode).

**The Guest, for friends passing by.** `INVITE` setting (Family section, on by default): a **🧭 Enter as guest** button on the login page opens the Deck without a password, to watch, listen to and read what is already aboard, nothing more: no requests, no server tracking, no settings, and nothing is remembered. Closed on the server side, not just hidden: the Guest has no Authentik account, and the Deck only answers playback on its route; no other app has such a route (only the Invidious card is shown to it, since Invidious opens without login from home). Through the fallback address: `http://server-IP:8120/invite`. What it sees goes through an « Invité » Jellyfin account: to hide movies from the children's friends, give it parental controls. `INVITE=false` removes the button and the route.

**Books and music in The Deck.** `PONT_LIVRES` setting (Family section, on by default, asked by the first-run assistant at the « The cargo » step): The Deck's **Books** tab, with the Calibre-Web and Bindery cards. Off, the family (and the Guest) only see movies, shows and music; the books stay in Calibre-Web, the e-reader still receives them, and **App status** keeps an eye on it. Same for music with `PONT_MUSIQUE`: the **Music** tab and the Navidrome and Lidarr cards; off, the music stays in Navidrome. On The Deck's home page, each row of covers fits on two lines, and **Show all +** shows the rest.

**The login page changes outfit.** `THEME_CONNEXION` (Family section): twelve themes, from *Navire* (the original treasure map) to *OLED* (deep black), four of them animated: *Aurore* (northern lights behind a frosted-glass card), *Matrix* (green letters raining down), *Neige* (snow) and *Citrouille* (pumpkin). The Settings page shows a thumbnail of the theme before you apply it. With `THEME_SAISONS` (on by default), the page puts on snow from December 1 to January 6 (keep an eye on the sky: a sleigh flies by now and then, well ahead of its delivery round) and pumpkins from October 24 to November 2 by itself (a witch flies over them on her broom, bats circle the moon); on April 1, a paper fish ends up taped to the back of the login card while a school of its accomplices blows bubbles in the distance, and nobody on the crew council knows who put it there. Then it goes back to the chosen theme: the `arrmada-theme-saison` timer takes care of it overnight, without running the script again. Animations stop on a device set to reduce motion. A stylesheet set by hand in Authentik keeps priority.

## 2. Architecture

### 2.1 Overview

![Overview: the entry points, Traefik dispatching the web traffic, the three families of services (open access, behind Authentik, behind the VPN), the Pi-hole DNS and automatic maintenance.](ArrMada_Documentation_images/architecture-en.svg "ArrMada's architecture")

Four ideas are enough to understand the ship:

- **Each service lives in its own box** (a *container*), owned by the `user` account, not by root: the commands that touch them are typed as `user` (5.1).
- **A switchman receives every web address** (Traefik) and sends each one to the right service, following the routes the script writes for it (`/srv/containers/traefik/dynamique`): it has no access to the container engine. Sensitive services first go through **identity control** (Authentik): one login opens every door.
- **Downloads go out through the VPN.** qBittorrent, Prowlarr and Bindery have no other way to the Internet: if the VPN drops, they stop instead of going out in the open.
- **The server is the home's directory** (Pi-hole): it gives out the services' addresses and throws ads overboard.

### 2.2 Services

Table: Services and their addresses

| Service | Address | Role |
|---|---|---|
| Homer | http://jollyrogerNN.local | Home page, service status |
| The Deck | http://pont.jollyrogerNN.home | Unified interface (1.3) |
| Authentik | http://auth.jollyrogerNN.home | Accounts and single sign-on |
| Jellyfin | http://jellyfin.jollyrogerNN.home | Movies, shows, live TV |
| Seerr | http://seerr.jollyrogerNN.home | Movie and show requests |
| Navidrome | http://navidrome.jollyrogerNN.home | Music and radio |
| Plex, Airsonic *(optional)* | http://plex. / airsonic.jollyrogerNN.home | Other players (4.7) |
| Calibre-Web | http://calibreweb.jollyrogerNN.home | Books |
| Invidious / MeTube | http://invidious. / metube.jollyrogerNN.home | Ad-free YouTube / keep a video |
| Radarr / Sonarr / Lidarr / Bindery | http://radarr. / sonarr. / lidarr. / bindery.jollyrogerNN.home | Movies / shows / music / books |
| Prowlarr / qBittorrent / autobrr | http://prowlarr. / qbittorrent. / autobrr.jollyrogerNN.home | Search sites, downloads, free torrents (4.13) |
| Uptime Kuma / Portainer | http://kuma. / portainer.jollyrogerNN.home | Monitoring / restart a service |
| Pi-hole | http://pihole.jollyrogerNN.home/admin/ | Directory and ad blocking |
| Appareils / Réglages | http://appareils. / reglages.jollyrogerNN.home | Who gets in (4.2) / the options (4.10) |

Jellyfin and Invidious open without login from home; the captain's tools are for administrators only.

**Fallback addresses.** For a device that doesn't use the server as its directory (crew manual, 1), the home page opens the services through `http://192.168.1.X:81xx`, with no setting but without single sign-on (each service asks for its `admin` password). The home page handles it; the ports are in appendix A.

### 2.3 Locations

Table: File locations on the server

| Folder | What it holds |
|---|---|
| `/srv/media/` | **The media**: `films` (by genre), `series`, `musique`, `livres` (filed by Calibre, don't touch), `livres-par-genre`, `youtube`, and `downloads` (downloads in progress). With extra disks (4.11), it shows all the disks merged |
| `/srv/containers/` | **The configuration** of each service, and `.env.generated`, the generated passwords and keys (back it up, never publish it) |
| `/etc/arrmada/` | **The settings made on the Settings page**, and the NAS credentials (root only) |

### 2.4 The script's map: the ship's building plan

The script runs to more than 20,000 lines, read top to bottom in 13 parts, each opened by a numbered banner (`grep -n '^# [0-9]' Projet_ArrMada_deploy-stack.sh` lists them).

![The script in cross-section. In blue, it prepares the machine; in green, it writes the files and tasks; in red, it starts and sets up the apps; in grey, it checks and reports. The two biggest parts are the automatic tasks (6) and setting up the apps through their APIs (8).](ArrMada_Documentation_images/carte-script-en.svg "The script in cross-section")

Table: The script's parts, and where to look when something's wrong

| Part | What it does | If something's wrong |
|---|---|---|
| 0. Settings | Settings page schema and CONFIG (each option, its default, its explanation); the page's choices (`/etc/arrmada/reglages.conf`) take precedence | `/var/log/arrmada-reglages.log` |
| 1. System | Packages, mDNS, firewall, compressed memory, network, logs | `appareils` (4.2) |
| 2-3. `user` account, folders and secrets | Passwords and keys (created once), Settings page, Tailscale | — |
| 3b. Storage | USB disks, NAS, merged hold (mergerfs), Samba shares | `arrmada-stockage`, `arrmada-nas etat` |
| 4. Preconfiguration | qBittorrent, Pi-hole, terminal message, Homer home page | rerun, then Ctrl+F5 |
| 5. The container plan | `docker-compose.yml`: services, folders, ports, network; translated by `machinerie/quadlet.py` into one systemd service per app (`~user/.config/containers/systemd/arrmada/`) | `podman logs <service>`, `systemctl --user status <service>` |
| 6. Automatic tasks | The small scripts that then work on their own, and their timers (appendix A) | `systemctl --user list-timers` |
| 7. Launch | Images, starting the stack | — |
| 8. App configuration | Each app configured and connected to the others through its API | the final summary |
| 8b. End-to-end tests | Some thirty trials with real free works | appendix B |
| 9. Final summary | Addresses, password, warnings | — |

It **checks before acting** and only does the difference; a few settings are only applied once, to respect manual tweaks (`/etc/arrmada/*.fait`). The scripts it writes can be read and fixed in place, but the next run rewrites them. One run at a time (lock `/run/arrmada-deploy.pid`). An error stops it with the file, the line and the command at fault; a harmless issue becomes a `[WARN]`, repeated in the summary. Not sure where to look: `arrmada-doctor` (5.5). Each part is a file in the `etapes/` folder (`01-config.sh`, `07-compose.sh`…, shared functions in `lib/`); the scripts and pages it lays down on the ship live in `outils/`. To find a setting or a script: `grep -rn 'WORD' /opt/ArrMada/etapes /opt/ArrMada/outils`; each is preceded by a comment explaining what and why.

## 3. Installation

### 3.1 Requirements

- A PC with 4 GB of memory (8 recommended), connected to the Internet **by cable** preferably.
- Tested on **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** and **AlmaLinux 10** (their derivatives should do, without guarantee; Fedora/RHEL family: `docs/compatibilite-rhel.md`), with a user account (it will run the services) and a final machine name, for example `blackpearl`: every address derives from it. Left as `debian` (or `localhost`), the script draws a ship of the fleet at random (4.9).
- **A Freebox, ideally.** ArrMada was designed and tested behind a Freebox, whose settings go much further than other routers'. Elsewhere, live TV, network-wide ad blocking and the services' addresses are not guaranteed (3.6); an off-the-shelf router behind an overly locked-down box gets around its limits, except for TV.
- Optional: a **VPN** subscription (PIA recommended, 4.12), without which the ship runs in free mode only; a **Tailscale** account (3.7).

#### Choosing the hardware: a PC's second life

ArrMada was designed for a **salvaged PC**: the tower sleeping in the attic, or better, a refurbished **mini PC**, the kind companies replace by the pallet. They cost next to nothing, make no noise, and their Intel processor converts several movies at once (*Quick Sync*).

> The good ship isn't the biggest, it's the one that holds the sea without waking the whole crew at night. An old gaming tower with three LED fans will also do, but you'll hear it (and pay for it).

**Watching a movie costs the server almost nothing**: recent devices play movies as they are, the server just sends the file. It only really works for a device that's too old, converting on the fly.

Table: Recommended hardware

| | Minimum | Recommended (family of 4) |
|---|---|---|
| Processor | Tested on a 2017 Intel (Pentium G4560T) | 8th to 10th gen Intel (i5-8500T…) or N100 mini PC |
| Memory | 4 GB (light version) | 8 GB |
| Disks | 120 GB SSD + 1 TB for media (less: Mini tier, 4.5) | 256 GB SSD + 2 TB or more |
| Movies at once | 1 to 2 | 4 effortlessly |
| Examples | any 2017 desktop PC | Dell OptiPlex Micro, HP ProDesk Mini, Lenovo ThinkCentre Tiny |
| Budget | whatever's in the attic | ~€100 to €200, disks excluded |

- **Space**: a movie weighs 1 to 4 GB, a season 5 to 10 GB; the clean-up (4.5) makes room on its own, and a USB disk enlarges the hold in two minutes (4.11).
- **The system SSD** is the best investment: apps hate slow disks.
- **Power**: a mini PC costs ~€15 to €35 of electricity a year, an old gaming tower ~€90 to €175.
- **ARM** (Raspberry Pi 5…): untested; in 64 bits with 8 GB and an SSD it should work, with slow movie conversion. 32-bit ARM: incompatible. Freebox VM: too tight on the Ultra; on a Delta upgraded to 8 GB, 6 GB and 2 cores should do, without guarantee.

### 3.2 Preparing the script

Nothing to prepare: the command below downloads the latest version (script, manuals and images) into `/opt/ArrMada`, and the script copies the manuals onto the home page. Nothing to edit either: settings are made in a **wizard**.

### 3.3 Running it

On the server, copy-paste **a single line** into the terminal.

**Debian** (root password asked):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** and derivatives, or a Debian without a root password (your own password asked):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, Rocky Linux, RHEL (your own password asked; SELinux can stay on):

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Afterwards, the Settings page's **⬆️ Update now** button does better: backup first, rollback on failure (5.2). Manual install: unpack `ArrMada.tar.gz` from the [releases page](https://github.com/d3fqon/ArrMada/releases/latest) and run `bash Projet_ArrMada_deploy-stack.sh` as root from that folder, which must stay in place (the Settings page reruns the script from there).

#### The first-run wizard

On the first run, the script shows an address, for example `http://192.168.1.X/`. Opened from any device at home, it walks through a few steps, in French, English, German, Spanish, Italian or Brazilian Portuguese (list at the top right, without losing the answers). The Settings and Devices pages speak the same six languages.

Table: The wizard's questions

| Step | What is set |
|---|---|
| 🧭 Course | Free works (ticked by default) and, optionally, downloads of protected works: warning, VPN to get yourself, responsibility to confirm with a tick box |
| 🔒 VPN | With downloads only: provider, **OpenVPN** username and password (for PIA: `p1234567`, not the e-mail) |
| 🏠 Crew | Shared profile and personal accounts (4.8), deaf and hard-of-hearing mode (at least one account to tick: who sees subtitles), weather, logo, ntfy alert topic (5.5) |
| 🎬 Cargo | Full or light version, demo mode, automatic downloads, Tailscale (3.7) |
| 📍 Ship's address | Lent by the router, or **fixed** (recommended, 3.5): the wizard suggests one |

The `admin` password, common to the whole ship, isn't asked: the ship invents it (an easy-to-remember pun) and shows it at the end (forgotten? `arrmada-password` on the server, as root, shows it again; see also 5.4). The answers go into `/etc/arrmada/reglages.conf`, the Settings page's file (4.10), where everything can be changed later.

**🎵 A little wink.** Ticking downloads hoists the colours: the wizard plays the chorus of “Hoist the Colours” (*Pirates of the Caribbean*), with a small panel to set or mute the sound. Aboard, it reads differently: 👑 the imprisoned queen is Arcom (France's anti-piracy watchdog); ⏰ when the hour strikes, the script starts; 🏴‍☠️ the colours, ArrMada's flag; 🤝 the brothers, the other crews; 🕊️ freedom that shall never die, the VPN and all the buccaneering. Which the law frowns upon: read the introduction's warning again before hoisting the black flag.

**♻️ Already have a ship?** The first page offers to start again:

- **from a backup on a USB disk** (5.3), found on its own: *Take over the settings* (a new ship preset like the other) or *Restore everything* (the same server reinstalled: accounts, history, app settings, books; movies and music download again or come back with their disk);
- **from a settings file** exported by the other ship (🩺 Ship's health card, *Export settings*). ⚠️ It holds the passwords in clear: delete it after use.

A NAS overflow folder and the off-site copy are never taken over.

> Without a browser, or for a whole fleet: write `/etc/arrmada/reglages.conf` yourself (one `NAME=value` line each; for torrents, `TELECHARGEMENTS=true`, `VPN_USER=`, `VPN_PASSWORD=`) before running: the wizard only shows on a new machine without this file. `ARRMADA_ASSISTANT=non` forbids it, `oui` forces it.

#### Fully automatic install

- **USB stick** (an empty PC, no Linux): `ArrMada-USB.iso`, attached to every release, written to a stick with balenaEtcher (or Rufus in DD mode). It is the official Debian 13 installer, trained to ask no question: pick your language in the menu, ⚠️ the disk is erased (with several disks, the installer asks which one, it never draws lots), wired network required. The ship gets a name drawn at random in the menu's language (`blackpearl`, `executor`, `arcadia`…: 4.9), which can be changed in the wizard. After the restart, the screen shows its address, for example `http://blackpearl.local`: the wizard waits there. The stick never boots on its own: forgotten in the PC, it reinstalls nothing, and its menu offers "Boot the installed system". To build it yourself: `bash usb/fabriquer-cle.sh`.
- **Ready-to-import virtual machine**, attached to every release: `ArrMada-VM.qcow2` (TrueNAS SCALE, Unraid, Proxmox VE, virt-manager) and `ArrMada-VM.ova` (VMware ESXi, Workstation, VirtualBox). Official Debian 13, a 64 GB disk that only weighs what it holds; 4 cores and 8 GB of RAM recommended, bridged network (behind NAT, the house would not see it). On first boot it draws its ship's name at random (4.9), grows its disk to the size given at import, downloads ArrMada and shows the wizard's address on its console. No system password: everything happens on the web, like a proper cruise ship. To build them yourself: `bash vm/fabriquer-images.sh`.
- **Proxmox VE**: in the host's shell, `bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"` creates the virtual machine (verified Debian 13, UEFI, Secure Boot; ship's name drawn at random, to change in the advanced settings), starts it and shows the wizard's address. A VM rather than an LXC container: rootless Podman, the firewall and Tailscale would need privileges there that cancel the isolation.
- **A virtual machine of your own**: the installation recognises the hypervisor and adds its guest tools by itself (QEMU agent, VMware, VirtualBox, Hyper-V): the host sees the address and shuts the machine down cleanly. On Proxmox, also tick VM > Options > QEMU Guest Agent.
- **cloud-init** (any virtual machine): the repository's `cloud-init/arrmada.yaml`, filled in (name, time zone, VPN, family, Tailscale and SSH keys) and given as *user data* to a Debian 13 *cloud* image, installs everything on first boot, with no wizard (follow-up: `journalctl -fu arrmada-premier-demarrage`). ⚠️ It holds passwords.

Allow 20 to 40 minutes the first time: the script installs everything, connects the services, then **tests itself** (appendix B) and shows the addresses, the `admin` username and the common password. **It can be rerun as often as you like**: it checks and fixes, and only restarts the apps where something changed (settings, page, new version): the others stay available. `ARRMADA_REDEMARRER=oui` restarts everything.

### 3.4 After installation (only once)

1. **Keep an address that never changes** (3.5).
2. **Set the directory (DNS) in the router**, if it allows (3.6): the whole house switches to normal mode.
3. **Create the family accounts** (4.8).
4. **Receive alerts**: install the ntfy app and subscribe to the topic shown on the Settings page, 🔔 Alerts section (5.5).
5. **Tailscale**: add the server as DNS in the Tailscale console (3.7).
6. **Close Invidious sign-ups** once the accounts are created: Settings page, *Family* section.

### 3.5 An address that never changes: fixed, or reserved in the router

A ship that changes moorings at every tide is never found again. The router lends the server an address, but may give it **another one** after a power cut or a router change. Yet the ship is also the home's **directory (DNS)**: the services, the router (3.6) and the TV apps would no longer find it. Two ways to drop anchor.

**Fixed address, set by ArrMada (recommended).** In the wizard or on the Settings page (📍 **Network** section), choose **Fixed**: ArrMada suggests an address on the same network, at the top of the range (…240), where routers almost never hand any out, and free at the time of choosing. You can type another; an address in use is refused. The new one answers as soon as the script ends, the old one stays active until the next reboot (neither the SSH session nor the open page is cut). If the DNS of the router or of devices already pointed at the old one, change it afterwards: so better choose the fixed address **in the wizard**. The setting is written where the system expects it (NetworkManager, netplan, `interfaces` or systemd-networkd), with a copy of the original files in `/etc/arrmada/reseau-avant/`; going back to **Given by the router** restores everything. As root: `arrmada-adresse etat`, `arrmada-adresse fixe 192.168.1.240`, `arrmada-adresse dhcp`. An address already fixed by hand is never touched.

**Or reserve the address in the router.** The server's welcome message (screen or SSH) shows its **IP address** and **MAC address**. Add them in the router (« static lease », « address reservation », table in 3.6), then type `ip-reservee` as root: the yellow warning turns into a green ✓.

**Safety net.** If the address changes anyway (nothing set, router replaced), the server notices on its own within 5 to 10 minutes and updates itself with the new one (`arrmada-adresse-veille`): Pi-hole, the service addresses and remote access follow. Devices that noted the old address as their DNS must be fixed by hand, though: hence the value of an address that never moves.

As long as the address comes from the router, the wizard and the Network section say so, with a **📌 Switch to a fixed address** button; **Got it, don't show again** silences it for good. If the address changes anyway, the welcome message shows it in red: rerun the script, it updates everything.

### 3.6 Settings for your router (Free, Orange, SFR, Bouygues)

Two router settings matter: **reserving the server's address** (3.5, unless fixed) and **giving the server as directory (DNS)** to every device, so the whole house is in normal mode (crew manual, 1).

Table: Main French providers' routers (November 2026)

| Router | Official help (menus change often) | Words to search | DNS editable? | TV in Jellyfin? |
|---|---|---|---|---|
| **Freebox** (Free) | [assistance.free.fr](https://assistance.free.fr/) | « baux statiques », « DNS » | **Yes** | **Yes** |
| **Livebox** (Orange) | [assistance.orange.fr](https://assistance.orange.fr/) | « adresse IP fixe », « bail DHCP statique » | No | No |
| **SFR box** | [assistance.sfr.fr](https://assistance.sfr.fr/) | « adresse IP fixe », « DHCP » | No | No |
| **Bbox** (Bouygues) | [assistance.bouyguestelecom.fr](https://www.assistance.bouyguestelecom.fr/) | « adresse IP fixe », « DHCP » | No | No |

**With a Freebox**, everything is planned: set the DNS to the server's address, in IPv4 **and** IPv6 (otherwise some devices bypass the server and the ads come back).

**With another router**, devices stay in **fallback mode** and everything works from the home page. To go further, two tinkerer's solutions:

- **set the DNS device by device** to `192.168.1.X`: Windows ([Microsoft help](https://support.microsoft.com/en-us/windows/essential-network-settings-and-tasks-in-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9)), Mac ([Apple help](https://support.apple.com/guide/mac-help/mh14127/mac)), iPhone (*Settings → Wi-Fi →* (i) *→ Configure DNS → Manual*); on Android, the phone's address must be fixed too. ⚠️ On a **laptop**, this setting follows it everywhere: away from home, no site would open any more until it's set back to « automatic ». When in doubt, fallback mode works very well;
- **add your own Wi-Fi router** behind the box: most let you choose the DNS they hand out.

### 3.7 Tailscale: the permanent key

Tailscale is the captain's secret passage: reach the server from anywhere, without opening anything on the Internet. Ordinary keys expire after 90 days; the **permanent key** never expires, serves for every server, and the server it lets in never disconnects.

**Creating it (once, ten minutes, in the console https://login.tailscale.com/admin)**:

1. **Access controls** → **JSON editor**: add these lines right after the first brace `{`, then **Save**:

```json
"tagOwners":     { "tag:arrmada": ["autogroup:admin"] },
"autoApprovers": { "routes": { "192.168.0.0/16": ["tag:arrmada"], "10.0.0.0/8": ["tag:arrmada"], "172.16.0.0/12": ["tag:arrmada"] } },
```

   then, in the `"ssh": [ … ]` block already there, add this rule (followed by a comma if others come after):

```json
{ "action": "accept", "src": ["autogroup:member"], "dst": ["tag:arrmada"], "users": ["root", "autogroup:nonroot"] }
```

2. **Settings** → **Trust credentials** → **Generate**: tick **Auth Keys** with write access, choose the `tag:arrmada` tag, generate.
3. Copy the secret (`tskey-client-…`, shown only once) into the **Settings** page, 🛰️ **Remote access** section, then **Apply**.

The server then appears with the `tag:arrmada` tag and « Expiry disabled ». All that's left is to give it as DNS in the console (*DNS → Nameservers → Custom*: its address, restricted to the `jollyrogerNN.home` domain); for a reinstalled server: delete the old machine of the same name. A lost key disconnects nobody: create a new one for the next installs.

**Sharing your storage with a second ArrMada.** What it is for: an ArrMada installed elsewhere (at a relative's home, on a rented server) stores its movies on the storage here, through Tailscale, instead of paying for online storage or buying a disk. With a single ArrMada, there is nothing to do. Both ships are linked to the same Tailscale account. Here: 🛰️ **Remote access** section, **Share this instance's storage**, with the IP address of the storage device, usually a NAS (disks fitted in the server are not shared; route approved automatically with the permanent key). On the NAS, a **separate folder** and an account that can write to it; on the other ship, this folder as **overflow folder** (4.11), then **🧪 Test**. Only the sharing ports (SMB, NFS v4, SFTP) get through, to the lent addresses only, from Tailscale. **One folder per ship**: two Radarrs filing the same movies would contradict each other; to see the other's movies, add them as a **collection** (read-only). Throughput is the router's upload: fibre is plenty, ADSL isn't.

## 4. Configuration and extra settings

**The simplest: the Settings page** (4.10), which reruns the script on its own. Each option has its help there; this chapter explains what needs more than a line. Names in `CAPITALS` are those of the script's **CONFIG** section and of `/etc/arrmada/reglages.conf`.

### 4.1 Network and access

Nothing to set as a rule: the script detects the network and picks the addresses. `SSO_DOMAIN` (default `<machine name>.home`) gives the end of the services' addresses; `ADMIN_PASSWORD`, if filled in, changes the `admin` password everywhere (5.4).

**Why two kinds of addresses?** The server announces itself on the network under its name, `jollyrogerNN.local`: it works everywhere with no setting, but with only one name per machine. So each service also has its own `.home` address (`jellyfin.jollyrogerNN.home`), which only the server's directory knows.

![On the left, the ship shouts its name on the quay: no setting, but only one name. On the right, the harbour directory gives each service's address: the device must consult it (DNS), and each service then has its own address.](ArrMada_Documentation_images/local-home-en.svg ".local or .home")

Table: .local and .home addresses

| | `jollyrogerNN.local` | `<service>.jollyrogerNN.home` |
|---|---|---|
| What it is | the **server** itself | **a service** aboard |
| Examples | the home page, `\\jollyrogerNN.local\Livres`, `ssh root@jollyrogerNN.local` | `http://jellyfin.jollyrogerNN.home` |
| Setting needed | **none** | the device must use the server as DNS |
| Single sign-on | no | **yes** |

When in doubt, `http://jollyrogerNN.local`: the home page takes care of the rest.

### 4.2 Per-device firewall — the `appareils` command

The server only opens its doors to **allowed** devices. Newcomers are sorted every minute by manufacturer: a phone or PC is allowed, a connected object (TV, plug, camera) only gets the directory, an unknown manufacturer is marked « À vérifier » (to check). To correct: the **Appareils** page (http://appareils.jollyrogerNN.home), one Allowed / Blocked button per device. Unknown devices are allowed in the meantime: a banner at the top recalls them, and **✅ They are all mine** confirms them in one click. Addresses and manufacturers stay hidden behind **🔎 Technical details**; devices away for over a week are tucked away, folded, at the bottom (💤), and those away for a month disappear from the list on their own (*Absent devices* setting, 📍 Network section: a week, a month, three months or never); if they come back, they are sorted like newcomers. Those blocked by hand stay blocked.

![The Appareils page: filters at the top, one Allowed / Blocked button per device. « À vérifier » = unknown manufacturer, to decide by hand.](ArrMada_Documentation_images/appareils.png "The Appareils page (per-device firewall)")

As root: `appareils` (the list), `appareils autoriser 192.168.1.50 "Living room PC"`, `appareils bloquer 192.168.1.60`.

### 4.3 Download quality and language

**Movies and shows**: in **French** (or the presets language, 4.7), in a quality that follows the **disk size** (4.5): light 720p on the smallest, 720p under 2 TB, up to 1080p beyond. The smaller the disk, the lighter the files, to keep **lots of movies**. Never 4K or camcorder copies.

Table: Quality settings (*Films et séries* section)

| Variable | Default | Effect |
|---|---|---|
| `QUALITY_ALLOW_1080P` | `auto` | `auto`: by disk size. `leger`: 720p HDLight or x265 (~1 to 2.5 GB per movie), DVD quality as a fallback. `false`: 720p (~1.5 to 4 GB). `true`: up to 1080p (~4 to 10 GB). `sd`: DVD quality (~1 GB) |
| `QUALITE_SECOURS_1080P` | `true` | Better a big file than no movie: 1080p is taken as a **last resort** when the chosen quality can't be found, then replaced once if it comes out |
| `TAILLE_FICHIERS` | `auto` | Maximum sizes in Radarr and Sonarr: in Mini (or light 720p), ~2.6 GB for a 2-hour movie and ~1 GB per episode; in Économe, ~4.2 GB per movie. `non`: original sizes (up to ~12 GB for a 720p). Expert mode |
| `PREFER_HEVC` | `true` | Prefers HEVC: 40% lighter at equal quality, played by all recent devices |
| `VF_ONLY` | `true` | French versions only (VFF preferred); never VOSTFR |
| `DEUX_LANGUES` | `auto` | At equal quality, prefers versions with two soundtracks: as soon as a member listens to the original version or another language (`auto`, 4.8), always (`true`) or never (`false`) |
| `SERIES_VO_SECOURS` | `true` | A show with no episode in French after 21 days (`SERIES_VO_JOURS`) switches to subtitled original (« ArrMada VO » profile); the French version replaces it on its own when it comes out |

![Radarr, Settings → Profiles: the « ArrMada VF » profile (720p; 1080p too if enabled, or as a last resort).](ArrMada_Documentation_images/radarr-profils.png "Radarr: the « ArrMada VF » quality profile")

**Music**: followed artists arrive in **CD quality** (FLAC, ~350 MB per album; MP3 in Mini), the others in **good-quality MP3** (~100 MB): `MUSIQUE_QUALITE_SUIVIS`, `MUSIQUE_QUALITE_AUTRES`.

### 4.4 Automatic movies and shows

**Hit movies** (TMDb's « popular » list, well rated and heavily voted) arrive on their own as soon as they're out on VOD or Blu-ray (`BLOCKBUSTERS_ENABLED`). Minimum votes and rating follow the disk size (4.5): 8,000 votes and 7.3/10 on the smallest, 1,000 and 5.5 on the largest, plus the « IMDb Popular » list from the Généreux tier (4 TB). When space runs short (clean-up threshold reached, or movies at their quota), the list pauses, and resumes on its own when space returns. A movie deleted by the clean-up never comes back.

**Hit shows** are **prepared but not enabled** (`SERIES_POPULAIRES`): a show quickly weighs 10 to 40 GB. Ticked, they make the ship look every morning for **new** shows (under 3 years) that are widely watched and well rated (rating 7.5, popularity 90), two a week at most, **first season only**: if the family gets hooked, they request the rest in Seerr.

They get a share of the disk, 20% by default (`SERIES_POPULAIRES_PLACE`), and their own clean-up every two hours: a show **nobody has started** after 30 days leaves; above the cap, the **least watched** leave, down to 90% of the cap. Never a show watched in the last 14 days, arrived less than a week ago, or **requested** (Seerr, added by hand). To keep one: remove its `serie-auto` tag in Sonarr. Status, as `user`: `python3 /srv/containers/scripts/series-menage.py etat`.

> You remain responsible for what you download: depending on the country, downloading protected works without permission is illegal.

### 4.5 Automatic disk clean-up

#### The disk size sets everything

The script measures the media disks and derives a **tier** from them, on *Automatic* by default (**🗄️ Storage** tab, **🥧 Disk quotas** section, *Storage by disk size*). That tier sets in one go the quality (4.3), the hit movies (4.4), the clean-up and quotas below, and also private-tracker sharing (*Sharing policy*, 4.13, same tiers). On a small disk, lighter files and hit movies **fewer but better rated**, to keep the widest possible choice; on a large one, fine pictures and many more titles. Any setting changed by hand wins; « reset to default » gives it back to the tier.

Table: Tiers by disk size

| Tier | Disks | Quality | Hit movies (votes, rating) | Clean-up (threshold, intensity) |
|---|---|---|---|---|
| Mini | under 450 GB | light 720p (~1.4 GB per movie), DVD as a fallback | 8,000 votes, 7.3/10 | 80%, firm |
| Économe (thrifty) | 450 GB to 2 TB | 720p | 5,000 votes, 7/10 | 85%, firm |
| Normal | 2 to 4 TB | up to 1080p | 3,000 votes, 6.5/10 | 85%, normal |
| Généreux (generous) | 4 to 8 TB | up to 1080p | 2,000 votes, 6/10, + IMDb Popular | 88%, gentle |
| Archive | 8 TB and more | up to 1080p | 1,000 votes, 5.5/10, + IMDb Popular | 90%, gentle |

« Shop » sizes: a disk sold as 4 TB (~3.9 TB once formatted) does count as 4 TB. **Mini** is meant for old laptops and small SSDs (120 to 450 GB), where a single movie quickly weighs 2% of the disk: wider margin, free catalogue capped at 10% of the disk, and neither big files nor mush: **light 720p** (HDLight or x265, HD in the space of a DVD), DVD quality only as a fallback, and followed artists' music in MP3 320 (three times smaller than FLAC, no difference on laptop speakers). A ship that fits in a backpack, but a ship all the same.

#### The clean-up

Every two hours, when the disk goes over the tier's **threshold**, the server makes room until it's back under the **target** (5 to 10 points lower), in this order: never-watched **turkeys** (badly rated movies), then movies **not watched for a long time**, then the **least watched**. If it stays full above 95%, an alert goes out (5.5). Very well rated movies get the **classique** tag in Radarr and are **never** deleted; you can set it by hand on a movie to keep (it also protects a show in Sonarr, an artist in Lidarr).

Table: Clean-up intensities (by tier, or set by hand)

| Intensity | Never-watched movies gone after | Turkeys: rating under | … after | Deletions at most per run | Never a movie younger than |
|---|---|---|---|---|---|
| Firm | 60 days | 6/10 | 14 days | 10 | 21 days |
| Normal | 90 days | 5.5/10 | 21 days | 5 | 30 days |
| Gentle | 240 days | 5/10 | 45 days | 3 | 60 days |

Each clean-up (space, never watched, turkeys) has its switch, **🧹 Disk clean-up** section. The clean-up only goes through Radarr, Sonarr and Lidarr: it only deletes **what they manage**, never a file placed alongside nor a NAS collection. Automatic shows have their own clean-up (4.4).

**Deleting really frees space.** A downloaded movie exists twice under the same name (hard link): in the library and in the downloads, from where it seeds. So the clean-up removes it **with its torrent**; as long as that torrent still has to seed (private tracker), it keeps the movie and moves on, since deleting it would free nothing.

**Orphan copies.** At each run, the ship looks for what occupies the downloads **without being in the library** (movie removed, import blocked, file no torrent holds any more). It first tries to **put it back in the library**, otherwise it removes it, never before the end of a mandatory seeding nor a copy in the archive reserve (4.13).

**Unreadable files.** Every movie, episode and track is read once, then again if it changes: a file that is empty, cut short or with a broken header two runs in a row is removed by its app, which looks for another version. The tally of both shows in the clean-up's **Now** box.

**Everything on the NAS** (4.11): the clean-up compares the media's space with the **space granted** to ArrMada on the NAS (the NAS also keeps the family's photos); with no space granted, it deletes nothing to make room.

> **See before deleting**: **🔍 Preview** button at the top of the 🧹 Disk clean-up section: the list of what would go, the space gained, and the fill level against the thresholds. **Run the clean-up** does it for real, after confirmation. **Trial mode** makes every automatic run a dry run.

#### Quotas: a share of the disk per kind

Each kind of media has **its quota**, set by a **slider** (**🥧 Disk quotas** section). The four sliders are **linked** (raising one takes space from the others), with the equivalent in GB and an **estimate of what fits** at the current quality (« ≈ 169 GB · ~120 movies »). **↺ Recommended values** restores the tier's. At the Normal tier, as % of the disk: movies 35%, shows 35% (a complete show quickly weighs 40 to 60 GB), music 13%, books 2%. The total always equals the tier's **clean-up threshold** (here 85%): on another tier, movies and shows share what's left; above the threshold is the margin. On a small disk, music and books keep a minimum (up to 20% and 4% of the disk); on a very large one, they're capped (1.5 TB and 150 GB). Advanced setting: quotas in GB, each on its own.

Quotas are **soft**: nothing is blocked while the disk has room. They come into play at two moments:

- **At 90% of its quota**, whatever isn't downloaded yet arrives in **reduced quality** (movies and shows in DVD quality, « ArrMada Économe » profile; music in MP3), until it drops back under 75%. Nothing already downloaded is replaced.
- **Disk above the threshold**, the clean-up first removes from the kinds **over their quota**: never-started **shows**, then seasons fully watched more than a month ago (never the current season); never-played **albums** that arrived over 90 days ago (never those of followed artists); **movies** by the rules above; **books** never (a thousand fit in 1 to 3 GB). What is removed is no longer monitored, so it doesn't come back on its own. Critical disk: movies go back to the usual clean-up, whatever their quota.

At the top of the section, a table shows each kind's space against its quota. As `user`: `python3 /srv/containers/scripts/quotas.py etat`.

**When space returns, everything restarts on its own**: normal quality, the hit-movie list (4.4), music discoveries, free torrents (4.13). Nothing stays switched off once the disk is back down.

### 4.6 Torrents: sharing and clean-up

A torrent doesn't just download: it also **shares** what it received. ArrMada follows the most common rule of courtesy: **download** through the VPN (the movie is filed in the library at once, without taking the space twice), **seed** until it has given back as much as it received (ratio 1) **or 7 days**, then **removal**. **Private trackers** have more generous rules (4.13).

**How many at once?** It depends on the line, measured every week: from 2 downloads under 30 Mb/s to 8 on fibre. **Stalled** torrents (no source, or finished and nobody wants them) don't count. A limit changed by hand in qBittorrent is then respected.

**Who goes first?** **Requested** movies and shows (Seerr, or added by hand) start right away; **automatic** downloads (hit movies and shows, discoveries, Bindery books) queue at the back. By hand: right-click → *Queue priority → Move to top*. Torrents added by hand in qBittorrent are never removed automatically.

### 4.7 Music, profiles, miscellaneous

Table: Music, profile and miscellaneous settings

| Variable | Default | Effect |
|---|---|---|
| `LIDARR_ARTISTS` | *(empty)* | Followed artists, complete discography (separated by `\|`) |
| `BINDERY_AUTEURS` | 14 authors (crew manual, 7) | Followed authors: the whole works of contemporaries, works with at least 40 editions for the great classics. An author removed in Bindery isn't put back |
| `DECOUVERTES`, `DECOUVERTES_PAR_SEMAINE` | `true`, `2` | Artists discovered per person per week (crew manual, 6) |
| `AUDIOMUSE` | `auto` | Sound analysis of the music: installed with AVX2, 4 cores and 12 GB of memory |
| `FILMS_PAR_GENRE` | `true` | Movies filed by genre, under their French title (`films/Animation/Coco (2017)/`). Animation, Documentaries, Horror, Science fiction, Western or War win; otherwise TMDb's first genre. A filed movie no longer moves (troubleshooting, 6) |
| `NAVIDROME_RADIOS`, `INVIDIOUS_CHANNELS` | 13 radios, 8 channels | Radios (`Name\|stream\|site\|logo`) and followed YouTube channels |
| `LANGUE` | `fr` | Language of movies, shows and apps (below) |
| `PLEX`, `AIRSONIC` | `non` | Reinforcement players (below) |
| `TV_FREEBOX`, `TV_INTERNET` | `auto` | Live TV in Jellyfin: through the Freebox if detected, otherwise over the Internet (below) |
| `BOUTON_ACCUEIL` | `true` | « Back to home » tab at the edge of the apps' pages (crew manual, 2), and « ArrMada home » link in Jellyfin's menu |
| `HOMER_LOGO` | `anime` | Home page logo: `anime`, `fixe`, or `anime-svg` (sharper, but heavy on an old PC or a TV) |
| `JELLYFIN_PROFILES`, `FAMILLE_MEMBRES` | `famille`, `Profil1:adulte … Profil4:enfant` | Password-free Jellyfin profiles; personal accounts (4.8; levels: adulte, grand_ado, ado, enfant, petit; optional avatar third, a gallery drawing: `Lea:enfant:licorne`) |
| `ALERTES_NTFY` | empty | Alerts on phones (5.5) |
| `CAPITAINE_EMAIL`, `SMTP_*` | empty | Captain's e-mail: « Forgot password? » also goes out by e-mail (5.4). Server found from the address |
| `AUTO_DOWNLOAD` | `true` | Automatic downloads (hit movies and shows, discographies, discoveries, authors). `false` = only what is requested |
| `CATALOGUE_LIBRE` | `true` | Free works every night (below) |
| `TELECHARGEMENTS` | `false` | Downloads of protected works (requires your own VPN subscription): VPN, qBittorrent, Prowlarr, Radarr, Sonarr, Lidarr, Bindery, Seerr, Bazarr. `false`: none of that (their data stays on the disk) |
| `DEMO_MODE` | `true` | Free demo works (~1.7 GB). Outside the demo, ArrMada provides no works: you choose what comes aboard, and are responsible for it (« The pirates' code ») |
| `LIGHT_MODE` | `auto` | **Light version** for PCs with less than ~5.5 GB of memory: no Authentik, Deck, Invidious or Uptime Kuma, Byparr instead of FlareSolverr. Nothing to do with « light 720p » quality (4.5) |
| `JELLYFIN_TRANSCODE_RAM` | `auto` | Films converted on the fly by Jellyfin: chunks kept in RAM rather than on the disk (size by memory: 1 GB from 6 to 12 GB, then 2, 4 and 8 GB beyond; none under 6 GB); `false`: on the disk |
| `DEBIT_PRIORITE` | `auto` | On a small connection, torrents give way at peak hours and catch up at night |
| `SOURDS_MALENTENDANTS` | `false` | Subtitles on every movie and episode (Bazarr), adapted ones when they exist; preset opensubtitles.com account (`OPENSUBTITLES_*`). Who sees them by default: member by member in 👥 Crew (4.8), otherwise `SOURDS_PROFILS_JELLYFIN` (empty = everyone) |
| `WHISPER` | `auto` | Subtitles written by the server as a last resort (below) |

**Set once, then yours.** Without a variable: Radarr names movies in French (`Title (year) - Bluray-1080p.mkv`), Sonarr files `Show (year)/Saison 01/…`, Lidarr one folder per album with its cover (without touching the files, which would damage the torrent), and Jellyfin plays the audio track of the language when there is one, otherwise the original. A choice made later in the app is kept.

**The free catalogue** (every night, 2:40 am): public-domain movies, best known first (WikiFlix: Wikidata, Wikimedia Commons, Internet Archive) in the « Films libres » library, Creative Commons albums in `musique/Libre`, Project Gutenberg classics in Calibre-Web. Never beyond 100 GB (`CATALOGUE_LIBRE_GO`) nor 10% of a Mini disk, nor the clean-up threshold minus 10 points: it never causes a family movie to be deleted. One box per kind (`CATALOGUE_FILMS`, `_MUSIQUE`, `_LIVRES`): unticked, what it added is **removed**. As `user`: `catalogue-libre.py etat`, or `retirer [films] [musique] [livres]`.

#### Whisper: the server that lends an ear

Some movies have **no subtitles**, anywhere. In deaf and hard-of-hearing mode, Bazarr then has **Whisper** (speech recognition) listen to the dialogue and write the subtitle itself, on the machine: the sound never leaves the house, only the model is downloaded once (0.5 to 1.5 GB). **Last resort** only, when no site has anything; in the **language of the dialogue** (it only translates into English), words only, no described sounds. **Slow**: roughly the movie's length on 4 recent cores, much more on an old PC, but throttled so a movie being watched doesn't stutter. Installed (`auto`) on a full version with AVX2, 4 cores and 12 GB (16 with AudioMuse); otherwise the summary says why. Model (`WHISPER_MODELE`, Expert): `medium` with 8 cores and 16 GB, otherwise `small`.

#### Language of movies, shows and apps: the crew's flag

By default, everything is set for a French-speaking home. `LANGUE` (Modes section, or the wizard's first question) switches the presets to `en`, `de`, `es`, `it` or `pt-BR`.

Table: What LANGUE changes

| Area | `fr` *(default)* | `de`, `es`, `it`, `pt-BR` | `en` |
|---|---|---|---|
| Movies and shows | « ArrMada VF » profile: French version preferred (or required, `VF_ONLY`), subtitled original as a fallback for shows | « ArrMada DE » profile (ES, IT, BR): dubbed version spotted by name (`GERMAN`, `CASTELLANO`, `ITA`, `DUBLADO`…), subtitled original as a fallback for shows. No `MULTi` (almost always French + English) | « ArrMada » profile: quality only |
| Playback, subtitles | French | in the language | English |
| Interfaces | Jellyfin, Seerr, Radarr, Calibre-Web, qBittorrent… in the language | same, plus Sonarr and Prowlarr | English |
| Starting selection | French-speaking radios, TV channels, authors and classics | the country's radios and TV channels (Deutschlandfunk, Cadena SER, Rai, Antena 1…), authors and YouTube channels from the English selection | BBC, NPR, KEXP…, English selection |
| Search sites | French and English public sites, French private trackers | English and the language's public sites, the language's private trackers | English public sites |
| Accounts, weather | « famille », `Profil1`…, Paris | `Familie`, `familia`… | « family », weather to choose |

Sites in other languages are added separately: *Public sites in the other languages too* and, in Expert mode, *Private trackers in the other languages too* (4.13). The **country** (Seerr regions, TV channels) is deduced from the time zone: Belgium, Switzerland, Quebec, Austria, Mexico, Portugal… The Deck, the wizard and the Settings and Devices pages speak six languages (French, English, German, Spanish, Italian, Brazilian Portuguese): the browser's at first, then the one picked at the top of the page; the classic home page follows the browser (French, otherwise English); the script's log stays in French. **Choose at install time**: changing later applies to what arrives afterwards; what is already there keeps its language.

#### Live TV over the Internet: the lookout without a Freebox

Without a Freebox, Jellyfin still gets the country's **main free channels** (the equivalent of free-to-air TV), with logo and schedule: France, Belgium, Switzerland, Luxembourg, Quebec, Canada, Germany, Austria, Spain, Italy, Brazil, Portugal, Ireland, United States, Australia, New Zealand. The list is made by hand: never a pay channel. Streams come from the public **iptv-org** census, tried every morning; the channels' own streams (Arte, France 24, ARD, RTVE, Rai…) first. TF1, France 2 or M6 have no open official stream: they only come through **third-party rebroadcasts**, less stable and not authorised by the channels (`TV_INTERNET_TIERS`, Expert; without them, France keeps 6 to 9 channels). With a Freebox, its TV stays the best; `TV_INTERNET=true` adds the Internet channels alongside.

**🦻 Subtitled channels (with a Freebox).** In *deaf and hard-of-hearing mode*, or as soon as one member has subtitles « Always shown », every channel that has subtitles exists twice in Jellyfin: the normal one, and « France 2 **sous-titrée** » (number + 100, *TNT sous-titrée* group). These are the teletext subtitles, « deaf and hard of hearing » page first, with their colours (white: the speaker is visible; yellow: off screen; red: sounds; magenta: music; cyan: thoughts; green: foreign language). The relay burns them into the picture, because Jellyfin keeps no subtitle track in live TV: it works on every device, for a little computing while watching (graphics card if it can, otherwise less than one core, in 720p). Box ticked for a member later on: run the script again (**Apply**). Channels received over the Internet have no subtitled version.

#### Plex and Airsonic: privateers as reinforcements

Jellyfin and Navidrome remain the **recommended** players: free, no online account, configured down to the last detail. For a family used to other apps, **Plex** (movies, shows) and **Airsonic-Advanced** (music) can come aboard (Family section, or the wizard): `complement` adds their card on the home page, `remplace` puts it in place of Jellyfin (or Navidrome), which moves to the Administration page. **Replacing doesn't mean putting ashore**: Jellyfin and Navidrome stay installed, because Seerr, the clean-up, TV, discoveries and tests rely on them. Both players read the same files, copying nothing. Neither in the light version. Going back to `non` removes the container; its data stays in `/srv/containers/plex` or `airsonic`.

**Plex, the privateer with letters of marque**: free but proprietary. It requires a **plex.tv account** for everyone (Plex > Settings > Users > Manage Home); hardware acceleration and playback away from home need Plex Pass. Its Internet access stays **closed** (7), and it isn't behind single sign-on. First visit **from home**: **http://plex.jollyrogerNN.home/web**, sign in, « claim » the server (or a code from https://plex.tv/claim then `arrmada-plex lier claim-XXXX`, root). `arrmada-plex` then creates the Movies, Shows and Films libres libraries, and the NAS folders already mounted. Status: `arrmada-plex etat`.

**Airsonic, the old sea dog**: free, more classic interface, podcasts, the same « Subsonic » apps, but heavier (Java, ~400 MB). `admin` account with the common password (the original `admin`/`admin` is deleted), and one account per family member, like Navidrome. Discoveries, lyrics, radios and mixes remain Navidrome's preserve.

### 4.8 Family accounts

A single account for the whole family means war over « Continue watching ». So the script **prepares** a personal account per member, in Jellyfin (movies) and Navidrome (music). They stay **hidden** until the parents have switched them on: nothing to decide before installation.

Table: Accounts prepared by the script

| Account | Intended for | Recommended age limit |
|---|---|---|
| Profil1 | an adult | none |
| Profil2 | an adult | none |
| Profil3 | a teenager | « 12+ » |
| Profil4 | a child | « all audiences » to « 10+ » |

**The 👥 Crew window (Settings page, Family section, « 👥 Manage the crew » button).** It shows everyone: active members, prepared profiles waiting for their sailor, and the deactivated ones. A five-step assistant (who, their avatar, how old, password, check) does it all in one go, without leaving the page:

- **➕ New member**, or **Activate** a prepared profile: first name (the user name suggests itself, `helen-smith`), adult, teen or child, then a password. The assistant makes up an easy-to-dictate one (`Anchor-Seagull-42`) if you're short of ideas. At the end it shows the user name and password, with **Copy**: now is the time to write them down, they won't be shown again.
- **🖼️ The avatar**, the profile's face in Jellyfin (on the TV too) and in The Deck: a drawing from the gallery, sorted by category (animals, sea and pirates, fantasy, space and robots, sports, treats, nature, music and hobbies, funny faces, jobs: 136 in all), or an imported photo, cropped to a square (drag to place, slider to zoom). With no choice, a drawing is picked at random, always the same for a name. Everyone can then change their own in The Deck (**My preferences → My avatar**), or in Jellyfin. The avatar follows in Authentik (sign-in page, « My account »; Gravatar is no longer used, it sent a fingerprint of the e-mail to the Internet) and, if Airsonic is installed, on the family accounts it created (unless their password was changed there): copied within 10 minutes. Navidrome and Plex show no avatar (Navidrome only knows Gravatar, Plex the plex.tv account's): the gallery says so.
- **One user name and one password everywhere**: the sign-in page (Authentik), movies (Jellyfin) and music (Navidrome).
- **🌍 Languages** (*Languages* step), for this member only:
  - **the soundtrack** played by default: the ship's language, the **original version** (the language each movie was shot in) or a given language. If the movie doesn't have it, it plays the one it has;
  - **subtitles**: only when needed (when the audio is in another language), always or never, and their language. A language other than the ship's is fetched right away as well by Bazarr, if installed (4.3, 4.7);
  - **two soundtracks in the files**: as soon as a member listens to the original version or another language, Radarr and Sonarr at once prefer, at equal quality, versions with two soundtracks (« MULTi », « DUAL »…) and those announcing their language (`DEUX_LANGUES`, 4.3). The ship's language always comes first, and what is already here is not taken again: to change an old movie, search for it by hand in Radarr.
- **🦻 Always shown**, at the same step: for a deaf or hard-of-hearing member, their movies open with subtitles; the rest of the family is not affected. With the *deaf and hard-of-hearing mode* (Subtitles section), a subtitle is also fetched for every movie; if it is off, the assistant offers to turn it on at the end (then **Apply**).
- **Age does the rest**, in five levels, matched to the age ratings of the ship's country (from its language and time zone: a ship in German follows the FSK, in English the US MPA, or the BBFC with the London or Dublin time zone). Each level sees movies and shows up to its rating, and moves up at the age where the country opens the next rating; adults see everything. The pages show each level's badge, in the country's colours (a drawing, not the official logo):

  Table: Crew age levels by country

  | Country (ratings) | 🧸 Little one | 🧒 Child | 🧑‍🎓 Teen | 🎧 Older teen |
  |---|---|---|---|---|
  | France (Arcom, CNC) | « TP », under 10 | « -10 », 10 to 11 | « -12 », 12 to 15 | « -16 », 16 to 17 |
  | Germany (FSK) | « FSK 0 », under 6 | « FSK 6 », 6 to 11 | « FSK 12 », 12 to 15 | « FSK 16 », 16 to 17 |
  | Spain (ICAA) | « TP », under 7 | « 7 », 7 to 11 | « 12 », 12 to 15 | « 16 », 16 to 17 |
  | Italy (MiC, 2021) | « T », under 6 | « 6+ », 6 to 13 | « 14+ », 14 to 17 | — (no 16 tier) |
  | Brazil (ClassInd) | « L », under 10 | « 10 », 10 to 11 | « 12 », 12 to 15 | « 16 », 16 to 17 |
  | United States (MPA) | « G », under 10 | « PG », 10 to 12 | « PG-13 », 13 to 16 | « R », 17 |
  | United Kingdom, Ireland (BBFC) | « U », under 8 | « PG », 8 to 11 | « 12 », 12 to 14 | « 15 », 15 to 17 |

  Italy has no 16 rating: there is no « Older teen » level, a 14-year-old sees « 14+ » until 18. In Brazil the « 14 » rating is not used: teens stay at « 12 » until 16 (to open « 14 », pick the level by hand, with no year of birth). Other countries follow the ratings of their language (Belgium, French-speaking Switzerland and Canada: the French ones). Little ones and children see nothing without a rating, and their movie profile has no password: they click their card, like the grown-ups.

- **The year of birth (optional)** picks the level on its own, then moves it along: every night, whoever has reached the age goes up a level (age reached during the year) and the captain is told. Without a year, the chosen level stays as it is.
- **⏱️ Screen time**, at the same step: movies and shows per day (30 min to 4 h, or no limit), counted only while playing, from 4 am to 4 am. Once used up, your choice: **let the current movie or episode finish** (the next one does not start), or **stop right away**, with a message on screen. Playback comes back the next morning. On the member's card: today's time, and **➕ 30 min** for a special evening. Music and books are not counted.
- **Edit** (first name, user name, age) and **Password** for active members. **Deactivate** blocks the account without deleting anything (their « Continue watching » waits for them); **Reactivate** reopens it with a new password; **Delete**, only once deactivated, removes all three accounts for good.

Passwords only go through a file that root alone can read, deleted as soon as it's read: they stay nowhere, not even in the logs.

**By hand, without the window (version 1.10 and earlier).** Sign in to Jellyfin with the `admin` account (*Manual login*), then *Dashboard → Users →* the account:

1. **Rename it** (*Profile* tab): « Helen » is warmer than « Profil1 ».
2. **A password for the adults** (*Password* tab): a 4-digit code is enough. Without it, anyone can click an adult's card.
3. **An age limit for the children** (*Parental control* tab): the maximum rating, and tick *Block items with no rating information* for movies and shows.
4. **Switch it on** (*Profile* tab): untick *Disable this user*, then *Save*. Its card shows up straight away.

The shared **« famille »** profile (« family » on an English-language install) always stays without a password or limit: if the children use it alone, give it an age limit too. In Navidrome, nothing to do: everyone signs in with their account name in lower case, as user name and as password (`profil1`…). It's the original name: renaming the account in Jellyfin doesn't change it in Navidrome.

The script never touches an account again once it is created: renaming it or setting it up breaks nothing. For more or fewer accounts, change `FAMILLE_MEMBRES`, then run the script again. One exception, a prepared profile's avatar: the drawing chosen for it (🎲 button of the first-run assistant or of the Settings page) is set, and set again if another one is picked; with no choice, a drawing is picked from its name (profiles that still had the ArrMada logo get one too).

### 4.9 Changing flags: renaming the machine

Every address comes from the machine's name. At installation (USB stick, virtual machine, Proxmox, or Debian left as `debian`), the ship gets a name from the fleet drawn at random, in the chosen language: Captain Harlock flies the Arcadia, his French version the Atlantis. The wizard shows it on its very first page, with 🎲 to draw another one; you can also pick a ship from the list, or type any other name (lowercase letters, digits, dashes).

Table: The fleet's ships

| Name (French) | Name (other languages) | Whose ship |
|---|---|---|
| `jollyroger` | `jollyroger` | Peter Pan: Captain Hook's ship |
| `blackpearl` | `blackpearl` | Pirates of the Caribbean: Jack Sparrow |
| `hollandaisvolant` | `flyingdutchman` | Pirates of the Caribbean: Davy Jones |
| `queenannesrevenge` | `queenannesrevenge` | Blackbeard's real ship (1717), also in Pirates of the Caribbean |
| `executor` | `executor` | Star Wars: Darth Vader, Super Star Destroyer |
| `devastator` | `devastator` | Star Wars: Darth Vader, Star Destroyer |
| `atlantis` | `arcadia` | Captain Harlock (Albator in French) |
| `belem` | `belem` | French three-master from 1896, still sailing |
| `hermione` | `hermione` | Lafayette's frigate, a sailing replica |

The **number is optional**: `blackpearl02` for a second ship with the same name (at the grandparents'), shown as "Black Pearl 02". Two spellings: the **displayed name** takes capitals and spaces ("Black Pearl 02"); the **machine name** (hostname) is lowercase, without spaces or accents (`blackpearl02`), because it is used in the addresses. In the wizard and the Settings page, each ship has a small icon of its theme: pirate flag, Peter Pan's hat, Darth Vader's starship, Captain Harlock, or a three-master for ships that really existed.

To rename a ship already installed: **Settings** page, **Network** section, **The ship's name**, then « Apply ». Or, in a terminal:

```
hostnamectl set-hostname blackpearl02
bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh
```

The script updates everything on its own. Left to do on the crew's side: update the browsers' **bookmarks** and the server's address in the **music apps**, and **sign in again** once. In the Tailscale console, delete the old machine if it is still there.

### 4.10 Online settings: the captain's bridge

The **Settings** page (« Réglages », http://reglages.jollyrogerNN.home, or the cards of the **Administration** menu) gathers the server's options, without opening the script.

**Two display modes, at the top of the page.** **✨ Automatic** (default) only shows everyday choices; the **advanced settings** (clean-up thresholds, line shares, minimum VPN speed…) are chosen by the script according to the machine and the connection, and their value shows **in grey under the option** (« Set by the script: after 90 days »). **🛠️ Expert** shows everything, with an « advanced » label. An advanced setting changed by hand stays applied in Automatic mode, and **set everything back to automatic** hands control back to the script. Not to be confused with the `auto` value of some settings (`WHISPER`, `LIGHT_MODE`, `TV_INTERNET`…): it means « depending on the machine », whatever the display mode.

The small list at the top right switches the page to English; the server's own messages stay in French.

![The Settings page in Automatic mode, « Films et séries » (movies and shows) section: the list of sections on the left, one icon per setting and, in grey under the options, the values the ship sets by itself.](ArrMada_Documentation_images/reglages.png "The Settings page")

**Four views, four tabs**, each with its card on the Administration page:

- **⚙️ Settings**: Modes (downloads, free works, light version, demo), Family, Movies and shows, Music, Books, Subtitles, Internet connection, Network (3.5), Remote access (3.7), VPN (4.12);
- **🩺 Health** (*Ship's health* card): a dashboard — a green, orange or red banner sums up the last health check, failing points come first with a remedy, a **⚙️ Settings** button that opens the right section for each point and a **🔧 Repair** button when possible (5.5) — and, for « no alerts set up », a **🔕 Ignore** button (30 minutes, a day, one or two weeks, a month, or for good: a captain who likes living dangerously is free to; **🔔 Report again** brings it back), then four big tiles anyone can read (📺 the apps, 🌐 Internet & VPN, 💾 disks, 🖥️ the server), each the colour of its worst item, and under **🔍 Details** the sixteen items one by one (with a gauge for space and the muted warnings); the **⛵ ArrMada** panel (version, what's new, **⬆️ Update now**, automatic update); new versions awaiting your approval and their **⬆️ Install** button; the **🧰 on-demand actions** (*Back up now* 5.3, *Change VPN server* 4.12, *Run the tests*, *Export settings* 3.3); the Alerts (5.5) and Maintenance (5.2) sections; **🔌 Shut down** and **Restart** (to switch back on: a short press on the power button; the BIOS option « Restore on AC power loss » switches it back on by itself after a power cut);
- **🗄️ Storage**: each disk's space, **⏏️ Eject** for USB disks, and the Quotas, Clean-up (4.5), More space and NAS (4.11) sections;
- **🔁 Peer-to-Peer**: Search sites, Private trackers, Sharing and ratio (4.13).

**How to use it.** On a large screen, the sections are in the menu on the left and only one is shown at a time; on a phone, they unfold one below the other. Open a section, change, then **Apply**: the page reruns the script and shows progress (a few minutes). Services are only interrupted if the change affects them (VPN, accounts, apps added or removed): avoid the family movie night then. Options that don't apply stay hidden; a changed value is marked **changed here**, which **reset to default** clears. **↺ Defaults for this section**, at the bottom of each, and **↺ Reset everything to default**, at the very bottom, first show what will change; language, network, storage and passwords are never reset: you don't saw off the branch you're sitting on.

**No more need to open the script.** All that stays there are the settings whose mistake would cut access to the page (machine name, folders, network, admin password) and the preset lists of radios and channels. The page only asks: a root program rechecks every request and refuses anything out of bounds.

### 4.11 Storage and shares: the loading dock and the home port

Three ways to add space or media (**🗄️ More space** and **📚 NAS** sections): a **USB disk**; a **NAS**; the ship's **network folders**. A NAS can serve in **two very different ways**, not to be confused:

Table: The two uses of a NAS

| | NAS collection (the strongbox) | NAS overflow (the cargo hold) |
|---|---|---|
| Setting | `NAS_FILMS`, `NAS_SERIES`, `NAS_MUSIQUE`, `NAS_LIVRES` | `STOCKAGE_NAS` (and *Everything on the NAS*) |
| The server can | only read | read, file and delete |
| Adds space? | no | **yes** |
| Folder to give | your collection's | a **dedicated**, empty folder |

#### More space without changing disks: extra holds

Disk full? Add an **extra disk**: ArrMada merges it with the server's disk into one big hold, and the apps only see **a single folder**, bigger.

![Three disks, one hold: new files first fill disk no. 1 up to its margin, then no. 2, then no. 3. The apps only see a single folder.](ArrMada_Documentation_images/cale-reunie-en.svg "The merged hold")

**Adding a USB disk**: on any computer, create an **`ArrMada`** folder at its root (its pass: a disk without it, a guest's stick, is **never** touched), then plug it into the server; the *Disks* card shows it within seconds. Hard disk or SSD only: **USB sticks are refused** (they wear out fast, and one day end up in a guest's pocket with half the movies). Formats: **ext4** (recommended), exFAT or NTFS, not FAT32. Movies already on it? File them beforehand in `ArrMada/films`, `ArrMada/series`, `ArrMada/musique`.

> ⚠️ **Two golden rules**: always **⏏️ Eject** before unplugging; never reorganise the `ArrMada` folder from another computer (the apps would lose track of the files). Unplugged, the disk is simply absent: its movies come back when it's plugged in again.

**Other internal disks** (120 GB and more) are taken at each script run: an **empty** disk is prepared (ext4) and added; an empty partition, or one carrying an `ArrMada` folder, is added without being wiped; a disk that **holds something else** or carries the system is **never** wiped: the health check gives the command `arrmada-stockage initialiser /dev/sdX`, which shows the content and asks you to type `EFFACER-sdX`. To ignore them: *Other internal disks* (Expert).

**An overflow folder on a NAS** works the same: a **dedicated, empty** folder (`//nas.local/share/ArrMada`) and a NAS account that can write to it (**📚 NAS** section; *another account* in Expert mode; not needed with NFS). The server files and deletes there as on its own disks: never your collection's folder. An account that can't write is flagged (« ⛔ écriture refusée », write refused).

**Which fills first?** The server's disk, then the added disks in order of arrival, then the NAS, each keeping a 30 GB margin (adjustable). As root: `arrmada-stockage` (status), `… ejecter NAME`, `… adopter /dev/sdX1`, `… oublier NAME` (a disk that won't come back).

#### The « Livres », « Bibliothèque » and « Musique » network folders

In **Livres**, drop books from a computer: they join the library on their own (crew manual, 7). **Bibliothèque** shows all the ship's books, read-only (`admin` and the common password). **Musique** shows all the music, read-only, with the `famille` / `famille` account, used by the **ArrMada-Musique** file for VLC on the **📲 Install on this device** page. Nothing else is shared; `PARTAGE_LIVRES=false` and `PARTAGE_MUSIQUE=false` stop them.

#### The NAS collection, read-only

Years of movies, music or books on a NAS? ArrMada **shows them in its apps without ever changing them**: movies and shows in Jellyfin, music in Navidrome, books **copied** into Calibre-Web (a thousand in about four hours). Addresses: SMB (`\\NAS\share` is written `//NAS/share`), NFS (`nas:/path`) or SFTP (`sftp://nas/path`), with `NAS_UTILISATEUR` and `NAS_MOT_DE_PASSE`. Nothing is written to the NAS, the clean-up never touches it; with the NAS off, its media vanish from the apps and come back with it. The flip side: **Radarr and Sonarr ignore the collection**, and a NAS movie that becomes a « hit movie » (4.4) may be downloaded a second time; the clean-up will only remove the server's copy.

#### The spyglass: finding shares and testing an access

**NAS** section: **🔎 Find network shares** finds within ten seconds the NAS, routers and computers sharing over SMB or NFS, each with its **Use for…** list (movies, shows, music, books, overflow folder). **🧪 Test**, next to each folder, tries the access **before** applying (and writing for the overflow, with a test folder deleted at once), and says **where it's stuck**, with what to do: unknown name (use the IP), silent NAS, sharing not enabled, username or password refused (the NAS never says which), unknown account let in as guest, folder rights, typo in the path (the test lists the visible shares), address refused over NFS, SMB1 only, write refused, NFS NAS saving everything under another account (writing is tried as the apps do). **Rights to give**: read on the collection folders; read, write and delete on the overflow folder. SMB: an account, or guest if the NAS allows it; SFTP: always an account; NFS: no account, but the server's address allowed, and for the overflow a share **without mapping** (Synology: Squash = « No mapping »; TrueNAS: empty Mapall) and a folder open for writing. With the NAS off, the overflow folder leaves the storage and comes back on its own; the collection stays in Jellyfin. As root: `arrmada-nas-sonde chercher`, `arrmada-nas-sonde tester //nas/video/Films [appoint]`, `arrmada-nas etat`.

#### Everything on the NAS: the ship only keeps the helm

A roomy NAS, a server with a small disk? Give the overflow folder, then tick **Everything on the NAS**: movies, shows, music and YouTube videos move there; the server only keeps the configuration and apps, the **books** (the Calibre database copes badly with a network share) and **downloads in progress** (allow 100 to 200 GB free; the finished movie is copied to the NAS, the server's copy goes at the end of seeding, 4.6).

- What is already on the server **moves on its own** in the background, interrupting nothing (an hour for 300 to 400 GB wired), and resumes where it left off if interrupted (`journalctl -fu arrmada-stockage-migration`, root).
- The clean-up follows the **space granted** to ArrMada (4.5).
- **Going back**: untick; the media stay on the NAS. **Never** empty the NAS overflow address while media are on it.

**No mischief in the neighbouring holds.** The overflow folder must be empty (or only hold `films`, `series`, `musique`) on first use, otherwise it's refused (« ⛔ pas un dossier dédié », not a dedicated folder); the apps only see it, the collection is mounted separately, read-only. Safest: an `arrmada` account that writes **only** to the overflow folder and only reads the collection (Synology: *Control Panel → User → Create*, then the shared folder's *Permissions*; QNAP: *Users → Create*, then *Shared folder permissions*).

#### The « Telechargements » folder: games and the rest

What the library does not show (games, software, courses…) is in the **Telechargements** network folder (`\\jollyrogerNN.local\Telechargements` on Windows, `smb://jollyrogerNN.local/Telechargements` elsewhere), read only, with the admin account. The address is shown on the Settings page, in the sharing section. Copy, do not move: the files stay seeded. To find your way, open **_Rangé** (**_Sorted** outside French): the same files by category (Movies, Shows, Music, Books, Games, Software…), as shortcuts that take no space, refreshed every 15 minutes.

#### The « Arrivages » folder: a collection comes aboard in three clicks

Movies or shows on an old disk, a computer, a USB stick? With downloads on, the ship opens an **Arrivages** network folder (`\\jollyrogerNN.local\Arrivages` on Windows, `smb://jollyrogerNN.local/Arrivages` on a Mac, admin account), with two subfolders: **Films** and **Series**.

1. **Copy** the movies into `Films` (one file or one folder per movie), the shows into `Series` (one folder per show, episodes inside).
2. Settings page, **🎬 Movies and TV shows** section, **Bring in your collection** → **🔍 Analyse**: each title is recognised, with its most likely entry and the other possible ones. Titles **to check** (name too short, year missing or not matching) come first: pick the right entry, or **Leave it in « Arrivages »**. A movie already in the library is left aside by default; a show already there gets the episodes it is missing.
3. **📥 Bring in**: the entries are added to Radarr and Sonarr with the **classique** tag (protected from the clean-up), **without downloading anything**; the files leave « Arrivages », get tidy names, then are filed by genre within a quarter of an hour.

Whatever Radarr or Sonarr refuse (unreadable file, an equally good copy already there) stays in « Arrivages », untouched, with the reason under the list. An unreadable name? Rename it `Title (year)`, then analyse again.

#### Take over an existing installation: moving house without boxes

An old Radarr, Sonarr, Lidarr or Jellyfin was already running on another machine? Settings page, **🎬 Movies and TV shows** section, **Take over an existing installation**: for each one, its **address** (`http://192.168.1.20:7878`) and its **API key** (hover the field to see where to find it; leave empty what you didn't have).

1. **🔌 Test**: each app answers « ✅ version, number of titles » or says why it sulks (address unreachable, key refused).
2. **🧳 Take over**: the **followed** movies, shows and artists enter the ship's Radarr, Sonarr and Lidarr (what is already there is left as is), **without downloading anything**, unless the **Fetch the missing followed titles right away** box is ticked (mind the disk space).
3. On the Jellyfin side, accounts are matched **by name** (accents and case ignored) and everyone gets their **« watched »** back. An account with no twin? Create it in the Crew, then run again. A title watched but not here yet? Its « watched » waits, and lands by itself (checked every hour) when the file arrives.

Nothing is deleted or changed on the old machine; the keys are not kept. The files themselves come through **Arrivages**, just above. Requests from the old Seerr are not taken over: what they got is already in the followed lists.

#### Bringing your collection into the hold (writable NAS)

A collection can also be **renamed, filed by genre and handed to Radarr and Sonarr**, once and for all: from strongbox, it becomes part of the cargo hold.

> ⚠️ **Before casting off**: a **backup** first (the old names are lost); the **classique** tag (step 3) to protect it from the clean-up; **music** stays read-only (Lidarr recognises an existing collection badly).

1. **Open an empty `ArrMada` overflow folder** **on the same share as the collection** (`//nas.local/video/ArrMada` for `//nas.local/video/Films`); wait for it to appear on the *Disks* card.
2. **Move the collection there from the NAS itself** (instant): `ArrMada/films`, `ArrMada/series`, each movie in its own `Title (year)` folder. Empty `NAS_FILMS` and `NAS_SERIES`.
3. **Radarr**: *Movies → Import → /data/films*, check doubtful titles (remakes, short titles), « ArrMada » profile, **classique** tag, without the genre folders. *Import*.
4. **Sonarr**: *Series → Library Import → /data/series*, same check.
5. **Rename**: *Movie Editor* (or *Series Editor*) → *Select All* → *Organize*, which shows each new name first.

Within a quarter of an hour, the movies are filed by genre; Jellyfin finds them by their TMDb ID, what has been watched stays watched (check a few movies). Afterwards, don't reorganise anything by hand.

### 4.12 The VPN: choosing your flag

With downloads (`TELECHARGEMENTS`, 4.7), everything goes out through a VPN: seen from outside, they come from another country, never from home. If the VPN drops, nothing goes out, downloads wait. Provider and credentials: **🔒 Download VPN** section.

![Downloads leave the house through an encrypted tunnel and come out abroad, under the VPN's flag. If the tunnel drops, nothing goes out.](ArrMada_Documentation_images/vpn-pavillon-en.svg "The VPN, a flag of convenience")

**The criterion that counts: port forwarding**, a front door at the end of the tunnel so others can share with the server. Without it, torrents go slower.

Table: Compatible VPN providers (November 2026)

| Provider | Port forwarding | For whom? |
|---|---|---|
| **Private Internet Access** ⭐ | ✅ automatic | **the recommended choice** (and default), unlimited devices, low price |
| **Proton VPN** ⭐ | ✅ (Plus plan) | the most protective; the free plan forbids torrents |
| PrivateVPN | ✅ automatic | small budget |
| Surfshark, NordVPN, ExpressVPN | ❌ | work, torrents less efficient |
| Windscribe, FastestVPN, VPN Unlimited | ❌ or manual | not recommended here |

![The VPN section of the Settings page: the recommended provider is marked with a star, each field explains where to find the right value; in grey, the advanced settings chosen by the script.](ArrMada_Documentation_images/reglages-vpn.png "Settings: the VPN section")

**Which username?** Rarely the e-mail: the provider's **OpenVPN** credentials. PIA: the `p1234567` username and the account password; Proton: *account.proton.me → VPN → OpenVPN / IKEv2 username*; NordVPN: *Service credentials*; Surfshark: *Manual setup → Credentials*. **Countries** in English (`Netherlands,Germany`), regions for PIA (`DE Frankfurt`); a nearby country is faster. Credentials refused: « VPN coupé » banner on the home page, « AUTH_FAILED » in the health check.

**A saturated server?** Every 30 minutes, ArrMada measures throughput **inside the tunnel**. Under `VPN_DEBIT_MINI` (25 Mb/s, at most 30% of the line; `0` = no check) twice in a row, the VPN restarts on another server of the chosen regions (one minute's interruption), at most two tries per run and 6 a day; if nothing helps, an alert goes out (5.5): try other regions. On the same run, **port forwarding** down for 10 minutes restarts the VPN (at most every 2 hours), after refreshing the provider's server list (PIA renames them: « certificate is valid for… » in Gluetun's log). As `user`: `/srv/containers/scripts/vpn-debit.sh mesure` or `… changer`; history in `/srv/containers/debit/vpn-mesures.txt`.

### 4.13 Search sites (Prowlarr): the map of trading posts

Prowlarr knows which sites to search for a movie, show, album or book, and keeps its list up to date on its own: every Monday, new public sites are added, those down for two weeks removed, except the **always-kept sites** (`PROWLARR_SITES_VOULUS`, by default `EZTV,LimeTorrents,YTS,Torrent9`). **🔎 Search sites**, **🎟️ Private trackers** and **🔁 Sharing and ratio** sections, in the Settings page's **🔁 Peer-to-Peer** tab.

**The Cloudflare bypass.** Some sites ask you to prove you're human; a small automatic browser does it for Prowlarr (`PASSE_CLOUDFLARE`): **FlareSolverr** gets through everywhere but takes ~530 MB, **Byparr** is 4 times lighter and faster but stumbles on a few sites. `auto` picks Byparr in the light version, FlareSolverr otherwise; if searches often fail, try the other. A site that doesn't get through is put **on hold** (greyed out), retried every Monday. This check costs 90 seconds of browser at full throttle: sites that need it lose the **watch** for new releases every 15 minutes (« ArrMada recherches seulement » profile) but are still queried at each search, and get it back after 14 days without a check (list: `/srv/containers/scripts/prowlarr-cloudflare.txt`).

**By language.** Public sites follow the ship's language: English, plus those of the language (4.7). **Public sites in the other languages too** adds those of all six languages, and removes them when unticked (except always-kept sites). The section lists the public sites in use with their flag; those of another language carry the label « mostly German », « mostly Italian »… (English, the base for all, carries none). A greyed-out site is unreachable for now, and retried every week. At equal quality, Radarr and Sonarr prefer a public site to a private tracker (priority 40 against 25): a movie found elsewhere doesn't eat into the buffer.

#### Private trackers: trading posts by invitation

A **private** tracker only accepts its members: fewer fake files, better versions (French, HD, FLAC), fast downloads. In return, you must **seed** and keep a good **ratio** (uploaded divided by downloaded). **🎟️ Private trackers** section: fill in the field of a tracker where you have an account, and it joins Prowlarr on its own. The fields are optional and never shown again. The section shows the international 🌍 trackers and those of the language, plus any account already filled in; in Expert mode, **Private trackers in the other languages too** shows them all, with their flag and the same « mostly … » label: a German tracker serves German cinema, much less the French version.

**Open signups.** Nearly all private trackers are invite-only, and sometimes open for a few days, without warning. Every **6 hours**, the ship reads the public signup page of each known tracker (*Report open signups*, on by default): at the top of the 🎟️ Private trackers section, the open ones, with their link, and next to each tracker a pill (*signups open ↗*, *invite-only*, *status unknown*). When a tracker of your language (or an international one) where you have no account yet opens: an **alert**, a 🎟️ chip in **Le Pont** for the captain and a line on the classic home page. Addresses go through encrypted DNS (Cloudflare): French ISP boxes block some trackers, C411 included. Reading a page is not foolproof (a site may show a form and then refuse): the link leads to the page, your call. And as always: an invitation is never bought or traded, that's a guaranteed ban.

#### How long does a private torrent seed?

Private trackers punish *hit and run* (download then vanish). Seeding takes **no extra space** while the movie is in the library: it's the same file on the disk (hard link). Hence this rule, checked every 15 minutes, in order:

1. **Minimum seeding.** Each private torrent seeds at least the **longer** of the two: the policy's *Minimum seeding* (14 days or more) and the site's rule (table below). It is **force-started**: only time spent seeding counts.
2. **Then, if it's still in the library**, it seeds **forever** when *Seed at most* is 0 (« forever », the default from the Normal tier up), or when its tracker rewards seeding time (C411 and its **Zen**, **bonus-point** trackers: *Permanent seeding…* settings, automatic, even in Mini or Économe). Otherwise, it seeds until the **target ratio** or *Seed at most* days, whichever comes first.
3. **Out of the library** (movie deleted, or replaced by a better version), its copy takes space: it goes back to rule 2 without the « forever », unless it enters the **archive reserve**, then Radarr, Sonarr, Lidarr or Bindery remove it.
4. **Tracker blocked** (buffer exhausted): everything from it seeds **without limit**, force-started, to restore the buffer (ratio protection, below).

**The sharing policy** (🔁 Sharing and ratio section) gives these values by disk size: same tiers as the storage policy (4.5), on *Automatic* by default; you can impose one. Values used and sharing status (torrents, uploaded, downloaded, reserve) show at the top of the section.

Table: Sharing policy tiers

| Tier | Disks | Minimum seeding | Target ratio | At most | Archive reserve |
|---|---|---|---|---|---|
| Mini | under 450 GB | 14 days | 1 | 21 days | none |
| Économe | 450 GB to 2 TB | 14 days | 2 | 30 days | none |
| Normal | 2 to 4 TB | 14 days | 2 | forever | 5% of the disks |
| Généreux | 4 to 8 TB | 21 days | 3 | forever | 10% of the disks |
| Archive | 8 TB and more | 30 days | 5 | forever | 15% of the disks |

**Custom** (Expert) makes every value editable (an empty field takes the tier's, in grey). The **✏️ Set each tracker** button, under the trackers table (it switches to Expert mode), makes it editable tracker by tracker (minimum seeding, never below the site's rule; target ratio; forever *auto/yes/no*): `TRACKERS_PERSO` setting, values marked ✎; **↺** resets a tracker to the common values.

**The archive reserve** keeps seeding, without limit, the copies that left the library, as long as they fit in its share of the disk: first those of **priority trackers** (Expert, `c411` by default), then the **least seeded by others** (where each upload counts). It **gives way by itself** when the disk goes over the clean-up threshold minus 5%: a library movie is never sacrificed for it.

**C411 and its Zen.** C411 pays out **Zen** every night according to the number of torrents seeded, the share of the day they were seeded, their size and how few seeders they have; its shop exchanges them for download credit (1 Zen = 1 GB). The other **bonus-point** trackers (Blutopia, Aither, ShareIsland, HD-Olimpo, MyAnonamouse…) do the same. Hence rule 2's forever seeding. Buying credit is up to you on the site: ArrMada never spends anything on your behalf.

**Cross-seeding (cross-seed).** Every day, cross-seed looks on your private trackers for files you already have, and seeds them there too: extra upload, without downloading anything or taking space (`cross-seed` category), never where it's forbidden (ShareIsland). It's the best way to earn Zen during a block.

Table: Amount of free torrents, by disk size

| Tier | Disks | Per day | Size of each, at most | Total space |
|---|---|---|---|---|
| Mini | under 450 GB | 2 | 4 GB | 5% of the disks (5 GB at least) |
| Économe | 450 GB to 2 TB | 3 | 10 GB | 2% (20 GB at least) |
| Normal | 2 to 4 TB | 4 | 15 GB | 3% |
| Généreux | 4 to 8 TB | 6 | 30 GB | 4% |
| Archive | 8 to 16 TB | 10 | 60 GB | 5% |
| Intensive | 16 to 32 TB | 20 | 60 GB | 6% |
| Maximum | 32 TB and more | 40 | 60 GB | 7.5% |
| Turbo | your choice, during a freeleech | 100 | 200 GB | 30% (20 TB at most) |

**Amount of free torrents** setting, on *Automatic* by default: it follows the disk size, or the sharing policy if you have imposed one. You can pick another tier (about twenty a day is enough to touch every C411 category), or *Custom* (Expert) to set the number, size and space by hand. These numbers are the ship's own, not a tracker limit: check each site's rules before going higher.

**qBittorrent follows the same tier**, and **Turbo** removes everything. **qBittorrent limits** setting: *Automatic* (follows the free torrents, lowered on a small line and, on a machine with less than 8 GB of memory, no higher than *Normal*), a chosen tier, or *Custom* (Expert mode). A limit changed in qBittorrent is kept as long as the tier does not change.

**At night**, during off-peak hours (*Internet connection* section, 1 am to 8 am by default), qBittorrent switches to the Turbo limits by itself, then gets the daytime ones back in the morning, hand changes included. **Turbo at night** setting: *Automatic* (automatic qBittorrent limits, a fast connection, at least 8 GB of memory), *Every night* or *Never*.

**Temporary Turbo** (most useful on holiday or during a planned absence, when the connection is barely used for normal traffic): **Turbo for** (3 hours to 1 week) or **Turbo until** (a date and time, which wins over the duration). Everything is unleashed until then without changing your settings; when it ends, the ship goes back to them by itself. The end date is shown in **Seeding and ratio**. Free torrents grabbed in the meantime then follow the usual keeping rule.

**Demand hunting** (`CHASSE_DEMANDE_GO`, *Never* by default): the ship takes small C411 torrents (10 GB at most) that many are waiting for and few are seeding, to upload more and earn Zen. Without freeleech they count as downloaded: a cap of 5 to 50 GB a day, and nothing new once the account ratio falls below 4. Like the Turbo, it can stop by itself: **Hunt for** (3 hours to 1 week, *No limit* by default) or **Hunt until** (date and time).

**Priority to freeleech trackers**: when a private tracker makes everything free (read through the API for C411; recognised from its latest torrents for the others), it comes first in searches, and if there are several, they all do. Other private trackers move back; under Turbo they are only queried by manual search (*Exclusive* choice: public ones too). Everything is put back when the freeleech ends, and nothing is set aside while the freeleech tracker is blocked or down.

Table: qBittorrent limits by tier

| Tier | Downloads | Torrents uploading | Connections | People served |
|---|---|---|---|---|
| Mini | 2 | 4 | 150 | 15 |
| Économe | 3 | 6 | 200 | 20 |
| Normal | 5 | 10 | 300 | 40 |
| Généreux | 8 | 15 | 400 | 60 |
| Archive | 8 | 30 | 500 | 80 |
| Intensive | 12 | 60 | 600 | 100 |
| Maximum | 15 | 100 | 800 | 150 |
| Turbo | 40 | 200 | 2000 | 500 |

**Turbo** removes the limits and the throttling that keeps bandwidth free at peak hours (*Internet connection* section): the household no longer comes first. Chosen for the free torrents (100 a day, up to 200 GB each, 30% of the disks, 20 TB at most), it also keeps C411's new releases coming alongside the varied categories. When C411 is entirely free, the home pages (The Deck and the classic one) and the Settings page suggest it to the captain, then warn if it stays on after the freeleech.

**Free torrents (autobrr).** *Freeleech* torrents don't count as downloaded, but the upload does. autobrr (card in the **Administration** menu, `admin` and the administration password) grabs them as soon as they're out, when there are the most people to upload to, within their tier's limits (table above), filed apart outside the library (`downloads/freeleech`) and removed after seeding. It pauses when their space is full or the disk nears the clean-up threshold, hence a sometimes empty list. **C411 all free: vary the categories** setting: when the whole of C411 is free (read with its API key), the day's torrents come from the categories the library doesn't take (games, applications, sport, press, shows, audiobooks...), one of each before taking another, most wanted and most popular first (nothing if nobody wants it); the daily number, size and space stay those of the tier. Nobody has checked them: don't run any game or application. **Keep the free torrents** setting: the tier's common rule, at least 3 months, 6 months or 1 year, until the space is full (the least active then make way), or always. The **Seeding and ratio** section shows the space used by category (films, games, press…), the space needed for each duration, and cleans up everything or a single category (minimum seeding always respected). **📥 To Jellyfin** button for films, series, shows and TV programmes: the list opens in « Bring in your collection », nothing ticked in advance; what you choose joins the library with no extra space, and the torrent keeps seeding. Without the varied categories setting, free torrents take whatever the tracker offers, adult content included (never in the library, invisible in the apps); set **Adult content** to « Kept out everywhere » to keep it out of here too (tracker's adult category and names with XXX). What is already there stays until it has finished seeding. In December, the Settings page reminds you of the **Advent calendar** of C411 and TorrentLeech, if they are among your trackers: the day's gift is opened by hand, on the site; for TorrentLeech, the reminder goes away once the gift is claimed, and the « open the daily gift automatically » setting does it for you (on C411, the ship can do many things, but not open a little cardboard door). **TorrentLeech account:** the site has no API, so the ship reads your profile page four times a day (ratio, points, « hit and run ») and shows it in « Sharing and ratio ». Nothing is changed there, except opening the daily gift if you turn it on; if the site changes its page, you are told, and no wrong figure is shown.

**When a tracker blocks.** Buffer or ratio exhausted, a tracker may refuse downloads while letting seeding continue; qBittorrent only shows a misleading « timed out ». ArrMada reads the real reason (every 6 hours at most) and shows it in the health check (« Marge epuisee : telechargement bloque »). **Ratio protection** (automatic) then takes over: its downloads are **paused** (`tracker-bloque` tag), those that received nothing **handed back after 12 hours** to be searched elsewhere (one kept, as a witness); its **automatic searches are switched off** (« ArrMada ratio en pause » profile, manual search still possible) until **24 hours after the unblock**; and all its seeding continues without limit (rule 4). Nothing to repair: seeding restores the account, and the site says how much is missing.

> ⚠️ **Never fake uploads.** Software that reports imaginary uploads (RatioMaster and the like) is banned everywhere, and detected: the tracker cross-checks what each one says it uploaded with what the others say they received. A ratio is earned by really seeding: that's all ArrMada does.

#### Supported trackers

At the top of the 🔁 Sharing and ratio section, **one tile per tracker** gives the ratio of its torrents against the target ratio, the account's ratio when known, and what was sent and received: each site keeps its own count, so a global ratio would mean nothing. The « Other sources » tile gathers the torrents flagged private that come from none of your trackers. Below, a table shows for each tracker filled in the minimum seeding applied, the one the site requires, its minimum ratio and the **ratio of your torrents**; a warning shows if it drops below the site's minimum. That ratio only counts the ship's torrents: the account itself often has extra credit (starting credit, bonus, Zen spent in the shop). Read the real ratio on the site and give it with **✏️ Enter the account ratio**: it replaces the computation in the warning for 30 days (time to read it again), **↺ Clear** goes back to the computation. It is display only: neither seeding nor ratio protection depend on it.

**C411 is read on its own**, if its API key has the « Profil (lecture) » right (to tick when creating the key, on c411.org, API Integrations page, with « Torznab/RSS »; a key's rights cannot be changed afterwards). Every 15 minutes, through the VPN (some ISP boxes block c411.org; the c411.tw backup address takes over if the main one does not answer), the ship reads the account: real ratio (credit included), Zen to spend and earned, downloading allowed or blocked, free downloads running on the site. The « 🇫🇷 C411 account » line of the section shows them, and that ratio replaces the manual entry. If C411 blocks downloading (insufficient balance), its downloads are paused and its automatic searches stopped (ratio protection) until it is unblocked; seeding goes on, and it is what restores the account. A key without that right, or rejected, is reported with what to do. The ship also adds the tracker's backup address (tk.c411.tw) to every C411 torrent, used only if c411.org stops answering. The site's « free DLs » are not spent by the ship: C411 does not document that part of its API yet.

The rules below come from the rules pages and community reviews (noted on 20/12/2026), rounded up; each site's rules prevail. The policy's minimum seeding (14 days at least) already covers them all.

Table: Supported private trackers

| Tracker | What for | To give | Site rules |
|---|---|---|---|
| 🇫🇷 C411 | French general | API key (*Intégrations API*) | 14 d (or ratio 1), ratio 0.8, Zen |
| 🇫🇷 The Old School | French general, free | API key | 7 d * |
| 🇫🇷 Generation-Free | French general, starting from scratch | API key | 3 d |
| 🇫🇷 ABN (Abnormal) | HD/4K movies and shows, French and MULTi | API key | 5 d |
| 🇫🇷 HD-Forever | HD and 4K only | API key | 7 d * |
| 🇫🇷 YggReborn | YggTorrent's heir | passkey | 4 d, ratio 0.75 |
| 🇩🇪 TorrentSyndikat, Das Unerwartete | German general | API key | 7 d * |
| 🇪🇸 HD-Olimpo | HD movies and shows, in Castilian | API key | 5 d, bonus |
| 🇪🇸 Torrenteros | Spanish general | API key | 7 d * |
| 🇮🇹 ShareIsland | Italian general, the biggest | API key | 7 d, ratio 0.4, bonus, no cross-seeding |
| 🇮🇹 ItaTorrents | Italian general | API key | 7 d * |
| 🇧🇷 Amigos Share Club, CapybaraBR | Brazilian general | API key | 7 d * |
| 🌍 TorrentLeech | general, very fast, little French | username, password (and the profile's « Alt 2FA » token, if two-factor authentication is on) | 10 d (or ratio 1), ratio 1 |
| 🌍 FileList | Romanian general, huge | username, passkey | 3 d |
| 🌍 IPTorrents | huge catalogue | browser cookie | 3 d |
| 🌍 Blutopia | HD/4K movies and shows, very demanding | API key | 8 d, bonus |
| 🌍 Aither | HD general | API key | 7 d *, bonus |
| 🌍 BeyondHD | HD and 4K, remux | API key, RSS key | 6 d (or ratio 1), ratio 0.1, bonus |
| 🌍 OnlyEncodes+ | light encodes (x265), small disks | API key | 7 d * |
| 📚 MyAnonamouse | books and audiobooks, the best for Bindery | `mam_id` of an ASN-locked session | 4 d, ratio 1, bonus |
| 🎵 Orpheus | FLAC music, the best for Lidarr | API key | 3 d |
| 🎵 Redacted | music, the reference | API key | 3 d |
| 🇷🇺 RuTracker | music and old movies, often no French | username and password | 7 d * |

\* cautious rule, for lack of a published one.

On the Settings page, each site has its card (icon, community, account status): tap it to open it and enter the key, or the username and password. Your accounts come first.

**How to get in.** Checked on 30 November 2026: **all are closed**, by invitation, except **RuTracker** (free account) and **MyAnonamouse**'s admission interview (in English, open to all; Orpheus has one too): the most accessible to start with. Occasional openings (TorrentLeech, Blutopia, Aither, OnlyEncodes+, The Old School during a recruitment…) are announced on their home page and on calendars like [TrackerSignup](https://trackersignup.org/). An invitation comes from a member who vouches for you: **never buy or trade one**, it's banned everywhere and often a scam. A refused tracker (wrong credentials, disabled account) is flagged at the end of the script and in the health check.

> A site on the list is a trading post, not a permission: you remain responsible for what you download.

## 5. Maintenance

### 5.1 Basic commands

The server maintains itself. These commands are only for taking a closer look or troubleshooting. The services belong to the user `user`: log in as `user` (`su - user`) for the `podman` commands.

```bash
podman ps -a                                  # state of the services
podman logs --tail 50 sonarr                  # a service's log
arrmada-appli restart jellyfin                # restart a service (root works too)
arrmada-appli restart tout                    # restart every service
systemctl --user status jellyfin              # what systemd knows (starts, crashes)
```

Each app is its own systemd service (Quadlet): systemd starts them in order and restarts one that falls over. To stop or restart an app, use `arrmada-appli` (or `systemctl --user`) rather than `podman stop`: systemd would start it again straight away. On Debian 12 (Podman without Quadlet), apps stay started by podman-compose, and `arrmada-appli` copes on its own.

**Quadlet or podman-compose?** Both start the same apps, with the same settings and the same data. Choose in Settings > Maintenance > *How the apps are started* (Expert mode); switching stops and restarts every app (~5 min), nothing is lost.

Table: The two ways of starting the apps

| | Quadlet (recommended) | podman-compose |
|---|---|---|
| A setting changes | Only the app concerned restarts (plus the VPN's passengers if it is the VPN): the rest stays up | Every app restarts (~5 min) |
| An app crashes | systemd restarts it on its own (every 10 s) | Podman restarts it, the safeguard catches the rest within about a minute |
| The VPN restarts | Its passengers (qBittorrent…) go with it and come back on their own once the tunnel is back up (about a minute), never before: no leak outside the VPN | They stay on the old network until the safeguard comes by (about a minute) |
| Log | `podman logs`, plus `systemctl --user status jellyfin`; the last lines before each stop, crash included, stay in `/srv/containers/journaux/<app>.log` | `podman logs` |
| `podman stop` by hand | Undone at once: use `arrmada-appli` | Works |
| Track record | Newer in ArrMada; the way Podman is heading | Proven by every ArrMada version; little-maintained project |


And as root:

```bash
arrmada-doctor-doctor  # health check: OK / ATTENTION / PANNE (failure), and what to do (5.5)
arrmada-maj         # updates: waiting, check, accept (5.2)
stack-diag          # diagnosing slowness (5.6)
appareils           # who is allowed in (4.2)
arrmada-stockage    # state of the disks (4.11)
```

At each login to the server, a **welcome message** sums everything up: addresses, state of the services, free space and IP address.

### 5.2 Updates

Everything is automatic:

- **Debian**: security fixes installed every morning, Tailscale included. Kernel ones need a restart: the server **restarts on its own the following night, at 3:15 am**, and only in that case (three minutes of downtime). It postpones by a night if an installation, an update (of ArrMada or of the apps), a backup or a move to the NAS is running, or if someone is watching a movie (a movie paused in a forgotten tab does not count), seven nights at most. Time settable, or restart by hand: Settings page, 🔄 Updates section. No alert during this restart.
- **The services**: in **latest version automatically** mode, updated every **Sunday around 4 am** after going through customs (below); a backup still running is waited for until it ends. A power cut in the middle of the downloads leaves nothing half-done: on restart, each app goes back to its previous version.
- **The search sites**: list reviewed every **Monday** morning (4.13).
- **ArrMada itself** (the script and the manuals): a new version is looked for every night, installed **on its own a week after its release** (adjustable delay), or right away when you ask (below, « Changing ships without leaving port »).
- **The script**: run it again after changing the CONFIG, or as soon as something goes wrong.

#### Sunday customs

The services follow the latest published version (`latest`): that is on purpose, so security fixes arrive within the week. But a new version can also change its settings, and break an app that was running perfectly well. So every Sunday, before letting a new version aboard, the server compares it with the one in service. The app leaves **latest version automatically** mode for **degraded mode** if:

- its **major version** changes (Radarr 7 → 8, for example): that is when settings change;
- the image changes its **ports**, **data folders**, **user account** or **start command**;
- its **release notes** (read on GitHub) mention a *breaking change*, *action required* or manual intervention.

In degraded mode, nothing changes: the app keeps its version and everything keeps running, just without the new features. An alert warns (« radarr en mode dégradé »), the **🩺 Ship's health** card of the Settings page shows it with the reason, and the terminal's welcome message recalls it. Read the release notes, then click **⬆️ Install** on the page, or type `arrmada-maj accepter radarr` in a terminal, on the server: the app goes back to latest version automatically. The same version is never flagged again; the next one goes through customs again.

Other versions install on their own, with a **safety net**:

1. the apps concerned have their **settings backed up** just before, with the stack stopped (a few MB per app: images and caches excluded);
2. after the restart, each must be running, and be « healthy » when it can say so, after 90 seconds of running;
3. an app that does not start again **returns on its own to its previous version, with its previous settings**, and switches to degraded mode (so a database already converted by the new version will not bother the old one). An alert says so. That version is not retried on its own: **Try again** button on the Settings page.

Table: The arrmada-maj command (root or user)

| Command | Effect |
|---|---|
| `arrmada-maj` | Apps in degraded mode, with their reasons, and latest update |
| `arrmada-maj verifier` | What would be installed, or switched to degraded mode, today, **without installing anything** |
| `arrmada-maj accepter radarr` | Installs the waiting version and puts Radarr back on latest version automatically, in the background (`tout`: all of them) |
| `arrmada-maj lancer` | Full update right now, as on Sunday |
| `arrmada-maj journal` | The last 40 lines of the log (`/srv/containers/scripts/maj/journal.txt`) |

- **« Apply » on the Settings page no longer updates anything on the sly**: the script only downloads missing images (new app, first installation). New versions all go through customs.
- **The last three settings backups** stay in `/srv/containers/scripts/maj/sauvegardes/`.
- **To let everything through without checking**: untick the check (🔄 Updates section). The rollback safety net stays in place.
- **The limits of customs**: it judges on clues. A version that breaks without warning, with the same major number and not a word in its notes, will get through: the safety net then catches it, if the app does not restart. An app that restarts but works badly shows up in the next day's health check (5.5).

#### Changing ships without leaving port: updating ArrMada

ArrMada itself moves on too: new apps, fixes, revised manuals. Every night, the server asks GitHub for the **latest published version** (never a trial pre-release). A new version is first announced: orange point in the health check and on the home page card, « ⬆️ ArrMada … available » chip in Le Pont for the captain. You can install it whenever you like; otherwise it **installs itself at night, one week after its release** (never on Sundays, the apps' day): time enough for a bad version to be fixed before it reaches you. The delay can be set (Maintenance section, `ARRMADA_MAJ_AUTO`: one week, one month, or never) and paused in one click (**⏸️ Pause**: one week, one month, three months). Switching it off for good is possible but not recommended: a ship that no longer updates keeps its bugs and security holes, like a hull nobody careens any more. A version that failed is not retried on its own: the next one is. Everything is driven from the **⛵ ArrMada** panel of the **🩺 Ship's health** card (Settings page): at the top, the installed version and its name, a pill (✅ up to date, ⬆️ new version, ⏳ running) and **🔎 Check**, which asks GitHub again without waiting for the night. When a version comes out, a blue « ✨ New » box presents it (name, date, first novelties) with the big **⬆️ Update now** button; during the install, a progress bar; if something went wrong, a red box says so. Just below, the **🔄 Automatic update** line tells when it will install itself, with **⏸️ Pause** and ⚙️ to set the delay. At the very bottom, **📜 Other versions** unrolls the list of published versions, each with its christening name, its date and the start of its notes: pick one, then **⬆️ Install …** to turn back time (the version from before the last update even has its own **↩️ Back to …** button; or `arrmada-navire installer 1.9.0`, as root; `arrmada-navire versions` for the list). Same safety net as an update: backup first, and automatic return if anything goes wrong. The past didn't have all of today's buttons, but **⬆️ Update** always brings you back to the present (or `arrmada-navire mettre-a-jour`, as root). The rest happens on its own, in 10 to 30 minutes:

1. **checked download**: the version's archive and its SHA-256 fingerprint come from GitHub; if the fingerprint does not match (file damaged or tampered with on the way), nothing is installed;
2. **copy of the current version** (the `/opt/ArrMada` folder and the settings in `/etc/arrmada`), to be able to go back without downloading anything;
3. **full backup** (5.3), if it is enabled; if it fails or is postponed, the update is cancelled;
4. the new version takes the place of the old one, then **the script runs** (apps down for a few minutes only if needed);
5. if the script **fails**, the old version comes back **on its own**, with its settings, and the script runs again: the ship sails on as before, and the Ship's health card says what happened.

After a successful update, the **↩️ Back to 1.1.0** button (or `arrmada-navire retour`) puts back the previous version, if the new one does not suit you; choices made since (Settings page, NAS, e-readers, off-site copy) are kept. Only one step back is kept. If an app lost its settings along the way, the backup made just before brings them back (5.3).

Table: The arrmada-navire command (root)

| Command | Effect |
|---|---|
| `arrmada-navire` | Installed version, latest published version, last operation |
| `arrmada-navire verifier` | Asks GitHub for the latest version right now (done on its own every night) |
| `arrmada-navire mettre-a-jour` | Installs the latest version, with a backup and automatic rollback on failure |
| `arrmada-navire retour` | Goes back to the version from before the last update |
| `arrmada-navire journal` | The last 40 lines of the log (`/var/log/arrmada-navire.log`, rotated monthly, six months kept, like `arrmada-password.log`) |

- **The installation line of the README** still works to update, but without this safety net: no backup first, no automatic rollback.
- **A development copy** (git folder) is never updated by `arrmada-navire`: `git pull`, then run the script again.
- **Checking a download yourself**: every release publishes a `SHA256SUMS` file with its fingerprints. In the download folder: `sha256sum -c SHA256SUMS --ignore-missing`.

### 5.3 Backup

**On its own, every night at 2:30 am** (`arrmada-sauvegarde`, Settings > Maintenance; *Back up now* button on the Ship's health card; if a backup is already running, the button says so instead of starting a second one). A copy (restic) of everything that cannot be downloaded again: accounts, watch history, app settings and databases (`/srv/containers` without logs or caches), `/etc/arrmada`, `/var/lib/arrmada`, the book library, the script and the manuals. Movies and music are not in it.

- **Where?** On the first extra USB disk plugged in, else on the extra NAS, else on the server's disk. That last case protects from mistakes and failed updates, not from a disk failure: the health check says so. USB disk or NAS chosen but missing one night: the backup still runs, on the server's disk, and the Ship health card says so. The repository is called `.arrmada-sauvegarde` (hidden folder at the root of the USB disk or the NAS folder), or `/var/backups/arrmada/depot`.
- **For how long?** 7 days, 4 weeks and 6 months. ~2 GB the first time, then a few MB per night.
- **Without stopping anything.** The apps are frozen for one or two minutes (`podman pause`), long enough for a consistent snapshot of their databases, then carry on where they were. Jellyfin is never frozen during a movie.
- **Away from home** (optional, against fire or burglary): Settings > Maintenance > Second copy. Example with a Hetzner Storage Box:
  - enter `sftp://u123456@u123456.your-storagebox.de:23/arrmada`;
  - authorise on the Storage Box the key given by `arrmada-sauvegarde cle-ssh`.

  The home backups are copied there every night, **encrypted**, since they leave the house.

- **Checks.** The health check shows the date of the last backup and warns after a failure. On the 1st of the month, part of the data is read back to check the repository, and a settings file is actually restored from it: a backup that cannot be read shows up right away.

> **No key to remember.** The home backups are not encrypted: a key stored next to them would protect nothing, and you can restore without having written anything down. In return, the extra disk holds every app password: **keep it like a bunch of keys**. Only the copy away from home is encrypted. Its key (`arrmada-sauvegarde cle`, as root) is itself inside the home backups; write it down elsewhere only if you want to read everything back after a fire.

Table: Backup commands (as root)

| Command | Role |
|---|---|
| `arrmada-sauvegarde` | back up now |
| `arrmada-sauvegarde etat` | last backup, destination, copy away from home |
| `arrmada-sauvegarde cle` | key of the copy away from home, to write down elsewhere |
| `arrmada-sauvegarde liste` | the backups kept |
| `arrmada-sauvegarde restaurer` | step-by-step guide, with this machine's paths |
| `arrmada-sauvegarde restaurer tout` | puts back the whole configuration of the latest backup, in one go (`restaurer tout ID`: another one) |

**Getting back a file or folder** (nothing is overwritten):

```bash
restic -r /path/to/repository --insecure-no-password restore latest --target /var/tmp/restauration --include /srv/containers/radarr
```

then copy what you need back in place, with the apps stopped.

**Putting everything back in one go**, on the same server (an update that turned everything upside down, a wrong move):

```bash
arrmada-sauvegarde liste              # the backups kept, with their number (ID)
arrmada-sauvegarde restaurer tout     # the latest; or: arrmada-sauvegarde restaurer tout 4f2a9c1e
```

After confirmation (« oui »), the apps stop, the current configuration is **set aside** (`/srv/containers.avant-restauration-<date>`, and the same for `/etc/arrmada` and `/var/lib/arrmada`), the backup's is put back, then the script runs again. Movies, shows, music and books are not touched. When everything runs, delete the configuration set aside (the command gives the lines to type).

**Restoring on a new machine**:

1. Reinstall Debian with the **same machine name**, then install restic (`apt install restic`).
2. Plug in the USB disk (or mount the NAS) and restore:

   ```bash
   restic -r <repository> --insecure-no-password restore latest --target /
   ```

   From the copy away from home, replace `--insecure-no-password` with `--password-file <key>`.

3. Run the script again.

A full archive by hand is still possible, with the services stopped:

```bash
arrmada-appli stop tout
tar czf /path/backup/arrmada-$(date +%F).tgz /srv/containers /etc/arrmada /var/lib/arrmada /etc/stack-appareils.txt /opt/ArrMada
arrmada-appli start tout
```

These backups hold the whole configuration and the passwords: **never publish them**.

### 5.4 Accounts and passwords

- **A single administration account everywhere: `admin`**, with the same password on every service. It is shown in the home page's status bar (one click copies it).
- **Forgotten it?** No panic, the key is in the hold. Two ways.
- **From the login page**: the **« Forgot password? »** link leads to a page that sends the captain a **one-time link**, valid for 15 minutes, to open from home. It arrives on the phones subscribed to the alerts (ntfy app, 5.5) and, if the captain's e-mail is set (wizard, Crew step, or Settings page, Alerts section), by e-mail. Once opened, the link shows the password a single time. At most one sending every 2 minutes and 5 per hour: a prankster at home cannot flood the captain's phone. ⚠️ Every phone subscribed to the alerts gets the link: only subscribe people you trust. Light version (no Authentik): no link on the browser's login window, open `http://reglages.<machine>.home/oubli` directly.
- **E-mail, with no mail server to run**: the ship writes through the captain's mailbox itself, as their phone would. Just give the address and the password for sending; the server is found on its own. A test e-mail is sent after each change (the result is in the script's summary; by hand: `arrmada-password mail-test`).
- **Books to e-readers**: the same mailbox serves The Deck's **📧 Send to my e-reader** button (Kindle, PocketBook). Each person gives their e-reader's address once; for a Kindle, add the captain's address to Amazon's **approved e-mails** (Content and Devices, Preferences, Personal Document Settings). EPUB or PDF, 18 MB at most, 20 sendings a day per person. The e-readers' addresses stay on the server (root only); by hand: `arrmada-liseuse maj` refreshes the state. Without a captain's e-mail, the button does not show.

Table: Which password to give, by mailbox

| Mailbox | Password to give |
|---|---|
| Gmail | an « app password »: myaccount.google.com/apppasswords (2-Step Verification must be on) |
| Yahoo, AOL | an « app password »: account security |
| iCloud | an « app-specific password »: account.apple.com, Sign-In and Security |
| Orange, Free, SFR, La Poste, Libero | the usual password |
| GMX, WEB.DE | the usual password, once POP3/IMAP access is allowed in their settings |
| Outlook, Hotmail, Live | not possible: Microsoft no longer accepts sending with a password; use a Gmail address |
| Proton | only with an SMTP token (paid plans): the token's server and account in the expert options |
| Other | the outgoing (SMTP) server and the account, in the Settings page's expert options |

- **As root on the server** (over SSH, or with a keyboard and screen plugged in):

```bash
arrmada-password                  # shows the current password
arrmada-password change           # asks for a new one, then sets it everywhere
arrmada-password generate         # the ship makes up a new one (a pun), then sets it everywhere
arrmada-password mail-test        # sends the captain a test e-mail
arrmada-password help             # the help
```

  For `change` and `generate`, the script goes through every service again (10 to 20 min), showing the current step; at the end, the command shows the password now in force. 12 characters minimum, no space, quote, nor `` ` \ & < > { } ``. Same thing the old way: `ADMIN_PASSWORD='MyNewPassword' bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh`.

- Do not change this password **by hand in a single app**: the script's tests would fail for it.

### 5.5 Monitoring

- **The home page's status bar**, updated every two minutes: VPN, disk, processor, memory, and a light per service.
- **Uptime Kuma** checks each service every two minutes (enough to alert, half the disk writes).
- **The disk's health** is checked every morning: the status bar shows **Disque à surveiller** (disk to watch) or **Disque en panne** (disk failing) if needed (a disk that does not answer within 60 s is reported « not responding », without holding up the check of the others). It is often the first part to give up on an old PC. Every Sunday at 3:30 am, each disk also tests itself: a short test, and on the first Sunday of the month a long test that reads the whole surface (a few hours, without stopping the service). A disk getting worse (more bad sectors than yesterday, failed test) triggers a new alert, even if it was already « à surveiller » (to watch).

**Receiving alerts on your phone** (free, no account):

1. install the **ntfy** app (Android, iPhone);
2. make up a topic name that is hard to guess, for example `arrmada-k7f2q9xw`;
3. in the app, **subscribe** to that topic. On Android, simpler: scan with the camera the **QR code** shown under the topic (wizard and Settings page), the app subscribes on its own. On iPhone: a click on the name shown next to it copies it (« ✓ copied »), then paste it in the app;
4. enter it on the **Settings** page, 🔔 Alerts section, then **Apply**: a test message arrives right away.

The phone then rings for a service down (then back), a VPN cut, a full or tired disk, an app switched to degraded mode, a cancelled update. No false alarm during the Sunday updates or while the script is running.

**By e-mail, Telegram, Discord…** In **Expert** mode, the 🔔 Alerts section also offers **Other channels**. Put up to five addresses there in [Apprise](https://github.com/caronc/apprise/wiki) format, separated by spaces. The same alerts go there, in addition to ntfy or instead of it:

Table: A few alert addresses (Apprise format)

| Channel | Address to enter |
|---|---|
| E-mail (Gmail) | `mailto://me:app-password@gmail.com` |
| Telegram | `tgram://BOT_TOKEN/CHAT_ID` |
| Discord | `discord://WEBHOOK_ID/WEBHOOK_TOKEN` |
| Gotify, Pushover | `gotify://server/TOKEN`, `pover://USER_KEY@TOKEN` |
| Webhook (home automation…) | `json://server/path` |

These addresses contain tokens: they are never shown again and stay in a file readable by `user` only.

#### The health check: the ship's doctor's round

The status bar and Uptime Kuma tell **whether** a service is running; the **health check** tells **what is wrong and what to do**. It runs every morning around 7 am, at start-up, and on demand (**Run the health check again** button of the 🩺 Ship's health card, or `arrmada-doctor-doctor` as root). It changes nothing: it looks. Every point to review carries a stable **code** (`APP-ARRET`, `VPN-COUPE`, `DNS-KO`, `PLACE-HAUTE`…), handy to look for help or to note a failure. When the failure has a safe remedy, a **🔧 Repair** button appears on its line: restart the stopped app, reconnect the VPN or switch servers, restart a background task, set the clock right, run a backup, prepare a clean-up preview (nothing is deleted without your consent). The ship only performs actions known in advance, from a closed list; the page only sends the code, and the ship's doctor reads the remedy back from its own health check, then runs the health check again to show the result. No button? Then the decision is yours (tracker blocking, disk wearing out, alerts to set up): follow the advice on the line. From the command line: `arrmada-doctor-doctor reparer CODE` (root).

> 🎸 *Doctor Doctor*, the UFO song the PA plays before every Iron Maiden concert: when it rings out, the crew knows the show is starting. Here, it is the ship's doctor walking the gangways.

Table: What the health check checks

| Point checked | Reported when… |
|---|---|
| Apps | an app is stopped or « unhealthy » |
| Background tasks | a timer or a mount has failed |
| VPN | it is down, qBittorrent goes out with the house's address (leak), or there is no forwarded port any more |
| Sonarr, Radarr, Lidarr, Prowlarr | their own health check contains an error |
| Address, DNS, home page | the server's address has changed, Pi-hole or the home page no longer answer |
| Disk space and health, NAS | disk at 90 % (at 97 %: failure), SMART worried, extra NAS absent or refused |
| Updates | a version is waiting for your go-ahead, the last one failed, nothing for more than 15 days |
| Updates, continued | an app is in degraded mode (otherwise: « latest version automatically, for all ») |
| System | a fix is waiting for a restart that is not automatic, or that has been postponed three nights running; the clock is wrong; memory is full |
| Alerts | no channel is set: nobody would be warned |

Each line says **OK**, **ATTENTION** or **PANNE** (failure); each ATTENTION or PANNE is followed by the remedy (« → … »). The terminal's welcome message recalls the summary when not everything is green. `arrmada-doctor` is the shortcut. Its messages are in French.

![Uptime Kuma: the summary (17 probes online) and, on the left, each service's availability.](ArrMada_Documentation_images/kuma.png "Uptime Kuma: monitoring the services")

### 5.6 Performance

If the server is sluggish, run `stack-diag` (root) **while** it is slow: it measures the processor, the disk and memory, and says where the problem comes from. The most effective remedy is almost always the same: **an SSD for the system** (`/srv/containers`), with the hard disk keeping the media. The script reminds you at each run when `/srv/containers` is on a spinning disk.

The hungry apps have a **memory cap** (FlareSolverr 1.5 GB, qBittorrent 2 GB, Jellyfin 3 GB…): an app that runs away restarts on its own instead of pushing the whole server into swap. To spare the disk, container health checks run every minute (the VPN every 30 s), and the PostgreSQL databases no longer wait for the disk on each write: a power cut can lose the last fraction of a second, never the database. The system disk journal (ext4) now writes only every 60 s (`commit=60` in `/etc/fstab`, unless already set): at worst, the last minute of ordinary files lost on a power cut, never the disk's consistency. Films that Jellyfin converts on the fly (phone, slow connection) go through RAM instead of the disk (`JELLYFIN_TRANSCODE_RAM`, 4.7): 1 to 8 GB depending on the server's memory, less if little is free; chunks already watched are deleted after 2 minutes. Sonarr, Radarr, Lidarr and Prowlarr no longer copy their log into their database (*System > Events* page empty, `logs/*.txt` files complete; `LogDbEnabled` in their `config.xml` to turn it back on), and qBittorrent saves torrent resume data every 2 h.

## 6. Damage and leaks (troubleshooting)

Even the best ship takes on water one day. Two reflexes: **look at the home page's status bar** (a red card is a « man overboard »), then **run the script again**, which repairs most damage. Otherwise, the tables below give the lead.

Table: Damage: services, network and access (administrator)

| Problem | What to do |
|---|---|
| « Man overboard »: a service in red | Wait 3 minutes (slow start). Otherwise, run the script again. To see the error: `podman logs --tail 50 <service>` (as `user`). |
| The `.home` addresses suddenly stop working | The server's address changed after an outage: the welcome message shows it in red. Run the script again, then switch to a fixed address or reserve it in the router (3.5). |
| The `.home` addresses do not work on one device | It does not use the server as DNS: normal, it switches to fallback mode (crew manual, 1). |
| « Le VPN hisse les voiles » (the VPN is setting sail) or « Bad Gateway » on qBittorrent, Prowlarr or Bindery; status bar « VPN (Gluetun), qBittorrent… en panne » | The VPN restarted without its passengers, or they stopped. The `vpn-voisins` safeguard restarts them within a minute, then restarts the searches. Otherwise: `arrmada-appli restart gluetun` (its passengers restart with it). |
| Seerr requests « processing » but qBittorrent empty | The searches failed during a VPN outage. Restart them, as `user`: `/srv/containers/scripts/vpn-voisins.sh recherche` (or Radarr/Sonarr → *Wanted → Search All*). |
| « No forwarded port » in the health check | Repaired on its own within 30 min (`vpn-debit`, 4.12). Otherwise: `vpn-debit.sh changer`. |
| Very slow downloads | Saturated VPN server: `vpn-debit` switches on its own (4.12; log: `journalctl _SYSTEMD_USER_UNIT=vpn-debit.service`). Otherwise, try other regions. |
| qBittorrent: torrents « queued » while nothing moves | Limit changed by hand in qBittorrent, so no longer adjusted (4.6): *Options → BitTorrent → Torrent Queueing*. |
| Downloads blocked, « Downloads stopped (VPN down) » | VPN credentials or country: Settings page, Downloads VPN section. Detail: `podman logs gluetun`. |
| A movie does not download | Radarr → the movie → *Interactive search*: the reason for refusal shows (often: no French version). |
| A movie in the « wrong » genre | The genre comes from TMDb. Radarr → the movie → *Edit* → *Path*: `/data/films/<Genre>/<Title (year)>`, then move the files; `films-rangement` leaves it alone afterwards (4.7). |
| Radarr, *Movies → Import*: « Action », « Animation »… folders offered | Those are the genre folders, not movies: do not import them (4.11, « Bringing your collection into the hold »). |
| *Disks* card: NAS « ⛔ not a dedicated folder » | The extra folder is not empty: give one created for the purpose (4.11). |
| Everything on the NAS: « move to the NAS in progress » for a long time | Normal for a large library (network speed). Follow-up as root: `journalctl -fu arrmada-stockage-migration`. |
| A book missing from the « Bibliothèque » folder | It arrives within half an hour; by hand, as `user`: `systemctl --user start livres-rangement`. |
| A device has lost access | **Appareils** page: allow it. |
| Sign-in going round in circles | Clear the browser's cookies for `jollyrogerNN.home`. |
| Settings page: « Nothing was applied » or « Failed » | A value refused (nothing changed), or the script stopped: the detail is in `/var/log/arrmada-reglages.log` (root). |
| No alert on the phone | Check the ntfy topic and the other channels' addresses. Test (root): `/srv/containers/scripts/alerte.sh test "Hello"`; error of another channel: `apprise -vv -b test --config /srv/containers/scripts/alertes-apprise.txt`. |
| « … en mode dégradé » (degraded mode) | Customs stopped a new version (5.2). No hurry: read its notes, then **Install** (Settings page) or `arrmada-maj accepter NAME`. |
| The server restarted during the night | Night-time restart for a system fix (5.2); the health check gives the date. |
| « Mise à jour annulée » (update cancelled) | The new version did not restart: the app rolled back on its own. Nothing to do; detail: `arrmada-maj journal`. |
| Something is wrong, but what? | `arrmada-doctor-doctor` (root): every point of the ship, with the remedy (5.5). |
| It is slow | `stack-diag` while it is slow (5.6). |
| « Invalid Hostname » in Radarr, Sonarr, Lidarr or Prowlarr | After changing the machine name: run the script again. |
| Tailscale: `ssh root@jollyrogerNN` refused or going to another machine | SSH rule missing (3.7, step 1), or an old machine with the same name to delete in the Tailscale console. |
| The home page displays badly after an update | Run the script again, then reload the page with Ctrl+F5. |
| « Shut down » button refused | An installation is running: wait for it to finish. |

Table: Damage: disks, NAS, books, TV and video (administrator)

| Problem | What to do |
|---|---|
| Status bar: « Disque à surveiller » (disk to watch) or « en panne » (failing) | **Back up right away** (5.3), then replace the disk. Detail on hover, or `disque-sante` (root). |
| USB disk plugged in but not adopted | USB stick (refused, 4.11), no `ArrMada` folder at the root, or FAT32. NTFS refused: plug it back into Windows and eject it properly. State: `arrmada-stockage`. |
| « Eject » answers « disk busy » | A movie is playing from this disk: stop it, then try again. |
| A USB disk's movies missing after it comes back | Jellyfin → *Dashboard → Libraries → Scan*. |
| NAS: media missing, « unreachable » or « write refused » | NAS off, wrong address or credentials; « write refused »: give the account the right to write, or enter the account allowed to write (Settings, NAS; guest access is often read-only). **🧪 Test** button in the NAS section: the exact cause. State: `arrmada-nas etat` (root). |
| Apps frozen for a few seconds | Often a NAS that has just disappeared: it is removed within two minutes. |
| « Livres » folder: access denied | User name `admin` (not the e-mail) and the shared password. On Windows, clear the old credentials: `net use * /delete` in a command prompt. |
| Book dropped but missing from Calibre-Web | Unrecognised format, damaged file, or book already there. |
| Live TV missing (Freebox) | TV option of the plan, or « multiposte » disabled in Freebox OS. Then run the script again. |
| Internet TV: a channel is missing | It was not answering this morning (stream down, or reserved to another country): back on its own the next day if it works again. `journalctl -u tv-internet`; run again: `systemctl start tv-internet` |
| A TV channel spinning endlessly | Run the script again. Too many TVs on: the router limits the number of channels at once. |
| « Playback error » on movies to convert | Restart the server. |

## 7. Security

**The pirates' code.** Contrary to their legend, the crews of the golden age signed written rules when coming aboard, like **Bartholomew Roberts' articles** (around 1720). ArrMada still follows a few of them, in its own way:

Table: Bartholomew Roberts' code, ArrMada version

| Article of the code (around 1720) | Aboard ArrMada |
|---|---|
| Every man has a vote in affairs of moment. | Everyone has their account (4.8), but only one captain, `admin`. |
| To keep their piece, pistols and cutlass clean and fit for service. | Checked updates, a health check every morning, tests at each run. |
| No striking one another on board: quarrels are ended on shore. | Each service lives in its watertight box: a failing app does not sink the others. |
| A share of the plunder for whoever is wounded in the crew's service. | Backups (5.3): if a disk falls in battle, nothing is lost. |

For the rest, the ship's security comes down to a few simple rules:

- **Nothing is open on the Internet.** The services only answer at home; from outside, only the captain gets through, via Tailscale.
- **Only allowed devices get in** (4.2); connected objects only get the directory. For SSH, prefer a key to a password.
- **Downloads only go out through the VPN.** If it drops, they stop.
- **Do not share the script as is** if it contains your credentials in plain text. Those entered on the Settings page are stored apart, readable by root only.
- **Disks and NAS protected**: a USB disk without an `ArrMada` folder is never touched, the NAS collection never changed.
- **Only « Livres », « Bibliothèque » and « Musique » are shared** on the network, with a password (« Musique »: `famille` account, read-only).

#### Never expose it to the Internet

ArrMada is a **harbour** ship: it was designed to stay sheltered behind the router, serving one family. This choice is **deliberate**, for technical and practical reasons. **Do not open any port** to it on your router, and do not install it as is on a rented online server (VPS).

- **Technically**: at home, pages use plain HTTP, without a certificate; several doors are guarded only by a simple password or by the home device sorting (4.2), which means nothing against the Internet; Pi-hole answers the whole network. None of this would withstand the bots that sweep the Internet day and night.
- **In practice**: one family, a few known devices, a single captain. Opening the ship to the high seas means welcoming strangers, and answering for what they would do aboard.

To watch or manage from outside, the right gangway already exists: **Tailscale** (3.7), a private tunnel only your devices use. A version built for the high seas, that is exposed to the Internet, at home as on a rented server, remains an idea for later: codename **ArrMageddOn** ☄️.

#### Whom the ship hails out at sea

A discreet server must be able to say whom it talks to. Full list (recipient, reason, state, how to cut it): `arrmada-doctor-doctor contacts` (root). In short:

Table: What the server contacts on the Internet

| Recipient | Why | To cut it |
|---|---|---|
| Debian | security fixes every morning | not recommended |
| docker.io, ghcr.io, lscr.io, quay.io, api.github.com | new app versions and their notes (5.2) | not recommended |
| the VPN server, then search sites and torrents | downloads and searches, **only through the VPN** | untick downloads (Settings, Modes) |
| Google DNS (8.8.8.8), Pi-hole's blocklist | directory for the house's devices | Pi-hole > Settings > DNS (e.g. Quad9) |
| TMDb, Servarr, MusicBrainz, Open Library… | details, posters and covers | none: essential |
| Apple Music, Deezer, Last.fm, ListenBrainz | artist photos and biographies (Navidrome) | empty `ND_AGENTS` |
| YouTube | Invidious and MeTube | light version |
| Wikidata, Wikimedia Commons, Internet Archive, Gutenberg | copyright-free works, at night | untick free works (Settings, Modes) |
| plex.tv | Plex accounts, apps and metadata, if chosen | `PLEX=non` |
| api.github.com, github.com | new version of ArrMada? (every night; installed on its own after the `ARRMADA_MAJ_AUTO` delay) | no setting |
| huggingface.co | Whisper's model, only once, if it is installed | `WHISPER=false` |
| ntfy, Apprise, Open-Meteo, Tailscale, subtitles; ipinfo.io, ipify | only if they are set; address check during a test or a health check | the matching section of the Settings page |

## 8. Supporting the project

ArrMada is free and will stay so. Behind each card of the home page lie hundreds of hours of trials, sleepless nights and rum (in moderation). If it helps your crew, the most useful thing is a **small monthly donation**, even 1 or 2 €: that is what keeps it alive in the long run. A one-off donation is very welcome too:

<!-- @@DONS@@ -->

The same links are on the home page's **Support ArrMada** page (« To support the ArrMada project, click here » link, at the very bottom of the home page), with a QR code per cryptocurrency. Nothing is ever paid or sent by the server: these links simply open the chosen service's page.

No hard cash? A star on [the project repository](https://github.com/d3fqon/ArrMada), a reported bug, an idea or a word to a friend help just as much.

# Appendices

## A. Files and scheduled tasks

For the curious: the list of everything the script installs. Useless day to day, useful for in-depth troubleshooting.

Table: Fallback address ports (`http://192.168.1.X:port`)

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
| 8080 | qBittorrent | 8120 | The Deck |

Table: Scheduled tasks installed by the script

| Task | When | What it does |
|---|---|---|
| `arrmada-stack.target` | at start-up | Starts every service, one systemd service per app (`podman-compose-stack` on Debian 12) |
| `stack-status` | every 2 minutes | Home page status bar |
| `appareils-scan` (root) | every minute | Sorting new devices (4.2) |
| `vpn-voisins` | every minute | Plugs qBittorrent, Prowlarr, FlareSolverr and Bindery back onto the VPN if it restarted without them, restarts those (Gluetun included) stopped for no reason, then restarts the searches (6) |
| `arrmada-plex` (root) | every 10 min, if Plex is chosen | Finishes setting up Plex once the server is linked to a plex.tv account: account-free access closed, libraries created (4.7) |
| `vpn-debit` | every 30 min | VPN speed; another server if it is abnormally slow; port forwarding repaired, server list refreshed weekly (4.12) |
| `prowlarr-rss` | every hour | Watch removed from Cloudflare-protected sites, to spare FlareSolverr (4.13) |
| `arrmada-stockage-verif` (root) | every 2 min and at each USB connection | Extra disks and extra NAS (4.11) |
| `arrmada-nas` (root) | every 10 min | NAS collection: mounting, copying books (4.11) |
| `debit-auto` | every 10 min | Share of the line left to torrents; number of downloads at once (4.6) |
| `cleanup-by-space` | every 2 h | Disk clean-up (4.5) |
| `series-menage` | every 2 h | Clean-up of automatic shows (4.4) |
| `catalogue-libre` | every night, 2:40 am | Free works: movies, music, books (4.7) |
| `series-populaires` | every morning, 5:40 am | Hit shows of the moment, if enabled (4.4) |
| `series-vo` | every morning, 6:20 am | Shows with no French version switched to subtitled original (4.3) |
| `films-rangement` | every 15 min | Movies filed by genre, under their French title (4.7) |
| `arrmada-stockage-migration` (root) | on demand | Everything on the NAS: moving the server's media to the NAS (4.11) |
| `livres-rangement` | every 30 min | Book genres in French; Bibliothèque folder by genre then author (crew manual, 7) |
| `torrents-menage` | every day, 6:15 am | Removes torrents that are done sharing (4.6) |
| `partage-ratio` | every 15 min | Minimum seeding and target ratio on private trackers; pauses autobrr when space runs short (4.13) |
| `decouvertes-musique` | every day, 6:40 am | Music discoveries (crew manual, 6) |
| `disque-sante` (root) | every day, 7 am | Disk health (5.5) |
| `disque-test` (root) | Sunday, 3:30 am | Short disk test; long test on the first Sunday of the month (5.5) |
| `stack-update` | Sunday, 4 am | Service updates, checked, with rollback (5.2) |
| `arrmada-sauvegarde` (root) | every night, 2:30 am | Backup of the configuration (5.3) |
| `arrmada-navire-verifier` (root) | every night, between 3:30 and 4 am | New version of ArrMada? Installed on its own after the `ARRMADA_MAJ_AUTO` delay (a week by default; never on Sunday, nor during a pause) (5.2) |
| `arrmada-theme-saison` (root) | every day at 0:05 and 12:05 | Seasonal theme of the login page: snow, pumpkins, April fool's fish, then the chosen theme (`THEME_SAISONS`) |
| `arrmada-redemarrage-nuit` (root) | every night, 3:15 am | Restarts the server, only if a system fix requires it (5.2) |
| `arrmada-bilan` (root) | every day, 7 am, and at start-up | Health check for the Ship's health card (5.5) |
| `debit-auto-mesure` | Monday, 3:40 am | Measures the line's speed |
| `prowlarr-entretien` | Monday, 5:30 am | List of search sites (4.13) |
| `arrmada-reglages`, `arrmada-alimentation`, `arrmada-stockage-demande`, `arrmada-nas-sonde`, `arrmada-bilan`, `arrmada-navire` (root), `stack-maj-demande` | on demand | Settings page buttons: apply, shut down, eject, run the health check again, install an update, update ArrMada or go back |
| `tv-freebox` (root) | all the time | Live TV, with a Freebox |
| `tv-internet` (root) | every morning, 5:20 | Live TV over the Internet: channel list, tests, guide |

Tasks without a « root » mention belong to `user`: `systemctl --user list-timers` (as `user`) lists them.

Table: Commands and files installed by the script

| Item | Role |
|---|---|
| `appareils`, `arrmada-doctor-doctor` (shortcut `arrmada-doctor`), `arrmada-maj`, `arrmada-navire`, `arrmada-redemarrage-nuit`, `arrmada-sauvegarde`, `stack-diag`, `arrmada-stockage`, `arrmada-nas`, `disque-sante`, `ip-reservee` | The captain's commands (root), in `/usr/local/sbin/` |
| `/srv/containers/scripts/alerte.sh` | Sends an alert on every channel set: `alerte.sh "Title" "Message"` |
| `/srv/containers/scripts/alertes-apprise.txt` | Addresses of the other alert channels (`user` only) |
| `/srv/containers/scripts/maj/` | Updates: log, apps in degraded mode, last three settings backups |
| `/etc/arrmada/` | Settings of the Settings page, storage and NAS (credentials: root only) |
| `/var/lib/arrmada/` | Adopted USB disks, books already copied from the NAS |
| `/var/log/arrmada-reglages.log` | Settings page log (root only) |
| `/var/log/arrmada-shellcheck.log` | Code review at each run (shellcheck): the generated scripts (the whole script is reviewed by GitHub, too memory-hungry for a small PC); empty when all is well |
| `/srv/containers/homer/` | Home page files, icons, and a copy of the manuals (`doc/`) |
| `/etc/samba/smb.conf` | « Livres », « Bibliothèque » and « Musique » network folders (rewritten at each run of the script) |
| `/etc/update-motd.d/20-arrmada`, `/etc/issue` | Terminal welcome message and login screen |

## B. End-to-end tests

Each test sends a **real free work** through the whole chain and checks that it comes out with its metadata. Nothing is simulated: an unreachable source (a free-works site that is down) does not fail the test: it is marked ⏭️ « sauté » (skipped) and counted apart, since the server is not to blame. The works are then deleted, except those already in the library.

Table: End-to-end tests and free works used

| Chain tested | Work | Licence | Checks |
|---|---|---|---|
| VPN and download | *Big Buck Bunny* (Blender Foundation, 2008), torrent | CC-BY | qBittorrent goes out through the VPN's IP (no leak); data really received |
| Jellyfin | *Elephants Dream* (Blender Foundation, 2006), 480p, 99 MB | CC-BY 2.5 | scan, playing the file, online identification (TMDb details, year 2006, summary) |
| Navidrome | *Monkeys Spinning Monkeys* (Kevin MacLeod) | CC-BY 4.0 | scan and playback via the Subsonic API, tags (album, year, genre, duration), artist info online |
| Calibre-Web | *Le tour du monde en quatre-vingts jours* (Jules Verne), Project Gutenberg no. 800 | public domain | drop via the « Livres » network folder, automatic import, author and language read from the EPUB, presence in the OPDS catalogue |
| Invidious | *Big Buck Bunny* on Blender's YouTube channel | CC-BY | 1080p stream offered and downloaded at a good speed |
| MeTube | *Big Buck Bunny* on Blender's YouTube channel | CC-BY | MP3 download, title, artist and cover in the file, arrival in Navidrome |

**YouTube is spared.** Asked too often, it takes the home's address for a bot and cuts off Invidious and MeTube for the whole crew. These two tests therefore run once a day at most, successful or not, even with the « Full tests » button; after a successful run, they only run again if MeTube or Invidious changes version. To force a new run: `sudo rm /var/lib/arrmada/essai-youtube`.

Other checks are added, with no work to send on a voyage:

- **the NAS collection**, if there is one: each folder is mounted, read-only, and visible in Jellyfin or Navidrome;
- **storage**: each extra disk is part of the hold, a written file lands on the priority disk;
- **FlareSolverr and Prowlarr search**, the \*Arr's health and Seerr's links;
- **the Settings page**: options served, a forged request refused, monitoring active (without a real request, which would run the script again).

The works' addresses are set at the top of section 8b of the script (`E2E_FILM_URL`, `E2E_MUSIC_URL`, `E2E_BOOK_URL`, `E2E_METUBE_URL`).

## C. Glossary

This manual's technical terms, in everyday words.

**A – C**

- **Automatic / Expert mode**: the Settings page display (4.10), which hides or shows the advanced settings. Nothing to do with a setting's `auto` value, which means « depending on the machine ».
- **API**: the door a program opens to other programs; that is how the services talk to each other.
- **Apprise**: a multilingual postman: give it an address (`mailto://…`, `tgram://…`, `discord://…`), and it carries the message by e-mail, Telegram, Discord or a hundred other messaging services.
- **\*Arr** (Radarr, Sonarr, Lidarr, Prowlarr, Bazarr): the deckhands in the shadows who search for, download, rename and file movies, shows, music and subtitles. Their « arr » name is the pirate's cry, hence the ship's name.
- **Authentik**: the gangway's guard. It checks who you are only once, then opens every service to you (see *SSO*).
- **Captain**: in this manual, the person who installs and maintains the server. The **crew** is the rest of the family.
- **Cloudflare**: a bouncer in front of many sites, who filters robots (« Let's check you are human ») and therefore blocks Prowlarr, except with **FlareSolverr**, a screenless browser that passes the check in its place (4.13).
- **Container**: a watertight box where a service runs with everything it needs. If one service sinks, the others sail on.

**D – I**

- **Debian**: the server's operating system, free and known for its sturdiness.
- **Degraded mode**: an app keeping its version, the new one waiting for your go-ahead (5.2).
- **DHCP**: the router's service that gives each device an IP address (and a DNS). A **static lease** (reservation) always gives the server the same one.
- **DNS**: the network's directory, which translates a name (`jellyfin.jollyrogerNN.home`) into an IP address. The server's one also refuses ad addresses.
- **E-reader**: an electronic-ink tablet made for reading books (Kobo, Kindle…).
- **Fallback address**: a service address that works without DNS, of the form `http://192.168.1.X:81xx`. The home page uses it on its own when a device does not use the server as DNS.
- **File system**: the way a disk stores its files: **ext4** (Linux, recommended), **exFAT** and **NTFS** (readable on Windows and Mac), **FAT32** (old, 4 GB per file at most).
- **Firewall**: the gangway's guard, who decides which devices get in, and through which door (see *Port*).
- **Gluetun**: the VPN's doorman: downloads go out through the tunnel, and stop dead if it drops.
- **Hard link**: a second label on the same file, without a copy. A movie filed this way only takes up its space once, even while it is being shared.
- **Health check**: the ship's doctor's daily round (`arrmada-doctor-doctor`, a nod to Iron Maiden): each point of the server, OK, to watch or failing, with the remedy.
- **`.home`**: the address ending of the **services** (`jellyfin.jollyrogerNN.home`…), answered by the server's DNS: the device must use it (crew manual, 1), and gains one name per service and single sign-on.
- **Homer**: the home page, with its cards and their green, orange or red lights.
- **Hostname**: the machine's name (`jollyrogerNN`), from which all its addresses derive.
- **Indexer**: an online catalogue that knows where to find a movie, a show or an album; Prowlarr queries them for the other services.
- **IP address**: a device's « street number » on the network (`192.168.1.10`), given by the router.
- **IPv4 / IPv6**: two generations of IP addresses (`192.168.1.10`, or a long string of digits and letters). They live side by side, and IPv6 sometimes acts up (3.6).

**L – P**

- **LAN** (local network): the devices connected to the router, over Wi-Fi or cable. The opposite: the Internet, the open sea.
- **Light**: three meanings not to mix up. The **light version** (`LIGHT_MODE`, 4.7) removes apps on PCs with little memory; **light 720p** is the Mini tier's movie quality (4.5); **reduced quality** takes over near a full quota (« ArrMada Économe » profile, 4.5).
- **`.local`**: the name a machine announces itself under on the home network (**mDNS**, or *Bonjour*; Avahi on the server). `jollyrogerNN.local` is the ship in person (home page, Livres folder, SSH): no setting, but only one name per machine.
- **MAC address**: the network card's serial number, burnt in at the factory. The firewall uses it to recognise a device whose IP address changes.
- **Merged hold** (*pool*): the server's disk and the **extra disks** (USB disks, a NAS folder), seen by the apps as one big folder thanks to **mergerfs** (4.11). Each file lives on a specific disk, without you having to know which.
- **Metadata**: what describes a work: title, year, poster, summary, cover, author.
- **Mounting / ejecting a disk**: attaching it to the server to read its contents (opening the drawer); detaching it properly before unplugging it. Unplugging without ejecting is jumping ship without telling the crew.
- **Multiposte**: the Freebox service that shares TV channels on the network: Jellyfin's live TV.
- **NAS**: a storage box (or a PC) that shares its disks on the network (Synology, QNAP, the Freebox…).
- **NFS**: the file sharing of Linux machines and most NAS, light and fast; an « NFS export » is a folder shared that way.
- **No-log**: a VPN that keeps no trace of its customers; some have proved it (court, audit), others claim it.
- **OPDS**: a book catalogue that e-readers and reading apps browse to download straight from the server.
- **OpenVPN / WireGuard**: two VPN tunnel « languages ». ArrMada uses OpenVPN, offered everywhere with a plain user name and password.
- **Peer**: another computer sharing the same torrent; you swap pieces with it.
- **Pi-hole**: the server's DNS, which throws ads overboard before they reach your screens.
- **Podman**: the software that runs the containers, here *rootless*: without administrator rights, one more precaution.
- **Port**: a numbered door of a machine: a single IP address, lots of doors (`8096` for Jellyfin).
- **Port forwarding**: a door opened at the end of the VPN tunnel, through which the other peers come to share. Without it, torrents are slower.

**R – S**

- **Ratio**: for a torrent, what you sent back divided by what you received; 1 = « I gave back as much as I took ».
- **Read-only**: you look, without ever changing or deleting. That is how a NAS collection is mounted.
- **Rollback**: putting an app back to its previous version and settings, when the new one does not start.
- **Root**: Linux's administrator account, which has every right.
- **Script**: a list of instructions run one after the other. Here, a single script installs and updates the whole ship.
- **SDH**: subtitles « for the deaf and hard of hearing »: the dialogue, but also sounds, music and who is speaking (« [door slams] »).
- **SFTP**: file sharing through SSH, encrypted; one of the three languages ArrMada speaks with a NAS, with SMB and NFS.
- **SMB / Samba**: Windows file sharing, understood by Macs and NAS; « Livres », « Bibliothèque » and « Musique » are SMB shares, served by Samba.
- **SSD**: a fast, silent disk with no moving parts: ideal for the system; movies prefer a big disk.
- **SSH**: a way to drive the server remotely by typing commands, from another computer.
- **SSO** (*Single Sign-On*): one user name and one password for every service.
- **Stream**: a video or piece of music sent bit by bit as you watch it.

**T – V**

- **Tailscale**: the captain's secret passage, a private, encrypted tunnel to maintain the server remotely, without opening anything on the Internet.
- **Tier**: Mini, Économe, Normal, Généreux or Archive, chosen from the disk size. The same tier sets the storage policy (quality, clean-up, quotas, 4.5) and the private-tracker sharing policy (4.13).
- **Timer**: an alarm clock that starts a task at a set time (clean-up, music discoveries…).
- **Torrent**: a download in small pieces received from lots of people at once, and shared again in turn; the **tracker** puts them in touch.
- **Traefik**: the harbour's switchman: every `*.jollyrogerNN.home` address arrives at it, and it sends each one to the right service.
- **Transcoding**: converting a video on the fly into a format the screen can play; the graphics card takes care of it.
- **VPN**: an encrypted tunnel to a distant server; torrents go through it, and do not seem to come from your home.

## D. ArrMada and HolyArrs: two ships, two ways of sailing

*As of 20 November 2026.* [HolyArrs](https://github.com/HolyArrs/HolyArrs) aims at the same goal as ArrMada (a server that finds, downloads and files movies, shows and music on its own), but differently:

- **HolyArrs is an app**: a single program, written in Go, replaces Sonarr, Radarr, Lidarr, Bazarr, Prowlarr and Seerr. It plugs into what you already have: downloader, Jellyfin or Plex, VPN.
- **ArrMada is a complete ship**: a PC running Debian, a script, and the whole digital home set up in advance, with apps proven for years.

![On the left, ArrMada: a single PC, everything set up by the script. On the right, HolyArrs: an app that plugs into what you already have; the dotted frames are yours to provide.](ArrMada_Documentation_images/arrmada-holyarrs-en.svg "ArrMada and HolyArrs")

Table: ArrMada and HolyArrs in short

| | ArrMada | HolyArrs |
|---|---|---|
| Installation | A script on a dedicated PC (Debian, Ubuntu, Fedora or AlmaLinux), everything sets itself up | A container (Docker, Unraid, Synology…), then a wizard |
| Resources | Some thirty containers, 8 GB of RAM recommended (light version below that) | About 100 MB of RAM announced |
| On top of the *Arr | Leak-free VPN, ad blocker, firewall, single sign-on, Jellyfin, Navidrome, books, YouTube, extra disks, clean-up, home page and Settings page for the family | Yours to provide; music in progress |
| Maintenance | Checked updates and automatic rollback, daily health check, tests at each run | `doctor` command, rollback in one command |
| Strengths | Everything linked from installation; no dependency on a third-party server | Five-minute trial, signed releases, 44 languages, a real community |
| Maturity | Personal project, a single captain, French-speaking | 2,400 stars, young and very active (nine releases in five days) |

HolyArrs figures: its GitHub repository. **ArrMada's limits**: 24,000 lines of Bash tied to their captain, a whole machine, some thirty containers, and dependency on the original apps.

**Which to choose?** HolyArrs if you already have a NAS, Plex or Jellyfin and a downloader, or to try in five minutes. ArrMada if you start from scratch with a PC and want the whole digital home ready to use, VPN included, that the family uses without help. And if HolyArrs matures, it could one day replace the \*Arr on board.

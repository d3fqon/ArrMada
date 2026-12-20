---
titre: ArrMada
sous-titre: Captain's manual
description: Installing, running and maintaining the ship
version: 20 December 2026 (v1.9.0)
contexte: Turning a PC into a self-running media centre
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13 (Trixie) · rootless Podman
---

# Introduction

ArrMada is a family media server: movies, shows, music, books and ad-free YouTube, with a single account, on a Debian 13 machine and with a single install script (`Projet_ArrMada_deploy-stack.sh`).

> 🦜 **A word from the parrot about this translation.** The author is not bilingual, though dreaming of chatting in every language of the seven seas. Only the French manuals come from the author's own quill: this English one is mostly a machine translation, partly proofread by the author, who, once again, is not fluent enough to vouch for every word. If a sentence sounds like a parrot repeating what it overheard in port, now you know why: corrections are most welcome on the project's repository.

> ⚓ **A manual that speaks sailor.** Like the crew's, this manual runs with the sea metaphor: the server is a **ship** (each machine a *Jolly Roger* of the fleet), the administrator its **captain**, the family the **crew**, the disk the **hold**, the VPN a **flag**, and breakdowns are **damage**.
>
> These images make technical notions easier to picture, without losing any precision: the exact term is always given alongside, and the glossary (appendix C) explains them. The origin of the word « pirate » is told just after.

> 🇫🇷 **A French ship.** ArrMada was born in France and is set up for a French-speaking home: movies in their French version, French subtitles, French radio stations and authors, settings and file names in French. The setting names (`VPN_USER`, `TELECHARGEMENTS`…) and the server's own messages stay in French; this manual gives their meaning, and the Settings page shows every setting in English. Screenshots show the French interface.

This is the **captain's** manual, for the person who installs and maintains the server: architecture, installation, settings, maintenance, troubleshooting and security. The family, the **crew**, has its own manual, shorter and without jargon: the *Crew manual* (*Online manual* menu of the home page). Chapter 1 sums it up. A word escapes you? The **glossary** (appendix C) explains it. And to place ArrMada among other projects of the same kind, appendix D compares it with HolyArrs.

> The addresses in this manual are written for a typical ship, `jollyrogerNN`, with IP address `192.168.1.X`. On your server, replace `jollyrogerNN` with its name (command `hostname`, e.g. `jollyroger01`) and `192.168.1.X` with its IP address (command `hostname -I`, also shown by the welcome message at each login).

## Where does the word « pirate » come from?

**A word that means « to try ».** « Pirate » comes from the Latin *pirata*, itself taken from the Greek *peiratês*, built on *peira*, « the trial, the attempt ». The same root gave **experience**, **expert** and **empirical**. Originally, the *peiratês* carried an almost noble, almost heroic meaning: the daring one, the valiant venturer who defies fate, takes huge risks and faces danger to force their luck. A figure of initiative against the established order.

**A meaning turned upside down.** Around 1700, the word tips over. States need to secure their colonial empires and trade routes: they turn these adventurers into criminals, and « pirate » becomes a synonym for sea robber. Their law-abiding cousin, the **privateer**, did the very same job, but with an official licence.

**A trace of the original meaning.** Popular culture has kept something of it. The pirate of novels and films, the one from *Treasure Island* or *Pirates of the Caribbean*, fascinates precisely because they still embody absolute freedom, defiance and a taste for adventure, far from conformity. In the 20<sup>th</sup> century, the word even finds its daring sense again: pirate radio stations, pirate parties, and computer people who « hack » a machine to make it do better.

> The ArrMada boards no galleon. Its only attempt, in the Greek sense of the word, is to do a lot with little: a simple PC, a single script and a whole family on board.

The very name ArrMada, its winks and its *Jolly Roger* ships are told at the start of the *Crew manual* (« Why « ArrMada »? »): the whole family gets to enjoy them.

## The logbook: where the idea came from

**Around 2017-2018, a message in a bottle.** The captain discovers Jellyfin. The software already does almost everything: it sorts the movies, shows them on every screen in the house, remembers who watched what and where everyone stopped. It is missing only one deckhand: someone who would go and fetch the latest releases on their own. The idea is written down, then forgotten at the bottom of the hold. The captain does not know yet that these deckhands already exist: the \*Arr family.

**2026, the map found again.** The idea comes back to the surface. This time, the captain has a first mate on board: an artificial intelligence. It helps refine the plan, discover the tools that already exist, write the script and put it to the test on a real ship, port after port. Each new feature goes through the same routine: idea, script, sea trial, fix.

**What changed along the way.** The starting idea fitted in one line: movies that arrive in Jellyfin on their own. Today the ship has some thirty deckhands: music, books, ad-free YouTube, an ad blocker for the whole house, a firewall, single sign-on, disks and NAS, watched updates, and a settings page so the script never needs opening again.

**Late 2026, another flag on the horizon.** The captain's colleagues spot HolyArrs, a recent project born of the same dream, but built quite differently. The comparison is in appendix D. It has already brought five ideas aboard: the health check, alerts on other channels, the list of outside contacts, watched updates and the night-time restart.

## The pirates' code: the licence

> « The code is more what you'd call guidelines than actual rules. » — *Pirates of the Caribbean*

At first, the captain had a soft spot for the **WTFPL** (*Do What The F\*ck You Want To Public License*), the shortest and most outspoken licence in the world: « do what you want with it ». What remains of it is this wink, which has no official value:

> **BLACK FLAG LICENCE — « Do what you want with it, ship's boy »**
>
> **Article 0.** You do what you want with this script: copy it, change it, share it, hoist it to the top of the mast.
>
> **Article 1.** The captain declines all responsibility if your server sinks, if your disk takes on water or if the parrot repeats your password.
>
> **Article 2.** If it was useful to you, an « Arrr! » on the repository is always appreciated.

But a flag that is too free lets anyone repaint the ship and sail off with it. The final choice is therefore sturdier:

- **the script: GNU GPL version 3** (`LICENSE` file). Anyone can use it, change it and share it, but a modified and redistributed version stays under the GPL, sources included: improvements do not vanish into a corner, they stay visible and can come back aboard;
- **the manuals and diagrams: CC BY-SA 4.0** (`LICENSE-DOCS` file), with the same logic: reusable, crediting their origin and under the same licence. The screenshots show apps and movie posters which remain their authors' property;
- **three extra conditions**, allowed by section 7 of the GPL (`NOTICE` file): keep the author's name (d3fqon), display « Based on ArrMada, created by d3fqon » with the project link in a fork, and keep the « ArrMada » mention where it is displayed (home page footer, end-of-install summary, Support page); mark a modified version as such; and do not reuse the ArrMada name or logo for a fork, which takes another name while crediting its origin.

Why this choice:

1. **No warranty, in black and white**: the GPL clearly says the software is provided « as is » (sections 15 and 16), which the WTFPL does not say. Article 1 of the black flag, legal version;
2. **Crediting the author** remains mandatory;
3. **No disguised pirate ship**: no free licence forbids copying the project, but a public copy must stay open, change its name and credit ArrMada. The captain far prefers feedback, ideas and fixes proposed on the repository: that is how the project gets better.

The apps ArrMada installs (Jellyfin, Radarr, Traefik…) each keep their own licence.

**Supporting the project**: see chapter 8.

**Warning.** ArrMada is not a download tool: it is an installation and configuration script. It provides, hosts and lists no works, and invents no software: it installs free and legal building blocks published by their authors (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), presets them and makes them work together. The **copyright-free mode** (no VPN, no torrents) is legal out of the box: your own disks and files, and public-domain or freely licensed works (Creative Commons, Project Gutenberg, Internet Archive…), which the free catalogue adds on its own (4.7). **Torrent downloads** are an option, under your sole responsibility: turned on, they fetch what the family asks for and, with automatic downloads, the new releases the ship goes after on its own (hit movies, followed artists and authors); it is up to you to keep only what you have the right to download. Downloading or sharing a copyrighted work without its rights holders' consent is **illegal** in France (Intellectual Property Code, checks by the Arcom) as in most countries; a torrent also shares what it receives (making available), the private-copy exception does not cover an unlawful source, and a VPN protects privacy without making legal what is not. The software is provided « as is », without warranty.

## The crew

Each service has its post on board. No need to know them all: the family usually only meets the screening room, the ship's drum and the library.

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
| The interpreter | Bazarr | French subtitles, deaf and hard-of-hearing first |
| The supercargo | cross-seed, autobrr | Look after the ratio on private trackers (4.13) |
| The spyglass | Invidious | YouTube without ads or tracking |
| The cabin boy | MeTube | Brings a video or its music aboard |
| The seagull hunter | Pi-hole | Silences ads across the whole network |
| The ship's doctor | Uptime Kuma | Takes each service's pulse |
| The carpenter | Portainer | Restarts or inspects a service |
| The gangway guard | Appareils (devices) | Chooses which devices are allowed aboard |

## The ship in cross-section

A ship is like an iceberg: you only see the top. On **the deck**, the crew: the home page, the movies, the music, the books. In **the hold**, a small troop works day and night without ever asking for a break or for rum: it searches, downloads, sorts, subtitles, keeps watch and cleans up.

![The ship in cross-section. At the top, what the crew sees; at the bottom, behind the scenes. In red, a movie's voyage: (1) requested in Seerr, (2) ordered by Radarr, (3) searched for by Prowlarr, (4) downloaded by qBittorrent under a neutral flag (VPN), (5) stored on the disk, (6) ready to watch in Jellyfin. Music and books follow the same path to Navidrome and Calibre-Web.](ArrMada_Documentation_images/navire-en-coupe-en.svg "The ship in cross-section: deck and hold")

To watch a movie, the crew only needs the deck: ask for it, go and make a coffee, and it shows up in Jellyfin. For anyone who wants to go down into the hold, chapter 2 gives the guided tour (2.1).

## Below deck: everything the script does for you

Installing some thirty services is easy. Making them **work together** usually costs whole evenings: linking each app to the others, creating the same accounts ten times, tuning every option. ArrMada does all of that on its own. A jargon-free overview; the details follow, chapter by chapter.

**A crew that already knows each other.** The script installs each service, sets it up and introduces it to the others: search, download behind the VPN, filing, arrival in Jellyfin, Navidrome or Calibre-Web. Movies in French, good-quality music, radio stations, YouTube channels: nothing to click.

**One account, one key.** One account and one sign-in for **every** service, password-free family profiles in Jellyfin. The password changes everywhere with a single command (5.4).

**Everything stays in sync.** Run as many times as you like, the script **checks, completes and fixes**, without breaking or duplicating anything. Rename the server, add a family member, switch to 1080p: change the setting, and **the whole fleet follows**.

**Settings within a click.** The **Settings** page (4.10) gathers the options as switches and menus, checks each request and runs the installation again while showing its progress. The firewall is driven the same way, device by device (4.2).

**A ship that maintains itself.** It adds the movies currently showing, cleans up starting with the turkeys nobody watched, and examines its disks every morning (4.4 to 4.6). Updates: Debian every morning, the services every Sunday, after going **through customs**; at the slightest doubt, the app keeps its version and waits for your go-ahead, and one that fails to restart rolls back on its own (5.2).

**A ship's doctor.** Every morning, a **health check** says what is fine and what is wrong, with the remedy. If something goes wrong, an **alert arrives** on the phone, by e-mail, Telegram or Discord (5.5).

**Suited to the machine.** On an old PC, the script picks a **light version** on its own; on a recent machine, it turns on hardware video conversion. A **deaf and hard-of-hearing** mode adds French subtitles everywhere, and a **demo mode** fills the server with copyright-free works to show it around.

**A secret passage that never rusts.** The captain, and only the captain, reaches the ship from anywhere (Tailscale). Not a back door: the captain's private gangway, from which they inspect the hull and prevent damage without spreading panic on deck.

**A plan B for every device.** A router that forces its own DNS, a badly set phone? The home page notices, device by device, and goes through fallback addresses until the device is set up properly.

**Free, the 1337 box.** In hacker speak, « 1337 » reads *leet*: the elite. Behind a Freebox (the router of the French provider Free), ArrMada gives everything: a single setting in Freebox OS, and **ads are blocked on every device**, **the service addresses work everywhere** (3.6), and **live TV** arrives in Jellyfin, guide included, with no aerial or subscription. Elsewhere, everything works too: minus the TV, and with a small detour for the DNS.

**A hold that grows.** Disk full? A USB disk marked with an `ArrMada` folder, or a folder on a NAS, joins the hold in a few seconds; the apps see one big library. Eject with a click, and shut the server down with a button, without screen or keyboard (4.11).

**And it tests itself.** Each run ends with **some thirty tests** using real copyright-free content: a torrent goes through the VPN without betraying the house, a movie arrives in Jellyfin, an album in Navidrome… then everything is erased (appendix B). The code is checked by shellcheck. If the captain sleeps soundly, it is because the ship has already done its sea trials.

# The captain's guide

Good news: **almost everything happens on its own**. Day to day, the captain only needs two things:

- the **Settings** page (4.10), to change an option with a click, without opening the script;
- the home page's **status bar**, to see at a glance whether all is well.

The rest of this manual is for installing the server the first time, then for understanding or repairing when something goes wrong. One rule to remember above all: **when in doubt, run the script again**. It checks and repairs everything, without ever breaking anything.

## 1. The deck: what the crew sees

The family has its manual, the *Crew manual*, opened by the **Online manual** and **PDF manual** menus of the home page (the Administration page offers this one instead). It fits into eleven short chapters. Here is what they cover, and what the captain sets for them. The home page also exists **in English**: shown straight away if the browser is set to English, and switched by hand with the language list next to the theme button (choice remembered for a year on the device). The manuals exist in English too: the English home page links to them. The crew manual is also translated into German, Spanish, Italian and Brazilian Portuguese: with those presets (`LANGUE`), the English home page, the one browsers not set to French see, opens the manual in the crew's language.

Table: The crew manual and what the captain sets for it

| Crew chapter | What you learn there | What the captain sets |
|---|---|---|
| 1. Opening the home page | the single address, normal and fallback mode | the router's or devices' DNS (3.6) |
| 2. The home page | cards, lights, status bar, menus, the Deck | the Settings page (4.10), the interface (1.3) |
| 3. Signing in | the single account, changing your password | accounts and passwords (4.8, 5.4) |
| 4. Jellyfin | profiles, apps, subtitles, live TV | personal accounts (4.8), subtitles (4.7), Freebox TV (3.6) |
| 5. Seerr | requesting a movie, what happens next | quality and language (4.3) |
| 6. Navidrome | music, radio, apps, discoveries | followed artists, quality, sound analysis (4.7) |
| 7. Books | reading, requesting, dropping your books, followed authors | followed authors (4.7), Kobo sync, books from a NAS (4.11) |
| 8. Invidious | YouTube without ads | preset channels, sign-ups (4.7) |
| 9. MeTube | keeping a video or its music | nothing |
| 10. From outside | taking movies on holiday | Tailscale, for the captain only (3.7) |
| 11. Something does not work? | common failures | full troubleshooting (6) |

### 1.1 The Administration page and the captain's account

The home page's **Administration** menu keeps the captain's tools apart (Settings, Devices, Authentik, Pi-hole, check-up, disks, monitoring, Prowlarr, qBittorrent, and Bazarr or autobrr when installed), with the same lights as the home page: the home page stays the family's. The **Check-up** card shows the latest health check at a glance (green, orange or red light, points to look at) and opens the 🩺 Ship's health card of the Settings page. Its menu offers this manual, online and as PDF, instead of the crew's.

![The Administration menu: the captain's tools, grouped by theme, with the same lights as the home page.](ArrMada_Documentation_images/administration.png "The Administration page")

The **Authentik** card of the **Administration** menu opens the dashboard; your own account is one click away (*User interface* button).

### 1.2 What the crew does not see

The crew manual deliberately stays simple. The details it leaves out:

- **How the disk is organised.** Each movie is stored in its genre's folder, under its French title: `films/Animation/Le Voyage de Chihiro (2001)/Le Voyage de Chihiro (2001) - Bluray-1080p.mkv`. No more `[ Torrent9.red ] Le.Brio.2017.FRENCH.720p…` lying around the hold like badly stowed barrels. Shows follow the same order: `Bref. (2011)/Saison 01/Bref. - S01E05 - …mkv`. In Jellyfin, nothing changes: a single « Films » library, filtered by genre as before.
- **Navidrome's plugins.** Their settings are in Navidrome, **Plugins** menu (admin account). A plugin switched off or set by hand stays as you left it.
- **Sound analysis (AudioMuse-AI).** The script installs it on its own if the machine can afford it: a processor with AVX2, 4 cores, 12 GB of memory (8 for the analysis, the rest for the other services). Otherwise it does without and says so in its report. Setting `AUDIOMUSE` (Settings page, Music section, Expert mode): `auto`, `true` (forced, even without AVX2: experimental and slow) or `false`. The mood plugin is not offered: you would have to build your own analysis service, and AudioMuse-AI's mood playlists do the same job.
- **MeTube's videos** stay on the server, in `/srv/media/youtube`.

### 1.3 The Deck: the unified interface

Not to be confused with the ship's deck: **The Deck** (« Le Pont » in French), with capitals, is a dark, streaming-platform-style interface that gathers what the family watches and listens to. The home page puts forward the movie to resume (large poster), recent movies, shows and albums, then the household apps (Jellyfin, Navidrome, Calibre-Web, Invidious, MeTube, Seerr, Bindery); the Movies, Shows, Music (albums or artists) and Books (Calibre library, mounted read-only) tabs browse the whole library, Discover searches and requests. Server tracking (downloads, calendar, app status) sits in the « More » menu, along with **Help** (the classic home page's quick help: first steps, mobile and e-reader apps with addresses to copy, crew manuals in all their languages) and, for the captain only (« authentik Admins » group), **Administration**: the same cards as Homer's Administration page (Settings, Devices, Authentik, Pi-hole, Health check, Disks, Uptime Kuma, Portainer, Prowlarr, qBittorrent, autobrr, Bazarr, plus Radarr and Sonarr) and the captain's manual. The Deck fits every screen, from a small phone (320 px) to a 4K TV (everything gets a little bigger there). Logo, ship name, weather and server gauges (VPN, disk, CPU, RAM, refreshed every minute; red above 90 % or with the VPN down; hidden from guests) are those of the classic home page. The Deck reads Jellyfin, Navidrome, Seerr, Radarr, Sonarr, Lidarr and the torrent client through their APIs, with each person's Jellyfin account (parental controls apply). “Play” starts the movie inside the Deck itself, full screen: the Deck asks Jellyfin how to play it with that person's account (parental control included), relays the stream without ever handing the key to the browser, transcodes when the browser can't play the file, and gives the position back to Jellyfin. “View details” opens Jellyfin. An album plays inside the Deck too: a small player bar stays at the bottom while browsing (and on the phone's lock screen); the Deck relays the file from Navidrome, or an MP3 transcode when the browser can't play the original. A book has its own sheet: PDF opens in the browser, EPUB and other formats download for a reading app. Navidrome and Calibre-Web are still there for everything else (playlists, e-reader, OPDS), and the crew can always go back to the cards.

`INTERFACE` setting (Settings page, *Family* section):

Table: The three interface settings

| Value | What the family sees |
|---|---|
| `unifie` (default) | The Deck, at http://pont.jollyrogerNN.home and at the bare address http://jollyrogerNN.home. The Homer home page stays at http://jollyrogerNN.local and at the IP address |
| `classique` | the Homer home page everywhere; the Deck stays reachable through its card and its address |
| `sans` | no Pont at all (nothing installed) |

- **Per device**, everyone chooses in the Deck's settings (*Interface: Unified or Classic*); the choice is kept in the browser.
- **Accounts** come from Authentik: everyone sees their own Jellyfin (same name required). A member without a Jellyfin account of the same name sees no profile: no fallback to another account, to protect the children's. Only administrators can pause or delete a download.
- **The apps' keys** stay on the server (`pont/data/services.json`); the browser never sees them. For Navidrome, the script creates a `pont` account, not an administrator, with a random password.
- **In fallback mode** (DNS not set up), the Deck answers on port 8120, behind the browser's sign-in window (admin account).
- **Not in the light version**: it needs Authentik. The `pont/` folder must sit next to the script (it is in the release archive); without it, the script warns and moves on.
- **Another torrent client**: ArrMada only installs qBittorrent, but the Deck can read a Transmission or Deluge installed separately (`PONT_TORRENT_KIND`, `PONT_TORRENT_URL`, Expert mode).

**The Guest: for friends passing by.** `INVITE` setting (*Family* section, on by default): an **🧭 Enter as a guest** button under the sign-in form opens the Deck without a password. The Guest watches movies and shows, listens to music and reads the books already aboard, nothing more: no Discover or requests, no server tracking, no settings, no Help; among the apps, only Invidious (outside Authentik anyway); and nothing is kept (no “Resume”, no position saved in Jellyfin, every movie starts from the beginning). The **Sign in** button, top right, goes back to the normal sign-in.

- **How it is locked.** The Guest has no Authentik account: the button sends them to `pont.jollyrogerNN.home/invite`, where the Deck sets a cookie; with it, Traefik uses a the Deck route without Authentik, and the Deck only answers playback requests there (everything else is refused by the server, not just hidden). No other app has such a route: Jellyfin, Seerr, Radarr, qBittorrent… stay closed to the Guest. The device does not know the domain (a box that forces its own DNS)? Same door through the fallback address: `http://server-IP:8120/invite`, no password, still read-only. The rest of port 8120 asks for the shared password, and then opens the Deck as `admin`: do not save it in the browser of a device you lend.
- **What they see** goes through a separate Jellyfin account, « Invité » (« Guest » on an English ship; hidden from the sign-in screen, random password thrown away at once): to hide movies from the children's friends, give it parental control in Jellyfin, as for a child.
- **At home only.** On an ArrMageddOn exposed to the Internet, `INVITE` is switched off automatically. `INVITE=false` removes the button and the route, and disables the Jellyfin account (without deleting it).

**The sign-in page changes clothes.** `THEME_CONNEXION` setting (*Family* section): eight themes for the Authentik page, from *Navire* (Ship, the original treasure map) to *OLED* (deep black), by way of *Brume* (Mist), *Lanterne* (Lantern), *Minuit* (Midnight), *Braise* (Ember), *Forêt* (Forest) and *Épure* (Plain). Applied the next time the script runs. A stylesheet set by hand in Authentik takes precedence.

## 2. Architecture

### 2.1 Overview

![Overview: the entry points, Traefik dispatching the web traffic, the three families of services (open access, behind Authentik, behind the VPN), the Pi-hole DNS and automatic maintenance.](ArrMada_Documentation_images/architecture-en.svg "ArrMada's architecture")

Four ideas are enough to understand the ship:

- **Each service lives in its own box** (a *container*). All the boxes belong to the user `user`, not to root: the commands that touch them are therefore typed as `user` (5.1).
- **A switchman receives every web address** (Traefik) and sends each one to the right service. Sensitive services go through **identity control** first (Authentik): sign in once, and every door opens.
- **Downloads go out through the VPN.** qBittorrent, Prowlarr and Bindery have no other Internet access: if the VPN drops, they stop instead of going out unprotected.
- **The server is the house's directory** (Pi-hole): it gives the services' addresses and throws ads away.

### 2.2 Services

Table: List of services and their addresses

| Service | Address | Role |
|---|---|---|
| Homer | http://jollyrogerNN.local | Home page, service status |
| The Deck | http://pont.jollyrogerNN.home | Unified interface: movies, shows, music, household apps; server tracking under « More » (1.3) |
| Authentik | http://auth.jollyrogerNN.home | Accounts and single sign-on |
| Jellyfin | http://jellyfin.jollyrogerNN.home | Movies, shows, live TV (Freebox or Internet) |
| Seerr | http://seerr.jollyrogerNN.home | Movie and show requests |
| Navidrome | http://navidrome.jollyrogerNN.home | Music and radio |
| Plex *(optional)* | http://plex.jollyrogerNN.home | Movies and TV shows, with a plex.tv account (4.7) |
| Airsonic *(optional)* | http://airsonic.jollyrogerNN.home | Music, classic interface (4.7) |
| Calibre-Web | http://calibreweb.jollyrogerNN.home | Books |
| Invidious | http://invidious.jollyrogerNN.home | YouTube without ads |
| MeTube | http://metube.jollyrogerNN.home | Downloading a video or its music |
| Radarr / Sonarr / Lidarr | http://radarr. / sonarr. / lidarr.jollyrogerNN.home | Movies / shows / music |
| Bindery | http://bindery.jollyrogerNN.home | Books (following authors) |
| Prowlarr | http://prowlarr.jollyrogerNN.home | Search sites (4.13) |
| qBittorrent | http://qbittorrent.jollyrogerNN.home | Downloads, through the VPN |
| autobrr | http://autobrr.jollyrogerNN.home | Free torrents for the ratio (4.13) |
| Uptime Kuma | http://kuma.jollyrogerNN.home | Monitoring |
| Portainer | http://portainer.jollyrogerNN.home | Restarting or inspecting a service |
| Pi-hole | http://pihole.jollyrogerNN.home/admin/ | Directory and ad blocking |
| Appareils (devices) | http://appareils.jollyrogerNN.home | Who is allowed in (4.2) |
| Réglages (settings) | http://reglages.jollyrogerNN.home | The server's options (4.10) |

Jellyfin and Invidious open without signing in from home. The captain's tools (Settings, Devices, Radarr…) are reserved for administrators.

**Fallback addresses.** When a device does not use the server as its directory (crew manual, 1), the home page opens the services through a fallback address, of the form `http://192.168.1.X:81xx`. They work without any setting, but without single sign-on: each service asks for its password (`admin`). The captain does not need to remember them, the home page takes care of it.

Table: Fallback addresses (without DNS)

| Port | Service |
|---|---|
| 8096 / 32400 | Jellyfin / Plex *(optional)* |
| 8102 / 8103 / 8104 / 8105 | Navidrome / Calibre-Web / Invidious / Seerr |
| 8106 / 8107 / 8108 / 8109 | MeTube / Radarr / Sonarr / Lidarr |
| 8110 / 8111 / 8117 / 8118 | Bindery / Bazarr / Prowlarr / Airsonic *(optional)* |
| 8112 / 8113 | Settings / Devices |
| 8114 / 8115 / 8116 | Uptime Kuma / Portainer / Pi-hole |
| 8080 | qBittorrent |

### 2.3 Locations

Three folders are enough to find your way:

Table: File locations on the server

| Folder | What it holds |
|---|---|
| `/srv/media/` | **The media**: `films` (by genre), `series`, `musique` (music), `livres` (books, filed by Calibre, do not touch), `livres-par-genre` (the same, by genre then author), `youtube`, and `downloads` for downloads in progress. With extra disks (4.11), this folder shows all the disks together |
| `/srv/containers/` | **The configuration** of each service, and `.env.generated`, which holds the generated passwords and keys (back it up, never publish it) |
| `/etc/arrmada/` | **The settings made on the Settings page**, and the NAS credentials (root only) |

The full list of installed files is in appendix A.

### 2.4 The script's map: the ship's building plan

The script has more than 13,000 lines. No need to keep them in mind: you just need to know **in what order it works** and **where to look**. It reads from top to bottom, in 13 parts, each opened by a numbered banner (`# 6. SERVICE SYSTEMD UTILISATEUR`…); `grep -n '^# [0-9]' Projet_ArrMada_deploy-stack.sh` lists them.

![The script in cross-section. In blue, it prepares the machine; in green, it writes the files and tasks; in red, it starts and sets up the apps; in grey, it checks and reports. The two biggest parts are the automatic tasks (6) and setting up the apps through their APIs (8).](ArrMada_Documentation_images/carte-script-en.svg "The script in cross-section")

Table: The script's 13 parts, in the order they run

| Part | What it does | What it leaves behind |
|---|---|---|
| 0. Settings | The Settings page's schema, then the CONFIG: each option with its default value and its explanation. Values chosen on the page (`/etc/arrmada/reglages.conf`) take precedence | Nothing: everything is read at each run |
| 1. System | Debian packages, mDNS (`.local`), firewall, compressed memory, network, disks, logs | The firewall and the `appareils` command |
| 2. Rootless Podman | Prepares the `user` account, which runs all the containers | — |
| 3. Folders and secrets | `/srv/containers` folders, passwords and API keys (created once, then kept), Settings page and its buttons, Tailscale | `.env.generated`, `arrmada-reglages`, `arrmada-alimentation` |
| 3b. Storage | USB disks, extra NAS, a NAS collection, merged hold (mergerfs), « Livres » and « Bibliothèque » shares | `arrmada-stockage`, `arrmada-nas`, `/etc/samba/smb.conf` |
| 4. Pre-configuration | qBittorrent and Pi-hole settings before their first start, terminal welcome message, Homer home page | `/srv/containers/homer/`, `/etc/update-motd.d/20-arrmada` |
| 5. The container plan | Writes `docker-compose.yml`: each service, its folders, its ports, its network (VPN or not) | `/srv/containers/docker-compose.yml` |
| 6. Automatic tasks | Writes the small scripts that then work on their own, with their timers: updates, clean-up, filing, discoveries, VPN safeguards, status bar, alerts, disk health, health check | `/srv/containers/scripts/`, `/usr/local/sbin/`, timers (appendix A) |
| 7. Start | Downloads missing images, starts the stack | The running containers |
| 8. App setup | Talks to each app through its API: accounts, links (Prowlarr to the \*Arr, \*Arr to Jellyfin…), libraries, profiles, TV, Seerr, Uptime Kuma, then Authentik | Apps ready to serve |
| 8b. End-to-end tests | Some thirty trials with real free works (appendix B) | The verdict, in the summary |
| 8z. Demo | Adds or removes the demo works | — |
| 9. Final summary | Addresses, password, warnings, code review | The summary on screen and in the log |

**Five rules that apply everywhere:**

- **It checks before acting** and only does the difference: never a duplicate. A few settings are only set once, to respect changes made by hand (noted in `/etc/arrmada/*.fait`). It only restarts the stack if what the containers read has changed.
- **It writes other scripts** (22 today), with their timers: they do the daily work. You can read and fix them in place, but the next run rewrites them.
- **Only one run at a time**, thanks to the lock `/run/arrmada-deploy.pid`.
- **It never keeps quiet about an error**: it stops, giving the line and the command at fault. Minor issues become warnings (`[WARN]`), listed again in the summary.
- **It shows where it is**: `[23/50 ~46%]`, on screen as on the Settings page.

Table: Where to look when something goes wrong

| The problem | The part | The right reflex |
|---|---|---|
| An option is missing or misbehaves on the Settings page | 0, then `arrmada-reglages` | `/var/log/arrmada-reglages.log` (root) |
| A device cannot reach anything | 1 | `appareils` (4.2) |
| A disk or the NAS does not show up | 3b | `arrmada-stockage etat`, `arrmada-nas etat` |
| The home page or the terminal message display badly | 4 | Run the script again, then Ctrl+F5 |
| A service does not start, a folder is missing in a container | 5 | `docker-compose.yml`, `podman logs <service>` |
| A night task did not run | 6 | `systemctl --user list-timers` (as `user`), appendix A |
| An app is badly set or badly linked to the others | 8 | The final summary, then the app itself |
| A final test fails | 8b | The test's message says what to look at (appendix B) |
| Something is wrong, without knowing what | — | `arrmada-doctor-doctor` (5.5) |

> To find a function or a setting: `grep -n 'WORD' Projet_ArrMada_deploy-stack.sh`. The names of the settings (`MAJ_SURVEILLEES`…) and of the generated scripts (`films-rangement.sh`…) are the best entry points; each one is preceded by a comment explaining what and why (in French).

## 3. Installation

### 3.1 Requirements

- A PC with 4 GB of memory (8 recommended), connected to the Internet, **by a cable** if possible: Wi-Fi works too, but a high-quality film flows less smoothly over it. See *Choosing the hardware* below.
- Tested on **Debian 13** (a close distribution, such as Ubuntu and its derivatives, should work too, without guarantee), installed with a user account (the one created during installation: it will run the services) and a final machine name, for example `jollyroger01`: every address derives from it.
- **A Freebox, ideally.** ArrMada was first designed, built and tested for personal use, in France, behind a Freebox (French ISP), whose box offers far more advanced settings than others. A lot of work went into making it public, but with another box some features (live TV, network-wide ad blocking, service addresses) are not guaranteed (see 3.6). If your ISP's router is too locked down, a standard retail router plugged in behind it should get around its limits; only live TV stays Freebox-only.
- Optional: a **VPN** subscription (PIA recommended, 4.12). Without a VPN, the ship runs in free mode only.
- Optional: a **Tailscale** account (remote access, 3.7).

#### Choosing the hardware: a PC's second life

ArrMada was designed for a **salvaged PC**: the desktop tower sleeping in the attic, or better, a refurbished **mini PC**, those small boxes companies replace by the pallet. They cost next to nothing, make no noise, and their Intel processor can convert several movies at once (*Quick Sync*).

> The right ship is not the biggest, it is the one that holds the sea without waking the whole crew at night. An old gaming tower with three LED fans does the job too, but it will make you hear it (and pay for it).

**Reassuring: watching a movie costs the server almost nothing.** Recent TVs, phones and tablets play movies as they are: the server just sends the file. Four movies at once is a few per cent of its processor. It only really works for a device that is too old to read the file: it then has to convert it on the fly.

Table: Recommended hardware

| | Minimum | Recommended (family of 4) |
|---|---|---|
| Processor | Tested on a 2017 Intel (Pentium G4560T); older, see below | Intel 8th to 10th generation (i5-8500T…) or Intel N100 mini PC |
| Memory | 4 GB (the script then installs a light version) | 8 GB |
| Disks | 120 GB SSD + 1 TB for media | 256 GB SSD + 2 TB or more for media |
| Movies at once | 1 to 2 | 4 effortlessly |
| Examples | any desktop PC from around 2017 | Dell OptiPlex Micro, HP ProDesk Mini, Lenovo ThinkCentre Tiny, or a new N100 mini PC |
| Budget | whatever is in the attic | ~100 to 200 €, disks not included |

A few benchmarks:

- **Space**: a movie weighs 1 to 4 GB, a season of a show 5 to 10 GB. With 2 TB, the family is set for a while, all the more as the automatic clean-up (4.5) makes room on its own. Later, a USB disk enlarges the hold in two minutes (4.11).
- **The SSD** for the system is the best investment on the list: apps hate slow disks.
- **Power use**: a mini PC costs ~15 to 35 € of electricity a year, an old gaming tower ~90 to 175 €. The « free » PC from the attic can cost a streaming subscription a year.
- **An older PC** should do the job too. Its only limit, converting films for devices that cannot play them directly, is optional.
- **ARM processor** (Raspberry Pi 5, ARM mini PC): untested. In 64-bit, with 8 GB of memory and an SSD (not an SD card, which wears out fast), it should work; but films are converted by the processor there, so slowly. 32-bit ARM systems (Raspberry Pi 3, or Pi 4 in 32-bit) are not compatible. Freebox virtual machine: the Ultra's (2 GB of memory at most) is too small, and the most recent Ultra units no longer offer virtual machines at all; on a **Delta** whose memory stick has been replaced with an 8 GB one (not supported by Free), the VM can get 6 GB and 2 cores: it should work, without guarantee and without fast film conversion.

### 3.2 Preparing the script

Nothing to prepare by hand: the command of the next step downloads the latest version (the script, the French and English manuals, the crew manual also in German, Spanish, Italian and Portuguese, with their images) into `/opt/ArrMada`. The script copies the manuals onto the home page: the crew manual opens from the **Online manual** and **PDF manual** menus of the family pages; the captain's manual from the **Captain's manual** and **Captain's PDF** menus of the Administration page. The English home page opens the English manuals (`-en` files).

Nothing to change in the script either: the settings are made in a **wizard**, at the next step.

### 3.3 Running it

On the server, paste **a single line** into the terminal, depending on the system:

**Debian** (asks for the root password):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** and its derivatives (Linux Mint, Pop!_OS…), or a Debian installed without a root password (asks for your own password):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

For later updates, the **Update** button of the Settings page does better: backup first, automatic rollback on failure (5.2). To install by hand: extract the `ArrMada.tar.gz` archive from the [releases page](https://github.com/d3fqon/ArrMada/releases/latest) and run `bash Projet_ArrMada_deploy-stack.sh` as root from the resulting folder (the script and the manuals must stay together, and stay put: the Settings page re-runs the script from that folder).

#### The first-run wizard

On the very first run, the script pauses for a moment and shows an address, for example:

```
   Depuis un ordinateur ou un téléphone de la maison, ouvrez :
      http://192.168.1.X/
   English: open the address above from a computer or phone at home (language list at the top right).
```

Open this address from any device in the house: a page with a few steps asks for the essentials. It speaks French or English: it follows the browser's language, and a list at the top right switches it at any time without losing the answers already given.

Table: The wizard's questions

| Step | What you set there |
|---|---|
| 🧭 Course | The two sources, which can be combined and are compared on the page: copyright-free works (ticked by default) and downloads of copyrighted works (torrents, optional). Ticking torrents shows a warning: a VPN subscription to get yourself (ArrMada provides none), and the user's sole responsibility, to confirm with a box before going on. Without downloads, the VPN step is skipped |
| 🔒 VPN | With downloads only. Provider (4 offered, the others on the Settings page), **OpenVPN** user name and password (for PIA: `p1234567`, not the e-mail). Exit country: Settings page (4.12) |
| 🏠 Crew | Shared « famille » profile and personal accounts, each with its benefit and its trade-off (at least one of the two, 4.8); deaf and hard-of-hearing mode; weather; home page logo (with preview); ntfy topic for alerts, drawn at random in advance (5.5) |
| 🎬 Cargo | Stack version (full or light), demo mode, automatic downloads (hit movies, followed artists and authors), Tailscale (3.7) |
| 📍 Ship's address | Address lent by the router (DHCP, the default) or **fixed** (recommended: the ship is the home's DNS directory). The wizard explains why and suggests a fixed address worked out from the one the router lent; you can type another one. A « Got it » box silences the warning for good (3.5) |

The `admin` password, shared by the whole ship, is not asked for: the ship makes it up (a strong pun, easy to remember) and shows it at the end of the installation. Once the last step is confirmed, the page closes, the script carries on by itself, and the page tells you when the home page answers.

The answers are stored in `/etc/arrmada/reglages.conf`, the same file as the Settings page (4.10), readable by root only. Everything can then be changed on that page, without running the wizard again.

**🎵 A little wink.** Ticking downloads (and so the VPN) hoists the colours: the wizard plays the chorus of “Hoist the Colours” in the background, with a small panel at the bottom right to set the volume, mute or stop it. The track (in the chosen language, when one exists) is only downloaded for the duration of the wizard, then deleted. The song comes from *Pirates of the Caribbean*, but aboard it reads differently (the panel's 🏴‍☠️🎵 flag recalls it in a tooltip):

- 👑 **the imprisoned queen** is Arcom (France's anti-piracy watchdog);
- ⏰ **when the hour strikes**: the script starts;
- 🏴‍☠️ **the colours we hoist**: ArrMada's flag;
- 🤝 **the brothers**: every other crew sailing under ArrMada;
- 🕊️ **freedom and the pirates' soul that shall never die**: the VPN, torrents and the rest of the buccaneering. Which the law frowns upon: read the warning in the introduction again before hoisting the black flag.

**♻️ Already have a ship? (optional).** The wizard's first page offers to take over an existing ship:

- **A backup on a USB disk** (5.3): plugged in before running the script, it is found on its own (machine and date shown). Two choices:
  - **Take over the settings**: a *new* ship, based on the other one. The settings of its Settings page (VPN, accounts, private trackers, movie choices…) prefill the next steps: check them, change what you like;
  - **Restore everything (same server)**: the *reinstalled* server becomes the one in the backup again: accounts, watch history, app settings, books. Only offered on a fresh machine; today's script and manuals are kept. Movies and music download again, or come back with their disk.
- **A settings file**: *Export the settings* button on the other ship's 🩺 Ship's health card (Settings page). The simplest way to set up the family's servers. ⚠️ This file holds the passwords in clear text: delete it after use.

What belongs to one machine is never taken over: a NAS extra folder (two ships must not share it) and the copy away from home.

> No browser at hand, or installing a whole fleet? `Ctrl+C`, write `/etc/arrmada/reglages.conf` yourself (one `NAME=value` line per setting; `LANGUE=en` is enough for free works only, the default; for torrents, `TELECHARGEMENTS=true`, `VPN_USER=` and `VPN_PASSWORD=`), then run again: the wizard only shows up on a new machine without this file, or if the VPN credentials are missing. `ARRMADA_ASSISTANT=non` forbids it, `ARRMADA_ASSISTANT=oui` forces it (to redo the first settings).

#### Fully automatic install (cloud-init)

On **Proxmox VE**, even shorter: in the host shell, `bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"` creates the virtual machine (verified Debian 13, UEFI with Secure Boot, QEMU agent), starts it and shows the wizard's address. Its advanced settings also take a filled cloud-init file (below). A VM rather than an LXC container: rootless Podman, the firewall and Tailscale would need privileges there that defeat the isolation.

For a **virtual machine** (Proxmox, VirtualBox, Multipass…), the repository's `cloud-init/arrmada-en.yaml` file (`arrmada.yaml` in French) does everything at first boot, with no wizard. Fill in the machine name, the time zone, the VPN, the family first names and, if you like, a Tailscale key and an SSH key. Give it as *user data* (Proxmox: Cloud-Init tab, or `qm set … --cicustom`) with a Debian 13 *cloud* image. The machine then downloads the latest version, checks its fingerprint, writes `/etc/arrmada/reglages.conf` and runs the script with `ARRMADA_ASSISTANT=non`. Follow the install: `journalctl -fu arrmada-premier-demarrage`. ⚠️ This file holds passwords: Proxmox keeps it in its *snippets*, do not publish it.

Then allow 20 to 40 minutes the first time. The script installs everything, links the services together, then **tests itself** with real copyright-free content (appendix B). At the end, it shows the addresses, the `admin` user name and the password shared by every service.

**The script can be run again as many times as you like**: it recreates nothing that already exists, it checks and fixes. If nothing the services read has changed (settings, versions) and everything is running, it does not even restart them: the family can carry on with its movie. `ARRMADA_REDEMARRER=oui` forces a full restart.

### 3.4 After installation (only once)

1. **Keep an address that never changes**: fixed address (wizard, or Settings page, 📍 Network section) or reservation in the router (3.5).
2. **Set the directory (DNS) in the router**, if it allows it (3.6): the whole house then switches to normal mode (crew manual, 1).
3. **Create the family's accounts** in Authentik (http://auth.jollyrogerNN.home → *Directory → Users*), and switch on the Jellyfin profiles (4.8).
4. **Receive the alerts** on your phone: install the ntfy app and subscribe to the topic drawn at random by the wizard (5.5), recalled on the Settings page, 🔔 Alerts section.
5. **Tailscale**: with the permanent key (3.7), all that is left is to add the server as DNS in the Tailscale console (*DNS → Nameservers → Custom*: the server's address, restricted to the `jollyrogerNN.home` domain). If the server was reinstalled, delete the old machine with the same name in the console.
6. **Close Invidious sign-ups**, once the family's accounts are created: Settings page, *Family* section.

### 3.5 An address that never changes: fixed, or reserved in the router

A ship that changes anchorage with every tide, nobody finds it any more. The router lends the server an address (for example `192.168.1.10`), but it may give it **another one** after a power cut or a new router. But the ship is also the home's **directory (DNS)**: the services' addresses, the directory set in the router (3.6) and the TV apps would no longer find it, until the script runs again. Two ways to drop anchor, your pick.

#### Fixed address, set by ArrMada (recommended)

In the wizard (step 📍 *The ship's address*) or on the Settings page (📍 **Network** section), choose **Fixed**. ArrMada suggests an address:

- in the **same network** as the one lent by the router (for example `192.168.1.240` when the router lent `192.168.1.4`);
- **at the top of the range** (…240, or just below), where routers almost never hand out addresses;
- **free**: nobody answers at that address when it is chosen.

You can type another one; an address already taken by another device is refused. In Expert mode, the gateway (the router) and the server's own directories can be changed too (empty: today's).

**No cut.** The new address answers as soon as the script ends; the old one stays active until the next restart, so neither the SSH session nor the open page drops. If the directory (DNS) of the router or of devices was already set to the old address, change it afterwards. Best, then, is to choose the fixed address **in the wizard**, before setting up the router.

The setting is written where the system expects it (NetworkManager, netplan, `/etc/network/interfaces` or systemd-networkd), with a copy of the original files in `/etc/arrmada/reseau-avant/`. Going back to **Given by the router (DHCP)** puts everything back as before, at the next restart. On the command line (root): `arrmada-adresse etat`, `arrmada-adresse fixe 192.168.1.240`, `arrmada-adresse dhcp`.

> An address already fixed by hand on the server is never touched: the Network section shows it, with no warning.

#### Reserving the address in the router

Keep the address lent by the router, and ask it to **always give the same one** to the server:

1. Log in to the server (screen or SSH): the welcome message shows its **IP address** and its **MAC address**, with a yellow warning as long as the address is not reserved.
2. In the router's interface, look for « static lease », « address reservation » or « fixed IP » (table in 3.6), and add the server's MAC address and IP address.
3. On the server, type `ip-reservee` as root: the warning turns into a green ✓.

**The warning.** As long as the address comes from the router, the wizard and the Network section of the Settings page say so, with a **📌 Switch to a fixed address** button (recommended address filled in). Once the reservation is done, or the risk accepted, **Got it, don't show again** silences it for good, without running the script again. To bring it back: advanced setting *Warning about the address given by the router: read*, to untick.

If one day the address changes anyway, the welcome message shows it in red: run the script again, it updates everything.

### 3.6 Settings for your router (Free, Orange, SFR, Bouygues)

Two router settings matter: **reserving the server's address** (3.5, unless it is fixed) and **giving the server as directory (DNS)** to every device, so that the whole house is in normal mode (crew manual, 1).

Table: Routers of the main French providers and official help

| Router | Official help (menus change often) | Words to look for | DNS can be changed? *(November 2026)* | TV in Jellyfin? |
|---|---|---|---|---|
| **Freebox** (Free) | [assistance.free.fr](https://assistance.free.fr/) | « baux statiques », « DNS » | **Yes** | **Yes** |
| **Livebox** (Orange) | [assistance.orange.fr](https://assistance.orange.fr/) | « adresse IP fixe », « bail DHCP statique » | No | No |
| **SFR box** | [assistance.sfr.fr](https://assistance.sfr.fr/) | « adresse IP fixe », « DHCP » | No | No |
| **Bbox** (Bouygues) | [assistance.bouyguestelecom.fr](https://www.assistance.bouyguestelecom.fr/) | « adresse IP fixe », « DHCP » | No | No |

Outside France, look in your router's help for « DHCP reservation » (or « static lease ») and « DNS server »: most routers sold by providers allow the first, fewer the second.

**With a Freebox**, everything is ready: ArrMada was developed with it. Set the DNS to the server's address, in IPv4 **and** in IPv6 (otherwise some devices bypass the server and the ads come back).

**With another router**, the DNS often cannot be changed. That is not a problem: devices stay in **fallback mode** and everything works from the home page (crew manual, 1). To go further, two solutions, for tinkerers only:

- **set the DNS device by device**, by giving it the address `192.168.1.X` as « DNS »:
  - **Windows**: [Microsoft help](https://support.microsoft.com/en-gb/windows/essential-network-settings-and-tasks-in-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9); **Mac**: [Apple help](https://support.apple.com/en-gb/guide/mac-help/mh14127/mac);
  - **iPhone, iPad**: *Settings → Wi-Fi →* (i) *→ Configure DNS → Manual*;
  - **Android**: trickier: the phone's address must be fixed too (*Wi-Fi → network → IP settings: Static*), choosing an address the router does not hand out.

  > ⚠️ **Careful with laptops.** Set by hand, the DNS follows them everywhere: at work, at the hotel or at friends', no website would open any more. It then has to be set back to « automatic ». When in doubt, touch nothing: fallback mode works very well. On a phone, the setting only applies to the home Wi-Fi.
- **add your own Wi-Fi router** behind the provider's box: most let you choose the DNS they hand out.

If the router cannot even reserve an address: fixed address set by ArrMada (3.5).

### 3.7 Tailscale: the permanent key

Tailscale is the captain's secret passage: it lets them reach the server from anywhere, without opening anything on the Internet. To let a server in, you need a **key**. Ordinary keys expire after 90 days; the **permanent key** never expires, works for every server, and the server it lets in never gets disconnected.

**Creating it (once, ten minutes, in the console https://login.tailscale.com/admin)**:

1. **Access controls** → **JSON editor**: add these lines just after the first brace `{`, then **Save**:

```json
"tagOwners":     { "tag:arrmada": ["autogroup:admin"] },
"autoApprovers": { "routes": { "192.168.0.0/16": ["tag:arrmada"], "10.0.0.0/8": ["tag:arrmada"], "172.16.0.0/12": ["tag:arrmada"] } },
```

   then, in the `"ssh": [ … ]` block already there, add this rule (followed by a comma if others come after it):

```json
{ "action": "accept", "src": ["autogroup:member"], "dst": ["tag:arrmada"], "users": ["root", "autogroup:nonroot"] }
```

2. **Settings** → **Trust credentials** → **Generate**: tick **Auth Keys** with write access, choose the tag `tag:arrmada`, generate.
3. Copy the secret (`tskey-client-…`, shown only once) into the **Settings** page, 🛰️ **Remote access** section, then **Apply**.

In the console, the server then shows up with the tag `tag:arrmada` and « Expiry disabled ». If the key is ever lost, servers already connected stay connected: just create a new one for the next installations.

#### Lending the NAS to another ship

Online storage is expensive; a NAS disk, much less. The ArrMada of another home (or, tomorrow, a rented server with the future ArrMageddOn version: chapter 7) can store its movies on the home NAS, through Tailscale:

1. Here, **Réglages** page, 🛰️ **Remote access** section: **Lend the NAS to another ship**, with the NAS's IP address (e.g. `192.168.1.20`). With the permanent key above, the route is approved on its own (`autoApprovers`); otherwise: Tailscale console → **Machines** → this server → **Edit route settings**.
2. On the NAS: a **separate** folder for the other ship (e.g. `arrmageddon`), and an account that can write in it.
3. On the other ship: **extra folder** `//192.168.1.20/arrmageddon` (or **Everything on the NAS**), then **🧪 Test**. It accepts the route on its own: the NAS's address is outside its own network.

What goes through: only the sharing ports (SMB, NFS v4, SFTP) to the lent addresses only, and only from Tailscale. The rest of the home network stays closed. The NAS sees this server: over NFS, its address is the one to allow.

**One folder per ship.** Two Radarr storing the same movies would contradict each other (duplicates, renaming, clean-up). Each keeps its own folder; to **see** the other's movies, put them in its **Collection** (read-only, 4.11).

**The router sets the pace.** A movie watched from the rented server leaves the NAS through the router's upload: fibre is plenty (a 4K video is 25 to 40 Mb/s), ADSL is not. Configuration and downloads in progress stay on the rented server; only finished movies travel.

## 4. Configuration and extra settings

**The simplest: the Settings page** (4.10). It gathers the common options with switches and menus, and runs the script again by itself. For the curious, the tables of this chapter give each option's name in the script's **CONFIG** section; they can also be changed there, then the script run again.

### 4.1 Network and access

Usually nothing to set: the script detects the home network and picks the addresses by itself.

Table: Network and access settings

| Variable | Default | Effect |
|---|---|---|
| `SSO_DOMAIN` | `<machine name>.home` | Ending of the service addresses |
| `ADMIN_PASSWORD` | empty (generated) | Password of the `admin` account; filling it in changes it everywhere (5.4) |
| `TAILSCALE_ENABLED` | `true` | Remote access (3.7) |

**Why two kinds of addresses?** The server announces itself on the network under its name, `jollyrogerNN.local`: it works everywhere without any setting, but this mechanism only knows one name per machine. So each service also has its own `.home` address (`jellyfin.jollyrogerNN.home`…), which only the server's directory knows.

![The server's DNS answers the services' names and leaves ads unanswered.](ArrMada_Documentation_images/dns-annuaire-en.svg "DNS, the ship's directory")

Table: .local and .home addresses

| | `jollyrogerNN.local` | `<service>.jollyrogerNN.home` |
|---|---|---|
| What it is | the **server** itself | **a service** on board |
| Examples | the home page, the `\\jollyrogerNN.local\Livres` folder, `ssh root@jollyrogerNN.local` | `http://jellyfin.jollyrogerNN.home` |
| Setting needed | **none** | the device must use the server as DNS (crew manual, 1) |
| Single sign-on | no | **yes** |

![On the left, the ship shouts its name on the quay: no setting, but only one name. On the right, the harbour directory gives each service's address: the device must consult it (DNS), and each service then has its own address.](ArrMada_Documentation_images/local-home-en.svg ".local or .home")

When in doubt, `http://jollyrogerNN.local`: the home page takes care of the rest.

### 4.2 Per-device firewall — the `appareils` command

The server only opens its doors to the house's **allowed** devices. Newcomers are sorted on their own, every minute, according to their manufacturer: a phone or a PC is allowed, a connected object (TV, plug, camera) only gets the directory, an unknown manufacturer is marked « À vérifier » (to check).

To correct the sorting: the **Appareils** page (http://appareils.jollyrogerNN.home), one Allowed / Blocked button per device.

![The Appareils page: filters at the top, one Allowed / Blocked button per device. « À vérifier » = unknown manufacturer, to decide by hand.](ArrMada_Documentation_images/appareils.png "The Appareils page (per-device firewall)")

The same from the command line (root):

```bash
appareils                                   # the list
appareils autoriser 192.168.1.50 "Living-room PC"
appareils bloquer   192.168.1.60
```

### 4.3 Download quality and language

**Movies and shows**: in **French**, in a quality that follows the **disk size** (storage policy, 4.5): light 720p under 500 GB, 720p under 2 TB, up to 1080p beyond. On a small disk, lighter files keep **many more movies**; on a big one, the picture is nicer. Never 4K nor a version filmed in the cinema. Settings page, *Movies and shows* section.

**A big file is better than no movie at all**: when no version exists in the chosen quality (common for documentaries and arthouse films), 1080p is taken **as a last resort**. If the chosen quality comes out later, the file is replaced once by that lighter version: the disk gets its space back, and nobody waited to see the movie. The 1080p entries are ranked at the very bottom of the « ArrMada VF » profile, below the 720p.

Table: Download quality and language settings

| Variable | Default | Effect |
|---|---|---|
| `QUALITY_ALLOW_1080P` | `auto` | `auto`: by storage policy (light 720p under 500 GB, 720p under 2 TB, 1080p beyond). `leger`: HDLight or x265 720p, capped (~1 to 2.5 GB per movie), DVD quality if not found. `false`: 720p (~1.5 to 4 GB per movie). `true`: up to 1080p (~4 to 10 GB). `sd`: DVD quality (~1 GB) |
| `QUALITE_SECOURS_1080P` | `true` | 1080p as a last resort when the chosen quality (720p or DVD) cannot be found, replaced later if it comes out. `false`: wait for the chosen quality, even if nothing is ever downloaded |
| `PREFER_HEVC` | `true` | Prefers HEVC files: 40 % lighter at equal quality, played by all recent devices |
| `VF_ONLY` | `true` | French versions only (French-from-France preferred); never original with French subtitles |
| `SERIES_VO_SECOURS` | `true` | A show with no episode in French after `SERIES_VO_JOURS` days (21) switches to original version with French subtitles (« ArrMada VO » profile, subtitles by Bazarr, shown only when the audio is not French). French stays preferred: when it comes out, it replaces the original version by itself |

![Radarr, Settings → Profiles: the « ArrMada VF » profile (720p; 1080p too if enabled, or as a last resort).](ArrMada_Documentation_images/radarr-profils.png "Radarr: the « ArrMada VF » quality profile")

**Music**: followed artists arrive in **CD quality** (FLAC), the others in **good-quality MP3**, which spares the disk.

Table: Music quality settings

| Variable | Default | Effect |
|---|---|---|
| `MUSIQUE_QUALITE_SUIVIS` | `flac` (`mp3` in Mini) | Followed artists: `flac` (CD quality, ~350 MB per album) or `mp3` |
| `TAILLE_FICHIERS` | `auto` | `auto`: capped files in Mini (and light 720p: at most ~2.6 GB for a 2-hour movie, ~1 GB per episode) and in Thrifty (~4.2 GB per movie); `non`: Radarr and Sonarr original sizes (up to ~12 GB for a 720p). Expert mode |
| `MUSIQUE_QUALITE_AUTRES` | `mp3` | Other artists: `mp3` (~100 MB per album) or `flac` |

### 4.4 Automatic movies and shows

The server adds the big **hits** of the moment on its own (TMDb's « popular » list, well rated and widely voted), as soon as they come out on VOD or Blu-ray. A movie deleted by the clean-up never comes back.

Table: Automatic movie settings (blockbusters)

| Variable | Default | Effect |
|---|---|---|
| `BLOCKBUSTERS_ENABLED` | `true` | Automatic addition of the big hits |
| `BLOCKBUSTERS_MIN_VOTES` | by policy | Minimum number of votes (higher = only the very big hits): 5000 on a small disk, 1000 on a very big one (4.5) |
| `BLOCKBUSTERS_MIN_RATING` | by policy | Minimum rating out of 10: from 7 on a small disk to 5.5 on a very big one |
| `BLOCKBUSTERS_IMDB_POPULAR` | by policy | Adds the « IMDb Popular » list (100 movies, unfiltered): only from 3.5 TB |

**Hit shows**, on the other hand, are **prepared but not switched on**: a show quickly weighs 10 to 40 GB, much more than a movie. Once ticked (Settings page, *Movies and shows* section), every morning the server looks at the shows aired in the last two weeks (according to TVmaze, a public site) and keeps only the **new** shows (started less than 3 years ago: not the 37 seasons of The Simpsons), **widely watched and well rated**. Only the **first season** is searched for: if the family gets hooked, they request the rest in Seerr.

Table: Automatic show settings

| Variable | Default | Effect |
|---|---|---|
| `SERIES_POPULAIRES` | `false` | Automatic addition of hit shows |
| `SERIES_POPULAIRES_NOTE` | `7.5` | Minimum rating out of 10 |
| `SERIES_POPULAIRES_POPULARITE` | `90` | Minimum popularity out of 100 (higher = only the shows everybody talks about) |
| `SERIES_POPULAIRES_PAR_SEMAINE` | `2` | New shows per week, at most |
| `SERIES_POPULAIRES_PLACE` and `_UNITE` | `20` `%` | Maximum space for automatic shows, in % of the media disk (90 at most) or in GB |
| `SERIES_POPULAIRES_MENAGE` | `true` | Clean-up of automatic shows (below) |
| `SERIES_POPULAIRES_JOURS` | `30` | A show nobody started leaves after N days |

**A capped space, and its own clean-up.** Automatic shows are entitled to a share of the disk, 20 % by default (or a number of GB). When less than 20 GB is left under this cap, no new show arrives. Every two hours, a clean-up (`series-menage`) goes over these shows only:

1. a show **nobody has started** after 30 days leaves;
2. if the cap is exceeded (episodes keep arriving), the **least watched** leave: never started first, then those abandoned the longest, until back down to 90 % of the cap, three at most per pass.

A show watched in the last 14 days, or added less than a week ago, is never deleted; if all of them are in that case and the cap is well exceeded, an alert says so. **Requested** shows (Seerr, added by hand) are never touched. To keep an automatic show, remove its `serie-auto` tag in Sonarr. The movie clean-up's **trial mode** (4.5) applies here too. Detailed state, as `user`: `python3 /srv/containers/scripts/series-menage.py etat`.

Each show is offered to Sonarr for two weeks only: deleted after that, it does not come back. To delete one earlier, tick *Add List Exclusion* in Sonarr's delete window.

#### Private trackers: trading posts by invitation

A **private** tracker only lets its members in: fewer fake files, better versions (French audio, HD, FLAC), fast downloads. In return you must **share** and keep a good ratio. **🎟️ Private trackers** section of the Settings page: fill in the field of a tracker where you have an account, and it joins Prowlarr on its own (credentials updated if they change). Every field is optional and never shown again.

**By language.** Like the movies' language profiles, the list follows the ship's language: the international trackers (TorrentLeech, IPTorrents, Blutopia…) and those of the language (in French C411, YggReborn, The Old School, ABN…; in German TorrentSyndikat, Das Unerwartete; in Spanish HD-Olimpo, Torrenteros; in Italian ShareIsland, ItaTorrents; in Brazilian Portuguese Amigos Share Club, CapybaraBR). An account already filled in always stays shown. For a tracker in another language, the advanced setting **Private trackers of the other languages too** (top of the 🎟️ Private trackers section, Expert mode) shows them all, each with its flag and a « mostly German », « mostly Italian »… label: a German tracker mostly has German versions, handy for that country's films or for those who speak the language, much less for finding a French dub. Public sites have their own switch: **Public sites in the other languages too** (🔎 Search sites section) adds those of the six languages to Prowlarr, and removes them when unticked (except the *sites always kept*). The section lists the public sites in use with their flag, and the same « mostly … » label for those of another language; English, everyone's base, has none. A greyed-out site is waiting: unreachable for now, it is retried every week. These three sections have their own tab, **🔁 Trackers and ratio**.

**Minimum sharing.** Private trackers punish *hit and run* (downloading then vanishing). Each private-tracker torrent therefore stays shared for at least **14 days** (21 or 30 on big disks, see below), whatever its ratio, and is **force-started** meanwhile: it never gets stuck in the queue, since only time actually spent seeding counts. It takes no extra space: the shared file and the library's are one and the same.

**Then up to the target ratio.** After that, it goes on up to the **target ratio** (2: twice its size sent), **30 days** at most, then stops, and Radarr, Sonarr, Lidarr or Bindery remove it. These values follow the *seeding policy* below (**🔁 Sharing and ratio** section of the Settings page); checked every 15 minutes (log: `journalctl _SYSTEMD_USER_UNIT=partage-ratio.service`, as root).

**Or endlessly.** With **Seed at most = 0**, a private torrent keeps seeding as long as its movie (or episode, album, book) is in the library: it is the same file on disk (hard link), so seeding takes no space. It is the best choice for the ratio and for the seeding points some trackers grant for time spent seeding (C411's ZEN, for example): even a movie nobody asks for earns something. If the movie leaves the library (clean-up, deletion, replaced by a better version), its copy goes back to the 30-day rule, unless there is room in the archive reserve.

**By disk size: the seeding policy.** The bigger the disk, the more generous one can be. **Seeding policy** setting, *Automatic* by default: the ship measures its media disks (disk pool included) and picks the tier; you can also force one. The values in use, the seeding status (torrents, sent, received, archive reserve) and the table of tiers show at the top of the section.

Table: The tiers of the seeding policy

| Tier | Disks | Minimum seeding | Target ratio | At most | Archive reserve | Free torrents |
|---|---|---|---|---|---|---|
| Mini | under 500 GB | 14 days | 1 | 21 days | none | 5 % of the disks (at least 5 GB), 2 a day, 4 GB each |
| Thrifty | 500 GB to 2 TB | 14 days | 2 | 30 days | none | 2 % of the disks (at least 20 GB), 3 a day, 10 GB each |
| Normal | 2 to 4 TB | 14 days | 2 | endless * | 5 % of the disks | 3 %, 4 a day, 15 GB each |
| Generous | 4 to 8 TB | 21 days | 3 | endless * | 10 % of the disks | 4 %, 6 a day, 30 GB each |
| Archive | 8 TB and more | 30 days | 5 | endless * | 15 % of the disks | 5 %, 10 a day, 60 GB each |

\* as long as the file is in the library. A store-bought "4 TB" disk shows ~3.9 TB once formatted: it does count as 4 TB. **Custom** (Expert mode) makes every value editable; a field left empty takes the recommended tier's value, shown greyed out. Values already set by hand before this version are kept (*Custom* policy).

**The archive reserve.** A torrent whose file is in the library costs nothing. Only copies that **left the library** (movie replaced by a better version, or deleted) take room: instead of erasing them after 30 days, the reserve keeps them seeding, without limit, as long as they fit. First come those from **priority trackers** (expert setting, `c411` by default: every seeded torrent earns Zen there), then those **least seeded by others** (fewest seeders: where every upload counts). The reserve **shrinks on its own** when the disk goes past the clean-up threshold minus 5 %: a library movie is never sacrificed for it. Copies that no longer fit go back to the common rule, then leave.

**Public sites first.** At equal quality, Radarr and Sonarr pick a public site rather than a private tracker (priority 40 instead of 25 in Prowlarr): a movie available elsewhere does not eat into the margin. A priority changed by hand in Prowlarr is respected.

**Cross-seeding (cross-seed).** The same movie is often on several trackers. Every day, cross-seed looks on your private trackers for files you already have, and seeds them there too: more upload, nothing downloaded again, no extra space (hard links in `downloads/cross-seed`). These torrents (`cross-seed` category in qBittorrent) follow the same rules, then go away with their links. Automatic as soon as a private tracker is filled in.

**Free torrents (autobrr).** Private trackers regularly offer *freeleech* torrents: their download does not count against the ratio, but the upload does. autobrr (card in the **Administration** menu) grabs them as soon as they come out, when the most people need them: a number per day, a size and a total room set by the seeding policy (on 1 TB: 3 a day, 10 GB each, 20 GB in all), kept apart (`downloads/freeleech`, `freeleech` category), outside the library, and removed after seeding. It pauses when their space is full or the disk nears the clean-up threshold. Login: `admin` and the administration password. *Empty?* That is normal while the filter is paused (disk close to the threshold) or no free torrent has come out: autobrr only keeps the releases an active filter has examined.

**When a tracker blocks.** A private tracker can refuse downloads (margin or ratio used up) while letting seeding go on; qBittorrent then only shows a misleading "timed out" and torrents stay at 0 %. ArrMada reads the real reason (at most every 6 hours) and shows it in the health check, for example "Marge epuisee : telechargement bloque" (margin used up, download blocked). Meanwhile, that tracker's downloads are **paused** (tag `tracker-bloque` in qBittorrent) to free the queue, and resumed on their own as soon as it accepts again. Nothing to fix on the server: ongoing seeding restores the account, and the tracker's site says how much is missing.

**Ratio protection.** **Ratio protection** setting (🔁 Sharing and ratio section), automatic as soon as there is a private tracker. While a tracker blocks: its **automatic searches are switched off** in Prowlarr (« ArrMada ratio en pause » profile; manual search still works), so Radarr, Sonarr… look elsewhere instead of eating more of the buffer; its blocked downloads that have **received nothing yet** are **handed back after 12 hours** (removed from qBittorrent: the app looks for them on another site; one is kept, to know when the tracker accepts again); started ones stay paused; and **everything from that tracker keeps seeding without limit**, force-started, even a torrent already stopped: uploading is what rebuilds the buffer. Searches resume there **24 hours after unblocking**. Both delays are set in Expert mode.

**Each tracker's rules.** Each site has its own requirements: minimum seeding against *hit and run* (from 3 days at FileList to 14 at C411), the account's minimum ratio, sometimes a ban on cross-seeding. ArrMada knows those of the supported trackers and adapts on its own: the minimum seeding applied to a tracker is the longer of the *Minimum seeding* setting and its rule (in Prowlarr as in qBittorrent, where each torrent is recognised by its tracker's address), and cross-seeding is never done where it is forbidden (ShareIsland). At the top of the **🔁 Sharing and ratio** section, a table shows for each tracker filled in the minimum seeding applied, the one the site requires, its minimum ratio, **your torrents' ratio** (sent over received, counted in qBittorrent) and its specifics. If that ratio falls below the site's minimum, a warning says so: the account may have extra credit (bonus, starting credit), to be checked on the site.

Table: Private tracker rules (noted on 20/12/2026)

| Tracker | Minimum seeding required | Minimum ratio | Specifics |
|---|---|---|---|
| C411 | 14 days (or ratio 1) | 0.8 | Zen |
| YggReborn | 4 days | 0.75 | |
| ShareIsland | 7 days | 0.4 | cross-seeding forbidden; bonus points |
| TorrentLeech | 10 days (or ratio 1) | 1 | |
| Blutopia | 8 days | | bonus points |
| HD-Olimpo | 5 days | | bonus points |
| ABN | 5 days | | |
| BeyondHD | 6 days (or ratio 1) | 0.1 | bonus points |
| MyAnonamouse | 4 days (72 h within 30 days) | 1 | bonus points |
| FileList, IPTorrents, Orpheus, Redacted, Generation-Free | 3 days | | |
| The others | 7 days (cautious rule, for lack of a published one) | | bonus points for most |

These rules come from the rulebooks and community reviews, rounded up with a margin: sites change them now and then, each one's rulebook prevails. With the seeding policy, the minimum seeding (14 days at least) already covers them all; the site's rule only matters if a shorter minimum seeding is set.

**Tracker by tracker, by hand.** In **Expert** mode, the rules table becomes editable, tracker by tracker: minimum seeding (never below the site's rule: a shorter value is raised), target ratio, and endless seeding while in the library (*auto*, *yes*, *no*), as for C411's Zen. An empty field takes the common value; « Apply » saves it all (`TRACKERS_PERSO` setting, « Name=days/ratio/endless »). Back in Automatic mode, the ✎ sign marks values set by hand.

**Bonus points, like Zen.** Many trackers (Blutopia, Aither, ShareIsland, HD-Olimpo, MyAnonamouse…) pay points for seeding time, which buy download credit. **Permanent seeding on bonus-point trackers** setting (automatic as soon as one of them is filled in): their torrents still in the library keep seeding endlessly, force-started, even with the Thrifty policy. No extra space.

**C411 and its Zen.** C411 adds a currency to the ratio, **Zen**: paid every night (shortly after midnight) based on the **number of torrents seeded**, the **share of the day** they were seeded (12 hours out of 24 = half as much), their **size** (a 4 GB movie counts as one, a book almost nothing) and their score (better when seeded for long with few seeders); the site's shop trades it for **download credit, 1 Zen = 1 GB**, which raises the buffer at once. **C411: permanent seeding for Zen** setting (automatic as soon as C411 is filled in): every C411 torrent whose file is still in the library **keeps seeding forever, force-started** (the whole day counts), whatever *Seed at most* says; so do its cross-seed twins (cross-seeding adds C411 torrents without downloading anything: the best way to earn Zen during a block). No extra space: it is the same file on disk. Buying credit is still done by hand on the site (« Mes Zen », shop): ArrMada never spends anything for you.

> ⚠️ **Never fake uploads.** Tools that report imaginary uploads (RatioMaster and the like) are banned everywhere, and spotted whatever their settings: the tracker cross-checks what everyone says they sent against what the others say they received. A ratio is earned by really seeding: that is all ArrMada does.

**How to get in.** Status checked on 30 November 2026 on their signup pages: **all are closed**, by invitation or interview. Occasional openings are announced on their home page and on calendars such as [TrackerSignup](https://trackersignup.org/). An invitation comes from a member who vouches for you: **never buy or trade one**. It is forbidden everywhere (the whole invitation chain gets banned) and often a scam.

Table: Supported private trackers

| Tracker | What for | Entry (30/11/2026) | What to enter |
|---|---|---|---|
| 🇫🇷 C411 | French, general | invitation | API key (*API integrations*) |
| 🇫🇷 The Old School | French, general, ~270,000 torrents, free | invitation, or application during a recruitment drive | API key |
| 🇫🇷 Generation-Free | French, general, starting again since 2025 | invitation | API key |
| 🇫🇷 ABN (Abnormal) | HD/4K movies and shows, French and MULTi audio | invitation | API key |
| 🇫🇷 HD-Forever | HD and 4K only | invitation | API key |
| 🇫🇷 YggReborn | French, general, YggTorrent's heir | when signups open | passkey |
| 🇩🇪 TorrentSyndikat | German, general | invitation | API key |
| 🇩🇪 Das Unerwartete | German, general | invitation | API key |
| 🇪🇸 HD-Olimpo | HD movies and shows, in Castilian | invitation | API key |
| 🇪🇸 Torrenteros | Spanish, general | invitation | API key |
| 🇮🇹 ShareIsland | Italian, general, the biggest | invitation | API key |
| 🇮🇹 ItaTorrents | Italian, general | invitation | API key |
| 🇧🇷 Amigos Share Club | Brazilian, general, dubbed and subtitled | invitation | API key |
| 🇧🇷 CapybaraBR | Brazilian, general | invitation | API key |
| 🌍 TorrentLeech | general, very fast, little French | invitation code; sometimes opens | `username:password` |
| 🌍 FileList | Romanian, general, huge | invitation code | `username:passkey` |
| 🌍 IPTorrents | huge catalogue | invitation | browser cookie |
| 🌍 Blutopia | HD/4K movies and shows, very demanding | invitation; occasional openings | API key |
| 🌍 Aither | general HD | invitation; occasional openings | API key |
| 🌍 BeyondHD | HD and 4K, remuxes | invitation | `API key:RSS key` |
| 🌍 OnlyEncodes+ | light encodes (x265), for small disks | invitation; occasional openings | API key |
| 📚 MyAnonamouse | books and audiobooks, the best for Bindery | admission interview (English, IRC), open to all | `mam_id` of an ASN-locked session |
| 🎵 Orpheus | FLAC music, the best for Lidarr | admission interview (English, IRC) or invitation | API key |
| 🎵 Redacted | music, the reference | invitation | API key |
| 🇷🇺 RuTracker | music and old movies, often without French | free account, open | user name and password |

Easiest to start with: **MyAnonamouse** (the interview is open to all) and RuTracker. A refused tracker (wrong credentials, disabled account) is reported at the end of the script and in Prowlarr's health check.

> You remain responsible for what you download: depending on the country, downloading copyrighted works without permission is illegal.

### 4.5 Automatic disk clean-up

Every two hours, the server makes room, in this order:

1. it deletes the never-watched **turkeys** (badly rated movies);
2. then the movies **not watched for a long time**;
3. if the disk is still too full, the **least watched** movies, until there is a margin again. If it is almost full despite everything, an alert goes out to the phones (5.5).

Automatic shows have their own clean-up (4.4). Very well-rated movies get the **classique** tag in Radarr: those are **never** deleted. You can put it by hand on a movie you want to keep. Thresholds and delays: Settings page, *Disk clean-up* section, or the script's `CLEANUP_*` variables. The home page's **Help** page recalls the rules in force.

**Clean-up on from the start, more or less firm.** The automatic clean-up is on from installation. Its **intensity** (setting *Clean-up intensity*) follows the storage policy: **firm** on a small disk, where room must turn over to let new titles in, **gentle** on a big one, where things are kept. It gives their default values to the section's advanced settings; a setting changed by hand wins. At the top of the section, a box recalls the intensity in force.

Table: Clean-up intensities

| Intensity | Unwatched movies go after | Turkeys: rating under | … after | Deletions at most per pass | Never a movie younger than |
|---|---|---|---|---|---|
| Firm | 60 days | 6/10 | 14 days | 10 | 21 days |
| Normal | 90 days | 5.5/10 | 21 days | 5 | 30 days |
| Gentle | 240 days | 5/10 | 45 days | 3 | 60 days |

**Each clean-up is an option**, switched on or off on the Settings page (*Disk clean-up* section): the clean-up when the disk fills up, deleting never-watched movies, deleting turkeys. The clean-up only goes through Radarr, Sonarr and Lidarr: it deletes **only what they manage**, never a file put alongside, never a read-only NAS collection.

**Deleting really frees space.** A movie downloaded by torrent exists twice under the same name (hard link): in the library and in the downloads folder, where it keeps seeding. Removing it from the library alone would give nothing back to the disk. The clean-up removes the movie **with its torrent**; and while that torrent still has to seed (a private tracker's minimum seeding), it keeps the movie and moves on, since deleting it would free nothing. *(Before version 1.9, with a full disk, the clean-up could empty the library this way without gaining a byte.)*

**Orphan copies.** At every pass, even with the clean-up off, the ship looks for what takes up the downloads folder **without being in the library**: a torrent whose movie, episode or album was removed, a blocked or failed import, a file no torrent holds any more. First it tries to **put it back in the library** (Radarr, Sonarr or Lidarr recognise it if they are waiting for it); otherwise it removes it, never before a private tracker's minimum seeding ends, nor a copy of the archive reserve (4.13). *Orphan copies* setting (🧹 Disk clean-up section).

**Unreadable files.** Each movie, episode and track is read once, then again if it changes (about 400 per pass): a file that is empty, cut short (interrupted download) or with a broken header two passes in a row is removed by its app, which looks for another version. A file no app follows is only reported. *Unreadable files* setting. The summary of both (put back, removed, waiting, unreadable) shows in the clean-up's **Right now** box, with the details.

**Everything on the NAS** (4.11): « full » no longer means « NAS full », because the NAS also keeps the family's photos and documents. The clean-up compares what ArrMada's media take up with the **space granted** to ArrMada on the NAS (setting *Space granted to ArrMada on the NAS*). With no space granted (0), it deletes nothing to make room; the two other clean-ups follow their own settings.

> **See before deleting**: Settings page, **🗄️ Disks** tab, **🧹 Disk clean-up** section: at the top, **🔍 Preview** button; the rules are just below. The clean-up does a dry run and shows the list of movies that would go, the space gained for each and in total, and how full the disk is against the thresholds. **Run the clean-up** does it for real, after confirmation (« Delete 12 movies, about 85 GB? »), even in trial mode. Automatic clean-ups that delete something show there too. **Trial mode** (same section) makes every automatic run a dry run: the list shows at the top of the section, nothing is deleted.

#### Storage policy: everything follows the disk size

The script measures the media disks and picks a **storage policy** (**🗄️ Disks** tab, **🥧 Disk quotas** section, setting *Storage policy*, on *Automatic* by default). It sets in one go the download quality (4.3), popular movies (4.4), the clean-up threshold and intensity, and the quotas below. The idea: on a small disk, lighter files and **fewer but better-rated** popular movies, to keep as wide a choice of movies as possible; on a big one, a nice picture and many more titles. Another policy can be forced, and any setting changed by hand wins (« reset to default » hands it back to the policy).

Table: Storage policies by disk size

| Policy | Disks | Quality | Popular movies (votes, rating) | Clean-up (threshold, intensity) |
|---|---|---|---|---|
| Mini | under 500 GB | light 720p (~1.4 GB per movie), DVD if not found | 8000 votes, 7.3/10 | 80%, firm |
| Thrifty | 500 GB to 2 TB | 720p | 5000 votes, 7/10 | 85%, firm |
| Normal | 2 to 4 TB | up to 1080p | 3000 votes, 6.5/10 | 85%, normal |
| Generous | 4 to 8 TB | up to 1080p | 2000 votes, 6/10, + IMDb Popular | 88%, gentle |
| Archive | 8 TB and more | up to 1080p | 1000 votes, 5.5/10, + IMDb Popular | 90%, gentle |

Thresholds are in « shop » TB: a disk sold as 4 TB shows a bit less (~3.9 TB) once formatted, and does count as 4 TB. A box at the top of the section shows the measured size, the recommended policy, what it sets, and the table of the five policies. **Mini** is for old laptops and small SSDs given a second life (120 to 500 GB): a single movie quickly weighs 2% of the disk, hence a wider margin (clean-up from 80%), hand-picked popular movies, and a free catalogue cut down to 10% of the disk. Quality-wise, neither big files nor mush: **light 720p** (HDLight or x265 releases, HD in the room of a DVD: ~1.4 GB aimed for, 2.6 GB at most for a 2-hour movie, ~0.5 GB per episode), DVD quality only when nothing else exists, replaced as soon as a 720p comes out; and followed artists' music in MP3 320 (~100 MB per album, a third of FLAC, no difference on laptop speakers). Maximum sizes also apply in Thrifty, wider (~4.2 GB per movie). Without them, Radarr would accept up to 12 GB for a mere 720p. A ship that fits in a backpack, but a ship all the same.

#### Disk quotas for movies, TV shows, music and books

Each kind of media has **its own disk quota**, set in the **🗄️ Disks** tab, **🥧 Disk quotas** section, with a **slider** per kind. The four sliders are **linked**: raising one takes room from the three others, in proportion, without changing the total; the number field beside it allows precision, with the GB equivalent and an **estimate of what fits**, from the quality in force: « ≈ 169 GB · ~170 movies » in DVD quality, ~70 in 720p, ~35 in 1080p; for TV shows in seasons of 10 episodes, for music in albums (from FLAC to MP3), for books in books. Hovering the estimate recalls the average sizes used. A bar shows the split, and **↺ Recommended values** puts everything back as the policy recommends. By default, in % of the media disk, so it adapts by itself to any disk size:

Table: Default disk quotas

| Kind | Quota | On a 500 GB disk | On a 2 TB disk |
|---|---|---|---|
| 🎬 Movies | 35% | 175 GB | 700 GB |
| 📺 TV shows | 35% | 175 GB | 700 GB |
| 🎵 Music | 13% | 65 GB | 260 GB |
| 📖 Books | 2% | 10 GB | 40 GB |

TV shows get as much as movies, since a complete show quickly weighs 40 to 60 GB; music has room for ~200 FLAC albums (300 to 400 MB each) on 500 GB. The total is 85%, the clean-up threshold: the rest is a margin for downloads in progress and free works. On a small disk, music and books keep a minimum (60 GB and 10 GB, never more than 20% and 4% of the disk: 25 GB and 5 GB on an old 128 GB laptop); on a very big one, they are capped (1.5 TB and 150 GB) and movies and TV shows take the rest: 40% each on 16 TB with the Archive policy. Quotas can also be set in GB (advanced setting *unit of the quotas*): each quota is then set on its own, without a slider.

Quotas are **soft**: nothing is ever blocked. A kind may go over its quota while the disk has room. They are used at two moments:

- **When nearing its quota (90%)**, what is not downloaded yet arrives **lighter**: movies and TV shows in DVD quality (« ArrMada Économe » profile in Radarr and Sonarr, 720p if not found), music in MP3. Nothing already downloaded is replaced. Under 75%, normal quality comes back. Setting *Lighter quality when nearing the share*.
- **When the disk fills up** (above the clean-up threshold), the clean-up first removes from the kinds that are **over their quota**, and leaves alone those within it:
  - **TV shows**: those nobody started (after the delay for never-watched movies), then seasons fully watched over a month ago, oldest first. Never the season being aired. The season is no longer monitored in Sonarr, so it does not come back on its own;
  - **music**: albums nobody ever played in Navidrome, arrived over 90 days ago. Never those of followed artists. The album is no longer monitored in Lidarr;
  - **movies**: the usual rules (above), but only if movies are over their quota;
  - **books**: never deleted. A thousand books fit in 1 to 3 GB, their quota is only a guide.

If the disk becomes **critical** (95%), movies go back to the usual clean-up, whatever their quota. Each kind has its own switch (*Clean up TV shows over their quota*, etc.), in the **🧹 Disk clean-up** section: they only act when the automatic clean-up is on. The **classique** tag also protects a show in Sonarr, or an artist in Lidarr.

At the top of the section, a table shows each kind's space against its quota, updated every two hours. The clean-up **🔍 Preview** also lists the shows and albums that would go. On the command line: `python3 scripts/quotas.py etat` (as `user`, in the stack folder).

### 4.6 Torrents: sharing and clean-up

A torrent does not only download: it also **shares** what it received. ArrMada follows the most widespread rule of politeness, then tidies up on its own:

1. **Download**, always through the VPN. The movie is filed in the library straight away, without taking up the space twice.
2. **Sharing** until it has given back as much as it received (**ratio of 1**) **or for 7 days**.
3. **Removal** of the torrent, done sharing.

**How many at once?** It depends on the line, measured every week: 2 downloads at once below 30 Mb/s, 3 up to 100 Mb/s, 5 up to 300 Mb/s, 8 above that (fibre). **Stalled** torrents (less than 2 KB/s for a minute: no source, or finished and wanted by nobody) do not count, and the overall cap on active torrents is generous (15 to 40 depending on the line): a handful of sourceless torrents no longer blocks those that have sources, nor the seeding that helps the ratio. A limit changed by hand in qBittorrent is then respected.

**Who goes first?** Beyond that limit, torrents wait their turn in a queue:

- **requested** movies and shows (Seerr, or added by hand in Radarr/Sonarr) go **to the front** and start right away;
- **automatic** downloads (blockbusters, hit shows, music discoveries, Bindery books) line up **at the back**.

Blockbusters have their own client in Radarr, *qBittorrent (automatique)*, reserved for movies tagged `blockbuster-auto` (category `radarr-auto` in qBittorrent); hit shows have theirs in Sonarr, reserved for shows tagged `serie-auto`. To move a torrent to the front by hand: right-click → *Queue → Move to top*.

Torrents added by hand in qBittorrent are never removed automatically. Torrents from **private trackers** follow more generous rules, for the ratio: see *Sharing and ratio* (4.13).

### 4.7 Music, profiles, miscellaneous

Table: Music, profile and miscellaneous settings

| Variable | Default | Effect |
|---|---|---|
| `LIDARR_ARTISTS` | *(empty)* | Followed artists, full discography. Separated by `\|`, empty = none |
| `BINDERY_AUTEURS` | 14 authors (crew manual, 7) | Authors followed by Bindery (`\|`, empty = none): the whole work of contemporary authors; for the great classics, only works with at least 40 editions. Each author is added only once: removed in Bindery, they are not put back. Switched off by `AUTO_DOWNLOAD=false` |
| `DECOUVERTES` | `true` | Weekly music discoveries (crew manual, 6) |
| `DECOUVERTES_PAR_SEMAINE` | `2` | Number of artists discovered per person per week |
| `AUDIOMUSE` | `auto` | Sound analysis of the music (crew manual, 6): installed if the machine has AVX2, 4 cores and 12 GB of memory |
| *(not settable)* | — | Lidarr files one folder per album (`Album (year)/Artist - Album - 05 - Title`) with its `folder.jpg` cover, without touching the files (a track being shared would damage the torrent). Set once: a choice made later in Lidarr is kept |
| `FILMS_PAR_GENRE` | `true` | Movies filed by genre, under their French title (`films/Animation/Coco (2017)/`), every 15 min. Animation, Documentaries, Horror, Science fiction, Western or War win; otherwise TMDb's first genre. A filed movie no longer moves; to change its genre, see troubleshooting (6). `false` = all in `films/` |
| *(not settable)* | — | Radarr names movies in French (`Title (year) - Bluray-1080p.mkv`); Sonarr files `Show (year)/Saison 01/Show - S01E05 - Title.mkv`. Set once: a choice made later is kept |
| `NAVIDROME_RADIOS` | 13 stations (crew manual, 6) | Navidrome's radio stations, in the format `Name\|stream\|site\|logo` |
| `INVIDIOUS_CHANNELS` | 8 channels (crew manual, 8) | YouTube channels followed on Invidious |
| `LANGUE` | `fr` | Language of the presets: `fr`, `en`, `de`, `es`, `it` or `pt-BR`. See below |
| `PLEX` | `non` | Plex next to Jellyfin (`complement`) or in its place on the home page (`remplace`). See below |
| `AIRSONIC` | `non` | Airsonic-Advanced next to Navidrome (`complement`) or in its place on the home page (`remplace`). See below |
| `TV_FREEBOX` | `auto` | Live TV in Jellyfin if a Freebox is detected |
| `TV_INTERNET` | `auto` | Live TV over the Internet: `auto` = without a Freebox, `true` = on top of the Freebox, `false` = never. See below |
| `TV_INTERNET_TIERS` | `true` | … including third-party restreams, as a fallback |
| `BOUTON_ACCUEIL` | `true` | « Back to home » tab on the edge of the apps' pages (crew manual, 2), added by a small local Traefik module (`pavillon`), without JavaScript, on HTML pages only; with the unified interface it leads to the Deck and is not added to the Deck itself. Jellyfin also gets an « Accueil ArrMada » link in its menu (`jellyfin/lien-accueil.sh`). `false` = original pages |
| `HOMER_LOGO` | `anime` | Home page logo: `anime` (flag in the wind, light animated image), `fixe` (still), or `anime-svg` (sharper when large, but CPU-hungry: avoid on an old PC or a TV) |
| `JELLYFIN_PROFILES` | `famille` | Password-free Jellyfin profiles. The family's accounts get the ArrMada logo as profile picture once (a photo chosen later is kept) |
| `FAMILLE_MEMBRES` | `Profil1:adulte … Profil4:enfant` | Personal accounts (4.8). Empty = none |
| `ALERTES_NTFY` | empty | Alerts on phones (5.5) |
| `CAPITAINE_EMAIL`, `SMTP_SERVEUR`, `SMTP_COMPTE`, `SMTP_MOT_DE_PASSE` | empty | Captain's e-mail and their mailbox's password: the « Forgot password? » link is also sent by e-mail (5.4). Server and account: found from the address, only needed for an unknown provider |
| `AUTO_DOWNLOAD` | `true` | Automatic downloads (blockbusters, hit shows, discographies, discoveries, followed authors). `false` = only what is requested |
| `CATALOGUE_LIBRE` | `true` | Copyright-free works added every night (2:40 am): public-domain movies and short films, the best known first (WikiFlix catalogue: Wikidata, Wikimedia Commons and Internet Archive videos) in the « Films libres » Jellyfin library; Creative Commons albums (Internet Archive) in `musique/Libre`; French classics from Project Gutenberg in Calibre-Web. Never beyond `CATALOGUE_LIBRE_GO` (100 GB) nor the clean-up threshold minus 10 points: it never gets a family movie deleted. Each work carries its source and licence (`.arrmada-libre`). One box per kind (`CATALOGUE_FILMS`, `CATALOGUE_MUSIQUE`, `CATALOGUE_LIVRES`): unticked, what the catalogue had added of it is **removed** (books included, recognised by their Gutenberg address) and nothing more of it comes. `false`: the whole catalogue is removed the same way, at the next « Apply ». By hand, as `user`: `catalogue-libre.py retirer [films] [musique] [livres]`; status: `catalogue-libre.py etat` |
| `TELECHARGEMENTS` | `false` | Downloads of copyrighted works (requires your own VPN subscription, not provided): VPN, qBittorrent, Prowlarr, Radarr, Sonarr, Lidarr, Bindery, Seerr, Bazarr. `false`: none of that, nor VPN (their data stays on the disk); what remains is your files, the NAS and free works. Can be combined with `CATALOGUE_LIBRE` |
| `DEMO_MODE` | `true` | Copyright-free movies, music and books for demonstration (~1.7 GB). `false` removes them. Outside demo mode, ArrMada provides no works: you choose what comes aboard, and you are responsible for it (warning: « The pirates' code ») |
| `LIGHT_MODE` | `auto` | Light version for PCs with less than ~5.5 GB of memory: without Authentik, the Deck, Invidious or Uptime Kuma, and Byparr instead of FlareSolverr |
| `DEBIT_PRIORITE` | `auto` | On a small connection, torrents leave room for the house at the hours when everyone is online, and catch up at night |
| *(not settable)* | — | Jellyfin plays the **French audio track** when there is one, even if the file marks English as default; otherwise the original. Set once per account: an account switched back to the original keeps its choice |
| `SOURDS_MALENTENDANTS` | `false` | French subtitles on every movie and episode (Bazarr), suited to the deaf and hard of hearing when they exist |
| `OPENSUBTITLES_USER` / `_PASSWORD` | preset account | Free opensubtitles.com account, the best source of these subtitles |
| `WHISPER` | `auto` | Subtitles written by the server as a last resort (below): installed in deaf and hard-of-hearing mode, if the machine has AVX2, 4 cores and 12 GB of memory |

#### Whisper: the server that lends an ear

Some movies and episodes have **no subtitle at all**, anywhere: an old local film, a little-known show. In deaf and hard-of-hearing mode, the server can then write it **itself**: Bazarr lets **Whisper** (speech recognition) listen to the dialogue, and it turns it into a subtitle. Everything happens on the machine: the movies' sound never leaves the house, only the model is downloaded once (0.5 to 1.5 GB, from huggingface.co).

- **Last resort only**: Whisper is called only if no website found anything, during Bazarr's automatic searches.
- **In the language of the dialogue**: an English movie gets an English subtitle, a French one a French subtitle; Whisper can only translate into English. No sounds or music described, as in a real SDH subtitle: only the words.
- **Slow**: about as long as the movie with the `small` model on 4 recent cores, several times longer on an old machine. Whisper is throttled (part of the cores, lowest priority): a movie watched meanwhile does not stutter. The model leaves memory after 10 minutes without work.
- **Depending on the machine** (`WHISPER=auto`): installed in deaf and hard-of-hearing mode, on a full version with an AVX2 processor, 4 cores and 12 GB of memory (16 with the AudioMuse sound analysis). Otherwise the script does without and says why in its summary. `true` forces it, `false` rules it out. Model (`WHISPER_MODELE`, Expert mode): `medium` with 8 cores and 16 GB, otherwise `small`; `base` is faster but rough.

#### Language of the presets: the crew's flag

ArrMada was born in France and is aimed first at French-speaking households: by default, everything is tuned for French audio. For another crew, the `LANGUE` setting (Réglages page, Modes section, or the wizard's first question, which suggests the browser's language on its own) switches the presets: `en` (English), `de` (German), `es` (Spanish), `it` (Italian) or `pt-BR` (Brazilian Portuguese).

Table: What LANGUE=en changes

| Area | `fr` *(default)* | `en` |
|---|---|---|
| Movies and shows | « ArrMada VF » profile: French audio preferred (or required), subtitled original as a fallback for shows | « ArrMada » profile: quality only, any language (French-only and fallback options hidden) |
| Playback (Jellyfin) | French track first, French subtitles | English track first, English subtitles |
| Subtitles (Bazarr, deaf mode) | French | English |
| Metadata and interfaces | Jellyfin, Seerr, Radarr, Calibre-Web, Navidrome, qBittorrent, Invidious, Plex in French | in English |
| Starting selection | 13 French radios, French-speaking YouTube channels and authors, French classics (Gutenberg) | 11 British and American radios (BBC, NPR, KEXP…), English-speaking channels and authors, English classics |
| Search sites | public French and English | public English |
| Accounts and weather | « famille » profile, `Profil1`…, weather in Paris | « family » profile, `Profile1`…, weather hidden until a city is chosen |

**German, Spanish, Italian, Brazilian Portuguese**: the same logic as French, carried over.

Table: What LANGUE=de, es, it or pt-BR changes

| Area | Setting |
|---|---|
| Movies and shows | profile « ArrMada DE » (ES, IT, BR): dubbed version preferred, or required (`VF_ONLY`), spotted in the release name (`GERMAN`, `CASTELLANO`/`LATINO`, `ITA`, `DUBLADO`/`DUAL`…); original with subtitles only (`SUBBED`, `VOSE`, `SUB ITA`, `LEGENDADO`) refused, except as a fallback for shows (profile « ArrMada VO »). No `MULTi`: on public sites it almost always means French + English |
| Playback and subtitles | audio track and subtitles in the language (Jellyfin, Bazarr; extra subtitle sites with no account: subf2m, and subtitulamostv in Spanish) |
| Metadata and interfaces | Jellyfin, Seerr, Radarr, Sonarr, Prowlarr, Calibre-Web, qBittorrent, Invidious in the language; movie folder titles in the language |
| Radios | 9 German stations (Deutschlandfunk, Bayern 3, 1LIVE…), 6 Spanish (Cadena SER, LOS40…), 7 Italian (Rai Radio 1 to 3, RTL 102.5…), 4 Brazilian (Antena 1, CBN…) |
| Search sites | public English ones and those of the language; private trackers of the language (the others: *Public sites in the other languages too* and, in Expert mode, *Private trackers of the other languages too*) |
| The rest | YouTube channels, authors and free books from the English selection; profiles `Familie`, `familia`, `famiglia`… |

The **country** (Seerr and Invidious regions, Jellyfin metadata, Internet TV channels) is worked out from the machine's time zone: United Kingdom, Ireland, Canada, Australia… in English; Belgium, Switzerland or Quebec in French; Austria or Switzerland in German; Mexico or Argentina in Spanish; Portugal in Portuguese. ArrMada's own pages (home page, Réglages, wizard) follow the browser's language: French, otherwise English (no German, Spanish, Italian or Portuguese pages yet); the script's log and commands stay in French.

**Best chosen at installation.** Changing the language later applies to movies requested afterwards and to settings the script still manages; what is already there (movies, accounts, settings changed by hand) keeps its language.

#### Live TV over the Internet: the lookout without a Freebox

Without a Freebox, Jellyfin still gets TV (`TV_INTERNET`, automatic): the **main free channels of the country**, the equivalent of free-to-air TV, over the Internet, with their logo and the programme guide. The country comes from the presets language and the time zone: France, Belgium, Switzerland, Luxembourg, Quebec, Canada, Germany, Austria, Spain, Italy, Brazil, Portugal, Ireland, United States, Australia, New Zealand. No channels yet for the United Kingdom, nor for Latin America outside Brazil.

- **A hand-made list per country**: pay channels (Canal+, Sky, Disney…) are never in it, even when a stream is around.
- **The streams** come from the public **iptv-org** listing. Every morning, `tv-internet` tries each one; a channel that does not answer is left out until the next day.
- **Official streams first**: those of the channels themselves (Arte, BFM TV, France 24, TV5Monde, ARD, ZDF, RTVE, Rai, Mediaset…) and of their licensed distributors. The main French channels (TF1, France 2, M6…) have no open official stream: their apps use tokens. They then only come through **third-party restreams**, kept as a fallback (`TV_INTERNET_TIERS`, expert setting): less stable, and not authorised by the channels. Turned off, France keeps 6 to 9 channels.
- **The programme guide**: xmltvfr.fr in France, epgshare01 elsewhere, matched by channel name.

With a Freebox, the box's TV stays the best (the box's own picture, no third party); `TV_INTERNET=true` adds the Internet channels next to it.

#### Plex and Airsonic: privateers as reinforcements

Jellyfin and Navidrome are the **recommended** players, and the default ones: free software, no online account, and tuned down to the last detail by the script (profiles, parental control, Freebox TV, discoveries, lyrics, radios). For a family already used to other apps, two reinforcements can come aboard (Réglages page, Famille section, or the first-run wizard):

- **Plex** next to Jellyfin, for movies and TV shows;
- **Airsonic-Advanced** next to Navidrome, for music.

Each has three positions:

Table: The three positions of PLEX and AIRSONIC

| Value | What changes |
|---|---|
| `non` *(default, recommended)* | Nothing: Jellyfin and Navidrome alone |
| `complement` | One more card on the home page: everyone picks their player |
| `remplace` | Its card takes the place of Jellyfin (or Navidrome) on the home page, which moves to the Administration page |

**Replacing does not mean marooning.** Even with `remplace`, Jellyfin and Navidrome stay installed: Seerr, disk clean-up, Freebox TV, music discoveries, lyrics and tests rely on them. They become the engine room; the crew only sees the reinforcement. Both players read **the same files**, read-only: nothing is copied, nothing is moved.

**Plex, the privateer with a letter of marque.** Plex Media Server is free but proprietary, and it only sails under the plex.tv flag:

- a **plex.tv account** is required, for the captain and for each family member (Plex > Settings > Users > Manage Home);
- hardware acceleration, downloads in the apps and playback away from home need a subscription (**Plex Pass**); the server works without it, using the processor;
- access from the Internet through plex.tv stays **off**, as for all of ArrMada (7); Tailscale (3.7) remains the only gangway;
- Plex is not behind single sign-on: its TV and phone apps could not get past the login page.

First visit, to do **from home**: open **http://plex.jollyrogerNN.home/web** (or `http://192.168.1.X:32400/web`), sign in to your plex.tv account, then accept to « claim » the server. No browser at hand: get a code at https://plex.tv/claim (valid 4 minutes) and type `arrmada-plex lier claim-XXXX` (root). Within the next 10 minutes, `arrmada-plex` closes the account-free access opened for that first visit, then creates the **Films**, **Séries** (and **Films libres**) libraries in French. NAS folders (4.11) are added if they are mounted at that moment; a NAS plugged in later is added by hand (library > *Edit* > *Add folders*, under `/media/nas`). A library deleted in Plex is never re-created. Status: `arrmada-plex etat`.

Plex does not know Seerr, but it does not matter: a requested movie shows up in Plex as in Jellyfin, as soon as Plex sees the file (it watches its folders live, and goes round again every hour).

**Airsonic, the old sea dog.** Airsonic-Advanced is free software, like Navidrome, with a more classic interface, podcasts and the same « Subsonic » phone apps. It is heavier (Java, about 400 MB of memory) and moves more slowly. The script gives it the `admin` account with the common password and removes the original `admin`/`admin`, which Airsonic quietly kept valid. Each family member gets an account, as in Navidrome: username = password = name in lower case (`profil1`). Airsonic scans the music at start-up, then on its own schedule. Discoveries, lyrics, radios and AudioMuse mixes remain Navidrome's privilege.

**Neither in the light version**: there is not enough memory (Jellyfin and Navidrome stay). Going back to `non` removes the container and its card; its data stays on disk (`/srv/containers/plex`, `/srv/containers/airsonic`) for a possible return. Backups keep their settings and accounts, but not their caches or pictures, which they rebuild on their own.

### 4.8 Family accounts

A single account for the whole family means war over « Continue watching ». So the script **prepares** a personal account per member, in Jellyfin (movies) and Navidrome (music). They stay **hidden** until the parents have switched them on: nothing to decide before installation.

Table: Accounts prepared by the script

| Account | Intended for | Recommended age limit |
|---|---|---|
| Profil1 | an adult | none |
| Profil2 | an adult | none |
| Profil3 | a teenager | « 12+ » |
| Profil4 | a child | « all audiences » to « 9+ » |

**Switching on a Jellyfin account (5 minutes, only once).** Sign in to Jellyfin with the `admin` account (*Manual login*), then *Dashboard → Users →* the account:

1. **Rename it** (*Profile* tab): « Helen » is warmer than « Profil1 ».
2. **A password for the adults** (*Password* tab): a 4-digit code is enough. Without it, anyone can click an adult's card.
3. **An age limit for the children** (*Parental control* tab): the maximum rating, and tick *Block items with no rating information* for movies and shows.
4. **Switch it on** (*Profile* tab): untick *Disable this user*, then *Save*. Its card shows up straight away.

The shared **« famille »** profile always stays without a password or limit: if the children use it alone, give it an age limit too. In Navidrome, nothing to do: everyone signs in with their account name in lower case, as user name and as password (`profil1`…).

The script never touches an account again once it is created: renaming it or setting it up breaks nothing. For more or fewer accounts, change `FAMILLE_MEMBRES`, then run the script again.

### 4.9 Changing flags: renaming the machine

Every address comes from the machine's name. To rename the ship:

```
hostnamectl set-hostname jollyroger02
bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh
```

The script updates everything on its own. Left to do on the crew's side: update the browsers' **bookmarks** and the server's address in the **music apps**, and **sign in again** once. In the Tailscale console, delete the old machine if it is still there.

### 4.10 Online settings: the captain's bridge

The **Settings** page (« Réglages », http://reglages.jollyrogerNN.home, or the *Réglages* card of the **Administration** menu) gathers the server's options, without opening the script.

**Two modes, at the top of the page:**

- **✨ Automatic** (default): only everyday choices are shown. The **advanced settings** (clean-up thresholds, line shares, music quality, minimum VPN speed, kept sites…) are chosen by the script, according to the machine and the connection;
- **🛠️ Expert**: everything is shown, with an « advanced » label on those settings.

In Automatic mode, nothing is really hidden: the value the script chose shows **in grey under the related option** (« Set by the script: after 90 days »), and each section's title says what it keeps for Expert mode (« + 11 advanced settings »).

An advanced setting changed by hand stays applied in Automatic mode: the section points it out, and **set everything back to automatic** hands control back to the script.

**In English**: the small list at the top right (next to *← Home*) switches the page to English. It follows the choice made on the home page, or failing that the browser's language. The server's own messages (installation steps, health check) stay in French.

![The Settings page in Automatic mode, « Films et séries » (movies and shows) section open: under the options, in grey, the values the script sets by itself; in the title, the number of advanced settings kept for Expert mode.](ArrMada_Documentation_images/reglages.png "The Settings page")

Table: Sections of the Settings page

| Section | What you set there |
|---|---|
| 🧭 Modes | downloads (and automatic downloads), copyright-free works (movies, music, books: one box each), full or light version, small demo sample |
| 🏠 Family | everyone's accounts, Jellyfin shared profiles, « back to home » button, Invidious sign-ups, « Livres » and « Bibliothèque » network folders, weather, home page logo |
| 🎬 Movies and shows | automatic downloads, quality (and fallback 1080p), French versions, shows in original version with subtitles if the French is late, hit movies and shows, live TV (Freebox) |
| 🎵 Music | followed artists, quality, discoveries |
| 📖 Books | authors followed in Bindery (crew manual, 7) |
| 💬 Subtitles | deaf and hard-of-hearing mode |
| 🔔 Alerts | alerts on phones (ntfy), and in Expert mode: e-mail, Telegram, Discord… (5.5) |
| 🧰 Maintenance | check each new version before installing it, night-time restart (5.2), backup (5.3), full tests at every installation |
| 🥧 Disk quotas | each kind of media's disk quota, lighter quality (4.5) |
| 🧹 Disk clean-up | preview and run by hand, a switch for each kind (movies, shows, music), clean-up thresholds and delays, badly rated movies, protected classics, orphan copies, unreadable files, disk-full alert (4.5) |
| 🗄️ More space | extra USB disks, filing order, margin kept free (4.11) |
| 📚 NAS | collection already stored (read-only), extra folder (writable), everything on the NAS and space granted to the clean-up, NAS account; another account for the extra folder in Expert mode (4.11) |
| 🔒 Downloads VPN | provider, credentials, country (4.12) |
| 🔎 Search sites | sites kept in Prowlarr, sites in other languages, Cloudflare bypass (4.13) |
| 🎟️ Private trackers | C411, The Old School, MyAnonamouse, RuTracker accounts… (those of the language, plus the international ones): each with its access note (4.13) |
| 🔁 Sharing and ratio | each tracker's rules and ratio (set one by one in Expert mode), seeding policy by disk size, archive reserve, cross-seeding, free torrents (4.13) |
| 📶 Internet connection | priority to the house on a small connection |
| 📍 Network | server address: lent by the router (DHCP) or fixed, recommended address, warning and « Got it » (3.5) |
| 🛰️ Remote access | Tailscale yes or no, and its key (3.7) |

**How to use it.** Open a section, change what you want, then **Apply**: the page runs the script again and shows its progress (a few minutes). Services are only cut if the change affects them (VPN, accounts, apps added or removed): avoid the family movie night then. A setting of the background tasks (clean-up, alerts…) cuts nothing. Options that do not apply stay hidden; a changed value is marked **changed here**, which **reset to default** clears. At the bottom of each section, **↺ Defaults for this section** resets all its changed settings at once; at the very bottom, **↺ Reset everything to default** does the same for every section. The list of what changes shows first, and nothing moves before **Apply**. Language, network (VPN, addresses), storage and passwords are never reset: no sawing off the branch you sit on.

**Four views, four tabs.** The page is split into four views, each with its card on the home page's Administration page, and tabs at the top to switch between them:

- **⚙️ Settings** (*Réglages* card): the everyday sections, from the family to the modes;
- **🩺 Ship's health** (*Check-up* card): the check-up, on-demand actions, shutting the server down, and the *Alerts* and *Maintenance* sections;
- **🗄️ Disks** (*Disks* card): each disk's space, and the *Disk quotas* (table of each kind's space), *Disk clean-up* (preview, run by hand and rules together), *More space* and *NAS* sections;
- **🔁 Trackers and ratio** (*Trackers and ratio* card, Administration page, download backstage): the *Search sites*, *Private trackers* and *Sharing and ratio* sections, taken out of the everyday settings.

The handy cards of these views:

- **🩺 Ship's health**: the latest health check, with a remedy for each point to review (and a **🔧 Repair** button when the fix can be done automatically, 5.5); apps in degraded mode and their **Install** button; the planned night-time restart; the **Run the check-up again** button (5.2, 5.5); and the **🧰 on-demand actions**: *Back up now* (5.3), *Change VPN server* (4.12), *Run the tests* (the script runs again with its end-to-end tests), *Export the settings*, to set up another ship on the same basis (3.3). The **Check-up** card of the Administration page leads straight there;
- **🗄️ Disks**: each disk's free space, and the **⏏️ Eject** button of USB disks (4.11);
- **⏻ Server** (Health view): **Shut down** and **Restart**. To turn it back on: a short press on the power button; everything comes back in three minutes. Tip: the BIOS option « Restore on AC power loss » set to *Power On* turns it back on by itself after a power cut.

**No more need to open the script.** All that remains there are the settings whose mistake would cut access to the page (machine name, folders, network, admin password) and the lists of preset radio stations and channels (add others in Navidrome and Invidious). The page only asks: a root program re-checks each request and refuses anything out of bounds.

### 4.11 Storage and shares: the loading dock and the home port

Three ways to add space or media, all settable on the Settings page, **🗄️ More space** and **📚 NAS** sections:

- **a USB disk**, for more space;
- **a NAS**, for more space, or to play a collection already sorted there;
- the **« Livres » and « Bibliothèque » network folders**, to drop books from a computer and pick from the ship's own.

#### More space without changing disks: extra holds

Is the disk full? No need to replace it: add an **extra disk** to it. ArrMada merges it with the server's disk into one big hold. The apps only see **a single folder**, bigger: nothing else changes.

![Three disks, one hold: new files first fill disk no. 1 up to its margin, then no. 2, then no. 3. The apps only see a single folder.](ArrMada_Documentation_images/cale-reunie-en.svg "The merged hold")

**Adding a USB disk:**

1. On any computer, create a folder named **`ArrMada`** at the root of the disk. That is its pass: a disk without this folder (a guest's USB stick, the holiday photos) is **never** touched.
2. Plug the disk into the server. Within seconds, it is adopted: the *Disks* card of the Settings page shows it.

**A disk, not a stick.** External hard disk or SSD only: **USB sticks are refused** (« removable » media or smaller than 120 GB). It is not a lasting use: continuous writing wears it out quickly, and one day it ends up in a guest's pocket, with half the movies on it.

Formats: **ext4** (recommended), **exFAT** or **NTFS**; no FAT32 (limited to 4 GB per file). A disk already full of movies? Before the first connection, put them in `ArrMada/films`, `ArrMada/series` and `ArrMada/musique`: they show up in the libraries. To have them renamed and known to Radarr too, follow steps 3 to 5 of « Bringing your collection into the hold », below.

> ⚠️ **Two golden rules for an adopted USB disk:**
> 1. **Always eject it before unplugging it**: **⏏️ Eject** button on the Settings page.
> 2. **Never reorganise its `ArrMada` folder from another computer.** The apps know where each movie is stored: a moved or renamed file makes them lose track of it.

Unplugged, the disk is simply absent: its movies disappear from the apps, without being erased or downloaded again, and come back when it is plugged in again.

**The other internal disks** (a rented server's second disk, a disk added inside the PC) are taken care of at each script run, however many there are:

- an **empty** disk (no partition, no trace of a file system or a RAID) is prepared on its own (one ext4 partition over the whole disk) and added;
- an **empty** partition, or one with an `ArrMada` folder at its root, is added **without being erased** (for example the large partition left free when installing a rented server);
- a disk that **already holds something else** is **never** touched: the check-up reports it, with the command to erase and add it, `arrmada-stockage initialiser /dev/sdX`. It shows its content, then asks you to type `EFFACER-sdX` to confirm (*effacer* is French for *erase*);
- a disk that carries the system, even partly (system mirrored on two disks), is never erased, but its other empty partitions are used.

Disks under 120 GB are ignored. To never look at internal disks: Settings page, *More space* section, Expert mode, *Other internal disks* (`STOCKAGE_DISQUES_INTERNES=false`).

**An extra folder on a NAS** works the same way: give a **dedicated, empty** NAS folder (for example `//nas.local/partage/ArrMada`), with a NAS account allowed to write to it. The server files and deletes movies there as on its own disks: never give it your personal collection's folder.

**The extra folder's account.** On a NAS, a shared folder is not necessarily open to everyone: the safest is to **reserve it for one account**, the only one allowed to write to it. In the **📚 NAS** section, give this account's user name and password: it serves the collection and the extra folder alike. If the extra folder is reserved for another account, Expert mode offers *Extra folder: other account*. Without an account, guest access is used, which almost never has the right to write. Account changed? The folder is mounted again with the new one within two minutes. An account that can read but not write is reported on the *Disks* card (« ⛔ write refused ») and in the log, with its name. Not needed with NFS, where the NAS allows the server by its address.

**Which fills up first?** By default, the server's disk, then the added disks (other internal disks and USB disks, in the order they arrived), then the NAS. Each disk keeps a 30 GB margin. Order and margin can be changed on the Settings page.

The disks' state shows on the **Disks** card, the Settings page and the server's welcome message. From the command line (root):

Table: Extra disk commands (root)

| Command | Effect |
|---|---|
| `arrmada-stockage` | State of each disk |
| `arrmada-stockage ejecter NAME` | Eject a USB disk (like the Settings page button) |
| `arrmada-stockage adopter /dev/sdX1` | Create the `ArrMada` folder on a disk and add it |
| `arrmada-stockage oublier NAME` | Forget a disk that will not come back (its files stay on it) |
| `arrmada-stockage initialiser /dev/sdX` | **Erase** an internal disk that holds data, then add it (confirmation to type) |

#### The « Livres », « Bibliothèque » and « Musique » network folders

Into the **Livres** network folder, you drag books from any computer: they join the library on their own (crew manual, 7). **Bibliothèque** shows every book on board, by genre then author, read-only. Sign-in: `admin` and the shared password. **Musique** shows all the music on board, read-only, with a separate account: `famille`, password `famille` (Windows refuses guests; this account can change nothing and see nothing else). The **ArrMada-Musique** file for VLC uses it, on the **📲 Install on this device** page (Help on the classic home page and in the Deck), which also offers shortcut, apps and radios for each device. Nothing else on the server is shared; `PARTAGE_LIVRES=false` (Settings, Family) stops the first two, `PARTAGE_MUSIQUE=false` the third.

#### The NAS collection, read-only

Years of movies, music or books on a NAS? ArrMada **shows them in its apps without ever changing them** (read-only).

Table: NAS folders added to the apps

| Setting | Example | Where it shows up |
|---|---|---|
| `NAS_FILMS` | `//nas.local/video/Films` | Jellyfin, with the other movies |
| `NAS_SERIES` | `//nas.local/video/Series` | Jellyfin, with the other shows |
| `NAS_MUSIQUE` | `//nas.local/music` | Navidrome |
| `NAS_LIVRES` | `//nas.local/livres` | Calibre-Web (the books are **copied** into it) |
| `NAS_UTILISATEUR`, `NAS_MOT_DE_PASSE` | `arrmada` | NAS account that can read these folders |

Accepted addresses: Windows share (**SMB**, offered by every NAS: `\\NAS\share` is written `//NAS/share`), **NFS** (`nas:/path`) or **SFTP** (`sftp://nas/path`).

**Guaranteed:** nothing is written to the NAS, and the clean-up does not touch it. With the NAS off, its media disappear from the apps without anything being erased, and come back with it. New items show up within the day; books are copied in small batches (a thousand in about four hours).

**Do not mix up the two uses of a NAS:**

Table: The two uses of a NAS

| | NAS collection (the strongroom) | Extra NAS (the cargo bay) |
|---|---|---|
| Setting | `NAS_FILMS`, `NAS_SERIES`… | `STOCKAGE_NAS` |
| The server can | only read | read, file and delete |
| Adds space? | no | **yes** |
| Folder to give | your collection's | a **dedicated**, empty one |

#### The spyglass: finding shares and testing an access

No need to know a folder's exact address any more. In the **NAS** section of the Réglages page:

- **🔎 Search the network shares** sweeps the house with the spyglass (about ten seconds): NAS, router (Freebox…), computers sharing folders over SMB or NFS. Each share found gets a **Use for…** drop-down list (movies, shows, music, books, extra folder), and the folder fields suggest it. A NAS that hides its SMB shares from strangers is pointed out: fill in its account, apply, then search again.
- **🧪 Test**, next to each folder, tries the access **before** applying, with the account and password as they are on screen (password not typed again: the saved one). The extra folder is also tried for writing (a test folder created then removed; nothing else is touched).

The result says **where it gets stuck**, step by step, and what to do:

Table: What the access test says

| Message | Cause | What to do |
|---|---|---|
| Name unknown on the network | the NAS's name does not resolve | use its IP address |
| Does not answer | NAS off, other network, firewall | switch it on, check the network |
| Answers, but not over SMB / NFS | sharing not enabled | enable it on the NAS |
| Account name or password refused | one of the two is wrong | the NAS never says which (on purpose): check both |
| Account unknown to the NAS (let in as a guest) | name misspelt or missing on the NAS | fix it, or create the account |
| Account accepted, but may not open the share | folder rights | give the account read access (and write for the extra folder) |
| Account disabled, locked, password expired | account state on the NAS | sort it out in the NAS administration |
| Unknown share, folder not found | typo in the path | the test lists the visible shares |
| The NAS refuses this machine (NFS) | address not allowed | add the server's address, shown, to the NFS share |
| SMB too old | NAS on SMB1 only | enable SMB2 or SMB3 |
| Writing refused | read-only account | give write access, or enter another account for the extra folder |

For an unknown account, most NAS (Samba: Synology, QNAP, TrueNAS…) let the visitor in as a **guest** instead of refusing: the test spots it and says so. Without that habit, the NAS only answers « account name or password refused ».

From the console (root): `arrmada-nas-sonde chercher`, `arrmada-nas-sonde tester //nas/video/Films` (add `appoint` for the extra folder's account and write test).

Useful command (root): `arrmada-nas etat` shows the state of each NAS folder.

#### Everything on the NAS: the ship only keeps the helm

A roomy NAS, a server with a small disk? The server hands everything over to the NAS and keeps only **the helm and the charts** (configuration and apps): **📚 NAS** section, give the extra folder, then tick **Everything on the NAS**.

Table: What goes where, everything on the NAS

| On the NAS | On the server |
|---|---|
| Movies, shows, music, YouTube videos | The configuration and the apps |
| | Books: the Calibre library is a database, which a network share can damage. Barely a few GB |
| | Downloads in progress: qBittorrent writes fast, in small pieces, and does not stop if the NAS turns off. The finished movie is copied to the NAS; the server's copy goes at the end of sharing (4.6). Allow 100 to 200 GB free |

- **What is already on the server moves to the NAS on its own**, in the background, without cutting anything (an hour for 300 to 400 GB over cable). Follow-up: welcome message, `arrmada-stockage`, or `journalctl -fu arrmada-stockage-migration` (root). Interrupted, it resumes where it was.
- **NAS off**: the media disappear from the apps without being erased; downloads wait for its return to be filed there.
- **The clean-up** goes by the space granted to ArrMada on the NAS (4.5).
- **Going back**: untick *Everything on the NAS*; the media stay on the NAS, new ones arrive on the server. **Never** empty the extra NAS address while media are there: they would disappear from the apps (bringing them back: by hand).

**No mischief in the neighbouring holds.** Three locks keep the apps away from what is none of their business:

1. **A dedicated, checked folder.** On first use, the extra folder must be empty (or contain only `films`, `series`, `musique`); otherwise it is refused (*Disks* card: « ⛔ not a dedicated folder »). Once accepted, it is marked with a `.arrmada-stockage` file.
2. **The apps only see it**, never the rest of the NAS; the collection is mounted separately, read-only.
3. **NAS accounts with limited rights** (recommended): an `arrmada` user that writes **only** to the extra folder and only reads the collection; or two accounts, one to read the collection (*NAS* section), the other to write to the extra folder (same section, *other account*, in Expert mode). Synology: *Control Panel → User → Create*, then the shared folder's *Permissions*; QNAP: *Users → Create*, then *Shared folder permissions*.

With NFS, the server writes on behalf of the apps: nothing belongs to root, which avoids « orphan » files on a NAS that turns root into a guest (*root squash*).

**Read-only and automatic filing get along fine.** Renaming, filing by genre and clean-up only concern what the server manages (Radarr, Sonarr, Lidarr, Calibre-Web). The NAS collection keeps its names and its order, and Jellyfin and Navidrome show it with the rest. Two consequences:

- **books are the exception**: copied into Calibre-Web, they get their genres in French and join the « Bibliothèque » folder like the others;
- **Radarr and Sonarr ignore the collection**: a NAS movie that turns up among the « hit movies » (4.4) may be downloaded a second time. Jellyfin then shows both copies; the clean-up may remove the server's copy, never the NAS's.

#### Bringing your collection into the hold (writable NAS)

A collection on a NAS the server can write to can be **renamed, filed by genre and handed over to Radarr and Sonarr**, once and for all. It then changes status: from read-only strongroom, it becomes part of the hold, which the server files as it sees fit.

> ⚠️ **Before casting off:**
> - **A backup first.** Renaming is final: the old file names are lost.
> - **Protect it from the clean-up**: without the « classique » tag (step 3), the automatic clean-up (4.5) may delete the collection's never-watched movies, like the server's.
> - **Music: leave it read-only.** Lidarr recognises an existing collection badly (rare albums, compilations, reissues) and may file it wrongly. Navidrome relies on the files' tags and does not need it sorted. Books are already copied: nothing to do.

1. **Open an extra folder on the NAS** (**📚 NAS** section): an empty `ArrMada` folder **on the same shared folder as the collection** (for example `//nas.local/video/ArrMada` for `//nas.local/video/Films`), with an account that can write. Wait for it to appear on the *Disks* card.
2. **Move the collection into it from the NAS itself** (instant on the same share): movies into `ArrMada/films`, shows into `ArrMada/series`, **each movie in its own folder**, ideally `Title (year)`. Then empty `NAS_FILMS` and `NAS_SERIES`, to avoid duplicates in Jellyfin.
3. **Introduce them to Radarr**: *Movies* → *Import* → choose `/data/films`. Radarr recognises each folder and suggests a movie: check the doubtful ones (short titles, remakes, same title and another year). Choose the « ArrMada » profile, and in *Tags*, put **classique**. **Do not import** the genre folders (Action, Animation…) if they are offered. Click *Import*.
4. **The shows to Sonarr**: *Series* → *Library Import* → `/data/series`, same check.
5. **Rename**: in Radarr, *Movies* → *Movie Editor* → *Select All* → *Organize*; in Sonarr, *Series Editor* → *Select All* → *Organize*. Radarr and Sonarr show each new name before giving it.

Within a quarter of an hour, `films-rangement` files the movies by genre, under their French title. Jellyfin finds them again by their TMDb identifier: what was watched stays watched, in principle (check on a few movies). After that, **never reorganise anything by hand** in the NAS's `ArrMada` folder.

### 4.12 The VPN: choosing your flag

With downloads (`TELECHARGEMENTS`, 4.7), everything goes out through a VPN; without them, no VPN at all. Seen from outside, downloads come from another country, never from the house. If the VPN drops, nothing goes out: downloads wait. Provider and credentials: Settings page, **🔒 Downloads VPN** section.

![Downloads leave the house through an encrypted tunnel and come out abroad, under the VPN's flag. If the tunnel drops, nothing goes out.](ArrMada_Documentation_images/vpn-pavillon-en.svg "The VPN, a flag of convenience")

**The criterion that matters: port forwarding.** It opens an entrance door at the end of the tunnel, so that others can share with the server. Without it, torrents are slower. Only three providers offer it automatically:

Table: Compatible VPN providers (November 2026)

| Provider | Port forwarding | Devices | For whom? |
|---|---|---|---|
| **Private Internet Access** ⭐ | ✅ automatic | unlimited | **the recommended choice** (and the default): everything you need, at a low price |
| **Proton VPN** ⭐ | ✅ (Plus plan) | 10 | the most protective; the free plan does not allow torrents |
| PrivateVPN | ✅ automatic | 10 | small budget with forwarding |
| Surfshark, NordVPN, ExpressVPN | ❌ | 8 to unlimited | work, torrents less efficient |
| Windscribe, FastestVPN | ❌ or manual | 10 to unlimited | not recommended here |
| VPN Unlimited | ❌ | depends on the plan | needs certificates put in by hand |

![The VPN section of the Settings page: the recommended provider is marked with a star, each field explains where to find the right value; in grey, the advanced settings chosen by the script.](ArrMada_Documentation_images/reglages-vpn.png "Settings: the VPN section")

**Which user name?** Rarely the account's e-mail: you need the provider's **OpenVPN** credentials.

- **PIA**: the `p1234567` user name and the account password.
- **Proton VPN**: *account.proton.me → VPN → OpenVPN / IKEv2 username*.
- **NordVPN**: *Nord Account → Service credentials*. **Surfshark**: *Manual setup → Credentials*.

**Countries**: in English (`Netherlands,Germany`); for PIA, they are regions (`Netherlands`, `DE Frankfurt`…). A nearby country is faster.

**A saturated server?** It happens: some evenings, a VPN server crawls while the line is perfectly fine. ArrMada keeps an eye on it:

- every 30 minutes, it measures the speed **inside the tunnel** (counting what qBittorrent receives at the same moment);
- if it stays below `VPN_DEBIT_MINI` (25 Mb/s by default, at most 30 % of the measured line) twice in a row, 90 seconds apart, the VPN restarts on another server in the chosen regions, then measures again. Each attempt cuts downloads for about a minute;
- at most two attempts per pass, then a 2-hour break, and 6 attempts a day;
- if nothing helps, an alert goes out to the phones (5.5): then try other regions.

**The entrance door slams?** In the same pass, ArrMada checks port forwarding. Down for more than 10 minutes: it restarts the VPN, at most once every 2 hours. The most frequent cause: the provider's server list has aged, because PIA renames its servers; Gluetun's log then says « certificate is valid for… ». ArrMada updates the list first. It also refreshes it every week, through the tunnel.

By hand, as `user`: `/srv/containers/scripts/vpn-debit.sh mesure` (measure) or `… changer` (switch server). History: `/srv/containers/debit/vpn-mesures.txt`.

Table: VPN speed check

| Variable | Default | Effect |
|---|---|---|
| `VPN_DEBIT_MINI` | `25` | Minimum expected VPN speed, in Mb/s. Below it, switch server. `0` = no check |

After a change, downloads pause for a minute. If the credentials are refused, the home page's status bar shows « VPN coupé » (VPN down) and the script's report says « AUTH_FAILED ».

### 4.13 Search sites (Prowlarr): the map of trading posts

Prowlarr knows which sites to search for a movie, a show, an album or a book. It keeps its list up to date on its own: every Monday, new public sites are added, and those down for two weeks removed. Two settings complete this sorting, **🔎 Search sites** section of the Settings page:

Table: Search site settings

| Setting | Default | Effect |
|---|---|---|
| `PROWLARR_SITES_VOULUS` | `EZTV,LimeTorrents,YTS,Torrent9` | Sites always kept, even when temporarily down |

Some sites ask you to prove you are human (« Let's check you are human »). A small automatic browser, the **Cloudflare pass**, passes this check instead of Prowlarr. Two to choose from (Settings > Search sites, `PASSE_CLOUDFLARE`): **FlareSolverr**, which gets through everywhere but takes ~530 MB of memory, or **Byparr**, 2 to 4 times faster and 4 times lighter (~120 MB), but stuck on a few sites (TorrentByte, in November 2026). By default (`auto`), the script picks Byparr in the light version and FlareSolverr otherwise. Either one replaces the other with nothing else to change, and both run under the same container name, `flaresolverr`: if searches often fail with one, try the other. When that is not enough, the site is put **on hold** (greyed out in Prowlarr), and tried again every Monday.

This check is expensive: about 90 seconds of browser at full throttle, every time. Yet Radarr, Sonarr and Lidarr re-read every site's new releases every quarter of an hour. Sites that go through FlareSolverr therefore lose this **watch** (Prowlarr profile « ArrMada recherches seulement »), but are still queried for every search. They get it back after 14 days without a check. Wanted sites (`PROWLARR_SITES_VOULUS`) and showRSS always keep theirs. List: `/srv/containers/scripts/prowlarr-cloudflare.txt`.

> A site on the list is a trading post, not a permission: you remain responsible for what you download.

## 5. Maintenance

### 5.1 Basic commands

The server maintains itself. These commands are only for taking a closer look or troubleshooting. The services belong to the user `user`: log in as `user` (`su - user`) for the `podman` commands.

```bash
podman ps -a                                  # state of the services
podman logs --tail 50 sonarr                  # a service's log
podman restart jellyfin                       # restart a service
systemctl --user restart podman-compose-stack # restart every service
```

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

- **Debian**: security fixes installed every morning. Kernel ones need a restart: the server **restarts on its own the following night, at 3:15 am**, and only in that case (three minutes of downtime). It postpones by a night if an installation, an update or a move to the NAS is running, or if someone is watching a movie (a movie paused in a forgotten tab does not count), seven nights at most. Time settable, or restart by hand: Settings page, 🔄 Updates section. No alert during this restart.
- **The services**: in **latest version automatically** mode, updated every **Sunday around 4 am** after going through customs (below).
- **The search sites**: list reviewed every **Monday** morning (4.13).
- **ArrMada itself** (the script and the manuals): a new version is looked for every day, installed **when you ask** (below, « Changing ships without leaving port »).
- **The script**: run it again after changing the CONFIG, or as soon as something goes wrong.

#### Sunday customs

The services follow the latest published version (`latest`): that is on purpose, so security fixes arrive within the week. But a new version can also change its settings, and break an app that was running perfectly well. So every Sunday, before letting a new version aboard, the server compares it with the one in service. The app leaves **latest version automatically** mode for **degraded mode** if:

- its **major version** changes (Radarr 7 → 8, for example): that is when settings change;
- the image changes its **ports**, **data folders**, **user account** or **start command**;
- its **release notes** (read on GitHub) mention a *breaking change*, *action required* or manual intervention.

In degraded mode, nothing changes: the app keeps its version and everything keeps running, just without the new features. An alert warns (« radarr en mode dégradé »), the **🩺 Ship's health** card of the Settings page shows it with the reason, and the terminal's welcome message recalls it. Read the release notes, then click **Install 8.0.0** on the page, or type `arrmada-maj accepter radarr`: the app goes back to latest version automatically. The same version is never flagged again; the next one goes through customs again.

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

ArrMada itself moves on too: new apps, fixes, revised manuals. Every morning, the server asks GitHub for the **latest published version** (never a trial pre-release). It does not install it on its own: you choose the moment. When a version comes out, the **🩺 Ship's health** card of the Settings page announces it, with a link to its release notes and an **Update to 1.2.0** button (or `arrmada-navire mettre-a-jour`, as root). The rest happens on its own, in 10 to 30 minutes:

1. **checked download**: the version's archive and its SHA-256 fingerprint come from GitHub; if the fingerprint does not match (file damaged or tampered with on the way), nothing is installed;
2. **copy of the current version** (the `/opt/ArrMada` folder and the settings in `/etc/arrmada`), to be able to go back without downloading anything;
3. **full backup** (5.3), if it is enabled; if it fails or is postponed, the update is cancelled;
4. the new version takes the place of the old one, then **the script runs** (apps down for a few minutes only if needed);
5. if the script **fails**, the old version comes back **on its own**, with its settings, and the script runs again: the ship sails on as before, and the Ship's health card says what happened.

After a successful update, the **↩️ Back to 1.1.0** button (or `arrmada-navire retour`) puts back the previous version and its settings, if the new one does not suit you. Only one step back is kept. If an app lost its settings along the way, the backup made just before brings them back (5.3).

Table: The arrmada-navire command (root)

| Command | Effect |
|---|---|
| `arrmada-navire` | Installed version, latest published version, last operation |
| `arrmada-navire verifier` | Asks GitHub for the latest version right now (done on its own every morning) |
| `arrmada-navire mettre-a-jour` | Installs the latest version, with a backup and automatic rollback on failure |
| `arrmada-navire retour` | Goes back to the version from before the last update |
| `arrmada-navire journal` | The last 40 lines of the log (`/var/log/arrmada-navire.log`) |

- **The installation line of the README** still works to update, but without this safety net: no backup first, no automatic rollback.
- **A development copy** (git folder) is never updated by `arrmada-navire`: `git pull`, then run the script again.
- **Checking a download yourself**: every release publishes a `SHA256SUMS` file with its fingerprints. In the download folder: `sha256sum -c SHA256SUMS --ignore-missing`.

### 5.3 Backup

**On its own, every night at 2:30 am** (`arrmada-sauvegarde`, Settings > Maintenance; *Back up now* button on the Ship's health card). A copy (restic) of everything that cannot be downloaded again: accounts, watch history, app settings and databases (`/srv/containers` without logs or caches), `/etc/arrmada`, `/var/lib/arrmada`, the book library, the script and the manuals. Movies and music are not in it.

- **Where?** On the first extra USB disk plugged in, else on the extra NAS, else on the server's disk. That last case protects from mistakes and failed updates, not from a disk failure: the health check says so. The repository is called `.arrmada-sauvegarde` (hidden folder at the root of the USB disk or the NAS folder), or `/var/backups/arrmada/depot`.
- **For how long?** 7 days, 4 weeks and 6 months. ~2 GB the first time, then a few MB per night.
- **Without stopping anything.** The apps are frozen for one or two minutes (`podman pause`), long enough for a consistent snapshot of their databases, then carry on where they were. Jellyfin is never frozen during a movie.
- **Away from home** (optional, against fire or burglary): Settings > Maintenance > Second copy. Example with a Hetzner Storage Box:
  - enter `sftp://u123456@u123456.your-storagebox.de:23/arrmada`;
  - authorise on the Storage Box the key given by `arrmada-sauvegarde cle-ssh`.

  The home backups are copied there every night, **encrypted**, since they leave the house.
- **Checks.** The health check shows the date of the last backup and warns after a failure. On the 1st of the month, part of the data is read back to check the repository.

> **No key to remember.** The home backups are not encrypted: a key stored next to them would protect nothing, and you can restore without having written anything down. In return, the extra disk holds every app password: **keep it like a bunch of keys**. Only the copy away from home is encrypted. Its key (`arrmada-sauvegarde cle`, as root) is itself inside the home backups; write it down elsewhere only if you want to read everything back after a fire.

Table: Backup commands (as root)

| Command | Role |
|---|---|
| `arrmada-sauvegarde` | back up now |
| `arrmada-sauvegarde etat` | last backup, destination, copy away from home |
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
su - user -c 'systemctl --user stop podman-compose-stack'
tar czf /path/backup/arrmada-$(date +%F).tgz /srv/containers /etc/arrmada /var/lib/arrmada /etc/stack-appareils.txt /opt/ArrMada
su - user -c 'systemctl --user start podman-compose-stack'
```

These backups hold the whole configuration and the passwords: **never publish them**.

### 5.4 Accounts and passwords

- **A single administration account everywhere: `admin`**, with the same password on every service. It is shown in the home page's status bar (one click copies it).
- **Forgotten it?** No panic, the key is in the hold. Two ways.
- **From the login page**: the **« Forgot password? »** link leads to a page that sends the captain a **one-time link**, valid for 15 minutes, to open from home. It arrives on the phones subscribed to the alerts (ntfy app, 5.5) and, if the captain's e-mail is set (wizard, Crew step, or Settings page, Alerts section), by e-mail. Once opened, the link shows the password a single time. At most one sending every 2 minutes and 5 per hour: a prankster at home cannot flood the captain's phone. ⚠️ Every phone subscribed to the alerts gets the link: only subscribe people you trust. Light version (no Authentik): no link on the browser's login window, open `http://reglages.<machine>.home/oubli` directly.
- **E-mail, with no mail server to run**: the ship writes through the captain's mailbox itself, as their phone would. Just give the address and the password for sending; the server is found on its own. A test e-mail is sent after each change (the result is in the script's summary; by hand: `arrmada-password mail-test`).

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

- **The home page's status bar**, updated every minute: VPN, disk, processor, memory, and a light per service.
- **Uptime Kuma** checks each service every minute.
- **The disk's health** is checked every morning: the status bar shows **Disque à surveiller** (disk to watch) or **Disque en panne** (disk failing) if needed. It is often the first part to give up on an old PC. Every Sunday at 3:30 am, each disk also tests itself: a short test, and on the first Sunday of the month a long test that reads the whole surface (a few hours, without stopping the service). A disk getting worse (more bad sectors than yesterday, failed test) triggers a new alert, even if it was already « à surveiller » (to watch).

**Receiving alerts on your phone** (free, no account):

1. install the **ntfy** app (Android, iPhone);
2. make up a topic name that is hard to guess, for example `arrmada-k7f2q9xw`;
3. in the app, **subscribe** to that topic;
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

The status bar and Uptime Kuma tell **whether** a service is running; the **health check** tells **what is wrong and what to do**. It runs every morning around 7 am, at start-up, and on demand (**Run the check-up again** button of the 🩺 Ship's health card, or `arrmada-doctor-doctor` as root). It changes nothing: it looks. Every point to review carries a stable **code** (`APP-ARRET`, `VPN-COUPE`, `DNS-KO`, `PLACE-HAUTE`…), handy to look for help or to note a failure. When the failure has a safe remedy, a **🔧 Repair** button appears on its line: restart the stopped app, reconnect the VPN or switch servers, restart a background task, set the clock right, run a backup, prepare a clean-up preview (nothing is deleted without your consent). The ship only performs actions known in advance, from a closed list; the page only sends the code, and the ship's doctor reads the remedy back from its own check-up, then runs the check-up again to show the result. No button? Then the decision is yours (tracker blocking, disk wearing out, alerts to set up): follow the advice on the line. From the command line: `arrmada-doctor-doctor reparer CODE` (root).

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

If the server is sluggish, run `stack-diag` (root) **while** it is slow: it measures the processor, the disk and memory, and says where the problem comes from. The most effective remedy is almost always the same: **an SSD for the system** (`/srv/containers`), with the hard disk keeping the media.

## 6. Damage and leaks (troubleshooting)

Even the best ship takes on water one day. Two reflexes: **look at the home page's status bar** (a red card is a « man overboard »), then **run the script again**, which repairs most damage. Otherwise, the tables below give the lead.

Table: Damage: services, network and access (administrator)

| Problem | What to do |
|---|---|
| « Man overboard »: a service in red | Wait 3 minutes (slow start). Otherwise, run the script again. To see the error: `podman logs --tail 50 <service>` (as `user`). |
| The `.home` addresses suddenly stop working | The server's address changed after an outage: the welcome message shows it in red. Run the script again, then switch to a fixed address or reserve it in the router (3.5). |
| The `.home` addresses do not work on one device | It does not use the server as DNS: normal, it switches to fallback mode (crew manual, 1). |
| « Le VPN hisse les voiles » (the VPN is setting sail) or « Bad Gateway » on qBittorrent, Prowlarr or Bindery; status bar « VPN (Gluetun), qBittorrent… en panne » | The VPN restarted without its passengers, or they stopped. The `vpn-voisins` safeguard restarts them within a minute, then restarts the searches. Otherwise, as `user`: `podman start gluetun`, then `podman restart qbittorrent prowlarr flaresolverr bindery`. |
| Seerr requests « processing » but qBittorrent empty | The searches failed during a VPN outage. Restart them, as `user`: `/srv/containers/scripts/vpn-voisins.sh recherche` (or Radarr/Sonarr → *Wanted → Search All*). |
| « No forwarded port » in the check-up | Repaired on its own within 30 min (`vpn-debit`, 4.12). Otherwise: `vpn-debit.sh changer`. |
| Very slow downloads | Saturated VPN server: `vpn-debit` switches on its own (4.12; log: `journalctl _SYSTEMD_USER_UNIT=vpn-debit.service`). Otherwise, try other regions. |
| qBittorrent: torrents « queued » while nothing moves | Limit changed by hand in qBittorrent, so no longer adjusted (4.6): *Options → BitTorrent → Torrent Queueing*. |
| Downloads blocked, « VPN coupé » (VPN down) | VPN credentials or country: Settings page, VPN section. Detail: `podman logs gluetun`. |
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
- **Only « Livres » and « Bibliothèque » are shared** on the network, with a password.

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
| api.github.com, github.com | new version of ArrMada? (every morning; nothing is installed without your go-ahead) | no setting |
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

Table: Scheduled tasks installed by the script

| Task | When | What it does |
|---|---|---|
| `podman-compose-stack` | at start-up | Starts every service |
| `stack-status` | every minute | Home page status bar |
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
| `films-rangement` | every 15 min | Movies filed by genre, under their French title (4.7) |
| `arrmada-stockage-migration` (root) | on demand | Everything on the NAS: moving the server's media to the NAS (4.11) |
| `livres-rangement` | every 30 min | Book genres in French; Bibliothèque folder by genre then author (crew manual, 7) |
| `torrents-menage` | every day, 6:15 am | Removes torrents that are done sharing (4.6) |
| `partage-ratio` | every 15 min | Minimum seeding and target ratio on private trackers; pauses autobrr when space runs short (4.13) |
| `decouvertes-musique` | every day, 6:40 am | Music discoveries (crew manual, 6) |
| `disque-sante` (root) | every day, 7 am | Disk health (5.5) |
| `disque-sante test` (root) | Sunday, 3:30 am | Short disk test; long test on the first Sunday of the month (5.5) |
| `stack-update` | Sunday, 4 am | Service updates, checked, with rollback (5.2) |
| `arrmada-sauvegarde` (root) | every night, 2:30 am | Backup of the configuration (5.3) |
| `arrmada-navire-verifier` (root) | every morning, around 7 am | New version of ArrMada? Nothing is installed without your go-ahead (5.2) |
| `arrmada-redemarrage-nuit` (root) | every night, 3:15 am | Restarts the server, only if a system fix requires it (5.2) |
| `arrmada-bilan` (root) | every day, 7 am, and at start-up | Health check for the Ship's health card (5.5) |
| `debit-auto-mesure` | Monday, 3:40 am | Measures the line's speed |
| `prowlarr-entretien` | Monday, 5:30 am | List of search sites (4.13) |
| `arrmada-reglages`, `arrmada-alimentation`, `arrmada-stockage-demande`, `arrmada-nas-sonde`, `arrmada-bilan`, `arrmada-navire` (root), `stack-maj-demande` | on demand | Settings page buttons: apply, shut down, eject, run the check-up again, install an update, update ArrMada or go back |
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
| `/var/log/arrmada-shellcheck.log` | Code review at each run (shellcheck): the script and every script it generates; empty when all is well |
| `/srv/containers/homer/` | Home page files, icons, and a copy of the manuals (`doc/`) |
| `/etc/samba/smb.conf` | « Livres » network folder (rewritten at each run of the script) |
| `/etc/update-motd.d/20-arrmada`, `/etc/issue` | Terminal welcome message and login screen |

## B. End-to-end tests

Each test sends a **real free work** through the whole chain and checks that it comes out with its metadata. Nothing is simulated: an unreachable source gives a « skipped » test. The works are then deleted, except those already in the library.

Table: End-to-end tests and free works used

| Chain tested | Work | Licence | Checks |
|---|---|---|---|
| VPN and download | *Big Buck Bunny* (Blender Foundation, 2008), torrent | CC-BY | qBittorrent goes out through the VPN's IP (no leak); data really received |
| Jellyfin | *Elephants Dream* (Blender Foundation, 2006), 480p, 99 MB | CC-BY 2.5 | scan, playing the file, online identification (TMDb details, year 2006, summary) |
| Navidrome | *Monkeys Spinning Monkeys* (Kevin MacLeod) | CC-BY 4.0 | scan and playback via the Subsonic API, tags (album, year, genre, duration), artist info online |
| Calibre-Web | *Le tour du monde en quatre-vingts jours* (Jules Verne), Project Gutenberg no. 800 | public domain | drop via the « Livres » network folder, automatic import, author and language read from the EPUB, presence in the OPDS catalogue |
| Invidious | *Big Buck Bunny* on Blender's YouTube channel | CC-BY | 1080p stream offered and downloaded at a good speed |
| MeTube | *Big Buck Bunny* on Blender's YouTube channel | CC-BY | MP3 download, title, artist and cover in the file, arrival in Navidrome |

Other checks are added, with no work to send on a voyage:

- **the NAS collection**, if there is one: each folder is mounted, read-only, and visible in Jellyfin or Navidrome;
- **storage**: each extra disk is part of the hold, a written file lands on the priority disk;
- **FlareSolverr and Prowlarr search**, the \*Arr's health and Seerr's links;
- **the Settings page**: options served, a forged request refused, monitoring active (without a real request, which would run the script again).

The works' addresses are set at the top of section 8b of the script (`E2E_FILM_URL`, `E2E_MUSIC_URL`, `E2E_BOOK_URL`, `E2E_METUBE_URL`).

## C. Glossary

This manual's technical terms, in everyday words.

**A – C**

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
- **E-reader**: an electronic-ink tablet made for reading books (Kobo, Kindle…).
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
| Installation | A script on a dedicated PC (Debian 13), everything sets itself up | A container (Docker, Unraid, Synology…), then a wizard |
| Resources | Some thirty containers, 8 GB of RAM recommended (light version below that) | About 100 MB of RAM announced |
| On top of the *Arr | Leak-free VPN, ad blocker, firewall, single sign-on, Jellyfin, Navidrome, books, YouTube, extra disks, clean-up, home page and Settings page for the family | Yours to provide; music in progress |
| Maintenance | Checked updates and automatic rollback, daily health check, tests at each run | `doctor` command, rollback in one command |
| Strengths | Everything linked from installation; no dependency on a third-party server | Five-minute trial, signed releases, 44 languages, a real community |
| Maturity | Personal project, a single captain, French-speaking | 2,400 stars, young and very active (nine releases in five days) |

HolyArrs figures: its GitHub repository. **ArrMada's limits**: 13,000 lines of Bash tied to their captain, a whole machine, some thirty containers, and dependency on the original apps.

**Which to choose?** HolyArrs if you already have a NAS, Plex or Jellyfin and a downloader, or to try in five minutes. ArrMada if you start from scratch with a PC and want the whole digital home ready to use, VPN included, that the family uses without help. And if HolyArrs matures, it could one day replace the \*Arr on board.

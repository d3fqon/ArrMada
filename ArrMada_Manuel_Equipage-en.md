---
titre: ArrMada
sous-titre: Crew manual
description: "Movies, shows, music, books: the user guide for the whole family"
version: 31 December 2026 (v1.25.0)
contexte: Turning a PC into a self-running media centre
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · rootless Podman
---

# Welcome aboard

ArrMada is the home's media server: movies, shows, music, books and ad-free YouTube, all in one place, for the whole family. This is the **crew** manual: it explains how to use it, without jargon and without installing anything. The person who set up the server and looks after it, the **captain**, has their own: the *Captain's manual*.

> ⚓ **A manual that speaks sailor.** Here, the language of the sea and of pirates makes things easier to picture: the server is a **ship**, the family its **crew**, the disk its **hold**, and the apps are **deckhands**, each at their own post.
>
> It is a nod to the project's name, ArrMada (« Why « ArrMada »? », below), and to a whole string of references, from *Peter Pan* to *Pirates of the Caribbean*. No need for sea legs: each image is explained the first time it appears, and the small glossary at the end translates the technical words into landlubber's language.

> 🇫🇷 **A French ship.** ArrMada was born in France: out of the box, movies arrive in their French version, subtitles are French, and some apps and screenshots in this manual are in French. The captain can change the preferred languages; the menus and buttons named here are given with their French label when the screen shows it in French.

> 🦜 **A word from the parrot about this translation.** The author is not bilingual, though dreaming of chatting in every language of the seven seas. Only the French manuals come from the author's own quill: this English one is mostly a machine translation, partly proofread by the author, who, once again, is not fluent enough to vouch for every word. If a sentence sounds like a parrot repeating what it overheard in port, now you know why: corrections are most welcome on the project's repository.

**Only one address to remember: http://jollyrogerNN.local.** Everything starts there: one click on a card of the home page, and off you go. Chapter 1 explains how to open it, chapter 11 what to do if something gets stuck. An unknown word? The small glossary at the end explains it in one sentence.

> In this manual, `jollyrogerNN` is the server's name and `192.168.1.X` its address. At home, the captain gives you the real ones (for example `blackpearl`): just replace them.

## Why « ArrMada »?

The name is a portmanteau, and behind it hides a whole series of winks.

**« Arr »** first. The apps that automatically search for and sort movies, shows and music all have a name ending in *-arr*: Sonarr, Radarr, Lidarr, Prowlarr… They are called the « \*Arr » family. The suffix is itself a joke: it is the « Arrr! » that pirates shout when boarding a ship.

**« Armada »** next: from the Spanish *armada*, « armed fleet », like the « Invincible Armada » of 1588. A whole fleet sailing together, like the thirty or so services of this server.

Seen from the opposite shore, that « Arrr… » might also be the last word of the Arcom (heir of Hadopi, the French anti-piracy authority), as it watches this ArrMada rise on the horizon: a last stand, choked before it could even finish its own name.

**« Pirate », finally, a word that means « to try ».** From the Latin *pirata*, taken from the Greek *peira*: « the attempt, the trial », the root of **experience** and **expert**. A pirate is first of all a daring soul trying their luck; around 1700, the great powers turned them into sea bandits, while their cousin the **privateer** did the same job with the king's permission.

The word has kept a whiff of adventure, from *Treasure Island* to pirate radio stations. ArrMada boards no galleon: its only attempt, in the Greek sense, is to do a lot with little, a simple PC and a whole family on board.

**The logo** takes up the pirate flag: an audio cassette over two crossed bones, born in the 1980s with the British anti-copying campaign « *Home Taping Is Killing Music* », then taken up on the sail of *The Pirate Bay*.

**The ships, finally**, bear the name of a famous ship, drawn at random at installation: the **Jolly Roger** (the pirate flag, and Captain Hook's ship in *Peter Pan*), the **Black Pearl**, the **Flying Dutchman** or the **Queen Anne's Revenge** (*Pirates of the Caribbean*), the **Executor** and the **Devastator** (Darth Vader's Star Destroyers), the **Arcadia** (Captain Harlock), or two real ones: the **Belem** and the **Hermione**. ArrMada's captain has no hook and no crocodile on their heels: only a regular tick-tock, the Sunday updates at 4 am. A number, if there is one ("Black Pearl 02"), keeps two ships from fighting over the same name on the network.

> The flag is pirate, but the crew stays within the law. ArrMada provides no works: it sets up existing software. Without downloads, the ship only takes aboard free works and your own files. With them, it fetches what the crew asks for, and the new releases the captain allowed it to follow: everyone remains responsible for what they ask, because downloading or sharing a copyrighted movie, piece of music or book without its authors' consent is illegal, even with a VPN.

## The crew

Each service has its post on board. The family only meets a few of them, all one click away from the home page:

Table: The crew's services

| On board | Service | What it is for | Chapter |
|---|---|---|---|
| The bridge | Homer | The home page: the whole ship at a glance | 2 |
| The master-at-arms | Authentik | One account for every service | 3 |
| The screening room | Jellyfin | Movies, shows and TV, on the TV, the PC or the phone | 4 |
| The request log | Seerr | Ask for a movie, the crew does the rest | 5 |
| The ship's drum | Navidrome | Music and radio | 6 |
| The ship's library | Calibre-Web and Bindery | Books, online or on an e-reader, and the ones you ask for | 7 |
| The spyglass | Invidious | YouTube without ads or tracking | 8 |
| The cabin boy | MeTube | Brings a video or its music aboard | 9 |

Behind the scenes, some twenty other deckhands search, download, sort and keep watch, day and night. Nobody needs to know them: that is the captain's business.

## Everything is already set: the work in the shadows

You switch on the TV, you open Jellyfin, and the movie is there. You start the music, and the cover shows up, the lyrics scroll by. It looks very simple. It is not at all.

Normally, setting up such a server takes an enthusiast weeks: installing each app, introducing it to the others, creating the same accounts ten times, tuning hundreds of options. Here, it all fits into a single run:

- **Some thirty apps that already know each other**: they pass movies, albums and books to one another, and keep an eye on each other.
- **One account for everything**, password-free profiles for the family, and personal accounts ready to go.
- **All in French**: movies dubbed in French, French interfaces, artist biographies, translated book genres (« Aventure » rather than « Submarines (Ships) -- Fiction »), subtitles if needed.
- **A ship that does not leave empty**: 13 radio stations, YouTube channels, followed artists and authors, the hit movies of the moment, and even live TV.
- **A tidy hold**: each movie under its French title and in its genre, each album with its cover, each book on its shelf.
- **A quieter home**: ads blocked on every device, and downloads that go through a discreet tunnel (VPN).
- **A ship that maintains itself**: updates checked before they are installed, disk clean-up, a health check every morning, an alert to the captain if something goes wrong.

> **A word from the crew.** Behind each card of the home page lie hours of trial and error: an install script that grew so big it had to be split up, the way you stow a hold, into a short conductor that reads nineteen steps in order (settings, system, disks, apps, accounts, tests…) and some fifty tools placed on the ship to look after it day to day; more than 130 options, some thirty tests at each installation. If you have nothing to do, that is all the captain's work. A thank-you, or a glass of rum, will always please them.

**The ship in cross-section.** A ship is like an iceberg: you only see the top. On **the deck**, the family: the home page, the movies, the music, the books. In **the hold**, a small troop works day and night without ever asking for a break or for rum.

![The ship in cross-section. At the top, the deck: what the family sees. At the bottom, the hold, where everything happens on its own. In red, a movie's voyage: (1) requested in Seerr, (2) noted by the quartermasters, (3) searched for by the lookout, (4) downloaded through the discreet tunnel, (5) stored in the treasure, (6) ready to watch in Jellyfin. Music and books follow the same path.](ArrMada_Documentation_images/navire-en-coupe-equipage-en.svg "The ship in cross-section, crew version")

# The user guide


## 1. First of all: opening the home page

**Only one address to remember: http://jollyrogerNN.local.** It opens the home page on any computer, phone or tablet in the house. After that, one click on a card is enough. If it does not open, try `http://192.168.1.X`: the « X » is chosen by the router, and it shows on the server's screen and in the router's list of connected devices.

> ✅ **Recommended setup: touch nothing.** Everything works as is, on every device. The home page adapts on its own: there is no setting for you to change.

**Two modes, chosen on their own.** Depending on the device, the home page opens the services in one of these two ways:

Table: Normal mode and fallback mode

| | Normal mode | Fallback mode |
|---|---|---|
| When? | the router (or the device) has been set up by the captain | nothing has been set up |
| Signing in | only once for every service | each service asks for its password |
| Ads | blocked | not blocked |

**The secret of normal mode: the ship's directory (DNS).** To open an address like `jellyfin.jollyrogerNN.home`, each device asks a **directory**, the *DNS*, which machine it belongs to. Usually the router answers, and it has never heard of the ship. When the device asks **the server's** directory instead, two bonuses arrive at once: each service has its own address, with a single password for all of them, and ad addresses get no answer: the ads go overboard, on every device, even inside apps.

![The server's directory gives the address of the services and leaves ads unanswered.](ArrMada_Documentation_images/dns-annuaire-en.svg "DNS, the ship's directory")

**To go further (optional).** Normal mode is a bit more comfortable. Best of all: ask the captain, who sets it up **once for the whole house**, on the router. If the router does not allow it, a device can be set up by hand, by giving it the address `192.168.1.X` as its « DNS »:

- **Windows**: [Microsoft help](https://support.microsoft.com/en-gb/windows/essential-network-settings-and-tasks-in-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9); **Mac**: [Apple help](https://support.apple.com/en-gb/guide/mac-help/mh14127/mac);
- **iPhone, iPad**: *Settings → Wi-Fi →* (i) *→ Configure DNS → Manual*;
- **Android**: trickier (the phone's address must be fixed too): ask the captain.

> ⚠️ **Careful with laptops.** Set by hand, the DNS follows them everywhere: at work, at the hotel or at friends', no website would open any more. It then has to be set back to « automatic ». When in doubt, touch nothing: fallback mode works very well. On a phone, the setting only applies to the home Wi-Fi.

## 2. The home page

Open **http://jollyrogerNN.local**. You will find:

- one card per family service (movies, music, books, requests…), with a light (green = online, orange = starting, red = down);
- at the top, the **status bar**: the weather, the server's state and the credentials to give when a page asks you to sign in (one click copies them);
- the **Administration** menu: the captain's tools, kept apart so that the home page stays the family's. Nothing for the crew to do there;
- the **Quick help** menu, which sums up the essentials of this guide as cards;
- the small language list, at the top right next to the theme button, switches the home page to English or back to French (**Français**), without leaving the page. A browser set to English shows it in English straight away;
- the **Online manual** and **PDF manual** menus, which open this manual.

![The home page: the server's state at the top, then one card per service with its light; at the top right, the language list. Clicking the user name or password in the bar copies it (hidden in this screenshot).](ArrMada_Documentation_images/accueil-en.png "The Homer home page")

![The Quick help page: first steps, apps for phones and e-readers, and what is good to know.](ArrMada_Documentation_images/aide.png "The home page's Quick help page")

**Back to port in one click.** In each app opened from the home page, a small **tab with the pirate flag**, on the left edge of the screen, brings you back home (with the Deck, it brings you back to the Deck). In the Jellyfin app (phone, TV), it is the **Accueil ArrMada** line of the ☰ menu.

![The pirate-flag tab, on the left edge (here in Navidrome): one click brings you back home.](ArrMada_Documentation_images/bouton-accueil.png "The back-to-home button")

**In short.** ① Open **the Deck** from the home page. ② Pick a tab: **Movies**, **Shows**, **Music** or **Books**. ③ Click **Play**. The rest, below, is for the curious.

**The Deck (« Le Pont » in French): everything in one place.** The card **The Deck** on the home page (or http://pont.jollyrogerNN.home) opens a dark interface, streaming-platform style. At the top of the home page, a large poster offers to **Resume** the movie in progress; below come what you were watching, recently added movies, shows and albums, then the apps to **Watch, listen, read** (Jellyfin, Navidrome, Calibre-Web, Invidious…), followed, more discreetly, by those to **Request something** (Seerr, Lidarr, Bindery, MeTube: the ship does the rest on its own) and, at the very bottom, a way to **support ArrMada**. Your avatar is changed in **My preferences → My avatar** (or with a click on your name, top right): a drawing from the gallery, by category, or a photo; it follows on the TV, in Jellyfin. Covers fit on two rows: **Show more +** shows the rest. The **Music** and **Books** tabs only appear if the captain left them on. The **Movies**, **Shows**, **Music** (by album or by **Artists**) and **Books** tabs show the whole library, sorted as you like; **Discover** is for searching and requesting a movie or a show in one tap. Server tracking stays at hand in the **More** menu: **In progress**, **Calendar**, **App status**, **Help** (first steps, phone and e-reader apps with the address to copy, manuals), **My preferences**. **Play** (or **Resume**) starts the movie right away, full screen, where you left off; Jellyfin remembers the position, so you can finish on the TV. **View details** opens the movie in Jellyfin (trailers, cast, choice of version). A show resumes at the next episode. An album plays right there: a small player bar stays at the bottom while you wander around (and on the phone's lock screen). A book opens its sheet: **Read** (PDF, in the browser) or **Download** (EPUB, for the phone's reading app). Navidrome, Calibre-Web and the e-reader are still there, and each app keeps its card. Dark or light, in six languages: it is all in **My preferences**. Prefer the cards? **My preferences → Interface → Classic**, or **Open the classic home page** in the **More** menu: this choice only applies to this device. Click your name, top right: **My account and password**, and **Sign out** (of every app at once).

## 3. Signing in

A **single account** (Authentik) opens every service, once per session:

- sign-in address: http://auth.jollyrogerNN.home
- your user name is given to you by the captain; at this same address you change your password (bottom of the page) and sign out (avatar menu, top right);

![The sign-in page, on the ship's treasure map: user name, then password; below, the door for friends passing by (🧭 Enter as a guest, labelled in the ship's language). Once signed in, every service opens without asking again. Captain Jack watches over Tortuga, the Kraken of Requests over the movie orders.](ArrMada_Documentation_images/connexion-authentik.png "The Authentik sign-in page")

![« My account »: change your password at the bottom of the page.](ArrMada_Documentation_images/mon-compte.png "« My account » in Authentik")

**Friends passing by?** Under the form, the **🧭 Enter as a guest** button opens the Deck with no account and no password: movies, shows, music and books already aboard, nothing else (no requests, no settings; among the apps, only Invidious, ad-free YouTube), and nothing is kept of what they watch. **Sign in**, top right, goes back to the form.

Jellyfin and Invidious do not need this login from home. Navidrome, Calibre-Web, Seerr, Uptime Kuma and Portainer **also** have their own sign-in screen.

## 4. Watching a movie or a show — Jellyfin

- Browser: **http://jellyfin.jollyrogerNN.home** (or the Jellyfin card on the home page) → click your profile, **leave the password empty** and click **Sign in** (« Se connecter »). Tick « Remember me »: the device then stays signed in.
- TV / phone: the **Jellyfin** app (Android, Android TV, Fire TV), **Streamyfin** (iPhone, iPad) or **Swiftfin** (Apple TV). The server usually shows up on its own in the list of servers found: pick it. Otherwise, just type the server's address (`192.168.1.X`, shown on the home page), and nothing else: the app finds the rest. To take movies out of the house: chapter 10.
- **Easiest**: the Deck → *More* → *Help* → **📲 Install on this device** (or the classic home page → *Help*). The page recognises the device and offers: an ArrMada shortcut on the desktop or home screen, the right Jellyfin and music apps with the server address to copy, and a QR code to scan from the phone.
- **On the TV, step by step**: the remote's *Home* button → the app store (*Google Play* or *Appstore*) → search « Jellyfin » → *Install* → open it: the server shows up, pick it, then your profile. Only once: afterwards, the app opens straight away.
- **Sending from the phone (Chromecast, Google TV)**: in the phone's Jellyfin app, the *Cast* button (small screen at the top) sends the movie to the TV. If the TV already has the Jellyfin app, better use it: finer picture, and the remote is enough.
- **Several screens at once**: yes, one each. When a TV cannot play a movie as is, the server converts it on the fly: an old PC keeps up with one or two at a time, beyond that the picture may stutter. With their own account, everyone finds their « Continue watching » on any screen.

![1. Click your profile (here « famille », the family profile, under the ArrMada flag): the instructions are recalled just below.](ArrMada_Documentation_images/jellyfin-profils.png "Jellyfin: choosing the profile")

![2. Leave the password empty, tick « Remember me », then « Sign in ».](ArrMada_Documentation_images/jellyfin-mot-de-passe-vide.png "Jellyfin: signing in without a password")

![3. Jellyfin's home: movies, shows and live TV, then « Continue watching » and, further down, the latest movies and shows added (music is in Navidrome).](ArrMada_Documentation_images/jellyfin-accueil.png "Jellyfin: home page")

**A tidy hold.** Each movie arrives under its French title; in the « Films » library, you can filter by genre.

**Public-domain treasures.** The **Films libres** (free movies) library fills up on its own, a few movies each night: the great copyright-free classics (Chaplin, Keaton, *Metropolis*, *Battleship Potemkin*…) and short films, the best known first. Free music arrives the same way in Navidrome (« Libre » folder), and classics of French literature in the library. It is all legal, to watch and share with a clear conscience. The captain can also stop there: without downloads, the ship lives on these treasures and your own files, without Seerr or a VPN.

**Your own account.** The « famille » profile (« family » if the ship is set up in English) mixes everything up: a parent's « Continue watching » sits next to the youngest's cartoon. So the server prepares four personal accounts (**Profile1** to **Profile4**), each with its own « Continue watching » list, favourites and history. They stay hidden until the parents have switched them on: that is for them to sort out with the captain. The « famille » profile is always there, with no password. The captain creates or activates an account in two minutes (Settings page, **👥 Manage the crew** button): one user name and one password, the same for signing in, movies and music. For a child, they also pick an **age level** (in the US: 🧸 Little one: « G » only; 🧒 Child: up to « PG »; 🧑‍🎓 Teen: « PG-13 »; 🎧 Older teen: « R »; 🧑 Adult: everything; in the UK and Ireland: « U », « PG », « 12 », « 15 »; the levels follow the server country's ratings); with the year of birth, the level goes up on its own with age. They can also set a daily **screen time**, from 30 minutes to 4 hours.

**In French, please.** When a movie exists in several languages, Jellyfin starts the **French version** by default: out of the box, John Wick speaks the language of Molière. For another language, just for this movie: on its page, **Audio** menu, before starting playback (or the ⚙️ icon during playback). To switch to the original version **once and for all**: profile icon → *Settings* → *Playback* → *Preferred audio language*. A movie with no French version stays in its original language.

![4. A movie's page: the French track (« French ») is already selected; the Audio menu offers the other languages.](ArrMada_Documentation_images/jellyfin-film-audio.png "Jellyfin: choosing the audio language")

**To each their own language.** The captain can set your account once and for all (*Settings* → 👥 *Manage the crew* → *Languages*): movies in the original version or another language, subtitles only when needed, always or never, and in which language. One watches in the original with subtitles, the other in the crew's language, from the same file. And while playing in Le Pont, a menu at the top right changes the **soundtrack** when the movie has several: it picks up at the same spot. Note: a movie that only came in one language won't start speaking Japanese, however nicely you ask.

**Subtitles (deaf and hard-of-hearing mode).** If the captain has switched it on, each movie and episode gets a subtitle in the crew's language (**English** or **French**) on its own, preferably one made for the deaf and hard of hearing (the dialogue, but also *[door slams]* or *♪ ominous music ♪*). It shows automatically, even on a movie in French; the **CC** button lets you choose another one or hide it. A movie that has just arrived may wait a few hours for its subtitle. On a powerful enough server, a movie that has none anywhere even gets a subtitle written by the server itself, by listening to the dialogue: it comes a day or two later, with the words only, and now and then a word misheard. Not everyone has to have them: the captain can keep automatic display for deaf or hard-of-hearing members only (« 🦻 Always shown », Languages step of their account); for the others, subtitles stay one press of the **CC** button away.

**Live TV.** Jellyfin also offers free channels, with their logos and the programme guide: **Live TV** section, **Channels** and **Guide** tabs. Behind a Freebox (a French ISP router), they are the French DTT channels it broadcasts (TF1, M6 and their sister channels are missing: Free does not share them). In deaf and hard-of-hearing mode, each one also comes in a subtitled version, **« … sous-titrée »**, right after the others: France 2 is 2, France 2 sous-titrée is 102. Without a Freebox, they are the main free channels of the country, received over the Internet; every morning the server tries each channel, and one that does not answer disappears until the next day. Pay channels are never included.

**What if the home page shows Plex?** The captain can add **Plex**, another app for the same movies and TV shows, next to Jellyfin or in its place on the home page. You then need a free plex.tv account: the captain invites you into the « Plex home », then you sign in with that account, on the Plex card of the home page or in the **Plex** app on the TV or phone. The movies are the same: only the way you watch them changes.


## 5. Asking for a movie or a show — Seerr

1. Open **http://seerr.jollyrogerNN.home**, sign in with the **famille** profile (empty password), as in Jellyfin.
2. Search for the title → **Request**.
3. The request is accepted right away. The movie is searched for, then downloaded, and it appears in Jellyfin on its own, usually within a few minutes to a few hours: time to make the popcorn, or to let it cool down.

![Seerr, Discover page: trends and popular movies, or the search bar at the top (spoof movies, made up for the screenshots).](ArrMada_Documentation_images/seerr-decouvrir.png "Seerr: Discover page")

![A movie's page: the « Request » button at the top right is all it takes.](ArrMada_Documentation_images/seerr-film.png "Seerr: a movie's page")

**And then what happens?** Nothing to do: the whole crew gets busy behind the scenes, in the order below. The captain does not even need to be woken up.

![A movie's voyage: from the request in Seerr to the bill in Jellyfin, in six ports of call. The search and the download go through the VPN tunnel.](ArrMada_Documentation_images/voyage-film-en.svg "A movie's voyage")

Good to know:

- movies arrive in their **French version**, in HD quality;
- a movie **with no French version available** stays « requested » and will be downloaded as soon as a French version comes out. A **show** still without a French version after three weeks arrives in its original version with French subtitles, then switches to French on its own when it comes out;
- a movie still in cinemas is only downloaded once it is out to rent or buy (VOD, Blu-ray);
- **your requests jump the queue** ahead of the automatic downloads and start right away.

## 6. Music — Navidrome

- Browser: **http://navidrome.jollyrogerNN.home** (Navidrome login). If it shows in the wrong language on the first visit: reload the page (**F5**).
- **Radio**: **Radios** menu, 13 stations (France Inter, RTL, franceinfo, NRJ, Skyrock…); one click to listen.

![Navidrome: all the music in the house, each album with its cover. The left menu leads to artists, songs, playlists and radio stations.](ArrMada_Documentation_images/navidrome-albums.png "Navidrome: the albums")

![The Radios menu: one click on a station to listen to it.](ArrMada_Documentation_images/navidrome-radios.png "Navidrome: the radio stations")

- Phone: a « Subsonic » app — Symfonium (Android, the most complete), Amperfy (iPhone), Substreamer (Android, iPhone). Server: `http://navidrome.jollyrogerNN.home`. User name and password: **the same word**, your profile's name in lower case (`profile1`, `profile2`…). Change it in Navidrome (profile icon → *Personal*) if you care to.
- **On a computer, with VLC**: the same page (📲 *Install on this device*) gives **ArrMada-Radios** (every radio on board, without Navidrome) and **ArrMada-Musique** (all the music in the house, through the **Musique** network folder, account `famille`, password `famille`, read-only). Double-click, and VLC plays.
- **Everyone has their own account**: your playlists, favourites and « recently played » stay yours. No more « Nap time » playlists invaded by someone else's metal (and the other way round).
- **Discoveries**: each week, your « Découvertes » (discoveries) playlist suggests two artists close to what you listen to and like (the ♥ heart). The more hearts you give, the better it aims.
- **Biographies and lyrics**: artist biographies in French, and synchronised lyrics while listening.

- **Sound analysis (AudioMuse-AI), on powerful machines only.** Each night, the music is « listened to » to draw its sound fingerprint. What you get:
  - in Navidrome, **Instant mix** on a song: a queue of tracks that *sound* alike, whatever the artist;
  - every Sunday, **mood playlists**;
  - on **http://audiomuse.jollyrogerNN.home** (admin account): free-text search (« calm piano »), a map of the music, settings.

  Only on a powerful enough server: otherwise, these features do not show up.

**What if the home page shows Airsonic?** The captain can add **Airsonic**, another app for the same music, with a more classic look and podcasts. Username and password: the same as for Navidrome (your profile in lower case), and the same « Subsonic » apps on the phone, with the address `http://airsonic.jollyrogerNN.home`. Discoveries, lyrics and radios stay in Navidrome.

## 7. Books — Calibre-Web and Bindery


- Read online: **http://calibreweb.jollyrogerNN.home**.

![Calibre-Web, the ship's library: one click on a cover to read the book online or download it. The left menu sorts by author, series or category.](ArrMada_Documentation_images/calibreweb.png "Calibre-Web: the library")

- E-reader (KOReader, Moon+ Reader…): OPDS catalogue `http://calibreweb.jollyrogerNN.home/opds`.
- Kobo: ask the captain for syncing, they switch it on once and for all (Calibre-Web → Admin → Configuration → Kobo sync); after that, books arrive on the e-reader on their own.
- **Kindle or PocketBook**: in The Deck, on a book's page, **📧 Send to my e-reader**. The first time, give the e-reader's address (…@kindle.com or …@pbsync.com); the page explains where to find it, and which address to approve at Amazon (the captain's). Then one click is enough: the book arrives within a few minutes. Only possible if the captain has set their e-mail.
- Ask for a book: **http://bindery.jollyrogerNN.home** → follow an author or search for a title; it arrives in Calibre-Web on its own.

![Bindery: the followed authors (« Monitored »). The green « Add author » button follows a new one; their books will arrive in Calibre-Web on their own.](ArrMada_Documentation_images/bindery.png "Bindery: the followed authors")

- **Authors already followed**: some fifteen of the most-read authors (Musso, Bussi, Dicker, Hugo, Verne…): their books arrive on their own, and new ones when they come out.
  - An author you do not like: remove them in Bindery. Some books arrive within minutes, others within days.
- **Dropping your own books from a computer**: open the **Livres** (books) network folder and drag the files into it (epub, pdf, mobi, azw3, cbz…), one by one or whole folders at a time. They are converted if needed, shelved in the library within one or two minutes, then vanish from the folder: that is normal, they are aboard.
  - Windows: in File Explorer's address bar, type `\\jollyrogerNN.local\Livres` (the machine also shows up under *Network*).
  - Mac: Finder → *Go* → *Connect to Server* → `smb://jollyrogerNN.local/Livres`.
  - Linux: file manager → `smb://jollyrogerNN.local/Livres`. Android: a file app that can open an SMB share (CX File Explorer, Solid Explorer…).
  - User name **admin** and the password shown at the top of the home page; tick « remember ».
- A single book from the browser: in Calibre-Web, admin account, **Upload** button at the top of the page.
- Hundreds of books already sorted on a NAS: the captain has them copied once and for all.
- **Genres in plain words**: each book gets one or two simple genres in the crew's language (Adventure, Crime, Kids & teens… or Aventure, Policier, Jeunesse in French), **Categories** menu of Calibre-Web.
- **The library sorted like a bookshelf**: the **Bibliothèque** (library) network folder (same address as *Livres*) shows each book by genre then by author, read-only.

## 8. YouTube without ads — Invidious

Invidious is YouTube **without any ads**. No account needed, and YouTube does not track what you watch.

- **Opening a video**: **http://invidious.jollyrogerNN.home**, then the search bar. For a YouTube video received in a message, replace `www.youtube.com` with `invidious.jollyrogerNN.home` in the link.
- **Keeping a video or its music**: copy its link and paste it into **MeTube** (next section). Invidious deliberately has no « Download » button: MeTube takes care of it, in much better quality.
- **The home page** (« Popular ») shows the latest videos of the channels followed on the server. To follow others: sign in (top right) and subscribe.
- **Apps**: Clipious (Android), Yattee (iPhone).

![Invidious: the « Popular » page shows the latest videos of the followed channels, and the search bar finds everything else. No ads.](ArrMada_Documentation_images/invidious.png "Invidious: YouTube without ads")


## 9. Downloading a video or its music — MeTube

MeTube fetches a video from YouTube (or about 1,800 other sites) **in high quality with sound**, or **just its music**, in a few seconds.

1. Open **http://metube.jollyrogerNN.home** (MeTube card on the home page; sign in with the `admin` user if asked).
2. Paste the video's link into the big field.
3. Choose **Type**: **Video**, or **Audio** for the music only.
4. Click **Download**. When the line moves to **Completed**, click its title to save the file to the computer or phone.

![MeTube: paste the link, choose Video or Audio, then Download. Finished files show up under Completed.](ArrMada_Documentation_images/metube.png "MeTube: downloading a video or its music")

Bonus: downloaded music arrives **in Navidrome on its own** (artist, title and cover included). Videos, however, stay in MeTube: to keep them, click their title under **Completed** and save them on the device.

> What you download stays at home: do not redistribute a video or music you do not hold the rights to. As for the rest of the server, the crew stays within the law.

## 10. From outside

The ship does not leave port: **the services can only be used at home**, on the router's network. On holiday, at friends' or on 4G, the home page and the services cannot be found, and that is on purpose: nothing is exposed on the Internet, and no pirate (a real one, this time) can come knocking at the gangway.

Only the captain knows a secret passage, **Tailscale**: a secure gangway through which they come to inspect the hull, carry out maintenance and prevent damage from a distance, without disturbing the crew.

**Taking movies on holiday.** Just stock up before casting off: in the Jellyfin app on the phone or tablet, open the movie or episode, then **Download** (down arrow, or ⋮ menu). It can then be watched **offline**, on a plane, at a campsite or in the middle of the ocean.

- **Android**: the official **Jellyfin** app can do it; **Findroid** (free) does it better, and records back home what was watched offline.
- **iPhone and iPad**: the **Streamyfin** app (free), to connect to the server like Jellyfin, with the famille profile (chapter 4).
- **Plan the space**: a 720p movie weighs 1 to 2 GB, an episode a few hundred MB.
- **Music and books** travel too: the Symfonium and Amperfy apps keep albums and playlists offline (chapter 6), and the e-reader takes its books along (chapter 7).

## 11. Something does not work?

Table: Common problems and fixes (users)

| Symptom | What to do |
|---|---|
| `xxx.jollyrogerNN.home` not found | The device is not in normal mode (chapter 1): go through the home page, `http://jollyrogerNN.local`. |
| Orange light | Starting up: wait 2-3 minutes. |
| The requested movie still is not there | Patience, ship's boy: a few hours for a common movie, more for a rarity. A movie with no French version or still in cinemas waits quietly for its release (chapter 5). |
| A movie has the wrong title or poster, or the video is wrong (wrong movie, no sound, stuttering picture) | In the Deck, open the movie (or the episode), then **Something wrong with this title?**: pick the right info among the suggestions, or **Find another version** (it arrives by itself, like a request). No need for the captain. Another problem: **Something else** sends them a short message, on their phone. |
| Red light | Tell the captain. |
| « Downloads stopped (VPN down) » in the status bar | Downloads are paused (no risk); they resume on their own. |
| Suddenly no `xxx.jollyrogerNN.home` address works any more | The server's address may have changed (router outage): tell the captain. |
| A device has lost access | It may have been classed as a « connected object »: the captain allows it in **Appareils** (devices). |
| It is slow | Tell the captain **while** it is slow: they will be able to find the cause. |
| The home page and every service stop answering for one or two minutes | An installation is running (script run again, or **Apply** button of the Settings page): Pi-hole and Traefik restart. Wait, then reload the page. |
| The browser talks about a certificate or an insecure connection | Normal: the server works over `http://`. Type the address again starting with `http://`. |
| The home page does not show an announced change | Force-reload the page: **Ctrl+F5** (or **Cmd+Shift+R** on a Mac). |
| Movies or music suddenly disappeared | They are probably on an extra USB disk that was ejected or unplugged: nothing is lost, they come back when the disk is plugged in again. Otherwise, tell the captain. |
| An old movie nobody watched any more has disappeared | When the disk fills up, the server makes room by deleting the least-watched movies. Request it again (chapter 5): it comes back on its own. |
| Forgotten password | Ask the captain: they give you a new one in one click (Crew window of their Settings page). |
| « Screen time used up », nothing plays any more | Today's movie and show time, set by the parents, is over: everything comes back tomorrow morning. A special evening? The captain can add 30 minutes (Settings page, **👥 Manage the crew**). Music and books are not counted. |
| Nothing answers any more, not even the home page, for a long time | The server may be off (« Shut down » button or power cut): a **short** press on the PC's power button turns it back on, everything comes back on its own in about 3 minutes. |

## 12. Supporting the project

ArrMada, the software that runs the ship, is free and open source. If it helps you, a **small monthly donation**, even 1 or 2 €, helps its author keep it alive in the long run (a one-off donation too):

<!-- @@DONS@@ -->

The same links are at the very bottom of the home page: « To support the ArrMada project, click here ». Nothing is ever paid automatically: the link simply opens the chosen website.

# Appendix

## A. Small glossary

The slightly technical words met in this manual, in everyday words.

- **IP address**: a device's « street number » on the network, e.g. `192.168.1.10`. Each device in the house has its own, given by the router.
- **Router** (« box » in France): your Internet provider's box (Freebox, Livebox…). It links the house to the Internet and hands out IP addresses.
- **Captain**: in this manual, the person who installs and looks after the server. The **crew** is the rest of the family.
- **DNS**: the network's directory. It translates an easy-to-remember name (`jellyfin.jollyrogerNN.home`) into an IP address. The server's one can also refuse ad addresses.
- **Stream**: a video or piece of music sent bit by bit as you watch it, without waiting for it to be fully downloaded.
- **`.home`**: the address ending of the server's **services** (`jellyfin.jollyrogerNN.home`…), answered by the server's DNS. The device must use that DNS, and in return: one name per service and single sign-on.
- **Homer**: the home page, with its cards and their green, orange or red lights.
- **E-reader**: an electronic-ink tablet made for reading books (Kobo, Kindle…).
- **`.local`**: the address ending reserved for the name of a machine that announces itself on the home network (mDNS, also called Bonjour). `jollyrogerNN.local` is the ship in person: the home page, the Livres folder, SSH. No setting, but only one name per machine.
- **Metadata**: everything that describes a work without being part of it: title, year, poster, summary, album cover, author's name.
- **NAS**: a box of disks plugged into the network that stores files for the whole household. The server can keep or read films, music and books there.
- **OPDS**: a book catalogue that e-readers and reading apps can browse to download a book straight from the server's library.
- **Screenshot**: many images in this manual come from a French server: on yours, the words are in English.
- **SDH**: subtitles « for the deaf and hard of hearing »: the dialogue, but also sounds, music and who is speaking (« [door slams] »).
- **Server**: a computer that stays on to provide services to the other devices. Here, the PC that runs ArrMada (an old one does the job very well).
- **SMB / Samba**: Windows' file-sharing language, also understood by Macs and NAS. The « Livres » and « Bibliothèque » network folders are SMB shares; Samba is the software that speaks it on the server.
- **Subtitles**: the text of the dialogue shown at the bottom of the picture. Bazarr fetches them on its own, in the crew's language.
- **SSO** (*Single Sign-On*): a single user name and a single password for every service, instead of one per program.
- **Torrent**: a way of downloading a file by fetching small pieces from lots of people at once, and in turn sharing what you have already received.
- **Transcoding**: converting a video on the fly into a format or quality the screen can play. Demanding: the server's graphics card takes care of it.
- **Uptime Kuma, Portainer**: two of the captain's tools; one checks that every service answers, the other manages the containers. The crew can ignore them with a clear conscience.
- **VPN**: a secure tunnel to a server at the other end of the world. Torrent downloads go through it: seen from outside, they do not come from your home.

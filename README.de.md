<p align="center">
  <img src="ArrMada_Documentation_images/logo-anime.webp" alt="ArrMada" width="180">
</p>

<h1 align="center">ArrMada</h1>

<p align="center">
  <b>Ein All-in-one-Skript für den Medienserver der ganzen Familie, und noch viel mehr.</b><br>
  <sub>Selbst gehostet · Jellyfin / Plex · Sonarr · Radarr · Lidarr · Prowlarr · qBittorrent + VPN · Seerr · Navidrome · Authentik SSO · Pi-hole</sub><br>
  Auf einem einfachen PC, auch einem alten.<br>
  Filme, Serien, Musik, Bücher, Live-TV und YouTube ohne Werbung, mit einem einzigen Konto.
</p>

<p align="center"><sub>ℹ️ Mir ist bekannt, dass andere Projekte ähnlich wirken können, manche unter fast demselben Namen. ArrMada unterscheidet sich deutlich davon und bietet nicht dieselben Funktionen: Es installiert und pflegt den ganzen Heimserver (Filme, Musik, Bücher, VPN, Familienkonten, Updates …) und geht auf diesem Gebiet wohl weiter.</sub></p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><b>⬇️ Neueste Version herunterladen</b></a> ·
  <a href="https://d3fqon.github.io/ArrMada/">🌐 Website</a> ·
  <a href="ArrMada_Manuel_Equipage-de.md">Handbuch der Crew</a> ·
  <a href="README.md">Vollständige Beschreibung (Englisch)</a>
</p>

<p align="center">
  <a href="https://github.com/d3fqon/ArrMada/releases/latest"><img src="https://img.shields.io/github/v/release/d3fqon/ArrMada?label=version&color=2f62cf" alt="version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/d3fqon/ArrMada?color=blue" alt="GPL-3.0"></a>
  <img src="https://img.shields.io/badge/Debian%20%7C%20Ubuntu%20%7C%20Fedora%20%7C%20Alma-%E2%9C%93-A81D33?logo=linux&logoColor=white" alt="Debian | Ubuntu | Fedora | AlmaLinux">
  <img src="https://img.shields.io/badge/Podman-rootless-892CA0?logo=podman&logoColor=white" alt="Podman rootless">
  <img src="https://img.shields.io/badge/Sprachen-6-success" alt="6 Sprachen">
  <a href="https://github.com/d3fqon/ArrMada"><img src="https://img.shields.io/github/stars/d3fqon/ArrMada?style=social" alt="stars"></a>
</p>

<p align="center"><sub><a href="README.md">🇬🇧 English</a> · <a href="README.fr.md">🇫🇷 Français</a> · <a href="README.de.md">🇩🇪 Deutsch</a> · <a href="README.es.md">🇪🇸 Español</a> · <a href="README.it.md">🇮🇹 Italiano</a> · <a href="README.pt-BR.md">🇧🇷 Português</a></sub></p>

<p align="center">
  <a href="https://youtu.be/v7aw276vRY4"><img src="ArrMada_Documentation_images/video-presentation.jpg" alt="ArrMada" width="780"></a><br>
  <sub><a href="https://youtu.be/v7aw276vRY4">▶️ Präsentationsvideo auf YouTube ansehen (3 Min.)</a> · <a href="https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada_Presentation_de.mp4">herunterladen</a> · <a href="https://youtu.be/bcIf04qg7aU">🇬🇧 English version</a></sub>
</p>

> 🗣️ Diese Seite wurde mit Hilfe eines maschinellen Übersetzungswerkzeugs übersetzt. Der Autor testet vor allem die französische Version; Verbesserungen von Muttersprachlern sind willkommen ([Issue eröffnen](https://github.com/d3fqon/ArrMada/issues)).

---

## ⚓ Kurz gesagt

Ein alter PC verstaubt auf dem Dachboden? ArrMada macht daraus ein **selbstständiges Mediacenter** für zu Hause:

- 🎬 **Jellyfin**: Filme und Serien auf dem Fernseher, PC, Tablet oder Handy, jeder mit eigenem Profil (oder **Plex**, als Option);
- 📡 **Live-TV** in Jellyfin: die großen freien Sender des Landes über das Internet, mit Logos und Programmführer;
- 🙋 **Seerr**: Man wünscht sich einen Film, das Schiff holt ihn, sortiert ihn ein und meldet, wenn er bereit ist;
- 🎵 **Navidrome**: Musik und deutsche Radiosender, mit Liedtexten und Covern (oder **Airsonic**, als Option);
- 📚 **Calibre-Web**: Bücher, online oder auf dem E-Reader, Genres auf Deutsch;
- 📺 **Invidious**: YouTube ohne Werbung und ohne Tracking;
- 🔑 **Ein einziges Konto** für alle Apps, 🛡️ **weniger Werbung** auf allen Geräten (Pi-hole);
- 📜 **Lizenzfreier Modus**, voreingestellt: ohne VPN und ohne Konto, 100 % legal (gemeinfreie Filme, freie Musik, Klassiker). Downloads sind freiwillig, ab Werk aus, brauchen **Ihr eigenes kostenpflichtiges VPN-Abo** (nicht enthalten) und laufen **immer** darüber;
- 🔧 **Eine Einstellungsseite** im Browser, geprüfte Updates, nächtliches Backup, Gesundheitscheck jeden Morgen (mit Reparatur-Knopf), Update mit einem Klick.

### 🧭 Zwei Oberflächen, jeder wählt seine

<table>
<tr>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/le-pont-de.png" alt="Das Deck, die einheitliche Oberfläche (empfohlen): Filme, Serien, Musik und Bücher an einem Ort; „Abspielen“ startet den Film direkt dort; Gäste kommen ohne Passwort hinein"><br><b>🧭 Das Deck, die einheitliche Oberfläche (empfohlen)</b><br><sub>Filme, Serien, Musik und Bücher an einem Ort; „Abspielen“ startet den Film direkt dort; Gäste kommen ohne Passwort hinein</sub></td>
<td width="50%" align="center" valign="top"><img src="ArrMada_Documentation_images/accueil-en.png" alt="Die klassische Oberfläche: eine Karte pro App, für alle, die ihre App lieber selbst wählen"><br><b>🏠 Die klassische Oberfläche</b><br><sub>eine Karte pro App, für alle, die ihre App lieber selbst wählen</sub></td>
</tr>
</table>

### 📸 An Bord

<p align="center">
  <a href="https://d3fqon.github.io/ArrMada/demo/"><b>▶ Online-Demo ausprobieren</b></a><br>
  <sub><i>Demo: erfundene Daten, ohne Server, so nah wie möglich an einer echten Installation. Die Filme sind freie Werke (gemeinfrei oder unter freier Lizenz), abgespielt von YouTube, mit zeitgenössischen Plakaten und Porträts von Wikimedia Commons (<a href="pont/demo/img/CREDITS.md">Nachweise</a>); bei Ihnen kommen sie aus Ihrer eigenen Bibliothek.</i></sub>
</p>

<table>
<tr>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/jellyfin-accueil.png" alt="Jellyfin: das Familienkino"><br><sub>🎬 Jellyfin: das Familienkino</sub></td>
<td width="50%" align="center"><img src="ArrMada_Documentation_images/navidrome-albums.png" alt="Navidrome: Musik und Radio"><br><sub>🎵 Navidrome: Musik und Radio</sub></td>
</tr>
<tr>
<td align="center"><img src="ArrMada_Documentation_images/seerr-decouvrir.png" alt="Seerr: einen Film wünschen"><br><sub>🙋 Seerr: einen Film wünschen</sub></td>
<td align="center"><img src="ArrMada_Documentation_images/reglages.png" alt="Die Einstellungsseite, ohne Terminal"><br><sub>🔧 Die Einstellungsseite, ohne Terminal</sub></td>
</tr>
</table>

## 🏴‍☠️ Eine Seedbox? Ja, und noch viel mehr

In einem Satz, für Kenner: **eine Seedbox und ein *arr-Stack mit Jellyfin, mit einem Befehl eingerichtet, für zu Hause.**

- **Wie eine Seedbox** (Peer-to-Peer-Option, mit eigenem VPN-Abonnement): qBittorrent hinter dem VPN, Seeden auf privaten Trackern mit Ratio-Verwaltung, kostenlose Torrents (« Freeleech ») für die Ratio, Cross-Seeding.
- **Turbo**: Er hebt die Grenzen von qBittorrent und die Drosselung zu Stoßzeiten auf: während eines Freeleech (das Schiff schlägt ihn vor), nachts oder für eine bestimmte Zeit (ideal im Urlaub), danach gelten wieder Ihre Einstellungen. Ein Tracker mit Freeleech hat Vorrang.
- **Anders als eine Seedbox**: Es hört nicht beim Download auf, alles landet auf dem Sofa (Jellyfin, das Deck, Familienprofile, Untertitel, Live-TV, Bücher, Musik); es läuft zu Hause, auf der eigenen Hardware, den eigenen Festplatten und dem NAS, nicht auf einem gemieteten Server im Rechenzentrum; es ist für eine Familie gemacht, die nicht wissen will, was ein Tracker ist (Einrichtungsassistent, Einstellungsseite, Selbstreparatur); und Peer-to-Peer ist nur eine Option: Der freie Modus, die Voreinstellung, braucht kein VPN und lädt nur gemeinfreie Werke herunter, völlig legal (dazu eigene Dateien und NAS).
- **Und zusammen mit einer gemieteten Seedbox?** Kein echter Vorteil, egal wie (Peer-to-Peer an die Seedbox abgegeben oder eine Mischung aus beidem): Ein VPN kostet ein paar Euro im Monat, eine Seedbox 5 bis 20; zu Hause ist der Platz der Ihrer Festplatten (Dutzende TB) gegenüber 1 bis 4 TB zur Miete; und ArrMada kümmert sich schon selbst um die Ratio (Seeden beibehalten, kostenlose Torrents, Cross-Seeding). Die einzige Grenze ist der Internetanschluss zu Hause: Bei einer langsamen Leitung (DSL, 4G) oder einem Router, der den Upload drosselt, kann eine Seedbox der Ratio auf anspruchsvollen privaten Trackern noch helfen.

## 🌍 Sprache

ArrMada stammt aus Frankreich und richtet sich zuerst an französischsprachige Haushalte. Die **erste Frage des Assistenten** stellt die Voreinstellungen auf **Deutsch** um: deutsche Fassung der Filme, deutsche Untertitel, deutsche Radiosender und TV-Sender, Buchgenres, Suchseiten. **Das Deck**, die Startseite der Familie, spricht Deutsch, ebenso das Handbuch der Crew; ebenso der Assistent und die Einstellungsseite; die klassische Startseite (Karten) ist auf Englisch; die Meldungen des Skripts bleiben auf Französisch.

## 🧭 Was man braucht

- 💻 Ein PC mit 4 GB Arbeitsspeicher (8 empfohlen), mit Internetanschluss. Getestet auf einem PC von 2017.
- 🐧 Getestet auf **Debian 13**, **Ubuntu 24.04 LTS**, **Fedora 45** und **AlmaLinux 10** (SELinux aktiv); sollte auch auf deren Ableitungen laufen (Rocky Linux, RHEL…), ohne Gewähr.
- 🏴‍☠️ Ein VPN nur für Downloads. Ohne VPN läuft das Schiff im lizenzfreien Modus.

## 🚀 Installation

**Am einfachsten: der USB-Stick** (ein ausgedienter PC, keine Linux-Kenntnisse nötig). [`ArrMada-USB.iso`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-USB.iso) herunterladen, mit [balenaEtcher](https://etcher.balena.io) auf einen USB-Stick schreiben, den PC per Kabel mit dem Router verbinden und vom Stick starten. Im Menü die Sprache wählen: ⚠️ **die Festplatte des PCs wird gelöscht**, dann installiert sich alles von selbst. Sobald der Bildschirm die Adresse des Schiffs zeigt (zum Beispiel `http://blackpearl.local`, der Name wird ausgelost), diese Adresse auf einem Handy oder Computer im Heimnetz öffnen: der Assistent übernimmt. Debian oder Ubuntu schon installiert? Die Zeile unten erledigt dasselbe.

**Virtuelle Maschine zum Importieren**: [`ArrMada-VM.qcow2`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.qcow2) für TrueNAS SCALE, Unraid und Proxmox VE, [`ArrMada-VM.ova`](https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada-VM.ova) für VMware ESXi, VMware Workstation und VirtualBox. Importieren (4 Kerne und 8 GB RAM empfohlen, Netzwerk im Bridge-Modus) und starten: die Konsole zeigt die Adresse des Assistenten. Die Festplatte wächst von selbst mit, wenn man sie vergrößert (standardmäßig 64 GB).

Auf dem Server **eine einzige Zeile** ins Terminal einfügen. **Debian** (fragt nach dem root-Passwort):

```bash
su - -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Ubuntu** und Ableitungen (fragt nach Ihrem eigenen Passwort):

```bash
sudo bash -c 'command -v wget >/dev/null || { apt-get update -qq && apt-get install -y -qq wget; }; wget -qO- https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

**Fedora**, **AlmaLinux**, **Rocky Linux**, **RHEL** (fragt nach Ihrem eigenen Passwort; SELinux darf aktiv bleiben):

```bash
sudo bash -c 'curl -fsSL https://github.com/d3fqon/ArrMada/releases/latest/download/ArrMada.tar.gz | tar xz -C /opt && bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh'
```

Danach zeigt das Skript die Adresse eines **Assistenten**, den man von jedem Computer im Haus öffnet: zuerst die Sprache wählen, dann Quellen, VPN und Familienkonten. Nach 20 bis 40 Minuten ist die Startseite unter `http://<Rechnername>.local` erreichbar.

**Proxmox VE**: im Shell des Proxmox-Hosts erstellt ein einziger Befehl die virtuelle Maschine und startet die Installation:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
```

## ⚠️ Hinweis

ArrMada ist kein Download-Programm, sondern ein **Installations- und Einrichtungsskript**. Es enthält, hostet und verlinkt **keine Werke** und erfindet keine Software: Es installiert freie und legale Bausteine, die ihre Autoren seit Jahren veröffentlichen (Jellyfin, Navidrome, Sonarr, Radarr, Prowlarr, qBittorrent, Calibre…), stellt sie vor und lässt sie zusammenarbeiten. Wie bei einem Schweizer Taschenmesser hängt alles davon ab, was man damit macht.

- ✅ **Von Haus aus legal**: Der **lizenzfreie Modus** (ohne VPN und ohne Torrents) holt nur gemeinfreie oder frei lizenzierte Werke an Bord (WikiFlix, Creative Commons, Projekt Gutenberg…), dazu Ihre eigenen Festplatten und Dateien.
- 🏴‍☠️ **In Ihrer Verantwortung**: **Torrent-Downloads** sind eine Option, die bei der Installation angehakt wird oder nicht. Eingeschaltet holen sie, was die Familie anfragt, und mit den automatischen Downloads auch Neuheiten, die das Schiff von selbst sucht (Kinohits, verfolgte Künstler und Autoren): Lassen Sie dort nur, was Sie herunterladen dürfen.
- ⚖️ **Was das Gesetz sagt**: Ein geschütztes Werk ohne Zustimmung der Rechteinhaber herunterzuladen oder zu teilen ist in Frankreich wie in den meisten Ländern illegal. Ein Torrent teilt auch, was er empfängt, und das gilt als Zugänglichmachung. Die Privatkopie deckt keine rechtswidrige Quelle, und ein VPN schützt die Privatsphäre: Es macht nicht legal, was es nicht ist.

Die Software wird „wie besehen“ und ohne Gewähr bereitgestellt.

## 📜 Lizenz

Skript: **GPL-3.0**; Handbücher und Bilder: **CC BY-SA 4.0**. Einzelheiten, Spenden und die vollständige Liste der Software an Bord: im [englischen README](README.md).

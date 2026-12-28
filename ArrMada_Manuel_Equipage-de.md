---
titre: ArrMada
sous-titre: Handbuch der Crew
description: "Filme, Serien, Musik, Bücher: die Anleitung für die ganze Familie"
version: 28. Dezember 2026 (v1.24.0)
contexte: Ein PC als selbstständiges Medienzentrum
script: Projet_ArrMada_deploy-stack.sh
systeme: Debian 13, Ubuntu 24.04, Fedora 45, AlmaLinux 10 · Podman rootless
---

# Willkommen an Bord

ArrMada ist der Medienserver des Hauses: Filme, Serien, Musik, Bücher und YouTube ohne Werbung, alles an einem Ort, für die ganze Familie. Dies ist das Handbuch der **Crew**: Es erklärt, wie man alles benutzt, ohne Fachchinesisch und ohne etwas zu installieren. Wer den Server eingerichtet hat und ihn pflegt, der **Kapitän**, hat ein eigenes: das *Handbuch des Kapitäns* (noch auf Englisch und Französisch).

> ⚓ **Ein Handbuch, das Seemannssprache spricht.** Hier machen Wörter aus der Seefahrt und der Piratenwelt die Dinge anschaulicher: Der Server ist ein **Schiff**, die Familie seine **Crew**, die Festplatte sein **Laderaum**, und die Apps sind **Matrosen**, jeder auf seinem Posten.
>
> Das ist eine Anspielung auf den Namen des Projekts, ArrMada (siehe „Warum „ArrMada“?“, weiter unten), und auf eine ganze Reihe von Vorbildern, von *Peter Pan* bis *Fluch der Karibik*. Seefest muss niemand sein: Jedes Bild wird beim ersten Auftauchen erklärt, und das kleine Wörterbuch am Ende übersetzt die Fachwörter in Landratten-Sprache.

> 🇫🇷 **Ein Schiff aus Frankreich.** ArrMada stammt aus Frankreich. Auf Deutsch eingestellt, kommen Filme in der deutschen Fassung, mit deutschen Untertiteln, und die Apps sprechen Deutsch. Ein paar Dinge bleiben aber auf Englisch oder Französisch: die Startseite (auf Englisch), einige Bildschirmfotos dieses Handbuchs und die Namen der Netzwerkordner (*Livres*, *Bibliothèque*).

> 🦜 **Ein Wort des Papageis zu dieser Übersetzung.** Der Autor ist nicht zweisprachig, so gern er auch alle Sprachen der sieben Weltmeere sprechen würde. Nur die französischen Handbücher stammen aus seiner eigenen Feder: Dieses hier ist eine maschinelle Übersetzung, die niemand an Bord gegengelesen hat (die englische wurde immerhin teilweise durchgesehen, aber auch dort ist der Autor nicht ganz sattelfest). Klingt ein Satz, als hätte ihn ein Papagei im Hafen aufgeschnappt und nachgeplappert: Daher kommt das. Korrekturen sind im Repository des Projekts herzlich willkommen.

**Nur eine Adresse merken: http://jollyrogerNN.local.** Alles beginnt dort: ein Klick auf eine Karte der Startseite, und los geht's. Kapitel 1 erklärt, wie man sie öffnet, Kapitel 11, was zu tun ist, wenn etwas hakt. Ein unbekanntes Wort? Das kleine Wörterbuch am Ende erklärt es in einem Satz.

> In diesem Handbuch ist `jollyrogerNN` der Name des Servers und `192.168.1.X` seine Adresse. Bei Ihnen zu Hause nennt der Kapitän die echten (zum Beispiel `blackpearl`): Einfach ersetzen.

## Warum „ArrMada“?

Der Name ist ein Kofferwort, und dahinter verstecken sich gleich mehrere Augenzwinkern.

**Zuerst „Arr“.** Die Programme, die Filme, Serien und Musik automatisch suchen und einsortieren, heißen alle *-arr*: Sonarr, Radarr, Lidarr, Prowlarr… Man nennt sie die Familie der „\*Arr“. Die Endung ist selbst ein Witz: Es ist das „Arrr!“, das Piraten beim Entern rufen.

**Dann „Armada“:** aus dem Spanischen *armada*, „bewaffnete Flotte“, wie die „Unbesiegbare Armada“ von 1588. Eine ganze Flotte, die gemeinsam segelt, wie die rund dreißig Dienste dieses Servers.

Vom anderen Ufer aus betrachtet könnte dieses „Arrr…“ übrigens das letzte Wort der Arcom sein, der französischen Behörde gegen Raubkopien, beim Anblick dieser ArrMada am Horizont: ein letztes Aufbäumen, erstickt, bevor sie ihren eigenen Namen zu Ende sprechen konnte.

**Und schließlich „Pirat“, ein Wort, das „versuchen“ bedeutet.** Vom lateinischen *pirata*, aus dem griechischen *peira*: „der Versuch, das Wagnis“, die Wurzel von **Empirie** und **Experte**. Der Pirat ist zuerst ein Wagemutiger, der sein Glück versucht; um 1700 machen die Großmächte einen Seeräuber aus ihm, während sein Vetter, der **Freibeuter**, dasselbe Handwerk mit Erlaubnis des Königs betreibt.

Das Wort hat einen Hauch von Abenteuer behalten, von der *Schatzinsel* bis zu den Piratensendern. ArrMada entert keine Galeone: Sein einziger Versuch, im griechischen Sinn, ist, mit wenig viel zu erreichen, mit einem einfachen PC und einer ganzen Familie an Bord.

**Das Logo** greift die Piratenflagge auf: eine Audiokassette auf zwei gekreuzten Knochen, entstanden in den 1980er-Jahren mit der britischen Anti-Kopier-Kampagne „*Home Taping Is Killing Music*“ und später auf das Segel von *The Pirate Bay* übernommen.

**Die Schiffe schließlich** tragen den Namen eines berühmten Schiffs, bei der Installation ausgelost: die **Jolly Roger** (die Piratenflagge, und das Schiff von Käpt'n Hook in *Peter Pan*), die **Black Pearl**, der **Flying Dutchman** oder die **Queen Anne's Revenge** (*Fluch der Karibik*), die **Executor** und die **Devastator** (die Sternzerstörer von Darth Vader), die **Arcadia** (Captain Harlock), oder zwei echte: die **Belem** und die **Hermione**. Der Kapitän von ArrMada hat weder Haken noch Krokodil auf den Fersen: nur ein regelmäßiges Ticktack, das der Updates sonntags um 4 Uhr. Eine Nummer, falls vorhanden („Black Pearl 02“), verhindert, dass sich zwei Schiffe im Netzwerk um denselben Namen streiten.

> Die Flagge ist piratisch, aber die Crew hält sich an die Regeln. ArrMada liefert keine Werke: Es richtet bestehende Software ein. Ohne Downloads nimmt das Schiff nur freie Werke und Ihre eigenen Dateien an Bord. Mit Downloads holt es, was die Crew verlangt, und die Neuheiten, die der Kapitän es verfolgen lässt: Jeder bleibt für seine Wünsche verantwortlich, denn einen geschützten Film, ein Musikstück oder ein Buch ohne Zustimmung der Urheber herunterzuladen oder zu teilen ist illegal, auch mit einem VPN.

## Die Crew

Jeder Dienst hat seinen Posten an Bord. Die Familie begegnet nur einigen davon, alle mit einem Klick von der Startseite aus:

Tabelle: Die Dienste der Crew

| An Bord | Dienst | Wozu er dient | Kapitel |
|---|---|---|---|
| Die Brücke | Homer | Die Startseite: das ganze Schiff auf einen Blick | 2 |
| Der Waffenmeister | Authentik | Ein einziges Konto für alle Dienste | 3 |
| Der Vorführsaal | Jellyfin | Filme, Serien und Fernsehen, auf dem Fernseher, dem PC oder dem Handy | 4 |
| Das Wunschbuch | Seerr | Man wünscht sich einen Film, die Crew erledigt den Rest | 5 |
| Die Bordtrommel | Navidrome | Musik und Radiosender | 6 |
| Die Bordbibliothek | Calibre-Web und Bindery | Bücher, online oder auf dem E-Reader, und Buchwünsche | 7 |
| Das Fernrohr | Invidious | YouTube ohne Werbung und ohne Verfolgung | 8 |
| Der Schiffsjunge | MeTube | Holt ein Video oder seine Musik an Bord | 9 |

Hinter den Kulissen suchen, laden, sortieren und überwachen rund zwanzig weitere Matrosen Tag und Nacht. Niemand muss sie kennen: Das ist Sache des Kapitäns.

## Alles ist schon bereit: die Arbeit im Verborgenen

Sie schalten den Fernseher ein, öffnen Jellyfin, und der Film ist da. Sie starten die Musik, das Cover erscheint, der Liedtext läuft mit. Das sieht ganz einfach aus. Das ist es überhaupt nicht.

Normalerweise braucht ein Bastler Wochen, um so einen Server aufzubauen: jede App installieren, sie den anderen vorstellen, zehnmal dieselben Konten anlegen, Hunderte Optionen einstellen. Hier passiert alles in einem einzigen Durchlauf:

- **Rund dreißig Apps, die sich schon kennen**: Sie reichen sich Filme, Alben und Bücher weiter und passen gegenseitig aufeinander auf.
- **Ein einziges Konto für alles**, Profile ohne Passwort für die Familie und persönliche Konten, die bereitstehen.
- **Alles auf Deutsch**: Filme in der deutschen Fassung, Oberflächen auf Deutsch, Buchgenres auf Deutsch („Abenteuer“ statt „Submarines (Ships) -- Fiction“), Untertitel bei Bedarf.
- **Ein Schiff, das nicht leer ausläuft**: deutsche Radiosender, YouTube-Kanäle, Künstler und Autoren, denen man folgt, die Kinohits des Moments und sogar Live-Fernsehen über das Internet.
- **Ein aufgeräumter Laderaum**: jeder Film unter seinem Titel und in seinem Genre, jedes Album mit Cover, jedes Buch in seinem Regal.
- **Ein ruhigeres Zuhause**: Werbung auf allen Geräten blockiert, und Downloads, die durch einen unauffälligen Tunnel (VPN) gehen.
- **Ein Schiff, das sich selbst pflegt**: Updates, die vor der Installation geprüft werden, Aufräumen der Festplatte, jeden Morgen ein Gesundheitscheck, Alarm an den Kapitän, wenn etwas nicht stimmt.

> **Ein Wort von Bord.** Hinter jeder Karte der Startseite stecken Stunden voller Versuche und Pannen: ein Installationsskript, das so groß wurde, dass es aufgeteilt werden musste, so wie man einen Laderaum ordnet, in einen kurzen Dirigenten, der neunzehn Schritte der Reihe nach liest (Einstellungen, System, Festplatten, Apps, Konten, Tests…) und rund fünfzig Werkzeuge an Bord, die sich täglich um das Schiff kümmern; über 130 Optionen, rund dreißig Tests bei jeder Installation. Wenn Sie nichts zu tun haben, ist das die Arbeit des Kapitäns. Ein Dankeschön oder ein Glas Rum freut ihn immer.

**Das Schiff im Querschnitt.** Ein Schiff ist wie ein Eisberg: Man sieht nur die Spitze. Auf **Deck** die Familie: Startseite, Filme, Musik, Bücher. Im **Laderaum** arbeitet eine kleine Truppe Tag und Nacht, ohne je Pause oder Rum zu verlangen.

![Das Schiff im Querschnitt. Oben das Deck: was die Familie sieht. Unten der Laderaum, in dem alles von selbst geschieht. In Rot die Reise eines Films: (1) in Seerr gewünscht, (2) von den Quartiermeistern notiert, (3) vom Ausguck gesucht, (4) durch den unauffälligen Tunnel geladen, (5) in der Schatzkammer verstaut, (6) bereit in Jellyfin. Musik und Bücher nehmen denselben Weg. (Beschriftung auf Französisch.)](ArrMada_Documentation_images/navire-en-coupe-equipage.svg "Das Schiff im Querschnitt, Version der Crew")

# Die Anleitung


## 1. Zuerst: die Startseite öffnen

**Nur eine Adresse merken: http://jollyrogerNN.local.** Sie öffnet die Startseite auf jedem Computer, Handy oder Tablet im Haus. Danach genügt ein Klick auf eine Karte. Öffnet sie sich nicht, `http://192.168.1.X` versuchen: Das „X“ wählt der Router, es steht auf dem Bildschirm des Servers und in der Geräteliste des Routers.

> ✅ **Empfohlene Einstellung: nichts anfassen.** Alles funktioniert so, wie es ist, auf allen Geräten. Die Startseite passt sich von selbst an: Sie müssen nichts einstellen.

**Zwei Modi, von selbst gewählt.** Je nach Gerät öffnet die Startseite die Dienste auf eine dieser beiden Arten:

Tabelle: Normaler Modus und Notmodus

| | Normaler Modus | Notmodus |
|---|---|---|
| Wann? | der Router (oder das Gerät) wurde vom Kapitän eingestellt | nichts wurde eingestellt |
| Anmelden | ein einziges Mal für alle Dienste | jeder Dienst fragt nach seinem Passwort |
| Werbung | blockiert | nicht blockiert |

**Das Geheimnis des normalen Modus: das Bord-Telefonbuch (DNS).** Um eine Adresse wie `jellyfin.jollyrogerNN.home` zu öffnen, fragt jedes Gerät ein **Telefonbuch**, das *DNS*, zu welchem Gerät sie gehört. Normalerweise antwortet der Router, und der hat vom Schiff noch nie gehört. Fragt das Gerät stattdessen das Telefonbuch **des Servers**, gibt es zwei Vorteile auf einmal: Jeder Dienst hat seine eigene Adresse, mit einem einzigen Passwort für alle, und die Adressen der Werbung bleiben ohne Antwort: Die Werbung geht über Bord, auf allen Geräten, sogar in den Apps.

![Das Telefonbuch des Servers kennt die Adressen der Dienste und lässt die Werbung ohne Antwort. (Beschriftung auf Französisch.)](ArrMada_Documentation_images/dns-annuaire.svg "Das DNS, das Bord-Telefonbuch")

**Für Neugierige (freiwillig).** Der normale Modus ist etwas bequemer. Am besten: den Kapitän fragen, der ihn **einmal für das ganze Haus** im Router einstellt. Erlaubt der Router das nicht, kann man ein Gerät von Hand einstellen und ihm als „DNS“ die Adresse `192.168.1.X` geben:

- **Windows**: [Hilfe von Microsoft](https://support.microsoft.com/de-de/windows/wichtige-netzwerkeinstellungen-und-aufgaben-in-windows-f21a9bbc-c582-55cd-35e0-73431160a1b9); **Mac**: [Hilfe von Apple](https://support.apple.com/de-de/guide/mac-help/mh14127/mac);
- **iPhone, iPad**: *Einstellungen → WLAN →* (i) *→ DNS konfigurieren → Manuell*;
- **Android**: kniffliger (auch die Adresse des Handys muss festgelegt werden): den Kapitän fragen.

> ⚠️ **Vorsicht bei Laptops.** Von Hand eingestellt, nimmt der Laptop dieses DNS überallhin mit: im Büro, im Hotel oder bei Freunden würde sich keine Website mehr öffnen. Dann muss man es wieder auf „automatisch“ stellen. Im Zweifel nichts anfassen: Der Notmodus funktioniert sehr gut. Auf einem Handy gilt die Einstellung nur für das WLAN zu Hause.

## 2. Die Startseite

**http://jollyrogerNN.local** öffnen. Dort findet man:

- eine Karte pro Dienst der Familie (Filme, Musik, Bücher, Wünsche…), mit einer Lampe (grün = online, orange = startet, rot = Störung);
- oben die **Statusleiste**: das Wetter, der Zustand des Servers und die Zugangsdaten, die man eingibt, wenn eine Seite nach einer Anmeldung fragt (ein Klick kopiert sie);
- das Menü **Administration**: die Werkzeuge des Kapitäns, getrennt abgelegt, damit die Startseite der Familie gehört. Für die Crew gibt es dort nichts zu tun;
- das Menü **Quick help**, das das Wichtigste dieser Anleitung als Karteikarten zusammenfasst;
- die kleine Sprachliste oben rechts neben dem Design-Knopf: Die Startseite gibt es auf Englisch und Französisch (eine deutsche Fassung kommt noch). Ein Browser, der auf Deutsch eingestellt ist, zeigt sie auf Englisch;
- die Menüs **Online manual** und **PDF manual**, die dieses Handbuch öffnen.

![Die Startseite (hier auf Französisch): oben der Zustand des Servers, dann eine Karte pro Dienst mit ihrer Lampe; oben rechts die Sprachliste. Ein Klick auf Benutzername oder Passwort in der Leiste kopiert sie (auf diesem Bild verdeckt).](ArrMada_Documentation_images/accueil.png "Die Startseite Homer")

![Die Seite Quick help (hier auf Französisch): die ersten Schritte, die Apps für Handy und E-Reader und was man wissen sollte.](ArrMada_Documentation_images/aide.png "Die Seite Quick help der Startseite")

**Mit einem Klick zurück in den Hafen.** In jeder App, die von der Startseite aus geöffnet wurde, bringt ein kleiner **Reiter mit Piratenflagge** am linken Bildschirmrand zurück zur Startseite (mit dem Deck zurück zum Deck). In der Jellyfin-App (Handy, Fernseher) ist es die Zeile **Accueil ArrMada** im Menü ☰.

![Der Reiter mit der Piratenflagge am linken Rand (hier in Navidrome): ein Klick bringt zurück zur Startseite.](ArrMada_Documentation_images/bouton-accueil.png "Der Knopf zurück zur Startseite")

**Kurz gesagt.** ① **Das Deck** von der Startseite aus öffnen. ② Einen Reiter wählen: **Filme**, **Serien**, **Musik** oder **Bücher**. ③ Auf **Abspielen** klicken. Der Rest unten ist für Neugierige.

**Das Deck (auf Französisch « Le Pont »): alles an einem Ort.** Die Karte **Das Deck** auf der Startseite (oder http://pont.jollyrogerNN.home) öffnet eine dunkle Oberfläche im Stil einer Streaming-Plattform. Oben auf der Startseite bietet ein großes Plakat an, den laufenden Film **fortzusetzen**; darunter folgen, was man zuletzt geschaut hat, neu hinzugefügte Filme, Serien und Alben, dann die Apps zum **Schauen, Hören, Lesen** (Jellyfin, Navidrome, Calibre-Web, Invidious…), dann, dezenter, die zum **Inhalte wünschen** (Seerr, Lidarr, Bindery, MeTube: den Rest erledigt das Schiff allein) und ganz unten die Möglichkeit, **ArrMada zu unterstützen**. Den eigenen Avatar ändert man unter **Meine Einstellungen → Mein Avatar** (oder mit einem Klick auf den Namen oben rechts): eine Zeichnung aus der Galerie, nach Kategorien, oder ein Foto; er erscheint auch auf dem Fernseher, in Jellyfin. Die Cover passen in zwei Zeilen: **Alles zeigen +** zeigt den Rest. Die Reiter **Musik** und **Bücher** erscheinen nur, wenn der Kapitän sie eingeschaltet gelassen hat. Die Reiter **Filme**, **Serien**, **Musik** (nach Alben oder nach **Künstlern**) und **Bücher** zeigen die ganze Bibliothek, beliebig sortiert; **Entdecken** dient zum Suchen und Anfragen eines Films oder einer Serie mit einem Tipp. Der Überblick über den Server bleibt im Menü **Mehr** griffbereit: **Unterwegs**, **Kalender**, **Zustand der Apps**, **Hilfe** (erste Schritte, Apps für Telefon und E-Reader mit der Adresse zum Kopieren, Handbücher), **Meine Einstellungen**. **Abspielen** (oder **Fortsetzen**) startet den Film sofort im Vollbild, an der Stelle, an der man aufgehört hat; Jellyfin merkt sich die Position, man kann am Fernseher weiterschauen. **Details ansehen** öffnet den Film in Jellyfin (Trailer, Besetzung, Wahl der Fassung). Eine Serie geht mit der nächsten Folge weiter. Ein Album läuft direkt hier: Eine kleine Wiedergabeleiste bleibt unten, während man sich umsieht (und auf dem Sperrbildschirm des Handys). Ein Buch öffnet seine Karte: **Lesen** (PDF, im Browser) oder **Herunterladen** (EPUB, für die Lese-App des Handys). Navidrome, Calibre-Web und der E-Reader bleiben da, und jede App behält ihre Karte. Dunkel oder hell, auf Deutsch oder in fünf anderen Sprachen: alles unter **Meine Einstellungen**. Lieber die Karten? **Meine Einstellungen → Oberfläche → Klassisch** oder **Klassische Startseite öffnen** im Menü **Mehr**: Diese Wahl gilt nur für dieses Gerät. Ein Klick auf Ihren Namen oben rechts: **Mein Konto und Passwort** und **Abmelden** (von allen Apps auf einmal).

## 3. Anmelden

Ein **einziges Konto** (Authentik) öffnet alle Dienste, einmal pro Sitzung:

- Anmeldeadresse: http://auth.jollyrogerNN.home
- Ihren Benutzernamen gibt Ihnen der Kapitän; unter derselben Adresse ändert man sein Passwort (unten auf der Seite) und meldet sich ab (Menü des Avatars oben rechts);

![Die Anmeldeseite auf der Schatzkarte des Schiffs: Benutzername, dann Passwort; darunter die Tür für Besucher (🧭 Als Gast eintreten, in der Sprache des Schiffs). Einmal angemeldet, öffnen sich alle Dienste, ohne erneut zu fragen. Käpt'n Jack wacht über Tortuga, der Kraken der Wünsche über die Filmbestellungen.](ArrMada_Documentation_images/connexion-authentik.png "Die Anmeldeseite von Authentik")

![„Mein Konto“: das Passwort unten auf der Seite ändern.](ArrMada_Documentation_images/mon-compte.png "„Mein Konto“ in Authentik")

**Freunde zu Besuch?** Unter dem Formular öffnet die Schaltfläche **🧭 Als Gast eintreten** das Deck ohne Konto und ohne Passwort: Filme, Serien, Musik und Bücher, die schon an Bord sind, sonst nichts (keine Anfragen, keine Einstellungen; von den Apps nur Invidious, YouTube ohne Werbung), und nichts von dem, was sie ansehen, wird gespeichert. **Anmelden** oben rechts führt zurück zum Formular.

Jellyfin und Invidious brauchen diese Anmeldung zu Hause nicht. Navidrome, Calibre-Web, Seerr, Uptime Kuma und Portainer haben **zusätzlich** ihren eigenen Anmeldebildschirm.

## 4. Einen Film oder eine Serie ansehen — Jellyfin

- Browser: **http://jellyfin.jollyrogerNN.home** (oder die Jellyfin-Karte der Startseite) → auf das eigene Profil klicken, **das Passwort leer lassen** und auf **Anmelden** klicken. „Angemeldet bleiben“ ankreuzen: Das Gerät bleibt dann angemeldet.
- Fernseher / Handy: App **Jellyfin** (Android, Android TV, Fire TV), **Streamyfin** (iPhone, iPad) oder **Swiftfin** (Apple TV). Der Server erscheint meist von selbst in der Liste der gefundenen Server: ihn auswählen. Sonst einfach die Adresse des Servers eingeben (`192.168.1.X`, steht auf der Startseite), sonst nichts: Die App findet den Rest. Filme für unterwegs mitnehmen: Kapitel 10.
- **Am einfachsten**: Das Deck → *Mehr* → *Hilfe* → **📲 Auf diesem Gerät einrichten** (oder die klassische Startseite → *Hilfe*). Die Seite erkennt das Gerät und bietet: eine ArrMada-Verknüpfung auf dem Desktop oder Startbildschirm, die passenden Jellyfin- und Musik-Apps mit der Serveradresse zum Kopieren und einen QR-Code zum Scannen mit dem Handy.
- **Am Fernseher, Schritt für Schritt**: *Home*-Taste der Fernbedienung → App-Store (*Google Play* oder *Appstore*) → „Jellyfin“ suchen → *Installieren* → öffnen: Der Server erscheint, ihn wählen, dann das eigene Profil. Nur einmal: Danach öffnet sich die App direkt.
- **Vom Handy aus senden (Chromecast, Google TV)**: In der Jellyfin-App des Handys schickt die *Cast*-Taste (kleiner Bildschirm oben) den Film auf den Fernseher. Hat der Fernseher schon die Jellyfin-App, besser diese nutzen: schöneres Bild, und die Fernbedienung genügt.
- **Mehrere Bildschirme gleichzeitig**: ja, jeder seinen. Kann ein Fernseher einen Film nicht direkt abspielen, wandelt der Server ihn live um: Ein alter PC schafft ein oder zwei gleichzeitig, darüber hinaus kann das Bild ruckeln. Mit eigenem Konto findet jeder seine Wiedergabeposition auf jedem Bildschirm wieder.

![1. Auf das eigene Profil klicken (hier „famille“, bei Ihnen „Familie“, unter der ArrMada-Flagge): Die Anleitung steht gleich darunter.](ArrMada_Documentation_images/jellyfin-profils.png "Jellyfin: Profil wählen")

![2. Das Passwort leer lassen, „Angemeldet bleiben“ ankreuzen, dann „Anmelden“.](ArrMada_Documentation_images/jellyfin-mot-de-passe-vide.png "Jellyfin: Anmeldung ohne Passwort")

![3. Die Startseite von Jellyfin: Filme, Serien und Live-TV, dann „Weiterschauen“ und weiter unten die zuletzt hinzugefügten Filme und Serien (die Musik ist in Navidrome).](ArrMada_Documentation_images/jellyfin-accueil.png "Jellyfin: Startseite")

**Ein aufgeräumter Laderaum.** Jeder Film kommt unter seinem deutschen Titel an; in der Bibliothek „Filme“ filtert man nach Genre.

**Die Schätze der Gemeinfreiheit.** Die Bibliothek **Freie Filme** füllt sich von selbst, ein paar Filme pro Nacht: die großen gemeinfreien Klassiker (Chaplin, Keaton, *Metropolis*, *Panzerkreuzer Potemkin*…) und Kurzfilme, die bekanntesten zuerst. Ebenso kommt freie Musik in Navidrome an (Ordner „Libre“) und Klassiker der Weltliteratur (auf Englisch) in die Bibliothek. Alles legal, zum Ansehen und Teilen ohne Hintergedanken. Der Kapitän kann es auch dabei belassen: Ohne Downloads lebt das Schiff von diesen Schätzen und Ihren eigenen Dateien, ohne Seerr und ohne VPN.

**Ein eigenes Konto.** Das Profil „Familie“ mischt alles: Das „Weiterschauen“ der Eltern steht neben dem Zeichentrickfilm der Kleinsten. Der Server bereitet deshalb vier persönliche Konten vor (**Profil1** bis **Profil4**), jedes mit eigener „Weiterschauen“-Liste, eigenen Favoriten und dem, was schon gesehen wurde. Sie bleiben verborgen, bis die Eltern sie freischalten: Das klären sie mit dem Kapitän. Das Profil „Familie“ ist immer da, ohne Passwort. Der Kapitän legt ein Konto in zwei Minuten an oder schaltet es frei (Seite Einstellungen, Knopf **👥 Besatzung verwalten**): ein Benutzername und ein Passwort, dieselben für die Anmeldung, Filme und Musik. Für ein Kind wählt er auch eine **Altersstufe** (🧸 Kleinkind: nur „FSK 0“; 🧒 Kind: bis „FSK 6“; 🧑‍🎓 Jugendlich: „FSK 12“; 🎧 Ältere Jugendliche: „FSK 16“; 🧑 Erwachsen: alles; die Stufen folgen den Altersfreigaben des Landes des Servers); mit dem Geburtsjahr steigt die Stufe mit dem Alter von selbst. Er kann auch eine tägliche **Bildschirmzeit** festlegen, von 30 Minuten bis 4 Stunden.

**Auf Deutsch, bitte.** Gibt es einen Film in mehreren Sprachen, startet Jellyfin von selbst die **deutsche Fassung**: Niemand muss John Wick mehr anflehen, die Sprache Goethes zu sprechen. Für eine andere Sprache, nur für diesen Film: auf seiner Seite das Menü **Audio**, vor dem Abspielen (oder das Symbol ⚙️ während der Wiedergabe). Um **ein für alle Mal** auf Originalton umzustellen: Profilsymbol → *Einstellungen* → *Wiedergabe* → *Bevorzugte Audiosprache*. Ein Film ohne deutsche Fassung bleibt in seiner Originalsprache.

![4. Die Seite eines Films (hier ein französischer Server): Die Tonspur in der Sprache der Crew ist schon gewählt; das Menü Audio bietet die anderen Sprachen an.](ArrMada_Documentation_images/jellyfin-film-audio.png "Jellyfin: die Tonsprache wählen")

**Jedem seine Sprache.** Der Kapitän kann Ihr Konto ein für alle Mal einstellen (*Einstellungen* → 👥 *Mannschaft* → *Sprachen*): Filme in der Originalfassung oder in einer anderen Sprache, Untertitel nur bei Bedarf, immer oder nie, und in welcher Sprache. Der eine schaut im Original mit Untertiteln, die andere auf Deutsch, aus derselben Datei. Und während der Wiedergabe in Le Pont wechselt ein Menü oben rechts die **Tonspur**, wenn der Film mehrere hat: Es geht an derselben Stelle weiter. Übrigens: Ein Film, den es nur auf Deutsch an Bord gibt, spricht deshalb noch lange kein Japanisch, auch nicht auf Nachfrage.

**Untertitel (Modus für Gehörlose und Schwerhörige).** Hat der Kapitän ihn eingeschaltet, bekommt jeder Film und jede Folge von selbst einen **deutschen** Untertitel, am liebsten einen für Gehörlose und Schwerhörige (die Dialoge, aber auch *[Tür knallt]* oder *♪ unheimliche Musik ♪*). Er erscheint automatisch, auch bei einem Film in deutscher Fassung; mit der Schaltfläche **CC** wählt man einen anderen oder blendet ihn aus. Ein gerade angekommener Film kann ein paar Stunden auf seinen Untertitel warten. Auf einem ausreichend starken Server bekommt ein Film, für den es nirgends einen gibt, sogar einen Untertitel, den der Server selbst schreibt, indem er den Dialogen zuhört: Er kommt ein oder zwei Tage später, mit den gesprochenen Worten, und manchmal mit einem kleinen Hörfehler. (Der Server kann so nur Untertitel in der gesprochenen Sprache schreiben, oder auf Englisch.) Nicht alle müssen sie sehen: Der Kapitän kann die automatische Anzeige auf gehörlose oder schwerhörige Mitglieder beschränken („🦻 Immer eingeblendet“, Schritt Sprachen ihres Kontos); bei den anderen bleiben die Untertitel einen Druck auf die Taste **CC** entfernt.

**Live-Fernsehen über das Internet.** Jellyfin bietet auch die großen frei empfangbaren Sender des Landes (ARD, ZDF, die dritten Programme, arte…), über das Internet, mit Senderlogo und Programmführer: Rubrik **Live-TV**, Reiter **Kanäle** und **Programmführer**. Jeden Morgen probiert der Server jeden Sender aus; einer, der nicht antwortet, fehlt bis zum nächsten Tag. Sender, die es nur im Abo gibt, sind nie dabei.

**Und wenn die Startseite Plex zeigt?** Der Kapitän kann **Plex** hinzufügen, eine andere App für dieselben Filme und Serien, neben Jellyfin oder an seiner Stelle auf der Startseite. Dann braucht man ein kostenloses Konto bei plex.tv: Der Kapitän lädt Sie in den „Plex-Haushalt“ ein, dann meldet man sich mit diesem Konto an, über die Plex-Karte der Startseite oder in der App **Plex** auf Fernseher oder Handy. Die Filme sind dieselben: Nur die Art, sie anzusehen, ändert sich.


## 5. Einen Film oder eine Serie wünschen — Seerr

1. **http://seerr.jollyrogerNN.home** öffnen und sich wie in Jellyfin mit dem Profil **Familie** anmelden (Passwort leer).
2. Den Titel suchen → **Anfragen**.
3. Der Wunsch wird von selbst angenommen. Der Film wird gesucht, dann heruntergeladen, und er erscheint von selbst in Jellyfin, meist nach einigen Minuten bis einigen Stunden: Zeit genug, Popcorn zu machen, oder es abkühlen zu lassen.

![Seerr, Seite Entdecken: Trends und beliebte Filme, oder oben die Suchleiste (Parodien, für die Bilder erfunden).](ArrMada_Documentation_images/seerr-decouvrir.png "Seerr: Seite Entdecken")

![Die Seite eines Films: Die Schaltfläche „Anfragen“ oben rechts genügt.](ArrMada_Documentation_images/seerr-film.png "Seerr: Seite eines Films")

**Und was passiert dann?** Nichts zu tun: Die ganze Crew legt hinter den Kulissen los, in der Reihenfolge unten. Der Kapitän muss nicht einmal geweckt werden.

![Die Reise eines Films: vom Wunsch in Seerr bis zum Plakat in Jellyfin, in sechs Etappen. Suche und Download gehen durch den Tunnel des VPN. (Beschriftung auf Französisch.)](ArrMada_Documentation_images/voyage-film.svg "Die Reise eines Films")

Gut zu wissen:

- Filme kommen in der **deutschen Fassung** an, in HD-Qualität;
- ein Film **ohne deutsche Fassung** bleibt „angefragt“ und wird heruntergeladen, sobald es eine gibt. Eine **Serie**, die nach drei Wochen noch keine deutsche Fassung hat, kommt im Original mit deutschen Untertiteln und wechselt von selbst zur deutschen Fassung, sobald sie erscheint;
- ein Film, der noch im Kino läuft, wird erst geladen, wenn er als Video-on-Demand oder Blu-ray erscheint;
- **Ihre Wünsche haben Vorrang** vor den automatischen Downloads und starten sofort.

## 6. Musik — Navidrome

- Browser: **http://navidrome.jollyrogerNN.home** (Anmeldung bei Navidrome). Erscheint sie beim ersten Besuch auf Englisch: die Seite neu laden (**F5**).
- **Radio**: Menü **Radios**, deutsche Sender (Deutschlandfunk, Bayern 3, 1LIVE, SWR3, radioeins…); ein Klick zum Hören.

![Navidrome: die ganze Musik des Hauses, jedes Album mit seinem Cover. Das Menü links führt zu Künstlern, Titeln, Playlists und Radios.](ArrMada_Documentation_images/navidrome-albums.png "Navidrome: die Alben")

![Das Menü Radios (hier mit französischen Sendern): ein Klick auf einen Sender, um ihn zu hören.](ArrMada_Documentation_images/navidrome-radios.png "Navidrome: die Radiosender")

- Handy: eine „Subsonic“-App — Symfonium (Android, die umfassendste), Amperfy (iPhone), Substreamer (Android, iPhone). Server: `http://navidrome.jollyrogerNN.home`. Benutzername und Passwort: **dasselbe Wort**, der Name Ihres Profils in Kleinbuchstaben (`profil1`, `profil2`…). In Navidrome änderbar (Profilsymbol → *Persönlich*), wenn Ihnen daran liegt.
- **Am Computer, mit VLC**: dieselbe Seite (📲 *Auf diesem Gerät einrichten*) liefert **ArrMada-Radios** (alle Radios an Bord, ohne Navidrome) und **ArrMada-Musique** (die ganze Musik im Haus, über den Netzwerkordner **Musique**, Konto `famille`, Passwort `famille`, nur lesend). Doppelklick, und VLC spielt.
- **Jedem sein Konto**: Ihre Playlists, Ihre Favoriten und Ihr „Zuletzt gehört“ bleiben Ihre. Schluss mit der „Mittagsschlaf“-Playlist des einen, die vom Metal des anderen überrollt wird (und umgekehrt).
- **Entdeckungen**: Jede Woche schlägt Ihre Playlist „Découvertes“ (Entdeckungen) zwei Künstler vor, die dem ähneln, was Sie hören und mögen (das Herz ♥). Je mehr Herzen Sie vergeben, desto besser trifft sie.
- **Biografien und Liedtexte**: Biografien der Künstler und mitlaufende Liedtexte beim Hören.

- **Klanganalyse (AudioMuse-AI), nur auf starken Rechnern.** Jede Nacht wird die Musik „angehört“, um ihren klanglichen Fingerabdruck zu erstellen. Was man davon hat:
  - in Navidrome **Sofort-Mix** zu einem Titel: eine Reihe von Stücken, die *ähnlich klingen*, egal von welchem Künstler;
  - jeden Sonntag **Stimmungs-Playlists**;
  - auf **http://audiomuse.jollyrogerNN.home** (Admin-Konto): Freitextsuche („ruhiges Klavier“), Musiklandkarte, Einstellungen.

  Nur auf einem ausreichend starken Server: sonst erscheinen diese Funktionen nicht.

**Und wenn die Startseite Airsonic zeigt?** Der Kapitän kann **Airsonic** hinzufügen, eine andere App für dieselbe Musik, klassischer im Aussehen, mit Podcasts. Benutzername und Passwort: dieselben wie bei Navidrome (Ihr Profil in Kleinbuchstaben), und dieselben „Subsonic“-Apps auf dem Handy, mit der Adresse `http://airsonic.jollyrogerNN.home`. Entdeckungen, Liedtexte und Radios bleiben in Navidrome.

## 7. Bücher — Calibre-Web und Bindery


- Online lesen: **http://calibreweb.jollyrogerNN.home**.

![Calibre-Web, die „Bordbibliothek“: ein Klick auf ein Cover, um online zu lesen oder das Buch herunterzuladen. Das Menü links sortiert nach Autor, Reihe oder Kategorie.](ArrMada_Documentation_images/calibreweb.png "Calibre-Web: die Bibliothek")

- E-Reader (KOReader, Moon+ Reader…): OPDS-Katalog `http://calibreweb.jollyrogerNN.home/opds`.
- Kobo: Die Synchronisation erbittet man beim Kapitän, der sie einmal für immer einschaltet (Calibre-Web → Admin → Konfiguration → Kobo-Sync); danach kommen die Bücher von selbst auf den E-Reader.
- **Kindle oder PocketBook**: im Deck, auf der Seite eines Buchs, **📧 An meinen E-Reader senden**. Beim ersten Mal die Adresse des E-Readers angeben (…@kindle.com oder …@pbsync.com); die Seite erklärt, wo sie steht und welche Adresse bei Amazon zu genehmigen ist (die des Kapitäns). Danach genügt ein Klick: Das Buch kommt in wenigen Minuten an. Nur möglich, wenn der Kapitän seine E-Mail eingerichtet hat.
- Ein Buch wünschen: **http://bindery.jollyrogerNN.home** → einem Autor folgen oder einen Titel suchen; es kommt von selbst in Calibre-Web an.

![Bindery: die Autoren, denen man folgt („Überwacht“). Die grüne Schaltfläche „Autor hinzufügen“ folgt einem neuen; seine Bücher kommen von selbst in Calibre-Web an.](ArrMada_Documentation_images/bindery.png "Bindery: die verfolgten Autoren")

- **Autoren, denen schon gefolgt wird**: rund fünfzehn der meistgelesenen Autoren der Welt (Stephen King, Agatha Christie, Jane Austen, Charles Dickens…): Ihre Bücher kommen von selbst, Neuerscheinungen bei Erscheinen. Bücher auf Deutsch kommen, wenn es sie in der Bücherquelle gibt; der Kapitän kann die Liste anpassen.
  - Ein Autor, der nicht gefällt: in Bindery entfernen. Manche Bücher kommen in wenigen Minuten, andere in einigen Tagen.
- **Eigene Bücher von einem Computer ablegen**: den Netzwerkordner **Livres** (Bücher) öffnen und die Dateien hineinziehen (epub, pdf, mobi, azw3, cbz…), einzeln oder ganze Ordner. Sie werden bei Bedarf umgewandelt, in ein bis zwei Minuten in die Bibliothek eingeordnet und verschwinden dann aus dem Ordner: Das ist normal, sie sind an Bord.
  - Windows: in die Adressleiste des Explorers `\\jollyrogerNN.local\Livres` eingeben (das Gerät erscheint auch unter *Netzwerk*).
  - Mac: Finder → *Gehe zu* → *Mit Server verbinden* → `smb://jollyrogerNN.local/Livres`.
  - Linux: Dateimanager → `smb://jollyrogerNN.local/Livres`. Android: eine Datei-App, die SMB-Freigaben öffnen kann (CX Dateimanager, Solid Explorer…).
  - Benutzername **admin** und das Passwort, das oben auf der Startseite steht; „merken“ ankreuzen.
- Ein einzelnes Buch über den Browser: in Calibre-Web, Admin-Konto, Schaltfläche **Hochladen** oben auf der Seite.
- Hunderte Bücher, schon auf einem NAS geordnet: Der Kapitän lässt sie einmal für immer kopieren.
- **Genres auf Deutsch**: Jedes Buch bekommt ein oder zwei einfache Genres (Abenteuer, Krimi, Kinder & Jugend…), Menü **Kategorien** von Calibre-Web.
- **Die Bibliothek wie im Regal**: Der Netzwerkordner **Bibliothèque** (dieselbe Adresse wie *Livres*) zeigt jedes Buch nach Genre, dann nach Autor geordnet, nur zum Lesen.

## 8. YouTube ohne Werbung — Invidious

Invidious ist YouTube **ganz ohne Werbung**. Kein Konto nötig, und YouTube verfolgt nicht, was Sie ansehen.

- **Ein Video öffnen**: **http://invidious.jollyrogerNN.home**, dann die Suchleiste. Für ein YouTube-Video, das man per Nachricht bekommen hat, im Link `www.youtube.com` durch `invidious.jollyrogerNN.home` ersetzen.
- **Ein Video oder seine Musik behalten**: seinen Link kopieren und in **MeTube** einfügen (nächster Abschnitt). Invidious hat absichtlich keine Schaltfläche „Herunterladen“: Das übernimmt MeTube, in viel besserer Qualität.
- **Die Startseite** („Beliebt“) zeigt die neuesten Videos der Kanäle, denen der Server folgt. Um weiteren zu folgen: anmelden (oben rechts) und abonnieren.
- **Apps**: Clipious (Android), Yattee (iPhone).

![Invidious: Die Seite „Beliebt“ zeigt die neuesten Videos der verfolgten Kanäle, und die Suchleiste findet alles andere. Keine Werbung.](ArrMada_Documentation_images/invidious.png "Invidious: YouTube ohne Werbung")


## 9. Ein Video oder seine Musik herunterladen — MeTube

MeTube holt ein YouTube-Video (oder eines von rund 1 800 anderen Websites) **in hoher Qualität mit Ton** oder **nur seine Musik**, in wenigen Sekunden.

1. **http://metube.jollyrogerNN.home** öffnen (MeTube-Karte der Startseite; falls gefragt, mit dem Benutzer `admin` anmelden).
2. Den Link des Videos in das große Feld einfügen.
3. **Type** wählen: **Video**, oder **Audio** für die Musik allein.
4. Auf **Download** klicken. Wenn die Zeile zu **Completed** wechselt, auf ihren Titel klicken, um die Datei auf Computer oder Handy zu holen.

![MeTube: Link einfügen, Video oder Audio wählen, dann Download. Fertige Dateien erscheinen unter Completed (die Oberfläche ist auf Englisch).](ArrMada_Documentation_images/metube.png "MeTube: ein Video oder seine Musik herunterladen")

Bonus: Die heruntergeladene Musik landet **von selbst in Navidrome** (Künstler, Titel und Cover inklusive). Die Videos bleiben in MeTube: Um sie zu behalten, unter **Completed** auf ihren Titel klicken und sie auf dem Gerät speichern.

> Was Sie herunterladen, bleibt im Haus: Verbreiten Sie kein Video und keine Musik weiter, an denen Sie keine Rechte haben. Wie beim Rest des Servers hält sich die Crew an die Regeln.

## 10. Von unterwegs

Das Schiff verlässt den Hafen nicht: **Die Dienste funktionieren nur zu Hause**, im Netz des Routers. Im Urlaub, bei Freunden oder im Mobilfunknetz bleiben Startseite und Dienste unauffindbar, und das ist gewollt: Nichts ist im Internet sichtbar, und kein Pirat (diesmal ein echter) kann an die Reling klopfen.

Nur der Kapitän kennt einen geheimen Weg, **Tailscale**: einen gesicherten Gang, über den er aus der Ferne den Rumpf prüft, Wartung macht und Schäden vorbeugt, ohne die Crew zu stören.

**Filme mit in den Urlaub nehmen.** Einfach vor dem Ablegen Vorräte anlegen: In der Jellyfin-App auf Handy oder Tablet den Film oder die Folge öffnen, dann **Herunterladen** (Pfeil nach unten oder Menü ⋮). Danach läuft er **offline**, im Flugzeug, auf dem Campingplatz oder mitten auf dem Ozean.

- **Android**: Die offizielle **Jellyfin**-App kann das; **Findroid** (kostenlos) kann es besser und meldet zu Hause, was offline angesehen wurde.
- **iPhone und iPad**: die App **Streamyfin** (kostenlos), wie Jellyfin mit dem Server zu verbinden, mit dem Profil Familie (Kapitel 4).
- **An den Platz denken**: Ein Film in 720p wiegt 1 bis 2 GB, eine Folge einige hundert MB.
- **Musik und Bücher** reisen auch mit: Die Apps Symfonium und Amperfy halten Alben und Playlists offline bereit (Kapitel 6), und der E-Reader nimmt seine Bücher mit (Kapitel 7).

## 11. Es funktioniert nicht?

Tabelle: Häufige Probleme und Lösungen (Nutzer)

| Anzeichen | Was tun |
|---|---|
| `xxx.jollyrogerNN.home` nicht gefunden | Das Gerät ist nicht im normalen Modus (Kapitel 1): über die Startseite gehen, `http://jollyrogerNN.local`. |
| Orange Lampe | Startet gerade: 2–3 Minuten warten. |
| Der gewünschte Film ist immer noch nicht da | Geduld, Schiffsjunge: einige Stunden für einen gängigen Film, länger für eine Rarität. Ein Film ohne deutsche Fassung oder noch im Kino wartet brav auf sein Erscheinen (Kapitel 5). |
| Ein Film hat den falschen Titel oder das falsche Poster, oder das Video stimmt nicht (falscher Film, kein Ton, ruckelndes Bild) | Im Deck den Film (oder die Folge) öffnen, dann **Stimmt etwas mit diesem Titel nicht?**: unter den Vorschlägen die richtigen Angaben wählen oder **Andere Version suchen** (sie kommt von selbst, wie eine Anfrage). Der Kapitän wird nicht gebraucht. Ein anderes Problem: **Etwas anderes** schickt ihm eine kurze Nachricht aufs Handy. |
| Rote Lampe | Dem Kapitän Bescheid geben. |
| „Downloads angehalten (VPN getrennt)“ in der Leiste | Die Downloads pausieren (kein Risiko); sie laufen von selbst weiter. |
| Plötzlich funktioniert keine Adresse `xxx.jollyrogerNN.home` mehr | Die Adresse des Servers hat sich vielleicht geändert (Router war aus): dem Kapitän Bescheid geben. |
| Ein Gerät hat keinen Zugang mehr | Es wurde vielleicht als „vernetztes Gerät“ eingestuft: Der Kapitän erlaubt es unter **Appareils** (Geräte). |
| Es ist langsam | Dem Kapitän **während** der Langsamkeit Bescheid geben: Dann kann er die Ursache finden. |
| Startseite und alle Dienste antworten ein bis zwei Minuten lang nicht | Eine Installation läuft (neuer Durchlauf des Skripts oder Schaltfläche **Apply** der Einstellungsseite): Pi-hole und Traefik starten neu. Abwarten, dann die Seite neu laden. |
| Der Browser spricht von einem Zertifikat oder einer unsicheren Verbindung | Normal: Der Server arbeitet mit `http://`. Die Adresse erneut eingeben, beginnend mit `http://`. |
| Die Startseite zeigt eine angekündigte Änderung nicht | Die Seite erzwungen neu laden: **Strg+F5** (oder **Cmd+Umschalt+R** auf dem Mac). |
| Filme oder Musik sind plötzlich verschwunden | Sie liegen wohl auf einer zusätzlichen USB-Festplatte, die ausgeworfen oder abgezogen wurde: Nichts ist verloren, sie kommen zurück, sobald die Festplatte wieder angeschlossen ist. Sonst dem Kapitän Bescheid geben. |
| Ein alter Film, den niemand mehr angeschaut hat, ist verschwunden | Wenn die Festplatte voll wird, schafft der Server Platz und löscht die am wenigsten angeschauten Filme. Einfach erneut anfragen (Kapitel 5): Er kommt von selbst zurück. |
| Passwort vergessen | Den Kapitän fragen: Er vergibt mit einem Klick ein neues. |
| „Bildschirmzeit abgelaufen“, nichts lässt sich mehr abspielen | Die von den Eltern eingestellte Film- und Serienzeit für heute ist um: Morgen früh geht alles wieder. Ein besonderer Abend? Der Kapitän kann 30 Minuten dazugeben (Seite Einstellungen, **👥 Besatzung verwalten**). Musik und Bücher zählen nicht mit. |
| Nichts antwortet mehr, nicht einmal die Startseite, und das seit Langem | Der Server ist vielleicht aus (Schaltfläche „Shut down“ oder Stromausfall): Ein **kurzer** Druck auf den Einschaltknopf des PCs startet ihn wieder, alles kommt nach etwa 3 Minuten von selbst zurück. |

## 12. Das Projekt unterstützen

ArrMada, die Software, die das Schiff antreibt, ist kostenlos und frei. Wenn sie Ihnen nützt, hilft eine **kleine monatliche Spende**, schon 1 oder 2 €, ihrem Autor, sie auf Dauer am Leben zu halten (eine einmalige Spende ebenso):

<!-- @@DONS@@ -->

Dieselben Links stehen ganz unten auf der Startseite. Nichts wird von selbst bezahlt: Der Link öffnet einfach die gewählte Website.

# Anhang

## A. Kleines Wörterbuch

Die etwas technischen Wörter dieses Handbuchs, in Alltagssprache.

- **Bildschirmfoto**: Viele Bilder dieses Handbuchs stammen von einem französischen Server: Bei Ihnen stehen die Wörter auf Deutsch.
- **DNS**: das Telefonbuch des Netzwerks. Es übersetzt einen leicht zu merkenden Namen (`jellyfin.jollyrogerNN.home`) in eine IP-Adresse. Das des Servers kann zusätzlich die Adressen der Werbung abweisen.
- **E-Reader**: ein Tablet mit elektronischer Tinte, gemacht zum Lesen von Büchern (Kobo, Kindle, tolino…).
- **`.home`**: die Endung der Adressen der **Dienste** des Servers (`jellyfin.jollyrogerNN.home`…), beantwortet vom DNS des Servers. Das Gerät muss dieses DNS benutzen, und bekommt dafür: einen Namen pro Dienst und die einmalige Anmeldung.
- **Homer**: die Startseite, mit ihren Karten und deren grünen, orangen oder roten Lampen.
- **IP-Adresse**: die „Hausnummer“ eines Geräts im Netzwerk, z. B. `192.168.1.10`. Jedes Gerät im Haus hat seine eigene, vergeben vom Router.
- **Kapitän**: in diesem Handbuch die Person, die den Server installiert und pflegt. Die **Crew**, das ist der Rest der Familie.
- **`.local`**: die Adressendung für den Namen eines Geräts, das sich selbst im Heimnetz anmeldet (mDNS, auch Bonjour genannt). `jollyrogerNN.local` ist das Schiff persönlich: die Startseite, der Ordner Livres, SSH. Keine Einstellung nötig, aber nur ein Name pro Gerät.
- **Metadaten**: alles, was ein Werk beschreibt, ohne dazuzugehören: Titel, Jahr, Plakat, Inhaltsangabe, Albumcover, Name des Autors.
- **NAS**: ein Festplattenkästchen im Netzwerk, das Dateien für den ganzen Haushalt aufbewahrt. Der Server kann dort Filme, Musik und Bücher ablegen oder lesen.
- **OPDS**: ein Bücherkatalog, den E-Reader und Lese-Apps durchsuchen können, um ein Buch direkt aus der Bibliothek des Servers zu laden.
- **Router**: das Kästchen Ihres Internetanbieters (FRITZ!Box, Speedport…). Es verbindet das Haus mit dem Internet und verteilt die IP-Adressen.
- **SDH**: Untertitel „für Gehörlose und Schwerhörige“: die Dialoge, aber auch Geräusche, Musik und wer spricht („[Tür knallt]“).
- **Server**: ein Computer, der eingeschaltet bleibt, um den anderen Geräten Dienste zu leisten. Hier der PC, auf dem ArrMada läuft (ein älterer tut es sehr gut).
- **SMB / Samba**: die Dateifreigabe-Sprache von Windows, die auch Macs und NAS verstehen. Die Netzwerkordner „Livres“ und „Bibliothèque“ sind SMB-Freigaben; Samba ist die Software, die sie auf dem Server spricht.
- **SSO** (*Single Sign-On*, einmalige Anmeldung): ein einziger Benutzername und ein einziges Passwort für alle Dienste statt eines pro Programm.
- **Stream**: ein Video oder eine Musik, die nach und nach geschickt wird, während man sie ansieht, ohne zu warten, bis alles heruntergeladen ist.
- **Torrent**: eine Art, eine Datei herunterzuladen, indem man kleine Stücke bei vielen Leuten gleichzeitig holt und selbst weitergibt, was man schon bekommen hat.
- **Transkodierung**: das Umwandeln eines Videos, im Flug, in ein Format oder eine Qualität, die der Bildschirm abspielen kann. Rechenhungrig: Die Grafikkarte des Servers übernimmt das.
- **Uptime Kuma, Portainer**: zwei Werkzeuge des Kapitäns; das eine prüft, ob jeder Dienst antwortet, das andere verwaltet die Container. Die Crew darf sie getrost ignorieren.
- **Untertitel**: der Text der Dialoge unten im Bild. Bazarr sucht sie von selbst, auf Deutsch.
- **VPN**: ein gesicherter Tunnel zu einem Server am anderen Ende der Welt. Die Torrent-Downloads gehen dort hindurch: Von außen gesehen kommen sie nicht von Ihnen.

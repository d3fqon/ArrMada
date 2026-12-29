// Textes de l'assistant de premier lancement en allemand, espagnol, italien et portugais du Brésil (traduction
// automatique, relue au mieux). Posé dans assistant.html à la place du repère /*@ASSISTANT_TR@*/ (script et démo).
// ui : clé = le texte français de assistant.html ; schema : libellés des réglages montrés par l'assistant.
// Fabriqué par un outil à partir des textes anglais : un texte absent s'affiche en anglais.
const TR = {
 "de": {
  "ui": {
   " (conseillée)": " (empfohlen)",
   " (exemple : ": " (Beispiel: ",
   " (⚠️ elle vient de « {machine} » : à réserver à ce serveur réinstallé)": " (⚠️ sie stammt von „{machine}“: nur für genau diesen, neu installierten Server)",
   " Non repris (propres à l'autre installation) : ": " Nicht übernommen (gehören zur anderen Installation): ",
   "<b>⚠️ Vous activez les téléchargements par torrents.<\/b>\n    <ul class=\"liste\"><li>Il vous faut <b>votre propre abonnement VPN<\/b> (étape suivante) : ArrMada n'en fournit pas, et ne lance aucun torrent sans lui.<\/li>\n    <li>Un VPN cache votre adresse ; il ne rend pas légal ce qui ne l'est pas. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France et dans la plupart des pays.<\/li>\n    <li>ArrMada est un outil d'organisation et de lecture : il ne contient, n'héberge ni ne propose aucune œuvre, ni aucun lien vers des œuvres, et n'ajoute rien à ce que permettent déjà un client torrent et un VPN du commerce. Ses auteurs ne voient pas, ne choisissent pas et ne contrôlent pas ce que vous téléchargez : ce choix, et ses conséquences, sont entièrement les vôtres.<\/li><\/ul>": "<b>⚠️ Sie schalten Torrent-Downloads ein.<\/b>\n    <ul class=\"liste\"><li>Sie brauchen <b>ein eigenes VPN-Abo<\/b> (nächster Schritt): ArrMada stellt keines bereit und startet ohne VPN keinen einzigen Torrent.<\/li>\n    <li>Ein VPN verbirgt Ihre Adresse; es macht nicht legal, was es nicht ist. Ein geschütztes Werk ohne Zustimmung der Rechteinhaber herunterzuladen oder zu teilen, ist in Deutschland und den meisten Ländern verboten.<\/li>\n    <li>ArrMada ist ein Werkzeug zum Ordnen und Abspielen: Es enthält, speichert und bietet keine Werke und keine Links zu Werken an und ermöglicht nichts, was ein gewöhnlicher Torrent-Client mit einem handelsüblichen VPN nicht schon kann. Seine Autoren sehen, wählen und kontrollieren nicht, was Sie herunterladen: Diese Entscheidung und ihre Folgen liegen allein bei Ihnen.<\/li><\/ul>",
   "<b>📍 La box prête son adresse au serveur : elle peut changer<\/b>\n    <ul class=\"liste\"><li>Aujourd'hui, la box prête au serveur l'adresse <b>{ip}<\/b> (attribution automatique, « DHCP »). Après une coupure de courant ou un changement de box, elle peut lui en donner une autre.<\/li>\n    <li>Or le navire sert aussi d'<b>annuaire (DNS)<\/b> à la maison : avec une autre adresse, les adresses des services, l'annuaire réglé dans la box et les applis des téléviseurs ne le trouvent plus.<\/li>\n    <li><b>Conseillé : une adresse fixe, dès maintenant<\/b>, avant de régler la box et les appareils. Proposée : <b>{c}<\/b> (même réseau que la box, en haut de la plage, là où les box ne distribuent presque jamais d'adresse ; libre à l'instant). Vous pouvez en taper une autre.<\/li>\n    <li>Autre solution : garder le DHCP et <b>réserver l'adresse dans la box<\/b> (« bail statique », manuel du capitaine, 3.5).<\/li><\/ul>": "<b>📍 Der Router leiht dem Server seine Adresse: Sie kann sich ändern<\/b>\n    <ul class=\"liste\"><li>Heute leiht der Router dem Server die Adresse <b>{ip}<\/b> (automatische Vergabe, „DHCP“). Nach einem Stromausfall oder mit einem neuen Router kann er ihm eine andere geben.<\/li>\n    <li>Das Schiff ist aber auch das <b>Adressbuch (DNS)<\/b> des Hauses: Mit einer anderen Adresse finden die Adressen der Dienste, das im Router eingetragene Adressbuch und die Fernseh-Apps es nicht mehr.<\/li>\n    <li><b>Empfohlen: eine feste Adresse, und zwar jetzt<\/b>, bevor Router und Geräte eingerichtet werden. Vorschlag: <b>{c}<\/b> (gleiches Netz wie der Router, am oberen Ende des Bereichs, wo Router fast nie Adressen vergeben; gerade frei). Sie können auch eine andere eintippen.<\/li>\n    <li>Andere Möglichkeit: DHCP behalten und <b>die Adresse im Router reservieren<\/b> („statische Zuweisung“, Handbuch des Kapitäns, 3.5).<\/li><\/ul>",
   "<b>🧭 Les deux sources, en bref<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Œuvres libres<\/b> (conseillé) : films du domaine public, musique libre (licence Creative Commons), grands classiques de la littérature. 100 % légal et gratuit, sans compte ni VPN.<\/li>\n    <li>🏴‍☠️ <b>Téléchargements par torrents<\/b> : ce que la famille demande ou suit (films récents, séries, discographies, livres). Exige un <b>abonnement VPN payant, non fourni<\/b> par ArrMada : à prendre vous-même chez un fournisseur (quelques euros par mois).<\/li><\/ul>\n    Dans les deux cas, vos propres fichiers (disques durs, disque réseau « NAS ») sont rangés et lus de la même façon.": "<b>🧭 Die beiden Quellen, kurz erklärt<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Freie Werke<\/b> (empfohlen): gemeinfreie Filme, Musik unter Creative Commons, große Klassiker der Literatur. 100 % legal und kostenlos, ohne Konto und ohne VPN.<\/li>\n    <li>🏴‍☠️ <b>Torrent-Downloads<\/b>: was die Familie wünscht oder verfolgt (neue Filme, Serien, Diskografien, Bücher). Erfordert ein <b>kostenpflichtiges VPN-Abo, das ArrMada nicht bereitstellt<\/b>: selbst bei einem Anbieter abschließen (ein paar Euro im Monat).<\/li><\/ul>\n    In beiden Fällen werden Ihre eigenen Dateien (Festplatten, Netzwerkspeicher „NAS“) gleich geordnet und abgespielt.",
   "<h2>Bienvenue à bord, capitaine !<\/h2>\n      <p class=\"sous\">Ce serveur deviendra <b>{nom}<\/b> : films, séries, musique, livres et YouTube sans pub pour toute la maison, rangés et mis à jour tout seuls.<\/p>\n      <p>Quelques réponses à donner, deux minutes environ ; ensuite, l'installation se fait toute seule en 15 à 20 minutes. Gardez sous la main :<\/p>\n      <ul class=\"liste\"><li>les <b>identifiants de votre VPN<\/b>, seulement si vous voulez des téléchargements par torrents ;<\/li>\n      <li>les prénoms de la famille, si vous voulez un compte par personne (facultatif) ;<\/li>\n      <li>votre adresse e-mail, pour le lien « Mot de passe oublié ? » (facultatif).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 Le capitaine, c'est vous : la personne qui administre le serveur. Son <b>mot de passe<\/b> (identifiant « admin ») est inventé par le navire : solide et facile à retenir, par exemple <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Il s'affiche à la fin de l'installation, sur l'écran du serveur (ou dans la fenêtre où l'installation a été lancée) : notez-le en lieu sûr.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Avant de lever l'ancre.<\/b> ArrMada ne fournit aucun film, aucune musique ni aucun livre : il range et lit ce que vous lui demandez. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France (et dans la plupart des pays), VPN ou pas. Vous seul décidez de ce qui entre à bord, et en êtes responsable.": "<h2>Willkommen an Bord, Kapitän!<\/h2>\n      <p class=\"sous\">Dieser Server wird zur <b>{nom}<\/b>: Filme, Serien, Musik, Bücher und YouTube ohne Werbung für das ganze Haus, von selbst geordnet und aktuell gehalten.<\/p>\n      <p>Ein paar Antworten, etwa zwei Minuten; danach läuft die Installation 15 bis 20 Minuten von selbst. Halten Sie bereit:<\/p>\n      <ul class=\"liste\"><li>Ihre <b>VPN-Zugangsdaten<\/b>, nur wenn Sie Torrent-Downloads möchten;<\/li>\n      <li>die Vornamen der Familie, wenn Sie ein Konto pro Person möchten (freiwillig);<\/li>\n      <li>Ihre E-Mail-Adresse, für den Link „Passwort vergessen?“ (freiwillig).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 Der Kapitän sind Sie: die Person, die den Server verwaltet. Sein <b>Passwort<\/b> (Benutzer „admin“) denkt sich das Schiff selbst aus: sicher und leicht zu merken, zum Beispiel <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Es erscheint am Ende der Installation auf dem Bildschirm des Servers (oder im Fenster, in dem die Installation gestartet wurde): an einem sicheren Ort notieren.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Bevor wir den Anker lichten.<\/b> ArrMada liefert keine Filme, keine Musik und keine Bücher: Es ordnet und spielt ab, was Sie verlangen. Ein geschütztes Werk ohne Zustimmung der Rechteinhaber herunterzuladen oder zu teilen, ist in Deutschland (und den meisten Ländern) verboten, mit oder ohne VPN. Sie allein entscheiden, was an Bord kommt, und tragen dafür die Verantwortung.",
   "Lecture hors de la maison et options avancées payantes (Plex Pass)": "Wiedergabe außer Haus und erweiterte Optionen kostenpflichtig (Plex Pass)",
   "Airsonic en plus": "Airsonic zusätzlich",
   "Airsonic à la place": "Airsonic stattdessen",
   "Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: diesen QR-Code mit der Kamera scannen, die ntfy-App abonniert von selbst.",
   "Applis soignées et gratuites : télé, téléphone, tablette": "Gepflegte, kostenlose Apps: Fernseher, Handy, Tablet",
   "ArrMada — premier lancement": "ArrMada — erster Start",
   "Arrêter la musique": "Musik beenden",
   "Aucun compte pour l'instant : en ajouter un ci-dessus.": "Noch kein Konto: oben eines hinzufügen.",
   "Avatar": "Avatar",
   "C'est parti →": "Los geht's →",
   "Cette page s'arrête d'elle-même à la fin de l'assistant. Tout se modifie ensuite sur la page <b>Réglages<\/b>.": "Diese Seite schließt sich am Ende des Assistenten von selbst. Danach lässt sich alles auf der Seite <b>Einstellungen<\/b> ändern.",
   "Chargement…": "Wird geladen…",
   "Cliquer pour copier": "Klicken zum Kopieren",
   "Cochez au moins un compte : celui de la personne sourde ou malentendante.": "Mindestens ein Konto ankreuzen: das der gehörlosen oder schwerhörigen Person.",
   "Cochez la case pour continuer.": "Zum Fortfahren das Kästchen ankreuzen.",
   "Compte plex.tv obligatoire": "plex.tv-Konto erforderlich",
   "Continuer": "Weiter",
   "Couper le son": "Stumm",
   "Depuis %s min.": "Seit %s Min.",
   "Deux façons d'y entrer, à garder ensemble ou séparément :": "Zwei Zugänge, zusammen oder einzeln zu behalten:",
   "🎲 = un dessin tiré au hasard. Une photo se met plus tard (page Réglages ou Le Pont, la page où l'on regarde et écoute). {sans} : pas d'avatar, l'appli ne le permet pas.": "🎲 = eine zufällig gezogene Zeichnung. Ein Foto kommt später dazu (Seite Einstellungen oder Das Deck, die Seite zum Schauen und Hören). {sans}: kein Avatar, die App erlaubt es nicht.",
   "Désactivé :": "Ausgeschaltet:",
   "Ensuite : indiquer l'adresse du serveur dans la box (ou sur chaque appareil), pour que la maison trouve les services par leur nom (« manuel du capitaine », chapitre 2), et donner à la famille son manuel, en ligne depuis l'accueil.": "Danach: die Adresse des Servers im Router (oder auf jedem Gerät) eintragen, damit das Haus die Dienste über ihren Namen findet („Handbuch des Kapitäns“, Kapitel 2), und der Familie ihr Handbuch geben, online über die Startseite.",
   "Envoi…": "Wird gesendet…",
   "Films à succès": "Erfolgsfilme",
   "Films à succès ajoutés tout seuls": "Erfolgsfilme, die von selbst kommen",
   "Format non valable": "Ungültiges Format",
   "Il manque le @ de l'adresse e-mail": "Bei der E-Mail-Adresse fehlt das @",
   "Étape %s sur %s": "Schritt %s von %s",
   "Ce que ça change": "Was das ändert",
   "Gardez au moins l'un des deux : sinon, seul le capitaine pourrait regarder des films.": "Mindestens einen der beiden behalten: sonst könnte nur der Kapitän Filme schauen.",
   "J'ai compris : garder l'adresse prêtée par la box et ne plus afficher cet avertissement (ni ici, ni sur la page Réglages).": "Verstanden: die vom Router geliehene Adresse behalten und diese Warnung nicht mehr zeigen (weder hier noch auf der Seite Einstellungen).",
   "J'ai compris : je n'utilise ArrMada que pour des contenus que j'ai le droit de télécharger et de copier.": "Verstanden: Ich nutze ArrMada nur für Inhalte, die ich herunterladen und kopieren darf.",
   "J'ai mon propre abonnement VPN, et j'assume seul ce que je télécharge.": "Ich habe ein eigenes VPN-Abo und trage allein die Verantwortung für meine Downloads.",
   "Jellyfin seul": "Nur Jellyfin",
   "L'accueil répond. L'installation termine ses derniers réglages et ses essais (quelques minutes encore), puis affiche le <b>mot de passe du capitaine<\/b> et le résumé dans sa fenêtre, sur le serveur.": "Die Startseite antwortet. Die Installation erledigt ihre letzten Einstellungen und Tests (noch ein paar Minuten) und zeigt dann das <b>Passwort des Kapitäns<\/b> und die Zusammenfassung in ihrem Fenster auf dem Server.",
   "L'impact :": "Der Haken:",
   "L'installation tourne sur le serveur (15 à 20 minutes). Chaque étape s'affiche dans la fenêtre de l'installation, sur le serveur.<br>Cette page vous prévient dès que l'accueil répond.": "Die Installation läuft auf dem Server (15 bis 20 Minuten). Jeder Schritt erscheint im Installationsfenster auf dem Server.<br>Diese Seite meldet sich, sobald die Startseite antwortet.",
   "L'intérêt :": "Der Vorteil:",
   "Le navire est à flot !": "Das Schiff schwimmt!",
   "Le navire se construit…": "Das Schiff wird gebaut…",
   "Les applis de la famille :": "Die Apps der Familie:",
   "Les comptes à préparer": "Vorzubereitende Konten",
   "Les deux": "Beide",
   "Libre et gratuit, sans compte en ligne": "Freie Software, kein Online-Konto",
   "Léger et moderne": "Leicht und modern",
   "Minuscules, chiffres et tirets seulement (63 au plus), sans tiret au début ni à la fin.": "Nur Kleinbuchstaben, Ziffern und Bindestriche (höchstens 63), kein Bindestrich am Anfang oder Ende.",
   "Mot de passe du capitaine (identifiant « admin »)": "Passwort des Kapitäns (Benutzer „admin“)",
   "Musique de l'abordage": "Musik zum Entern",
   "Navidrome seul": "Nur Navidrome",
   "Navire ": "Schiff ",
   "Nom du navire": "Name des Schiffs",
   "Numéro facultatif (blackpearl02, pour un deuxième navire) ; ou tout autre nom.": "Nummer freiwillig (blackpearl02, für ein zweites Schiff); oder jeder andere Name.",
   "Obligatoire.": "Pflichtfeld.",
   "Ou un fichier de réglages (bouton « Exporter les réglages » de la page Réglages de l'autre navire)": "Oder eine Einstellungsdatei (Schaltfläche „Einstellungen exportieren“ auf der Seite Einstellungen des anderen Schiffs)",
   "Ouvrir l'accueil": "Startseite öffnen",
   "Paroles, découvertes et radios déjà réglées": "Liedtexte, Entdeckungen und Radios schon eingerichtet",
   "Plex en plus": "Plex zusätzlich",
   "Plex à la place": "Plex stattdessen",
   "Plus gourmand (~400 Mo de mémoire)": "Schwerer (~400 MB Arbeitsspeicher)",
   "Podcasts, interface classique": "Podcasts, klassische Oberfläche",
   "Pour qui en a déjà l'habitude ; applis sur presque toutes les télés et consoles": "Für alle, die es schon kennen; Apps für fast alle Fernseher und Konsolen",
   "Pour réinstaller ce même serveur, ou en installer un nouveau à partir d'un autre. Le réglage du disque réseau (NAS) et de la copie de secours hors de la maison n'est jamais repris : il est propre à chaque machine.": "Um denselben Server neu zu installieren oder einen neuen auf Basis eines anderen aufzusetzen. Die Einstellung des Netzwerkspeichers (NAS) und der Sicherung außer Haus wird nie übernommen: Sie gehört zu jeder Maschine.",
   "Prix de lancement : le renouvellement coûte plus cher.<br>La <b>redirection de port<\/b> permet aux autres de partager avec le serveur : les torrents vont bien plus vite.<br>D'autres fournisseurs (Surfshark, ExpressVPN…) et les pays de sortie se choisissent après l'installation, sur la page Réglages ; comparatif : manuel du capitaine, 4.12.": "Einstiegspreise: Die Verlängerung kostet mehr.<br>Die <b>Portweiterleitung<\/b> erlaubt anderen, mit dem Server zu teilen: Torrents laufen viel schneller.<br>Andere Anbieter (Surfshark, ExpressVPN…) und Ausgangsländer werden nach der Installation auf der Seite Einstellungen gewählt; Vergleich: Handbuch des Kapitäns, 4.12.",
   "Profils, contrôle parental et TV en direct déjà réglés": "Profile, Jugendschutz und Live-TV schon eingerichtet",
   "Prénom": "Vorname",
   "Préparation du navire": "Das Schiff wird vorbereitet",
   "Qui voit les sous-titres": "Wer Untertitel sieht",
   "Refusé — ": "Abgelehnt — ",
   "Remettre tout le navire de cette sauvegarde (comptes, historique, réglages des applis, livres) ? L'installation démarre ensuite avec eux.": "Das ganze Schiff aus dieser Sicherung wiederherstellen (Konten, Verlauf, Einstellungen der Apps, Bücher)? Die Installation startet dann damit.",
   "Reprendre les réglages": "Einstellungen übernehmen",
   "Retirer": "Entfernen",
   "Sauvegarde trouvée": "Sicherung gefunden",
   "Serveur injoignable. Si l'installation a déjà démarré, ouvrez l'accueil du serveur ; sinon, rechargez la page dans une minute.": "Server nicht erreichbar. Wenn die Installation schon läuft, die Startseite des Servers öffnen; sonst die Seite in einer Minute neu laden.",
   "Serveur injoignable.": "Server nicht erreichbar.",
   "Choisis parmi les films au cinéma en ce moment, selon les notes et le nombre d'avis des spectateurs sur TMDb (The Movie Database, themoviedb.org) ; ils arrivent dès leur sortie en vidéo.": "Ausgewählt unter den Filmen, die gerade im Kino laufen, nach Bewertungen und Anzahl der Zuschauerstimmen auf TMDb (The Movie Database, themoviedb.org); sie kommen, sobald sie auf Video erscheinen.",
   "Tout remettre (même serveur)": "Alles wiederherstellen (gleicher Server)",
   "Trop générique : choisissez un navire, ou un autre nom.": "Zu allgemein: ein Schiff wählen oder einen anderen Namen.",
   "Un autre navire, au hasard": "Ein anderes Schiff, zufällig",
   "Volume": "Lautstärke",
   "Vérifiez, puis lancez l'installation : environ 15 à 20 minutes, sans rien toucher.": "Prüfen, dann die Installation starten: etwa 15 bis 20 Minuten, ohne etwas anzufassen.",
   "adresse": "Adresse",
   "aucun réglage reconnu": "keine Einstellung erkannt",
   "aucun réglage reconnu dans ce fichier": "keine Einstellung in dieser Datei erkannt",
   "demande illisible": "unlesbare Anfrage",
   "déjà renseigné (laisser vide pour le garder)": "schon ausgefüllt (leer lassen, um es zu behalten)",
   "ex. ": "z. B. ",
   "iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: in der ntfy-App auf „+“ tippen und den Namen einfügen",
   "inchangé": "unverändert",
   "introuvable": "nicht gefunden",
   "inventé par le navire, affiché à la fin sur l'écran du serveur": "vom Schiff ausgedacht, am Ende auf dem Bildschirm des Servers angezeigt",
   "mode inconnu": "unbekannter Modus",
   "nom de navire non valable": "Schiffsname ungültig",
   "non": "nein",
   "obligatoire": "Pflichtfeld",
   "oui": "ja",
   "renommage impossible": "Umbenennen fehlgeschlagen",
   "restauration interrompue": "Wiederherstellung abgebrochen",
   "réglages actuels gardés": "aktuelle Einstellungen behalten",
   "réglages introuvables dans cette sauvegarde": "keine Einstellungen in dieser Sicherung gefunden",
   "sauvegarde inconnue": "unbekannte Sicherung",
   "sur l'accueil, Jellyfin reste en arrière-plan": "auf der Startseite, Jellyfin bleibt im Hintergrund",
   "sur l'accueil, Navidrome reste en arrière-plan": "auf der Startseite, Navidrome bleibt im Hintergrund",
   "valeur non permise": "Wert nicht erlaubt",
   "vide": "leer",
   "« Hissons nos couleurs » vient du film Pirates des Caraïbes, mais à bord, elle se lit autrement :\n👑 la reine emprisonnée, c'est l'Arcom ;\n⏰ quand sonne l'heure : le lancement du script ;\n🏴‍☠️ les couleurs qu'on hisse : le pavillon d'ArrMada ;\n🤝 les frères : tous les autres équipages qui naviguent sous ArrMada ;\n🕊️ la liberté et l'âme des pirates qui jamais ne mourra : le VPN, les torrents et toute la flibuste (que la loi, elle, réprouve : voir l'avertissement).": "„Hoist the Colours“ stammt aus Fluch der Karibik, aber an Bord liest es sich anders:\n👑 die gefangene Königin ist Arcom (die französische Behörde gegen Piraterie);\n⏰ wenn die Stunde schlägt: das Skript startet;\n🏴‍☠️ die Farben, die wir hissen: die Flagge von ArrMada;\n🤝 die Brüder: alle anderen Besatzungen unter der Flagge von ArrMada;\n🕊️ die Freiheit und die Seele der Piraten, die niemals stirbt: das VPN, die Torrents und die ganze Freibeuterei (die das Gesetz missbilligt: siehe die Warnung).",
   "« Reprendre les réglages » : un nouveau navire, avec les réglages préremplis aux étapes suivantes.<br>« Tout remettre » : le même serveur, tel qu'il était dans la sauvegarde (comptes, historique de visionnage, réglages des applis, livres)": "„Einstellungen übernehmen“: ein neues Schiff, mit vorausgefüllten Einstellungen in den nächsten Schritten.<br>„Alles wiederherstellen“: derselbe Server, wie er in der Sicherung war (Konten, Verlauf, App-Einstellungen, Bücher)",
   "À propos de cette chanson": "Über dieses Lied",
   "Âge": "Alter",
   "Évolue lentement": "Entwickelt sich langsam",
   "← Retour": "← Zurück",
   "⏳ Restauration en cours (quelques minutes)…": "⏳ Wiederherstellung läuft (ein paar Minuten)…",
   "♻️ Déjà un navire ? Reprendre ses réglages (facultatif)": "♻️ Schon ein Schiff? Seine Einstellungen übernehmen (freiwillig)",
   "⚓ Le nom du navire": "⚓ Der Name des Schiffs",
   "⚓ Lever l'ancre (lancer l'installation)": "⚓ Anker lichten (Installation starten)",
   "⚓ Navire": "⚓ Schiff",
   "✅ {n} réglage(s) repris : vérifiez-les aux étapes suivantes.": "✅ {n} Einstellung(en) übernommen: in den nächsten Schritten prüfen.",
   "✓ Adresse fixe déjà posée par ArrMada : <b>{ip}<\/b>.": "✓ Feste Adresse schon von ArrMada gesetzt: <b>{ip}<\/b>.",
   "✓ copié": "✓ kopiert",
   "⭐ conseillé": "⭐ empfohlen",
   "＋ Ajouter quelqu'un": "＋ Jemanden hinzufügen",
   "🎬 <b>Jellyfin<\/b> : regarder les films et les séries": "🎬 <b>Jellyfin<\/b>: Filme und Serien schauen",
   "🎵 <b>Navidrome<\/b> : écouter la musique": "🎵 <b>Navidrome<\/b>: Musik hören",
   "👆 clic = copié": "👆 Klick = kopiert",
   "📱 Abonner un téléphone": "📱 Ein Handy abonnieren",
   "🔑 Capitaine": "🔑 Kapitän",
   "🔑 Première visite de Plex : se connecter à son compte plex.tv et y associer le serveur.": "🔑 Erster Besuch in Plex: mit dem plex.tv-Konto anmelden und den Server beanspruchen.",
   "🙋 <b>Seerr<\/b> : demander un film ou une série qui manque, il arrive tout seul.": "🙋 <b>Seerr<\/b>: einen fehlenden Film oder eine Serie wünschen, sie kommt von selbst.",
   "🧑 Adulte": "🧑 Erwachsen",
   "🧑‍🎓 Ado": "🧑‍🎓 Jugendlich",
   "🧒 Enfant": "🧒 Kind",
   " Revenez à l'étape concernée pour corriger, puis relancez.": " Zum betroffenen Schritt zurückgehen, korrigieren und neu starten.",
   "Toujours pas de réponse après 4 heures : regardez la fenêtre de l'installation, sur le serveur.": "Nach 4 Stunden immer noch keine Antwort: das Installationsfenster auf dem Server ansehen.",
   "🎧 Grand ado": "🎧 Ältere Jugendliche",
   "🧸 Tout-petit": "🧸 Kleinkind",
   "moins de %s ans": "unter %s Jahren",
   "%s à %s ans": "%s bis %s Jahre",
   "%s ans et plus": "ab %s Jahren",
   "Paliers selon la signalétique du pays": "Stufen nach der Altersfreigabe des Landes",
   "%s ans": "%s Jahre"
  },
  "etapes": {
   "adresse": {
    "titre": "Die Adresse des Servers",
    "sous": "Wie die Geräte im Haus den Server finden. Später änderbar: Seite Einstellungen, Bereich Netzwerk."
   },
   "cap": {
    "titre": "Der Kurs: die Sprache, und woher die Werke kommen",
    "sous": "Zuerst die Sprache der Besatzung. Dann, woher die Werke kommen: Freie Werke sind vorab angekreuzt, Torrents (Peer-to-Peer-Downloads zwischen Privatleuten) sind optional."
   },
   "cargaison": {
    "titre": "Die Ladung",
    "sous": "Was von selbst in den Laderaum kommt, und der Zugang von außen."
   },
   "equipage": {
    "titre": "Die Besatzung",
    "sous": "Die Konten der Familie, das Wetter auf der Startseite und die Warnungen. Alles ist freiwillig und später änderbar."
   },
   "recap": {
    "titre": "Bereit, den Anker zu lichten?"
   },
   "vpn": {
    "titre": "Das VPN für die Downloads",
    "sous": "Ein VPN ist ein kostenpflichtiger Dienst, der Downloads über eine andere Adresse als die des Hauses leitet. Downloads gehen nur über dieses VPN hinaus, nie über die Internetverbindung des Hauses. Dafür braucht es ein Abo bei einem dieser Anbieter."
   }
  },
  "comptes": {
   "@FAMILLE": {
    "nom": "Gemeinsames Profil „famille“ (Familie), ohne Passwort",
    "interet": "ein Klick auf „famille“ und los geht's, kein Passwort zu merken. Ideal für den Fernseher im Wohnzimmer und um in Seerr einen Film zu wünschen.",
    "impact": "alle teilen sich dasselbe „Weiterschauen“, dieselben Favoriten und denselben Verlauf; und dieses Profil sieht den ganzen Katalog (kein Jugendschutz).",
    "sans": "nur die persönlichen Konten und der Kapitän können Filme schauen."
   },
   "@PERSO": {
    "nom": "Ein Konto pro Person",
    "interet": "jeder findet sein eigenes „Weiterschauen“ und seine Favoriten in Jellyfin, seine Musik und Playlists in Navidrome. Jugendschutz passend für Jugendliche und Kinder.",
    "impact": "in Jellyfin sind die Konten vorbereitet, aber ausgeschaltet: Die Eltern schalten jedes ein, wann sie wollen, mit Passwort und Jugendschutz (Handbuch des Kapitäns, 4.8). In Navidrome funktionieren sie sofort (Benutzername und Passwort: der Name in Kleinbuchstaben).",
    "sans": "die Musik (Navidrome) hat nur das Konto des Kapitäns."
   }
  },
  "aide": {
   "ALERTES_NTFY": "Ein geheimer, für Sie ausgeloster Name: Die Warnungen des Servers (Ausfall, Festplatte fast voll…) erreichen die Handys, die diesen Namen abonniert haben, mit der kostenlosen App ntfy. Leer = keine Warnungen.",
   "FAMILLE_MEMBRES": "Ein Vorname pro Person (er ist der Benutzername: ohne Akzente und Leerzeichen) und ihr Alter, um den passenden Jugendschutz vorzuschlagen. „Profil1“, „Profil2“… durch die echten Vornamen ersetzen. Alles lässt sich später auf der Seite Einstellungen ändern, Knopf 👥 Besatzung verwalten.",
   "OPENSUBTITLES_USER": "Freiwillig: Ein kostenloses Konto auf opensubtitles.com (nicht .org) liefert viel mehr SDH-Untertitel (20 pro Tag). Ohne Konto werden andere kostenlose Quellen genutzt.",
   "SOURDS_MALENTENDANTS": "Für ein gehörloses oder schwerhöriges Familienmitglied: Für jeden Film und jede Folge wird von selbst ein Untertitel in der Sprache der Besatzung gesucht (siehe erster Schritt), am liebsten „SDH“ (die Dialoge, aber auch Geräusche, Musik und wer spricht), und er wird in Jellyfin standardmäßig angezeigt, auch bei Ton in derselben Sprache. Fügt eine App hinzu (Bazarr, die die Untertitel sucht; ~200 MB Arbeitsspeicher).",
   "SOURDS_PROFILS_JELLYFIN": "Die Konten, die immer Untertitel sehen. Die anderen bekommen sie nicht von vornherein (Taste CC). Später Konto für Konto änderbar: Seite Einstellungen, 👥 Besatzung verwalten.",
   "VPN_PASSWORD": "Das Passwort zu diesem Benutzernamen. Es bleibt auf dem Server, nur für den Kapitän lesbar.",
   "VPN_PROVIDER": "Das Konto wird auf der Website des Anbieters abgeschlossen: Für den nächsten Schritt braucht es nur Benutzername und Passwort.",
   "VPN_USER": "Oft etwas anderes als die E-Mail des Kontos. PIA: p1234567; Proton: Benutzername „OpenVPN / IKEv2“ auf account.proton.me; NordVPN, Surfshark: „Service-Zugangsdaten“ im Kundenbereich."
  },
  "vpn": {
   "private internet access": {
    "det": [
     "≈ 2 €/Monat, der günstigste",
     "automatische Portweiterleitung",
     "unbegrenzt viele Geräte",
     "keine Protokolle (durch Audit geprüft), US-Firma"
    ]
   },
   "protonvpn": {
    "nom": "Proton VPN (Tarif Plus)",
    "det": [
     "≈ 3,50 €/Monat",
     "automatische Portweiterleitung",
     "10 Geräte",
     "der beste Schutz: Schweizer Firma, keine Protokolle (geprüft), quelloffene Apps"
    ]
   },
   "privatevpn": {
    "det": [
     "≈ 2 €/Monat",
     "automatische Portweiterleitung",
     "10 Geräte",
     "kleine schwedische Firma, keine Protokolle laut Anbieter (nicht geprüft)"
    ]
   },
   "nordvpn": {
    "det": [
     "≈ 3,50 €/Monat",
     "keine Portweiterleitung: langsamere Torrents",
     "10 Geräte",
     "keine Protokolle (geprüft), Sitz in Panama"
    ]
   }
  },
  "films": {
   "non": [
    "Keine automatischen Filme",
    "Nur die in Seerr gewünschten Filme kommen."
   ],
   "gros": [
    "Die ganz großen Erfolge",
    "Wenige Filme, nur Pflichtprogramm."
   ],
   "succes": [
    "Die Erfolge (empfohlen)",
    "Beliebte, gut bewertete Filme."
   ],
   "large": [
    "Breit, Trash inklusive",
    "Alles, was gerade läuft, auch schlecht bewertet. Viele Filme (Festplatte ab 1 TB); Trash, den niemand geschaut hat, geht nach 3 Wochen von selbst."
   ],
   "perso": [
    "Meine aktuellen Einstellungen behalten",
    "Von Hand auf der Seite Einstellungen eingestellt."
   ]
  },
  "schema": {
   "LANGUE": {
    "label": "Sprache von Filmen, Serien und Apps",
    "aide": "Die Sprache von Filmen, Serien, Untertiteln und Apps sowie der Startauswahl. Jede Sprache hat eigene Radios und kostenlose TV-Sender (die des Landes; für Großbritannien sind keine bekannt). Verfolgte Autoren und YouTube-Kanäle: französische oder englische Auswahl; die anderen Sprachen bekommen die englische. Eine Änderung gilt ab jetzt: Was schon da ist, bleibt, wie es ist.",
    "choix": {
     "fr": "Français: französische Fassung, Radios und TV-Sender aus Frankreich, französischsprachige Autoren",
     "en": "English: englische oder Originalfassung, englischsprachige Radios, TV-Sender und Autoren",
     "de": "Deutsch: deutsche Synchronfassung (sonst Original mit Untertiteln), deutsche Radios und TV-Sender",
     "es": "Español: spanische Synchronfassung (sonst Original mit Untertiteln), spanische Radios und TV-Sender",
     "it": "Italiano: italienische Synchronfassung (sonst Original mit Untertiteln), italienische Radios und TV-Sender",
     "pt-BR": "Português (Brasil): brasilianische Synchronfassung (sonst Original mit Untertiteln), brasilianische Radios und TV-Sender"
    }
   },
   "VPN_PROVIDER": {
    "label": "VPN-Anbieter",
    "aide": "Das VPN ist ein kostenpflichtiger Dienst, der die Adresse des Hauses verbirgt: Downloads laufen darüber, nie direkt. Das Konto wird beim Anbieter abgeschlossen. Die „Portweiterleitung“ macht Downloads schneller und hilft beim Teilen. Ein Wechsel unterbricht die Downloads für eine Minute.",
    "choix": {
     "private internet access": "⭐ Private Internet Access: Portweiterleitung, unbegrenzt viele Geräte, ~90 Länder (empfohlen)",
     "protonvpn": "⭐ Proton VPN: Portweiterleitung (Tarif Plus), Schweizer Firma und geprüft, 10 Geräte, ~120 Länder",
     "privatevpn": "PrivateVPN: Portweiterleitung, 10 Geräte, ~60 Länder",
     "surfshark": "Surfshark: KEINE Portweiterleitung, unbegrenzt viele Geräte, ~100 Länder",
     "nordvpn": "NordVPN: KEINE Portweiterleitung, 10 Geräte, ~120 Länder",
     "expressvpn": "ExpressVPN: KEINE Portweiterleitung, 8 bis 14 Geräte, ~105 Länder",
     "windscribe": "Windscribe: keine automatische Weiterleitung, unbegrenzt viele Geräte, ~70 Länder",
     "fastestvpn": "FastestVPN: KEINE Portweiterleitung, 10 Geräte, ~50 Länder",
     "vpn unlimited": "VPN Unlimited (KeepSolid): Zertifikate von Hand zu installieren (Handbuch 4.12)"
    }
   },
   "VPN_USER": {
    "label": "VPN-Benutzername"
   },
   "VPN_PASSWORD": {
    "label": "VPN-Passwort"
   },
   "JELLYFIN_PROFILES": {
    "label": "Gemeinsame Jellyfin-Profile ohne Passwort",
    "aide": "Anklickbare Karten auf dem Startbildschirm von Jellyfin, ohne Passwort. Durch Leerzeichen getrennt. Leer = keine."
   },
   "FAMILLE_MEMBRES": {
    "label": "Bei der Installation vorbereitete Profile (Jellyfin und Navidrome)"
   },
   "SOURDS_MALENTENDANTS": {
    "label": "Modus für Gehörlose und Schwerhörige"
   },
   "SOURDS_PROFILS_JELLYFIN": {
    "label": "Jellyfin-Profile mit dauerhaften Untertiteln"
   },
   "OPENSUBTITLES_USER": {
    "label": "OpenSubtitles-Konto (freiwillig)"
   },
   "OPENSUBTITLES_PASSWORD": {
    "label": "OpenSubtitles-Passwort"
   },
   "WEATHER_CITY": {
    "label": "Stadt für das Wetter (Startseite)",
    "aide": "Leer = kein Wetter."
   },
   "HOMER_LOGO": {
    "label": "Logo der Startseite",
    "aide": "Das Logo oben links auf der Startseite. Das Symbol im Tab und der App bleibt das feste Logo.",
    "choix": {
     "anime": "🏴‍☠️ Flagge im Wind: Sie weht sanft (empfohlen)",
     "fixe": "Festes Logo: die Kassette und die gekreuzten Knochen",
     "anime-svg": "Flagge im Wind, hochauflösend: schärfer in Großformat, aber schwerer (auf einem alten PC oder Fernseher vermeiden)"
    }
   },
   "PLEX": {
    "label": "Plex, zusätzlich zu Jellyfin oder an seiner Stelle",
    "aide": "Jellyfin wird empfohlen: kostenlos, ohne Konto, schon eingerichtet, mit gepflegten, kostenlosen Apps für Fernseher, Handy und Tablet. Plex, für eine Familie, die es schon kennt, braucht ein plex.tv-Konto, und ein Teil ist kostenpflichtig (Plex Pass). Jellyfin bleibt immer hinter den Kulissen. Erster Besuch in Plex: den Server mit dem eigenen Konto beanspruchen.",
    "choix": {
     "non": "Nur Jellyfin (empfohlen)",
     "complement": "Beide: Plex zusätzlich zu Jellyfin",
     "remplace": "Plex im Rampenlicht: statt Jellyfin auf der Startseite"
    }
   },
   "AIRSONIC": {
    "label": "Airsonic-Advanced, zusätzlich zu Navidrome oder an seiner Stelle",
    "aide": "Navidrome wird empfohlen: leicht, modern, schon eingerichtet. Airsonic-Advanced bietet zusätzlich Podcasts, ist aber schwerer (~400 MB) und entwickelt sich langsam. Navidrome bleibt immer hinter den Kulissen.",
    "choix": {
     "non": "Nur Navidrome (empfohlen)",
     "complement": "Beide: Airsonic-Advanced zusätzlich zu Navidrome",
     "remplace": "Airsonic im Rampenlicht: statt Navidrome auf der Startseite"
    }
   },
   "ALERTES_NTFY": {
    "label": "Warnungen auf die Handys (App ntfy)"
   },
   "CAPITAINE_EMAIL": {
    "label": "E-Mail des Kapitäns (freiwillig)",
    "aide": "Für den Link „Passwort vergessen?“ und um Bücher an E-Reader zu senden. Das Schiff schreibt über dieses Postfach: Die meisten Anbieter funktionieren (Gmail, Yahoo, iCloud, GMX…), außer Outlook und Proton.",
    "si_vide": "⚠️ Ohne E-Mail: „Passwort vergessen?“ nur über die Handys, und kein Senden von Büchern an E-Reader (Kindle, PocketBook) aus dem Deck."
   },
   "SMTP_SERVEUR": {
    "label": "Server für ausgehende Mails (SMTP)",
    "aide": "Leer = anhand der Adresse gefunden (große Anbieter). Nur für einen anderen Anbieter: sein SMTP-Server, Port 465 = SSL, sonst STARTTLS."
   },
   "SMTP_COMPTE": {
    "label": "Konto des Mailservers",
    "aide": "Leer = die Adresse des Kapitäns (der übliche Fall). Die E-Mails gehen von diesem Konto an den Kapitän."
   },
   "SMTP_MOT_DE_PASSE": {
    "label": "Passwort des Postfachs, zum Senden",
    "aide": "Gmail, Yahoo, iCloud: ein „App-Passwort“, nicht das übliche (Gmail: myaccount.google.com/apppasswords). GMX, WEB.DE: zuerst den POP3/IMAP-Zugriff erlauben. Bei jeder Änderung geht eine Test-Mail raus. Wird nie wieder angezeigt."
   },
   "AUTO_DOWNLOAD": {
    "label": "Automatische Downloads",
    "aide": "Erfolgsfilme, Alben verfolgter Künstler, Bücher verfolgter Autoren: Sie kommen, ohne dass man fragt. Nicht angekreuzt: nur, was gewünscht wird."
   },
   "BLOCKBUSTERS_ENABLED": {
    "label": "Beliebte Filme des Moments"
   },
   "BLOCKBUSTERS_MIN_VOTES": {
    "label": "Beliebte Filme: Mindestzahl an Stimmen",
    "aide": "Höher = weniger Filme, nur die größten Erfolge."
   },
   "BLOCKBUSTERS_MIN_RATING": {
    "label": "Beliebte Filme: Mindestnote (von 10)"
   },
   "LIDARR_ARTISTS": {
    "label": "Verfolgte Künstler",
    "aide": "Ein Name pro Künstler, getrennt durch „|“ (senkrechter Strich). Ihre ganze Diskografie kommt."
   },
   "BINDERY_AUTEURS": {
    "label": "Verfolgte Autoren",
    "aide": "Ein Name pro Autor, getrennt durch „|“ (senkrechter Strich). Ihre Bücher kommen von selbst, und die nächsten, sobald sie erscheinen. Ein in Bindery entfernter Autor wird nicht wieder hinzugefügt."
   },
   "PONT_LIVRES": {
    "label": "Bücher im Deck",
    "aide": "Das Deck ist die Seite, auf der die Familie schaut, hört und liest. Der Reiter Bücher des Decks: im Browser lesen, an den E-Reader senden, ein Buch wünschen. Ausgeschaltet zeigt das Deck nur Filme, Serien und Musik; die Bücher bleiben in Calibre-Web."
   },
   "PONT_MUSIQUE": {
    "label": "Musik im Deck",
    "aide": "Der Reiter Musik des Decks: Alben, Künstler, Radios und die Karten von Navidrome und Lidarr. Ausgeschaltet zeigt das Deck keine Musik mehr; sie bleibt in Navidrome."
   },
   "DEMO_MODE": {
    "label": "Kleine Auswahl freier Werke sofort (Demo, ~1,7 GB)",
    "aide": "Ein paar gemeinfreie Werke, bei der Installation abgelegt, um das Schiff sofort zu entdecken. Ausschalten entfernt sie (und nur sie). ⚖️ Außer freien Werken liefert ArrMada keine Werke: Sie allein wählen, was an Bord kommt, und ein geschütztes Werk ohne Zustimmung der Rechteinhaber herunterzuladen, ist verboten, auch mit VPN."
   },
   "CATALOGUE_LIBRE": {
    "label": "Urheberrechtsfreie Werke, nach und nach hinzugefügt",
    "aide": "Gemeinfreie Filme (Katalog WikiFlix), Musik unter Creative Commons und Klassiker der Literatur, nach und nach hinzugefügt, die bekanntesten zuerst. 100 % legal, ohne Konto, ohne VPN."
   },
   "TELECHARGEMENTS": {
    "label": "Downloads geschützter Werke (Torrents, VPN erforderlich)",
    "aide": "Gewünschte Filme, Serien, Musik und Bücher kommen per Torrent, immer über ein kostenpflichtiges VPN (ein Dienst, der die Adresse des Hauses verbirgt). Nicht angekreuzt: nur Ihre eigenen Dateien, das NAS und freie Werke (Download-Apps entfernt, ihre Daten bleiben). ⚖️ Ein geschütztes Werk ohne Zustimmung der Rechteinhaber herunterzuladen, ist verboten: Sie allein sind für Ihre Wünsche verantwortlich."
   },
   "LIGHT_MODE": {
    "label": "Version des Servers: vollständig oder leicht",
    "aide": "Vollständig: ein Passwort für alles, das Deck, YouTube ohne Werbung und Überwachung der Apps. Leicht: für einen alten PC (etwa 1 GB weniger Arbeitsspeicher), aber ein Passwort pro App, kein Deck und kein YouTube ohne Werbung.",
    "choix": {
     "auto": "Automatisch: leicht unter 5,5 GB Arbeitsspeicher, sonst vollständig (empfohlen)",
     "false": "Vollständig (8 GB empfohlen)",
     "true": "Leicht (alter PC, 4 GB)"
    }
   },
   "TAILSCALE_ENABLED": {
    "label": "Fernzugriff (Tailscale)",
    "aide": "Die Seiten des Servers außer Haus öffnen, von den Geräten Ihres Tailscale-Kontos aus (kostenlose App auf jedem Gerät), ohne etwas am Router zu öffnen."
   },
   "TAILSCALE_AUTHKEY": {
    "label": "Tailscale-Schlüssel",
    "aide": "Dauerhafter Schlüssel empfohlen (er beginnt mit tskey-client-): Handbuch des Kapitäns, 3.7. Wird nie wieder angezeigt."
   },
   "ADRESSAGE_IP": {
    "label": "Adresse des Servers",
    "aide": "Fest: Fernseher und Handys finden den Server immer wieder. Andere Möglichkeit: seine Adresse im Router reservieren (Handbuch des Kapitäns, 3.5).",
    "choix": {
     "dhcp": "Vom Router vergeben (DHCP): kann sich nach einem Stromausfall ändern",
     "fixe": "Fest: immer dieselbe (empfohlen)"
    }
   },
   "IP_FIXE": {
    "label": "Feste Adresse des Servers",
    "aide": "Leer: die oben angezeigte empfohlene Adresse. Eine schon von einem anderen Gerät belegte Adresse wird abgelehnt."
   },
   "AVERT_IP_VU": {
    "label": "Warnung zur Adresse vom Router: gelesen",
    "aide": "Angekreuzt (Schaltfläche „Verstanden“ der Warnung): Sie wird nicht mehr angezeigt. Nicht angekreuzt: Sie erscheint wieder."
   }
  }
 },
 "es": {
  "ui": {
   " (conseillée)": " (recomendado)",
   " (exemple : ": " (ejemplo: ",
   " (⚠️ elle vient de « {machine} » : à réserver à ce serveur réinstallé)": " (⚠️ viene de «{machine}»: solo para ese mismo servidor, reinstalado)",
   " Non repris (propres à l'autre installation) : ": " No recuperados (propios de la otra instalación): ",
   "<b>⚠️ Vous activez les téléchargements par torrents.<\/b>\n    <ul class=\"liste\"><li>Il vous faut <b>votre propre abonnement VPN<\/b> (étape suivante) : ArrMada n'en fournit pas, et ne lance aucun torrent sans lui.<\/li>\n    <li>Un VPN cache votre adresse ; il ne rend pas légal ce qui ne l'est pas. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France et dans la plupart des pays.<\/li>\n    <li>ArrMada est un outil d'organisation et de lecture : il ne contient, n'héberge ni ne propose aucune œuvre, ni aucun lien vers des œuvres, et n'ajoute rien à ce que permettent déjà un client torrent et un VPN du commerce. Ses auteurs ne voient pas, ne choisissent pas et ne contrôlent pas ce que vous téléchargez : ce choix, et ses conséquences, sont entièrement les vôtres.<\/li><\/ul>": "<b>⚠️ Está activando las descargas por torrent.<\/b>\n    <ul class=\"liste\"><li>Necesita <b>su propia suscripción a una VPN<\/b> (siguiente paso): ArrMada no la proporciona y no inicia ningún torrent sin ella.<\/li>\n    <li>Una VPN oculta su dirección; no vuelve legal lo que no lo es. Descargar o compartir una obra protegida sin el permiso de sus titulares es ilegal en España y en la mayoría de los países.<\/li>\n    <li>ArrMada es una herramienta para ordenar y reproducir: no contiene, no aloja ni ofrece ninguna obra ni ningún enlace a una obra, y no permite nada que un cliente de torrent corriente y una VPN comercial no permitan ya. Sus autores no ven, no eligen ni controlan lo que usted descarga: esa elección, y sus consecuencias, son solo suyas.<\/li><\/ul>",
   "<b>📍 La box prête son adresse au serveur : elle peut changer<\/b>\n    <ul class=\"liste\"><li>Aujourd'hui, la box prête au serveur l'adresse <b>{ip}<\/b> (attribution automatique, « DHCP »). Après une coupure de courant ou un changement de box, elle peut lui en donner une autre.<\/li>\n    <li>Or le navire sert aussi d'<b>annuaire (DNS)<\/b> à la maison : avec une autre adresse, les adresses des services, l'annuaire réglé dans la box et les applis des téléviseurs ne le trouvent plus.<\/li>\n    <li><b>Conseillé : une adresse fixe, dès maintenant<\/b>, avant de régler la box et les appareils. Proposée : <b>{c}<\/b> (même réseau que la box, en haut de la plage, là où les box ne distribuent presque jamais d'adresse ; libre à l'instant). Vous pouvez en taper une autre.<\/li>\n    <li>Autre solution : garder le DHCP et <b>réserver l'adresse dans la box<\/b> (« bail statique », manuel du capitaine, 3.5).<\/li><\/ul>": "<b>📍 El router le presta su dirección al servidor: puede cambiar<\/b>\n    <ul class=\"liste\"><li>Hoy el router le presta al servidor la dirección <b>{ip}<\/b> (asignación automática, «DHCP»). Tras un corte de luz o con un router nuevo, puede darle otra.<\/li>\n    <li>Pero el barco es también la <b>guía (DNS)<\/b> de la casa: con otra dirección, las direcciones de los servicios, la guía configurada en el router y las apps de la tele ya no lo encuentran.<\/li>\n    <li><b>Recomendado: una dirección fija, ahora mismo<\/b>, antes de configurar el router y los aparatos. Propuesta: <b>{c}<\/b> (misma red que el router, al final del rango, donde los routers casi nunca reparten direcciones; libre ahora mismo). Puede escribir otra.<\/li>\n    <li>Otra opción: mantener el DHCP y <b>reservar la dirección en el router<\/b> («asignación estática», manual del capitán, 3.5).<\/li><\/ul>",
   "<b>🧭 Les deux sources, en bref<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Œuvres libres<\/b> (conseillé) : films du domaine public, musique libre (licence Creative Commons), grands classiques de la littérature. 100 % légal et gratuit, sans compte ni VPN.<\/li>\n    <li>🏴‍☠️ <b>Téléchargements par torrents<\/b> : ce que la famille demande ou suit (films récents, séries, discographies, livres). Exige un <b>abonnement VPN payant, non fourni<\/b> par ArrMada : à prendre vous-même chez un fournisseur (quelques euros par mois).<\/li><\/ul>\n    Dans les deux cas, vos propres fichiers (disques durs, disque réseau « NAS ») sont rangés et lus de la même façon.": "<b>🧭 Las dos fuentes, en resumen<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Obras libres<\/b> (recomendado): películas de dominio público, música Creative Commons, grandes clásicos de la literatura. 100 % legal y gratis, sin cuenta y sin VPN.<\/li>\n    <li>🏴‍☠️ <b>Descargas por torrent<\/b>: lo que la familia pide o sigue (películas recientes, series, discografías, libros). Requiere una <b>suscripción de pago a una VPN, que ArrMada no proporciona<\/b>: contrátela usted mismo con un proveedor (unos pocos euros al mes).<\/li><\/ul>\n    En ambos casos, sus propios archivos (discos duros, disco de red «NAS») se ordenan y se reproducen igual.",
   "<h2>Bienvenue à bord, capitaine !<\/h2>\n      <p class=\"sous\">Ce serveur deviendra <b>{nom}<\/b> : films, séries, musique, livres et YouTube sans pub pour toute la maison, rangés et mis à jour tout seuls.<\/p>\n      <p>Quelques réponses à donner, deux minutes environ ; ensuite, l'installation se fait toute seule en 15 à 20 minutes. Gardez sous la main :<\/p>\n      <ul class=\"liste\"><li>les <b>identifiants de votre VPN<\/b>, seulement si vous voulez des téléchargements par torrents ;<\/li>\n      <li>les prénoms de la famille, si vous voulez un compte par personne (facultatif) ;<\/li>\n      <li>votre adresse e-mail, pour le lien « Mot de passe oublié ? » (facultatif).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 Le capitaine, c'est vous : la personne qui administre le serveur. Son <b>mot de passe<\/b> (identifiant « admin ») est inventé par le navire : solide et facile à retenir, par exemple <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Il s'affiche à la fin de l'installation, sur l'écran du serveur (ou dans la fenêtre où l'installation a été lancée) : notez-le en lieu sûr.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Avant de lever l'ancre.<\/b> ArrMada ne fournit aucun film, aucune musique ni aucun livre : il range et lit ce que vous lui demandez. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France (et dans la plupart des pays), VPN ou pas. Vous seul décidez de ce qui entre à bord, et en êtes responsable.": "<h2>¡Bienvenido a bordo, capitán!<\/h2>\n      <p class=\"sous\">Este servidor se convertirá en el <b>{nom}<\/b>: películas, series, música, libros y YouTube sin anuncios para toda la casa, ordenados y actualizados solos.<\/p>\n      <p>Unas pocas respuestas, unos dos minutos; después, la instalación sigue sola de 15 a 20 minutos. Tenga a mano:<\/p>\n      <ul class=\"liste\"><li>sus <b>credenciales de la VPN<\/b>, solo si quiere descargas por torrent;<\/li>\n      <li>los nombres de la familia, si quiere una cuenta por persona (opcional);<\/li>\n      <li>su dirección de correo, para el enlace «¿Olvidó su contraseña?» (opcional).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 El capitán es usted: la persona que administra el servidor. Su <b>contraseña<\/b> (usuario «admin») la inventa el propio barco: segura y fácil de recordar, por ejemplo <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Aparece al final de la instalación, en la pantalla del servidor (o en la ventana donde se lanzó la instalación): anótela en un lugar seguro.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Antes de levar anclas.<\/b> ArrMada no proporciona películas, ni música, ni libros: ordena y reproduce lo que usted le pide. Descargar o compartir una obra protegida sin el permiso de sus titulares es ilegal en España (y en la mayoría de los países), con o sin VPN. Solo usted decide lo que sube a bordo, y es responsable de ello.",
   "Lecture hors de la maison et options avancées payantes (Plex Pass)": "Reproducción fuera de casa y opciones avanzadas de pago (Plex Pass)",
   "Airsonic en plus": "Airsonic además",
   "Airsonic à la place": "Airsonic en su lugar",
   "Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: escanee este código QR con la cámara, la app ntfy se suscribe sola.",
   "Applis soignées et gratuites : télé, téléphone, tablette": "Apps gratuitas y cuidadas: tele, móvil, tableta",
   "ArrMada — premier lancement": "ArrMada — primer arranque",
   "Arrêter la musique": "Parar la música",
   "Aucun compte pour l'instant : en ajouter un ci-dessus.": "Todavía no hay cuentas: añada una arriba.",
   "Avatar": "Avatar",
   "C'est parti →": "¡Vamos! →",
   "Cette page s'arrête d'elle-même à la fin de l'assistant. Tout se modifie ensuite sur la page <b>Réglages<\/b>.": "Esta página se cierra sola al final del asistente. Después, todo se puede cambiar en la página <b>Ajustes<\/b>.",
   "Chargement…": "Cargando…",
   "Cliquer pour copier": "Haga clic para copiar",
   "Cochez au moins un compte : celui de la personne sourde ou malentendante.": "Marque al menos una cuenta: la de la persona sorda o con problemas de audición.",
   "Cochez la case pour continuer.": "Marque la casilla para continuar.",
   "Compte plex.tv obligatoire": "Cuenta plex.tv obligatoria",
   "Continuer": "Continuar",
   "Couper le son": "Silenciar",
   "Depuis %s min.": "Desde hace %s min.",
   "Deux façons d'y entrer, à garder ensemble ou séparément :": "Dos accesos, para mantener juntos o por separado:",
   "🎲 = un dessin tiré au hasard. Une photo se met plus tard (page Réglages ou Le Pont, la page où l'on regarde et écoute). {sans} : pas d'avatar, l'appli ne le permet pas.": "🎲 = un dibujo elegido al azar. Una foto se pone más tarde (página Ajustes o La Cubierta, la página donde se ve y se escucha). {sans}: sin avatar, la aplicación no lo permite.",
   "Désactivé :": "Desactivado:",
   "Ensuite : indiquer l'adresse du serveur dans la box (ou sur chaque appareil), pour que la maison trouve les services par leur nom (« manuel du capitaine », chapitre 2), et donner à la famille son manuel, en ligne depuis l'accueil.": "Después: indicar la dirección del servidor en el router (o en cada aparato), para que la casa encuentre los servicios por su nombre («manual del capitán», capítulo 2), y dar a la familia su manual, en línea desde el inicio.",
   "Envoi…": "Enviando…",
   "Films à succès": "Películas de éxito",
   "Films à succès ajoutés tout seuls": "Películas de éxito que llegan solas",
   "Format non valable": "Formato no válido",
   "Il manque le @ de l'adresse e-mail": "A la dirección de correo le falta la @",
   "Étape %s sur %s": "Paso %s de %s",
   "Ce que ça change": "Qué cambia",
   "Gardez au moins l'un des deux : sinon, seul le capitaine pourrait regarder des films.": "Mantenga al menos uno de los dos: si no, solo el capitán podría ver películas.",
   "J'ai compris : garder l'adresse prêtée par la box et ne plus afficher cet avertissement (ni ici, ni sur la page Réglages).": "Entendido: mantener la dirección prestada por el router y no volver a mostrar este aviso (ni aquí ni en la página Ajustes).",
   "J'ai compris : je n'utilise ArrMada que pour des contenus que j'ai le droit de télécharger et de copier.": "Entendido: solo uso ArrMada para contenidos que tengo derecho a descargar y copiar.",
   "J'ai mon propre abonnement VPN, et j'assume seul ce que je télécharge.": "Tengo mi propia suscripción a una VPN y soy el único responsable de lo que descargo.",
   "Jellyfin seul": "Solo Jellyfin",
   "L'accueil répond. L'installation termine ses derniers réglages et ses essais (quelques minutes encore), puis affiche le <b>mot de passe du capitaine<\/b> et le résumé dans sa fenêtre, sur le serveur.": "El inicio responde. La instalación termina sus últimos ajustes y pruebas (unos minutos más) y luego muestra la <b>contraseña del capitán<\/b> y el resumen en su ventana, en el servidor.",
   "L'impact :": "La contrapartida:",
   "L'installation tourne sur le serveur (15 à 20 minutes). Chaque étape s'affiche dans la fenêtre de l'installation, sur le serveur.<br>Cette page vous prévient dès que l'accueil répond.": "La instalación se ejecuta en el servidor (de 15 a 20 minutos). Cada paso aparece en la ventana de la instalación, en el servidor.<br>Esta página le avisa en cuanto responda el inicio.",
   "L'intérêt :": "La ventaja:",
   "Le navire est à flot !": "¡El barco está a flote!",
   "Le navire se construit…": "El barco se está construyendo…",
   "Les applis de la famille :": "Las apps de la familia:",
   "Les comptes à préparer": "Cuentas que preparar",
   "Les deux": "Los dos",
   "Libre et gratuit, sans compte en ligne": "Software libre, sin cuenta en línea",
   "Léger et moderne": "Ligero y moderno",
   "Minuscules, chiffres et tirets seulement (63 au plus), sans tiret au début ni à la fin.": "Solo minúsculas, cifras y guiones (63 como máximo), sin guion al principio ni al final.",
   "Mot de passe du capitaine (identifiant « admin »)": "Contraseña del capitán (usuario «admin»)",
   "Musique de l'abordage": "Música de abordaje",
   "Navidrome seul": "Solo Navidrome",
   "Navire ": "Barco ",
   "Nom du navire": "Nombre del barco",
   "Numéro facultatif (blackpearl02, pour un deuxième navire) ; ou tout autre nom.": "Número opcional (blackpearl02, para un segundo barco); o cualquier otro nombre.",
   "Obligatoire.": "Obligatorio.",
   "Ou un fichier de réglages (bouton « Exporter les réglages » de la page Réglages de l'autre navire)": "O un archivo de ajustes (botón «Exportar los ajustes» en la página Ajustes del otro barco)",
   "Ouvrir l'accueil": "Abrir la página de inicio",
   "Paroles, découvertes et radios déjà réglées": "Letras, descubrimientos y radios ya configurados",
   "Plex en plus": "Plex además",
   "Plex à la place": "Plex en su lugar",
   "Plus gourmand (~400 Mo de mémoire)": "Más pesado (~400 MB de memoria)",
   "Podcasts, interface classique": "Pódcasts, interfaz clásica",
   "Pour qui en a déjà l'habitude ; applis sur presque toutes les télés et consoles": "Para quien ya lo conoce; apps en casi todas las teles y consolas",
   "Pour réinstaller ce même serveur, ou en installer un nouveau à partir d'un autre. Le réglage du disque réseau (NAS) et de la copie de secours hors de la maison n'est jamais repris : il est propre à chaque machine.": "Para reinstalar este mismo servidor, o instalar uno nuevo a partir de otro. El ajuste del disco de red (NAS) y de la copia de seguridad fuera de casa nunca se recupera: es propio de cada máquina.",
   "Prix de lancement : le renouvellement coûte plus cher.<br>La <b>redirection de port<\/b> permet aux autres de partager avec le serveur : les torrents vont bien plus vite.<br>D'autres fournisseurs (Surfshark, ExpressVPN…) et les pays de sortie se choisissent après l'installation, sur la page Réglages ; comparatif : manuel du capitaine, 4.12.": "Precios de lanzamiento: la renovación cuesta más.<br>La <b>redirección de puertos<\/b> permite que otros compartan con el servidor: los torrents van mucho más rápido.<br>Otros proveedores (Surfshark, ExpressVPN…) y países de salida se eligen tras la instalación, en la página Ajustes; comparativa: manual del capitán, 4.12.",
   "Profils, contrôle parental et TV en direct déjà réglés": "Perfiles, control parental y TV en directo ya configurados",
   "Prénom": "Nombre",
   "Préparation du navire": "Preparando el barco",
   "Qui voit les sous-titres": "Quién ve los subtítulos",
   "Refusé — ": "Rechazado — ",
   "Remettre tout le navire de cette sauvegarde (comptes, historique, réglages des applis, livres) ? L'installation démarre ensuite avec eux.": "¿Restaurar todo el barco desde esta copia de seguridad (cuentas, historial, ajustes de las apps, libros)? La instalación arrancará entonces con ellos.",
   "Reprendre les réglages": "Recuperar los ajustes",
   "Retirer": "Quitar",
   "Sauvegarde trouvée": "Copia de seguridad encontrada",
   "Serveur injoignable. Si l'installation a déjà démarré, ouvrez l'accueil du serveur ; sinon, rechargez la page dans une minute.": "Servidor inaccesible. Si la instalación ya ha empezado, abra el inicio del servidor; si no, recargue la página dentro de un minuto.",
   "Serveur injoignable.": "Servidor inaccesible.",
   "Choisis parmi les films au cinéma en ce moment, selon les notes et le nombre d'avis des spectateurs sur TMDb (The Movie Database, themoviedb.org) ; ils arrivent dès leur sortie en vidéo.": "Elegidas entre las películas en cines ahora mismo, según las notas y el número de opiniones de los espectadores en TMDb (The Movie Database, themoviedb.org); llegan en cuanto salen en vídeo.",
   "Tout remettre (même serveur)": "Restaurarlo todo (mismo servidor)",
   "Trop générique : choisissez un navire, ou un autre nom.": "Demasiado genérico: elija un barco u otro nombre.",
   "Un autre navire, au hasard": "Otro barco, al azar",
   "Volume": "Volumen",
   "Vérifiez, puis lancez l'installation : environ 15 à 20 minutes, sans rien toucher.": "Revise y luego inicie la instalación: unos 15 a 20 minutos, sin tocar nada.",
   "adresse": "dirección",
   "aucun réglage reconnu": "ningún ajuste reconocido",
   "aucun réglage reconnu dans ce fichier": "ningún ajuste reconocido en este archivo",
   "demande illisible": "solicitud ilegible",
   "déjà renseigné (laisser vide pour le garder)": "ya rellenado (dejar vacío para conservarlo)",
   "ex. ": "p. ej. ",
   "iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: en la app ntfy, toque «+» y pegue el nombre",
   "inchangé": "sin cambios",
   "introuvable": "no encontrado",
   "inventé par le navire, affiché à la fin sur l'écran du serveur": "inventada por el barco, mostrada al final en la pantalla del servidor",
   "mode inconnu": "modo desconocido",
   "nom de navire non valable": "nombre de barco no válido",
   "non": "no",
   "obligatoire": "obligatorio",
   "oui": "sí",
   "renommage impossible": "fallo al cambiar el nombre",
   "restauration interrompue": "restauración interrumpida",
   "réglages actuels gardés": "ajustes actuales conservados",
   "réglages introuvables dans cette sauvegarde": "ningún ajuste encontrado en esta copia de seguridad",
   "sauvegarde inconnue": "copia de seguridad desconocida",
   "sur l'accueil, Jellyfin reste en arrière-plan": "en el inicio, Jellyfin queda en segundo plano",
   "sur l'accueil, Navidrome reste en arrière-plan": "en el inicio, Navidrome queda en segundo plano",
   "valeur non permise": "valor no permitido",
   "vide": "vacío",
   "« Hissons nos couleurs » vient du film Pirates des Caraïbes, mais à bord, elle se lit autrement :\n👑 la reine emprisonnée, c'est l'Arcom ;\n⏰ quand sonne l'heure : le lancement du script ;\n🏴‍☠️ les couleurs qu'on hisse : le pavillon d'ArrMada ;\n🤝 les frères : tous les autres équipages qui naviguent sous ArrMada ;\n🕊️ la liberté et l'âme des pirates qui jamais ne mourra : le VPN, les torrents et toute la flibuste (que la loi, elle, réprouve : voir l'avertissement).": "«Hoist the Colours» viene de Piratas del Caribe, pero a bordo se lee de otra manera:\n👑 la reina prisionera es Arcom (el organismo francés contra la piratería);\n⏰ cuando suena la hora: el script arranca;\n🏴‍☠️ los colores que izamos: la bandera de ArrMada;\n🤝 los hermanos: todas las demás tripulaciones que navegan con ArrMada;\n🕊️ la libertad y el alma de los piratas que nunca morirá: la VPN, los torrents y el resto de la piratería (que la ley no ve con buenos ojos: vea el aviso).",
   "« Reprendre les réglages » : un nouveau navire, avec les réglages préremplis aux étapes suivantes.<br>« Tout remettre » : le même serveur, tel qu'il était dans la sauvegarde (comptes, historique de visionnage, réglages des applis, livres)": "«Recuperar los ajustes»: un barco nuevo, con los ajustes ya rellenados en los pasos siguientes.<br>«Restaurarlo todo»: el mismo servidor, tal como estaba en la copia (cuentas, historial, ajustes de las aplicaciones, libros)",
   "À propos de cette chanson": "Sobre esta canción",
   "Âge": "Edad",
   "Évolue lentement": "Evoluciona despacio",
   "← Retour": "← Atrás",
   "⏳ Restauration en cours (quelques minutes)…": "⏳ Restaurando (unos minutos)…",
   "♻️ Déjà un navire ? Reprendre ses réglages (facultatif)": "♻️ ¿Ya tiene un barco? Recupere sus ajustes (opcional)",
   "⚓ Le nom du navire": "⚓ El nombre del barco",
   "⚓ Lever l'ancre (lancer l'installation)": "⚓ Levar anclas (iniciar la instalación)",
   "⚓ Navire": "⚓ Barco",
   "✅ {n} réglage(s) repris : vérifiez-les aux étapes suivantes.": "✅ {n} ajuste(s) recuperado(s): revíselos en los siguientes pasos.",
   "✓ Adresse fixe déjà posée par ArrMada : <b>{ip}<\/b>.": "✓ Dirección fija ya configurada por ArrMada: <b>{ip}<\/b>.",
   "✓ copié": "✓ copiado",
   "⭐ conseillé": "⭐ recomendado",
   "＋ Ajouter quelqu'un": "＋ Añadir a alguien",
   "🎬 <b>Jellyfin<\/b> : regarder les films et les séries": "🎬 <b>Jellyfin<\/b>: ver películas y series",
   "🎵 <b>Navidrome<\/b> : écouter la musique": "🎵 <b>Navidrome<\/b>: escuchar música",
   "👆 clic = copié": "👆 clic = copiado",
   "📱 Abonner un téléphone": "📱 Suscribir un móvil",
   "🔑 Capitaine": "🔑 Capitán",
   "🔑 Première visite de Plex : se connecter à son compte plex.tv et y associer le serveur.": "🔑 Primera visita a Plex: inicie sesión con su cuenta plex.tv y reclame el servidor.",
   "🙋 <b>Seerr<\/b> : demander un film ou une série qui manque, il arrive tout seul.": "🙋 <b>Seerr<\/b>: pida una película o serie que falte, llega sola.",
   "🧑 Adulte": "🧑 Adulto",
   "🧑‍🎓 Ado": "🧑‍🎓 Adolescente",
   "🧒 Enfant": "🧒 Niño",
   " Revenez à l'étape concernée pour corriger, puis relancez.": " Vuelva al paso afectado para corregirlo y luego relance.",
   "Toujours pas de réponse après 4 heures : regardez la fenêtre de l'installation, sur le serveur.": "Sigue sin respuesta tras 4 horas: mire la ventana de la instalación, en el servidor.",
   "🎧 Grand ado": "🎧 Adolescente mayor",
   "🧸 Tout-petit": "🧸 Pequeño",
   "moins de %s ans": "menos de %s años",
   "%s à %s ans": "de %s a %s años",
   "%s ans et plus": "%s años o más",
   "Paliers selon la signalétique du pays": "Niveles según la calificación por edades del país",
   "%s ans": "%s años"
  },
  "etapes": {
   "adresse": {
    "titre": "La dirección del servidor",
    "sous": "Cómo encuentran el servidor los aparatos de la casa. Se puede cambiar después: página Ajustes, sección Red."
   },
   "cap": {
    "titre": "El rumbo: el idioma, y de dónde vienen las obras",
    "sous": "Primero el idioma de la tripulación. Luego, de dónde vienen las obras: las obras libres vienen marcadas, los torrents (descargas entre particulares, de igual a igual) son opcionales."
   },
   "cargaison": {
    "titre": "La carga",
    "sous": "Lo que llega solo a la bodega, y el acceso desde fuera."
   },
   "equipage": {
    "titre": "La tripulación",
    "sous": "Las cuentas de la familia, el tiempo en la página de inicio y los avisos. Todo es opcional y se puede cambiar después."
   },
   "recap": {
    "titre": "¿Listos para levar anclas?"
   },
   "vpn": {
    "titre": "La VPN para las descargas",
    "sous": "Una VPN es un servicio de pago que hace pasar las descargas por otra dirección que la de la casa. Las descargas solo salen por esta VPN, nunca por la conexión a Internet de la casa. Hace falta una suscripción con uno de estos proveedores."
   }
  },
  "comptes": {
   "@FAMILLE": {
    "nom": "Perfil compartido «famille» (familia), sin contraseña",
    "interet": "un clic en «famille» y listo, ninguna contraseña que recordar. Ideal para la tele del salón y para pedir una película en Seerr.",
    "impact": "todos comparten el mismo «Seguir viendo», los mismos favoritos y el mismo historial; y este perfil ve todo el catálogo (sin control parental).",
    "sans": "solo las cuentas personales y el capitán pueden ver películas."
   },
   "@PERSO": {
    "nom": "Una cuenta por persona",
    "interet": "cada uno encuentra su propio «Seguir viendo» y sus favoritos en Jellyfin, su música y sus listas en Navidrome. Control parental adaptado para adolescentes y niños.",
    "impact": "en Jellyfin, las cuentas están preparadas pero desactivadas: los padres activan cada una cuando quieren, con contraseña y control parental (manual del capitán, 4.8). En Navidrome funcionan enseguida (usuario y contraseña: el nombre en minúsculas).",
    "sans": "la música (Navidrome) solo tiene la cuenta del capitán."
   }
  },
  "aide": {
   "ALERTES_NTFY": "Un nombre secreto, sorteado para usted: los avisos del servidor (avería, disco casi lleno…) llegan a los móviles suscritos a este nombre, con la app gratuita ntfy. Vacío = sin avisos.",
   "FAMILLE_MEMBRES": "Un nombre por persona (es su usuario: sin acentos ni espacios) y su edad, para proponer el control parental adecuado. Sustituya «Perfil1», «Perfil2»… por los nombres reales. Todo se puede cambiar después en la página Ajustes, botón 👥 Gestionar la tripulación.",
   "OPENSUBTITLES_USER": "Opcional: una cuenta gratuita en opensubtitles.com (no .org) da muchos más subtítulos SDH (20 al día). Sin cuenta, se usan otras fuentes gratuitas.",
   "SOURDS_MALENTENDANTS": "Para un miembro de la familia sordo o con problemas de audición: para cada película y cada episodio se busca solo un subtítulo en el idioma de la tripulación (ver primer paso), preferiblemente «SDH» (los diálogos, pero también los ruidos, la música y quién habla), y Jellyfin lo muestra por defecto, incluso con audio en el mismo idioma. Añade una app (Bazarr, que busca los subtítulos; ~200 MB de memoria).",
   "SOURDS_PROFILS_JELLYFIN": "Las cuentas que siempre ven los subtítulos. Las demás no los tienen de entrada (tecla CC). Se puede cambiar después cuenta por cuenta: página Ajustes, 👥 Gestionar la tripulación.",
   "VPN_PASSWORD": "La contraseña de ese usuario. Se queda en el servidor, legible solo por el capitán.",
   "VPN_PROVIDER": "La cuenta se contrata en la web del proveedor: para el siguiente paso solo hacen falta el usuario y la contraseña.",
   "VPN_USER": "A menudo distinto del correo de la cuenta. PIA: p1234567; Proton: usuario «OpenVPN / IKEv2» en account.proton.me; NordVPN, Surfshark: «credenciales de servicio» en el área de cliente."
  },
  "vpn": {
   "private internet access": {
    "det": [
     "≈ 2 €/mes, el más barato",
     "redirección de puertos automática",
     "aparatos ilimitados",
     "sin registros (auditado), empresa estadounidense"
    ]
   },
   "protonvpn": {
    "nom": "Proton VPN (plan Plus)",
    "det": [
     "≈ 3,50 €/mes",
     "redirección de puertos automática",
     "10 aparatos",
     "la mejor protección: empresa suiza, sin registros (auditado), apps de código abierto"
    ]
   },
   "privatevpn": {
    "det": [
     "≈ 2 €/mes",
     "redirección de puertos automática",
     "10 aparatos",
     "pequeña empresa sueca, sin registros según el proveedor (no auditado)"
    ]
   },
   "nordvpn": {
    "det": [
     "≈ 3,50 €/mes",
     "sin redirección de puertos: torrents más lentos",
     "10 aparatos",
     "sin registros (auditado), con sede en Panamá"
    ]
   }
  },
  "films": {
   "non": [
    "Sin películas automáticas",
    "Solo llegan las películas pedidas en Seerr."
   ],
   "gros": [
    "Los grandes éxitos",
    "Pocas películas, solo las imprescindibles."
   ],
   "succes": [
    "Los éxitos (recomendado)",
    "Películas populares y bien valoradas."
   ],
   "large": [
    "Amplio, bodrios incluidos",
    "Todo lo que está en cartelera, incluso lo mal valorado. Muchas películas (disco de 1 TB o más); los bodrios que nadie ha visto se van solos a las 3 semanas."
   ],
   "perso": [
    "Mantener mis ajustes actuales",
    "Configurados a mano en la página Ajustes."
   ]
  },
  "schema": {
   "LANGUE": {
    "label": "Idioma de películas, series y aplicaciones",
    "aide": "El idioma de las películas, series, subtítulos y apps, y de la selección inicial. Cada idioma tiene sus radios y sus canales de TV gratuitos (los del país; ninguno conocido para el Reino Unido). Autores seguidos y canales de YouTube: selección francesa o inglesa; los demás idiomas reciben la inglesa. Un cambio vale a partir de ahora: lo que ya está se queda como está.",
    "choix": {
     "fr": "Français: versión francesa, radios y canales de TV de Francia, autores en francés",
     "en": "English: versión inglesa u original, radios, canales de TV y autores en inglés",
     "de": "Deutsch: doblaje alemán (si no, original con subtítulos), radios y canales de TV alemanes",
     "es": "Español: doblaje en español (si no, original con subtítulos), radios y canales de TV españoles",
     "it": "Italiano: doblaje italiano (si no, original con subtítulos), radios y canales de TV italianos",
     "pt-BR": "Português (Brasil): doblaje brasileño (si no, original con subtítulos), radios y canales de TV brasileños"
    }
   },
   "VPN_PROVIDER": {
    "label": "Proveedor de VPN",
    "aide": "La VPN es un servicio de pago que oculta la dirección de la casa: las descargas pasan por ella, nunca directamente. La cuenta se contrata con el proveedor. La «redirección de puertos» acelera las descargas y ayuda a compartir. Cambiar corta las descargas un minuto.",
    "choix": {
     "private internet access": "⭐ Private Internet Access: redirección de puertos, aparatos ilimitados, ~90 países (recomendado)",
     "protonvpn": "⭐ Proton VPN: redirección de puertos (plan Plus), empresa suiza y auditada, 10 aparatos, ~120 países",
     "privatevpn": "PrivateVPN: redirección de puertos, 10 aparatos, ~60 países",
     "surfshark": "Surfshark: SIN redirección de puertos, aparatos ilimitados, ~100 países",
     "nordvpn": "NordVPN: SIN redirección de puertos, 10 aparatos, ~120 países",
     "expressvpn": "ExpressVPN: SIN redirección de puertos, de 8 a 14 aparatos, ~105 países",
     "windscribe": "Windscribe: sin redirección automática, aparatos ilimitados, ~70 países",
     "fastestvpn": "FastestVPN: SIN redirección de puertos, 10 aparatos, ~50 países",
     "vpn unlimited": "VPN Unlimited (KeepSolid): certificados que instalar a mano (manual 4.12)"
    }
   },
   "VPN_USER": {
    "label": "Usuario de la VPN"
   },
   "VPN_PASSWORD": {
    "label": "Contraseña de la VPN"
   },
   "JELLYFIN_PROFILES": {
    "label": "Perfiles compartidos de Jellyfin sin contraseña",
    "aide": "Tarjetas en la pantalla de inicio de Jellyfin, sin contraseña. Separadas por espacios. Vacío = ninguno."
   },
   "FAMILLE_MEMBRES": {
    "label": "Perfiles preparados en la instalación (Jellyfin y Navidrome)"
   },
   "SOURDS_MALENTENDANTS": {
    "label": "Modo para personas sordas o con problemas de audición"
   },
   "SOURDS_PROFILS_JELLYFIN": {
    "label": "Perfiles de Jellyfin con subtítulos permanentes"
   },
   "OPENSUBTITLES_USER": {
    "label": "Cuenta de OpenSubtitles (opcional)"
   },
   "OPENSUBTITLES_PASSWORD": {
    "label": "Contraseña de OpenSubtitles"
   },
   "WEATHER_CITY": {
    "label": "Ciudad para el tiempo (página de inicio)",
    "aide": "Vacío = sin previsión del tiempo."
   },
   "HOMER_LOGO": {
    "label": "Logo de la página de inicio",
    "aide": "El logo arriba a la izquierda de la página de inicio. El icono de la pestaña y de la app sigue siendo el logo fijo.",
    "choix": {
     "anime": "🏴‍☠️ Bandera al viento: ondea suavemente (recomendado)",
     "fixe": "Logo fijo: la casete y las tibias cruzadas",
     "anime-svg": "Bandera al viento, alta definición: más nítida en grande, pero más pesada (evitar en un PC o una tele antiguos)"
    }
   },
   "PLEX": {
    "label": "Plex, además de Jellyfin o en su lugar",
    "aide": "Se recomienda Jellyfin: gratuito, sin cuenta, ya configurado, con apps gratuitas y cuidadas para tele, móvil y tableta. Plex, para una familia que ya lo conoce, exige una cuenta plex.tv y en parte es de pago (Plex Pass). Jellyfin sigue siempre entre bastidores. Primera visita a Plex: reclamar el servidor con su cuenta.",
    "choix": {
     "non": "Solo Jellyfin (recomendado)",
     "complement": "Los dos: Plex además de Jellyfin",
     "remplace": "Plex en primer plano: en lugar de Jellyfin en la página de inicio"
    }
   },
   "AIRSONIC": {
    "label": "Airsonic-Advanced, además de Navidrome o en su lugar",
    "aide": "Se recomienda Navidrome: ligero, moderno, ya configurado. Airsonic-Advanced añade los pódcasts, pero es más pesado (~400 MB) y evoluciona despacio. Navidrome sigue siempre entre bastidores.",
    "choix": {
     "non": "Solo Navidrome (recomendado)",
     "complement": "Los dos: Airsonic-Advanced además de Navidrome",
     "remplace": "Airsonic en primer plano: en lugar de Navidrome en la página de inicio"
    }
   },
   "ALERTES_NTFY": {
    "label": "Avisos en los móviles (app ntfy)"
   },
   "CAPITAINE_EMAIL": {
    "label": "Correo del capitán (opcional)",
    "aide": "Para el enlace «¿Ha olvidado la contraseña?» y para enviar libros a los lectores electrónicos. El barco escribe a través de este buzón: funcionan la mayoría de los proveedores (Gmail, Yahoo, iCloud, GMX…), salvo Outlook y Proton.",
    "si_vide": "⚠️ Sin correo: «¿Ha olvidado la contraseña?» solo a través de los móviles, y sin envío de libros a los lectores electrónicos (Kindle, PocketBook) desde La Cubierta."
   },
   "SMTP_SERVEUR": {
    "label": "Servidor de correo saliente (SMTP)",
    "aide": "Vacío = se deduce de la dirección (grandes proveedores). Solo para otro proveedor: su servidor SMTP, puerto 465 = SSL, si no, STARTTLS."
   },
   "SMTP_COMPTE": {
    "label": "Cuenta del servidor de correo",
    "aide": "Vacío = la dirección del capitán (el caso habitual). Los correos salen de esta cuenta hacia el capitán."
   },
   "SMTP_MOT_DE_PASSE": {
    "label": "Contraseña del buzón, para enviar",
    "aide": "Gmail, Yahoo, iCloud: una «contraseña de aplicación», no la habitual (Gmail: myaccount.google.com/apppasswords). GMX, WEB.DE: primero permitir el acceso POP3/IMAP. Con cada cambio sale un correo de prueba. No se vuelve a mostrar."
   },
   "AUTO_DOWNLOAD": {
    "label": "Descargas automáticas",
    "aide": "Películas de éxito, álbumes de los artistas seguidos, libros de los autores seguidos: llegan sin pedirlos. Sin marcar: solo lo que se pide."
   },
   "BLOCKBUSTERS_ENABLED": {
    "label": "Películas populares del momento"
   },
   "BLOCKBUSTERS_MIN_VOTES": {
    "label": "Películas populares: número mínimo de votos",
    "aide": "Más alto = menos películas, solo los grandes éxitos."
   },
   "BLOCKBUSTERS_MIN_RATING": {
    "label": "Películas populares: nota mínima (sobre 10)"
   },
   "LIDARR_ARTISTS": {
    "label": "Artistas seguidos",
    "aide": "Un nombre por artista, separados por «|» (barra vertical). Llega toda su discografía."
   },
   "BINDERY_AUTEURS": {
    "label": "Autores seguidos",
    "aide": "Un nombre por autor, separados por «|» (barra vertical). Sus libros llegan solos, y los siguientes en cuanto salen. Un autor quitado en Bindery no se vuelve a añadir."
   },
   "PONT_LIVRES": {
    "label": "Libros en La Cubierta",
    "aide": "La Cubierta es la página donde la familia ve, escucha y lee. La pestaña Libros de La Cubierta: leer en el navegador, enviar al lector electrónico, pedir un libro. Desactivada, La Cubierta solo muestra películas, series y música; los libros siguen en Calibre-Web."
   },
   "PONT_MUSIQUE": {
    "label": "Música en La Cubierta",
    "aide": "La pestaña Música de La Cubierta: álbumes, artistas, radios y las tarjetas de Navidrome y Lidarr. Desactivada, La Cubierta ya no muestra música; sigue en Navidrome."
   },
   "DEMO_MODE": {
    "label": "Pequeña selección de obras libres enseguida (demo, ~1,7 GB)",
    "aide": "Unas cuantas obras de dominio público, dejadas en la instalación para descubrir el barco enseguida. Desactivarla las borra (a ellas solas). ⚖️ Aparte de las obras libres, ArrMada no proporciona ninguna obra: solo usted elige lo que sube a bordo, y descargar una obra protegida sin el permiso de sus titulares es ilegal, incluso con VPN."
   },
   "CATALOGUE_LIBRE": {
    "label": "Obras libres de derechos, añadidas poco a poco",
    "aide": "Películas de dominio público (catálogo WikiFlix), música Creative Commons y clásicos de la literatura, añadidos poco a poco, los más conocidos primero. 100 % legal, sin cuenta, sin VPN."
   },
   "TELECHARGEMENTS": {
    "label": "Descargas de obras protegidas (torrents, VPN obligatoria)",
    "aide": "Las películas, series, música y libros pedidos llegan por torrent, siempre a través de una VPN de pago (un servicio que oculta la dirección de la casa). Sin marcar: solo sus propios archivos, el NAS y las obras libres (apps de descarga quitadas, sus datos se conservan). ⚖️ Descargar una obra protegida sin el permiso de sus titulares es ilegal: usted es el único responsable de sus peticiones."
   },
   "LIGHT_MODE": {
    "label": "Versión del servidor: completa o ligera",
    "aide": "Completa: una sola contraseña para todo, La Cubierta, YouTube sin anuncios y vigilancia de las apps. Ligera: para un PC antiguo (alrededor de 1 GB de memoria menos), pero una contraseña por app, sin La Cubierta y sin YouTube sin anuncios.",
    "choix": {
     "auto": "Automática: ligera por debajo de 5,5 GB de memoria, si no, completa (recomendado)",
     "false": "Completa (se recomiendan 8 GB)",
     "true": "Ligera (PC antiguo, 4 GB)"
    }
   },
   "TAILSCALE_ENABLED": {
    "label": "Acceso remoto (Tailscale)",
    "aide": "Abrir las páginas del servidor fuera de casa, desde los aparatos de su cuenta Tailscale (app gratuita en cada aparato), sin abrir nada en el router."
   },
   "TAILSCALE_AUTHKEY": {
    "label": "Clave de Tailscale",
    "aide": "Se recomienda una clave permanente (empieza por tskey-client-): manual del capitán, 3.7. No se vuelve a mostrar."
   },
   "ADRESSAGE_IP": {
    "label": "Dirección del servidor",
    "aide": "Fija: las teles y los móviles siempre encuentran el servidor. Otra opción: reservar su dirección en el router (manual del capitán, 3.5).",
    "choix": {
     "dhcp": "Dada por el router (DHCP): puede cambiar tras un corte de luz",
     "fixe": "Fija: siempre la misma (recomendado)"
    }
   },
   "IP_FIXE": {
    "label": "Dirección fija del servidor",
    "aide": "Vacío: la dirección recomendada que se muestra arriba. Se rechaza una dirección ya usada por otro aparato."
   },
   "AVERT_IP_VU": {
    "label": "Aviso sobre la dirección dada por el router: leído",
    "aide": "Marcado (botón «Entendido» del aviso): ya no se muestra. Sin marcar: vuelve a aparecer."
   }
  }
 },
 "it": {
  "ui": {
   " (conseillée)": " (consigliato)",
   " (exemple : ": " (esempio: ",
   " (⚠️ elle vient de « {machine} » : à réserver à ce serveur réinstallé)": " (⚠️ viene da «{machine}»: solo per quello stesso server, reinstallato)",
   " Non repris (propres à l'autre installation) : ": " Non ripresi (propri dell'altra installazione): ",
   "<b>⚠️ Vous activez les téléchargements par torrents.<\/b>\n    <ul class=\"liste\"><li>Il vous faut <b>votre propre abonnement VPN<\/b> (étape suivante) : ArrMada n'en fournit pas, et ne lance aucun torrent sans lui.<\/li>\n    <li>Un VPN cache votre adresse ; il ne rend pas légal ce qui ne l'est pas. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France et dans la plupart des pays.<\/li>\n    <li>ArrMada est un outil d'organisation et de lecture : il ne contient, n'héberge ni ne propose aucune œuvre, ni aucun lien vers des œuvres, et n'ajoute rien à ce que permettent déjà un client torrent et un VPN du commerce. Ses auteurs ne voient pas, ne choisissent pas et ne contrôlent pas ce que vous téléchargez : ce choix, et ses conséquences, sont entièrement les vôtres.<\/li><\/ul>": "<b>⚠️ Sta attivando i download via torrent.<\/b>\n    <ul class=\"liste\"><li>Serve <b>un abbonamento VPN tutto suo<\/b> (passo successivo): ArrMada non ne fornisce e non avvia nessun torrent senza.<\/li>\n    <li>Una VPN nasconde il suo indirizzo; non rende legale ciò che non lo è. Scaricare o condividere un'opera protetta senza il consenso dei titolari dei diritti è illegale in Italia e nella maggior parte dei paesi.<\/li>\n    <li>ArrMada è uno strumento per ordinare e riprodurre: non contiene, non ospita e non offre alcuna opera né alcun link a un'opera, e non permette nulla che un normale client torrent e una VPN commerciale non permettano già. I suoi autori non vedono, non scelgono e non controllano ciò che lei scarica: questa scelta, e le sue conseguenze, spettano solo a lei.<\/li><\/ul>",
   "<b>📍 La box prête son adresse au serveur : elle peut changer<\/b>\n    <ul class=\"liste\"><li>Aujourd'hui, la box prête au serveur l'adresse <b>{ip}<\/b> (attribution automatique, « DHCP »). Après une coupure de courant ou un changement de box, elle peut lui en donner une autre.<\/li>\n    <li>Or le navire sert aussi d'<b>annuaire (DNS)<\/b> à la maison : avec une autre adresse, les adresses des services, l'annuaire réglé dans la box et les applis des téléviseurs ne le trouvent plus.<\/li>\n    <li><b>Conseillé : une adresse fixe, dès maintenant<\/b>, avant de régler la box et les appareils. Proposée : <b>{c}<\/b> (même réseau que la box, en haut de la plage, là où les box ne distribuent presque jamais d'adresse ; libre à l'instant). Vous pouvez en taper une autre.<\/li>\n    <li>Autre solution : garder le DHCP et <b>réserver l'adresse dans la box<\/b> (« bail statique », manuel du capitaine, 3.5).<\/li><\/ul>": "<b>📍 Il router presta al server il suo indirizzo: può cambiare<\/b>\n    <ul class=\"liste\"><li>Oggi il router presta al server l'indirizzo <b>{ip}<\/b> (assegnazione automatica, «DHCP»). Dopo un'interruzione di corrente o con un router nuovo, può dargliene un altro.<\/li>\n    <li>Ma la nave è anche la <b>rubrica (DNS)<\/b> della casa: con un altro indirizzo, gli indirizzi dei servizi, la rubrica impostata nel router e le app della TV non la trovano più.<\/li>\n    <li><b>Consigliato: un indirizzo fisso, subito<\/b>, prima di configurare il router e i dispositivi. Proposta: <b>{c}<\/b> (stessa rete del router, in fondo all'intervallo, dove i router non assegnano quasi mai indirizzi; libero in questo momento). Può scriverne un altro.<\/li>\n    <li>Altra strada: tenere il DHCP e <b>riservare l'indirizzo nel router<\/b> («assegnazione statica», manuale del capitano, 3.5).<\/li><\/ul>",
   "<b>🧭 Les deux sources, en bref<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Œuvres libres<\/b> (conseillé) : films du domaine public, musique libre (licence Creative Commons), grands classiques de la littérature. 100 % légal et gratuit, sans compte ni VPN.<\/li>\n    <li>🏴‍☠️ <b>Téléchargements par torrents<\/b> : ce que la famille demande ou suit (films récents, séries, discographies, livres). Exige un <b>abonnement VPN payant, non fourni<\/b> par ArrMada : à prendre vous-même chez un fournisseur (quelques euros par mois).<\/li><\/ul>\n    Dans les deux cas, vos propres fichiers (disques durs, disque réseau « NAS ») sont rangés et lus de la même façon.": "<b>🧭 Le due fonti, in breve<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Opere libere<\/b> (consigliato): film di pubblico dominio, musica Creative Commons, grandi classici della letteratura. 100 % legale e gratuito, senza account e senza VPN.<\/li>\n    <li>🏴‍☠️ <b>Download via torrent<\/b>: ciò che la famiglia chiede o segue (film recenti, serie, discografie, libri). Richiede un <b>abbonamento VPN a pagamento, non fornito<\/b> da ArrMada: da sottoscrivere presso un fornitore (pochi euro al mese).<\/li><\/ul>\n    In entrambi i casi, i suoi file (dischi, disco di rete «NAS») vengono ordinati e riprodotti allo stesso modo.",
   "<h2>Bienvenue à bord, capitaine !<\/h2>\n      <p class=\"sous\">Ce serveur deviendra <b>{nom}<\/b> : films, séries, musique, livres et YouTube sans pub pour toute la maison, rangés et mis à jour tout seuls.<\/p>\n      <p>Quelques réponses à donner, deux minutes environ ; ensuite, l'installation se fait toute seule en 15 à 20 minutes. Gardez sous la main :<\/p>\n      <ul class=\"liste\"><li>les <b>identifiants de votre VPN<\/b>, seulement si vous voulez des téléchargements par torrents ;<\/li>\n      <li>les prénoms de la famille, si vous voulez un compte par personne (facultatif) ;<\/li>\n      <li>votre adresse e-mail, pour le lien « Mot de passe oublié ? » (facultatif).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 Le capitaine, c'est vous : la personne qui administre le serveur. Son <b>mot de passe<\/b> (identifiant « admin ») est inventé par le navire : solide et facile à retenir, par exemple <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Il s'affiche à la fin de l'installation, sur l'écran du serveur (ou dans la fenêtre où l'installation a été lancée) : notez-le en lieu sûr.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Avant de lever l'ancre.<\/b> ArrMada ne fournit aucun film, aucune musique ni aucun livre : il range et lit ce que vous lui demandez. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France (et dans la plupart des pays), VPN ou pas. Vous seul décidez de ce qui entre à bord, et en êtes responsable.": "<h2>Benvenuto a bordo, capitano!<\/h2>\n      <p class=\"sous\">Questo server diventerà la <b>{nom}<\/b>: film, serie, musica, libri e YouTube senza pubblicità per tutta la casa, ordinati e aggiornati da soli.<\/p>\n      <p>Poche risposte, circa due minuti; poi l'installazione prosegue da sola per 15-20 minuti. Tenga a portata di mano:<\/p>\n      <ul class=\"liste\"><li>le sue <b>credenziali VPN<\/b>, solo se vuole i download via torrent;<\/li>\n      <li>i nomi della famiglia, se vuole un account per persona (facoltativo);<\/li>\n      <li>il suo indirizzo e-mail, per il link «Password dimenticata?» (facoltativo).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 Il capitano è lei: la persona che amministra il server. La sua <b>password<\/b> (utente «admin») la inventa la nave stessa: robusta e facile da ricordare, per esempio <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Compare alla fine dell'installazione, sullo schermo del server (o nella finestra da cui è stata avviata l'installazione): la annoti in un posto sicuro.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Prima di salpare.<\/b> ArrMada non fornisce film, né musica, né libri: ordina e riproduce ciò che lei chiede. Scaricare o condividere un'opera protetta senza il consenso dei titolari dei diritti è illegale in Italia (e nella maggior parte dei paesi), con o senza VPN. Solo lei decide cosa sale a bordo, e ne è responsabile.",
   "Lecture hors de la maison et options avancées payantes (Plex Pass)": "Riproduzione fuori casa e opzioni avanzate a pagamento (Plex Pass)",
   "Airsonic en plus": "Anche Airsonic",
   "Airsonic à la place": "Airsonic al suo posto",
   "Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: inquadri questo codice QR con la fotocamera, l'app ntfy si iscrive da sola.",
   "Applis soignées et gratuites : télé, téléphone, tablette": "App gratuite e curate: TV, telefono, tablet",
   "ArrMada — premier lancement": "ArrMada — primo avvio",
   "Arrêter la musique": "Ferma la musica",
   "Aucun compte pour l'instant : en ajouter un ci-dessus.": "Ancora nessun account: ne aggiunga uno qui sopra.",
   "Avatar": "Avatar",
   "C'est parti →": "Andiamo →",
   "Cette page s'arrête d'elle-même à la fin de l'assistant. Tout se modifie ensuite sur la page <b>Réglages<\/b>.": "Questa pagina si chiude da sola alla fine della procedura guidata. Poi si può cambiare tutto nella pagina <b>Impostazioni<\/b>.",
   "Chargement…": "Caricamento…",
   "Cliquer pour copier": "Clicca per copiare",
   "Cochez au moins un compte : celui de la personne sourde ou malentendante.": "Spunti almeno un account: quello della persona sorda o con problemi di udito.",
   "Cochez la case pour continuer.": "Spunti la casella per continuare.",
   "Compte plex.tv obligatoire": "Account plex.tv obbligatorio",
   "Continuer": "Continua",
   "Couper le son": "Muto",
   "Depuis %s min.": "Da %s min.",
   "Deux façons d'y entrer, à garder ensemble ou séparément :": "Due accessi, da tenere insieme o separati:",
   "🎲 = un dessin tiré au hasard. Une photo se met plus tard (page Réglages ou Le Pont, la page où l'on regarde et écoute). {sans} : pas d'avatar, l'appli ne le permet pas.": "🎲 = un disegno estratto a caso. Una foto si mette più tardi (pagina Impostazioni o Il Ponte, la pagina dove si guarda e si ascolta). {sans}: niente avatar, l'app non lo permette.",
   "Désactivé :": "Disattivato:",
   "Ensuite : indiquer l'adresse du serveur dans la box (ou sur chaque appareil), pour que la maison trouve les services par leur nom (« manuel du capitaine », chapitre 2), et donner à la famille son manuel, en ligne depuis l'accueil.": "Poi: indicare l'indirizzo del server nel router (o su ogni dispositivo), perché la casa trovi i servizi per nome («manuale del capitano», capitolo 2), e dare alla famiglia il suo manuale, online dalla home.",
   "Envoi…": "Invio…",
   "Films à succès": "Film di successo",
   "Films à succès ajoutés tout seuls": "Film di successo che arrivano da soli",
   "Format non valable": "Formato non valido",
   "Il manque le @ de l'adresse e-mail": "All'indirizzo e-mail manca la @",
   "Étape %s sur %s": "Passo %s di %s",
   "Ce que ça change": "Cosa cambia",
   "Gardez au moins l'un des deux : sinon, seul le capitaine pourrait regarder des films.": "Tenga almeno uno dei due: altrimenti solo il capitano potrebbe guardare i film.",
   "J'ai compris : garder l'adresse prêtée par la box et ne plus afficher cet avertissement (ni ici, ni sur la page Réglages).": "Ho capito: tenere l'indirizzo prestato dal router e non mostrare più questo avviso (né qui né nella pagina Impostazioni).",
   "J'ai compris : je n'utilise ArrMada que pour des contenus que j'ai le droit de télécharger et de copier.": "Ho capito: uso ArrMada solo per contenuti che ho il diritto di scaricare e copiare.",
   "J'ai mon propre abonnement VPN, et j'assume seul ce que je télécharge.": "Ho un abbonamento VPN mio e sono l'unico responsabile di ciò che scarico.",
   "Jellyfin seul": "Solo Jellyfin",
   "L'accueil répond. L'installation termine ses derniers réglages et ses essais (quelques minutes encore), puis affiche le <b>mot de passe du capitaine<\/b> et le résumé dans sa fenêtre, sur le serveur.": "La home risponde. L'installazione completa le ultime impostazioni e le prove (ancora qualche minuto), poi mostra la <b>password del capitano<\/b> e il riepilogo nella sua finestra, sul server.",
   "L'impact :": "Il rovescio:",
   "L'installation tourne sur le serveur (15 à 20 minutes). Chaque étape s'affiche dans la fenêtre de l'installation, sur le serveur.<br>Cette page vous prévient dès que l'accueil répond.": "L'installazione gira sul server (da 15 a 20 minuti). Ogni passo compare nella finestra dell'installazione, sul server.<br>Questa pagina la avvisa appena la home risponde.",
   "L'intérêt :": "Il vantaggio:",
   "Le navire est à flot !": "La nave è a galla!",
   "Le navire se construit…": "La nave è in costruzione…",
   "Les applis de la famille :": "Le app della famiglia:",
   "Les comptes à préparer": "Account da preparare",
   "Les deux": "Entrambi",
   "Libre et gratuit, sans compte en ligne": "Software libero, nessun account online",
   "Léger et moderne": "Leggero e moderno",
   "Minuscules, chiffres et tirets seulement (63 au plus), sans tiret au début ni à la fin.": "Solo minuscole, cifre e trattini (63 al massimo), nessun trattino all'inizio o alla fine.",
   "Mot de passe du capitaine (identifiant « admin »)": "Password del capitano (utente «admin»)",
   "Musique de l'abordage": "Musica d'arrembaggio",
   "Navidrome seul": "Solo Navidrome",
   "Navire ": "Nave ",
   "Nom du navire": "Nome della nave",
   "Numéro facultatif (blackpearl02, pour un deuxième navire) ; ou tout autre nom.": "Numero facoltativo (blackpearl02, per una seconda nave); oppure qualsiasi altro nome.",
   "Obligatoire.": "Obbligatorio.",
   "Ou un fichier de réglages (bouton « Exporter les réglages » de la page Réglages de l'autre navire)": "Oppure un file di impostazioni (pulsante «Esporta le impostazioni» nella pagina Impostazioni dell'altra nave)",
   "Ouvrir l'accueil": "Apri la pagina iniziale",
   "Paroles, découvertes et radios déjà réglées": "Testi, scoperte e radio già configurati",
   "Plex en plus": "Anche Plex",
   "Plex à la place": "Plex al suo posto",
   "Plus gourmand (~400 Mo de mémoire)": "Più pesante (~400 MB di memoria)",
   "Podcasts, interface classique": "Podcast, interfaccia classica",
   "Pour qui en a déjà l'habitude ; applis sur presque toutes les télés et consoles": "Per chi lo conosce già; app su quasi tutte le TV e console",
   "Pour réinstaller ce même serveur, ou en installer un nouveau à partir d'un autre. Le réglage du disque réseau (NAS) et de la copie de secours hors de la maison n'est jamais repris : il est propre à chaque machine.": "Per reinstallare questo stesso server, o installarne uno nuovo partendo da un altro. L'impostazione del disco di rete (NAS) e della copia di sicurezza fuori casa non viene mai ripresa: è propria di ogni macchina.",
   "Prix de lancement : le renouvellement coûte plus cher.<br>La <b>redirection de port<\/b> permet aux autres de partager avec le serveur : les torrents vont bien plus vite.<br>D'autres fournisseurs (Surfshark, ExpressVPN…) et les pays de sortie se choisissent après l'installation, sur la page Réglages ; comparatif : manuel du capitaine, 4.12.": "Prezzi di lancio: il rinnovo costa di più.<br>Il <b>port forwarding<\/b> permette agli altri di condividere con il server: i torrent vanno molto più veloci.<br>Altri fornitori (Surfshark, ExpressVPN…) e paesi di uscita si scelgono dopo l'installazione, nella pagina Impostazioni; confronto: manuale del capitano, 4.12.",
   "Profils, contrôle parental et TV en direct déjà réglés": "Profili, parental control e TV in diretta già configurati",
   "Prénom": "Nome",
   "Préparation du navire": "Preparazione della nave",
   "Qui voit les sous-titres": "Chi vede i sottotitoli",
   "Refusé — ": "Rifiutato — ",
   "Remettre tout le navire de cette sauvegarde (comptes, historique, réglages des applis, livres) ? L'installation démarre ensuite avec eux.": "Ripristinare tutta la nave da questo backup (account, cronologia, impostazioni delle app, libri)? L'installazione partirà con questi.",
   "Reprendre les réglages": "Riprendi le impostazioni",
   "Retirer": "Rimuovi",
   "Sauvegarde trouvée": "Backup trovato",
   "Serveur injoignable. Si l'installation a déjà démarré, ouvrez l'accueil du serveur ; sinon, rechargez la page dans une minute.": "Server irraggiungibile. Se l'installazione è già partita, apra la home del server; altrimenti ricarichi la pagina tra un minuto.",
   "Serveur injoignable.": "Server irraggiungibile.",
   "Choisis parmi les films au cinéma en ce moment, selon les notes et le nombre d'avis des spectateurs sur TMDb (The Movie Database, themoviedb.org) ; ils arrivent dès leur sortie en vidéo.": "Scelti tra i film al cinema in questo momento, secondo i voti e il numero di recensioni degli spettatori su TMDb (The Movie Database, themoviedb.org); arrivano appena escono in video.",
   "Tout remettre (même serveur)": "Ripristina tutto (stesso server)",
   "Trop générique : choisissez un navire, ou un autre nom.": "Troppo generico: scelga una nave o un altro nome.",
   "Un autre navire, au hasard": "Un'altra nave, a caso",
   "Volume": "Volume",
   "Vérifiez, puis lancez l'installation : environ 15 à 20 minutes, sans rien toucher.": "Controlli, poi avvii l'installazione: circa 15-20 minuti, senza toccare nulla.",
   "adresse": "indirizzo",
   "aucun réglage reconnu": "nessuna impostazione riconosciuta",
   "aucun réglage reconnu dans ce fichier": "nessuna impostazione riconosciuta in questo file",
   "demande illisible": "richiesta illeggibile",
   "déjà renseigné (laisser vide pour le garder)": "già compilato (lasciare vuoto per mantenerlo)",
   "ex. ": "es. ",
   "iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: nell'app ntfy, tocchi «+» e incolli il nome",
   "inchangé": "invariato",
   "introuvable": "non trovato",
   "inventé par le navire, affiché à la fin sur l'écran du serveur": "inventata dalla nave, mostrata alla fine sullo schermo del server",
   "mode inconnu": "modalità sconosciuta",
   "nom de navire non valable": "nome della nave non valido",
   "non": "no",
   "obligatoire": "obbligatorio",
   "oui": "sì",
   "renommage impossible": "rinomina non riuscita",
   "restauration interrompue": "ripristino interrotto",
   "réglages actuels gardés": "impostazioni attuali mantenute",
   "réglages introuvables dans cette sauvegarde": "nessuna impostazione trovata in questo backup",
   "sauvegarde inconnue": "backup sconosciuto",
   "sur l'accueil, Jellyfin reste en arrière-plan": "nella home, Jellyfin resta in secondo piano",
   "sur l'accueil, Navidrome reste en arrière-plan": "nella home, Navidrome resta in secondo piano",
   "valeur non permise": "valore non consentito",
   "vide": "vuoto",
   "« Hissons nos couleurs » vient du film Pirates des Caraïbes, mais à bord, elle se lit autrement :\n👑 la reine emprisonnée, c'est l'Arcom ;\n⏰ quand sonne l'heure : le lancement du script ;\n🏴‍☠️ les couleurs qu'on hisse : le pavillon d'ArrMada ;\n🤝 les frères : tous les autres équipages qui naviguent sous ArrMada ;\n🕊️ la liberté et l'âme des pirates qui jamais ne mourra : le VPN, les torrents et toute la flibuste (que la loi, elle, réprouve : voir l'avertissement).": "«Hoist the Colours» viene da Pirati dei Caraibi, ma a bordo si legge diversamente:\n👑 la regina prigioniera è l'Arcom (l'autorità francese contro la pirateria);\n⏰ quando suona l'ora: lo script parte;\n🏴‍☠️ i colori che issiamo: la bandiera di ArrMada;\n🤝 i fratelli: tutti gli altri equipaggi che navigano con ArrMada;\n🕊️ la libertà e l'anima dei pirati che non morirà mai: la VPN, i torrent e il resto della filibusta (che la legge non vede di buon occhio: vedi l'avviso).",
   "« Reprendre les réglages » : un nouveau navire, avec les réglages préremplis aux étapes suivantes.<br>« Tout remettre » : le même serveur, tel qu'il était dans la sauvegarde (comptes, historique de visionnage, réglages des applis, livres)": "«Riprendere le impostazioni»: una nave nuova, con le impostazioni già compilate nei passi seguenti.<br>«Ripristinare tutto»: lo stesso server, com'era nel backup (account, cronologia, impostazioni delle app, libri)",
   "À propos de cette chanson": "Su questa canzone",
   "Âge": "Età",
   "Évolue lentement": "Si evolve lentamente",
   "← Retour": "← Indietro",
   "⏳ Restauration en cours (quelques minutes)…": "⏳ Ripristino in corso (qualche minuto)…",
   "♻️ Déjà un navire ? Reprendre ses réglages (facultatif)": "♻️ Ha già una nave? Riprenda le sue impostazioni (facoltativo)",
   "⚓ Le nom du navire": "⚓ Il nome della nave",
   "⚓ Lever l'ancre (lancer l'installation)": "⚓ Salpare (avviare l'installazione)",
   "⚓ Navire": "⚓ Nave",
   "✅ {n} réglage(s) repris : vérifiez-les aux étapes suivantes.": "✅ {n} impostazione/i ripresa/e: le controlli nei passi successivi.",
   "✓ Adresse fixe déjà posée par ArrMada : <b>{ip}<\/b>.": "✓ Indirizzo fisso già impostato da ArrMada: <b>{ip}<\/b>.",
   "✓ copié": "✓ copiato",
   "⭐ conseillé": "⭐ consigliato",
   "＋ Ajouter quelqu'un": "＋ Aggiungi qualcuno",
   "🎬 <b>Jellyfin<\/b> : regarder les films et les séries": "🎬 <b>Jellyfin<\/b>: guardare film e serie",
   "🎵 <b>Navidrome<\/b> : écouter la musique": "🎵 <b>Navidrome<\/b>: ascoltare musica",
   "👆 clic = copié": "👆 clic = copiato",
   "📱 Abonner un téléphone": "📱 Iscrivere un telefono",
   "🔑 Capitaine": "🔑 Capitano",
   "🔑 Première visite de Plex : se connecter à son compte plex.tv et y associer le serveur.": "🔑 Prima visita a Plex: acceda con il suo account plex.tv e rivendichi il server.",
   "🙋 <b>Seerr<\/b> : demander un film ou une série qui manque, il arrive tout seul.": "🙋 <b>Seerr<\/b>: chieda un film o una serie che manca, arriva da solo.",
   "🧑 Adulte": "🧑 Adulto",
   "🧑‍🎓 Ado": "🧑‍🎓 Ragazzo",
   "🧒 Enfant": "🧒 Bambino",
   " Revenez à l'étape concernée pour corriger, puis relancez.": " Torni al passo interessato per correggere, poi rilanci.",
   "Toujours pas de réponse après 4 heures : regardez la fenêtre de l'installation, sur le serveur.": "Ancora nessuna risposta dopo 4 ore: guardi la finestra dell'installazione, sul server.",
   "🎧 Grand ado": "🎧 Adolescente grande",
   "🧸 Tout-petit": "🧸 Piccolo",
   "moins de %s ans": "meno di %s anni",
   "%s à %s ans": "da %s a %s anni",
   "%s ans et plus": "%s anni e più",
   "Paliers selon la signalétique du pays": "Livelli secondo la classificazione per età del paese",
   "%s ans": "%s anni"
  },
  "etapes": {
   "adresse": {
    "titre": "L'indirizzo del server",
    "sous": "Come i dispositivi di casa trovano il server. Modificabile dopo: pagina Impostazioni, sezione Rete."
   },
   "cap": {
    "titre": "La rotta: la lingua, e da dove arrivano le opere",
    "sous": "Prima la lingua dell'equipaggio. Poi da dove arrivano le opere: le opere libere sono già spuntate, i torrent (download tra privati, da pari a pari) sono facoltativi."
   },
   "cargaison": {
    "titre": "Il carico",
    "sous": "Ciò che arriva da solo nella stiva, e l'accesso da fuori."
   },
   "equipage": {
    "titre": "L'equipaggio",
    "sous": "Gli account della famiglia, il meteo sulla pagina iniziale e gli avvisi. Tutto è facoltativo e modificabile dopo."
   },
   "recap": {
    "titre": "Pronti a salpare?"
   },
   "vpn": {
    "titre": "La VPN per i download",
    "sous": "Una VPN è un servizio a pagamento che fa passare i download da un indirizzo diverso da quello di casa. I download escono solo da questa VPN, mai dalla connessione Internet di casa. Serve un abbonamento presso uno di questi fornitori."
   }
  },
  "comptes": {
   "@FAMILLE": {
    "nom": "Profilo condiviso «famille» (famiglia), senza password",
    "interet": "un clic su «famille» e si parte, nessuna password da ricordare. Ideale per la TV del salotto e per chiedere un film in Seerr.",
    "impact": "tutti condividono lo stesso «Continua a guardare», gli stessi preferiti e la stessa cronologia; e questo profilo vede tutto il catalogo (niente parental control).",
    "sans": "solo gli account personali e il capitano possono guardare i film."
   },
   "@PERSO": {
    "nom": "Un account per persona",
    "interet": "ognuno ritrova il proprio «Continua a guardare» e i propri preferiti in Jellyfin, la propria musica e le playlist in Navidrome. Parental control adatto a ragazzi e bambini.",
    "impact": "in Jellyfin gli account sono preparati ma disattivati: i genitori attivano ciascuno quando vogliono, con password e parental control (manuale del capitano, 4.8). In Navidrome funzionano subito (utente e password: il nome in minuscolo).",
    "sans": "la musica (Navidrome) ha solo l'account del capitano."
   }
  },
  "aide": {
   "ALERTES_NTFY": "Un nome segreto, estratto per lei: gli avvisi del server (guasto, disco quasi pieno…) arrivano ai telefoni iscritti a questo nome, con l'app gratuita ntfy. Vuoto = nessun avviso.",
   "FAMILLE_MEMBRES": "Un nome per persona (è il suo nome utente: senza accenti né spazi) e la sua età, per proporre il parental control adatto. Sostituisca «Profilo1», «Profilo2»… con i nomi veri. Tutto si cambia dopo nella pagina Impostazioni, pulsante 👥 Gestire l'equipaggio.",
   "OPENSUBTITLES_USER": "Facoltativo: un account gratuito su opensubtitles.com (non .org) dà molti più sottotitoli SDH (20 al giorno). Senza account si usano altre fonti gratuite.",
   "SOURDS_MALENTENDANTS": "Per un membro della famiglia sordo o con problemi di udito: per ogni film e ogni episodio viene cercato da solo un sottotitolo nella lingua dell'equipaggio (vedi primo passo), di preferenza «SDH» (i dialoghi, ma anche i rumori, la musica e chi parla), e Jellyfin lo mostra di default, anche con l'audio nella stessa lingua. Aggiunge un'app (Bazarr, che cerca i sottotitoli; ~200 MB di memoria).",
   "SOURDS_PROFILS_JELLYFIN": "Gli account che vedono sempre i sottotitoli. Gli altri non li hanno di partenza (tasto CC). Modificabile dopo account per account: pagina Impostazioni, 👥 Gestire l'equipaggio.",
   "VPN_PASSWORD": "La password di questo nome utente. Resta sul server, leggibile solo dal capitano.",
   "VPN_PROVIDER": "L'account si sottoscrive sul sito del fornitore: per il passo successivo bastano nome utente e password.",
   "VPN_USER": "Spesso diverso dall'email dell'account. PIA: p1234567; Proton: nome utente «OpenVPN / IKEv2» su account.proton.me; NordVPN, Surfshark: «credenziali di servizio» nell'area clienti."
  },
  "vpn": {
   "private internet access": {
    "det": [
     "≈ 2 €/mese, il meno caro",
     "port forwarding automatico",
     "dispositivi illimitati",
     "nessun log (verificato da audit), società statunitense"
    ]
   },
   "protonvpn": {
    "nom": "Proton VPN (piano Plus)",
    "det": [
     "≈ 3,50 €/mese",
     "port forwarding automatico",
     "10 dispositivi",
     "la migliore protezione: società svizzera, nessun log (verificato), app open source"
    ]
   },
   "privatevpn": {
    "det": [
     "≈ 2 €/mese",
     "port forwarding automatico",
     "10 dispositivi",
     "piccola società svedese, nessun log secondo il fornitore (non verificato)"
    ]
   },
   "nordvpn": {
    "det": [
     "≈ 3,50 €/mese",
     "nessun port forwarding: torrent più lenti",
     "10 dispositivi",
     "nessun log (verificato), sede a Panama"
    ]
   }
  },
  "films": {
   "non": [
    "Nessun film automatico",
    "Arrivano solo i film chiesti in Seerr."
   ],
   "gros": [
    "I grandi successi",
    "Pochi film, solo gli imperdibili."
   ],
   "succes": [
    "I successi (consigliato)",
    "Film popolari e ben valutati."
   ],
   "large": [
    "Ampio, filmacci compresi",
    "Tutto ciò che va forte ora, anche se valutato male. Molti film (disco da 1 TB in su); i filmacci che nessuno ha guardato se ne vanno da soli dopo 3 settimane."
   ],
   "perso": [
    "Tenere le mie impostazioni attuali",
    "Regolate a mano nella pagina Impostazioni."
   ]
  },
  "schema": {
   "LANGUE": {
    "label": "Lingua di film, serie e app",
    "aide": "La lingua di film, serie, sottotitoli e app, e della selezione iniziale. Ogni lingua ha le sue radio e i suoi canali TV gratuiti (quelli del paese; nessuno noto per il Regno Unito). Autori seguiti e canali YouTube: selezione francese o inglese; le altre lingue ricevono quella inglese. Un cambio vale da adesso in poi: ciò che c'è già resta com'è.",
    "choix": {
     "fr": "Français: versione francese, radio e canali TV della Francia, autori in francese",
     "en": "English: versione inglese o originale, radio, canali TV e autori in inglese",
     "de": "Deutsch: doppiaggio tedesco (altrimenti originale con sottotitoli), radio e canali TV tedeschi",
     "es": "Español: doppiaggio spagnolo (altrimenti originale con sottotitoli), radio e canali TV spagnoli",
     "it": "Italiano: doppiaggio italiano (altrimenti originale con sottotitoli), radio e canali TV italiani",
     "pt-BR": "Português (Brasil): doppiaggio brasiliano (altrimenti originale con sottotitoli), radio e canali TV brasiliani"
    }
   },
   "VPN_PROVIDER": {
    "label": "Fornitore VPN",
    "aide": "La VPN è un servizio a pagamento che nasconde l'indirizzo di casa: i download passano da lì, mai direttamente. L'account si sottoscrive presso il fornitore. Il «port forwarding» velocizza i download e aiuta la condivisione. Cambiare interrompe i download per un minuto.",
    "choix": {
     "private internet access": "⭐ Private Internet Access: port forwarding, dispositivi illimitati, ~90 paesi (consigliato)",
     "protonvpn": "⭐ Proton VPN: port forwarding (piano Plus), società svizzera e verificata, 10 dispositivi, ~120 paesi",
     "privatevpn": "PrivateVPN: port forwarding, 10 dispositivi, ~60 paesi",
     "surfshark": "Surfshark: NESSUN port forwarding, dispositivi illimitati, ~100 paesi",
     "nordvpn": "NordVPN: NESSUN port forwarding, 10 dispositivi, ~120 paesi",
     "expressvpn": "ExpressVPN: NESSUN port forwarding, da 8 a 14 dispositivi, ~105 paesi",
     "windscribe": "Windscribe: nessun forwarding automatico, dispositivi illimitati, ~70 paesi",
     "fastestvpn": "FastestVPN: NESSUN port forwarding, 10 dispositivi, ~50 paesi",
     "vpn unlimited": "VPN Unlimited (KeepSolid): certificati da installare a mano (manuale 4.12)"
    }
   },
   "VPN_USER": {
    "label": "Nome utente VPN"
   },
   "VPN_PASSWORD": {
    "label": "Password VPN"
   },
   "JELLYFIN_PROFILES": {
    "label": "Profili Jellyfin condivisi senza password",
    "aide": "Schede cliccabili sulla schermata iniziale di Jellyfin, senza password. Separati da spazi. Vuoto = nessuno."
   },
   "FAMILLE_MEMBRES": {
    "label": "Profili preparati all'installazione (Jellyfin e Navidrome)"
   },
   "SOURDS_MALENTENDANTS": {
    "label": "Modalità per persone sorde o con problemi di udito"
   },
   "SOURDS_PROFILS_JELLYFIN": {
    "label": "Profili Jellyfin con sottotitoli permanenti"
   },
   "OPENSUBTITLES_USER": {
    "label": "Account OpenSubtitles (facoltativo)"
   },
   "OPENSUBTITLES_PASSWORD": {
    "label": "Password OpenSubtitles"
   },
   "WEATHER_CITY": {
    "label": "Città per il meteo (pagina iniziale)",
    "aide": "Vuoto = niente meteo."
   },
   "HOMER_LOGO": {
    "label": "Logo della pagina iniziale",
    "aide": "Il logo in alto a sinistra della pagina iniziale. L'icona della scheda e dell'app resta il logo fisso.",
    "choix": {
     "anime": "🏴‍☠️ Bandiera al vento: sventola dolcemente (consigliato)",
     "fixe": "Logo fisso: la cassetta e le tibie incrociate",
     "anime-svg": "Bandiera al vento, alta definizione: più nitida in grande, ma più pesante (da evitare su un vecchio PC o una vecchia TV)"
    }
   },
   "PLEX": {
    "label": "Plex, oltre a Jellyfin o al suo posto",
    "aide": "Jellyfin è consigliato: gratuito, senza account, già configurato, con app gratuite e curate per TV, telefono e tablet. Plex, per una famiglia che lo conosce già, richiede un account plex.tv ed è in parte a pagamento (Plex Pass). Jellyfin resta sempre dietro le quinte. Prima visita a Plex: rivendicare il server con il proprio account.",
    "choix": {
     "non": "Solo Jellyfin (consigliato)",
     "complement": "Entrambi: Plex oltre a Jellyfin",
     "remplace": "Plex in primo piano: al posto di Jellyfin sulla pagina iniziale"
    }
   },
   "AIRSONIC": {
    "label": "Airsonic-Advanced, oltre a Navidrome o al suo posto",
    "aide": "Navidrome è consigliato: leggero, moderno, già configurato. Airsonic-Advanced aggiunge i podcast, ma è più pesante (~400 MB) e si evolve lentamente. Navidrome resta sempre dietro le quinte.",
    "choix": {
     "non": "Solo Navidrome (consigliato)",
     "complement": "Entrambi: Airsonic-Advanced oltre a Navidrome",
     "remplace": "Airsonic in primo piano: al posto di Navidrome sulla pagina iniziale"
    }
   },
   "ALERTES_NTFY": {
    "label": "Avvisi sui telefoni (app ntfy)"
   },
   "CAPITAINE_EMAIL": {
    "label": "Email del capitano (facoltativa)",
    "aide": "Per il link «Password dimenticata?» e per inviare libri agli e-reader. La nave scrive attraverso questa casella: funziona con la maggior parte dei fornitori (Gmail, Yahoo, iCloud, GMX…), tranne Outlook e Proton.",
    "si_vide": "⚠️ Senza email: «Password dimenticata?» solo tramite i telefoni, e nessun invio di libri agli e-reader (Kindle, PocketBook) dal Ponte."
   },
   "SMTP_SERVEUR": {
    "label": "Server della posta in uscita (SMTP)",
    "aide": "Vuoto = ricavato dall'indirizzo (grandi fornitori). Solo per un altro fornitore: il suo server SMTP, porta 465 = SSL, altrimenti STARTTLS."
   },
   "SMTP_COMPTE": {
    "label": "Account del server di posta",
    "aide": "Vuoto = l'indirizzo del capitano (il caso abituale). Le email partono da questo account verso il capitano."
   },
   "SMTP_MOT_DE_PASSE": {
    "label": "Password della casella, per inviare",
    "aide": "Gmail, Yahoo, iCloud: una «password per le app», non quella abituale (Gmail: myaccount.google.com/apppasswords). GMX, WEB.DE: prima consentire l'accesso POP3/IMAP. A ogni modifica parte un'email di prova. Non viene più mostrata."
   },
   "AUTO_DOWNLOAD": {
    "label": "Download automatici",
    "aide": "Film di successo, album degli artisti seguiti, libri degli autori seguiti: arrivano senza chiederli. Non spuntato: solo ciò che viene chiesto."
   },
   "BLOCKBUSTERS_ENABLED": {
    "label": "Film popolari del momento"
   },
   "BLOCKBUSTERS_MIN_VOTES": {
    "label": "Film popolari: numero minimo di voti",
    "aide": "Più alto = meno film, solo i grandi successi."
   },
   "BLOCKBUSTERS_MIN_RATING": {
    "label": "Film popolari: voto minimo (su 10)"
   },
   "LIDARR_ARTISTS": {
    "label": "Artisti seguiti",
    "aide": "Un nome per artista, separati da «|» (barra verticale). Arriva tutta la loro discografia."
   },
   "BINDERY_AUTEURS": {
    "label": "Autori seguiti",
    "aide": "Un nome per autore, separati da «|» (barra verticale). I loro libri arrivano da soli, e i successivi appena escono. Un autore rimosso in Bindery non viene riaggiunto."
   },
   "PONT_LIVRES": {
    "label": "Libri nel Ponte",
    "aide": "Il Ponte è la pagina dove la famiglia guarda, ascolta e legge. La scheda Libri del Ponte: leggere nel browser, inviare all'e-reader, chiedere un libro. Disattivata, il Ponte mostra solo film, serie e musica; i libri restano in Calibre-Web."
   },
   "PONT_MUSIQUE": {
    "label": "Musica nel Ponte",
    "aide": "La scheda Musica del Ponte: album, artisti, radio e le schede di Navidrome e Lidarr. Disattivata, il Ponte non mostra più la musica; resta in Navidrome."
   },
   "DEMO_MODE": {
    "label": "Piccola selezione di opere libere subito (demo, ~1,7 GB)",
    "aide": "Alcune opere di pubblico dominio, messe all'installazione per scoprire subito la nave. Disattivarla le cancella (solo loro). ⚖️ A parte le opere libere, ArrMada non fornisce alcuna opera: solo lei sceglie cosa sale a bordo, e scaricare un'opera protetta senza il consenso dei titolari dei diritti è illegale, anche con una VPN."
   },
   "CATALOGUE_LIBRE": {
    "label": "Opere libere da diritti, aggiunte poco a poco",
    "aide": "Film di pubblico dominio (catalogo WikiFlix), musica Creative Commons e classici della letteratura, aggiunti poco a poco, i più noti per primi. 100 % legale, senza account, senza VPN."
   },
   "TELECHARGEMENTS": {
    "label": "Download di opere protette (torrent, VPN obbligatoria)",
    "aide": "Film, serie, musica e libri richiesti arrivano via torrent, sempre attraverso una VPN a pagamento (un servizio che nasconde l'indirizzo di casa). Non spuntato: solo i suoi file, il NAS e le opere libere (app di download rimosse, i loro dati restano). ⚖️ Scaricare un'opera protetta senza il consenso dei titolari dei diritti è illegale: lei è l'unico responsabile delle sue richieste."
   },
   "LIGHT_MODE": {
    "label": "Versione del server: completa o leggera",
    "aide": "Completa: una sola password per tutto, il Ponte, YouTube senza pubblicità e sorveglianza delle app. Leggera: per un vecchio PC (circa 1 GB di memoria in meno), ma una password per app, niente Ponte e niente YouTube senza pubblicità.",
    "choix": {
     "auto": "Automatica: leggera sotto i 5,5 GB di memoria, altrimenti completa (consigliato)",
     "false": "Completa (8 GB consigliati)",
     "true": "Leggera (vecchio PC, 4 GB)"
    }
   },
   "TAILSCALE_ENABLED": {
    "label": "Accesso remoto (Tailscale)",
    "aide": "Aprire le pagine del server fuori casa, dai dispositivi del suo account Tailscale (app gratuita su ogni dispositivo), senza aprire nulla sul router."
   },
   "TAILSCALE_AUTHKEY": {
    "label": "Chiave Tailscale",
    "aide": "Consigliata una chiave permanente (inizia con tskey-client-): manuale del capitano, 3.7. Non viene più mostrata."
   },
   "ADRESSAGE_IP": {
    "label": "Indirizzo del server",
    "aide": "Fisso: TV e telefoni ritrovano sempre il server. Altra strada: riservare il suo indirizzo nel router (manuale del capitano, 3.5).",
    "choix": {
     "dhcp": "Dato dal router (DHCP): può cambiare dopo un'interruzione di corrente",
     "fixe": "Fisso: sempre lo stesso (consigliato)"
    }
   },
   "IP_FIXE": {
    "label": "Indirizzo fisso del server",
    "aide": "Vuoto: l'indirizzo consigliato mostrato sopra. Un indirizzo già usato da un altro dispositivo viene rifiutato."
   },
   "AVERT_IP_VU": {
    "label": "Avviso sull'indirizzo dato dal router: letto",
    "aide": "Spuntato (pulsante «Capito» dell'avviso): non viene più mostrato. Non spuntato: riappare."
   }
  }
 },
 "pt-BR": {
  "ui": {
   " (conseillée)": " (recomendado)",
   " (exemple : ": " (exemplo: ",
   " (⚠️ elle vient de « {machine} » : à réserver à ce serveur réinstallé)": " (⚠️ vem de “{machine}”: só para esse mesmo servidor, reinstalado)",
   " Non repris (propres à l'autre installation) : ": " Não recuperados (próprios da outra instalação): ",
   "<b>⚠️ Vous activez les téléchargements par torrents.<\/b>\n    <ul class=\"liste\"><li>Il vous faut <b>votre propre abonnement VPN<\/b> (étape suivante) : ArrMada n'en fournit pas, et ne lance aucun torrent sans lui.<\/li>\n    <li>Un VPN cache votre adresse ; il ne rend pas légal ce qui ne l'est pas. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France et dans la plupart des pays.<\/li>\n    <li>ArrMada est un outil d'organisation et de lecture : il ne contient, n'héberge ni ne propose aucune œuvre, ni aucun lien vers des œuvres, et n'ajoute rien à ce que permettent déjà un client torrent et un VPN du commerce. Ses auteurs ne voient pas, ne choisissent pas et ne contrôlent pas ce que vous téléchargez : ce choix, et ses conséquences, sont entièrement les vôtres.<\/li><\/ul>": "<b>⚠️ Você está ativando os downloads por torrent.<\/b>\n    <ul class=\"liste\"><li>Você precisa de <b>uma assinatura de VPN própria<\/b> (próxima etapa): o ArrMada não fornece nenhuma e não inicia nenhum torrent sem ela.<\/li>\n    <li>Uma VPN esconde o seu endereço; ela não torna legal o que não é. Baixar ou compartilhar uma obra protegida sem a autorização dos titulares dos direitos é ilegal no Brasil e na maioria dos países.<\/li>\n    <li>O ArrMada é uma ferramenta para organizar e reproduzir: não contém, não hospeda e não oferece nenhuma obra nem nenhum link para uma obra, e não permite nada que um cliente de torrent comum e uma VPN comercial já não permitam. Os autores não veem, não escolhem e não controlam o que você baixa: essa escolha, e suas consequências, são só suas.<\/li><\/ul>",
   "<b>📍 La box prête son adresse au serveur : elle peut changer<\/b>\n    <ul class=\"liste\"><li>Aujourd'hui, la box prête au serveur l'adresse <b>{ip}<\/b> (attribution automatique, « DHCP »). Après une coupure de courant ou un changement de box, elle peut lui en donner une autre.<\/li>\n    <li>Or le navire sert aussi d'<b>annuaire (DNS)<\/b> à la maison : avec une autre adresse, les adresses des services, l'annuaire réglé dans la box et les applis des téléviseurs ne le trouvent plus.<\/li>\n    <li><b>Conseillé : une adresse fixe, dès maintenant<\/b>, avant de régler la box et les appareils. Proposée : <b>{c}<\/b> (même réseau que la box, en haut de la plage, là où les box ne distribuent presque jamais d'adresse ; libre à l'instant). Vous pouvez en taper une autre.<\/li>\n    <li>Autre solution : garder le DHCP et <b>réserver l'adresse dans la box<\/b> (« bail statique », manuel du capitaine, 3.5).<\/li><\/ul>": "<b>📍 O roteador empresta o endereço ao servidor: ele pode mudar<\/b>\n    <ul class=\"liste\"><li>Hoje o roteador empresta ao servidor o endereço <b>{ip}<\/b> (atribuição automática, “DHCP”). Depois de uma queda de energia ou com um roteador novo, ele pode dar outro.<\/li>\n    <li>Mas o navio é também o <b>servidor DNS<\/b> da casa: com outro endereço, os endereços dos serviços, a lista configurada no roteador e os apps da TV não o encontram mais.<\/li>\n    <li><b>Recomendado: um endereço fixo, agora mesmo<\/b>, antes de configurar o roteador e os aparelhos. Sugestão: <b>{c}<\/b> (mesma rede do roteador, no fim da faixa, onde os roteadores quase nunca distribuem endereços; livre neste momento). Você pode digitar outro.<\/li>\n    <li>Outra opção: manter o DHCP e <b>reservar o endereço no roteador<\/b> (“reserva de IP”, manual do capitão, 3.5).<\/li><\/ul>",
   "<b>🧭 Les deux sources, en bref<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Œuvres libres<\/b> (conseillé) : films du domaine public, musique libre (licence Creative Commons), grands classiques de la littérature. 100 % légal et gratuit, sans compte ni VPN.<\/li>\n    <li>🏴‍☠️ <b>Téléchargements par torrents<\/b> : ce que la famille demande ou suit (films récents, séries, discographies, livres). Exige un <b>abonnement VPN payant, non fourni<\/b> par ArrMada : à prendre vous-même chez un fournisseur (quelques euros par mois).<\/li><\/ul>\n    Dans les deux cas, vos propres fichiers (disques durs, disque réseau « NAS ») sont rangés et lus de la même façon.": "<b>🧭 As duas fontes, em resumo<\/b>\n    <ul class=\"liste\"><li>🕊️ <b>Obras livres<\/b> (recomendado): filmes em domínio público, música Creative Commons, grandes clássicos da literatura. 100 % legal e grátis, sem conta e sem VPN.<\/li>\n    <li>🏴‍☠️ <b>Downloads por torrent<\/b>: o que a família pede ou acompanha (filmes recentes, séries, discografias, livros). Exige uma <b>assinatura paga de VPN, que o ArrMada não fornece<\/b>: contrate você mesmo com um provedor (alguns euros por mês).<\/li><\/ul>\n    Nos dois casos, os seus próprios arquivos (discos, disco de rede “NAS”) são organizados e reproduzidos do mesmo jeito.",
   "<h2>Bienvenue à bord, capitaine !<\/h2>\n      <p class=\"sous\">Ce serveur deviendra <b>{nom}<\/b> : films, séries, musique, livres et YouTube sans pub pour toute la maison, rangés et mis à jour tout seuls.<\/p>\n      <p>Quelques réponses à donner, deux minutes environ ; ensuite, l'installation se fait toute seule en 15 à 20 minutes. Gardez sous la main :<\/p>\n      <ul class=\"liste\"><li>les <b>identifiants de votre VPN<\/b>, seulement si vous voulez des téléchargements par torrents ;<\/li>\n      <li>les prénoms de la famille, si vous voulez un compte par personne (facultatif) ;<\/li>\n      <li>votre adresse e-mail, pour le lien « Mot de passe oublié ? » (facultatif).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 Le capitaine, c'est vous : la personne qui administre le serveur. Son <b>mot de passe<\/b> (identifiant « admin ») est inventé par le navire : solide et facile à retenir, par exemple <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Il s'affiche à la fin de l'installation, sur l'écran du serveur (ou dans la fenêtre où l'installation a été lancée) : notez-le en lieu sûr.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Avant de lever l'ancre.<\/b> ArrMada ne fournit aucun film, aucune musique ni aucun livre : il range et lit ce que vous lui demandez. Télécharger ou partager une œuvre protégée sans l'autorisation de ses auteurs ou producteurs est illégal en France (et dans la plupart des pays), VPN ou pas. Vous seul décidez de ce qui entre à bord, et en êtes responsable.": "<h2>Bem-vindo a bordo, capitão!<\/h2>\n      <p class=\"sous\">Este servidor vai se tornar o <b>{nom}<\/b>: filmes, séries, música, livros e YouTube sem anúncios para a casa toda, organizados e atualizados sozinhos.<\/p>\n      <p>Algumas respostas, uns dois minutos; depois, a instalação segue sozinha por 15 a 20 minutos. Tenha em mãos:<\/p>\n      <ul class=\"liste\"><li>as suas <b>credenciais da VPN<\/b>, só se quiser downloads por torrent;<\/li>\n      <li>os nomes da família, se quiser uma conta por pessoa (opcional);<\/li>\n      <li>o seu endereço de e-mail, para o link “Esqueceu a senha?” (opcional).<\/li><\/ul>\n      <div class=\"encadre info\">🔑 O capitão é você: a pessoa que administra o servidor. A <b>senha<\/b> dele (usuário “admin”) é inventada pelo próprio navio: forte e fácil de lembrar, por exemplo <code>Zebre2B@nane!Ca$que#Cerf<\/code>. Ela aparece no fim da instalação, na tela do servidor (ou na janela onde a instalação foi iniciada): anote-a num lugar seguro.<\/div>\n      <div class=\"encadre att\">⚖️ <b>Antes de levantar âncora.<\/b> O ArrMada não fornece filmes, nem música, nem livros: ele organiza e reproduz o que você pede. Baixar ou compartilhar uma obra protegida sem a autorização dos titulares dos direitos é ilegal no Brasil (e na maioria dos países), com ou sem VPN. Só você decide o que sobe a bordo, e é responsável por isso.",
   "Lecture hors de la maison et options avancées payantes (Plex Pass)": "Reprodução fora de casa e opções avançadas pagas (Plex Pass)",
   "Airsonic en plus": "Airsonic também",
   "Airsonic à la place": "Airsonic no lugar",
   "Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: escaneie este QR code com a câmera, o app ntfy se inscreve sozinho.",
   "Applis soignées et gratuites : télé, téléphone, tablette": "Apps gratuitos e caprichados: TV, celular, tablet",
   "ArrMada — premier lancement": "ArrMada — primeira inicialização",
   "Arrêter la musique": "Parar a música",
   "Aucun compte pour l'instant : en ajouter un ci-dessus.": "Nenhuma conta ainda: adicione uma acima.",
   "Avatar": "Avatar",
   "C'est parti →": "Vamos lá →",
   "Cette page s'arrête d'elle-même à la fin de l'assistant. Tout se modifie ensuite sur la page <b>Réglages<\/b>.": "Esta página se fecha sozinha no fim do assistente. Depois, tudo pode ser alterado na página <b>Configurações<\/b>.",
   "Chargement…": "Carregando…",
   "Cliquer pour copier": "Clique para copiar",
   "Cochez au moins un compte : celui de la personne sourde ou malentendante.": "Marque pelo menos uma conta: a da pessoa surda ou com deficiência auditiva.",
   "Cochez la case pour continuer.": "Marque a caixa para continuar.",
   "Compte plex.tv obligatoire": "Conta plex.tv obrigatória",
   "Continuer": "Continuar",
   "Couper le son": "Mudo",
   "Depuis %s min.": "Há %s min.",
   "Deux façons d'y entrer, à garder ensemble ou séparément :": "Dois acessos, para manter juntos ou separados:",
   "🎲 = un dessin tiré au hasard. Une photo se met plus tard (page Réglages ou Le Pont, la page où l'on regarde et écoute). {sans} : pas d'avatar, l'appli ne le permet pas.": "🎲 = um desenho sorteado. Uma foto se coloca depois (página Configurações ou O Convés, a página onde se assiste e se ouve). {sans}: sem avatar, o aplicativo não permite.",
   "Désactivé :": "Desativado:",
   "Ensuite : indiquer l'adresse du serveur dans la box (ou sur chaque appareil), pour que la maison trouve les services par leur nom (« manuel du capitaine », chapitre 2), et donner à la famille son manuel, en ligne depuis l'accueil.": "Depois: informar o endereço do servidor no roteador (ou em cada aparelho), para que a casa encontre os serviços pelo nome (“manual do capitão”, capítulo 2), e dar à família o manual dela, online a partir do início.",
   "Envoi…": "Enviando…",
   "Films à succès": "Filmes de sucesso",
   "Films à succès ajoutés tout seuls": "Filmes de sucesso que chegam sozinhos",
   "Format non valable": "Formato inválido",
   "Il manque le @ de l'adresse e-mail": "Falta o @ no endereço de e-mail",
   "Étape %s sur %s": "Etapa %s de %s",
   "Ce que ça change": "O que muda",
   "Gardez au moins l'un des deux : sinon, seul le capitaine pourrait regarder des films.": "Mantenha pelo menos um dos dois: senão só o capitão poderia assistir a filmes.",
   "J'ai compris : garder l'adresse prêtée par la box et ne plus afficher cet avertissement (ni ici, ni sur la page Réglages).": "Entendi: manter o endereço emprestado pelo roteador e não mostrar mais este aviso (nem aqui, nem na página Configurações).",
   "J'ai compris : je n'utilise ArrMada que pour des contenus que j'ai le droit de télécharger et de copier.": "Entendo: só uso o ArrMada para conteúdos que tenho o direito de baixar e copiar.",
   "J'ai mon propre abonnement VPN, et j'assume seul ce que je télécharge.": "Tenho uma assinatura de VPN própria e sou o único responsável pelo que baixo.",
   "Jellyfin seul": "Só Jellyfin",
   "L'accueil répond. L'installation termine ses derniers réglages et ses essais (quelques minutes encore), puis affiche le <b>mot de passe du capitaine<\/b> et le résumé dans sa fenêtre, sur le serveur.": "O início responde. A instalação termina os últimos ajustes e testes (mais alguns minutos) e depois mostra a <b>senha do capitão<\/b> e o resumo na sua janela, no servidor.",
   "L'impact :": "A contrapartida:",
   "L'installation tourne sur le serveur (15 à 20 minutes). Chaque étape s'affiche dans la fenêtre de l'installation, sur le serveur.<br>Cette page vous prévient dès que l'accueil répond.": "A instalação roda no servidor (15 a 20 minutos). Cada etapa aparece na janela da instalação, no servidor.<br>Esta página avisa assim que o início responder.",
   "L'intérêt :": "A vantagem:",
   "Le navire est à flot !": "O navio está flutuando!",
   "Le navire se construit…": "O navio está sendo construído…",
   "Les applis de la famille :": "Os apps da família:",
   "Les comptes à préparer": "Contas a preparar",
   "Les deux": "Os dois",
   "Libre et gratuit, sans compte en ligne": "Software livre, sem conta on-line",
   "Léger et moderne": "Leve e moderno",
   "Minuscules, chiffres et tirets seulement (63 au plus), sans tiret au début ni à la fin.": "Só letras minúsculas, algarismos e hifens (no máximo 63), sem hífen no começo nem no fim.",
   "Mot de passe du capitaine (identifiant « admin »)": "Senha do capitão (usuário “admin”)",
   "Musique de l'abordage": "Música de abordagem",
   "Navidrome seul": "Só Navidrome",
   "Navire ": "Navio ",
   "Nom du navire": "Nome do navio",
   "Numéro facultatif (blackpearl02, pour un deuxième navire) ; ou tout autre nom.": "Número opcional (blackpearl02, para um segundo navio); ou qualquer outro nome.",
   "Obligatoire.": "Obrigatório.",
   "Ou un fichier de réglages (bouton « Exporter les réglages » de la page Réglages de l'autre navire)": "Ou um arquivo de configurações (botão “Exportar as configurações” na página Configurações do outro navio)",
   "Ouvrir l'accueil": "Abrir a página inicial",
   "Paroles, découvertes et radios déjà réglées": "Letras, descobertas e rádios já configurados",
   "Plex en plus": "Plex também",
   "Plex à la place": "Plex no lugar",
   "Plus gourmand (~400 Mo de mémoire)": "Mais pesado (~400 MB de memória)",
   "Podcasts, interface classique": "Podcasts, interface clássica",
   "Pour qui en a déjà l'habitude ; applis sur presque toutes les télés et consoles": "Para quem já está acostumado; apps em quase todas as TVs e consoles",
   "Pour réinstaller ce même serveur, ou en installer un nouveau à partir d'un autre. Le réglage du disque réseau (NAS) et de la copie de secours hors de la maison n'est jamais repris : il est propre à chaque machine.": "Para reinstalar este mesmo servidor, ou instalar um novo a partir de outro. O ajuste do disco de rede (NAS) e da cópia de segurança fora de casa nunca é recuperado: ele é próprio de cada máquina.",
   "Prix de lancement : le renouvellement coûte plus cher.<br>La <b>redirection de port<\/b> permet aux autres de partager avec le serveur : les torrents vont bien plus vite.<br>D'autres fournisseurs (Surfshark, ExpressVPN…) et les pays de sortie se choisissent après l'installation, sur la page Réglages ; comparatif : manuel du capitaine, 4.12.": "Preços promocionais: a renovação custa mais.<br>O <b>redirecionamento de portas<\/b> permite que outros compartilhem com o servidor: os torrents ficam bem mais rápidos.<br>Outros provedores (Surfshark, ExpressVPN…) e países de saída são escolhidos depois da instalação, na página Configurações; comparação: manual do capitão, 4.12.",
   "Profils, contrôle parental et TV en direct déjà réglés": "Perfis, controle dos pais e TV ao vivo já configurados",
   "Prénom": "Nome",
   "Préparation du navire": "Preparando o navio",
   "Qui voit les sous-titres": "Quem vê as legendas",
   "Refusé — ": "Recusado — ",
   "Remettre tout le navire de cette sauvegarde (comptes, historique, réglages des applis, livres) ? L'installation démarre ensuite avec eux.": "Restaurar o navio inteiro a partir deste backup (contas, histórico, configurações dos apps, livros)? A instalação começa então com eles.",
   "Reprendre les réglages": "Recuperar as configurações",
   "Retirer": "Remover",
   "Sauvegarde trouvée": "Backup encontrado",
   "Serveur injoignable. Si l'installation a déjà démarré, ouvrez l'accueil du serveur ; sinon, rechargez la page dans une minute.": "Servidor inacessível. Se a instalação já começou, abra o início do servidor; senão, recarregue a página daqui a um minuto.",
   "Serveur injoignable.": "Servidor inacessível.",
   "Choisis parmi les films au cinéma en ce moment, selon les notes et le nombre d'avis des spectateurs sur TMDb (The Movie Database, themoviedb.org) ; ils arrivent dès leur sortie en vidéo.": "Escolhidos entre os filmes em cartaz no cinema agora, pelas notas e pelo número de avaliações dos espectadores no TMDb (The Movie Database, themoviedb.org); chegam assim que saem em vídeo.",
   "Tout remettre (même serveur)": "Restaurar tudo (mesmo servidor)",
   "Trop générique : choisissez un navire, ou un autre nom.": "Genérico demais: escolha um navio ou outro nome.",
   "Un autre navire, au hasard": "Outro navio, ao acaso",
   "Volume": "Volume",
   "Vérifiez, puis lancez l'installation : environ 15 à 20 minutes, sans rien toucher.": "Confira e depois inicie a instalação: uns 15 a 20 minutos, sem mexer em nada.",
   "adresse": "endereço",
   "aucun réglage reconnu": "nenhuma configuração reconhecida",
   "aucun réglage reconnu dans ce fichier": "nenhuma configuração reconhecida neste arquivo",
   "demande illisible": "solicitação ilegível",
   "déjà renseigné (laisser vide pour le garder)": "já preenchido (deixe vazio para manter)",
   "ex. ": "ex.: ",
   "iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: no app ntfy, toque em “+” e cole o nome",
   "inchangé": "sem alteração",
   "introuvable": "não encontrado",
   "inventé par le navire, affiché à la fin sur l'écran du serveur": "inventada pelo navio, mostrada no fim na tela do servidor",
   "mode inconnu": "modo desconhecido",
   "nom de navire non valable": "nome de navio inválido",
   "non": "não",
   "obligatoire": "obrigatório",
   "oui": "sim",
   "renommage impossible": "falha ao renomear",
   "restauration interrompue": "restauração interrompida",
   "réglages actuels gardés": "configurações atuais mantidas",
   "réglages introuvables dans cette sauvegarde": "nenhuma configuração encontrada neste backup",
   "sauvegarde inconnue": "backup desconhecido",
   "sur l'accueil, Jellyfin reste en arrière-plan": "no início, o Jellyfin fica em segundo plano",
   "sur l'accueil, Navidrome reste en arrière-plan": "no início, o Navidrome fica em segundo plano",
   "valeur non permise": "valor não permitido",
   "vide": "vazio",
   "« Hissons nos couleurs » vient du film Pirates des Caraïbes, mais à bord, elle se lit autrement :\n👑 la reine emprisonnée, c'est l'Arcom ;\n⏰ quand sonne l'heure : le lancement du script ;\n🏴‍☠️ les couleurs qu'on hisse : le pavillon d'ArrMada ;\n🤝 les frères : tous les autres équipages qui naviguent sous ArrMada ;\n🕊️ la liberté et l'âme des pirates qui jamais ne mourra : le VPN, les torrents et toute la flibuste (que la loi, elle, réprouve : voir l'avertissement).": "“Hoist the Colours” vem de Piratas do Caribe, mas a bordo se lê de outro jeito:\n👑 a rainha prisioneira é a Arcom (o órgão francês contra a pirataria);\n⏰ quando soar a hora: o script começa;\n🏴‍☠️ as cores que içamos: a bandeira do ArrMada;\n🤝 os irmãos: todas as outras tripulações que navegam com o ArrMada;\n🕊️ a liberdade e a alma dos piratas que nunca morrerá: a VPN, os torrents e o resto da pirataria (que a lei não vê com bons olhos: veja o aviso).",
   "« Reprendre les réglages » : un nouveau navire, avec les réglages préremplis aux étapes suivantes.<br>« Tout remettre » : le même serveur, tel qu'il était dans la sauvegarde (comptes, historique de visionnage, réglages des applis, livres)": "“Recuperar as configurações”: um navio novo, com os ajustes já preenchidos nas próximas etapas.<br>“Restaurar tudo”: o mesmo servidor, como estava no backup (contas, histórico, ajustes dos aplicativos, livros)",
   "À propos de cette chanson": "Sobre esta música",
   "Âge": "Idade",
   "Évolue lentement": "Evolui devagar",
   "← Retour": "← Voltar",
   "⏳ Restauration en cours (quelques minutes)…": "⏳ Restaurando (alguns minutos)…",
   "♻️ Déjà un navire ? Reprendre ses réglages (facultatif)": "♻️ Já tem um navio? Recupere as configurações dele (opcional)",
   "⚓ Le nom du navire": "⚓ O nome do navio",
   "⚓ Lever l'ancre (lancer l'installation)": "⚓ Levantar âncora (iniciar a instalação)",
   "⚓ Navire": "⚓ Navio",
   "✅ {n} réglage(s) repris : vérifiez-les aux étapes suivantes.": "✅ {n} configuração(ões) recuperada(s): confira nas próximas etapas.",
   "✓ Adresse fixe déjà posée par ArrMada : <b>{ip}<\/b>.": "✓ Endereço fixo já definido pelo ArrMada: <b>{ip}<\/b>.",
   "✓ copié": "✓ copiado",
   "⭐ conseillé": "⭐ recomendado",
   "＋ Ajouter quelqu'un": "＋ Adicionar alguém",
   "🎬 <b>Jellyfin<\/b> : regarder les films et les séries": "🎬 <b>Jellyfin<\/b>: assistir a filmes e séries",
   "🎵 <b>Navidrome<\/b> : écouter la musique": "🎵 <b>Navidrome<\/b>: ouvir música",
   "👆 clic = copié": "👆 clique = copiado",
   "📱 Abonner un téléphone": "📱 Inscrever um celular",
   "🔑 Capitaine": "🔑 Capitão",
   "🔑 Première visite de Plex : se connecter à son compte plex.tv et y associer le serveur.": "🔑 Primeira visita ao Plex: entre com a sua conta plex.tv e reivindique o servidor.",
   "🙋 <b>Seerr<\/b> : demander un film ou une série qui manque, il arrive tout seul.": "🙋 <b>Seerr<\/b>: peça um filme ou uma série que falta, chega sozinho.",
   "🧑 Adulte": "🧑 Adulto",
   "🧑‍🎓 Ado": "🧑‍🎓 Adolescente",
   "🧒 Enfant": "🧒 Criança",
   " Revenez à l'étape concernée pour corriger, puis relancez.": " Volte à etapa em questão para corrigir e depois recomece.",
   "Toujours pas de réponse après 4 heures : regardez la fenêtre de l'installation, sur le serveur.": "Ainda sem resposta depois de 4 horas: veja a janela da instalação, no servidor.",
   "🎧 Grand ado": "🎧 Adolescente mais velho",
   "🧸 Tout-petit": "🧸 Pequeno",
   "moins de %s ans": "menos de %s anos",
   "%s à %s ans": "de %s a %s anos",
   "%s ans et plus": "%s anos ou mais",
   "Paliers selon la signalétique du pays": "Níveis conforme a classificação indicativa do país",
   "%s ans": "%s anos"
  },
  "etapes": {
   "adresse": {
    "titre": "O endereço do servidor",
    "sous": "Como os aparelhos da casa encontram o servidor. Dá para mudar depois: página Configurações, seção Rede."
   },
   "cap": {
    "titre": "O rumo: o idioma, e de onde vêm as obras",
    "sous": "Primeiro o idioma da tripulação. Depois, de onde vêm as obras: as obras livres já vêm marcadas, os torrents (downloads entre particulares, de par a par) são opcionais."
   },
   "cargaison": {
    "titre": "A carga",
    "sous": "O que chega sozinho ao porão, e o acesso de fora."
   },
   "equipage": {
    "titre": "A tripulação",
    "sous": "As contas da família, o tempo na página inicial e os avisos. Tudo é opcional e pode ser mudado depois."
   },
   "recap": {
    "titre": "Prontos para levantar âncora?"
   },
   "vpn": {
    "titre": "A VPN para os downloads",
    "sous": "Uma VPN é um serviço pago que faz os downloads passarem por outro endereço que não o da casa. Os downloads só saem por esta VPN, nunca pela conexão de internet da casa. É preciso uma assinatura com um destes provedores."
   }
  },
  "comptes": {
   "@FAMILLE": {
    "nom": "Perfil compartilhado “famille” (família), sem senha",
    "interet": "um clique em “famille” e pronto, nenhuma senha para lembrar. Ideal para a TV da sala e para pedir um filme no Seerr.",
    "impact": "todos compartilham o mesmo “Continuar assistindo”, os mesmos favoritos e o mesmo histórico; e este perfil vê o catálogo inteiro (sem controle dos pais).",
    "sans": "só as contas pessoais e o capitão podem assistir a filmes."
   },
   "@PERSO": {
    "nom": "Uma conta por pessoa",
    "interet": "cada um encontra o seu próprio “Continuar assistindo” e os seus favoritos no Jellyfin, a sua música e as suas playlists no Navidrome. Controle dos pais adaptado para adolescentes e crianças.",
    "impact": "no Jellyfin, as contas ficam preparadas mas desativadas: os pais ativam cada uma quando quiserem, com senha e controle dos pais (manual do capitão, 4.8). No Navidrome funcionam na hora (usuário e senha: o nome em minúsculas).",
    "sans": "a música (Navidrome) só tem a conta do capitão."
   }
  },
  "aide": {
   "ALERTES_NTFY": "Um nome secreto, sorteado para você: os avisos do servidor (pane, disco quase cheio…) chegam aos celulares inscritos neste nome, com o app gratuito ntfy. Vazio = sem avisos.",
   "FAMILLE_MEMBRES": "Um nome por pessoa (é o usuário dela: sem acentos nem espaços) e a idade, para sugerir o controle dos pais adequado. Substitua “Perfil1”, “Perfil2”… pelos nomes reais. Tudo pode ser mudado depois na página Configurações, botão 👥 Gerenciar a tripulação.",
   "OPENSUBTITLES_USER": "Opcional: uma conta gratuita em opensubtitles.com (não .org) dá muito mais legendas SDH (20 por dia). Sem conta, outras fontes gratuitas são usadas.",
   "SOURDS_MALENTENDANTS": "Para um membro da família surdo ou com deficiência auditiva: para cada filme e cada episódio uma legenda no idioma da tripulação é procurada sozinha (veja a primeira etapa), de preferência “SDH” (os diálogos, mas também os ruídos, a música e quem fala), e o Jellyfin a mostra por padrão, mesmo com áudio no mesmo idioma. Adiciona um app (Bazarr, que busca as legendas; ~200 MB de memória).",
   "SOURDS_PROFILS_JELLYFIN": "As contas que sempre veem as legendas. As outras não as têm de início (tecla CC). Dá para mudar depois, conta por conta: página Configurações, 👥 Gerenciar a tripulação.",
   "VPN_PASSWORD": "A senha desse usuário. Ela fica no servidor, legível só pelo capitão.",
   "VPN_PROVIDER": "A conta é contratada no site do provedor: para a próxima etapa bastam o usuário e a senha.",
   "VPN_USER": "Muitas vezes diferente do e-mail da conta. PIA: p1234567; Proton: usuário “OpenVPN / IKEv2” em account.proton.me; NordVPN, Surfshark: “credenciais de serviço” na área do cliente."
  },
  "vpn": {
   "private internet access": {
    "det": [
     "≈ 2 €/mês, o mais barato",
     "redirecionamento de portas automático",
     "aparelhos ilimitados",
     "sem registros (auditado), empresa americana"
    ]
   },
   "protonvpn": {
    "nom": "Proton VPN (plano Plus)",
    "det": [
     "≈ 3,50 €/mês",
     "redirecionamento de portas automático",
     "10 aparelhos",
     "a melhor proteção: empresa suíça, sem registros (auditado), apps de código aberto"
    ]
   },
   "privatevpn": {
    "det": [
     "≈ 2 €/mês",
     "redirecionamento de portas automático",
     "10 aparelhos",
     "pequena empresa sueca, sem registros segundo o provedor (não auditado)"
    ]
   },
   "nordvpn": {
    "det": [
     "≈ 3,50 €/mês",
     "sem redirecionamento de portas: torrents mais lentos",
     "10 aparelhos",
     "sem registros (auditado), sede no Panamá"
    ]
   }
  },
  "films": {
   "non": [
    "Nenhum filme automático",
    "Só chegam os filmes pedidos no Seerr."
   ],
   "gros": [
    "Os grandes sucessos",
    "Poucos filmes, só os imperdíveis."
   ],
   "succes": [
    "Os sucessos (recomendado)",
    "Filmes populares e bem avaliados."
   ],
   "large": [
    "Amplo, bombas incluídas",
    "Tudo o que está fazendo sucesso agora, mesmo mal avaliado. Muitos filmes (disco de 1 TB ou mais); as bombas que ninguém assistiu vão embora sozinhas depois de 3 semanas."
   ],
   "perso": [
    "Manter as minhas configurações atuais",
    "Ajustadas à mão na página Configurações."
   ]
  },
  "schema": {
   "LANGUE": {
    "label": "Idioma de filmes, séries e aplicativos",
    "aide": "O idioma dos filmes, séries, legendas e apps, e da seleção inicial. Cada idioma tem suas rádios e seus canais de TV gratuitos (os do país; nenhum conhecido para o Reino Unido). Autores seguidos e canais do YouTube: seleção francesa ou inglesa; os outros idiomas recebem a inglesa. Uma mudança vale daqui para a frente: o que já está fica como está.",
    "choix": {
     "fr": "Français: versão francesa, rádios e canais de TV da França, autores em francês",
     "en": "English: versão em inglês ou original, rádios, canais de TV e autores em inglês",
     "de": "Deutsch: dublagem alemã (senão original legendado), rádios e canais de TV alemães",
     "es": "Español: dublagem espanhola (senão original legendado), rádios e canais de TV espanhóis",
     "it": "Italiano: dublagem italiana (senão original legendado), rádios e canais de TV italianos",
     "pt-BR": "Português (Brasil): dublagem brasileira (senão original legendado), rádios e canais de TV brasileiros"
    }
   },
   "VPN_PROVIDER": {
    "label": "Provedor de VPN",
    "aide": "A VPN é um serviço pago que esconde o endereço da casa: os downloads passam por ela, nunca diretamente. A conta é contratada com o provedor. O “redirecionamento de portas” acelera os downloads e ajuda a compartilhar. Trocar interrompe os downloads por um minuto.",
    "choix": {
     "private internet access": "⭐ Private Internet Access: redirecionamento de portas, aparelhos ilimitados, ~90 países (recomendado)",
     "protonvpn": "⭐ Proton VPN: redirecionamento de portas (plano Plus), empresa suíça e auditada, 10 aparelhos, ~120 países",
     "privatevpn": "PrivateVPN: redirecionamento de portas, 10 aparelhos, ~60 países",
     "surfshark": "Surfshark: SEM redirecionamento de portas, aparelhos ilimitados, ~100 países",
     "nordvpn": "NordVPN: SEM redirecionamento de portas, 10 aparelhos, ~120 países",
     "expressvpn": "ExpressVPN: SEM redirecionamento de portas, de 8 a 14 aparelhos, ~105 países",
     "windscribe": "Windscribe: sem redirecionamento automático, aparelhos ilimitados, ~70 países",
     "fastestvpn": "FastestVPN: SEM redirecionamento de portas, 10 aparelhos, ~50 países",
     "vpn unlimited": "VPN Unlimited (KeepSolid): certificados a instalar à mão (manual 4.12)"
    }
   },
   "VPN_USER": {
    "label": "Usuário da VPN"
   },
   "VPN_PASSWORD": {
    "label": "Senha da VPN"
   },
   "JELLYFIN_PROFILES": {
    "label": "Perfis compartilhados do Jellyfin sem senha",
    "aide": "Cartões clicáveis na tela inicial do Jellyfin, sem senha. Separados por espaços. Vazio = nenhum."
   },
   "FAMILLE_MEMBRES": {
    "label": "Perfis preparados na instalação (Jellyfin e Navidrome)"
   },
   "SOURDS_MALENTENDANTS": {
    "label": "Modo para pessoas surdas ou com deficiência auditiva"
   },
   "SOURDS_PROFILS_JELLYFIN": {
    "label": "Perfis do Jellyfin com legendas permanentes"
   },
   "OPENSUBTITLES_USER": {
    "label": "Conta do OpenSubtitles (opcional)"
   },
   "OPENSUBTITLES_PASSWORD": {
    "label": "Senha do OpenSubtitles"
   },
   "WEATHER_CITY": {
    "label": "Cidade para o tempo (página inicial)",
    "aide": "Vazio = sem previsão do tempo."
   },
   "HOMER_LOGO": {
    "label": "Logo da página inicial",
    "aide": "O logo no canto superior esquerdo da página inicial. O ícone da aba e do app continua sendo o logo fixo.",
    "choix": {
     "anime": "🏴‍☠️ Bandeira ao vento: tremula suavemente (recomendado)",
     "fixe": "Logo fixo: a fita cassete e os ossos cruzados",
     "anime-svg": "Bandeira ao vento, alta definição: mais nítida em tamanho grande, mas mais pesada (evitar num PC ou numa TV antigos)"
    }
   },
   "PLEX": {
    "label": "Plex, além do Jellyfin ou no lugar dele",
    "aide": "O Jellyfin é recomendado: gratuito, sem conta, já configurado, com apps gratuitos e caprichados para TV, celular e tablet. O Plex, para uma família que já o conhece, exige uma conta plex.tv e é em parte pago (Plex Pass). O Jellyfin continua sempre nos bastidores. Primeira visita ao Plex: reivindicar o servidor com a sua conta.",
    "choix": {
     "non": "Só Jellyfin (recomendado)",
     "complement": "Os dois: Plex além do Jellyfin",
     "remplace": "Plex em destaque: no lugar do Jellyfin na página inicial"
    }
   },
   "AIRSONIC": {
    "label": "Airsonic-Advanced, além do Navidrome ou no lugar dele",
    "aide": "O Navidrome é recomendado: leve, moderno, já configurado. O Airsonic-Advanced acrescenta os podcasts, mas é mais pesado (~400 MB) e evolui devagar. O Navidrome continua sempre nos bastidores.",
    "choix": {
     "non": "Só Navidrome (recomendado)",
     "complement": "Os dois: Airsonic-Advanced além do Navidrome",
     "remplace": "Airsonic em destaque: no lugar do Navidrome na página inicial"
    }
   },
   "ALERTES_NTFY": {
    "label": "Avisos nos celulares (app ntfy)"
   },
   "CAPITAINE_EMAIL": {
    "label": "E-mail do capitão (opcional)",
    "aide": "Para o link “Esqueceu a senha?” e para enviar livros aos leitores digitais. O navio escreve por esta caixa de e-mail: a maioria dos provedores funciona (Gmail, Yahoo, iCloud, GMX…), menos Outlook e Proton.",
    "si_vide": "⚠️ Sem e-mail: “Esqueceu a senha?” só pelos celulares, e nada de envio de livros aos leitores digitais (Kindle, PocketBook) pelo Convés."
   },
   "SMTP_SERVEUR": {
    "label": "Servidor de envio de e-mails (SMTP)",
    "aide": "Vazio = deduzido a partir do endereço (grandes provedores). Só para outro provedor: o servidor SMTP dele, porta 465 = SSL, senão STARTTLS."
   },
   "SMTP_COMPTE": {
    "label": "Conta do servidor de e-mail",
    "aide": "Vazio = o endereço do capitão (o caso comum). Os e-mails saem desta conta para o capitão."
   },
   "SMTP_MOT_DE_PASSE": {
    "label": "Senha da caixa de e-mail, para enviar",
    "aide": "Gmail, Yahoo, iCloud: uma “senha de app”, não a de sempre (Gmail: myaccount.google.com/apppasswords). GMX, WEB.DE: antes, permitir o acesso POP3/IMAP. A cada mudança sai um e-mail de teste. Não é mais mostrada."
   },
   "AUTO_DOWNLOAD": {
    "label": "Downloads automáticos",
    "aide": "Filmes de sucesso, álbuns dos artistas acompanhados, livros dos autores acompanhados: chegam sem precisar pedir. Desmarcado: só o que for pedido."
   },
   "BLOCKBUSTERS_ENABLED": {
    "label": "Filmes populares do momento"
   },
   "BLOCKBUSTERS_MIN_VOTES": {
    "label": "Filmes populares: número mínimo de votos",
    "aide": "Mais alto = menos filmes, só os grandes sucessos."
   },
   "BLOCKBUSTERS_MIN_RATING": {
    "label": "Filmes populares: nota mínima (de 10)"
   },
   "LIDARR_ARTISTS": {
    "label": "Artistas acompanhados",
    "aide": "Um nome por artista, separados por “|” (barra vertical). Chega a discografia inteira deles."
   },
   "BINDERY_AUTEURS": {
    "label": "Autores acompanhados",
    "aide": "Um nome por autor, separados por “|” (barra vertical). Os livros deles chegam sozinhos, e os próximos assim que saem. Um autor removido no Bindery não é adicionado de novo."
   },
   "PONT_LIVRES": {
    "label": "Livros no Convés",
    "aide": "O Convés é a página onde a família assiste, ouve e lê. A aba Livros do Convés: ler no navegador, enviar ao leitor digital, pedir um livro. Desativada, o Convés só mostra filmes, séries e música; os livros continuam no Calibre-Web."
   },
   "PONT_MUSIQUE": {
    "label": "Música no Convés",
    "aide": "A aba Música do Convés: álbuns, artistas, rádios e os cartões do Navidrome e do Lidarr. Desativada, o Convés não mostra mais música; ela continua no Navidrome."
   },
   "DEMO_MODE": {
    "label": "Pequena seleção de obras livres na hora (demo, ~1,7 GB)",
    "aide": "Algumas obras em domínio público, colocadas na instalação para descobrir o navio na hora. Desativar apaga essas obras (só elas). ⚖️ Fora as obras livres, o ArrMada não fornece nenhuma obra: só você escolhe o que sobe a bordo, e baixar uma obra protegida sem a autorização dos titulares dos direitos é ilegal, mesmo com VPN."
   },
   "CATALOGUE_LIBRE": {
    "label": "Obras livres de direitos, adicionadas aos poucos",
    "aide": "Filmes em domínio público (catálogo WikiFlix), música Creative Commons e clássicos da literatura, adicionados aos poucos, os mais conhecidos primeiro. 100 % legal, sem conta, sem VPN."
   },
   "TELECHARGEMENTS": {
    "label": "Downloads de obras protegidas (torrents, VPN obrigatória)",
    "aide": "Os filmes, séries, músicas e livros pedidos chegam por torrent, sempre através de uma VPN paga (um serviço que esconde o endereço da casa). Desmarcado: só os seus próprios arquivos, o NAS e as obras livres (apps de download removidos, os dados deles ficam). ⚖️ Baixar uma obra protegida sem a autorização dos titulares dos direitos é ilegal: você é o único responsável pelos seus pedidos."
   },
   "LIGHT_MODE": {
    "label": "Versão do servidor: completa ou leve",
    "aide": "Completa: uma senha só para tudo, o Convés, YouTube sem anúncios e monitoramento dos apps. Leve: para um PC antigo (cerca de 1 GB de memória a menos), mas uma senha por app, sem Convés e sem YouTube sem anúncios.",
    "choix": {
     "auto": "Automática: leve abaixo de 5,5 GB de memória, senão completa (recomendado)",
     "false": "Completa (8 GB recomendados)",
     "true": "Leve (PC antigo, 4 GB)"
    }
   },
   "TAILSCALE_ENABLED": {
    "label": "Acesso remoto (Tailscale)",
    "aide": "Abrir as páginas do servidor fora de casa, pelos aparelhos da sua conta Tailscale (app gratuito em cada aparelho), sem abrir nada no roteador."
   },
   "TAILSCALE_AUTHKEY": {
    "label": "Chave do Tailscale",
    "aide": "Recomenda-se uma chave permanente (começa com tskey-client-): manual do capitão, 3.7. Não é mais mostrada."
   },
   "ADRESSAGE_IP": {
    "label": "Endereço do servidor",
    "aide": "Fixo: as TVs e os celulares sempre encontram o servidor. Outra opção: reservar o endereço dele no roteador (manual do capitão, 3.5).",
    "choix": {
     "dhcp": "Dado pelo roteador (DHCP): pode mudar depois de uma queda de energia",
     "fixe": "Fixo: sempre o mesmo (recomendado)"
    }
   },
   "IP_FIXE": {
    "label": "Endereço fixo do servidor",
    "aide": "Vazio: o endereço recomendado mostrado acima. Um endereço já usado por outro aparelho é recusado."
   },
   "AVERT_IP_VU": {
    "label": "Aviso sobre o endereço dado pelo roteador: lido",
    "aide": "Marcado (botão “Entendi” do aviso): não aparece mais. Desmarcado: volta a aparecer."
   }
  }
 }
};

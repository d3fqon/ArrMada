// Textes de la page Réglages en allemand, espagnol, italien et portugais du Brésil (traduction automatique,
// relue au mieux). Posé dans reglages.html à la place du repère /*@PAGES_TR@*/ (script et démo).
// ui : clé = le texte français de la page ({0}, {1}… = parties variables) ; un texte absent s'affiche en anglais.
// msg : remplacements des bilans du serveur, mêmes rangs que MSG_EN ; schema : groupes et options (comme reglages/en.json) ;
// bilan : messages et remèdes du bilan du serveur (gabarits de BILAN_EN dans reglages.html).
// en : seulement les messages d'erreur renvoyés (en français) par app.py.
// gabarits : pour chaque clé à parties variables, son texte anglais (la page vérifie que les deux correspondent).
const TR = {
"de": {
"ui": {
"📂 Jeux, logiciels et tout ce que la bibliothèque n'affiche pas : dossier réseau « Telechargements » (lecture seule, compte admin).": "📂 Spiele, Programme und alles, was die Mediathek nicht zeigt: Netzwerkordner « Telechargements » (nur lesen, Konto admin).",
"Choisir une date et une heure à venir.": "Datum und Uhrzeit in der Zukunft wählen.",
"🎯 Freeleech sur {0} : prioritaire. Mis de côté le temps du freeleech : {1}.": "🎯 Freeleech bei {0}: Vorrang. Solange zurückgestellt: {1}.",
"🎯 Freeleech sur {0} : prioritaire.": "🎯 Freeleech bei {0}: Vorrang.",
"⏱️ Turbo temporaire jusqu'au {0}, puis retour à vos réglages.": "⏱️ Turbo auf Zeit bis {0}, danach wieder Ihre Einstellungen.",
"Remettre par défaut {0} réglage(s) {1} ?\n\n{2}\n\nGardés : comptes, mots de passe, noms et listes saisis, langue, VPN, réseau, disques et NAS. Rien ne change avant « Appliquer ».": "{0} Einstellung(en) {1} auf Standard zurücksetzen?\n\n{2}\n\nBehalten: Konten, Passwörter, eingegebene Namen und Listen, Sprache, VPN, Netzwerk, Festplatten und NAS. Nichts ändert sich vor „Anwenden“.",
"Nom du navire": "Name des Schiffs",
"Après « Appliquer », toutes les adresses changent : cette page se rouvrira sur <code>reglages.{0}.home<\/code>.": "Nach „Anwenden“ ändern sich alle Adressen: Diese Seite öffnet sich wieder unter <code>reglages.{0}.home<\/code>.",
"conseillé": "empfohlen",
"Aperçu du thème": "Vorschau des Themas",
"🧑 Adulte": "🧑 Erwachsen",
"Avatar": "Avatar",
"Prénom": "Vorname",
"Âge": "Alter",
"Retirer": "Entfernen",
"＋ Ajouter quelqu'un": "＋ Jemanden hinzufügen",
"Ajouter une adresse, puis Entrée": "Eine Adresse hinzufügen, dann Eingabe",
"Ajouter un nom, puis Entrée": "Einen Namen hinzufügen, dann Eingabe",
"＋ Ajouter": "＋ Hinzufügen",
"Sites publics en service ({0}) : ": "Öffentliche Seiten in Betrieb ({0}): ",
"en attente : injoignable pour l'instant": "wartet: gerade nicht erreichbar",
"Site fait pour le {0} : surtout des versions en {1}": "Seite für {0} gemacht: meist Fassungen auf {0}",
"surtout en {0}": "meist auf {0}",
"📱 Abonner un téléphone": "📱 Ein Handy abonnieren",
"Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: diesen QR-Code mit der Kamera scannen, die ntfy-App abonniert von selbst.",
"iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: in der ntfy-App auf „+“ tippen und den Namen einfügen",
"Cliquer pour copier": "Klicken zum Kopieren",
"👆 clic = copié": "👆 Klick = kopiert",
"✓ copié": "✓ kopiert",
"automatique": "automatisch",
"vide": "leer",
"{0} h à {1} h": "{0}:00 bis {1}:00 Uhr",
"👥 Gérer l'équipage": "👥 Besatzung verwalten",
"créer un compte, changer un mot de passe, activer ou désactiver quelqu'un": "ein Konto anlegen, ein Passwort ändern, jemanden ein- oder ausschalten",
"Tracker fait pour le {0} : surtout des versions en {1}": "Tracker für {0} gemacht: meist Fassungen auf {0}",
"🧪 Tester": "🧪 Testen",
"Lire la suite ▾": "Mehr lesen ▾",
"Réduire ▴": "Weniger ▴",
"de « {0} »": "von „{0}“",
"dans toutes les rubriques": "in allen Bereichen",
"{0} réglés tout seuls": "{0} von selbst eingestellt",
"{0} réglé tout seul": "{0} von selbst eingestellt",
"{0} réglé{1} par vous": "{0} von Ihnen eingestellt",
"↺ Valeurs par défaut de cette rubrique ({0})": "↺ Standard für diesen Bereich ({0})",
"↺ Tout remettre par défaut ({0} réglage(s), toutes les rubriques)": "↺ Alles auf Standard zurücksetzen ({0} Einstellung(en), alle Bereiche)",
"Au moins un compte : celui de la personne sourde ou malentendante (ou, pour un membre de la famille, la case 🦻 de 👥 Gérer l'équipage).": "Mindestens ein Konto: das der gehörlosen oder schwerhörigen Person (oder, für ein Familienmitglied, das Kästchen 🦻 in 👥 Besatzung verwalten).",
"✨ Le navire règle seul {0} réglages avancés. 🛠️ Expert pour les voir et les changer.": "✨ Das Schiff stellt {0} erweiterte Einstellungen selbst ein. 🛠️ Experte, um sie zu sehen und zu ändern.",
" · {0} changé{1} par vous : ": " · {0} von Ihnen geändert: ",
"↺ tout remettre en automatique": "↺ alles wieder auf automatisch",
"🎬 Films": "🎬 Filme",
"📺 Séries": "📺 Serien",
"🎵 Musique": "🎵 Musik",
"📖 Livres": "📖 Bücher",
"🧩 Le reste (système, téléchargements, applis)": "🧩 Der Rest (System, Downloads, Apps)",
"Disque des médias occupé à {0} %": "Medienfestplatte zu {0} % belegt",
"occupé": "belegt",
"✨ Libre": "✨ Frei",
"sur {0} · mesuré {1}": "von {0} · gemessen {1}",
"📊 Place sur les disques": "📊 Platz auf den Festplatten",
"Place totale {0}, dont {1} libres · nouveaux fichiers : {2} · {3} Go gardés libres par disque": "Gesamtplatz {0}, davon {1} frei · neue Dateien: {2} · {3} GB pro Festplatte frei gehalten",
"{0} libres sur {1}": "{0} frei von {1}",
"Stockage": "Speicher",
"❌ {0} panne{1}": "❌ {0} Störung(en)",
"⚠️ {0} point{1} à surveiller": "⚠️ {0} Punkt(e) im Auge behalten",
"Tout va bien": "Alles in Ordnung",
"Adulte": "Erwachsen",
"Tout le catalogue. Un mot de passe partout.": "Der ganze Katalog. Überall ein Passwort.",
"Grand ado": "Ältere Jugendliche",
"Ado": "Jugendlich",
"Enfant": "Kind",
"Tout-petit": "Kleinkind",
"Fermer": "Schließen",
"Dé = un dessin tiré au sort ; une photo se met plus tard, une fois le profil activé. ": "Würfel = eine zufällig gewählte Zeichnung; ein Foto lässt sich später setzen, sobald das Profil eingeschaltet ist. ",
"{0} : pas d'avatar, l'appli ne le permet pas.": "{0}: kein Avatar, die App erlaubt es nicht.",
"✨ Activer": "✨ Einschalten",
"✏️ Modifier": "✏️ Ändern",
"🔑 Mot de passe": "🔑 Passwort",
"Pour aujourd'hui seulement": "Nur für heute",
"➕ 30 min": "➕ 30 Min.",
"Désactiver {0} ?\n\nSes comptes sont bloqués mais gardés (historique, « Reprendre la lecture ») ; on peut le réactiver ensuite.": "{0} ausschalten?\n\nDie Konten werden gesperrt, aber behalten (Verlauf, „Weiterschauen“); sie lassen sich später wieder einschalten.",
"⏸️ Désactiver": "⏸️ Ausschalten",
"▶️ Réactiver": "▶️ Wieder einschalten",
"Supprimer définitivement {0} ?\n\nSes comptes de connexion, de films et de musique sont effacés, avec son historique. Irréversible.": "{0} endgültig löschen?\n\nDie Konten für Anmeldung, Filme und Musik werden mit ihrem Verlauf gelöscht. Das lässt sich nicht rückgängig machen.",
"🗑️ Supprimer": "🗑️ Löschen",
"Sous-titres toujours affichés": "Untertitel immer angezeigt",
"identifiant": "Benutzername",
" · profil préparé, pas encore activé": " · vorbereitetes Profil, noch nicht eingeschaltet",
" · désactivé": " · ausgeschaltet",
"aujourd'hui": "heute",
" (dont {0} min en plus)": " (davon {0} Min. extra)",
" · écoulé": " · aufgebraucht",
"Connexion": "Anmeldung",
"Films": "Filme",
"Musique": "Musik",
"👥 L'équipage": "👥 Die Besatzung",
"Chacun son compte : un identifiant, un mot de passe, ses films, sa musique et sa reprise de lecture. Le mot de passe du capitaine se change par « Mot de passe oublié ? » sur la page de connexion.": "Ein Konto pro Person: ein Benutzername, ein Passwort, eigene Filme, Musik und „Weiterschauen“. Das Passwort des Kapitäns ändert man mit „Passwort vergessen?“ auf der Anmeldeseite.",
"⚠️ Liste incomplète : ": "⚠️ Unvollständige Liste: ",
"⏳ Lecture des comptes…": "⏳ Konten werden gelesen…",
"Personne pour l'instant : ajoutez le premier membre de l'équipage.": "Noch niemand: das erste Besatzungsmitglied hinzufügen.",
"➕ Ajouter quelqu'un": "➕ Jemanden hinzufügen",
"Le prénom (ou le surnom) manque.": "Der Vorname (oder Spitzname) fehlt.",
"Prénom trop long, ou avec < >.": "Name zu lang oder mit < >.",
"Identifiant : lettres sans accent, chiffres, point, tiret (32 au plus), en minuscules.": "Benutzername: Kleinbuchstaben ohne Akzente, Ziffern, Punkt, Bindestrich (höchstens 32).",
"Cet identifiant est réservé.": "Dieser Benutzername ist reserviert.",
"Cet identifiant est déjà pris.": "Dieser Benutzername ist schon vergeben.",
"Année de naissance : quatre chiffres, entre 1900 et {0} (ou vide).": "Geburtsjahr: vier Ziffern, zwischen 1900 und {0} (oder leer).",
"8 caractères au moins.": "Mindestens 8 Zeichen.",
"Pas d'espace au début ni à la fin.": "Kein Leerzeichen am Anfang oder Ende.",
"Les deux mots de passe ne sont pas pareils.": "Die beiden Passwörter sind verschieden.",
"➕ Nouveau membre": "➕ Neues Mitglied",
"✨ Activer un profil": "✨ Ein Profil einschalten",
"✏️ {0}": "✏️ {0}",
"🔑 Mot de passe de {0}": "🔑 Passwort von {0}",
"▶️ Réactiver {0}": "▶️ {0} wieder einschalten",
"Qui": "Wer",
"Mot de passe": "Passwort",
"Vérifier": "Prüfen",
"Prénom ou surnom": "Vorname oder Spitzname",
"ex. Hélène": "z. B. Helene",
"Affiché dans les applis.": "Wird in den Apps angezeigt.",
"Identifiant de connexion": "Benutzername",
"Ce qu'on tape pour se connecter : en minuscules, sans accent. Le même pour la connexion, les films et la musique.": "Was man zum Anmelden eintippt: Kleinbuchstaben, ohne Akzente. Gleich für Anmeldung, Filme und Musik.",
"Changer l'identifiant renomme aussi ses comptes de films et de musique : son historique suit.": "Wer den Benutzernamen ändert, benennt auch die Film- und Musikkonten um: Der Verlauf geht mit.",
"Le visage du profil, dans Jellyfin (la télé aussi) et dans Le Pont : un dessin de la galerie (animaux, fantastique, sports, gourmandises…) ou une photo.": "Das Gesicht des Profils, in Jellyfin (auch am Fernseher) und im Deck: eine Zeichnung aus der Galerie (Tiere, Fantasy, Sport, Naschereien…) oder ein Foto.",
"Galerie introuvable : relancer le script.": "Galerie nicht gefunden: das Skript erneut starten.",
"🖼️ Changer…": "🖼️ Ändern…",
"🖼️ Choisir…": "🖼️ Auswählen…",
"Annuler ce choix": "Diese Wahl rückgängig machen",
"Chacun peut aussi le changer lui-même : Le Pont, Mes préférences.": "Jeder kann es auch selbst ändern: Das Deck, Meine Einstellungen.",
"Sans choix : un dessin tiré au sort, à changer quand on veut.": "Keine Wahl: eine zufällig gewählte Zeichnung, jederzeit änderbar.",
"Année de naissance (facultatif)": "Geburtsjahr (freiwillig)",
"ex. 2016": "z. B. 2016",
"Palier fixé par l'année de naissance : vider l'année pour le choisir à la main.": "Stufe durch das Geburtsjahr festgelegt: das Jahr leeren, um sie von Hand zu wählen.",
"Sans limite": "Keine Grenze",
"⏱️ Temps d'écran par jour (films et séries)": "⏱️ Bildschirmzeit pro Tag (Filme und Serien)",
"Compté pendant la lecture seulement (pas en pause), de 4 h du matin à 4 h du matin. Du temps en plus d'un clic sur sa carte (➕ 30 min).": "Nur während der Wiedergabe gezählt (nicht bei Pause), von 4 Uhr bis 4 Uhr. Extra-Zeit mit einem Klick auf der Karte (➕ 30 Min.).",
"🎬 Laisser finir le film ou l'épisode en cours (conseillé)": "🎬 Den laufenden Film oder die Folge zu Ende laufen lassen (empfohlen)",
"Rien n'est coupé en plein milieu ; le suivant ne démarre pas.": "Nichts wird mittendrin abgebrochen; das Nächste startet nicht.",
"⏹️ Couper tout de suite": "⏹️ Sofort beenden",
"La lecture s'arrête dès que le temps est écoulé, avec un message à l'écran.": "Die Wiedergabe stoppt, sobald die Zeit um ist, mit einer Meldung auf dem Bildschirm.",
"🦻 Sous-titres toujours affichés": "🦻 Untertitel immer angezeigt",
"Pour un membre sourd ou malentendant : ses films et épisodes s'ouvrent avec les sous-titres, même dans sa langue. Les autres membres ne sont pas concernés.": "Für ein gehörloses oder schwerhöriges Mitglied: Seine Filme und Folgen öffnen sich mit Untertiteln, auch in der eigenen Sprache. Die anderen Mitglieder sind nicht betroffen.",
"Le « Mode sourds et malentendants » n'est pas activé : seuls les sous-titres fournis avec le film s'afficheront. Il s'active en un clic à la fin de l'assistant (un sous-titre est alors cherché pour chaque film).": "Der „Modus für Gehörlose und Schwerhörige“ ist aus: Es werden nur die mit dem Film gelieferten Untertitel angezeigt. Er lässt sich am Ende des Assistenten mit einem Klick einschalten (dann wird für jeden Film ein Untertitel geholt).",
" Changer aussi le mot de passe": " Auch das Passwort ändern",
"8 caractères au moins. Le même pour la connexion, les films et la musique.": "Mindestens 8 Zeichen. Gleich für Anmeldung, Filme und Musik.",
"Encore une fois": "Noch einmal",
"🎲 En inventer un": "🎲 Eines ausdenken",
"🙈 Cacher": "🙈 Verbergen",
"👁️ Voir": "👁️ Zeigen",
"Enfant : ce mot de passe sert à la connexion et à la musique ; sur la télé, son profil de films s'ouvre sans mot de passe.": "Kind: Dieses Passwort gilt für Anmeldung und Musik; am Fernseher öffnet sich das Filmprofil ohne Passwort.",
"Un nouveau mot de passe est nécessaire : la musique avait été verrouillée à la désactivation.": "Ein neues Passwort ist nötig: Die Musik wurde beim Ausschalten gesperrt.",
"Identifiant": "Benutzername",
" (avant : {0})": " (vorher: {0})",
"📷 photo importée": "📷 importiertes Foto",
"🖼️ dessin choisi": "🖼️ gewählte Zeichnung",
"inchangé": "unverändert",
"🎲 tiré au sort": "🎲 zufällig gewählt",
" (né·e en {0}, suit les anniversaires)": " (geboren {0}, folgt den Geburtstagen)",
"Temps d'écran": "Bildschirmzeit",
"par jour": "pro Tag",
"coupé tout de suite": "sofort beendet",
"le film en cours se finit": "der laufende Film läuft zu Ende",
"sans limite": "keine Grenze",
"Sous-titres": "Untertitel",
"🦻 toujours affichés": "🦻 immer angezeigt",
"comme d'habitude": "wie üblich",
"Fait dans les trois applis : connexion (Authentik), films (Jellyfin) et musique (Navidrome). Quelques secondes.": "Erledigt in allen drei Apps: Anmeldung (Authentik), Filme (Jellyfin) und Musik (Navidrome). Ein paar Sekunden.",
"← Retour": "← Zurück",
"Annuler": "Abbrechen",
"Créer": "Anlegen",
"Activer": "Einschalten",
"Réactiver": "Wieder einschalten",
"Enregistrer": "Speichern",
"Suivant →": "Weiter →",
"✅ C'est fait": "✅ Erledigt",
"❌ Pas abouti": "❌ Nicht erledigt",
"Bienvenue à bord, {0} !": "Willkommen an Bord, {0}!",
"Comptes mis à jour : ": "Konten aktualisiert: ",
"Identifiant : ": "Benutzername: ",
"Mot de passe : ": "Passwort: ",
"✅ Copié": "✅ Kopiert",
"📋 Copier": "📋 Kopieren",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; sur la télé, choisir son profil dans Jellyfin, sans mot de passe.": "Notieren und weitergeben: Es wird nicht wieder angezeigt. Anmelden auf der üblichen Anmeldeseite; am Fernseher das Profil in Jellyfin wählen, ohne Passwort.",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; dans Jellyfin et Navidrome, le même identifiant et le même mot de passe.": "Notieren und weitergeben: Es wird nicht wieder angezeigt. Anmelden auf der üblichen Anmeldeseite; in Jellyfin und Navidrome derselbe Benutzername und dasselbe Passwort.",
"🦻 Chercher aussi un sous-titre pour chaque film ?": "🦻 Auch für jeden Film einen Untertitel holen?",
"Le « Mode sourds et malentendants » installe l'appli Bazarr : elle trouve un sous-titre pour chaque film et épisode, de préférence adapté (bruits, musique, qui parle). Seuls les membres cochés 🦻 les voient d'office. La page Réglages se relance pour l'installer (quelques minutes).": "Der „Modus für Gehörlose und Schwerhörige“ installiert die App Bazarr: Sie findet für jeden Film und jede Folge einen Untertitel, am liebsten einen angepassten (Geräusche, Musik, wer spricht). Nur die mit 🦻 angekreuzten Mitglieder sehen sie standardmäßig. Die Einstellungsseite läuft zum Installieren erneut (ein paar Minuten).",
"Activer le mode (puis « Appliquer »)": "Den Modus einschalten (dann „Anwenden“)",
"pas de réponse": "keine Antwort",
"Rien n'est perdu : corriger puis réessayer. Le journal : ": "Nichts geht verloren: korrigieren und erneut versuchen. Das Protokoll: ",
"← Corriger": "← Korrigieren",
"Terminé": "Fertig",
"⏳ Un instant…": "⏳ Einen Moment…",
"Connexion, films, musique : les comptes se mettent à jour.": "Anmeldung, Filme, Musik: Die Konten werden aktualisiert.",
" · {0} à surveiller": " · {0} im Auge behalten",
"✅ Tout est en ordre": "✅ Alles in Ordnung",
"Bilan du {0} · refait chaque matin": "Prüfung vom {0} · läuft jeden Morgen",
"Ouvrir la rubrique des réglages concernée": "Den passenden Einstellungsbereich öffnen",
"⚙️ Régler": "⚙️ Einstellungen",
"Réparation automatique : ": "Automatische Reparatur: ",
"Réparation…": "Wird repariert…",
"🔧 Réparer": "🔧 Reparieren",
"Ne plus signaler cet avertissement, pour un temps ou pour toujours": "Diese Warnung nicht mehr melden, eine Zeit lang oder für immer",
"🔕 Ignorer": "🔕 Ignorieren",
"Ne plus le signaler pendant :": "Nicht mehr melden für:",
" : ": ": ",
"🔔 Signaler à nouveau": "🔔 Wieder melden",
"🔍 Le détail : {0} points vérifiés": "🔍 Details: {0} Punkte geprüft",
" · 🔕 {0} avertissement{1} mis en sourdine": " · 🔕 {0} Warnung(en) stummgeschaltet",
"🔄 Mises à jour des applis": "🔄 Updates der Apps",
"⏳ mise à jour en cours": "⏳ Update läuft",
"copie de développement": "Entwicklungskopie",
"⬆️ {0} disponible": "⬆️ {0} verfügbar",
"✅ à jour": "✅ aktuell",
"pas encore vérifié": "noch nicht geprüft",
"Demander tout de suite à GitHub s'il y a une nouvelle version": "Jetzt bei GitHub fragen, ob es eine neue Version gibt",
"Recherche…": "Wird geprüft…",
"🔎 Vérifier": "🔎 Prüfen",
"Version {0}": "Version {0}",
"vérifié {0}": "geprüft {0}",
"Installation de la {0}…": "{0} wird installiert…",
"Démarrage…": "Startet…",
"↩️ Dernière mise à jour annulée": "↩️ Letztes Update zurückgenommen",
"❌ Dernière mise à jour pas aboutie": "❌ Letztes Update nicht abgeschlossen",
"✨ Nouveau : {0}": "✨ Neu: {0}",
"⬆️ Mettre à jour maintenant": "⬆️ Jetzt aktualisieren",
"Toutes les nouveautés ↗": "Alle Neuheiten ↗",
"Sauvegarde d'abord, 10 à 30 minutes, retour tout seul à la version actuelle si ça coince.": "Erst eine Sicherung, 10 bis 30 Minuten, automatische Rückkehr zur aktuellen Version, falls etwas schiefgeht.",
"✅ C'est la dernière version.": "✅ Das ist die neueste Version.",
"Installée {0}.": "Installiert {0}.",
"🔄 Mise à jour automatique : coupée": "🔄 Automatisches Update: aus",
"Déconseillé : un navire qui ne se met plus à jour garde ses défauts et ses failles.": "Nicht empfohlen: Ein Schiff, das sich nicht mehr aktualisiert, behält seine Fehler und Sicherheitslücken.",
"une semaine après chaque sortie": "eine Woche nach jeder Veröffentlichung",
"un mois après chaque sortie": "einen Monat nach jeder Veröffentlichung",
"{0} jours après chaque sortie": "{0} Tage nach jeder Veröffentlichung",
"La {0} a déjà raté une fois : elle ne sera pas retentée toute seule, cliquez sur « Mettre à jour » quand vous voulez.": "{0} ist schon einmal gescheitert: Es wird nicht automatisch erneut versucht, „Aktualisieren“ klicken, wann Sie wollen.",
"⏸️ Mise à jour automatique en pause jusqu'au {0}": "⏸️ Automatisches Update pausiert bis {0}",
"La {0} attend : elle s'installera la première nuit après la pause.": "{0} wartet: Es installiert sich in der ersten Nacht nach der Pause von selbst.",
"Ensuite, la {0} s'installera la nuit vers le {1}.": "Danach installiert sich {0} nachts gegen {1} von selbst.",
"Ensuite, reprise normale : {0}.": "Danach wieder normal: {0}.",
"▶️ Reprendre maintenant": "▶️ Jetzt fortsetzen",
"1 semaine": "1 Woche",
"1 mois": "1 Monat",
"3 mois": "3 Monate",
"⏸️ Suspendre la mise à jour automatique pendant…": "⏸️ Automatisches Update pausieren für…",
"Vous pourrez toujours mettre à jour à la main. Au-delà de quelques semaines, c'est déconseillé.": "Von Hand aktualisieren geht weiterhin. Mehr als ein paar Wochen: nicht empfohlen.",
"jusqu'au {0}": "bis {0}",
"🔄 Mise à jour automatique : {0}": "🔄 Automatisches Update: {0}",
"Sans rien faire, la {0} s'installera la nuit vers le {1}.": "Wenn Sie nichts tun, installiert sich {0} nachts gegen {1} von selbst.",
"La nuit, jamais le dimanche, avec sauvegarde et retour possible.": "Nachts, nie sonntags, mit Sicherung und möglicher Rückkehr.",
"⏸️ Suspendre…": "⏸️ Pausieren…",
"Version": "Version",
" (installée)": " (installiert)",
" (dernière)": " (neueste)",
"✅ Installée": "✅ Installiert",
"↩️ Revenir à la {0}": "↩️ Zurück zu {0}",
"⬆️ Installer la {0}": "⬆️ {0} installieren",
"📜 Autres versions : revenir en arrière": "📜 Andere Versionen: zurückgehen",
"Version d'avant la dernière mise à jour, gardée sur le serveur : {0}.": "Version von vor dem letzten Update, auf dem Server aufbewahrt: {0}.",
"Pas de résumé pour cette version.": "Keine Zusammenfassung für diese Version.",
"Notes de version complètes": "Vollständige Versionshinweise",
"Une sauvegarde est faite d'abord ; si la version choisie échoue, celle en place revient toute seule. Une ancienne version n'a pas forcément cette liste, mais « ⬆️ Mettre à jour » ramène toujours à la dernière.": "Zuerst wird eine Sicherung gemacht; scheitert die gewählte Version, kommt die aktuelle von selbst zurück. Eine ältere Version hat diese Liste vielleicht nicht, aber „⬆️ Aktualisieren“ bringt immer zur neuesten zurück.",
"Revenir à ArrMada {0}, plus ancienne que la {1} en place ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script de la {2} tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Les nouveautés venues après la {3} disparaissent. Si elle échoue, la {4} revient toute seule.": "Zurück zu ArrMada {0}, älter als die installierte {1}?\n\nZuerst wird eine Sicherung gemacht, der Download geprüft, dann läuft das Skript von {0} (10 bis 30 Min.; Apps falls nötig ein paar Minuten weg). Nach {0} hinzugekommene Funktionen verschwinden. Scheitert es, kommt {1} von selbst zurück.",
"Installer ArrMada {0} à la place de la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min). Si elle échoue, la {2} revient toute seule.": "ArrMada {0} statt {1} installieren?\n\nZuerst wird eine Sicherung gemacht, der Download geprüft, dann läuft das Skript (10 bis 30 Min.). Scheitert es, kommt {1} von selbst zurück.",
"Mettre ArrMada à jour, de la {0} à la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Si la nouvelle version échoue, l'ancienne revient toute seule.": "ArrMada von {0} auf {1} aktualisieren?\n\nZuerst wird eine Sicherung gemacht, der Download geprüft, dann läuft das Skript (10 bis 30 Min.; Apps falls nötig ein paar Minuten weg). Scheitert die neue Version, kommt die alte von selbst zurück.",
"Revenir à la version {0} (fichiers et réglages d'avant la dernière mise à jour), puis relancer le script ?": "Zurück zu Version {0} (Dateien und Einstellungen von vor dem letzten Update), dann das Skript erneut starten?",
"Automatiques, le dimanche à 4 h. ": "Automatisch, sonntags um 4 Uhr. ",
"nouvelle image": "neues Image",
"{0} appli{1} mise{2} à jour": "{0} App(s) aktualisiert",
"Appli": "App",
"Avant": "Vorher",
"Après": "Nachher",
"Relancer {0} ?": "{0} neu starten?",
"Relancer toutes les applis (deux à cinq minutes de coupure) ?": "Alle Apps neu starten (zwei bis fünf Minuten Ausfall)?",
"Arrêter qBittorrent tout de suite ?": "qBittorrent jetzt sofort stoppen?",
"🧰 Gestes à la demande": "🧰 Aktionen auf Abruf",
"Demande envoyée…": "Anfrage gesendet…",
"Dernière : {0}": "Zuletzt: {0}",
"disque du serveur": "Festplatte des Servers",
"disque USB ": "USB-Festplatte ",
"Aucune sauvegarde encore.": "Noch keine Sicherung.",
"💾 Sauvegarde": "💾 Sicherung",
"Sauvegarder maintenant": "Jetzt sichern",
"🔀 Serveur VPN": "🔀 VPN-Server",
"Lent ou port fermé : un autre serveur du même pays (1 min de coupure).": "Langsam oder Port geschlossen: ein anderer Server im selben Land (1 Min. Unterbrechung).",
"Changer de serveur": "Server wechseln",
"🧪 Tests complets": "🧪 Vollständige Tests",
"Toute la chaîne avec de vraies œuvres libres (~15 min : le navire repasse en entier, puis ~5 min de tests). Résultat en haut de la page.": "Die ganze Kette mit echten freien Werken (~15 Min.: das ganze Schiff läuft noch einmal durch, dann ~5 Min. Tests). Ergebnis oben auf der Seite.",
"Lancer les tests": "Tests starten",
"Relancer le script avec les tests complets (~15 min) ? Les services ne redémarrent que si quelque chose a changé.": "Das Skript mit den vollständigen Tests erneut starten (~15 Min.)? Dienste starten nur neu, wenn sich etwas geändert hat.",
"♻️ Réglages de ce navire": "♻️ Die Einstellungen dieses Schiffs",
"Pour installer un autre serveur identique (assistant, « Déjà un navire ? »). ⚠️ Mots de passe en clair : effacer après usage.": "Um einen gleichen Server aufzusetzen (Assistent, „Schon ein Schiff?“). ⚠️ Passwörter im Klartext: nach Gebrauch löschen.",
"⬇️ Télécharger": "⬇️ Herunterladen",
"Exporter les réglages": "Einstellungen exportieren",
"Économe": "Sparsam",
"Généreux": "Großzügig",
"Go": "GB",
"Estimation, d'après la qualité choisie : film ~1,4 Go en 720p léger, ~1 Go en DVD, ~2,5 Go en 720p, ~5 Go jusqu'en 1080p ; saison de 10 épisodes (~0,35 / 0,8 / 1,5 Go l'épisode) ; album ~350 Mo en FLAC, ~100 Mo en MP3 ; livre ~2 Mo.": "Schätzung nach gewählter Qualität: Film ~1,4 GB in leichtem 720p, ~1 GB in DVD, ~2,5 GB in 720p, ~5 GB bis 1080p; Staffel mit 10 Folgen (~0,35 / 0,8 / 1,5 GB pro Folge); Album ~350 MB in FLAC, ~100 MB in MP3; Buch ~2 MB.",
"~{0} films": "~{0} Filme",
"~{0} saisons": "~{0} Staffeln",
"~{0} à {1} albums": "~{0} bis {1} Alben",
"~{0} livres": "~{0} Bücher",
"720p léger": "leichtes 720p",
"qualité DVD": "DVD-Qualität",
"jusqu'à 1080p": "bis 1080p",
" (réglée à la main)": " (von Hand eingestellt)",
"films à succès : désactivés": "beliebte Filme: aus",
"films à succès notés {0}/10 et plus": "beliebte Filme ab Note {0}/10",
"douce": "sanft",
"normale": "normal",
"ferme": "streng",
"💽 Disques des médias : {0}": "💽 Medienfestplatten: {0}",
"💽 Taille des disques non mesurée": "💽 Größe der Medienfestplatte nicht gemessen",
"politique conseillée : ": "empfohlene Strategie: ",
" (disques de {0})": " (Festplatten von {0})",
" par prudence": " zur Sicherheit",
"ménage quand le disque passe {0} % ({1})": "Aufräumen, wenn die Festplatte {0} % überschreitet ({1})",
" (après « Appliquer »)": " (nach „Anwenden“)",
"Répartition du disque : {0} % en quotas": "Aufteilung der Festplatte: {0} % in Kontingenten",
" %": "%",
" · total {0} % ; le reste : marge des téléchargements et du ménage": " · insgesamt {0} %; der Rest: Platz für Downloads und Aufräumen",
"↺ Valeurs conseillées": "↺ Empfohlene Werte",
"Politique": "Strategie",
"Disques": "Festplatten",
"Qualité": "Qualität",
"Films à succès": "Beliebte Filme",
"Ménage": "Aufräumen",
"Quotas 🎬/📺/🎵/📖": "Kontingente 🎬/📺/🎵/📖",
"moins de 450 Go": "unter 450 GB",
"450 Go à 2 To": "450 GB bis 2 TB",
"2 à 4 To": "2 bis 4 TB",
"4 à 8 To": "4 bis 8 TB",
"8 To et plus": "8 TB und mehr",
"📋 Comparer les politiques": "📋 Strategien vergleichen",
"Doux": "Sanft",
"Ferme": "Streng",
"🧹 Intensité : {0}": "🧹 Stärke: {0}",
" (automatique, politique {0})": " (automatisch, Strategie {0})",
" — films jamais regardés supprimés au bout de {0} jours, films mal notés (sous {1}/10) supprimés au bout de {2} jours ; {3} suppressions au plus par passage, jamais un film arrivé depuis moins de {4} jours. Un réglage avancé changé à la main l'emporte.": " — nie angesehene Filme werden nach {0} Tagen gelöscht, schlecht bewertete (unter {1}/10) nach {2} Tagen; höchstens {3} Löschungen pro Durchgang, nie ein Film, der vor weniger als {4} Tagen kam. Eine von Hand geänderte erweiterte Einstellung hat Vorrang.",
"Mesure au prochain passage du ménage (toutes les 2 heures).": "Gemessen beim nächsten Aufräumdurchgang (alle 2 Stunden).",
"inconnu": "unbekannt",
"au-delà de son quota": "über seinem Kontingent",
"proche de son quota": "nahe an seinem Kontingent",
"dans son quota": "innerhalb seines Kontingents",
" · qualité légère": " · leichtere Qualität",
"Place de chaque sorte": "Platz jeder Art",
"disque à {0} % (ménage au-delà de {1} %), mesuré {2}": "Festplatte zu {0} % (Aufräumen über {1} %), gemessen {2}",
"Type de média": "Medienart",
"Occupé": "Belegt",
"Quota": "Kontingent",
"État": "Zustand",
"Adresse relevée au prochain passage du script.": "Adresse wird beim nächsten Skriptlauf gelesen.",
"prêtée par la box (DHCP)": "vom Router geliehen (DHCP)",
"fixe, posée par ArrMada": "fest, von ArrMada gesetzt",
"fixe, réglée à la main": "fest, von Hand gesetzt",
"Adresse du serveur : {0}": "Adresse des Servers: {0}",
"box": "Router",
"carte réseau": "Netzwerkkarte",
"L'ancienne adresse {0} répond encore, jusqu'au prochain redémarrage.": "Die alte Adresse {0} antwortet noch, bis zum nächsten Neustart.",
"📌 Passer en adresse fixe : {0}": "📌 Zu einer festen Adresse wechseln: {0}",
"J'ai compris, ne plus afficher": "Verstanden, nicht mehr zeigen",
"⚠️ La box prête son adresse au serveur : elle peut changer.": "⚠️ Der Router leiht dem Server seine Adresse: Sie kann sich ändern.",
"Après une coupure de courant, le serveur peut en recevoir une autre, et la maison ne le trouverait plus (applis des télés, adresses des services). Conseillé : une adresse fixe{0}, ou réserver {1} dans la box (manuel du capitaine, 3.5).": "Nach einem Stromausfall kann der Server eine andere bekommen, und das Haus fände ihn nicht mehr (Fernseh-Apps, Adressen der Dienste). Empfohlen: eine feste Adresse{0}, oder {1} im Router reservieren (Handbuch des Kapitäns, 3.5).",
"🟢 Inscriptions ouvertes en ce moment : ": "🟢 Gerade offene Anmeldungen: ",
"Souvent pour quelques jours seulement : s'inscrire vite, lire les règles du site (partage minimum, ratio), puis coller sa clé dans le champ du tracker ci-dessous.": "Oft nur für ein paar Tage: schnell anmelden, die Regeln der Seite lesen (Mindest-Seeding, Ratio), dann den Schlüssel unten ins Feld des Trackers einfügen.",
"🔒 Aucune inscription ouverte en ce moment.": "🔒 Gerade keine offenen Anmeldungen.",
"{0} trackers vérifiés {1} : {2} {3}, {4} sur invitation": "{0} Tracker geprüft {1}: {2} offen, {4} nur auf Einladung",
", {0} sans réponse claire": ", {0} unklar",
". Nouvelle vérification toutes les 6 heures ; une ouverture envoie une alerte.": ". Alle 6 Stunden erneut geprüft; eine Öffnung löst eine Warnung aus.",
"inscriptions ouvertes ↗": "Anmeldungen offen ↗",
"Ouvertes {0}": "Offen {0}",
"sur invitation": "nur auf Einladung",
"Fermées {0}": "Geschlossen {0}",
"état inconnu": "Zustand unbekannt",
"Un nombre, par exemple 1,25.": "Eine Zahl, zum Beispiel 1,25.",
"sans fin tant que le fichier est dans la bibliothèque": "endlos, solange die Datei in der Bibliothek ist",
"{0} jours au plus": "höchstens {0} Tage",
"aucune": "keiner",
"Sur mesure": "Eigene",
"partage minimum {0} jours, puis ratio {1}, {2} ; réserve d'archive {3}": "Mindest-Seeding {0} Tage, dann Ratio {1}, {2}; Archivreserve {3}",
" ; torrents gratuits {0} ({1} par jour, {2} Go chacun au plus)": "; kostenlose Torrents {0} ({1} pro Tag, höchstens je {2} GB)",
"Gardés en premier dans l'archive : {0}.": "Zuerst im Archiv behalten: {0}.",
"En partage": "Seeding",
"torrents privés": "private Torrents",
"Envoyé": "Gesendet",
"aux autres membres": "an andere Mitglieder",
"Reçu": "Empfangen",
"téléchargé": "heruntergeladen",
"🗃️ Réserve d'archive : {0} copie(s), {1} sur {2}": "🗃️ Archivreserve: {0} Kopie(n), {1} von {2}",
", {0} hors réserve (règle commune)": ", {0} außerhalb der Reserve (gemeinsame Regel)",
" — réduite : disque proche du seuil du ménage": " — verkleinert: Festplatte nahe der Aufräumschwelle",
"{0} j": "{0} T.",
"Ratio du compte {0}": "{0} Konto-Ratio",
"✏️ Indiquer le ratio du compte": "✏️ Konto-Ratio eintragen",
"Revenir au ratio calculé sur les torrents du navire": "Zurück zur aus den Torrents des Schiffs berechneten Ratio",
"↺ Effacer": "↺ Löschen",
"⚠️ {0} : ratio du compte {1} (indiqué {2}), sous le minimum du site ({3}).": "⚠️ {0}: Konto-Ratio {1} (eingetragen {2}), unter dem Minimum der Seite ({3}).",
"⚠️ {0} : ratio de vos torrents {1}, sous le minimum du site ({2}).": "⚠️ {0}: Ratio Ihrer Torrents {1}, unter dem Minimum der Seite ({2}).",
"C'est le ratio des seuls torrents du navire : le compte peut avoir du crédit en plus (bonus, Zen gagnés sur C411, crédit de départ). Lire son ratio sur le site et l'indiquer ici : il remplace ce calcul pendant 30 jours. Pour remonter : laisser partager (politique Généreux ou Archive, réserve d'archive), torrents gratuits et partage croisé.": "Das ist nur die Ratio der Torrents des Schiffs: Das Konto kann zusätzliches Guthaben haben (Bonus, auf C411 verdiente Zen, Startguthaben). Die Ratio auf der Seite ablesen und hier eintragen: Sie ersetzt diese Berechnung 30 Tage lang. Um wieder hochzukommen: teilen lassen (Strategie Großzügig oder Archiv, Archivreserve), kostenlose Torrents und Cross-Seeding.",
"{0} : ratio du compte ": "{0}: Konto-Ratio ",
"{0} (indiqué {1}, gardé 30 jours) ": "{0} (eingetragen {1}, 30 Tage behalten) ",
"pas indiqué (seul celui des torrents du navire est connu) ": "nicht eingetragen (nur die Ratio der Torrents des Schiffs ist bekannt) ",
"Règles de vos trackers": "Die Regeln Ihrer Tracker",
" (relevées le 20/12/2026 ; à vérifier sur chaque site, qui peut les changer)": " (notiert am 20.12.2026; auf jeder Seite zu prüfen, die sie ändern kann)",
"Tracker": "Tracker",
"Partage minimum": "Mindest-Seeding",
"Exigé par le site": "Von der Seite verlangt",
"Puis jusqu'au ratio": "Dann bis Ratio",
"Sans fin en bibliothèque": "Endlos in der Bibliothek",
"Ratio minimum": "Mindest-Ratio",
"Vos torrents": "Ihre Torrents",
"Particularités": "Besonderheiten",
"Remettre ce tracker aux valeurs communes": "Diesen Tracker auf die gemeinsamen Werte zurücksetzen",
"partage minimum": "Mindest-Seeding",
"ratio visé": "Ziel-Ratio",
"sans fin en bibliothèque": "endlos in der Bibliothek",
"automatique (oui)": "automatisch (ja)",
"automatique (non)": "automatisch (nein)",
"oui": "ja",
"non": "nein",
"ratio {0} ({1})": "Ratio {0} ({1})",
"partage croisé interdit : pas fait": "Cross-Seeding verboten: nicht gemacht",
"Zen": "Zen",
"points de bonus": "Bonuspunkte",
"Chaque tracker se règle à part (vide = réglage général ; jamais en dessous de la règle du site), puis « Appliquer ». ↺ remet un tracker au réglage général.": "Jeder Tracker wird einzeln eingestellt (leer = allgemeine Einstellung; nie unter der Regel der Seite), dann „Anwenden“. ↺ setzt einen Tracker auf die allgemeine Einstellung zurück.",
"Pour régler un tracker à part (partage, ratio visé, partage sans fin, comme pour les Zen de C411) : ": "Um einen Tracker einzeln einzustellen (Seeding, Ziel-Ratio, endloses Seeding, wie für Zen bei C411): ",
"✏️ Régler chaque tracker": "✏️ Jeden Tracker einstellen",
"Minimum": "Minimum",
"Au plus": "Höchstens",
"Archive": "Archiv",
"Gratuits": "Kostenlos",
"manque de place": "Platzmangel",
"jamais vu": "nie geschaut",
"vu une fois": "einmal geschaut",
"vu {0} fois": "{0}-mal geschaut",
"arrivé aujourd'hui": "heute gekommen",
"arrivé hier": "gestern gekommen",
"arrivé il y a {0} jours": "vor {0} Tagen gekommen",
"mal noté ({0}/10), jamais vu en {1} jours": "schlecht bewertet ({0}/10), in {1} Tagen nie geschaut",
"jamais vu en {0} jours": "in {0} Tagen nie geschaut",
"tests complets": "vollständige Tests",
"Maintenant": "Jetzt gerade",
"Aperçu": "Vorschau",
"Mode essai": "Probemodus",
"Ménage lancé à la main": "Von Hand gestartetes Aufräumen",
"Ménage automatique": "Automatisches Aufräumen",
"{0} titres supprimés, {1} libérés": "{0} Titel gelöscht, {1} freigegeben",
"{0} titre supprimé, {1} libérés": "{0} Titel gelöscht, {1} freigegeben",
"{0} titres partiraient, ≈ {1} gagnés": "{0} Titel würden gehen, ≈ {1} gewonnen",
"{0} titre partirait, ≈ {1} gagnés": "{0} Titel würde gehen, ≈ {1} gewonnen",
"rien à supprimer": "nichts zu löschen",
" · disque rempli à {0} % (le ménage commence à {1} % et s'arrête à {2} %)": " · Festplatte zu {0} % voll (Aufräumen beginnt bei {1} % und hört bei {2} % auf)",
"Voir la liste": "Liste ansehen",
"« Aperçu » montre ce que le ménage supprimerait maintenant et la place gagnée, sans rien toucher.": "„Vorschau“ zeigt, was das Aufräumen jetzt löschen würde und den gewonnenen Platz, ohne etwas anzufassen.",
"{0} remise(s) dans la bibliothèque": "{0} zurück in die Bibliothek",
"{0} partirai(en)t, {1}": "{0} würde(n) gehen, {1}",
"{0} retirée(s), {1}": "{0} entfernt, {1}",
"{0} attendent la fin de leur partage minimum ({1})": "{0} warten auf das Ende ihres Mindest-Seedings ({1})",
"{0} fichier(s) illisible(s)": "{0} unlesbare Datei(en)",
"Fichiers restés dans les téléchargements, {0} : ": "In den Downloads gebliebene Dateien, {0}: ",
" · {0} fichiers de la bibliothèque vérifiés": " · {0} Dateien der Bibliothek geprüft",
"🔍 Aperçu": "🔍 Vorschau",
"Lancer le ménage": "Aufräumen starten",
"Supprimer maintenant {0} élément(s), environ {1} ? Ils ne reviendront pas tout seuls (exclus des listes automatiques, plus surveillés).": "{0} Element(e) jetzt löschen, etwa {1}? Sie kommen nicht von selbst zurück (aus automatischen Listen ausgeschlossen, nicht mehr verfolgt).",
"Lancer le ménage maintenant, avec les règles ci-dessous ? Ce qui est supprimé ne reviendra pas tout seul. (Conseil : « Aperçu » d'abord.)": "Das Aufräumen jetzt starten, mit den Regeln unten? Was gelöscht wird, kommt nicht von selbst zurück. (Tipp: zuerst „Vorschau“.)",
"📥 Faire entrer sa collection": "📥 Ihre Sammlung hereinholen",
"Des films ou des séries sur un vieux disque ou un ordinateur ? Copiez-les dans le dossier réseau « Arrivages » (\\\\{0}\\Arrivages sous Windows, smb://{1}/Arrivages sur Mac, compte admin) : les films dans « Films », les séries dans « Series ». Puis « Analyser » : le navire reconnaît chaque titre, vous vérifiez, il range.": "Filme oder Serien auf einer alten Festplatte oder einem Computer? In den Netzwerkordner „Arrivages“ kopieren (\\\\{0}\\Arrivages unter Windows, smb://{0}/Arrivages auf einem Mac, Konto admin): Filme in „Films“, Serien in „Series“. Dann „Analysieren“: Das Schiff erkennt jeden Titel, Sie prüfen, es ordnet sie ein.",
"🔍 Analyser": "🔍 Analysieren",
" — déjà dans la bibliothèque": " — schon in der Bibliothek",
"— Le laisser dans « Arrivages » —": "— In „Arrivages“ lassen —",
" · {0} épisode(s)": " · {0} Folge(n)",
"Le nom du fichier ne suffit pas pour être sûr : vérifiez que c'est le bon titre.": "Der Dateiname reicht nicht für Gewissheit: prüfen, ob es der richtige Titel ist.",
"à vérifier": "zu prüfen",
"Pas reconnu : renommer le fichier « Titre (année) », puis relancer l'analyse.": "Nicht erkannt: die Datei in „Titel (Jahr)“ umbenennen, dann erneut analysieren.",
"{0} titre(s) trouvé(s), {1}. Le premier choix est le plus probable ; changez-le si besoin.": "{0} Titel gefunden, {1}. Die erste Wahl ist die wahrscheinlichste; bei Bedarf ändern.",
"📥 Faire entrer {0} titre{1}": "📥 {0} Titel hereinholen",
"Le dossier « Arrivages » n'existe pas encore : il apparaît au prochain « Appliquer ».": "Der Ordner „Arrivages“ existiert noch nicht: Er erscheint beim nächsten „Anwenden“.",
"Rien trouvé dans « Arrivages » ({0}).": "Nichts in „Arrivages“ gefunden ({0}).",
"{0} titre(s) resté(s) dans « Arrivages »": "{0} Titel in „Arrivages“ geblieben",
"films suivis": "verfolgte Filme",
"Paramètres → Général → Clé API": "Settings → General → API Key",
"séries suivies": "verfolgte Serien",
"artistes suivis": "verfolgte Künstler",
"comptes et ce que chacun a vu": "Konten und was jeder geschaut hat",
"Tableau de bord → Clés API → ＋": "Dashboard → API Keys → ＋",
"clé refusée": "Schlüssel abgelehnt",
"injoignable (adresse, port, machine éteinte ?)": "nicht erreichbar (Adresse, Port, Maschine aus?)",
"{0} compte(s)": "{0} Konto/Konten",
"{0} titre(s)": "{0} Titel",
"reprise interrompue": "Übernahme abgebrochen",
"{0} compte(s) retrouvé(s), {1} « vu » reposé(s)": "{0} Konto/Konten zugeordnet, {1} „geschaut“ wiederhergestellt",
", {0} en attente de leur fichier": ", {0} warten auf ihre Datei",
" · à créer dans l'Équipage : {0}": " · in der Besatzung anzulegen: {0}",
"{0} ajouté(s), {1} déjà là": "{0} hinzugefügt, {1} schon da",
", {0} raté(s)": ", {0} gescheitert",
"Adresse de l'ancien {0}": "Adresse des alten {0}",
"Clé API": "API-Schlüssel",
"Clé API de l'ancien {0} ({1})": "API-Schlüssel des alten {0} ({1})",
"Remplir l'adresse et la clé d'au moins une appli.": "Adresse und Schlüssel von mindestens einer App eintragen.",
"🧳 Reprendre une installation existante": "🧳 Eine bestehende Installation übernehmen",
"Radarr, Sonarr, Lidarr ou Jellyfin tournaient déjà sur une autre machine ? Donnez leur adresse et leur clé API (l'endroit où la trouver est indiqué sous chaque ligne) : le navire reprend les films, séries et artistes suivis, rapproche les comptes Jellyfin par leur nom et remet « vu » ce que chacun avait vu. Rien n'est effacé ni changé sur l'ancienne machine. Les fichiers eux-mêmes passent par le dossier « Arrivages », juste au-dessus.": "Radarr, Sonarr, Lidarr oder Jellyfin liefen schon auf einer anderen Maschine? Ihre Adresse und ihren API-Schlüssel angeben (wo man ihn findet, steht unter jeder Zeile): Das Schiff übernimmt die verfolgten Filme, Serien und Künstler, ordnet die Jellyfin-Konten nach Namen zu und markiert als „geschaut“, was jeder geschaut hatte. Auf der alten Maschine wird nichts gelöscht oder geändert. Die Dateien selbst kommen über den Ordner „Arrivages“, gleich darüber.",
"Aller chercher tout de suite les titres suivis qui manquent (ils se téléchargent : attention à la place sur le disque)": "Die fehlenden verfolgten Titel sofort holen (sie werden heruntergeladen: auf den Festplattenplatz achten)",
"🔌 Tester": "🔌 Testen",
"Reprendre maintenant les listes et ce qui a été vu ? Rien n'est changé sur l'ancienne machine.": "Die Listen und das Geschaute jetzt übernehmen? Auf der alten Maschine wird nichts geändert.",
"🧳 Reprendre": "🧳 Übernehmen",
"refusé par {0} (une copie aussi bonne est peut-être déjà là)": "abgelehnt von {0} (eine ebenso gute Kopie ist vielleicht schon da)",
"plus dans Arrivages": "nicht mehr in Arrivages",
"aucun épisode reconnu": "keine Folge erkannt",
"fichier refusé": "Datei abgelehnt",
"import interrompu": "Import abgebrochen",
"fiche introuvable": "Eintrag nicht gefunden",
"Faire entrer {0} titre(s) dans la bibliothèque ? Les fichiers quittent « Arrivages », sont renommés proprement et protégés du ménage automatique. Rien n'est téléchargé.": "{0} Titel in die Bibliothek aufnehmen? Die Dateien verlassen „Arrivages“, bekommen saubere Namen und sind vor dem automatischen Aufräumen geschützt. Nichts wird heruntergeladen.",
"30 minutes": "30 Minuten",
"1 jour": "1 Tag",
"2 semaines": "2 Wochen",
"pour toujours": "für immer",
"Éjecter le disque « {0} » ? Ses films et sa musique disparaissent des applis jusqu'à ce qu'il soit rebranché (rien n'est effacé).": "Die Festplatte „{0}“ auswerfen? Ihre Filme und Musik verschwinden aus den Apps, bis sie wieder angeschlossen ist (nichts wird gelöscht).",
"Éjection de « {0} » en cours…": "„{0}“ wird ausgeworfen…",
"Adresse du serveur : la nouvelle répond dès la fin du script, l'actuelle jusqu'au prochain redémarrage. Si l'annuaire (DNS) de la box ou d'appareils est réglé sur l'adresse actuelle, le changer ensuite.": "Adresse des Servers: Die neue antwortet, sobald das Skript fertig ist, die aktuelle bis zum nächsten Neustart. Ist das Adressbuch (DNS) des Routers oder der Geräte auf die aktuelle Adresse eingestellt, es danach ändern.",
"Appliquer {0} modifications ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "{0} Änderungen anwenden? Das Schiff aktualisiert sich (ein paar Minuten; Dienste starten nur neu, wenn die Änderung sie betrifft).",
"Appliquer 1 modification ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "1 Änderung anwenden? Das Schiff aktualisiert sich (ein paar Minuten; Dienste starten nur neu, wenn die Änderung sie betrifft).",
"Remplir d'abord le chemin du dossier.": "Zuerst den Ordnerpfad eintragen.",
"Chemin à corriger d'abord.": "Zuerst den Pfad korrigieren.",
"⏳ Recherche en cours…": "⏳ Suche läuft…",
"🔎 Chercher les partages du réseau": "🔎 Die Netzwerkfreigaben suchen",
"une dizaine de secondes": "etwa zehn Sekunden",
"{0} trouvé(s), {1}": "{0} gefunden, {1}",
"Trouve les dossiers partagés de la maison : NAS, box (Freebox…), ordinateurs.": "Findet die im Haus freigegebenen Ordner: NAS, Router, Computer.",
"Aucun partage trouvé sur le réseau local.": "Keine Freigabe im lokalen Netz gefunden.",
"Pas de réseau local (serveur loué ?) : rien à chercher.": "Kein lokales Netz (gemieteter Server?): nichts zu suchen.",
"Utiliser pour": "Verwenden für",
"Utiliser pour…": "Verwenden für…",
"ouvert à ": "offen für ",
"chemin à compléter": "Pfad zu ergänzen",
"⏳ Essai en cours (jusqu'à une minute)…": "⏳ Test läuft (bis zu einer Minute)…",
"✅ Accès vérifié": "✅ Zugriff geprüft",
"❌ Accès impossible": "❌ Kein Zugriff",
"Appliquer": "Anwenden",
"Appliquer ou annuler les modifications en attente, puis changer de langue.": "Die ausstehenden Änderungen anwenden oder verwerfen, dann die Sprache wechseln.",
"Aucune modification en attente": "Keine ausstehenden Änderungen",
"Bilan en cours…": "Prüfung läuft…",
"Caractères non permis.": "Zeichen nicht erlaubt.",
"Changer une option ci-dessus, puis « Appliquer ».": "Oben eine Option ändern, dann „Anwenden“.",
"Changé sur cette page": "Auf dieser Seite geändert",
"Chargement…": "Wird geladen…",
"Demande envoyée : vérification puis relance du script…": "Anfrage gesendet: Prüfung, dann erneuter Skriptlauf…",
"Dernière mise à jour,": "Letztes Update,",
"Disque USB": "USB-Festplatte",
"Disque interne": "Interne Festplatte",
"Disque du serveur seul. Pour plus de place : rubrique « Plus de place ».": "Nur die Festplatte des Servers. Für mehr Platz: Bereich „Mehr Platz“.",
"Entre": "Zwischen",
"et": "und",
"Format attendu : début-fin en heures, ex. 18-24.": "Erwartetes Format: Beginn-Ende in Stunden, z. B. 18-24.",
"Mise à jour en cours…": "Aktualisierung läuft…",
"La page se reconnecte toute seule.": "Die Seite verbindet sich von selbst wieder.",
"Le bilan se refait chaque matin. Les mises à jour passent le dimanche à 4 h. En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "Die Prüfung läuft jeden Morgen erneut. Updates kommen sonntags um 4 Uhr. Auf der Kommandozeile: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"Le script se relance pour les appliquer.": "Das Skript läuft erneut, um sie anzuwenden.",
"Le serveur tourne sans écran ni clavier : l'éteindre d'ici avant de le débrancher, de le déplacer ou de partir longtemps. Pour le rallumer : un appui sur le bouton marche du PC, tout redémarre seul en 3 minutes environ.": "Der Server läuft ohne Bildschirm und Tastatur: ihn von hier ausschalten, bevor man ihn absteckt, umstellt oder lange wegfährt. Zum Wiedereinschalten: den Einschaltknopf des PCs drücken, alles startet in etwa 3 Minuten von selbst neu.",
"Les réglages avancés sont choisis automatiquement.": "Erweiterte Einstellungen werden automatisch gewählt.",
"détails réglés tout seuls, rappelés en gris. Mode Expert pour les changer.": "von selbst eingestellte Details, grau angezeigt. Expertenmodus, um sie zu ändern.",
"Réglé tout seul :": "Von selbst eingestellt:",
"réglage avancé": "erweiterte Einstellung",
"réglages avancés": "erweiterte Einstellungen",
"Réglés tout seuls en mode Automatique. Mode Expert pour les changer.": "Im automatischen Modus von selbst eingestellt. Expertenmodus, um sie zu ändern.",
"aucun": "keine",
"NAS d'appoint": "Zusätzliches NAS",
"Non envoyé : ": "Nicht gesendet: ",
"Changer ce qu'on veut, puis « Appliquer » : le navire se met à jour tout seul en quelques minutes. Dans le doute, ne rien toucher : tout marche déjà.": "Ändern, was man will, dann „Anwenden“: Das Schiff aktualisiert sich in ein paar Minuten von selbst. Im Zweifel nichts anfassen: Alles funktioniert schon.",
"Page indisponible : ": "Seite nicht verfügbar: ",
"Redémarrer le serveur ? Tout est coupé environ 3 minutes, puis revient seul.": "Den Server neu starten? Alles ist etwa 3 Minuten weg und kommt dann von selbst zurück.",
"Revenir à la valeur par défaut (celle écrite dans le script)": "Zurück zum Standardwert (dem im Skript)",
"Réessayer": "Erneut versuchen",
"Réglage avancé : masqué en mode Automatique": "Erweiterte Einstellung: im automatischen Modus verborgen",
"Réglages du navire": "Einstellungen des Schiffs",
"Réservé aux administrateurs.": "Nur für Administratoren.",
"Tous les réglages sont visibles ; les réglages avancés sont marqués « avancé ».": "Alle Einstellungen sind sichtbar; erweiterte Einstellungen sind mit „erweitert“ markiert.",
"Valeur imposée au dernier lancement du script (ligne de commande) : elle l'emporte sur cette page": "Beim letzten Skriptlauf erzwungener Wert (Kommandozeile): Er hat Vorrang vor dieser Seite",
"a été personnalisé à la main :": "wurde von Hand angepasst:",
"ont été personnalisés à la main :": "wurden von Hand angepasst:",
"annuler": "verwerfen",
"avancé": "erweitert",
"bilan du": "Prüfung vom",
"démarrage…": "startet…",
"imposé au lancement": "beim Start erzwungen",
"lecture seule": "schreibgeschützt",
"modification en attente": "ausstehende Änderung",
"modifications en attente": "ausstehende Änderungen",
"modifié ici": "hier geändert",
"modifiée": "geändert",
"modifiées": "geändert",
"point en ordre": "Punkt in Ordnung",
"points en ordre": "Punkte in Ordnung",
"remettre par défaut": "auf Standard zurücksetzen",
"retour à la valeur par défaut": "zurück zum Standardwert",
"réglage avancé personnalisé": "angepasste erweiterte Einstellung",
"réglages avancés personnalisés": "angepasste erweiterte Einstellungen",
"tout remettre en automatique": "alles wieder auf automatisch",
"« Appliquer » lance la mise à jour du navire (quelques minutes).": "„Anwenden“ startet die Aktualisierung des Schiffs (ein paar Minuten).",
"Étape": "Schritt",
"Éteindre le serveur ? Films, musique, livres et pages d'administration seront coupés pour toute la maison.\n\nPour le rallumer : appuyer sur le bouton marche du PC.": "Den Server ausschalten? Filme, Musik, Bücher und Verwaltungsseiten sind dann für das ganze Haus weg.\n\nZum Wiedereinschalten: den Einschaltknopf des PCs drücken.",
"à corriger": "zu korrigieren",
"•••••• (inchangé)": "•••••• (unverändert)",
"← Accueil": "← Startseite",
"⏏️ Éjecter": "⏏️ Auswerfen",
"⏳ Application en cours": "⏳ Wird angewendet",
"⏳ En attente": "⏳ Wartet",
"⏳ Le serveur redémarre des services": "⏳ Der Server startet Dienste neu",
"En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "Auf der Kommandozeile: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"⚠️ Erreur d'affichage de la page": "⚠️ Anzeigefehler der Seite",
" — recharger la page ; si elle revient, la signaler (ArrMada, GitHub).": " — die Seite neu laden; kommt er wieder, ihn melden (ArrMada, GitHub).",
"⏳ Mise à jour en cours : ": "⏳ Update läuft: ",
"🔌 Demande d'extinction envoyée…": "🔌 Ausschaltanfrage gesendet…",
"🔌 Serveur": "🔌 Server",
"🔌 Éteindre": "🔌 Ausschalten",
"⚠️ Rien n'a été appliqué": "⚠️ Nichts wurde angewendet",
"⚠️ Toujours « Éjecter » un disque USB avant de le débrancher, et ne jamais toucher à son dossier ArrMada depuis un autre ordinateur : les applis perdraient la trace des films.": "⚠️ Eine USB-Festplatte immer erst „auswerfen“, bevor man sie absteckt, und nie ihren ArrMada-Ordner von einem anderen Computer aus anfassen: Die Apps würden die Filme aus den Augen verlieren.",
"✅ Réglages appliqués": "✅ Einstellungen angewendet",
"✨ Automatique": "✨ Automatisch",
"🛠️ Expert": "🛠️ Experte",
"❌ Échec": "❌ Gescheitert",
"🔄 Demande de redémarrage envoyée…": "🔄 Neustartanfrage gesendet…",
"🔄 Mode dernière version automatique, pour toutes les applis.": "🔄 Neueste Version automatisch, für alle Apps.",
"🔄 Redémarrer": "🔄 Neu starten",
"🩺 Refaire le bilan": "🩺 Prüfung erneut starten",
"disque du serveur d'abord": "zuerst die Festplatte des Servers",
"disques ajoutés d'abord": "zuerst die hinzugefügten Festplatten",
"NAS d'abord": "zuerst das NAS",
"le disque le plus libre d'abord": "zuerst die freieste Festplatte",
"tout sur le NAS": "alles auf das NAS",
"✅ branché": "✅ angeschlossen",
"⚪ débranché": "⚪ abgesteckt",
"⏏️ éjecté : peut être débranché": "⏏️ ausgeworfen: kann abgesteckt werden",
"❌ injoignable (NAS éteint, adresse ou réseau)": "❌ nicht erreichbar (NAS aus, Adresse oder Netzwerk)",
"⛔ écriture refusée : le compte du NAS n'a pas le droit d'écrire dans ce dossier": "⛔ Schreiben verweigert: Das NAS-Konto darf in diesen Ordner nicht schreiben",
"⛔ pas un dossier dédié : il contient autre chose que des médias d'ArrMada (indiquer un dossier vide)": "⛔ kein eigener Ordner: Er enthält mehr als ArrMada-Medien (einen leeren Ordner angeben)",
"Applis": "Apps",
"Tâches de fond": "Hintergrundaufgaben",
"Adresse du serveur": "Adresse des Servers",
"Page d'accueil": "Startseite",
"Santé des disques": "Gesundheit der Festplatten",
"Système": "System",
"Heure": "Uhrzeit",
"Mémoire": "Arbeitsspeicher",
"Alertes": "Warnungen",
"Les applis": "Die Apps",
"Internet et VPN": "Internet und VPN",
"Les disques": "Festplatten",
"Le serveur": "Der Server",
"Mémoire (RAM)": "Arbeitsspeicher (RAM)",
"Adresse IP": "IP-Adresse",
"français": "Französisch",
"allemand": "Deutsch",
"espagnol": "Spanisch",
"italien": "Italienisch",
"portugais du Brésil": "brasilianisches Portugiesisch",
"anglais": "Englisch",
"action inconnue": "unbekannte Aktion",
"adresse ou clé de {0} non valable": "Adresse oder Schlüssel von {0} ungültig",
"appli inconnue": "unbekannte App",
"applis manquantes": "Apps fehlen",
"aucun titre choisi": "kein Titel gewählt",
"aucune appli en mode dégradé à ce nom": "keine App im eingeschränkten Modus mit diesem Namen",
"aucune appli remplie": "keine App ausgefüllt",
"avertissement ou durée non permis": "Warnung oder Dauer nicht erlaubt",
"choix manquants": "Auswahl fehlt",
"choix non permis": "Auswahl nicht erlaubt",
"demande invalide": "ungültige Anfrage",
"disque inconnu ou non éjectable": "unbekannte Festplatte, oder sie lässt sich nicht auswerfen",
"durée non permise": "Dauer nicht erlaubt",
"export introuvable : le refaire": "Export nicht gefunden: erneut erstellen",
"identifiant invalide": "ungültige Kennung",
"image invalide": "ungültiges Bild",
"introuvable": "nicht gefunden",
"pas de réparation automatique pour ce code": "keine automatische Reparatur für diesen Code",
"refusé": "abgelehnt",
"rien à faire": "nichts zu tun",
"une mise à jour d'ArrMada est en cours": "ein ArrMada-Update läuft",
"une recherche ou un essai est déjà en cours": "eine Suche oder ein Test läuft schon",
"valeur non permise": "Wert nicht erlaubt",
"version non installable": "Version nicht installierbar",
"Clé API : ": "API-Schlüssel: ",
"Films et séries jusqu'à « {0} ».": "Filme und Serien bis „{0}“.",
"Jusqu'à « {0} », films non classés bloqués ; pas de mot de passe dans Jellyfin, plus simple sur la télé.": "Bis „{0}“, Filme ohne Einstufung gesperrt; kein Passwort in Jellyfin, einfacher am Fernseher.",
"Seulement « {0} » ; films non classés bloqués, pas de mot de passe dans Jellyfin.": "Nur „{0}“; Filme ohne Einstufung gesperrt, kein Passwort in Jellyfin.",
"moins de {0} ans": "unter {0} Jahren",
"{0} à {1} ans": "{0} bis {1} Jahre",
"{0} ans et plus": "ab {0} Jahren",
"Le bon palier se choisit tout seul, et change tout seul aux anniversaires ({0} ans ; {1}). Vide : choisir le palier ci-dessous.": "Die passende Stufe wird von selbst gewählt und ändert sich von selbst an Geburtstagen ({0} Jahre; {1}). Leer: die Stufe unten wählen.",
"{0} ans": "{0} Jahre",
"Sur c411.org, page Intégrations API : créer une clé en cochant « Torznab/RSS » et « Profil (lecture) », puis la mettre dans le réglage « C411 : clé API » (rubrique Téléchargements) et « Appliquer ».": "Auf c411.org, Seite API-Integrationen: einen Schlüssel mit den Häkchen „Torznab/RSS“ und „Profil (lecture)“ erstellen, dann in die Einstellung „C411: API-Schlüssel“ (Bereich Downloads) eintragen und „Anwenden“.",
"🔑 Votre clé C411 n'a pas le droit « Profil (lecture) » : le vrai ratio du compte et ses Zen ne peuvent pas être lus.": "🔑 Ihrem C411-Schlüssel fehlt das Recht „Profil (lecture)“: die echte Konto-Ratio und seine Zen können nicht gelesen werden.",
"🔑 C411 refuse la clé API (supprimée sur le site, ou mal recopiée).": "🔑 C411 lehnt den API-Schlüssel ab (auf der Seite gelöscht oder falsch abgeschrieben).",
" (solde insuffisant)": " (Guthaben unzureichend)",
"⛔ C411 bloque le téléchargement{0}.": "⛔ C411 sperrt das Herunterladen{0}.",
"Ses téléchargements sont en pause et ses recherches automatiques coupées ; le partage continue et rétablit le compte. Sur le site, les Zen s'échangent aussi contre du crédit (1 Zen = 1 Go).": "Seine Downloads sind pausiert und seine automatischen Suchen abgeschaltet; das Teilen geht weiter und bringt das Konto wieder ins Lot. Auf der Seite lassen sich Zen auch gegen Guthaben tauschen (1 Zen = 1 GB).",
"{0} Zen à dépenser": "{0} Zen zum Ausgeben",
" ({0} gagnés en tout)": " ({0} insgesamt verdient)",
"téléchargement bloqué": "Herunterladen gesperrt",
"téléchargement permis": "Herunterladen erlaubt",
"téléchargements gratuits en cours sur le site": "kostenlose Downloads gerade auf der Seite",
" ; C411 ne répond pas depuis {0}": "; C411 antwortet nicht seit {0}",
"🇫🇷 Compte C411 : ": "🇫🇷 C411-Konto: ",
"⚠️ {0} : ratio du compte {1} (lu sur le site {2}), sous le minimum du site ({3}).": "⚠️ {0}: Konto-Ratio {1} (von der Seite gelesen {2}), unter dem Minimum der Seite ({3}).",
"{0} (lu sur le site {1}) ": "{0} (von der Seite gelesen {1}) ",
" (lu {0}": " (gelesen {0}",
"ratio du compte {0} ({1} envoyés, {2} reçus, crédit compris)": "Konto-Ratio {0} ({1} gesendet, {2} empfangen, Guthaben eingerechnet)",
" (dernière lecture réussie {0}": " (letzte erfolgreiche Abfrage {0}",
"🎁 Torrents gratuits gardés : {0}, {1} pris sur {2}": "🎁 Behaltene kostenlose Torrents: {0}, {1} von {2} belegt",
"{0} peuvent partir ({1})": "{0} können weg ({1})",
"aucun ne peut partir : partage minimum en cours": "keiner kann weg: Mindestzeit läuft noch",
"Supprimer maintenant {0} torrents gratuits et leurs fichiers ({1}) ? Leur partage minimum est fait.": "Jetzt {0} kostenlose Torrents und ihre Dateien löschen ({1})? Ihre Mindestzeit ist erfüllt.",
"🧹 Nettoyer maintenant": "🧹 Jetzt aufräumen",
"≈ {0}, place pleine en {1} jours": "≈ {0}, Platz voll in {1} Tagen",
"📦 Place à prévoir selon la durée de garde": "📦 Platzbedarf je nach Aufbewahrungsdauer",
"Durée de garde": "Aufbewahrung",
"Place (estimation)": "Platz (Schätzung)",
"Ensuite": "Danach",
"Règle commune du palier": "Gemeinsame Regel der Stufe",
"Au moins 3 mois": "Mindestens 3 Monate",
"Au moins 6 mois": "Mindestens 6 Monate",
"Au moins 1 an": "Mindestens 1 Jahr",
"retirés après leur partage": "nach dem Teilen entfernt",
"Jusqu'à la place pleine": "Bis der Platz voll ist",
"les plus inactifs cèdent la place aux nouveaux": "die inaktivsten machen neuen Platz",
"Toujours (nettoyage à la main)": "Immer (von Hand aufräumen)",
"place pleine : plus aucun ajout": "Platz voll: nichts Neues mehr",
"🧹 Tout nettoyer": "🧹 Alles aufräumen",
"Catégorie « {0} » : supprimer maintenant {1} torrents gratuits et leurs fichiers ({2}) ? Leur partage minimum est fait.": "Kategorie „{0}“: jetzt {1} kostenlose Torrents und ihre Dateien löschen ({2})? Ihre Mindestzeit ist erfüllt.",
"🧹 Nettoyer": "🧹 Aufräumen",
"Catégorie": "Kategorie",
"Torrents": "Torrents",
"Place prise": "Belegt",
"Peut partir": "Kann weg",
"🎧 Livres audio et podcasts": "🎧 Hörbücher und Podcasts",
"📚 Livres et BD": "📚 Bücher und Comics",
"📰 Presse": "📰 Presse",
"🎮 Jeux vidéo": "🎮 Videospiele",
"💿 Applications": "💿 Anwendungen",
"🎓 Formation": "🎓 Kurse",
"🎤 Clips, concerts et spectacles": "🎤 Clips, Konzerte und Shows",
"⚽ Sport": "⚽ Sport",
"📡 Émissions TV": "📡 TV-Sendungen",
"🔞 Adulte": "🔞 Erwachsene",
"📦 Autre": "📦 Sonstiges",
"🎉 Tout C411 est gratuit en ce moment.": "🎉 Ganz C411 ist gerade kostenlos.",
"Mode « catégories variées » activé : les torrents du jour viennent des catégories que vous ne regardez pas.": "Modus „abwechselnde Kategorien“ aktiv: Die Torrents des Tages kommen aus den Kategorien, die Sie nicht ansehen.",
"Rien n'est compté comme reçu, tout l'envoi compte : le bon moment pour prendre aussi jeux, applications, presse ou sport, et varier le compte.": "Nichts zählt als empfangen, alles Gesendete zählt: der richtige Moment, auch Spiele, Anwendungen, Presse oder Sport zu nehmen und das Konto vielseitiger zu machen.",
"Désactiver": "Ausschalten",
" Puis « Appliquer » en bas de la page.": " Dann „Anwenden“ unten auf der Seite.",
"Choisir ceux qui entrent dans la bibliothèque (Jellyfin). Aucune place en plus, et le partage continue.": "Auswählen, welche in die Bibliothek (Jellyfin) kommen. Kein zusätzlicher Platz, und das Teilen geht weiter.",
"📥 Vers Jellyfin": "📥 Nach Jellyfin",
"— Ne pas le prendre —": "— Nicht nehmen —",
"Torrent gratuit terminé : il entre sans prendre de place en plus, et reste en partage.": "Fertiger kostenloser Torrent: Er kommt ohne zusätzlichen Platz hinein und wird weiter geteilt.",
"🎁 gratuit": "🎁 kostenlos",
"🎄 {0} : calendrier de l'Avent": "🎄 {0}: Adventskalender",
"Un cadeau par jour à ouvrir sur le site (Profile > Gifts) ; un jour manqué est perdu.": "Jeden Tag ein Geschenk auf der Website (Profile > Gifts); ein verpasster Tag ist verloren.",
"Pensez à ouvrir la case du jour sur le site.": "Denken Sie daran, das heutige Türchen auf der Website zu öffnen.",
"Ouvrir le site ↗": "Website öffnen ↗",
"C'est fait pour aujourd'hui": "Für heute erledigt",
"Plus cette année": "Dieses Jahr nicht mehr",
" (hors sites où vous êtes déjà)": " (außer den Seiten, auf denen Sie schon sind)",
", {0} où vous êtes déjà": ", {0} mit Ihrem Konto",
"déjà inscrit": "schon Mitglied",
"🔑 TorrentLeech refuse l'identifiant ou le mot de passe.": "🔑 TorrentLeech lehnt Benutzername oder Passwort ab.",
"À corriger dans « Trackers privés » ; prochain essai dans 24 heures sinon.": "In „Private Tracker“ korrigieren; sonst nächster Versuch in 24 Stunden.",
"🔑 TorrentLeech demande la double authentification.": "🔑 TorrentLeech verlangt die Zwei-Faktor-Authentifizierung.",
"Copier le jeton « Alt 2FA Token » de votre profil sur le site dans « Trackers privés ».": "Den „Alt 2FA Token“ aus Ihrem Profil auf der Website in „Private Tracker“ eintragen.",
"🔎 La page de profil de TorrentLeech a changé : compte illisible.": "🔎 Die Profilseite von TorrentLeech hat sich geändert: Konto nicht lesbar.",
"Les téléchargements ne sont pas touchés ; une mise à jour d'ArrMada réglera la lecture.": "Downloads sind nicht betroffen; ein ArrMada-Update behebt das Auslesen.",
"⚠️ TorrentLeech : {0} « hit and run » sur le compte.": "⚠️ TorrentLeech: {0} „Hit and Run“ auf dem Konto.",
"Des torrents retirés trop tôt : les remettre en partage (liste sur le site : Profile > H&R).": "Zu früh entfernte Torrents: wieder teilen (Liste auf der Website: Profile > H&R).",
"rien reçu pour l'instant, ratio infini ({0} envoyés)": "noch nichts empfangen, unendliches Verhältnis ({0} gesendet)",
"{0} points TL": "{0} TL-Punkte",
"aucun « hit and run »": "kein „Hit and Run“",
"classe {0}": "Klasse {0}",
"🎁 cadeau du jour pris ({0})": "🎁 heutiges Geschenk abgeholt ({0})",
" ; TorrentLeech ne répond pas depuis {0}": "; TorrentLeech antwortet nicht seit {0}",
"🌍 Compte TorrentLeech : ": "🌍 TorrentLeech-Konto: ",
"Communauté russe": "Russische Community",
"Communauté française": "Französische Community",
"Communauté allemande": "Deutsche Community",
"Communauté espagnole": "Spanische Community",
"Communauté italienne": "Italienische Community",
"Communauté brésilienne": "Brasilianische Community",
"International · livres": "International · Bücher",
"International · musique": "International · Musik",
"International": "International",
"Vos comptes": "Ihre Konten",
"Autres sites : toucher une carte pour ajouter son compte": "Weitere Seiten: Karte antippen, um Ihr Konto hinzuzufügen",
"⚠️ il manque : {0}": "⚠️ es fehlt: {0}",
"✏️ à appliquer": "✏️ noch anzuwenden",
"✅ compte renseigné": "✅ Konto eingetragen",
"🩺 Santé": "🩺 Gesundheit",
"🗄️ Stockage": "🗄️ Speicher",
"⚙️ Réglages": "⚙️ Einstellungen",
"Bilan": "Prüfbericht",
"état, mises à jour, sauvegarde": "Zustand, Updates, Sicherung",
"Serveur": "Server",
"redémarrer, éteindre": "neu starten, ausschalten",
"Place": "Platz",
"ce qui est pris, ce qui reste": "was belegt ist, was frei bleibt",
"Rubriques": "Rubriken",
"Une nouvelle version attend votre accord : un changement important a été repéré, l'appli reste donc comme elle est. « Installer » s'occupe de tout ; si la nouvelle version ne démarre pas, l'ancienne revient toute seule.": "Eine neue Version wartet auf Ihre Zustimmung: Eine wichtige Änderung wurde erkannt, die App bleibt daher, wie sie ist. „Installieren“ erledigt alles; startet die neue Version nicht, kommt die alte von selbst zurück.",
"{0} : nouvelle version {1}": "{0}: neue Version {1}",
"{0} : nouvelle version disponible": "{0}: neue Version verfügbar",
"Installée : {0}": "Installiert: {0}",
"⬆️ Installer": "⬆️ Installieren",
"sa façon de démarrer a changé": "die Art, wie sie startet, hat sich geändert",
"ses ports réseau ont changé": "ihre Netzwerkports haben sich geändert",
"ses dossiers de données ont changé": "ihre Datenordner haben sich geändert",
"son compte utilisateur a changé": "ihr Benutzerkonto hat sich geändert",
"c'est une version majeure, avec souvent des réglages qui changent": "es ist eine Hauptversion, bei der sich oft Einstellungen ändern",
"ses notes de version annoncent un changement à surveiller": "ihre Versionshinweise kündigen eine wichtige Änderung an",
"la nouvelle version ne démarrait pas : l'ancienne est revenue, avec ses réglages": "die neue Version startete nicht: Die alte ist zurück, mit ihren Einstellungen",
"Installer la nouvelle version de {0} ?\n\nElle attendait votre accord : {1}.\n\nL'appli redémarre pendant 1 à 2 minutes. Si elle ne repart pas, l'ancienne version revient toute seule, avec ses réglages.": "Die neue Version von {0} installieren?\n\nSie wartete auf Ihre Zustimmung: {1}.\n\nDie App startet 1 bis 2 Minuten lang neu. Kommt sie nicht wieder, kehrt die alte Version von selbst zurück, mit ihren Einstellungen.",
"Un bouton est proposé ? Il suffit. Sinon, les passages en gris sont des commandes à lancer dans un terminal, sur le serveur (manuel du capitaine, 6).": "Gibt es einen Knopf? Er genügt. Sonst sind die grauen Stellen Befehle, die in einem Terminal auf dem Server ausgeführt werden (Handbuch des Kapitäns, 6).",
"le reste attend votre accord": "der Rest wartet auf Ihre Zustimmung",
"retour à l'ancienne version pour certaines": "einige kehrten zur alten Version zurück",
"❌ échec": "❌ Fehler",
"Mise à jour en attente": "Update wartet",
"🎁 Comparer les quantités de torrents gratuits": "🎁 Mengen der kostenlosen Torrents vergleichen",
"Palier": "Stufe",
"Par jour": "Pro Tag",
"Taille de chacun": "Größe je Torrent",
"Place sur vos disques": "Platz auf Ihren Festplatten",
"Intensif": "Intensiv",
"🚀 C411 est entièrement gratuit : le palier Turbo peut valoir le coup.": "🚀 C411 ist komplett kostenlos: Die Turbo-Stufe könnte sich lohnen.",
"Il fait sauter les limites et le bridage qui préserve la bande passante aux heures de pointe (réglage « Quantité de torrents gratuits », puis « Appliquer »).": "Sie hebt die Grenzen und die Drosselung auf, die in Stoßzeiten Bandbreite freihält (Einstellung „Menge der kostenlosen Torrents“, dann „Anwenden“).",
"⚠️ Freeleech terminé, Turbo encore actif : la bande passante n'est plus préservée aux heures de pointe.": "⚠️ Freeleech vorbei, Turbo noch aktiv: In Stoßzeiten wird keine Bandbreite mehr freigehalten.",
"qBittorrent : reçus, envoyés, personnes servies": "qBittorrent: lädt, sendet, bediente Personen",
"pendant un freeleech": "während eines Freeleech",
"Maximum": "Maximum",
"8 à 16 To": "8 bis 16 TB",
"16 à 32 To": "16 bis 32 TB",
"32 To et plus": "32 TB und mehr",
"{0} Go au plus": "höchstens {0} GB",
"🔊 Langue des films et des séries": "🔊 Sprache der Filme und Serien",
"{0} (langue du navire)": "{0} (Sprache des Schiffs)",
"Version originale : la langue du tournage": "Originalfassung: die Sprache, in der gedreht wurde",
"La bande son lancée d'office. Si le film ne l'a pas, il joue celle qu'il a. L'autre reste à portée de main pendant la lecture (menu Audio).": "Die Tonspur, die von selbst startet. Hat der Film sie nicht, läuft die vorhandene. Die andere bleibt während der Wiedergabe griffbereit (Menü „Audio“).",
"💬 Sous-titres": "💬 Untertitel",
"Seulement si besoin (conseillé)": "Nur bei Bedarf (empfohlen)",
"Affichés quand on entend une autre langue que celle des sous-titres.": "Erscheinen, wenn eine andere Sprache als die der Untertitel zu hören ist.",
"🦻 Toujours affichés": "🦻 Immer eingeblendet",
"Pour un membre sourd ou malentendant, ou pour apprendre une langue.": "Für ein gehörloses oder schwerhöriges Mitglied, oder um eine Sprache zu lernen.",
"Jamais": "Nie",
"Le bouton CC permet de les afficher au cas par cas.": "Mit der CC-Taste lassen sie sich im Einzelfall einblenden.",
"Langue des sous-titres": "Sprache der Untertitel",
"⚠️ Le réglage « Films et séries avec deux bandes son » (rubrique Films et séries) est coupé : beaucoup de films n'auront que la langue du navire.": "⚠️ Die Einstellung „Filme und Serien mit zwei Tonspuren“ (Rubrik Filme und Serien) ist aus: Viele Filme haben dann nur die Sprache des Schiffs.",
"Les prochains films et épisodes sont pris de préférence avec deux bandes son (langue du navire et version originale). Ceux déjà là gardent les leurs.": "Neue Filme und Folgen werden bevorzugt mit zwei Tonspuren geholt (Sprache des Schiffs und Originalfassung). Vorhandene behalten ihre.",
"Langues": "Sprachen",
"version originale": "Originalfassung",
"sans sous-titres": "ohne Untertitel",
"sous-titres toujours affichés ({0})": "Untertitel immer eingeblendet ({0})",
"sous-titres si besoin ({0})": "Untertitel bei Bedarf ({0})",
"Ratio de chaque tracker": "Ratio jedes Trackers",
"Autres sources": "Andere Quellen",
"sans effet sur vos trackers": "ohne Einfluss auf Ihre Tracker",
"aucun torrent pour l'instant": "noch kein Torrent",
"ratio des torrents, visé : {0}": "Ratio der Torrents, Ziel: {0}",
"ratio du compte : {0}": "Ratio des Kontos: {0}",
"{0} torrent(s) · ⬆️ {1} · ⬇️ {2}": "{0} torrent(s) · ⬆️ {1} · ⬇️ {2}"
},
"msg": [
"alle $1 laufen",
"keine Fehler",
"keiner gescheitert",
"aktiv",
"antwortet",
"gut",
"pünktlich",
"synchronisiert",
"$1 % belegt",
"$1 frei",
"aktuell",
"letzter automatischer Neustart am",
"Warnung ignoriert bis",
"keine",
" um $1:$2",
" um $1"
],
"schema": {
"groupes": {
"Famille": {
"groupe": "Familie",
"resume": "Konten, Oberfläche, Anmeldeseite, Wetter, freigegebene Ordner"
},
"Films et séries": {
"groupe": "Filme und Serien",
"resume": "Qualität, Synchronfassungen, Erfolgsfilme"
},
"Musique": {
"groupe": "Musik",
"resume": "verfolgte Künstler, Qualität, Entdeckungen"
},
"Livres": {
"groupe": "Bücher",
"resume": "verfolgte Autoren"
},
"Sous-titres": {
"groupe": "Untertitel",
"resume": "Modus für Gehörlose und Schwerhörige"
},
"Alertes": {
"groupe": "Warnungen",
"resume": "die Handys benachrichtigen, wenn etwas schiefgeht, vergessenes Passwort"
},
"Entretien": {
"groupe": "Wartung",
"resume": "Updates, nächtlicher Neustart, Sicherung, Tests",
"note": "Die Aktionen auf Abruf (jetzt sichern, vollständige Tests, VPN-Server wechseln) stehen gleich darüber; das Aufräumen der Festplatten im Reiter Speicher."
},
"Quotas du disque": {
"groupe": "Festplatten-Kontingente",
"resume": "Platz für jede Medienart",
"note": "Der von jeder Art belegte Platz steht gleich darunter, alle 2 Stunden aktualisiert."
},
"Ménage du disque": {
"groupe": "Aufräumen der Festplatten",
"resume": "Platz schaffen: Vorschau, Regeln, Aufräumen von Hand"
},
"Plus de place": {
"groupe": "Mehr Platz",
"resume": "andere Festplatten, intern oder USB",
"note": "Zusätzlicher Platz für neue Downloads, zu dem des Servers dazu. Der Zusatzordner auf einem NAS wird im Bereich NAS eingestellt, gleich darunter."
},
"NAS": {
"groupe": "NAS",
"resume": "schon auf dem NAS liegende Sammlung, Zusatzordner",
"note": "Sammlung: Die schon auf dem NAS gespeicherten Filme, Serien und Musik erscheinen in den Apps und werden dort nie geändert oder gelöscht. Zusatzordner: ein eigener Ordner, in den auch neue Downloads gehen können, für mehr Platz."
},
"VPN des téléchargements": {
"groupe": "VPN für Downloads",
"resume": "Anbieter und Zugangsdaten",
"note": "Downloads gehen über dieses VPN hinaus, nie über die Verbindung des Hauses. ⭐ = Portweiterleitung: Torrents teilen viel besser. Vergleich: Handbuch des Kapitäns, 4.12."
},
"Sites de recherche": {
"groupe": "Suchseiten",
"resume": "für Downloads durchsuchte Seiten",
"note": "Die Liste der öffentlichen Seiten pflegt sich selbst. Hier: die Seiten, die auf jeden Fall bleiben sollen. Konten bei privaten Trackern: nächster Bereich."
},
"Trackers privés": {
"groupe": "Private Tracker",
"resume": "Konten bei privaten Trackern: mehr Quellen, bessere Qualität",
"note": "Ein privater Tracker ist eine Torrent-Seite nur auf Einladung, bei der man ein Konto hat. Nichts ist Pflicht: ein Konto bei einem Tracker? Seinen Schlüssel in sein Feld einfügen, er wird von selbst hinzugefügt. Schlüssel werden nie wieder angezeigt. ⚠️ Nie eine Einladung kaufen oder tauschen: überall verboten (die ganze Kette wird gesperrt) und oft Betrug. Jeder Torrent bleibt mindestens 14 Tage im Seeding, länger, wenn die Seite es verlangt, ohne zusätzlichen Platz: Details unter Teilen und Ratio."
},
"Partage et ratio": {
"groupe": "Teilen und Ratio",
"resume": "Teilen bei privaten Trackern, eine gute Ratio halten",
"note": "Eine gute Ratio ohne Schummeln: Alles Gezählte wurde wirklich gesendet. ⚠️ Nie Uploads vortäuschen (RatioMaster und Co.): Tracker erkennen es durch Abgleich der Statistiken aller und sperren."
},
"Connexion Internet": {
"groupe": "Internetverbindung",
"resume": "dem Haus Vorrang geben"
},
"Accès à distance": {
"groupe": "Fernzugriff",
"resume": "außer Haus schauen (Tailscale)"
},
"Réseau": {
"groupe": "Netzwerk",
"resume": "der Name des Schiffs, die Adresse des Servers im Haus"
},
"Modes": {
"groupe": "Modi",
"resume": "Sprache, Downloads, freie Werke, vollständige oder leichte Version"
}
},
"options": {
"FAMILLE_MEMBRES": {
"label": "Bei der Installation vorbereitete Profile (Jellyfin und Navidrome)",
"aide": "Ein Vorname (ohne Akzente und Leerzeichen) und ein Alter pro Person. Profile werden ausgeschaltet angelegt, nur einmal; eines zu entfernen löscht nichts. Um ein Konto anzulegen, einzuschalten oder zu ändern: Schaltfläche „👥 Besatzung verwalten“ oben in diesem Bereich."
},
"JELLYFIN_PROFILES": {
"label": "Gemeinsame Jellyfin-Profile ohne Passwort",
"aide": "Anklickbare Karten auf dem Startbildschirm von Jellyfin, ohne Passwort. Durch Leerzeichen getrennt. Leer = keine."
},
"JELLYFIN_MUSIC": {
"label": "Musik auch in Jellyfin",
"aide": "Standardmäßig hat die Musik ihre eigene App (Navidrome)."
},
"LANGUE": {
"label": "Sprache von Filmen, Serien und Apps",
"aide": "Die Sprache von Filmen, Serien, Untertiteln und Apps sowie der Startauswahl. Jede Sprache hat eigene Radios und kostenlose TV-Sender (die des Landes; für Großbritannien sind keine bekannt). Verfolgte Autoren und YouTube-Kanäle: französische oder englische Auswahl; die anderen Sprachen bekommen die englische. Eine Änderung gilt ab jetzt: Was schon da ist, bleibt, wie es ist.",
"choix": {
"fr": "Français: französische Fassung, Radios und TV-Sender aus Frankreich, französischsprachige Autoren",
"de": "Deutsch: deutsche Synchronfassung (sonst Original mit Untertiteln), deutsche Radios und TV-Sender",
"es": "Español: spanische Synchronfassung (sonst Original mit Untertiteln), spanische Radios und TV-Sender",
"it": "Italiano: italienische Synchronfassung (sonst Original mit Untertiteln), italienische Radios und TV-Sender",
"pt-BR": "Português (Brasil): brasilianische Synchronfassung (sonst Original mit Untertiteln), brasilianische Radios und TV-Sender",
"en": "English: englische oder Originalfassung, englischsprachige Radios, TV-Sender und Autoren"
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
"INTERFACE": {
"label": "Oberfläche der Familie",
"aide": "Das Deck: Filme, Serien, Musik, Wünsche und Downloads an einem Ort, über den Apps. Klassisch: eine Karte pro App, man muss wissen, welche man öffnet. Jeder kann zwischen beiden wechseln. Nicht in der leichten Version.",
"choix": {
"unifie": "Vereint: Das Deck, alles an einem Ort, statt der Startseite Homer (empfohlen)",
"classique": "Klassisch: die Startseite Homer, eine Karte pro Anwendung (Das Deck bleibt separat verfügbar)",
"sans": "Kein Deck (nichts installiert)"
}
},
"INVITE": {
"label": "Gastkonto ohne Passwort (Das Deck)",
"aide": "Eine Schaltfläche „Als Gast eintreten“ auf der Anmeldeseite: ansehen, anhören und lesen, was schon da ist, ohne etwas zu wünschen oder zu ändern, und nichts wird gespeichert. Für Freunde zu Besuch, nur im Haus."
},
"PONT_LIVRES": {
"label": "Bücher im Deck",
"aide": "Das Deck ist die Seite, auf der die Familie schaut, hört und liest. Der Reiter Bücher des Decks: im Browser lesen, an den E-Reader senden, ein Buch wünschen. Ausgeschaltet zeigt das Deck nur Filme, Serien und Musik; die Bücher bleiben in Calibre-Web."
},
"PONT_MUSIQUE": {
"label": "Musik im Deck",
"aide": "Der Reiter Musik des Decks: Alben, Künstler, Radios und die Karten von Navidrome und Lidarr. Ausgeschaltet zeigt das Deck keine Musik mehr; sie bleibt in Navidrome."
},
"THEME_CONNEXION": {
"label": "Anmeldeseite: Thema",
"aide": "Das Aussehen der Seite, auf der jeder Namen und Passwort eintippt. Schiff: das ursprüngliche Aussehen von ArrMada. Ein in Authentik von Hand gesetztes eigenes Stylesheet bleibt erhalten.",
"choix": {
"navire": "Schiff: Schatzkarte (aktuell)",
"brume": "Nebel: hell, sanft, goldene Laterne",
"lanterne": "Laterne: dunkel, Rauchglas",
"minuit": "Mitternacht: dunkel, Nachtblau und sanftes Violett",
"braise": "Glut: dunkel, Anthrazit und Glutorange",
"foret": "Wald: dunkel, Moosgrün und Minze",
"oled": "OLED: tiefes Schwarz, keine Farbe",
"epure": "Schlicht: einfach und neutral",
"aurore": "Polarlicht: dunkel, bewegtes Nordlicht, Milchglas",
"matrix": "Matrix: grüne Buchstaben regnen auf Schwarz",
"neige": "Schnee: Winternacht, fallender Schnee, Milchglas",
"citrouille": "Kürbis: Herbstdämmerung, fallende Blätter"
}
},
"THEME_SAISONS": {
"label": "Anmeldeseite: Themen der Jahreszeiten",
"aide": "Schnee an Weihnachten, Kürbisse an Halloween, ein Fisch am 1. April, dann zurück zum gewählten Thema. Von selbst, über Nacht."
},
"PONT_TORRENT_KIND": {
"label": "Vom Deck gelesener Torrent-Client",
"aide": "ArrMada installiert nur qBittorrent: ➕ VPN, Port, Aufräumen, Seeding und *Arr für Sie eingerichtet. Transmission oder Deluge: ➕ leichter; ➖ selbst zu installieren und anzubinden (VPN, Radarr, Sonarr…), Das Deck zeigt nur ihre Downloads. Dann auch seine Adresse unten angeben.",
"choix": {
"qbittorrent": "qBittorrent: von ArrMada installiert und eingerichtet (empfohlen)",
"transmission": "Transmission: sehr leicht, separat installiert",
"deluge": "Deluge: leicht, erweiterbar, separat installiert"
}
},
"PONT_TORRENT_URL": {
"label": "Adresse des Torrent-Clients (außer qBittorrent)",
"aide": "Nur für Transmission oder Deluge. Leer = das qBittorrent von ArrMada."
},
"BOUTON_ACCUEIL": {
"label": "Schaltfläche „Zurück zur Startseite“ in den Apps",
"aide": "Ein kleiner Reiter mit Piratenflagge am linken Rand der Apps (Jellyfin, Navidrome…) bringt mit einem Klick zur Startseite zurück."
},
"INVIDIOUS_INSCRIPTIONS": {
"label": "YouTube ohne Werbung (Invidious): Anmeldungen offen",
"aide": "Jeder kann dort ein Konto für seine Abos anlegen. Abwählen, sobald die Konten der Familie existieren."
},
"PARTAGE_LIVRES": {
"label": "Netzwerkordner „Livres“ (Bücher ablegen) und „Bibliothèque“ (sie lesen)",
"aide": "Ein Ordner „Livres“, um von einem Computer aus Bücher abzulegen: Sie landen von selbst in der Bibliothek. „Bibliothèque“: alle Bücher, nach Genre und Autor geordnet, schreibgeschützt. Adresse: \\\\machine.local\\Livres (Windows) oder smb://machine.local/Livres (Mac, Linux), Konto admin."
},
"PARTAGE_MUSIQUE": {
"label": "Netzwerkordner „Musique“ (schreibgeschützt, für VLC)",
"aide": "Die ganze Musik, von einem Computer aus zu öffnen (VLC…), ohne Gefahr, etwas zu löschen: \\\\machine.local\\Musique (Windows) oder smb://machine.local/Musique (Mac, Linux), Konto famille."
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
"AUTO_DOWNLOAD": {
"label": "Automatische Downloads",
"aide": "Erfolgsfilme, Alben verfolgter Künstler, Bücher verfolgter Autoren: Sie kommen, ohne dass man fragt. Nicht angekreuzt: nur, was gewünscht wird."
},
"QUOTAS_ACTIFS": {
"label": "Festplatten-Kontingente für Filme, Serien, Musik und Bücher",
"aide": "Jede Art bekommt ihren Teil der Festplatte. Nichts wird blockiert: Solange Platz ist, darf eine Art überziehen. Festplatte voll: Das Aufräumen beginnt bei denen über ihrem Teil."
},
"QUOTA_FILMS": {
"label": "🎬 Kontingent Filme",
"aide": "In % der Medienfestplatte (passt sich ihrer Größe von selbst an) oder in GB, je nach Einheit unten."
},
"QUOTA_SERIES": {
"label": "📺 Kontingent Serien"
},
"QUOTA_MUSIQUE": {
"label": "🎵 Kontingent Musik"
},
"QUOTA_LIVRES": {
"label": "📖 Kontingent Bücher",
"aide": "Bücher wiegen sehr wenig (tausend passen in 1 bis 3 GB): nie gelöscht, ihr Kontingent ist nur ein Richtwert."
},
"STOCKAGE_PROFIL": {
"label": "Speicher nach Festplattengröße",
"choix": {
"auto": "Automatisch: nach Festplattengröße (empfohlen)",
"mini": "Mini: unter 450 GB (alter Laptop, kleine SSD)",
"econome": "Sparsam: 450 GB bis 2 TB",
"normal": "Normal: 2 bis 4 TB",
"genereux": "Großzügig: 4 bis 8 TB",
"archive": "Archiv: 8 TB und mehr"
},
"aide": "Nach Festplattengröße. Kleine Festplatte: leichtere Qualität, um viele Titel zu behalten; große Festplatte: feineres Bild und mehr Filme. Stellt Kontingente, Qualität und Aufräumen auf einmal ein; ein von Hand geänderter Wert hat Vorrang."
},
"QUOTAS_UNITE": {
"label": "… Einheit der Kontingente",
"aide": "In %: insgesamt höchstens 100, nach Festplattengröße empfohlen (verbundene Schieberegler: einen zu bewegen verteilt den Rest auf die anderen). In GB: Jedes Kontingent wird einzeln eingestellt.",
"choix": {
"%": "% der Medienfestplatte",
"Go": "GB"
}
},
"QUOTA_ECONOME": {
"label": "Leichtere Qualität kurz vor dem Kontingent",
"aide": "Bei 90 % seines Kontingents kommt, was noch nicht heruntergeladen ist, leichter: Filme und Serien in DVD-Qualität (720p, wenn nicht gefunden), Musik in MP3. Schon Heruntergeladenes wird nicht ersetzt. Zurück zur normalen Qualität unter 75 %."
},
"QUOTA_MENAGE_FILMS": {
"label": "Filme über ihrem Kontingent aufräumen",
"aide": "Festplatte voll: Filme werden nur gelöscht, wenn sie über ihrem Kontingent liegen (Regeln oben). Aus: Das Aufräumen fasst Filme nur an, wenn die Festplatte kritisch ist."
},
"QUOTA_MENAGE_SERIES": {
"label": "Serien über ihrem Kontingent aufräumen",
"aide": "Festplatte voll: zuerst nie begonnene Serien, dann vor über einem Monat geschaute Staffeln, die ältesten zuerst. Eine in Sonarr mit „classique“ markierte Serie wird nie angefasst."
},
"QUOTA_MENAGE_MUSIQUE": {
"label": "Musik über ihrem Kontingent aufräumen",
"aide": "Festplatte voll: Alben, die niemand gehört hat, vor über 90 Tagen gekommen, nie die von verfolgten Künstlern."
},
"QUALITY_ALLOW_1080P": {
"label": "Download-Qualität",
"aide": "Automatisch: leichter auf einer kleinen Festplatte (mehr Filme auf wenig Platz), feiner auf einer großen. DVD-Qualität reicht auf einem durchschnittlichen Fernseher, einem Tablet oder einem Handy. Nie 4K und nie im Kino abgefilmte Kopien.",
"choix": {
"leger": "Kompaktes HD (~1-2,5 GB pro Film)",
"sd": "DVD-Qualität (~0,7-1,5 GB pro Film)",
"false": "HD 720p (~1,5-4 GB pro Film)",
"true": "Full HD 1080p (~4-10 GB pro Film)",
"auto": "Automatisch: nach Festplattenplatz (empfohlen)"
}
},
"VF_ONLY": {
"label": "Nur Synchronfassungen",
"aide": "Nur in die Sprache der Familie synchronisierte Fassungen; das Original mit Untertiteln wird beiseitegelassen."
},
"TAILLE_FICHIERS": {
"label": "Maximale Dateigröße",
"choix": {
"auto": "Nach Speicherstrategie (empfohlen)",
"non": "Keine Grenze: bis ~12 GB für einen Film"
},
"aide": "Automatisch: kleine Festplatte, kleine Dateien. In Mini ist ein 2-Stunden-Film höchstens ~2,6 GB groß und eine Folge ~1 GB; in Sparsam ~4,2 GB pro Film; darüber keine Grenze. Schon vorhandene Dateien bleiben."
},
"DEUX_LANGUES": {
"label": "Filme und Serien mit zwei Tonspuren",
"choix": {
"auto": "Automatisch: sobald ein Mitglied die Originalfassung oder eine andere Sprache hört (empfohlen)",
"true": "Immer",
"false": "Nie"
},
"aide": "Bei gleicher Qualität werden Fassungen bevorzugt, die die Sprache des Schiffs und die Originalfassung enthalten: Jeder wählt seine eigene (👥 Besatzung, Schritt Sprachen, oder das Menü „Audio“ während der Wiedergabe). Etwas größere Dateien. Was schon da ist, wird nicht neu heruntergeladen."
},
"QUALITE_SECOURS_1080P": {
"label": "1080p, wenn in der gewählten Qualität nicht gefunden",
"aide": "Letzter Ausweg (~4-10 GB pro Film), später durch die gewählte Qualität ersetzt, wenn sie erscheint. Aus: warten, auch wenn nie etwas heruntergeladen wird."
},
"SERIES_VO_SECOURS": {
"label": "Serien: Originalton mit Untertiteln, wenn die Synchronisation auf sich warten lässt",
"aide": "Eine Serie noch ohne Synchronfassung wechselt zum Original mit Untertiteln, statt monatelang zu warten. Sobald die Synchronfassung erscheint, nimmt sie von selbst ihren Platz ein."
},
"SERIES_VO_JOURS": {
"label": "… nach",
"unite": "Tagen"
},
"PREFER_HEVC": {
"label": "Kompaktere Dateien (HEVC)",
"aide": "~40 % weniger Platz bei gleicher Qualität; läuft auf allen neueren Geräten."
},
"BLOCKBUSTERS_ENABLED": {
"label": "Beliebte Filme des Moments",
"aide": "Beliebte und gut bewertete Filme, von selbst hinzugefügt. Aus: Kein Film kommt mehr von selbst; die Wünsche der Familie funktionieren weiter."
},
"BLOCKBUSTERS_MIN_VOTES": {
"label": "Beliebte Filme: Mindestzahl an Stimmen",
"aide": "Höher = weniger Filme, nur die größten Erfolge."
},
"BLOCKBUSTERS_MIN_RATING": {
"label": "Beliebte Filme: Mindestnote (von 10)"
},
"BLOCKBUSTERS_IMDB_POPULAR": {
"label": "Die Liste „IMDb Popular“ hinzufügen",
"aide": "Die 100 meistgesehenen Filme auf IMDb, ungefiltert: viel Volumen (Festplatte ab 1 TB)."
},
"SERIES_POPULAIRES": {
"label": "Beliebte Serien des Moments",
"aide": "Sehr beliebte neue Serien kommen von selbst: nur die erste Staffel, höchstens 2 pro Woche. Ihr Platz ist begrenzt, und die, die niemand beginnt, gehen wieder."
},
"SERIES_POPULAIRES_NOTE": {
"label": "Beliebte Serien: Mindestnote (von 10)"
},
"SERIES_POPULAIRES_POPULARITE": {
"label": "Beliebte Serien: Mindestbeliebtheit (von 100)",
"aide": "Von TVmaze gemessene Beliebtheit. Höher = nur die Serien, über die alle reden."
},
"SERIES_POPULAIRES_PAR_SEMAINE": {
"label": "Beliebte Serien: neue Serien pro Woche (höchstens)"
},
"SERIES_POPULAIRES_PLACE": {
"label": "Beliebte Serien: maximaler Platz",
"aide": "In % der Medienfestplatte oder in GB, je nach Einheit unten (in %: höchstens 90). Eigene Obergrenze für von selbst hinzugefügte Serien, innerhalb des Anteils der Serien (Reiter Speicher). Obergrenze erreicht: keine neue Serie, und das Aufräumen entfernt die am wenigsten geschauten."
},
"SERIES_POPULAIRES_PLACE_UNITE": {
"label": "… Einheit",
"choix": {
"%": "% der Medienfestplatte",
"Go": "GB"
}
},
"SERIES_POPULAIRES_MENAGE": {
"label": "Aufräumen der beliebten Serien",
"aide": "Nur von selbst hinzugefügte Serien (nie gewünschte). Eine Serie, die niemand begonnen hat, geht nach der Frist unten; Obergrenze überschritten: die am wenigsten geschauten zuerst. Eine in den letzten 14 Tagen geschaute Serie wird nie gelöscht."
},
"SERIES_POPULAIRES_JOURS": {
"label": "… eine Serie, die niemand begonnen hat, löschen nach",
"unite": "Tagen"
},
"TV_FREEBOX": {
"label": "Live-TV in Jellyfin (Freebox)",
"aide": "Die frei empfangbaren Sender und ihr Programmführer in Jellyfin, dank der Freebox. Andere Router bieten nichts Vergleichbares.",
"choix": {
"auto": "Automatisch: wenn eine Freebox erkannt wird",
"false": "Nie"
}
},
"TV_INTERNET": {
"label": "Live-TV über das Internet",
"aide": "Die wichtigsten frei empfangbaren Sender des Landes, mit Logos und Programmführer. Ein Sender, der nicht antwortet, wird bis zum nächsten Tag entfernt.",
"choix": {
"auto": "Automatisch: ohne Freebox",
"true": "Immer (zusätzlich zur Freebox)",
"false": "Nie"
}
},
"TV_INTERNET_TIERS": {
"label": "… mit Weiterverbreitungen durch Dritte",
"aide": "Für Sender ohne offenen offiziellen Stream (in Frankreich: TF1, France 2, M6…). Ein funktionierender offizieller Stream geht immer vor. Weniger stabil und von den Sendern nicht genehmigt."
},
"LIDARR_ARTISTS": {
"label": "Verfolgte Künstler",
"aide": "Ein Name pro Künstler, getrennt durch „|“ (senkrechter Strich). Ihre ganze Diskografie kommt."
},
"MUSIQUE_QUALITE_SUIVIS": {
"label": "Qualität für verfolgte Künstler",
"aide": "Nie 24 Bit (Hi-Res): 2- bis 3-mal schwerer, ohne hörbaren Unterschied.",
"choix": {
"flac": "FLAC, CD-Qualität (~300-400 MB pro Album; bis dahin MP3 320)",
"mp3": "Hochwertiges MP3 (~80-150 MB pro Album)"
}
},
"MUSIQUE_QUALITE_AUTRES": {
"label": "Qualität für andere Künstler",
"aide": "In Lidarr von Hand hinzugefügte Künstler. MP3: 256 bis 320 kb/s, nie darunter.",
"choix": {
"mp3": "Hochwertiges MP3 (~80-150 MB pro Album)",
"flac": "FLAC, CD-Qualität (~300-400 MB pro Album; bis dahin MP3 320)"
}
},
"DECOUVERTES": {
"label": "Musikalische Entdeckungen",
"aide": "Jede Woche Künstler nahe am Geschmack jeder Person und eine persönliche Playlist „Découvertes“."
},
"DECOUVERTES_PAR_SEMAINE": {
"label": "Entdeckungen pro Person und Woche"
},
"AUDIOMUSE": {
"label": "Klanganalyse der Musik (AudioMuse-AI)",
"aide": "Jede Nacht wird die Musik „angehört“: „Sofort-Mix“ ähnlich klingender Titel in Navidrome, Stimmungs-Playlists, Suche in freiem Text.",
"choix": {
"auto": "Automatisch: wenn die Maschine es schafft (AVX2, 4 Kerne, 12 GB)",
"true": "Immer (experimentell ohne AVX2, langsam auf einer kleinen Maschine)",
"false": "Nie"
}
},
"BINDERY_AUTEURS": {
"label": "Verfolgte Autoren",
"aide": "Ein Name pro Autor, getrennt durch „|“ (senkrechter Strich). Ihre Bücher kommen von selbst, und die nächsten, sobald sie erscheinen. Ein in Bindery entfernter Autor wird nicht wieder hinzugefügt."
},
"SOURDS_MALENTENDANTS": {
"label": "Modus für Gehörlose und Schwerhörige",
"aide": "Für jeden Film und jede Folge werden Untertitel geholt und standardmäßig angezeigt. Mit einer Freebox gibt es die Fernsehsender auch in einer untertitelten Fassung. Nur für eine Person: 👥 Besatzung verwalten, Kästchen „Untertitel immer angezeigt“."
},
"SOURDS_PROFILS_JELLYFIN": {
"label": "Jellyfin-Profile mit dauerhaften Untertiteln",
"aide": "Namen durch Leerzeichen getrennt (mindestens einer). Ein Familienmitglied stellt man besser einzeln ein: 👥 Besatzung verwalten (Bereich Familie), Kästchen „Untertitel immer angezeigt“; diese Einstellung hat Vorrang."
},
"OPENSUBTITLES_USER": {
"label": "OpenSubtitles-Konto (freiwillig)",
"aide": "Kostenloses Konto auf opensubtitles.com: viel mehr SDH-Untertitel."
},
"OPENSUBTITLES_PASSWORD": {
"label": "OpenSubtitles-Passwort"
},
"WHISPER": {
"label": "Vom Server geschriebene Untertitel (Whisper)",
"aide": "Wenn keine Seite einen Untertitel hat, schreibt der Server ihn selbst, indem er den Film anhört. Langsam (etwa die Länge des Films), ohne die Wiedergabe zu stören.",
"choix": {
"auto": "Automatisch: wenn die Maschine es schafft (AVX2, 4 Kerne, 12 GB)",
"true": "Immer (sehr langsam auf einer kleinen Maschine)",
"false": "Nie"
}
},
"WHISPER_MODELE": {
"label": "Whisper-Modell",
"choix": {
"auto": "Automatisch: je nach Maschine",
"base": "base: schnell, grob",
"small": "small: gutes Gleichgewicht",
"medium": "medium: genau, 3-mal langsamer"
}
},
"ALERTES_NTFY": {
"label": "Warnungen auf die Handys (App ntfy)",
"aide": "Ein geheimer Name: Die Warnungen des Servers (Ausfall, volle Festplatte…) erreichen die abonnierten Handys, mit der kostenlosen App ntfy. Leer = keine Warnungen."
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
"ALERTES_AUTRES": {
"label": "Andere Kanäle: E-Mail, Telegram, Discord…",
"aide": "Apprise-Adressen durch Leerzeichen getrennt, z. B. mailto://ich:app-passwort@gmail.com oder discord://ID/TOKEN (Liste: github.com/caronc/apprise/wiki). Dieselben Warnungen wie ntfy. Werden nie wieder angezeigt; „auf Standard zurücksetzen“ entfernt sie alle."
},
"MAJ_SURVEILLEES": {
"label": "Jede neue Version vor der Installation prüfen",
"aide": "Die Apps aktualisieren sich selbst. Eine riskante Version (große angekündigte Änderung) wartet auf Ihr Einverständnis: ein Klick unter „Gesundheit des Schiffs“ genügt. Eine App, die nicht neu startet, kehrt immer zu ihrer vorherigen Version zurück."
},
"ARRMADA_MAJ_AUTO": {
"label": "Neue ArrMada-Version von selbst installiert",
"aide": "Nachts, mit Sicherheitsnetz: erst eine Sicherung, und bei einem Problem von selbst zurück zur vorherigen Version. Eine Woche Wartezeit lässt Zeit, eine schlechte Version zu korrigieren. Pause: „⏸️ Pausieren“ in Gesundheit des Schiffs. „Nie“ wird nicht empfohlen: Das Schiff behielte seine Fehler und Sicherheitslücken.",
"choix": {
"7": "Eine Woche nach ihrer Veröffentlichung (empfohlen)",
"30": "Einen Monat nach ihrer Veröffentlichung",
"non": "Nie: Ich klicke selbst auf „Aktualisieren“ (nicht empfohlen)"
}
},
"REDEMARRAGE_AUTO": {
"label": "Nachts neu starten, wenn eine Systemkorrektur es verlangt",
"aide": "Manche Sicherheitskorrekturen wirken erst nach einem Neustart. Er geschieht nachts (3 Minuten), nie während eines Films."
},
"REDEMARRAGE_HEURE": {
"label": "Uhrzeit des nächtlichen Neustarts"
},
"SAUVEGARDE_AUTO": {
"label": "Automatische Sicherung jede Nacht (2:30 Uhr)",
"aide": "Konten, Verlauf, Einstellungen und Bücher: alles, was sich nicht erneut herunterladen lässt (keine Filme und keine Musik). Aufbewahrt 7 Tage, 4 Wochen und 6 Monate. ⚠️ Kopie ohne Geheimcode: Sie enthält die Passwörter. Die Festplatte, auf der sie liegt, ist wie ein Schlüsselbund aufzubewahren. Wiederherstellen: Handbuch des Kapitäns, 5.3."
},
"SAUVEGARDE_OU": {
"label": "Wo sie aufbewahren",
"choix": {
"auto": "Automatisch: zusätzliche USB-Festplatte, sonst zusätzliches NAS, sonst die Festplatte des Servers",
"usb": "Zusätzliche USB-Festplatte (Festplatte des Servers, wenn abgesteckt)",
"nas": "Zusätzliches NAS (Festplatte des Servers, wenn es aus ist)",
"serveur": "Festplatte des Servers: schützt vor Fehlern, nicht vor einem Festplattenausfall"
}
},
"SAUVEGARDE_DISTANTE": {
"label": "Zweite Kopie außer Haus (freiwillig)",
"aide": "Gegen Brand oder Einbruch. Ein restic-Repository über SFTP (Hetzner Storage Box, ein anderer Server: den von arrmada-sauvegarde cle-ssh gelieferten Schlüssel erlauben) oder rest:https://… Verschlüsselt (Schlüssel: arrmada-sauvegarde cle, in den Sicherungen im Haus aufbewahrt). Wird nie wieder angezeigt."
},
"CLEANUP_ENABLED": {
"label": "Automatisches Aufräumen, wenn sich die Festplatte füllt",
"aide": "Wenn die Festplatte fast voll ist, werden Filme und Serien von selbst gelöscht: die, die niemand schaut, die vernachlässigtsten zuerst. Was gehen würde, lässt sich vorab sehen: Ansicht Festplatten, „Aufräumen der Festplatten“."
},
"CLEANUP_INTENSITE": {
"label": "Stärke des Aufräumens",
"choix": {
"auto": "Automatisch: nach Speicherstrategie (empfohlen)",
"doux": "Sanft: behält lange (8 Monate ungeschaut, Flops unter 5/10)",
"normal": "Normal (3 Monate ungeschaut, Flops unter 5,5/10)",
"ferme": "Streng: erneuert den Katalog (2 Monate ungeschaut, Flops unter 6/10)"
},
"aide": "Kleine Festplatte: streng, der Platz erneuert sich, um Neues hereinzulassen. Große Festplatte: sanft, man behält. Stellt die Details des Aufräumens unten ein."
},
"CLEANUP_DRY_RUN": {
"label": "Probemodus (nichts wird gelöscht: Die Liste erscheint oben in diesem Bereich)"
},
"ORPHELINS_MENAGE": {
"label": "Verirrte Dateien in den Downloads: einsortiert, sonst entfernt",
"aide": "Manchmal bleiben Dateien in den Downloads, ohne in der Bibliothek zu sein: wenn möglich wieder einsortiert, sonst entfernt. Nie vor dem Ende des Teilens, das ein privater Tracker verlangt."
},
"FICHIERS_VERIF": {
"label": "Unlesbare Dateien: gefunden, entfernt und neu gesucht",
"aide": "Eine leere oder beschädigte Datei wird entfernt, und eine andere Fassung wird von selbst gesucht. Eine Datei, die keine App verfolgt, wird nur gemeldet."
},
"CLEANUP_THRESHOLD_PERCENT": {
"label": "Aufräumen ab",
"unite": "%"
},
"CLEANUP_TARGET_PERCENT": {
"label": "Aufhören, sobald wieder unter",
"unite": "%"
},
"CLEANUP_UNWATCHED_ENABLED": {
"label": "Nie geschaute Filme löschen"
},
"CLEANUP_UNWATCHED_DAYS": {
"label": "… nach",
"unite": "Tagen"
},
"CLEANUP_BAD_ENABLED": {
"label": "Schlecht bewertete, nie gesehene Filme löschen",
"aide": "Unabhängig vom Platz: Ein schlecht bewerteter Film, den niemand geschaut hat, geht nach der Frist unten."
},
"CLEANUP_BAD_RATING_THRESHOLD": {
"label": "… Note unter",
"unite": "/ 10"
},
"CLEANUP_BAD_MAX_AGE_DAYS": {
"label": "… nach",
"unite": "Tagen"
},
"CLEANUP_MIN_AGE_DAYS": {
"label": "Nie ein Film, der vor weniger als",
"unite": "Tagen kam"
},
"CLEANUP_MAX_DELETIONS": {
"label": "Höchstzahl gelöschter Filme pro Durchgang"
},
"CLEANUP_CLASSIC_RATING_THRESHOLD": {
"label": "Geschützte Klassiker: Note von mindestens",
"aide": "Ein Film, der gut bewertet und oft bewertet ist, ist ein „Klassiker“: Das Aufräumen fasst ihn nie an.",
"unite": "/ 10"
},
"CLEANUP_CLASSIC_VOTES_THRESHOLD": {
"label": "Geschützte Klassiker: Stimmen von mindestens"
},
"CLEANUP_CRITICAL_PERCENT": {
"label": "Warnung, wenn die Festplatte voll bleibt über",
"aide": "Nach dem kompletten Aufräumen: Warnung auf die Handys (Bereich Warnungen).",
"unite": "%"
},
"STOCKAGE_USB": {
"label": "Zusätzliche USB-Festplatten",
"aide": "Externe Festplatten oder SSDs (keine USB-Sticks: Sie würden schnell verschleißen). Zuerst auf der Festplatte einen Ordner namens ArrMada anlegen, ganz oben (nicht in einem anderen Ordner). ⚠️ Vor dem Abstecken immer „auswerfen“ (Karte Festplatten, oben), und ihren ArrMada-Ordner nicht von einem anderen Computer aus anfassen."
},
"STOCKAGE_NAS": {
"label": "Zusatzordner (beschreibbar): mehr Platz",
"aide": "Ein Ordner nur für ArrMada (nie der der Sammlung), in dem der Server schreiben und löschen darf. Kabelnetz empfohlen. Mit NFS: Freigabe mit Lesen/Schreiben ohne Zuordnung (Synology: Squash = „Keine Zuordnung“), Ordner für alle beschreibbar. „Testen“ prüft das Schreiben wie die Apps."
},
"STOCKAGE_NAS_SEUL": {
"label": "Alles auf das NAS (der Server behält nur die Konfiguration)",
"aide": "Filme, Serien und Musik gehen auf das NAS; was schon auf dem Server liegt, wandert nach und nach dorthin. Bücher bleiben auf dem Server. NAS aus: Medien nicht verfügbar, nichts wird gelöscht."
},
"STOCKAGE_NAS_PLACE": {
"label": "ArrMada auf dem NAS zugestandener Platz",
"aide": "Das Aufräumen zählt nur den Platz der Medien von ArrMada, nie Ihre Fotos oder Dokumente. 0 = kein Aufräumen wegen Platzmangels.",
"unite": "GB"
},
"STOCKAGE_PRIORITE": {
"label": "Wohin neue Dateien kommen",
"aide": "Schon gespeicherte Dateien bewegen sich nicht. Ohne Wirkung mit „Alles auf das NAS“.",
"choix": {
"interne": "Zuerst die Festplatte des Servers, dann hinzugefügte Festplatten (intern, USB), dann NAS",
"usb": "Zuerst hinzugefügte Festplatten, intern oder USB (hält die Festplatte des Servers frei)",
"nas": "Zuerst das NAS, dann hinzugefügte Festplatten, dann der Server",
"equilibre": "Die Festplatte mit dem meisten freien Platz"
}
},
"STOCKAGE_MARGE": {
"label": "Auf jeder Festplatte frei gehaltener Platz",
"unite": "GB"
},
"STOCKAGE_DISQUES_INTERNES": {
"label": "Andere interne Festplatten",
"aide": "Die anderen Festplatten der Maschine (zweite Festplatte eines gemieteten Servers, eine im PC hinzugefügte Festplatte) kommen zur Bibliothek: Eine leere Festplatte wird von selbst vorbereitet, eine Festplatte, die schon etwas enthält, wird nie angefasst (die Prüfung nennt den Befehl, um sie zu löschen und hinzuzufügen). Festplatten unter 120 GB werden ignoriert."
},
"NAS_FILMS": {
"label": "Sammlung: Filme",
"aide": "Am einfachsten: „🔎 Die Netzwerkfreigaben suchen“ oben. Sonst die Adresse des Ordners, zum Beispiel //nas/freigabe/filme. Leer = nichts."
},
"NAS_SERIES": {
"label": "Sammlung: Serien",
"aide": "Ein Ordner pro Serie."
},
"NAS_MUSIQUE": {
"label": "Sammlung: Musik"
},
"NAS_LIVRES": {
"label": "Sammlung: Bücher (in die Bibliothek des Schiffs kopiert)",
"aide": "Die Originale bleiben auf dem NAS; neue werden alle 10 Minuten kopiert."
},
"NAS_UTILISATEUR": {
"label": "NAS-Benutzername",
"aide": "Konto des NAS. Zu gebende Rechte: Lesen auf den Ordnern der Sammlung; Lesen, Schreiben und Löschen auf dem Zusatzordner. Leer = Gast (SMB, wenn das NAS es erlaubt). Mit NFS unnötig; mit SFTP Pflicht. „Testen“ neben jedem Ordner prüft das Konto und seine Rechte und sagt, was zu korrigieren ist."
},
"STOCKAGE_NAS_UTILISATEUR": {
"label": "Zusatzordner: anderes Konto (freiwillig)",
"aide": "Wenn der Zusatzordner einem anderen Konto als dem oben vorbehalten ist: hier dessen Benutzername und Passwort. Leer = das Konto oben. Mit NFS unnötig."
},
"STOCKAGE_NAS_MOT_DE_PASSE": {
"label": "Passwort dieses anderen Kontos",
"aide": "Wird nie wieder angezeigt. Leer lassen, um es zu behalten."
},
"NAS_MOT_DE_PASSE": {
"label": "NAS-Passwort",
"aide": "Leer lassen, um das aktuelle zu behalten; wird nie wieder angezeigt. SFTP ohne Passwort: den Schlüssel des Servers auf dem NAS hinzufügen (Befehl arrmada-nas etat)."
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
"label": "VPN-Benutzername",
"aide": "Oft etwas anderes als die E-Mail des Kontos. PIA: p1234567; Proton: Benutzername „OpenVPN / IKEv2“; NordVPN, Surfshark: „Service-Zugangsdaten“ im Kundenbereich."
},
"VPN_PASSWORD": {
"label": "VPN-Passwort"
},
"VPN_REGIONS": {
"label": "PIA-Regionen",
"aide": "Nahe an Frankreich = schneller."
},
"VPN_COUNTRIES": {
"label": "Länder",
"aide": "Namen auf Englisch: Netherlands, Switzerland…"
},
"VPN_PORT_FORWARDING": {
"label": "Portweiterleitung",
"aide": "Der erhaltene Port wird von selbst an qBittorrent übergeben."
},
"VPN_DEBIT_MINI": {
"label": "Mindestgeschwindigkeit des VPN",
"aide": "Alle 30 Min. gemessen. Darunter wechselt das VPN von selbst den Server (etwa eine Minute Unterbrechung). 0 = keine Prüfung.",
"unite": "Mbit/s"
},
"PROWLARR_SITES_VOULUS": {
"label": "Immer behaltene Seiten",
"aide": "Genaue Namen, wie in der Liste der öffentlichen Seiten oben geschrieben."
},
"SITES_AUTRES_LANGUES": {
"label": "Auch öffentliche Seiten der anderen Sprachen",
"aide": "Fügt die öffentlichen Seiten auf Französisch, Deutsch, Spanisch, Italienisch und Portugiesisch hinzu, zusätzlich zu denen der Sprache der Voreinstellungen und Englisch."
},
"PASSE_CLOUDFLARE": {
"label": "Cloudflare-Passierschein (Seiten, die „Sind Sie ein Mensch?“ fragen)",
"aide": "Öffnet diese Seiten in einem versteckten Browser, für Prowlarr. ➕ FlareSolverr: 18 von 18 Seiten in Tests. ➕ Byparr: leicht und schnell; ➖ 16 von 18. Der eine ersetzt den anderen, ohne sonst etwas zu ändern: den anderen probieren, wenn Suchen oft scheitern.",
"choix": {
"auto": "Automatisch: Byparr in der leichten Version, sonst FlareSolverr (empfohlen)",
"flaresolverr": "FlareSolverr: kommt überall durch, aber ~530 MB Arbeitsspeicher",
"byparr": "Byparr: 4-mal leichter (~120 MB) und doppelt so schnell, aber auf einigen Seiten blockiert"
}
},
"C411_API_KEY": {
"label": "🇫🇷 C411: API-Schlüssel",
"aide": "C411-Konto erforderlich (nur auf Einladung); Schlüssel auf c411.org erstellt, Seite API-Integrationen, mit den Häkchen „Torznab/RSS“ und „Profil (lecture)“: das zweite Recht zeigt die echte Konto-Ratio und seine Zen und pausiert C411, wenn es das Herunterladen sperrt."
},
"TRACKER_TOS": {
"label": "🇫🇷 The Old School: API-Schlüssel",
"aide": "Französisch, allgemein (Filme, Serien, Musik, Spiele; ~270.000 Torrents), kostenlos. Anmeldungen am 30.11.2026 geschlossen: Einladung durch ein Mitglied oder Bewerbung während einer auf der Seite angekündigten Aufnahmerunde. Schlüssel: Profil > Settings > API."
},
"TRACKER_GENFREE": {
"label": "🇫🇷 Generation-Free: API-Schlüssel",
"aide": "Französisch, allgemein. Hat 2025 seine Datenbank verloren und fängt neu an: Katalog noch bescheiden. Anmeldungen am 30.11.2026 geschlossen (nur auf Einladung). Schlüssel: Profil > Settings > API."
},
"TRACKER_ABN": {
"label": "🇫🇷 ABN (Abnormal): API-Schlüssel",
"aide": "Französisch, Filme und Serien in hoher Qualität (HD, 4K, Ton französisch und MULTi). Anmeldungen am 30.11.2026 geschlossen (nur auf Einladung). Schlüssel: Profil > API."
},
"TRACKER_HDF": {
"label": "🇫🇷 HD-Forever: API-Schlüssel",
"aide": "Französisch, nur HD und 4K, sehr kuratiert. Am 30.11.2026 nur auf Einladung. Schlüssel: Profil > API."
},
"TRACKER_YGG": {
"label": "🇫🇷 YggReborn: Passkey",
"aide": "Französisch, allgemein, Erbe von YggTorrent: der größte Katalog auf Französisch. Anmeldungen, wenn sie auf der Seite angekündigt werden. Passkey: Profil."
},
"TRACKERS_AUTRES_LANGUES": {
"label": "Auch private Tracker der anderen Sprachen",
"aide": "Standardmäßig erscheinen nur die Tracker der Sprache der Voreinstellungen, dazu internationale (🌍) und spezialisierte (📚 Bücher, 🎵 Musik). Eingeschaltet: Auch beliebte Tracker der anderen Sprachen erscheinen, mit ihrer Flagge und der Sprache, für die sie gemacht sind: Ein deutscher Tracker hat meist deutsche Fassungen, nützlich für Filme und Serien dieses Landes oder für alle, die die Sprache sprechen. Ein schon ausgefüllter Tracker bleibt immer sichtbar."
},
"TRACKERS_INSCRIPTIONS": {
"label": "Offene Anmeldungen melden",
"aide": "Meldet, wenn ein privater Tracker Anmeldungen öffnet (oft nur für ein paar Tage) und Sie dort kein Konto haben. Der Zustand jeder Seite steht unten."
},
"TRACKER_SYNDIKAT": {
"label": "🇩🇪 TorrentSyndikat: API-Schlüssel",
"aide": "Deutsch, allgemein (Filme und Serien auf Deutsch), einer der größten deutschsprachigen. Nur auf Einladung. Schlüssel: Profil."
},
"TRACKER_DASUNERWARTETE": {
"label": "🇩🇪 Das Unerwartete: API-Schlüssel",
"aide": "Deutsch, allgemein. Nur auf Einladung. Schlüssel: Profil > Settings > API."
},
"TRACKER_HDOLIMPO": {
"label": "🇪🇸 HD-Olimpo: API-Schlüssel",
"aide": "Spanisch, Filme und Serien in HD (Kastilisch). Nur auf Einladung. Schlüssel: Profil > Settings > API."
},
"TRACKER_TORRENTEROS": {
"label": "🇪🇸 Torrenteros: API-Schlüssel",
"aide": "Spanisch, allgemein. Nur auf Einladung. Schlüssel: Profil > Settings > API."
},
"TRACKER_SHAREISLAND": {
"label": "🇮🇹 ShareIsland: API-Schlüssel",
"aide": "Italienisch, allgemein, der größte italienischsprachige. Nur auf Einladung. ⚠️ Cross-Seeding verboten: ArrMada macht es dort nicht. Schlüssel: Profil > Settings > API."
},
"TRACKER_ITATORRENTS": {
"label": "🇮🇹 ItaTorrents: API-Schlüssel",
"aide": "Italienisch, allgemein. Nur auf Einladung. Schlüssel: Profil > Settings > API."
},
"TRACKER_ASC": {
"label": "🇧🇷 Amigos Share Club: API-Schlüssel",
"aide": "Brasilianisch, allgemein (portugiesisch synchronisiert und untertitelt), einer der ältesten. Nur auf Einladung. Schlüssel: Profil > Settings > API."
},
"TRACKER_CAPYBARA": {
"label": "🇧🇷 CapybaraBR: API-Schlüssel",
"aide": "Brasilianisch, allgemein. Nur auf Einladung. Schlüssel: Profil > Settings > API."
},
"TRACKER_TORRENTLEECH": {
"label": "🌍 TorrentLeech: Benutzername",
"aide": "International, allgemein, sehr schnell, wenig französischer Ton. Am 30.11.2026 Einladungscode erforderlich; öffnet manchmal Anmeldungen. Benutzername und Passwort der Website (kein API-Schlüssel)."
},
"TRACKER_TORRENTLEECH_MDP": {
"label": "🌍 TorrentLeech: Passwort"
},
"TRACKER_TORRENTLEECH_2FA": {
"label": "🌍 TorrentLeech: Alt-2FA-Token (optional)",
"aide": "Nur wenn die Zwei-Faktor-Authentifizierung für Ihr Konto aktiv ist. Es ist der feste Token aus Ihrem Profil auf der Website („Alt 2FA Token“), nicht der 6-stellige Code vom Handy."
},
"TORRENTLEECH_CADEAUX": {
"label": "🎄 TorrentLeech: Tagesgeschenk automatisch öffnen",
"aide": "Vom 15. Dezember bis 1. Januar schenkt die Website jeden Tag etwas (Upload-Guthaben, Punkte oder VIP-Tage); nicht geöffnet ist es verloren. Das Schiff öffnet es für Sie, einmal am Tag. Die Regeln der Website erwähnen es nicht (gelesen am 27.12.2026): Ihre Entscheidung."
},
"TRACKER_FILELIST": {
"label": "🌍 FileList: Benutzername",
"aide": "Rumänisch, allgemein, riesig und schnell. Am 30.11.2026 Einladungscode erforderlich."
},
"TRACKER_FILELIST_PASSKEY": {
"label": "🌍 FileList: Passkey",
"aide": "Auf der Website, Profilseite."
},
"TRACKER_IPTORRENTS": {
"label": "🌍 IPTorrents: Anmelde-Cookie",
"aide": "International, einer der größten Kataloge. Nur auf Einladung. Den Cookie nach der Anmeldung aus dem Browser kopieren (uid=…; pass=…); erneut kopieren, wenn er abläuft."
},
"TRACKER_BLUTOPIA": {
"label": "🌍 Blutopia: API-Schlüssel",
"aide": "International, Filme und Serien in HD/4K, sehr anspruchsvoll bei der Qualität. Freie Anmeldung am 30.11.2026 geschlossen; gelegentliche Öffnungen. Schlüssel: Profil > Settings > API."
},
"TRACKER_AITHER": {
"label": "🌍 Aither: API-Schlüssel",
"aide": "International, allgemein in HD, aktive Gemeinschaft. Am 30.11.2026 nur auf Einladung; gelegentliche Öffnungen. Schlüssel: Profil > Settings > API."
},
"TRACKER_BEYONDHD": {
"label": "🌍 BeyondHD: API-Schlüssel",
"aide": "International, HD und 4K (Remuxe, Referenz-Encodes). Am 30.11.2026 nur auf Einladung. Beide Schlüssel: Profil > Security."
},
"TRACKER_BEYONDHD_RSS": {
"label": "🌍 BeyondHD: RSS-Schlüssel"
},
"TRACKER_ONLYENCODES": {
"label": "🌍 OnlyEncodes+: API-Schlüssel",
"aide": "International, leichte Encodes (x265): ideal für eine kleine Festplatte. Am 30.11.2026 nur auf Einladung; gelegentliche Öffnungen. Schlüssel: Profil > Settings > API."
},
"TRACKER_MAM": {
"label": "📚 MyAnonamouse: mam_id",
"aide": "Bücher und Hörbücher, der beste für Bindery (viel auf Französisch). Eintritt über ein Aufnahmegespräch (auf Englisch, im IRC), offen für alle. Eine Sitzung unter Preferences > Security anlegen, nach ASN gesperrt (die Adresse des VPN wechselt): ihre mam_id kopieren."
},
"TRACKER_ORPHEUS": {
"label": "🎵 Orpheus: API-Schlüssel",
"aide": "Musik, oft in FLAC: der beste für Lidarr. Anmeldung geschlossen; Eintritt über ein Aufnahmegespräch (auf Englisch, im IRC) oder Einladung. Schlüssel: Settings > API access."
},
"TRACKER_REDACTED": {
"label": "🎵 Redacted: API-Schlüssel",
"aide": "Musik, die weltweite Referenz. Am 30.11.2026 nur auf Einladung. Schlüssel: Settings > API access."
},
"RUTRACKER_USER": {
"label": "RuTracker: Benutzername (freiwillig)",
"aide": "Russische Seite, sehr reich an Musik und alten Filmen, oft ohne französischen Ton."
},
"RUTRACKER_PASSWORD": {
"label": "RuTracker: Passwort"
},
"PARTAGE_PROFIL": {
"label": "Seeding nach Festplattengröße",
"choix": {
"auto": "Automatisch: nach Festplattengröße (empfohlen)",
"mini": "Mini: unter 450 GB (alter Laptop, kleine SSD)",
"econome": "Sparsam: 450 GB bis 2 TB",
"normal": "Normal: 2 bis 4 TB",
"genereux": "Großzügig: 4 bis 8 TB",
"archive": "Archiv: 8 TB und mehr",
"sur_mesure": "Eigene: jeder Wert von Hand (Expertenmodus)"
},
"aide": "Ein Torrent lädt herunter, indem er teilt: Was Sie an andere zurückschicken, geteilt durch das Empfangene, ist die Ratio (1 = so viel gegeben wie empfangen; private Seiten verlangen ein Minimum). Je mehr Platz, desto länger bleiben Torrents geteilt und desto höher die Ratio. Eine Datei der Bibliothek zu teilen braucht keinen zusätzlichen Platz. „Eigene“: Alles lässt sich einstellen, im Expertenmodus."
},
"PARTAGE_PRIVE_JOURS": {
"label": "Mindest-Seeding (private Tracker)",
"aide": "Jeder Torrent eines privaten Trackers bleibt mindestens so lange im Seeding, auch wenn die Ratio erreicht ist: die „Hit and Run“-Regel der meisten Tracker (3 bis 14 Tage je nach Seite: siehe ihre Regeln).",
"unite": "Tage"
},
"PARTAGE_PRIVE_RATIO": {
"label": "Dann teilen bis Ratio",
"aide": "Nach der Mindest-Seedingzeit läuft der Torrent weiter, bis er dieses Vielfache seiner Größe gesendet hat.",
"choix": {
"1": "1 (so viel gesendet wie empfangen)",
"1.5": "1,5",
"2": "2",
"3": "3",
"5": "5"
}
},
"PARTAGE_PRIVE_JOURS_MAX": {
"label": "Höchstens teilen",
"aide": "Hört nach dieser Zeit auf, auch wenn die Ratio nicht erreicht ist. 0 = endlos, solange die Datei in der Bibliothek ist (sie braucht dann keinen zusätzlichen Platz): am besten für die Ratio und die Seeding-Punkte; eine Kopie, die nicht mehr in der Bibliothek ist, hört nach 30 Tagen auf, außer es ist Platz in der Archivreserve.",
"unite": "Tage"
},
"PARTAGE_ARCHIVE_GO": {
"label": "Archivreserve",
"unite": "GB",
"aide": "Platz, um Kopien weiter zu teilen, die die Bibliothek verlassen haben (Film durch eine bessere Fassung ersetzt oder gelöscht), statt sie nach 30 Tagen zu löschen. Zuerst behalten: die von bevorzugten Trackern, dann die von anderen am wenigsten geteilten (wo jeder Upload zählt). Die Reserve schrumpft von selbst, wenn sich die Festplatte der Aufräumschwelle nähert: Ein Film der Bibliothek wird dafür nie geopfert. 0 = kein Archiv."
},
"PARTAGE_PRIORITAIRES": {
"label": "Zuerst im Archiv behaltene Tracker",
"aide": "Name des Trackers (oder ein Teil seiner Adresse): c411, blutopia… Ihre Kopien gehen in der Archivreserve den anderen vor. Standard c411, dessen Zen jeden geteilten Torrent belohnen."
},
"C411_ZEN": {
"label": "C411: dauerhaftes Seeding, um Zen (Guthaben) zu verdienen",
"choix": {
"auto": "Automatisch: wenn C411 ausgefüllt ist (empfohlen)",
"true": "Immer",
"false": "Nie: gemeinsame Regeln"
},
"aide": "C411 belohnt das Teilen mit Zen (Download-Guthaben). Eingeschaltet: C411-Torrents, die noch in der Bibliothek sind, bleiben dauerhaft geteilt, ohne zusätzlichen Platz."
},
"PARTAGE_BONUS": {
"label": "Dauerhaftes Seeding auf Trackern mit Bonuspunkten",
"choix": {
"auto": "Automatisch: wenn einer von ihnen ausgefüllt ist (empfohlen)",
"true": "Immer",
"false": "Nie: gemeinsame Regeln"
},
"aide": "Wie C411 belohnen viele private Tracker die Zeit des Teilens. Ihre Torrents, die noch in der Bibliothek sind, bleiben dauerhaft geteilt, ohne zusätzlichen Platz. Details pro Tracker: Kasten oben im Bereich."
},
"TRACKERS_PERSO": {
"label": "Einstellungen pro Tracker",
"aide": "Geändert in der Tabelle „Die Regeln Ihrer Tracker“, im Expertenmodus."
},
"RATIO_GARDE": {
"label": "Ratio-Schutz",
"choix": {
"auto": "Automatisch: wenn es einen privaten Tracker gibt (empfohlen)",
"true": "Immer",
"false": "Nie"
},
"aide": "Wenn ein privater Tracker Sie sperrt (Ratio zu niedrig), sucht das Schiff dort nicht mehr, sucht anderswo und teilt dort mehr, um wieder hochzukommen. Die Suchen gehen einen Tag später weiter."
},
"RATIO_GARDE_ABANDON_H": {
"label": "Gesperrter Download zurückgegeben nach",
"aide": "Ein vom Tracker gesperrter Download, der noch nichts empfangen hat, wird nach dieser Frist entfernt, um auf einer anderen Seite gesucht zu werden. Begonnene bleiben pausiert und gehen nach der Entsperrung weiter (einer wird pro Tracker behalten, um zu wissen, wann er wieder annimmt).",
"unite": "Stunden"
},
"RATIO_GARDE_REPRISE_H": {
"label": "Suchen gehen nach der Entsperrung weiter nach",
"aide": "Frist zwischen der Entsperrung des Trackers und der Wiederaufnahme der automatischen Suchen auf dieser Seite: ein kleiner Puffer, bevor wieder heruntergeladen wird.",
"unite": "Stunden"
},
"CROSS_SEED": {
"label": "Cross-Seeding",
"aide": "Findet auf Ihren privaten Trackern die Dateien, die Sie schon heruntergeladen haben, und teilt sie auch dort: mehr Upload, nichts erneut heruntergeladen, kein zusätzlicher Platz.",
"choix": {
"auto": "Automatisch: wenn es einen privaten Tracker gibt",
"true": "Immer",
"false": "Nie"
}
},
"FREELEECH": {
"label": "Kostenlose Torrents für die Ratio",
"aide": "Nimmt die kostenlosen („Freeleech“) Torrents der privaten Tracker, sobald sie erscheinen: Nur der Upload zählt, genug, um die Ratio zu heben. Getrennt aufbewahrt, nach dem Teilen entfernt.",
"choix": {
"auto": "Automatisch: wenn es einen privaten Tracker gibt",
"true": "Immer",
"false": "Nie"
}
},
"QBIT_PALIER": {
"label": "qBittorrent-Grenzen",
"choix": {
"auto": "Automatisch: folgt den kostenlosen Torrents (empfohlen)",
"mini": "Mini",
"econome": "Sparsam",
"normal": "Normal",
"genereux": "Großzügig",
"archive": "Archiv",
"intensif": "Intensiv",
"maximum": "Maximum",
"turbo": "Turbo: alles entfesselt, auch in Stoßzeiten",
"sur_mesure": "Eigene: jeder Wert von Hand (Expertenmodus)"
},
"aide": "Wie viele Torrents qBittorrent gleichzeitig bearbeitet und an wie viele Personen es sendet. „Automatisch“ folgt der Stufe der kostenlosen Torrents, bei kleiner Leitung niedriger. „Turbo“ hebt diese Grenzen und die Drosselung auf, die in Stoßzeiten Bandbreite freihält: lohnt sich bei einem Freeleech. Eine in qBittorrent geänderte Grenze bleibt, solange die Stufe gleich bleibt."
},
"QBIT_TELECHARGEMENTS": {
"label": "Downloads gleichzeitig"
},
"QBIT_ENVOIS": {
"label": "Gleichzeitig hochladende Torrents"
},
"QBIT_CONNEXIONS": {
"label": "Verbindungen insgesamt"
},
"QBIT_SERVIS": {
"label": "Gleichzeitig bediente Personen"
},
"CHASSE_DEMANDE_GO": {
"label": "Jagd auf Gefragtes",
"choix": {
"0": "Nie",
"5": "5 GB pro Tag",
"10": "10 GB pro Tag",
"20": "20 GB pro Tag",
"50": "50 GB pro Tag"
},
"aide": "Das Schiff sucht auf C411 Dateien, auf die viele warten und die kaum jemand anbietet, holt ein paar kleine davon und sendet sie an diese Leute. Wozu: mehr hochladen, Punkte (Zen) sammeln und Erfolgen näher kommen. Der Haken: Heruntergeladenes zählt, daher ein Höchstwert pro Tag, und nichts Neues bei einer Ratio unter 4."
},
"CHASSE_DUREE": {
"label": "Jagen für",
"choix": {
"toujours": "Unbegrenzt",
"3": "3 Stunden",
"12": "12 Stunden",
"24": "1 Tag",
"48": "2 Tage",
"72": "3 Tage",
"168": "1 Woche"
},
"aide": "Die Jagd bleibt unbegrenzt aktiv oder endet von selbst nach der gewählten Dauer. Ohne Wirkung, wenn unter „Jagen bis“ ein Datum steht."
},
"CHASSE_JUSQUA": {
"label": "Jagen bis",
"aide": "Die Jagd endet von selbst an diesem Datum um diese Uhrzeit (Uhr des Schiffs). Feld leeren, um zur Dauer zurückzukehren."
},
"QBIT_NUIT": {
"label": "Turbo bei Nacht",
"choix": {
"auto": "Automatisch",
"true": "Jede Nacht",
"false": "Nie"
},
"aide": "In den schwachen Stunden (Einstellung „Schwache Stunden (Schleusen offen)“) wechselt qBittorrent auf die Turbo-Grenzen und erhält morgens die Tageswerte zurück. „Automatisch“: nur bei automatischen qBittorrent-Grenzen, schneller Leitung und mindestens 8 GB Arbeitsspeicher."
},
"FREELEECH_PRIORITE": {
"label": "Vorrang für Tracker mit Freeleech",
"choix": {
"auto": "Automatisch: Vorrang, andere private bei Turbo zurückgestellt (empfohlen)",
"prioritaire": "Nur Vorrang",
"exclusif": "Exklusiv: alle anderen zurückgestellt",
"false": "Keine Änderung"
},
"aide": "Hat ein privater Tracker Freeleech, kommt er bei der Suche zuerst; bei mehreren alle. „Zurückgestellt“: keine automatische Suche bei den anderen, manuell geht sie weiter. Nach dem Freeleech ist alles wie vorher."
},
"TURBO_DUREE": {
"label": "Turbo für",
"choix": {
"non": "Aus",
"3": "3 Stunden",
"12": "12 Stunden",
"24": "1 Tag",
"48": "2 Tage",
"72": "3 Tage",
"168": "1 Woche"
},
"aide": "Ideal im Urlaub oder bei geplanter Abwesenheit, wenn die Leitung sonst kaum gebraucht wird. Für die gewählte Dauer ist alles entfesselt (kostenlose Torrents, qBittorrent-Grenzen, Stoßzeiten), danach kehrt das Schiff von selbst zu Ihren Einstellungen zurück; diese bleiben unverändert. Eine andere Dauer beginnt ab jetzt neu. Ohne Wirkung, wenn bei „Turbo bis“ ein Datum gewählt ist."
},
"TURBO_JUSQUA": {
"label": "Turbo bis",
"aide": "Ideal im Urlaub oder bei geplanter Abwesenheit, wenn die Leitung sonst kaum gebraucht wird. Bis zu diesem Datum und dieser Uhrzeit (Uhr des Schiffs) ist alles entfesselt, danach kehrt das Schiff von selbst zu Ihren Einstellungen zurück. Feld leeren, um abzubrechen."
},
"FREELEECH_PALIER": {
"label": "Menge der kostenlosen Torrents",
"choix": {
"auto": "Automatisch: nach Festplattengröße (empfohlen)",
"mini": "Mini: 2 pro Tag",
"econome": "Sparsam: 3 pro Tag",
"normal": "Normal: 4 pro Tag",
"genereux": "Großzügig: 6 pro Tag",
"archive": "Archiv: 10 pro Tag",
"intensif": "Intensiv: 20 pro Tag",
"maximum": "Maximum: 40 pro Tag",
"turbo": "Turbo: 100 pro Tag, alles entfesselt (Freeleech)",
"sur_mesure": "Eigene: jeder Wert von Hand (Expertenmodus)"
},
"aide": "Wie viele kostenlose Torrents geholt werden, wie groß sie sein dürfen und wie viel Platz sie belegen dürfen. Je mehr, desto vielfältiger die Kategorien und desto mehr wird hochgeladen. „Automatisch“ richtet sich nach der Festplattengröße (oder nach der Seeding-Strategie, falls Sie eine festgelegt haben). Einzelheiten jeder Stufe: „Mengen vergleichen“, weiter oben. Ist der Platz voll oder die Festplatte fast voll, kommt nichts mehr hinzu. „Turbo“ hebt die Grenzen auf, auch die Drosselung, die in Stoßzeiten Bandbreite freihält."
},
"FREELEECH_GO": {
"label": "Platz für kostenlose Torrents",
"aide": "Darüber hinaus kommt nichts Neues hinzu. Auch pausiert, wenn sich die Festplatte der Aufräumschwelle nähert.",
"unite": "GB"
},
"FREELEECH_PAR_JOUR": {
"label": "Kostenlose Torrents pro Tag, höchstens"
},
"FREELEECH_TAILLE_MAX": {
"label": "Größe eines kostenlosen Torrents, höchstens",
"unite": "GB"
},
"FREELEECH_GARDE": {
"label": "Kostenlose Torrents behalten",
"aide": "Wie lange die kostenlosen Torrents weiter geteilt werden. Nie vor ihrer Mindestzeit entfernt. „Immer“: Ist ihr Platz voll, kommt nichts mehr hinzu; das Aufräumen, alles oder nach Kategorie (weiter oben), macht ihn frei. Platzbedarf je Dauer: Tabelle weiter oben.",
"choix": {
"auto": "Gemeinsame Regel der Stufe: Mindestzeit, dann Ziel-Ratio",
"90": "Mindestens 3 Monate",
"180": "Mindestens 6 Monate",
"365": "Mindestens 1 Jahr",
"place": "Bis der Platz voll ist, dann gehen die inaktivsten",
"toujours": "Immer: nur von Hand aufräumen"
}
},
"C411_GRATUITS_VARIES": {
"label": "C411 komplett kostenlos: Kategorien abwechseln",
"aide": "Wenn ganz C411 kostenlos ist (automatisch erkannt, alle 15 Minuten geprüft), kommen die Torrents des Tages aus den Kategorien, die Sie nicht ansehen (Spiele, Anwendungen, Sport, Presse, Shows ...), je eine, bevor eine wieder drankommt. Vorteile: Nichts zählt als empfangen, alles Gesendete zählt, also steigen Ratio und Zen ohne Risiko; das Konto wird vielseitiger; die gefragtesten kommen zuerst. Dafür: etwas Platz und Bandbreite, in den hier gesetzten Grenzen. Am Ende von selbst wieder normal. Braucht den API-Schlüssel von C411 mit dem Recht „Profil (lecture)“. Keine Spiele oder Anwendungen starten: niemand hat sie geprüft.",
"choix": {
"false": "Nein: die zuerst erschienenen",
"true": "Ja"
}
},
"CONTENU_ADULTE": {
"label": "Inhalte für Erwachsene",
"aide": "Die Bibliothek nimmt nie Inhalte für Erwachsene (nur Filme, Serien, Musik und Bücher). Kostenlose Torrents nehmen aber, was der Tracker anbietet, Inhalte für Erwachsene inbegriffen: in den Apps unsichtbar, dienen sie nur der Ratio. „Überall“ hält sie auch von kostenlosen Torrents fern (Erwachsenenkategorie des Trackers und Namen mit XXX).",
"choix": {
"bibliotheque": "Nur von der Bibliothek ferngehalten",
"partout": "Überall ferngehalten, kostenlose Torrents inbegriffen"
}
},
"DEBIT_PRIORITE": {
"label": "Das Haus zuerst",
"aide": "Torrents nehmen nur einen Teil der Leitung zu den Zeiten, in denen das Haus sie nutzt.",
"choix": {
"auto": "Automatisch (nur kleine Verbindungen)",
"true": "Immer",
"false": "Nie"
}
},
"DEBIT_SEUIL_DESCENTE": {
"label": "Kleine Verbindung: Download unter",
"unite": "Mbit/s"
},
"DEBIT_SEUIL_MONTEE": {
"label": "Kleine Verbindung: Upload unter",
"unite": "Mbit/s"
},
"DEBIT_HEURES_CREUSES": {
"label": "Schwache Stunden (Schleusen offen)"
},
"DEBIT_HEURES_CHARGEES_SEMAINE": {
"label": "Volle Stunden unter der Woche"
},
"DEBIT_HEURES_CHARGEES_WEEKEND": {
"label": "Volle Stunden am Wochenende"
},
"DEBIT_PART_CHARGEES": {
"label": "Anteil der Torrents zu vollen Stunden",
"unite": "%"
},
"DEBIT_PART_NORMALES": {
"label": "Anteil der Torrents in der übrigen Zeit",
"unite": "%"
},
"APPAREILS_OUBLI_JOURS": {
"label": "Abwesende Geräte: aus der Liste entfernen nach",
"choix": {
"30": "📅 Einem Monat (empfohlen)",
"90": "Drei Monaten",
"7": "Einer Woche",
"0": "Nie: alles behalten"
},
"aide": "Seite Geräte: Ein nicht mehr gesehenes Gerät (altes Handy, Gast auf der Durchreise) verschwindet von selbst aus der Liste. Kommt es je wieder, wird es wie ein neues eingeordnet. Von Hand gesperrte Geräte bleiben immer gesperrt, und das Verwaltungsgerät wird nie entfernt."
},
"NAVIRE": {
"label": "Der Name des Schiffs",
"aide": "Ein Schiff der Flotte oder jeder andere Name; Nummer freiwillig (blackpearl02) für ein zweites Schiff. Den Namen zu ändern ändert die Adressen des Schiffs."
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
"IP_PASSERELLE": {
"label": "Gateway (der Router)",
"aide": "Leer: das heutige, der Router."
},
"IP_DNS": {
"label": "Eigene Adressbücher des Servers (DNS)",
"aide": "Leer: die, die der Router heute vergibt. Durch Leerzeichen getrennt, höchstens 3. Der Server nutzt nicht sein eigenes Pi-hole: Er muss ohne es starten können."
},
"AVERT_IP_VU": {
"label": "Warnung zur Adresse vom Router: gelesen",
"aide": "Angekreuzt (Schaltfläche „Verstanden“ der Warnung): Sie wird nicht mehr angezeigt. Nicht angekreuzt: Sie erscheint wieder."
},
"TAILSCALE_ENABLED": {
"label": "Fernzugriff (Tailscale)",
"aide": "Die Seiten des Servers außer Haus öffnen, von den Geräten Ihres Tailscale-Kontos aus (kostenlose App auf jedem Gerät), ohne etwas am Router zu öffnen."
},
"TAILSCALE_PASSERELLE_NAS": {
"label": "Den Speicher dieser Instanz mit einem zweiten ArrMada teilen",
"aide": "Wozu das dient: Ein anderes ArrMada, bei Verwandten oder auf einem gemieteten Server, speichert seine Filme über Tailscale auf dem Speicher hier, ohne dass dort eine Festplatte gekauft werden muss. Nur ein ArrMada? Leer lassen. Sonst die Adresse des Speichergeräts im Heimnetz eintragen (z. B. 192.168.1.20); in diesem Server eingebaute Festplatten werden nicht geteilt. Das andere ArrMada muss mit demselben Tailscale-Konto verbunden sein; nur Dateifreigaben werden geöffnet (SMB, NFS, SFTP), sonst nichts im Haus. Route einmal in der Tailscale-Konsole bestätigen, außer mit dauerhaftem Schlüssel. Schritt für Schritt: Handbuch des Kapitäns, 3.7."
},
"TAILSCALE_AUTHKEY": {
"label": "Tailscale-Schlüssel",
"aide": "Dauerhafter Schlüssel empfohlen (er beginnt mit tskey-client-): Handbuch des Kapitäns, 3.7. Wird nie wieder angezeigt."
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
"CATALOGUE_LIBRE": {
"label": "Urheberrechtsfreie Werke, nach und nach hinzugefügt",
"aide": "Gemeinfreie Filme (Katalog WikiFlix), Musik unter Creative Commons und Klassiker der Literatur, nach und nach hinzugefügt, die bekanntesten zuerst. 100 % legal, ohne Konto, ohne VPN."
},
"CATALOGUE_LIBRE_GO": {
"label": "Platz für freie Werke",
"aide": "Der Katalog hält bei dieser Größe an, und immer bevor die Festplatte voll ist (nie so weit, dass das Aufräumen ausgelöst wird).",
"unite": "GB"
},
"CATALOGUE_FILMS": {
"label": "🎬 Freie Filme",
"aide": "Gemeinfreie Filme (WikiFlix). Abgewählt: Die schon vorhandenen werden entfernt, keiner kommt mehr dazu."
},
"CATALOGUE_MUSIQUE": {
"label": "🎵 Freie Musik",
"aide": "Alben unter Creative Commons, in Navidrome (Ordner Libre). Abgewählt: entfernt, nichts kommt mehr dazu."
},
"CATALOGUE_LIVRES": {
"label": "📖 Freie Bücher",
"aide": "Gemeinfreie Klassiker (Project Gutenberg), in Calibre-Web. Abgewählt: entfernt, nichts kommt mehr dazu."
},
"DEMO_MODE": {
"label": "Kleine Auswahl freier Werke sofort (Demo, ~1,7 GB)",
"aide": "Ein paar gemeinfreie Werke, bei der Installation abgelegt, um das Schiff sofort zu entdecken. Ausschalten entfernt sie (und nur sie). ⚖️ Außer freien Werken liefert ArrMada keine Werke: Sie allein wählen, was an Bord kommt, und ein geschütztes Werk ohne Zustimmung der Rechteinhaber herunterzuladen, ist verboten, auch mit VPN."
},
"E2E_TESTS": {
"label": "Vollständige Tests bei jeder Installation (~5 Min.)",
"aide": "Prüft das VPN, einen Torrent, Jellyfin, Navidrome, Calibre-Web und Invidious mit echten freien Werken, danach gelöscht. YouTube: höchstens ein Versuch pro Tag, und nach einem erfolgreichen keiner mehr, bis sich MeTube oder Invidious ändert. Auf Abruf: Schaltfläche „Vollständige Tests“ der Karte Gesundheit des Schiffs."
},
"ORCHESTRATION": {
"label": "Wie die Apps gestartet werden",
"choix": {
"quadlet": "Jede App startet und repariert sich selbst (Quadlet, empfohlen)",
"compose": "Alle zusammen, auf die alte Art (podman-compose, für Docker-Kenner)"
},
"aide": "Quadlet ➕ systemd startet die Apps der Reihe nach, startet eine abgestürzte von selbst neu, repariert das VPN und seine Passagiere in etwa zwanzig Sekunden selbst und führt ein Protokoll pro App; in diese Richtung geht Podman. ➖ Neuer in ArrMada; ein von Hand getipptes „podman stop“ wird sofort rückgängig gemacht (arrmada-appli verwenden). podman-compose ➕ von jeder ArrMada-Version erprobt, Befehle vertraut für Docker-Nutzer. ➖ Wenig gepflegtes Projekt; eine abgestürzte App oder ein neu gestartetes VPN wartet auf die Absicherung (etwa eine Minute). Ein Wechsel stoppt und startet alle Apps neu (~5 Min.), nichts geht verloren. Ohne Quadlet (Debian 12): auf jeden Fall podman-compose."
}
}
},
"bilan": {
"ne répond pas (pas de réponse en 60 s) : état des applis et du VPN inconnu": "antwortet nicht (keine Antwort in 60 s): Zustand der Apps und des VPN unbekannt",
"en erreur (code {0}) : état des applis et du VPN inconnu": "fehlerhaft (Code {0}): Zustand der Apps und des VPN unbekannt",
"su - {0} -c 'podman ps' ; si rien ne vient : arrmada-appli restart tout, ou redémarrer le serveur": "su - {0} -c 'podman ps' ; wenn nichts kommt: arrmada-appli restart tout, oder den Server neu starten",
"{0} sur {1} à l'arrêt ou malade(s) : {2}": "{0} von {1} gestoppt oder krank: {2}",
"voir pourquoi : su - {0} -c 'podman logs --tail 40 {1}' ; relancer tout : arrmada-appli restart tout": "Ursache ansehen: su - {0} -c 'podman logs --tail 40 {1}' ; alles neu starten: arrmada-appli restart tout",
"en cours de démarrage : {0}": "startet gerade: {0}",
"attendre 2 minutes puis relancer le bilan": "2 Minuten warten, dann den Check erneut starten",
"les {0} tournent": "alle {0} laufen",
"en échec : {0}": "fehlgeschlagen: {0}",
"lire l'erreur : journalctl -u {0} -n 30 ; elles réessaient seules à leur prochain passage": "Fehler lesen: journalctl -u {0} -n 30 ; sie versuchen es beim nächsten Durchlauf von selbst erneut",
"lire l'erreur : su - {0} -c 'journalctl --user -u {1} -n 30' ; elles réessaient seules à leur prochain passage": "Fehler lesen: su - {0} -c 'journalctl --user -u {1} -n 30' ; sie versuchen es beim nächsten Durchlauf von selbst erneut",
"aucune en échec": "keine fehlgeschlagen",
"coupé : les téléchargements et les recherches sont arrêtés (c'est voulu, pour ne pas exposer la maison)": "getrennt: Downloads und Suchen sind gestoppt (gewollt, um das Zuhause nicht preiszugeben)",
"su - {0} -c 'podman logs --tail 30 gluetun' (identifiants, abonnement, serveur) ; Réglages > VPN des téléchargements": "su - {0} -c 'podman logs --tail 30 gluetun' (Zugangsdaten, Abo, Server) ; Einstellungen > VPN für Downloads",
"actif, mais qBittorrent n'atteint pas Internet": "aktiv, aber qBittorrent erreicht das Internet nicht",
"su - {0} -c 'systemctl --user start vpn-voisins'": "su - {0} -c 'systemctl --user start vpn-voisins'",
"FUITE : qBittorrent sort avec l'adresse de la maison ({0})": "LECK: qBittorrent geht mit der Adresse des Zuhauses hinaus ({0})",
"arrêter qBittorrent tout de suite : arrmada-appli stop qbittorrent, puis relancer le script": "qBittorrent sofort stoppen: arrmada-appli stop qbittorrent, dann das Skript erneut starten",
"actif (adresse {0}), mais pas de port redirigé : partage des torrents ralenti": "aktiv (Adresse {0}), aber kein weitergeleiteter Port: Teilen der Torrents verlangsamt",
"réparé tout seul en 30 min au plus (vpn-debit) ; sinon : su - {0} -c '{1}/scripts/vpn-debit.sh changer'": "repariert sich in höchstens 30 Min. selbst (vpn-debit) ; sonst: su - {0} -c '{1}/scripts/vpn-debit.sh changer'",
"actif, adresse vue d'Internet {0} (maison : {1}), port redirigé {2}": "aktiv, aus dem Internet gesehene Adresse {0} (Zuhause: {1}), weitergeleiteter Port {2}",
"actif, adresse vue d'Internet {0} (maison : {1})": "aktiv, aus dem Internet gesehene Adresse {0} (Zuhause: {1})",
"actif, adresse vue d'Internet {0}, port redirigé {1}": "aktiv, aus dem Internet gesehene Adresse {0}, weitergeleiteter Port {1}",
"actif, adresse vue d'Internet {0}": "aktiv, aus dem Internet gesehene Adresse {0}",
"refuse les téléchargements : « {0} » (le partage continue, et c'est lui qui rétablit le compte)": "verweigert Downloads: „{0}“ (das Teilen geht weiter, und genau das stellt das Konto wieder her)",
"voir le détail sur le site du tracker ; Réglages > Partage et ratio : garder le partage minimum, le partage croisé et les torrents gratuits": "Details auf der Seite des Trackers ansehen ; Einstellungen > Teilen und Ratio: Mindest-Seeding, Cross-Seeding und Gratis-Torrents beibehalten",
"ne répond pas à son adresse locale": "antwortet nicht unter seiner lokalen Adresse",
"su - {0} -c 'podman logs --tail 30 {1}'": "su - {0} -c 'podman logs --tail 30 {1}'",
"signale : {0}": "meldet: {0}",
"page {0} > System > Status (lien « wiki » à côté de chaque message)": "Seite {0} > System > Status (Link „wiki“ neben jeder Meldung)",
"aucune erreur": "keine Fehler",
"a changé ({0} → {1}) : les adresses *.{2} ne marchent plus": "hat sich geändert ({0} → {1}): die Adressen *.{2} funktionieren nicht mehr",
"réserver {0} dans la box pour ce serveur et redémarrer, ou relancer le script": "{0} im Router für diesen Server reservieren und neu starten, oder das Skript erneut starten",
"ne répond pas : les appareils de la maison n'ouvrent plus rien": "antwortet nicht: die Geräte des Zuhauses öffnen nichts mehr",
"ne répond pas pour les noms d'Internet : les appareils de la maison n'ouvrent plus rien": "antwortet nicht für Internet-Namen: die Geräte des Zuhauses öffnen nichts mehr",
"répond ({0} → {1})": "antwortet ({0} → {1})",
"répond": "antwortet",
"ne répond pas (code {0})": "antwortet nicht (Code {0})",
"su - {0} -c 'podman logs --tail 30 traefik'": "su - {0} -c 'podman logs --tail 30 traefik'",
"{0} % utilisés, {1} libres : les applis vont s'arrêter": "{0} % belegt, {1} frei: die Apps werden gleich anhalten",
"{0} % utilisés, {1} libres": "{0} % belegt, {1} frei",
"Réglages > Ménage du disque, ou Plus de place": "Einstellungen > Aufräumen der Festplatten, oder Mehr Platz",
"sauvegarder tout de suite (doc 5.3), puis changer le disque": "sofort sichern (Handbuch 5.3), dann die Festplatte tauschen",
"sauvegarder (doc 5.3) et prévoir un disque de rechange": "sichern (Handbuch 5.3) und eine Ersatzfestplatte einplanen",
"bonne (SMART)": "gut (SMART)",
"{0} : en bonne santé": "{0}: gesund",
"{0} : {1}à surveiller (sauvegarde conseillée)": "{0}: {1}im Auge behalten (Sicherung empfohlen)",
"aucun disque lu": "keine Festplatte gelesen",
"dossier refusé : il contient autre chose que des médias d'ArrMada": "Ordner abgelehnt: er enthält anderes als Medien von ArrMada",
"Réglages > Plus de place : indiquer un dossier vide, dédié": "Einstellungen > Mehr Platz: einen leeren, eigenen Ordner angeben",
"{0} : les films et séries qui y sont ont disparu des applis": "{0}: die dort gespeicherten Filme und Serien sind aus den Apps verschwunden",
"vérifier que le NAS est allumé ; arrmada-stockage etat": "prüfen, ob das NAS eingeschaltet ist ; arrmada-stockage etat",
"vérifier que le NAS est allumé ; arrmada-nas etat": "prüfen, ob das NAS eingeschaltet ist ; arrmada-nas etat",
"dernière version automatique, pour toutes": "automatisch die neueste Version, für alle",
"arrmada-maj etat ; sauvegardes des réglages dans {0}/scripts/maj/sauvegardes": "arrmada-maj etat ; Sicherungen der Einstellungen in {0}/scripts/maj/sauvegardes",
"{0} à {1} h {2} : {3}": "{0} um {1}:{2}: {3}",
"aucune depuis {0} jours": "keine seit {0} Tagen",
"su - {0} -c 'systemctl --user status stack-update.timer'": "su - {0} -c 'systemctl --user status stack-update.timer'",
"Rien de nouveau.": "Nichts Neues.",
"Rien d'installé. En mode dégradé (nouvelle version en attente de votre accord) : {0}.": "Nichts installiert. Im eingeschränkten Modus (neue Version wartet auf Ihre Zustimmung): {0}.",
"Installées : {0}. En mode dégradé (nouvelle version en attente de votre accord) : {1}.": "Installiert: {0}. Im eingeschränkten Modus (neue Version wartet auf Ihre Zustimmung): {1}.",
"Installées : {0}": "Installiert: {0}",
"Installation : {0}": "Installation: {0}",
"Recherche des nouvelles versions…": "Suche nach neuen Versionen…",
"Mise à jour ratée et retour en arrière insuffisant : {0} ne redémarre(nt) pas. Sauvegarde des réglages : {1}. Lancer arrmada-doctor-doctor (root).": "Update fehlgeschlagen und Rückkehr unzureichend: {0} startet/starten nicht neu. Sicherung der Einstellungen: {1}. arrmada-doctor-doctor (root) starten.",
"Revenu(s) à la version d'avant, en mode dégradé (ne redémarraient pas avec la nouvelle) : {0}. Le reste est à jour.": "Zur vorherigen Version zurückgekehrt, im eingeschränkten Modus (startete(n) mit der neuen nicht): {0}. Der Rest ist aktuell.",
"arrmada-navire journal": "arrmada-navire journal",
"{0} (copie de développement)": "{0} (Entwicklungskopie)",
"{0} ; la {1} est sortie": "{0} ; {1} ist erschienen",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour ; sinon elle s'installe toute seule la nuit, {0} jours après sa sortie, ou arrmada-navire mettre-a-jour": "Einstellungen (Gesundheit des Schiffs) > ⬆️ Aktualisieren ; sonst installiert sie sich nachts von selbst, {0} Tage nach Erscheinen, oder arrmada-navire mettre-a-jour",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour, ou arrmada-navire mettre-a-jour": "Einstellungen (Gesundheit des Schiffs) > ⬆️ Aktualisieren, oder arrmada-navire mettre-a-jour",
"{0}, la dernière": "{0}, die neueste",
"la première est prévue dans les minutes ou la nuit qui viennent": "die erste ist in den nächsten Minuten oder in der kommenden Nacht geplant",
"désactivée (Réglages > Entretien)": "ausgeschaltet (Einstellungen > Wartung)",
"désactivée (Réglages > Entretien) ; la dernière date du {0}": "ausgeschaltet (Einstellungen > Wartung) ; die letzte stammt vom {0}",
"en échec ({0}), dernière réussie il y a {1} jour(s)": "fehlgeschlagen ({0}), letzte erfolgreiche vor {1} Tag(en)",
"arrmada-sauvegarde (en root) pour voir l'erreur": "arrmada-sauvegarde (als root), um den Fehler zu sehen",
"ratée cette nuit : {0}": "heute Nacht fehlgeschlagen: {0}",
"nouvel essai la nuit prochaine ; arrmada-sauvegarde (en root) pour voir l'erreur": "neuer Versuch in der nächsten Nacht ; arrmada-sauvegarde (als root), um den Fehler zu sehen",
"la dernière date de {0} jour(s)": "die letzte ist {0} Tag(e) alt",
"serveur éteint la nuit ? arrmada-sauvegarde (en root)": "Server nachts aus? arrmada-sauvegarde (als root)",
"{0}, sur {1} ({2})": "{0}, auf {1} ({2})",
"disque du serveur": "Festplatte des Servers",
"disque USB {0}": "USB-Festplatte {0}",
"NAS d'appoint": "Zusätzliches NAS",
"clé SSH autorisée sur le serveur distant ? arrmada-sauvegarde cle-ssh": "SSH-Schlüssel auf dem entfernten Server erlaubt? arrmada-sauvegarde cle-ssh",
"à jour le {0}": "aktuell am {0}",
"restic absent : relancer le script d'installation": "restic fehlt: das Installationsskript erneut starten",
"dépôt impossible à créer sur {0} ({1})": "Repository kann auf {0} nicht angelegt werden ({1})",
"contrôle mensuel : dépôt abîmé ({0}) → restic -r {1} check": "monatliche Prüfung: Repository beschädigt ({0}) → restic -r {1} check",
"un correctif attend un redémarrage ({0})": "ein Fix wartet auf einen Neustart ({0})",
"Réglages > Serveur > Redémarrer (3 minutes de coupure), ou cocher le redémarrage de nuit (Réglages > Entretien)": "Einstellungen > Server > Neu starten (3 Minuten Unterbrechung), oder den nächtlichen Neustart ankreuzen (Einstellungen > Wartung)",
"redémarrage pour un correctif reporté {0} nuits de suite ({1})": "Neustart für einen Fix {0} Nächte in Folge verschoben ({1})",
"Réglages > Serveur > Redémarrer, au moment qui arrange": "Einstellungen > Server > Neu starten, wann es passt",
"redémarrage pour un correctif reporté la nuit dernière ({0}) : nouvel essai à {1}": "Neustart für einen Fix letzte Nacht verschoben ({0}): neuer Versuch um {1}",
"correctif installé ({0}) : redémarrage automatique à {1} cette nuit": "Fix installiert ({0}): automatischer Neustart um {1} heute Nacht",
"à jour, dernier redémarrage automatique le {0}": "aktuell, letzter automatischer Neustart am {0}",
"à jour": "aktuell",
"à l'heure (synchronisée)": "pünktlich (synchronisiert)",
"pas synchronisée : connexions (SSO) et planning des tâches peuvent dérailler": "nicht synchronisiert: Anmeldungen (SSO) und Aufgabenplanung können entgleisen",
"{0} % utilisée": "{0} % belegt",
"arrêter un service peu utilisé, ou ajouter de la RAM": "einen wenig genutzten Dienst stoppen, oder RAM hinzufügen",
"Réglages > Modes : version légère, ou ajouter de la RAM": "Einstellungen > Modi: leichte Version, oder RAM hinzufügen",
"aucune : personne ne sera prévenu d'une panne": "keine: niemand wird bei einer Panne benachrichtigt",
"Réglages > Alertes (ntfy sur le téléphone, ou e-mail, Telegram, Discord…)": "Einstellungen > Warnungen (ntfy auf dem Telefon, oder E-Mail, Telegram, Discord…)",
"configurées": "eingerichtet",
"aucune": "keine",
"aucune ; avertissement ignoré jusqu'au {0} à {1}": "keine ; Warnung ignoriert bis {0} um {1}",
"aucune ; avertissement ignoré pour toujours": "keine ; Warnung für immer ignoriert",
"{0} à {1} h {2}": "{0} um {1}:{2}",
"{0} : ne répond pas (plus de 60 s)": "{0}: antwortet nicht (über 60 s)",
"{0} : SMART non lisible": "{0}: SMART nicht lesbar",
"{0} : la version {1} attend votre accord ({2})": "{0}: Version {1} wartet auf Ihre Zustimmung ({2})",
"{0} : une nouvelle version attend votre accord ({1})": "{0}: Eine neue Version wartet auf Ihre Zustimmung ({1})",
"bouton « ⬆️ Installer » de la page Réglages, onglet Santé ; ou, dans un terminal sur le serveur : arrmada-maj accepter {0}": "Knopf „⬆️ Installieren“ auf der Seite Einstellungen, Reiter Gesundheit ; oder in einem Terminal auf dem Server: arrmada-maj accepter {0}"
}
},
"es": {
"ui": {
"📂 Jeux, logiciels et tout ce que la bibliothèque n'affiche pas : dossier réseau « Telechargements » (lecture seule, compte admin).": "📂 Juegos, programas y todo lo que la biblioteca no muestra: carpeta de red « Telechargements » (solo lectura, cuenta admin).",
"Choisir une date et une heure à venir.": "Elige una fecha y hora futuras.",
"🎯 Freeleech sur {0} : prioritaire. Mis de côté le temps du freeleech : {1}.": "🎯 Freeleech en {0}: prioridad. Apartados mientras dure: {1}.",
"🎯 Freeleech sur {0} : prioritaire.": "🎯 Freeleech en {0}: prioridad.",
"⏱️ Turbo temporaire jusqu'au {0}, puis retour à vos réglages.": "⏱️ Turbo temporal hasta el {0}; después, tus ajustes.",
"Remettre par défaut {0} réglage(s) {1} ?\n\n{2}\n\nGardés : comptes, mots de passe, noms et listes saisis, langue, VPN, réseau, disques et NAS. Rien ne change avant « Appliquer ».": "¿Restablecer {0} ajuste(s) {1} a su valor por defecto?\n\n{2}\n\nSe conservan: cuentas, contraseñas, nombres y listas escritos, idioma, VPN, red, discos y NAS. Nada cambia antes de «Aplicar».",
"Nom du navire": "Nombre del barco",
"Après « Appliquer », toutes les adresses changent : cette page se rouvrira sur <code>reglages.{0}.home<\/code>.": "Tras «Aplicar», todas las direcciones cambian: esta página volverá a abrirse en <code>reglages.{0}.home<\/code>.",
"conseillé": "recomendado",
"Aperçu du thème": "Vista previa del tema",
"🧑 Adulte": "🧑 Adulto",
"Avatar": "Avatar",
"Prénom": "Nombre",
"Âge": "Edad",
"Retirer": "Quitar",
"＋ Ajouter quelqu'un": "＋ Añadir a alguien",
"Ajouter une adresse, puis Entrée": "Añadir una dirección y pulsar Intro",
"Ajouter un nom, puis Entrée": "Añadir un nombre y pulsar Intro",
"＋ Ajouter": "＋ Añadir",
"Sites publics en service ({0}) : ": "Sitios públicos en servicio ({0}): ",
"en attente : injoignable pour l'instant": "en espera: inaccesible por ahora",
"Site fait pour le {0} : surtout des versions en {1}": "Sitio pensado para el {0}: sobre todo versiones en {0}",
"surtout en {0}": "sobre todo en {0}",
"📱 Abonner un téléphone": "📱 Suscribir un móvil",
"Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: escanee este código QR con la cámara, la app ntfy se suscribe sola.",
"iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: en la app ntfy, toque «+» y pegue el nombre",
"Cliquer pour copier": "Haga clic para copiar",
"👆 clic = copié": "👆 clic = copiado",
"✓ copié": "✓ copiado",
"automatique": "automático",
"vide": "vacío",
"{0} h à {1} h": "de {0}:00 a {1}:00",
"👥 Gérer l'équipage": "👥 Gestionar la tripulación",
"créer un compte, changer un mot de passe, activer ou désactiver quelqu'un": "crear una cuenta, cambiar una contraseña, activar o desactivar a alguien",
"Tracker fait pour le {0} : surtout des versions en {1}": "Tracker pensado para el {0}: sobre todo versiones en {0}",
"🧪 Tester": "🧪 Probar",
"Lire la suite ▾": "Leer más ▾",
"Réduire ▴": "Menos ▴",
"de « {0} »": "de «{0}»",
"dans toutes les rubriques": "en todas las secciones",
"{0} réglés tout seuls": "{0} configurados solos",
"{0} réglé tout seul": "{0} configurado solo",
"{0} réglé{1} par vous": "{0} ajustado(s) por usted",
"↺ Valeurs par défaut de cette rubrique ({0})": "↺ Valores por defecto de esta sección ({0})",
"↺ Tout remettre par défaut ({0} réglage(s), toutes les rubriques)": "↺ Restablecerlo todo ({0} ajuste(s), todas las secciones)",
"Au moins un compte : celui de la personne sourde ou malentendante (ou, pour un membre de la famille, la case 🦻 de 👥 Gérer l'équipage).": "Al menos una cuenta: el de la persona sorda o con problemas de audición (o, para un miembro de la familia, la casilla 🦻 en 👥 Gestionar la tripulación).",
"✨ Le navire règle seul {0} réglages avancés. 🛠️ Expert pour les voir et les changer.": "✨ El barco ajusta solo {0} ajustes avanzados. 🛠️ Experto para verlos y cambiarlos.",
" · {0} changé{1} par vous : ": " · {0} cambiado(s) por usted: ",
"↺ tout remettre en automatique": "↺ volver a ponerlo todo en automático",
"🎬 Films": "🎬 Películas",
"📺 Séries": "📺 Series",
"🎵 Musique": "🎵 Música",
"📖 Livres": "📖 Libros",
"🧩 Le reste (système, téléchargements, applis)": "🧩 El resto (sistema, descargas, apps)",
"Disque des médias occupé à {0} %": "Disco de medios usado al {0} %",
"occupé": "usado",
"✨ Libre": "✨ Libre",
"sur {0} · mesuré {1}": "de {0} · medido {1}",
"📊 Place sur les disques": "📊 Espacio en los discos",
"Place totale {0}, dont {1} libres · nouveaux fichiers : {2} · {3} Go gardés libres par disque": "Espacio total {0}, {1} libres · archivos nuevos: {2} · {3} GB libres por disco",
"{0} libres sur {1}": "{0} libres de {1}",
"Stockage": "Almacenamiento",
"❌ {0} panne{1}": "❌ {0} avería(s)",
"⚠️ {0} point{1} à surveiller": "⚠️ {0} punto(s) que vigilar",
"Tout va bien": "Todo bien",
"Adulte": "Adulto",
"Tout le catalogue. Un mot de passe partout.": "Todo el catálogo. Una contraseña en todas partes.",
"Grand ado": "Adolescente mayor",
"Ado": "Adolescente",
"Enfant": "Niño",
"Tout-petit": "Pequeño",
"Fermer": "Cerrar",
"Dé = un dessin tiré au sort ; une photo se met plus tard, une fois le profil activé. ": "Dado = un dibujo elegido al azar; se puede poner una foto después, una vez activado el perfil. ",
"{0} : pas d'avatar, l'appli ne le permet pas.": "{0}: sin avatar, la app no lo permite.",
"✨ Activer": "✨ Activar",
"✏️ Modifier": "✏️ Cambiar",
"🔑 Mot de passe": "🔑 Contraseña",
"Pour aujourd'hui seulement": "Solo por hoy",
"➕ 30 min": "➕ 30 min",
"Désactiver {0} ?\n\nSes comptes sont bloqués mais gardés (historique, « Reprendre la lecture ») ; on peut le réactiver ensuite.": "¿Desactivar a {0}?\n\nLas cuentas se bloquean pero se conservan (historial, «Seguir viendo»); se pueden reactivar después.",
"⏸️ Désactiver": "⏸️ Desactivar",
"▶️ Réactiver": "▶️ Reactivar",
"Supprimer définitivement {0} ?\n\nSes comptes de connexion, de films et de musique sont effacés, avec son historique. Irréversible.": "¿Borrar a {0} para siempre?\n\nSe borran las cuentas de inicio de sesión, películas y música, con su historial. No se puede deshacer.",
"🗑️ Supprimer": "🗑️ Borrar",
"Sous-titres toujours affichés": "Subtítulos siempre visibles",
"identifiant": "usuario",
" · profil préparé, pas encore activé": " · perfil preparado, todavía sin activar",
" · désactivé": " · desactivado",
"aujourd'hui": "hoy",
" (dont {0} min en plus)": " (incl. {0} min extra)",
" · écoulé": " · agotado",
"Connexion": "Inicio de sesión",
"Films": "Películas",
"Musique": "Música",
"👥 L'équipage": "👥 La tripulación",
"Chacun son compte : un identifiant, un mot de passe, ses films, sa musique et sa reprise de lecture. Le mot de passe du capitaine se change par « Mot de passe oublié ? » sur la page de connexion.": "Una cuenta por persona: un usuario, una contraseña, sus propias películas, música y «Seguir viendo». La contraseña del capitán se cambia con «¿Ha olvidado la contraseña?» en la página de inicio de sesión.",
"⚠️ Liste incomplète : ": "⚠️ Lista incompleta: ",
"⏳ Lecture des comptes…": "⏳ Leyendo las cuentas…",
"Personne pour l'instant : ajoutez le premier membre de l'équipage.": "Todavía nadie: añada el primer miembro de la tripulación.",
"➕ Ajouter quelqu'un": "➕ Añadir a alguien",
"Le prénom (ou le surnom) manque.": "Falta el nombre (o apodo).",
"Prénom trop long, ou avec < >.": "Nombre demasiado largo, o con < >.",
"Identifiant : lettres sans accent, chiffres, point, tiret (32 au plus), en minuscules.": "Usuario: minúsculas sin acentos, cifras, punto, guion (32 como máximo).",
"Cet identifiant est réservé.": "Este usuario está reservado.",
"Cet identifiant est déjà pris.": "Este usuario ya está ocupado.",
"Année de naissance : quatre chiffres, entre 1900 et {0} (ou vide).": "Año de nacimiento: cuatro cifras, entre 1900 y {0} (o vacío).",
"8 caractères au moins.": "Al menos 8 caracteres.",
"Pas d'espace au début ni à la fin.": "Sin espacio al principio ni al final.",
"Les deux mots de passe ne sont pas pareils.": "Las dos contraseñas no coinciden.",
"➕ Nouveau membre": "➕ Nuevo miembro",
"✨ Activer un profil": "✨ Activar un perfil",
"✏️ {0}": "✏️ {0}",
"🔑 Mot de passe de {0}": "🔑 Contraseña de {0}",
"▶️ Réactiver {0}": "▶️ Reactivar a {0}",
"Qui": "Quién",
"Mot de passe": "Contraseña",
"Vérifier": "Comprobar",
"Prénom ou surnom": "Nombre o apodo",
"ex. Hélène": "p. ej. Elena",
"Affiché dans les applis.": "Se muestra en las apps.",
"Identifiant de connexion": "Usuario",
"Ce qu'on tape pour se connecter : en minuscules, sans accent. Le même pour la connexion, les films et la musique.": "Lo que se escribe para iniciar sesión: minúsculas, sin acentos. El mismo para el inicio de sesión, las películas y la música.",
"Changer l'identifiant renomme aussi ses comptes de films et de musique : son historique suit.": "Cambiar el usuario también cambia el nombre de las cuentas de películas y música: el historial se mantiene.",
"Le visage du profil, dans Jellyfin (la télé aussi) et dans Le Pont : un dessin de la galerie (animaux, fantastique, sports, gourmandises…) ou une photo.": "La cara del perfil, en Jellyfin (también en la tele) y en La Cubierta: un dibujo de la galería (animales, fantasía, deportes, golosinas…) o una foto.",
"Galerie introuvable : relancer le script.": "Galería no encontrada: vuelva a ejecutar el script.",
"🖼️ Changer…": "🖼️ Cambiar…",
"🖼️ Choisir…": "🖼️ Elegir…",
"Annuler ce choix": "Deshacer esta elección",
"Chacun peut aussi le changer lui-même : Le Pont, Mes préférences.": "Cada uno puede cambiarlo también: La Cubierta, Mis preferencias.",
"Sans choix : un dessin tiré au sort, à changer quand on veut.": "Sin elección: un dibujo elegido al azar, se puede cambiar cuando se quiera.",
"Année de naissance (facultatif)": "Año de nacimiento (opcional)",
"ex. 2016": "p. ej. 2016",
"Palier fixé par l'année de naissance : vider l'année pour le choisir à la main.": "Nivel fijado por el año de nacimiento: vacíe el año para elegirlo a mano.",
"Sans limite": "Sin límite",
"⏱️ Temps d'écran par jour (films et séries)": "⏱️ Tiempo de pantalla al día (películas y series)",
"Compté pendant la lecture seulement (pas en pause), de 4 h du matin à 4 h du matin. Du temps en plus d'un clic sur sa carte (➕ 30 min).": "Solo cuenta durante la reproducción (no en pausa), de 4 h a 4 h. Tiempo extra con un clic en su tarjeta (➕ 30 min).",
"🎬 Laisser finir le film ou l'épisode en cours (conseillé)": "🎬 Dejar terminar la película o el episodio en curso (recomendado)",
"Rien n'est coupé en plein milieu ; le suivant ne démarre pas.": "Nada se corta a la mitad; el siguiente no empieza.",
"⏹️ Couper tout de suite": "⏹️ Parar enseguida",
"La lecture s'arrête dès que le temps est écoulé, avec un message à l'écran.": "La reproducción se para en cuanto se acaba el tiempo, con un mensaje en pantalla.",
"🦻 Sous-titres toujours affichés": "🦻 Subtítulos siempre visibles",
"Pour un membre sourd ou malentendant : ses films et épisodes s'ouvrent avec les sous-titres, même dans sa langue. Les autres membres ne sont pas concernés.": "Para un miembro sordo o con problemas de audición: sus películas y episodios se abren con subtítulos, incluso en su propio idioma. Los demás miembros no se ven afectados.",
"Le « Mode sourds et malentendants » n'est pas activé : seuls les sous-titres fournis avec le film s'afficheront. Il s'active en un clic à la fin de l'assistant (un sous-titre est alors cherché pour chaque film).": "El «Modo para personas sordas o con problemas de audición» está desactivado: solo se mostrarán los subtítulos incluidos con la película. Se activa con un clic al final del asistente (entonces se busca un subtítulo para cada película).",
" Changer aussi le mot de passe": " Cambiar también la contraseña",
"8 caractères au moins. Le même pour la connexion, les films et la musique.": "Al menos 8 caracteres. La misma para el inicio de sesión, las películas y la música.",
"Encore une fois": "Otra vez",
"🎲 En inventer un": "🎲 Inventar una",
"🙈 Cacher": "🙈 Ocultar",
"👁️ Voir": "👁️ Mostrar",
"Enfant : ce mot de passe sert à la connexion et à la musique ; sur la télé, son profil de films s'ouvre sans mot de passe.": "Niño: esta contraseña sirve para el inicio de sesión y la música; en la tele, el perfil de películas se abre sin contraseña.",
"Un nouveau mot de passe est nécessaire : la musique avait été verrouillée à la désactivation.": "Hace falta una contraseña nueva: la música se bloqueó al desactivar.",
"Identifiant": "Usuario",
" (avant : {0})": " (antes: {0})",
"📷 photo importée": "📷 foto importada",
"🖼️ dessin choisi": "🖼️ dibujo elegido",
"inchangé": "sin cambios",
"🎲 tiré au sort": "🎲 elegido al azar",
" (né·e en {0}, suit les anniversaires)": " (nacido en {0}, sigue los cumpleaños)",
"Temps d'écran": "Tiempo de pantalla",
"par jour": "al día",
"coupé tout de suite": "parada inmediata",
"le film en cours se finit": "la película en curso termina",
"sans limite": "sin límite",
"Sous-titres": "Subtítulos",
"🦻 toujours affichés": "🦻 siempre visibles",
"comme d'habitude": "como siempre",
"Fait dans les trois applis : connexion (Authentik), films (Jellyfin) et musique (Navidrome). Quelques secondes.": "Hecho en las tres apps: inicio de sesión (Authentik), películas (Jellyfin) y música (Navidrome). Unos segundos.",
"← Retour": "← Atrás",
"Annuler": "Cancelar",
"Créer": "Crear",
"Activer": "Activar",
"Réactiver": "Reactivar",
"Enregistrer": "Guardar",
"Suivant →": "Siguiente →",
"✅ C'est fait": "✅ Hecho",
"❌ Pas abouti": "❌ No hecho",
"Bienvenue à bord, {0} !": "¡Bienvenido a bordo, {0}!",
"Comptes mis à jour : ": "Cuentas actualizadas: ",
"Identifiant : ": "Usuario: ",
"Mot de passe : ": "Contraseña: ",
"✅ Copié": "✅ Copiado",
"📋 Copier": "📋 Copiar",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; sur la télé, choisir son profil dans Jellyfin, sans mot de passe.": "Anótela y entréguela: no se volverá a mostrar. Iniciar sesión en la página de inicio de sesión de siempre; en la tele, elegir el perfil en Jellyfin, sin contraseña.",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; dans Jellyfin et Navidrome, le même identifiant et le même mot de passe.": "Anótela y entréguela: no se volverá a mostrar. Iniciar sesión en la página de inicio de sesión de siempre; en Jellyfin y Navidrome, el mismo usuario y la misma contraseña.",
"🦻 Chercher aussi un sous-titre pour chaque film ?": "🦻 ¿Buscar también un subtítulo para cada película?",
"Le « Mode sourds et malentendants » installe l'appli Bazarr : elle trouve un sous-titre pour chaque film et épisode, de préférence adapté (bruits, musique, qui parle). Seuls les membres cochés 🦻 les voient d'office. La page Réglages se relance pour l'installer (quelques minutes).": "El «Modo para personas sordas o con problemas de audición» instala la app Bazarr: encuentra un subtítulo para cada película y episodio, preferiblemente uno adaptado (ruidos, música, quién habla). Solo los miembros marcados con 🦻 los ven por defecto. La página de ajustes se vuelve a ejecutar para instalarla (unos minutos).",
"Activer le mode (puis « Appliquer »)": "Activar el modo (y luego «Aplicar»)",
"pas de réponse": "sin respuesta",
"Rien n'est perdu : corriger puis réessayer. Le journal : ": "No se pierde nada: corríjalo y vuelva a intentarlo. El registro: ",
"← Corriger": "← Corregir",
"Terminé": "Terminado",
"⏳ Un instant…": "⏳ Un momento…",
"Connexion, films, musique : les comptes se mettent à jour.": "Inicio de sesión, películas, música: las cuentas se están actualizando.",
" · {0} à surveiller": " · {0} que vigilar",
"✅ Tout est en ordre": "✅ Todo va bien",
"Bilan du {0} · refait chaque matin": "Revisión del {0} · se hace cada mañana",
"Ouvrir la rubrique des réglages concernée": "Abrir la sección de ajustes relacionada",
"⚙️ Régler": "⚙️ Ajustes",
"Réparation automatique : ": "Reparación automática: ",
"Réparation…": "Reparando…",
"🔧 Réparer": "🔧 Reparar",
"Ne plus signaler cet avertissement, pour un temps ou pour toujours": "Dejar de señalar este aviso, un tiempo o para siempre",
"🔕 Ignorer": "🔕 Ignorar",
"Ne plus le signaler pendant :": "Dejar de señalarlo durante:",
" : ": ": ",
"🔔 Signaler à nouveau": "🔔 Volver a señalar",
"🔍 Le détail : {0} points vérifiés": "🔍 Detalles: {0} puntos revisados",
" · 🔕 {0} avertissement{1} mis en sourdine": " · 🔕 {0} aviso(s) silenciado(s)",
"🔄 Mises à jour des applis": "🔄 Actualizaciones de las apps",
"⏳ mise à jour en cours": "⏳ actualización en curso",
"copie de développement": "copia de desarrollo",
"⬆️ {0} disponible": "⬆️ {0} disponible",
"✅ à jour": "✅ al día",
"pas encore vérifié": "todavía sin comprobar",
"Demander tout de suite à GitHub s'il y a une nouvelle version": "Preguntar ahora a GitHub si hay una versión nueva",
"Recherche…": "Comprobando…",
"🔎 Vérifier": "🔎 Comprobar",
"Version {0}": "Versión {0}",
"vérifié {0}": "comprobado {0}",
"Installation de la {0}…": "Instalando {0}…",
"Démarrage…": "Arrancando…",
"↩️ Dernière mise à jour annulée": "↩️ Última actualización deshecha",
"❌ Dernière mise à jour pas aboutie": "❌ Última actualización no completada",
"✨ Nouveau : {0}": "✨ Novedades: {0}",
"⬆️ Mettre à jour maintenant": "⬆️ Actualizar ahora",
"Toutes les nouveautés ↗": "Todas las novedades ↗",
"Sauvegarde d'abord, 10 à 30 minutes, retour tout seul à la version actuelle si ça coince.": "Primero una copia de seguridad, de 10 a 30 minutos, vuelta automática a la versión actual si algo falla.",
"✅ C'est la dernière version.": "✅ Es la última versión.",
"Installée {0}.": "Instalada {0}.",
"🔄 Mise à jour automatique : coupée": "🔄 Actualización automática: desactivada",
"Déconseillé : un navire qui ne se met plus à jour garde ses défauts et ses failles.": "No recomendado: un barco que ya no se actualiza conserva sus fallos y agujeros de seguridad.",
"une semaine après chaque sortie": "una semana después de cada versión",
"un mois après chaque sortie": "un mes después de cada versión",
"{0} jours après chaque sortie": "{0} días después de cada versión",
"La {0} a déjà raté une fois : elle ne sera pas retentée toute seule, cliquez sur « Mettre à jour » quand vous voulez.": "{0} ya falló una vez: no se reintentará automáticamente, pulse «Actualizar» cuando quiera.",
"⏸️ Mise à jour automatique en pause jusqu'au {0}": "⏸️ Actualización automática en pausa hasta {0}",
"La {0} attend : elle s'installera la première nuit après la pause.": "{0} espera: se instalará sola la primera noche tras la pausa.",
"Ensuite, la {0} s'installera la nuit vers le {1}.": "Después, {0} se instalará sola de noche hacia las {1}.",
"Ensuite, reprise normale : {0}.": "Después, vuelta a lo normal: {0}.",
"▶️ Reprendre maintenant": "▶️ Reanudar ahora",
"1 semaine": "1 semana",
"1 mois": "1 mes",
"3 mois": "3 meses",
"⏸️ Suspendre la mise à jour automatique pendant…": "⏸️ Pausar la actualización automática durante…",
"Vous pourrez toujours mettre à jour à la main. Au-delà de quelques semaines, c'est déconseillé.": "Se puede seguir actualizando a mano. Más allá de unas semanas, no recomendado.",
"jusqu'au {0}": "hasta {0}",
"🔄 Mise à jour automatique : {0}": "🔄 Actualización automática: {0}",
"Sans rien faire, la {0} s'installera la nuit vers le {1}.": "Si no hace nada, {0} se instalará sola de noche hacia las {1}.",
"La nuit, jamais le dimanche, avec sauvegarde et retour possible.": "De noche, nunca en domingo, con copia de seguridad y vuelta atrás posible.",
"⏸️ Suspendre…": "⏸️ Pausar…",
"Version": "Versión",
" (installée)": " (instalada)",
" (dernière)": " (última)",
"✅ Installée": "✅ Instalada",
"↩️ Revenir à la {0}": "↩️ Volver a {0}",
"⬆️ Installer la {0}": "⬆️ Instalar {0}",
"📜 Autres versions : revenir en arrière": "📜 Otras versiones: volver atrás",
"Version d'avant la dernière mise à jour, gardée sur le serveur : {0}.": "Versión de antes de la última actualización, guardada en el servidor: {0}.",
"Pas de résumé pour cette version.": "Sin resumen para esta versión.",
"Notes de version complètes": "Notas de versión completas",
"Une sauvegarde est faite d'abord ; si la version choisie échoue, celle en place revient toute seule. Une ancienne version n'a pas forcément cette liste, mais « ⬆️ Mettre à jour » ramène toujours à la dernière.": "Primero se hace una copia de seguridad; si la versión elegida falla, la actual vuelve sola. Una versión más antigua puede no tener esta lista, pero «⬆️ Actualizar» siempre lleva de vuelta a la última.",
"Revenir à ArrMada {0}, plus ancienne que la {1} en place ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script de la {2} tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Les nouveautés venues après la {3} disparaissent. Si elle échoue, la {4} revient toute seule.": "¿Volver a ArrMada {0}, más antigua que la {1} instalada?\n\nPrimero se hace una copia de seguridad, se comprueba la descarga y luego se ejecuta el script de {0} (de 10 a 30 min; apps paradas unos minutos si hace falta). Las funciones añadidas después de {0} desaparecen. Si falla, {1} vuelve sola.",
"Installer ArrMada {0} à la place de la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min). Si elle échoue, la {2} revient toute seule.": "¿Instalar ArrMada {0} en lugar de {1}?\n\nPrimero se hace una copia de seguridad, se comprueba la descarga y luego se ejecuta el script (de 10 a 30 min). Si falla, {1} vuelve sola.",
"Mettre ArrMada à jour, de la {0} à la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Si la nouvelle version échoue, l'ancienne revient toute seule.": "¿Actualizar ArrMada de {0} a {1}?\n\nPrimero se hace una copia de seguridad, se comprueba la descarga y luego se ejecuta el script (de 10 a 30 min; apps paradas unos minutos si hace falta). Si la nueva versión falla, la antigua vuelve sola.",
"Revenir à la version {0} (fichiers et réglages d'avant la dernière mise à jour), puis relancer le script ?": "¿Volver a la versión {0} (archivos y ajustes de antes de la última actualización) y luego volver a ejecutar el script?",
"Automatiques, le dimanche à 4 h. ": "Automático, los domingos a las 4 h. ",
"nouvelle image": "imagen nueva",
"{0} appli{1} mise{2} à jour": "{0} app(s) actualizada(s)",
"Appli": "App",
"Avant": "Antes",
"Après": "Después",
"Relancer {0} ?": "¿Reiniciar {0}?",
"Relancer toutes les applis (deux à cinq minutes de coupure) ?": "¿Reiniciar todas las apps (de dos a cinco minutos de corte)?",
"Arrêter qBittorrent tout de suite ?": "¿Parar qBittorrent ahora mismo?",
"🧰 Gestes à la demande": "🧰 Acciones a demanda",
"Demande envoyée…": "Solicitud enviada…",
"Dernière : {0}": "Última: {0}",
"disque du serveur": "disco del servidor",
"disque USB ": "disco USB ",
"Aucune sauvegarde encore.": "Todavía no hay copias de seguridad.",
"💾 Sauvegarde": "💾 Copia de seguridad",
"Sauvegarder maintenant": "Hacer copia ahora",
"🔀 Serveur VPN": "🔀 Servidor VPN",
"Lent ou port fermé : un autre serveur du même pays (1 min de coupure).": "Lento o puerto cerrado: otro servidor en el mismo país (1 min de corte).",
"Changer de serveur": "Cambiar de servidor",
"🧪 Tests complets": "🧪 Pruebas completas",
"Toute la chaîne avec de vraies œuvres libres (~15 min : le navire repasse en entier, puis ~5 min de tests). Résultat en haut de la page.": "Toda la cadena con obras libres reales (~15 min: todo el barco vuelve a pasar, luego ~5 min de pruebas). Resultado arriba de la página.",
"Lancer les tests": "Ejecutar las pruebas",
"Relancer le script avec les tests complets (~15 min) ? Les services ne redémarrent que si quelque chose a changé.": "¿Volver a ejecutar el script con las pruebas completas (~15 min)? Los servicios solo se reinician si algo ha cambiado.",
"♻️ Réglages de ce navire": "♻️ Los ajustes de este barco",
"Pour installer un autre serveur identique (assistant, « Déjà un navire ? »). ⚠️ Mots de passe en clair : effacer après usage.": "Para montar un servidor idéntico (asistente, «¿Ya tiene un barco?»). ⚠️ Contraseñas en claro: borrar después de usarlo.",
"⬇️ Télécharger": "⬇️ Descargar",
"Exporter les réglages": "Exportar los ajustes",
"Économe": "Ahorrador",
"Généreux": "Generoso",
"Go": "GB",
"Estimation, d'après la qualité choisie : film ~1,4 Go en 720p léger, ~1 Go en DVD, ~2,5 Go en 720p, ~5 Go jusqu'en 1080p ; saison de 10 épisodes (~0,35 / 0,8 / 1,5 Go l'épisode) ; album ~350 Mo en FLAC, ~100 Mo en MP3 ; livre ~2 Mo.": "Estimación según la calidad elegida: película ~1,4 GB en 720p ligero, ~1 GB en DVD, ~2,5 GB en 720p, ~5 GB hasta 1080p; temporada de 10 episodios (~0,35 / 0,8 / 1,5 GB por episodio); álbum ~350 MB en FLAC, ~100 MB en MP3; libro ~2 MB.",
"~{0} films": "~{0} películas",
"~{0} saisons": "~{0} temporadas",
"~{0} à {1} albums": "~{0} a {1} álbumes",
"~{0} livres": "~{0} libros",
"720p léger": "720p ligero",
"qualité DVD": "calidad DVD",
"jusqu'à 1080p": "hasta 1080p",
" (réglée à la main)": " (ajustado a mano)",
"films à succès : désactivés": "películas populares: desactivadas",
"films à succès notés {0}/10 et plus": "películas populares con nota {0}/10 o más",
"douce": "suave",
"normale": "normal",
"ferme": "firme",
"💽 Disques des médias : {0}": "💽 Discos de medios: {0}",
"💽 Taille des disques non mesurée": "💽 Tamaño del disco de medios sin medir",
"politique conseillée : ": "política recomendada: ",
" (disques de {0})": " (discos de {0})",
" par prudence": " por seguridad",
"ménage quand le disque passe {0} % ({1})": "limpieza cuando el disco supera el {0} % ({1})",
" (après « Appliquer »)": " (tras «Aplicar»)",
"Répartition du disque : {0} % en quotas": "Reparto del disco: {0} % en cuotas",
" %": "%",
" · total {0} % ; le reste : marge des téléchargements et du ménage": " · total {0} %; el resto: espacio para descargas y limpieza",
"↺ Valeurs conseillées": "↺ Valores recomendados",
"Politique": "Política",
"Disques": "Discos",
"Qualité": "Calidad",
"Films à succès": "Películas populares",
"Ménage": "Limpieza",
"Quotas 🎬/📺/🎵/📖": "Cuotas 🎬/📺/🎵/📖",
"moins de 450 Go": "menos de 450 GB",
"450 Go à 2 To": "de 450 GB a 2 TB",
"2 à 4 To": "de 2 a 4 TB",
"4 à 8 To": "de 4 a 8 TB",
"8 To et plus": "8 TB o más",
"📋 Comparer les politiques": "📋 Comparar las políticas",
"Doux": "Suave",
"Ferme": "Firme",
"🧹 Intensité : {0}": "🧹 Intensidad: {0}",
" (automatique, politique {0})": " (automática, política {0})",
" — films jamais regardés supprimés au bout de {0} jours, films mal notés (sous {1}/10) supprimés au bout de {2} jours ; {3} suppressions au plus par passage, jamais un film arrivé depuis moins de {4} jours. Un réglage avancé changé à la main l'emporte.": " — las películas nunca vistas se borran a los {0} días, las mal valoradas (menos de {1}/10) a los {2} días; {3} borrados como máximo por pasada, nunca una película llegada hace menos de {4} días. Un ajuste avanzado cambiado a mano manda.",
"Mesure au prochain passage du ménage (toutes les 2 heures).": "Se mide en la próxima pasada de limpieza (cada 2 horas).",
"inconnu": "desconocido",
"au-delà de son quota": "por encima de su cuota",
"proche de son quota": "cerca de su cuota",
"dans son quota": "dentro de su cuota",
" · qualité légère": " · calidad más ligera",
"Place de chaque sorte": "Espacio de cada tipo",
"disque à {0} % (ménage au-delà de {1} %), mesuré {2}": "disco al {0} % (limpieza por encima del {1} %), medido {2}",
"Type de média": "Tipo de medio",
"Occupé": "Usado",
"Quota": "Cuota",
"État": "Estado",
"Adresse relevée au prochain passage du script.": "Dirección leída en la próxima ejecución del script.",
"prêtée par la box (DHCP)": "prestada por el router (DHCP)",
"fixe, posée par ArrMada": "fija, configurada por ArrMada",
"fixe, réglée à la main": "fija, configurada a mano",
"Adresse du serveur : {0}": "Dirección del servidor: {0}",
"box": "router",
"carte réseau": "tarjeta de red",
"L'ancienne adresse {0} répond encore, jusqu'au prochain redémarrage.": "La antigua dirección {0} sigue respondiendo hasta el próximo reinicio.",
"📌 Passer en adresse fixe : {0}": "📌 Pasar a una dirección fija: {0}",
"J'ai compris, ne plus afficher": "Entendido, no volver a mostrar",
"⚠️ La box prête son adresse au serveur : elle peut changer.": "⚠️ El router le presta su dirección al servidor: puede cambiar.",
"Après une coupure de courant, le serveur peut en recevoir une autre, et la maison ne le trouverait plus (applis des télés, adresses des services). Conseillé : une adresse fixe{0}, ou réserver {1} dans la box (manuel du capitaine, 3.5).": "Tras un corte de luz, el servidor puede recibir otra, y la casa ya no lo encontraría (apps de la tele, direcciones de los servicios). Recomendado: una dirección fija{0}, o reservar {1} en el router (manual del capitán, 3.5).",
"🟢 Inscriptions ouvertes en ce moment : ": "🟢 Inscripciones abiertas ahora mismo: ",
"Souvent pour quelques jours seulement : s'inscrire vite, lire les règles du site (partage minimum, ratio), puis coller sa clé dans le champ du tracker ci-dessous.": "A menudo solo unos días: inscríbase rápido, lea las reglas del sitio (siembra mínima, ratio) y luego pegue su clave en el campo del tracker, abajo.",
"🔒 Aucune inscription ouverte en ce moment.": "🔒 Ninguna inscripción abierta ahora mismo.",
"{0} trackers vérifiés {1} : {2} {3}, {4} sur invitation": "{0} trackers comprobados {1}: {2} abiertos, {4} solo con invitación",
", {0} sans réponse claire": ", {0} sin determinar",
". Nouvelle vérification toutes les 6 heures ; une ouverture envoie une alerte.": ". Se vuelve a comprobar cada 6 horas; una apertura envía un aviso.",
"inscriptions ouvertes ↗": "inscripciones abiertas ↗",
"Ouvertes {0}": "Abierto {0}",
"sur invitation": "solo con invitación",
"Fermées {0}": "Cerrado {0}",
"état inconnu": "estado desconocido",
"Un nombre, par exemple 1,25.": "Un número, por ejemplo 1,25.",
"sans fin tant que le fichier est dans la bibliothèque": "sin fin mientras el archivo esté en la biblioteca",
"{0} jours au plus": "{0} días como máximo",
"aucune": "ninguno",
"Sur mesure": "Personalizado",
"partage minimum {0} jours, puis ratio {1}, {2} ; réserve d'archive {3}": "siembra mínima {0} días, luego ratio {1}, {2}; reserva de archivo {3}",
" ; torrents gratuits {0} ({1} par jour, {2} Go chacun au plus)": "; torrents gratuitos {0} ({1} al día, {2} GB cada uno como máximo)",
"Gardés en premier dans l'archive : {0}.": "Se conservan primero en el archivo: {0}.",
"En partage": "Siembra",
"torrents privés": "torrents privados",
"Envoyé": "Enviado",
"aux autres membres": "a otros miembros",
"Reçu": "Recibido",
"téléchargé": "descargado",
"🗃️ Réserve d'archive : {0} copie(s), {1} sur {2}": "🗃️ Reserva de archivo: {0} copia(s), {1} de {2}",
", {0} hors réserve (règle commune)": ", {0} fuera de la reserva (regla común)",
" — réduite : disque proche du seuil du ménage": " — reducida: disco cerca del umbral de limpieza",
"{0} j": "{0} d",
"Ratio du compte {0}": "{0} ratio de la cuenta",
"✏️ Indiquer le ratio du compte": "✏️ Indicar el ratio de la cuenta",
"Revenir au ratio calculé sur les torrents du navire": "Volver al ratio calculado con los torrents del barco",
"↺ Effacer": "↺ Borrar",
"⚠️ {0} : ratio du compte {1} (indiqué {2}), sous le minimum du site ({3}).": "⚠️ {0}: ratio de la cuenta {1} (indicado {2}), por debajo del mínimo del sitio ({3}).",
"⚠️ {0} : ratio de vos torrents {1}, sous le minimum du site ({2}).": "⚠️ {0}: ratio de sus torrents {1}, por debajo del mínimo del sitio ({2}).",
"C'est le ratio des seuls torrents du navire : le compte peut avoir du crédit en plus (bonus, Zen gagnés sur C411, crédit de départ). Lire son ratio sur le site et l'indiquer ici : il remplace ce calcul pendant 30 jours. Pour remonter : laisser partager (politique Généreux ou Archive, réserve d'archive), torrents gratuits et partage croisé.": "Es solo el ratio de los torrents del barco: la cuenta puede tener crédito extra (bonus, Zen ganados en C411, crédito inicial). Lea su ratio en el sitio e indíquelo aquí: sustituye este cálculo durante 30 días. Para subirlo: dejar compartir (política Generoso o Archivo, reserva de archivo), torrents gratuitos y siembra cruzada.",
"{0} : ratio du compte ": "{0}: ratio de la cuenta ",
"{0} (indiqué {1}, gardé 30 jours) ": "{0} (indicado {1}, se guarda 30 días) ",
"pas indiqué (seul celui des torrents du navire est connu) ": "sin indicar (solo se conoce el de los torrents del barco) ",
"Règles de vos trackers": "Las reglas de sus trackers",
" (relevées le 20/12/2026 ; à vérifier sur chaque site, qui peut les changer)": " (anotadas el 20/12/2026; a comprobar en cada sitio, que puede cambiarlas)",
"Tracker": "Tracker",
"Partage minimum": "Siembra mínima",
"Exigé par le site": "Exigida por el sitio",
"Puis jusqu'au ratio": "Luego hasta el ratio",
"Sans fin en bibliothèque": "Sin fin en la biblioteca",
"Ratio minimum": "Ratio mínimo",
"Vos torrents": "Sus torrents",
"Particularités": "Particularidades",
"Remettre ce tracker aux valeurs communes": "Devolver este tracker a los valores comunes",
"partage minimum": "siembra mínima",
"ratio visé": "ratio objetivo",
"sans fin en bibliothèque": "sin fin en la biblioteca",
"automatique (oui)": "automático (sí)",
"automatique (non)": "automático (no)",
"oui": "sí",
"non": "no",
"ratio {0} ({1})": "ratio {0} ({1})",
"partage croisé interdit : pas fait": "siembra cruzada prohibida: no se hace",
"Zen": "Zen",
"points de bonus": "puntos de bonus",
"Chaque tracker se règle à part (vide = réglage général ; jamais en dessous de la règle du site), puis « Appliquer ». ↺ remet un tracker au réglage général.": "Cada tracker se ajusta por separado (vacío = ajuste general; nunca por debajo de la regla del sitio), luego «Aplicar». ↺ devuelve un tracker al ajuste general.",
"Pour régler un tracker à part (partage, ratio visé, partage sans fin, comme pour les Zen de C411) : ": "Para ajustar un tracker por separado (siembra, ratio objetivo, siembra sin fin, como para el Zen de C411): ",
"✏️ Régler chaque tracker": "✏️ Ajustar cada tracker",
"Minimum": "Mínimo",
"Au plus": "Como máximo",
"Archive": "Archivo",
"Gratuits": "Gratis",
"manque de place": "falta de espacio",
"jamais vu": "nunca vista",
"vu une fois": "vista una vez",
"vu {0} fois": "vista {0} veces",
"arrivé aujourd'hui": "llegada hoy",
"arrivé hier": "llegada ayer",
"arrivé il y a {0} jours": "llegada hace {0} días",
"mal noté ({0}/10), jamais vu en {1} jours": "mal valorada ({0}/10), nunca vista en {1} días",
"jamais vu en {0} jours": "nunca vista en {0} días",
"tests complets": "pruebas completas",
"Maintenant": "Ahora mismo",
"Aperçu": "Vista previa",
"Mode essai": "Modo prueba",
"Ménage lancé à la main": "Limpieza lanzada a mano",
"Ménage automatique": "Limpieza automática",
"{0} titres supprimés, {1} libérés": "{0} títulos borrados, {1} liberados",
"{0} titre supprimé, {1} libérés": "{0} título borrado, {1} liberados",
"{0} titres partiraient, ≈ {1} gagnés": "{0} títulos se irían, ≈ {1} ganados",
"{0} titre partirait, ≈ {1} gagnés": "{0} título se iría, ≈ {1} ganados",
"rien à supprimer": "nada que borrar",
" · disque rempli à {0} % (le ménage commence à {1} % et s'arrête à {2} %)": " · disco lleno al {0} % (la limpieza empieza al {1} % y para al {2} %)",
"Voir la liste": "Ver la lista",
"« Aperçu » montre ce que le ménage supprimerait maintenant et la place gagnée, sans rien toucher.": "«Vista previa» muestra lo que la limpieza borraría ahora y el espacio ganado, sin tocar nada.",
"{0} remise(s) dans la bibliothèque": "{0} devuelto(s) a la biblioteca",
"{0} partirai(en)t, {1}": "{0} se irían, {1}",
"{0} retirée(s), {1}": "{0} quitado(s), {1}",
"{0} attendent la fin de leur partage minimum ({1})": "{0} esperando a que termine su siembra mínima ({1})",
"{0} fichier(s) illisible(s)": "{0} archivo(s) ilegible(s)",
"Fichiers restés dans les téléchargements, {0} : ": "Archivos que quedan en las descargas, {0}: ",
" · {0} fichiers de la bibliothèque vérifiés": " · {0} archivos de la biblioteca revisados",
"🔍 Aperçu": "🔍 Vista previa",
"Lancer le ménage": "Lanzar la limpieza",
"Supprimer maintenant {0} élément(s), environ {1} ? Ils ne reviendront pas tout seuls (exclus des listes automatiques, plus surveillés).": "¿Borrar {0} elemento(s) ahora, unos {1}? No volverán solos (excluidos de las listas automáticas, ya no seguidos).",
"Lancer le ménage maintenant, avec les règles ci-dessous ? Ce qui est supprimé ne reviendra pas tout seul. (Conseil : « Aperçu » d'abord.)": "¿Lanzar la limpieza ahora, con las reglas de abajo? Lo que se borre no volverá solo. (Consejo: primero «Vista previa».)",
"📥 Faire entrer sa collection": "📥 Traer su colección",
"Des films ou des séries sur un vieux disque ou un ordinateur ? Copiez-les dans le dossier réseau « Arrivages » (\\\\{0}\\Arrivages sous Windows, smb://{1}/Arrivages sur Mac, compte admin) : les films dans « Films », les séries dans « Series ». Puis « Analyser » : le navire reconnaît chaque titre, vous vérifiez, il range.": "¿Películas o series en un disco viejo o un ordenador? Cópielas en la carpeta de red «Arrivages» (\\\\{0}\\Arrivages en Windows, smb://{0}/Arrivages en un Mac, cuenta admin): las películas en «Films», las series en «Series». Luego «Analizar»: el barco reconoce cada título, usted revisa y él los coloca.",
"🔍 Analyser": "🔍 Analizar",
" — déjà dans la bibliothèque": " — ya en la biblioteca",
"— Le laisser dans « Arrivages » —": "— Dejar en «Arrivages» —",
" · {0} épisode(s)": " · {0} episodio(s)",
"Le nom du fichier ne suffit pas pour être sûr : vérifiez que c'est le bon titre.": "El nombre del archivo no basta para estar seguro: compruebe que es el título correcto.",
"à vérifier": "que revisar",
"Pas reconnu : renommer le fichier « Titre (année) », puis relancer l'analyse.": "No reconocido: renombre el archivo «Título (año)» y vuelva a analizar.",
"{0} titre(s) trouvé(s), {1}. Le premier choix est le plus probable ; changez-le si besoin.": "{0} título(s) encontrado(s), {1}. La primera opción es la más probable; cámbiela si hace falta.",
"📥 Faire entrer {0} titre{1}": "📥 Traer {0} título(s)",
"Le dossier « Arrivages » n'existe pas encore : il apparaît au prochain « Appliquer ».": "La carpeta «Arrivages» todavía no existe: aparecerá en el próximo «Aplicar».",
"Rien trouvé dans « Arrivages » ({0}).": "Nada encontrado en «Arrivages» ({0}).",
"{0} titre(s) resté(s) dans « Arrivages »": "{0} título(s) que quedan en «Arrivages»",
"films suivis": "películas seguidas",
"Paramètres → Général → Clé API": "Settings → General → API Key",
"séries suivies": "series seguidas",
"artistes suivis": "artistas seguidos",
"comptes et ce que chacun a vu": "cuentas y lo que ha visto cada uno",
"Tableau de bord → Clés API → ＋": "Dashboard → API Keys → ＋",
"clé refusée": "clave rechazada",
"injoignable (adresse, port, machine éteinte ?)": "inaccesible (¿dirección, puerto, máquina apagada?)",
"{0} compte(s)": "{0} cuenta(s)",
"{0} titre(s)": "{0} título(s)",
"reprise interrompue": "recuperación interrumpida",
"{0} compte(s) retrouvé(s), {1} « vu » reposé(s)": "{0} cuenta(s) emparejada(s), {1} «visto» restaurados",
", {0} en attente de leur fichier": ", {0} esperando su archivo",
" · à créer dans l'Équipage : {0}": " · que crear en la Tripulación: {0}",
"{0} ajouté(s), {1} déjà là": "{0} añadido(s), {1} ya estaban",
", {0} raté(s)": ", {0} fallido(s)",
"Adresse de l'ancien {0}": "Dirección del antiguo {0}",
"Clé API": "Clave API",
"Clé API de l'ancien {0} ({1})": "Clave API del antiguo {0} ({1})",
"Remplir l'adresse et la clé d'au moins une appli.": "Rellene la dirección y la clave de al menos una app.",
"🧳 Reprendre une installation existante": "🧳 Recuperar una instalación existente",
"Radarr, Sonarr, Lidarr ou Jellyfin tournaient déjà sur une autre machine ? Donnez leur adresse et leur clé API (l'endroit où la trouver est indiqué sous chaque ligne) : le navire reprend les films, séries et artistes suivis, rapproche les comptes Jellyfin par leur nom et remet « vu » ce que chacun avait vu. Rien n'est effacé ni changé sur l'ancienne machine. Les fichiers eux-mêmes passent par le dossier « Arrivages », juste au-dessus.": "¿Radarr, Sonarr, Lidarr o Jellyfin ya funcionaban en otra máquina? Indique su dirección y su clave API (dónde encontrarla se indica bajo cada línea): el barco recupera las películas, series y artistas seguidos, empareja las cuentas de Jellyfin por nombre y marca como «visto» lo que cada uno había visto. No se borra ni se cambia nada en la máquina antigua. Los archivos en sí llegan por la carpeta «Arrivages», justo encima.",
"Aller chercher tout de suite les titres suivis qui manquent (ils se téléchargent : attention à la place sur le disque)": "Traer enseguida los títulos seguidos que faltan (se descargan: cuidado con el espacio en disco)",
"🔌 Tester": "🔌 Probar",
"Reprendre maintenant les listes et ce qui a été vu ? Rien n'est changé sur l'ancienne machine.": "¿Recuperar ahora las listas y lo visto? No se cambia nada en la máquina antigua.",
"🧳 Reprendre": "🧳 Recuperar",
"refusé par {0} (une copie aussi bonne est peut-être déjà là)": "rechazado por {0} (puede que ya haya una copia igual de buena)",
"plus dans Arrivages": "ya no está en Arrivages",
"aucun épisode reconnu": "ningún episodio reconocido",
"fichier refusé": "archivo rechazado",
"import interrompu": "importación interrumpida",
"fiche introuvable": "ficha no encontrada",
"Faire entrer {0} titre(s) dans la bibliothèque ? Les fichiers quittent « Arrivages », sont renommés proprement et protégés du ménage automatique. Rien n'est téléchargé.": "¿Pasar {0} título(s) a la biblioteca? Los archivos salen de «Arrivages», reciben nombres limpios y quedan protegidos de la limpieza automática. No se descarga nada.",
"30 minutes": "30 minutos",
"1 jour": "1 día",
"2 semaines": "2 semanas",
"pour toujours": "para siempre",
"Éjecter le disque « {0} » ? Ses films et sa musique disparaissent des applis jusqu'à ce qu'il soit rebranché (rien n'est effacé).": "¿Expulsar el disco «{0}»? Sus películas y su música desaparecen de las apps hasta que se vuelva a conectar (no se borra nada).",
"Éjection de « {0} » en cours…": "Expulsando «{0}»…",
"Adresse du serveur : la nouvelle répond dès la fin du script, l'actuelle jusqu'au prochain redémarrage. Si l'annuaire (DNS) de la box ou d'appareils est réglé sur l'adresse actuelle, le changer ensuite.": "Dirección del servidor: la nueva responde en cuanto termina el script, la actual hasta el próximo reinicio. Si la guía (DNS) del router o de los aparatos apunta a la dirección actual, cámbiela después.",
"Appliquer {0} modifications ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "¿Aplicar {0} cambios? El barco se actualizará (unos minutos; los servicios solo se reinician si el cambio les afecta).",
"Appliquer 1 modification ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "¿Aplicar 1 cambio? El barco se actualizará (unos minutos; los servicios solo se reinician si el cambio les afecta).",
"Remplir d'abord le chemin du dossier.": "Primero rellene la ruta de la carpeta.",
"Chemin à corriger d'abord.": "Primero corrija la ruta.",
"⏳ Recherche en cours…": "⏳ Buscando…",
"🔎 Chercher les partages du réseau": "🔎 Buscar las carpetas compartidas de la red",
"une dizaine de secondes": "unos diez segundos",
"{0} trouvé(s), {1}": "{0} encontrado(s), {1}",
"Trouve les dossiers partagés de la maison : NAS, box (Freebox…), ordinateurs.": "Encuentra las carpetas compartidas de la casa: NAS, router, ordenadores.",
"Aucun partage trouvé sur le réseau local.": "Ninguna carpeta compartida encontrada en la red local.",
"Pas de réseau local (serveur loué ?) : rien à chercher.": "Sin red local (¿servidor alquilado?): nada que buscar.",
"Utiliser pour": "Usar para",
"Utiliser pour…": "Usar para…",
"ouvert à ": "abierto a ",
"chemin à compléter": "ruta que completar",
"⏳ Essai en cours (jusqu'à une minute)…": "⏳ Probando (hasta un minuto)…",
"✅ Accès vérifié": "✅ Acceso comprobado",
"❌ Accès impossible": "❌ Sin acceso",
"Appliquer": "Aplicar",
"Appliquer ou annuler les modifications en attente, puis changer de langue.": "Aplique o cancele los cambios pendientes y luego cambie el idioma.",
"Aucune modification en attente": "Ningún cambio pendiente",
"Bilan en cours…": "Revisión en curso…",
"Caractères non permis.": "Caracteres no permitidos.",
"Changer une option ci-dessus, puis « Appliquer ».": "Cambie una opción de arriba y luego «Aplicar».",
"Changé sur cette page": "Cambiado en esta página",
"Chargement…": "Cargando…",
"Demande envoyée : vérification puis relance du script…": "Solicitud enviada: comprobación y luego nueva ejecución del script…",
"Dernière mise à jour,": "Última actualización,",
"Disque USB": "Disco USB",
"Disque interne": "Disco interno",
"Disque du serveur seul. Pour plus de place : rubrique « Plus de place ».": "Solo el disco del servidor. Para más espacio: sección «Más espacio».",
"Entre": "Entre",
"et": "y",
"Format attendu : début-fin en heures, ex. 18-24.": "Formato esperado: inicio-fin en horas, p. ej. 18-24.",
"Mise à jour en cours…": "Actualización en curso…",
"La page se reconnecte toute seule.": "La página se reconecta sola.",
"Le bilan se refait chaque matin. Les mises à jour passent le dimanche à 4 h. En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "La revisión se vuelve a hacer cada mañana. Las actualizaciones llegan el domingo a las 4 h. En línea de comandos: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"Le script se relance pour les appliquer.": "El script se vuelve a ejecutar para aplicarlos.",
"Le serveur tourne sans écran ni clavier : l'éteindre d'ici avant de le débrancher, de le déplacer ou de partir longtemps. Pour le rallumer : un appui sur le bouton marche du PC, tout redémarre seul en 3 minutes environ.": "El servidor funciona sin pantalla ni teclado: apáguelo desde aquí antes de desenchufarlo, moverlo o irse mucho tiempo. Para volver a encenderlo: pulse el botón de encendido del PC, todo vuelve a arrancar solo en unos 3 minutos.",
"Les réglages avancés sont choisis automatiquement.": "Los ajustes avanzados se eligen automáticamente.",
"détails réglés tout seuls, rappelés en gris. Mode Expert pour les changer.": "detalles configurados solos, recordados en gris. Modo Experto para cambiarlos.",
"Réglé tout seul :": "Configurado solo:",
"réglage avancé": "ajuste avanzado",
"réglages avancés": "ajustes avanzados",
"Réglés tout seuls en mode Automatique. Mode Expert pour les changer.": "Configurados solos en modo Automático. Modo Experto para cambiarlos.",
"aucun": "ninguno",
"NAS d'appoint": "NAS adicional",
"Non envoyé : ": "No enviado: ",
"Changer ce qu'on veut, puis « Appliquer » : le navire se met à jour tout seul en quelques minutes. Dans le doute, ne rien toucher : tout marche déjà.": "Cambie lo que quiera y luego «Aplicar»: el barco se actualiza solo en unos minutos. En caso de duda, no toque nada: todo funciona ya.",
"Page indisponible : ": "Página no disponible: ",
"Redémarrer le serveur ? Tout est coupé environ 3 minutes, puis revient seul.": "¿Reiniciar el servidor? Todo se corta unos 3 minutos y luego vuelve solo.",
"Revenir à la valeur par défaut (celle écrite dans le script)": "Volver al valor por defecto (el escrito en el script)",
"Réessayer": "Reintentar",
"Réglage avancé : masqué en mode Automatique": "Ajuste avanzado: oculto en modo Automático",
"Réglages du navire": "Ajustes del barco",
"Réservé aux administrateurs.": "Solo para administradores.",
"Tous les réglages sont visibles ; les réglages avancés sont marqués « avancé ».": "Todos los ajustes están visibles; los ajustes avanzados están marcados «avanzado».",
"Valeur imposée au dernier lancement du script (ligne de commande) : elle l'emporte sur cette page": "Valor impuesto en la última ejecución del script (línea de comandos): prevalece sobre esta página",
"a été personnalisé à la main :": "se ha personalizado a mano:",
"ont été personnalisés à la main :": "se han personalizado a mano:",
"annuler": "cancelar",
"avancé": "avanzado",
"bilan du": "revisión del",
"démarrage…": "arrancando…",
"imposé au lancement": "impuesto al arrancar",
"lecture seule": "solo lectura",
"modification en attente": "cambio pendiente",
"modifications en attente": "cambios pendientes",
"modifié ici": "cambiado aquí",
"modifiée": "cambiada",
"modifiées": "cambiadas",
"point en ordre": "punto en orden",
"points en ordre": "puntos en orden",
"remettre par défaut": "restablecer",
"retour à la valeur par défaut": "vuelta al valor por defecto",
"réglage avancé personnalisé": "ajuste avanzado personalizado",
"réglages avancés personnalisés": "ajustes avanzados personalizados",
"tout remettre en automatique": "volver a ponerlo todo en automático",
"« Appliquer » lance la mise à jour du navire (quelques minutes).": "«Aplicar» lanza la actualización del barco (unos minutos).",
"Étape": "Paso",
"Éteindre le serveur ? Films, musique, livres et pages d'administration seront coupés pour toute la maison.\n\nPour le rallumer : appuyer sur le bouton marche du PC.": "¿Apagar el servidor? Películas, música, libros y páginas de administración quedarán cortados para toda la casa.\n\nPara volver a encenderlo: pulsar el botón de encendido del PC.",
"à corriger": "que corregir",
"•••••• (inchangé)": "•••••• (sin cambios)",
"← Accueil": "← Inicio",
"⏏️ Éjecter": "⏏️ Expulsar",
"⏳ Application en cours": "⏳ Aplicando",
"⏳ En attente": "⏳ En espera",
"⏳ Le serveur redémarre des services": "⏳ El servidor reinicia servicios",
"En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "En línea de comandos: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"⚠️ Erreur d'affichage de la page": "⚠️ Error al mostrar la página",
" — recharger la page ; si elle revient, la signaler (ArrMada, GitHub).": " — recargue la página; si vuelve a pasar, avise (ArrMada, GitHub).",
"⏳ Mise à jour en cours : ": "⏳ Actualización en curso: ",
"🔌 Demande d'extinction envoyée…": "🔌 Solicitud de apagado enviada…",
"🔌 Serveur": "🔌 Servidor",
"🔌 Éteindre": "🔌 Apagar",
"⚠️ Rien n'a été appliqué": "⚠️ No se ha aplicado nada",
"⚠️ Toujours « Éjecter » un disque USB avant de le débrancher, et ne jamais toucher à son dossier ArrMada depuis un autre ordinateur : les applis perdraient la trace des films.": "⚠️ Siempre «Expulsar» un disco USB antes de desconectarlo, y nunca tocar su carpeta ArrMada desde otro ordenador: las apps perderían la pista de las películas.",
"✅ Réglages appliqués": "✅ Ajustes aplicados",
"✨ Automatique": "✨ Automático",
"🛠️ Expert": "🛠️ Experto",
"❌ Échec": "❌ Fallo",
"🔄 Demande de redémarrage envoyée…": "🔄 Solicitud de reinicio enviada…",
"🔄 Mode dernière version automatique, pour toutes les applis.": "🔄 Última versión automática, para todas las apps.",
"🔄 Redémarrer": "🔄 Reiniciar",
"🩺 Refaire le bilan": "🩺 Volver a hacer la revisión",
"disque du serveur d'abord": "primero el disco del servidor",
"disques ajoutés d'abord": "primero los discos añadidos",
"NAS d'abord": "primero el NAS",
"le disque le plus libre d'abord": "primero el disco más libre",
"tout sur le NAS": "todo en el NAS",
"✅ branché": "✅ conectado",
"⚪ débranché": "⚪ desconectado",
"⏏️ éjecté : peut être débranché": "⏏️ expulsado: se puede desconectar",
"❌ injoignable (NAS éteint, adresse ou réseau)": "❌ inaccesible (NAS apagado, dirección o red)",
"⛔ écriture refusée : le compte du NAS n'a pas le droit d'écrire dans ce dossier": "⛔ escritura rechazada: la cuenta del NAS no puede escribir en esta carpeta",
"⛔ pas un dossier dédié : il contient autre chose que des médias d'ArrMada (indiquer un dossier vide)": "⛔ no es una carpeta dedicada: contiene más que medios de ArrMada (indique una carpeta vacía)",
"Applis": "Apps",
"Tâches de fond": "Tareas de fondo",
"Adresse du serveur": "Dirección del servidor",
"Page d'accueil": "Página de inicio",
"Santé des disques": "Salud de los discos",
"Système": "Sistema",
"Heure": "Hora",
"Mémoire": "Memoria",
"Alertes": "Avisos",
"Les applis": "Las apps",
"Internet et VPN": "Internet y VPN",
"Les disques": "Los discos",
"Le serveur": "El servidor",
"Mémoire (RAM)": "Memoria (RAM)",
"Adresse IP": "Dirección IP",
"français": "francés",
"allemand": "alemán",
"espagnol": "español",
"italien": "italiano",
"portugais du Brésil": "portugués de Brasil",
"anglais": "inglés",
"action inconnue": "acción desconocida",
"adresse ou clé de {0} non valable": "dirección o clave de {0} no válida",
"appli inconnue": "app desconocida",
"applis manquantes": "faltan apps",
"aucun titre choisi": "ningún título elegido",
"aucune appli en mode dégradé à ce nom": "ninguna app en modo degradado con este nombre",
"aucune appli remplie": "ninguna app rellenada",
"avertissement ou durée non permis": "aviso o duración no permitidos",
"choix manquants": "faltan opciones",
"choix non permis": "opción no permitida",
"demande invalide": "solicitud no válida",
"disque inconnu ou non éjectable": "disco desconocido o no expulsable",
"durée non permise": "duración no permitida",
"export introuvable : le refaire": "exportación no encontrada: vuelva a hacerla",
"identifiant invalide": "identificador no válido",
"image invalide": "imagen no válida",
"introuvable": "no encontrado",
"pas de réparation automatique pour ce code": "no hay reparación automática para este código",
"refusé": "rechazado",
"rien à faire": "nada que hacer",
"une mise à jour d'ArrMada est en cours": "hay una actualización de ArrMada en curso",
"une recherche ou un essai est déjà en cours": "ya hay una búsqueda o una prueba en curso",
"valeur non permise": "valor no permitido",
"version non installable": "versión no instalable",
"Clé API : ": "Clave API: ",
"Films et séries jusqu'à « {0} ».": "Películas y series hasta «{0}».",
"Jusqu'à « {0} », films non classés bloqués ; pas de mot de passe dans Jellyfin, plus simple sur la télé.": "Hasta «{0}», películas sin calificar bloqueadas; sin contraseña en Jellyfin, más fácil en la tele.",
"Seulement « {0} » ; films non classés bloqués, pas de mot de passe dans Jellyfin.": "Solo «{0}»; películas sin calificar bloqueadas, sin contraseña en Jellyfin.",
"moins de {0} ans": "menos de {0} años",
"{0} à {1} ans": "de {0} a {1} años",
"{0} ans et plus": "{0} años o más",
"Le bon palier se choisit tout seul, et change tout seul aux anniversaires ({0} ans ; {1}). Vide : choisir le palier ci-dessous.": "El nivel adecuado se elige solo y cambia solo en los cumpleaños ({0} años; {1}). Vacío: elegir el nivel abajo.",
"{0} ans": "{0} años",
"Sur c411.org, page Intégrations API : créer une clé en cochant « Torznab/RSS » et « Profil (lecture) », puis la mettre dans le réglage « C411 : clé API » (rubrique Téléchargements) et « Appliquer ».": "En c411.org, página Integraciones API: crear una clave marcando «Torznab/RSS» y «Profil (lecture)», luego ponerla en el ajuste «C411: clave API» (sección Descargas) y «Aplicar».",
"🔑 Votre clé C411 n'a pas le droit « Profil (lecture) » : le vrai ratio du compte et ses Zen ne peuvent pas être lus.": "🔑 Su clave de C411 no tiene el permiso «Profil (lecture)»: no se pueden leer el ratio real de la cuenta ni sus Zen.",
"🔑 C411 refuse la clé API (supprimée sur le site, ou mal recopiée).": "🔑 C411 rechaza la clave API (borrada en el sitio, o mal copiada).",
" (solde insuffisant)": " (saldo insuficiente)",
"⛔ C411 bloque le téléchargement{0}.": "⛔ C411 bloquea la descarga{0}.",
"Ses téléchargements sont en pause et ses recherches automatiques coupées ; le partage continue et rétablit le compte. Sur le site, les Zen s'échangent aussi contre du crédit (1 Zen = 1 Go).": "Sus descargas están en pausa y sus búsquedas automáticas cortadas; la compartición sigue y restablece la cuenta. En el sitio, los Zen también se cambian por crédito (1 Zen = 1 GB).",
"{0} Zen à dépenser": "{0} Zen para gastar",
" ({0} gagnés en tout)": " ({0} ganados en total)",
"téléchargement bloqué": "descarga bloqueada",
"téléchargement permis": "descarga permitida",
"téléchargements gratuits en cours sur le site": "descargas gratuitas en curso en el sitio",
" ; C411 ne répond pas depuis {0}": "; C411 no responde desde {0}",
"🇫🇷 Compte C411 : ": "🇫🇷 Cuenta de C411: ",
"⚠️ {0} : ratio du compte {1} (lu sur le site {2}), sous le minimum du site ({3}).": "⚠️ {0}: ratio de la cuenta {1} (leído en el sitio {2}), por debajo del mínimo del sitio ({3}).",
"{0} (lu sur le site {1}) ": "{0} (leído en el sitio {1}) ",
" (lu {0}": " (leído {0}",
"ratio du compte {0} ({1} envoyés, {2} reçus, crédit compris)": "ratio de la cuenta {0} ({1} enviados, {2} recibidos, crédito incluido)",
" (dernière lecture réussie {0}": " (última lectura correcta {0}",
"🎁 Torrents gratuits gardés : {0}, {1} pris sur {2}": "🎁 Torrents gratuitos conservados: {0}, {1} ocupados de {2}",
"{0} peuvent partir ({1})": "{0} pueden irse ({1})",
"aucun ne peut partir : partage minimum en cours": "ninguno puede irse: mínimo de compartición en curso",
"Supprimer maintenant {0} torrents gratuits et leurs fichiers ({1}) ? Leur partage minimum est fait.": "¿Eliminar ahora {0} torrents gratuitos y sus archivos ({1})? Su mínimo de compartición está cumplido.",
"🧹 Nettoyer maintenant": "🧹 Limpiar ahora",
"≈ {0}, place pleine en {1} jours": "≈ {0}, espacio lleno en {1} días",
"📦 Place à prévoir selon la durée de garde": "📦 Espacio necesario según el tiempo de conservación",
"Durée de garde": "Conservación",
"Place (estimation)": "Espacio (estimación)",
"Ensuite": "Después",
"Règle commune du palier": "Regla común del nivel",
"Au moins 3 mois": "Al menos 3 meses",
"Au moins 6 mois": "Al menos 6 meses",
"Au moins 1 an": "Al menos 1 año",
"retirés après leur partage": "retirados tras compartirlos",
"Jusqu'à la place pleine": "Hasta llenar el espacio",
"les plus inactifs cèdent la place aux nouveaux": "los más inactivos dejan sitio a los nuevos",
"Toujours (nettoyage à la main)": "Siempre (limpieza a mano)",
"place pleine : plus aucun ajout": "espacio lleno: no se añade nada más",
"🧹 Tout nettoyer": "🧹 Limpiar todo",
"Catégorie « {0} » : supprimer maintenant {1} torrents gratuits et leurs fichiers ({2}) ? Leur partage minimum est fait.": "Categoría «{0}»: ¿eliminar ahora {1} torrents gratuitos y sus archivos ({2})? Su mínimo de compartición está cumplido.",
"🧹 Nettoyer": "🧹 Limpiar",
"Catégorie": "Categoría",
"Torrents": "Torrents",
"Place prise": "Espacio ocupado",
"Peut partir": "Puede irse",
"🎧 Livres audio et podcasts": "🎧 Audiolibros y pódcasts",
"📚 Livres et BD": "📚 Libros y cómics",
"📰 Presse": "📰 Prensa",
"🎮 Jeux vidéo": "🎮 Videojuegos",
"💿 Applications": "💿 Aplicaciones",
"🎓 Formation": "🎓 Formación",
"🎤 Clips, concerts et spectacles": "🎤 Clips, conciertos y espectáculos",
"⚽ Sport": "⚽ Deporte",
"📡 Émissions TV": "📡 Programas de TV",
"🔞 Adulte": "🔞 Adultos",
"📦 Autre": "📦 Otros",
"🎉 Tout C411 est gratuit en ce moment.": "🎉 Todo C411 es gratis en este momento.",
"Mode « catégories variées » activé : les torrents du jour viennent des catégories que vous ne regardez pas.": "Modo «categorías variadas» activado: los torrents del día vienen de las categorías que usted no ve.",
"Rien n'est compté comme reçu, tout l'envoi compte : le bon moment pour prendre aussi jeux, applications, presse ou sport, et varier le compte.": "Nada cuenta como recibido y todo lo enviado cuenta: el buen momento para tomar también juegos, aplicaciones, prensa o deporte, y variar la cuenta.",
"Désactiver": "Desactivar",
" Puis « Appliquer » en bas de la page.": " Luego «Aplicar» al final de la página.",
"Choisir ceux qui entrent dans la bibliothèque (Jellyfin). Aucune place en plus, et le partage continue.": "Elegir cuáles entran en la biblioteca (Jellyfin). Sin ocupar más espacio, y se siguen compartiendo.",
"📥 Vers Jellyfin": "📥 A Jellyfin",
"— Ne pas le prendre —": "— No tomarlo —",
"Torrent gratuit terminé : il entre sans prendre de place en plus, et reste en partage.": "Torrent gratuito terminado: entra sin ocupar más espacio y se sigue compartiendo.",
"🎁 gratuit": "🎁 gratis",
"🎄 {0} : calendrier de l'Avent": "🎄 {0}: calendario de Adviento",
"Un cadeau par jour à ouvrir sur le site (Profile > Gifts) ; un jour manqué est perdu.": "Un regalo al día para abrir en el sitio (Profile > Gifts); un día perdido no se recupera.",
"Pensez à ouvrir la case du jour sur le site.": "Recuerde abrir la casilla de hoy en el sitio.",
"Ouvrir le site ↗": "Abrir el sitio ↗",
"C'est fait pour aujourd'hui": "Hecho por hoy",
"Plus cette année": "No más este año",
" (hors sites où vous êtes déjà)": " (aparte de los sitios donde ya está)",
", {0} où vous êtes déjà": ", {0} donde ya está",
"déjà inscrit": "ya inscrito",
"🔑 TorrentLeech refuse l'identifiant ou le mot de passe.": "🔑 TorrentLeech rechaza el usuario o la contraseña.",
"À corriger dans « Trackers privés » ; prochain essai dans 24 heures sinon.": "Corríjalo en «Trackers privados»; si no, próximo intento en 24 horas.",
"🔑 TorrentLeech demande la double authentification.": "🔑 TorrentLeech pide la doble autenticación.",
"Copier le jeton « Alt 2FA Token » de votre profil sur le site dans « Trackers privés ».": "Copie el «Alt 2FA Token» de su perfil en el sitio en «Trackers privados».",
"🔎 La page de profil de TorrentLeech a changé : compte illisible.": "🔎 La página de perfil de TorrentLeech ha cambiado: cuenta ilegible.",
"Les téléchargements ne sont pas touchés ; une mise à jour d'ArrMada réglera la lecture.": "Las descargas no se ven afectadas; una actualización de ArrMada arreglará la lectura.",
"⚠️ TorrentLeech : {0} « hit and run » sur le compte.": "⚠️ TorrentLeech: {0} «hit and run» en la cuenta.",
"Des torrents retirés trop tôt : les remettre en partage (liste sur le site : Profile > H&R).": "Torrents retirados demasiado pronto: vuelva a compartirlos (lista en el sitio: Profile > H&R).",
"rien reçu pour l'instant, ratio infini ({0} envoyés)": "nada recibido todavía, ratio infinito ({0} enviados)",
"{0} points TL": "{0} puntos TL",
"aucun « hit and run »": "ningún «hit and run»",
"classe {0}": "clase {0}",
"🎁 cadeau du jour pris ({0})": "🎁 regalo de hoy recogido ({0})",
" ; TorrentLeech ne répond pas depuis {0}": "; TorrentLeech no responde desde {0}",
"🌍 Compte TorrentLeech : ": "🌍 Cuenta de TorrentLeech: ",
"Communauté russe": "Comunidad rusa",
"Communauté française": "Comunidad francesa",
"Communauté allemande": "Comunidad alemana",
"Communauté espagnole": "Comunidad española",
"Communauté italienne": "Comunidad italiana",
"Communauté brésilienne": "Comunidad brasileña",
"International · livres": "Internacional · libros",
"International · musique": "Internacional · música",
"International": "Internacional",
"Vos comptes": "Sus cuentas",
"Autres sites : toucher une carte pour ajouter son compte": "Otros sitios: toque una tarjeta para añadir su cuenta",
"⚠️ il manque : {0}": "⚠️ falta: {0}",
"✏️ à appliquer": "✏️ por aplicar",
"✅ compte renseigné": "✅ cuenta indicada",
"🩺 Santé": "🩺 Salud",
"🗄️ Stockage": "🗄️ Almacenamiento",
"⚙️ Réglages": "⚙️ Ajustes",
"Bilan": "Revisión",
"état, mises à jour, sauvegarde": "estado, actualizaciones, copia de seguridad",
"Serveur": "Servidor",
"redémarrer, éteindre": "reiniciar, apagar",
"Place": "Espacio",
"ce qui est pris, ce qui reste": "lo ocupado, lo que queda",
"Rubriques": "Secciones",
"Une nouvelle version attend votre accord : un changement important a été repéré, l'appli reste donc comme elle est. « Installer » s'occupe de tout ; si la nouvelle version ne démarre pas, l'ancienne revient toute seule.": "Una nueva versión espera su aprobación: se ha detectado un cambio importante, así que la app se queda como está. «Instalar» se encarga de todo; si la nueva versión no arranca, la antigua vuelve sola.",
"{0} : nouvelle version {1}": "{0}: nueva versión {1}",
"{0} : nouvelle version disponible": "{0}: nueva versión disponible",
"Installée : {0}": "Instalada: {0}",
"⬆️ Installer": "⬆️ Instalar",
"sa façon de démarrer a changé": "ha cambiado su forma de arrancar",
"ses ports réseau ont changé": "han cambiado sus puertos de red",
"ses dossiers de données ont changé": "han cambiado sus carpetas de datos",
"son compte utilisateur a changé": "ha cambiado su cuenta de usuario",
"c'est une version majeure, avec souvent des réglages qui changent": "es una versión mayor, a menudo con ajustes que cambian",
"ses notes de version annoncent un changement à surveiller": "sus notas de versión anuncian un cambio que vigilar",
"la nouvelle version ne démarrait pas : l'ancienne est revenue, avec ses réglages": "la nueva versión no arrancaba: ha vuelto la antigua, con sus ajustes",
"Installer la nouvelle version de {0} ?\n\nElle attendait votre accord : {1}.\n\nL'appli redémarre pendant 1 à 2 minutes. Si elle ne repart pas, l'ancienne version revient toute seule, avec ses réglages.": "¿Instalar la nueva versión de {0}?\n\nEsperaba su aprobación: {1}.\n\nLa app se reinicia durante 1 a 2 minutos. Si no vuelve, la versión antigua regresa sola, con sus ajustes.",
"Un bouton est proposé ? Il suffit. Sinon, les passages en gris sont des commandes à lancer dans un terminal, sur le serveur (manuel du capitaine, 6).": "¿Hay un botón? Basta con él. Si no, las partes en gris son comandos que se ejecutan en un terminal, en el servidor (manual del capitán, 6).",
"le reste attend votre accord": "el resto espera su aprobación",
"retour à l'ancienne version pour certaines": "algunas han vuelto a la versión antigua",
"❌ échec": "❌ error",
"Mise à jour en attente": "Actualización en espera",
"🎁 Comparer les quantités de torrents gratuits": "🎁 Comparar las cantidades de torrents gratuitos",
"Palier": "Nivel",
"Par jour": "Al día",
"Taille de chacun": "Tamaño de cada uno",
"Place sur vos disques": "Espacio en sus discos",
"Intensif": "Intensivo",
"🚀 C411 est entièrement gratuit : le palier Turbo peut valoir le coup.": "🚀 C411 es totalmente gratuito: el nivel Turbo puede merecer la pena.",
"Il fait sauter les limites et le bridage qui préserve la bande passante aux heures de pointe (réglage « Quantité de torrents gratuits », puis « Appliquer »).": "Quita los límites y el frenado que reserva ancho de banda en las horas punta (ajuste «Cantidad de torrents gratuitos», luego «Aplicar»).",
"⚠️ Freeleech terminé, Turbo encore actif : la bande passante n'est plus préservée aux heures de pointe.": "⚠️ Freeleech terminado, Turbo aún activo: ya no se reserva ancho de banda en las horas punta.",
"qBittorrent : reçus, envoyés, personnes servies": "qBittorrent: recibiendo, enviando, personas atendidas",
"pendant un freeleech": "durante un freeleech",
"Maximum": "Máximo",
"8 à 16 To": "de 8 a 16 TB",
"16 à 32 To": "de 16 a 32 TB",
"32 To et plus": "32 TB o más",
"{0} Go au plus": "{0} GB como máximo",
"🔊 Langue des films et des séries": "🔊 Idioma de las películas y series",
"{0} (langue du navire)": "{0} (idioma del barco)",
"Version originale : la langue du tournage": "Versión original: el idioma del rodaje",
"La bande son lancée d'office. Si le film ne l'a pas, il joue celle qu'il a. L'autre reste à portée de main pendant la lecture (menu Audio).": "La pista de audio que arranca sola. Si la película no la tiene, suena la que tenga. La otra queda a mano durante la reproducción (menú Audio).",
"💬 Sous-titres": "💬 Subtítulos",
"Seulement si besoin (conseillé)": "Solo si hace falta (recomendado)",
"Affichés quand on entend une autre langue que celle des sous-titres.": "Aparecen cuando se oye un idioma distinto del de los subtítulos.",
"🦻 Toujours affichés": "🦻 Siempre visibles",
"Pour un membre sourd ou malentendant, ou pour apprendre une langue.": "Para un miembro sordo o con dificultades auditivas, o para aprender un idioma.",
"Jamais": "Nunca",
"Le bouton CC permet de les afficher au cas par cas.": "El botón CC permite mostrarlos caso por caso.",
"Langue des sous-titres": "Idioma de los subtítulos",
"⚠️ Le réglage « Films et séries avec deux bandes son » (rubrique Films et séries) est coupé : beaucoup de films n'auront que la langue du navire.": "⚠️ El ajuste «Películas y series con dos pistas de audio» (sección Películas y series) está desactivado: muchas películas solo tendrán el idioma del barco.",
"Les prochains films et épisodes sont pris de préférence avec deux bandes son (langue du navire et version originale). Ceux déjà là gardent les leurs.": "Las próximas películas y episodios se toman de preferencia con dos pistas de audio (idioma del barco y versión original). Los que ya están conservan las suyas.",
"Langues": "Idiomas",
"version originale": "versión original",
"sans sous-titres": "sin subtítulos",
"sous-titres toujours affichés ({0})": "subtítulos siempre visibles ({0})",
"sous-titres si besoin ({0})": "subtítulos si hace falta ({0})",
"Ratio de chaque tracker": "Ratio de cada tracker",
"Autres sources": "Otras fuentes",
"sans effet sur vos trackers": "sin efecto en sus trackers",
"aucun torrent pour l'instant": "ningún torrent por ahora",
"ratio des torrents, visé : {0}": "ratio de los torrents, objetivo: {0}",
"ratio du compte : {0}": "ratio de la cuenta: {0}",
"{0} torrent(s) · ⬆️ {1} · ⬇️ {2}": "{0} torrent(s) · ⬆️ {1} · ⬇️ {2}"
},
"msg": [
"las $1 funcionan",
"sin errores",
"ninguna falla",
"activo",
"responde",
"buena",
"en hora",
"sincronizada",
"$1 % usado",
"$1 libres",
"al día",
"último reinicio automático el",
"aviso ignorado hasta el",
"ninguna",
" a las $1:$2",
" a las $1"
],
"schema": {
"groupes": {
"Famille": {
"groupe": "Familia",
"resume": "cuentas, interfaz, página de inicio de sesión, tiempo, carpetas compartidas"
},
"Films et séries": {
"groupe": "Películas y series",
"resume": "calidad, versiones dobladas, películas de éxito"
},
"Musique": {
"groupe": "Música",
"resume": "artistas seguidos, calidad, descubrimientos"
},
"Livres": {
"groupe": "Libros",
"resume": "autores seguidos"
},
"Sous-titres": {
"groupe": "Subtítulos",
"resume": "modo para personas sordas o con problemas de audición"
},
"Alertes": {
"groupe": "Avisos",
"resume": "avisar a los móviles cuando algo falla, contraseña olvidada"
},
"Entretien": {
"groupe": "Mantenimiento",
"resume": "actualizaciones, reinicio nocturno, copia de seguridad, pruebas",
"note": "Las acciones a demanda (hacer copia ahora, pruebas completas, cambiar de servidor VPN) están justo encima; la limpieza de los discos, en la pestaña Almacenamiento."
},
"Quotas du disque": {
"groupe": "Cuotas de disco",
"resume": "espacio para cada tipo de medio",
"note": "El espacio que ocupa cada tipo se muestra justo debajo, actualizado cada 2 horas."
},
"Ménage du disque": {
"groupe": "Limpieza de los discos",
"resume": "hacer sitio: vista previa, reglas, limpieza a mano"
},
"Plus de place": {
"groupe": "Más espacio",
"resume": "otros discos, internos o USB",
"note": "Espacio extra para las descargas nuevas, sumado al del servidor. La carpeta extra en un NAS se configura en la sección NAS, justo debajo."
},
"NAS": {
"groupe": "NAS",
"resume": "colección ya en el NAS, carpeta extra",
"note": "Colección: las películas, series y música ya guardadas en el NAS aparecen en las apps, sin que allí se cambien ni se borren nunca. Carpeta extra: una carpeta aparte donde también pueden ir las descargas nuevas, para tener más espacio."
},
"VPN des téléchargements": {
"groupe": "VPN de descargas",
"resume": "proveedor y credenciales",
"note": "Las descargas salen por esta VPN, nunca por la conexión de la casa. ⭐ = redirección de puertos: los torrents comparten mucho mejor. Comparativa: manual del capitán, 4.12."
},
"Sites de recherche": {
"groupe": "Sitios de búsqueda",
"resume": "sitios donde se buscan las descargas",
"note": "La lista de sitios públicos se mantiene sola. Aquí: los sitios que hay que conservar pase lo que pase. Cuentas de trackers privados: sección siguiente."
},
"Trackers privés": {
"groupe": "Trackers privados",
"resume": "cuentas de trackers privados: más fuentes, mejor calidad",
"note": "Un tracker privado es un sitio de torrents solo por invitación, donde se tiene una cuenta. Nada obligatorio: ¿una cuenta en un tracker? Pegue su clave en su campo y se añade solo. Las claves no se vuelven a mostrar. ⚠️ Nunca compre ni intercambie una invitación: está prohibido en todas partes (se banea toda la cadena) y a menudo es una estafa. Cada torrent se queda sembrando al menos 14 días, más si el sitio lo exige, sin espacio extra: detalles en Compartir y ratio."
},
"Partage et ratio": {
"groupe": "Compartir y ratio",
"resume": "compartir en los trackers privados, mantener un buen ratio",
"note": "Un buen ratio sin trampas: todo lo contado se ha enviado de verdad. ⚠️ Nunca falsifique subidas (RatioMaster y similares): los trackers lo detectan cruzando las estadísticas de todos, y banean."
},
"Connexion Internet": {
"groupe": "Conexión a Internet",
"resume": "dar prioridad a la casa"
},
"Accès à distance": {
"groupe": "Acceso remoto",
"resume": "ver fuera de casa (Tailscale)"
},
"Réseau": {
"groupe": "Red",
"resume": "el nombre del barco, la dirección del servidor en casa"
},
"Modes": {
"groupe": "Modos",
"resume": "idioma, descargas, obras libres, versión completa o ligera"
}
},
"options": {
"FAMILLE_MEMBRES": {
"label": "Perfiles preparados en la instalación (Jellyfin y Navidrome)",
"aide": "Un nombre (sin acentos ni espacios) y una edad por persona. Perfiles creados desactivados, una sola vez; quitar uno no borra nada. Para crear, activar o cambiar una cuenta: botón «👥 Gestionar la tripulación» arriba de esta sección."
},
"JELLYFIN_PROFILES": {
"label": "Perfiles compartidos de Jellyfin sin contraseña",
"aide": "Tarjetas en la pantalla de inicio de Jellyfin, sin contraseña. Separadas por espacios. Vacío = ninguno."
},
"JELLYFIN_MUSIC": {
"label": "Música también en Jellyfin",
"aide": "Por defecto, la música tiene su propia app (Navidrome)."
},
"LANGUE": {
"label": "Idioma de películas, series y aplicaciones",
"aide": "El idioma de las películas, series, subtítulos y apps, y de la selección inicial. Cada idioma tiene sus radios y sus canales de TV gratuitos (los del país; ninguno conocido para el Reino Unido). Autores seguidos y canales de YouTube: selección francesa o inglesa; los demás idiomas reciben la inglesa. Un cambio vale a partir de ahora: lo que ya está se queda como está.",
"choix": {
"fr": "Français: versión francesa, radios y canales de TV de Francia, autores en francés",
"de": "Deutsch: doblaje alemán (si no, original con subtítulos), radios y canales de TV alemanes",
"es": "Español: doblaje en español (si no, original con subtítulos), radios y canales de TV españoles",
"it": "Italiano: doblaje italiano (si no, original con subtítulos), radios y canales de TV italianos",
"pt-BR": "Português (Brasil): doblaje brasileño (si no, original con subtítulos), radios y canales de TV brasileños",
"en": "English: versión inglesa u original, radios, canales de TV y autores en inglés"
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
"INTERFACE": {
"label": "Interfaz de la familia",
"aide": "La Cubierta: películas, series, música, peticiones y descargas en un solo lugar, por encima de las apps. Clásica: una tarjeta por app, hay que saber cuál abrir. Cada uno puede cambiar entre ambas. No en la versión ligera.",
"choix": {
"unifie": "Unificada: La Cubierta, todo en un solo lugar, en lugar de la página de inicio Homer (recomendado)",
"classique": "Clásica: la página de inicio Homer, una tarjeta por aplicación (La Cubierta sigue disponible aparte)",
"sans": "Sin La Cubierta (nada instalado)"
}
},
"INVITE": {
"label": "Cuenta de invitado, sin contraseña (La Cubierta)",
"aide": "Un botón «Entrar como invitado» en la página de inicio de sesión: ver, escuchar y leer lo que ya está, sin pedir ni cambiar nada, y no se recuerda nada. Para los amigos de visita, solo en casa."
},
"PONT_LIVRES": {
"label": "Libros en La Cubierta",
"aide": "La Cubierta es la página donde la familia ve, escucha y lee. La pestaña Libros de La Cubierta: leer en el navegador, enviar al lector electrónico, pedir un libro. Desactivada, La Cubierta solo muestra películas, series y música; los libros siguen en Calibre-Web."
},
"PONT_MUSIQUE": {
"label": "Música en La Cubierta",
"aide": "La pestaña Música de La Cubierta: álbumes, artistas, radios y las tarjetas de Navidrome y Lidarr. Desactivada, La Cubierta ya no muestra música; sigue en Navidrome."
},
"THEME_CONNEXION": {
"label": "Página de inicio de sesión: tema",
"aide": "El aspecto de la página donde cada uno escribe su nombre y su contraseña. Barco: el aspecto original de ArrMada. Se conserva una hoja de estilo propia puesta a mano en Authentik.",
"choix": {
"navire": "Barco: mapa del tesoro (actual)",
"brume": "Bruma: claro, suave, farol dorado",
"lanterne": "Farol: oscuro, cristal ahumado",
"minuit": "Medianoche: oscuro, azul noche y violeta suave",
"braise": "Brasa: oscuro, antracita y naranja brasa",
"foret": "Bosque: oscuro, verde musgo y menta",
"oled": "OLED: negro profundo, sin color",
"epure": "Sobrio: sencillo y neutro",
"aurore": "Aurora: oscuro, aurora boreal en movimiento, cristal esmerilado",
"matrix": "Matrix: letras verdes que llueven sobre negro",
"neige": "Nieve: noche de invierno, nieve que cae, cristal esmerilado",
"citrouille": "Calabaza: atardecer de otoño, hojas que caen"
}
},
"THEME_SAISONS": {
"label": "Página de inicio de sesión: temas de temporada",
"aide": "Nieve en Navidad, calabazas en Halloween, un pez el 1 de abril, y luego vuelta al tema elegido. Solo, durante la noche."
},
"PONT_TORRENT_KIND": {
"label": "Cliente de torrent leído por La Cubierta",
"aide": "ArrMada solo instala qBittorrent: ➕ VPN, puerto, limpieza, siembra y *Arr configurados para usted. Transmission o Deluge: ➕ más ligeros; ➖ hay que instalarlos y conectarlos uno mismo (VPN, Radarr, Sonarr…), La Cubierta solo muestra sus descargas. Indique entonces también su dirección abajo.",
"choix": {
"qbittorrent": "qBittorrent: instalado y configurado por ArrMada (recomendado)",
"transmission": "Transmission: muy ligero, instalado aparte",
"deluge": "Deluge: ligero, ampliable, instalado aparte"
}
},
"PONT_TORRENT_URL": {
"label": "Dirección del cliente de torrent (que no sea qBittorrent)",
"aide": "Solo para Transmission o Deluge. Vacío = el qBittorrent de ArrMada."
},
"BOUTON_ACCUEIL": {
"label": "Botón «Volver al inicio» en las apps",
"aide": "Una pequeña pestaña con bandera pirata en el borde izquierdo de las apps (Jellyfin, Navidrome…) lleva de vuelta al inicio con un clic."
},
"INVIDIOUS_INSCRIPTIONS": {
"label": "YouTube sin anuncios (Invidious): registros abiertos",
"aide": "Cada uno puede crear allí una cuenta para sus suscripciones. Desmarcar cuando existan las cuentas de la familia."
},
"PARTAGE_LIVRES": {
"label": "Carpetas de red «Livres» (dejar libros) y «Bibliothèque» (leerlos)",
"aide": "Una carpeta «Livres» para dejar libros desde un ordenador: llegan solos a la biblioteca. «Bibliothèque»: todos los libros, ordenados por género y autor, en solo lectura. Dirección: \\\\machine.local\\Livres (Windows) o smb://machine.local/Livres (Mac, Linux), cuenta admin."
},
"PARTAGE_MUSIQUE": {
"label": "Carpeta de red «Musique» (solo lectura, para VLC)",
"aide": "Toda la música, para abrir desde un ordenador (VLC…), sin riesgo de borrar nada: \\\\machine.local\\Musique (Windows) o smb://machine.local/Musique (Mac, Linux), cuenta famille."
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
"AUTO_DOWNLOAD": {
"label": "Descargas automáticas",
"aide": "Películas de éxito, álbumes de los artistas seguidos, libros de los autores seguidos: llegan sin pedirlos. Sin marcar: solo lo que se pide."
},
"QUOTAS_ACTIFS": {
"label": "Cuotas de disco para películas, series, música y libros",
"aide": "Cada tipo recibe su parte del disco. No se bloquea nada: mientras haya sitio, un tipo puede pasarse. Disco lleno: la limpieza empieza por los que superan su parte."
},
"QUOTA_FILMS": {
"label": "🎬 Cuota de películas",
"aide": "En % del disco de medios (se adapta solo a su tamaño) o en GB, según la unidad de abajo."
},
"QUOTA_SERIES": {
"label": "📺 Cuota de series"
},
"QUOTA_MUSIQUE": {
"label": "🎵 Cuota de música"
},
"QUOTA_LIVRES": {
"label": "📖 Cuota de libros",
"aide": "Los libros pesan muy poco (mil caben en 1 a 3 GB): nunca se borran, su cuota es solo orientativa."
},
"STOCKAGE_PROFIL": {
"label": "Almacenamiento según el tamaño del disco",
"choix": {
"auto": "Automática: según el tamaño del disco (recomendado)",
"mini": "Mini: menos de 450 GB (portátil viejo, SSD pequeño)",
"econome": "Ahorrador: de 450 GB a 2 TB",
"normal": "Normal: de 2 a 4 TB",
"genereux": "Generoso: de 4 a 8 TB",
"archive": "Archivo: 8 TB o más"
},
"aide": "Según el tamaño del disco. Disco pequeño: calidad más ligera, para conservar muchos títulos; disco grande: imagen más fina y más películas. Ajusta cuotas, calidad y limpieza de una vez; un valor cambiado a mano manda."
},
"QUOTAS_UNITE": {
"label": "… unidad de las cuotas",
"aide": "En %: 100 como máximo en total, recomendado según el tamaño del disco (deslizadores enlazados: mover uno reparte el resto entre los demás). En GB: cada cuota se ajusta por separado.",
"choix": {
"%": "% del disco de medios",
"Go": "GB"
}
},
"QUOTA_ECONOME": {
"label": "Calidad más ligera al acercarse a la cuota",
"aide": "Al 90 % de su cuota, lo que aún no se ha descargado llega más ligero: películas y series en calidad DVD (720p si no se encuentra), música en MP3. Nada de lo ya descargado se sustituye. Vuelta a la calidad normal por debajo del 75 %."
},
"QUOTA_MENAGE_FILMS": {
"label": "Limpiar las películas por encima de su cuota",
"aide": "Disco lleno: las películas solo se borran si superan su cuota (reglas de arriba). Desactivado: la limpieza solo toca las películas cuando el disco está en estado crítico."
},
"QUOTA_MENAGE_SERIES": {
"label": "Limpiar las series por encima de su cuota",
"aide": "Disco lleno: primero las series nunca empezadas, luego las temporadas vistas hace más de un mes, las más antiguas primero. Una serie etiquetada «classique» en Sonarr nunca se toca."
},
"QUOTA_MENAGE_MUSIQUE": {
"label": "Limpiar la música por encima de su cuota",
"aide": "Disco lleno: álbumes que nadie ha escuchado, llegados hace más de 90 días, nunca los de artistas seguidos."
},
"QUALITY_ALLOW_1080P": {
"label": "Calidad de descarga",
"aide": "Automática: más ligera en un disco pequeño (más películas en poco espacio), más fina en uno grande. La calidad DVD basta en una tele normal, una tableta o un móvil. Nunca 4K ni copias grabadas en el cine.",
"choix": {
"leger": "HD compacta (~1-2,5 GB por película)",
"sd": "Calidad DVD (~0,7-1,5 GB por película)",
"false": "HD 720p (~1,5-4 GB por película)",
"true": "Full HD 1080p (~4-10 GB por película)",
"auto": "Automática: según el espacio en disco (recomendado)"
}
},
"VF_ONLY": {
"label": "Solo versiones dobladas",
"aide": "Solo versiones dobladas al idioma de la familia; la versión original con subtítulos se descarta."
},
"TAILLE_FICHIERS": {
"label": "Tamaño máximo de los archivos",
"choix": {
"auto": "Según la política de almacenamiento (recomendado)",
"non": "Sin límite: hasta ~12 GB por película"
},
"aide": "Automático: disco pequeño, archivos pequeños. En Mini, una película de 2 horas ocupa como mucho ~2,6 GB y un episodio ~1 GB; en Ahorrador, ~4,2 GB por película; por encima, sin límite. Los archivos que ya están se quedan."
},
"DEUX_LANGUES": {
"label": "Películas y series con dos pistas de audio",
"choix": {
"auto": "Automático: en cuanto un miembro escucha la versión original u otro idioma (recomendado)",
"true": "Siempre",
"false": "Nunca"
},
"aide": "A igual calidad, prefiere las versiones que contienen el idioma del barco y la versión original: cada uno elige la suya (👥 Tripulación, paso Idiomas, o el menú Audio durante la reproducción). Archivos un poco más grandes. Lo que ya está no se vuelve a descargar."
},
"QUALITE_SECOURS_1080P": {
"label": "1080p si no se encuentra en la calidad elegida",
"aide": "Último recurso (~4-10 GB por película), sustituido después por la calidad elegida si sale. Desactivado: esperar, aunque nunca se descargue nada."
},
"SERIES_VO_SECOURS": {
"label": "Series: versión original subtitulada si el doblaje se retrasa",
"aide": "Una serie todavía sin versión doblada pasa a la original con subtítulos, en lugar de esperar meses. En cuanto sale la versión doblada, ocupa su lugar sola."
},
"SERIES_VO_JOURS": {
"label": "… tras",
"unite": "días"
},
"PREFER_HEVC": {
"label": "Archivos más compactos (HEVC)",
"aide": "~40 % menos de espacio con la misma calidad; se reproduce en todos los aparatos recientes."
},
"BLOCKBUSTERS_ENABLED": {
"label": "Películas populares del momento",
"aide": "Películas populares y muy bien valoradas, añadidas solas. Desactivado: ya no llega ninguna película sola; las peticiones de la familia siguen funcionando."
},
"BLOCKBUSTERS_MIN_VOTES": {
"label": "Películas populares: número mínimo de votos",
"aide": "Más alto = menos películas, solo los grandes éxitos."
},
"BLOCKBUSTERS_MIN_RATING": {
"label": "Películas populares: nota mínima (sobre 10)"
},
"BLOCKBUSTERS_IMDB_POPULAR": {
"label": "Añadir la lista «IMDb Popular»",
"aide": "Las 100 películas más vistas en IMDb, sin filtrar: mucho volumen (disco de 1 TB como mínimo)."
},
"SERIES_POPULAIRES": {
"label": "Series populares del momento",
"aide": "Las series nuevas muy populares llegan solas: solo la primera temporada, 2 por semana como máximo. Su espacio está limitado, y las que nadie empieza se vuelven a ir."
},
"SERIES_POPULAIRES_NOTE": {
"label": "Series populares: nota mínima (sobre 10)"
},
"SERIES_POPULAIRES_POPULARITE": {
"label": "Series populares: popularidad mínima (sobre 100)",
"aide": "Popularidad medida por TVmaze. Más alta = solo las series de las que habla todo el mundo."
},
"SERIES_POPULAIRES_PAR_SEMAINE": {
"label": "Series populares: series nuevas por semana (como máximo)"
},
"SERIES_POPULAIRES_PLACE": {
"label": "Series populares: espacio máximo",
"aide": "En % del disco de medios o en GB, según la unidad de abajo (en %: 90 como máximo). Tope propio para las series añadidas solas, dentro de la parte de las series (pestaña Almacenamiento). Tope alcanzado: ninguna serie nueva, y la limpieza quita las menos vistas."
},
"SERIES_POPULAIRES_PLACE_UNITE": {
"label": "… unidad",
"choix": {
"%": "% del disco de medios",
"Go": "GB"
}
},
"SERIES_POPULAIRES_MENAGE": {
"label": "Limpieza de las series populares",
"aide": "Solo las series añadidas solas (nunca las pedidas). Una serie que nadie ha empezado se va tras el plazo de abajo; tope superado: primero las menos vistas. Una serie vista en los últimos 14 días nunca se borra."
},
"SERIES_POPULAIRES_JOURS": {
"label": "… borrar una serie que nadie ha empezado tras",
"unite": "días"
},
"TV_FREEBOX": {
"label": "TV en directo en Jellyfin (Freebox)",
"aide": "Los canales en abierto y su guía de programas en Jellyfin, gracias a la Freebox. Los demás routers no ofrecen nada parecido.",
"choix": {
"auto": "Automático: si se detecta una Freebox",
"false": "Nunca"
}
},
"TV_INTERNET": {
"label": "TV en directo por Internet",
"aide": "Los principales canales gratuitos del país, con logos y guía de programas. Un canal que no responde se quita hasta el día siguiente.",
"choix": {
"auto": "Automático: sin Freebox",
"true": "Siempre (además de la Freebox)",
"false": "Nunca"
}
},
"TV_INTERNET_TIERS": {
"label": "… incluidas las retransmisiones de terceros",
"aide": "Para los canales sin emisión oficial abierta (en Francia: TF1, France 2, M6…). Una emisión oficial que funcione va siempre primero. Menos estable, y no autorizado por los canales."
},
"LIDARR_ARTISTS": {
"label": "Artistas seguidos",
"aide": "Un nombre por artista, separados por «|» (barra vertical). Llega toda su discografía."
},
"MUSIQUE_QUALITE_SUIVIS": {
"label": "Calidad para los artistas seguidos",
"aide": "Nunca 24 bits (alta resolución): de 2 a 3 veces más pesado, sin diferencia audible.",
"choix": {
"flac": "FLAC, calidad CD (~300-400 MB por álbum; MP3 320 mientras tanto)",
"mp3": "MP3 de alta calidad (~80-150 MB por álbum)"
}
},
"MUSIQUE_QUALITE_AUTRES": {
"label": "Calidad para los demás artistas",
"aide": "Artistas añadidos a mano en Lidarr. MP3: de 256 a 320 kb/s, nunca menos.",
"choix": {
"mp3": "MP3 de alta calidad (~80-150 MB por álbum)",
"flac": "FLAC, calidad CD (~300-400 MB por álbum; MP3 320 mientras tanto)"
}
},
"DECOUVERTES": {
"label": "Descubrimientos musicales",
"aide": "Cada semana, artistas cercanos a los gustos de cada uno y una lista personal «Découvertes»."
},
"DECOUVERTES_PAR_SEMAINE": {
"label": "Descubrimientos por persona y semana"
},
"AUDIOMUSE": {
"label": "Análisis sonoro de la música (AudioMuse-AI)",
"aide": "Cada noche, la música se «escucha»: «Mezcla instantánea» de temas que suenan parecido en Navidrome, listas por estado de ánimo, búsqueda en texto libre.",
"choix": {
"auto": "Automático: si la máquina puede (AVX2, 4 núcleos, 12 GB)",
"true": "Siempre (experimental sin AVX2, lento en una máquina pequeña)",
"false": "Nunca"
}
},
"BINDERY_AUTEURS": {
"label": "Autores seguidos",
"aide": "Un nombre por autor, separados por «|» (barra vertical). Sus libros llegan solos, y los siguientes en cuanto salen. Un autor quitado en Bindery no se vuelve a añadir."
},
"SOURDS_MALENTENDANTS": {
"label": "Modo para personas sordas o con problemas de audición",
"aide": "Se buscan subtítulos para cada película y episodio, y se muestran por defecto. Con una Freebox, los canales de TV existen también en versión subtitulada. Para una sola persona: 👥 Gestionar la tripulación, casilla «subtítulos siempre visibles»."
},
"SOURDS_PROFILS_JELLYFIN": {
"label": "Perfiles de Jellyfin con subtítulos permanentes",
"aide": "Nombres separados por espacios (al menos uno). Para un miembro de la familia es mejor uno por uno: 👥 Gestionar la tripulación (sección Familia), casilla «subtítulos siempre visibles»; ese ajuste manda."
},
"OPENSUBTITLES_USER": {
"label": "Cuenta de OpenSubtitles (opcional)",
"aide": "Cuenta gratuita en opensubtitles.com: muchos más subtítulos SDH."
},
"OPENSUBTITLES_PASSWORD": {
"label": "Contraseña de OpenSubtitles"
},
"WHISPER": {
"label": "Subtítulos escritos por el servidor (Whisper)",
"aide": "Cuando ningún sitio tiene subtítulo, el servidor lo escribe él mismo escuchando la película. Lento (más o menos la duración de la película), sin molestar la reproducción.",
"choix": {
"auto": "Automático: si la máquina puede (AVX2, 4 núcleos, 12 GB)",
"true": "Siempre (muy lento en una máquina pequeña)",
"false": "Nunca"
}
},
"WHISPER_MODELE": {
"label": "Modelo de Whisper",
"choix": {
"auto": "Automático: según la máquina",
"base": "base: rápido, aproximado",
"small": "small: buen equilibrio",
"medium": "medium: preciso, 3 veces más lento"
}
},
"ALERTES_NTFY": {
"label": "Avisos en los móviles (app ntfy)",
"aide": "Un nombre secreto: los avisos del servidor (avería, disco lleno…) llegan a los móviles suscritos, con la app gratuita ntfy. Vacío = sin avisos."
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
"ALERTES_AUTRES": {
"label": "Otros canales: correo, Telegram, Discord…",
"aide": "Direcciones de Apprise separadas por espacios, p. ej. mailto://yo:contraseña-app@gmail.com o discord://ID/TOKEN (lista: github.com/caronc/apprise/wiki). Los mismos avisos que ntfy. No se vuelven a mostrar; «restablecer» las quita todas."
},
"MAJ_SURVEILLEES": {
"label": "Revisar cada versión nueva antes de instalarla",
"aide": "Las apps se actualizan solas. Una versión arriesgada (gran cambio anunciado) espera su visto bueno, un clic en Salud del barco. Una app que no vuelve a arrancar siempre regresa a su versión anterior."
},
"ARRMADA_MAJ_AUTO": {
"label": "Versión nueva de ArrMada instalada sola",
"aide": "De noche, con red de seguridad: primero una copia de seguridad, y vuelta sola a la versión anterior si algo falla. Una semana de espera da tiempo a corregir una versión mala. Pausa: «⏸️ Pausar» en Salud del barco. «Nunca» no se recomienda: el barco conservaría sus fallos y agujeros de seguridad.",
"choix": {
"7": "Una semana después de su salida (recomendado)",
"30": "Un mes después de su salida",
"non": "Nunca: pulso yo mismo «Actualizar» (no recomendado)"
}
},
"REDEMARRAGE_AUTO": {
"label": "Reiniciar de noche cuando una corrección del sistema lo exige",
"aide": "Algunas correcciones de seguridad solo funcionan tras un reinicio. Se hace de noche (3 minutos), nunca durante una película."
},
"REDEMARRAGE_HEURE": {
"label": "Hora del reinicio nocturno"
},
"SAUVEGARDE_AUTO": {
"label": "Copia de seguridad automática cada noche (2:30 h)",
"aide": "Cuentas, historial, ajustes y libros: todo lo que no se puede volver a descargar (ni películas ni música). Se guarda 7 días, 4 semanas y 6 meses. ⚠️ Copia sin código secreto: contiene las contraseñas, guarde el disco donde está como un manojo de llaves. Restaurar: manual del capitán, 5.3."
},
"SAUVEGARDE_OU": {
"label": "Dónde guardarla",
"choix": {
"auto": "Automático: disco USB adicional, si no NAS adicional, si no el disco del servidor",
"usb": "Disco USB adicional (disco del servidor si está desconectado)",
"nas": "NAS adicional (disco del servidor si está apagado)",
"serveur": "Disco del servidor: protege de los errores, no de una avería del disco"
}
},
"SAUVEGARDE_DISTANTE": {
"label": "Segunda copia fuera de casa (opcional)",
"aide": "Contra el fuego o el robo. Un repositorio restic por SFTP (Hetzner Storage Box, otro servidor: autorizar la clave que da arrmada-sauvegarde cle-ssh) o rest:https://… Cifrado (clave: arrmada-sauvegarde cle, guardada en las copias de casa). No se vuelve a mostrar."
},
"CLEANUP_ENABLED": {
"label": "Limpieza automática cuando el disco se llena",
"aide": "Cuando el disco está casi lleno, las películas y series se borran solas: las que nadie ve, las más olvidadas primero. Lo que se iría se puede ver de antemano: vista Discos, «Limpieza de los discos»."
},
"CLEANUP_INTENSITE": {
"label": "Intensidad de la limpieza",
"choix": {
"auto": "Automática: según la política de almacenamiento (recomendado)",
"doux": "Suave: guarda mucho tiempo (8 meses sin ver, fracasos por debajo de 5/10)",
"normal": "Normal (3 meses sin ver, fracasos por debajo de 5,5/10)",
"ferme": "Firme: renueva el catálogo (2 meses sin ver, fracasos por debajo de 6/10)"
},
"aide": "Disco pequeño: firme, el espacio se renueva para dejar entrar lo nuevo. Disco grande: suave, se conserva. Ajusta los detalles de la limpieza de abajo."
},
"CLEANUP_DRY_RUN": {
"label": "Modo prueba (no se borra nada: la lista aparece arriba de esta sección)"
},
"ORPHELINS_MENAGE": {
"label": "Archivos perdidos en las descargas: colocados, si no quitados",
"aide": "A veces quedan archivos en las descargas sin estar en la biblioteca: se colocan en su sitio si se puede, si no se quitan. Nunca antes de que termine el compartir que pide un tracker privado."
},
"FICHIERS_VERIF": {
"label": "Archivos ilegibles: encontrados, quitados y buscados de nuevo",
"aide": "Un archivo vacío o dañado se quita, y se busca otra versión sola. Un archivo que ninguna app sigue solo se señala."
},
"CLEANUP_THRESHOLD_PERCENT": {
"label": "Empezar la limpieza por encima de",
"unite": "%"
},
"CLEANUP_TARGET_PERCENT": {
"label": "Parar al volver por debajo de",
"unite": "%"
},
"CLEANUP_UNWATCHED_ENABLED": {
"label": "Borrar las películas nunca vistas"
},
"CLEANUP_UNWATCHED_DAYS": {
"label": "… tras",
"unite": "días"
},
"CLEANUP_BAD_ENABLED": {
"label": "Borrar las películas mal valoradas nunca vistas",
"aide": "Sea cual sea el espacio: una película mal valorada que nadie ha visto se va tras el plazo de abajo."
},
"CLEANUP_BAD_RATING_THRESHOLD": {
"label": "… nota por debajo de",
"unite": "/ 10"
},
"CLEANUP_BAD_MAX_AGE_DAYS": {
"label": "… tras",
"unite": "días"
},
"CLEANUP_MIN_AGE_DAYS": {
"label": "Nunca una película llegada hace menos de",
"unite": "días"
},
"CLEANUP_MAX_DELETIONS": {
"label": "Máximo de películas borradas por pasada"
},
"CLEANUP_CLASSIC_RATING_THRESHOLD": {
"label": "Clásicos protegidos: nota de al menos",
"aide": "Una película a la vez bien valorada y muy votada es un «clásico»: la limpieza nunca la toca.",
"unite": "/ 10"
},
"CLEANUP_CLASSIC_VOTES_THRESHOLD": {
"label": "Clásicos protegidos: votos de al menos"
},
"CLEANUP_CRITICAL_PERCENT": {
"label": "Avisar si el disco sigue lleno por encima de",
"aide": "Tras la limpieza completa: aviso en los móviles (sección Avisos).",
"unite": "%"
},
"STOCKAGE_USB": {
"label": "Discos USB adicionales",
"aide": "Discos duros o SSD externos (nada de memorias USB: se gastarían rápido). Primero cree en el disco una carpeta llamada ArrMada, arriba del todo (no dentro de otra carpeta). ⚠️ Siempre «Expulsar» antes de desconectarlo (tarjeta Discos, arriba), y no tocar su carpeta ArrMada desde otro ordenador."
},
"STOCKAGE_NAS": {
"label": "Carpeta extra (con escritura): más espacio",
"aide": "Una carpeta solo para ArrMada (nunca la de la colección), donde el servidor puede escribir y borrar. Red por cable recomendada. Con NFS: compartido en lectura/escritura sin mapeo (Synology: Squash = «Sin mapeo»), carpeta abierta en escritura para todos. «Probar» comprueba la escritura como lo hacen las apps."
},
"STOCKAGE_NAS_SEUL": {
"label": "Todo en el NAS (el servidor solo guarda la configuración)",
"aide": "Películas, series y música van al NAS; lo que ya está en el servidor se mueve allí poco a poco. Los libros se quedan en el servidor. NAS apagado: medios no disponibles, no se borra nada."
},
"STOCKAGE_NAS_PLACE": {
"label": "Espacio concedido a ArrMada en el NAS",
"aide": "La limpieza solo cuenta el espacio de los medios de ArrMada, nunca sus fotos o documentos. 0 = sin limpieza por falta de espacio.",
"unite": "GB"
},
"STOCKAGE_PRIORITE": {
"label": "Dónde poner los archivos nuevos",
"aide": "Los archivos ya guardados no se mueven. Sin efecto con «Todo en el NAS».",
"choix": {
"interne": "Primero el disco del servidor, luego los discos añadidos (internos, USB), luego el NAS",
"usb": "Primero los discos añadidos, internos o USB (deja libre el disco del servidor)",
"nas": "Primero el NAS, luego los discos añadidos, luego el servidor",
"equilibre": "El disco con más espacio libre"
}
},
"STOCKAGE_MARGE": {
"label": "Espacio que se deja libre en cada disco",
"unite": "GB"
},
"STOCKAGE_DISQUES_INTERNES": {
"label": "Otros discos internos",
"aide": "Los demás discos de la máquina (segundo disco de un servidor alquilado, un disco añadido dentro del PC) se suman a la biblioteca: un disco vacío se prepara solo, un disco que ya contiene algo nunca se toca (la revisión da el comando para borrarlo y añadirlo). Los discos de menos de 120 GB se ignoran."
},
"NAS_FILMS": {
"label": "Colección: películas",
"aide": "Lo más sencillo: «🔎 Buscar las carpetas compartidas de la red» arriba. Si no, la dirección de la carpeta, por ejemplo //nas/compartido/peliculas. Vacío = nada."
},
"NAS_SERIES": {
"label": "Colección: series",
"aide": "Una carpeta por serie."
},
"NAS_MUSIQUE": {
"label": "Colección: música"
},
"NAS_LIVRES": {
"label": "Colección: libros (copiados a la biblioteca del barco)",
"aide": "Los originales se quedan en el NAS; los nuevos se copian cada 10 minutos."
},
"NAS_UTILISATEUR": {
"label": "Usuario del NAS",
"aide": "Cuenta del NAS. Derechos que darle: lectura en las carpetas de la colección; lectura, escritura y borrado en la carpeta extra. Vacío = invitado (SMB, si el NAS lo permite). No hace falta con NFS; obligatorio con SFTP. «Probar», junto a cada carpeta, comprueba la cuenta y sus derechos y dice qué corregir."
},
"STOCKAGE_NAS_UTILISATEUR": {
"label": "Carpeta extra: otra cuenta (opcional)",
"aide": "Si la carpeta extra está reservada a otra cuenta distinta de la de arriba: su usuario y su contraseña aquí. Vacío = la cuenta de arriba. No hace falta con NFS."
},
"STOCKAGE_NAS_MOT_DE_PASSE": {
"label": "Contraseña de esa otra cuenta",
"aide": "No se vuelve a mostrar. Dejar vacío para conservarla."
},
"NAS_MOT_DE_PASSE": {
"label": "Contraseña del NAS",
"aide": "Dejar vacío para conservar la actual; no se vuelve a mostrar. SFTP sin contraseña: añadir la clave del servidor en el NAS (comando arrmada-nas etat)."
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
"label": "Usuario de la VPN",
"aide": "A menudo distinto del correo de la cuenta. PIA: p1234567; Proton: usuario «OpenVPN / IKEv2»; NordVPN, Surfshark: «credenciales de servicio» en el área de cliente."
},
"VPN_PASSWORD": {
"label": "Contraseña de la VPN"
},
"VPN_REGIONS": {
"label": "Regiones de PIA",
"aide": "Cerca de Francia = más rápido."
},
"VPN_COUNTRIES": {
"label": "Países",
"aide": "Nombres en inglés: Netherlands, Switzerland…"
},
"VPN_PORT_FORWARDING": {
"label": "Redirección de puertos",
"aide": "El puerto obtenido se pasa solo a qBittorrent."
},
"VPN_DEBIT_MINI": {
"label": "Velocidad mínima de la VPN",
"aide": "Medida cada 30 min. Por debajo, la VPN cambia sola de servidor (más o menos un minuto de corte). 0 = sin comprobación.",
"unite": "Mb/s"
},
"PROWLARR_SITES_VOULUS": {
"label": "Sitios que se conservan siempre",
"aide": "Nombres exactos, tal como aparecen en la lista de sitios públicos de arriba."
},
"SITES_AUTRES_LANGUES": {
"label": "Sitios públicos de los demás idiomas también",
"aide": "Añade los sitios públicos en francés, alemán, español, italiano y portugués, además de los del idioma de los ajustes predefinidos y del inglés."
},
"PASSE_CLOUDFLARE": {
"label": "Pase Cloudflare (sitios que preguntan «¿es usted humano?»)",
"aide": "Abre estos sitios en un navegador oculto, por cuenta de Prowlarr. ➕ FlareSolverr: 18 sitios de 18 en las pruebas. ➕ Byparr: ligero y rápido; ➖ 16 de 18. Uno sustituye al otro sin cambiar nada más: pruebe el otro si las búsquedas fallan a menudo.",
"choix": {
"auto": "Automático: Byparr en la versión ligera, si no FlareSolverr (recomendado)",
"flaresolverr": "FlareSolverr: pasa en todas partes, pero ~530 MB de memoria",
"byparr": "Byparr: 4 veces más ligero (~120 MB) y el doble de rápido, pero bloqueado en algunos sitios"
}
},
"C411_API_KEY": {
"label": "🇫🇷 C411: clave API",
"aide": "Cuenta de C411 obligatoria (solo con invitación); clave creada en c411.org, página Integraciones API, marcando «Torznab/RSS» y «Profil (lecture)»: el segundo permiso muestra el ratio real de la cuenta y sus Zen, y pone C411 en pausa cuando bloquea la descarga."
},
"TRACKER_TOS": {
"label": "🇫🇷 The Old School: clave API",
"aide": "Francés, generalista (películas, series, música, juegos; ~270 000 torrents), gratuito. Inscripciones cerradas el 30/11/2026: invitación de un miembro, o candidatura durante una campaña de reclutamiento anunciada en el sitio. Clave: perfil > Settings > API."
},
"TRACKER_GENFREE": {
"label": "🇫🇷 Generation-Free: clave API",
"aide": "Francés, generalista. Perdió su base de datos en 2025 y vuelve a empezar: catálogo aún modesto. Inscripciones cerradas el 30/11/2026 (solo con invitación). Clave: perfil > Settings > API."
},
"TRACKER_ABN": {
"label": "🇫🇷 ABN (Abnormal): clave API",
"aide": "Francés, películas y series de alta calidad (HD, 4K, audio francés y MULTi). Inscripciones cerradas el 30/11/2026 (solo con invitación). Clave: perfil > API."
},
"TRACKER_HDF": {
"label": "🇫🇷 HD-Forever: clave API",
"aide": "Francés, solo HD y 4K, muy cuidado. Solo con invitación el 30/11/2026. Clave: perfil > API."
},
"TRACKER_YGG": {
"label": "🇫🇷 YggReborn: passkey",
"aide": "Francés, generalista, heredero de YggTorrent: el mayor catálogo en francés. Inscripciones cuando se anuncian en el sitio. Passkey: perfil."
},
"TRACKERS_AUTRES_LANGUES": {
"label": "Trackers privados de los demás idiomas también",
"aide": "Por defecto, solo se muestran los trackers del idioma de los ajustes predefinidos, más los internacionales (🌍) y los especializados (📚 libros, 🎵 música). Activado: los trackers populares de los demás idiomas también aparecen, con su bandera y el idioma para el que están pensados: un tracker alemán tiene sobre todo versiones en alemán, útil para las películas y series de ese país o para quien habla el idioma. Un tracker ya rellenado siempre sigue visible."
},
"TRACKERS_INSCRIPTIONS": {
"label": "Señalar las inscripciones abiertas",
"aide": "Avisa cuando un tracker privado abre las inscripciones (a menudo solo unos días) y usted no tiene cuenta allí. El estado de cada sitio aparece abajo."
},
"TRACKER_SYNDIKAT": {
"label": "🇩🇪 TorrentSyndikat: clave API",
"aide": "Alemán, generalista (películas y series en alemán), uno de los mayores de habla alemana. Solo con invitación. Clave: perfil."
},
"TRACKER_DASUNERWARTETE": {
"label": "🇩🇪 Das Unerwartete: clave API",
"aide": "Alemán, generalista. Solo con invitación. Clave: perfil > Settings > API."
},
"TRACKER_HDOLIMPO": {
"label": "🇪🇸 HD-Olimpo: clave API",
"aide": "Español, películas y series en HD (castellano). Solo con invitación. Clave: perfil > Settings > API."
},
"TRACKER_TORRENTEROS": {
"label": "🇪🇸 Torrenteros: clave API",
"aide": "Español, generalista. Solo con invitación. Clave: perfil > Settings > API."
},
"TRACKER_SHAREISLAND": {
"label": "🇮🇹 ShareIsland: clave API",
"aide": "Italiano, generalista, el mayor de habla italiana. Solo con invitación. ⚠️ Siembra cruzada prohibida: ArrMada no la hace allí. Clave: perfil > Settings > API."
},
"TRACKER_ITATORRENTS": {
"label": "🇮🇹 ItaTorrents: clave API",
"aide": "Italiano, generalista. Solo con invitación. Clave: perfil > Settings > API."
},
"TRACKER_ASC": {
"label": "🇧🇷 Amigos Share Club: clave API",
"aide": "Brasileño, generalista (portugués doblado y subtitulado), uno de los más antiguos. Solo con invitación. Clave: perfil > Settings > API."
},
"TRACKER_CAPYBARA": {
"label": "🇧🇷 CapybaraBR: clave API",
"aide": "Brasileño, generalista. Solo con invitación. Clave: perfil > Settings > API."
},
"TRACKER_TORRENTLEECH": {
"label": "🌍 TorrentLeech: usuario",
"aide": "Internacional, generalista, muy rápido, poco audio francés. Código de invitación obligatorio el 30/11/2026; a veces abre inscripciones. El usuario y la contraseña del sitio (sin clave API)."
},
"TRACKER_TORRENTLEECH_MDP": {
"label": "🌍 TorrentLeech: contraseña"
},
"TRACKER_TORRENTLEECH_2FA": {
"label": "🌍 TorrentLeech: token Alt 2FA (opcional)",
"aide": "Solo si la doble autenticación está activada en su cuenta. Es el token fijo de su perfil en el sitio («Alt 2FA Token»), no el código de 6 cifras del teléfono."
},
"TORRENTLEECH_CADEAUX": {
"label": "🎄 TorrentLeech: abrir solo el regalo del día",
"aide": "Del 15 de diciembre al 1 de enero, el sitio ofrece un regalo al día (crédito de envío, puntos o días VIP), perdido si no se abre. El barco lo abre por usted, una vez al día. Las normas del sitio no lo mencionan (leídas el 27/12/2026): usted decide."
},
"TRACKER_FILELIST": {
"label": "🌍 FileList: usuario",
"aide": "Rumano, generalista, enorme y rápido. Código de invitación obligatorio el 30/11/2026."
},
"TRACKER_FILELIST_PASSKEY": {
"label": "🌍 FileList: passkey",
"aide": "En el sitio, página de perfil."
},
"TRACKER_IPTORRENTS": {
"label": "🌍 IPTorrents: cookie de sesión",
"aide": "Internacional, uno de los mayores catálogos. Solo con invitación. Copie la cookie del navegador una vez conectado (uid=…; pass=…); vuelva a copiarla si caduca."
},
"TRACKER_BLUTOPIA": {
"label": "🌍 Blutopia: clave API",
"aide": "Internacional, películas y series en HD/4K, muy exigente con la calidad. Inscripción libre cerrada el 30/11/2026; aperturas puntuales. Clave: perfil > Settings > API."
},
"TRACKER_AITHER": {
"label": "🌍 Aither: clave API",
"aide": "Internacional, generalista en HD, comunidad activa. Solo con invitación el 30/11/2026; aperturas puntuales. Clave: perfil > Settings > API."
},
"TRACKER_BEYONDHD": {
"label": "🌍 BeyondHD: clave API",
"aide": "Internacional, HD y 4K (remux, encodes de referencia). Solo con invitación el 30/11/2026. Las dos claves: perfil > Security."
},
"TRACKER_BEYONDHD_RSS": {
"label": "🌍 BeyondHD: clave RSS"
},
"TRACKER_ONLYENCODES": {
"label": "🌍 OnlyEncodes+: clave API",
"aide": "Internacional, encodes ligeros (x265): ideal para un disco pequeño. Solo con invitación el 30/11/2026; aperturas puntuales. Clave: perfil > Settings > API."
},
"TRACKER_MAM": {
"label": "📚 MyAnonamouse: mam_id",
"aide": "Libros y audiolibros, el mejor para Bindery (mucho en francés). Entrada mediante una entrevista de admisión (en inglés, por IRC), abierta a todos. Cree una sesión en Preferences > Security, bloqueada por ASN (la dirección de la VPN cambia): copie su mam_id."
},
"TRACKER_ORPHEUS": {
"label": "🎵 Orpheus: clave API",
"aide": "Música, a menudo en FLAC: el mejor para Lidarr. Inscripción cerrada; entrada mediante una entrevista de admisión (en inglés, por IRC) o invitación. Clave: Settings > API access."
},
"TRACKER_REDACTED": {
"label": "🎵 Redacted: clave API",
"aide": "Música, la referencia mundial. Solo con invitación el 30/11/2026. Clave: Settings > API access."
},
"RUTRACKER_USER": {
"label": "RuTracker: usuario (opcional)",
"aide": "Sitio ruso, muy rico en música y películas antiguas, a menudo sin audio francés."
},
"RUTRACKER_PASSWORD": {
"label": "RuTracker: contraseña"
},
"PARTAGE_PROFIL": {
"label": "Siembra según el tamaño del disco",
"choix": {
"auto": "Automática: según el tamaño del disco (recomendado)",
"mini": "Mini: menos de 450 GB (portátil viejo, SSD pequeño)",
"econome": "Ahorrador: de 450 GB a 2 TB",
"normal": "Normal: de 2 a 4 TB",
"genereux": "Generoso: de 4 a 8 TB",
"archive": "Archivo: 8 TB o más",
"sur_mesure": "Personalizado: cada valor a mano (modo Experto)"
},
"aide": "Un torrent descarga compartiendo: lo que usted devuelve a los demás, dividido entre lo que ha recibido, es el ratio (1 = tanto dado como recibido; los sitios privados exigen un mínimo). Cuanto más espacio, más tiempo se comparten los torrents y más alto es el ratio. Compartir un archivo de la biblioteca no ocupa espacio extra. «Personalizado»: todo se puede ajustar, en modo Experto."
},
"PARTAGE_PRIVE_JOURS": {
"label": "Siembra mínima (trackers privados)",
"aide": "Cada torrent de un tracker privado sigue sembrando al menos este tiempo, aunque se haya alcanzado el ratio: la regla «hit and run» de la mayoría de los trackers (de 3 a 14 días según el sitio: vea sus reglas).",
"unite": "días"
},
"PARTAGE_PRIVE_RATIO": {
"label": "Luego compartir hasta el ratio",
"aide": "Pasado el tiempo mínimo de siembra, el torrent sigue hasta haber enviado este múltiplo de su tamaño.",
"choix": {
"1": "1 (tanto enviado como recibido)",
"1.5": "1,5",
"2": "2",
"3": "3",
"5": "5"
}
},
"PARTAGE_PRIVE_JOURS_MAX": {
"label": "Compartir como máximo",
"aide": "Se detiene pasado este tiempo, aunque no se haya alcanzado el ratio. 0 = sin fin mientras el archivo esté en la biblioteca (entonces no ocupa espacio extra): lo mejor para el ratio y los puntos de siembra; una copia que ya no está en la biblioteca para a los 30 días, salvo si hay sitio en la reserva de archivo.",
"unite": "días"
},
"PARTAGE_ARCHIVE_GO": {
"label": "Reserva de archivo",
"unite": "GB",
"aide": "Espacio para seguir compartiendo copias que han salido de la biblioteca (película sustituida por una versión mejor, o borrada), en lugar de borrarlas a los 30 días. Se conservan primero: las de los trackers prioritarios, luego las menos compartidas por los demás (donde cada subida cuenta). La reserva se reduce sola cuando el disco se acerca al umbral de limpieza: nunca se sacrifica una película de la biblioteca por ella. 0 = sin archivo."
},
"PARTAGE_PRIORITAIRES": {
"label": "Trackers conservados primero en el archivo",
"aide": "Nombre del tracker (o una parte de su dirección): c411, blutopia… Sus copias van antes que las demás en la reserva de archivo. Por defecto c411, cuyos Zen recompensan cada torrent compartido."
},
"C411_ZEN": {
"label": "C411: siembra permanente, para ganar Zen (crédito)",
"choix": {
"auto": "Automático: si C411 está rellenado (recomendado)",
"true": "Siempre",
"false": "Nunca: reglas comunes"
},
"aide": "C411 recompensa el compartir con Zen (crédito de descarga). Activado: los torrents de C411 que siguen en la biblioteca se comparten de forma permanente, sin espacio extra."
},
"PARTAGE_BONUS": {
"label": "Siembra permanente en los trackers con puntos de bonus",
"choix": {
"auto": "Automático: si uno de ellos está rellenado (recomendado)",
"true": "Siempre",
"false": "Nunca: reglas comunes"
},
"aide": "Como C411, muchos trackers privados recompensan el tiempo compartido. Sus torrents que siguen en la biblioteca se comparten de forma permanente, sin espacio extra. Detalle por tracker: recuadro arriba de la sección."
},
"TRACKERS_PERSO": {
"label": "Ajustes por tracker",
"aide": "Se cambian en la tabla «Las reglas de sus trackers», en modo Experto."
},
"RATIO_GARDE": {
"label": "Protección del ratio",
"choix": {
"auto": "Automática: si hay un tracker privado (recomendado)",
"true": "Siempre",
"false": "Nunca"
},
"aide": "Cuando un tracker privado le bloquea (ratio demasiado bajo), el barco deja de buscar allí, busca en otra parte y comparte más allí para recuperarse. Las búsquedas se reanudan un día después."
},
"RATIO_GARDE_ABANDON_H": {
"label": "Descarga bloqueada devuelta tras",
"aide": "Una descarga bloqueada por el tracker que todavía no ha recibido nada se quita tras este plazo, para buscarla en otro sitio. Las empezadas se quedan en pausa y se reanudan al desbloquearse (se conserva una por tracker, para saber cuándo vuelve a aceptar).",
"unite": "horas"
},
"RATIO_GARDE_REPRISE_H": {
"label": "Las búsquedas se reanudan tras el desbloqueo",
"aide": "Plazo entre el desbloqueo del tracker y la reanudación de las búsquedas automáticas en ese sitio: un pequeño margen antes de volver a descargar.",
"unite": "horas"
},
"CROSS_SEED": {
"label": "Siembra cruzada",
"aide": "Encuentra en sus trackers privados los archivos que ya descargó y los comparte también allí: más subida, nada se vuelve a descargar, sin espacio extra.",
"choix": {
"auto": "Automático: si hay un tracker privado",
"true": "Siempre",
"false": "Nunca"
}
},
"FREELEECH": {
"label": "Torrents gratuitos para el ratio",
"aide": "Toma los torrents gratuitos («freeleech») de los trackers privados en cuanto salen: solo cuenta la subida, suficiente para subir el ratio. Se guardan aparte y se quitan tras compartirlos.",
"choix": {
"auto": "Automático: si hay un tracker privado",
"true": "Siempre",
"false": "Nunca"
}
},
"QBIT_PALIER": {
"label": "Límites de qBittorrent",
"choix": {
"auto": "Automático: sigue a los torrents gratuitos (recomendado)",
"mini": "Mini",
"econome": "Ahorrador",
"normal": "Normal",
"genereux": "Generoso",
"archive": "Archivo",
"intensif": "Intensivo",
"maximum": "Máximo",
"turbo": "Turbo: todo desbloqueado, horas punta incluidas",
"sur_mesure": "A medida: cada valor a mano (modo experto)"
},
"aide": "Cuántos torrents trata qBittorrent a la vez y a cuántas personas envía. «Automático» sigue el nivel de los torrents gratuitos, rebajado en una línea pequeña. «Turbo» quita estos límites y el frenado que reserva ancho de banda en las horas punta: merece la pena durante un freeleech. Un límite cambiado en qBittorrent se mantiene mientras no cambie el nivel."
},
"QBIT_TELECHARGEMENTS": {
"label": "Descargas a la vez"
},
"QBIT_ENVOIS": {
"label": "Torrents enviando a la vez"
},
"QBIT_CONNEXIONS": {
"label": "Conexiones en total"
},
"QBIT_SERVIS": {
"label": "Personas atendidas a la vez"
},
"CHASSE_DEMANDE_GO": {
"label": "Caza de lo más pedido",
"choix": {
"0": "Nunca",
"5": "5 GB al día",
"10": "10 GB al día",
"20": "20 GB al día",
"50": "50 GB al día"
},
"aide": "El barco busca en C411 archivos que mucha gente espera y casi nadie ofrece, toma unos pocos pequeños y se los envía. Para qué sirve: subir más, ganar puntos (Zen) y acercarse a los logros. A cambio, lo descargado cuenta: por eso hay un máximo diario, y nada nuevo si el ratio baja de 4."
},
"CHASSE_DUREE": {
"label": "Cazar durante",
"choix": {
"toujours": "Sin límite",
"3": "3 horas",
"12": "12 horas",
"24": "1 día",
"48": "2 días",
"72": "3 días",
"168": "1 semana"
},
"aide": "La caza sigue activa sin límite o se detiene sola tras el tiempo elegido. Sin efecto si hay una fecha en «Cazar hasta»."
},
"CHASSE_JUSQUA": {
"label": "Cazar hasta",
"aide": "La caza se detiene sola en esa fecha y hora (la del barco). Vacíe el campo para volver a la duración."
},
"QBIT_NUIT": {
"label": "Turbo por la noche",
"choix": {
"auto": "Automático",
"true": "Todas las noches",
"false": "Nunca"
},
"aide": "En las horas valle (ajuste «Horas valle (compuertas abiertas)»), qBittorrent pasa a los límites Turbo y por la mañana recupera los del día. «Automático»: solo con límites de qBittorrent automáticos, conexión rápida y al menos 8 GB de memoria."
},
"FREELEECH_PRIORITE": {
"label": "Prioridad a los trackers en freeleech",
"choix": {
"auto": "Automático: prioridad, los demás privados apartados en Turbo (recomendado)",
"prioritaire": "Solo prioridad",
"exclusif": "Exclusivo: todos los demás apartados",
"false": "Sin cambios"
},
"aide": "Cuando un tracker privado está en freeleech, va primero en las búsquedas; si son varios, todos. «Apartados»: sin búsqueda automática en los demás, la manual sigue disponible. Todo vuelve al terminar el freeleech."
},
"TURBO_DUREE": {
"label": "Turbo durante",
"choix": {
"non": "No",
"3": "3 horas",
"12": "12 horas",
"24": "1 día",
"48": "2 días",
"72": "3 días",
"168": "1 semana"
},
"aide": "Ideal en vacaciones o durante una ausencia prevista, cuando la conexión apenas se usa para otra cosa. Durante el tiempo elegido todo queda sin límites (torrents gratuitos, límites de qBittorrent, horas punta); después el barco vuelve solo a tus ajustes, que no cambian. Elegir otra duración empieza a contar desde ahora. Sin efecto si hay una fecha en «Turbo hasta el»."
},
"TURBO_JUSQUA": {
"label": "Turbo hasta el",
"aide": "Ideal en vacaciones o durante una ausencia prevista, cuando la conexión apenas se usa para otra cosa. Todo queda sin límites hasta esta fecha y hora (la del barco); después el barco vuelve solo a tus ajustes. Vacía el campo para parar."
},
"FREELEECH_PALIER": {
"label": "Cantidad de torrents gratuitos",
"choix": {
"auto": "Automática: según el tamaño del disco (recomendado)",
"mini": "Mini: 2 al día",
"econome": "Ahorrador: 3 al día",
"normal": "Normal: 4 al día",
"genereux": "Generoso: 6 al día",
"archive": "Archivo: 10 al día",
"intensif": "Intensivo: 20 al día",
"maximum": "Máximo: 40 al día",
"turbo": "Turbo: 100 al día, todo desbloqueado (freeleech)",
"sur_mesure": "Personalizado: cada valor a mano (modo Experto)"
},
"aide": "Cuántos torrents gratuitos tomar, de qué tamaño, y el espacio que pueden ocupar. Cuantos más hay, más variadas son las categorías y más se envía. «Automática» sigue el tamaño del disco (o la política de siembra, si ha impuesto una). Detalle de cada nivel: «Comparar las cantidades», más arriba. Con el espacio lleno, o el disco casi lleno, no se añade nada más. «Turbo» quita los límites, y también el frenado que reserva ancho de banda en las horas punta."
},
"FREELEECH_GO": {
"label": "Espacio para los torrents gratuitos",
"aide": "Por encima, no se añade nada nuevo. También en pausa cuando el disco se acerca al umbral de limpieza.",
"unite": "GB"
},
"FREELEECH_PAR_JOUR": {
"label": "Torrents gratuitos al día, como máximo"
},
"FREELEECH_TAILLE_MAX": {
"label": "Tamaño de un torrent gratuito, como máximo",
"unite": "GB"
},
"FREELEECH_GARDE": {
"label": "Conservar los torrents gratuitos",
"aide": "Cuánto tiempo seguir compartiendo los torrents gratuitos. Nunca se retiran antes de su tiempo mínimo. «Siempre»: cuando su espacio está lleno, no se añade nada más; la limpieza, de todo o por categoría (más arriba), lo libera. Espacio necesario para cada duración: tabla más arriba.",
"choix": {
"auto": "Regla común del nivel: mínimo de compartición, luego ratio objetivo",
"90": "Al menos 3 meses",
"180": "Al menos 6 meses",
"365": "Al menos 1 año",
"place": "Hasta llenar el espacio, luego se van los más inactivos",
"toujours": "Siempre: solo limpieza a mano"
}
},
"C411_GRATUITS_VARIES": {
"label": "C411 todo gratis: variar las categorías",
"aide": "Cuando todo C411 es gratis (detectado solo, comprobado cada 15 minutos), toma los torrents del día de las categorías que usted no ve (juegos, aplicaciones, deporte, prensa, espectáculos...), una de cada antes de repetir. Ventajas: nada cuenta como recibido y todo lo enviado cuenta, así que el ratio y los Zen suben sin riesgo; la cuenta se diversifica; los más solicitados van primero. A cambio: algo de espacio y de ancho de banda, dentro de los límites fijados aquí. Vuelta a la normalidad sola al final. Necesita la clave API de C411 con el permiso «Profil (lecture)». No ejecute juegos ni aplicaciones: nadie los ha comprobado.",
"choix": {
"false": "No: los primeros en salir",
"true": "Sí"
}
},
"CONTENU_ADULTE": {
"label": "Contenido para adultos",
"aide": "La biblioteca nunca toma contenido para adultos (solo películas, series, música y libros). Los torrents gratuitos, en cambio, toman lo que ofrece el tracker, contenido para adultos incluido: invisible en las apps, solo sirve para el ratio. «En todas partes» lo aparta también de los torrents gratuitos (categoría para adultos del tracker, y nombres con XXX).",
"choix": {
"bibliotheque": "Apartado solo de la biblioteca",
"partout": "Apartado de todas partes, torrents gratuitos incluidos"
}
},
"DEBIT_PRIORITE": {
"label": "La casa primero",
"aide": "Los torrents solo toman una parte de la línea a las horas en que la casa la usa.",
"choix": {
"auto": "Automático (solo conexiones pequeñas)",
"true": "Siempre",
"false": "Nunca"
}
},
"DEBIT_SEUIL_DESCENTE": {
"label": "Conexión pequeña: bajada por debajo de",
"unite": "Mb/s"
},
"DEBIT_SEUIL_MONTEE": {
"label": "Conexión pequeña: subida por debajo de",
"unite": "Mb/s"
},
"DEBIT_HEURES_CREUSES": {
"label": "Horas valle (compuertas abiertas)"
},
"DEBIT_HEURES_CHARGEES_SEMAINE": {
"label": "Horas punta entre semana"
},
"DEBIT_HEURES_CHARGEES_WEEKEND": {
"label": "Horas punta el fin de semana"
},
"DEBIT_PART_CHARGEES": {
"label": "Parte de los torrents en horas punta",
"unite": "%"
},
"DEBIT_PART_NORMALES": {
"label": "Parte de los torrents el resto del tiempo",
"unite": "%"
},
"APPAREILS_OUBLI_JOURS": {
"label": "Aparatos ausentes: quitarlos de la lista tras",
"choix": {
"30": "📅 Un mes (recomendado)",
"90": "Tres meses",
"7": "Una semana",
"0": "Nunca: conservarlo todo"
},
"aide": "Página Aparatos: un aparato que ya no se ve (móvil viejo, invitado de paso) desaparece solo de la lista. Si algún día vuelve, se clasifica de nuevo como uno nuevo. Los aparatos bloqueados a mano siguen siempre bloqueados, y el aparato de administración nunca se quita."
},
"NAVIRE": {
"label": "El nombre del barco",
"aide": "Un barco de la flota o cualquier otro nombre; número opcional (blackpearl02) para un segundo barco. Cambiar el nombre cambia las direcciones del barco."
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
"IP_PASSERELLE": {
"label": "Puerta de enlace (el router)",
"aide": "Vacío: la de hoy, el router."
},
"IP_DNS": {
"label": "Guías propias del servidor (DNS)",
"aide": "Vacío: las que da hoy el router. Separadas por espacios, 3 como máximo. El servidor no usa su propio Pi-hole: debe poder arrancar sin él."
},
"AVERT_IP_VU": {
"label": "Aviso sobre la dirección dada por el router: leído",
"aide": "Marcado (botón «Entendido» del aviso): ya no se muestra. Sin marcar: vuelve a aparecer."
},
"TAILSCALE_ENABLED": {
"label": "Acceso remoto (Tailscale)",
"aide": "Abrir las páginas del servidor fuera de casa, desde los aparatos de su cuenta Tailscale (app gratuita en cada aparato), sin abrir nada en el router."
},
"TAILSCALE_PASSERELLE_NAS": {
"label": "Compartir el almacenamiento de esta instancia con un segundo ArrMada",
"aide": "Para qué sirve: otro ArrMada, en casa de un familiar o en un servidor alquilado, guarda sus películas en el almacenamiento de aquí, a través de Tailscale, sin comprar un disco allí. ¿Un solo ArrMada? Dejar vacío. Si no, indicar la dirección del dispositivo de almacenamiento en la red de casa (p. ej. 192.168.1.20); los discos montados en este servidor no se comparten. El otro ArrMada debe estar conectado a la misma cuenta de Tailscale; solo se abren las carpetas compartidas (SMB, NFS, SFTP), nada más de la casa. Ruta que aprobar una vez en la consola de Tailscale, salvo con una clave permanente. Paso a paso: manual del capitán, 3.7."
},
"TAILSCALE_AUTHKEY": {
"label": "Clave de Tailscale",
"aide": "Se recomienda una clave permanente (empieza por tskey-client-): manual del capitán, 3.7. No se vuelve a mostrar."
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
"CATALOGUE_LIBRE": {
"label": "Obras libres de derechos, añadidas poco a poco",
"aide": "Películas de dominio público (catálogo WikiFlix), música Creative Commons y clásicos de la literatura, añadidos poco a poco, los más conocidos primero. 100 % legal, sin cuenta, sin VPN."
},
"CATALOGUE_LIBRE_GO": {
"label": "Espacio para las obras libres",
"aide": "El catálogo se detiene en este tamaño, y siempre antes de que se llene el disco (nunca hasta provocar la limpieza).",
"unite": "GB"
},
"CATALOGUE_FILMS": {
"label": "🎬 Películas libres",
"aide": "Películas de dominio público (WikiFlix). Desmarcado: las que ya están se quitan, ya no se añade ninguna."
},
"CATALOGUE_MUSIQUE": {
"label": "🎵 Música libre",
"aide": "Álbumes Creative Commons, en Navidrome (carpeta Libre). Desmarcado: se quitan, ya no se añade nada."
},
"CATALOGUE_LIVRES": {
"label": "📖 Libros libres",
"aide": "Clásicos de dominio público (Project Gutenberg), en Calibre-Web. Desmarcado: se quitan, ya no se añade nada."
},
"DEMO_MODE": {
"label": "Pequeña selección de obras libres enseguida (demo, ~1,7 GB)",
"aide": "Unas cuantas obras de dominio público, dejadas en la instalación para descubrir el barco enseguida. Desactivarla las borra (a ellas solas). ⚖️ Aparte de las obras libres, ArrMada no proporciona ninguna obra: solo usted elige lo que sube a bordo, y descargar una obra protegida sin el permiso de sus titulares es ilegal, incluso con VPN."
},
"E2E_TESTS": {
"label": "Pruebas completas en cada instalación (~5 min)",
"aide": "Comprueba la VPN, un torrent, Jellyfin, Navidrome, Calibre-Web e Invidious con obras libres reales, borradas después. YouTube: un intento al día como máximo, y ninguno más tras uno correcto hasta que cambie MeTube o Invidious. A demanda: botón «Pruebas completas» de la tarjeta Salud del barco."
},
"ORCHESTRATION": {
"label": "Cómo se arrancan las apps",
"choix": {
"quadlet": "Cada app arranca y se repara sola (Quadlet, recomendado)",
"compose": "Todas juntas, a la antigua (podman-compose, para quien conoce Docker)"
},
"aide": "Quadlet ➕ systemd arranca las apps en orden, reinicia sola una que se ha caído, repara él mismo la VPN y sus pasajeros en unos veinte segundos, y lleva un registro por app; es el camino que sigue Podman. ➖ Más reciente en ArrMada; un «podman stop» escrito a mano se deshace al momento (use arrmada-appli). podman-compose ➕ probado por todas las versiones de ArrMada, comandos familiares para quien usa Docker. ➖ Proyecto poco mantenido; una app caída o una VPN reiniciada espera a la salvaguarda (más o menos un minuto). Cambiar para y vuelve a arrancar todas las apps (~5 min), no se pierde nada. Sin Quadlet (Debian 12): podman-compose en cualquier caso."
}
}
},
"bilan": {
"ne répond pas (pas de réponse en 60 s) : état des applis et du VPN inconnu": "no responde (sin respuesta en 60 s): estado de las aplicaciones y de la VPN desconocido",
"en erreur (code {0}) : état des applis et du VPN inconnu": "con error (código {0}): estado de las aplicaciones y de la VPN desconocido",
"su - {0} -c 'podman ps' ; si rien ne vient : arrmada-appli restart tout, ou redémarrer le serveur": "su - {0} -c 'podman ps' ; si no sale nada: arrmada-appli restart tout, o reiniciar el servidor",
"{0} sur {1} à l'arrêt ou malade(s) : {2}": "{0} de {1} paradas o con fallos: {2}",
"voir pourquoi : su - {0} -c 'podman logs --tail 40 {1}' ; relancer tout : arrmada-appli restart tout": "ver por qué: su - {0} -c 'podman logs --tail 40 {1}' ; reiniciar todo: arrmada-appli restart tout",
"en cours de démarrage : {0}": "arrancando: {0}",
"attendre 2 minutes puis relancer le bilan": "esperar 2 minutos y volver a lanzar la revisión",
"les {0} tournent": "las {0} funcionan",
"en échec : {0}": "con fallos: {0}",
"lire l'erreur : journalctl -u {0} -n 30 ; elles réessaient seules à leur prochain passage": "leer el error: journalctl -u {0} -n 30 ; vuelven a intentarlo solas en su próxima pasada",
"lire l'erreur : su - {0} -c 'journalctl --user -u {1} -n 30' ; elles réessaient seules à leur prochain passage": "leer el error: su - {0} -c 'journalctl --user -u {1} -n 30' ; vuelven a intentarlo solas en su próxima pasada",
"aucune en échec": "ninguna con fallos",
"coupé : les téléchargements et les recherches sont arrêtés (c'est voulu, pour ne pas exposer la maison)": "cortada: las descargas y las búsquedas están paradas (es a propósito, para no exponer la casa)",
"su - {0} -c 'podman logs --tail 30 gluetun' (identifiants, abonnement, serveur) ; Réglages > VPN des téléchargements": "su - {0} -c 'podman logs --tail 30 gluetun' (credenciales, suscripción, servidor) ; Ajustes > VPN de descargas",
"actif, mais qBittorrent n'atteint pas Internet": "activa, pero qBittorrent no llega a Internet",
"su - {0} -c 'systemctl --user start vpn-voisins'": "su - {0} -c 'systemctl --user start vpn-voisins'",
"FUITE : qBittorrent sort avec l'adresse de la maison ({0})": "FUGA: qBittorrent sale con la dirección de la casa ({0})",
"arrêter qBittorrent tout de suite : arrmada-appli stop qbittorrent, puis relancer le script": "parar qBittorrent ya: arrmada-appli stop qbittorrent, y volver a lanzar el script",
"actif (adresse {0}), mais pas de port redirigé : partage des torrents ralenti": "activa (dirección {0}), pero sin puerto redirigido: compartir torrents va más lento",
"réparé tout seul en 30 min au plus (vpn-debit) ; sinon : su - {0} -c '{1}/scripts/vpn-debit.sh changer'": "se arregla sola en 30 min como mucho (vpn-debit) ; si no: su - {0} -c '{1}/scripts/vpn-debit.sh changer'",
"actif, adresse vue d'Internet {0} (maison : {1}), port redirigé {2}": "activa, dirección vista desde Internet {0} (casa: {1}), puerto redirigido {2}",
"actif, adresse vue d'Internet {0} (maison : {1})": "activa, dirección vista desde Internet {0} (casa: {1})",
"actif, adresse vue d'Internet {0}, port redirigé {1}": "activa, dirección vista desde Internet {0}, puerto redirigido {1}",
"actif, adresse vue d'Internet {0}": "activa, dirección vista desde Internet {0}",
"refuse les téléchargements : « {0} » (le partage continue, et c'est lui qui rétablit le compte)": "rechaza las descargas: « {0} » (el compartir sigue, y es lo que restablece la cuenta)",
"voir le détail sur le site du tracker ; Réglages > Partage et ratio : garder le partage minimum, le partage croisé et les torrents gratuits": "ver el detalle en el sitio del tracker ; Ajustes > Compartir y ratio: mantener la siembra mínima, la siembra cruzada y los torrents gratuitos",
"ne répond pas à son adresse locale": "no responde en su dirección local",
"su - {0} -c 'podman logs --tail 30 {1}'": "su - {0} -c 'podman logs --tail 30 {1}'",
"signale : {0}": "indica: {0}",
"page {0} > System > Status (lien « wiki » à côté de chaque message)": "página {0} > System > Status (enlace « wiki » junto a cada mensaje)",
"aucune erreur": "ningún error",
"a changé ({0} → {1}) : les adresses *.{2} ne marchent plus": "ha cambiado ({0} → {1}): las direcciones *.{2} ya no funcionan",
"réserver {0} dans la box pour ce serveur et redémarrer, ou relancer le script": "reservar {0} en el router para este servidor y reiniciar, o volver a lanzar el script",
"ne répond pas : les appareils de la maison n'ouvrent plus rien": "no responde: los dispositivos de la casa ya no abren nada",
"ne répond pas pour les noms d'Internet : les appareils de la maison n'ouvrent plus rien": "no responde para los nombres de Internet: los dispositivos de la casa ya no abren nada",
"répond ({0} → {1})": "responde ({0} → {1})",
"répond": "responde",
"ne répond pas (code {0})": "no responde (código {0})",
"su - {0} -c 'podman logs --tail 30 traefik'": "su - {0} -c 'podman logs --tail 30 traefik'",
"{0} % utilisés, {1} libres : les applis vont s'arrêter": "{0} % usado, {1} libres: las aplicaciones van a pararse",
"{0} % utilisés, {1} libres": "{0} % usado, {1} libres",
"Réglages > Ménage du disque, ou Plus de place": "Ajustes > Limpieza de los discos, o Más espacio",
"sauvegarder tout de suite (doc 5.3), puis changer le disque": "hacer copia de seguridad ya (manual 5.3) y cambiar el disco",
"sauvegarder (doc 5.3) et prévoir un disque de rechange": "hacer copia de seguridad (manual 5.3) y prever un disco de repuesto",
"bonne (SMART)": "buena (SMART)",
"{0} : en bonne santé": "{0}: en buen estado",
"{0} : {1}à surveiller (sauvegarde conseillée)": "{0}: {1}a vigilar (copia de seguridad aconsejada)",
"aucun disque lu": "ningún disco leído",
"dossier refusé : il contient autre chose que des médias d'ArrMada": "carpeta rechazada: contiene otra cosa que medios de ArrMada",
"Réglages > Plus de place : indiquer un dossier vide, dédié": "Ajustes > Más espacio: indicar una carpeta vacía y dedicada",
"{0} : les films et séries qui y sont ont disparu des applis": "{0}: las películas y series que hay allí han desaparecido de las aplicaciones",
"vérifier que le NAS est allumé ; arrmada-stockage etat": "comprobar que el NAS está encendido ; arrmada-stockage etat",
"vérifier que le NAS est allumé ; arrmada-nas etat": "comprobar que el NAS está encendido ; arrmada-nas etat",
"dernière version automatique, pour toutes": "última versión automática, para todas",
"arrmada-maj etat ; sauvegardes des réglages dans {0}/scripts/maj/sauvegardes": "arrmada-maj etat ; copias de la configuración en {0}/scripts/maj/sauvegardes",
"{0} à {1} h {2} : {3}": "{0} a las {1}:{2}: {3}",
"aucune depuis {0} jours": "ninguna desde hace {0} días",
"su - {0} -c 'systemctl --user status stack-update.timer'": "su - {0} -c 'systemctl --user status stack-update.timer'",
"Rien de nouveau.": "Nada nuevo.",
"Rien d'installé. En mode dégradé (nouvelle version en attente de votre accord) : {0}.": "Nada instalado. En modo degradado (nueva versión pendiente de su aprobación): {0}.",
"Installées : {0}. En mode dégradé (nouvelle version en attente de votre accord) : {1}.": "Instaladas: {0}. En modo degradado (nueva versión pendiente de su aprobación): {1}.",
"Installées : {0}": "Instaladas: {0}",
"Installation : {0}": "Instalando: {0}",
"Recherche des nouvelles versions…": "Buscando nuevas versiones…",
"Mise à jour ratée et retour en arrière insuffisant : {0} ne redémarre(nt) pas. Sauvegarde des réglages : {1}. Lancer arrmada-doctor-doctor (root).": "Actualización fallida y vuelta atrás insuficiente: {0} no se reinicia(n). Copia de la configuración: {1}. Lanzar arrmada-doctor-doctor (root).",
"Revenu(s) à la version d'avant, en mode dégradé (ne redémarraient pas avec la nouvelle) : {0}. Le reste est à jour.": "Vuelta a la versión anterior, en modo degradado (no arrancaban con la nueva): {0}. El resto está al día.",
"arrmada-navire journal": "arrmada-navire journal",
"{0} (copie de développement)": "{0} (copia de desarrollo)",
"{0} ; la {1} est sortie": "{0} ; ha salido la {1}",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour ; sinon elle s'installe toute seule la nuit, {0} jours après sa sortie, ou arrmada-navire mettre-a-jour": "Ajustes (Salud del barco) > ⬆️ Actualizar ; si no, se instala sola de noche, {0} días después de salir, o arrmada-navire mettre-a-jour",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour, ou arrmada-navire mettre-a-jour": "Ajustes (Salud del barco) > ⬆️ Actualizar, o arrmada-navire mettre-a-jour",
"{0}, la dernière": "{0}, la última",
"la première est prévue dans les minutes ou la nuit qui viennent": "la primera está prevista en los próximos minutos o esta noche",
"désactivée (Réglages > Entretien)": "desactivada (Ajustes > Mantenimiento)",
"désactivée (Réglages > Entretien) ; la dernière date du {0}": "desactivada (Ajustes > Mantenimiento) ; la última es del {0}",
"en échec ({0}), dernière réussie il y a {1} jour(s)": "con fallos ({0}), última correcta hace {1} día(s)",
"arrmada-sauvegarde (en root) pour voir l'erreur": "arrmada-sauvegarde (como root) para ver el error",
"ratée cette nuit : {0}": "fallida esta noche: {0}",
"nouvel essai la nuit prochaine ; arrmada-sauvegarde (en root) pour voir l'erreur": "nuevo intento la próxima noche ; arrmada-sauvegarde (como root) para ver el error",
"la dernière date de {0} jour(s)": "la última es de hace {0} día(s)",
"serveur éteint la nuit ? arrmada-sauvegarde (en root)": "¿servidor apagado de noche? arrmada-sauvegarde (como root)",
"{0}, sur {1} ({2})": "{0}, en {1} ({2})",
"disque du serveur": "disco del servidor",
"disque USB {0}": "disco USB {0}",
"NAS d'appoint": "NAS adicional",
"clé SSH autorisée sur le serveur distant ? arrmada-sauvegarde cle-ssh": "¿clave SSH autorizada en el servidor remoto? arrmada-sauvegarde cle-ssh",
"à jour le {0}": "al día el {0}",
"restic absent : relancer le script d'installation": "falta restic: volver a lanzar el script de instalación",
"dépôt impossible à créer sur {0} ({1})": "imposible crear el repositorio en {0} ({1})",
"contrôle mensuel : dépôt abîmé ({0}) → restic -r {1} check": "control mensual: repositorio dañado ({0}) → restic -r {1} check",
"un correctif attend un redémarrage ({0})": "una corrección espera un reinicio ({0})",
"Réglages > Serveur > Redémarrer (3 minutes de coupure), ou cocher le redémarrage de nuit (Réglages > Entretien)": "Ajustes > Servidor > Reiniciar (3 minutos de corte), o marcar el reinicio nocturno (Ajustes > Mantenimiento)",
"redémarrage pour un correctif reporté {0} nuits de suite ({1})": "reinicio para una corrección aplazado {0} noches seguidas ({1})",
"Réglages > Serveur > Redémarrer, au moment qui arrange": "Ajustes > Servidor > Reiniciar, cuando convenga",
"redémarrage pour un correctif reporté la nuit dernière ({0}) : nouvel essai à {1}": "reinicio para una corrección aplazado anoche ({0}): nuevo intento a las {1}",
"correctif installé ({0}) : redémarrage automatique à {1} cette nuit": "corrección instalada ({0}): reinicio automático a las {1} esta noche",
"à jour, dernier redémarrage automatique le {0}": "al día, último reinicio automático el {0}",
"à jour": "al día",
"à l'heure (synchronisée)": "en hora (sincronizada)",
"pas synchronisée : connexions (SSO) et planning des tâches peuvent dérailler": "no sincronizada: los inicios de sesión (SSO) y la planificación de tareas pueden fallar",
"{0} % utilisée": "{0} % usada",
"arrêter un service peu utilisé, ou ajouter de la RAM": "parar un servicio poco usado, o añadir RAM",
"Réglages > Modes : version légère, ou ajouter de la RAM": "Ajustes > Modos: versión ligera, o añadir RAM",
"aucune : personne ne sera prévenu d'une panne": "ninguno: nadie será avisado de una avería",
"Réglages > Alertes (ntfy sur le téléphone, ou e-mail, Telegram, Discord…)": "Ajustes > Avisos (ntfy en el teléfono, o correo, Telegram, Discord…)",
"configurées": "configurados",
"aucune": "ninguno",
"aucune ; avertissement ignoré jusqu'au {0} à {1}": "ninguno ; aviso ignorado hasta el {0} a las {1}",
"aucune ; avertissement ignoré pour toujours": "ninguno ; aviso ignorado para siempre",
"{0} à {1} h {2}": "{0} a las {1}:{2}",
"{0} : ne répond pas (plus de 60 s)": "{0}: no responde (más de 60 s)",
"{0} : SMART non lisible": "{0}: SMART ilegible",
"{0} : la version {1} attend votre accord ({2})": "{0}: la versión {1} espera su aprobación ({2})",
"{0} : une nouvelle version attend votre accord ({1})": "{0}: una nueva versión espera su aprobación ({1})",
"bouton « ⬆️ Installer » de la page Réglages, onglet Santé ; ou, dans un terminal sur le serveur : arrmada-maj accepter {0}": "botón «⬆️ Instalar» de la página Ajustes, pestaña Salud ; o, en un terminal en el servidor: arrmada-maj accepter {0}"
}
},
"it": {
"ui": {
"📂 Jeux, logiciels et tout ce que la bibliothèque n'affiche pas : dossier réseau « Telechargements » (lecture seule, compte admin).": "📂 Giochi, programmi e tutto ciò che la libreria non mostra: cartella di rete « Telechargements » (sola lettura, account admin).",
"Choisir une date et une heure à venir.": "Scegli una data e un'ora future.",
"🎯 Freeleech sur {0} : prioritaire. Mis de côté le temps du freeleech : {1}.": "🎯 Freeleech su {0}: priorità. Da parte finché dura: {1}.",
"🎯 Freeleech sur {0} : prioritaire.": "🎯 Freeleech su {0}: priorità.",
"⏱️ Turbo temporaire jusqu'au {0}, puis retour à vos réglages.": "⏱️ Turbo a tempo fino a {0}, poi le tue impostazioni.",
"Remettre par défaut {0} réglage(s) {1} ?\n\n{2}\n\nGardés : comptes, mots de passe, noms et listes saisis, langue, VPN, réseau, disques et NAS. Rien ne change avant « Appliquer ».": "Ripristinare ai valori predefiniti {0} impostazione/i {1}?\n\n{2}\n\nRestano: account, password, nomi ed elenchi inseriti, lingua, VPN, rete, dischi e NAS. Nulla cambia prima di «Applica».",
"Nom du navire": "Nome della nave",
"Après « Appliquer », toutes les adresses changent : cette page se rouvrira sur <code>reglages.{0}.home<\/code>.": "Dopo «Applica», tutti gli indirizzi cambiano: questa pagina si riaprirà su <code>reglages.{0}.home<\/code>.",
"conseillé": "consigliato",
"Aperçu du thème": "Anteprima del tema",
"🧑 Adulte": "🧑 Adulto",
"Avatar": "Avatar",
"Prénom": "Nome",
"Âge": "Età",
"Retirer": "Rimuovi",
"＋ Ajouter quelqu'un": "＋ Aggiungi qualcuno",
"Ajouter une adresse, puis Entrée": "Aggiungere un indirizzo, poi Invio",
"Ajouter un nom, puis Entrée": "Aggiungere un nome, poi Invio",
"＋ Ajouter": "＋ Aggiungi",
"Sites publics en service ({0}) : ": "Siti pubblici in servizio ({0}): ",
"en attente : injoignable pour l'instant": "in attesa: irraggiungibile per ora",
"Site fait pour le {0} : surtout des versions en {1}": "Sito pensato per l'{0}: soprattutto versioni in {0}",
"surtout en {0}": "soprattutto in {0}",
"📱 Abonner un téléphone": "📱 Iscrivere un telefono",
"Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: inquadri questo codice QR con la fotocamera, l'app ntfy si iscrive da sola.",
"iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: nell'app ntfy, tocchi «+» e incolli il nome",
"Cliquer pour copier": "Clicca per copiare",
"👆 clic = copié": "👆 clic = copiato",
"✓ copié": "✓ copiato",
"automatique": "automatico",
"vide": "vuoto",
"{0} h à {1} h": "dalle {0}:00 alle {1}:00",
"👥 Gérer l'équipage": "👥 Gestire l'equipaggio",
"créer un compte, changer un mot de passe, activer ou désactiver quelqu'un": "creare un account, cambiare una password, attivare o disattivare qualcuno",
"Tracker fait pour le {0} : surtout des versions en {1}": "Tracker pensato per l'{0}: soprattutto versioni in {0}",
"🧪 Tester": "🧪 Prova",
"Lire la suite ▾": "Leggi di più ▾",
"Réduire ▴": "Meno ▴",
"de « {0} »": "di «{0}»",
"dans toutes les rubriques": "in tutte le sezioni",
"{0} réglés tout seuls": "{0} impostati da soli",
"{0} réglé tout seul": "{0} impostato da solo",
"{0} réglé{1} par vous": "{0} impostato/i da Lei",
"↺ Valeurs par défaut de cette rubrique ({0})": "↺ Valori predefiniti di questa sezione ({0})",
"↺ Tout remettre par défaut ({0} réglage(s), toutes les rubriques)": "↺ Ripristinare tutto ({0} impostazione/i, tutte le sezioni)",
"Au moins un compte : celui de la personne sourde ou malentendante (ou, pour un membre de la famille, la case 🦻 de 👥 Gérer l'équipage).": "Almeno un account: quello della persona sorda o con problemi di udito (o, per un membro della famiglia, la casella 🦻 in 👥 Gestire l'equipaggio).",
"✨ Le navire règle seul {0} réglages avancés. 🛠️ Expert pour les voir et les changer.": "✨ La nave regola da sola {0} impostazioni avanzate. 🛠️ Esperto per vederle e cambiarle.",
" · {0} changé{1} par vous : ": " · {0} cambiato/i da Lei: ",
"↺ tout remettre en automatique": "↺ rimettere tutto in automatico",
"🎬 Films": "🎬 Film",
"📺 Séries": "📺 Serie TV",
"🎵 Musique": "🎵 Musica",
"📖 Livres": "📖 Libri",
"🧩 Le reste (système, téléchargements, applis)": "🧩 Il resto (sistema, download, app)",
"Disque des médias occupé à {0} %": "Disco dei media usato al {0} %",
"occupé": "usato",
"✨ Libre": "✨ Libero",
"sur {0} · mesuré {1}": "su {0} · misurato {1}",
"📊 Place sur les disques": "📊 Spazio sui dischi",
"Place totale {0}, dont {1} libres · nouveaux fichiers : {2} · {3} Go gardés libres par disque": "Spazio totale {0}, di cui {1} liberi · nuovi file: {2} · {3} GB lasciati liberi per disco",
"{0} libres sur {1}": "{0} liberi su {1}",
"Stockage": "Archiviazione",
"❌ {0} panne{1}": "❌ {0} guasto/i",
"⚠️ {0} point{1} à surveiller": "⚠️ {0} punto/i da tenere d'occhio",
"Tout va bien": "Tutto bene",
"Adulte": "Adulto",
"Tout le catalogue. Un mot de passe partout.": "Tutto il catalogo. Una password ovunque.",
"Grand ado": "Ragazzo grande",
"Ado": "Ragazzo",
"Enfant": "Bambino",
"Tout-petit": "Piccolo",
"Fermer": "Chiudi",
"Dé = un dessin tiré au sort ; une photo se met plus tard, une fois le profil activé. ": "Dado = un disegno scelto a caso; una foto si può mettere dopo, una volta attivato il profilo. ",
"{0} : pas d'avatar, l'appli ne le permet pas.": "{0}: niente avatar, l'app non lo permette.",
"✨ Activer": "✨ Attiva",
"✏️ Modifier": "✏️ Modifica",
"🔑 Mot de passe": "🔑 Password",
"Pour aujourd'hui seulement": "Solo per oggi",
"➕ 30 min": "➕ 30 min",
"Désactiver {0} ?\n\nSes comptes sont bloqués mais gardés (historique, « Reprendre la lecture ») ; on peut le réactiver ensuite.": "Disattivare {0}?\n\nGli account vengono bloccati ma conservati (cronologia, «Continua a guardare»); si possono riattivare dopo.",
"⏸️ Désactiver": "⏸️ Disattiva",
"▶️ Réactiver": "▶️ Riattiva",
"Supprimer définitivement {0} ?\n\nSes comptes de connexion, de films et de musique sont effacés, avec son historique. Irréversible.": "Eliminare {0} definitivamente?\n\nGli account di accesso, film e musica vengono cancellati, con la loro cronologia. Non si può annullare.",
"🗑️ Supprimer": "🗑️ Elimina",
"Sous-titres toujours affichés": "Sottotitoli sempre visibili",
"identifiant": "nome utente",
" · profil préparé, pas encore activé": " · profilo preparato, non ancora attivato",
" · désactivé": " · disattivato",
"aujourd'hui": "oggi",
" (dont {0} min en plus)": " (di cui {0} min extra)",
" · écoulé": " · esaurito",
"Connexion": "Accesso",
"Films": "Film",
"Musique": "Musica",
"👥 L'équipage": "👥 L'equipaggio",
"Chacun son compte : un identifiant, un mot de passe, ses films, sa musique et sa reprise de lecture. Le mot de passe du capitaine se change par « Mot de passe oublié ? » sur la page de connexion.": "Un account per persona: un nome utente, una password, i propri film, la propria musica e il proprio «Continua a guardare». La password del capitano si cambia con «Password dimenticata?» nella pagina di accesso.",
"⚠️ Liste incomplète : ": "⚠️ Elenco incompleto: ",
"⏳ Lecture des comptes…": "⏳ Lettura degli account…",
"Personne pour l'instant : ajoutez le premier membre de l'équipage.": "Ancora nessuno: aggiunga il primo membro dell'equipaggio.",
"➕ Ajouter quelqu'un": "➕ Aggiungi qualcuno",
"Le prénom (ou le surnom) manque.": "Manca il nome (o soprannome).",
"Prénom trop long, ou avec < >.": "Nome troppo lungo, o con < >.",
"Identifiant : lettres sans accent, chiffres, point, tiret (32 au plus), en minuscules.": "Nome utente: minuscole senza accenti, cifre, punto, trattino (32 al massimo).",
"Cet identifiant est réservé.": "Questo nome utente è riservato.",
"Cet identifiant est déjà pris.": "Questo nome utente è già preso.",
"Année de naissance : quatre chiffres, entre 1900 et {0} (ou vide).": "Anno di nascita: quattro cifre, tra 1900 e {0} (o vuoto).",
"8 caractères au moins.": "Almeno 8 caratteri.",
"Pas d'espace au début ni à la fin.": "Nessuno spazio all'inizio o alla fine.",
"Les deux mots de passe ne sont pas pareils.": "Le due password sono diverse.",
"➕ Nouveau membre": "➕ Nuovo membro",
"✨ Activer un profil": "✨ Attivare un profilo",
"✏️ {0}": "✏️ {0}",
"🔑 Mot de passe de {0}": "🔑 Password di {0}",
"▶️ Réactiver {0}": "▶️ Riattivare {0}",
"Qui": "Chi",
"Mot de passe": "Password",
"Vérifier": "Verifica",
"Prénom ou surnom": "Nome o soprannome",
"ex. Hélène": "es. Elena",
"Affiché dans les applis.": "Mostrato nelle app.",
"Identifiant de connexion": "Nome utente",
"Ce qu'on tape pour se connecter : en minuscules, sans accent. Le même pour la connexion, les films et la musique.": "Ciò che si scrive per accedere: minuscole, senza accenti. Lo stesso per accesso, film e musica.",
"Changer l'identifiant renomme aussi ses comptes de films et de musique : son historique suit.": "Cambiare il nome utente rinomina anche gli account di film e musica: la cronologia segue.",
"Le visage du profil, dans Jellyfin (la télé aussi) et dans Le Pont : un dessin de la galerie (animaux, fantastique, sports, gourmandises…) ou une photo.": "Il volto del profilo, in Jellyfin (anche sulla TV) e nel Ponte: un disegno della galleria (animali, fantasy, sport, golosità…) o una foto.",
"Galerie introuvable : relancer le script.": "Galleria non trovata: rilanciare lo script.",
"🖼️ Changer…": "🖼️ Cambia…",
"🖼️ Choisir…": "🖼️ Scegli…",
"Annuler ce choix": "Annulla questa scelta",
"Chacun peut aussi le changer lui-même : Le Pont, Mes préférences.": "Ognuno può anche cambiarlo da sé: Il Ponte, Le mie preferenze.",
"Sans choix : un dessin tiré au sort, à changer quand on veut.": "Nessuna scelta: un disegno scelto a caso, da cambiare quando si vuole.",
"Année de naissance (facultatif)": "Anno di nascita (facoltativo)",
"ex. 2016": "es. 2016",
"Palier fixé par l'année de naissance : vider l'année pour le choisir à la main.": "Livello fissato dall'anno di nascita: svuotare l'anno per sceglierlo a mano.",
"Sans limite": "Nessun limite",
"⏱️ Temps d'écran par jour (films et séries)": "⏱️ Tempo davanti allo schermo al giorno (film e serie)",
"Compté pendant la lecture seulement (pas en pause), de 4 h du matin à 4 h du matin. Du temps en plus d'un clic sur sa carte (➕ 30 min).": "Conteggiato solo durante la riproduzione (non in pausa), dalle 4 alle 4. Tempo extra con un clic sulla sua scheda (➕ 30 min).",
"🎬 Laisser finir le film ou l'épisode en cours (conseillé)": "🎬 Lasciar finire il film o l'episodio in corso (consigliato)",
"Rien n'est coupé en plein milieu ; le suivant ne démarre pas.": "Nulla viene interrotto a metà; il successivo non parte.",
"⏹️ Couper tout de suite": "⏹️ Fermare subito",
"La lecture s'arrête dès que le temps est écoulé, avec un message à l'écran.": "La riproduzione si ferma appena il tempo è scaduto, con un messaggio sullo schermo.",
"🦻 Sous-titres toujours affichés": "🦻 Sottotitoli sempre visibili",
"Pour un membre sourd ou malentendant : ses films et épisodes s'ouvrent avec les sous-titres, même dans sa langue. Les autres membres ne sont pas concernés.": "Per un membro sordo o con problemi di udito: i suoi film ed episodi si aprono con i sottotitoli, anche nella sua lingua. Gli altri membri non sono toccati.",
"Le « Mode sourds et malentendants » n'est pas activé : seuls les sous-titres fournis avec le film s'afficheront. Il s'active en un clic à la fin de l'assistant (un sous-titre est alors cherché pour chaque film).": "La «Modalità per persone sorde o con problemi di udito» è disattivata: verranno mostrati solo i sottotitoli forniti con il film. Si attiva con un clic alla fine della procedura guidata (allora si cerca un sottotitolo per ogni film).",
" Changer aussi le mot de passe": " Cambiare anche la password",
"8 caractères au moins. Le même pour la connexion, les films et la musique.": "Almeno 8 caratteri. La stessa per accesso, film e musica.",
"Encore une fois": "Ancora una volta",
"🎲 En inventer un": "🎲 Inventarne una",
"🙈 Cacher": "🙈 Nascondi",
"👁️ Voir": "👁️ Mostra",
"Enfant : ce mot de passe sert à la connexion et à la musique ; sur la télé, son profil de films s'ouvre sans mot de passe.": "Bambino: questa password vale per accesso e musica; sulla TV, il profilo dei film si apre senza password.",
"Un nouveau mot de passe est nécessaire : la musique avait été verrouillée à la désactivation.": "Serve una nuova password: la musica è stata bloccata alla disattivazione.",
"Identifiant": "Nome utente",
" (avant : {0})": " (prima: {0})",
"📷 photo importée": "📷 foto importata",
"🖼️ dessin choisi": "🖼️ disegno scelto",
"inchangé": "invariato",
"🎲 tiré au sort": "🎲 scelto a caso",
" (né·e en {0}, suit les anniversaires)": " (nato nel {0}, segue i compleanni)",
"Temps d'écran": "Tempo davanti allo schermo",
"par jour": "al giorno",
"coupé tout de suite": "fermato subito",
"le film en cours se finit": "il film in corso finisce",
"sans limite": "nessun limite",
"Sous-titres": "Sottotitoli",
"🦻 toujours affichés": "🦻 sempre visibili",
"comme d'habitude": "come al solito",
"Fait dans les trois applis : connexion (Authentik), films (Jellyfin) et musique (Navidrome). Quelques secondes.": "Fatto nelle tre app: accesso (Authentik), film (Jellyfin) e musica (Navidrome). Qualche secondo.",
"← Retour": "← Indietro",
"Annuler": "Annulla",
"Créer": "Crea",
"Activer": "Attiva",
"Réactiver": "Riattiva",
"Enregistrer": "Salva",
"Suivant →": "Avanti →",
"✅ C'est fait": "✅ Fatto",
"❌ Pas abouti": "❌ Non fatto",
"Bienvenue à bord, {0} !": "Benvenuto a bordo, {0}!",
"Comptes mis à jour : ": "Account aggiornati: ",
"Identifiant : ": "Nome utente: ",
"Mot de passe : ": "Password: ",
"✅ Copié": "✅ Copiato",
"📋 Copier": "📋 Copia",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; sur la télé, choisir son profil dans Jellyfin, sans mot de passe.": "Da annotare e consegnare: non verrà più mostrata. Accedere dalla solita pagina di accesso; sulla TV, scegliere il proprio profilo in Jellyfin, senza password.",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; dans Jellyfin et Navidrome, le même identifiant et le même mot de passe.": "Da annotare e consegnare: non verrà più mostrata. Accedere dalla solita pagina di accesso; in Jellyfin e Navidrome, lo stesso nome utente e la stessa password.",
"🦻 Chercher aussi un sous-titre pour chaque film ?": "🦻 Cercare anche un sottotitolo per ogni film?",
"Le « Mode sourds et malentendants » installe l'appli Bazarr : elle trouve un sous-titre pour chaque film et épisode, de préférence adapté (bruits, musique, qui parle). Seuls les membres cochés 🦻 les voient d'office. La page Réglages se relance pour l'installer (quelques minutes).": "La «Modalità per persone sorde o con problemi di udito» installa l'app Bazarr: trova un sottotitolo per ogni film ed episodio, di preferenza uno adattato (rumori, musica, chi parla). Solo i membri spuntati 🦻 li vedono di default. La pagina delle impostazioni riparte per installarla (qualche minuto).",
"Activer le mode (puis « Appliquer »)": "Attivare la modalità (poi «Applica»)",
"pas de réponse": "nessuna risposta",
"Rien n'est perdu : corriger puis réessayer. Le journal : ": "Non si perde nulla: correggere e riprovare. Il registro: ",
"← Corriger": "← Correggi",
"Terminé": "Fine",
"⏳ Un instant…": "⏳ Un momento…",
"Connexion, films, musique : les comptes se mettent à jour.": "Accesso, film, musica: gli account vengono aggiornati.",
" · {0} à surveiller": " · {0} da tenere d'occhio",
"✅ Tout est en ordre": "✅ Tutto bene",
"Bilan du {0} · refait chaque matin": "Controllo del {0} · rifatto ogni mattina",
"Ouvrir la rubrique des réglages concernée": "Aprire la sezione di impostazioni collegata",
"⚙️ Régler": "⚙️ Impostazioni",
"Réparation automatique : ": "Riparazione automatica: ",
"Réparation…": "Riparazione in corso…",
"🔧 Réparer": "🔧 Ripara",
"Ne plus signaler cet avertissement, pour un temps ou pour toujours": "Non segnalare più questo avviso, per un po' o per sempre",
"🔕 Ignorer": "🔕 Ignora",
"Ne plus le signaler pendant :": "Non segnalarlo più per:",
" : ": ": ",
"🔔 Signaler à nouveau": "🔔 Segnala di nuovo",
"🔍 Le détail : {0} points vérifiés": "🔍 Dettagli: {0} punti controllati",
" · 🔕 {0} avertissement{1} mis en sourdine": " · 🔕 {0} avviso/i silenziato/i",
"🔄 Mises à jour des applis": "🔄 Aggiornamenti delle app",
"⏳ mise à jour en cours": "⏳ aggiornamento in corso",
"copie de développement": "copia di sviluppo",
"⬆️ {0} disponible": "⬆️ {0} disponibile",
"✅ à jour": "✅ aggiornato",
"pas encore vérifié": "non ancora controllato",
"Demander tout de suite à GitHub s'il y a une nouvelle version": "Chiedere subito a GitHub se c'è una nuova versione",
"Recherche…": "Controllo in corso…",
"🔎 Vérifier": "🔎 Controlla",
"Version {0}": "Versione {0}",
"vérifié {0}": "controllato {0}",
"Installation de la {0}…": "Installazione di {0}…",
"Démarrage…": "Avvio…",
"↩️ Dernière mise à jour annulée": "↩️ Ultimo aggiornamento annullato",
"❌ Dernière mise à jour pas aboutie": "❌ Ultimo aggiornamento non completato",
"✨ Nouveau : {0}": "✨ Novità: {0}",
"⬆️ Mettre à jour maintenant": "⬆️ Aggiorna ora",
"Toutes les nouveautés ↗": "Tutte le novità ↗",
"Sauvegarde d'abord, 10 à 30 minutes, retour tout seul à la version actuelle si ça coince.": "Prima un backup, da 10 a 30 minuti, ritorno automatico alla versione attuale se qualcosa va storto.",
"✅ C'est la dernière version.": "✅ È l'ultima versione.",
"Installée {0}.": "Installata {0}.",
"🔄 Mise à jour automatique : coupée": "🔄 Aggiornamento automatico: disattivato",
"Déconseillé : un navire qui ne se met plus à jour garde ses défauts et ses failles.": "Sconsigliato: una nave che non si aggiorna più si tiene i suoi bug e le sue falle di sicurezza.",
"une semaine après chaque sortie": "una settimana dopo ogni versione",
"un mois après chaque sortie": "un mese dopo ogni versione",
"{0} jours après chaque sortie": "{0} giorni dopo ogni versione",
"La {0} a déjà raté une fois : elle ne sera pas retentée toute seule, cliquez sur « Mettre à jour » quand vous voulez.": "{0} è già fallita una volta: non verrà ritentata automaticamente, clicchi «Aggiorna» quando vuole.",
"⏸️ Mise à jour automatique en pause jusqu'au {0}": "⏸️ Aggiornamento automatico in pausa fino al {0}",
"La {0} attend : elle s'installera la première nuit après la pause.": "{0} aspetta: si installerà da sola la prima notte dopo la pausa.",
"Ensuite, la {0} s'installera la nuit vers le {1}.": "Dopo, {0} si installerà da sola di notte verso le {1}.",
"Ensuite, reprise normale : {0}.": "Dopo, ritorno alla normalità: {0}.",
"▶️ Reprendre maintenant": "▶️ Riprendi ora",
"1 semaine": "1 settimana",
"1 mois": "1 mese",
"3 mois": "3 mesi",
"⏸️ Suspendre la mise à jour automatique pendant…": "⏸️ Mettere in pausa l'aggiornamento automatico per…",
"Vous pourrez toujours mettre à jour à la main. Au-delà de quelques semaines, c'est déconseillé.": "Si può sempre aggiornare a mano. Oltre qualche settimana, sconsigliato.",
"jusqu'au {0}": "fino al {0}",
"🔄 Mise à jour automatique : {0}": "🔄 Aggiornamento automatico: {0}",
"Sans rien faire, la {0} s'installera la nuit vers le {1}.": "Se non fa nulla, {0} si installerà da sola di notte verso le {1}.",
"La nuit, jamais le dimanche, avec sauvegarde et retour possible.": "Di notte, mai la domenica, con backup e ritorno possibile.",
"⏸️ Suspendre…": "⏸️ Pausa…",
"Version": "Versione",
" (installée)": " (installata)",
" (dernière)": " (ultima)",
"✅ Installée": "✅ Installata",
"↩️ Revenir à la {0}": "↩️ Tornare alla {0}",
"⬆️ Installer la {0}": "⬆️ Installa {0}",
"📜 Autres versions : revenir en arrière": "📜 Altre versioni: tornare indietro",
"Version d'avant la dernière mise à jour, gardée sur le serveur : {0}.": "Versione di prima dell'ultimo aggiornamento, conservata sul server: {0}.",
"Pas de résumé pour cette version.": "Nessun riassunto per questa versione.",
"Notes de version complètes": "Note di versione complete",
"Une sauvegarde est faite d'abord ; si la version choisie échoue, celle en place revient toute seule. Une ancienne version n'a pas forcément cette liste, mais « ⬆️ Mettre à jour » ramène toujours à la dernière.": "Prima si fa un backup; se la versione scelta fallisce, quella attuale torna da sola. Una versione più vecchia può non avere questo elenco, ma «⬆️ Aggiorna» riporta sempre all'ultima.",
"Revenir à ArrMada {0}, plus ancienne que la {1} en place ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script de la {2} tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Les nouveautés venues après la {3} disparaissent. Si elle échoue, la {4} revient toute seule.": "Tornare ad ArrMada {0}, più vecchia della {1} installata?\n\nPrima si fa un backup, si controlla il download, poi parte lo script della {0} (da 10 a 30 min; app ferme qualche minuto se serve). Le funzioni aggiunte dopo la {0} spariscono. Se fallisce, la {1} torna da sola.",
"Installer ArrMada {0} à la place de la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min). Si elle échoue, la {2} revient toute seule.": "Installare ArrMada {0} al posto della {1}?\n\nPrima si fa un backup, si controlla il download, poi parte lo script (da 10 a 30 min). Se fallisce, la {1} torna da sola.",
"Mettre ArrMada à jour, de la {0} à la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Si la nouvelle version échoue, l'ancienne revient toute seule.": "Aggiornare ArrMada dalla {0} alla {1}?\n\nPrima si fa un backup, si controlla il download, poi parte lo script (da 10 a 30 min; app ferme qualche minuto se serve). Se la nuova versione fallisce, la vecchia torna da sola.",
"Revenir à la version {0} (fichiers et réglages d'avant la dernière mise à jour), puis relancer le script ?": "Tornare alla versione {0} (file e impostazioni di prima dell'ultimo aggiornamento), poi rilanciare lo script?",
"Automatiques, le dimanche à 4 h. ": "Automatico, la domenica alle 4. ",
"nouvelle image": "nuova immagine",
"{0} appli{1} mise{2} à jour": "{0} app aggiornata/e",
"Appli": "App",
"Avant": "Prima",
"Après": "Dopo",
"Relancer {0} ?": "Riavviare {0}?",
"Relancer toutes les applis (deux à cinq minutes de coupure) ?": "Riavviare tutte le app (da due a cinque minuti di interruzione)?",
"Arrêter qBittorrent tout de suite ?": "Fermare qBittorrent subito?",
"🧰 Gestes à la demande": "🧰 Azioni su richiesta",
"Demande envoyée…": "Richiesta inviata…",
"Dernière : {0}": "Ultimo: {0}",
"disque du serveur": "disco del server",
"disque USB ": "disco USB ",
"Aucune sauvegarde encore.": "Ancora nessun backup.",
"💾 Sauvegarde": "💾 Backup",
"Sauvegarder maintenant": "Fai il backup ora",
"🔀 Serveur VPN": "🔀 Server VPN",
"Lent ou port fermé : un autre serveur du même pays (1 min de coupure).": "Lento o porta chiusa: un altro server nello stesso paese (1 min di interruzione).",
"Changer de serveur": "Cambia server",
"🧪 Tests complets": "🧪 Test completi",
"Toute la chaîne avec de vraies œuvres libres (~15 min : le navire repasse en entier, puis ~5 min de tests). Résultat en haut de la page.": "Tutta la catena con vere opere libere (~15 min: tutta la nave ripassa, poi ~5 min di test). Risultato in cima alla pagina.",
"Lancer les tests": "Avvia i test",
"Relancer le script avec les tests complets (~15 min) ? Les services ne redémarrent que si quelque chose a changé.": "Rilanciare lo script con i test completi (~15 min)? I servizi si riavviano solo se qualcosa è cambiato.",
"♻️ Réglages de ce navire": "♻️ Le impostazioni di questa nave",
"Pour installer un autre serveur identique (assistant, « Déjà un navire ? »). ⚠️ Mots de passe en clair : effacer après usage.": "Per preparare un server identico (procedura guidata, «Ha già una nave?»). ⚠️ Password in chiaro: cancellare dopo l'uso.",
"⬇️ Télécharger": "⬇️ Scarica",
"Exporter les réglages": "Esporta le impostazioni",
"Économe": "Parsimoniosa",
"Généreux": "Generosa",
"Go": "GB",
"Estimation, d'après la qualité choisie : film ~1,4 Go en 720p léger, ~1 Go en DVD, ~2,5 Go en 720p, ~5 Go jusqu'en 1080p ; saison de 10 épisodes (~0,35 / 0,8 / 1,5 Go l'épisode) ; album ~350 Mo en FLAC, ~100 Mo en MP3 ; livre ~2 Mo.": "Stima in base alla qualità scelta: film ~1,4 GB in 720p leggero, ~1 GB in DVD, ~2,5 GB in 720p, ~5 GB fino a 1080p; stagione di 10 episodi (~0,35 / 0,8 / 1,5 GB per episodio); album ~350 MB in FLAC, ~100 MB in MP3; libro ~2 MB.",
"~{0} films": "~{0} film",
"~{0} saisons": "~{0} stagioni",
"~{0} à {1} albums": "~{0} a {1} album",
"~{0} livres": "~{0} libri",
"720p léger": "720p leggero",
"qualité DVD": "qualità DVD",
"jusqu'à 1080p": "fino a 1080p",
" (réglée à la main)": " (impostato a mano)",
"films à succès : désactivés": "film popolari: disattivati",
"films à succès notés {0}/10 et plus": "film popolari con voto {0}/10 o più",
"douce": "dolce",
"normale": "normale",
"ferme": "decisa",
"💽 Disques des médias : {0}": "💽 Dischi dei media: {0}",
"💽 Taille des disques non mesurée": "💽 Dimensione del disco dei media non misurata",
"politique conseillée : ": "politica consigliata: ",
" (disques de {0})": " (dischi da {0})",
" par prudence": " per sicurezza",
"ménage quand le disque passe {0} % ({1})": "pulizia quando il disco supera il {0} % ({1})",
" (après « Appliquer »)": " (dopo «Applica»)",
"Répartition du disque : {0} % en quotas": "Ripartizione del disco: {0} % in quote",
" %": "%",
" · total {0} % ; le reste : marge des téléchargements et du ménage": " · totale {0} %; il resto: spazio per i download e la pulizia",
"↺ Valeurs conseillées": "↺ Valori consigliati",
"Politique": "Politica",
"Disques": "Dischi",
"Qualité": "Qualità",
"Films à succès": "Film popolari",
"Ménage": "Pulizia",
"Quotas 🎬/📺/🎵/📖": "Quote 🎬/📺/🎵/📖",
"moins de 450 Go": "sotto i 450 GB",
"450 Go à 2 To": "da 450 GB a 2 TB",
"2 à 4 To": "da 2 a 4 TB",
"4 à 8 To": "da 4 a 8 TB",
"8 To et plus": "8 TB e oltre",
"📋 Comparer les politiques": "📋 Confrontare le politiche",
"Doux": "Dolce",
"Ferme": "Decisa",
"🧹 Intensité : {0}": "🧹 Intensità: {0}",
" (automatique, politique {0})": " (automatica, politica {0})",
" — films jamais regardés supprimés au bout de {0} jours, films mal notés (sous {1}/10) supprimés au bout de {2} jours ; {3} suppressions au plus par passage, jamais un film arrivé depuis moins de {4} jours. Un réglage avancé changé à la main l'emporte.": " — i film mai visti vengono eliminati dopo {0} giorni, quelli con voti bassi (sotto {1}/10) dopo {2} giorni; al massimo {3} eliminazioni per passaggio, mai un film arrivato da meno di {4} giorni. Un'impostazione avanzata cambiata a mano ha la precedenza.",
"Mesure au prochain passage du ménage (toutes les 2 heures).": "Misurato al prossimo passaggio di pulizia (ogni 2 ore).",
"inconnu": "sconosciuto",
"au-delà de son quota": "oltre la sua quota",
"proche de son quota": "vicino alla sua quota",
"dans son quota": "entro la sua quota",
" · qualité légère": " · qualità più leggera",
"Place de chaque sorte": "Spazio di ogni tipo",
"disque à {0} % (ménage au-delà de {1} %), mesuré {2}": "disco al {0} % (pulizia oltre il {1} %), misurato {2}",
"Type de média": "Tipo di media",
"Occupé": "Usato",
"Quota": "Quota",
"État": "Stato",
"Adresse relevée au prochain passage du script.": "Indirizzo letto al prossimo avvio dello script.",
"prêtée par la box (DHCP)": "prestato dal router (DHCP)",
"fixe, posée par ArrMada": "fisso, impostato da ArrMada",
"fixe, réglée à la main": "fisso, impostato a mano",
"Adresse du serveur : {0}": "Indirizzo del server: {0}",
"box": "router",
"carte réseau": "scheda di rete",
"L'ancienne adresse {0} répond encore, jusqu'au prochain redémarrage.": "Il vecchio indirizzo {0} risponde ancora, fino al prossimo riavvio.",
"📌 Passer en adresse fixe : {0}": "📌 Passare a un indirizzo fisso: {0}",
"J'ai compris, ne plus afficher": "Capito, non mostrare più",
"⚠️ La box prête son adresse au serveur : elle peut changer.": "⚠️ Il router presta al server il suo indirizzo: può cambiare.",
"Après une coupure de courant, le serveur peut en recevoir une autre, et la maison ne le trouverait plus (applis des télés, adresses des services). Conseillé : une adresse fixe{0}, ou réserver {1} dans la box (manuel du capitaine, 3.5).": "Dopo un'interruzione di corrente, il server può riceverne un altro, e la casa non lo troverebbe più (app della TV, indirizzi dei servizi). Consigliato: un indirizzo fisso{0}, oppure riservare {1} nel router (manuale del capitano, 3.5).",
"🟢 Inscriptions ouvertes en ce moment : ": "🟢 Iscrizioni aperte in questo momento: ",
"Souvent pour quelques jours seulement : s'inscrire vite, lire les règles du site (partage minimum, ratio), puis coller sa clé dans le champ du tracker ci-dessous.": "Spesso solo per qualche giorno: iscriversi in fretta, leggere le regole del sito (seeding minimo, ratio), poi incollare la propria chiave nel campo del tracker, qui sotto.",
"🔒 Aucune inscription ouverte en ce moment.": "🔒 Nessuna iscrizione aperta in questo momento.",
"{0} trackers vérifiés {1} : {2} {3}, {4} sur invitation": "{0} tracker controllati {1}: {2} aperti, {4} solo su invito",
", {0} sans réponse claire": ", {0} incerti",
". Nouvelle vérification toutes les 6 heures ; une ouverture envoie une alerte.": ". Ricontrollati ogni 6 ore; un'apertura invia un avviso.",
"inscriptions ouvertes ↗": "iscrizioni aperte ↗",
"Ouvertes {0}": "Aperto {0}",
"sur invitation": "solo su invito",
"Fermées {0}": "Chiuso {0}",
"état inconnu": "stato sconosciuto",
"Un nombre, par exemple 1,25.": "Un numero, per esempio 1,25.",
"sans fin tant que le fichier est dans la bibliothèque": "senza fine finché il file è nella libreria",
"{0} jours au plus": "{0} giorni al massimo",
"aucune": "nessuno",
"Sur mesure": "Personalizzato",
"partage minimum {0} jours, puis ratio {1}, {2} ; réserve d'archive {3}": "seeding minimo {0} giorni, poi ratio {1}, {2}; riserva d'archivio {3}",
" ; torrents gratuits {0} ({1} par jour, {2} Go chacun au plus)": "; torrent gratuiti {0} ({1} al giorno, {2} GB ciascuno al massimo)",
"Gardés en premier dans l'archive : {0}.": "Tenuti per primi nell'archivio: {0}.",
"En partage": "Seeding",
"torrents privés": "torrent privati",
"Envoyé": "Inviato",
"aux autres membres": "agli altri membri",
"Reçu": "Ricevuto",
"téléchargé": "scaricato",
"🗃️ Réserve d'archive : {0} copie(s), {1} sur {2}": "🗃️ Riserva d'archivio: {0} copia/e, {1} su {2}",
", {0} hors réserve (règle commune)": ", {0} fuori dalla riserva (regola comune)",
" — réduite : disque proche du seuil du ménage": " — ridotta: disco vicino alla soglia di pulizia",
"{0} j": "{0} g",
"Ratio du compte {0}": "{0} ratio dell'account",
"✏️ Indiquer le ratio du compte": "✏️ Indicare il ratio dell'account",
"Revenir au ratio calculé sur les torrents du navire": "Tornare al ratio calcolato dai torrent della nave",
"↺ Effacer": "↺ Cancella",
"⚠️ {0} : ratio du compte {1} (indiqué {2}), sous le minimum du site ({3}).": "⚠️ {0}: ratio dell'account {1} (indicato {2}), sotto il minimo del sito ({3}).",
"⚠️ {0} : ratio de vos torrents {1}, sous le minimum du site ({2}).": "⚠️ {0}: ratio dei suoi torrent {1}, sotto il minimo del sito ({2}).",
"C'est le ratio des seuls torrents du navire : le compte peut avoir du crédit en plus (bonus, Zen gagnés sur C411, crédit de départ). Lire son ratio sur le site et l'indiquer ici : il remplace ce calcul pendant 30 jours. Pour remonter : laisser partager (politique Généreux ou Archive, réserve d'archive), torrents gratuits et partage croisé.": "È solo il ratio dei torrent della nave: l'account può avere credito in più (bonus, Zen guadagnati su C411, credito iniziale). Leggere il suo ratio sul sito e indicarlo qui: sostituisce questo calcolo per 30 giorni. Per risalire: lasciar condividere (politica Generosa o Archivio, riserva d'archivio), torrent gratuiti e cross-seeding.",
"{0} : ratio du compte ": "{0}: ratio dell'account ",
"{0} (indiqué {1}, gardé 30 jours) ": "{0} (indicato {1}, tenuto 30 giorni) ",
"pas indiqué (seul celui des torrents du navire est connu) ": "non indicato (si conosce solo quello dei torrent della nave) ",
"Règles de vos trackers": "Le regole dei suoi tracker",
" (relevées le 20/12/2026 ; à vérifier sur chaque site, qui peut les changer)": " (annotate il 20/12/2026; da controllare su ogni sito, che può cambiarle)",
"Tracker": "Tracker",
"Partage minimum": "Seeding minimo",
"Exigé par le site": "Richiesto dal sito",
"Puis jusqu'au ratio": "Poi fino al ratio",
"Sans fin en bibliothèque": "Senza fine nella libreria",
"Ratio minimum": "Ratio minimo",
"Vos torrents": "I suoi torrent",
"Particularités": "Particolarità",
"Remettre ce tracker aux valeurs communes": "Riportare questo tracker ai valori comuni",
"partage minimum": "seeding minimo",
"ratio visé": "ratio obiettivo",
"sans fin en bibliothèque": "senza fine nella libreria",
"automatique (oui)": "automatico (sì)",
"automatique (non)": "automatico (no)",
"oui": "sì",
"non": "no",
"ratio {0} ({1})": "ratio {0} ({1})",
"partage croisé interdit : pas fait": "cross-seeding vietato: non fatto",
"Zen": "Zen",
"points de bonus": "punti bonus",
"Chaque tracker se règle à part (vide = réglage général ; jamais en dessous de la règle du site), puis « Appliquer ». ↺ remet un tracker au réglage général.": "Ogni tracker si regola a parte (vuoto = impostazione generale; mai sotto la regola del sito), poi «Applica». ↺ riporta un tracker all'impostazione generale.",
"Pour régler un tracker à part (partage, ratio visé, partage sans fin, comme pour les Zen de C411) : ": "Per regolare un tracker a parte (seeding, ratio obiettivo, seeding senza fine, come per lo Zen di C411): ",
"✏️ Régler chaque tracker": "✏️ Regolare ogni tracker",
"Minimum": "Minimo",
"Au plus": "Al massimo",
"Archive": "Archivio",
"Gratuits": "Gratuito",
"manque de place": "mancanza di spazio",
"jamais vu": "mai visto",
"vu une fois": "visto una volta",
"vu {0} fois": "visto {0} volte",
"arrivé aujourd'hui": "arrivato oggi",
"arrivé hier": "arrivato ieri",
"arrivé il y a {0} jours": "arrivato {0} giorni fa",
"mal noté ({0}/10), jamais vu en {1} jours": "valutato male ({0}/10), mai visto in {1} giorni",
"jamais vu en {0} jours": "mai visto in {0} giorni",
"tests complets": "test completi",
"Maintenant": "In questo momento",
"Aperçu": "Anteprima",
"Mode essai": "Modalità prova",
"Ménage lancé à la main": "Pulizia avviata a mano",
"Ménage automatique": "Pulizia automatica",
"{0} titres supprimés, {1} libérés": "{0} titoli eliminati, {1} liberati",
"{0} titre supprimé, {1} libérés": "{0} titolo eliminato, {1} liberati",
"{0} titres partiraient, ≈ {1} gagnés": "{0} titoli se ne andrebbero, ≈ {1} guadagnati",
"{0} titre partirait, ≈ {1} gagnés": "{0} titolo se ne andrebbe, ≈ {1} guadagnati",
"rien à supprimer": "niente da eliminare",
" · disque rempli à {0} % (le ménage commence à {1} % et s'arrête à {2} %)": " · disco pieno al {0} % (la pulizia comincia al {1} % e si ferma al {2} %)",
"Voir la liste": "Vedi l'elenco",
"« Aperçu » montre ce que le ménage supprimerait maintenant et la place gagnée, sans rien toucher.": "«Anteprima» mostra cosa eliminerebbe ora la pulizia e lo spazio guadagnato, senza toccare nulla.",
"{0} remise(s) dans la bibliothèque": "{0} rimesso/i nella libreria",
"{0} partirai(en)t, {1}": "{0} se ne andrebbero, {1}",
"{0} retirée(s), {1}": "{0} tolto/i, {1}",
"{0} attendent la fin de leur partage minimum ({1})": "{0} in attesa della fine del seeding minimo ({1})",
"{0} fichier(s) illisible(s)": "{0} file illeggibile/i",
"Fichiers restés dans les téléchargements, {0} : ": "File rimasti nei download, {0}: ",
" · {0} fichiers de la bibliothèque vérifiés": " · {0} file della libreria controllati",
"🔍 Aperçu": "🔍 Anteprima",
"Lancer le ménage": "Avvia la pulizia",
"Supprimer maintenant {0} élément(s), environ {1} ? Ils ne reviendront pas tout seuls (exclus des listes automatiques, plus surveillés).": "Eliminare {0} elemento/i ora, circa {1}? Non torneranno da soli (esclusi dagli elenchi automatici, non più seguiti).",
"Lancer le ménage maintenant, avec les règles ci-dessous ? Ce qui est supprimé ne reviendra pas tout seul. (Conseil : « Aperçu » d'abord.)": "Avviare la pulizia ora, con le regole qui sotto? Ciò che viene eliminato non tornerà da solo. (Consiglio: prima «Anteprima».)",
"📥 Faire entrer sa collection": "📥 Portare dentro la sua collezione",
"Des films ou des séries sur un vieux disque ou un ordinateur ? Copiez-les dans le dossier réseau « Arrivages » (\\\\{0}\\Arrivages sous Windows, smb://{1}/Arrivages sur Mac, compte admin) : les films dans « Films », les séries dans « Series ». Puis « Analyser » : le navire reconnaît chaque titre, vous vérifiez, il range.": "Film o serie su un vecchio disco o un computer? Copiarli nella cartella di rete «Arrivages» (\\\\{0}\\Arrivages su Windows, smb://{0}/Arrivages su un Mac, account admin): i film in «Films», le serie in «Series». Poi «Analizza»: la nave riconosce ogni titolo, lei controlla, la nave li sistema.",
"🔍 Analyser": "🔍 Analizza",
" — déjà dans la bibliothèque": " — già nella libreria",
"— Le laisser dans « Arrivages » —": "— Lasciare in «Arrivages» —",
" · {0} épisode(s)": " · {0} episodio/i",
"Le nom du fichier ne suffit pas pour être sûr : vérifiez que c'est le bon titre.": "Il nome del file non basta per esserne sicuri: controllare che sia il titolo giusto.",
"à vérifier": "da controllare",
"Pas reconnu : renommer le fichier « Titre (année) », puis relancer l'analyse.": "Non riconosciuto: rinominare il file «Titolo (anno)», poi analizzare di nuovo.",
"{0} titre(s) trouvé(s), {1}. Le premier choix est le plus probable ; changez-le si besoin.": "{0} titolo/i trovato/i, {1}. La prima scelta è la più probabile; cambiarla se serve.",
"📥 Faire entrer {0} titre{1}": "📥 Portare dentro {0} titolo/i",
"Le dossier « Arrivages » n'existe pas encore : il apparaît au prochain « Appliquer ».": "La cartella «Arrivages» non esiste ancora: comparirà al prossimo «Applica».",
"Rien trouvé dans « Arrivages » ({0}).": "Niente trovato in «Arrivages» ({0}).",
"{0} titre(s) resté(s) dans « Arrivages »": "{0} titolo/i rimasto/i in «Arrivages»",
"films suivis": "film seguiti",
"Paramètres → Général → Clé API": "Settings → General → API Key",
"séries suivies": "serie seguite",
"artistes suivis": "artisti seguiti",
"comptes et ce que chacun a vu": "account e ciò che ognuno ha guardato",
"Tableau de bord → Clés API → ＋": "Dashboard → API Keys → ＋",
"clé refusée": "chiave rifiutata",
"injoignable (adresse, port, machine éteinte ?)": "irraggiungibile (indirizzo, porta, macchina spenta?)",
"{0} compte(s)": "{0} account",
"{0} titre(s)": "{0} titolo/i",
"reprise interrompue": "recupero interrotto",
"{0} compte(s) retrouvé(s), {1} « vu » reposé(s)": "{0} account abbinato/i, {1} «visto» ripristinati",
", {0} en attente de leur fichier": ", {0} in attesa del loro file",
" · à créer dans l'Équipage : {0}": " · da creare nell'Equipaggio: {0}",
"{0} ajouté(s), {1} déjà là": "{0} aggiunto/i, {1} già presenti",
", {0} raté(s)": ", {0} non riuscito/i",
"Adresse de l'ancien {0}": "Indirizzo del vecchio {0}",
"Clé API": "Chiave API",
"Clé API de l'ancien {0} ({1})": "Chiave API del vecchio {0} ({1})",
"Remplir l'adresse et la clé d'au moins une appli.": "Compilare indirizzo e chiave di almeno un'app.",
"🧳 Reprendre une installation existante": "🧳 Riprendere un'installazione esistente",
"Radarr, Sonarr, Lidarr ou Jellyfin tournaient déjà sur une autre machine ? Donnez leur adresse et leur clé API (l'endroit où la trouver est indiqué sous chaque ligne) : le navire reprend les films, séries et artistes suivis, rapproche les comptes Jellyfin par leur nom et remet « vu » ce que chacun avait vu. Rien n'est effacé ni changé sur l'ancienne machine. Les fichiers eux-mêmes passent par le dossier « Arrivages », juste au-dessus.": "Radarr, Sonarr, Lidarr o Jellyfin giravano già su un'altra macchina? Indichi il loro indirizzo e la loro chiave API (dove trovarla è indicato sotto ogni riga): la nave riprende i film, le serie e gli artisti seguiti, abbina gli account Jellyfin per nome e segna come «visto» ciò che ognuno aveva guardato. Sulla vecchia macchina non si cancella né si cambia nulla. I file stessi arrivano dalla cartella «Arrivages», appena sopra.",
"Aller chercher tout de suite les titres suivis qui manquent (ils se téléchargent : attention à la place sur le disque)": "Recuperare subito i titoli seguiti mancanti (vengono scaricati: attenzione allo spazio su disco)",
"🔌 Tester": "🔌 Prova",
"Reprendre maintenant les listes et ce qui a été vu ? Rien n'est changé sur l'ancienne machine.": "Riprendere ora gli elenchi e ciò che è stato guardato? Sulla vecchia macchina non cambia nulla.",
"🧳 Reprendre": "🧳 Riprendi",
"refusé par {0} (une copie aussi bonne est peut-être déjà là)": "rifiutato da {0} (forse c'è già una copia altrettanto buona)",
"plus dans Arrivages": "non più in Arrivages",
"aucun épisode reconnu": "nessun episodio riconosciuto",
"fichier refusé": "file rifiutato",
"import interrompu": "importazione interrotta",
"fiche introuvable": "scheda non trovata",
"Faire entrer {0} titre(s) dans la bibliothèque ? Les fichiers quittent « Arrivages », sont renommés proprement et protégés du ménage automatique. Rien n'est téléchargé.": "Portare {0} titolo/i nella libreria? I file lasciano «Arrivages», ricevono nomi ordinati e sono protetti dalla pulizia automatica. Non si scarica nulla.",
"30 minutes": "30 minuti",
"1 jour": "1 giorno",
"2 semaines": "2 settimane",
"pour toujours": "per sempre",
"Éjecter le disque « {0} » ? Ses films et sa musique disparaissent des applis jusqu'à ce qu'il soit rebranché (rien n'est effacé).": "Espellere il disco «{0}»? I suoi film e la sua musica spariscono dalle app finché non viene ricollegato (nulla viene cancellato).",
"Éjection de « {0} » en cours…": "Espulsione di «{0}» in corso…",
"Adresse du serveur : la nouvelle répond dès la fin du script, l'actuelle jusqu'au prochain redémarrage. Si l'annuaire (DNS) de la box ou d'appareils est réglé sur l'adresse actuelle, le changer ensuite.": "Indirizzo del server: il nuovo risponde appena lo script finisce, quello attuale fino al prossimo riavvio. Se la rubrica (DNS) del router o dei dispositivi punta all'indirizzo attuale, cambiarla dopo.",
"Appliquer {0} modifications ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "Applicare {0} modifiche? La nave si aggiornerà (qualche minuto; i servizi si riavviano solo se la modifica li riguarda).",
"Appliquer 1 modification ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "Applicare 1 modifica? La nave si aggiornerà (qualche minuto; i servizi si riavviano solo se la modifica li riguarda).",
"Remplir d'abord le chemin du dossier.": "Prima compilare il percorso della cartella.",
"Chemin à corriger d'abord.": "Prima correggere il percorso.",
"⏳ Recherche en cours…": "⏳ Ricerca in corso…",
"🔎 Chercher les partages du réseau": "🔎 Cercare le condivisioni di rete",
"une dizaine de secondes": "una decina di secondi",
"{0} trouvé(s), {1}": "{0} trovato/i, {1}",
"Trouve les dossiers partagés de la maison : NAS, box (Freebox…), ordinateurs.": "Trova le cartelle condivise in casa: NAS, router, computer.",
"Aucun partage trouvé sur le réseau local.": "Nessuna condivisione trovata nella rete locale.",
"Pas de réseau local (serveur loué ?) : rien à chercher.": "Nessuna rete locale (server a noleggio?): niente da cercare.",
"Utiliser pour": "Usare per",
"Utiliser pour…": "Usare per…",
"ouvert à ": "aperto a ",
"chemin à compléter": "percorso da completare",
"⏳ Essai en cours (jusqu'à une minute)…": "⏳ Prova in corso (fino a un minuto)…",
"✅ Accès vérifié": "✅ Accesso verificato",
"❌ Accès impossible": "❌ Nessun accesso",
"Appliquer": "Applica",
"Appliquer ou annuler les modifications en attente, puis changer de langue.": "Applicare o annullare le modifiche in sospeso, poi cambiare lingua.",
"Aucune modification en attente": "Nessuna modifica in sospeso",
"Bilan en cours…": "Controllo in corso…",
"Caractères non permis.": "Caratteri non consentiti.",
"Changer une option ci-dessus, puis « Appliquer ».": "Cambiare un'opzione qui sopra, poi «Applica».",
"Changé sur cette page": "Cambiato in questa pagina",
"Chargement…": "Caricamento…",
"Demande envoyée : vérification puis relance du script…": "Richiesta inviata: verifica, poi nuovo avvio dello script…",
"Dernière mise à jour,": "Ultimo aggiornamento,",
"Disque USB": "Disco USB",
"Disque interne": "Disco interno",
"Disque du serveur seul. Pour plus de place : rubrique « Plus de place ».": "Solo il disco del server. Per più spazio: sezione «Più spazio».",
"Entre": "Tra",
"et": "e",
"Format attendu : début-fin en heures, ex. 18-24.": "Formato atteso: inizio-fine in ore, es. 18-24.",
"Mise à jour en cours…": "Aggiornamento in corso…",
"La page se reconnecte toute seule.": "La pagina si ricollega da sola.",
"Le bilan se refait chaque matin. Les mises à jour passent le dimanche à 4 h. En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "Il controllo si rifà ogni mattina. Gli aggiornamenti arrivano la domenica alle 4. Da riga di comando: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"Le script se relance pour les appliquer.": "Lo script riparte per applicarle.",
"Le serveur tourne sans écran ni clavier : l'éteindre d'ici avant de le débrancher, de le déplacer ou de partir longtemps. Pour le rallumer : un appui sur le bouton marche du PC, tout redémarre seul en 3 minutes environ.": "Il server gira senza schermo né tastiera: spegnerlo da qui prima di staccarlo, spostarlo o partire a lungo. Per riaccenderlo: premere il pulsante di accensione del PC, tutto riparte da solo in circa 3 minuti.",
"Les réglages avancés sont choisis automatiquement.": "Le impostazioni avanzate vengono scelte automaticamente.",
"détails réglés tout seuls, rappelés en gris. Mode Expert pour les changer.": "dettagli impostati da soli, ricordati in grigio. Modalità Esperto per cambiarli.",
"Réglé tout seul :": "Impostato da solo:",
"réglage avancé": "impostazione avanzata",
"réglages avancés": "impostazioni avanzate",
"Réglés tout seuls en mode Automatique. Mode Expert pour les changer.": "Impostati da soli in modalità Automatica. Modalità Esperto per cambiarli.",
"aucun": "nessuno",
"NAS d'appoint": "NAS aggiuntivo",
"Non envoyé : ": "Non inviato: ",
"Changer ce qu'on veut, puis « Appliquer » : le navire se met à jour tout seul en quelques minutes. Dans le doute, ne rien toucher : tout marche déjà.": "Cambiare ciò che si vuole, poi «Applica»: la nave si aggiorna da sola in qualche minuto. Nel dubbio, non toccare nulla: funziona già tutto.",
"Page indisponible : ": "Pagina non disponibile: ",
"Redémarrer le serveur ? Tout est coupé environ 3 minutes, puis revient seul.": "Riavviare il server? Tutto si interrompe per circa 3 minuti, poi torna da solo.",
"Revenir à la valeur par défaut (celle écrite dans le script)": "Tornare al valore predefinito (quello scritto nello script)",
"Réessayer": "Riprova",
"Réglage avancé : masqué en mode Automatique": "Impostazione avanzata: nascosta in modalità Automatica",
"Réglages du navire": "Impostazioni della nave",
"Réservé aux administrateurs.": "Riservato agli amministratori.",
"Tous les réglages sont visibles ; les réglages avancés sont marqués « avancé ».": "Tutte le impostazioni sono visibili; quelle avanzate sono segnate «avanzata».",
"Valeur imposée au dernier lancement du script (ligne de commande) : elle l'emporte sur cette page": "Valore imposto all'ultimo avvio dello script (riga di comando): prevale su questa pagina",
"a été personnalisé à la main :": "è stato personalizzato a mano:",
"ont été personnalisés à la main :": "sono stati personalizzati a mano:",
"annuler": "annulla",
"avancé": "avanzata",
"bilan du": "controllo del",
"démarrage…": "avvio…",
"imposé au lancement": "imposto all'avvio",
"lecture seule": "sola lettura",
"modification en attente": "modifica in sospeso",
"modifications en attente": "modifiche in sospeso",
"modifié ici": "cambiato qui",
"modifiée": "cambiata",
"modifiées": "cambiate",
"point en ordre": "punto in ordine",
"points en ordre": "punti in ordine",
"remettre par défaut": "ripristinare il predefinito",
"retour à la valeur par défaut": "ritorno al valore predefinito",
"réglage avancé personnalisé": "impostazione avanzata personalizzata",
"réglages avancés personnalisés": "impostazioni avanzate personalizzate",
"tout remettre en automatique": "rimettere tutto in automatico",
"« Appliquer » lance la mise à jour du navire (quelques minutes).": "«Applica» avvia l'aggiornamento della nave (qualche minuto).",
"Étape": "Passo",
"Éteindre le serveur ? Films, musique, livres et pages d'administration seront coupés pour toute la maison.\n\nPour le rallumer : appuyer sur le bouton marche du PC.": "Spegnere il server? Film, musica, libri e pagine di amministrazione saranno spenti per tutta la casa.\n\nPer riaccenderlo: premere il pulsante di accensione del PC.",
"à corriger": "da correggere",
"•••••• (inchangé)": "•••••• (invariata)",
"← Accueil": "← Home",
"⏏️ Éjecter": "⏏️ Espelli",
"⏳ Application en cours": "⏳ Applicazione in corso",
"⏳ En attente": "⏳ In attesa",
"⏳ Le serveur redémarre des services": "⏳ Il server riavvia dei servizi",
"En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "Da riga di comando: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"⚠️ Erreur d'affichage de la page": "⚠️ Errore di visualizzazione della pagina",
" — recharger la page ; si elle revient, la signaler (ArrMada, GitHub).": " — ricaricare la pagina; se ricompare, segnalarlo (ArrMada, GitHub).",
"⏳ Mise à jour en cours : ": "⏳ Aggiornamento in corso: ",
"🔌 Demande d'extinction envoyée…": "🔌 Richiesta di spegnimento inviata…",
"🔌 Serveur": "🔌 Server",
"🔌 Éteindre": "🔌 Spegni",
"⚠️ Rien n'a été appliqué": "⚠️ Non è stato applicato nulla",
"⚠️ Toujours « Éjecter » un disque USB avant de le débrancher, et ne jamais toucher à son dossier ArrMada depuis un autre ordinateur : les applis perdraient la trace des films.": "⚠️ «Espelli» sempre un disco USB prima di staccarlo, e non toccare mai la sua cartella ArrMada da un altro computer: le app perderebbero traccia dei film.",
"✅ Réglages appliqués": "✅ Impostazioni applicate",
"✨ Automatique": "✨ Automatica",
"🛠️ Expert": "🛠️ Esperto",
"❌ Échec": "❌ Non riuscito",
"🔄 Demande de redémarrage envoyée…": "🔄 Richiesta di riavvio inviata…",
"🔄 Mode dernière version automatique, pour toutes les applis.": "🔄 Ultima versione automatica, per tutte le app.",
"🔄 Redémarrer": "🔄 Riavvia",
"🩺 Refaire le bilan": "🩺 Rifare il controllo",
"disque du serveur d'abord": "prima il disco del server",
"disques ajoutés d'abord": "prima i dischi aggiunti",
"NAS d'abord": "prima il NAS",
"le disque le plus libre d'abord": "prima il disco più libero",
"tout sur le NAS": "tutto sul NAS",
"✅ branché": "✅ collegato",
"⚪ débranché": "⚪ scollegato",
"⏏️ éjecté : peut être débranché": "⏏️ espulso: si può staccare",
"❌ injoignable (NAS éteint, adresse ou réseau)": "❌ irraggiungibile (NAS spento, indirizzo o rete)",
"⛔ écriture refusée : le compte du NAS n'a pas le droit d'écrire dans ce dossier": "⛔ scrittura rifiutata: l'account del NAS non può scrivere in questa cartella",
"⛔ pas un dossier dédié : il contient autre chose que des médias d'ArrMada (indiquer un dossier vide)": "⛔ non è una cartella dedicata: contiene altro oltre ai media di ArrMada (indicare una cartella vuota)",
"Applis": "App",
"Tâches de fond": "Attività in background",
"Adresse du serveur": "Indirizzo del server",
"Page d'accueil": "Pagina iniziale",
"Santé des disques": "Salute dei dischi",
"Système": "Sistema",
"Heure": "Ora",
"Mémoire": "Memoria",
"Alertes": "Avvisi",
"Les applis": "Le app",
"Internet et VPN": "Internet e VPN",
"Les disques": "I dischi",
"Le serveur": "Il server",
"Mémoire (RAM)": "Memoria (RAM)",
"Adresse IP": "Indirizzo IP",
"français": "francese",
"allemand": "tedesco",
"espagnol": "spagnolo",
"italien": "italiano",
"portugais du Brésil": "portoghese brasiliano",
"anglais": "inglese",
"action inconnue": "azione sconosciuta",
"adresse ou clé de {0} non valable": "indirizzo o chiave di {0} non valido",
"appli inconnue": "app sconosciuta",
"applis manquantes": "app mancanti",
"aucun titre choisi": "nessun titolo scelto",
"aucune appli en mode dégradé à ce nom": "nessuna app in modalità degradata con questo nome",
"aucune appli remplie": "nessuna app compilata",
"avertissement ou durée non permis": "avviso o durata non consentiti",
"choix manquants": "scelte mancanti",
"choix non permis": "scelta non consentita",
"demande invalide": "richiesta non valida",
"disque inconnu ou non éjectable": "disco sconosciuto o non espellibile",
"durée non permise": "durata non consentita",
"export introuvable : le refaire": "esportazione non trovata: rifarla",
"identifiant invalide": "identificativo non valido",
"image invalide": "immagine non valida",
"introuvable": "non trovato",
"pas de réparation automatique pour ce code": "nessuna riparazione automatica per questo codice",
"refusé": "rifiutato",
"rien à faire": "niente da fare",
"une mise à jour d'ArrMada est en cours": "è in corso un aggiornamento di ArrMada",
"une recherche ou un essai est déjà en cours": "è già in corso una ricerca o una prova",
"valeur non permise": "valore non consentito",
"version non installable": "versione non installabile",
"Clé API : ": "Chiave API: ",
"Films et séries jusqu'à « {0} ».": "Film e serie fino a «{0}».",
"Jusqu'à « {0} », films non classés bloqués ; pas de mot de passe dans Jellyfin, plus simple sur la télé.": "Fino a «{0}», film non classificati bloccati; nessuna password in Jellyfin, più semplice sulla TV.",
"Seulement « {0} » ; films non classés bloqués, pas de mot de passe dans Jellyfin.": "Solo «{0}»; film non classificati bloccati, nessuna password in Jellyfin.",
"moins de {0} ans": "meno di {0} anni",
"{0} à {1} ans": "da {0} a {1} anni",
"{0} ans et plus": "{0} anni e più",
"Le bon palier se choisit tout seul, et change tout seul aux anniversaires ({0} ans ; {1}). Vide : choisir le palier ci-dessous.": "Il livello giusto si sceglie da solo e cambia da solo ai compleanni ({0} anni; {1}). Vuoto: scegliere il livello qui sotto.",
"{0} ans": "{0} anni",
"Sur c411.org, page Intégrations API : créer une clé en cochant « Torznab/RSS » et « Profil (lecture) », puis la mettre dans le réglage « C411 : clé API » (rubrique Téléchargements) et « Appliquer ».": "Su c411.org, pagina Integrazioni API: creare una chiave spuntando «Torznab/RSS» e «Profil (lecture)», poi metterla nell'impostazione «C411: chiave API» (sezione Download) e «Applica».",
"🔑 Votre clé C411 n'a pas le droit « Profil (lecture) » : le vrai ratio du compte et ses Zen ne peuvent pas être lus.": "🔑 La sua chiave C411 non ha il permesso «Profil (lecture)»: il vero ratio dell'account e i suoi Zen non si possono leggere.",
"🔑 C411 refuse la clé API (supprimée sur le site, ou mal recopiée).": "🔑 C411 rifiuta la chiave API (eliminata sul sito, o copiata male).",
" (solde insuffisant)": " (saldo insufficiente)",
"⛔ C411 bloque le téléchargement{0}.": "⛔ C411 blocca il download{0}.",
"Ses téléchargements sont en pause et ses recherches automatiques coupées ; le partage continue et rétablit le compte. Sur le site, les Zen s'échangent aussi contre du crédit (1 Zen = 1 Go).": "I suoi download sono in pausa e le sue ricerche automatiche sospese; la condivisione continua e rimette in sesto l'account. Sul sito, gli Zen si scambiano anche con credito (1 Zen = 1 GB).",
"{0} Zen à dépenser": "{0} Zen da spendere",
" ({0} gagnés en tout)": " ({0} guadagnati in tutto)",
"téléchargement bloqué": "download bloccato",
"téléchargement permis": "download permesso",
"téléchargements gratuits en cours sur le site": "download gratuiti in corso sul sito",
" ; C411 ne répond pas depuis {0}": "; C411 non risponde da {0}",
"🇫🇷 Compte C411 : ": "🇫🇷 Account C411: ",
"⚠️ {0} : ratio du compte {1} (lu sur le site {2}), sous le minimum du site ({3}).": "⚠️ {0}: ratio dell'account {1} (letto sul sito {2}), sotto il minimo del sito ({3}).",
"{0} (lu sur le site {1}) ": "{0} (letto sul sito {1}) ",
" (lu {0}": " (letto {0}",
"ratio du compte {0} ({1} envoyés, {2} reçus, crédit compris)": "ratio dell'account {0} ({1} inviati, {2} ricevuti, credito incluso)",
" (dernière lecture réussie {0}": " (ultima lettura riuscita {0}",
"🎁 Torrents gratuits gardés : {0}, {1} pris sur {2}": "🎁 Torrent gratuiti conservati: {0}, {1} occupati su {2}",
"{0} peuvent partir ({1})": "{0} possono uscire ({1})",
"aucun ne peut partir : partage minimum en cours": "nessuno può uscire: condivisione minima in corso",
"Supprimer maintenant {0} torrents gratuits et leurs fichiers ({1}) ? Leur partage minimum est fait.": "Eliminare ora {0} torrent gratuiti e i loro file ({1})? La condivisione minima è completata.",
"🧹 Nettoyer maintenant": "🧹 Pulisci ora",
"≈ {0}, place pleine en {1} jours": "≈ {0}, spazio pieno in {1} giorni",
"📦 Place à prévoir selon la durée de garde": "📦 Spazio necessario in base alla durata di conservazione",
"Durée de garde": "Conservazione",
"Place (estimation)": "Spazio (stima)",
"Ensuite": "Poi",
"Règle commune du palier": "Regola comune del livello",
"Au moins 3 mois": "Almeno 3 mesi",
"Au moins 6 mois": "Almeno 6 mesi",
"Au moins 1 an": "Almeno 1 anno",
"retirés après leur partage": "rimossi dopo la condivisione",
"Jusqu'à la place pleine": "Fino a spazio pieno",
"les plus inactifs cèdent la place aux nouveaux": "i più inattivi lasciano posto ai nuovi",
"Toujours (nettoyage à la main)": "Sempre (pulizia a mano)",
"place pleine : plus aucun ajout": "spazio pieno: nessuna nuova aggiunta",
"🧹 Tout nettoyer": "🧹 Pulisci tutto",
"Catégorie « {0} » : supprimer maintenant {1} torrents gratuits et leurs fichiers ({2}) ? Leur partage minimum est fait.": "Categoria «{0}»: eliminare ora {1} torrent gratuiti e i loro file ({2})? La condivisione minima è completata.",
"🧹 Nettoyer": "🧹 Pulisci",
"Catégorie": "Categoria",
"Torrents": "Torrent",
"Place prise": "Spazio occupato",
"Peut partir": "Può uscire",
"🎧 Livres audio et podcasts": "🎧 Audiolibri e podcast",
"📚 Livres et BD": "📚 Libri e fumetti",
"📰 Presse": "📰 Stampa",
"🎮 Jeux vidéo": "🎮 Videogiochi",
"💿 Applications": "💿 Applicazioni",
"🎓 Formation": "🎓 Formazione",
"🎤 Clips, concerts et spectacles": "🎤 Clip, concerti e spettacoli",
"⚽ Sport": "⚽ Sport",
"📡 Émissions TV": "📡 Programmi TV",
"🔞 Adulte": "🔞 Adulti",
"📦 Autre": "📦 Altro",
"🎉 Tout C411 est gratuit en ce moment.": "🎉 Tutto C411 è gratuito in questo momento.",
"Mode « catégories variées » activé : les torrents du jour viennent des catégories que vous ne regardez pas.": "Modalità «categorie varie» attiva: i torrent del giorno vengono dalle categorie che Lei non guarda.",
"Rien n'est compté comme reçu, tout l'envoi compte : le bon moment pour prendre aussi jeux, applications, presse ou sport, et varier le compte.": "Nulla conta come ricevuto e tutto l'invio conta: il momento giusto per prendere anche giochi, applicazioni, stampa o sport, e variare l'account.",
"Désactiver": "Disattiva",
" Puis « Appliquer » en bas de la page.": " Poi «Applica» in fondo alla pagina.",
"Choisir ceux qui entrent dans la bibliothèque (Jellyfin). Aucune place en plus, et le partage continue.": "Scegliere quali entrano nella libreria (Jellyfin). Nessuno spazio in più, e la condivisione continua.",
"📥 Vers Jellyfin": "📥 In Jellyfin",
"— Ne pas le prendre —": "— Non prenderlo —",
"Torrent gratuit terminé : il entre sans prendre de place en plus, et reste en partage.": "Torrent gratuito completato: entra senza occupare altro spazio e resta in condivisione.",
"🎁 gratuit": "🎁 gratuito",
"🎄 {0} : calendrier de l'Avent": "🎄 {0}: calendario dell'Avvento",
"Un cadeau par jour à ouvrir sur le site (Profile > Gifts) ; un jour manqué est perdu.": "Un regalo al giorno da aprire sul sito (Profile > Gifts); un giorno saltato è perso.",
"Pensez à ouvrir la case du jour sur le site.": "Ricordarsi di aprire la casella di oggi sul sito.",
"Ouvrir le site ↗": "Aprire il sito ↗",
"C'est fait pour aujourd'hui": "Fatto per oggi",
"Plus cette année": "Non più quest'anno",
" (hors sites où vous êtes déjà)": " (esclusi i siti in cui è già iscritto)",
", {0} où vous êtes déjà": ", {0} in cui è già iscritto",
"déjà inscrit": "già iscritto",
"🔑 TorrentLeech refuse l'identifiant ou le mot de passe.": "🔑 TorrentLeech rifiuta il nome utente o la password.",
"À corriger dans « Trackers privés » ; prochain essai dans 24 heures sinon.": "Da correggere in «Tracker privati»; altrimenti prossimo tentativo tra 24 ore.",
"🔑 TorrentLeech demande la double authentification.": "🔑 TorrentLeech chiede l'autenticazione a due fattori.",
"Copier le jeton « Alt 2FA Token » de votre profil sur le site dans « Trackers privés ».": "Copiare l'«Alt 2FA Token» del proprio profilo sul sito in «Tracker privati».",
"🔎 La page de profil de TorrentLeech a changé : compte illisible.": "🔎 La pagina del profilo di TorrentLeech è cambiata: account illeggibile.",
"Les téléchargements ne sont pas touchés ; une mise à jour d'ArrMada réglera la lecture.": "I download non sono toccati; un aggiornamento di ArrMada sistemerà la lettura.",
"⚠️ TorrentLeech : {0} « hit and run » sur le compte.": "⚠️ TorrentLeech: {0} «hit and run» sull'account.",
"Des torrents retirés trop tôt : les remettre en partage (liste sur le site : Profile > H&R).": "Torrent rimossi troppo presto: rimetterli in condivisione (elenco sul sito: Profile > H&R).",
"rien reçu pour l'instant, ratio infini ({0} envoyés)": "ancora nulla ricevuto, ratio infinito ({0} inviati)",
"{0} points TL": "{0} punti TL",
"aucun « hit and run »": "nessun «hit and run»",
"classe {0}": "classe {0}",
"🎁 cadeau du jour pris ({0})": "🎁 regalo di oggi ritirato ({0})",
" ; TorrentLeech ne répond pas depuis {0}": "; TorrentLeech non risponde da {0}",
"🌍 Compte TorrentLeech : ": "🌍 Account TorrentLeech: ",
"Communauté russe": "Comunità russa",
"Communauté française": "Comunità francese",
"Communauté allemande": "Comunità tedesca",
"Communauté espagnole": "Comunità spagnola",
"Communauté italienne": "Comunità italiana",
"Communauté brésilienne": "Comunità brasiliana",
"International · livres": "Internazionale · libri",
"International · musique": "Internazionale · musica",
"International": "Internazionale",
"Vos comptes": "I propri account",
"Autres sites : toucher une carte pour ajouter son compte": "Altri siti: toccare una scheda per aggiungere il proprio account",
"⚠️ il manque : {0}": "⚠️ manca: {0}",
"✏️ à appliquer": "✏️ da applicare",
"✅ compte renseigné": "✅ account inserito",
"🩺 Santé": "🩺 Salute",
"🗄️ Stockage": "🗄️ Archiviazione",
"⚙️ Réglages": "⚙️ Impostazioni",
"Bilan": "Controllo",
"état, mises à jour, sauvegarde": "stato, aggiornamenti, backup",
"Serveur": "Server",
"redémarrer, éteindre": "riavviare, spegnere",
"Place": "Spazio",
"ce qui est pris, ce qui reste": "quello occupato, quello libero",
"Rubriques": "Sezioni",
"Une nouvelle version attend votre accord : un changement important a été repéré, l'appli reste donc comme elle est. « Installer » s'occupe de tout ; si la nouvelle version ne démarre pas, l'ancienne revient toute seule.": "Una nuova versione attende il suo consenso: è stato rilevato un cambiamento importante, quindi l'app resta com'è. «Installa» fa tutto; se la nuova versione non parte, la vecchia torna da sola.",
"{0} : nouvelle version {1}": "{0}: nuova versione {1}",
"{0} : nouvelle version disponible": "{0}: nuova versione disponibile",
"Installée : {0}": "Installata: {0}",
"⬆️ Installer": "⬆️ Installa",
"sa façon de démarrer a changé": "è cambiato il suo modo di avviarsi",
"ses ports réseau ont changé": "sono cambiate le sue porte di rete",
"ses dossiers de données ont changé": "sono cambiate le sue cartelle dei dati",
"son compte utilisateur a changé": "è cambiato il suo account utente",
"c'est une version majeure, avec souvent des réglages qui changent": "è una versione principale, spesso con impostazioni che cambiano",
"ses notes de version annoncent un changement à surveiller": "le sue note di versione annunciano un cambiamento da tenere d'occhio",
"la nouvelle version ne démarrait pas : l'ancienne est revenue, avec ses réglages": "la nuova versione non partiva: è tornata la vecchia, con le sue impostazioni",
"Installer la nouvelle version de {0} ?\n\nElle attendait votre accord : {1}.\n\nL'appli redémarre pendant 1 à 2 minutes. Si elle ne repart pas, l'ancienne version revient toute seule, avec ses réglages.": "Installare la nuova versione di {0}?\n\nAttendeva il suo consenso: {1}.\n\nL'app si riavvia per 1-2 minuti. Se non riparte, la vecchia versione torna da sola, con le sue impostazioni.",
"Un bouton est proposé ? Il suffit. Sinon, les passages en gris sont des commandes à lancer dans un terminal, sur le serveur (manuel du capitaine, 6).": "C'è un pulsante? Basta quello. Altrimenti, le parti in grigio sono comandi da eseguire in un terminale, sul server (manuale del capitano, 6).",
"le reste attend votre accord": "il resto attende il suo consenso",
"retour à l'ancienne version pour certaines": "alcune sono tornate alla vecchia versione",
"❌ échec": "❌ errore",
"Mise à jour en attente": "Aggiornamento in attesa",
"🎁 Comparer les quantités de torrents gratuits": "🎁 Confrontare le quantità di torrent gratuiti",
"Palier": "Livello",
"Par jour": "Al giorno",
"Taille de chacun": "Dimensione di ciascuno",
"Place sur vos disques": "Spazio sui suoi dischi",
"Intensif": "Intensivo",
"🚀 C411 est entièrement gratuit : le palier Turbo peut valoir le coup.": "🚀 C411 è interamente gratuito: il livello Turbo può convenire.",
"Il fait sauter les limites et le bridage qui préserve la bande passante aux heures de pointe (réglage « Quantité de torrents gratuits », puis « Appliquer »).": "Toglie i limiti e il freno che tiene libera la banda nelle ore di punta (impostazione «Quantità di torrent gratuiti», poi «Applica»).",
"⚠️ Freeleech terminé, Turbo encore actif : la bande passante n'est plus préservée aux heures de pointe.": "⚠️ Freeleech finito, Turbo ancora attivo: la banda non è più tenuta libera nelle ore di punta.",
"qBittorrent : reçus, envoyés, personnes servies": "qBittorrent: in arrivo, in invio, persone servite",
"pendant un freeleech": "durante un freeleech",
"Maximum": "Massimo",
"8 à 16 To": "da 8 a 16 TB",
"16 à 32 To": "da 16 a 32 TB",
"32 To et plus": "32 TB e oltre",
"{0} Go au plus": "al massimo {0} GB",
"🔊 Langue des films et des séries": "🔊 Lingua dei film e delle serie",
"{0} (langue du navire)": "{0} (lingua della nave)",
"Version originale : la langue du tournage": "Versione originale: la lingua delle riprese",
"La bande son lancée d'office. Si le film ne l'a pas, il joue celle qu'il a. L'autre reste à portée de main pendant la lecture (menu Audio).": "La traccia audio che parte da sola. Se il film non ce l'ha, parte quella che ha. L'altra resta a portata di mano durante la visione (menu Audio).",
"💬 Sous-titres": "💬 Sottotitoli",
"Seulement si besoin (conseillé)": "Solo se serve (consigliato)",
"Affichés quand on entend une autre langue que celle des sous-titres.": "Appaiono quando si sente una lingua diversa da quella dei sottotitoli.",
"🦻 Toujours affichés": "🦻 Sempre visibili",
"Pour un membre sourd ou malentendant, ou pour apprendre une langue.": "Per un membro sordo o con problemi di udito, o per imparare una lingua.",
"Jamais": "Mai",
"Le bouton CC permet de les afficher au cas par cas.": "Il pulsante CC permette di mostrarli caso per caso.",
"Langue des sous-titres": "Lingua dei sottotitoli",
"⚠️ Le réglage « Films et séries avec deux bandes son » (rubrique Films et séries) est coupé : beaucoup de films n'auront que la langue du navire.": "⚠️ L'impostazione «Film e serie con due tracce audio» (sezione Film e serie TV) è disattivata: molti film avranno solo la lingua della nave.",
"Les prochains films et épisodes sont pris de préférence avec deux bandes son (langue du navire et version originale). Ceux déjà là gardent les leurs.": "I prossimi film ed episodi vengono presi di preferenza con due tracce audio (lingua della nave e versione originale). Quelli già presenti mantengono le loro.",
"Langues": "Lingue",
"version originale": "versione originale",
"sans sous-titres": "senza sottotitoli",
"sous-titres toujours affichés ({0})": "sottotitoli sempre visibili ({0})",
"sous-titres si besoin ({0})": "sottotitoli se serve ({0})",
"Ratio de chaque tracker": "Ratio di ogni tracker",
"Autres sources": "Altre fonti",
"sans effet sur vos trackers": "senza effetto sui suoi tracker",
"aucun torrent pour l'instant": "ancora nessun torrent",
"ratio des torrents, visé : {0}": "ratio dei torrent, obiettivo: {0}",
"ratio du compte : {0}": "ratio dell'account: {0}",
"{0} torrent(s) · ⬆️ {1} · ⬇️ {2}": "{0} torrent(s) · ⬆️ {1} · ⬇️ {2}"
},
"msg": [
"tutte e $1 in funzione",
"nessun errore",
"nessuna in errore",
"attivo",
"risponde",
"buona",
"in orario",
"sincronizzata",
"$1 % usato",
"$1 liberi",
"aggiornato",
"ultimo riavvio automatico il",
"avviso ignorato fino al",
"nessuna",
" alle $1:$2",
" alle $1"
],
"schema": {
"groupes": {
"Famille": {
"groupe": "Famiglia",
"resume": "account, interfaccia, pagina di accesso, meteo, cartelle condivise"
},
"Films et séries": {
"groupe": "Film e serie TV",
"resume": "qualità, versioni doppiate, film di successo"
},
"Musique": {
"groupe": "Musica",
"resume": "artisti seguiti, qualità, scoperte"
},
"Livres": {
"groupe": "Libri",
"resume": "autori seguiti"
},
"Sous-titres": {
"groupe": "Sottotitoli",
"resume": "modalità per persone sorde o con problemi di udito"
},
"Alertes": {
"groupe": "Avvisi",
"resume": "avvisare i telefoni quando qualcosa va storto, password dimenticata"
},
"Entretien": {
"groupe": "Manutenzione",
"resume": "aggiornamenti, riavvio notturno, backup, test",
"note": "Le azioni su richiesta (backup ora, test completi, cambio di server VPN) sono appena sopra; la pulizia dei dischi, nella scheda Archiviazione."
},
"Quotas du disque": {
"groupe": "Quote del disco",
"resume": "spazio per ogni tipo di media",
"note": "Lo spazio occupato da ogni tipo è mostrato appena sotto, aggiornato ogni 2 ore."
},
"Ménage du disque": {
"groupe": "Pulizia dei dischi",
"resume": "fare spazio: anteprima, regole, pulizia a mano"
},
"Plus de place": {
"groupe": "Più spazio",
"resume": "altri dischi, interni o USB",
"note": "Spazio in più per i nuovi download, oltre a quello del server. La cartella extra su un NAS si imposta nella sezione NAS, appena sotto."
},
"NAS": {
"groupe": "NAS",
"resume": "collezione già sul NAS, cartella extra",
"note": "Collezione: i film, le serie e la musica già salvati sul NAS compaiono nelle app, senza mai essere cambiati o cancellati lì. Cartella extra: una cartella a parte dove possono andare anche i nuovi download, per avere più spazio."
},
"VPN des téléchargements": {
"groupe": "VPN dei download",
"resume": "fornitore e credenziali",
"note": "I download escono da questa VPN, mai dalla connessione di casa. ⭐ = port forwarding: i torrent condividono molto meglio. Confronto: manuale del capitano, 4.12."
},
"Sites de recherche": {
"groupe": "Siti di ricerca",
"resume": "siti in cui si cercano i download",
"note": "L'elenco dei siti pubblici si aggiorna da solo. Qui: i siti da tenere in ogni caso. Account sui tracker privati: sezione successiva."
},
"Trackers privés": {
"groupe": "Tracker privati",
"resume": "account sui tracker privati: più fonti, qualità migliore",
"note": "Un tracker privato è un sito di torrent su invito, dove si ha un account. Niente di obbligatorio: un account su un tracker? Incolli la sua chiave nel suo campo, viene aggiunto da solo. Le chiavi non vengono più mostrate. ⚠️ Mai comprare o scambiare un invito: vietato ovunque (viene bannata tutta la catena) e spesso una truffa. Ogni torrent resta in seeding almeno 14 giorni, di più se il sito lo richiede, senza spazio in più: dettagli in Condivisione e ratio."
},
"Partage et ratio": {
"groupe": "Condivisione e ratio",
"resume": "condividere sui tracker privati, mantenere un buon ratio",
"note": "Un buon ratio senza barare: tutto ciò che viene contato è stato davvero inviato. ⚠️ Mai falsificare gli upload (RatioMaster e simili): i tracker se ne accorgono incrociando le statistiche di tutti, e bannano."
},
"Connexion Internet": {
"groupe": "Connessione Internet",
"resume": "dare la precedenza alla casa"
},
"Accès à distance": {
"groupe": "Accesso remoto",
"resume": "guardare fuori casa (Tailscale)"
},
"Réseau": {
"groupe": "Rete",
"resume": "il nome della nave, l'indirizzo del server in casa"
},
"Modes": {
"groupe": "Modalità",
"resume": "lingua, download, opere libere, versione completa o leggera"
}
},
"options": {
"FAMILLE_MEMBRES": {
"label": "Profili preparati all'installazione (Jellyfin e Navidrome)",
"aide": "Un nome (senza accenti né spazi) e un'età per persona. Profili creati disattivati, una sola volta; toglierne uno non cancella nulla. Per creare, attivare o cambiare un account: pulsante «👥 Gestire l'equipaggio» in cima a questa sezione."
},
"JELLYFIN_PROFILES": {
"label": "Profili Jellyfin condivisi senza password",
"aide": "Schede cliccabili sulla schermata iniziale di Jellyfin, senza password. Separati da spazi. Vuoto = nessuno."
},
"JELLYFIN_MUSIC": {
"label": "Musica anche in Jellyfin",
"aide": "Di default, la musica ha la sua app (Navidrome)."
},
"LANGUE": {
"label": "Lingua di film, serie e app",
"aide": "La lingua di film, serie, sottotitoli e app, e della selezione iniziale. Ogni lingua ha le sue radio e i suoi canali TV gratuiti (quelli del paese; nessuno noto per il Regno Unito). Autori seguiti e canali YouTube: selezione francese o inglese; le altre lingue ricevono quella inglese. Un cambio vale da adesso in poi: ciò che c'è già resta com'è.",
"choix": {
"fr": "Français: versione francese, radio e canali TV della Francia, autori in francese",
"de": "Deutsch: doppiaggio tedesco (altrimenti originale con sottotitoli), radio e canali TV tedeschi",
"es": "Español: doppiaggio spagnolo (altrimenti originale con sottotitoli), radio e canali TV spagnoli",
"it": "Italiano: doppiaggio italiano (altrimenti originale con sottotitoli), radio e canali TV italiani",
"pt-BR": "Português (Brasil): doppiaggio brasiliano (altrimenti originale con sottotitoli), radio e canali TV brasiliani",
"en": "English: versione inglese o originale, radio, canali TV e autori in inglese"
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
"INTERFACE": {
"label": "Interfaccia della famiglia",
"aide": "Il Ponte: film, serie, musica, richieste e download in un solo posto, sopra le app. Classica: una scheda per app, bisogna sapere quale aprire. Ognuno può passare dall'una all'altra. Non nella versione leggera.",
"choix": {
"unifie": "Unificata: Il Ponte, tutto in un solo posto, al posto della pagina iniziale Homer (consigliato)",
"classique": "Classica: la pagina iniziale Homer, una scheda per applicazione (Il Ponte resta disponibile a parte)",
"sans": "Niente Ponte (nulla installato)"
}
},
"INVITE": {
"label": "Account ospite, senza password (Il Ponte)",
"aide": "Un pulsante «Entra come ospite» nella pagina di accesso: guardare, ascoltare e leggere ciò che c'è già, senza chiedere né cambiare nulla, e non viene ricordato niente. Per gli amici in visita, solo in casa."
},
"PONT_LIVRES": {
"label": "Libri nel Ponte",
"aide": "Il Ponte è la pagina dove la famiglia guarda, ascolta e legge. La scheda Libri del Ponte: leggere nel browser, inviare all'e-reader, chiedere un libro. Disattivata, il Ponte mostra solo film, serie e musica; i libri restano in Calibre-Web."
},
"PONT_MUSIQUE": {
"label": "Musica nel Ponte",
"aide": "La scheda Musica del Ponte: album, artisti, radio e le schede di Navidrome e Lidarr. Disattivata, il Ponte non mostra più la musica; resta in Navidrome."
},
"THEME_CONNEXION": {
"label": "Pagina di accesso: tema",
"aide": "L'aspetto della pagina in cui ognuno scrive nome e password. Nave: l'aspetto originale di ArrMada. Un foglio di stile personale messo a mano in Authentik viene conservato.",
"choix": {
"navire": "Nave: mappa del tesoro (attuale)",
"brume": "Bruma: chiaro, morbido, lanterna dorata",
"lanterne": "Lanterna: scuro, vetro affumicato",
"minuit": "Mezzanotte: scuro, blu notte e viola tenue",
"braise": "Brace: scuro, antracite e arancio brace",
"foret": "Foresta: scuro, verde muschio e menta",
"oled": "OLED: nero profondo, nessun colore",
"epure": "Essenziale: semplice e neutro",
"aurore": "Aurora: scuro, aurora boreale in movimento, vetro smerigliato",
"matrix": "Matrix: lettere verdi che piovono sul nero",
"neige": "Neve: notte d'inverno, neve che cade, vetro smerigliato",
"citrouille": "Zucca: crepuscolo d'autunno, foglie che cadono"
}
},
"THEME_SAISONS": {
"label": "Pagina di accesso: temi stagionali",
"aide": "Neve a Natale, zucche ad Halloween, un pesce il 1° aprile, poi ritorno al tema scelto. Da solo, durante la notte."
},
"PONT_TORRENT_KIND": {
"label": "Client torrent letto dal Ponte",
"aide": "ArrMada installa solo qBittorrent: ➕ VPN, porta, pulizia, seeding e *Arr configurati per lei. Transmission o Deluge: ➕ più leggeri; ➖ da installare e collegare da sé (VPN, Radarr, Sonarr…), Il Ponte mostra solo i loro download. Indichi poi anche il suo indirizzo qui sotto.",
"choix": {
"qbittorrent": "qBittorrent: installato e configurato da ArrMada (consigliato)",
"transmission": "Transmission: leggerissimo, installato a parte",
"deluge": "Deluge: leggero, estensibile, installato a parte"
}
},
"PONT_TORRENT_URL": {
"label": "Indirizzo del client torrent (diverso da qBittorrent)",
"aide": "Solo per Transmission o Deluge. Vuoto = il qBittorrent di ArrMada."
},
"BOUTON_ACCUEIL": {
"label": "Pulsante «Torna alla home» nelle app",
"aide": "Una piccola linguetta con la bandiera pirata sul bordo sinistro delle app (Jellyfin, Navidrome…) riporta alla pagina iniziale con un clic."
},
"INVIDIOUS_INSCRIPTIONS": {
"label": "YouTube senza pubblicità (Invidious): iscrizioni aperte",
"aide": "Ognuno può crearsi lì un account per i propri abbonamenti. Togliere la spunta quando gli account della famiglia esistono."
},
"PARTAGE_LIVRES": {
"label": "Cartelle di rete «Livres» (depositare libri) e «Bibliothèque» (leggerli)",
"aide": "Una cartella «Livres» per depositare libri da un computer: arrivano da soli nella libreria. «Bibliothèque»: tutti i libri, ordinati per genere e autore, in sola lettura. Indirizzo: \\\\machine.local\\Livres (Windows) o smb://machine.local/Livres (Mac, Linux), account admin."
},
"PARTAGE_MUSIQUE": {
"label": "Cartella di rete «Musique» (sola lettura, per VLC)",
"aide": "Tutta la musica, da aprire da un computer (VLC…), senza rischio di cancellare nulla: \\\\machine.local\\Musique (Windows) o smb://machine.local/Musique (Mac, Linux), account famille."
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
"AUTO_DOWNLOAD": {
"label": "Download automatici",
"aide": "Film di successo, album degli artisti seguiti, libri degli autori seguiti: arrivano senza chiederli. Non spuntato: solo ciò che viene chiesto."
},
"QUOTAS_ACTIFS": {
"label": "Quote del disco per film, serie, musica e libri",
"aide": "Ogni tipo riceve la sua parte del disco. Nulla viene bloccato: finché c'è spazio, un tipo può superarla. Disco pieno: la pulizia comincia da quelli oltre la loro parte."
},
"QUOTA_FILMS": {
"label": "🎬 Quota film",
"aide": "In % del disco dei media (si adatta da sola alla sua dimensione) o in GB, secondo l'unità qui sotto."
},
"QUOTA_SERIES": {
"label": "📺 Quota serie"
},
"QUOTA_MUSIQUE": {
"label": "🎵 Quota musica"
},
"QUOTA_LIVRES": {
"label": "📖 Quota libri",
"aide": "I libri pesano pochissimo (mille stanno in 1-3 GB): mai cancellati, la loro quota è solo indicativa."
},
"STOCKAGE_PROFIL": {
"label": "Archiviazione secondo la dimensione del disco",
"choix": {
"auto": "Automatica: secondo la dimensione del disco (consigliato)",
"mini": "Mini: sotto i 450 GB (vecchio portatile, piccolo SSD)",
"econome": "Parsimoniosa: da 450 GB a 2 TB",
"normal": "Normale: da 2 a 4 TB",
"genereux": "Generosa: da 4 a 8 TB",
"archive": "Archivio: 8 TB e oltre"
},
"aide": "Secondo la dimensione del disco. Disco piccolo: qualità più leggera, per tenere molti titoli; disco grande: immagine più fine e più film. Imposta quote, qualità e pulizia in un colpo; un valore cambiato a mano ha la precedenza."
},
"QUOTAS_UNITE": {
"label": "… unità delle quote",
"aide": "In %: al massimo 100 in totale, consigliato secondo la dimensione del disco (cursori collegati: spostarne uno ripartisce il resto fra gli altri). In GB: ogni quota si regola a parte.",
"choix": {
"%": "% del disco dei media",
"Go": "GB"
}
},
"QUOTA_ECONOME": {
"label": "Qualità più leggera vicino alla quota",
"aide": "Al 90 % della sua quota, ciò che non è ancora scaricato arriva più leggero: film e serie in qualità DVD (720p se non trovato), musica in MP3. Nulla di già scaricato viene sostituito. Ritorno alla qualità normale sotto il 75 %."
},
"QUOTA_MENAGE_FILMS": {
"label": "Pulire i film oltre la loro quota",
"aide": "Disco pieno: i film vengono eliminati solo se sono oltre la loro quota (regole sopra). Disattivato: la pulizia tocca i film solo quando il disco è critico."
},
"QUOTA_MENAGE_SERIES": {
"label": "Pulire le serie oltre la loro quota",
"aide": "Disco pieno: prima le serie mai iniziate, poi le stagioni viste più di un mese fa, le più vecchie per prime. Una serie etichettata «classique» in Sonarr non viene mai toccata."
},
"QUOTA_MENAGE_MUSIQUE": {
"label": "Pulire la musica oltre la sua quota",
"aide": "Disco pieno: album che nessuno ha ascoltato, arrivati più di 90 giorni fa, mai quelli degli artisti seguiti."
},
"QUALITY_ALLOW_1080P": {
"label": "Qualità di download",
"aide": "Automatica: più leggera su un disco piccolo (più film in poco spazio), più fine su uno grande. La qualità DVD basta su una TV media, un tablet o un telefono. Mai 4K né copie riprese al cinema.",
"choix": {
"leger": "HD compatta (~1-2,5 GB per film)",
"sd": "Qualità DVD (~0,7-1,5 GB per film)",
"false": "HD 720p (~1,5-4 GB per film)",
"true": "Full HD 1080p (~4-10 GB per film)",
"auto": "Automatica: secondo lo spazio su disco (consigliato)"
}
},
"VF_ONLY": {
"label": "Solo versioni doppiate",
"aide": "Solo versioni doppiate nella lingua della famiglia; la versione originale con sottotitoli viene scartata."
},
"TAILLE_FICHIERS": {
"label": "Dimensione massima dei file",
"choix": {
"auto": "Secondo la politica di archiviazione (consigliato)",
"non": "Nessun limite: fino a ~12 GB per un film"
},
"aide": "Automatica: disco piccolo, file piccoli. In Mini, un film di 2 ore pesa al massimo ~2,6 GB e un episodio ~1 GB; in Parsimoniosa, ~4,2 GB per film; oltre, nessun limite. I file già presenti restano."
},
"DEUX_LANGUES": {
"label": "Film e serie con due tracce audio",
"choix": {
"auto": "Automatico: appena un membro ascolta la versione originale o un'altra lingua (consigliato)",
"true": "Sempre",
"false": "Mai"
},
"aide": "A parità di qualità, preferisce le versioni che contengono la lingua della nave e la versione originale: ognuno sceglie la sua (👥 Equipaggio, passo Lingue, o il menu Audio durante la visione). File un po' più grandi. Ciò che è già presente non viene riscaricato."
},
"QUALITE_SECOURS_1080P": {
"label": "1080p se non trovato nella qualità scelta",
"aide": "Ultima risorsa (~4-10 GB per film), sostituita poi dalla qualità scelta se esce. Disattivato: aspettare, anche se non viene mai scaricato nulla."
},
"SERIES_VO_SECOURS": {
"label": "Serie: versione originale sottotitolata se il doppiaggio tarda",
"aide": "Una serie ancora senza versione doppiata passa all'originale con sottotitoli, invece di aspettare mesi. Appena esce la versione doppiata, prende il suo posto da sola."
},
"SERIES_VO_JOURS": {
"label": "… dopo",
"unite": "giorni"
},
"PREFER_HEVC": {
"label": "File più compatti (HEVC)",
"aide": "~40 % di spazio in meno a parità di qualità; si legge su tutti i dispositivi recenti."
},
"BLOCKBUSTERS_ENABLED": {
"label": "Film popolari del momento",
"aide": "Film popolari e molto ben valutati, aggiunti da soli. Disattivato: nessun film arriva più da solo; le richieste della famiglia funzionano sempre."
},
"BLOCKBUSTERS_MIN_VOTES": {
"label": "Film popolari: numero minimo di voti",
"aide": "Più alto = meno film, solo i grandi successi."
},
"BLOCKBUSTERS_MIN_RATING": {
"label": "Film popolari: voto minimo (su 10)"
},
"BLOCKBUSTERS_IMDB_POPULAR": {
"label": "Aggiungere l'elenco «IMDb Popular»",
"aide": "I 100 film più visti su IMDb, senza filtro: molto volume (disco da 1 TB minimo)."
},
"SERIES_POPULAIRES": {
"label": "Serie popolari del momento",
"aide": "Le serie nuove molto popolari arrivano da sole: solo la prima stagione, al massimo 2 a settimana. Il loro spazio è limitato, e quelle che nessuno inizia se ne vanno."
},
"SERIES_POPULAIRES_NOTE": {
"label": "Serie popolari: voto minimo (su 10)"
},
"SERIES_POPULAIRES_POPULARITE": {
"label": "Serie popolari: popolarità minima (su 100)",
"aide": "Popolarità misurata da TVmaze. Più alta = solo le serie di cui parlano tutti."
},
"SERIES_POPULAIRES_PAR_SEMAINE": {
"label": "Serie popolari: nuove serie a settimana (al massimo)"
},
"SERIES_POPULAIRES_PLACE": {
"label": "Serie popolari: spazio massimo",
"aide": "In % del disco dei media o in GB, secondo l'unità qui sotto (in %: al massimo 90). Tetto proprio per le serie aggiunte da sole, dentro la parte delle serie (scheda Archiviazione). Tetto raggiunto: nessuna nuova serie, e la pulizia toglie le meno viste."
},
"SERIES_POPULAIRES_PLACE_UNITE": {
"label": "… unità",
"choix": {
"%": "% del disco dei media",
"Go": "GB"
}
},
"SERIES_POPULAIRES_MENAGE": {
"label": "Pulizia delle serie popolari",
"aide": "Solo le serie aggiunte da sole (mai quelle richieste). Una serie che nessuno ha iniziato se ne va dopo il termine qui sotto; tetto superato: prima le meno viste. Una serie vista negli ultimi 14 giorni non viene mai eliminata."
},
"SERIES_POPULAIRES_JOURS": {
"label": "… eliminare una serie che nessuno ha iniziato dopo",
"unite": "giorni"
},
"TV_FREEBOX": {
"label": "TV in diretta in Jellyfin (Freebox)",
"aide": "I canali in chiaro e la loro guida dei programmi in Jellyfin, grazie alla Freebox. Gli altri router non offrono nulla di simile.",
"choix": {
"auto": "Automatico: se viene rilevata una Freebox",
"false": "Mai"
}
},
"TV_INTERNET": {
"label": "TV in diretta via Internet",
"aide": "I principali canali gratuiti del paese, con loghi e guida dei programmi. Un canale che non risponde viene tolto fino al giorno dopo.",
"choix": {
"auto": "Automatico: senza Freebox",
"true": "Sempre (oltre alla Freebox)",
"false": "Mai"
}
},
"TV_INTERNET_TIERS": {
"label": "… comprese le ritrasmissioni di terzi",
"aide": "Per i canali senza flusso ufficiale aperto (in Francia: TF1, France 2, M6…). Un flusso ufficiale funzionante viene sempre prima. Meno stabile, e non autorizzato dai canali."
},
"LIDARR_ARTISTS": {
"label": "Artisti seguiti",
"aide": "Un nome per artista, separati da «|» (barra verticale). Arriva tutta la loro discografia."
},
"MUSIQUE_QUALITE_SUIVIS": {
"label": "Qualità per gli artisti seguiti",
"aide": "Mai 24 bit (alta risoluzione): da 2 a 3 volte più pesante, senza differenza udibile.",
"choix": {
"flac": "FLAC, qualità CD (~300-400 MB per album; MP3 320 nel frattempo)",
"mp3": "MP3 di alta qualità (~80-150 MB per album)"
}
},
"MUSIQUE_QUALITE_AUTRES": {
"label": "Qualità per gli altri artisti",
"aide": "Artisti aggiunti a mano in Lidarr. MP3: da 256 a 320 kb/s, mai sotto.",
"choix": {
"mp3": "MP3 di alta qualità (~80-150 MB per album)",
"flac": "FLAC, qualità CD (~300-400 MB per album; MP3 320 nel frattempo)"
}
},
"DECOUVERTES": {
"label": "Scoperte musicali",
"aide": "Ogni settimana, artisti vicini ai gusti di ognuno e una playlist personale «Découvertes»."
},
"DECOUVERTES_PAR_SEMAINE": {
"label": "Scoperte per persona a settimana"
},
"AUDIOMUSE": {
"label": "Analisi sonora della musica (AudioMuse-AI)",
"aide": "Ogni notte la musica viene «ascoltata»: «Mix istantaneo» di brani dal suono simile in Navidrome, playlist per stato d'animo, ricerca in testo libero.",
"choix": {
"auto": "Automatico: se la macchina regge (AVX2, 4 core, 12 GB)",
"true": "Sempre (sperimentale senza AVX2, lento su una macchina piccola)",
"false": "Mai"
}
},
"BINDERY_AUTEURS": {
"label": "Autori seguiti",
"aide": "Un nome per autore, separati da «|» (barra verticale). I loro libri arrivano da soli, e i successivi appena escono. Un autore rimosso in Bindery non viene riaggiunto."
},
"SOURDS_MALENTENDANTS": {
"label": "Modalità per persone sorde o con problemi di udito",
"aide": "I sottotitoli vengono cercati per ogni film ed episodio e mostrati di default. Con una Freebox, i canali TV esistono anche in versione sottotitolata. Per una sola persona: 👥 Gestire l'equipaggio, casella «sottotitoli sempre visibili»."
},
"SOURDS_PROFILS_JELLYFIN": {
"label": "Profili Jellyfin con sottotitoli permanenti",
"aide": "Nomi separati da spazi (almeno uno). Un membro della famiglia si imposta meglio uno per uno: 👥 Gestire l'equipaggio (sezione Famiglia), casella «sottotitoli sempre visibili»; quell'impostazione ha la precedenza."
},
"OPENSUBTITLES_USER": {
"label": "Account OpenSubtitles (facoltativo)",
"aide": "Account gratuito su opensubtitles.com: molti più sottotitoli SDH."
},
"OPENSUBTITLES_PASSWORD": {
"label": "Password OpenSubtitles"
},
"WHISPER": {
"label": "Sottotitoli scritti dal server (Whisper)",
"aide": "Quando nessun sito ha il sottotitolo, il server lo scrive da sé ascoltando il film. Lento (circa la durata del film), senza disturbare la visione.",
"choix": {
"auto": "Automatico: se la macchina regge (AVX2, 4 core, 12 GB)",
"true": "Sempre (molto lento su una macchina piccola)",
"false": "Mai"
}
},
"WHISPER_MODELE": {
"label": "Modello Whisper",
"choix": {
"auto": "Automatico: secondo la macchina",
"base": "base: veloce, approssimativo",
"small": "small: buon equilibrio",
"medium": "medium: preciso, 3 volte più lento"
}
},
"ALERTES_NTFY": {
"label": "Avvisi sui telefoni (app ntfy)",
"aide": "Un nome segreto: gli avvisi del server (guasto, disco pieno…) arrivano ai telefoni iscritti, con l'app gratuita ntfy. Vuoto = nessun avviso."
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
"ALERTES_AUTRES": {
"label": "Altri canali: email, Telegram, Discord…",
"aide": "Indirizzi Apprise separati da spazi, es. mailto://io:password-app@gmail.com o discord://ID/TOKEN (elenco: github.com/caronc/apprise/wiki). Stessi avvisi di ntfy. Non vengono più mostrati; «ripristinare il predefinito» li toglie tutti."
},
"MAJ_SURVEILLEES": {
"label": "Controllare ogni nuova versione prima di installarla",
"aide": "Le app si aggiornano da sole. Una versione rischiosa (grande cambiamento annunciato) aspetta il suo via libera, un clic in Salute della nave. Un'app che non riparte torna sempre alla versione precedente."
},
"ARRMADA_MAJ_AUTO": {
"label": "Nuova versione di ArrMada installata da sola",
"aide": "Di notte, con una rete di sicurezza: prima un backup, e ritorno da solo alla versione precedente se qualcosa va storto. Una settimana di attesa lascia il tempo di correggere una versione difettosa. Pausa: «⏸️ Pausa…» in Salute della nave. «Mai» è sconsigliato: la nave si terrebbe bug e falle di sicurezza.",
"choix": {
"7": "Una settimana dopo la sua uscita (consigliato)",
"30": "Un mese dopo la sua uscita",
"non": "Mai: clicco io «Aggiorna» (sconsigliato)"
}
},
"REDEMARRAGE_AUTO": {
"label": "Riavviare di notte quando una correzione di sistema lo richiede",
"aide": "Alcune correzioni di sicurezza funzionano solo dopo un riavvio. Avviene di notte (3 minuti), mai durante un film."
},
"REDEMARRAGE_HEURE": {
"label": "Ora del riavvio notturno"
},
"SAUVEGARDE_AUTO": {
"label": "Backup automatico ogni notte (2:30)",
"aide": "Account, cronologia, impostazioni e libri: tutto ciò che non si può riscaricare (né film né musica). Conservato 7 giorni, 4 settimane e 6 mesi. ⚠️ Copia senza codice segreto: contiene le password, custodire il disco su cui si trova come un mazzo di chiavi. Ripristino: manuale del capitano, 5.3."
},
"SAUVEGARDE_OU": {
"label": "Dove conservarlo",
"choix": {
"auto": "Automatico: disco USB aggiuntivo, altrimenti NAS aggiuntivo, altrimenti il disco del server",
"usb": "Disco USB aggiuntivo (disco del server se scollegato)",
"nas": "NAS aggiuntivo (disco del server se è spento)",
"serveur": "Disco del server: protegge dagli errori, non da un guasto del disco"
}
},
"SAUVEGARDE_DISTANTE": {
"label": "Seconda copia fuori casa (facoltativa)",
"aide": "Contro incendio o furto. Un repository restic via SFTP (Hetzner Storage Box, un altro server: autorizzare la chiave data da arrmada-sauvegarde cle-ssh) o rest:https://… Cifrato (chiave: arrmada-sauvegarde cle, conservata nei backup di casa). Non viene più mostrato."
},
"CLEANUP_ENABLED": {
"label": "Pulizia automatica quando il disco si riempie",
"aide": "Quando il disco è quasi pieno, film e serie vengono eliminati da soli: quelli che nessuno guarda, i più trascurati per primi. Ciò che se ne andrebbe si vede in anticipo: vista Dischi, «Pulizia dei dischi»."
},
"CLEANUP_INTENSITE": {
"label": "Intensità della pulizia",
"choix": {
"auto": "Automatica: secondo la politica di archiviazione (consigliato)",
"doux": "Dolce: tiene a lungo (8 mesi senza visione, flop sotto 5/10)",
"normal": "Normale (3 mesi senza visione, flop sotto 5,5/10)",
"ferme": "Decisa: rinnova il catalogo (2 mesi senza visione, flop sotto 6/10)"
},
"aide": "Disco piccolo: decisa, lo spazio si rinnova per far entrare le novità. Disco grande: dolce, si conserva. Imposta i dettagli della pulizia qui sotto."
},
"CLEANUP_DRY_RUN": {
"label": "Modalità prova (non si elimina nulla: l'elenco compare in cima a questa sezione)"
},
"ORPHELINS_MENAGE": {
"label": "File smarriti nei download: sistemati, altrimenti tolti",
"aide": "A volte restano file nei download senza essere nella libreria: rimessi a posto se possibile, altrimenti tolti. Mai prima della fine della condivisione richiesta da un tracker privato."
},
"FICHIERS_VERIF": {
"label": "File illeggibili: trovati, tolti e cercati di nuovo",
"aide": "Un file vuoto o danneggiato viene tolto, e un'altra versione viene cercata da sola. Un file che nessuna app segue viene solo segnalato."
},
"CLEANUP_THRESHOLD_PERCENT": {
"label": "Cominciare la pulizia oltre",
"unite": "%"
},
"CLEANUP_TARGET_PERCENT": {
"label": "Fermarsi una volta tornati sotto",
"unite": "%"
},
"CLEANUP_UNWATCHED_ENABLED": {
"label": "Eliminare i film mai visti"
},
"CLEANUP_UNWATCHED_DAYS": {
"label": "… dopo",
"unite": "giorni"
},
"CLEANUP_BAD_ENABLED": {
"label": "Eliminare i film valutati male mai visti",
"aide": "Qualunque sia lo spazio: un film valutato male che nessuno ha guardato se ne va dopo il termine qui sotto."
},
"CLEANUP_BAD_RATING_THRESHOLD": {
"label": "… voto sotto",
"unite": "/ 10"
},
"CLEANUP_BAD_MAX_AGE_DAYS": {
"label": "… dopo",
"unite": "giorni"
},
"CLEANUP_MIN_AGE_DAYS": {
"label": "Mai un film arrivato da meno di",
"unite": "giorni"
},
"CLEANUP_MAX_DELETIONS": {
"label": "Massimo di film eliminati per passaggio"
},
"CLEANUP_CLASSIC_RATING_THRESHOLD": {
"label": "Classici protetti: voto di almeno",
"aide": "Un film insieme ben valutato e molto votato è un «classico»: la pulizia non lo tocca mai.",
"unite": "/ 10"
},
"CLEANUP_CLASSIC_VOTES_THRESHOLD": {
"label": "Classici protetti: voti di almeno"
},
"CLEANUP_CRITICAL_PERCENT": {
"label": "Avvisare se il disco resta pieno oltre",
"aide": "Dopo la pulizia completa: avviso sui telefoni (sezione Avvisi).",
"unite": "%"
},
"STOCKAGE_USB": {
"label": "Dischi USB aggiuntivi",
"aide": "Dischi rigidi o SSD esterni (niente chiavette USB: si consumerebbero in fretta). Prima creare sul disco una cartella chiamata ArrMada, proprio in cima (non dentro un'altra cartella). ⚠️ Sempre «Espelli» prima di staccarlo (scheda Archiviazione, in alto), e non toccare la sua cartella ArrMada da un altro computer."
},
"STOCKAGE_NAS": {
"label": "Cartella extra (scrivibile): più spazio",
"aide": "Una cartella solo per ArrMada (mai quella della collezione), in cui il server può scrivere e cancellare. Rete via cavo consigliata. Con NFS: condivisione in lettura/scrittura senza mappatura (Synology: Squash = «Nessuna mappatura»), cartella aperta in scrittura a tutti. «Prova» verifica la scrittura come fanno le app."
},
"STOCKAGE_NAS_SEUL": {
"label": "Tutto sul NAS (il server tiene solo la configurazione)",
"aide": "Film, serie e musica vanno sul NAS; ciò che è già sul server ci si sposta poco a poco. I libri restano sul server. NAS spento: media non disponibili, nulla viene cancellato."
},
"STOCKAGE_NAS_PLACE": {
"label": "Spazio concesso ad ArrMada sul NAS",
"aide": "La pulizia conta solo lo spazio dei media di ArrMada, mai le sue foto o i suoi documenti. 0 = nessuna pulizia per mancanza di spazio.",
"unite": "GB"
},
"STOCKAGE_PRIORITE": {
"label": "Dove mettere i nuovi file",
"aide": "I file già salvati non si spostano. Nessun effetto con «Tutto sul NAS».",
"choix": {
"interne": "Prima il disco del server, poi i dischi aggiunti (interni, USB), poi il NAS",
"usb": "Prima i dischi aggiunti, interni o USB (lascia libero il disco del server)",
"nas": "Prima il NAS, poi i dischi aggiunti, poi il server",
"equilibre": "Il disco con più spazio libero"
}
},
"STOCKAGE_MARGE": {
"label": "Spazio lasciato libero su ogni disco",
"unite": "GB"
},
"STOCKAGE_DISQUES_INTERNES": {
"label": "Altri dischi interni",
"aide": "Gli altri dischi della macchina (secondo disco di un server a noleggio, un disco aggiunto dentro il PC) si uniscono alla libreria: un disco vuoto viene preparato da solo, un disco che contiene già qualcosa non viene mai toccato (il controllo dà il comando per cancellarlo e aggiungerlo). I dischi sotto i 120 GB vengono ignorati."
},
"NAS_FILMS": {
"label": "Collezione: film",
"aide": "Il più semplice: «🔎 Cercare le condivisioni di rete» qui sopra. Altrimenti, l'indirizzo della cartella, per esempio //nas/condivisione/film. Vuoto = niente."
},
"NAS_SERIES": {
"label": "Collezione: serie",
"aide": "Una cartella per serie."
},
"NAS_MUSIQUE": {
"label": "Collezione: musica"
},
"NAS_LIVRES": {
"label": "Collezione: libri (copiati nella libreria della nave)",
"aide": "Gli originali restano sul NAS; quelli nuovi vengono copiati ogni 10 minuti."
},
"NAS_UTILISATEUR": {
"label": "Nome utente del NAS",
"aide": "Account del NAS. Diritti da dargli: lettura sulle cartelle della collezione; lettura, scrittura e cancellazione sulla cartella extra. Vuoto = ospite (SMB, se il NAS lo permette). Inutile con NFS; obbligatorio con SFTP. «Prova», accanto a ogni cartella, verifica l'account e i suoi diritti e dice cosa correggere."
},
"STOCKAGE_NAS_UTILISATEUR": {
"label": "Cartella extra: altro account (facoltativo)",
"aide": "Se la cartella extra è riservata a un account diverso da quello sopra: qui il suo nome utente e la sua password. Vuoto = l'account sopra. Inutile con NFS."
},
"STOCKAGE_NAS_MOT_DE_PASSE": {
"label": "Password di quest'altro account",
"aide": "Non viene più mostrata. Lasciare vuoto per mantenerla."
},
"NAS_MOT_DE_PASSE": {
"label": "Password del NAS",
"aide": "Lasciare vuoto per mantenere quella attuale; non viene più mostrata. SFTP senza password: aggiungere la chiave del server sul NAS (comando arrmada-nas etat)."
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
"label": "Nome utente VPN",
"aide": "Spesso diverso dall'email dell'account. PIA: p1234567; Proton: nome utente «OpenVPN / IKEv2»; NordVPN, Surfshark: «credenziali di servizio» nell'area clienti."
},
"VPN_PASSWORD": {
"label": "Password VPN"
},
"VPN_REGIONS": {
"label": "Regioni PIA",
"aide": "Vicino alla Francia = più veloce."
},
"VPN_COUNTRIES": {
"label": "Paesi",
"aide": "Nomi in inglese: Netherlands, Switzerland…"
},
"VPN_PORT_FORWARDING": {
"label": "Port forwarding",
"aide": "La porta ottenuta viene passata da sola a qBittorrent."
},
"VPN_DEBIT_MINI": {
"label": "Velocità minima della VPN",
"aide": "Misurata ogni 30 min. Sotto, la VPN cambia server da sola (circa un minuto di interruzione). 0 = nessun controllo.",
"unite": "Mb/s"
},
"PROWLARR_SITES_VOULUS": {
"label": "Siti tenuti sempre",
"aide": "Nomi esatti, come scritti nell'elenco dei siti pubblici qui sopra."
},
"SITES_AUTRES_LANGUES": {
"label": "Anche i siti pubblici delle altre lingue",
"aide": "Aggiunge i siti pubblici in francese, tedesco, spagnolo, italiano e portoghese, oltre a quelli della lingua delle preimpostazioni e all'inglese."
},
"PASSE_CLOUDFLARE": {
"label": "Lasciapassare Cloudflare (siti che chiedono «sei umano?»)",
"aide": "Apre questi siti in un browser nascosto, per conto di Prowlarr. ➕ FlareSolverr: 18 siti su 18 nei test. ➕ Byparr: leggero e veloce; ➖ 16 su 18. L'uno sostituisce l'altro senza cambiare altro: provi l'altro se le ricerche falliscono spesso.",
"choix": {
"auto": "Automatico: Byparr nella versione leggera, altrimenti FlareSolverr (consigliato)",
"flaresolverr": "FlareSolverr: passa ovunque, ma ~530 MB di memoria",
"byparr": "Byparr: 4 volte più leggero (~120 MB) e due volte più veloce, ma bloccato su alcuni siti"
}
},
"C411_API_KEY": {
"label": "🇫🇷 C411: chiave API",
"aide": "Account C411 obbligatorio (solo su invito); chiave creata su c411.org, pagina Integrazioni API, spuntando «Torznab/RSS» e «Profil (lecture)»: il secondo permesso mostra il vero ratio dell'account e i suoi Zen, e mette C411 in pausa quando blocca il download."
},
"TRACKER_TOS": {
"label": "🇫🇷 The Old School: chiave API",
"aide": "Francese, generalista (film, serie, musica, giochi; ~270.000 torrent), gratuito. Iscrizioni chiuse al 30/11/2026: invito da un membro, o candidatura durante una campagna di reclutamento annunciata sul sito. Chiave: profilo > Settings > API."
},
"TRACKER_GENFREE": {
"label": "🇫🇷 Generation-Free: chiave API",
"aide": "Francese, generalista. Ha perso il suo database nel 2025 e riparte: catalogo ancora modesto. Iscrizioni chiuse al 30/11/2026 (solo su invito). Chiave: profilo > Settings > API."
},
"TRACKER_ABN": {
"label": "🇫🇷 ABN (Abnormal): chiave API",
"aide": "Francese, film e serie di alta qualità (HD, 4K, audio francese e MULTi). Iscrizioni chiuse al 30/11/2026 (solo su invito). Chiave: profilo > API."
},
"TRACKER_HDF": {
"label": "🇫🇷 HD-Forever: chiave API",
"aide": "Francese, solo HD e 4K, molto curato. Solo su invito al 30/11/2026. Chiave: profilo > API."
},
"TRACKER_YGG": {
"label": "🇫🇷 YggReborn: passkey",
"aide": "Francese, generalista, erede di YggTorrent: il più grande catalogo in francese. Iscrizioni quando vengono annunciate sul sito. Passkey: profilo."
},
"TRACKERS_AUTRES_LANGUES": {
"label": "Anche i tracker privati delle altre lingue",
"aide": "Di default compaiono solo i tracker della lingua delle preimpostazioni, più quelli internazionali (🌍) e specializzati (📚 libri, 🎵 musica). Attivato: compaiono anche i tracker popolari delle altre lingue, con la loro bandiera e la lingua per cui sono pensati: un tracker tedesco ha soprattutto versioni in tedesco, utile per i film e le serie di quel paese o per chi parla la lingua. Un tracker già compilato resta sempre visibile."
},
"TRACKERS_INSCRIPTIONS": {
"label": "Segnalare le iscrizioni aperte",
"aide": "Avvisa quando un tracker privato apre le iscrizioni (spesso solo per qualche giorno) e Lei non ha lì un account. Lo stato di ogni sito è mostrato qui sotto."
},
"TRACKER_SYNDIKAT": {
"label": "🇩🇪 TorrentSyndikat: chiave API",
"aide": "Tedesco, generalista (film e serie in tedesco), uno dei più grandi di lingua tedesca. Solo su invito. Chiave: profilo."
},
"TRACKER_DASUNERWARTETE": {
"label": "🇩🇪 Das Unerwartete: chiave API",
"aide": "Tedesco, generalista. Solo su invito. Chiave: profilo > Settings > API."
},
"TRACKER_HDOLIMPO": {
"label": "🇪🇸 HD-Olimpo: chiave API",
"aide": "Spagnolo, film e serie in HD (castigliano). Solo su invito. Chiave: profilo > Settings > API."
},
"TRACKER_TORRENTEROS": {
"label": "🇪🇸 Torrenteros: chiave API",
"aide": "Spagnolo, generalista. Solo su invito. Chiave: profilo > Settings > API."
},
"TRACKER_SHAREISLAND": {
"label": "🇮🇹 ShareIsland: chiave API",
"aide": "Italiano, generalista, il più grande di lingua italiana. Solo su invito. ⚠️ Cross-seeding vietato: ArrMada non lo fa lì. Chiave: profilo > Settings > API."
},
"TRACKER_ITATORRENTS": {
"label": "🇮🇹 ItaTorrents: chiave API",
"aide": "Italiano, generalista. Solo su invito. Chiave: profilo > Settings > API."
},
"TRACKER_ASC": {
"label": "🇧🇷 Amigos Share Club: chiave API",
"aide": "Brasiliano, generalista (portoghese doppiato e sottotitolato), uno dei più vecchi. Solo su invito. Chiave: profilo > Settings > API."
},
"TRACKER_CAPYBARA": {
"label": "🇧🇷 CapybaraBR: chiave API",
"aide": "Brasiliano, generalista. Solo su invito. Chiave: profilo > Settings > API."
},
"TRACKER_TORRENTLEECH": {
"label": "🌍 TorrentLeech: nome utente",
"aide": "Internazionale, generalista, molto veloce, poco audio francese. Codice d'invito obbligatorio al 30/11/2026; a volte apre le iscrizioni. Il nome utente e la password del sito (nessuna chiave API)."
},
"TRACKER_TORRENTLEECH_MDP": {
"label": "🌍 TorrentLeech: password"
},
"TRACKER_TORRENTLEECH_2FA": {
"label": "🌍 TorrentLeech: token Alt 2FA (facoltativo)",
"aide": "Solo se l'autenticazione a due fattori è attiva sul proprio account. È il token fisso del profilo sul sito («Alt 2FA Token»), non il codice a 6 cifre del telefono."
},
"TORRENTLEECH_CADEAUX": {
"label": "🎄 TorrentLeech: aprire da solo il regalo del giorno",
"aide": "Dal 15 dicembre al 1° gennaio il sito offre un regalo al giorno (credito di invio, punti o giorni VIP), perso se non viene aperto. La nave lo apre al posto suo, una volta al giorno. Il regolamento del sito non ne parla (letto il 27/12/2026): a lei la scelta."
},
"TRACKER_FILELIST": {
"label": "🌍 FileList: nome utente",
"aide": "Rumeno, generalista, enorme e veloce. Codice d'invito obbligatorio al 30/11/2026."
},
"TRACKER_FILELIST_PASSKEY": {
"label": "🌍 FileList: passkey",
"aide": "Sul sito, pagina del profilo."
},
"TRACKER_IPTORRENTS": {
"label": "🌍 IPTorrents: cookie di accesso",
"aide": "Internazionale, uno dei cataloghi più grandi. Solo su invito. Copiare il cookie dal browser una volta connessi (uid=…; pass=…); ricopiarlo se scade."
},
"TRACKER_BLUTOPIA": {
"label": "🌍 Blutopia: chiave API",
"aide": "Internazionale, film e serie in HD/4K, molto esigente sulla qualità. Iscrizione libera chiusa al 30/11/2026; aperture occasionali. Chiave: profilo > Settings > API."
},
"TRACKER_AITHER": {
"label": "🌍 Aither: chiave API",
"aide": "Internazionale, generalista in HD, comunità attiva. Solo su invito al 30/11/2026; aperture occasionali. Chiave: profilo > Settings > API."
},
"TRACKER_BEYONDHD": {
"label": "🌍 BeyondHD: chiave API",
"aide": "Internazionale, HD e 4K (remux, encode di riferimento). Solo su invito al 30/11/2026. Le due chiavi: profilo > Security."
},
"TRACKER_BEYONDHD_RSS": {
"label": "🌍 BeyondHD: chiave RSS"
},
"TRACKER_ONLYENCODES": {
"label": "🌍 OnlyEncodes+: chiave API",
"aide": "Internazionale, encode leggeri (x265): ideale per un disco piccolo. Solo su invito al 30/11/2026; aperture occasionali. Chiave: profilo > Settings > API."
},
"TRACKER_MAM": {
"label": "📚 MyAnonamouse: mam_id",
"aide": "Libri e audiolibri, il migliore per Bindery (molto in francese). Ingresso tramite un colloquio di ammissione (in inglese, su IRC), aperto a tutti. Creare una sessione in Preferences > Security, bloccata per ASN (l'indirizzo della VPN cambia): copiarne il mam_id."
},
"TRACKER_ORPHEUS": {
"label": "🎵 Orpheus: chiave API",
"aide": "Musica, spesso in FLAC: il migliore per Lidarr. Iscrizione chiusa; ingresso tramite un colloquio di ammissione (in inglese, su IRC) o invito. Chiave: Settings > API access."
},
"TRACKER_REDACTED": {
"label": "🎵 Redacted: chiave API",
"aide": "Musica, il riferimento mondiale. Solo su invito al 30/11/2026. Chiave: Settings > API access."
},
"RUTRACKER_USER": {
"label": "RuTracker: nome utente (facoltativo)",
"aide": "Sito russo, ricchissimo di musica e film vecchi, spesso senza audio francese."
},
"RUTRACKER_PASSWORD": {
"label": "RuTracker: password"
},
"PARTAGE_PROFIL": {
"label": "Condivisione secondo la dimensione del disco",
"choix": {
"auto": "Automatica: secondo la dimensione del disco (consigliato)",
"mini": "Mini: sotto i 450 GB (vecchio portatile, piccolo SSD)",
"econome": "Parsimoniosa: da 450 GB a 2 TB",
"normal": "Normale: da 2 a 4 TB",
"genereux": "Generosa: da 4 a 8 TB",
"archive": "Archivio: 8 TB e oltre",
"sur_mesure": "Personalizzata: ogni valore a mano (modalità Esperto)"
},
"aide": "Un torrent scarica condividendo: ciò che lei rimanda agli altri, diviso per ciò che ha ricevuto, è il ratio (1 = tanto dato quanto ricevuto; i siti privati richiedono un minimo). Più spazio c'è, più a lungo i torrent restano condivisi, e più il ratio sale. Condividere un file della libreria non occupa spazio in più. «Personalizzata»: tutto si regola, in modalità Esperto."
},
"PARTAGE_PRIVE_JOURS": {
"label": "Seeding minimo (tracker privati)",
"aide": "Ogni torrent di un tracker privato resta in seeding almeno per questo tempo, anche una volta raggiunto il ratio: la regola «hit and run» della maggior parte dei tracker (da 3 a 14 giorni secondo il sito: vedere le sue regole).",
"unite": "giorni"
},
"PARTAGE_PRIVE_RATIO": {
"label": "Poi condividere fino al ratio",
"aide": "Passato il tempo minimo di seeding, il torrent continua finché non ha inviato questo multiplo della sua dimensione.",
"choix": {
"1": "1 (tanto inviato quanto ricevuto)",
"1.5": "1,5",
"2": "2",
"3": "3",
"5": "5"
}
},
"PARTAGE_PRIVE_JOURS_MAX": {
"label": "Condividere al massimo",
"aide": "Si ferma dopo questo tempo, anche se il ratio non è raggiunto. 0 = senza fine finché il file è nella libreria (allora non occupa spazio in più): il meglio per il ratio e i punti di seeding; una copia non più nella libreria si ferma dopo 30 giorni, salvo se c'è spazio nella riserva d'archivio.",
"unite": "giorni"
},
"PARTAGE_ARCHIVE_GO": {
"label": "Riserva d'archivio",
"unite": "GB",
"aide": "Spazio per continuare a condividere copie uscite dalla libreria (film sostituito da una versione migliore, o eliminato), invece di cancellarle dopo 30 giorni. Tenute per prime: quelle dei tracker prioritari, poi quelle meno condivise dagli altri (dove ogni upload conta). La riserva si riduce da sola quando il disco si avvicina alla soglia di pulizia: un film della libreria non viene mai sacrificato per essa. 0 = nessun archivio."
},
"PARTAGE_PRIORITAIRES": {
"label": "Tracker tenuti per primi nell'archivio",
"aide": "Nome del tracker (o una parte del suo indirizzo): c411, blutopia… Le loro copie passano prima delle altre nella riserva d'archivio. Di default c411, i cui Zen premiano ogni torrent condiviso."
},
"C411_ZEN": {
"label": "C411: seeding permanente, per guadagnare Zen (credito)",
"choix": {
"auto": "Automatico: se C411 è compilato (consigliato)",
"true": "Sempre",
"false": "Mai: regole comuni"
},
"aide": "C411 premia la condivisione con gli Zen (credito di download). Attivato: i torrent di C411 ancora nella libreria restano condivisi in modo permanente, senza spazio in più."
},
"PARTAGE_BONUS": {
"label": "Seeding permanente sui tracker a punti bonus",
"choix": {
"auto": "Automatico: se uno di essi è compilato (consigliato)",
"true": "Sempre",
"false": "Mai: regole comuni"
},
"aide": "Come C411, molti tracker privati premiano il tempo di condivisione. I loro torrent ancora nella libreria restano condivisi in modo permanente, senza spazio in più. Dettaglio per tracker: riquadro in cima alla sezione."
},
"TRACKERS_PERSO": {
"label": "Impostazioni per tracker",
"aide": "Si cambiano nella tabella «Le regole dei suoi tracker», in modalità Esperto."
},
"RATIO_GARDE": {
"label": "Protezione del ratio",
"choix": {
"auto": "Automatica: se c'è un tracker privato (consigliato)",
"true": "Sempre",
"false": "Mai"
},
"aide": "Quando un tracker privato la blocca (ratio troppo basso), la nave smette di cercarvi, cerca altrove e vi condivide di più per risalire. Le ricerche riprendono un giorno dopo."
},
"RATIO_GARDE_ABANDON_H": {
"label": "Download bloccato restituito dopo",
"aide": "Un download bloccato dal tracker che non ha ancora ricevuto nulla viene tolto dopo questo termine, per essere cercato su un altro sito. Quelli iniziati restano in pausa e riprendono allo sblocco (se ne tiene uno per tracker, per sapere quando riaccetta).",
"unite": "ore"
},
"RATIO_GARDE_REPRISE_H": {
"label": "Le ricerche riprendono dopo lo sblocco",
"aide": "Termine fra lo sblocco del tracker e la ripresa delle ricerche automatiche su quel sito: un piccolo margine prima di riscaricare.",
"unite": "ore"
},
"CROSS_SEED": {
"label": "Cross-seeding",
"aide": "Trova sui suoi tracker privati i file che ha già scaricato e li condivide anche lì: più upload, nulla riscaricato, nessuno spazio in più.",
"choix": {
"auto": "Automatico: se c'è un tracker privato",
"true": "Sempre",
"false": "Mai"
}
},
"FREELEECH": {
"label": "Torrent gratuiti per il ratio",
"aide": "Prende i torrent gratuiti («freeleech») dei tracker privati appena escono: conta solo l'upload, abbastanza per alzare il ratio. Tenuti a parte, tolti dopo la condivisione.",
"choix": {
"auto": "Automatico: se c'è un tracker privato",
"true": "Sempre",
"false": "Mai"
}
},
"QBIT_PALIER": {
"label": "Limiti di qBittorrent",
"choix": {
"auto": "Automatico: segue i torrent gratuiti (consigliato)",
"mini": "Mini",
"econome": "Parsimonioso",
"normal": "Normale",
"genereux": "Generoso",
"archive": "Archivio",
"intensif": "Intensivo",
"maximum": "Massimo",
"turbo": "Turbo: tutto sbloccato, ore di punta comprese",
"sur_mesure": "Su misura: ogni valore a mano (modalità Esperto)"
},
"aide": "Quanti torrent qBittorrent gestisce insieme e a quante persone invia. «Automatico» segue il livello dei torrent gratuiti, ridotto su una linea piccola. «Turbo» toglie questi limiti e il freno che tiene libera la banda nelle ore di punta: conviene durante un freeleech. Un limite cambiato in qBittorrent resta finché il livello non cambia."
},
"QBIT_TELECHARGEMENTS": {
"label": "Download insieme"
},
"QBIT_ENVOIS": {
"label": "Torrent in invio insieme"
},
"QBIT_CONNEXIONS": {
"label": "Connessioni in tutto"
},
"QBIT_SERVIS": {
"label": "Persone servite insieme"
},
"CHASSE_DEMANDE_GO": {
"label": "Caccia ai più richiesti",
"choix": {
"0": "Mai",
"5": "5 GB al giorno",
"10": "10 GB al giorno",
"20": "20 GB al giorno",
"50": "50 GB al giorno"
},
"aide": "La nave cerca su C411 i file che tanti aspettano e che quasi nessuno offre, ne prende alcuni piccoli e li invia a quelle persone. A cosa serve: inviare di più, guadagnare punti (Zen) e avvicinarsi agli obiettivi. In cambio, ciò che si scarica viene contato: per questo c'è un massimo al giorno, e niente di nuovo se il ratio scende sotto 4."
},
"CHASSE_DUREE": {
"label": "Caccia per",
"choix": {
"toujours": "Senza limite",
"3": "3 ore",
"12": "12 ore",
"24": "1 giorno",
"48": "2 giorni",
"72": "3 giorni",
"168": "1 settimana"
},
"aide": "La caccia resta attiva senza limite o si ferma da sola dopo la durata scelta. Nessun effetto se c'è una data in «Caccia fino al»."
},
"CHASSE_JUSQUA": {
"label": "Caccia fino al",
"aide": "La caccia si ferma da sola a questa data e ora (quella della nave). Svuotare il campo per tornare alla durata."
},
"QBIT_NUIT": {
"label": "Turbo di notte",
"choix": {
"auto": "Automatico",
"true": "Tutte le notti",
"false": "Mai"
},
"aide": "Nelle ore non di punta (impostazione «Ore non di punta (paratoie aperte)»), qBittorrent passa ai limiti Turbo e al mattino ritrova quelli del giorno. «Automatico»: solo con limiti di qBittorrent automatici, linea veloce e almeno 8 GB di memoria."
},
"FREELEECH_PRIORITE": {
"label": "Priorità ai tracker in freeleech",
"choix": {
"auto": "Automatico: priorità, gli altri privati da parte in Turbo (consigliato)",
"prioritaire": "Solo priorità",
"exclusif": "Esclusivo: tutti gli altri da parte",
"false": "Nessun cambiamento"
},
"aide": "Quando un tracker privato è in freeleech, passa davanti nelle ricerche; se sono diversi, tutti. «Da parte»: niente ricerca automatica sugli altri, quella manuale resta. Tutto torna alla fine del freeleech."
},
"TURBO_DUREE": {
"label": "Turbo per",
"choix": {
"non": "No",
"3": "3 ore",
"12": "12 ore",
"24": "1 giorno",
"48": "2 giorni",
"72": "3 giorni",
"168": "1 settimana"
},
"aide": "Ideale in vacanza o durante un'assenza prevista, quando la connessione serve poco ad altro. Per la durata scelta tutto è senza freni (torrent gratuiti, limiti di qBittorrent, ore di punta), poi la nave torna da sola alle tue impostazioni, che non cambiano. Scegliere un'altra durata riparte da adesso. Senza effetto se è scelta una data in «Turbo fino al»."
},
"TURBO_JUSQUA": {
"label": "Turbo fino al",
"aide": "Ideale in vacanza o durante un'assenza prevista, quando la connessione serve poco ad altro. Tutto è senza freni fino a questa data e ora (quella della nave), poi la nave torna da sola alle tue impostazioni. Svuota il campo per fermare."
},
"FREELEECH_PALIER": {
"label": "Quantità di torrent gratuiti",
"choix": {
"auto": "Automatica: secondo la dimensione del disco (consigliato)",
"mini": "Mini: 2 al giorno",
"econome": "Parsimoniosa: 3 al giorno",
"normal": "Normale: 4 al giorno",
"genereux": "Generosa: 6 al giorno",
"archive": "Archivio: 10 al giorno",
"intensif": "Intensiva: 20 al giorno",
"maximum": "Massima: 40 al giorno",
"turbo": "Turbo: 100 al giorno, tutto sbloccato (freeleech)",
"sur_mesure": "Personalizzata: ogni valore a mano (modalità Esperto)"
},
"aide": "Quanti torrent gratuiti prendere, di quale dimensione, e lo spazio che possono occupare. Più ce ne sono, più le categorie sono varie e più si invia. «Automatica» segue la dimensione del disco (o la politica di condivisione, se ne ha imposta una). Dettaglio di ogni livello: «Confrontare le quantità», più in alto. Con lo spazio pieno, o il disco quasi pieno, non si aggiunge più nulla. «Turbo» toglie i limiti, e anche il freno che tiene libera la banda nelle ore di punta."
},
"FREELEECH_GO": {
"label": "Spazio per i torrent gratuiti",
"aide": "Oltre, non si aggiunge nulla di nuovo. In pausa anche quando il disco si avvicina alla soglia di pulizia.",
"unite": "GB"
},
"FREELEECH_PAR_JOUR": {
"label": "Torrent gratuiti al giorno, al massimo"
},
"FREELEECH_TAILLE_MAX": {
"label": "Dimensione di un torrent gratuito, al massimo",
"unite": "GB"
},
"FREELEECH_GARDE": {
"label": "Conservare i torrent gratuiti",
"aide": "Per quanto tempo continuare a condividere i torrent gratuiti. Mai rimossi prima del tempo minimo. «Sempre»: quando lo spazio è pieno non si aggiunge più nulla; la pulizia, di tutto o per categoria (più in alto), lo libera. Spazio necessario per ogni durata: tabella più in alto.",
"choix": {
"auto": "Regola comune del livello: condivisione minima, poi ratio obiettivo",
"90": "Almeno 3 mesi",
"180": "Almeno 6 mesi",
"365": "Almeno 1 anno",
"place": "Fino a spazio pieno, poi escono i più inattivi",
"toujours": "Sempre: solo pulizia a mano"
}
},
"C411_GRATUITS_VARIES": {
"label": "C411 tutto gratuito: variare le categorie",
"aide": "Quando tutto C411 è gratuito (rilevato da solo, ricontrollato ogni 15 minuti), prende i torrent del giorno dalle categorie che Lei non guarda (giochi, applicazioni, sport, stampa, spettacoli...), una per ciascuna prima di ripeterne una. Vantaggi: nulla conta come ricevuto e tutto l'invio conta, quindi ratio e Zen salgono senza rischi; l'account si diversifica; i più richiesti passano per primi. In cambio: un po' di spazio e di banda, nei limiti impostati qui. Ritorno alla normalità da solo alla fine. Richiede la chiave API di C411 con il permesso «Profil (lecture)». Non avvii giochi né applicazioni: nessuno li ha controllati.",
"choix": {
"false": "No: i primi usciti",
"true": "Sì"
}
},
"CONTENU_ADULTE": {
"label": "Contenuti per adulti",
"aide": "La libreria non prende mai contenuti per adulti (solo film, serie, musica e libri). I torrent gratuiti invece prendono ciò che il tracker offre, contenuti per adulti compresi: invisibili nelle app, servono solo al ratio. «Ovunque» li tiene lontani anche dai torrent gratuiti (categoria per adulti del tracker, e nomi con XXX).",
"choix": {
"bibliotheque": "Esclusi solo dalla libreria",
"partout": "Esclusi ovunque, torrent gratuiti compresi"
}
},
"DEBIT_PRIORITE": {
"label": "La casa prima",
"aide": "I torrent prendono solo una parte della linea nelle ore in cui la casa la usa.",
"choix": {
"auto": "Automatico (solo connessioni piccole)",
"true": "Sempre",
"false": "Mai"
}
},
"DEBIT_SEUIL_DESCENTE": {
"label": "Connessione piccola: download sotto",
"unite": "Mb/s"
},
"DEBIT_SEUIL_MONTEE": {
"label": "Connessione piccola: upload sotto",
"unite": "Mb/s"
},
"DEBIT_HEURES_CREUSES": {
"label": "Ore non di punta (paratoie aperte)"
},
"DEBIT_HEURES_CHARGEES_SEMAINE": {
"label": "Ore di punta in settimana"
},
"DEBIT_HEURES_CHARGEES_WEEKEND": {
"label": "Ore di punta nel fine settimana"
},
"DEBIT_PART_CHARGEES": {
"label": "Parte dei torrent nelle ore di punta",
"unite": "%"
},
"DEBIT_PART_NORMALES": {
"label": "Parte dei torrent nel resto del tempo",
"unite": "%"
},
"APPAREILS_OUBLI_JOURS": {
"label": "Dispositivi assenti: toglierli dall'elenco dopo",
"choix": {
"30": "📅 Un mese (consigliato)",
"90": "Tre mesi",
"7": "Una settimana",
"0": "Mai: tenere tutto"
},
"aide": "Pagina Dispositivi: un dispositivo non più visto (vecchio telefono, ospite di passaggio) sparisce da solo dall'elenco. Se mai torna, viene classificato di nuovo come uno nuovo. I dispositivi bloccati a mano restano sempre bloccati, e il dispositivo di amministrazione non viene mai tolto."
},
"NAVIRE": {
"label": "Il nome della nave",
"aide": "Una nave della flotta o qualsiasi altro nome; numero facoltativo (blackpearl02) per una seconda nave. Cambiare il nome cambia gli indirizzi della nave."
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
"IP_PASSERELLE": {
"label": "Gateway (il router)",
"aide": "Vuoto: quello di oggi, il router."
},
"IP_DNS": {
"label": "Server DNS propri",
"aide": "Vuoto: quelle che il router dà oggi. Separate da spazi, al massimo 3. Il server non usa il proprio Pi-hole: deve poter partire senza."
},
"AVERT_IP_VU": {
"label": "Avviso sull'indirizzo dato dal router: letto",
"aide": "Spuntato (pulsante «Capito» dell'avviso): non viene più mostrato. Non spuntato: riappare."
},
"TAILSCALE_ENABLED": {
"label": "Accesso remoto (Tailscale)",
"aide": "Aprire le pagine del server fuori casa, dai dispositivi del suo account Tailscale (app gratuita su ogni dispositivo), senza aprire nulla sul router."
},
"TAILSCALE_PASSERELLE_NAS": {
"label": "Condividere lo spazio di questa istanza con un secondo ArrMada",
"aide": "A cosa serve: un altro ArrMada, a casa di un parente o su un server a noleggio, salva i suoi film sullo spazio di archiviazione di qui, via Tailscale, senza comprare un disco laggiù. Un solo ArrMada? Lasciare vuoto. Altrimenti, indicare l'indirizzo del dispositivo di archiviazione sulla rete di casa (es. 192.168.1.20); i dischi montati in questo server non sono condivisi. L'altro ArrMada deve essere collegato allo stesso account Tailscale; si aprono solo le condivisioni di file (SMB, NFS, SFTP), nient'altro della casa. Percorso da approvare una volta nella console Tailscale, salvo con una chiave permanente. Passo per passo: manuale del capitano, 3.7."
},
"TAILSCALE_AUTHKEY": {
"label": "Chiave Tailscale",
"aide": "Consigliata una chiave permanente (inizia con tskey-client-): manuale del capitano, 3.7. Non viene più mostrata."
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
"CATALOGUE_LIBRE": {
"label": "Opere libere da diritti, aggiunte poco a poco",
"aide": "Film di pubblico dominio (catalogo WikiFlix), musica Creative Commons e classici della letteratura, aggiunti poco a poco, i più noti per primi. 100 % legale, senza account, senza VPN."
},
"CATALOGUE_LIBRE_GO": {
"label": "Spazio per le opere libere",
"aide": "Il catalogo si ferma a questa dimensione, e sempre prima che il disco si riempia (mai fino a far scattare la pulizia).",
"unite": "GB"
},
"CATALOGUE_FILMS": {
"label": "🎬 Film liberi",
"aide": "Film di pubblico dominio (WikiFlix). Senza spunta: quelli già presenti vengono tolti, non se ne aggiunge più nessuno."
},
"CATALOGUE_MUSIQUE": {
"label": "🎵 Musica libera",
"aide": "Album Creative Commons, in Navidrome (cartella Libre). Senza spunta: tolti, non si aggiunge più nulla."
},
"CATALOGUE_LIVRES": {
"label": "📖 Libri liberi",
"aide": "Classici di pubblico dominio (Project Gutenberg), in Calibre-Web. Senza spunta: tolti, non si aggiunge più nulla."
},
"DEMO_MODE": {
"label": "Piccola selezione di opere libere subito (demo, ~1,7 GB)",
"aide": "Alcune opere di pubblico dominio, messe all'installazione per scoprire subito la nave. Disattivarla le cancella (solo loro). ⚖️ A parte le opere libere, ArrMada non fornisce alcuna opera: solo lei sceglie cosa sale a bordo, e scaricare un'opera protetta senza il consenso dei titolari dei diritti è illegale, anche con una VPN."
},
"E2E_TESTS": {
"label": "Test completi a ogni installazione (~5 min)",
"aide": "Verifica la VPN, un torrent, Jellyfin, Navidrome, Calibre-Web e Invidious con vere opere libere, cancellate dopo. YouTube: al massimo un tentativo al giorno, e nessun altro dopo uno riuscito finché MeTube o Invidious non cambia. Su richiesta: pulsante «Test completi» della scheda Salute della nave."
},
"ORCHESTRATION": {
"label": "Come vengono avviate le app",
"choix": {
"quadlet": "Ogni app si avvia e si ripara da sola (Quadlet, consigliato)",
"compose": "Tutte insieme, alla vecchia maniera (podman-compose, per chi conosce Docker)"
},
"aide": "Quadlet ➕ systemd avvia le app in ordine, riavvia da solo quella che si è fermata, ripara da sé la VPN e i suoi passeggeri in una ventina di secondi, e tiene un registro per app; è la strada che segue Podman. ➖ Più recente in ArrMada; un «podman stop» scritto a mano viene subito annullato (usare arrmada-appli). podman-compose ➕ collaudato da ogni versione di ArrMada, comandi familiari a chi usa Docker. ➖ Progetto poco mantenuto; un'app ferma o una VPN riavviata aspetta la salvaguardia (circa un minuto). Il cambio ferma e riavvia tutte le app (~5 min), non si perde nulla. Senza Quadlet (Debian 12): podman-compose in ogni caso."
}
}
},
"bilan": {
"ne répond pas (pas de réponse en 60 s) : état des applis et du VPN inconnu": "non risponde (nessuna risposta in 60 s): stato delle app e della VPN sconosciuto",
"en erreur (code {0}) : état des applis et du VPN inconnu": "in errore (codice {0}): stato delle app e della VPN sconosciuto",
"su - {0} -c 'podman ps' ; si rien ne vient : arrmada-appli restart tout, ou redémarrer le serveur": "su - {0} -c 'podman ps' ; se non arriva nulla: arrmada-appli restart tout, o riavviare il server",
"{0} sur {1} à l'arrêt ou malade(s) : {2}": "{0} su {1} ferme o malate: {2}",
"voir pourquoi : su - {0} -c 'podman logs --tail 40 {1}' ; relancer tout : arrmada-appli restart tout": "vedere perché: su - {0} -c 'podman logs --tail 40 {1}' ; riavviare tutto: arrmada-appli restart tout",
"en cours de démarrage : {0}": "in avvio: {0}",
"attendre 2 minutes puis relancer le bilan": "aspettare 2 minuti, poi rifare il controllo",
"les {0} tournent": "tutte e {0} in funzione",
"en échec : {0}": "in errore: {0}",
"lire l'erreur : journalctl -u {0} -n 30 ; elles réessaient seules à leur prochain passage": "leggere l'errore: journalctl -u {0} -n 30 ; riprovano da sole al prossimo passaggio",
"lire l'erreur : su - {0} -c 'journalctl --user -u {1} -n 30' ; elles réessaient seules à leur prochain passage": "leggere l'errore: su - {0} -c 'journalctl --user -u {1} -n 30' ; riprovano da sole al prossimo passaggio",
"aucune en échec": "nessuna in errore",
"coupé : les téléchargements et les recherches sont arrêtés (c'est voulu, pour ne pas exposer la maison)": "interrotta: download e ricerche sono fermi (è voluto, per non esporre la casa)",
"su - {0} -c 'podman logs --tail 30 gluetun' (identifiants, abonnement, serveur) ; Réglages > VPN des téléchargements": "su - {0} -c 'podman logs --tail 30 gluetun' (credenziali, abbonamento, server) ; Impostazioni > VPN dei download",
"actif, mais qBittorrent n'atteint pas Internet": "attiva, ma qBittorrent non raggiunge Internet",
"su - {0} -c 'systemctl --user start vpn-voisins'": "su - {0} -c 'systemctl --user start vpn-voisins'",
"FUITE : qBittorrent sort avec l'adresse de la maison ({0})": "FUGA: qBittorrent esce con l'indirizzo di casa ({0})",
"arrêter qBittorrent tout de suite : arrmada-appli stop qbittorrent, puis relancer le script": "fermare subito qBittorrent: arrmada-appli stop qbittorrent, poi rilanciare lo script",
"actif (adresse {0}), mais pas de port redirigé : partage des torrents ralenti": "attiva (indirizzo {0}), ma nessuna porta inoltrata: condivisione dei torrent rallentata",
"réparé tout seul en 30 min au plus (vpn-debit) ; sinon : su - {0} -c '{1}/scripts/vpn-debit.sh changer'": "si ripara da sola entro 30 min (vpn-debit) ; altrimenti: su - {0} -c '{1}/scripts/vpn-debit.sh changer'",
"actif, adresse vue d'Internet {0} (maison : {1}), port redirigé {2}": "attiva, indirizzo visto da Internet {0} (casa: {1}), porta inoltrata {2}",
"actif, adresse vue d'Internet {0} (maison : {1})": "attiva, indirizzo visto da Internet {0} (casa: {1})",
"actif, adresse vue d'Internet {0}, port redirigé {1}": "attiva, indirizzo visto da Internet {0}, porta inoltrata {1}",
"actif, adresse vue d'Internet {0}": "attiva, indirizzo visto da Internet {0}",
"refuse les téléchargements : « {0} » (le partage continue, et c'est lui qui rétablit le compte)": "rifiuta i download: « {0} » (la condivisione continua, ed è lei che ripristina l'account)",
"voir le détail sur le site du tracker ; Réglages > Partage et ratio : garder le partage minimum, le partage croisé et les torrents gratuits": "vedere i dettagli sul sito del tracker ; Impostazioni > Condivisione e ratio: mantenere il seeding minimo, il cross-seeding e i torrent gratuiti",
"ne répond pas à son adresse locale": "non risponde al suo indirizzo locale",
"su - {0} -c 'podman logs --tail 30 {1}'": "su - {0} -c 'podman logs --tail 30 {1}'",
"signale : {0}": "segnala: {0}",
"page {0} > System > Status (lien « wiki » à côté de chaque message)": "pagina {0} > System > Status (link « wiki » accanto a ogni messaggio)",
"aucune erreur": "nessun errore",
"a changé ({0} → {1}) : les adresses *.{2} ne marchent plus": "è cambiato ({0} → {1}): gli indirizzi *.{2} non funzionano più",
"réserver {0} dans la box pour ce serveur et redémarrer, ou relancer le script": "riservare {0} nel router per questo server e riavviare, o rilanciare lo script",
"ne répond pas : les appareils de la maison n'ouvrent plus rien": "non risponde: i dispositivi di casa non aprono più nulla",
"ne répond pas pour les noms d'Internet : les appareils de la maison n'ouvrent plus rien": "non risponde per i nomi di Internet: i dispositivi di casa non aprono più nulla",
"répond ({0} → {1})": "risponde ({0} → {1})",
"répond": "risponde",
"ne répond pas (code {0})": "non risponde (codice {0})",
"su - {0} -c 'podman logs --tail 30 traefik'": "su - {0} -c 'podman logs --tail 30 traefik'",
"{0} % utilisés, {1} libres : les applis vont s'arrêter": "{0} % usato, {1} liberi: le app stanno per fermarsi",
"{0} % utilisés, {1} libres": "{0} % usato, {1} liberi",
"Réglages > Ménage du disque, ou Plus de place": "Impostazioni > Pulizia dei dischi, o Più spazio",
"sauvegarder tout de suite (doc 5.3), puis changer le disque": "fare subito un backup (manuale 5.3), poi cambiare il disco",
"sauvegarder (doc 5.3) et prévoir un disque de rechange": "fare un backup (manuale 5.3) e prevedere un disco di ricambio",
"bonne (SMART)": "buona (SMART)",
"{0} : en bonne santé": "{0}: in buona salute",
"{0} : {1}à surveiller (sauvegarde conseillée)": "{0}: {1}da tenere d'occhio (backup consigliato)",
"aucun disque lu": "nessun disco letto",
"dossier refusé : il contient autre chose que des médias d'ArrMada": "cartella rifiutata: contiene altro oltre ai media di ArrMada",
"Réglages > Plus de place : indiquer un dossier vide, dédié": "Impostazioni > Più spazio: indicare una cartella vuota, dedicata",
"{0} : les films et séries qui y sont ont disparu des applis": "{0}: i film e le serie che vi si trovano sono spariti dalle app",
"vérifier que le NAS est allumé ; arrmada-stockage etat": "verificare che il NAS sia acceso ; arrmada-stockage etat",
"vérifier que le NAS est allumé ; arrmada-nas etat": "verificare che il NAS sia acceso ; arrmada-nas etat",
"dernière version automatique, pour toutes": "ultima versione automatica, per tutte",
"arrmada-maj etat ; sauvegardes des réglages dans {0}/scripts/maj/sauvegardes": "arrmada-maj etat ; backup delle impostazioni in {0}/scripts/maj/sauvegardes",
"{0} à {1} h {2} : {3}": "{0} alle {1}:{2}: {3}",
"aucune depuis {0} jours": "nessuno da {0} giorni",
"su - {0} -c 'systemctl --user status stack-update.timer'": "su - {0} -c 'systemctl --user status stack-update.timer'",
"Rien de nouveau.": "Niente di nuovo.",
"Rien d'installé. En mode dégradé (nouvelle version en attente de votre accord) : {0}.": "Nulla installato. In modalità ridotta (nuova versione in attesa del suo consenso): {0}.",
"Installées : {0}. En mode dégradé (nouvelle version en attente de votre accord) : {1}.": "Installate: {0}. In modalità ridotta (nuova versione in attesa del suo consenso): {1}.",
"Installées : {0}": "Installate: {0}",
"Installation : {0}": "Installazione: {0}",
"Recherche des nouvelles versions…": "Ricerca di nuove versioni…",
"Mise à jour ratée et retour en arrière insuffisant : {0} ne redémarre(nt) pas. Sauvegarde des réglages : {1}. Lancer arrmada-doctor-doctor (root).": "Aggiornamento fallito e ritorno indietro insufficiente: {0} non riparte/ripartono. Backup delle impostazioni: {1}. Lanciare arrmada-doctor-doctor (root).",
"Revenu(s) à la version d'avant, en mode dégradé (ne redémarraient pas avec la nouvelle) : {0}. Le reste est à jour.": "Tornate alla versione precedente, in modalità ridotta (non ripartivano con la nuova): {0}. Il resto è aggiornato.",
"arrmada-navire journal": "arrmada-navire journal",
"{0} (copie de développement)": "{0} (copia di sviluppo)",
"{0} ; la {1} est sortie": "{0} ; è uscita la {1}",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour ; sinon elle s'installe toute seule la nuit, {0} jours après sa sortie, ou arrmada-navire mettre-a-jour": "Impostazioni (Salute della nave) > ⬆️ Aggiorna ora ; altrimenti si installa da sola di notte, {0} giorni dopo l'uscita, o arrmada-navire mettre-a-jour",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour, ou arrmada-navire mettre-a-jour": "Impostazioni (Salute della nave) > ⬆️ Aggiorna ora, o arrmada-navire mettre-a-jour",
"{0}, la dernière": "{0}, l'ultima",
"la première est prévue dans les minutes ou la nuit qui viennent": "il primo è previsto nei prossimi minuti o nella notte",
"désactivée (Réglages > Entretien)": "disattivato (Impostazioni > Manutenzione)",
"désactivée (Réglages > Entretien) ; la dernière date du {0}": "disattivato (Impostazioni > Manutenzione) ; l'ultimo risale al {0}",
"en échec ({0}), dernière réussie il y a {1} jour(s)": "in errore ({0}), ultimo riuscito {1} giorno/i fa",
"arrmada-sauvegarde (en root) pour voir l'erreur": "arrmada-sauvegarde (come root) per vedere l'errore",
"ratée cette nuit : {0}": "fallito stanotte: {0}",
"nouvel essai la nuit prochaine ; arrmada-sauvegarde (en root) pour voir l'erreur": "nuovo tentativo la notte prossima ; arrmada-sauvegarde (come root) per vedere l'errore",
"la dernière date de {0} jour(s)": "l'ultimo risale a {0} giorno/i fa",
"serveur éteint la nuit ? arrmada-sauvegarde (en root)": "server spento di notte? arrmada-sauvegarde (come root)",
"{0}, sur {1} ({2})": "{0}, su {1} ({2})",
"disque du serveur": "disco del server",
"disque USB {0}": "disco USB {0}",
"NAS d'appoint": "NAS aggiuntivo",
"clé SSH autorisée sur le serveur distant ? arrmada-sauvegarde cle-ssh": "chiave SSH autorizzata sul server remoto? arrmada-sauvegarde cle-ssh",
"à jour le {0}": "aggiornata il {0}",
"restic absent : relancer le script d'installation": "restic assente: rilanciare lo script di installazione",
"dépôt impossible à créer sur {0} ({1})": "impossibile creare il repository su {0} ({1})",
"contrôle mensuel : dépôt abîmé ({0}) → restic -r {1} check": "controllo mensile: repository danneggiato ({0}) → restic -r {1} check",
"un correctif attend un redémarrage ({0})": "una correzione attende un riavvio ({0})",
"Réglages > Serveur > Redémarrer (3 minutes de coupure), ou cocher le redémarrage de nuit (Réglages > Entretien)": "Impostazioni > Server > Riavvia (3 minuti di interruzione), o spuntare il riavvio notturno (Impostazioni > Manutenzione)",
"redémarrage pour un correctif reporté {0} nuits de suite ({1})": "riavvio per una correzione rimandato {0} notti di fila ({1})",
"Réglages > Serveur > Redémarrer, au moment qui arrange": "Impostazioni > Server > Riavvia, quando fa comodo",
"redémarrage pour un correctif reporté la nuit dernière ({0}) : nouvel essai à {1}": "riavvio per una correzione rimandato la notte scorsa ({0}): nuovo tentativo alle {1}",
"correctif installé ({0}) : redémarrage automatique à {1} cette nuit": "correzione installata ({0}): riavvio automatico alle {1} stanotte",
"à jour, dernier redémarrage automatique le {0}": "aggiornato, ultimo riavvio automatico il {0}",
"à jour": "aggiornato",
"à l'heure (synchronisée)": "in orario (sincronizzata)",
"pas synchronisée : connexions (SSO) et planning des tâches peuvent dérailler": "non sincronizzata: accessi (SSO) e pianificazione delle attività possono andare in tilt",
"{0} % utilisée": "{0} % usata",
"arrêter un service peu utilisé, ou ajouter de la RAM": "fermare un servizio poco usato, o aggiungere RAM",
"Réglages > Modes : version légère, ou ajouter de la RAM": "Impostazioni > Modalità: versione leggera, o aggiungere RAM",
"aucune : personne ne sera prévenu d'une panne": "nessuno: nessuno sarà avvisato di un guasto",
"Réglages > Alertes (ntfy sur le téléphone, ou e-mail, Telegram, Discord…)": "Impostazioni > Avvisi (ntfy sul telefono, o email, Telegram, Discord…)",
"configurées": "configurati",
"aucune": "nessuno",
"aucune ; avertissement ignoré jusqu'au {0} à {1}": "nessuno ; avviso ignorato fino al {0} alle {1}",
"aucune ; avertissement ignoré pour toujours": "nessuno ; avviso ignorato per sempre",
"{0} à {1} h {2}": "{0} alle {1}:{2}",
"{0} : ne répond pas (plus de 60 s)": "{0}: non risponde (oltre 60 s)",
"{0} : SMART non lisible": "{0}: SMART non leggibile",
"{0} : la version {1} attend votre accord ({2})": "{0}: la versione {1} attende il suo consenso ({2})",
"{0} : une nouvelle version attend votre accord ({1})": "{0}: una nuova versione attende il suo consenso ({1})",
"bouton « ⬆️ Installer » de la page Réglages, onglet Santé ; ou, dans un terminal sur le serveur : arrmada-maj accepter {0}": "pulsante «⬆️ Installa» della pagina Impostazioni, scheda Salute ; oppure, in un terminale sul server: arrmada-maj accepter {0}"
}
},
"pt-BR": {
"ui": {
"📂 Jeux, logiciels et tout ce que la bibliothèque n'affiche pas : dossier réseau « Telechargements » (lecture seule, compte admin).": "📂 Jogos, programas e tudo o que a biblioteca não mostra: pasta de rede « Telechargements » (somente leitura, conta admin).",
"Choisir une date et une heure à venir.": "Escolha uma data e hora futuras.",
"🎯 Freeleech sur {0} : prioritaire. Mis de côté le temps du freeleech : {1}.": "🎯 Freeleech em {0}: prioridade. De lado enquanto durar: {1}.",
"🎯 Freeleech sur {0} : prioritaire.": "🎯 Freeleech em {0}: prioridade.",
"⏱️ Turbo temporaire jusqu'au {0}, puis retour à vos réglages.": "⏱️ Turbo temporário até {0}, depois voltam os seus ajustes.",
"Remettre par défaut {0} réglage(s) {1} ?\n\n{2}\n\nGardés : comptes, mots de passe, noms et listes saisis, langue, VPN, réseau, disques et NAS. Rien ne change avant « Appliquer ».": "Restaurar o padrão de {0} configuração(ões) {1}?\n\n{2}\n\nMantidos: contas, senhas, nomes e listas digitados, idioma, VPN, rede, discos e NAS. Nada muda antes de “Aplicar”.",
"Nom du navire": "Nome do navio",
"Après « Appliquer », toutes les adresses changent : cette page se rouvrira sur <code>reglages.{0}.home<\/code>.": "Depois de “Aplicar”, todos os endereços mudam: esta página vai reabrir em <code>reglages.{0}.home<\/code>.",
"conseillé": "recomendado",
"Aperçu du thème": "Prévia do tema",
"🧑 Adulte": "🧑 Adulto",
"Avatar": "Avatar",
"Prénom": "Nome",
"Âge": "Idade",
"Retirer": "Remover",
"＋ Ajouter quelqu'un": "＋ Adicionar alguém",
"Ajouter une adresse, puis Entrée": "Adicione um endereço e tecle Enter",
"Ajouter un nom, puis Entrée": "Adicione um nome e tecle Enter",
"＋ Ajouter": "＋ Adicionar",
"Sites publics en service ({0}) : ": "Sites públicos em uso ({0}): ",
"en attente : injoignable pour l'instant": "aguardando: inacessível por enquanto",
"Site fait pour le {0} : surtout des versions en {1}": "Site feito para o {0}: principalmente versões em {0}",
"surtout en {0}": "principalmente em {0}",
"📱 Abonner un téléphone": "📱 Inscrever um celular",
"Android : scanner ce QR code avec l'appareil photo, l'appli ntfy s'abonne toute seule.": "Android: escaneie este QR code com a câmera, o app ntfy se inscreve sozinho.",
"iPhone : dans l'appli ntfy, toucher « + » et coller le nom": "iPhone: no app ntfy, toque em “+” e cole o nome",
"Cliquer pour copier": "Clique para copiar",
"👆 clic = copié": "👆 clique = copiado",
"✓ copié": "✓ copiado",
"automatique": "automático",
"vide": "vazio",
"{0} h à {1} h": "das {0}:00 às {1}:00",
"👥 Gérer l'équipage": "👥 Gerenciar a tripulação",
"créer un compte, changer un mot de passe, activer ou désactiver quelqu'un": "criar uma conta, mudar uma senha, ativar ou desativar alguém",
"Tracker fait pour le {0} : surtout des versions en {1}": "Tracker feito para o {0}: principalmente versões em {0}",
"🧪 Tester": "🧪 Testar",
"Lire la suite ▾": "Ler mais ▾",
"Réduire ▴": "Menos ▴",
"de « {0} »": "de “{0}”",
"dans toutes les rubriques": "em todas as seções",
"{0} réglés tout seuls": "{0} ajustados sozinhos",
"{0} réglé tout seul": "{0} ajustado sozinho",
"{0} réglé{1} par vous": "{0} ajustado(s) por você",
"↺ Valeurs par défaut de cette rubrique ({0})": "↺ Padrão desta seção ({0})",
"↺ Tout remettre par défaut ({0} réglage(s), toutes les rubriques)": "↺ Restaurar tudo ao padrão ({0} configuração(ões), todas as seções)",
"Au moins un compte : celui de la personne sourde ou malentendante (ou, pour un membre de la famille, la case 🦻 de 👥 Gérer l'équipage).": "Pelo menos uma conta: o da pessoa surda ou com deficiência auditiva (ou, para um membro da família, a caixa 🦻 em 👥 Gerenciar a tripulação).",
"✨ Le navire règle seul {0} réglages avancés. 🛠️ Expert pour les voir et les changer.": "✨ O navio ajusta sozinho {0} configurações avançadas. 🛠️ Especialista para vê-las e mudá-las.",
" · {0} changé{1} par vous : ": " · {0} alterado(s) por você: ",
"↺ tout remettre en automatique": "↺ voltar tudo para o automático",
"🎬 Films": "🎬 Filmes",
"📺 Séries": "📺 Séries",
"🎵 Musique": "🎵 Música",
"📖 Livres": "📖 Livros",
"🧩 Le reste (système, téléchargements, applis)": "🧩 O resto (sistema, downloads, apps)",
"Disque des médias occupé à {0} %": "Disco de mídia {0} % usado",
"occupé": "usado",
"✨ Libre": "✨ Livre",
"sur {0} · mesuré {1}": "de {0} · medido {1}",
"📊 Place sur les disques": "📊 Espaço nos discos",
"Place totale {0}, dont {1} libres · nouveaux fichiers : {2} · {3} Go gardés libres par disque": "Espaço total {0}, dos quais {1} livres · arquivos novos: {2} · {3} GB mantidos livres por disco",
"{0} libres sur {1}": "{0} livres de {1}",
"Stockage": "Armazenamento",
"❌ {0} panne{1}": "❌ {0} falha(s)",
"⚠️ {0} point{1} à surveiller": "⚠️ {0} ponto(s) para acompanhar",
"Tout va bien": "Tudo certo",
"Adulte": "Adulto",
"Tout le catalogue. Un mot de passe partout.": "O catálogo inteiro. Uma senha em todo lugar.",
"Grand ado": "Adolescente mais velho",
"Ado": "Adolescente",
"Enfant": "Criança",
"Tout-petit": "Pequeno",
"Fermer": "Fechar",
"Dé = un dessin tiré au sort ; une photo se met plus tard, une fois le profil activé. ": "Dado = um desenho escolhido ao acaso; uma foto pode ser colocada depois, quando o perfil for ativado. ",
"{0} : pas d'avatar, l'appli ne le permet pas.": "{0}: sem avatar, o app não permite.",
"✨ Activer": "✨ Ativar",
"✏️ Modifier": "✏️ Alterar",
"🔑 Mot de passe": "🔑 Senha",
"Pour aujourd'hui seulement": "Só por hoje",
"➕ 30 min": "➕ 30 min",
"Désactiver {0} ?\n\nSes comptes sont bloqués mais gardés (historique, « Reprendre la lecture ») ; on peut le réactiver ensuite.": "Desativar {0}?\n\nAs contas ficam bloqueadas mas são mantidas (histórico, “Continuar assistindo”); podem ser reativadas depois.",
"⏸️ Désactiver": "⏸️ Desativar",
"▶️ Réactiver": "▶️ Reativar",
"Supprimer définitivement {0} ?\n\nSes comptes de connexion, de films et de musique sont effacés, avec son historique. Irréversible.": "Excluir {0} para sempre?\n\nAs contas de login, filmes e música são apagadas, com o histórico. Não dá para desfazer.",
"🗑️ Supprimer": "🗑️ Excluir",
"Sous-titres toujours affichés": "Legendas sempre exibidas",
"identifiant": "usuário",
" · profil préparé, pas encore activé": " · perfil preparado, ainda não ativado",
" · désactivé": " · desativado",
"aujourd'hui": "hoje",
" (dont {0} min en plus)": " (incl. {0} min extra)",
" · écoulé": " · esgotado",
"Connexion": "Login",
"Films": "Filmes",
"Musique": "Música",
"👥 L'équipage": "👥 A tripulação",
"Chacun son compte : un identifiant, un mot de passe, ses films, sa musique et sa reprise de lecture. Le mot de passe du capitaine se change par « Mot de passe oublié ? » sur la page de connexion.": "Uma conta por pessoa: um usuário, uma senha, seus próprios filmes, música e “Continuar assistindo”. A senha do capitão é trocada com “Esqueceu a senha?” na página de login.",
"⚠️ Liste incomplète : ": "⚠️ Lista incompleta: ",
"⏳ Lecture des comptes…": "⏳ Lendo as contas…",
"Personne pour l'instant : ajoutez le premier membre de l'équipage.": "Ninguém ainda: adicione o primeiro membro da tripulação.",
"➕ Ajouter quelqu'un": "➕ Adicionar alguém",
"Le prénom (ou le surnom) manque.": "Falta o nome (ou apelido).",
"Prénom trop long, ou avec < >.": "Nome comprido demais, ou com < >.",
"Identifiant : lettres sans accent, chiffres, point, tiret (32 au plus), en minuscules.": "Usuário: letras minúsculas sem acento, algarismos, ponto, hífen (no máximo 32).",
"Cet identifiant est réservé.": "Este usuário é reservado.",
"Cet identifiant est déjà pris.": "Este usuário já está em uso.",
"Année de naissance : quatre chiffres, entre 1900 et {0} (ou vide).": "Ano de nascimento: quatro algarismos, entre 1900 e {0} (ou vazio).",
"8 caractères au moins.": "Pelo menos 8 caracteres.",
"Pas d'espace au début ni à la fin.": "Sem espaço no começo nem no fim.",
"Les deux mots de passe ne sont pas pareils.": "As duas senhas são diferentes.",
"➕ Nouveau membre": "➕ Novo membro",
"✨ Activer un profil": "✨ Ativar um perfil",
"✏️ {0}": "✏️ {0}",
"🔑 Mot de passe de {0}": "🔑 Senha de {0}",
"▶️ Réactiver {0}": "▶️ Reativar {0}",
"Qui": "Quem",
"Mot de passe": "Senha",
"Vérifier": "Conferir",
"Prénom ou surnom": "Nome ou apelido",
"ex. Hélène": "ex.: Helena",
"Affiché dans les applis.": "Exibido nos apps.",
"Identifiant de connexion": "Usuário",
"Ce qu'on tape pour se connecter : en minuscules, sans accent. Le même pour la connexion, les films et la musique.": "O que se digita para entrar: minúsculas, sem acento. O mesmo para login, filmes e música.",
"Changer l'identifiant renomme aussi ses comptes de films et de musique : son historique suit.": "Mudar o usuário também renomeia as contas de filmes e música: o histórico acompanha.",
"Le visage du profil, dans Jellyfin (la télé aussi) et dans Le Pont : un dessin de la galerie (animaux, fantastique, sports, gourmandises…) ou une photo.": "O rosto do perfil, no Jellyfin (inclusive na TV) e no Convés: um desenho da galeria (animais, fantasia, esportes, guloseimas…) ou uma foto.",
"Galerie introuvable : relancer le script.": "Galeria não encontrada: rode o script de novo.",
"🖼️ Changer…": "🖼️ Alterar…",
"🖼️ Choisir…": "🖼️ Escolher…",
"Annuler ce choix": "Desfazer esta escolha",
"Chacun peut aussi le changer lui-même : Le Pont, Mes préférences.": "Cada um também pode mudar sozinho: O Convés, Minhas preferências.",
"Sans choix : un dessin tiré au sort, à changer quand on veut.": "Sem escolha: um desenho escolhido ao acaso, que pode ser trocado quando quiser.",
"Année de naissance (facultatif)": "Ano de nascimento (opcional)",
"ex. 2016": "ex.: 2016",
"Palier fixé par l'année de naissance : vider l'année pour le choisir à la main.": "Nível definido pelo ano de nascimento: apague o ano para escolher à mão.",
"Sans limite": "Sem limite",
"⏱️ Temps d'écran par jour (films et séries)": "⏱️ Tempo de tela por dia (filmes e séries)",
"Compté pendant la lecture seulement (pas en pause), de 4 h du matin à 4 h du matin. Du temps en plus d'un clic sur sa carte (➕ 30 min).": "Contado só durante a reprodução (não na pausa), das 4h às 4h. Tempo extra com um clique no cartão (➕ 30 min).",
"🎬 Laisser finir le film ou l'épisode en cours (conseillé)": "🎬 Deixar terminar o filme ou episódio em andamento (recomendado)",
"Rien n'est coupé en plein milieu ; le suivant ne démarre pas.": "Nada é cortado no meio; o próximo não começa.",
"⏹️ Couper tout de suite": "⏹️ Parar na hora",
"La lecture s'arrête dès que le temps est écoulé, avec un message à l'écran.": "A reprodução para assim que o tempo acaba, com uma mensagem na tela.",
"🦻 Sous-titres toujours affichés": "🦻 Legendas sempre exibidas",
"Pour un membre sourd ou malentendant : ses films et épisodes s'ouvrent avec les sous-titres, même dans sa langue. Les autres membres ne sont pas concernés.": "Para um membro surdo ou com deficiência auditiva: os filmes e episódios dele abrem com legendas, mesmo no próprio idioma. Os outros membros não são afetados.",
"Le « Mode sourds et malentendants » n'est pas activé : seuls les sous-titres fournis avec le film s'afficheront. Il s'active en un clic à la fin de l'assistant (un sous-titre est alors cherché pour chaque film).": "O “Modo para pessoas surdas ou com deficiência auditiva” está desligado: só serão exibidas as legendas que vêm com o filme. Ele pode ser ligado com um clique no fim do assistente (aí uma legenda é buscada para cada filme).",
" Changer aussi le mot de passe": " Mudar também a senha",
"8 caractères au moins. Le même pour la connexion, les films et la musique.": "Pelo menos 8 caracteres. A mesma para login, filmes e música.",
"Encore une fois": "Mais uma vez",
"🎲 En inventer un": "🎲 Inventar uma",
"🙈 Cacher": "🙈 Esconder",
"👁️ Voir": "👁️ Mostrar",
"Enfant : ce mot de passe sert à la connexion et à la musique ; sur la télé, son profil de films s'ouvre sans mot de passe.": "Criança: esta senha serve para login e música; na TV, o perfil de filmes abre sem senha.",
"Un nouveau mot de passe est nécessaire : la musique avait été verrouillée à la désactivation.": "É preciso uma nova senha: a música foi bloqueada ao desativar.",
"Identifiant": "Usuário",
" (avant : {0})": " (antes: {0})",
"📷 photo importée": "📷 foto importada",
"🖼️ dessin choisi": "🖼️ desenho escolhido",
"inchangé": "sem alteração",
"🎲 tiré au sort": "🎲 escolhido ao acaso",
" (né·e en {0}, suit les anniversaires)": " (nascido em {0}, acompanha os aniversários)",
"Temps d'écran": "Tempo de tela",
"par jour": "por dia",
"coupé tout de suite": "parado na hora",
"le film en cours se finit": "o filme em andamento termina",
"sans limite": "sem limite",
"Sous-titres": "Legendas",
"🦻 toujours affichés": "🦻 sempre exibidas",
"comme d'habitude": "como de costume",
"Fait dans les trois applis : connexion (Authentik), films (Jellyfin) et musique (Navidrome). Quelques secondes.": "Feito nos três apps: login (Authentik), filmes (Jellyfin) e música (Navidrome). Alguns segundos.",
"← Retour": "← Voltar",
"Annuler": "Cancelar",
"Créer": "Criar",
"Activer": "Ativar",
"Réactiver": "Reativar",
"Enregistrer": "Salvar",
"Suivant →": "Avançar →",
"✅ C'est fait": "✅ Feito",
"❌ Pas abouti": "❌ Não feito",
"Bienvenue à bord, {0} !": "Bem-vindo a bordo, {0}!",
"Comptes mis à jour : ": "Contas atualizadas: ",
"Identifiant : ": "Usuário: ",
"Mot de passe : ": "Senha: ",
"✅ Copié": "✅ Copiado",
"📋 Copier": "📋 Copiar",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; sur la télé, choisir son profil dans Jellyfin, sans mot de passe.": "Anote e entregue: ela não será mostrada de novo. Entrar pela página de login de sempre; na TV, escolher o perfil no Jellyfin, sem senha.",
"À noter et à donner : il ne sera plus affiché. Se connecter sur la page de connexion habituelle ; dans Jellyfin et Navidrome, le même identifiant et le même mot de passe.": "Anote e entregue: ela não será mostrada de novo. Entrar pela página de login de sempre; no Jellyfin e no Navidrome, o mesmo usuário e a mesma senha.",
"🦻 Chercher aussi un sous-titre pour chaque film ?": "🦻 Buscar também uma legenda para cada filme?",
"Le « Mode sourds et malentendants » installe l'appli Bazarr : elle trouve un sous-titre pour chaque film et épisode, de préférence adapté (bruits, musique, qui parle). Seuls les membres cochés 🦻 les voient d'office. La page Réglages se relance pour l'installer (quelques minutes).": "O “Modo para pessoas surdas ou com deficiência auditiva” instala o app Bazarr: ele encontra uma legenda para cada filme e episódio, de preferência uma adaptada (ruídos, música, quem fala). Só os membros marcados com 🦻 as veem por padrão. A página de configurações roda de novo para instalá-lo (alguns minutos).",
"Activer le mode (puis « Appliquer »)": "Ligar o modo (depois “Aplicar”)",
"pas de réponse": "sem resposta",
"Rien n'est perdu : corriger puis réessayer. Le journal : ": "Nada se perde: corrija e tente de novo. O registro: ",
"← Corriger": "← Corrigir",
"Terminé": "Pronto",
"⏳ Un instant…": "⏳ Um momento…",
"Connexion, films, musique : les comptes se mettent à jour.": "Login, filmes, música: as contas estão sendo atualizadas.",
" · {0} à surveiller": " · {0} para acompanhar",
"✅ Tout est en ordre": "✅ Tudo bem",
"Bilan du {0} · refait chaque matin": "Verificação de {0} · refeita toda manhã",
"Ouvrir la rubrique des réglages concernée": "Abrir a seção de configurações relacionada",
"⚙️ Régler": "⚙️ Configurações",
"Réparation automatique : ": "Reparo automático: ",
"Réparation…": "Reparando…",
"🔧 Réparer": "🔧 Reparar",
"Ne plus signaler cet avertissement, pour un temps ou pour toujours": "Parar de avisar sobre isto, por um tempo ou para sempre",
"🔕 Ignorer": "🔕 Ignorar",
"Ne plus le signaler pendant :": "Parar de avisar por:",
" : ": ": ",
"🔔 Signaler à nouveau": "🔔 Avisar de novo",
"🔍 Le détail : {0} points vérifiés": "🔍 Detalhes: {0} pontos verificados",
" · 🔕 {0} avertissement{1} mis en sourdine": " · 🔕 {0} aviso(s) silenciado(s)",
"🔄 Mises à jour des applis": "🔄 Atualizações dos apps",
"⏳ mise à jour en cours": "⏳ atualização em andamento",
"copie de développement": "cópia de desenvolvimento",
"⬆️ {0} disponible": "⬆️ {0} disponível",
"✅ à jour": "✅ atualizado",
"pas encore vérifié": "ainda não verificado",
"Demander tout de suite à GitHub s'il y a une nouvelle version": "Perguntar agora ao GitHub se há uma versão nova",
"Recherche…": "Verificando…",
"🔎 Vérifier": "🔎 Verificar",
"Version {0}": "Versão {0}",
"vérifié {0}": "verificado {0}",
"Installation de la {0}…": "Instalando {0}…",
"Démarrage…": "Iniciando…",
"↩️ Dernière mise à jour annulée": "↩️ Última atualização desfeita",
"❌ Dernière mise à jour pas aboutie": "❌ Última atualização não concluída",
"✨ Nouveau : {0}": "✨ Novidades: {0}",
"⬆️ Mettre à jour maintenant": "⬆️ Atualizar agora",
"Toutes les nouveautés ↗": "Todas as novidades ↗",
"Sauvegarde d'abord, 10 à 30 minutes, retour tout seul à la version actuelle si ça coince.": "Primeiro um backup, de 10 a 30 minutos, volta automática à versão atual se algo der errado.",
"✅ C'est la dernière version.": "✅ Esta é a versão mais recente.",
"Installée {0}.": "Instalada {0}.",
"🔄 Mise à jour automatique : coupée": "🔄 Atualização automática: desligada",
"Déconseillé : un navire qui ne se met plus à jour garde ses défauts et ses failles.": "Não recomendado: um navio que não se atualiza mais fica com seus bugs e falhas de segurança.",
"une semaine après chaque sortie": "uma semana depois de cada versão",
"un mois après chaque sortie": "um mês depois de cada versão",
"{0} jours après chaque sortie": "{0} dias depois de cada versão",
"La {0} a déjà raté une fois : elle ne sera pas retentée toute seule, cliquez sur « Mettre à jour » quand vous voulez.": "{0} já falhou uma vez: não será tentada de novo automaticamente, clique em “Atualizar” quando quiser.",
"⏸️ Mise à jour automatique en pause jusqu'au {0}": "⏸️ Atualização automática pausada até {0}",
"La {0} attend : elle s'installera la première nuit après la pause.": "{0} está esperando: vai se instalar sozinha na primeira noite depois da pausa.",
"Ensuite, la {0} s'installera la nuit vers le {1}.": "Depois, {0} vai se instalar sozinha à noite por volta das {1}.",
"Ensuite, reprise normale : {0}.": "Depois, volta ao normal: {0}.",
"▶️ Reprendre maintenant": "▶️ Retomar agora",
"1 semaine": "1 semana",
"1 mois": "1 mês",
"3 mois": "3 meses",
"⏸️ Suspendre la mise à jour automatique pendant…": "⏸️ Pausar a atualização automática por…",
"Vous pourrez toujours mettre à jour à la main. Au-delà de quelques semaines, c'est déconseillé.": "Ainda dá para atualizar à mão. Mais do que algumas semanas: não recomendado.",
"jusqu'au {0}": "até {0}",
"🔄 Mise à jour automatique : {0}": "🔄 Atualização automática: {0}",
"Sans rien faire, la {0} s'installera la nuit vers le {1}.": "Se você não fizer nada, {0} vai se instalar sozinha à noite por volta das {1}.",
"La nuit, jamais le dimanche, avec sauvegarde et retour possible.": "À noite, nunca aos domingos, com backup e volta possível.",
"⏸️ Suspendre…": "⏸️ Pausar…",
"Version": "Versão",
" (installée)": " (instalada)",
" (dernière)": " (mais recente)",
"✅ Installée": "✅ Instalada",
"↩️ Revenir à la {0}": "↩️ Voltar para a {0}",
"⬆️ Installer la {0}": "⬆️ Instalar a {0}",
"📜 Autres versions : revenir en arrière": "📜 Outras versões: voltar atrás",
"Version d'avant la dernière mise à jour, gardée sur le serveur : {0}.": "Versão de antes da última atualização, guardada no servidor: {0}.",
"Pas de résumé pour cette version.": "Sem resumo para esta versão.",
"Notes de version complètes": "Notas de versão completas",
"Une sauvegarde est faite d'abord ; si la version choisie échoue, celle en place revient toute seule. Une ancienne version n'a pas forcément cette liste, mais « ⬆️ Mettre à jour » ramène toujours à la dernière.": "Primeiro é feito um backup; se a versão escolhida falhar, a atual volta sozinha. Uma versão mais antiga pode não ter esta lista, mas “⬆️ Atualizar” sempre leva de volta à mais recente.",
"Revenir à ArrMada {0}, plus ancienne que la {1} en place ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script de la {2} tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Les nouveautés venues après la {3} disparaissent. Si elle échoue, la {4} revient toute seule.": "Voltar para o ArrMada {0}, mais antigo que a {1} instalada?\n\nPrimeiro é feito um backup, o download é conferido, depois roda o script da {0} (10 a 30 min; apps fora do ar alguns minutos se preciso). Os recursos adicionados depois da {0} somem. Se falhar, a {1} volta sozinha.",
"Installer ArrMada {0} à la place de la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min). Si elle échoue, la {2} revient toute seule.": "Instalar o ArrMada {0} no lugar da {1}?\n\nPrimeiro é feito um backup, o download é conferido, depois roda o script (10 a 30 min). Se falhar, a {1} volta sozinha.",
"Mettre ArrMada à jour, de la {0} à la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Si la nouvelle version échoue, l'ancienne revient toute seule.": "Atualizar o ArrMada da {0} para a {1}?\n\nPrimeiro é feito um backup, o download é conferido, depois roda o script (10 a 30 min; apps fora do ar alguns minutos se preciso). Se a nova versão falhar, a antiga volta sozinha.",
"Revenir à la version {0} (fichiers et réglages d'avant la dernière mise à jour), puis relancer le script ?": "Voltar para a versão {0} (arquivos e configurações de antes da última atualização) e rodar o script de novo?",
"Automatiques, le dimanche à 4 h. ": "Automático, aos domingos às 4h. ",
"nouvelle image": "imagem nova",
"{0} appli{1} mise{2} à jour": "{0} app(s) atualizado(s)",
"Appli": "App",
"Avant": "Antes",
"Après": "Depois",
"Relancer {0} ?": "Reiniciar {0}?",
"Relancer toutes les applis (deux à cinq minutes de coupure) ?": "Reiniciar todos os apps (dois a cinco minutos fora do ar)?",
"Arrêter qBittorrent tout de suite ?": "Parar o qBittorrent agora mesmo?",
"🧰 Gestes à la demande": "🧰 Ações sob demanda",
"Demande envoyée…": "Pedido enviado…",
"Dernière : {0}": "Último: {0}",
"disque du serveur": "disco do servidor",
"disque USB ": "disco USB ",
"Aucune sauvegarde encore.": "Nenhum backup ainda.",
"💾 Sauvegarde": "💾 Backup",
"Sauvegarder maintenant": "Fazer backup agora",
"🔀 Serveur VPN": "🔀 Servidor VPN",
"Lent ou port fermé : un autre serveur du même pays (1 min de coupure).": "Lento ou porta fechada: outro servidor no mesmo país (1 min fora do ar).",
"Changer de serveur": "Trocar de servidor",
"🧪 Tests complets": "🧪 Testes completos",
"Toute la chaîne avec de vraies œuvres libres (~15 min : le navire repasse en entier, puis ~5 min de tests). Résultat en haut de la page.": "A cadeia inteira com obras livres de verdade (~15 min: o navio inteiro passa de novo, depois ~5 min de testes). Resultado no topo da página.",
"Lancer les tests": "Rodar os testes",
"Relancer le script avec les tests complets (~15 min) ? Les services ne redémarrent que si quelque chose a changé.": "Rodar o script de novo com os testes completos (~15 min)? Os serviços só reiniciam se algo mudou.",
"♻️ Réglages de ce navire": "♻️ As configurações deste navio",
"Pour installer un autre serveur identique (assistant, « Déjà un navire ? »). ⚠️ Mots de passe en clair : effacer après usage.": "Para montar um servidor idêntico (assistente, “Já tem um navio?”). ⚠️ Senhas em texto puro: apague depois de usar.",
"⬇️ Télécharger": "⬇️ Baixar",
"Exporter les réglages": "Exportar as configurações",
"Économe": "Econômica",
"Généreux": "Generosa",
"Go": "GB",
"Estimation, d'après la qualité choisie : film ~1,4 Go en 720p léger, ~1 Go en DVD, ~2,5 Go en 720p, ~5 Go jusqu'en 1080p ; saison de 10 épisodes (~0,35 / 0,8 / 1,5 Go l'épisode) ; album ~350 Mo en FLAC, ~100 Mo en MP3 ; livre ~2 Mo.": "Estimativa pela qualidade escolhida: filme ~1,4 GB em 720p leve, ~1 GB em DVD, ~2,5 GB em 720p, ~5 GB até 1080p; temporada de 10 episódios (~0,35 / 0,8 / 1,5 GB por episódio); álbum ~350 MB em FLAC, ~100 MB em MP3; livro ~2 MB.",
"~{0} films": "~{0} filmes",
"~{0} saisons": "~{0} temporadas",
"~{0} à {1} albums": "~{0} a {1} álbuns",
"~{0} livres": "~{0} livros",
"720p léger": "720p leve",
"qualité DVD": "qualidade DVD",
"jusqu'à 1080p": "até 1080p",
" (réglée à la main)": " (ajustado à mão)",
"films à succès : désactivés": "filmes populares: desligados",
"films à succès notés {0}/10 et plus": "filmes populares com nota {0}/10 ou mais",
"douce": "suave",
"normale": "normal",
"ferme": "firme",
"💽 Disques des médias : {0}": "💽 Discos de mídia: {0}",
"💽 Taille des disques non mesurée": "💽 Tamanho do disco de mídia não medido",
"politique conseillée : ": "política recomendada: ",
" (disques de {0})": " (discos de {0})",
" par prudence": " por segurança",
"ménage quand le disque passe {0} % ({1})": "limpeza quando o disco passa de {0} % ({1})",
" (après « Appliquer »)": " (depois de “Aplicar”)",
"Répartition du disque : {0} % en quotas": "Divisão do disco: {0} % em cotas",
" %": "%",
" · total {0} % ; le reste : marge des téléchargements et du ménage": " · total {0} %; o resto: espaço para downloads e limpeza",
"↺ Valeurs conseillées": "↺ Valores recomendados",
"Politique": "Política",
"Disques": "Discos",
"Qualité": "Qualidade",
"Films à succès": "Filmes populares",
"Ménage": "Limpeza",
"Quotas 🎬/📺/🎵/📖": "Cotas 🎬/📺/🎵/📖",
"moins de 450 Go": "menos de 450 GB",
"450 Go à 2 To": "de 450 GB a 2 TB",
"2 à 4 To": "de 2 a 4 TB",
"4 à 8 To": "de 4 a 8 TB",
"8 To et plus": "8 TB ou mais",
"📋 Comparer les politiques": "📋 Comparar as políticas",
"Doux": "Suave",
"Ferme": "Firme",
"🧹 Intensité : {0}": "🧹 Intensidade: {0}",
" (automatique, politique {0})": " (automática, política {0})",
" — films jamais regardés supprimés au bout de {0} jours, films mal notés (sous {1}/10) supprimés au bout de {2} jours ; {3} suppressions au plus par passage, jamais un film arrivé depuis moins de {4} jours. Un réglage avancé changé à la main l'emporte.": " — filmes nunca assistidos são apagados depois de {0} dias, os mal avaliados (abaixo de {1}/10) depois de {2} dias; no máximo {3} exclusões por passagem, nunca um filme que chegou há menos de {4} dias. Uma configuração avançada alterada à mão prevalece.",
"Mesure au prochain passage du ménage (toutes les 2 heures).": "Medido na próxima passagem de limpeza (a cada 2 horas).",
"inconnu": "desconhecido",
"au-delà de son quota": "acima da cota",
"proche de son quota": "perto da cota",
"dans son quota": "dentro da cota",
" · qualité légère": " · qualidade mais leve",
"Place de chaque sorte": "Espaço de cada tipo",
"disque à {0} % (ménage au-delà de {1} %), mesuré {2}": "disco a {0} % (limpeza acima de {1} %), medido {2}",
"Type de média": "Tipo de mídia",
"Occupé": "Usado",
"Quota": "Cota",
"État": "Estado",
"Adresse relevée au prochain passage du script.": "Endereço lido na próxima execução do script.",
"prêtée par la box (DHCP)": "emprestado pelo roteador (DHCP)",
"fixe, posée par ArrMada": "fixo, definido pelo ArrMada",
"fixe, réglée à la main": "fixo, definido à mão",
"Adresse du serveur : {0}": "Endereço do servidor: {0}",
"box": "roteador",
"carte réseau": "placa de rede",
"L'ancienne adresse {0} répond encore, jusqu'au prochain redémarrage.": "O endereço antigo {0} ainda responde, até a próxima reinicialização.",
"📌 Passer en adresse fixe : {0}": "📌 Passar para um endereço fixo: {0}",
"J'ai compris, ne plus afficher": "Entendi, não mostrar de novo",
"⚠️ La box prête son adresse au serveur : elle peut changer.": "⚠️ O roteador empresta o endereço ao servidor: ele pode mudar.",
"Après une coupure de courant, le serveur peut en recevoir une autre, et la maison ne le trouverait plus (applis des télés, adresses des services). Conseillé : une adresse fixe{0}, ou réserver {1} dans la box (manuel du capitaine, 3.5).": "Depois de uma queda de energia, o servidor pode ganhar outro, e a casa não o encontraria mais (apps da TV, endereços dos serviços). Recomendado: um endereço fixo{0}, ou reservar {1} no roteador (manual do capitão, 3.5).",
"🟢 Inscriptions ouvertes en ce moment : ": "🟢 Inscrições abertas agora: ",
"Souvent pour quelques jours seulement : s'inscrire vite, lire les règles du site (partage minimum, ratio), puis coller sa clé dans le champ du tracker ci-dessous.": "Muitas vezes só por alguns dias: inscreva-se rápido, leia as regras do site (semeadura mínima, ratio), depois cole a sua chave no campo do tracker, abaixo.",
"🔒 Aucune inscription ouverte en ce moment.": "🔒 Nenhuma inscrição aberta agora.",
"{0} trackers vérifiés {1} : {2} {3}, {4} sur invitation": "{0} trackers verificados {1}: {2} abertos, {4} só com convite",
", {0} sans réponse claire": ", {0} incertos",
". Nouvelle vérification toutes les 6 heures ; une ouverture envoie une alerte.": ". Verificados de novo a cada 6 horas; uma abertura envia um aviso.",
"inscriptions ouvertes ↗": "inscrições abertas ↗",
"Ouvertes {0}": "Aberto {0}",
"sur invitation": "só com convite",
"Fermées {0}": "Fechado {0}",
"état inconnu": "estado desconhecido",
"Un nombre, par exemple 1,25.": "Um número, por exemplo 1,25.",
"sans fin tant que le fichier est dans la bibliothèque": "sem fim enquanto o arquivo estiver na biblioteca",
"{0} jours au plus": "no máximo {0} dias",
"aucune": "nenhum",
"Sur mesure": "Personalizado",
"partage minimum {0} jours, puis ratio {1}, {2} ; réserve d'archive {3}": "semeadura mínima de {0} dias, depois ratio {1}, {2}; reserva de arquivo {3}",
" ; torrents gratuits {0} ({1} par jour, {2} Go chacun au plus)": "; torrents gratuitos {0} ({1} por dia, no máximo {2} GB cada)",
"Gardés en premier dans l'archive : {0}.": "Mantidos primeiro no arquivo: {0}.",
"En partage": "Semeadura",
"torrents privés": "torrents privados",
"Envoyé": "Enviado",
"aux autres membres": "a outros membros",
"Reçu": "Recebido",
"téléchargé": "baixado",
"🗃️ Réserve d'archive : {0} copie(s), {1} sur {2}": "🗃️ Reserva de arquivo: {0} cópia(s), {1} de {2}",
", {0} hors réserve (règle commune)": ", {0} fora da reserva (regra comum)",
" — réduite : disque proche du seuil du ménage": " — reduzida: disco perto do limite de limpeza",
"{0} j": "{0} d",
"Ratio du compte {0}": "{0} ratio da conta",
"✏️ Indiquer le ratio du compte": "✏️ Informar o ratio da conta",
"Revenir au ratio calculé sur les torrents du navire": "Voltar ao ratio calculado com os torrents do navio",
"↺ Effacer": "↺ Apagar",
"⚠️ {0} : ratio du compte {1} (indiqué {2}), sous le minimum du site ({3}).": "⚠️ {0}: ratio da conta {1} (informado {2}), abaixo do mínimo do site ({3}).",
"⚠️ {0} : ratio de vos torrents {1}, sous le minimum du site ({2}).": "⚠️ {0}: ratio dos seus torrents {1}, abaixo do mínimo do site ({2}).",
"C'est le ratio des seuls torrents du navire : le compte peut avoir du crédit en plus (bonus, Zen gagnés sur C411, crédit de départ). Lire son ratio sur le site et l'indiquer ici : il remplace ce calcul pendant 30 jours. Pour remonter : laisser partager (politique Généreux ou Archive, réserve d'archive), torrents gratuits et partage croisé.": "É só o ratio dos torrents do navio: a conta pode ter crédito a mais (bônus, Zen ganhos no C411, crédito inicial). Leia o ratio no site e informe aqui: ele substitui este cálculo por 30 dias. Para subir de novo: deixar semear (política Generosa ou Arquivo, reserva de arquivo), torrents gratuitos e semeadura cruzada.",
"{0} : ratio du compte ": "{0}: ratio da conta ",
"{0} (indiqué {1}, gardé 30 jours) ": "{0} (informado {1}, guardado 30 dias) ",
"pas indiqué (seul celui des torrents du navire est connu) ": "não informado (só se conhece o dos torrents do navio) ",
"Règles de vos trackers": "As regras dos seus trackers",
" (relevées le 20/12/2026 ; à vérifier sur chaque site, qui peut les changer)": " (anotadas em 20/12/2026; conferir em cada site, que pode mudá-las)",
"Tracker": "Tracker",
"Partage minimum": "Semeadura mínima",
"Exigé par le site": "Exigida pelo site",
"Puis jusqu'au ratio": "Depois até o ratio",
"Sans fin en bibliothèque": "Sem fim na biblioteca",
"Ratio minimum": "Ratio mínimo",
"Vos torrents": "Seus torrents",
"Particularités": "Particularidades",
"Remettre ce tracker aux valeurs communes": "Voltar este tracker aos valores comuns",
"partage minimum": "semeadura mínima",
"ratio visé": "ratio meta",
"sans fin en bibliothèque": "sem fim na biblioteca",
"automatique (oui)": "automático (sim)",
"automatique (non)": "automático (não)",
"oui": "sim",
"non": "não",
"ratio {0} ({1})": "ratio {0} ({1})",
"partage croisé interdit : pas fait": "semeadura cruzada proibida: não feita",
"Zen": "Zen",
"points de bonus": "pontos de bônus",
"Chaque tracker se règle à part (vide = réglage général ; jamais en dessous de la règle du site), puis « Appliquer ». ↺ remet un tracker au réglage général.": "Cada tracker é ajustado separadamente (vazio = ajuste geral; nunca abaixo da regra do site), depois “Aplicar”. ↺ volta um tracker ao ajuste geral.",
"Pour régler un tracker à part (partage, ratio visé, partage sans fin, comme pour les Zen de C411) : ": "Para ajustar um tracker separadamente (semeadura, ratio meta, semeadura sem fim, como para o Zen do C411): ",
"✏️ Régler chaque tracker": "✏️ Ajustar cada tracker",
"Minimum": "Mínimo",
"Au plus": "No máximo",
"Archive": "Arquivo",
"Gratuits": "Gratuito",
"manque de place": "falta de espaço",
"jamais vu": "nunca assistido",
"vu une fois": "assistido uma vez",
"vu {0} fois": "assistido {0} vezes",
"arrivé aujourd'hui": "chegou hoje",
"arrivé hier": "chegou ontem",
"arrivé il y a {0} jours": "chegou há {0} dias",
"mal noté ({0}/10), jamais vu en {1} jours": "mal avaliado ({0}/10), nunca assistido em {1} dias",
"jamais vu en {0} jours": "nunca assistido em {0} dias",
"tests complets": "testes completos",
"Maintenant": "Agora mesmo",
"Aperçu": "Prévia",
"Mode essai": "Modo teste",
"Ménage lancé à la main": "Limpeza iniciada à mão",
"Ménage automatique": "Limpeza automática",
"{0} titres supprimés, {1} libérés": "{0} títulos excluídos, {1} liberados",
"{0} titre supprimé, {1} libérés": "{0} título excluído, {1} liberados",
"{0} titres partiraient, ≈ {1} gagnés": "{0} títulos sairiam, ≈ {1} ganhos",
"{0} titre partirait, ≈ {1} gagnés": "{0} título sairia, ≈ {1} ganhos",
"rien à supprimer": "nada para excluir",
" · disque rempli à {0} % (le ménage commence à {1} % et s'arrête à {2} %)": " · disco {0} % cheio (a limpeza começa em {1} % e para em {2} %)",
"Voir la liste": "Ver a lista",
"« Aperçu » montre ce que le ménage supprimerait maintenant et la place gagnée, sans rien toucher.": "“Prévia” mostra o que a limpeza excluiria agora e o espaço ganho, sem mexer em nada.",
"{0} remise(s) dans la bibliothèque": "{0} de volta à biblioteca",
"{0} partirai(en)t, {1}": "{0} sairia(m), {1}",
"{0} retirée(s), {1}": "{0} removido(s), {1}",
"{0} attendent la fin de leur partage minimum ({1})": "{0} esperando o fim da semeadura mínima ({1})",
"{0} fichier(s) illisible(s)": "{0} arquivo(s) ilegível(is)",
"Fichiers restés dans les téléchargements, {0} : ": "Arquivos que ficaram nos downloads, {0}: ",
" · {0} fichiers de la bibliothèque vérifiés": " · {0} arquivos da biblioteca verificados",
"🔍 Aperçu": "🔍 Prévia",
"Lancer le ménage": "Iniciar a limpeza",
"Supprimer maintenant {0} élément(s), environ {1} ? Ils ne reviendront pas tout seuls (exclus des listes automatiques, plus surveillés).": "Excluir {0} item(ns) agora, cerca de {1}? Eles não voltam sozinhos (excluídos das listas automáticas, não acompanhados mais).",
"Lancer le ménage maintenant, avec les règles ci-dessous ? Ce qui est supprimé ne reviendra pas tout seul. (Conseil : « Aperçu » d'abord.)": "Iniciar a limpeza agora, com as regras abaixo? O que for excluído não volta sozinho. (Dica: primeiro “Prévia”.)",
"📥 Faire entrer sa collection": "📥 Trazer a sua coleção",
"Des films ou des séries sur un vieux disque ou un ordinateur ? Copiez-les dans le dossier réseau « Arrivages » (\\\\{0}\\Arrivages sous Windows, smb://{1}/Arrivages sur Mac, compte admin) : les films dans « Films », les séries dans « Series ». Puis « Analyser » : le navire reconnaît chaque titre, vous vérifiez, il range.": "Filmes ou séries num disco antigo ou num computador? Copie para a pasta de rede “Arrivages” (\\\\{0}\\Arrivages no Windows, smb://{0}/Arrivages no Mac, conta admin): filmes em “Films”, séries em “Series”. Depois “Analisar”: o navio reconhece cada título, você confere, ele organiza.",
"🔍 Analyser": "🔍 Analisar",
" — déjà dans la bibliothèque": " — já na biblioteca",
"— Le laisser dans « Arrivages » —": "— Deixar em “Arrivages” —",
" · {0} épisode(s)": " · {0} episódio(s)",
"Le nom du fichier ne suffit pas pour être sûr : vérifiez que c'est le bon titre.": "O nome do arquivo não basta para ter certeza: confira se é o título certo.",
"à vérifier": "a conferir",
"Pas reconnu : renommer le fichier « Titre (année) », puis relancer l'analyse.": "Não reconhecido: renomeie o arquivo “Título (ano)” e analise de novo.",
"{0} titre(s) trouvé(s), {1}. Le premier choix est le plus probable ; changez-le si besoin.": "{0} título(s) encontrado(s), {1}. A primeira opção é a mais provável; mude se precisar.",
"📥 Faire entrer {0} titre{1}": "📥 Trazer {0} título(s)",
"Le dossier « Arrivages » n'existe pas encore : il apparaît au prochain « Appliquer ».": "A pasta “Arrivages” ainda não existe: ela aparece no próximo “Aplicar”.",
"Rien trouvé dans « Arrivages » ({0}).": "Nada encontrado em “Arrivages” ({0}).",
"{0} titre(s) resté(s) dans « Arrivages »": "{0} título(s) que ficaram em “Arrivages”",
"films suivis": "filmes acompanhados",
"Paramètres → Général → Clé API": "Settings → General → API Key",
"séries suivies": "séries acompanhadas",
"artistes suivis": "artistas acompanhados",
"comptes et ce que chacun a vu": "contas e o que cada um assistiu",
"Tableau de bord → Clés API → ＋": "Dashboard → API Keys → ＋",
"clé refusée": "chave recusada",
"injoignable (adresse, port, machine éteinte ?)": "inacessível (endereço, porta, máquina desligada?)",
"{0} compte(s)": "{0} conta(s)",
"{0} titre(s)": "{0} título(s)",
"reprise interrompue": "recuperação interrompida",
"{0} compte(s) retrouvé(s), {1} « vu » reposé(s)": "{0} conta(s) associada(s), {1} “assistido” restaurados",
", {0} en attente de leur fichier": ", {0} esperando o arquivo",
" · à créer dans l'Équipage : {0}": " · para criar na Tripulação: {0}",
"{0} ajouté(s), {1} déjà là": "{0} adicionado(s), {1} já estavam",
", {0} raté(s)": ", {0} com falha",
"Adresse de l'ancien {0}": "Endereço do antigo {0}",
"Clé API": "Chave de API",
"Clé API de l'ancien {0} ({1})": "Chave de API do antigo {0} ({1})",
"Remplir l'adresse et la clé d'au moins une appli.": "Preencha o endereço e a chave de pelo menos um app.",
"🧳 Reprendre une installation existante": "🧳 Recuperar uma instalação existente",
"Radarr, Sonarr, Lidarr ou Jellyfin tournaient déjà sur une autre machine ? Donnez leur adresse et leur clé API (l'endroit où la trouver est indiqué sous chaque ligne) : le navire reprend les films, séries et artistes suivis, rapproche les comptes Jellyfin par leur nom et remet « vu » ce que chacun avait vu. Rien n'est effacé ni changé sur l'ancienne machine. Les fichiers eux-mêmes passent par le dossier « Arrivages », juste au-dessus.": "Radarr, Sonarr, Lidarr ou Jellyfin já rodavam em outra máquina? Informe o endereço e a chave de API deles (onde encontrá-la está indicado abaixo de cada linha): o navio recupera os filmes, séries e artistas acompanhados, associa as contas do Jellyfin pelo nome e marca como “assistido” o que cada um tinha assistido. Nada é apagado ou alterado na máquina antiga. Os arquivos em si chegam pela pasta “Arrivages”, logo acima.",
"Aller chercher tout de suite les titres suivis qui manquent (ils se téléchargent : attention à la place sur le disque)": "Buscar já os títulos acompanhados que faltam (eles são baixados: atenção ao espaço em disco)",
"🔌 Tester": "🔌 Testar",
"Reprendre maintenant les listes et ce qui a été vu ? Rien n'est changé sur l'ancienne machine.": "Recuperar agora as listas e o que foi assistido? Nada muda na máquina antiga.",
"🧳 Reprendre": "🧳 Recuperar",
"refusé par {0} (une copie aussi bonne est peut-être déjà là)": "recusado pelo {0} (talvez já exista uma cópia tão boa quanto)",
"plus dans Arrivages": "não está mais em Arrivages",
"aucun épisode reconnu": "nenhum episódio reconhecido",
"fichier refusé": "arquivo recusado",
"import interrompu": "importação interrompida",
"fiche introuvable": "ficha não encontrada",
"Faire entrer {0} titre(s) dans la bibliothèque ? Les fichiers quittent « Arrivages », sont renommés proprement et protégés du ménage automatique. Rien n'est téléchargé.": "Levar {0} título(s) para a biblioteca? Os arquivos saem de “Arrivages”, ganham nomes organizados e ficam protegidos da limpeza automática. Nada é baixado.",
"30 minutes": "30 minutos",
"1 jour": "1 dia",
"2 semaines": "2 semanas",
"pour toujours": "para sempre",
"Éjecter le disque « {0} » ? Ses films et sa musique disparaissent des applis jusqu'à ce qu'il soit rebranché (rien n'est effacé).": "Ejetar o disco “{0}”? Os filmes e a música dele somem dos apps até ele ser conectado de novo (nada é apagado).",
"Éjection de « {0} » en cours…": "Ejetando “{0}”…",
"Adresse du serveur : la nouvelle répond dès la fin du script, l'actuelle jusqu'au prochain redémarrage. Si l'annuaire (DNS) de la box ou d'appareils est réglé sur l'adresse actuelle, le changer ensuite.": "Endereço do servidor: o novo responde assim que o script terminar, o atual até a próxima reinicialização. Se o DNS do roteador ou dos aparelhos estiver configurado com o endereço atual, mude depois.",
"Appliquer {0} modifications ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "Aplicar {0} alterações? O navio vai se atualizar (alguns minutos; os serviços só reiniciam se a alteração os afetar).",
"Appliquer 1 modification ? Le navire va se mettre à jour (quelques minutes ; les services ne redémarrent que si le changement les touche).": "Aplicar 1 alteração? O navio vai se atualizar (alguns minutos; os serviços só reiniciam se a alteração os afetar).",
"Remplir d'abord le chemin du dossier.": "Preencha primeiro o caminho da pasta.",
"Chemin à corriger d'abord.": "Corrija primeiro o caminho.",
"⏳ Recherche en cours…": "⏳ Procurando…",
"🔎 Chercher les partages du réseau": "🔎 Procurar os compartilhamentos da rede",
"une dizaine de secondes": "uns dez segundos",
"{0} trouvé(s), {1}": "{0} encontrado(s), {1}",
"Trouve les dossiers partagés de la maison : NAS, box (Freebox…), ordinateurs.": "Encontra as pastas compartilhadas da casa: NAS, roteador, computadores.",
"Aucun partage trouvé sur le réseau local.": "Nenhum compartilhamento encontrado na rede local.",
"Pas de réseau local (serveur loué ?) : rien à chercher.": "Sem rede local (servidor alugado?): nada a procurar.",
"Utiliser pour": "Usar para",
"Utiliser pour…": "Usar para…",
"ouvert à ": "aberto a ",
"chemin à compléter": "caminho a completar",
"⏳ Essai en cours (jusqu'à une minute)…": "⏳ Testando (até um minuto)…",
"✅ Accès vérifié": "✅ Acesso verificado",
"❌ Accès impossible": "❌ Sem acesso",
"Appliquer": "Aplicar",
"Appliquer ou annuler les modifications en attente, puis changer de langue.": "Aplique ou cancele as alterações pendentes, depois troque o idioma.",
"Aucune modification en attente": "Nenhuma alteração pendente",
"Bilan en cours…": "Verificação em andamento…",
"Caractères non permis.": "Caracteres não permitidos.",
"Changer une option ci-dessus, puis « Appliquer ».": "Mude uma opção acima, depois “Aplicar”.",
"Changé sur cette page": "Alterado nesta página",
"Chargement…": "Carregando…",
"Demande envoyée : vérification puis relance du script…": "Pedido enviado: verificação, depois nova execução do script…",
"Dernière mise à jour,": "Última atualização,",
"Disque USB": "Disco USB",
"Disque interne": "Disco interno",
"Disque du serveur seul. Pour plus de place : rubrique « Plus de place ».": "Só o disco do servidor. Para mais espaço: seção “Mais espaço”.",
"Entre": "Entre",
"et": "e",
"Format attendu : début-fin en heures, ex. 18-24.": "Formato esperado: início-fim em horas, ex.: 18-24.",
"Mise à jour en cours…": "Atualização em andamento…",
"La page se reconnecte toute seule.": "A página se reconecta sozinha.",
"Le bilan se refait chaque matin. Les mises à jour passent le dimanche à 4 h. En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "A verificação é refeita toda manhã. As atualizações chegam no domingo às 4h. Na linha de comando: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"Le script se relance pour les appliquer.": "O script roda de novo para aplicá-las.",
"Le serveur tourne sans écran ni clavier : l'éteindre d'ici avant de le débrancher, de le déplacer ou de partir longtemps. Pour le rallumer : un appui sur le bouton marche du PC, tout redémarre seul en 3 minutes environ.": "O servidor funciona sem tela nem teclado: desligue-o daqui antes de tirá-lo da tomada, mudá-lo de lugar ou viajar por muito tempo. Para ligá-lo de novo: aperte o botão liga do PC, tudo reinicia sozinho em cerca de 3 minutos.",
"Les réglages avancés sont choisis automatiquement.": "As configurações avançadas são escolhidas automaticamente.",
"détails réglés tout seuls, rappelés en gris. Mode Expert pour les changer.": "detalhes ajustados sozinhos, lembrados em cinza. Modo Especialista para mudá-los.",
"Réglé tout seul :": "Ajustado sozinho:",
"réglage avancé": "configuração avançada",
"réglages avancés": "configurações avançadas",
"Réglés tout seuls en mode Automatique. Mode Expert pour les changer.": "Ajustados sozinhos no modo Automático. Modo Especialista para mudá-los.",
"aucun": "nenhum",
"NAS d'appoint": "NAS extra",
"Non envoyé : ": "Não enviado: ",
"Changer ce qu'on veut, puis « Appliquer » : le navire se met à jour tout seul en quelques minutes. Dans le doute, ne rien toucher : tout marche déjà.": "Mude o que quiser, depois “Aplicar”: o navio se atualiza sozinho em alguns minutos. Na dúvida, não mexa em nada: tudo já funciona.",
"Page indisponible : ": "Página indisponível: ",
"Redémarrer le serveur ? Tout est coupé environ 3 minutes, puis revient seul.": "Reiniciar o servidor? Tudo fica fora do ar por cerca de 3 minutos, depois volta sozinho.",
"Revenir à la valeur par défaut (celle écrite dans le script)": "Voltar ao valor padrão (o escrito no script)",
"Réessayer": "Tentar de novo",
"Réglage avancé : masqué en mode Automatique": "Configuração avançada: escondida no modo Automático",
"Réglages du navire": "Configurações do navio",
"Réservé aux administrateurs.": "Só para administradores.",
"Tous les réglages sont visibles ; les réglages avancés sont marqués « avancé ».": "Todas as configurações estão visíveis; as avançadas estão marcadas como “avançada”.",
"Valeur imposée au dernier lancement du script (ligne de commande) : elle l'emporte sur cette page": "Valor imposto na última execução do script (linha de comando): ele prevalece sobre esta página",
"a été personnalisé à la main :": "foi personalizado à mão:",
"ont été personnalisés à la main :": "foram personalizados à mão:",
"annuler": "cancelar",
"avancé": "avançada",
"bilan du": "verificação de",
"démarrage…": "iniciando…",
"imposé au lancement": "imposto na inicialização",
"lecture seule": "somente leitura",
"modification en attente": "alteração pendente",
"modifications en attente": "alterações pendentes",
"modifié ici": "alterado aqui",
"modifiée": "alterada",
"modifiées": "alteradas",
"point en ordre": "ponto em ordem",
"points en ordre": "pontos em ordem",
"remettre par défaut": "restaurar o padrão",
"retour à la valeur par défaut": "volta ao valor padrão",
"réglage avancé personnalisé": "configuração avançada personalizada",
"réglages avancés personnalisés": "configurações avançadas personalizadas",
"tout remettre en automatique": "voltar tudo para o automático",
"« Appliquer » lance la mise à jour du navire (quelques minutes).": "“Aplicar” inicia a atualização do navio (alguns minutos).",
"Étape": "Etapa",
"Éteindre le serveur ? Films, musique, livres et pages d'administration seront coupés pour toute la maison.\n\nPour le rallumer : appuyer sur le bouton marche du PC.": "Desligar o servidor? Filmes, música, livros e páginas de administração ficarão fora do ar para a casa toda.\n\nPara ligá-lo de novo: apertar o botão liga do PC.",
"à corriger": "a corrigir",
"•••••• (inchangé)": "•••••• (sem alteração)",
"← Accueil": "← Início",
"⏏️ Éjecter": "⏏️ Ejetar",
"⏳ Application en cours": "⏳ Aplicando",
"⏳ En attente": "⏳ Aguardando",
"⏳ Le serveur redémarre des services": "⏳ O servidor está reiniciando serviços",
"En ligne de commande : arrmada-doctor-doctor, arrmada-maj, arrmada-navire.": "Na linha de comando: arrmada-doctor-doctor, arrmada-maj, arrmada-navire.",
"⚠️ Erreur d'affichage de la page": "⚠️ Erro ao exibir a página",
" — recharger la page ; si elle revient, la signaler (ArrMada, GitHub).": " — recarregue a página; se voltar a acontecer, avise (ArrMada, GitHub).",
"⏳ Mise à jour en cours : ": "⏳ Atualização em andamento: ",
"🔌 Demande d'extinction envoyée…": "🔌 Pedido de desligamento enviado…",
"🔌 Serveur": "🔌 Servidor",
"🔌 Éteindre": "🔌 Desligar",
"⚠️ Rien n'a été appliqué": "⚠️ Nada foi aplicado",
"⚠️ Toujours « Éjecter » un disque USB avant de le débrancher, et ne jamais toucher à son dossier ArrMada depuis un autre ordinateur : les applis perdraient la trace des films.": "⚠️ Sempre “Ejetar” um disco USB antes de desconectá-lo, e nunca mexer na pasta ArrMada dele a partir de outro computador: os apps perderiam o rastro dos filmes.",
"✅ Réglages appliqués": "✅ Configurações aplicadas",
"✨ Automatique": "✨ Automático",
"🛠️ Expert": "🛠️ Especialista",
"❌ Échec": "❌ Falhou",
"🔄 Demande de redémarrage envoyée…": "🔄 Pedido de reinicialização enviado…",
"🔄 Mode dernière version automatique, pour toutes les applis.": "🔄 Versão mais recente automática, para todos os apps.",
"🔄 Redémarrer": "🔄 Reiniciar",
"🩺 Refaire le bilan": "🩺 Refazer a verificação",
"disque du serveur d'abord": "primeiro o disco do servidor",
"disques ajoutés d'abord": "primeiro os discos adicionados",
"NAS d'abord": "primeiro o NAS",
"le disque le plus libre d'abord": "primeiro o disco mais livre",
"tout sur le NAS": "tudo no NAS",
"✅ branché": "✅ conectado",
"⚪ débranché": "⚪ desconectado",
"⏏️ éjecté : peut être débranché": "⏏️ ejetado: pode ser desconectado",
"❌ injoignable (NAS éteint, adresse ou réseau)": "❌ inacessível (NAS desligado, endereço ou rede)",
"⛔ écriture refusée : le compte du NAS n'a pas le droit d'écrire dans ce dossier": "⛔ escrita recusada: a conta do NAS não pode escrever nesta pasta",
"⛔ pas un dossier dédié : il contient autre chose que des médias d'ArrMada (indiquer un dossier vide)": "⛔ não é uma pasta dedicada: ela contém mais do que mídias do ArrMada (indique uma pasta vazia)",
"Applis": "Apps",
"Tâches de fond": "Tarefas em segundo plano",
"Adresse du serveur": "Endereço do servidor",
"Page d'accueil": "Página inicial",
"Santé des disques": "Saúde dos discos",
"Système": "Sistema",
"Heure": "Horário",
"Mémoire": "Memória",
"Alertes": "Avisos",
"Les applis": "Os apps",
"Internet et VPN": "Internet e VPN",
"Les disques": "Os discos",
"Le serveur": "O servidor",
"Mémoire (RAM)": "Memória (RAM)",
"Adresse IP": "Endereço IP",
"français": "francês",
"allemand": "alemão",
"espagnol": "espanhol",
"italien": "italiano",
"portugais du Brésil": "português do Brasil",
"anglais": "inglês",
"action inconnue": "ação desconhecida",
"adresse ou clé de {0} non valable": "endereço ou chave de {0} inválido",
"appli inconnue": "app desconhecido",
"applis manquantes": "faltam apps",
"aucun titre choisi": "nenhum título escolhido",
"aucune appli en mode dégradé à ce nom": "nenhum app em modo degradado com este nome",
"aucune appli remplie": "nenhum app preenchido",
"avertissement ou durée non permis": "aviso ou duração não permitidos",
"choix manquants": "faltam escolhas",
"choix non permis": "escolha não permitida",
"demande invalide": "pedido inválido",
"disque inconnu ou non éjectable": "disco desconhecido ou não ejetável",
"durée non permise": "duração não permitida",
"export introuvable : le refaire": "exportação não encontrada: refazê-la",
"identifiant invalide": "identificador inválido",
"image invalide": "imagem inválida",
"introuvable": "não encontrado",
"pas de réparation automatique pour ce code": "nenhum reparo automático para este código",
"refusé": "recusado",
"rien à faire": "nada a fazer",
"une mise à jour d'ArrMada est en cours": "uma atualização do ArrMada está em andamento",
"une recherche ou un essai est déjà en cours": "uma busca ou um teste já está em andamento",
"valeur non permise": "valor não permitido",
"version non installable": "versão não instalável",
"Clé API : ": "Chave de API: ",
"Films et séries jusqu'à « {0} ».": "Filmes e séries até “{0}”.",
"Jusqu'à « {0} », films non classés bloqués ; pas de mot de passe dans Jellyfin, plus simple sur la télé.": "Até “{0}”, filmes sem classificação bloqueados; sem senha no Jellyfin, mais simples na TV.",
"Seulement « {0} » ; films non classés bloqués, pas de mot de passe dans Jellyfin.": "Só “{0}”; filmes sem classificação bloqueados, sem senha no Jellyfin.",
"moins de {0} ans": "menos de {0} anos",
"{0} à {1} ans": "de {0} a {1} anos",
"{0} ans et plus": "{0} anos ou mais",
"Le bon palier se choisit tout seul, et change tout seul aux anniversaires ({0} ans ; {1}). Vide : choisir le palier ci-dessous.": "O nível certo é escolhido sozinho e muda sozinho nos aniversários ({0} anos; {1}). Vazio: escolher o nível abaixo.",
"{0} ans": "{0} anos",
"Sur c411.org, page Intégrations API : créer une clé en cochant « Torznab/RSS » et « Profil (lecture) », puis la mettre dans le réglage « C411 : clé API » (rubrique Téléchargements) et « Appliquer ».": "Em c411.org, página Integrações de API: criar uma chave marcando “Torznab/RSS” e “Profil (lecture)”, depois colocá-la no ajuste “C411: chave de API” (seção Downloads) e “Aplicar”.",
"🔑 Votre clé C411 n'a pas le droit « Profil (lecture) » : le vrai ratio du compte et ses Zen ne peuvent pas être lus.": "🔑 Sua chave do C411 não tem o direito “Profil (lecture)”: o ratio real da conta e seus Zen não podem ser lidos.",
"🔑 C411 refuse la clé API (supprimée sur le site, ou mal recopiée).": "🔑 O C411 recusa a chave de API (apagada no site, ou copiada errado).",
" (solde insuffisant)": " (saldo insuficiente)",
"⛔ C411 bloque le téléchargement{0}.": "⛔ O C411 bloqueia o download{0}.",
"Ses téléchargements sont en pause et ses recherches automatiques coupées ; le partage continue et rétablit le compte. Sur le site, les Zen s'échangent aussi contre du crédit (1 Zen = 1 Go).": "Os downloads dele estão em pausa e as buscas automáticas cortadas; o compartilhamento continua e recupera a conta. No site, os Zen também são trocados por crédito (1 Zen = 1 GB).",
"{0} Zen à dépenser": "{0} Zen para gastar",
" ({0} gagnés en tout)": " ({0} ganhos no total)",
"téléchargement bloqué": "download bloqueado",
"téléchargement permis": "download permitido",
"téléchargements gratuits en cours sur le site": "downloads gratuitos em andamento no site",
" ; C411 ne répond pas depuis {0}": "; o C411 não responde desde {0}",
"🇫🇷 Compte C411 : ": "🇫🇷 Conta do C411: ",
"⚠️ {0} : ratio du compte {1} (lu sur le site {2}), sous le minimum du site ({3}).": "⚠️ {0}: ratio da conta {1} (lido no site {2}), abaixo do mínimo do site ({3}).",
"{0} (lu sur le site {1}) ": "{0} (lido no site {1}) ",
" (lu {0}": " (lido {0}",
"ratio du compte {0} ({1} envoyés, {2} reçus, crédit compris)": "ratio da conta {0} ({1} enviados, {2} recebidos, crédito incluído)",
" (dernière lecture réussie {0}": " (última leitura bem-sucedida {0}",
"🎁 Torrents gratuits gardés : {0}, {1} pris sur {2}": "🎁 Torrents gratuitos mantidos: {0}, {1} ocupados de {2}",
"{0} peuvent partir ({1})": "{0} podem sair ({1})",
"aucun ne peut partir : partage minimum en cours": "nenhum pode sair: compartilhamento mínimo em andamento",
"Supprimer maintenant {0} torrents gratuits et leurs fichiers ({1}) ? Leur partage minimum est fait.": "Excluir agora {0} torrents gratuitos e seus arquivos ({1})? O compartilhamento mínimo foi cumprido.",
"🧹 Nettoyer maintenant": "🧹 Limpar agora",
"≈ {0}, place pleine en {1} jours": "≈ {0}, espaço cheio em {1} dias",
"📦 Place à prévoir selon la durée de garde": "📦 Espaço necessário conforme o tempo mantido",
"Durée de garde": "Tempo mantido",
"Place (estimation)": "Espaço (estimativa)",
"Ensuite": "Depois",
"Règle commune du palier": "Regra comum do nível",
"Au moins 3 mois": "Pelo menos 3 meses",
"Au moins 6 mois": "Pelo menos 6 meses",
"Au moins 1 an": "Pelo menos 1 ano",
"retirés après leur partage": "removidos após o compartilhamento",
"Jusqu'à la place pleine": "Até encher o espaço",
"les plus inactifs cèdent la place aux nouveaux": "os mais inativos dão lugar aos novos",
"Toujours (nettoyage à la main)": "Sempre (limpeza manual)",
"place pleine : plus aucun ajout": "espaço cheio: nada mais é adicionado",
"🧹 Tout nettoyer": "🧹 Limpar tudo",
"Catégorie « {0} » : supprimer maintenant {1} torrents gratuits et leurs fichiers ({2}) ? Leur partage minimum est fait.": "Categoria “{0}”: excluir agora {1} torrents gratuitos e seus arquivos ({2})? O compartilhamento mínimo foi cumprido.",
"🧹 Nettoyer": "🧹 Limpar",
"Catégorie": "Categoria",
"Torrents": "Torrents",
"Place prise": "Espaço ocupado",
"Peut partir": "Pode sair",
"🎧 Livres audio et podcasts": "🎧 Audiolivros e podcasts",
"📚 Livres et BD": "📚 Livros e quadrinhos",
"📰 Presse": "📰 Imprensa",
"🎮 Jeux vidéo": "🎮 Videogames",
"💿 Applications": "💿 Aplicativos",
"🎓 Formation": "🎓 Cursos",
"🎤 Clips, concerts et spectacles": "🎤 Clipes, shows e espetáculos",
"⚽ Sport": "⚽ Esporte",
"📡 Émissions TV": "📡 Programas de TV",
"🔞 Adulte": "🔞 Adulto",
"📦 Autre": "📦 Outros",
"🎉 Tout C411 est gratuit en ce moment.": "🎉 Todo o C411 está gratuito neste momento.",
"Mode « catégories variées » activé : les torrents du jour viennent des catégories que vous ne regardez pas.": "Modo “categorias variadas” ativado: os torrents do dia vêm das categorias que você não assiste.",
"Rien n'est compté comme reçu, tout l'envoi compte : le bon moment pour prendre aussi jeux, applications, presse ou sport, et varier le compte.": "Nada conta como recebido e todo o envio conta: a hora certa de pegar também jogos, aplicativos, imprensa ou esporte, e variar a conta.",
"Désactiver": "Desativar",
" Puis « Appliquer » en bas de la page.": " Depois “Aplicar” no fim da página.",
"Choisir ceux qui entrent dans la bibliothèque (Jellyfin). Aucune place en plus, et le partage continue.": "Escolher quais entram na biblioteca (Jellyfin). Sem ocupar mais espaço, e o compartilhamento continua.",
"📥 Vers Jellyfin": "📥 Para o Jellyfin",
"— Ne pas le prendre —": "— Não pegar —",
"Torrent gratuit terminé : il entre sans prendre de place en plus, et reste en partage.": "Torrent gratuito concluído: entra sem ocupar mais espaço e continua compartilhado.",
"🎁 gratuit": "🎁 gratuito",
"🎄 {0} : calendrier de l'Avent": "🎄 {0}: calendário do Advento",
"Un cadeau par jour à ouvrir sur le site (Profile > Gifts) ; un jour manqué est perdu.": "Um presente por dia para abrir no site (Profile > Gifts); um dia perdido não volta.",
"Pensez à ouvrir la case du jour sur le site.": "Lembre-se de abrir a janelinha de hoje no site.",
"Ouvrir le site ↗": "Abrir o site ↗",
"C'est fait pour aujourd'hui": "Feito por hoje",
"Plus cette année": "Não mais este ano",
" (hors sites où vous êtes déjà)": " (fora os sites em que você já está)",
", {0} où vous êtes déjà": ", {0} em que você já está",
"déjà inscrit": "já inscrito",
"🔑 TorrentLeech refuse l'identifiant ou le mot de passe.": "🔑 O TorrentLeech recusa o nome de usuário ou a senha.",
"À corriger dans « Trackers privés » ; prochain essai dans 24 heures sinon.": "Corrija em “Trackers privados”; senão, próxima tentativa em 24 horas.",
"🔑 TorrentLeech demande la double authentification.": "🔑 O TorrentLeech pede a autenticação em duas etapas.",
"Copier le jeton « Alt 2FA Token » de votre profil sur le site dans « Trackers privés ».": "Copie o “Alt 2FA Token” do seu perfil no site em “Trackers privados”.",
"🔎 La page de profil de TorrentLeech a changé : compte illisible.": "🔎 A página de perfil do TorrentLeech mudou: conta ilegível.",
"Les téléchargements ne sont pas touchés ; une mise à jour d'ArrMada réglera la lecture.": "Os downloads não são afetados; uma atualização do ArrMada resolverá a leitura.",
"⚠️ TorrentLeech : {0} « hit and run » sur le compte.": "⚠️ TorrentLeech: {0} “hit and run” na conta.",
"Des torrents retirés trop tôt : les remettre en partage (liste sur le site : Profile > H&R).": "Torrents removidos cedo demais: volte a compartilhá-los (lista no site: Profile > H&R).",
"rien reçu pour l'instant, ratio infini ({0} envoyés)": "nada recebido ainda, ratio infinito ({0} enviados)",
"{0} points TL": "{0} pontos TL",
"aucun « hit and run »": "nenhum “hit and run”",
"classe {0}": "classe {0}",
"🎁 cadeau du jour pris ({0})": "🎁 presente de hoje resgatado ({0})",
" ; TorrentLeech ne répond pas depuis {0}": "; o TorrentLeech não responde desde {0}",
"🌍 Compte TorrentLeech : ": "🌍 Conta TorrentLeech: ",
"Communauté russe": "Comunidade russa",
"Communauté française": "Comunidade francesa",
"Communauté allemande": "Comunidade alemã",
"Communauté espagnole": "Comunidade espanhola",
"Communauté italienne": "Comunidade italiana",
"Communauté brésilienne": "Comunidade brasileira",
"International · livres": "Internacional · livros",
"International · musique": "Internacional · música",
"International": "Internacional",
"Vos comptes": "Suas contas",
"Autres sites : toucher une carte pour ajouter son compte": "Outros sites: toque em um cartão para adicionar sua conta",
"⚠️ il manque : {0}": "⚠️ falta: {0}",
"✏️ à appliquer": "✏️ para aplicar",
"✅ compte renseigné": "✅ conta preenchida",
"🩺 Santé": "🩺 Saúde",
"🗄️ Stockage": "🗄️ Armazenamento",
"⚙️ Réglages": "⚙️ Configurações",
"Bilan": "Verificação",
"état, mises à jour, sauvegarde": "estado, atualizações, backup",
"Serveur": "Servidor",
"redémarrer, éteindre": "reiniciar, desligar",
"Place": "Espaço",
"ce qui est pris, ce qui reste": "o que está ocupado, o que resta",
"Rubriques": "Seções",
"Une nouvelle version attend votre accord : un changement important a été repéré, l'appli reste donc comme elle est. « Installer » s'occupe de tout ; si la nouvelle version ne démarre pas, l'ancienne revient toute seule.": "Uma nova versão aguarda sua aprovação: foi detectada uma mudança importante, então o app fica como está. “Instalar” cuida de tudo; se a nova versão não iniciar, a antiga volta sozinha.",
"{0} : nouvelle version {1}": "{0}: nova versão {1}",
"{0} : nouvelle version disponible": "{0}: nova versão disponível",
"Installée : {0}": "Instalada: {0}",
"⬆️ Installer": "⬆️ Instalar",
"sa façon de démarrer a changé": "a forma de iniciar mudou",
"ses ports réseau ont changé": "as portas de rede mudaram",
"ses dossiers de données ont changé": "as pastas de dados mudaram",
"son compte utilisateur a changé": "a conta de usuário mudou",
"c'est une version majeure, avec souvent des réglages qui changent": "é uma versão principal, muitas vezes com configurações que mudam",
"ses notes de version annoncent un changement à surveiller": "as notas da versão anunciam uma mudança a observar",
"la nouvelle version ne démarrait pas : l'ancienne est revenue, avec ses réglages": "a nova versão não iniciava: a antiga voltou, com suas configurações",
"Installer la nouvelle version de {0} ?\n\nElle attendait votre accord : {1}.\n\nL'appli redémarre pendant 1 à 2 minutes. Si elle ne repart pas, l'ancienne version revient toute seule, avec ses réglages.": "Instalar a nova versão de {0}?\n\nEla aguardava sua aprovação: {1}.\n\nO app reinicia por 1 a 2 minutos. Se não voltar, a versão antiga retorna sozinha, com suas configurações.",
"Un bouton est proposé ? Il suffit. Sinon, les passages en gris sont des commandes à lancer dans un terminal, sur le serveur (manuel du capitaine, 6).": "Há um botão? Ele basta. Senão, as partes em cinza são comandos a executar em um terminal, no servidor (manual do capitão, 6).",
"le reste attend votre accord": "o resto aguarda sua aprovação",
"retour à l'ancienne version pour certaines": "alguns voltaram à versão antiga",
"❌ échec": "❌ falha",
"Mise à jour en attente": "Atualização em espera",
"🎁 Comparer les quantités de torrents gratuits": "🎁 Comparar as quantidades de torrents gratuitos",
"Palier": "Nível",
"Par jour": "Por dia",
"Taille de chacun": "Tamanho de cada um",
"Place sur vos disques": "Espaço nos seus discos",
"Intensif": "Intensivo",
"🚀 C411 est entièrement gratuit : le palier Turbo peut valoir le coup.": "🚀 O C411 está totalmente gratuito: o nível Turbo pode valer a pena.",
"Il fait sauter les limites et le bridage qui préserve la bande passante aux heures de pointe (réglage « Quantité de torrents gratuits », puis « Appliquer »).": "Ele tira os limites e o freio que preserva a banda nos horários de pico (ajuste “Quantidade de torrents gratuitos”, depois “Aplicar”).",
"⚠️ Freeleech terminé, Turbo encore actif : la bande passante n'est plus préservée aux heures de pointe.": "⚠️ Freeleech encerrado, Turbo ainda ativo: a banda não é mais preservada nos horários de pico.",
"qBittorrent : reçus, envoyés, personnes servies": "qBittorrent: baixando, enviando, pessoas atendidas",
"pendant un freeleech": "durante um freeleech",
"Maximum": "Máximo",
"8 à 16 To": "de 8 a 16 TB",
"16 à 32 To": "de 16 a 32 TB",
"32 To et plus": "32 TB ou mais",
"{0} Go au plus": "no máximo {0} GB",
"🔊 Langue des films et des séries": "🔊 Idioma dos filmes e séries",
"{0} (langue du navire)": "{0} (idioma do navio)",
"Version originale : la langue du tournage": "Versão original: o idioma da filmagem",
"La bande son lancée d'office. Si le film ne l'a pas, il joue celle qu'il a. L'autre reste à portée de main pendant la lecture (menu Audio).": "A faixa de áudio que toca automaticamente. Se o filme não a tiver, toca a que houver. A outra fica à mão durante a reprodução (menu Áudio).",
"💬 Sous-titres": "💬 Legendas",
"Seulement si besoin (conseillé)": "Só se necessário (recomendado)",
"Affichés quand on entend une autre langue que celle des sous-titres.": "Aparecem quando se ouve um idioma diferente do das legendas.",
"🦻 Toujours affichés": "🦻 Sempre visíveis",
"Pour un membre sourd ou malentendant, ou pour apprendre une langue.": "Para um membro surdo ou com deficiência auditiva, ou para aprender um idioma.",
"Jamais": "Nunca",
"Le bouton CC permet de les afficher au cas par cas.": "O botão CC permite exibi-las caso a caso.",
"Langue des sous-titres": "Idioma das legendas",
"⚠️ Le réglage « Films et séries avec deux bandes son » (rubrique Films et séries) est coupé : beaucoup de films n'auront que la langue du navire.": "⚠️ A opção “Filmes e séries com duas faixas de áudio” (seção Filmes e séries) está desligada: muitos filmes terão só o idioma do navio.",
"Les prochains films et épisodes sont pris de préférence avec deux bandes son (langue du navire et version originale). Ceux déjà là gardent les leurs.": "Os próximos filmes e episódios são pegos de preferência com duas faixas de áudio (idioma do navio e versão original). Os que já estão aqui ficam com as suas.",
"Langues": "Idiomas",
"version originale": "versão original",
"sans sous-titres": "sem legendas",
"sous-titres toujours affichés ({0})": "legendas sempre visíveis ({0})",
"sous-titres si besoin ({0})": "legendas se necessário ({0})",
"Ratio de chaque tracker": "Ratio de cada tracker",
"Autres sources": "Outras fontes",
"sans effet sur vos trackers": "sem efeito nos seus trackers",
"aucun torrent pour l'instant": "nenhum torrent por enquanto",
"ratio des torrents, visé : {0}": "ratio dos torrents, meta: {0}",
"ratio du compte : {0}": "ratio da conta: {0}",
"{0} torrent(s) · ⬆️ {1} · ⬇️ {2}": "{0} torrent(s) · ⬆️ {1} · ⬇️ {2}"
},
"msg": [
"todos os $1 rodando",
"sem erros",
"nenhuma com falha",
"ativo",
"responde",
"boa",
"na hora certa",
"sincronizada",
"$1 % usado",
"$1 livres",
"atualizado",
"última reinicialização automática em",
"aviso ignorado até",
"nenhuma",
" às $1:$2",
" às $1"
],
"schema": {
"groupes": {
"Famille": {
"groupe": "Família",
"resume": "contas, interface, página de login, tempo, pastas compartilhadas"
},
"Films et séries": {
"groupe": "Filmes e séries",
"resume": "qualidade, versões dubladas, filmes de sucesso"
},
"Musique": {
"groupe": "Música",
"resume": "artistas acompanhados, qualidade, descobertas"
},
"Livres": {
"groupe": "Livros",
"resume": "autores acompanhados"
},
"Sous-titres": {
"groupe": "Legendas",
"resume": "modo para pessoas surdas ou com deficiência auditiva"
},
"Alertes": {
"groupe": "Avisos",
"resume": "avisar os celulares quando algo dá errado, senha esquecida"
},
"Entretien": {
"groupe": "Manutenção",
"resume": "atualizações, reinicialização noturna, backup, testes",
"note": "As ações sob demanda (backup agora, testes completos, trocar de servidor VPN) ficam logo acima; a limpeza dos discos, na aba Armazenamento."
},
"Quotas du disque": {
"groupe": "Cotas de disco",
"resume": "espaço para cada tipo de mídia",
"note": "O espaço ocupado por cada tipo aparece logo abaixo, atualizado a cada 2 horas."
},
"Ménage du disque": {
"groupe": "Limpeza dos discos",
"resume": "abrir espaço: prévia, regras, limpeza à mão"
},
"Plus de place": {
"groupe": "Mais espaço",
"resume": "outros discos, internos ou USB",
"note": "Espaço extra para os downloads novos, somado ao do servidor. A pasta extra num NAS é configurada na seção NAS, logo abaixo."
},
"NAS": {
"groupe": "NAS",
"resume": "coleção já no NAS, pasta extra",
"note": "Coleção: os filmes, séries e músicas já guardados no NAS aparecem nos apps, sem nunca serem alterados ou apagados lá. Pasta extra: uma pasta à parte para onde os downloads novos também podem ir, para ter mais espaço."
},
"VPN des téléchargements": {
"groupe": "VPN dos downloads",
"resume": "provedor e credenciais",
"note": "Os downloads saem por esta VPN, nunca pela conexão da casa. ⭐ = redirecionamento de portas: os torrents compartilham muito melhor. Comparação: manual do capitão, 4.12."
},
"Sites de recherche": {
"groupe": "Sites de busca",
"resume": "sites pesquisados para os downloads",
"note": "A lista de sites públicos se mantém sozinha. Aqui: os sites a manter de qualquer jeito. Contas de trackers privados: próxima seção."
},
"Trackers privés": {
"groupe": "Trackers privados",
"resume": "contas de trackers privados: mais fontes, melhor qualidade",
"note": "Um tracker privado é um site de torrents só por convite, onde se tem uma conta. Nada obrigatório: uma conta num tracker? Cole a chave dele no campo dele, ele é adicionado sozinho. As chaves nunca são mostradas de novo. ⚠️ Nunca compre nem troque um convite: proibido em todo lugar (a cadeia inteira é banida) e muitas vezes golpe. Cada torrent fica semeando pelo menos 14 dias, mais se o site exigir, sem espaço extra: detalhes em Compartilhamento e ratio."
},
"Partage et ratio": {
"groupe": "Compartilhamento e ratio",
"resume": "compartilhar nos trackers privados, manter um bom ratio",
"note": "Um bom ratio sem trapaça: tudo o que é contado foi enviado de verdade. ⚠️ Nunca falsifique uploads (RatioMaster e afins): os trackers percebem cruzando as estatísticas de todos, e banem."
},
"Connexion Internet": {
"groupe": "Conexão com a internet",
"resume": "dar prioridade à casa"
},
"Accès à distance": {
"groupe": "Acesso remoto",
"resume": "assistir fora de casa (Tailscale)"
},
"Réseau": {
"groupe": "Rede",
"resume": "o nome do navio, o endereço do servidor em casa"
},
"Modes": {
"groupe": "Modos",
"resume": "idioma, downloads, obras livres, versão completa ou leve"
}
},
"options": {
"FAMILLE_MEMBRES": {
"label": "Perfis preparados na instalação (Jellyfin e Navidrome)",
"aide": "Um nome (sem acentos nem espaços) e uma idade por pessoa. Perfis criados desativados, uma única vez; remover um não apaga nada. Para criar, ativar ou mudar uma conta: botão “👥 Gerenciar a tripulação” no topo desta seção."
},
"JELLYFIN_PROFILES": {
"label": "Perfis compartilhados do Jellyfin sem senha",
"aide": "Cartões clicáveis na tela inicial do Jellyfin, sem senha. Separados por espaços. Vazio = nenhum."
},
"JELLYFIN_MUSIC": {
"label": "Música também no Jellyfin",
"aide": "Por padrão, a música tem o próprio app (Navidrome)."
},
"LANGUE": {
"label": "Idioma de filmes, séries e aplicativos",
"aide": "O idioma dos filmes, séries, legendas e apps, e da seleção inicial. Cada idioma tem suas rádios e seus canais de TV gratuitos (os do país; nenhum conhecido para o Reino Unido). Autores seguidos e canais do YouTube: seleção francesa ou inglesa; os outros idiomas recebem a inglesa. Uma mudança vale daqui para a frente: o que já está fica como está.",
"choix": {
"fr": "Français: versão francesa, rádios e canais de TV da França, autores em francês",
"de": "Deutsch: dublagem alemã (senão original legendado), rádios e canais de TV alemães",
"es": "Español: dublagem espanhola (senão original legendado), rádios e canais de TV espanhóis",
"it": "Italiano: dublagem italiana (senão original legendado), rádios e canais de TV italianos",
"pt-BR": "Português (Brasil): dublagem brasileira (senão original legendado), rádios e canais de TV brasileiros",
"en": "English: versão em inglês ou original, rádios, canais de TV e autores em inglês"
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
"INTERFACE": {
"label": "Interface da família",
"aide": "O Convés: filmes, séries, música, pedidos e downloads num só lugar, acima dos apps. Clássica: uma aba por app, é preciso saber qual abrir. Cada um pode trocar entre as duas. Não na versão leve.",
"choix": {
"unifie": "Unificada: O Convés, tudo num só lugar, no lugar da página inicial Homer (recomendado)",
"classique": "Clássica: a página inicial Homer, uma aba por aplicativo (O Convés continua disponível à parte)",
"sans": "Sem Convés (nada instalado)"
}
},
"INVITE": {
"label": "Conta de convidado, sem senha (O Convés)",
"aide": "Um botão “Entrar como convidado” na página de login: assistir, ouvir e ler o que já existe, sem pedir nem mudar nada, e nada fica guardado. Para amigos de visita, só em casa."
},
"PONT_LIVRES": {
"label": "Livros no Convés",
"aide": "O Convés é a página onde a família assiste, ouve e lê. A aba Livros do Convés: ler no navegador, enviar ao leitor digital, pedir um livro. Desativada, o Convés só mostra filmes, séries e música; os livros continuam no Calibre-Web."
},
"PONT_MUSIQUE": {
"label": "Música no Convés",
"aide": "A aba Música do Convés: álbuns, artistas, rádios e os cartões do Navidrome e do Lidarr. Desativada, o Convés não mostra mais música; ela continua no Navidrome."
},
"THEME_CONNEXION": {
"label": "Página de login: tema",
"aide": "A aparência da página onde cada um digita nome e senha. Navio: a aparência original do ArrMada. Uma folha de estilo própria colocada à mão no Authentik é mantida.",
"choix": {
"navire": "Navio: mapa do tesouro (atual)",
"brume": "Bruma: claro, suave, lanterna dourada",
"lanterne": "Lanterna: escuro, vidro fumê",
"minuit": "Meia-noite: escuro, azul-noite e violeta suave",
"braise": "Brasa: escuro, antracite e laranja-brasa",
"foret": "Floresta: escuro, verde-musgo e menta",
"oled": "OLED: preto profundo, nenhuma cor",
"epure": "Simples: despojado e neutro",
"aurore": "Aurora: escuro, aurora boreal em movimento, vidro fosco",
"matrix": "Matrix: letras verdes chovendo no preto",
"neige": "Neve: noite de inverno, neve caindo, vidro fosco",
"citrouille": "Abóbora: crepúsculo de outono, folhas caindo"
}
},
"THEME_SAISONS": {
"label": "Página de login: temas sazonais",
"aide": "Neve no Natal, abóboras no Halloween, um peixe no 1º de abril, depois volta ao tema escolhido. Sozinho, durante a noite."
},
"PONT_TORRENT_KIND": {
"label": "Cliente torrent lido pelo Convés",
"aide": "O ArrMada só instala o qBittorrent: ➕ VPN, porta, limpeza, semeadura e *Arr configurados para você. Transmission ou Deluge: ➕ mais leves; ➖ você instala e conecta por conta própria (VPN, Radarr, Sonarr…), O Convés só mostra os downloads deles. Informe então também o endereço dele abaixo.",
"choix": {
"qbittorrent": "qBittorrent: instalado e configurado pelo ArrMada (recomendado)",
"transmission": "Transmission: levíssimo, instalado à parte",
"deluge": "Deluge: leve, extensível, instalado à parte"
}
},
"PONT_TORRENT_URL": {
"label": "Endereço do cliente torrent (outro que não o qBittorrent)",
"aide": "Só para Transmission ou Deluge. Vazio = o qBittorrent do ArrMada."
},
"BOUTON_ACCUEIL": {
"label": "Botão “Voltar ao início” nos apps",
"aide": "Uma pequena aba com a bandeira pirata na borda esquerda dos apps (Jellyfin, Navidrome…) leva de volta à página inicial com um clique."
},
"INVIDIOUS_INSCRIPTIONS": {
"label": "YouTube sem anúncios (Invidious): cadastros abertos",
"aide": "Cada um pode criar uma conta para as próprias inscrições. Desmarque quando as contas da família existirem."
},
"PARTAGE_LIVRES": {
"label": "Pastas de rede “Livres” (depositar livros) e “Bibliothèque” (lê-los)",
"aide": "Uma pasta “Livres” para depositar livros a partir de um computador: eles vão sozinhos para a biblioteca. “Bibliothèque”: todos os livros, organizados por gênero e autor, só leitura. Endereço: \\\\machine.local\\Livres (Windows) ou smb://machine.local/Livres (Mac, Linux), conta admin."
},
"PARTAGE_MUSIQUE": {
"label": "Pasta de rede “Musique” (só leitura, para o VLC)",
"aide": "Toda a música, para abrir num computador (VLC…), sem risco de apagar nada: \\\\machine.local\\Musique (Windows) ou smb://machine.local/Musique (Mac, Linux), conta famille."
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
"AUTO_DOWNLOAD": {
"label": "Downloads automáticos",
"aide": "Filmes de sucesso, álbuns dos artistas acompanhados, livros dos autores acompanhados: chegam sem precisar pedir. Desmarcado: só o que for pedido."
},
"QUOTAS_ACTIFS": {
"label": "Cotas de disco para filmes, séries, música e livros",
"aide": "Cada tipo recebe sua parte do disco. Nada é bloqueado: enquanto houver espaço, um tipo pode ultrapassá-la. Disco cheio: a limpeza começa pelos que passaram da sua parte."
},
"QUOTA_FILMS": {
"label": "🎬 Cota de filmes",
"aide": "Em % do disco de mídia (acompanha o tamanho dele) ou em GB, conforme a unidade abaixo."
},
"QUOTA_SERIES": {
"label": "📺 Cota de séries"
},
"QUOTA_MUSIQUE": {
"label": "🎵 Cota de música"
},
"QUOTA_LIVRES": {
"label": "📖 Cota de livros",
"aide": "Livros pesam quase nada (mil cabem em 1-3 GB): nunca apagados, a cota deles é só indicativa."
},
"STOCKAGE_PROFIL": {
"label": "Armazenamento conforme o tamanho do disco",
"choix": {
"auto": "Automática: conforme o tamanho do disco (recomendado)",
"mini": "Mini: menos de 450 GB (notebook antigo, SSD pequeno)",
"econome": "Econômica: de 450 GB a 2 TB",
"normal": "Normal: de 2 a 4 TB",
"genereux": "Generosa: de 4 a 8 TB",
"archive": "Arquivo: 8 TB ou mais"
},
"aide": "Conforme o tamanho do disco. Disco pequeno: qualidade mais leve, para guardar muitos títulos; disco grande: imagem mais nítida e mais filmes. Ajusta cotas, qualidade e limpeza de uma vez; um valor mudado à mão tem prioridade."
},
"QUOTAS_UNITE": {
"label": "… unidade das cotas",
"aide": "Em %: no máximo 100 no total, recomendado conforme o tamanho do disco (controles ligados: mover um redistribui o resto entre os outros). Em GB: cada cota se ajusta separadamente.",
"choix": {
"%": "% do disco de mídia",
"Go": "GB"
}
},
"QUOTA_ECONOME": {
"label": "Qualidade mais leve perto da cota",
"aide": "Aos 90 % da cota, o que ainda não foi baixado chega mais leve: filmes e séries em qualidade DVD (720p se não houver), música em MP3. Nada já baixado é substituído. Volta à qualidade normal abaixo de 75 %."
},
"QUOTA_MENAGE_FILMS": {
"label": "Limpar os filmes acima da cota",
"aide": "Disco cheio: os filmes só são apagados se estiverem acima da cota (regras acima). Desativado: a limpeza só toca nos filmes quando o disco está crítico."
},
"QUOTA_MENAGE_SERIES": {
"label": "Limpar as séries acima da cota",
"aide": "Disco cheio: primeiro as séries nunca começadas, depois as temporadas vistas há mais de um mês, as mais antigas primeiro. Uma série marcada “classique” no Sonarr nunca é tocada."
},
"QUOTA_MENAGE_MUSIQUE": {
"label": "Limpar a música acima da cota",
"aide": "Disco cheio: álbuns que ninguém ouviu, chegados há mais de 90 dias, nunca os dos artistas seguidos."
},
"QUALITY_ALLOW_1080P": {
"label": "Qualidade de download",
"aide": "Automática: mais leve num disco pequeno (mais filmes em pouco espaço), mais nítida num grande. A qualidade DVD basta numa TV média, num tablet ou num celular. Nunca 4K nem cópias gravadas no cinema.",
"choix": {
"leger": "HD compacto (~1-2,5 GB por filme)",
"sd": "Qualidade DVD (~0,7-1,5 GB por filme)",
"false": "HD 720p (~1,5-4 GB por filme)",
"true": "Full HD 1080p (~4-10 GB por filme)",
"auto": "Automática: conforme o espaço em disco (recomendado)"
}
},
"VF_ONLY": {
"label": "Só versões dubladas",
"aide": "Só versões dubladas no idioma da família; a versão original com legendas é descartada."
},
"TAILLE_FICHIERS": {
"label": "Tamanho máximo dos arquivos",
"choix": {
"auto": "Conforme a política de armazenamento (recomendado)",
"non": "Sem limite: até ~12 GB por filme"
},
"aide": "Automático: disco pequeno, arquivos pequenos. Na Mini, um filme de 2 horas pesa no máximo ~2,6 GB e um episódio ~1 GB; na Econômica, ~4,2 GB por filme; acima disso, sem limite. Os arquivos já presentes ficam."
},
"DEUX_LANGUES": {
"label": "Filmes e séries com duas faixas de áudio",
"choix": {
"auto": "Automático: assim que um membro ouve a versão original ou outro idioma (recomendado)",
"true": "Sempre",
"false": "Nunca"
},
"aide": "Com a mesma qualidade, prefere as versões que contêm o idioma do navio e a versão original: cada um escolhe a sua (👥 Tripulação, etapa Idiomas, ou o menu Áudio durante a reprodução). Arquivos um pouco maiores. O que já está aqui não é baixado de novo."
},
"QUALITE_SECOURS_1080P": {
"label": "1080p se não houver na qualidade escolhida",
"aide": "Último recurso (~4-10 GB por filme), substituído depois pela qualidade escolhida se ela sair. Desativado: esperar, mesmo que nada seja baixado."
},
"SERIES_VO_SECOURS": {
"label": "Séries: versão original legendada se a dublagem demorar",
"aide": "Uma série ainda sem versão dublada passa para a original com legendas, em vez de esperar meses. Assim que a versão dublada sai, ela toma o lugar sozinha."
},
"SERIES_VO_JOURS": {
"label": "… depois de",
"unite": "dias"
},
"PREFER_HEVC": {
"label": "Arquivos mais compactos (HEVC)",
"aide": "~40 % de espaço a menos com a mesma qualidade; roda em todos os aparelhos recentes."
},
"BLOCKBUSTERS_ENABLED": {
"label": "Filmes populares do momento",
"aide": "Filmes populares e muito bem avaliados, adicionados sozinhos. Desativado: nenhum filme chega mais sozinho; os pedidos da família continuam funcionando."
},
"BLOCKBUSTERS_MIN_VOTES": {
"label": "Filmes populares: número mínimo de votos",
"aide": "Mais alto = menos filmes, só os grandes sucessos."
},
"BLOCKBUSTERS_MIN_RATING": {
"label": "Filmes populares: nota mínima (de 10)"
},
"BLOCKBUSTERS_IMDB_POPULAR": {
"label": "Adicionar a lista “IMDb Popular”",
"aide": "Os 100 filmes mais vistos no IMDb, sem filtro: muito volume (disco de 1 TB no mínimo)."
},
"SERIES_POPULAIRES": {
"label": "Séries populares do momento",
"aide": "As séries novas muito populares chegam sozinhas: só a primeira temporada, no máximo 2 por semana. O espaço delas é limitado, e as que ninguém começa vão embora."
},
"SERIES_POPULAIRES_NOTE": {
"label": "Séries populares: nota mínima (de 10)"
},
"SERIES_POPULAIRES_POPULARITE": {
"label": "Séries populares: popularidade mínima (de 100)",
"aide": "Popularidade medida pelo TVmaze. Mais alta = só as séries de que todo mundo fala."
},
"SERIES_POPULAIRES_PAR_SEMAINE": {
"label": "Séries populares: novas séries por semana (no máximo)"
},
"SERIES_POPULAIRES_PLACE": {
"label": "Séries populares: espaço máximo",
"aide": "Em % do disco de mídia ou em GB, conforme a unidade abaixo (em %: no máximo 90). Teto próprio das séries adicionadas sozinhas, dentro da parte das séries (aba Armazenamento). Teto atingido: nenhuma série nova, e a limpeza remove as menos vistas."
},
"SERIES_POPULAIRES_PLACE_UNITE": {
"label": "… unidade",
"choix": {
"%": "% do disco de mídia",
"Go": "GB"
}
},
"SERIES_POPULAIRES_MENAGE": {
"label": "Limpeza das séries populares",
"aide": "Só as séries adicionadas sozinhas (nunca as pedidas). Uma série que ninguém começou vai embora após o prazo abaixo; teto ultrapassado: primeiro as menos vistas. Uma série vista nos últimos 14 dias nunca é apagada."
},
"SERIES_POPULAIRES_JOURS": {
"label": "… apagar uma série que ninguém começou depois de",
"unite": "dias"
},
"TV_FREEBOX": {
"label": "TV ao vivo no Jellyfin (Freebox)",
"aide": "Os canais abertos e a grade de programação no Jellyfin, graças à Freebox. Os outros roteadores não oferecem nada parecido.",
"choix": {
"auto": "Automático: se uma Freebox for detectada",
"false": "Nunca"
}
},
"TV_INTERNET": {
"label": "TV ao vivo pela Internet",
"aide": "Os principais canais gratuitos do país, com logos e grade de programação. Um canal que não responde é removido até o dia seguinte.",
"choix": {
"auto": "Automático: sem Freebox",
"true": "Sempre (além da Freebox)",
"false": "Nunca"
}
},
"TV_INTERNET_TIERS": {
"label": "… incluindo retransmissões de terceiros",
"aide": "Para os canais sem transmissão oficial aberta (na França: TF1, France 2, M6…). Uma transmissão oficial que funciona sempre vem primeiro. Menos estável, e não autorizado pelos canais."
},
"LIDARR_ARTISTS": {
"label": "Artistas acompanhados",
"aide": "Um nome por artista, separados por “|” (barra vertical). Chega a discografia inteira deles."
},
"MUSIQUE_QUALITE_SUIVIS": {
"label": "Qualidade para os artistas seguidos",
"aide": "Nunca 24 bits (alta resolução): 2 a 3 vezes mais pesado, sem diferença audível.",
"choix": {
"flac": "FLAC, qualidade de CD (~300-400 MB por álbum; MP3 320 enquanto isso)",
"mp3": "MP3 de alta qualidade (~80-150 MB por álbum)"
}
},
"MUSIQUE_QUALITE_AUTRES": {
"label": "Qualidade para os outros artistas",
"aide": "Artistas adicionados à mão no Lidarr. MP3: de 256 a 320 kb/s, nunca abaixo.",
"choix": {
"mp3": "MP3 de alta qualidade (~80-150 MB por álbum)",
"flac": "FLAC, qualidade de CD (~300-400 MB por álbum; MP3 320 enquanto isso)"
}
},
"DECOUVERTES": {
"label": "Descobertas musicais",
"aide": "Toda semana, artistas próximos do gosto de cada um e uma playlist pessoal “Découvertes”."
},
"DECOUVERTES_PAR_SEMAINE": {
"label": "Descobertas por pessoa por semana"
},
"AUDIOMUSE": {
"label": "Análise sonora da música (AudioMuse-AI)",
"aide": "Toda noite a música é “ouvida”: “Mix instantâneo” de faixas com som parecido no Navidrome, playlists por humor, busca em texto livre.",
"choix": {
"auto": "Automático: se a máquina aguentar (AVX2, 4 núcleos, 12 GB)",
"true": "Sempre (experimental sem AVX2, lento numa máquina pequena)",
"false": "Nunca"
}
},
"BINDERY_AUTEURS": {
"label": "Autores acompanhados",
"aide": "Um nome por autor, separados por “|” (barra vertical). Os livros deles chegam sozinhos, e os próximos assim que saem. Um autor removido no Bindery não é adicionado de novo."
},
"SOURDS_MALENTENDANTS": {
"label": "Modo para pessoas surdas ou com deficiência auditiva",
"aide": "As legendas são buscadas para cada filme e episódio e exibidas por padrão. Com uma Freebox, os canais de TV existem também em versão legendada. Para uma só pessoa: 👥 Gerenciar a tripulação, caixa “legendas sempre visíveis”."
},
"SOURDS_PROFILS_JELLYFIN": {
"label": "Perfis do Jellyfin com legendas permanentes",
"aide": "Nomes separados por espaços (pelo menos um). Um membro da família se ajusta melhor um por um: 👥 Gerenciar a tripulação (seção Família), caixa “legendas sempre visíveis”; essa configuração tem prioridade."
},
"OPENSUBTITLES_USER": {
"label": "Conta do OpenSubtitles (opcional)",
"aide": "Conta gratuita no opensubtitles.com: muito mais legendas para surdos e ensurdecidos."
},
"OPENSUBTITLES_PASSWORD": {
"label": "Senha do OpenSubtitles"
},
"WHISPER": {
"label": "Legendas escritas pelo servidor (Whisper)",
"aide": "Quando nenhum site tem a legenda, o servidor a escreve sozinho ouvindo o filme. Lento (mais ou menos a duração do filme), sem atrapalhar quem assiste.",
"choix": {
"auto": "Automático: se a máquina aguentar (AVX2, 4 núcleos, 12 GB)",
"true": "Sempre (muito lento numa máquina pequena)",
"false": "Nunca"
}
},
"WHISPER_MODELE": {
"label": "Modelo Whisper",
"choix": {
"auto": "Automático: conforme a máquina",
"base": "base: rápido, aproximado",
"small": "small: bom equilíbrio",
"medium": "medium: preciso, 3 vezes mais lento"
}
},
"ALERTES_NTFY": {
"label": "Avisos nos celulares (app ntfy)",
"aide": "Um nome secreto: os alertas do servidor (pane, disco cheio…) chegam aos celulares inscritos, com o app gratuito ntfy. Vazio = nenhum alerta."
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
"ALERTES_AUTRES": {
"label": "Outros canais: e-mail, Telegram, Discord…",
"aide": "Endereços Apprise separados por espaços, ex. mailto://eu:senha-app@gmail.com ou discord://ID/TOKEN (lista: github.com/caronc/apprise/wiki). Mesmos alertas do ntfy. Não são mais exibidos; “restaurar o padrão” remove todos."
},
"MAJ_SURVEILLEES": {
"label": "Verificar cada nova versão antes de instalá-la",
"aide": "Os apps se atualizam sozinhos. Uma versão arriscada (grande mudança anunciada) aguarda sua aprovação, um clique em Saúde do navio. Um app que não volta a funcionar sempre retorna à versão anterior."
},
"ARRMADA_MAJ_AUTO": {
"label": "Nova versão do ArrMada instalada sozinha",
"aide": "À noite, com rede de proteção: antes um backup, e volta sozinho à versão anterior se algo der errado. Uma semana de espera dá tempo de corrigir uma versão com defeito. Pausa: “⏸️ Pausar” em Saúde do navio. “Nunca” não é recomendado: o navio ficaria com bugs e falhas de segurança.",
"choix": {
"7": "Uma semana após o lançamento (recomendado)",
"30": "Um mês após o lançamento",
"non": "Nunca: eu clico em “Atualizar” (não recomendado)"
}
},
"REDEMARRAGE_AUTO": {
"label": "Reiniciar à noite quando uma correção do sistema exigir",
"aide": "Algumas correções de segurança só funcionam depois de reiniciar. Acontece à noite (3 minutos), nunca durante um filme."
},
"REDEMARRAGE_HEURE": {
"label": "Hora da reinicialização noturna"
},
"SAUVEGARDE_AUTO": {
"label": "Backup automático toda noite (2:30)",
"aide": "Contas, histórico, configurações e livros: tudo o que não dá para baixar de novo (nem filmes nem música). Guardado 7 dias, 4 semanas e 6 meses. ⚠️ Cópia sem código secreto: contém as senhas, guarde o disco onde ela fica como um molho de chaves. Restauração: manual do capitão, 5.3."
},
"SAUVEGARDE_OU": {
"label": "Onde guardá-lo",
"choix": {
"auto": "Automático: disco USB extra, senão NAS extra, senão o disco do servidor",
"usb": "Disco USB extra (disco do servidor se desconectado)",
"nas": "NAS extra (disco do servidor se ele estiver desligado)",
"serveur": "Disco do servidor: protege contra erros, não contra uma pane do disco"
}
},
"SAUVEGARDE_DISTANTE": {
"label": "Segunda cópia fora de casa (opcional)",
"aide": "Contra incêndio ou roubo. Um repositório restic via SFTP (Hetzner Storage Box, outro servidor: autorize a chave dada por arrmada-sauvegarde cle-ssh) ou rest:https://… Criptografado (chave: arrmada-sauvegarde cle, guardada nos backups de casa). Não é mais exibido."
},
"CLEANUP_ENABLED": {
"label": "Limpeza automática quando o disco enche",
"aide": "Quando o disco está quase cheio, filmes e séries são apagados sozinhos: os que ninguém assiste, os mais esquecidos primeiro. O que iria embora aparece com antecedência: aba Armazenamento, “Limpeza dos discos”."
},
"CLEANUP_INTENSITE": {
"label": "Intensidade da limpeza",
"choix": {
"auto": "Automática: conforme a política de armazenamento (recomendado)",
"doux": "Suave: guarda por muito tempo (8 meses sem ser visto, fracasso abaixo de 5/10)",
"normal": "Normal (3 meses sem ser visto, fracasso abaixo de 5,5/10)",
"ferme": "Firme: renova o catálogo (2 meses sem ser visto, fracasso abaixo de 6/10)"
},
"aide": "Disco pequeno: firme, o espaço se renova para caber as novidades. Disco grande: suave, guarda-se. Ajusta os detalhes da limpeza abaixo."
},
"CLEANUP_DRY_RUN": {
"label": "Modo de teste (nada é apagado: a lista aparece no topo desta seção)"
},
"ORPHELINS_MENAGE": {
"label": "Arquivos perdidos nos downloads: organizados, senão removidos",
"aide": "Às vezes ficam arquivos nos downloads sem estar na biblioteca: recolocados no lugar se possível, senão removidos. Nunca antes do fim do compartilhamento exigido por um tracker privado."
},
"FICHIERS_VERIF": {
"label": "Arquivos ilegíveis: encontrados, removidos e buscados de novo",
"aide": "Um arquivo vazio ou danificado é removido, e outra versão é buscada sozinha. Um arquivo que nenhum app acompanha é só sinalizado."
},
"CLEANUP_THRESHOLD_PERCENT": {
"label": "Começar a limpeza acima de",
"unite": "%"
},
"CLEANUP_TARGET_PERCENT": {
"label": "Parar quando voltar abaixo de",
"unite": "%"
},
"CLEANUP_UNWATCHED_ENABLED": {
"label": "Apagar os filmes nunca vistos"
},
"CLEANUP_UNWATCHED_DAYS": {
"label": "… depois de",
"unite": "dias"
},
"CLEANUP_BAD_ENABLED": {
"label": "Apagar os filmes mal avaliados nunca vistos",
"aide": "Seja qual for o espaço: um filme mal avaliado que ninguém assistiu vai embora após o prazo abaixo."
},
"CLEANUP_BAD_RATING_THRESHOLD": {
"label": "… nota abaixo de",
"unite": "/ 10"
},
"CLEANUP_BAD_MAX_AGE_DAYS": {
"label": "… depois de",
"unite": "dias"
},
"CLEANUP_MIN_AGE_DAYS": {
"label": "Nunca um filme chegado há menos de",
"unite": "dias"
},
"CLEANUP_MAX_DELETIONS": {
"label": "Máximo de filmes apagados por passagem"
},
"CLEANUP_CLASSIC_RATING_THRESHOLD": {
"label": "Clássicos protegidos: nota de pelo menos",
"aide": "Um filme ao mesmo tempo bem avaliado e muito votado é um “clássico”: a limpeza nunca toca nele.",
"unite": "/ 10"
},
"CLEANUP_CLASSIC_VOTES_THRESHOLD": {
"label": "Clássicos protegidos: votos de pelo menos"
},
"CLEANUP_CRITICAL_PERCENT": {
"label": "Avisar se o disco continuar cheio acima de",
"aide": "Depois da limpeza completa: alerta nos celulares (seção Alertas).",
"unite": "%"
},
"STOCKAGE_USB": {
"label": "Discos USB extras",
"aide": "Discos rígidos ou SSD externos (nada de pendrives: se desgastariam rápido). Antes crie no disco uma pasta chamada ArrMada, bem no topo (não dentro de outra pasta). ⚠️ Sempre “Ejetar” antes de desconectar (aba Armazenamento, no alto), e não mexa na pasta ArrMada dele a partir de outro computador."
},
"STOCKAGE_NAS": {
"label": "Pasta extra (gravável): mais espaço",
"aide": "Uma pasta só para o ArrMada (nunca a da coleção), onde o servidor pode gravar e apagar. Rede com cabo recomendada. Com NFS: compartilhamento leitura/gravação sem mapeamento (Synology: Squash = “Sem mapeamento”), pasta aberta para gravação a todos. “Testar” verifica a gravação como os apps fazem."
},
"STOCKAGE_NAS_SEUL": {
"label": "Tudo no NAS (o servidor só guarda a configuração)",
"aide": "Filmes, séries e música vão para o NAS; o que já está no servidor é movido aos poucos. Os livros ficam no servidor. NAS desligado: mídia indisponível, nada é apagado."
},
"STOCKAGE_NAS_PLACE": {
"label": "Espaço concedido ao ArrMada no NAS",
"aide": "A limpeza só conta o espaço da mídia do ArrMada, nunca suas fotos ou documentos. 0 = nenhuma limpeza por falta de espaço.",
"unite": "GB"
},
"STOCKAGE_PRIORITE": {
"label": "Onde colocar os arquivos novos",
"aide": "Os arquivos já gravados não se movem. Sem efeito com “Tudo no NAS”.",
"choix": {
"interne": "Primeiro o disco do servidor, depois os discos adicionados (internos, USB), depois o NAS",
"usb": "Primeiro os discos adicionados, internos ou USB (deixa livre o disco do servidor)",
"nas": "Primeiro o NAS, depois os discos adicionados, depois o servidor",
"equilibre": "O disco com mais espaço livre"
}
},
"STOCKAGE_MARGE": {
"label": "Espaço deixado livre em cada disco",
"unite": "GB"
},
"STOCKAGE_DISQUES_INTERNES": {
"label": "Outros discos internos",
"aide": "Os outros discos da máquina (segundo disco de um servidor alugado, um disco colocado dentro do PC) entram na biblioteca: um disco vazio é preparado sozinho, um disco que já contém algo nunca é tocado (a verificação dá o comando para apagá-lo e adicioná-lo). Discos com menos de 120 GB são ignorados."
},
"NAS_FILMS": {
"label": "Coleção: filmes",
"aide": "O mais simples: “🔎 Procurar os compartilhamentos da rede” acima. Senão, o endereço da pasta, por exemplo //nas/compartilhamento/filmes. Vazio = nada."
},
"NAS_SERIES": {
"label": "Coleção: séries",
"aide": "Uma pasta por série."
},
"NAS_MUSIQUE": {
"label": "Coleção: música"
},
"NAS_LIVRES": {
"label": "Coleção: livros (copiados para a biblioteca do navio)",
"aide": "Os originais ficam no NAS; os novos são copiados a cada 10 minutos."
},
"NAS_UTILISATEUR": {
"label": "Nome de usuário do NAS",
"aide": "Conta do NAS. Permissões a dar: leitura nas pastas da coleção; leitura, gravação e exclusão na pasta extra. Vazio = convidado (SMB, se o NAS permitir). Inútil com NFS; obrigatório com SFTP. “Testar”, ao lado de cada pasta, verifica a conta e as permissões e diz o que corrigir."
},
"STOCKAGE_NAS_UTILISATEUR": {
"label": "Pasta extra: outra conta (opcional)",
"aide": "Se a pasta extra for reservada a uma conta diferente da de cima: aqui o nome de usuário e a senha dela. Vazio = a conta de cima. Inútil com NFS."
},
"STOCKAGE_NAS_MOT_DE_PASSE": {
"label": "Senha dessa outra conta",
"aide": "Não é mais exibida. Deixe vazio para mantê-la."
},
"NAS_MOT_DE_PASSE": {
"label": "Senha do NAS",
"aide": "Deixe vazio para manter a atual; não é mais exibida. SFTP sem senha: adicione a chave do servidor no NAS (comando arrmada-nas etat)."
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
"label": "Usuário da VPN",
"aide": "Muitas vezes diferente do e-mail da conta. PIA: p1234567; Proton: nome de usuário “OpenVPN / IKEv2”; NordVPN, Surfshark: “credenciais de serviço” na área do cliente."
},
"VPN_PASSWORD": {
"label": "Senha da VPN"
},
"VPN_REGIONS": {
"label": "Regiões PIA",
"aide": "Perto da França = mais rápido."
},
"VPN_COUNTRIES": {
"label": "Países",
"aide": "Nomes em inglês: Netherlands, Switzerland…"
},
"VPN_PORT_FORWARDING": {
"label": "Encaminhamento de porta",
"aide": "A porta obtida é passada sozinha ao qBittorrent."
},
"VPN_DEBIT_MINI": {
"label": "Velocidade mínima da VPN",
"aide": "Medida a cada 30 min. Abaixo disso, a VPN troca de servidor sozinha (cerca de um minuto de interrupção). 0 = nenhuma verificação.",
"unite": "Mb/s"
},
"PROWLARR_SITES_VOULUS": {
"label": "Sites sempre mantidos",
"aide": "Nomes exatos, como escritos na lista de sites públicos acima."
},
"SITES_AUTRES_LANGUES": {
"label": "Também os sites públicos dos outros idiomas",
"aide": "Adiciona os sites públicos em francês, alemão, espanhol, italiano e português, além dos do idioma das predefinições e do inglês."
},
"PASSE_CLOUDFLARE": {
"label": "Passe Cloudflare (sites que perguntam “você é humano?”)",
"aide": "Abre esses sites num navegador oculto, em nome do Prowlarr. ➕ FlareSolverr: 18 sites de 18 nos testes. ➕ Byparr: leve e rápido; ➖ 16 de 18. Um substitui o outro sem mudar mais nada: experimente o outro se as buscas falharem com frequência.",
"choix": {
"auto": "Automático: Byparr na versão leve, senão FlareSolverr (recomendado)",
"flaresolverr": "FlareSolverr: passa em todo lugar, mas ~530 MB de memória",
"byparr": "Byparr: 4 vezes mais leve (~120 MB) e duas vezes mais rápido, mas bloqueado em alguns sites"
}
},
"C411_API_KEY": {
"label": "🇫🇷 C411: chave de API",
"aide": "Conta C411 obrigatória (só por convite); chave criada em c411.org, página Integrações de API, marcando “Torznab/RSS” e “Profil (lecture)”: o segundo direito mostra o ratio real da conta e seus Zen, e pausa o C411 quando ele bloqueia o download."
},
"TRACKER_TOS": {
"label": "🇫🇷 The Old School: chave de API",
"aide": "Francês, generalista (filmes, séries, música, jogos; ~270.000 torrents), gratuito. Cadastros fechados em 30/11/2026: convite de um membro, ou candidatura durante uma campanha de recrutamento anunciada no site. Chave: perfil > Settings > API."
},
"TRACKER_GENFREE": {
"label": "🇫🇷 Generation-Free: chave de API",
"aide": "Francês, generalista. Perdeu o banco de dados em 2025 e está recomeçando: catálogo ainda modesto. Cadastros fechados em 30/11/2026 (só por convite). Chave: perfil > Settings > API."
},
"TRACKER_ABN": {
"label": "🇫🇷 ABN (Abnormal): chave de API",
"aide": "Francês, filmes e séries de alta qualidade (HD, 4K, áudio francês e MULTi). Cadastros fechados em 30/11/2026 (só por convite). Chave: perfil > API."
},
"TRACKER_HDF": {
"label": "🇫🇷 HD-Forever: chave de API",
"aide": "Francês, só HD e 4K, muito caprichado. Só por convite em 30/11/2026. Chave: perfil > API."
},
"TRACKER_YGG": {
"label": "🇫🇷 YggReborn: passkey",
"aide": "Francês, generalista, herdeiro do YggTorrent: o maior catálogo em francês. Cadastros quando anunciados no site. Passkey: perfil."
},
"TRACKERS_AUTRES_LANGUES": {
"label": "Também os trackers privados dos outros idiomas",
"aide": "Por padrão aparecem só os trackers do idioma das predefinições, mais os internacionais (🌍) e especializados (📚 livros, 🎵 música). Ativado: aparecem também os trackers populares dos outros idiomas, com a bandeira e o idioma a que se destinam: um tracker alemão tem sobretudo versões em alemão, útil para filmes e séries desse país ou para quem fala o idioma. Um tracker já preenchido continua sempre visível."
},
"TRACKERS_INSCRIPTIONS": {
"label": "Avisar sobre cadastros abertos",
"aide": "Avisa quando um tracker privado abre cadastros (muitas vezes por poucos dias) e você não tem conta nele. A situação de cada site aparece abaixo."
},
"TRACKER_SYNDIKAT": {
"label": "🇩🇪 TorrentSyndikat: chave de API",
"aide": "Alemão, generalista (filmes e séries em alemão), um dos maiores de língua alemã. Só por convite. Chave: perfil."
},
"TRACKER_DASUNERWARTETE": {
"label": "🇩🇪 Das Unerwartete: chave de API",
"aide": "Alemão, generalista. Só por convite. Chave: perfil > Settings > API."
},
"TRACKER_HDOLIMPO": {
"label": "🇪🇸 HD-Olimpo: chave de API",
"aide": "Espanhol, filmes e séries em HD (castelhano). Só por convite. Chave: perfil > Settings > API."
},
"TRACKER_TORRENTEROS": {
"label": "🇪🇸 Torrenteros: chave de API",
"aide": "Espanhol, generalista. Só por convite. Chave: perfil > Settings > API."
},
"TRACKER_SHAREISLAND": {
"label": "🇮🇹 ShareIsland: chave de API",
"aide": "Italiano, generalista, o maior de língua italiana. Só por convite. ⚠️ Cross-seeding proibido: o ArrMada não faz lá. Chave: perfil > Settings > API."
},
"TRACKER_ITATORRENTS": {
"label": "🇮🇹 ItaTorrents: chave de API",
"aide": "Italiano, generalista. Só por convite. Chave: perfil > Settings > API."
},
"TRACKER_ASC": {
"label": "🇧🇷 Amigos Share Club: chave de API",
"aide": "Brasileiro, generalista (português dublado e legendado), um dos mais antigos. Só por convite. Chave: perfil > Settings > API."
},
"TRACKER_CAPYBARA": {
"label": "🇧🇷 CapybaraBR: chave de API",
"aide": "Brasileiro, generalista. Só por convite. Chave: perfil > Settings > API."
},
"TRACKER_TORRENTLEECH": {
"label": "🌍 TorrentLeech: nome de usuário",
"aide": "Internacional, generalista, muito rápido, pouco áudio francês. Código de convite obrigatório em 30/11/2026; às vezes abre cadastros. O nome de usuário e a senha do site (sem chave de API)."
},
"TRACKER_TORRENTLEECH_MDP": {
"label": "🌍 TorrentLeech: senha"
},
"TRACKER_TORRENTLEECH_2FA": {
"label": "🌍 TorrentLeech: token Alt 2FA (opcional)",
"aide": "Só se a autenticação em duas etapas estiver ativa na sua conta. É o token fixo do seu perfil no site (“Alt 2FA Token”), não o código de 6 dígitos do celular."
},
"TORRENTLEECH_CADEAUX": {
"label": "🎄 TorrentLeech: abrir sozinho o presente do dia",
"aide": "De 15 de dezembro a 1º de janeiro, o site oferece um presente por dia (crédito de envio, pontos ou dias VIP), perdido se não for aberto. O navio o abre por você, uma vez por dia. As regras do site não falam disso (lidas em 27/12/2026): você decide."
},
"TRACKER_FILELIST": {
"label": "🌍 FileList: nome de usuário",
"aide": "Romeno, generalista, enorme e rápido. Código de convite obrigatório em 30/11/2026."
},
"TRACKER_FILELIST_PASSKEY": {
"label": "🌍 FileList: passkey",
"aide": "No site, página do perfil."
},
"TRACKER_IPTORRENTS": {
"label": "🌍 IPTorrents: cookie de login",
"aide": "Internacional, um dos maiores catálogos. Só por convite. Copie o cookie do navegador depois de entrar (uid=…; pass=…); copie de novo se expirar."
},
"TRACKER_BLUTOPIA": {
"label": "🌍 Blutopia: chave de API",
"aide": "Internacional, filmes e séries em HD/4K, muito exigente com a qualidade. Cadastro livre fechado em 30/11/2026; aberturas ocasionais. Chave: perfil > Settings > API."
},
"TRACKER_AITHER": {
"label": "🌍 Aither: chave de API",
"aide": "Internacional, generalista em HD, comunidade ativa. Só por convite em 30/11/2026; aberturas ocasionais. Chave: perfil > Settings > API."
},
"TRACKER_BEYONDHD": {
"label": "🌍 BeyondHD: chave de API",
"aide": "Internacional, HD e 4K (remux, encodes de referência). Só por convite em 30/11/2026. As duas chaves: perfil > Security."
},
"TRACKER_BEYONDHD_RSS": {
"label": "🌍 BeyondHD: chave RSS"
},
"TRACKER_ONLYENCODES": {
"label": "🌍 OnlyEncodes+: chave de API",
"aide": "Internacional, encodes leves (x265): ideal para um disco pequeno. Só por convite em 30/11/2026; aberturas ocasionais. Chave: perfil > Settings > API."
},
"TRACKER_MAM": {
"label": "📚 MyAnonamouse: mam_id",
"aide": "Livros e audiolivros, o melhor para o Bindery (muito em francês). Entrada por entrevista de admissão (em inglês, no IRC), aberta a todos. Crie uma sessão em Preferences > Security, travada por ASN (o endereço da VPN muda): copie o mam_id dela."
},
"TRACKER_ORPHEUS": {
"label": "🎵 Orpheus: chave de API",
"aide": "Música, muitas vezes em FLAC: o melhor para o Lidarr. Cadastro fechado; entrada por entrevista de admissão (em inglês, no IRC) ou convite. Chave: Settings > API access."
},
"TRACKER_REDACTED": {
"label": "🎵 Redacted: chave de API",
"aide": "Música, a referência mundial. Só por convite em 30/11/2026. Chave: Settings > API access."
},
"RUTRACKER_USER": {
"label": "RuTracker: nome de usuário (opcional)",
"aide": "Site russo, riquíssimo em música e filmes antigos, muitas vezes sem áudio francês."
},
"RUTRACKER_PASSWORD": {
"label": "RuTracker: senha"
},
"PARTAGE_PROFIL": {
"label": "Compartilhamento conforme o tamanho do disco",
"choix": {
"auto": "Automática: conforme o tamanho do disco (recomendado)",
"mini": "Mini: menos de 450 GB (notebook antigo, SSD pequeno)",
"econome": "Econômica: de 450 GB a 2 TB",
"normal": "Normal: de 2 a 4 TB",
"genereux": "Generosa: de 4 a 8 TB",
"archive": "Arquivo: 8 TB ou mais",
"sur_mesure": "Sob medida: cada valor à mão (modo Especialista)"
},
"aide": "Um torrent baixa compartilhando: o que você envia aos outros, dividido pelo que recebeu, é o ratio (1 = tanto dado quanto recebido; os sites privados exigem um mínimo). Quanto mais espaço, mais tempo os torrents ficam compartilhados, e mais o ratio sobe. Compartilhar um arquivo da biblioteca não ocupa espaço a mais. “Sob medida”: tudo se ajusta, no modo Especialista."
},
"PARTAGE_PRIVE_JOURS": {
"label": "Semeadura mínima (trackers privados)",
"aide": "Cada torrent de um tracker privado fica em semeadura pelo menos esse tempo, mesmo com o ratio atingido: a regra “hit and run” da maioria dos trackers (de 3 a 14 dias conforme o site: veja as regras dele).",
"unite": "dias"
},
"PARTAGE_PRIVE_RATIO": {
"label": "Depois compartilhar até o ratio",
"aide": "Passado o tempo mínimo de semeadura, o torrent continua até ter enviado esse múltiplo do seu tamanho.",
"choix": {
"1": "1 (tanto enviado quanto recebido)",
"1.5": "1,5",
"2": "2",
"3": "3",
"5": "5"
}
},
"PARTAGE_PRIVE_JOURS_MAX": {
"label": "Compartilhar no máximo",
"aide": "Para depois desse tempo, mesmo sem atingir o ratio. 0 = sem fim enquanto o arquivo estiver na biblioteca (aí não ocupa espaço a mais): o melhor para o ratio e os pontos de seeding; uma cópia que não está mais na biblioteca para após 30 dias, salvo se houver espaço na reserva de arquivo.",
"unite": "dias"
},
"PARTAGE_ARCHIVE_GO": {
"label": "Reserva de arquivo",
"unite": "GB",
"aide": "Espaço para continuar compartilhando cópias que saíram da biblioteca (filme substituído por uma versão melhor, ou apagado), em vez de apagá-las após 30 dias. Guardadas primeiro: as dos trackers prioritários, depois as menos compartilhadas pelos outros (onde cada envio conta). A reserva encolhe sozinha quando o disco se aproxima do limite de limpeza: um filme da biblioteca nunca é sacrificado por ela. 0 = nenhum arquivo."
},
"PARTAGE_PRIORITAIRES": {
"label": "Trackers guardados primeiro no arquivo",
"aide": "Nome do tracker (ou parte do endereço): c411, blutopia… As cópias deles passam na frente das outras na reserva de arquivo. Por padrão c411, cujos Zen recompensam cada torrent compartilhado."
},
"C411_ZEN": {
"label": "C411: seeding permanente, para ganhar Zen (crédito)",
"choix": {
"auto": "Automático: se o C411 estiver preenchido (recomendado)",
"true": "Sempre",
"false": "Nunca: regras comuns"
},
"aide": "O C411 recompensa o compartilhamento com Zen (crédito de download). Ativado: os torrents do C411 ainda na biblioteca ficam compartilhados permanentemente, sem espaço a mais."
},
"PARTAGE_BONUS": {
"label": "Seeding permanente nos trackers com pontos de bônus",
"choix": {
"auto": "Automático: se um deles estiver preenchido (recomendado)",
"true": "Sempre",
"false": "Nunca: regras comuns"
},
"aide": "Como o C411, muitos trackers privados recompensam o tempo de compartilhamento. Os torrents deles ainda na biblioteca ficam compartilhados permanentemente, sem espaço a mais. Detalhe por tracker: quadro no topo da seção."
},
"TRACKERS_PERSO": {
"label": "Configurações por tracker",
"aide": "São ajustadas na tabela “As regras dos seus trackers”, no modo Especialista."
},
"RATIO_GARDE": {
"label": "Proteção do ratio",
"choix": {
"auto": "Automática: se houver um tracker privado (recomendado)",
"true": "Sempre",
"false": "Nunca"
},
"aide": "Quando um tracker privado bloqueia você (ratio baixo demais), o navio para de buscar nele, busca em outro lugar e compartilha mais nele para subir. As buscas voltam um dia depois."
},
"RATIO_GARDE_ABANDON_H": {
"label": "Download bloqueado devolvido depois de",
"aide": "Um download bloqueado pelo tracker que ainda não recebeu nada é removido após esse prazo, para ser buscado em outro site. Os já começados ficam em pausa e retomam no desbloqueio (um é mantido por tracker, para saber quando ele volta a aceitar).",
"unite": "horas"
},
"RATIO_GARDE_REPRISE_H": {
"label": "As buscas voltam depois do desbloqueio",
"aide": "Prazo entre o desbloqueio do tracker e a volta das buscas automáticas nesse site: uma pequena margem antes de baixar de novo.",
"unite": "horas"
},
"CROSS_SEED": {
"label": "Cross-seeding",
"aide": "Encontra nos seus trackers privados os arquivos que você já baixou e os compartilha lá também: mais envio, nada baixado de novo, nenhum espaço a mais.",
"choix": {
"auto": "Automático: se houver um tracker privado",
"true": "Sempre",
"false": "Nunca"
}
},
"FREELEECH": {
"label": "Torrents gratuitos para o ratio",
"aide": "Pega os torrents gratuitos (“freeleech”) dos trackers privados assim que saem: só conta o envio, o bastante para subir o ratio. Guardados à parte, removidos depois do compartilhamento.",
"choix": {
"auto": "Automático: se houver um tracker privado",
"true": "Sempre",
"false": "Nunca"
}
},
"QBIT_PALIER": {
"label": "Limites do qBittorrent",
"choix": {
"auto": "Automático: segue os torrents gratuitos (recomendado)",
"mini": "Mini",
"econome": "Econômico",
"normal": "Normal",
"genereux": "Generoso",
"archive": "Arquivo",
"intensif": "Intensivo",
"maximum": "Máximo",
"turbo": "Turbo: tudo liberado, inclusive nos horários de pico",
"sur_mesure": "Sob medida: cada valor à mão (modo especialista)"
},
"aide": "Quantos torrents o qBittorrent trata de uma vez e para quantas pessoas envia. “Automático” segue o nível dos torrents gratuitos, reduzido numa linha pequena. “Turbo” tira esses limites e o freio que preserva a banda nos horários de pico: vale a pena durante um freeleech. Um limite alterado no qBittorrent é mantido enquanto o nível não mudar."
},
"QBIT_TELECHARGEMENTS": {
"label": "Downloads de uma vez"
},
"QBIT_ENVOIS": {
"label": "Torrents enviando de uma vez"
},
"QBIT_CONNEXIONS": {
"label": "Conexões no total"
},
"QBIT_SERVIS": {
"label": "Pessoas atendidas de uma vez"
},
"CHASSE_DEMANDE_GO": {
"label": "Caça aos mais pedidos",
"choix": {
"0": "Nunca",
"5": "5 GB por dia",
"10": "10 GB por dia",
"20": "20 GB por dia",
"50": "50 GB por dia"
},
"aide": "O navio procura no C411 arquivos que muita gente espera e quase ninguém oferece, pega alguns pequenos e envia a essas pessoas. Para que serve: enviar mais, ganhar pontos (Zen) e avançar nas conquistas. Em troca, o que é baixado conta: por isso há um máximo por dia, e nada novo se o ratio cair abaixo de 4."
},
"CHASSE_DUREE": {
"label": "Caçar por",
"choix": {
"toujours": "Sem limite",
"3": "3 horas",
"12": "12 horas",
"24": "1 dia",
"48": "2 dias",
"72": "3 dias",
"168": "1 semana"
},
"aide": "A caça fica ativa sem limite ou para sozinha depois do tempo escolhido. Sem efeito se houver uma data em “Caçar até”."
},
"CHASSE_JUSQUA": {
"label": "Caçar até",
"aide": "A caça para sozinha nesta data e hora (a do navio). Esvazie o campo para voltar à duração."
},
"QBIT_NUIT": {
"label": "Turbo à noite",
"choix": {
"auto": "Automático",
"true": "Todas as noites",
"false": "Nunca"
},
"aide": "Fora dos horários de pico (ajuste “Horas de baixo uso (comportas abertas)”), o qBittorrent passa aos limites Turbo e de manhã recupera os do dia. “Automático”: só com limites do qBittorrent automáticos, conexão rápida e pelo menos 8 GB de memória."
},
"FREELEECH_PRIORITE": {
"label": "Prioridade aos trackers em freeleech",
"choix": {
"auto": "Automático: prioridade, outros privados de lado no Turbo (recomendado)",
"prioritaire": "Só prioridade",
"exclusif": "Exclusivo: todos os outros de lado",
"false": "Sem mudança"
},
"aide": "Quando um tracker privado está em freeleech, ele vem primeiro nas buscas; se forem vários, todos. “De lado”: sem busca automática nos outros, a manual continua. Tudo volta ao fim do freeleech."
},
"TURBO_DUREE": {
"label": "Turbo durante",
"choix": {
"non": "Não",
"3": "3 horas",
"12": "12 horas",
"24": "1 dia",
"48": "2 dias",
"72": "3 dias",
"168": "1 semana"
},
"aide": "Ideal nas férias ou numa ausência prevista, quando a conexão quase não é usada para outra coisa. Durante o tempo escolhido tudo fica liberado (torrents gratuitos, limites do qBittorrent, horários de pico); depois o navio volta sozinho aos seus ajustes, que não mudam. Escolher outra duração recomeça a contar de agora. Sem efeito se houver uma data em “Turbo até”."
},
"TURBO_JUSQUA": {
"label": "Turbo até",
"aide": "Ideal nas férias ou numa ausência prevista, quando a conexão quase não é usada para outra coisa. Tudo fica liberado até esta data e hora (a do navio); depois o navio volta sozinho aos seus ajustes. Esvazie o campo para parar."
},
"FREELEECH_PALIER": {
"label": "Quantidade de torrents gratuitos",
"choix": {
"auto": "Automática: conforme o tamanho do disco (recomendado)",
"mini": "Mini: 2 por dia",
"econome": "Econômica: 3 por dia",
"normal": "Normal: 4 por dia",
"genereux": "Generosa: 6 por dia",
"archive": "Arquivo: 10 por dia",
"intensif": "Intensiva: 20 por dia",
"maximum": "Máxima: 40 por dia",
"turbo": "Turbo: 100 por dia, tudo liberado (freeleech)",
"sur_mesure": "Sob medida: cada valor à mão (modo Especialista)"
},
"aide": "Quantos torrents gratuitos pegar, de que tamanho, e o espaço que podem ocupar. Quanto mais houver, mais variadas são as categorias e mais se envia. “Automática” segue o tamanho do disco (ou a política de compartilhamento, se você impôs uma). Detalhe de cada nível: “Comparar as quantidades”, mais acima. Com o espaço cheio, ou o disco quase cheio, nada mais é adicionado. “Turbo” tira os limites, e também o freio que preserva a banda nos horários de pico."
},
"FREELEECH_GO": {
"label": "Espaço para os torrents gratuitos",
"aide": "Acima disso, nada novo é adicionado. Em pausa também quando o disco se aproxima do limite de limpeza.",
"unite": "GB"
},
"FREELEECH_PAR_JOUR": {
"label": "Torrents gratuitos por dia, no máximo"
},
"FREELEECH_TAILLE_MAX": {
"label": "Tamanho de um torrent gratuito, no máximo",
"unite": "GB"
},
"FREELEECH_GARDE": {
"label": "Manter os torrents gratuitos",
"aide": "Por quanto tempo continuar compartilhando os torrents gratuitos. Nunca removidos antes do tempo mínimo. “Sempre”: com o espaço cheio, nada mais é adicionado; a limpeza, de tudo ou por categoria (mais acima), o libera. Espaço necessário para cada duração: tabela mais acima.",
"choix": {
"auto": "Regra comum do nível: compartilhamento mínimo, depois ratio desejado",
"90": "Pelo menos 3 meses",
"180": "Pelo menos 6 meses",
"365": "Pelo menos 1 ano",
"place": "Até encher o espaço, depois saem os mais inativos",
"toujours": "Sempre: só limpeza manual"
}
},
"C411_GRATUITS_VARIES": {
"label": "C411 todo gratuito: variar as categorias",
"aide": "Quando todo o C411 está gratuito (detectado sozinho, verificado a cada 15 minutos), pega os torrents do dia nas categorias que você não assiste (jogos, aplicativos, esporte, imprensa, espetáculos...), uma de cada antes de repetir. Vantagens: nada conta como recebido e todo o envio conta, então o ratio e os Zen sobem sem risco; a conta se diversifica; os mais procurados vêm primeiro. Em troca: um pouco de espaço e de banda, nos limites definidos aqui. Volta ao normal sozinho no fim. Precisa da chave de API do C411 com a permissão “Profil (lecture)”. Não execute jogos nem aplicativos: ninguém os verificou.",
"choix": {
"false": "Não: os primeiros a sair",
"true": "Sim"
}
},
"CONTENU_ADULTE": {
"label": "Conteúdo adulto",
"aide": "A biblioteca nunca pega conteúdo adulto (só filmes, séries, música e livros). Já os torrents gratuitos pegam o que o tracker oferece, conteúdo adulto incluído: invisíveis nos apps, só servem para o ratio. “Em todo lugar” também os afasta dos torrents gratuitos (categoria adulta do tracker, e nomes com XXX).",
"choix": {
"bibliotheque": "Excluído só da biblioteca",
"partout": "Excluído em todo lugar, torrents gratuitos incluídos"
}
},
"DEBIT_PRIORITE": {
"label": "A casa primeiro",
"aide": "Os torrents só usam uma parte da linha nas horas em que a casa a usa.",
"choix": {
"auto": "Automático (só conexões pequenas)",
"true": "Sempre",
"false": "Nunca"
}
},
"DEBIT_SEUIL_DESCENTE": {
"label": "Conexão pequena: download abaixo de",
"unite": "Mb/s"
},
"DEBIT_SEUIL_MONTEE": {
"label": "Conexão pequena: upload abaixo de",
"unite": "Mb/s"
},
"DEBIT_HEURES_CREUSES": {
"label": "Horas de baixo uso (comportas abertas)"
},
"DEBIT_HEURES_CHARGEES_SEMAINE": {
"label": "Horas de pico durante a semana"
},
"DEBIT_HEURES_CHARGEES_WEEKEND": {
"label": "Horas de pico no fim de semana"
},
"DEBIT_PART_CHARGEES": {
"label": "Parte dos torrents nas horas de pico",
"unite": "%"
},
"DEBIT_PART_NORMALES": {
"label": "Parte dos torrents no resto do tempo",
"unite": "%"
},
"APPAREILS_OUBLI_JOURS": {
"label": "Aparelhos ausentes: tirá-los da lista depois de",
"choix": {
"30": "📅 Um mês (recomendado)",
"90": "Três meses",
"7": "Uma semana",
"0": "Nunca: guardar tudo"
},
"aide": "Página Aparelhos: um aparelho que não aparece mais (celular antigo, convidado de passagem) some sozinho da lista. Se ele voltar, é classificado de novo como um novo. Os aparelhos bloqueados à mão continuam sempre bloqueados, e o aparelho de administração nunca é removido."
},
"NAVIRE": {
"label": "O nome do navio",
"aide": "Um navio da frota ou qualquer outro nome; número opcional (blackpearl02) para um segundo navio. Mudar o nome muda os endereços do navio."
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
"IP_PASSERELLE": {
"label": "Gateway (o roteador)",
"aide": "Vazio: o de hoje, o roteador."
},
"IP_DNS": {
"label": "Servidores DNS do próprio servidor",
"aide": "Vazio: os que o roteador dá hoje. Separados por espaços, no máximo 3. O servidor não usa o próprio Pi-hole: precisa conseguir iniciar sem ele."
},
"AVERT_IP_VU": {
"label": "Aviso sobre o endereço dado pelo roteador: lido",
"aide": "Marcado (botão “Entendi” do aviso): não aparece mais. Desmarcado: volta a aparecer."
},
"TAILSCALE_ENABLED": {
"label": "Acesso remoto (Tailscale)",
"aide": "Abrir as páginas do servidor fora de casa, pelos aparelhos da sua conta Tailscale (app gratuito em cada aparelho), sem abrir nada no roteador."
},
"TAILSCALE_PASSERELLE_NAS": {
"label": "Compartilhar o armazenamento desta instância com um segundo ArrMada",
"aide": "Para que serve: outro ArrMada, na casa de um parente ou num servidor alugado, grava seus filmes no armazenamento daqui, via Tailscale, sem comprar um disco lá. Um só ArrMada? Deixar vazio. Caso contrário, informar o endereço do dispositivo de armazenamento na rede da casa (ex. 192.168.1.20); os discos instalados neste servidor não são compartilhados. O outro ArrMada precisa estar ligado à mesma conta do Tailscale; só se abrem os compartilhamentos de arquivos (SMB, NFS, SFTP), nada mais da casa. Rota a aprovar uma vez no console do Tailscale, exceto com uma chave permanente. Passo a passo: manual do capitão, 3.7."
},
"TAILSCALE_AUTHKEY": {
"label": "Chave do Tailscale",
"aide": "Recomenda-se uma chave permanente (começa com tskey-client-): manual do capitão, 3.7. Não é mais mostrada."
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
"CATALOGUE_LIBRE": {
"label": "Obras livres de direitos, adicionadas aos poucos",
"aide": "Filmes em domínio público (catálogo WikiFlix), música Creative Commons e clássicos da literatura, adicionados aos poucos, os mais conhecidos primeiro. 100 % legal, sem conta, sem VPN."
},
"CATALOGUE_LIBRE_GO": {
"label": "Espaço para as obras livres",
"aide": "O catálogo para nesse tamanho, e sempre antes de o disco encher (nunca a ponto de disparar a limpeza).",
"unite": "GB"
},
"CATALOGUE_FILMS": {
"label": "🎬 Filmes livres",
"aide": "Filmes de domínio público (WikiFlix). Desmarcado: os já presentes são removidos, nenhum novo é adicionado."
},
"CATALOGUE_MUSIQUE": {
"label": "🎵 Música livre",
"aide": "Álbuns Creative Commons, no Navidrome (pasta Libre). Desmarcado: removidos, nada mais é adicionado."
},
"CATALOGUE_LIVRES": {
"label": "📖 Livros livres",
"aide": "Clássicos de domínio público (Project Gutenberg), no Calibre-Web. Desmarcado: removidos, nada mais é adicionado."
},
"DEMO_MODE": {
"label": "Pequena seleção de obras livres na hora (demo, ~1,7 GB)",
"aide": "Algumas obras em domínio público, colocadas na instalação para descobrir o navio na hora. Desativar apaga essas obras (só elas). ⚖️ Fora as obras livres, o ArrMada não fornece nenhuma obra: só você escolhe o que sobe a bordo, e baixar uma obra protegida sem a autorização dos titulares dos direitos é ilegal, mesmo com VPN."
},
"E2E_TESTS": {
"label": "Testes completos a cada instalação (~5 min)",
"aide": "Verifica a VPN, um torrent, Jellyfin, Navidrome, Calibre-Web e Invidious com obras livres de verdade, apagadas depois. YouTube: no máximo uma tentativa por dia, e nenhuma depois de uma bem-sucedida até que o MeTube ou o Invidious mude. Sob demanda: botão “Testes completos” da aba Saúde do navio."
},
"ORCHESTRATION": {
"label": "Como os apps são iniciados",
"choix": {
"quadlet": "Cada app inicia e se conserta sozinho (Quadlet, recomendado)",
"compose": "Todos juntos, do jeito antigo (podman-compose, para quem conhece Docker)"
},
"aide": "Quadlet ➕ o systemd inicia os apps em ordem, reinicia sozinho o que parou, conserta sozinho a VPN e seus passageiros em uns vinte segundos, e mantém um registro por app; é o caminho que o Podman segue. ➖ Mais recente no ArrMada; um “podman stop” digitado à mão é desfeito na hora (use arrmada-appli). podman-compose ➕ testado em todas as versões do ArrMada, comandos familiares a quem usa Docker. ➖ Projeto pouco mantido; um app parado ou uma VPN reiniciada espera a salvaguarda (cerca de um minuto). A troca para e reinicia todos os apps (~5 min), nada se perde. Sem Quadlet (Debian 12): podman-compose de qualquer forma."
}
}
},
"bilan": {
"ne répond pas (pas de réponse en 60 s) : état des applis et du VPN inconnu": "não responde (sem resposta em 60 s): estado dos apps e da VPN desconhecido",
"en erreur (code {0}) : état des applis et du VPN inconnu": "com erro (código {0}): estado dos apps e da VPN desconhecido",
"su - {0} -c 'podman ps' ; si rien ne vient : arrmada-appli restart tout, ou redémarrer le serveur": "su - {0} -c 'podman ps' ; se nada aparecer: arrmada-appli restart tout, ou reiniciar o servidor",
"{0} sur {1} à l'arrêt ou malade(s) : {2}": "{0} de {1} parados ou com problema: {2}",
"voir pourquoi : su - {0} -c 'podman logs --tail 40 {1}' ; relancer tout : arrmada-appli restart tout": "ver por quê: su - {0} -c 'podman logs --tail 40 {1}' ; reiniciar tudo: arrmada-appli restart tout",
"en cours de démarrage : {0}": "iniciando: {0}",
"attendre 2 minutes puis relancer le bilan": "esperar 2 minutos e refazer a verificação",
"les {0} tournent": "os {0} estão rodando",
"en échec : {0}": "com falha: {0}",
"lire l'erreur : journalctl -u {0} -n 30 ; elles réessaient seules à leur prochain passage": "ler o erro: journalctl -u {0} -n 30 ; elas tentam de novo sozinhas na próxima passagem",
"lire l'erreur : su - {0} -c 'journalctl --user -u {1} -n 30' ; elles réessaient seules à leur prochain passage": "ler o erro: su - {0} -c 'journalctl --user -u {1} -n 30' ; elas tentam de novo sozinhas na próxima passagem",
"aucune en échec": "nenhuma com falha",
"coupé : les téléchargements et les recherches sont arrêtés (c'est voulu, pour ne pas exposer la maison)": "cortada: downloads e buscas estão parados (é de propósito, para não expor a casa)",
"su - {0} -c 'podman logs --tail 30 gluetun' (identifiants, abonnement, serveur) ; Réglages > VPN des téléchargements": "su - {0} -c 'podman logs --tail 30 gluetun' (credenciais, assinatura, servidor) ; Configurações > VPN dos downloads",
"actif, mais qBittorrent n'atteint pas Internet": "ativa, mas o qBittorrent não alcança a internet",
"su - {0} -c 'systemctl --user start vpn-voisins'": "su - {0} -c 'systemctl --user start vpn-voisins'",
"FUITE : qBittorrent sort avec l'adresse de la maison ({0})": "VAZAMENTO: o qBittorrent sai com o endereço da casa ({0})",
"arrêter qBittorrent tout de suite : arrmada-appli stop qbittorrent, puis relancer le script": "parar o qBittorrent já: arrmada-appli stop qbittorrent, depois rodar o script de novo",
"actif (adresse {0}), mais pas de port redirigé : partage des torrents ralenti": "ativa (endereço {0}), mas sem porta encaminhada: compartilhamento dos torrents mais lento",
"réparé tout seul en 30 min au plus (vpn-debit) ; sinon : su - {0} -c '{1}/scripts/vpn-debit.sh changer'": "se conserta sozinha em no máximo 30 min (vpn-debit) ; senão: su - {0} -c '{1}/scripts/vpn-debit.sh changer'",
"actif, adresse vue d'Internet {0} (maison : {1}), port redirigé {2}": "ativa, endereço visto da internet {0} (casa: {1}), porta encaminhada {2}",
"actif, adresse vue d'Internet {0} (maison : {1})": "ativa, endereço visto da internet {0} (casa: {1})",
"actif, adresse vue d'Internet {0}, port redirigé {1}": "ativa, endereço visto da internet {0}, porta encaminhada {1}",
"actif, adresse vue d'Internet {0}": "ativa, endereço visto da internet {0}",
"refuse les téléchargements : « {0} » (le partage continue, et c'est lui qui rétablit le compte)": "recusa os downloads: “{0}” (o compartilhamento continua, e é ele que restabelece a conta)",
"voir le détail sur le site du tracker ; Réglages > Partage et ratio : garder le partage minimum, le partage croisé et les torrents gratuits": "ver os detalhes no site do tracker ; Configurações > Compartilhamento e ratio: manter o seeding mínimo, o cross-seeding e os torrents gratuitos",
"ne répond pas à son adresse locale": "não responde no endereço local",
"su - {0} -c 'podman logs --tail 30 {1}'": "su - {0} -c 'podman logs --tail 30 {1}'",
"signale : {0}": "informa: {0}",
"page {0} > System > Status (lien « wiki » à côté de chaque message)": "página {0} > System > Status (link “wiki” ao lado de cada mensagem)",
"aucune erreur": "nenhum erro",
"a changé ({0} → {1}) : les adresses *.{2} ne marchent plus": "mudou ({0} → {1}): os endereços *.{2} não funcionam mais",
"réserver {0} dans la box pour ce serveur et redémarrer, ou relancer le script": "reservar {0} no roteador para este servidor e reiniciar, ou rodar o script de novo",
"ne répond pas : les appareils de la maison n'ouvrent plus rien": "não responde: os aparelhos da casa não abrem mais nada",
"ne répond pas pour les noms d'Internet : les appareils de la maison n'ouvrent plus rien": "não responde para os nomes da internet: os aparelhos da casa não abrem mais nada",
"répond ({0} → {1})": "responde ({0} → {1})",
"répond": "responde",
"ne répond pas (code {0})": "não responde (código {0})",
"su - {0} -c 'podman logs --tail 30 traefik'": "su - {0} -c 'podman logs --tail 30 traefik'",
"{0} % utilisés, {1} libres : les applis vont s'arrêter": "{0} % usado, {1} livres: os apps vão parar",
"{0} % utilisés, {1} libres": "{0} % usado, {1} livres",
"Réglages > Ménage du disque, ou Plus de place": "Configurações > Limpeza dos discos, ou Mais espaço",
"sauvegarder tout de suite (doc 5.3), puis changer le disque": "fazer backup já (manual 5.3), depois trocar o disco",
"sauvegarder (doc 5.3) et prévoir un disque de rechange": "fazer backup (manual 5.3) e prever um disco reserva",
"bonne (SMART)": "boa (SMART)",
"{0} : en bonne santé": "{0}: saudável",
"{0} : {1}à surveiller (sauvegarde conseillée)": "{0}: {1}a acompanhar (backup recomendado)",
"aucun disque lu": "nenhum disco lido",
"dossier refusé : il contient autre chose que des médias d'ArrMada": "pasta recusada: contém outra coisa além das mídias do ArrMada",
"Réglages > Plus de place : indiquer un dossier vide, dédié": "Configurações > Mais espaço: indicar uma pasta vazia, dedicada",
"{0} : les films et séries qui y sont ont disparu des applis": "{0}: os filmes e séries guardados lá sumiram dos apps",
"vérifier que le NAS est allumé ; arrmada-stockage etat": "verificar se o NAS está ligado ; arrmada-stockage etat",
"vérifier que le NAS est allumé ; arrmada-nas etat": "verificar se o NAS está ligado ; arrmada-nas etat",
"dernière version automatique, pour toutes": "última versão automática, para todos",
"arrmada-maj etat ; sauvegardes des réglages dans {0}/scripts/maj/sauvegardes": "arrmada-maj etat ; backups das configurações em {0}/scripts/maj/sauvegardes",
"{0} à {1} h {2} : {3}": "{0} às {1}:{2}: {3}",
"aucune depuis {0} jours": "nenhuma há {0} dias",
"su - {0} -c 'systemctl --user status stack-update.timer'": "su - {0} -c 'systemctl --user status stack-update.timer'",
"Rien de nouveau.": "Nada de novo.",
"Rien d'installé. En mode dégradé (nouvelle version en attente de votre accord) : {0}.": "Nada instalado. Em modo degradado (nova versão aguardando sua aprovação): {0}.",
"Installées : {0}. En mode dégradé (nouvelle version en attente de votre accord) : {1}.": "Instaladas: {0}. Em modo degradado (nova versão aguardando sua aprovação): {1}.",
"Installées : {0}": "Instaladas: {0}",
"Installation : {0}": "Instalando: {0}",
"Recherche des nouvelles versions…": "Procurando novas versões…",
"Mise à jour ratée et retour en arrière insuffisant : {0} ne redémarre(nt) pas. Sauvegarde des réglages : {1}. Lancer arrmada-doctor-doctor (root).": "Atualização falhou e a volta atrás não bastou: {0} não reinicia(m). Backup das configurações: {1}. Rodar arrmada-doctor-doctor (root).",
"Revenu(s) à la version d'avant, en mode dégradé (ne redémarraient pas avec la nouvelle) : {0}. Le reste est à jour.": "De volta à versão anterior, em modo degradado (não reiniciavam com a nova): {0}. O resto está atualizado.",
"arrmada-navire journal": "arrmada-navire journal",
"{0} (copie de développement)": "{0} (cópia de desenvolvimento)",
"{0} ; la {1} est sortie": "{0} ; a {1} saiu",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour ; sinon elle s'installe toute seule la nuit, {0} jours après sa sortie, ou arrmada-navire mettre-a-jour": "Configurações (Saúde do navio) > ⬆️ Atualizar ; senão ela se instala sozinha à noite, {0} dias após o lançamento, ou arrmada-navire mettre-a-jour",
"page Réglages (Santé du navire) > ⬆️ Mettre à jour, ou arrmada-navire mettre-a-jour": "Configurações (Saúde do navio) > ⬆️ Atualizar, ou arrmada-navire mettre-a-jour",
"{0}, la dernière": "{0}, a mais recente",
"la première est prévue dans les minutes ou la nuit qui viennent": "o primeiro está previsto para os próximos minutos ou a próxima noite",
"désactivée (Réglages > Entretien)": "desativado (Configurações > Manutenção)",
"désactivée (Réglages > Entretien) ; la dernière date du {0}": "desativado (Configurações > Manutenção) ; o último é de {0}",
"en échec ({0}), dernière réussie il y a {1} jour(s)": "com falha ({0}), último bem-sucedido há {1} dia(s)",
"arrmada-sauvegarde (en root) pour voir l'erreur": "arrmada-sauvegarde (como root) para ver o erro",
"ratée cette nuit : {0}": "falhou esta noite: {0}",
"nouvel essai la nuit prochaine ; arrmada-sauvegarde (en root) pour voir l'erreur": "nova tentativa na próxima noite ; arrmada-sauvegarde (como root) para ver o erro",
"la dernière date de {0} jour(s)": "o último é de {0} dia(s) atrás",
"serveur éteint la nuit ? arrmada-sauvegarde (en root)": "servidor desligado à noite? arrmada-sauvegarde (como root)",
"{0}, sur {1} ({2})": "{0}, em {1} ({2})",
"disque du serveur": "disco do servidor",
"disque USB {0}": "disco USB {0}",
"NAS d'appoint": "NAS extra",
"clé SSH autorisée sur le serveur distant ? arrmada-sauvegarde cle-ssh": "chave SSH autorizada no servidor remoto? arrmada-sauvegarde cle-ssh",
"à jour le {0}": "atualizada em {0}",
"restic absent : relancer le script d'installation": "restic ausente: rodar de novo o script de instalação",
"dépôt impossible à créer sur {0} ({1})": "impossível criar o repositório em {0} ({1})",
"contrôle mensuel : dépôt abîmé ({0}) → restic -r {1} check": "verificação mensal: repositório danificado ({0}) → restic -r {1} check",
"un correctif attend un redémarrage ({0})": "uma correção aguarda uma reinicialização ({0})",
"Réglages > Serveur > Redémarrer (3 minutes de coupure), ou cocher le redémarrage de nuit (Réglages > Entretien)": "Configurações > Servidor > Reiniciar (3 minutos fora do ar), ou marcar a reinicialização noturna (Configurações > Manutenção)",
"redémarrage pour un correctif reporté {0} nuits de suite ({1})": "reinicialização para uma correção adiada {0} noites seguidas ({1})",
"Réglages > Serveur > Redémarrer, au moment qui arrange": "Configurações > Servidor > Reiniciar, na hora que for melhor",
"redémarrage pour un correctif reporté la nuit dernière ({0}) : nouvel essai à {1}": "reinicialização para uma correção adiada ontem à noite ({0}): nova tentativa às {1}",
"correctif installé ({0}) : redémarrage automatique à {1} cette nuit": "correção instalada ({0}): reinicialização automática às {1} esta noite",
"à jour, dernier redémarrage automatique le {0}": "atualizado, última reinicialização automática em {0}",
"à jour": "atualizado",
"à l'heure (synchronisée)": "na hora certa (sincronizado)",
"pas synchronisée : connexions (SSO) et planning des tâches peuvent dérailler": "não sincronizado: logins (SSO) e agendamento das tarefas podem falhar",
"{0} % utilisée": "{0} % usada",
"arrêter un service peu utilisé, ou ajouter de la RAM": "parar um serviço pouco usado, ou adicionar RAM",
"Réglages > Modes : version légère, ou ajouter de la RAM": "Configurações > Modos: versão leve, ou adicionar RAM",
"aucune : personne ne sera prévenu d'une panne": "nenhum: ninguém será avisado de uma pane",
"Réglages > Alertes (ntfy sur le téléphone, ou e-mail, Telegram, Discord…)": "Configurações > Avisos (ntfy no celular, ou e-mail, Telegram, Discord…)",
"configurées": "configurados",
"aucune": "nenhum",
"aucune ; avertissement ignoré jusqu'au {0} à {1}": "nenhum ; aviso ignorado até {0} às {1}",
"aucune ; avertissement ignoré pour toujours": "nenhum ; aviso ignorado para sempre",
"{0} à {1} h {2}": "{0} às {1}:{2}",
"{0} : ne répond pas (plus de 60 s)": "{0}: não responde (mais de 60 s)",
"{0} : SMART non lisible": "{0}: SMART ilegível",
"{0} : la version {1} attend votre accord ({2})": "{0}: a versão {1} aguarda sua aprovação ({2})",
"{0} : une nouvelle version attend votre accord ({1})": "{0}: uma nova versão aguarda sua aprovação ({1})",
"bouton « ⬆️ Installer » de la page Réglages, onglet Santé ; ou, dans un terminal sur le serveur : arrmada-maj accepter {0}": "botão “⬆️ Instalar” da página Configurações, aba Saúde ; ou, em um terminal no servidor: arrmada-maj accepter {0}"
}
},
"en": {
"ui": {
"action inconnue": "unknown action",
"adresse ou clé de {0} non valable": "address or key of {0} not valid",
"appli inconnue": "unknown app",
"applis manquantes": "apps missing",
"aucun titre choisi": "no title chosen",
"aucune appli en mode dégradé à ce nom": "no app in degraded mode with this name",
"aucune appli remplie": "no app filled in",
"avertissement ou durée non permis": "warning or duration not allowed",
"choix manquants": "choices missing",
"choix non permis": "choice not allowed",
"demande invalide": "invalid request",
"disque inconnu ou non éjectable": "unknown disk, or it cannot be ejected",
"durée non permise": "duration not allowed",
"export introuvable : le refaire": "export not found: make it again",
"identifiant invalide": "invalid identifier",
"image invalide": "invalid image",
"introuvable": "not found",
"pas de réparation automatique pour ce code": "no automatic repair for this code",
"refusé": "refused",
"rien à faire": "nothing to do",
"une mise à jour d'ArrMada est en cours": "an ArrMada update is running",
"une recherche ou un essai est déjà en cours": "a search or a test is already running",
"valeur non permise": "value not allowed",
"version non installable": "version cannot be installed"
}
},
"gabarits": {
"🎯 Freeleech sur {0} : prioritaire. Mis de côté le temps du freeleech : {1}.": "🎯 Freeleech on {0}: first in line. Set aside while it lasts: {1}.",
"🎯 Freeleech sur {0} : prioritaire.": "🎯 Freeleech on {0}: first in line.",
"⏱️ Turbo temporaire jusqu'au {0}, puis retour à vos réglages.": "⏱️ Temporary Turbo until {0}, then back to your settings.",
"Remettre par défaut {0} réglage(s) {1} ?\n\n{2}\n\nGardés : comptes, mots de passe, noms et listes saisis, langue, VPN, réseau, disques et NAS. Rien ne change avant « Appliquer ».": "Reset {0} setting(s) {1} to default?\n\n{2}\n\nKept: accounts, passwords, typed names and lists, language, VPN, network, disks and NAS. Nothing changes before « Apply ».",
"Après « Appliquer », toutes les adresses changent : cette page se rouvrira sur <code>reglages.{0}.home<\/code>.": "After « Apply », every address changes: this page will reopen at <code>reglages.{0}.home<\/code>.",
"Sites publics en service ({0}) : ": "Public sites in use ({0}): ",
"Site fait pour le {0} : surtout des versions en {1}": "Site made for {0}: mostly {0} versions",
"surtout en {0}": "mostly {0}",
"{0} h à {1} h": "{0}:00 to {1}:00",
"Tracker fait pour le {0} : surtout des versions en {1}": "Tracker made for {0}: mostly {0} versions",
"de « {0} »": "in « {0} »",
"{0} réglés tout seuls": "{0} set on their own",
"{0} réglé tout seul": "{0} set on its own",
"{0} à la main": "{0} by hand",
"↺ Valeurs par défaut de cette rubrique ({0})": "↺ Defaults for this section ({0})",
"↺ Tout remettre par défaut ({0} réglage(s), toutes les rubriques)": "↺ Reset everything to default ({0} setting(s), every section)",
"✨ Le navire règle seul {0} détails. 🛠️ Expert pour y toucher.": "✨ The ship sets {0} details on its own. 🛠️ Expert to change them.",
" · {0} changé{1} à la main : ": " · {0} changed by hand: ",
"Disque des médias occupé à {0} %": "Media disk {0}% used",
"sur {0} · mesuré {1}": "of {0} · measured {1}",
"Place totale {0}, dont {1} libres · nouveaux fichiers : {2} · {3} Go gardés libres par disque": "Total space {0}, {1} free · new files: {2} · {3} GB kept free per disk",
"{0} libres sur {1}": "{0} free of {1}",
"❌ {0} panne{1}": "❌ {0} fault{1}",
"⚠️ {0} point{1} à surveiller": "⚠️ {0} item{1} to watch",
"{0} : pas d'avatar, l'appli ne le permet pas.": "{0}: no avatar, the app does not allow it.",
"Désactiver {0} ?\n\nSes comptes sont bloqués mais gardés (historique, « Reprendre la lecture ») ; on peut le réactiver ensuite.": "Deactivate {0}?\n\nThe accounts are blocked but kept (history, « Continue watching »); they can be reactivated later.",
"Supprimer définitivement {0} ?\n\nSes comptes de connexion, de films et de musique sont effacés, avec son historique. Irréversible.": "Delete {0} for good?\n\nThe login, movie and music accounts are erased, with their history. This cannot be undone.",
" (dont {0} min en plus)": " (incl. {0} extra min)",
"Année de naissance : quatre chiffres, entre 1900 et {0} (ou vide).": "Year of birth: four digits, between 1900 and {0} (or empty).",
"✏️ {0}": "✏️ {0}",
"🔑 Mot de passe de {0}": "🔑 {0}'s password",
"▶️ Réactiver {0}": "▶️ Reactivate {0}",
" (avant : {0})": " (was: {0})",
" (né·e en {0}, suit les anniversaires)": " (born {0}, follows birthdays)",
"Bienvenue à bord, {0} !": "Welcome aboard, {0}!",
" · {0} à surveiller": " · {0} to watch",
"Bilan du {0} · refait chaque matin": "Check-up of {0} · runs every morning",
"🔍 Le détail : {0} points vérifiés": "🔍 Details: {0} items checked",
" · 🔕 {0} avertissement{1} mis en sourdine": " · 🔕 {0} warning{1} muted",
"⬆️ {0} disponible": "⬆️ {0} available",
"Version {0}": "Version {0}",
"vérifié {0}": "checked {0}",
"Installation de la {0}…": "Installing {0}…",
"✨ Nouveau : {0}": "✨ New: {0}",
"Installée {0}.": "Installed {0}.",
"{0} jours après chaque sortie": "{0} days after each release",
"La {0} a déjà raté une fois : elle ne sera pas retentée toute seule, cliquez sur « Mettre à jour » quand vous voulez.": "{0} already failed once: it won't be retried automatically, click « Update » whenever you like.",
"⏸️ Mise à jour automatique en pause jusqu'au {0}": "⏸️ Automatic update paused until {0}",
"La {0} attend : elle s'installera la première nuit après la pause.": "{0} is waiting: it will install itself the first night after the pause.",
"Ensuite, la {0} s'installera la nuit vers le {1}.": "Afterwards, {0} will install itself at night around {1}.",
"Ensuite, reprise normale : {0}.": "Afterwards, back to normal: {0}.",
"jusqu'au {0}": "until {0}",
"🔄 Mise à jour automatique : {0}": "🔄 Automatic update: {0}",
"Sans rien faire, la {0} s'installera la nuit vers le {1}.": "If you do nothing, {0} will install itself at night around {1}.",
"↩️ Revenir à la {0}": "↩️ Back to {0}",
"⬆️ Installer la {0}": "⬆️ Install {0}",
"Version d'avant la dernière mise à jour, gardée sur le serveur : {0}.": "Version from before the last update, kept on the server: {0}.",
"Revenir à ArrMada {0}, plus ancienne que la {1} en place ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script de la {2} tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Les nouveautés venues après la {3} disparaissent. Si elle échoue, la {4} revient toute seule.": "Go back to ArrMada {0}, older than the installed {1}?\n\nA backup is made first, the download is checked, then the {0} script runs (10 to 30 min; apps down for a few minutes if needed). Features added after {0} go away. If it fails, {1} comes back on its own.",
"Installer ArrMada {0} à la place de la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min). Si elle échoue, la {2} revient toute seule.": "Install ArrMada {0} instead of {1}?\n\nA backup is made first, the download is checked, then the script runs (10 to 30 min). If it fails, {1} comes back on its own.",
"Mettre ArrMada à jour, de la {0} à la {1} ?\n\nUne sauvegarde est faite d'abord, le téléchargement est vérifié, puis le script tourne (10 à 30 min ; applis coupées quelques minutes si besoin). Si la nouvelle version échoue, l'ancienne revient toute seule.": "Update ArrMada from {0} to {1}?\n\nA backup is made first, the download is checked, then the script runs (10 to 30 min; apps down for a few minutes if needed). If the new version fails, the old one comes back on its own.",
"Revenir à la version {0} (fichiers et réglages d'avant la dernière mise à jour), puis relancer le script ?": "Go back to version {0} (files and settings from before the last update), then run the script again?",
"{0} appli{1} mise{2} à jour": "{0} app{1} updated",
"Relancer {0} ?": "Restart {0}?",
"Dernière : {0}": "Last: {0}",
"~{0} films": "~{0} movies",
"~{0} saisons": "~{0} seasons",
"~{0} à {1} albums": "~{0} to {1} albums",
"~{0} livres": "~{0} books",
"films à succès notés {0}/10 et plus": "popular movies rated {0}/10 and up",
"💽 Disques des médias : {0}": "💽 Media disks: {0}",
" (disques de {0})": " (disks of {0})",
"ménage quand le disque passe {0} % ({1})": "clean-up when the disk passes {0}% ({1})",
"Répartition du disque : {0} % en quotas": "Disk split: {0}% in quotas",
" · total {0} % ; le reste : marge des téléchargements et du ménage": " · total {0}%; the rest: room for downloads and clean-up",
"🧹 Intensité : {0}": "🧹 Intensity: {0}",
" (automatique, politique {0})": " (automatic, {0} policy)",
" — films jamais vus partis au bout de {0} jours, nanars (sous {1}/10) au bout de {2} jours ; {3} suppressions au plus par passage, jamais un film arrivé depuis moins de {4} jours. Un réglage avancé changé à la main l'emporte.": " — unwatched movies go after {0} days, flops (under {1}/10) after {2} days; {3} deletions at most per pass, never a movie added less than {4} days ago. An advanced setting changed by hand wins.",
"disque à {0} % (ménage au-delà de {1} %), mesuré {2}": "disk at {0}% (clean-up above {1}%), measured {2}",
"Adresse du serveur : {0}": "Server address: {0}",
"L'ancienne adresse {0} répond encore, jusqu'au prochain redémarrage.": "The old address {0} still answers, until the next restart.",
"📌 Passer en adresse fixe : {0}": "📌 Switch to a fixed address: {0}",
"Après une coupure de courant, le serveur peut en recevoir une autre, et la maison ne le trouverait plus (applis des télés, adresses des services). Conseillé : une adresse fixe{0}, ou réserver {1} dans la box (manuel du capitaine, 3.5).": "After a power cut, the server may get another one, and the home would no longer find it (TV apps, service addresses). Recommended: a fixed address{0}, or reserve {1} in the router (captain's manual, 3.5).",
"{0} trackers vérifiés {1} : {2} {3}, {4} sur invitation": "{0} trackers checked {1}: {2} open, {4} invite-only",
", {0} sans réponse claire": ", {0} unclear",
"Ouvertes {0}": "Open {0}",
"Fermées {0}": "Closed {0}",
"{0} jours au plus": "{0} days at most",
"partage minimum {0} jours, puis ratio {1}, {2} ; réserve d'archive {3}": "minimum seeding {0} days, then ratio {1}, {2}; archive reserve {3}",
" ; torrents gratuits {0} ({1} par jour, {2} Go chacun au plus)": "; free torrents {0} ({1} a day, {2} GB each at most)",
"Gardés en premier dans l'archive : {0}.": "Kept first in the archive: {0}.",
"🗃️ Réserve d'archive : {0} copie(s), {1} sur {2}": "🗃️ Archive reserve: {0} cop(ies), {1} of {2}",
", {0} hors réserve (règle commune)": ", {0} outside the reserve (common rule)",
"{0} j": "{0} d",
"Ratio du compte {0}": "{0} account ratio",
"⚠️ {0} : ratio du compte {1} (indiqué {2}), sous le minimum du site ({3}).": "⚠️ {0}: account ratio {1} (entered {2}), below the site's minimum ({3}).",
"⚠️ {0} : ratio de vos torrents {1}, sous le minimum du site ({2}).": "⚠️ {0}: your torrents' ratio is {1}, below the site's minimum ({2}).",
"{0} : ratio du compte ": "{0}: account ratio ",
"{0} (indiqué {1}, gardé 30 jours) ": "{0} (entered {1}, kept 30 days) ",
"ratio {0} ({1})": "ratio {0} ({1})",
"vu {0} fois": "watched {0} times",
"arrivé il y a {0} jours": "added {0} days ago",
"mal noté ({0}/10), jamais vu en {1} jours": "poorly rated ({0}/10), never watched in {1} days",
"jamais vu en {0} jours": "never watched in {0} days",
"{0} titres supprimés, {1} libérés": "{0} titles deleted, {1} freed",
"{0} titre supprimé, {1} libérés": "{0} title deleted, {1} freed",
"{0} titres partiraient, ≈ {1} gagnés": "{0} titles would go, ≈ {1} gained",
"{0} titre partirait, ≈ {1} gagnés": "{0} title would go, ≈ {1} gained",
" · disque rempli à {0} % (le ménage commence à {1} % et s'arrête à {2} %)": " · disk {0}% full (clean-up starts at {1}% and stops at {2}%)",
"{0} remise(s) dans la bibliothèque": "{0} put back in the library",
"{0} partirai(en)t, {1}": "{0} would go, {1}",
"{0} retirée(s), {1}": "{0} removed, {1}",
"{0} attendent la fin de leur partage minimum ({1})": "{0} waiting for their minimum seeding to end ({1})",
"{0} fichier(s) illisible(s)": "{0} unreadable file(s)",
"Fichiers restés dans les téléchargements, {0} : ": "Files left in the downloads, {0}: ",
" · {0} fichiers de la bibliothèque vérifiés": " · {0} library files checked",
"Supprimer maintenant {0} élément(s), environ {1} ? Ils ne reviendront pas tout seuls (exclus des listes automatiques, plus surveillés).": "Delete {0} item(s) now, about {1}? They will not come back on their own (excluded from automatic lists, no longer monitored).",
"Des films ou des séries sur un vieux disque ou un ordinateur ? Copiez-les dans le dossier réseau « Arrivages » (\\\\{0}\\Arrivages sous Windows, smb://{1}/Arrivages sur Mac, compte admin) : les films dans « Films », les séries dans « Series ». Puis « Analyser » : le navire reconnaît chaque titre, vous vérifiez, il range.": "Movies or shows on an old disk or a computer? Copy them into the « Arrivages » network folder (\\\\{0}\\Arrivages on Windows, smb://{0}/Arrivages on a Mac, admin account): movies in « Films », shows in « Series ». Then « Analyse »: the ship recognises each title, you check, it files them.",
" · {0} épisode(s)": " · {0} episode(s)",
"{0} titre(s) trouvé(s), {1}. Le premier choix est le plus probable ; changez-le si besoin.": "{0} title(s) found, {1}. The first choice is the most likely; change it if needed.",
"📥 Faire entrer {0} titre{1}": "📥 Bring in {0} title{1}",
"Rien trouvé dans « Arrivages » ({0}).": "Nothing found in « Arrivages » ({0}).",
"{0} titre(s) resté(s) dans « Arrivages »": "{0} title(s) left in « Arrivages »",
"{0} compte(s)": "{0} account(s)",
"{0} titre(s)": "{0} title(s)",
"{0} compte(s) retrouvé(s), {1} « vu » reposé(s)": "{0} account(s) matched, {1} « watched » restored",
", {0} en attente de leur fichier": ", {0} waiting for their file",
" · à créer dans l'Équipage : {0}": " · to create in the Crew: {0}",
"{0} ajouté(s), {1} déjà là": "{0} added, {1} already here",
", {0} raté(s)": ", {0} failed",
"Adresse de l'ancien {0}": "Address of the old {0}",
"Clé API de l'ancien {0} ({1})": "API key of the old {0} ({1})",
"refusé par {0} (une copie aussi bonne est peut-être déjà là)": "refused by {0} (an equally good copy may already be there)",
"Faire entrer {0} titre(s) dans la bibliothèque ? Les fichiers quittent « Arrivages », sont renommés proprement et protégés du ménage automatique. Rien n'est téléchargé.": "Bring {0} title(s) into the library? The files leave « Arrivages », get tidy names and are protected from the automatic clean-up. Nothing is downloaded.",
"Éjecter le disque « {0} » ? Ses films et sa musique disparaissent des applis jusqu'à ce qu'il soit rebranché (rien n'est effacé).": "Eject the disk « {0} »? Its movies and music disappear from the apps until it is plugged back in (nothing is erased).",
"Éjection de « {0} » en cours…": "Ejecting « {0} »…",
"Appliquer {0} modifications ? Le script d'installation va se relancer (quelques minutes ; les services ne redémarrent que si le changement les touche).": "Apply {0} changes? The installation script will run again (a few minutes; services only restart if the change affects them).",
"{0} trouvé(s), {1}": "{0} found, {1}",
"adresse ou clé de {0} non valable": "address or key of {0} not valid",
"{0} : nouvelle version {1}": "{0}: new version {1}",
"{0} : nouvelle version disponible": "{0}: new version available",
"Installée : {0}": "Installed: {0}",
"Installer la nouvelle version de {0} ?\n\nElle attendait votre accord : {1}.\n\nL'appli redémarre pendant 1 à 2 minutes. Si elle ne repart pas, l'ancienne version revient toute seule, avec ses réglages.": "Install the new version of {0}?\n\nIt was awaiting your approval: {1}.\n\nThe app restarts for 1 to 2 minutes. If it does not come back, the old version returns on its own, with its settings.",
"{0} Go au plus": "{0} GB at most",
"{0} (langue du navire)": "{0} (the ship's language)",
"sous-titres toujours affichés ({0})": "subtitles always shown ({0})",
"sous-titres si besoin ({0})": "subtitles when needed ({0})",
"ratio des torrents, visé : {0}": "torrents' ratio, target: {0}",
"ratio du compte : {0}": "account ratio: {0}",
"{0} torrent(s) · ⬆️ {1} · ⬇️ {2}": "{0} torrent(s) · ⬆️ {1} · ⬇️ {2}"
}
};

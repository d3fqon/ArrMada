/* Le Pont : interface unifiée d'ArrMada. Sans dépendance, sans étape de construction.
   Tout ce qui vient des applis (titres, noms de torrents…) est posé avec textContent, jamais en HTML.
   window.PONT_DEMO = true : données fictives, pour regarder l'interface sans serveur. */
(() => {
"use strict";
const DEMO = !!window.PONT_DEMO;

/* ───────── textes ───────── */
const TXT = {
fr: {
  nav_accueil: "Accueil", nav_decouvrir: "Découvrir", nav_encours: "En cours", nav_calendrier: "Calendrier", nav_etat: "État des applications", nav_reglages: "Mes préférences", compte_t: "Mon compte et mot de passe", deconnexion: "Se déconnecter", profil_menu: "Mon profil",
  chercher: "Chercher un film ou une série", invite: "Invité", classique_lien: "Ouvrir l'accueil classique",
  bonjour: "Bonjour", bonsoir: "Bonsoir", tout_ok: "Tout est en ordre", pannes: n => `${n} application${n > 1 ? "s ne répondent" : " ne répond"} pas`,
  sys_vpn_ok: "Téléchargements protégés", sys_vpn_ko: "Téléchargements à l'arrêt (VPN coupé)", sys_disque: "Disque", sys_libres: "libres", sys_disque_att: "Disque à surveiller", sys_turbo: "Freeleech C411 : pensez au Turbo", sys_turbo_d: "Le Turbo fait sauter les limites et le bridage des heures de pointe", sys_turbo_encore: "Turbo encore actif", sys_turbo_encore_d: "Freeleech terminé : la bande passante n'est plus préservée aux heures de pointe", sys_arrmada: v => `ArrMada ${v} disponible`, sys_insc: n => `Inscriptions ouvertes : ${n}`, sys_disque_panne: "Disque en panne", sys_cpu: "Processeur", sys_ram: "Mémoire",
  reprendre: "Reprendre", recents: "Ajouts récents", musique: "Musique récente", prochainement: "Prochainement", demandes: "Mes demandes",
  en_cours_titre: "En cours", en_cours_sous: "Ce qui arrive sur le serveur", via: "via", tout_voir: "Tout voir", tout_afficher: "Voir plus +", moins_afficher: "Voir moins −", ouvrir: n => `Ouvrir ${n}`,
  sans_lien_t: "Aucun compte Jellyfin à votre nom", sans_lien: n => `Demandez au capitaine de créer le compte « ${n} » dans Jellyfin : vos reprises et les nouveautés apparaîtront ici.`,
  rien_reprendre: "Rien à reprendre pour l'instant.", rien_demande: "Aucune demande pour l'instant.", rien_agenda: "Rien de prévu dans les 14 prochains jours.",
  ne_repond: n => `${n} ne répond pas pour l'instant. Réessayez dans un moment.`,
  decouvrir_sous: "Les tendances du moment, ou cherchez un titre.", tous: "Tout", films: "Films", series: "Séries", demander: "Demander", demande_ok: "Demandé", regarder: "Regarder",
  dispo: "Disponible", demande: "Demandé", partiel: "En partie disponible", voir_plus: "Voir plus", aucun_resultat: "Aucun résultat", aucun_resultat_d: "Essayez une autre orthographe, ou le titre original.",
  invite_note: "Vous n'êtes pas connecté : vous pouvez parcourir, mais pas demander. Ouvrez le Pont par son adresse habituelle pour vous connecter.",
  demander_t: t => `Demander « ${t} »`, demander_film: "Le serveur le cherche, le télécharge et le range. Il apparaît dans Jellyfin dès qu'il est prêt.",
  demander_serie: "Toutes les saisons sont demandées. Elles arrivent au fil des épisodes disponibles.", annuler: "Annuler", demande_envoyee: t => `Demande envoyée : ${t}`,
  compte_non_lie: "Votre compte n'existe pas encore dans Seerr. Ouvrez Seerr une fois avec votre identifiant, puis recommencez.",
  attente: "En attente de validation", acceptee: "Acceptée", encours: "Lancée", refusee: "Refusée",
  reception: "Réception", envoi: "Envoi", client: "Client", filtre_cours: "En cours", filtre_finis: "Terminés", filtre_tous: "Tous",
  rien_telecharge: "Rien ne se télécharge pour l'instant.", rien_telecharge_d: "Dès qu'un film, une série ou un album est demandé, il apparaît ici.",
  e_telechargement: "En route", e_bloque: "Bloqué", e_bloque_d: "Personne ne l'envoie en ce moment : il reprendra tout seul dès qu'une source revient.", e_partage: "Terminé, en partage", e_pause: "En pause", e_attente: "En file", e_verif: "Vérification", e_erreur: "Erreur", e_fini: "Terminé",
  reste: m => `reste ${m}`, pause: "Mettre en pause", reprise: "Reprendre", supprimer: "Supprimer", supprimer_t: n => `Supprimer « ${n} » ?`,
  supprimer_d: "Le téléchargement est arrêté et retiré de la liste. Il peut repartir tout seul si le titre est encore demandé.", avec_fichiers: "Supprimer aussi les fichiers", fait: "C'est fait",
  agenda_sous: "Les sorties attendues dans les deux semaines à venir", cal_nom: "Le calendrier des sorties", aujourdhui: "Aujourd'hui", demain: "Demain", recu: "Déjà reçu",
  t_film: "Film", t_serie: "Série", t_album: "Album",
  etat_sous: "Chaque application, en direct", ouvrir_origine: "Ouvrir l'appli d'origine", repond: ms => `répond en ${ms} ms`, ne_repond_pas: "ne répond pas", non_sondee: "non surveillée ici",
  r_video: "Films et séries", r_demandes: "Demandes", r_films: "Films", r_series: "Séries", "r_musique-auto": "Musique (suivi des artistes)", r_musique: "Musique",
  r_sites: "Sites de recherche", r_telechargement: "Téléchargement", r_livres: "Livres", r_metube: "Vidéos YouTube à garder", r_youtube: "YouTube sans pub", "r_livres-auto": "Livres (suivi des auteurs)", tourne: "tourne", demarre: "démarre…", etat_coulisses: "Coulisses (capitaine)",
  reglages_sous: "Comment le Pont s'affiche sur cet appareil, et ce qu'il relie.", reglages_sous_m: "Comment le Pont s'affiche sur cet appareil.", affichage: "Affichage", avatar_t: "Mon avatar", avatar_d: "L'image de votre profil, ici et dans Jellyfin (sur la télé aussi). Un dessin de la galerie ou une photo.", avatar_b: "Changer d'avatar", avatar_note: l => `${l} : pas d'avatar, l'appli ne le permet pas.`, avatar_menu: "Changer mon avatar", avatar_ok: "Avatar changé ✓", avatar_sans: "Pas de compte Jellyfin à votre nom : demandez au capitaine de le créer.",
  affichage_d: "Le Pont réunit tout au même endroit. L'accueil classique montre une carte par application. Ce choix ne concerne que cet appareil.",
  interface: "Interface", unifiee: "Le Pont", classique: "Classique", langue: "Langue", theme: "Thème", auto: "Auto", clair: "Clair", sombre: "Sombre",
  defaut_serveur: "Choix par défaut du serveur", defaut_serveur_d: "Appliqué aux appareils qui n'ont pas fait leur propre choix. Il se change dans les réglages du serveur.",
  modifier_serveur: "Ouvrir les réglages du serveur", demo_classique: "Dans la démo, l'accueil classique n'est pas disponible. Sur votre serveur, ce bouton l'ouvre.",
  apps: "Applications reliées", apps_d: "Le Pont se branche sur ces applications sans les remplacer : leurs données et leurs réglages restent chez elles.",
  b_installe: "En place", b_absent: "Non installée", b_script: "Au choix dans les réglages du serveur", b_pont: "Compatible", b_idee: "Pas encore reliée",
  l_pont: "« Compatible » : installez-la vous-même, puis indiquez-la dans les réglages du serveur.", l_idee: "« Pas encore reliée » : une piste, rien n'est branché.",
  voir_etat: "Voir l'état des applications", erreur_generique: "Le Pont n'a pas pu joindre le serveur. Vérifiez la connexion, puis réessayez.", reessayer: "Réessayer", ok: "OK", fermer: "Fermer",
  admin_seul: "Réservé au capitaine.", progression: "Avancement"
},
en: {
  nav_accueil: "Home", nav_decouvrir: "Discover", nav_encours: "In progress", nav_calendrier: "Calendar", nav_etat: "App status", nav_reglages: "My preferences", compte_t: "My account and password", deconnexion: "Sign out", profil_menu: "My profile",
  chercher: "Search movies and shows", invite: "Guest", classique_lien: "Open the classic home page",
  bonjour: "Good morning", bonsoir: "Good evening", tout_ok: "Everything is running", pannes: n => `${n} app${n > 1 ? "s are" : " is"} not responding`,
  sys_vpn_ok: "Downloads protected", sys_vpn_ko: "Downloads stopped (VPN down)", sys_disque: "Disk", sys_libres: "free", sys_disque_att: "Disk needs attention", sys_turbo: "C411 freeleech: consider Turbo", sys_turbo_d: "Turbo removes the limits and the peak-hour throttling", sys_turbo_encore: "Turbo still on", sys_turbo_encore_d: "Freeleech over: bandwidth is no longer kept free at peak hours", sys_arrmada: v => `ArrMada ${v} available`, sys_insc: n => `Open signups: ${n}`, sys_disque_panne: "Disk failing", sys_cpu: "Processor", sys_ram: "Memory",
  reprendre: "Continue watching", recents: "Recently added", musique: "New music", prochainement: "Coming up", demandes: "My requests",
  en_cours_titre: "In progress", en_cours_sous: "What is arriving on the server", via: "via", tout_voir: "See all", tout_afficher: "Show more +", moins_afficher: "Show less −", ouvrir: n => `Open ${n}`,
  sans_lien_t: "No Jellyfin account in your name", sans_lien: n => `Ask the administrator to create the account “${n}” in Jellyfin: your resume list and new releases will show up here.`,
  rien_reprendre: "Nothing to resume right now.", rien_demande: "No requests yet.", rien_agenda: "Nothing planned in the next 14 days.",
  ne_repond: n => `${n} is not responding right now. Try again in a moment.`,
  decouvrir_sous: "What is trending, or search for a title.", tous: "All", films: "Movies", series: "Shows", demander: "Request", demande_ok: "Requested", regarder: "Watch",
  dispo: "Available", demande: "Requested", partiel: "Partly available", voir_plus: "Show more", aucun_resultat: "No results", aucun_resultat_d: "Try another spelling, or the original title.",
  invite_note: "You are not signed in: you can browse but not request. Open the Deck from its usual address to sign in.",
  demander_t: t => `Request “${t}”`, demander_film: "The server finds it, downloads it and files it. It shows up in Jellyfin as soon as it is ready.",
  demander_serie: "All seasons are requested. They arrive as episodes become available.", annuler: "Cancel", demande_envoyee: t => `Request sent: ${t}`,
  compte_non_lie: "Your account does not exist in Seerr yet. Open Seerr once with your login, then try again.",
  attente: "Awaiting approval", acceptee: "Approved", encours: "Started", refusee: "Declined",
  reception: "Download", envoi: "Upload", client: "Client", filtre_cours: "Active", filtre_finis: "Finished", filtre_tous: "All",
  rien_telecharge: "Nothing is downloading right now.", rien_telecharge_d: "As soon as a movie, show or album is requested, it appears here.",
  e_telechargement: "On its way", e_bloque: "Stalled", e_bloque_d: "Nobody is sending it right now: it resumes on its own as soon as a source comes back.", e_partage: "Done, sharing", e_pause: "Paused", e_attente: "Queued", e_verif: "Checking", e_erreur: "Error", e_fini: "Finished",
  reste: m => `${m} left`, pause: "Pause", reprise: "Resume", supprimer: "Remove", supprimer_t: n => `Remove “${n}”?`,
  supprimer_d: "The download is stopped and removed from the list. It may start again on its own if the title is still requested.", avec_fichiers: "Also delete the files", fait: "Done",
  agenda_sous: "Releases expected over the next two weeks", cal_nom: "The release calendar", aujourdhui: "Today", demain: "Tomorrow", recu: "Already received",
  t_film: "Movie", t_serie: "Show", t_album: "Album",
  etat_sous: "Every app, live", ouvrir_origine: "Open the original app", repond: ms => `responds in ${ms} ms`, ne_repond_pas: "not responding", non_sondee: "not monitored here",
  r_video: "Movies and shows", r_demandes: "Requests", r_films: "Movies", r_series: "Shows", "r_musique-auto": "Music (artist tracking)", r_musique: "Music",
  r_sites: "Indexers", r_telechargement: "Downloads", r_livres: "Books", r_metube: "YouTube videos to keep", r_youtube: "Ad-free YouTube", "r_livres-auto": "Books (author tracking)", tourne: "running", demarre: "starting…", etat_coulisses: "Behind the scenes (captain)",
  reglages_sous: "How the Deck looks on this device, and what it connects to.", reglages_sous_m: "How the Deck looks on this device.", affichage: "Display", avatar_t: "My avatar", avatar_d: "Your profile picture, here and in Jellyfin (on the TV too). A drawing from the gallery or a photo.", avatar_b: "Change avatar", avatar_note: l => `${l}: no avatar, the app does not allow it.`, avatar_menu: "Change my avatar", avatar_ok: "Avatar changed ✓", avatar_sans: "No Jellyfin account in your name: ask the captain to create it.",
  affichage_d: "The Deck brings everything together. The classic home page shows one card per app. This choice only applies to this device.",
  interface: "Interface", unifiee: "The Deck", classique: "Classic", langue: "Language", theme: "Theme", auto: "Auto", clair: "Light", sombre: "Dark",
  defaut_serveur: "Server default", defaut_serveur_d: "Used by devices that have not made their own choice. Change it in the server settings.",
  modifier_serveur: "Open the server settings", demo_classique: "The classic home page is not available in the demo. On your server, this button opens it.",
  apps: "Connected apps", apps_d: "The Deck plugs into these apps without replacing them: their data and settings stay where they are.",
  b_installe: "In place", b_absent: "Not installed", b_script: "Selectable in server settings", b_pont: "Compatible", b_idee: "Not connected yet",
  l_pont: "“Compatible”: install it yourself, then declare it in the server settings.", l_idee: "“Not connected yet”: an idea, nothing is wired.",
  voir_etat: "See app status", erreur_generique: "The Deck could not reach the server. Check the connection, then try again.", reessayer: "Try again", ok: "OK", fermer: "Close",
  admin_seul: "Captain only.", progression: "Progress"
},
de: {
  nav_accueil: "Start", nav_decouvrir: "Entdecken", nav_encours: "Unterwegs", nav_calendrier: "Kalender", nav_etat: "Zustand der Apps", nav_reglages: "Meine Einstellungen", compte_t: "Mein Konto und Passwort", deconnexion: "Abmelden", profil_menu: "Mein Profil",
  chercher: "Film oder Serie suchen", invite: "Gast", classique_lien: "Klassische Startseite öffnen",
  bonjour: "Guten Tag", bonsoir: "Guten Abend", tout_ok: "Alles läuft", pannes: n => `${n} App${n > 1 ? "s antworten" : " antwortet"} nicht`,
  sys_vpn_ok: "Downloads geschützt", sys_vpn_ko: "Downloads angehalten (VPN getrennt)", sys_disque: "Festplatte", sys_libres: "frei", sys_disque_att: "Festplatte prüfen", sys_turbo: "C411-Freeleech: Turbo lohnt sich", sys_turbo_d: "Turbo hebt die Grenzen und die Drosselung in Stoßzeiten auf", sys_turbo_encore: "Turbo noch aktiv", sys_turbo_encore_d: "Freeleech vorbei: In Stoßzeiten wird keine Bandbreite mehr freigehalten", sys_arrmada: v => `ArrMada ${v} verfügbar`, sys_insc: n => `Anmeldung offen: ${n}`, sys_disque_panne: "Festplatte defekt", sys_cpu: "Prozessor", sys_ram: "Arbeitsspeicher",
  reprendre: "Weiterschauen", recents: "Neu hinzugefügt", musique: "Neue Musik", prochainement: "Demnächst", demandes: "Meine Wünsche",
  en_cours_titre: "Unterwegs", en_cours_sous: "Was gerade auf den Server kommt", via: "über", tout_voir: "Alle anzeigen", tout_afficher: "Mehr zeigen +", moins_afficher: "Weniger zeigen −", ouvrir: n => `${n} öffnen`,
  sans_lien_t: "Kein Jellyfin-Konto auf deinen Namen", sans_lien: n => `Bitte den Kapitän, das Konto „${n}“ in Jellyfin anzulegen: Weiterschauen und Neuheiten erscheinen dann hier.`,
  rien_reprendre: "Gerade nichts zum Weiterschauen.", rien_demande: "Noch keine Wünsche.", rien_agenda: "In den nächsten 14 Tagen ist nichts geplant.",
  ne_repond: n => `${n} antwortet gerade nicht. Gleich noch einmal versuchen.`,
  decouvrir_sous: "Was gerade angesagt ist, oder such einen Titel.", tous: "Alle", films: "Filme", series: "Serien", demander: "Anfragen", demande_ok: "Angefragt", regarder: "Ansehen",
  dispo: "Verfügbar", demande: "Angefragt", partiel: "Teilweise verfügbar", voir_plus: "Mehr anzeigen", aucun_resultat: "Keine Treffer", aucun_resultat_d: "Versuch eine andere Schreibweise oder den Originaltitel.",
  invite_note: "Sie sind nicht angemeldet: Sie können stöbern, aber nichts anfragen. Öffnen Sie das Deck über seine übliche Adresse, um sich anzumelden.",
  demander_t: t => `„${t}“ anfragen`, demander_film: "Der Server sucht ihn, lädt ihn herunter und sortiert ihn ein. Er erscheint in Jellyfin, sobald er bereit ist.",
  demander_serie: "Alle Staffeln werden angefragt. Sie kommen nach und nach, wenn die Folgen verfügbar sind.", annuler: "Abbrechen", demande_envoyee: t => `Anfrage gesendet: ${t}`,
  compte_non_lie: "Dein Konto gibt es in Seerr noch nicht. Öffnen Sie Seerr einmal mit Ihrem Benutzernamen und versuchen Sie es dann erneut.",
  attente: "Wartet auf Freigabe", acceptee: "Freigegeben", encours: "Gestartet", refusee: "Abgelehnt",
  reception: "Empfang", envoi: "Senden", client: "Client", filtre_cours: "Aktiv", filtre_finis: "Fertig", filtre_tous: "Alle",
  rien_telecharge: "Gerade wird nichts heruntergeladen.", rien_telecharge_d: "Sobald ein Film, eine Serie oder ein Album angefragt wird, erscheint es hier.",
  e_telechargement: "Unterwegs", e_bloque: "Hängt", e_bloque_d: "Gerade sendet es niemand: es geht von selbst weiter, sobald eine Quelle zurück ist.", e_partage: "Fertig, wird geteilt", e_pause: "Pausiert", e_attente: "In der Warteschlange", e_verif: "Prüfung", e_erreur: "Fehler", e_fini: "Fertig",
  reste: m => `noch ${m}`, pause: "Pausieren", reprise: "Fortsetzen", supprimer: "Entfernen", supprimer_t: n => `„${n}“ entfernen?`,
  supprimer_d: "Der Download wird gestoppt und aus der Liste entfernt. Er kann von selbst neu starten, wenn der Titel noch gewünscht ist.", avec_fichiers: "Auch die Dateien löschen", fait: "Erledigt",
  agenda_sous: "Erwartete Veröffentlichungen der nächsten zwei Wochen", cal_nom: "Der Veröffentlichungskalender", aujourdhui: "Heute", demain: "Morgen", recu: "Schon da",
  t_film: "Film", t_serie: "Serie", t_album: "Album",
  etat_sous: "Jede App, live", ouvrir_origine: "Original-App öffnen", repond: ms => `antwortet in ${ms} ms`, ne_repond_pas: "antwortet nicht", non_sondee: "hier nicht überwacht",
  r_video: "Filme und Serien", r_demandes: "Wünsche", r_films: "Filme", r_series: "Serien", "r_musique-auto": "Musik (Künstler verfolgen)", r_musique: "Musik",
  r_sites: "Suchseiten", r_telechargement: "Download", r_livres: "Bücher", r_metube: "YouTube-Videos speichern", r_youtube: "YouTube ohne Werbung", "r_livres-auto": "Bücher (Autoren verfolgen)", tourne: "läuft", demarre: "startet…", etat_coulisses: "Hinter den Kulissen (Kapitän)",
  reglages_sous: "Wie das Deck auf diesem Gerät aussieht und womit es verbunden ist.", reglages_sous_m: "Wie das Deck auf diesem Gerät aussieht.", affichage: "Anzeige", avatar_t: "Mein Avatar", avatar_d: "Ihr Profilbild, hier und in Jellyfin (auch auf dem Fernseher). Eine Zeichnung aus der Galerie oder ein Foto.", avatar_b: "Avatar ändern", avatar_note: l => `${l}: kein Avatar, die App erlaubt es nicht.`, avatar_menu: "Meinen Avatar ändern", avatar_ok: "Avatar geändert ✓", avatar_sans: "Kein Jellyfin-Konto auf deinen Namen: bitte den Kapitän, es anzulegen.",
  affichage_d: "Das Deck bringt alles an einen Ort. Die klassische Startseite zeigt eine Karte pro App. Diese Wahl gilt nur für dieses Gerät.",
  interface: "Oberfläche", unifiee: "Das Deck", classique: "Klassisch", langue: "Sprache", theme: "Design", auto: "Auto", clair: "Hell", sombre: "Dunkel",
  defaut_serveur: "Standard des Servers", defaut_serveur_d: "Gilt für Geräte, die nichts eigenes gewählt haben. Zu ändern in den Servereinstellungen.",
  modifier_serveur: "Servereinstellungen öffnen", demo_classique: "In der Demo gibt es die klassische Startseite nicht. Auf deinem Server öffnet dieser Knopf sie.",
  apps: "Verbundene Apps", apps_d: "Das Deck dockt an diese Apps an, ohne sie zu ersetzen: Ihre Daten und Einstellungen bleiben bei ihnen.",
  b_installe: "Vorhanden", b_absent: "Nicht installiert", b_script: "In den Servereinstellungen wählbar", b_pont: "Kompatibel", b_idee: "Noch nicht verbunden",
  l_pont: "„Kompatibel“: selbst installieren und dann in den Servereinstellungen angeben.", l_idee: "„Noch nicht verbunden“: eine Idee, nichts ist angeschlossen.",
  voir_etat: "Zustand der Apps ansehen", erreur_generique: "Das Deck konnte den Server nicht erreichen. Verbindung prüfen und erneut versuchen.", reessayer: "Erneut versuchen", ok: "OK", fermer: "Schließen",
  admin_seul: "Nur für den Kapitän.", progression: "Fortschritt"
},
es: {
  nav_accueil: "Inicio", nav_decouvrir: "Descubrir", nav_encours: "En curso", nav_calendrier: "Calendario", nav_etat: "Estado de las aplicaciones", nav_reglages: "Mis preferencias", compte_t: "Mi cuenta y contraseña", deconnexion: "Cerrar sesión", profil_menu: "Mi perfil",
  chercher: "Buscar una película o una serie", invite: "Invitado", classique_lien: "Abrir el inicio clásico",
  bonjour: "Buenos días", bonsoir: "Buenas noches", tout_ok: "Todo en orden", pannes: n => `${n} aplicaci${n > 1 ? "ones no responden" : "ón no responde"}`,
  sys_vpn_ok: "Descargas protegidas", sys_vpn_ko: "Descargas paradas (VPN caída)", sys_disque: "Disco", sys_libres: "libres", sys_disque_att: "Disco a vigilar", sys_turbo: "Freeleech en C411: piense en Turbo", sys_turbo_d: "Turbo quita los límites y el frenado de las horas punta", sys_turbo_encore: "Turbo aún activo", sys_turbo_encore_d: "Freeleech terminado: ya no se reserva ancho de banda en las horas punta", sys_arrmada: v => `ArrMada ${v} disponible`, sys_insc: n => `Inscripciones abiertas: ${n}`, sys_disque_panne: "Disco averiado", sys_cpu: "Procesador", sys_ram: "Memoria",
  reprendre: "Seguir viendo", recents: "Añadidos recientemente", musique: "Música reciente", prochainement: "Próximamente", demandes: "Mis peticiones",
  en_cours_titre: "En curso", en_cours_sous: "Lo que está llegando al servidor", via: "vía", tout_voir: "Ver todo", tout_afficher: "Ver más +", moins_afficher: "Ver menos −", ouvrir: n => `Abrir ${n}`,
  sans_lien_t: "No hay ninguna cuenta de Jellyfin a tu nombre", sans_lien: n => `Pide al administrador que cree la cuenta «${n}» en Jellyfin: lo que estés viendo y las novedades aparecerán aquí.`,
  rien_reprendre: "Nada que retomar por ahora.", rien_demande: "Aún no hay peticiones.", rien_agenda: "Nada previsto en los próximos 14 días.",
  ne_repond: n => `${n} no responde por ahora. Vuelva a intentarlo en un momento.`,
  decouvrir_sous: "Lo que está de moda, o busca un título.", tous: "Todo", films: "Películas", series: "Series", demander: "Pedir", demande_ok: "Pedido", regarder: "Ver",
  dispo: "Disponible", demande: "Pedido", partiel: "Disponible en parte", voir_plus: "Ver más", aucun_resultat: "Sin resultados", aucun_resultat_d: "Prueba con otra ortografía, o con el título original.",
  invite_note: "No has iniciado sesión: puedes explorar, pero no pedir. Abre la Cubierta desde su dirección habitual para iniciar sesión.",
  demander_t: t => `Pedir «${t}»`, demander_film: "El servidor la busca, la descarga y la ordena. Aparece en Jellyfin en cuanto está lista.",
  demander_serie: "Se piden todas las temporadas. Llegan a medida que los episodios están disponibles.", annuler: "Cancelar", demande_envoyee: t => `Petición enviada: ${t}`,
  compte_non_lie: "Tu cuenta aún no existe en Seerr. Abre Seerr una vez con tu usuario y vuelve a intentarlo.",
  attente: "Esperando aprobación", acceptee: "Aprobada", encours: "En marcha", refusee: "Rechazada",
  reception: "Bajada", envoi: "Subida", client: "Cliente", filtre_cours: "Activas", filtre_finis: "Terminadas", filtre_tous: "Todas",
  rien_telecharge: "No se está descargando nada ahora mismo.", rien_telecharge_d: "En cuanto se pide una película, una serie o un álbum, aparece aquí.",
  e_telechargement: "En camino", e_bloque: "Atascado", e_bloque_d: "Nadie lo envía ahora mismo: se reanuda solo en cuanto vuelva una fuente.", e_partage: "Terminado, compartiendo", e_pause: "En pausa", e_attente: "En cola", e_verif: "Comprobando", e_erreur: "Error", e_fini: "Terminado",
  reste: m => `faltan ${m}`, pause: "Pausar", reprise: "Reanudar", supprimer: "Quitar", supprimer_t: n => `¿Quitar «${n}»?`,
  supprimer_d: "La descarga se detiene y se quita de la lista. Puede volver a empezar sola si el título sigue pedido.", avec_fichiers: "Borrar también los archivos", fait: "Hecho",
  agenda_sous: "Estrenos previstos en las próximas dos semanas", cal_nom: "El calendario de estrenos", aujourdhui: "Hoy", demain: "Mañana", recu: "Ya recibido",
  t_film: "Película", t_serie: "Serie", t_album: "Álbum",
  etat_sous: "Cada aplicación, en directo", ouvrir_origine: "Abrir la aplicación original", repond: ms => `responde en ${ms} ms`, ne_repond_pas: "no responde", non_sondee: "no vigilada aquí",
  r_video: "Películas y series", r_demandes: "Peticiones", r_films: "Películas", r_series: "Series", "r_musique-auto": "Música (seguimiento de artistas)", r_musique: "Música",
  r_sites: "Sitios de búsqueda", r_telechargement: "Descargas", r_livres: "Libros", r_metube: "Vídeos de YouTube para guardar", r_youtube: "YouTube sin anuncios", "r_livres-auto": "Libros (seguimiento de autores)", tourne: "en marcha", demarre: "arrancando…", etat_coulisses: "Entre bastidores (capitán)",
  reglages_sous: "Cómo se ve la Cubierta en este dispositivo y con qué se conecta.", reglages_sous_m: "Cómo se ve la Cubierta en este dispositivo.", affichage: "Visualización", avatar_t: "Mi avatar", avatar_d: "La imagen de tu perfil, aquí y en Jellyfin (también en la tele). Un dibujo de la galería o una foto.", avatar_b: "Cambiar avatar", avatar_note: l => `${l}: sin avatar, la aplicación no lo permite.`, avatar_menu: "Cambiar mi avatar", avatar_ok: "Avatar cambiado ✓", avatar_sans: "No hay cuenta de Jellyfin a tu nombre: pide al capitán que la cree.",
  affichage_d: "La Cubierta lo reúne todo en un solo lugar. El inicio clásico muestra una tarjeta por aplicación. Esta elección solo vale para este dispositivo.",
  interface: "Interfaz", unifiee: "La Cubierta", classique: "Clásica", langue: "Idioma", theme: "Tema", auto: "Auto", clair: "Claro", sombre: "Oscuro",
  defaut_serveur: "Opción por defecto del servidor", defaut_serveur_d: "Se aplica a los dispositivos que no han elegido. Se cambia en los ajustes del servidor.",
  modifier_serveur: "Abrir los ajustes del servidor", demo_classique: "En la demo, el inicio clásico no está disponible. En tu servidor, este botón lo abre.",
  apps: "Aplicaciones conectadas", apps_d: "La Cubierta se conecta a estas aplicaciones sin sustituirlas: sus datos y ajustes se quedan en ellas.",
  b_installe: "Instalada", b_absent: "No instalada", b_script: "A elegir en los ajustes del servidor", b_pont: "Compatible", b_idee: "Aún no conectada",
  l_pont: "«Compatible»: instálela usted mismo y luego indíquela en los ajustes del servidor.", l_idee: "«Aún no conectada»: una idea, no hay nada conectado.",
  voir_etat: "Ver el estado de las aplicaciones", erreur_generique: "La Cubierta no ha podido contactar con el servidor. Compruebe la conexión y vuelva a intentarlo.", reessayer: "Reintentar", ok: "OK", fermer: "Cerrar",
  admin_seul: "Solo para el capitán.", progression: "Progreso"
},
it: {
  nav_accueil: "Home", nav_decouvrir: "Scopri", nav_encours: "In corso", nav_calendrier: "Calendario", nav_etat: "Stato delle app", nav_reglages: "Le mie preferenze", compte_t: "Il mio account e password", deconnexion: "Esci", profil_menu: "Il mio profilo",
  chercher: "Cerca un film o una serie", invite: "Ospite", classique_lien: "Apri la home classica",
  bonjour: "Buongiorno", bonsoir: "Buonasera", tout_ok: "Tutto in ordine", pannes: n => `${n} app non ${n > 1 ? "rispondono" : "risponde"}`,
  sys_vpn_ok: "Download protetti", sys_vpn_ko: "Download fermi (VPN interrotta)", sys_disque: "Disco", sys_libres: "liberi", sys_disque_att: "Disco da controllare", sys_turbo: "Freeleech su C411: valuta il Turbo", sys_turbo_d: "Il Turbo toglie i limiti e il freno delle ore di punta", sys_turbo_encore: "Turbo ancora attivo", sys_turbo_encore_d: "Freeleech finito: la banda non è più tenuta libera nelle ore di punta", sys_arrmada: v => `ArrMada ${v} disponibile`, sys_insc: n => `Iscrizioni aperte: ${n}`, sys_disque_panne: "Disco guasto", sys_cpu: "Processore", sys_ram: "Memoria",
  reprendre: "Continua a guardare", recents: "Aggiunti di recente", musique: "Musica recente", prochainement: "Prossimamente", demandes: "Le mie richieste",
  en_cours_titre: "In corso", en_cours_sous: "Quello che sta arrivando sul server", via: "tramite", tout_voir: "Vedi tutto", tout_afficher: "Mostra altro +", moins_afficher: "Mostra meno −", ouvrir: n => `Apri ${n}`,
  sans_lien_t: "Nessun account Jellyfin a tuo nome", sans_lien: n => `Chiedi all'amministratore di creare l'account «${n}» in Jellyfin: quello che stai guardando e le novità compariranno qui.`,
  rien_reprendre: "Niente da riprendere per ora.", rien_demande: "Ancora nessuna richiesta.", rien_agenda: "Niente in programma nei prossimi 14 giorni.",
  ne_repond: n => `${n} al momento non risponde. Riprova tra poco.`,
  decouvrir_sous: "Le tendenze del momento, oppure cerca un titolo.", tous: "Tutto", films: "Film", series: "Serie", demander: "Richiedi", demande_ok: "Richiesto", regarder: "Guarda",
  dispo: "Disponibile", demande: "Richiesto", partiel: "Disponibile in parte", voir_plus: "Mostra altro", aucun_resultat: "Nessun risultato", aucun_resultat_d: "Prova un'altra grafia, o il titolo originale.",
  invite_note: "Non hai effettuato l'accesso: puoi sfogliare, ma non richiedere. Apri il Ponte dal suo indirizzo abituale per accedere.",
  demander_t: t => `Richiedi «${t}»`, demander_film: "Il server lo cerca, lo scarica e lo sistema. Compare in Jellyfin appena è pronto.",
  demander_serie: "Vengono richieste tutte le stagioni. Arrivano man mano che gli episodi sono disponibili.", annuler: "Annulla", demande_envoyee: t => `Richiesta inviata: ${t}`,
  compte_non_lie: "Il tuo account non esiste ancora in Seerr. Apri Seerr una volta con il tuo nome utente, poi riprova.",
  attente: "In attesa di approvazione", acceptee: "Approvata", encours: "Avviata", refusee: "Rifiutata",
  reception: "Download", envoi: "Upload", client: "Client", filtre_cours: "Attivi", filtre_finis: "Terminati", filtre_tous: "Tutti",
  rien_telecharge: "Al momento non si sta scaricando niente.", rien_telecharge_d: "Appena si richiede un film, una serie o un album, compare qui.",
  e_telechargement: "In arrivo", e_bloque: "Bloccato", e_bloque_d: "Nessuno lo invia in questo momento: riprende da solo appena torna una fonte.", e_partage: "Finito, in condivisione", e_pause: "In pausa", e_attente: "In coda", e_verif: "Verifica", e_erreur: "Errore", e_fini: "Terminato",
  reste: m => `mancano ${m}`, pause: "Metti in pausa", reprise: "Riprendi", supprimer: "Rimuovi", supprimer_t: n => `Rimuovere «${n}»?`,
  supprimer_d: "Il download viene fermato e tolto dalla lista. Può ripartire da solo se il titolo è ancora richiesto.", avec_fichiers: "Elimina anche i file", fait: "Fatto",
  agenda_sous: "Le uscite attese nelle prossime due settimane", cal_nom: "Il calendario delle uscite", aujourdhui: "Oggi", demain: "Domani", recu: "Già arrivato",
  t_film: "Film", t_serie: "Serie", t_album: "Album",
  etat_sous: "Ogni app, in diretta", ouvrir_origine: "Apri l'app originale", repond: ms => `risponde in ${ms} ms`, ne_repond_pas: "non risponde", non_sondee: "non monitorata qui",
  r_video: "Film e serie", r_demandes: "Richieste", r_films: "Film", r_series: "Serie", "r_musique-auto": "Musica (artisti seguiti)", r_musique: "Musica",
  r_sites: "Siti di ricerca", r_telechargement: "Download", r_livres: "Libri", r_metube: "Video di YouTube da conservare", r_youtube: "YouTube senza pubblicità", "r_livres-auto": "Libri (autori seguiti)", tourne: "attivo", demarre: "in avvio…", etat_coulisses: "Dietro le quinte (capitano)",
  reglages_sous: "Come appare il Ponte su questo dispositivo, e a cosa è collegato.", reglages_sous_m: "Come appare il Ponte su questo dispositivo.", affichage: "Aspetto", avatar_t: "Il mio avatar", avatar_d: "L'immagine del tuo profilo, qui e in Jellyfin (anche sulla TV). Un disegno della galleria o una foto.", avatar_b: "Cambia avatar", avatar_note: l => `${l}: nessun avatar, l'app non lo consente.`, avatar_menu: "Cambia il mio avatar", avatar_ok: "Avatar cambiato ✓", avatar_sans: "Nessun account Jellyfin a tuo nome: chiedi al capitano di crearlo.",
  affichage_d: "Il Ponte riunisce tutto in un solo posto. La home classica mostra una scheda per app. La scelta vale solo per questo dispositivo.",
  interface: "Interfaccia", unifiee: "Il Ponte", classique: "Classica", langue: "Lingua", theme: "Tema", auto: "Auto", clair: "Chiaro", sombre: "Scuro",
  defaut_serveur: "Scelta predefinita del server", defaut_serveur_d: "Vale per i dispositivi che non hanno fatto una scelta propria. Si cambia nelle impostazioni del server.",
  modifier_serveur: "Apri le impostazioni del server", demo_classique: "Nella demo la home classica non è disponibile. Sul tuo server, questo pulsante la apre.",
  apps: "App collegate", apps_d: "Il Ponte si collega a queste app senza sostituirle: i loro dati e le loro impostazioni restano dove sono.",
  b_installe: "Presente", b_absent: "Non installata", b_script: "Selezionabile nelle impostazioni del server", b_pont: "Compatibile", b_idee: "Non ancora collegata",
  l_pont: "«Compatibile»: installala tu, poi indicala nelle impostazioni del server.", l_idee: "«Non ancora collegata»: un'idea, niente è collegato.",
  voir_etat: "Vedi lo stato delle app", erreur_generique: "Il Ponte non è riuscito a raggiungere il server. Controlla la connessione, poi riprova.", reessayer: "Riprova", ok: "OK", fermer: "Chiudi",
  admin_seul: "Solo per il capitano.", progression: "Avanzamento"
},
"pt-BR": {
  nav_accueil: "Início", nav_decouvrir: "Descobrir", nav_encours: "Em andamento", nav_calendrier: "Calendário", nav_etat: "Estado dos aplicativos", nav_reglages: "Minhas preferências", compte_t: "Minha conta e senha", deconnexion: "Sair", profil_menu: "Meu perfil",
  chercher: "Buscar um filme ou uma série", invite: "Convidado", classique_lien: "Abrir o início clássico",
  bonjour: "Bom dia", bonsoir: "Boa noite", tout_ok: "Tudo em ordem", pannes: n => `${n} aplicativo${n > 1 ? "s não respondem" : " não responde"}`,
  sys_vpn_ok: "Downloads protegidos", sys_vpn_ko: "Downloads parados (VPN caída)", sys_disque: "Disco", sys_libres: "livres", sys_disque_att: "Disco a vigiar", sys_turbo: "Freeleech no C411: considere o Turbo", sys_turbo_d: "O Turbo tira os limites e o freio dos horários de pico", sys_turbo_encore: "Turbo ainda ativo", sys_turbo_encore_d: "Freeleech encerrado: a banda não é mais preservada nos horários de pico", sys_arrmada: v => `ArrMada ${v} disponível`, sys_insc: n => `Inscrições abertas: ${n}`, sys_disque_panne: "Disco com defeito", sys_cpu: "Processador", sys_ram: "Memória",
  reprendre: "Continuar assistindo", recents: "Adicionados recentemente", musique: "Música recente", prochainement: "Em breve", demandes: "Meus pedidos",
  en_cours_titre: "Em andamento", en_cours_sous: "O que está chegando ao servidor", via: "via", tout_voir: "Ver tudo", tout_afficher: "Ver mais +", moins_afficher: "Ver menos −", ouvrir: n => `Abrir ${n}`,
  sans_lien_t: "Nenhuma conta do Jellyfin no seu nome", sans_lien: n => `Peça ao administrador para criar a conta “${n}” no Jellyfin: o que você está assistindo e as novidades vão aparecer aqui.`,
  rien_reprendre: "Nada para retomar por enquanto.", rien_demande: "Nenhum pedido ainda.", rien_agenda: "Nada previsto nos próximos 14 dias.",
  ne_repond: n => `${n} não está respondendo agora. Tente de novo daqui a pouco.`,
  decouvrir_sous: "O que está em alta, ou busque um título.", tous: "Tudo", films: "Filmes", series: "Séries", demander: "Pedir", demande_ok: "Pedido", regarder: "Assistir",
  dispo: "Disponível", demande: "Pedido", partiel: "Disponível em parte", voir_plus: "Ver mais", aucun_resultat: "Nenhum resultado", aucun_resultat_d: "Tente outra grafia, ou o título original.",
  invite_note: "Você não entrou: pode navegar, mas não pedir. Abra o Convés pelo endereço de sempre para entrar.",
  demander_t: t => `Pedir “${t}”`, demander_film: "O servidor procura, baixa e organiza. Ele aparece no Jellyfin assim que estiver pronto.",
  demander_serie: "Todas as temporadas são pedidas. Elas chegam conforme os episódios ficam disponíveis.", annuler: "Cancelar", demande_envoyee: t => `Pedido enviado: ${t}`,
  compte_non_lie: "Sua conta ainda não existe no Seerr. Abra o Seerr uma vez com o seu usuário e tente de novo.",
  attente: "Aguardando aprovação", acceptee: "Aprovado", encours: "Iniciada", refusee: "Recusado",
  reception: "Download", envoi: "Upload", client: "Cliente", filtre_cours: "Ativos", filtre_finis: "Concluídos", filtre_tous: "Todos",
  rien_telecharge: "Nada está sendo baixado agora.", rien_telecharge_d: "Assim que um filme, uma série ou um álbum é pedido, ele aparece aqui.",
  e_telechargement: "A caminho", e_bloque: "Travado", e_bloque_d: "Ninguém está enviando agora: ele recomeça sozinho assim que uma fonte voltar.", e_partage: "Concluído, compartilhando", e_pause: "Pausado", e_attente: "Na fila", e_verif: "Verificando", e_erreur: "Erro", e_fini: "Concluído",
  reste: m => `faltam ${m}`, pause: "Pausar", reprise: "Retomar", supprimer: "Remover", supprimer_t: n => `Remover “${n}”?`,
  supprimer_d: "O download é parado e retirado da lista. Ele pode recomeçar sozinho se o título ainda estiver pedido.", avec_fichiers: "Apagar também os arquivos", fait: "Feito",
  agenda_sous: "Lançamentos previstos nas próximas duas semanas", cal_nom: "O calendário de lançamentos", aujourdhui: "Hoje", demain: "Amanhã", recu: "Já recebido",
  t_film: "Filme", t_serie: "Série", t_album: "Álbum",
  etat_sous: "Cada aplicativo, ao vivo", ouvrir_origine: "Abrir o aplicativo original", repond: ms => `responde em ${ms} ms`, ne_repond_pas: "não responde", non_sondee: "não monitorado aqui",
  r_video: "Filmes e séries", r_demandes: "Pedidos", r_films: "Filmes", r_series: "Séries", "r_musique-auto": "Música (artistas seguidos)", r_musique: "Música",
  r_sites: "Sites de busca", r_telechargement: "Downloads", r_livres: "Livros", r_metube: "Vídeos do YouTube para guardar", r_youtube: "YouTube sem anúncios", "r_livres-auto": "Livros (autores seguidos)", tourne: "rodando", demarre: "iniciando…", etat_coulisses: "Bastidores (capitão)",
  reglages_sous: "Como o Convés aparece neste aparelho, e ao que ele se conecta.", reglages_sous_m: "Como o Convés aparece neste aparelho.", affichage: "Exibição", avatar_t: "Meu avatar", avatar_d: "A imagem do seu perfil, aqui e no Jellyfin (na TV também). Um desenho da galeria ou uma foto.", avatar_b: "Trocar avatar", avatar_note: l => `${l}: sem avatar, o aplicativo não permite.`, avatar_menu: "Trocar meu avatar", avatar_ok: "Avatar trocado ✓", avatar_sans: "Nenhuma conta do Jellyfin no seu nome: peça ao capitão para criá-la.",
  affichage_d: "O Convés reúne tudo num só lugar. O início clássico mostra um cartão por aplicativo. Essa escolha vale só para este aparelho.",
  interface: "Interface", unifiee: "O Convés", classique: "Clássica", langue: "Idioma", theme: "Tema", auto: "Auto", clair: "Claro", sombre: "Escuro",
  defaut_serveur: "Padrão do servidor", defaut_serveur_d: "Vale para os aparelhos que não fizeram a própria escolha. Muda-se nos ajustes do servidor.",
  modifier_serveur: "Abrir os ajustes do servidor", demo_classique: "Na demonstração, o início clássico não está disponível. No seu servidor, este botão o abre.",
  apps: "Aplicativos conectados", apps_d: "O Convés se conecta a esses aplicativos sem substituí-los: os dados e ajustes deles ficam onde estão.",
  b_installe: "Instalado", b_absent: "Não instalado", b_script: "À escolha nos ajustes do servidor", b_pont: "Compatível", b_idee: "Ainda não conectado",
  l_pont: "“Compatível”: instale você mesmo e depois indique nos ajustes do servidor.", l_idee: "“Ainda não conectado”: uma ideia, nada está ligado.",
  voir_etat: "Ver o estado dos aplicativos", erreur_generique: "O Convés não conseguiu falar com o servidor. Verifique a conexão e tente de novo.", reessayer: "Tentar de novo", ok: "OK", fermer: "Fechar",
  admin_seul: "Só para o capitão.", progression: "Progresso"
}
};
/* Textes de la vue « salle de projection » (accueil centré sur la lecture, bibliothèque, applis, météo). */
const TXT_PLUS = {
fr: { ouvrir_jf: "Voir la fiche", nav_livres: "Livres", tri_auteur: "Auteur", n_albums: n => n > 1 ? `${n} albums` : `${n} album`, tous_artistes: "Tous les artistes",
  bande_son: "Bande son", lecture_prep: "Préparation de la lecture…", lecture_err: "Lecture impossible dans le navigateur. « Voir la fiche » ouvre Jellyfin.", demo_yt: "Démo : la vidéo vient de YouTube (œuvre du domaine public ou sous licence libre), pour imiter au plus près une vraie installation. Sur votre serveur, le film vient de votre propre bibliothèque.", demo_lecture: "Démo : sur votre serveur, le film démarre ici, en plein écran.", sous_titres: "Sous-titres", ss_aucun: "Aucun", retour: "Retour", plein_ecran: "Plein écran",
  nav_films: "Films", nav_series: "Séries", nav_musique: "Musique", plus: "Plus", suivi: "Suivi du serveur",
  films_recents: "Films ajoutés récemment", series_recentes: "Séries ajoutées récemment", albums_recents: "Albums ajoutés récemment", vos_applis: "Regarder, écouter, lire",
  lecture: "Lecture", reprendre_btn: "Reprendre", a_la_une: "À la une", a_reprendre: "À reprendre",
  a_jellyfin: "Films, séries et TV en direct", a_navidrome: "Musique et radios", a_calibreweb: "Lire des livres", a_invidious: "YouTube sans publicité",
  a_metube: "Télécharger une vidéo ou sa musique", a_seerr: "Demander un film ou une série", a_bindery: "Suivre un auteur, trouver un livre", a_lidarr: "Suivre un artiste, ajouter sa musique", demander_t: "Demander un contenu", demander_s: "Le serveur va le chercher et le ranger tout seul : rien d'autre à faire.", soutien_t: "Soutenir ArrMada", soutien_s: "ArrMada est gratuit, sans publicité et fait maison. Si le navire vous rend service, un petit don l'aide à avancer.", soutien_b: "Faire un don",
  tri: "Trier", tri_recent: "Récents", tri_titre: "A à Z", tri_annee: "Année", tri_hasard: "Au hasard", tri_artiste: "Artistes",
  n_titres: n => `${n} titre${n > 1 ? "s" : ""}`, bibli_vide: "Rien ici pour l'instant.", bibli_vide_d: "Ce qui est ajouté au serveur apparaît ici.",
  m_0: "Ciel dégagé", m_1: "Éclaircies", m_3: "Couvert", m_45: "Brouillard", m_51: "Bruine", m_61: "Pluie", m_71: "Neige", m_95: "Orage" },
en: { ouvrir_jf: "View details", nav_livres: "Books", tri_auteur: "Author", n_albums: n => n > 1 ? `${n} albums` : `${n} album`, tous_artistes: "All artists",
  bande_son: "Soundtrack", lecture_prep: "Getting the video ready…", lecture_err: "This can't play in the browser. “View details” opens Jellyfin.", demo_yt: "Demo: the video comes from YouTube (a public-domain or openly licensed work) to mimic a real install as closely as possible. On your server, the movie comes from your own library.", demo_lecture: "Demo: on your server, the movie starts right here, full screen.", sous_titres: "Subtitles", ss_aucun: "Off", retour: "Back", plein_ecran: "Full screen",
  nav_films: "Movies", nav_series: "Shows", nav_musique: "Music", plus: "More", suivi: "Server tracking",
  films_recents: "Recently added movies", series_recentes: "Recently added shows", albums_recents: "Recently added albums", vos_applis: "Watch, listen, read",
  lecture: "Play", reprendre_btn: "Resume", a_la_une: "Featured", a_reprendre: "Continue watching",
  a_jellyfin: "Movies, shows and live TV", a_navidrome: "Music and radio", a_calibreweb: "Read books", a_invidious: "YouTube without ads",
  a_metube: "Download a video or its audio", a_seerr: "Request a movie or a show", a_bindery: "Follow an author, find a book", a_lidarr: "Follow an artist, add their music", demander_t: "Request something", demander_s: "The server fetches it and files it on its own: nothing else to do.", soutien_t: "Support ArrMada", soutien_s: "ArrMada is free, ad-free and home-made. If the ship is useful to you, a small donation helps it move forward.", soutien_b: "Donate",
  tri: "Sort", tri_recent: "Recent", tri_titre: "A to Z", tri_annee: "Year", tri_hasard: "Shuffle", tri_artiste: "Artists",
  n_titres: n => `${n} title${n > 1 ? "s" : ""}`, bibli_vide: "Nothing here yet.", bibli_vide_d: "What is added to the server shows up here.",
  m_0: "Clear sky", m_1: "Sunny spells", m_3: "Overcast", m_45: "Fog", m_51: "Drizzle", m_61: "Rain", m_71: "Snow", m_95: "Thunderstorm" },
de: { ouvrir_jf: "Details ansehen", nav_livres: "Bücher", tri_auteur: "Autor", n_albums: n => n > 1 ? `${n} Alben` : `${n} Album`, tous_artistes: "Alle Künstler",
  bande_son: "Tonspur", lecture_prep: "Wiedergabe wird vorbereitet…", lecture_err: "Im Browser nicht abspielbar. „Details ansehen“ öffnet Jellyfin.", demo_yt: "Demo: Das Video kommt von YouTube (gemeinfrei oder unter freier Lizenz), um eine echte Installation möglichst genau nachzubilden. Auf Ihrem Server kommt der Film aus Ihrer eigenen Bibliothek.", demo_lecture: "Demo: Auf Ihrem Server startet der Film hier im Vollbild.", sous_titres: "Untertitel", ss_aucun: "Aus", retour: "Zurück", plein_ecran: "Vollbild",
  nav_films: "Filme", nav_series: "Serien", nav_musique: "Musik", plus: "Mehr", suivi: "Server-Überblick",
  films_recents: "Neu hinzugefügte Filme", series_recentes: "Neu hinzugefügte Serien", albums_recents: "Neu hinzugefügte Alben", vos_applis: "Schauen, hören, lesen",
  lecture: "Abspielen", reprendre_btn: "Fortsetzen", a_la_une: "Empfohlen", a_reprendre: "Weiterschauen",
  a_jellyfin: "Filme, Serien und Live-TV", a_navidrome: "Musik und Radio", a_calibreweb: "Bücher lesen", a_invidious: "YouTube ohne Werbung",
  a_metube: "Ein Video oder seinen Ton herunterladen", a_seerr: "Einen Film oder eine Serie anfragen", a_bindery: "Autoren folgen, Bücher finden", a_lidarr: "Einem Künstler folgen, seine Musik hinzufügen", demander_t: "Inhalte wünschen", demander_s: "Der Server holt sie und sortiert sie selbst ein: sonst ist nichts zu tun.", soutien_t: "ArrMada unterstützen", soutien_s: "ArrMada ist kostenlos, werbefrei und selbst gemacht. Wenn Ihnen das Schiff hilft, bringt eine kleine Spende es voran.", soutien_b: "Spenden",
  tri: "Sortieren", tri_recent: "Neueste", tri_titre: "A bis Z", tri_annee: "Jahr", tri_hasard: "Zufällig", tri_artiste: "Künstler",
  n_titres: n => `${n} Titel`, bibli_vide: "Hier ist noch nichts.", bibli_vide_d: "Was auf den Server kommt, erscheint hier.",
  m_0: "Klarer Himmel", m_1: "Heiter", m_3: "Bedeckt", m_45: "Nebel", m_51: "Nieselregen", m_61: "Regen", m_71: "Schnee", m_95: "Gewitter" },
es: { ouvrir_jf: "Ver ficha", nav_livres: "Libros", tri_auteur: "Autor", n_albums: n => n > 1 ? `${n} álbumes` : `${n} álbum`, tous_artistes: "Todos los artistas",
  bande_son: "Pista de audio", lecture_prep: "Preparando la reproducción…", lecture_err: "No se puede reproducir en el navegador. «Ver ficha» abre Jellyfin.", demo_yt: "Demo: el vídeo viene de YouTube (dominio público o licencia libre) para imitar lo más posible una instalación real. En su servidor, la película viene de su propia biblioteca.", demo_lecture: "Demo: en su servidor, la película empieza aquí, a pantalla completa.", sous_titres: "Subtítulos", ss_aucun: "No", retour: "Volver", plein_ecran: "Pantalla completa",
  nav_films: "Películas", nav_series: "Series", nav_musique: "Música", plus: "Más", suivi: "Seguimiento del servidor",
  films_recents: "Películas añadidas recientemente", series_recentes: "Series añadidas recientemente", albums_recents: "Álbumes añadidos recientemente", vos_applis: "Ver, escuchar, leer",
  lecture: "Reproducir", reprendre_btn: "Continuar", a_la_une: "Destacado", a_reprendre: "Seguir viendo",
  a_jellyfin: "Películas, series y TV en directo", a_navidrome: "Música y radios", a_calibreweb: "Leer libros", a_invidious: "YouTube sin publicidad",
  a_metube: "Descargar un vídeo o su audio", a_seerr: "Pedir una película o una serie", a_bindery: "Seguir a un autor, encontrar un libro", a_lidarr: "Seguir a un artista, añadir su música", demander_t: "Pedir contenido", demander_s: "El servidor lo busca y lo ordena solo: no hay nada más que hacer.", soutien_t: "Apoyar ArrMada", soutien_s: "ArrMada es gratuito, sin publicidad y hecho en casa. Si el barco te resulta útil, un pequeño donativo lo ayuda a avanzar.", soutien_b: "Donar",
  tri: "Ordenar", tri_recent: "Recientes", tri_titre: "A a Z", tri_annee: "Año", tri_hasard: "Al azar", tri_artiste: "Artistas",
  n_titres: n => `${n} título${n > 1 ? "s" : ""}`, bibli_vide: "Aún no hay nada aquí.", bibli_vide_d: "Lo que se añade al servidor aparece aquí.",
  m_0: "Despejado", m_1: "Claros", m_3: "Cubierto", m_45: "Niebla", m_51: "Llovizna", m_61: "Lluvia", m_71: "Nieve", m_95: "Tormenta" },
it: { ouvrir_jf: "Vedi scheda", nav_livres: "Libri", tri_auteur: "Autore", n_albums: n => `${n} album`, tous_artistes: "Tutti gli artisti",
  bande_son: "Traccia audio", lecture_prep: "Preparazione della riproduzione…", lecture_err: "Impossibile riprodurre nel browser. «Vedi scheda» apre Jellyfin.", demo_yt: "Demo: il video arriva da YouTube (pubblico dominio o licenza libera) per imitare il più possibile un'installazione reale. Sul tuo server il film arriva dalla tua libreria.", demo_lecture: "Demo: sul tuo server il film parte qui, a schermo intero.", sous_titres: "Sottotitoli", ss_aucun: "No", retour: "Indietro", plein_ecran: "Schermo intero",
  nav_films: "Film", nav_series: "Serie", nav_musique: "Musica", plus: "Altro", suivi: "Monitoraggio del server",
  films_recents: "Film aggiunti di recente", series_recentes: "Serie aggiunte di recente", albums_recents: "Album aggiunti di recente", vos_applis: "Guardare, ascoltare, leggere",
  lecture: "Riproduci", reprendre_btn: "Riprendi", a_la_une: "In primo piano", a_reprendre: "Continua a guardare",
  a_jellyfin: "Film, serie e TV in diretta", a_navidrome: "Musica e radio", a_calibreweb: "Leggere libri", a_invidious: "YouTube senza pubblicità",
  a_metube: "Scaricare un video o il suo audio", a_seerr: "Richiedere un film o una serie", a_bindery: "Seguire un autore, trovare un libro", a_lidarr: "Seguire un artista, aggiungere la sua musica", demander_t: "Chiedere un contenuto", demander_s: "Il server lo cerca e lo sistema da solo: non c'è altro da fare.", soutien_t: "Sostenere ArrMada", soutien_s: "ArrMada è gratuito, senza pubblicità e fatto in casa. Se la nave ti è utile, una piccola donazione la aiuta ad andare avanti.", soutien_b: "Fai una donazione",
  tri: "Ordina", tri_recent: "Recenti", tri_titre: "Dalla A alla Z", tri_annee: "Anno", tri_hasard: "Casuale", tri_artiste: "Artisti",
  n_titres: n => `${n} titol${n > 1 ? "i" : "o"}`, bibli_vide: "Ancora niente qui.", bibli_vide_d: "Ciò che arriva sul server compare qui.",
  m_0: "Sereno", m_1: "Schiarite", m_3: "Coperto", m_45: "Nebbia", m_51: "Pioviggine", m_61: "Pioggia", m_71: "Neve", m_95: "Temporale" },
"pt-BR": { ouvrir_jf: "Ver detalhes", nav_livres: "Livros", tri_auteur: "Autor", n_albums: n => n > 1 ? `${n} álbuns` : `${n} álbum`, tous_artistes: "Todos os artistas",
  bande_son: "Faixa de áudio", lecture_prep: "Preparando a reprodução…", lecture_err: "Não dá para reproduzir no navegador. “Ver detalhes” abre o Jellyfin.", demo_yt: "Demo: o vídeo vem do YouTube (domínio público ou licença livre) para imitar ao máximo uma instalação real. No seu servidor, o filme vem da sua própria biblioteca.", demo_lecture: "Demo: no seu servidor, o filme começa aqui, em tela cheia.", sous_titres: "Legendas", ss_aucun: "Desligadas", retour: "Voltar", plein_ecran: "Tela cheia",
  nav_films: "Filmes", nav_series: "Séries", nav_musique: "Música", plus: "Mais", suivi: "Acompanhamento do servidor",
  films_recents: "Filmes adicionados recentemente", series_recentes: "Séries adicionadas recentemente", albums_recents: "Álbuns adicionados recentemente", vos_applis: "Assistir, ouvir, ler",
  lecture: "Assistir", reprendre_btn: "Continuar", a_la_une: "Em destaque", a_reprendre: "Continuar assistindo",
  a_jellyfin: "Filmes, séries e TV ao vivo", a_navidrome: "Música e rádios", a_calibreweb: "Ler livros", a_invidious: "YouTube sem anúncios",
  a_metube: "Baixar um vídeo ou o áudio dele", a_seerr: "Pedir um filme ou uma série", a_bindery: "Seguir um autor, achar um livro", a_lidarr: "Seguir um artista, adicionar suas músicas", demander_t: "Pedir conteúdo", demander_s: "O servidor busca e organiza sozinho: não há mais nada a fazer.", soutien_t: "Apoiar o ArrMada", soutien_s: "O ArrMada é gratuito, sem anúncios e feito em casa. Se o navio te ajuda, uma pequena doação o faz avançar.", soutien_b: "Doar",
  tri: "Ordenar", tri_recent: "Recentes", tri_titre: "A a Z", tri_annee: "Ano", tri_hasard: "Aleatório", tri_artiste: "Artistas",
  n_titres: n => `${n} título${n > 1 ? "s" : ""}`, bibli_vide: "Ainda não há nada aqui.", bibli_vide_d: "O que chega ao servidor aparece aqui.",
  m_0: "Céu limpo", m_1: "Sol entre nuvens", m_3: "Nublado", m_45: "Neblina", m_51: "Garoa", m_61: "Chuva", m_71: "Neve", m_95: "Tempestade" }
};
for (const [k, v] of Object.entries(TXT_PLUS)) Object.assign(TXT[k], v);
/* Aide et Administration : ce que l'accueil classique (Homer) donnait dans « Aide rapide » et « Administration » */
const TXT_AIDE = {
fr: { nav_aide: "Aide", nav_admin: "Administration", chercher_court: "Chercher",
  aide_sous: "L'essentiel pour bien démarrer, sur l'ordinateur comme sur le téléphone.", admin_sous: "Les coulisses du navire, réservées au capitaine.",
  g_pilotage: "Pilotage", g_surveillance: "Surveillance", g_coulisses: "Coulisses des téléchargements",
  n_reglages: "Réglages", n_appareils: "Appareils", n_bilan: "Santé du navire", n_disques: "Disques",
  x_reglages: "Modes et options, sans toucher au script", x_appareils: "Autoriser ou bloquer un appareil", x_authentik: "Comptes et connexion unique",
  "x_pi-hole": "DNS local et blocage des pubs", x_bilan: "Bilan du matin, mises à jour, sauvegarde", x_disques: "Place libre, ménage, disques USB et NAS",
  "x_uptime-kuma": "Teste chaque service toutes les minutes", x_portainer: "Conteneurs : redémarrer, lire les journaux", x_prowlarr: "Sites de recherche, partagés aux *Arr",
  x_qbittorrent: "Torrents, toujours par le VPN", x_autobrr: "Torrents gratuits des trackers privés", x_bazarr: "Sous-titres, réglés d'office",
  x_radarr: "Coulisses des films", x_sonarr: "Coulisses des séries", x_jellyfin: "Le moteur des films et de la TV", x_navidrome: "Le moteur de la musique",
  admin_vide: "Aucune page d'administration n'est déclarée : relancez le script d'installation.",
  manuels_t: "Manuels", manuel_equipage: "Manuel de l'équipage", manuel_equipage_d: "Tout ArrMada expliqué simplement, pas à pas.",
  manuel_capitaine: "Manuel du capitaine", manuel_capitaine_d: "Installation, réglages et dépannage du serveur.", lire_ligne: "Lire en ligne", autres_langues: "Autres langues",
  m_installer: "📲 Installer sur cet appareil", m_installer_d: "Raccourci sur le bureau ou l'écran d'accueil, applis Jellyfin et musique réglées en deux gestes, radios et toute la musique dans VLC.", installer_ouvrir: "Ouvrir la page",
  aide_premiers: "Premiers pas", aide_mobiles: "Applis mobiles et liseuses", aide_bon: "Bon à savoir",
  p_regarder: "Regarder", p_regarder_d: "Touchez une affiche, puis « Lecture ». La lecture reprend là où vous vous étiez arrêté, sur tous vos appareils.",
  p_demander: "Demander un film ou une série", p_demander_d: n => `Onglet « ${n} » : cherchez un titre, puis « Demander ». Il est téléchargé et apparaît ici tout seul.`,
  p_musique: "Ajouter de la musique", p_musique_d: "Touchez « Suivre un artiste, ajouter sa musique » sur l'accueil : ses albums arrivent seuls dans « Musique ».",
  p_livres: "Demander un livre", p_livres_d: "Touchez « Suivre un auteur, trouver un livre » sur l'accueil : le livre arrive seul dans « Livres ».",
  p_youtube: "Garder une vidéo YouTube", p_youtube_d: "Dans MeTube (en anglais) : collez le lien, choisissez « Video » (ou « Audio » pour la musique seule), puis « Download ».",
  p_suivi: "Suivre ce qui arrive", p_suivi_d: n => `Menu « Plus », puis « ${n} » : les téléchargements en route et le temps qu'il leur reste.`,
  m_jellyfin: "Films et séries : Jellyfin", m_jellyfin_d: "Appli « Jellyfin » (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) ou Swiftfin (Apple TV). Adresse du serveur :",
  m_musique: "Musique sur le téléphone", m_musique_d: "Symfonium (Android), Amperfy (iPhone) ou Substreamer (Android, iPhone), avec votre compte Navidrome. Serveur :",
  m_youtube: "YouTube sans pub : Invidious", m_youtube_d: "Dans un lien YouTube, remplacez www.youtube.com par l'adresse d'Invidious. Applis : Clipious (Android), Yattee (iPhone). Adresse :",
  m_opds: "Livres dans une appli de lecture", m_opds_d: "KOReader, Moon+ Reader… ajoutez cette adresse, avec votre compte Calibre-Web :",
  m_kobo: "Livres : Kobo", m_kobo_d: "Le capitaine active d'abord la synchro Kobo ; il vous donne ensuite l'adresse à recopier dans la liseuse (manuel de l'équipage, « Livres »).", m_liseuse: "Kindle, PocketBook", m_liseuse_d: "Dans « Livres », ouvrir un livre puis « Envoyer à ma liseuse » : il arrive tout seul sur la liseuse.",
  b_ecran: "Le Pont comme une appli", b_ecran_d: "Sur téléphone, menu du navigateur › « Ajouter à l'écran d'accueil » : le Pont s'ouvre en plein écran.",
  b_etat: "Une appli ne répond pas ?", b_etat_d: n => `Menu « Plus », puis « ${n} » : vert, elle répond ; rouge, elle est en panne. Souvent, une minute de patience suffit.`,
  b_signal: "Un film qui cloche ?", b_signal_d: "Mauvais titre, mauvaise affiche, pas de son : ouvrez le film, puis « Un souci avec ce titre ? ». Le Pont propose la bonne fiche ou va chercher une autre version, sans attendre le capitaine.", b_vpn: "VPN", b_vpn_d: "Les téléchargements passent par le VPN, qui cache l'adresse de la maison. S'il est coupé, ils se mettent en pause tout seuls.",
  b_maj: "Mises à jour", b_maj_d: "Automatiques le dimanche vers 4 h du matin : une courte coupure est possible.",
  b_classique: "L'accueil classique", b_classique_d: "Toujours là, avec toutes les applis en cartes : menu « Plus ». Le choix est retenu sur cet appareil.",
  copier: "Copier", copie: "Adresse copiée" },
en: { nav_aide: "Help", nav_admin: "Administration", chercher_court: "Search",
  aide_sous: "The essentials to get started, on the computer as well as on the phone.", admin_sous: "Behind the scenes of the ship, for the captain only.",
  g_pilotage: "Helm", g_surveillance: "Monitoring", g_coulisses: "Download back office",
  n_reglages: "Settings", n_appareils: "Devices", n_bilan: "Ship's health", n_disques: "Disks",
  x_reglages: "Modes and options, without touching the script", x_appareils: "Allow or block a device", x_authentik: "Accounts and single sign-on",
  "x_pi-hole": "Local DNS and ad blocking", x_bilan: "Morning check, updates, backup", x_disques: "Free space, clean-up, USB disks and NAS",
  "x_uptime-kuma": "Tests every service every minute", x_portainer: "Containers: restart, read the logs", x_prowlarr: "Search sites, shared with the *Arrs",
  x_qbittorrent: "Torrents, always through the VPN", x_autobrr: "Free torrents from private trackers", x_bazarr: "Subtitles, set up for you",
  x_radarr: "Movies back office", x_sonarr: "Shows back office", x_jellyfin: "The engine behind movies and TV", x_navidrome: "The engine behind music",
  admin_vide: "No administration page is declared: run the install script again.",
  manuels_t: "Manuals", manuel_equipage: "Crew manual", manuel_equipage_d: "All of ArrMada, explained simply, step by step.",
  manuel_capitaine: "Captain's manual", manuel_capitaine_d: "Installing, setting up and troubleshooting the server.", lire_ligne: "Read online", autres_langues: "Other languages",
  m_installer: "📲 Install on this device", m_installer_d: "Shortcut on the desktop or home screen, Jellyfin and music apps set up in two steps, radios and all the music in VLC.", installer_ouvrir: "Open the page",
  aide_premiers: "First steps", aide_mobiles: "Mobile apps and e-readers", aide_bon: "Good to know",
  p_regarder: "Watch", p_regarder_d: "Tap a poster, then “Play”. Playback resumes where you left off, on all your devices.",
  p_demander: "Request a movie or a show", p_demander_d: n => `“${n}” tab: search for a title, then “Request”. It is downloaded and shows up here on its own.`,
  p_musique: "Add music", p_musique_d: "Tap “Follow an artist, add their music” on the home page: their albums land in “Music” on their own.",
  p_livres: "Request a book", p_livres_d: "Tap “Follow an author, find a book” on the home page: the book lands in “Books” on its own.",
  p_youtube: "Keep a YouTube video", p_youtube_d: "In MeTube: paste the link, pick “Video” (or “Audio” for the music only), then “Download”.",
  p_suivi: "Follow what's coming", p_suivi_d: n => `“More” menu, then “${n}”: downloads on their way and the time they have left.`,
  m_jellyfin: "Movies and shows: Jellyfin", m_jellyfin_d: "“Jellyfin” app (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) or Swiftfin (Apple TV). Server address:",
  m_musique: "Music on your phone", m_musique_d: "Symfonium (Android), Amperfy (iPhone) or Substreamer (Android, iPhone), with your Navidrome account. Server:",
  m_youtube: "Ad-free YouTube: Invidious", m_youtube_d: "In a YouTube link, replace www.youtube.com with the Invidious address. Apps: Clipious (Android), Yattee (iPhone). Address:",
  m_opds: "Books in a reading app", m_opds_d: "KOReader, Moon+ Reader… add this address, with your Calibre-Web account:",
  m_kobo: "Books: Kobo", m_kobo_d: "The captain first turns on Kobo sync, then gives you the address to copy into the e-reader (crew manual, “Books”).", m_liseuse: "Kindle, PocketBook", m_liseuse_d: "In « Books », open a book then « Send to my e-reader »: it arrives on the e-reader on its own.",
  b_ecran: "The Deck as an app", b_ecran_d: "On a phone, browser menu › “Add to Home screen”: The Deck opens full screen.",
  b_etat: "An app isn't responding?", b_etat_d: n => `“More” menu, then “${n}”: green, it responds; red, it is down. Often, a minute of patience is enough.`,
  b_signal: "A movie looks wrong?", b_signal_d: "Wrong title, wrong poster, no sound: open the movie, then « Something wrong with this title? ». The Deck suggests the right info or fetches another version, no need to wait for the captain.", b_vpn: "VPN", b_vpn_d: "Downloads go through the VPN, which hides the home address. If it drops, they pause on their own.",
  b_maj: "Updates", b_maj_d: "Automatic on Sundays around 4 am: a short outage is possible.",
  b_classique: "The classic home page", b_classique_d: "Still there, with every app as a card: “More” menu. The choice is remembered on this device.",
  copier: "Copy", copie: "Address copied" },
de: { nav_aide: "Hilfe", nav_admin: "Verwaltung", chercher_court: "Suchen",
  aide_sous: "Das Wichtigste für den Start, am Computer wie am Telefon.", admin_sous: "Hinter den Kulissen des Schiffs, nur für den Kapitän.",
  g_pilotage: "Steuerung", g_surveillance: "Überwachung", g_coulisses: "Downloads hinter den Kulissen",
  n_reglages: "Einstellungen", n_appareils: "Geräte", n_bilan: "Gesundheit des Schiffs", n_disques: "Festplatten",
  x_reglages: "Modi und Optionen, ohne das Skript anzufassen", x_appareils: "Ein Gerät erlauben oder sperren", x_authentik: "Konten und Single Sign-on",
  "x_pi-hole": "Lokales DNS und Werbeblocker", x_bilan: "Morgenbericht, Updates, Sicherung", x_disques: "Freier Platz, Aufräumen, USB-Platten und NAS",
  "x_uptime-kuma": "Prüft jeden Dienst jede Minute", x_portainer: "Container: neu starten, Protokolle lesen", x_prowlarr: "Suchseiten, für alle *Arr",
  x_qbittorrent: "Torrents, immer über das VPN", x_autobrr: "Freie Torrents privater Tracker", x_bazarr: "Untertitel, schon eingerichtet",
  x_radarr: "Filme hinter den Kulissen", x_sonarr: "Serien hinter den Kulissen", x_jellyfin: "Der Motor für Filme und TV", x_navidrome: "Der Motor für Musik",
  admin_vide: "Keine Verwaltungsseite eingetragen: das Installationsskript erneut ausführen.",
  manuels_t: "Handbücher", manuel_equipage: "Handbuch der Crew", manuel_equipage_d: "Ganz ArrMada, einfach und Schritt für Schritt erklärt.",
  manuel_capitaine: "Handbuch des Kapitäns", manuel_capitaine_d: "Installation, Einstellungen und Fehlersuche am Server.", lire_ligne: "Online lesen", autres_langues: "Andere Sprachen",
  m_installer: "📲 Auf diesem Gerät einrichten", m_installer_d: "Verknüpfung auf dem Desktop oder Startbildschirm, Jellyfin- und Musik-Apps in zwei Schritten, Radios und die ganze Musik in VLC.", installer_ouvrir: "Seite öffnen",
  aide_premiers: "Erste Schritte", aide_mobiles: "Mobile Apps und E-Reader", aide_bon: "Gut zu wissen",
  p_regarder: "Schauen", p_regarder_d: "Ein Plakat antippen, dann „Abspielen“. Die Wiedergabe geht dort weiter, wo Sie aufgehört haben, auf allen Geräten.",
  p_demander: "Einen Film oder eine Serie anfragen", p_demander_d: n => `Reiter „${n}“: Titel suchen, dann „Anfragen“. Er wird geladen und erscheint hier von selbst.`,
  p_musique: "Musik hinzufügen", p_musique_d: "Auf der Startseite „Einem Künstler folgen, seine Musik hinzufügen“ antippen: Seine Alben landen von selbst unter „Musik“.",
  p_livres: "Ein Buch anfragen", p_livres_d: "Auf der Startseite „Autoren folgen, Bücher finden“ antippen: Das Buch landet von selbst unter „Bücher“.",
  p_youtube: "Ein YouTube-Video behalten", p_youtube_d: "In MeTube (auf Englisch): Link einfügen, „Video“ wählen (oder „Audio“ nur für die Musik), dann „Download“.",
  p_suivi: "Verfolgen, was kommt", p_suivi_d: n => `Menü „Mehr“, dann „${n}“: laufende Downloads und ihre Restzeit.`,
  m_jellyfin: "Filme und Serien: Jellyfin", m_jellyfin_d: "App „Jellyfin“ (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) oder Swiftfin (Apple TV). Serveradresse:",
  m_musique: "Musik auf dem Handy", m_musique_d: "Symfonium (Android), Amperfy (iPhone) oder Substreamer (Android, iPhone), mit Ihrem Navidrome-Konto. Server:",
  m_youtube: "YouTube ohne Werbung: Invidious", m_youtube_d: "In einem YouTube-Link www.youtube.com durch die Invidious-Adresse ersetzen. Apps: Clipious (Android), Yattee (iPhone). Adresse:",
  m_opds: "Bücher in einer Lese-App", m_opds_d: "KOReader, Moon+ Reader… diese Adresse mit Ihrem Calibre-Web-Konto hinzufügen:",
  m_kobo: "Bücher: Kobo", m_kobo_d: "Der Kapitän aktiviert zuerst die Kobo-Synchronisation und gibt Ihnen dann die Adresse für den E-Reader (Handbuch der Crew, „Bücher“).", m_liseuse: "Kindle, PocketBook", m_liseuse_d: "Unter „Bücher“ ein Buch öffnen, dann „An meinen E-Reader senden“: es kommt von selbst auf dem E-Reader an.",
  b_ecran: "Das Deck als App", b_ecran_d: "Am Telefon, Browsermenü › „Zum Startbildschirm hinzufügen“: Das Deck öffnet sich im Vollbild.",
  b_etat: "Eine App antwortet nicht?", b_etat_d: n => `Menü „Mehr“, dann „${n}“: grün, sie antwortet; rot, sie ist ausgefallen. Oft genügt eine Minute Geduld.`,
  b_signal: "Stimmt bei einem Film etwas nicht?", b_signal_d: "Falscher Titel, falsches Poster, kein Ton: Film öffnen, dann „Stimmt etwas mit diesem Titel nicht?“. Das Deck schlägt die richtigen Angaben vor oder holt eine andere Version, ohne auf den Kapitän zu warten.", b_vpn: "VPN", b_vpn_d: "Downloads laufen über das VPN, das die Adresse des Hauses verbirgt. Fällt es aus, pausieren sie von selbst.",
  b_maj: "Updates", b_maj_d: "Automatisch sonntags gegen 4 Uhr: eine kurze Unterbrechung ist möglich.",
  b_classique: "Die klassische Startseite", b_classique_d: "Immer noch da, mit allen Apps als Karten: Menü „Mehr“. Die Wahl gilt für dieses Gerät.",
  copier: "Kopieren", copie: "Adresse kopiert" },
es: { nav_aide: "Ayuda", nav_admin: "Administración", chercher_court: "Buscar",
  aide_sous: "Lo esencial para empezar, en el ordenador y en el teléfono.", admin_sous: "Entre bastidores del barco, solo para el capitán.",
  g_pilotage: "Mando", g_surveillance: "Vigilancia", g_coulisses: "Descargas entre bastidores",
  n_reglages: "Ajustes", n_appareils: "Aparatos", n_bilan: "Salud del barco", n_disques: "Discos",
  x_reglages: "Modos y opciones, sin tocar el script", x_appareils: "Autorizar o bloquear un dispositivo", x_authentik: "Cuentas e inicio de sesión único",
  "x_pi-hole": "DNS local y bloqueo de anuncios", x_bilan: "Informe matinal, actualizaciones, copia de seguridad", x_disques: "Espacio libre, limpieza, discos USB y NAS",
  "x_uptime-kuma": "Prueba cada servicio cada minuto", x_portainer: "Contenedores: reiniciar, leer los registros", x_prowlarr: "Sitios de búsqueda, compartidos con los *Arr",
  x_qbittorrent: "Torrents, siempre por la VPN", x_autobrr: "Torrents gratuitos de trackers privados", x_bazarr: "Subtítulos, ya configurados",
  x_radarr: "Películas entre bastidores", x_sonarr: "Series entre bastidores", x_jellyfin: "El motor de películas y TV", x_navidrome: "El motor de la música",
  admin_vide: "No hay ninguna página de administración declarada: vuelve a ejecutar el script de instalación.",
  manuels_t: "Manuales", manuel_equipage: "Manual de la tripulación", manuel_equipage_d: "Todo ArrMada explicado de forma sencilla, paso a paso.",
  manuel_capitaine: "Manual del capitán", manuel_capitaine_d: "Instalación, ajustes y solución de problemas del servidor.", lire_ligne: "Leer en línea", autres_langues: "Otros idiomas",
  m_installer: "📲 Instalar en este dispositivo", m_installer_d: "Acceso directo en el escritorio o la pantalla de inicio, apps de Jellyfin y música en dos pasos, radios y toda la música en VLC.", installer_ouvrir: "Abrir la página",
  aide_premiers: "Primeros pasos", aide_mobiles: "Apps móviles y lectores", aide_bon: "Conviene saber",
  p_regarder: "Ver", p_regarder_d: "Toca un póster y luego «Reproducir». La reproducción sigue donde la dejaste, en todos tus dispositivos.",
  p_demander: "Pedir una película o una serie", p_demander_d: n => `Pestaña «${n}»: busca un título y luego «Pedir». Se descarga y aparece aquí sola.`,
  p_musique: "Añadir música", p_musique_d: "Toca «Seguir a un artista, añadir su música» en el inicio: sus álbumes llegan solos a «Música».",
  p_livres: "Pedir un libro", p_livres_d: "Toca «Seguir a un autor, encontrar un libro» en el inicio: el libro llega solo a «Libros».",
  p_youtube: "Guardar un vídeo de YouTube", p_youtube_d: "En MeTube (en inglés): pega el enlace, elige «Video» (o «Audio» solo para la música) y luego «Download».",
  p_suivi: "Seguir lo que llega", p_suivi_d: n => `Menú «Más» y luego «${n}»: las descargas en camino y el tiempo que les queda.`,
  m_jellyfin: "Películas y series: Jellyfin", m_jellyfin_d: "App «Jellyfin» (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) o Swiftfin (Apple TV). Dirección del servidor:",
  m_musique: "Música en el móvil", m_musique_d: "Symfonium (Android), Amperfy (iPhone) o Substreamer (Android, iPhone), con tu cuenta de Navidrome. Servidor:",
  m_youtube: "YouTube sin anuncios: Invidious", m_youtube_d: "En un enlace de YouTube, cambia www.youtube.com por la dirección de Invidious. Apps: Clipious (Android), Yattee (iPhone). Dirección:",
  m_opds: "Libros en una app de lectura", m_opds_d: "KOReader, Moon+ Reader… añade esta dirección con tu cuenta de Calibre-Web:",
  m_kobo: "Libros: Kobo", m_kobo_d: "El capitán activa primero la sincronización Kobo y luego te da la dirección que hay que copiar en el lector (manual de la tripulación, «Libros»).", m_liseuse: "Kindle, PocketBook", m_liseuse_d: "En «Libros», abre un libro y luego «Enviar a mi lector»: llega solo al lector.",
  b_ecran: "La Cubierta como una app", b_ecran_d: "En el teléfono, menú del navegador › «Añadir a pantalla de inicio»: La Cubierta se abre a pantalla completa.",
  b_etat: "¿Una app no responde?", b_etat_d: n => `Menú «Más» y luego «${n}»: verde, responde; rojo, está caída. A menudo basta con esperar un minuto.`,
  b_signal: "¿Una película falla?", b_signal_d: "Título o póster equivocado, sin sonido: abre la película y luego «¿Algún problema con este título?». La Cubierta propone la ficha correcta o busca otra versión, sin esperar al capitán.", b_vpn: "VPN", b_vpn_d: "Las descargas pasan por la VPN, que oculta la dirección de la casa. Si se corta, se pausan solas.",
  b_maj: "Actualizaciones", b_maj_d: "Automáticas los domingos hacia las 4 de la mañana: puede haber un corte breve.",
  b_classique: "El inicio clásico", b_classique_d: "Sigue ahí, con todas las apps en tarjetas: menú «Más». La elección se recuerda en este dispositivo.",
  copier: "Copiar", copie: "Dirección copiada" },
it: { nav_aide: "Aiuto", nav_admin: "Amministrazione", chercher_court: "Cerca",
  aide_sous: "L'essenziale per iniziare, sul computer come sul telefono.", admin_sous: "Dietro le quinte della nave, solo per il capitano.",
  g_pilotage: "Comando", g_surveillance: "Sorveglianza", g_coulisses: "Download dietro le quinte",
  n_reglages: "Impostazioni", n_appareils: "Dispositivi", n_bilan: "Salute della nave", n_disques: "Dischi",
  x_reglages: "Modalità e opzioni, senza toccare lo script", x_appareils: "Autorizzare o bloccare un dispositivo", x_authentik: "Account e accesso unico",
  "x_pi-hole": "DNS locale e blocco della pubblicità", x_bilan: "Rapporto del mattino, aggiornamenti, backup", x_disques: "Spazio libero, pulizia, dischi USB e NAS",
  "x_uptime-kuma": "Prova ogni servizio ogni minuto", x_portainer: "Container: riavviare, leggere i log", x_prowlarr: "Siti di ricerca, condivisi con gli *Arr",
  x_qbittorrent: "Torrent, sempre tramite la VPN", x_autobrr: "Torrent gratuiti dei tracker privati", x_bazarr: "Sottotitoli, già impostati",
  x_radarr: "Film dietro le quinte", x_sonarr: "Serie dietro le quinte", x_jellyfin: "Il motore di film e TV", x_navidrome: "Il motore della musica",
  admin_vide: "Nessuna pagina di amministrazione dichiarata: rilanciare lo script di installazione.",
  manuels_t: "Manuali", manuel_equipage: "Manuale dell'equipaggio", manuel_equipage_d: "Tutto ArrMada spiegato semplicemente, passo dopo passo.",
  manuel_capitaine: "Manuale del capitano", manuel_capitaine_d: "Installazione, impostazioni e risoluzione dei problemi del server.", lire_ligne: "Leggi online", autres_langues: "Altre lingue",
  m_installer: "📲 Installa su questo dispositivo", m_installer_d: "Collegamento sul desktop o nella schermata Home, app Jellyfin e musica in due passi, radio e tutta la musica in VLC.", installer_ouvrir: "Apri la pagina",
  aide_premiers: "Primi passi", aide_mobiles: "App mobili ed e-reader", aide_bon: "Buono a sapersi",
  p_regarder: "Guardare", p_regarder_d: "Tocca una locandina, poi «Riproduci». La riproduzione riprende da dove l'avevi lasciata, su tutti i dispositivi.",
  p_demander: "Richiedere un film o una serie", p_demander_d: n => `Scheda «${n}»: cerca un titolo, poi «Richiedi». Viene scaricato e compare qui da solo.`,
  p_musique: "Aggiungere musica", p_musique_d: "Tocca «Seguire un artista, aggiungere la sua musica» nella home: i suoi album arrivano da soli in «Musica».",
  p_livres: "Richiedere un libro", p_livres_d: "Tocca «Seguire un autore, trovare un libro» nella home: il libro arriva da solo in «Libri».",
  p_youtube: "Tenere un video di YouTube", p_youtube_d: "In MeTube (in inglese): incolla il link, scegli «Video» (o «Audio» per la sola musica), poi «Download».",
  p_suivi: "Seguire ciò che arriva", p_suivi_d: n => `Menu «Altro», poi «${n}»: i download in corso e il tempo che manca.`,
  m_jellyfin: "Film e serie: Jellyfin", m_jellyfin_d: "App «Jellyfin» (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) o Swiftfin (Apple TV). Indirizzo del server:",
  m_musique: "Musica sul telefono", m_musique_d: "Symfonium (Android), Amperfy (iPhone) o Substreamer (Android, iPhone), con il tuo account Navidrome. Server:",
  m_youtube: "YouTube senza pubblicità: Invidious", m_youtube_d: "In un link di YouTube, sostituisci www.youtube.com con l'indirizzo di Invidious. App: Clipious (Android), Yattee (iPhone). Indirizzo:",
  m_opds: "Libri in un'app di lettura", m_opds_d: "KOReader, Moon+ Reader… aggiungi questo indirizzo con il tuo account Calibre-Web:",
  m_kobo: "Libri: Kobo", m_kobo_d: "Il capitano attiva prima la sincronizzazione Kobo, poi ti dà l'indirizzo da copiare nell'e-reader (manuale dell'equipaggio, «Libri»).", m_liseuse: "Kindle, PocketBook", m_liseuse_d: "In « Libri », apri un libro e poi « Invia al mio e-reader »: arriva da solo sull'e-reader.",
  b_ecran: "Il Ponte come un'app", b_ecran_d: "Sul telefono, menu del browser › «Aggiungi a schermata Home»: il Ponte si apre a schermo intero.",
  b_etat: "Un'app non risponde?", b_etat_d: n => `Menu «Altro», poi «${n}»: verde, risponde; rosso, è guasta. Spesso basta un minuto di pazienza.`,
  b_signal: "Un film non va?", b_signal_d: "Titolo o locandina sbagliati, niente audio: apri il film, poi «Qualcosa non va con questo titolo?». Il Ponte propone la scheda giusta o cerca un'altra versione, senza aspettare il capitano.", b_vpn: "VPN", b_vpn_d: "I download passano dalla VPN, che nasconde l'indirizzo di casa. Se cade, si mettono in pausa da soli.",
  b_maj: "Aggiornamenti", b_maj_d: "Automatici la domenica verso le 4 del mattino: è possibile una breve interruzione.",
  b_classique: "La home classica", b_classique_d: "Sempre lì, con tutte le app in schede: menu «Altro». La scelta resta su questo dispositivo.",
  copier: "Copia", copie: "Indirizzo copiato" },
"pt-BR": { nav_aide: "Ajuda", nav_admin: "Administração", chercher_court: "Buscar",
  aide_sous: "O essencial para começar, no computador e no celular.", admin_sous: "Os bastidores do navio, só para o capitão.",
  g_pilotage: "Comando", g_surveillance: "Monitoramento", g_coulisses: "Bastidores dos downloads",
  n_reglages: "Configurações", n_appareils: "Aparelhos", n_bilan: "Saúde do navio", n_disques: "Discos",
  x_reglages: "Modos e opções, sem mexer no script", x_appareils: "Autorizar ou bloquear um aparelho", x_authentik: "Contas e login único",
  "x_pi-hole": "DNS local e bloqueio de anúncios", x_bilan: "Relatório da manhã, atualizações, backup", x_disques: "Espaço livre, limpeza, discos USB e NAS",
  "x_uptime-kuma": "Testa cada serviço a cada minuto", x_portainer: "Contêineres: reiniciar, ler os logs", x_prowlarr: "Sites de busca, compartilhados com os *Arr",
  x_qbittorrent: "Torrents, sempre pela VPN", x_autobrr: "Torrents gratuitos de trackers privados", x_bazarr: "Legendas, já configuradas",
  x_radarr: "Bastidores dos filmes", x_sonarr: "Bastidores das séries", x_jellyfin: "O motor dos filmes e da TV", x_navidrome: "O motor da música",
  admin_vide: "Nenhuma página de administração declarada: rode o script de instalação de novo.",
  manuels_t: "Manuais", manuel_equipage: "Manual da tripulação", manuel_equipage_d: "Todo o ArrMada explicado de forma simples, passo a passo.",
  manuel_capitaine: "Manual do capitão", manuel_capitaine_d: "Instalação, configurações e solução de problemas do servidor.", lire_ligne: "Ler on-line", autres_langues: "Outros idiomas",
  m_installer: "📲 Instalar neste aparelho", m_installer_d: "Atalho na área de trabalho ou na tela inicial, apps do Jellyfin e de música em dois passos, rádios e toda a música no VLC.", installer_ouvrir: "Abrir a página",
  aide_premiers: "Primeiros passos", aide_mobiles: "Apps de celular e leitores", aide_bon: "Bom saber",
  p_regarder: "Assistir", p_regarder_d: "Toque num pôster e depois em “Assistir”. A reprodução continua de onde parou, em todos os seus aparelhos.",
  p_demander: "Pedir um filme ou uma série", p_demander_d: n => `Aba “${n}”: busque um título e depois “Pedir”. Ele é baixado e aparece aqui sozinho.`,
  p_musique: "Adicionar música", p_musique_d: "Toque em “Seguir um artista, adicionar suas músicas” no início: os álbuns chegam sozinhos em “Música”.",
  p_livres: "Pedir um livro", p_livres_d: "Toque em “Seguir um autor, achar um livro” no início: o livro chega sozinho em “Livros”.",
  p_youtube: "Guardar um vídeo do YouTube", p_youtube_d: "No MeTube (em inglês): cole o link, escolha “Video” (ou “Audio” só para a música) e depois “Download”.",
  p_suivi: "Acompanhar o que está chegando", p_suivi_d: n => `Menu “Mais” e depois “${n}”: os downloads a caminho e o tempo que falta.`,
  m_jellyfin: "Filmes e séries: Jellyfin", m_jellyfin_d: "App “Jellyfin” (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) ou Swiftfin (Apple TV). Endereço do servidor:",
  m_musique: "Música no celular", m_musique_d: "Symfonium (Android), Amperfy (iPhone) ou Substreamer (Android, iPhone), com sua conta do Navidrome. Servidor:",
  m_youtube: "YouTube sem anúncios: Invidious", m_youtube_d: "Num link do YouTube, troque www.youtube.com pelo endereço do Invidious. Apps: Clipious (Android), Yattee (iPhone). Endereço:",
  m_opds: "Livros em um app de leitura", m_opds_d: "KOReader, Moon+ Reader… adicione este endereço com sua conta do Calibre-Web:",
  m_kobo: "Livros: Kobo", m_kobo_d: "O capitão ativa primeiro a sincronização Kobo e depois passa o endereço para copiar no leitor (manual da tripulação, “Livros”).", m_liseuse: "Kindle, PocketBook", m_liseuse_d: "Em « Livros », abra um livro e depois « Enviar para meu leitor »: ele chega sozinho no leitor.",
  b_ecran: "O Convés como um app", b_ecran_d: "No celular, menu do navegador › “Adicionar à tela inicial”: o Convés abre em tela cheia.",
  b_etat: "Um app não responde?", b_etat_d: n => `Menu “Mais” e depois “${n}”: verde, responde; vermelho, está fora do ar. Muitas vezes, basta esperar um minuto.`,
  b_signal: "Um filme com problema?", b_signal_d: "Título ou pôster errado, sem som: abra o filme e depois «Algum problema com este título?». O Convés sugere a ficha certa ou busca outra versão, sem esperar o capitão.", b_vpn: "VPN", b_vpn_d: "Os downloads passam pela VPN, que esconde o endereço da casa. Se ela cair, eles pausam sozinhos.",
  b_maj: "Atualizações", b_maj_d: "Automáticas aos domingos por volta das 4 da manhã: pode haver uma breve interrupção.",
  b_classique: "O início clássico", b_classique_d: "Continua lá, com todos os apps em cartões: menu “Mais”. A escolha fica salva neste aparelho.",
  copier: "Copiar", copie: "Endereço copiado" }
};
for (const [k, v] of Object.entries(TXT_AIDE)) Object.assign(TXT[k], v);
/* Invité (sans compte, rien n'est retenu), lecteur de musique et livres du Pont */
const TXT_INVITE = {
fr: { invite_nom: "Invité", mode_invite: "Mode invité", invite_bandeau: (m, l) => { const x = ["films", "séries", "musique", "livres"].filter((_, i) => i < 2 || (i === 2 ? m : l)); return "Mode invité : " + x.slice(0, -1).join(", ") + " et " + x[x.length - 1] + ", sans rien retenir de ce qui est regardé."; }, se_connecter: "Se connecter",
  ecouter_album: "Écouter l'album", n_pistes: n => n > 1 ? `${n} morceaux` : `${n} morceau`, piste_prec: "Morceau précédent", piste_suiv: "Morceau suivant", jouer: "Lecture", pause_t: "Pause",
  musique_err: "Ce morceau ne passe pas dans le navigateur : on passe au suivant.", lecteur_fermer: "Fermer le lecteur",
  livre_lire: "Lire", livre_telecharger: f => `Télécharger (${f})`, livre_rien: "Aucun format lisible ici.",
  livre_note: "PDF : s'ouvre dans le navigateur. EPUB et les autres : se téléchargent et s'ouvrent dans l'appli de lecture (Livres, Play Livres, KOReader…).",
  lis_envoyer: "Envoyer à ma liseuse", lis_vers: a => `Envoyer à ma liseuse (${a})`, lis_changer: "Changer l'adresse", lis_adresse: "Adresse e-mail de la liseuse",
  lis_aide_kindle: e => `Kindle : sur le site d'Amazon, « Contenus et appareils » › Préférences › Documents personnels. Ajoutez-y ${e} aux e-mails approuvés, sinon Amazon refuse le livre ; l'adresse « …@kindle.com » est sur la même page.`,
  lis_aide_pb: e => `PocketBook : l'adresse …@pbsync.com se trouve dans la liseuse, Réglages, Comptes et synchronisation, Send-to-PocketBook. Au premier envoi, PocketBook demande de confirmer l'expéditeur ${e}.`,
  lis_enregistrer: "Enregistrer", lis_oublier: "Oublier l'adresse", lis_invalide: "Adresse refusée : il faut une adresse …@kindle.com ou …@pbsync.com.",
  lis_adresse_ok: "Adresse enregistrée.", lis_adresse_oubliee: "Adresse oubliée.", lis_demande: "Envoi en cours…", lis_ok: x => `📧 « ${x} » est parti vers la liseuse : il arrive en quelques minutes.`,
  lis_e_format: "Cette liseuse n'accepte aucun des formats de ce livre (il faut EPUB ou PDF).", "lis_e_trop-gros": "Livre trop lourd pour un e-mail (18 Mo au plus).",
  lis_e_quota: "20 envois par jour au plus : on réessaie demain.", lis_e_refus: "Le réglage d'envoi d'e-mails du serveur est refusé : prévenez le capitaine.",
  lis_e_echec: "L'envoi a échoué (réseau ou boîte du capitaine) : réessayer plus tard.", lis_e_introuvable: "Livre introuvable dans la bibliothèque.",
  "lis_e_pas-de-mail": "L'envoi sur liseuse n'est pas activé : prévenez le capitaine.", "lis_e_pas-d-adresse": "Donner d'abord l'adresse de la liseuse.",
  lis_e_attente: "Le serveur n'a pas encore répondu : le livre partira sans doute un peu plus tard.",
  lis_pas_mail: "Envoi sur liseuse (Kindle, PocketBook) : il s'active en donnant l'e-mail du capitaine et son mot de passe d'envoi (page Réglages, Alertes).",
  demo_musique: "Démo : sur votre serveur, l'album se joue ici, même écran éteint.", demo_livre: "Démo : sur votre serveur, le livre s'ouvre ou se télécharge ici." },
en: { invite_nom: "Guest", mode_invite: "Guest mode", invite_bandeau: (m, l) => { const x = ["movies", "shows", "music", "books"].filter((_, i) => i < 2 || (i === 2 ? m : l)); return "Guest mode: " + x.slice(0, -1).join(", ") + " and " + x[x.length - 1] + ", with nothing kept of what is watched."; }, se_connecter: "Sign in",
  ecouter_album: "Play the album", n_pistes: n => n > 1 ? `${n} tracks` : `${n} track`, piste_prec: "Previous track", piste_suiv: "Next track", jouer: "Play", pause_t: "Pause",
  musique_err: "This track does not play in the browser: skipping to the next one.", lecteur_fermer: "Close the player",
  livre_lire: "Read", livre_telecharger: f => `Download (${f})`, livre_rien: "No readable format here.",
  livre_note: "PDF: opens in the browser. EPUB and the others: download, then open in a reading app (Books, Play Books, KOReader…).",
  lis_envoyer: "Send to my e-reader", lis_vers: a => `Send to my e-reader (${a})`, lis_changer: "Change the address", lis_adresse: "E-reader's e-mail address",
  lis_aide_kindle: e => `Kindle: on Amazon's website, “Content and Devices” › Preferences › Personal Documents. Add ${e} to the approved e-mails there, or Amazon refuses the book; the “…@kindle.com” address is on the same page.`,
  lis_aide_pb: e => `PocketBook: the …@pbsync.com address is in the e-reader, Settings, Accounts and Synchronization, Send-to-PocketBook. On the first sending, PocketBook asks to confirm the sender ${e}.`,
  lis_enregistrer: "Save", lis_oublier: "Forget the address", lis_invalide: "Address refused: it must be a …@kindle.com or …@pbsync.com address.",
  lis_adresse_ok: "Address saved.", lis_adresse_oubliee: "Address forgotten.", lis_demande: "Sending…", lis_ok: x => `📧 « ${x} » is on its way to the e-reader: it arrives within a few minutes.`,
  lis_e_format: "This e-reader accepts none of this book's formats (EPUB or PDF needed).", "lis_e_trop-gros": "Book too heavy for an e-mail (18 MB at most).",
  lis_e_quota: "20 sendings a day at most: try again tomorrow.", lis_e_refus: "The server's e-mail sending setting is refused: tell the captain.",
  lis_e_echec: "Sending failed (network or captain's mailbox): try again later.", lis_e_introuvable: "Book not found in the library.",
  "lis_e_pas-de-mail": "Sending to e-readers is not turned on: tell the captain.", "lis_e_pas-d-adresse": "Give the e-reader's address first.",
  lis_e_attente: "The server has not answered yet: the book will probably leave a bit later.",
  lis_pas_mail: "Sending to e-readers (Kindle, PocketBook): turns on once the captain's e-mail and its sending password are given (Settings page, Alerts).",
  demo_musique: "Demo: on your server, the album plays here, even with the screen off.", demo_livre: "Demo: on your server, the book opens or downloads here." },
de: { invite_nom: "Gast", mode_invite: "Gastmodus", invite_bandeau: (m, l) => { const x = ["Filme", "Serien", "Musik", "Bücher"].filter((_, i) => i < 2 || (i === 2 ? m : l)); return "Gastmodus: " + x.slice(0, -1).join(", ") + " und " + x[x.length - 1] + ", ohne dass etwas vom Angesehenen gespeichert wird."; }, se_connecter: "Anmelden",
  ecouter_album: "Album abspielen", n_pistes: n => n > 1 ? `${n} Titel` : `${n} Titel`, piste_prec: "Vorheriger Titel", piste_suiv: "Nächster Titel", jouer: "Abspielen", pause_t: "Pause",
  musique_err: "Dieser Titel läuft nicht im Browser: weiter zum nächsten.", lecteur_fermer: "Player schließen",
  livre_lire: "Lesen", livre_telecharger: f => `Herunterladen (${f})`, livre_rien: "Hier ist kein lesbares Format vorhanden.",
  livre_note: "PDF: öffnet sich im Browser. EPUB und andere: herunterladen und in einer Lese-App öffnen (Bücher, Play Bücher, KOReader…).",
  lis_envoyer: "An meinen E-Reader senden", lis_vers: a => `An meinen E-Reader senden (${a})`, lis_changer: "Adresse ändern", lis_adresse: "E-Mail-Adresse des E-Readers",
  lis_aide_kindle: e => `Kindle: auf der Amazon-Website „Inhalte und Geräte“ › Einstellungen › Persönliche Dokumente. Dort ${e} zu den genehmigten E-Mail-Adressen hinzufügen, sonst lehnt Amazon das Buch ab; die Adresse „…@kindle.com“ steht auf derselben Seite.`,
  lis_aide_pb: e => `PocketBook: Die Adresse …@pbsync.com steht im E-Reader unter Einstellungen, Konten und Synchronisation, Send-to-PocketBook. Beim ersten Versand bittet PocketBook, den Absender ${e} zu bestätigen.`,
  lis_enregistrer: "Speichern", lis_oublier: "Adresse vergessen", lis_invalide: "Adresse abgelehnt: Es muss eine Adresse …@kindle.com oder …@pbsync.com sein.",
  lis_adresse_ok: "Adresse gespeichert.", lis_adresse_oubliee: "Adresse vergessen.", lis_demande: "Wird gesendet…", lis_ok: x => `📧 „${x}“ ist zum E-Reader unterwegs: Es kommt in wenigen Minuten an.`,
  lis_e_format: "Dieser E-Reader nimmt keines der Formate dieses Buchs an (EPUB oder PDF nötig).", "lis_e_trop-gros": "Buch zu groß für eine E-Mail (höchstens 18 MB).",
  lis_e_quota: "Höchstens 20 Sendungen pro Tag: morgen erneut versuchen.", lis_e_refus: "Die E-Mail-Versandeinstellung des Servers wird abgelehnt: dem Kapitän Bescheid geben.",
  lis_e_echec: "Versand fehlgeschlagen (Netzwerk oder Postfach des Kapitäns): später erneut versuchen.", lis_e_introuvable: "Buch nicht in der Bibliothek gefunden.",
  "lis_e_pas-de-mail": "Der Versand an E-Reader ist nicht aktiviert: dem Kapitän Bescheid geben.", "lis_e_pas-d-adresse": "Zuerst die Adresse des E-Readers angeben.",
  lis_e_attente: "Der Server hat noch nicht geantwortet: Das Buch geht wohl etwas später raus.",
  lis_pas_mail: "Versand an E-Reader (Kindle, PocketBook): wird aktiv, sobald die E-Mail des Kapitäns und ihr Versandpasswort angegeben sind (Seite Einstellungen, Warnungen).",
  demo_musique: "Demo: Auf Ihrem Server läuft das Album hier, auch bei ausgeschaltetem Bildschirm.", demo_livre: "Demo: Auf Ihrem Server öffnet sich das Buch hier oder wird heruntergeladen." },
es: { invite_nom: "Invitado", mode_invite: "Modo invitado", invite_bandeau: (m, l) => { const x = ["películas", "series", "música", "libros"].filter((_, i) => i < 2 || (i === 2 ? m : l)); return "Modo invitado: " + x.slice(0, -1).join(", ") + " y " + x[x.length - 1] + ", sin guardar nada de lo que se ve."; }, se_connecter: "Iniciar sesión",
  ecouter_album: "Escuchar el álbum", n_pistes: n => n > 1 ? `${n} canciones` : `${n} canción`, piste_prec: "Canción anterior", piste_suiv: "Canción siguiente", jouer: "Reproducir", pause_t: "Pausa",
  musique_err: "Esta canción no se reproduce en el navegador: pasamos a la siguiente.", lecteur_fermer: "Cerrar el reproductor",
  livre_lire: "Leer", livre_telecharger: f => `Descargar (${f})`, livre_rien: "Ningún formato legible aquí.",
  livre_note: "PDF: se abre en el navegador. EPUB y los demás: se descargan y se abren en una app de lectura (Libros, Play Libros, KOReader…).",
  lis_envoyer: "Enviar a mi lector", lis_vers: a => `Enviar a mi lector (${a})`, lis_changer: "Cambiar la dirección", lis_adresse: "Dirección de correo del lector",
  lis_aide_kindle: e => `Kindle: en la web de Amazon, «Contenido y dispositivos» › Preferencias › Documentos personales. Añada allí ${e} a los correos aprobados; si no, Amazon rechaza el libro. La dirección «…@kindle.com» está en la misma página.`,
  lis_aide_pb: e => `PocketBook: la dirección …@pbsync.com está en el lector, Ajustes, Cuentas y sincronización, Send-to-PocketBook. En el primer envío, PocketBook pide confirmar el remitente ${e}.`,
  lis_enregistrer: "Guardar", lis_oublier: "Olvidar la dirección", lis_invalide: "Dirección rechazada: tiene que ser una dirección …@kindle.com o …@pbsync.com.",
  lis_adresse_ok: "Dirección guardada.", lis_adresse_oubliee: "Dirección olvidada.", lis_demande: "Enviando…", lis_ok: x => `📧 «${x}» va camino del lector: llega en unos minutos.`,
  lis_e_format: "Este lector no acepta ninguno de los formatos de este libro (hace falta EPUB o PDF).", "lis_e_trop-gros": "Libro demasiado pesado para un correo (18 MB como máximo).",
  lis_e_quota: "20 envíos al día como máximo: se vuelve a intentar mañana.", lis_e_refus: "El ajuste de envío de correos del servidor es rechazado: avise al capitán.",
  lis_e_echec: "El envío ha fallado (red o buzón del capitán): reintentar más tarde.", lis_e_introuvable: "Libro no encontrado en la biblioteca.",
  "lis_e_pas-de-mail": "El envío a lectores no está activado: avise al capitán.", "lis_e_pas-d-adresse": "Primero hay que dar la dirección del lector.",
  lis_e_attente: "El servidor aún no ha respondido: el libro saldrá seguramente un poco más tarde.",
  lis_pas_mail: "Envío a lectores (Kindle, PocketBook): se activa al dar el correo del capitán y su contraseña de envío (página Ajustes, Avisos).",
  demo_musique: "Demo: en tu servidor, el álbum suena aquí, incluso con la pantalla apagada.", demo_livre: "Demo: en tu servidor, el libro se abre o se descarga aquí." },
it: { invite_nom: "Ospite", mode_invite: "Modalità ospite", invite_bandeau: (m, l) => { const x = ["film", "serie", "musica", "libri"].filter((_, i) => i < 2 || (i === 2 ? m : l)); return "Modalità ospite: " + x.slice(0, -1).join(", ") + " e " + x[x.length - 1] + ", senza conservare nulla di ciò che si guarda."; }, se_connecter: "Accedi",
  ecouter_album: "Ascolta l'album", n_pistes: n => n > 1 ? `${n} brani` : `${n} brano`, piste_prec: "Brano precedente", piste_suiv: "Brano successivo", jouer: "Riproduci", pause_t: "Pausa",
  musique_err: "Questo brano non si riproduce nel browser: si passa al successivo.", lecteur_fermer: "Chiudi il lettore",
  livre_lire: "Leggi", livre_telecharger: f => `Scarica (${f})`, livre_rien: "Nessun formato leggibile qui.",
  livre_note: "PDF: si apre nel browser. EPUB e gli altri: si scaricano e si aprono in un'app di lettura (Libri, Play Libri, KOReader…).",
  lis_envoyer: "Invia al mio e-reader", lis_vers: a => `Invia al mio e-reader (${a})`, lis_changer: "Cambia indirizzo", lis_adresse: "Indirizzo e-mail dell'e-reader",
  lis_aide_kindle: e => `Kindle: sul sito di Amazon, «Contenuti e dispositivi» › Preferenze › Documenti personali. Aggiungi lì ${e} agli indirizzi approvati, altrimenti Amazon rifiuta il libro; l'indirizzo «…@kindle.com» è nella stessa pagina.`,
  lis_aide_pb: e => `PocketBook: l'indirizzo …@pbsync.com si trova nell'e-reader, Impostazioni, Account e sincronizzazione, Send-to-PocketBook. Al primo invio, PocketBook chiede di confermare il mittente ${e}.`,
  lis_enregistrer: "Salva", lis_oublier: "Dimentica l'indirizzo", lis_invalide: "Indirizzo rifiutato: serve un indirizzo …@kindle.com o …@pbsync.com.",
  lis_adresse_ok: "Indirizzo salvato.", lis_adresse_oubliee: "Indirizzo dimenticato.", lis_demande: "Invio in corso…", lis_ok: x => `📧 «${x}» è in viaggio verso l'e-reader: arriva in pochi minuti.`,
  lis_e_format: "Questo e-reader non accetta nessuno dei formati del libro (serve EPUB o PDF).", "lis_e_trop-gros": "Libro troppo pesante per un'e-mail (18 MB al massimo).",
  lis_e_quota: "Al massimo 20 invii al giorno: si riprova domani.", lis_e_refus: "L'impostazione di invio e-mail del server viene rifiutata: avvisa il capitano.",
  lis_e_echec: "Invio non riuscito (rete o casella del capitano): riprovare più tardi.", lis_e_introuvable: "Libro non trovato nella biblioteca.",
  "lis_e_pas-de-mail": "L'invio agli e-reader non è attivo: avvisa il capitano.", "lis_e_pas-d-adresse": "Prima indicare l'indirizzo dell'e-reader.",
  lis_e_attente: "Il server non ha ancora risposto: il libro partirà probabilmente un po' più tardi.",
  lis_pas_mail: "Invio agli e-reader (Kindle, PocketBook): si attiva indicando l'e-mail del capitano e la sua password di invio (pagina Impostazioni, Avvisi).",
  demo_musique: "Demo: sul tuo server, l'album suona qui, anche a schermo spento.", demo_livre: "Demo: sul tuo server, il libro si apre o si scarica qui." },
"pt-BR": { invite_nom: "Convidado", mode_invite: "Modo convidado", invite_bandeau: (m, l) => { const x = ["filmes", "séries", "música", "livros"].filter((_, i) => i < 2 || (i === 2 ? m : l)); return "Modo convidado: " + x.slice(0, -1).join(", ") + " e " + x[x.length - 1] + ", sem guardar nada do que é assistido."; }, se_connecter: "Entrar",
  ecouter_album: "Ouvir o álbum", n_pistes: n => n > 1 ? `${n} faixas` : `${n} faixa`, piste_prec: "Faixa anterior", piste_suiv: "Próxima faixa", jouer: "Tocar", pause_t: "Pausar",
  musique_err: "Esta faixa não toca no navegador: indo para a próxima.", lecteur_fermer: "Fechar o player",
  livre_lire: "Ler", livre_telecharger: f => `Baixar (${f})`, livre_rien: "Nenhum formato legível aqui.",
  livre_note: "PDF: abre no navegador. EPUB e os outros: são baixados e abertos num app de leitura (Livros, Play Livros, KOReader…).",
  lis_envoyer: "Enviar para meu leitor", lis_vers: a => `Enviar para meu leitor (${a})`, lis_changer: "Trocar o endereço", lis_adresse: "Endereço de e-mail do leitor",
  lis_aide_kindle: e => `Kindle: no site da Amazon, “Conteúdo e dispositivos” › Preferências › Documentos pessoais. Adicione ali ${e} aos e-mails aprovados, senão a Amazon recusa o livro; o endereço “…@kindle.com” fica na mesma página.`,
  lis_aide_pb: e => `PocketBook: o endereço …@pbsync.com fica no leitor, Configurações, Contas e sincronização, Send-to-PocketBook. No primeiro envio, a PocketBook pede para confirmar o remetente ${e}.`,
  lis_enregistrer: "Salvar", lis_oublier: "Esquecer o endereço", lis_invalide: "Endereço recusado: precisa ser um endereço …@kindle.com ou …@pbsync.com.",
  lis_adresse_ok: "Endereço salvo.", lis_adresse_oubliee: "Endereço esquecido.", lis_demande: "Enviando…", lis_ok: x => `📧 «${x}» está a caminho do leitor: chega em poucos minutos.`,
  lis_e_format: "Este leitor não aceita nenhum dos formatos deste livro (precisa de EPUB ou PDF).", "lis_e_trop-gros": "Livro pesado demais para um e-mail (18 MB no máximo).",
  lis_e_quota: "No máximo 20 envios por dia: tente de novo amanhã.", lis_e_refus: "A configuração de envio de e-mails do servidor foi recusada: avise o capitão.",
  lis_e_echec: "O envio falhou (rede ou caixa do capitão): tente mais tarde.", lis_e_introuvable: "Livro não encontrado na biblioteca.",
  "lis_e_pas-de-mail": "O envio para leitores não está ativado: avise o capitão.", "lis_e_pas-d-adresse": "Informe primeiro o endereço do leitor.",
  lis_e_attente: "O servidor ainda não respondeu: o livro deve sair um pouco mais tarde.",
  lis_pas_mail: "Envio para leitores (Kindle, PocketBook): ativa-se ao informar o e-mail do capitão e a senha de envio (página Configurações, Alertas).",
  demo_musique: "Demo: no seu servidor, o álbum toca aqui, mesmo com a tela apagada.", demo_livre: "Demo: no seu servidor, o livro abre ou é baixado aqui." }
};
for (const [k, v] of Object.entries(TXT_INVITE)) Object.assign(TXT[k], v);
/* Signaler un problème : la famille répare elle-même (bonne fiche, autre version) ; le message au capitaine en dernier */
const TXT_SIGNAL = {
fr: { sig_lien: "Un souci avec ce titre ?", sig_titre: "Qu'est-ce qui ne va pas ?",
  sig_fiche: "Ce n'est pas la bonne fiche", sig_fiche_d: "Le titre, l'affiche ou le résumé sont ceux d'un autre film.",
  sig_video: "La vidéo ne va pas", sig_video_d: "Ce n'est pas le bon film, l'image saute, il n'y a pas de son ou ça ne démarre pas.",
  sig_autre: "Autre chose", sig_autre_d: "Un message court au capitaine, sur son téléphone.",
  sig_cherche: "Recherche des fiches qui pourraient correspondre…", sig_choisir: "Choisissez la bonne : le navire la pose tout de suite, avec son affiche.",
  sig_actuelle: "Fiche actuelle", sig_celle: "C'est celui-là", sig_rien: "Aucune fiche trouvée sous ce titre.",
  sig_vrai_titre: "Pas dans la liste ? Tapez le vrai titre", sig_titre_ph: "Le vrai titre", sig_chercher: "Chercher", sig_corrige: n => `Fiche corrigée : ${n}`,
  sig_video_q: "Le navire jette cette version et en cherche une meilleure, qui arrivera toute seule (souvent en moins d'une heure, comme une demande). En attendant, le titre disparaît de la bibliothèque.",
  sig_video_btn: "Chercher une autre version", sig_video_ok: "C'est parti : une autre version arrive. Elle apparaît dans « En cours ».",
  sig_serie: "Pour une série, ouvrez l'épisode qui ne va pas.", sig_message: "Votre message", sig_message_ex: "Ex. : pas de sous-titres en français",
  sig_envoyer: "Envoyer au capitaine", sig_envoye: "Message envoyé au capitaine.", sig_retour: "Retour",
  sig_e_deja: "C'est déjà demandé : patientez quelques minutes.", sig_e_introuvable: "Ce fichier n'a pas été téléchargé par le navire : il faut le remplacer à la main.",
  sig_e_expire: "Les fiches ont expiré : cherchez de nouveau le titre.", sig_e: "Ça n'a pas marché. Patientez une minute, puis réessayez." },
en: { sig_lien: "Something wrong with this title?", sig_titre: "What's wrong?",
  sig_fiche: "It's the wrong info", sig_fiche_d: "The title, poster or summary belong to another movie.",
  sig_video: "The video is wrong", sig_video_d: "It's not the right movie, the picture stutters, there's no sound or it won't start.",
  sig_autre: "Something else", sig_autre_d: "A short message to the captain, on their phone.",
  sig_cherche: "Looking for matching info…", sig_choisir: "Pick the right one: the ship applies it right away, with its poster.",
  sig_actuelle: "Current info", sig_celle: "That's the one", sig_rien: "Nothing found under this title.",
  sig_vrai_titre: "Not in the list? Type the real title", sig_titre_ph: "Real title", sig_chercher: "Search", sig_corrige: n => `Info fixed: ${n}`,
  sig_video_q: "The ship throws this version away and looks for a better one, which arrives by itself (often within an hour, like a request). Meanwhile, the title disappears from the library.",
  sig_video_btn: "Find another version", sig_video_ok: "On its way: another version is coming. It shows up in « In progress ».",
  sig_serie: "For a show, open the episode that's wrong.", sig_message: "Your message", sig_message_ex: "E.g. no subtitles in my language",
  sig_envoyer: "Send to the captain", sig_envoye: "Message sent to the captain.", sig_retour: "Back",
  sig_e_deja: "Already requested: wait a few minutes.", sig_e_introuvable: "The ship didn't download this file: it has to be replaced by hand.",
  sig_e_expire: "The suggestions have expired: search for the title again.", sig_e: "That didn't work. Wait a minute, then try again." },
de: { sig_lien: "Stimmt etwas mit diesem Titel nicht?", sig_titre: "Was stimmt nicht?",
  sig_fiche: "Falsche Angaben", sig_fiche_d: "Titel, Poster oder Beschreibung gehören zu einem anderen Film.",
  sig_video: "Das Video stimmt nicht", sig_video_d: "Falscher Film, das Bild ruckelt, kein Ton oder es startet nicht.",
  sig_autre: "Etwas anderes", sig_autre_d: "Eine kurze Nachricht an den Kapitän, auf sein Handy.",
  sig_cherche: "Suche nach passenden Angaben…", sig_choisir: "Wählen Sie die richtigen: Das Schiff übernimmt sie sofort, mit Poster.",
  sig_actuelle: "Aktuelle Angaben", sig_celle: "Das ist er", sig_rien: "Unter diesem Titel nichts gefunden.",
  sig_vrai_titre: "Nicht dabei? Geben Sie den richtigen Titel ein", sig_titre_ph: "Richtiger Titel", sig_chercher: "Suchen", sig_corrige: n => `Angaben korrigiert: ${n}`,
  sig_video_q: "Das Schiff verwirft diese Version und sucht eine bessere, die von selbst kommt (oft in unter einer Stunde, wie eine Anfrage). Bis dahin verschwindet der Titel aus der Bibliothek.",
  sig_video_btn: "Andere Version suchen", sig_video_ok: "Los geht's: Eine andere Version kommt. Sie erscheint unter „Unterwegs“.",
  sig_serie: "Bei einer Serie die betroffene Folge öffnen.", sig_message: "Deine Nachricht", sig_message_ex: "Z. B.: keine deutschen Untertitel",
  sig_envoyer: "An den Kapitän senden", sig_envoye: "Nachricht an den Kapitän gesendet.", sig_retour: "Zurück",
  sig_e_deja: "Schon angefragt: bitte ein paar Minuten warten.", sig_e_introuvable: "Diese Datei hat nicht das Schiff geladen: Sie muss von Hand ersetzt werden.",
  sig_e_expire: "Die Vorschläge sind abgelaufen: den Titel erneut suchen.", sig_e: "Hat nicht geklappt. Eine Minute warten, dann erneut versuchen." },
es: { sig_lien: "¿Algún problema con este título?", sig_titre: "¿Qué pasa?",
  sig_fiche: "La ficha no es la correcta", sig_fiche_d: "El título, el póster o el resumen son de otra película.",
  sig_video: "El vídeo falla", sig_video_d: "No es la película correcta, la imagen salta, no hay sonido o no arranca.",
  sig_autre: "Otra cosa", sig_autre_d: "Un mensaje corto al capitán, en su teléfono.",
  sig_cherche: "Buscando fichas que podrían coincidir…", sig_choisir: "Elige la correcta: el barco la aplica al momento, con su póster.",
  sig_actuelle: "Ficha actual", sig_celle: "Es esta", sig_rien: "Nada encontrado con este título.",
  sig_vrai_titre: "¿No está en la lista? Escribe el título real", sig_titre_ph: "Título real", sig_chercher: "Buscar", sig_corrige: n => `Ficha corregida: ${n}`,
  sig_video_q: "El barco descarta esta versión y busca una mejor, que llegará sola (a menudo en menos de una hora, como una petición). Mientras tanto, el título desaparece de la biblioteca.",
  sig_video_btn: "Buscar otra versión", sig_video_ok: "En marcha: llega otra versión. Aparece en «En curso».",
  sig_serie: "Para una serie, abre el episodio que falla.", sig_message: "Tu mensaje", sig_message_ex: "Ej.: sin subtítulos en español",
  sig_envoyer: "Enviar al capitán", sig_envoye: "Mensaje enviado al capitán.", sig_retour: "Volver",
  sig_e_deja: "Ya está pedido: espera unos minutos.", sig_e_introuvable: "Este archivo no lo descargó el barco: hay que reemplazarlo a mano.",
  sig_e_expire: "Las propuestas han caducado: vuelve a buscar el título.", sig_e: "No ha funcionado. Espera un minuto y vuelve a intentarlo." },
it: { sig_lien: "Qualcosa non va con questo titolo?", sig_titre: "Cosa non va?",
  sig_fiche: "La scheda è sbagliata", sig_fiche_d: "Titolo, locandina o trama sono di un altro film.",
  sig_video: "Il video non va", sig_video_d: "Non è il film giusto, l'immagine scatta, manca l'audio o non parte.",
  sig_autre: "Altro", sig_autre_d: "Un breve messaggio al capitano, sul suo telefono.",
  sig_cherche: "Ricerca delle schede che potrebbero corrispondere…", sig_choisir: "Scegli quella giusta: la nave la applica subito, con la locandina.",
  sig_actuelle: "Scheda attuale", sig_celle: "È questo", sig_rien: "Nessuna scheda trovata con questo titolo.",
  sig_vrai_titre: "Non è nell'elenco? Scrivi il titolo vero", sig_titre_ph: "Titolo vero", sig_chercher: "Cerca", sig_corrige: n => `Scheda corretta: ${n}`,
  sig_video_q: "La nave scarta questa versione e ne cerca una migliore, che arriverà da sola (spesso in meno di un'ora, come una richiesta). Nel frattempo il titolo sparisce dalla libreria.",
  sig_video_btn: "Cerca un'altra versione", sig_video_ok: "Partito: arriva un'altra versione. Compare in «In corso».",
  sig_serie: "Per una serie, apri l'episodio che non va.", sig_message: "Il tuo messaggio", sig_message_ex: "Es.: niente sottotitoli in italiano",
  sig_envoyer: "Invia al capitano", sig_envoye: "Messaggio inviato al capitano.", sig_retour: "Indietro",
  sig_e_deja: "Già richiesto: attendi qualche minuto.", sig_e_introuvable: "Questo file non l'ha scaricato la nave: va sostituito a mano.",
  sig_e_expire: "Le proposte sono scadute: cerca di nuovo il titolo.", sig_e: "Non ha funzionato. Aspetta un minuto, poi riprova." },
"pt-BR": { sig_lien: "Algum problema com este título?", sig_titre: "O que está errado?",
  sig_fiche: "A ficha está errada", sig_fiche_d: "O título, o pôster ou a sinopse são de outro filme.",
  sig_video: "O vídeo está com problema", sig_video_d: "Não é o filme certo, a imagem trava, não tem som ou não começa.",
  sig_autre: "Outra coisa", sig_autre_d: "Uma mensagem curta para o capitão, no celular dele.",
  sig_cherche: "Procurando fichas que podem corresponder…", sig_choisir: "Escolha a certa: o navio aplica na hora, com o pôster.",
  sig_actuelle: "Ficha atual", sig_celle: "É este", sig_rien: "Nada encontrado com este título.",
  sig_vrai_titre: "Não está na lista? Digite o título certo", sig_titre_ph: "Título certo", sig_chercher: "Procurar", sig_corrige: n => `Ficha corrigida: ${n}`,
  sig_video_q: "O navio descarta esta versão e procura uma melhor, que chega sozinha (muitas vezes em menos de uma hora, como um pedido). Enquanto isso, o título some da biblioteca.",
  sig_video_btn: "Procurar outra versão", sig_video_ok: "Pronto: outra versão está a caminho. Ela aparece em «Em andamento».",
  sig_serie: "Para uma série, abra o episódio com problema.", sig_message: "Sua mensagem", sig_message_ex: "Ex.: sem legendas em português",
  sig_envoyer: "Enviar ao capitão", sig_envoye: "Mensagem enviada ao capitão.", sig_retour: "Voltar",
  sig_e_deja: "Já foi pedido: aguarde alguns minutos.", sig_e_introuvable: "Este arquivo não foi baixado pelo navio: precisa ser trocado à mão.",
  sig_e_expire: "As sugestões expiraram: busque o título de novo.", sig_e: "Não deu certo. Espere um minuto e tente de novo." }
};
for (const [k, v] of Object.entries(TXT_SIGNAL)) Object.assign(TXT[k], v);
/* Langues proposées : celles des préréglages d'ArrMada (LANGUE). Un texte absent retombe sur l'anglais, puis le français. */
const LANGUES = [["fr", "FR", "Français"], ["en", "EN", "English"], ["de", "DE", "Deutsch"], ["es", "ES", "Español"], ["it", "IT", "Italiano"], ["pt-BR", "PT", "Português (Brasil)"]];
const langueNavigateur = () => { const n = (navigator.language || "fr").toLowerCase(); return n.startsWith("pt") ? "pt-BR" : (LANGUES.find(([k]) => n.startsWith(k)) || ["en"])[0]; };
const loc = o => o ? (o[lang] ?? (lang === "fr" ? undefined : o.en) ?? o.fr) : "";
let lang = "fr";
// Nom du Pont dans chaque langue : le « pont » d'un navire (deck), pas la passerelle (bridge), qui est l'accueil classique
const NOM_PONT = { fr: "Le Pont", en: "The Deck", de: "Das Deck", es: "La Cubierta", it: "Il Ponte", "pt-BR": "O Convés" };
const nomPont = () => NOM_PONT[lang] || NOM_PONT.fr;
let rechercheMinuteur = null;
const t = (k, ...a) => { const v = (TXT[lang] || TXT.fr)[k] ?? (lang === "fr" ? undefined : TXT.en[k]) ?? TXT.fr[k] ?? k; return typeof v === "function" ? v(...a) : v; };

/* ───────── petits outils ───────── */
const NS = "http://www.w3.org/2000/svg";
function h(tag, attrs, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (v == null || v === false) continue;
    if (k === "class") e.className = v;
    else if (k.startsWith("on")) e.addEventListener(k.slice(2), v);
    else e.setAttribute(k, v === true ? "" : v);
  }
  for (const c of kids.flat(9)) if (c != null && c !== false) e.append(c.nodeType ? c : document.createTextNode(c));
  return e;
}
function ico(n) {
  const s = document.createElementNS(NS, "svg"); s.setAttribute("class", "i"); s.setAttribute("aria-hidden", "true");
  const u = document.createElementNS(NS, "use"); u.setAttribute("href", "#i-" + n); s.append(u); return s;
}
function svgEl(tag, attrs) { const e = document.createElementNS(NS, tag); for (const [k, v] of Object.entries(attrs)) e.setAttribute(k, v); return e; }
function mark() {
  const s = svgEl("svg", { viewBox: "0 0 32 32", "aria-hidden": "true" });
  s.append(svgEl("path", { d: "M4 21h24l-4 6H8z", fill: "currentColor" }), svgEl("path", { d: "M16 4v16", stroke: "currentColor", "stroke-width": "2.2", "stroke-linecap": "round" }),
    svgEl("path", { d: "M17.6 6.5L26 19h-8.4z", fill: "var(--lanterne)" }), svgEl("path", { d: "M14.4 9L8 19h6.4z", fill: "currentColor", opacity: ".55" }));
  return s;
}
function navire() {
  const s = svgEl("svg", { viewBox: "0 0 24 24", "aria-hidden": "true" });
  s.append(svgEl("path", { class: "coque", d: "M2.5 15.5h19l-3 4.5h-13z" }), svgEl("path", { class: "voile", d: "M12.8 3.5L19 14h-6.2z" }), svgEl("path", { class: "voile-2", d: "M11.2 6L5.5 14h5.7z", opacity: ".55" }));
  return s;
}
const cookie = k => (document.cookie.split("; ").find(c => c.startsWith(k + "=")) || "").split("=")[1] || "";
const setCookie = (k, v) => { document.cookie = `${k}=${v}; Max-Age=31536000; Path=/; SameSite=Lax`; };
const nf = (n, d = 1) => new Intl.NumberFormat(lang, { maximumFractionDigits: d }).format(n);
function octets(n) { const u = lang === "fr" ? ["o", "Ko", "Mo", "Go", "To"] : ["B", "KB", "MB", "GB", "TB"]; let i = 0; while (n >= 1024 && i < 4) { n /= 1024; i++; } return `${nf(n, n >= 100 || i < 2 ? 0 : 1)} ${u[i]}`; }
const debit = n => octets(n) + (lang === "fr" ? "/s" : "/s");
function duree(s) { if (s == null) return ""; if (s < 90) return `${Math.max(1, Math.round(s))} s`; if (s < 5400) return `${Math.round(s / 60)} min`; if (s < 172800) return `${nf(s / 3600, 1)} h`; return `${Math.round(s / 86400)} j`; }
const PALETTES = [["#0f4c5c", "#2a8c9e"], ["#5f1d3a", "#b0415f"], ["#27304f", "#5a6fa3"], ["#1c4a40", "#3f9b7f"], ["#6a3b1c", "#c07a3a"], ["#233f66", "#4a7fb8"], ["#3d2f63", "#7a5cb0"], ["#702a2a", "#c25b4a"]];
function palette(s) { let x = 0; for (const c of s) x = (x * 31 + c.charCodeAt(0)) >>> 0; return PALETTES[x % PALETTES.length]; }
const ICONE_TYPE = { movie: "film", film: "film", tv: "tv", serie: "tv", series: "tv", episode: "tv", album: "music", musique: "music" };

function toast(msg, ko) { const el = h("div", { class: "toast" + (ko ? " ko" : "") }, msg); $("#toasts").append(el); setTimeout(() => el.remove(), 4200); }
const $ = (s, r = document) => r.querySelector(s);

/* ───────── l'affiche : image si on en a une, sinon une couverture typographique ───────── */
function affiche(it, opts = {}) {
  const [c1, c2] = palette(it.titre || "?");
  const art = h("div", { class: "art", style: `background:linear-gradient(160deg,${c1},${c2})` }, h("b", {}, it.titre));
  const box = h("div", { class: "affiche" + (opts.carre ? " carre" : "") }, art);
  if (it.image) { const img = h("img", { src: it.image, alt: "", loading: "lazy", decoding: "async" }); img.addEventListener("error", () => img.remove()); box.append(img); }
  if (it.progres > 0 && it.progres < 1) box.append(h("div", { class: "progres-film", role: "img", "aria-label": `${t("progression")} ${Math.round(it.progres * 100)} %` }, h("i", { style: `width:${Math.round(it.progres * 100)}%` })));
  if (it.statut === "dispo") box.append(h("span", { class: "etiquette dispo" }, t("dispo")));
  else if (it.statut === "demande") box.append(h("span", { class: "etiquette demande" }, t("demande")));
  else if (it.statut === "partiel") box.append(h("span", { class: "etiquette" }, t("partiel")));
  return box;
}
function sansImage(el) {   // la couverture typographique porte déjà le titre : la légende ne le répète pas (lecteurs d'écran : elle reste)
  const maj = () => el.classList.toggle("sans-image", !el.querySelector(".affiche img"));
  el.addEventListener("error", () => setTimeout(maj), true); maj(); return el;
}
function carte(it, opts = {}) {
  const corps = [affiche(it, opts), h("div", { class: "nom" }, it.titre)];
  if (it.sous || it.annee) corps.push(h("div", { class: "meta" }, it.sous || it.annee));
  if (opts.onclick) return sansImage(h("a", { class: "carte", href: it.lien || "#", onclick: e => { e.preventDefault(); opts.onclick(it); } }, corps));
  const ouvrir = it.type === "album" && it.id ? ouvrirAlbum : it.type === "livre" && it.id ? ouvrirLivre : null;
  if (ouvrir) return sansImage(h("a", { class: "carte", href: (!me.invite && it.lien) || "#", onclick: e => { if (e.ctrlKey || e.metaKey || e.shiftKey) return; e.preventDefault(); ouvrir(it); } }, corps));
  if (jouable(it)) return sansImage(h("a", { class: "carte", href: it.lien || "#", onclick: e => { if (e.ctrlKey || e.metaKey || e.shiftKey) return; e.preventDefault(); ouvrirFiche(it); } }, corps));
  return sansImage(it.lien ? h("a", { class: "carte", href: it.lien }, corps) : h("div", { class: "carte" }, corps));
}
const squelettes = (n, cls = "") => h("div", { class: "rang " + cls }, Array.from({ length: n }, () => h("div", {}, h("div", { class: "squelette affiche" }))));

/* ───────── appels ───────── */
async function api(chemin, corps) {
  if (DEMO) return window.PONT_DEMO_API(chemin, corps);
  const opt = corps === undefined ? {} : { method: "POST", headers: { "Content-Type": "application/json", "X-Pont": "1" }, body: JSON.stringify(corps) };
  const r = await fetch(chemin, opt);
  let data = null; try { data = await r.json(); } catch (_) { /* corps vide */ }
  if (!r.ok) { const e = new Error((data && data.erreur) || r.statusText); e.code = (data && data.erreur) || r.status; throw e; }
  return data;
}

/* ───────── état et coque ───────── */
let me = null, vueActive = null, minuteurs = [];
/* Onglets : ce que la famille regarde et écoute. Le suivi du serveur (téléchargements, calendrier, état) reste à portée,
   rangé dans le menu « Plus ». */
const ROUTES = [["accueil", "home", "nav_accueil"], ["films", "film", "nav_films"], ["series", "tv", "nav_series"], ["musique", "music", "nav_musique"], ["livres", "book", "nav_livres"], ["decouvrir", "compass", "nav_decouvrir"]];
const routesVisibles = () => ROUTES.filter(r => (r[0] !== "livres" || DEMO || (me.services || []).includes("calibreweb")) && (r[0] !== "musique" || DEMO || (me.services || []).includes("navidrome")) && !(me.invite && !ROUTES_INVITE.includes(r[0])));
/* L'Invité : regarder, écouter, lire. Rien d'autre (ni demandes, ni suivi du serveur, ni réglages, ni aide des applis). */
const ROUTES_INVITE = ["accueil", "films", "series", "musique", "livres"];
const ROUTES_PLUS = [["encours", "ship", "nav_encours"], ["calendrier", "calendar", "nav_calendrier"], ["etat", "pulse", "nav_etat"]];
const TITRES = Object.fromEntries([...ROUTES, ...ROUTES_PLUS, ["reglages", "", "nav_reglages"], ["aide", "", "nav_aide"], ["admin", "", "nav_admin"]].map(([r, , k]) => [r, k]));

function theme(v) {
  const r = document.documentElement;
  if (v === "clair") r.dataset.theme = "light"; else delete r.dataset.theme;   // sombre par défaut, comme l'accueil classique
}
function lien(route, ic, cle) {
  return h("a", { class: "nav", href: "#/" + route, "data-route": route }, ico(ic), h("span", {}, t(cle)));
}
function coque() {
  const nom = me.affiche || me.nom || t("invite");
  const menu = h("div", { class: "menu", id: "menu-plus", hidden: true, role: "menu" },
    h("small", { style: "padding:6px 12px 2px;color:var(--sourdine);font-size:12px;font-weight:600" }, t("suivi")),
    ROUTES_PLUS.map(r => lien(...r)), h("hr"), lien("aide", "help", "nav_aide"), me.admin ? lien("admin", "tool", "nav_admin") : null, lien("reglages", "sliders", "nav_reglages"),
    me.classique || DEMO ? h("a", { href: "#/reglages", onclick: e => { e.preventDefault(); allerClassique(); } }, ico("external"), h("span", {}, t("classique_lien"))) : null,
    me.soutien ? h("a", { href: me.soutien, target: "_blank", rel: "noopener" }, h("span", { class: "ico-texte", "aria-hidden": "true" }, "☕"), h("span", {}, t("soutien_t"))) : null);
  const bouton = h("button", { type: "button", "aria-label": t("plus"), "aria-haspopup": "true", "aria-expanded": "false", "aria-controls": "menu-plus", onclick: e => { e.stopPropagation(); basculerMenu(); } },
    h("span", {}, t("plus")), ico("more"));
  const fermerMenu = () => { menu.hidden = true; bouton.setAttribute("aria-expanded", "false"); };
  const basculerMenu = () => { menu.hidden = !menu.hidden; bouton.setAttribute("aria-expanded", String(!menu.hidden)); };
  menu.addEventListener("click", e => { if (e.target.closest("a")) fermerMenu(); });
  document.addEventListener("click", e => { if (!e.target.closest(".plus")) fermerMenu(); });
  document.addEventListener("keydown", e => { if (e.key === "Escape") fermerMenu(); });
  const logo = me.logo ? h("img", { src: me.logo, alt: "" }) : mark();
  if (me.invite) {
    const haut = h("header", { class: "haut invite" },
      h("a", { class: "marque", href: "#/accueil", title: me.navire || "ArrMada" }, logo, h("div", {}, h("b", {}, me.navire || "ArrMada"), h("small", {}, nomPont()))),
      h("nav", { class: "onglets", "aria-label": "Navigation" }, routesVisibles().map(r => lien(...r))),
      h("div", { class: "invite-coin" }, h("span", { class: "puce lanterne" }, t("mode_invite")),
        h("a", { class: "btn petit discret", href: DEMO ? "#/accueil" : "/invite/sortir", onclick: DEMO ? e => { e.preventDefault(); toast(t("se_connecter")); } : null }, ico("login"), h("span", {}, t("se_connecter")))));
    $("#app").replaceChildren(haut, h("main", { id: "vue" }), h("nav", { class: "bas", "aria-label": "Navigation" }, routesVisibles().map(r => lien(...r))));
    return;
  }
  const haut = h("header", { class: "haut" },
    h("a", { class: "marque", href: "#/accueil", title: me.navire || "ArrMada" }, logo, h("div", {}, h("b", {}, me.navire || "ArrMada"), h("small", {}, nomPont()))),
    h("nav", { class: "onglets", "aria-label": "Navigation" }, routesVisibles().map(r => lien(...r))),
    h("form", { class: "recherche", role: "search", onsubmit: e => { e.preventDefault(); const q = $("#q").value.trim(); location.hash = "#/decouvrir" + (q ? "?q=" + encodeURIComponent(q) : ""); } },
      ico("search"), h("label", { class: "cache-visuel", for: "q" }, t("chercher")), h("input", { id: "q", type: "search", placeholder: matchMedia("(max-width: 640px)").matches ? t("chercher_court") : t("chercher"), autocomplete: "off", enterkeyhint: "search",
        // recherche pendant la frappe (après une courte pause, 3 lettres au moins) : plus besoin d'appuyer sur Entrée
        oninput: e => { clearTimeout(rechercheMinuteur); const q = e.target.value.trim(); if (q.length < 3) return;
          rechercheMinuteur = setTimeout(() => { if ($("#q") && $("#q").value.trim() === q) { history.replaceState(null, "", "#/decouvrir?q=" + encodeURIComponent(q)); naviguer(); } }, 700); } })),
    h("div", { class: "plus" }, bouton, menu),
    profil(nom));
  const bas = h("nav", { class: "bas", "aria-label": "Navigation" }, routesVisibles().map(r => lien(...r)));
  $("#app").replaceChildren(haut, h("main", { id: "vue" }), bas);
}
// Profil : un clic ouvre « Mon compte et mot de passe » (Authentik) et « Se déconnecter » (fin de la session Authentik,
// donc de toutes les applis). Par l'adresse de secours (IP:8120, mot de passe du navigateur), il n'y a rien à fermer.
function profil(nom) {
  const pastille = [h("span", { class: "nom-profil" }, nom), h("span", { class: "pastille", "aria-hidden": "true" },
    typeof me.avatar === "string" && me.avatar ? h("img", { src: "/api/avatar?v=" + encodeURIComponent(me.avatar), alt: "" }) : nom.slice(0, 1).toUpperCase())];
  const secours = /^[\d.]+$|^\[/.test(location.hostname) || location.port === "8120";
  if (DEMO || !me.authentifie || secours) return h("div", { class: "profil", title: nom }, ...pastille);
  const menu = h("div", { class: "menu", id: "menu-profil", hidden: true, role: "menu" },
    h("small", { style: "padding:6px 12px 2px;color:var(--sourdine);font-size:12px;font-weight:600" }, nom),
    (me.services || []).includes("jellyfin") ? h("a", { href: "#/reglages" }, h("span", { "aria-hidden": "true", style: "width:20px;text-align:center" }, "🖼️"), h("span", {}, t("avatar_menu"))) : null,
    me.compte ? h("a", { href: me.compte }, ico("key"), h("span", {}, t("compte_t"))) : null,
    h("a", { href: "/outpost.goauthentik.io/sign_out" }, ico("logout"), h("span", {}, t("deconnexion"))));
  const bouton = h("button", { type: "button", class: "profil", title: t("profil_menu"), "aria-haspopup": "true", "aria-expanded": "false", "aria-controls": "menu-profil",
    onclick: e => { e.stopPropagation(); menu.hidden = !menu.hidden; bouton.setAttribute("aria-expanded", String(!menu.hidden)); } }, ...pastille);
  const fermer = () => { menu.hidden = true; bouton.setAttribute("aria-expanded", "false"); };
  document.addEventListener("click", e => { if (!e.target.closest(".plus-profil")) fermer(); });
  document.addEventListener("keydown", e => { if (e.key === "Escape") fermer(); });
  return h("div", { class: "plus-profil" }, bouton, menu);
}
function marquerNav(route) {
  document.querySelectorAll("a.nav").forEach(a => { if (a.dataset.route === route) a.setAttribute("aria-current", "page"); else a.removeAttribute("aria-current"); });
}
function parseHash() {
  const [chemin, qs] = (location.hash.replace(/^#\/?/, "") || "accueil").split("?");
  return { route: chemin || "accueil", q: new URLSearchParams(qs || "").get("q") || "" };
}
function allerClassique() {
  setCookie("pont_ui", "classique");
  if (DEMO || !me.classique) return toast(t("demo_classique"));
  location.href = me.classique;
}
async function naviguer() {
  minuteurs.forEach(clearInterval); minuteurs = [];
  let { route, q } = parseHash();
  if (me.invite && !ROUTES_INVITE.includes(route)) { route = "accueil"; q = ""; }
  const vue = VUES[route] || VUES.accueil;
  marquerNav(VUES[route] ? route : "accueil");
  const titre = me.navire || nomPont();
  document.title = route !== "accueil" && TITRES[route] ? `${t(TITRES[route])} · ${titre}` : titre;
  // Zone neuve à chaque page : une réponse lente de la page quittée (ou son erreur) n'écrase plus celle qu'on regarde
  const ancienne = $("#vue"), conteneur = ancienne.cloneNode(false); ancienne.replaceWith(conteneur); window.scrollTo(0, 0);
  conteneur.classList.toggle("avec-heros", route === "accueil" || !VUES[route]);
  conteneur.classList.toggle("page-texte", ["encours", "calendrier", "etat", "reglages", "aide", "admin"].includes(route));
  if (q && $("#q")) $("#q").value = q;
  vueActive = route;
  try { await vue(conteneur, q); } catch (e) { conteneur.replaceChildren(erreur(e)); }
}
function erreur(e) {
  return h("div", { class: "alerte" }, h("b", {}, t("erreur_generique")), h("p", {}, h("button", { class: "btn petit discret", onclick: naviguer }, t("reessayer"))));
}
const ouvrirAppli = (nom, url) => url ? h("a", { href: url }, t("ouvrir", nom)) : null;
const bloc = (titre, droite, ...contenu) => h("section", { class: "bloc" }, h("div", { class: "entete" }, h("h2", {}, titre), droite || null), contenu);
const panne = (nom, s) => h("div", { class: "alerte", title: String(s.erreur || "") }, t("ne_repond", nom));

/* ───────── feuille (demande, confirmation) ───────── */
function feuille(contenu, onFermer) {
  const fermer = () => { v.remove(); document.removeEventListener("keydown", cle); if (onFermer) onFermer(); };
  const cle = e => { if (e.key === "Escape") fermer(); };
  const v = h("div", { class: "voile", onclick: e => { if (e.target === v) fermer(); } }, h("div", { class: "feuille", role: "dialog", "aria-modal": "true", tabindex: "-1" }, contenu(fermer)));
  document.addEventListener("keydown", cle); document.body.append(v);
  // Le focus va à la fenêtre elle-même (pas d'anneau trompeur sur « Fermer ») ; un champ à remplir le prend directement
  const champ = v.querySelector("input:not([type=hidden]), textarea"); (champ || v.querySelector(".feuille")).focus({ preventScroll: true });
  return fermer;
}

/* ───────── vues ───────── */
const VUES = {};

/* — Accueil : ce qu'on regarde et écoute, et les applis de la maison. Rien sur le suivi du serveur (menu « Plus »). — */
const METEO_ICONES = c => c === 0 ? "☀️" : c <= 2 ? "⛅" : c === 3 ? "☁️" : c <= 48 ? "🌫️" : c <= 57 ? "🌦️" : c <= 67 || (c >= 80 && c <= 82) ? "🌧️" : c <= 86 ? "❄️" : "⛈️";
const METEO_CLE = c => c === 0 ? "m_0" : c <= 2 ? "m_1" : c === 3 ? "m_3" : c <= 48 ? "m_45" : c <= 57 ? "m_51" : c <= 67 || (c >= 80 && c <= 82) ? "m_61" : c <= 86 ? "m_71" : "m_95";
/* « Bonjour, Marie » / « Bonsoir, Marie » : le nom affiché du compte (l'Invité s'appelle Invité, dans sa langue) */
const salut = () => { const nom = me.invite ? t("invite_nom") : me.affiche || me.nom; return (new Date().getHours() < 18 ? t("bonjour") : t("bonsoir")) + (nom ? ", " + nom : ""); };
function heros(it, reprise) {
  const el = h("section", { class: "heros" });
  if (it.fond) { const img = h("img", { src: it.fond, alt: "", decoding: "async" }); img.addEventListener("error", () => img.remove()); el.append(img); }
  const p = it.progres > 0 && it.progres < 1 ? it.progres : 0;
  el.append(h("div", { class: "texte" },
    h("div", { class: "surtitre" }, `${salut()} · ${reprise ? t("a_reprendre") : t("a_la_une")}`),
    h("h1", {}, it.type === "episode" && it.sous ? it.sous.split(" · ")[0] : it.titre),
    h("div", { class: "meta" }, it.type === "episode" ? [it.sous.split(" · ")[1], it.titre].filter(Boolean).join(" · ") : it.sous || ""),
    it.resume ? h("p", { class: "resume" }, it.resume) : null,
    p ? h("div", { class: "progres", role: "img", "aria-label": `${t("progression")} ${Math.round(p * 100)} %` }, h("i", { style: `width:${Math.round(p * 100)}%` })) : null,
    h("div", { class: "actions" },
      boutonsLecture(it, p))));
  return el;
}
/* ───────── lecture intégrée : le film démarre ici, en plein écran ───────── */
const jouable = it => !!it.id && ["movie", "episode", "series", "video"].includes(it.type);
function boutonsLecture(it, p) {
  return [jouable(it) ? h("button", { type: "button", class: "btn lire", onclick: () => jouer(it) }, ico("play"), p ? t("reprendre_btn") : t("lecture"))
                      : it.lien && !me.invite ? h("a", { class: "btn lire", href: it.lien }, ico("play"), t("lecture")) : null,
          it.lien && !me.invite ? h("a", { class: "btn verre", href: it.lien }, ico("external"), t("ouvrir_jf")) : null];
}
function ouvrirFiche(it) {
  const p = it.progres > 0 && it.progres < 1 ? it.progres : 0;
  feuille(fermer => [
    h("div", { class: "tete" }, affiche(it), h("div", {}, h("h2", {}, it.titre), h("div", { class: "meta" }, it.sous || it.annee || ""))),
    it.resume ? h("p", { class: "resume" }, it.resume) : null,
    h("div", { class: "actions lecture" }, h("button", { type: "button", class: "btn discret", onclick: fermer }, t("fermer")),
      boutonsLecture(it, p).map(b => { if (b && b.tagName === "BUTTON") b.addEventListener("click", fermer); return b; })),
    me.authentifie && !me.invite && it.id ? h("button", { type: "button", class: "lien-signal", onclick: () => { fermer(); signaler(it); } }, t("sig_lien")) : null]);
}
/* ───────── Signaler un problème : réparer soi-même (bonne fiche, autre version) ; le capitaine en dernier recours ───────── */
const ERR_SIGNAL = { "deja-demande": "sig_e_deja", introuvable: "sig_e_introuvable", "choix-expire": "sig_e_expire" };
const erreurSignal = e => toast(t(ERR_SIGNAL[e.code] || "sig_e"), true);
function signaler(it) {
  feuille(fermer => {
    const zone = h("div", { class: "signal" });
    const choix = (ic, titre, desc, quand) => h("button", { type: "button", class: "choix-signal", onclick: quand },
      h("span", { class: "ico-signal", "aria-hidden": "true" }, ic), h("span", {}, h("b", {}, titre), h("small", {}, desc)));
    const retour = () => h("button", { type: "button", class: "btn discret", onclick: accueil }, t("sig_retour"));
    function accueil() {
      zone.replaceChildren(h("h2", {}, t("sig_titre")), h("div", { class: "meta" }, it.titre),
        choix("🏷️", t("sig_fiche"), t("sig_fiche_d"), () => fiches("")),
        DEMO || (me.services || []).includes(it.type === "movie" ? "radarr" : "sonarr") ? choix("🎞️", t("sig_video"), t("sig_video_d"), video) : null,
        me.alertes ? choix("✉️", t("sig_autre"), t("sig_autre_d"), message) : null,
        h("div", { class: "actions" }, h("button", { type: "button", class: "btn discret", onclick: fermer }, t("fermer"))));
    }
    async function fiches(q) {
      const champ = h("input", { type: "search", value: q, placeholder: t("sig_titre_ph"), "aria-label": t("sig_vrai_titre") });
      const liste = h("div", { class: "candidats" }, h("p", { class: "meta" }, t("sig_cherche")));
      const chercher = e => { e.preventDefault(); fiches(champ.value.trim()); };
      zone.replaceChildren(h("h2", {}, t("sig_fiche")), h("p", { class: "meta" }, t("sig_choisir")), liste,
        h("label", { class: "meta" }, t("sig_vrai_titre")), h("form", { class: "cherche-signal", onsubmit: chercher }, champ, h("button", { type: "submit", class: "btn" }, t("sig_chercher"))),
        h("div", { class: "actions" }, retour()));
      let r;
      try { r = await api("/api/signaler/candidats", { id: it.id, q }); } catch (e) { liste.replaceChildren(); return erreurSignal(e); }
      if (!r.candidats.length) return liste.replaceChildren(h("p", { class: "meta" }, t("sig_rien")));
      liste.replaceChildren(...r.candidats.map(c => h("div", { class: "candidat" + (c.actuel ? " actuel" : "") },
        affiche({ titre: c.titre, image: c.image }),
        h("div", {}, h("b", {}, c.titre + (c.annee ? ` (${c.annee})` : "")), c.resume ? h("p", {}, c.resume) : null),
        c.actuel ? h("span", { class: "puce" }, t("sig_actuelle"))
          : h("button", { type: "button", class: "btn petit", onclick: async e => {
              e.currentTarget.disabled = true;
              try { const x = await api("/api/signaler/corriger", { id: r.id, n: c.n, liste: r.liste }); toast(t("sig_corrige", x.titre)); fermer(); naviguer(); }
              catch (err) { e.target.disabled = false; erreurSignal(err); } } }, t("sig_celle")))));
    }
    function video() {
      if (it.type === "series") return zone.replaceChildren(h("h2", {}, t("sig_video")), h("p", {}, t("sig_serie")), h("div", { class: "actions" }, retour()));
      const go = h("button", { type: "button", class: "btn", onclick: async () => {
        go.disabled = true;
        try { await api("/api/signaler/fichier", { id: it.id }); toast(t("sig_video_ok")); fermer(); } catch (e) { go.disabled = false; erreurSignal(e); } } }, t("sig_video_btn"));
      zone.replaceChildren(h("h2", {}, t("sig_video")), h("p", {}, t("sig_video_q")), h("div", { class: "actions" }, retour(), go));
    }
    function message() {
      const txt = h("textarea", { rows: 3, maxlength: 500, placeholder: t("sig_message_ex"), "aria-label": t("sig_message") });
      const go = h("button", { type: "button", class: "btn", onclick: async () => {
        if (!txt.value.trim()) return txt.focus();
        go.disabled = true;
        try { await api("/api/signaler/note", { id: it.id, texte: txt.value }); toast(t("sig_envoye")); fermer(); } catch (e) { go.disabled = false; erreurSignal(e); } } }, t("sig_envoyer"));
      zone.replaceChildren(h("h2", {}, t("sig_autre")), h("label", { class: "meta" }, t("sig_message")), txt, h("div", { class: "actions" }, retour(), go));
      txt.focus();
    }
    accueil();
    return [zone];
  });
}
let hlsPret = null;
const chargerHls = () => hlsPret || (hlsPret = new Promise((ok, ko) => {
  const sc = h("script", { src: "/vendor/hls.light.min.js" }); sc.onload = () => ok(window.Hls); sc.onerror = () => { hlsPret = null; ko(new Error("hls.js")); }; document.head.append(sc);
}));
/* Démo : la même œuvre, libre de droits, lue depuis YouTube (sans cookie) dans le même lecteur plein écran */
function jouerDemo(it) {
  const cadre = h("iframe", { src: "https://www.youtube-nocookie.com/embed/" + encodeURIComponent(it.yt) + "?autoplay=1&rel=0&playsinline=1",
    title: it.titre, allow: "autoplay; fullscreen; picture-in-picture; encrypted-media", allowfullscreen: true, referrerpolicy: "strict-origin-when-cross-origin" });
  const barre = h("div", { class: "barre" }, h("button", { type: "button", class: "btn verre", "aria-label": t("fermer"), onclick: () => fermer() }, ico("close")),
    h("div", { class: "titre" }, h("b", {}, it.titre), h("small", {}, it.annee || "")));
  const note = h("p", { class: "note-demo" }, t("demo_yt"));
  const lecteur = h("div", { class: "lecteur demo", role: "dialog", "aria-modal": "true", "aria-label": it.titre }, cadre, barre, note);
  const cle = e => { if (e.key === "Escape" && !document.fullscreenElement) fermer(); };
  function fermer() { document.removeEventListener("keydown", cle); if (document.fullscreenElement) document.exitFullscreen().catch(() => {}); lecteur.remove(); document.body.classList.remove("en-lecture"); }
  document.addEventListener("keydown", cle);
  document.body.append(lecteur); document.body.classList.add("en-lecture");
  if (lecteur.requestFullscreen) lecteur.requestFullscreen({ navigationUI: "hide" }).catch(() => {});
}
/* Bande son : nom de la langue dans celle de la page (« Coréen ») ; deux pistes de même langue : leur titre en plus (VFF, VFQ, commentaires) */
function nomSon(x, sons) {
  let n = "";
  try { n = x.langue && x.langue !== "und" ? new Intl.DisplayNames([document.documentElement.lang || "fr"], { type: "language" }).of(x.langue) || "" : ""; } catch { /* code inconnu */ }
  if (!n || n === x.langue) return x.nom;
  n = n.charAt(0).toUpperCase() + n.slice(1);
  return sons.filter(y => y.langue === x.langue).length > 1 ? `${n} · ${x.titre || x.nom}` : n;
}
function jouer(it) {
  musique.pause();
  if (DEMO) return it.yt ? jouerDemo(it) : toast(t("demo_lecture"));
  const video = h("video", { controls: true, autoplay: true, playsinline: true, preload: "auto" });
  const titre = h("div", { class: "titre" }, h("b", {}, it.type === "episode" && it.sous ? it.sous.split(" · ")[0] : it.titre),
    h("small", {}, it.type === "episode" ? [it.sous.split(" · ")[1], it.titre].filter(Boolean).join(" · ") : ""));
  const attente = h("div", { class: "attente" }, h("div", { class: "rond" }), t("lecture_prep"));
  const barre = h("div", { class: "barre" }, h("button", { type: "button", class: "btn verre", "aria-label": t("fermer"), onclick: () => fermer() }, ico("close")), titre);
  const lecteur = h("div", { class: "lecteur", role: "dialog", "aria-modal": "true", "aria-label": it.titre }, video, attente, barre);
  document.body.append(lecteur); document.body.classList.add("en-lecture");
  video.play().catch(() => {});   // appelé pendant le clic : iPhone et iPad autorisent ensuite la lecture avec le son
  // plein écran tout de suite (le geste « clic » ne vaut que quelques secondes) ; refusé (iPhone) : le lecteur couvre la page
  if (lecteur.requestFullscreen) lecteur.requestFullscreen({ navigationUI: "hide" }).catch(() => {});
  let info = null, info0 = "", hls = null, fini = false, envoye = 0, cacheBarre = 0;   // info0 : épisode retenu pour une série
  const position = () => (info && info.mode === "progressif" ? info.depart : 0) + (video.currentTime || 0);
  const enregistrer = (force) => {
    if (!info || (!force && Date.now() - envoye < 15000)) return;
    envoye = Date.now();
    const fin = info.duree && position() > info.duree * 0.92;
    api("/api/lecture/progres", { id: info.id, position: Math.round(position()), fini: fin }).catch(() => {});
  };
  const montrer = () => { lecteur.classList.remove("calme"); clearTimeout(cacheBarre); cacheBarre = setTimeout(() => { if (!video.paused) lecteur.classList.add("calme"); }, 2500); };
  const cle = e => { if (e.key === "Escape" && !document.fullscreenElement) fermer(); else if (e.key === " " && e.target === document.body) { e.preventDefault(); video.paused ? video.play() : video.pause(); } };
  function fermer() {
    if (fini) return; fini = true;
    enregistrer(true);
    if (info) api("/api/lecture/fin", { session: info.session }).catch(() => {});
    if (hls) hls.destroy();
    video.pause(); video.removeAttribute("src"); video.load();
    if (document.fullscreenElement) document.exitFullscreen().catch(() => {});
    document.removeEventListener("keydown", cle);
    lecteur.remove(); document.body.classList.remove("en-lecture"); clearTimeout(cacheBarre);
    if (vueActive === "accueil") naviguer();   // la reprise de l'accueil suit la nouvelle position
  }
  document.addEventListener("keydown", cle);
  lecteur.addEventListener("mousemove", montrer); lecteur.addEventListener("touchstart", montrer, { passive: true });
  video.addEventListener("timeupdate", () => enregistrer(false));
  video.addEventListener("pause", () => { enregistrer(true); lecteur.classList.remove("calme"); });
  video.addEventListener("playing", () => { attente.remove(); montrer(); });
  video.addEventListener("ended", () => { enregistrer(true); fermer(); });
  const echec = e => { if (fini) return; console.warn(e); toast(t("lecture_err"), true); fermer(); };
  video.addEventListener("error", () => echec(new Error(video.error ? "code " + video.error.code : "vidéo")));
  // Bande son : la même œuvre reprend au même endroit avec une autre piste
  const sons = h("select", { class: "sons", "aria-label": t("bande_son"), title: t("bande_son"), hidden: true, onchange: () => {
    const ici = Math.floor(position()), avant = info;
    enregistrer(true); info = null;
    if (hls) { hls.destroy(); hls = null; }
    video.pause(); video.replaceChildren(); sons.disabled = true; lecteur.append(attente);
    api("/api/lecture/fin", { session: avant.session }).catch(() => {});
    charger(`&son=${sons.value}&position=${ici}`);
  } });
  barre.append(sons);
  let essai = 0;
  const charger = (plus = "", moi = ++essai) => api("/api/lecture?id=" + encodeURIComponent(info0 || it.id) + plus).then(async r => {
    if (fini || moi !== essai) return;   // lecteur fermé, ou autre bande son choisie entre-temps
    info = r; info0 = r.id;
    sons.replaceChildren(...(r.sons || []).map(x => h("option", { value: x.index, selected: x.actif }, nomSon(x, r.sons))));
    sons.hidden = (r.sons || []).length < 2; sons.disabled = false;
    titre.firstChild.textContent = r.type === "episode" && r.sous ? r.sous.split(" · ")[0] : r.titre;
    if (r.type === "episode") titre.lastChild.textContent = [r.sous.split(" · ")[1], r.titre].filter(Boolean).join(" · ");
    for (const pi of r.pistes || []) video.append(h("track", { kind: "subtitles", src: pi.src, srclang: (pi.langue || "").slice(0, 3), label: pi.nom, default: pi.defaut }));
    // Autre bande son : le navigateur rallumerait de lui-même les sous-titres affichés juste avant
    if (plus) video.addEventListener("loadedmetadata", () => { [...video.textTracks].forEach((x, i) => { x.mode = (r.pistes[i] || {}).defaut ? "showing" : "disabled"; }); }, { once: true });
    if (r.mode === "hls" && !video.canPlayType("application/vnd.apple.mpegurl")) {
      const Hls = await chargerHls();
      if (fini || moi !== essai) return;
      if (!Hls.isSupported()) throw new Error("HLS");
      hls = new Hls({ startPosition: r.depart || -1, maxBufferLength: 40 });
      hls.on(Hls.Events.ERROR, (_, d) => { if (d.fatal) echec(new Error(d.details)); });
      hls.loadSource(r.source); hls.attachMedia(video);
    } else {
      video.src = r.source;
      if (r.mode !== "progressif" && r.depart) video.addEventListener("loadedmetadata", () => { video.currentTime = r.depart; }, { once: true });
    }
    video.play().catch(() => attente.remove());   // lecture auto refusée : le bouton ▶ du lecteur reste là
  }).catch(echec);
  charger();
}
/* ───────── musique : l'album se joue ici ; une petite barre en bas suit la navigation (et l'écran de verrouillage) ───────── */
const minSec = s => { s = Math.max(0, Math.round(s || 0)); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`; };
const musique = (() => {
  let file = [], n = -1, album = null, audio = null, barre = null, el = {}, echecs = 0;
  const source = p => `/musique/${encodeURIComponent(p.id)}` + (p.type && audio.canPlayType(p.type) ? "" : "?format=mp3");   // sinon : MP3 converti
  function etat() {
    if (!barre) return;
    const p = file[n] || {}, joue = !audio.paused;
    el.img.src = p.image || album.image || ""; el.img.hidden = !(p.image || album.image);
    el.titre.textContent = p.titre || ""; el.sous.textContent = [p.artiste || album.sous, album.titre].filter(Boolean).join(" · ");
    el.jouer.replaceChildren(ico(joue ? "pause" : "play")); el.jouer.setAttribute("aria-label", joue ? t("pause_t") : t("jouer"));
    el.prec.disabled = n <= 0; el.suiv.disabled = n >= file.length - 1;
    if ("mediaSession" in navigator) navigator.mediaSession.playbackState = joue ? "playing" : "paused";
  }
  function temps() {
    if (!barre) return;
    const d = audio.duration || (file[n] || {}).duree || 0;
    el.temps.textContent = `${minSec(audio.currentTime)} / ${minSec(d)}`;
    if (!el.curseur.matches(":active")) { el.curseur.max = String(Math.max(1, Math.round(d))); el.curseur.value = String(Math.round(audio.currentTime || 0)); }
  }
  function creer() {
    audio = new Audio(); audio.preload = "auto";
    el = { img: h("img", { alt: "", hidden: true }), titre: h("b"), sous: h("small"), temps: h("span", { class: "temps" }),
      prec: h("button", { type: "button", class: "icone-btn", "aria-label": t("piste_prec"), onclick: () => aller(n - 1) }, ico("prev")),
      jouer: h("button", { type: "button", class: "icone-btn principal", onclick: () => audio.paused ? audio.play().catch(() => {}) : audio.pause() }, ico("play")),
      suiv: h("button", { type: "button", class: "icone-btn", "aria-label": t("piste_suiv"), onclick: () => aller(n + 1) }, ico("next")),
      curseur: h("input", { type: "range", min: "0", max: "1", value: "0", step: "1", "aria-label": t("progression"), oninput: e => { audio.currentTime = +e.target.value; } }) };
    barre = h("div", { class: "lecteur-musique", role: "region", "aria-label": t("nav_musique") },
      h("div", { class: "lm-titre" }, el.img, h("div", {}, el.titre, el.sous)),
      h("div", { class: "lm-commandes" }, el.prec, el.jouer, el.suiv),
      h("div", { class: "lm-temps" }, el.curseur, el.temps),
      h("button", { type: "button", class: "icone-btn lm-fermer", "aria-label": t("lecteur_fermer"), onclick: fermer }, ico("close")));
    document.body.append(barre); document.body.classList.add("avec-musique");
    audio.addEventListener("play", etat); audio.addEventListener("pause", etat);
    audio.addEventListener("playing", () => { echecs = 0; });
    audio.addEventListener("timeupdate", temps); audio.addEventListener("loadedmetadata", temps);
    audio.addEventListener("ended", () => { if (n < file.length - 1) aller(n + 1); else etat(); });
    audio.addEventListener("error", () => { if (!barre || !audio.getAttribute("src")) return; toast(t("musique_err"), true);
      if (++echecs < 3 && n < file.length - 1) aller(n + 1); else { echecs = 0; etat(); } });
    if ("mediaSession" in navigator) {
      const ms = navigator.mediaSession, act = (k, f) => { try { ms.setActionHandler(k, f); } catch (_) { /* action inconnue de ce navigateur */ } };
      act("play", () => audio.play()); act("pause", () => audio.pause());
      act("previoustrack", () => aller(n - 1)); act("nexttrack", () => aller(n + 1));
      act("seekto", d => { audio.currentTime = d.seekTime; });
    }
  }
  function aller(i) {
    if (i < 0 || i >= file.length) return;
    n = i; const p = file[n];
    audio.src = source(p); audio.play().catch(() => {}); etat(); temps();
    if ("mediaSession" in navigator && window.MediaMetadata) navigator.mediaSession.metadata = new MediaMetadata({ title: p.titre, artist: p.artiste || album.sous, album: album.titre,
      artwork: (p.image || album.image) ? [{ src: new URL(p.image || album.image, location.href).href, sizes: "300x300" }] : [] });
  }
  function fermer() {
    if (!barre) return;
    audio.pause(); audio.removeAttribute("src"); audio.load();
    barre.remove(); barre = null; document.body.classList.remove("avec-musique");
    if ("mediaSession" in navigator) navigator.mediaSession.metadata = null;
  }
  return {
    album(a, depart = 0) {
      if (DEMO) return toast(t("demo_musique"));
      if (!a.pistes || !a.pistes.length) return;
      if (!barre) creer();
      album = a; file = a.pistes; aller(depart);
    },
    pause() { if (audio) audio.pause(); }
  };
})();
async function ouvrirAlbum(a) {
  const liste = h("ol", { class: "pistes" }, Array.from({ length: 5 }, () => h("li", {}, h("div", { class: "squelette", style: "height:22px" }))));
  const meta = h("div", { class: "meta" }, [a.sous, a.annee].filter(Boolean).join(" · "));
  const ecouter = h("button", { type: "button", class: "btn", disabled: true }, ico("play"), t("ecouter_album"));
  const fermer = feuille(f => [h("div", { class: "tete" }, affiche(a, { carre: true }), h("div", {}, h("h2", {}, a.titre), meta)), liste,
    h("div", { class: "actions" }, h("button", { type: "button", class: "btn discret", onclick: f }, t("fermer")),
      !me.invite && a.lien ? h("a", { class: "btn discret", href: a.lien }, ico("external"), "Navidrome") : null, ecouter)]);
  let r;
  try { r = await api("/api/album?id=" + encodeURIComponent(a.id)); } catch (e) { r = { erreur: e.message }; }
  if (r.erreur) { liste.replaceWith(panne("Navidrome", r)); return; }
  const pistes = r.pistes || [];
  meta.textContent = [r.sous || a.sous, r.annee || a.annee, t("n_pistes", pistes.length)].filter(Boolean).join(" · ");
  const lancer = i => { musique.album({ ...r, image: r.image || a.image }, i); fermer(); };
  liste.replaceChildren(...pistes.map((p, i) => h("li", {}, h("button", { type: "button", onclick: () => lancer(i) },
    h("span", { class: "no" }, String(p.piste || i + 1)), h("span", { class: "t" }, p.titre, p.artiste && p.artiste !== (r.sous || a.sous) ? h("small", {}, p.artiste) : null),
    h("span", { class: "d" }, minSec(p.duree))))));
  ecouter.disabled = !pistes.length; ecouter.addEventListener("click", () => lancer(0));
}
/* ───────── livres : la fiche, puis lire (PDF) ou télécharger pour l'appli de lecture ───────── */
async function ouvrirLivre(b) {
  const corps = h("div", { class: "livre-corps" }, h("div", { class: "squelette", style: "height:44px" }));
  feuille(f => [h("div", { class: "tete" }, affiche(b), h("div", {}, h("h2", {}, b.titre), h("div", { class: "meta" }, [b.sous, b.annee].filter(Boolean).join(" · ")))), corps,
    h("div", { class: "actions" }, h("button", { type: "button", class: "btn discret", onclick: f }, t("fermer")),
      !me.invite && b.lien ? h("a", { class: "btn discret", href: b.lien }, ico("external"), "Calibre-Web") : null)]);
  let r;
  try { r = await api("/api/livre?id=" + encodeURIComponent(b.id)); } catch (e) { r = { erreur: e.message }; }
  if (r.erreur) { corps.replaceChildren(panne("Calibre-Web", r)); return; }
  const demo = e => { if (DEMO) { e.preventDefault(); toast(t("demo_livre")); } };
  const formats = (r.formats || []).sort((x, y) => (x.format === "PDF") - (y.format === "PDF") || (x.format === "EPUB" ? -1 : y.format === "EPUB" ? 1 : 0));
  const boutons = formats.map(x => x.format === "PDF" || x.format === "TXT"
    ? h("a", { class: "btn" + (formats[0] === x ? "" : " discret"), href: `/livre/${encodeURIComponent(b.id)}/${x.format}`, target: "_blank", rel: "noopener", onclick: demo }, ico("book"), `${t("livre_lire")} (${x.format})`)
    : h("a", { class: "btn" + (formats[0] === x ? "" : " discret"), href: `/livre/${encodeURIComponent(b.id)}/${x.format}`, download: "", onclick: demo }, ico("download"),
        t("livre_telecharger", x.format) + (x.taille ? ` · ${octets(x.taille)}` : "")));
  corps.replaceChildren(r.resume ? h("p", { class: "resume" }, r.resume) : "",
    boutons.length ? h("div", { class: "formats" }, boutons) : h("div", { class: "vide" }, t("livre_rien")),
    boutons.length ? h("p", { class: "note-livre" }, t("livre_note")) : "");
  if (!me.invite && boutons.length) { const zone = h("div", { class: "liseuse" }); corps.append(zone); liseuse(zone, b); }
}
/* Envoyer à ma liseuse (Kindle, PocketBook) : par la boîte e-mail du capitaine. Le Pont dépose la demande, le serveur envoie
   puis note le résultat ; on le guette quelques secondes. */
const pause = ms => new Promise(r => setTimeout(r, ms));
async function guetterLiseuse(quand, ok, fois = 30) {
  for (let i = 0; i < fois; i++) {
    await pause(DEMO ? 600 : 2000);
    let L; try { L = await api("/api/liseuse"); } catch (_) { continue; }
    if (((L.dernier || {}).quand || 0) >= quand && ok(L.dernier)) return L;
  }
  return null;
}
async function liseuse(zone, b) {
  let L; try { L = await api("/api/liseuse"); } catch (_) { zone.replaceChildren(); return; }
  if (!L.possible) { zone.replaceChildren(me.admin ? h("p", { class: "note-livre" }, t("lis_pas_mail")) : ""); return; }
  const formulaire = () => {
    const champ = h("input", { type: "email", inputmode: "email", autocomplete: "off", autocapitalize: "off", spellcheck: "false", placeholder: "nom@kindle.com" });
    const enregistrer = async (a, btn) => {
      btn.disabled = true;
      let r; try { r = await api("/api/liseuse", { action: "adresse", adresse: a }); } catch (e) { btn.disabled = false; toast(t(e.code === "adresse-invalide" ? "lis_invalide" : "lis_e_echec"), true); return; }
      const fin = await guetterLiseuse(r.quand || 0, d => ["adresse", "efface", "adresse-invalide"].includes(d.etat), 10);
      if (fin && fin.dernier.etat === "adresse-invalide") { btn.disabled = false; toast(t("lis_invalide"), true); return; }
      toast(t(fin ? (a ? "lis_adresse_ok" : "lis_adresse_oubliee") : "lis_e_attente"), !fin);
      liseuse(zone, b);
    };
    zone.replaceChildren(h("form", { class: "liseuse-form", onsubmit: e => { e.preventDefault(); enregistrer(champ.value.trim(), e.submitter || e.target.querySelector("button")); } },
      h("label", {}, t("lis_adresse"), champ),
      h("p", { class: "note-livre" }, t("lis_aide_kindle", L.expediteur)),
      h("p", { class: "note-livre" }, t("lis_aide_pb", L.expediteur)),
      h("div", { class: "formats" }, h("button", { type: "submit", class: "btn" }, t("lis_enregistrer")),
        L.adresse ? h("button", { type: "button", class: "btn discret", onclick: e => enregistrer("", e.currentTarget) }, t("lis_oublier")) : null,
        h("button", { type: "button", class: "btn discret", onclick: () => liseuse(zone, b) }, t("annuler")))));
    champ.focus();
  };
  const envoyer = async btn => {
    btn.disabled = true; toast(t("lis_demande"));
    let r; try { r = await api("/api/liseuse", { action: "envoi", id: b.id }); } catch (e) { btn.disabled = false; toast(t("lis_e_echec"), true); return; }
    const fin = await guetterLiseuse(r.quand || 0, d => String(d.livre) === String(b.id) && !!d.etat);
    btn.disabled = false;
    if (!fin) { toast(t("lis_e_attente"), true); return; }
    const d = fin.dernier;
    if (d.etat === "envoye") toast(t("lis_ok", d.titre || b.titre)); else toast(t("lis_e_" + d.etat), true);
  };
  zone.replaceChildren(L.adresse
    ? h("div", { class: "formats" }, h("button", { type: "button", class: "btn discret", onclick: e => envoyer(e.currentTarget) }, "📧 ", t("lis_vers", L.adresse)),
        h("button", { type: "button", class: "btn discret", onclick: formulaire }, t("lis_changer")))
    : h("div", { class: "formats" }, h("button", { type: "button", class: "btn discret", onclick: formulaire }, "📧 ", t("lis_envoyer"))));
}
function bandeauInfos(sante, sys) {
  const ko = sante.filter(s => s.ok === false), m = me.meteo, infos = [];
  if (m) infos.push(h("span", { class: "info" }, h("span", { "aria-hidden": "true" }, METEO_ICONES(m.code)), h("span", {}, `${m.ville}${lang === "fr" ? " :" : ":"} `, h("b", {}, `${m.t} °C`), `, ${t(METEO_CLE(m.code))}` + (m.min != null ? ` (${m.min}° / ${m.max}°)` : ""))));
  if (me.invite) infos.push(h("span", { class: "info" }, h("span", { "aria-hidden": "true" }, "🧭"), h("span", {}, t("invite_bandeau", (me.services || []).includes("navidrome"), (me.services || []).includes("calibreweb")))));
  else infos.push(h("a", { class: "info", href: "#/etat" }, h("span", { class: "point " + (ko.length ? "ko" : "ok") }), ko.length ? t("pannes", ko.length) : t("tout_ok")));
  const y = me.invite ? null : sys;   // disque, CPU, RAM, VPN : comme le bandeau de l'accueil classique (stack-status.sh)
  if (y) {
    // Icônes colorées de l'accueil classique (homer/icons/st-*.svg, copiées dans /marque) ; emoji si l'image manque
    const icone = (nom, emoji) => h("img", { class: "ico-st", src: `/marque/st-${nom}.svg`, alt: "", "aria-hidden": "true",
      onerror: e => e.target.replaceWith(h("span", { "aria-hidden": "true" }, emoji)) });
    const puce = (alerte, titre, ico, ...txt) => h("span", { class: "info" + (alerte ? " alerte" : ""), title: titre }, ico, h("span", {}, ...txt));
    if (y.vpn) infos.push(puce(y.vpn !== "ok", "", y.vpn === "ok" ? icone("vpn", "🛡️") : icone("vpn-off", "🔓"), t(y.vpn === "ok" ? "sys_vpn_ok" : "sys_vpn_ko")));
    const d = y.disque || {}, ds = d.sante === "attention" ? "sys_disque_att" : d.sante === "panne" ? "sys_disque_panne" : "";
    infos.push(puce(!!ds || d.pct >= 90, d.libre ? `${d.libre} ${t("sys_libres")}` : "", icone("disque", "📂"), ds ? t(ds) : `${t("sys_disque")} ${d.pct} %`));
    infos.push(puce(y.cpu >= 90, `${t("sys_cpu")} · ${y.charge || ""}`, icone("cpu", "⚡"), `CPU ${y.cpu} %`));
    // Nouvelle version d'ArrMada (pour le capitaine) : lien vers la carte 🩺 de la page Réglages
    if (me.admin && y.arrmada && y.arrmada.disponible && y.arrmada.derniere) {
      const p = puce(true, `${y.arrmada.installee || ""} → ${y.arrmada.derniere}`, h("span", { "aria-hidden": "true" }, "⬆️"), t("sys_arrmada", y.arrmada.derniere));
      infos.push(me.reglages ? h("a", { class: p.className, href: me.reglages.replace(/\/?$/, "/") + "#sante", title: p.title }, ...p.childNodes) : p);
    }
    // Inscriptions ouvertes sur un tracker privé sans compte ici (trackers-inscriptions, pour le capitaine) : lien vers sa page
    const ins = me.admin && Array.isArray(y.inscriptions) ? y.inscriptions.filter(x => x && x.nom && /^https:\/\//.test(x.url || "")) : [];
    if (ins.length) {
      const p = puce(true, ins.map(x => x.nom).join(", "), h("span", { "aria-hidden": "true" }, "🎟️"), t("sys_insc", ins.map(x => x.nom).join(", ")));
      p.className = "info bonne";
      infos.push(ins.length === 1 ? h("a", { class: p.className, href: ins[0].url, target: "_blank", rel: "noopener", title: p.title }, ...p.childNodes)
        : me.reglages ? h("a", { class: p.className, href: me.reglages.replace(/\/?$/, "/") + "#reglages", title: p.title }, ...p.childNodes) : p);
    }
    // Freeleech C411 (pour le capitaine) : Turbo conseillé, ou encore actif alors que le freeleech est fini
    if (me.admin && (y.turbo === "proposer" || y.turbo === "encore")) {
      const k = y.turbo === "encore" ? "sys_turbo_encore" : "sys_turbo";
      const p = puce(true, t(k + "_d"), h("span", { "aria-hidden": "true" }, y.turbo === "encore" ? "⚠️" : "🚀"), t(k));
      if (y.turbo === "proposer") p.className = "info bonne";
      infos.push(me.reglages ? h("a", { class: p.className, href: me.reglages.replace(/\/?$/, "/") + "#reglages", title: p.title }, ...p.childNodes) : p);
    }
    infos.push(puce((y.ram || {}).pct >= 90, `${t("sys_ram")} : ${(y.ram || {}).detail || ""}`, icone("ram", "📊"), `RAM ${(y.ram || {}).pct} %`));
  }
  return h("div", { class: "bandeau-infos" }, infos);
}
/* Applications : d'abord celles de tous les jours (regarder, écouter, lire), en grand ; puis celles qui servent à demander
   un contenu, plus discrètes (le navire fait le reste tout seul) ; enfin, la carte pour soutenir le projet. */
// Ce que fait l'appli d'abord (« Musique et radios »), son nom ensuite, en petit : la famille ne connaît pas forcément « Navidrome »
const tuile = a => h("a", { class: "appli", href: a.lien, title: a.nom },
  a.icone ? h("img", { src: a.icone, alt: "" }) : h("span", { class: "sans-icone", "aria-hidden": "true" }, a.nom.slice(0, 1)),
  h("b", {}, t(a.role)), h("span", {}, a.nom));
function blocApplis() {
  const l = me.applis || [], lire = l.filter(a => a.sorte !== "demander"), dem = l.filter(a => a.sorte === "demander");
  return [lire.length ? bloc(t("vos_applis"), null, h("div", { class: "applis" }, lire.map(tuile))) : null,
    dem.length ? bloc(t("demander_t"), null, h("p", { class: "applis-note" }, t("demander_s")), h("div", { class: "applis petites" }, dem.map(tuile))) : null,
    me.soutien ? h("section", { class: "soutien" }, h("div", { class: "soutien-ico", "aria-hidden": "true" }, "☕"),
      h("div", {}, h("h2", {}, t("soutien_t")), h("p", {}, t("soutien_s"))),
      h("a", { class: "btn", href: me.soutien, target: "_blank", rel: "noopener" }, t("soutien_b"))) : null];
}
/* Accueil : deux lignes d'affiches au plus, le reste derrière « Tout afficher + » (pas de barre de défilement sur le côté).
   Le nombre de colonnes suit la largeur de l'écran : recalculé quand la fenêtre change de taille. */
function deuxLignes(cartes, carre) {
  const g = h("div", { class: "rang2" + (carre ? " carre" : "") }, cartes), b = h("button", { type: "button", class: "btn petit discret plus-affiches" });
  let ouvert = false;
  const caler = () => {
    const n = getComputedStyle(g).gridTemplateColumns.split(" ").filter(Boolean).length || 1, kids = [...g.children];
    kids.forEach((k, i) => { k.hidden = !ouvert && i >= 2 * n; });
    b.hidden = kids.length <= 2 * n; b.textContent = t(ouvert ? "moins_afficher" : "tout_afficher"); b.setAttribute("aria-expanded", String(ouvert));
  };
  b.onclick = () => { ouvert = !ouvert; caler(); };
  new ResizeObserver(caler).observe(g);
  return h("div", { class: "deux-lignes" }, g, b);
}
VUES.accueil = async c => {
  const tete = h("section", { class: "heros" }, h("div", { class: "texte" }, h("div", { class: "squelette", style: "height:54px;width:min(420px,70vw);margin-bottom:14px" }), h("div", { class: "squelette", style: "height:44px;width:180px" })));
  const infos = h("div"), zone = h("div", {}, bloc(t("reprendre"), null, squelettes(7)), bloc(t("films_recents"), null, squelettes(8)));
  c.append(tete, infos, zone);
  const [home, sante, sys] = await Promise.all([api("/api/home"), me.invite ? [] : api("/api/health").catch(() => []),
    me.invite ? null : api("/api/systeme").catch(() => null)]);
  infos.replaceWith(bandeauInfos(sante, sys));
  const L = me.liens || {}, parts = [];
  const jf = home.jellyfin;
  let une = null, reprise = false;
  if (jf && !jf.erreur && jf.lie) {
    une = jf.reprise.find(i => i.fond) || jf.reprise[0]; reprise = !!une;
    if (!une) une = (jf.films || jf.recents || []).find(i => i.fond) || (jf.series || []).find(i => i.fond) || (jf.recents || [])[0];
    if (jf.reprise.length) parts.push(bloc(t("reprendre"), ouvrirAppli("Jellyfin", L.jellyfin), deuxLignes(jf.reprise.map(i => carte(i)))));
    const films = jf.films || (jf.recents || []).filter(i => i.type === "movie"), series = jf.series || (jf.recents || []).filter(i => i.type === "series");
    if (films.length) parts.push(bloc(t("films_recents"), h("a", { href: "#/films" }, t("tout_voir")), deuxLignes(films.map(i => carte(i)))));
    if (series.length) parts.push(bloc(t("series_recentes"), h("a", { href: "#/series" }, t("tout_voir")), deuxLignes(series.map(i => carte(i)))));
  } else if (jf && jf.erreur) parts.push(bloc("Jellyfin", null, panne("Jellyfin", jf)));
  else if (jf) parts.push(bloc("Jellyfin", null, h("div", { class: "vide" }, h("b", {}, t("sans_lien_t")), t("sans_lien", me.nom || "?"))));
  const mu = home.musique;
  if (mu) parts.push(bloc(t("albums_recents"), mu.erreur ? null : h("a", { href: "#/musique" }, t("tout_voir")), mu.erreur ? panne("Navidrome", mu) : deuxLignes(mu.map(a => carte({ ...a, type: "album" }, { carre: true })), true)));
  parts.push(...blocApplis());
  if (une) tete.replaceWith(heros(une, reprise));
  else tete.replaceWith(h("section", { class: "heros", style: "min-height:220px" }, h("div", { class: "texte" }, h("div", { class: "surtitre" }, me.navire || "ArrMada"), h("h1", {}, salut()))));
  zone.replaceChildren(...parts.filter(Boolean));
};

/* — Films, séries, musique : la bibliothèque, triable, chargée par pages — */
function vueBibliotheque(sorte) {
  const tris = sorte === "albums" ? ["recent", "titre", "artiste", "hasard"] : sorte === "livres" ? ["recent", "titre", "auteur", "hasard"] : ["recent", "titre", "annee", "hasard"];
  const titre = { films: "nav_films", series: "nav_series", albums: "nav_musique", livres: "nav_livres" }[sorte];
  const appli = { films: ["jellyfin", "Jellyfin"], series: ["jellyfin", "Jellyfin"], albums: ["navidrome", "Navidrome"], livres: ["calibreweb", "Calibre-Web"] }[sorte];
  return async c => {
    let tri = localStorageGet("pont_tri_" + sorte) || "recent", debut = 0, total = 0;
    if (!tris.includes(tri)) tri = "recent";
    const grille = h("div", { class: "grille" + (sorte === "albums" ? " carre" : "") }), plus = h("p", { style: "text-align:center;margin-top:26px" }), compte = h("div", { class: "compte" });
    const seg = h("div", { class: "segments", role: "radiogroup", "aria-label": t("tri") }, tris.map(k => h("button", { type: "button", role: "radio", "aria-checked": String(k === tri),
      onclick: e => { tri = k; localStorageSet("pont_tri_" + sorte, k); seg.querySelectorAll("button").forEach(b => b.setAttribute("aria-checked", String(b === e.currentTarget))); charger(0); } }, t("tri_" + k))));
    const h1 = h("h1", {}, t(titre)), retour = h("div", { class: "fil" });
    c.append(h("div", { class: "tete-page" }, h("div", {}, retour, h1, compte), h("div", { class: "outils-page" }, seg, ouvrirAppli(appli[1], (me.liens || {})[appli[0]]))), grille, plus);
    // un artiste : ses albums (« Tous les artistes » ramène à la liste)
    let seq = 0, vus = new Set();   // seq : seule la dernière demande s'affiche ; vus : « au hasard » peut redonner les mêmes titres
    const voirArtiste = async a => {
      const moi = ++seq;
      retour.replaceChildren(h("button", { type: "button", class: "lien-retour", onclick: () => charger(0) }, "← ", t("tous_artistes")));
      h1.textContent = a.titre; compte.textContent = ""; grille.classList.remove("ronds"); plus.replaceChildren(); window.scrollTo(0, 0);
      grille.replaceChildren(...Array.from({ length: 6 }, () => h("div", {}, h("div", { class: "squelette affiche carre" }))));
      const r = await api("/api/artiste?id=" + encodeURIComponent(a.id));
      if (moi !== seq) return;
      if (r.erreur) return grille.replaceChildren(h("div", { style: "grid-column:1/-1" }, panne(appli[1], r)));
      compte.textContent = t("n_albums", r.elements.length);
      grille.replaceChildren(...r.elements.map(i => carte({ ...i, type: "album" }, { carre: true })));
    };
    const charger = async d => {
      const moi = ++seq;
      debut = d;
      if (!d) vus = new Set();
      const artistes = sorte === "albums" && tri === "artiste", carre = sorte === "albums";
      if (!d) { retour.replaceChildren(); h1.textContent = t(titre); grille.classList.toggle("ronds", artistes);
        grille.replaceChildren(...Array.from({ length: 12 }, () => h("div", {}, h("div", { class: "squelette affiche" + (carre ? " carre" : "") })))); }
      const r = await api(artistes ? `/api/artistes?tri=titre&debut=${d}` : `/api/${sorte}?tri=${tri}&debut=${d}`);
      if (moi !== seq) return;
      if (r.erreur) { grille.replaceChildren(h("div", { style: "grid-column:1/-1" }, panne(appli[1], r))); plus.replaceChildren(); return; }
      if (r.lie === false) { grille.replaceChildren(h("div", { class: "vide", style: "grid-column:1/-1" }, h("b", {}, t("sans_lien_t")), t("sans_lien", me.nom || "?"))); return; }
      const cartes = r.elements.filter(i => !i.id || (!vus.has(i.id) && vus.add(i.id))).map(i => {
        if (artistes) return carte({ ...i, sous: t("n_albums", i.sous) }, { carre: true, onclick: voirArtiste });
        const k = carte(sorte === "albums" ? { ...i, type: "album" } : sorte === "livres" ? { ...i, type: "livre" } : i, { carre });
        if (i.vu) $(".affiche", k).append(h("span", { class: "vu", title: "✓" }, ico("check"))); return k; });
      if (!d) grille.replaceChildren(...cartes); else grille.append(...cartes);
      total = r.total ?? (r.elements.length === 60 ? debut + 61 : debut + r.elements.length);
      if (r.total != null) compte.textContent = artistes ? `${nf(r.total)} ${t("tri_artiste").toLowerCase()}` : t("n_titres", r.total);
      if (!d && !r.elements.length) grille.replaceChildren(h("div", { class: "vide", style: "grid-column:1/-1" }, h("b", {}, t("bibli_vide")), t("bibli_vide_d")));
      const encore = r.elements.length === 60 && debut + 60 < total;
      plus.replaceChildren(encore ? h("button", { class: "btn discret", onclick: e => { e.currentTarget.disabled = true; charger(debut + 60); } }, t("voir_plus")) : "");
    };
    await charger(0);
  };
}
VUES.films = vueBibliotheque("films");
VUES.series = vueBibliotheque("series");
VUES.musique = vueBibliotheque("albums");
VUES.livres = vueBibliotheque("livres");

function listeDemandes(l) {
  if (!l.length) return h("div", { class: "vide" }, t("rien_demande"));
  return h("ul", { class: "liste" }, l.map(d => h("li", {},
    h("div", { class: "mini" }, h("div", { class: "art", style: `background:linear-gradient(160deg,${palette(d.titre)[0]},${palette(d.titre)[1]})` }, d.titre.slice(0, 18)), d.image ? h("img", { src: d.image, alt: "" }) : null),
    h("div", {}, h("div", { class: "t" }, d.titre), h("div", { class: "s" }, [d.par && me.admin ? d.par : null, dateCourte(d.date)].filter(Boolean).join(", "))),
    h("span", { class: "puce " + ({ dispo: "ok", encours: "lanterne", refusee: "ko" })[d.etat] }, t(d.etat === "dispo" ? "dispo" : d.etat)))));
}
// « 2026-12-22 » → « 22 déc. » (l'année seulement si ce n'est pas l'année en cours)
function dateCourte(iso) {
  const m = /^(\d{4})-(\d{2})-(\d{2})/.exec(iso || ""); if (!m) return iso || "";
  const d = new Date(+m[1], +m[2] - 1, +m[3]);
  return new Intl.DateTimeFormat(lang, { day: "numeric", month: "short", ...(+m[1] !== new Date().getFullYear() ? { year: "numeric" } : {}) }).format(d);
}
function jourLibelle(iso) {
  const d = new Date(iso + "T12:00:00"), auj = new Date(); auj.setHours(12, 0, 0, 0);
  const diff = Math.round((d - auj) / 86400000);
  if (diff === 0) return t("aujourdhui"); if (diff === 1) return t("demain");
  const s = new Intl.DateTimeFormat(lang, { weekday: "long", day: "numeric", month: "long" }).format(d); return s.charAt(0).toUpperCase() + s.slice(1);
}
function listeAgenda(evts, groupes) {
  if (!evts.length) return h("div", { class: "vide" }, t("rien_agenda"));
  const ligne = e => h("div", { class: "evt" }, h("span", { class: "i" }, ico(ICONE_TYPE[e.type] || "film")),
    h("div", {}, h("div", { class: "t", style: "font-weight:600" }, e.titre), e.sous ? h("div", { class: "s", style: "font-size:13px;color:var(--sourdine)" }, e.sous) : null),
    e.present ? h("span", { class: "puce ok" }, ico("check"), t("recu")) : h("span", { class: "puce" }, t("t_" + e.type)));
  if (!groupes) return h("div", {}, evts.map(e => h("div", {}, h("div", { style: "font-size:13px;color:var(--sourdine)" }, jourLibelle(e.date)), ligne(e))));
  const out = []; let dernier = "";
  for (const e of evts) { if (e.date !== dernier) { out.push(h("div", { class: "jour" }, jourLibelle(e.date))); dernier = e.date; } out.push(ligne(e)); }
  return h("div", {}, out);
}

/* — Découvrir — */
VUES.decouvrir = async (c, q) => {
  let type = "tout", page = 1, pages = 1;
  const grille = h("div", { class: "grille" }), plus = h("p", {});
  const seg = h("div", { class: "segments", role: "group", "aria-label": "Type" }, [["tout", "tous"], ["movie", "films"], ["tv", "series"]].map(([k, l]) => h("button", { type: "button", "aria-pressed": String(k === type), onclick: e => { type = k; seg.querySelectorAll("button").forEach(b => b.setAttribute("aria-pressed", String(b === e.currentTarget))); rendre(); } }, t(l))));
  let tous = [];
  const rendre = () => {
    const l = tous.filter(x => type === "tout" || x.type === type);
    grille.replaceChildren(...l.map(carteDecouvrir));
    if (!l.length && !chargement) grille.replaceChildren(h("div", { class: "vide", style: "grid-column:1/-1" }, h("b", {}, t("aucun_resultat")), t("aucun_resultat_d")));
    plus.replaceChildren(page < pages ? h("button", { class: "btn discret", onclick: () => charger(page + 1) }, t("voir_plus")) : "");
  };
  let chargement = false;
  const charger = async p => {
    chargement = true; page = p;
    if (p === 1) grille.replaceChildren(...Array.from({ length: 10 }, () => h("div", {}, h("div", { class: "squelette affiche" }))));
    const r = await api("/api/discover?q=" + encodeURIComponent(q) + "&page=" + p);
    chargement = false;
    if (r.erreur) { grille.replaceChildren(h("div", { style: "grid-column:1/-1" }, panne("Seerr", r))); return; }
    pages = r.pages || 1; tous = p === 1 ? r.resultats : tous.concat(r.resultats); rendre();
  };
  c.append(h("h1", {}, q ? `« ${q} »` : t("nav_decouvrir")), h("p", { class: "sous-titre" }, t("decouvrir_sous")),
    ...(!me.authentifie && !DEMO ? [h("div", { class: "alerte", style: "margin-bottom:20px" }, t("invite_note"))] : []), h("div", { class: "barre-outils" }, seg), grille, plus);
  await charger(1);
  if (!q && (me.authentifie || DEMO) && (me.services || []).includes("seerr")) {
    const d = await api("/api/requests").catch(() => null);
    if (d && !d.erreur && d.length) c.append(h("div", { style: "margin-top:44px;max-width:760px" }, bloc(t("demandes"), ouvrirAppli("Seerr", (me.liens || {}).seerr), listeDemandes(d.slice(0, 8)))));
  }
};
function carteDecouvrir(it) {
  const act = it.statut === "dispo" && it.lien ? h("a", { class: "btn petit", href: it.lien }, ico("play"), t("regarder"))
    : it.statut === "demande" ? h("button", { class: "btn petit discret", disabled: true }, t("demande_ok"))
    : h("button", { class: "btn petit", disabled: !me.authentifie && !DEMO, onclick: () => ouvrirDemande(it) }, t("demander"));
  return sansImage(h("div", { class: "carte" }, affiche(it), h("div", { class: "nom" }, it.titre),
    h("div", { class: "meta" }, [it.annee, it.note ? `${nf(it.note)}/10` : null].filter(Boolean).join(", ")), h("div", { class: "action" }, act)));
}
function ouvrirDemande(it) {
  feuille(fermer => {
    const msg = h("p", { style: "margin:0;color:var(--encre-2)" }, it.type === "tv" ? t("demander_serie") : t("demander_film"));
    const ok = h("button", { class: "btn", onclick: async () => {
      ok.disabled = true;
      try { await api("/api/request", { type: it.type, id: it.id, saisons: "all" }); it.statut = "demande"; toast(t("demande_envoyee", it.titre)); fermer(); if (vueActive === "decouvrir") naviguer(); }
      catch (e) { ok.disabled = false; toast(e.code === "compte-non-lie" ? t("compte_non_lie") : t("erreur_generique"), true); }
    } }, t("demander"));
    return [h("div", { class: "tete" }, affiche(it), h("div", {}, h("h2", {}, t("demander_t", it.titre)), h("p", { style: "margin:6px 0 0;color:var(--sourdine)" }, it.annee || ""), it.resume ? h("p", { style: "margin:8px 0 0;font-size:14px;color:var(--encre-2)" }, it.resume) : null)), msg,
      h("div", { class: "actions" }, h("button", { class: "btn discret", onclick: fermer }, t("annuler")), ok)];
  });
}

/* — En cours (téléchargements) : chaque téléchargement est un navire sur sa route — */
const ETATS = { telechargement: "e_telechargement", bloque: "e_bloque", partage: "e_partage", pause: "e_pause", attente: "e_attente", verif: "e_verif", erreur: "e_erreur" };
function ligneRoute(e, admin) {
  const fini = e.progres >= 1;
  const parcouru = h("div", { class: "parcouru" }), nav = h("div", { class: "navire" }, navire());
  const nom = h("div", { class: "nom" }), detail = h("div", { class: "detail" }), pct = h("b"), chip = h("span", { class: "puce" }), eta = h("span");
  const actions = h("span", { class: "actions" });
  const mer = h("div", { class: "mer", role: "img" }, parcouru, nav, h("span", { class: "port" }));
  const el = h("div", { class: "route" }, h("div", {}, nom, detail), h("div", { class: "droite" }, eta, pct, chip, actions), mer);
  const r = { el, maj(x, adm) {
    const p = Math.max(0, Math.min(1, x.progres)), fin = p >= 1;
    el.className = "route" + (fin ? " fini" : x.etat === "telechargement" ? " avance" : x.etat === "bloque" || x.etat === "erreur" ? " bloque" : x.etat === "pause" ? " bloque" : "");
    nom.textContent = x.titre || (x.arr ? x.arr.libelle : x.nom);
    detail.textContent = octets(x.taille);
    parcouru.style.width = (p * 100) + "%"; nav.style.left = (p * 100) + "%";
    mer.setAttribute("aria-label", `${t("progression")} ${Math.round(p * 100)} %`);
    pct.textContent = Math.round(p * 100) + " %";
    const etat = fin ? "e_fini" : ETATS[x.etat] || "e_attente";
    chip.textContent = t(etat); chip.title = x.etat === "bloque" && !fin ? t("e_bloque_d") : ""; chip.className = "puce" + (fin ? " ok" : x.etat === "bloque" ? " lanterne" : x.etat === "erreur" ? " ko" : "");
    eta.textContent = !fin && x.eta ? t("reste", duree(x.eta)) : (x.bas > 0 ? debit(x.bas) : "");
    actions.replaceChildren();
    if (adm) {
      const pausee = x.etat === "pause";
      actions.append(h("button", { class: "icone-btn", title: t(pausee ? "reprise" : "pause"), "aria-label": t(pausee ? "reprise" : "pause"), onclick: () => geste(pausee ? "reprise" : "pause", x) }, ico(pausee ? "play" : "pause")),
        h("button", { class: "icone-btn", title: t("supprimer"), "aria-label": t("supprimer"), onclick: () => confirmerSuppression(x) }, ico("trash")));
    }
  } };
  r.maj(e, admin); return r;
}
async function geste(action, x) {
  try { await api("/api/downloads/" + action, { id: x.id }); toast(t("fait")); if (vueActive === "encours") VUES._rafraichir && VUES._rafraichir(); }
  catch (e) { toast(e.code === "réservé-aux-administrateurs" ? t("admin_seul") : t("erreur_generique"), true); }
}
function confirmerSuppression(x) {
  feuille(fermer => {
    const f = h("input", { type: "checkbox", id: "fich" });
    return [h("h2", {}, t("supprimer_t", x.titre || x.nom)), h("p", { style: "margin:0;color:var(--encre-2)" }, t("supprimer_d")),
      h("label", { style: "display:flex;gap:10px;align-items:center" }, f, t("avec_fichiers")),
      h("div", { class: "actions" }, h("button", { class: "btn discret", onclick: fermer }, t("annuler")),
        h("button", { class: "btn", onclick: async () => { try { await api("/api/downloads/supprimer", { id: x.id, fichiers: f.checked }); toast(t("fait")); fermer(); VUES._rafraichir && VUES._rafraichir(); } catch (e) { toast(e.code === "réservé-aux-administrateurs" ? t("admin_seul") : t("erreur_generique"), true); } } }, t("supprimer")))];
  });
}
VUES.encours = async c => {
  let filtre = "cours", donnees = null; const lignes = new Map();
  const liste = h("div", { class: "routes" }), compteurs = h("div", { class: "compteurs" });
  const seg = h("div", { class: "segments", role: "group" }, [["cours", "filtre_cours"], ["finis", "filtre_finis"], ["tous", "filtre_tous"]].map(([k, l]) => h("button", { type: "button", "aria-pressed": String(k === filtre), onclick: e => { filtre = k; seg.querySelectorAll("button").forEach(b => b.setAttribute("aria-pressed", String(b === e.currentTarget))); afficher(); } }, t(l))));
  const sousTitre = h("p", { class: "sous-titre" }, t("en_cours_sous"));
  c.append(h("h1", {}, t("nav_encours")), sousTitre, compteurs, h("div", { class: "barre-outils" }, seg), liste);
  const afficher = () => {
    if (!donnees) return;
    const l = donnees.elements.filter(e => filtre === "tous" || (filtre === "finis") === (e.progres >= 1));
    const vus = new Set();
    for (const e of l) { vus.add(e.id); let r = lignes.get(e.id); if (!r) { r = ligneRoute(e, me.admin); lignes.set(e.id, r); } else r.maj(e, me.admin); }
    for (const [id, r] of lignes) if (!vus.has(id)) { r.el.remove(); lignes.delete(id); }
    if (!l.length) liste.replaceChildren(h("div", { class: "vide" }, h("b", {}, t("rien_telecharge")), t("rien_telecharge_d")));
    else { if (!liste.firstChild || liste.firstChild.classList.contains("vide")) liste.replaceChildren(); l.forEach(e => liste.append(lignes.get(e.id).el)); }
  };
  const charger = async () => {
    const r = await api("/api/downloads");
    if (r.erreur) { compteurs.replaceChildren(); liste.replaceChildren(panne(t("nav_encours"), r)); donnees = null; return; }
    donnees = r;
    compteurs.replaceChildren(h("div", {}, h("div", { class: "g" }, debit(r.bas)), h("small", {}, t("reception"))), h("div", {}, h("div", { class: "g" }, debit(r.haut)), h("small", {}, t("envoi"))));
    sousTitre.textContent = t("en_cours_sous");  // le nom du logiciel (qBittorrent…) ne dit rien à la famille
    afficher();
  };
  VUES._rafraichir = charger;
  await charger();
  if (c.isConnected) minuteurs.push(setInterval(() => charger().catch(() => {}), 5000));   // page déjà quittée : rien à suivre
};

/* — Calendrier — */
VUES.calendrier = async c => {
  c.append(h("h1", {}, t("nav_calendrier")), h("p", { class: "sous-titre" }, t("agenda_sous")));
  const r = await api("/api/calendar");
  c.append(r.erreur ? panne(t("cal_nom"), r) : listeAgenda(r, true));
};

/* — État des applications — */
VUES.etat = async c => {
  c.append(h("h1", {}, t("nav_etat")), h("p", { class: "sous-titre" }, t("etat_sous")));
  const r = await api("/api/health");
  // Applis de la maison (sondées, ou d'après leur conteneur), puis les coulisses du navire (administrateur seulement)
  const carte = s => h("div", { class: "service" },
    h("div", { class: "l1" }, h("span", { class: "point " + (s.ok === true ? "ok" : s.ok === false ? "ko" : s.demarre ? "mid" : "") }), s.nom,
      s.ok ? h("span", { class: "ms" }, s.ms != null ? t("repond", s.ms) : t("tourne")) : null),
    h("div", { class: "role" }, [s.role ? t("r_" + s.role) : "", s.ok === false ? `${t("ne_repond_pas")} (${s.motif})` : s.demarre ? t("demarre")
      : s.ok === null ? t("non_sondee") : ""].filter(Boolean).join(", ")),
    s.ouvrir ? h("a", { href: s.ouvrir, style: "font-size:14px" }, t("ouvrir_origine")) : null);
  c.append(h("div", { class: "services" }, r.filter(s => !s.coulisses).map(carte)));
  const coulisses = r.filter(s => s.coulisses);
  if (coulisses.length) c.append(h("h2", { style: "margin-top:28px" }, t("etat_coulisses")), h("div", { class: "services" }, coulisses.map(carte)));
};

/* — Mon avatar : la galerie d'ArrMada (par catégories) ou une photo ; posé sur le compte Jellyfin (la télé le montre aussi) — */
let galerieAvatars = null;
const chargerGalerie = () => galerieAvatars || (galerieAvatars = new Promise((ok, ko) => {
  const sc = document.createElement("script"); sc.src = "/avatars/galerie.js"; sc.onload = ok; sc.onerror = () => { galerieAvatars = null; ko(new Error("galerie")); }; document.head.append(sc); }));
function panneauAvatar() {
  const vue = () => h("span", { class: "avatar-grand", "aria-hidden": "true" }, typeof me.avatar === "string" && me.avatar
    ? h("img", { src: "/api/avatar?v=" + encodeURIComponent(me.avatar), alt: "" }) : (me.affiche || me.nom).slice(0, 1).toUpperCase());
  const cadre = h("div", {}, vue());
  const bouton = h("button", { type: "button", class: "btn", onclick: async () => {
    try {
      await chargerGalerie();
      // Applis installées qui n'ont pas d'avatar (Navidrome : Gravatar seulement ; Plex : celui du compte plex.tv)
      const sans = [["navidrome", "Navidrome"], ["plex", "Plex"]].filter(([k]) => (me.services || []).includes(k)).map(a => a[1]).join(", ");
      const r = await window.ArrAvatars.ouvrir({ base: "/avatars/", langue: lang, nom: me.affiche || me.nom, note: sans ? t("avatar_note", sans) : "" });
      if (!r) return;
      bouton.disabled = true;
      await api("/api/avatar", { image: r.image, id: r.id });
      me = await api("/api/me"); toast(t("avatar_ok")); coque(); naviguer();
    } catch (e) { toast(e.code === "sans compte Jellyfin" ? t("avatar_sans") : t("erreur_generique"), true); bouton.disabled = false; }
  } }, t("avatar_b"));
  return h("div", { class: "panneau" }, h("h2", {}, t("avatar_t")), h("p", {}, t("avatar_d")), h("div", { class: "ligne-avatar" }, cadre, bouton));
}
/* — Réglages du Pont — */
VUES.reglages = async c => {
  const pref = cookie("pont_ui") || "";
  const interfaceActuelle = pref === "classique" ? "classique" : "unifiee";
  const segs = (valeurs, actuel, quand) => { const g = h("div", { class: "segments", role: "radiogroup" }, valeurs.map(([k, l]) => h("button", { type: "button", role: "radio", title: (LANGUES.find(x => x[0] === k) || [])[2] || null, "aria-checked": String(k === actuel), onclick: e => { g.querySelectorAll("button").forEach(b => b.setAttribute("aria-checked", String(b === e.currentTarget))); quand(k); } }, l))); return g; };
  const themeActuel = localStorageGet("pont_theme") === "clair" ? "clair" : "sombre";
  const ligne = (q, d, ctrl) => h("div", { class: "ligne-reglage" }, h("div", { class: "q" }, h("b", {}, q), d ? h("span", {}, d) : null), ctrl);
  c.append(h("h1", {}, t("nav_reglages")), h("p", { class: "sous-titre" }, me.admin ? t("reglages_sous") : t("reglages_sous_m")),
    h("div", { class: "panneau" }, h("h2", {}, t("affichage")), h("p", {}, t("affichage_d")),
      ligne(t("interface"), null, segs([["unifiee", t("unifiee")], ["classique", t("classique")]], interfaceActuelle, k => { if (k === "classique") allerClassique(); else { setCookie("pont_ui", "unifie"); toast(t("fait")); } })),
      ligne(t("langue"), null, segs(LANGUES.map(([k, court]) => [k, court]), lang, k => { lang = k; localStorageSet("pont_lang", k); document.documentElement.lang = k; coque(); naviguer(); })),
      ligne(t("theme"), null, segs([["sombre", t("sombre")], ["clair", t("clair")]], themeActuel, k => { localStorageSet("pont_theme", k); theme(k); })),
      me.admin ? ligne(t("defaut_serveur"), t("defaut_serveur_d"), h("div", { style: "display:flex;gap:8px 12px;align-items:center;flex-wrap:wrap" }, h("span", { class: "puce" }, me.mode === "classique" ? t("classique") : t("unifiee")), me.reglages ? h("a", { class: "btn petit discret", href: me.reglages }, ico("external"), t("modifier_serveur")) : null)) : null),
    me.nom && (me.services || []).includes("jellyfin") ? panneauAvatar() : null,
    // Le catalogue des applis (Plex, Emby, Gonic…) n'intéresse que le capitaine : la famille a déjà ses tuiles à l'accueil
    ...(me.admin ? [h("div", { class: "panneau", id: "apps" }, h("h2", {}, t("apps")), h("p", {}, t("apps_d")), h("div", { class: "squelette", style: "height:120px" }))] : []),
    h("p", {}, h("a", { href: "#/etat" }, t("voir_etat"))));
  if (!me.admin) return;
  const cat = await api("/api/catalog");
  const panneau = $("#apps");
  panneau.replaceChildren(h("h2", {}, t("apps")), h("p", {}, t("apps_d")),
    ...cat.map(k => h("div", { class: "cat" }, h("h3", {}, loc(k.titre)), k.choix.map(x => h("div", { class: "choix" + (x.actif ? " actif" : "") },
      h("div", { class: "n" }, x.nom, x.tag ? h("span", { class: "puce lanterne" }, loc(x.tag)) : null),
      h("div", { class: "d" }, loc(x.desc)),
      h("span", { class: "puce badge " + (x.niveau === "installe" ? "ok" : "") }, t("b_" + x.niveau)))))),
    h("div", { class: "legende" }, h("span", {}, t("l_pont")), h("span", {}, t("l_idee"))));
};
/* — Aide : l'« Aide rapide » de l'accueil classique, adaptée à ce qui est installé — */
const fiche = (ic, titre, texte, ...plus) => h("article", { class: "fiche" }, h("div", { class: "fiche-ico", "aria-hidden": "true" }, ico(ic)),
  h("div", { class: "fiche-corps" }, h("h3", {}, titre), h("p", {}, texte), plus));
/* Copie : navigator.clipboard n'existe qu'en HTTPS ; en HTTP simple (le cas à la maison), zone de texte invisible +
   execCommand, le texte étant aussi posé dans l'événement « copy » (Firefox Android ne copie pas toujours la sélection). */
async function copierTexte(v) {
  if (window.isSecureContext && navigator.clipboard) { try { await navigator.clipboard.writeText(v); return true; } catch (_) {} }
  const z = document.createElement("textarea"), c = e => { e.clipboardData.setData("text/plain", v); e.preventDefault(); };
  z.value = v; z.setAttribute("readonly", "");
  z.style.cssText = "position:fixed;top:0;left:0;width:2em;height:2em;padding:0;border:0;outline:0;background:transparent;color:transparent;font-size:16px";
  document.body.append(z); z.focus({ preventScroll: true }); z.select(); z.setSelectionRange(0, v.length);
  document.addEventListener("copy", c); let ok = false;
  try { ok = document.execCommand("copy"); } catch (_) {}
  document.removeEventListener("copy", c); z.remove(); return ok;
}
function adresse(url) {
  const copier = async () => { if (await copierTexte(url)) toast(t("copie")); else toast(url); };
  return h("div", { class: "adresse" }, h("code", { title: url }, url), h("button", { type: "button", class: "btn petit discret", onclick: copier }, t("copier")));
}
const lienSur = u => /^https?:\/\//i.test(u || "") || (DEMO && u === "#") ? u : "";
function blocManuels() {
  const m = me.manuels || {}, cartes = [];
  for (const [sorte, ic] of [["equipage", "book"], ["capitaine", "anchor"]]) {
    const parLangue = m[sorte]; if (!parLangue) continue;
    const ici = parLangue[lang] ? lang : parLangue.en && lang !== "fr" ? "en" : parLangue.fr ? "fr" : Object.keys(parLangue)[0];
    if (!ici) continue;
    const v = parLangue[ici], autres = LANGUES.filter(([k]) => k !== ici && parLangue[k] && lienSur(parLangue[k].html));
    cartes.push(fiche(ic, t("manuel_" + sorte), t("manuel_" + sorte + "_d"),
      h("div", { class: "fiche-actions" },
        lienSur(v.html) ? h("a", { class: "btn petit", href: v.html, target: "_blank", rel: "noopener", hreflang: ici }, t("lire_ligne")) : null,
        lienSur(v.pdf) ? h("a", { class: "btn petit discret", href: v.pdf, target: "_blank", rel: "noopener", hreflang: ici }, "PDF") : null),
      autres.length ? h("p", { class: "fiche-langues" }, t("autres_langues") + " : ",
        autres.map(([k, , nom], i) => [i ? " · " : "", h("a", { href: parLangue[k].html, target: "_blank", rel: "noopener", hreflang: k, lang: k }, nom)])) : null));
  }
  return cartes.length ? bloc(t("manuels_t"), null, h("div", { class: "fiches" }, cartes)) : null;
}
VUES.aide = async c => {
  const S = new Set(me.services || []), L = me.liens || {}, dl = S.has("torrent");
  const A = k => DEMO ? `https://${k}.exemple.fr` : L[k];   // adresse à taper dans une appli (démo : adresse d'exemple)
  const section = (titre, fiches) => (fiches = fiches.filter(Boolean)).length ? bloc(titre, null, h("div", { class: "fiches" }, fiches)) : null;
  c.append(h("h1", {}, t("nav_aide")), h("p", { class: "sous-titre" }, t("aide_sous")),
    section(t("aide_premiers"), [
      S.has("jellyfin") || DEMO ? fiche("play", t("p_regarder"), t("p_regarder_d"), h("a", { href: "#/films" }, t("nav_films"))) : null,
      S.has("seerr") ? fiche("compass", t("p_demander"), t("p_demander_d", t("nav_decouvrir")), h("a", { href: "#/decouvrir" }, t("nav_decouvrir"))) : null,
      S.has("lidarr") ? fiche("music", t("p_musique"), t("p_musique_d"), ouvrirAppli("Lidarr", L.lidarr)) : null,
      S.has("bindery") ? fiche("book", t("p_livres"), t("p_livres_d"), ouvrirAppli("Bindery", L.bindery)) : null,
      S.has("metube") ? fiche("film", t("p_youtube"), t("p_youtube_d"), ouvrirAppli("MeTube", L.metube)) : null,
      dl ? fiche("ship", t("p_suivi"), t("p_suivi_d", t("nav_encours")), h("a", { href: "#/encours" }, t("nav_encours"))) : null]),
    section(t("aide_mobiles"), [
      // Page de l'accueil classique : raccourci, applis réglées, VLC (le nom de l'utilisateur pré-remplit son identifiant)
      me.classique && !me.invite ? fiche("download", t("m_installer"), t("m_installer_d"), h("a", { class: "btn petit", target: "_blank", rel: "noopener",
        href: `${me.classique.replace(/\/?$/, "/")}assets/appareil.html?lang=${encodeURIComponent(lang)}&nom=${encodeURIComponent(me.nom || "")}` }, t("installer_ouvrir"))) : null,
      L.jellyfin ? fiche("phone", t("m_jellyfin"), t("m_jellyfin_d"), adresse(A("jellyfin"))) : null,
      L.navidrome ? fiche("music", t("m_musique"), t("m_musique_d"), adresse(A("navidrome"))) : null,
      L.invidious ? fiche("play", t("m_youtube"), t("m_youtube_d"), adresse(A("invidious"))) : null,
      L.calibreweb ? fiche("book", t("m_opds"), t("m_opds_d"), adresse(A("calibreweb").replace(/\/$/, "") + "/opds")) : null,
      L.calibreweb ? fiche("book", t("m_kobo"), t("m_kobo_d"), ouvrirAppli("Calibre-Web", L.calibreweb)) : null,
      L.calibreweb ? fiche("book", t("m_liseuse"), t("m_liseuse_d"), h("a", { href: "#/livres" }, t("nav_livres"))) : null]),
    section(t("aide_bon"), [
      fiche("home", t("b_ecran"), t("b_ecran_d")),
      fiche("pulse", t("b_etat"), t("b_etat_d", t("nav_etat")), h("a", { href: "#/etat" }, t("nav_etat"))),
      dl && (S.has("jellyfin") || DEMO) ? fiche("film", t("b_signal"), t("b_signal_d")) : null,
      dl ? fiche("anchor", t("b_vpn"), t("b_vpn_d")) : null,
      fiche("calendar", t("b_maj"), t("b_maj_d")),
      me.classique || DEMO ? fiche("external", t("b_classique"), t("b_classique_d"), h("a", { href: "#/aide", onclick: e => { e.preventDefault(); allerClassique(); } }, t("classique_lien"))) : null]),
    blocManuels());
};

const ICONE_ADMIN = { reglages: "sliders", appareils: "phone", bilan: "pulse", disques: "info", authentik: "anchor", "uptime-kuma": "pulse", portainer: "ship", radarr: "film", sonarr: "tv" };
/* — Administration : la page « Administration » de l'accueil classique, pour le capitaine — */
VUES.admin = async c => {
  c.append(h("h1", {}, t("nav_admin")), h("p", { class: "sous-titre" }, t("admin_sous")));
  if (!me.admin) { location.hash = "#/accueil"; return; }
  const l = (me.admin_liens || []).filter(a => lienSur(a.url));
  if (!l.length) c.append(h("div", { class: "alerte" }, t("admin_vide")));
  const nom = a => TXT.fr["n_" + a.id] ? t("n_" + a.id) : a.nom;
  for (const g of ["pilotage", "surveillance", "coulisses"]) {
    const cartes = l.filter(a => a.g === g); if (!cartes.length) continue;
    c.append(bloc(t("g_" + g), null, h("div", { class: "applis" }, cartes.map(a => h("a", { class: "appli", href: a.url, target: "_blank", rel: "noopener" },
      a.icone ? h("img", { src: a.icone, alt: "" }) : ICONE_ADMIN[a.id] ? h("span", { class: "fiche-ico", "aria-hidden": "true" }, ico(ICONE_ADMIN[a.id])) : h("span", { class: "sans-icone", "aria-hidden": "true" }, nom(a).slice(0, 1)),
      h("b", {}, nom(a)), h("span", {}, TXT.fr["x_" + a.id] ? t("x_" + a.id) : ""))))));
  }
  c.append(bloc(t("suivi"), null, h("div", { class: "fiches" },
    fiche("pulse", t("nav_etat"), t("etat_sous"), h("a", { href: "#/etat" }, t("voir_etat"))),
    me.reglages ? fiche("sliders", t("defaut_serveur"), t("defaut_serveur_d"), h("a", { href: me.reglages, target: "_blank", rel: "noopener" }, t("modifier_serveur"))) : null)),
    blocManuels());
};
function localStorageGet(k) { try { return localStorage.getItem(k); } catch (_) { return null; } }
function localStorageSet(k, v) { try { localStorage.setItem(k, v); } catch (_) { /* stockage indisponible : le choix vaut pour cette visite */ } }

/* ───────── démarrage ───────── */
async function demarrer() {
  const p = new URLSearchParams(location.search);
  if (p.get("ui") === "unifie" || p.get("ui") === "classique") { setCookie("pont_ui", p.get("ui")); history.replaceState(null, "", location.pathname + location.hash); }
  lang = localStorageGet("pont_lang") || langueNavigateur();
  if (!TXT[lang]) lang = "en";
  theme(localStorageGet("pont_theme") || "sombre");
  try { me = await api("/api/me"); } catch (e) { $("#app").replaceChildren(h("main", {}, erreur(e))); return; }
  if (!localStorageGet("pont_lang") && me.langue && TXT[me.langue]) lang = me.langue;
  document.documentElement.lang = lang;
  const pref = cookie("pont_ui");
  if (!DEMO && !me.invite && me.classique && (pref === "classique" || (!pref && me.mode === "classique"))) { location.replace(me.classique); return; }
  coque(); addEventListener("hashchange", naviguer); naviguer();
}
demarrer();
})();

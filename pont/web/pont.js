/* Le Pont : interface unifiée d'ArrMada. Sans dépendance, sans étape de construction.
   Tout ce qui vient des applis (titres, noms de torrents…) est posé avec textContent, jamais en HTML.
   window.PONT_DEMO = true : données fictives, pour regarder l'interface sans serveur. */
(() => {
"use strict";
const DEMO = !!window.PONT_DEMO;

/* ───────── textes ───────── */
const TXT = {
fr: {
  nav_accueil: "Accueil", nav_decouvrir: "Découvrir", nav_encours: "En cours", nav_calendrier: "Calendrier", nav_etat: "État des applications", nav_reglages: "Réglages",
  chercher: "Chercher un film ou une série", invite: "Invité", classique_lien: "Ouvrir l'accueil classique",
  bonjour: "Bonjour", bonsoir: "Bonsoir", tout_ok: "Tout est en ordre", pannes: n => `${n} application${n > 1 ? "s ne répondent" : " ne répond"} pas`,
  reprendre: "Reprendre", recents: "Ajouts récents", musique: "Musique récente", prochainement: "Prochainement", demandes: "Mes demandes",
  en_cours_titre: "En cours", en_cours_sous: "Ce qui arrive sur le serveur", via: "via", tout_voir: "Tout voir", ouvrir: n => `Ouvrir ${n}`,
  sans_lien_t: "Aucun compte Jellyfin à ton nom", sans_lien: n => `Demande à l'administrateur de créer le compte « ${n} » dans Jellyfin : tes reprises et les nouveautés apparaîtront ici.`,
  rien_reprendre: "Rien à reprendre pour l'instant.", rien_demande: "Aucune demande pour l'instant.", rien_agenda: "Rien de prévu dans les 14 prochains jours.",
  ne_repond: (n, m) => `${n} ne répond pas (${m}).`,
  decouvrir_sous: "Les tendances du moment, ou cherche un titre.", tous: "Tout", films: "Films", series: "Séries", demander: "Demander", demande_ok: "Demandé", regarder: "Regarder",
  dispo: "Disponible", demande: "Demandé", partiel: "Partiel", voir_plus: "Voir plus", aucun_resultat: "Aucun résultat", aucun_resultat_d: "Essaie une autre orthographe, ou le titre original.",
  invite_note: "Tu n'es pas connecté : tu peux parcourir, mais pas demander. Ouvre le Pont par son adresse habituelle pour te connecter.",
  demander_t: t => `Demander « ${t} »`, demander_film: "Le serveur le cherche, le télécharge et le range. Il apparaît dans Jellyfin dès qu'il est prêt.",
  demander_serie: "Toutes les saisons sont demandées. Elles arrivent au fil des épisodes disponibles.", annuler: "Annuler", demande_envoyee: t => `Demande envoyée : ${t}`,
  compte_non_lie: "Ton compte n'existe pas encore dans Seerr. Ouvre Seerr une fois avec ton identifiant, puis recommence.",
  attente: "En attente d'accord", acceptee: "Acceptée", encours: "En route", refusee: "Refusée",
  reception: "Réception", envoi: "Envoi", client: "Client", filtre_cours: "En cours", filtre_finis: "Terminés", filtre_tous: "Tous",
  rien_telecharge: "Rien ne se télécharge pour l'instant.", rien_telecharge_d: "Dès qu'un film, une série ou un album est demandé, il apparaît ici.",
  e_telechargement: "En route", e_bloque: "Bloqué", e_partage: "Partage", e_pause: "En pause", e_attente: "En file", e_verif: "Vérification", e_erreur: "Erreur", e_fini: "Terminé",
  reste: m => `reste ${m}`, pause: "Mettre en pause", reprise: "Reprendre", supprimer: "Supprimer", supprimer_t: n => `Supprimer « ${n} » ?`,
  supprimer_d: "Le torrent est retiré du client. Radarr, Sonarr ou Lidarr le téléchargeront peut-être à nouveau.", avec_fichiers: "Supprimer aussi les fichiers", fait: "C'est fait",
  agenda_sous: "Les sorties attendues dans les deux semaines à venir", aujourdhui: "Aujourd'hui", demain: "Demain", recu: "Déjà reçu",
  t_film: "Film", t_serie: "Série", t_album: "Album",
  etat_sous: "Chaque application, en direct", ouvrir_origine: "Ouvrir l'interface d'origine", repond: ms => `répond en ${ms} ms`, ne_repond_pas: "ne répond pas", non_sondee: "non surveillée ici",
  r_video: "Films et séries", r_demandes: "Demandes", r_films: "Films", r_series: "Séries", "r_musique-auto": "Musique (suivi des artistes)", r_musique: "Musique",
  r_sites: "Sites de recherche", r_telechargement: "Téléchargement", r_livres: "Livres",
  reglages_sous: "Comment le Pont s'affiche sur cet appareil, et ce qu'il relie.", affichage: "Affichage",
  affichage_d: "L'interface unifiée réunit tout au même endroit. La classique ouvre l'accueil habituel, avec une carte par application. Ce choix ne concerne que cet appareil.",
  interface: "Interface", unifiee: "Unifiée", classique: "Classique", langue: "Langue", theme: "Thème", auto: "Auto", clair: "Clair", sombre: "Sombre",
  defaut_serveur: "Choix par défaut du serveur", defaut_serveur_d: "Appliqué aux appareils qui n'ont pas fait leur propre choix. Il se change dans les réglages du serveur.",
  modifier_serveur: "Ouvrir les réglages du serveur", demo_classique: "Dans la démo, l'accueil classique n'est pas disponible. Sur ton serveur, ce bouton l'ouvre.",
  apps: "Applications reliées", apps_d: "Le Pont se branche sur ces applications sans les remplacer : leurs données et leurs réglages restent chez elles.",
  b_installe: "En place", b_absent: "Non installée", b_script: "Au choix dans les réglages du serveur", b_pont: "Le Pont sait la lire", b_idee: "Pas encore reliée",
  l_pont: "« Le Pont sait la lire » : installe-la toi-même, puis indique-la dans les réglages du serveur.", l_idee: "« Pas encore reliée » : une piste, rien n'est branché.",
  voir_etat: "Voir l'état des applications", erreur_generique: "Le Pont n'a pas pu joindre le serveur.", reessayer: "Réessayer", ok: "OK", fermer: "Fermer",
  admin_seul: "Réservé aux administrateurs.", progression: "Avancement"
},
en: {
  nav_accueil: "Home", nav_decouvrir: "Discover", nav_encours: "In progress", nav_calendrier: "Calendar", nav_etat: "App status", nav_reglages: "Settings",
  chercher: "Search movies and shows", invite: "Guest", classique_lien: "Open the classic home page",
  bonjour: "Good morning", bonsoir: "Good evening", tout_ok: "Everything is running", pannes: n => `${n} app${n > 1 ? "s are" : " is"} not responding`,
  reprendre: "Continue watching", recents: "Recently added", musique: "New music", prochainement: "Coming up", demandes: "My requests",
  en_cours_titre: "In progress", en_cours_sous: "What is arriving on the server", via: "via", tout_voir: "See all", ouvrir: n => `Open ${n}`,
  sans_lien_t: "No Jellyfin account in your name", sans_lien: n => `Ask the administrator to create the account “${n}” in Jellyfin: your resume list and new releases will show up here.`,
  rien_reprendre: "Nothing to resume right now.", rien_demande: "No requests yet.", rien_agenda: "Nothing planned in the next 14 days.",
  ne_repond: (n, m) => `${n} is not responding (${m}).`,
  decouvrir_sous: "What is trending, or search for a title.", tous: "All", films: "Movies", series: "Shows", demander: "Request", demande_ok: "Requested", regarder: "Watch",
  dispo: "Available", demande: "Requested", partiel: "Partial", voir_plus: "Show more", aucun_resultat: "No results", aucun_resultat_d: "Try another spelling, or the original title.",
  invite_note: "You are not signed in: you can browse but not request. Open the Pont from its usual address to sign in.",
  demander_t: t => `Request “${t}”`, demander_film: "The server finds it, downloads it and files it. It shows up in Jellyfin as soon as it is ready.",
  demander_serie: "All seasons are requested. They arrive as episodes become available.", annuler: "Cancel", demande_envoyee: t => `Request sent: ${t}`,
  compte_non_lie: "Your account does not exist in Seerr yet. Open Seerr once with your login, then try again.",
  attente: "Awaiting approval", acceptee: "Approved", encours: "On its way", refusee: "Declined",
  reception: "Download", envoi: "Upload", client: "Client", filtre_cours: "Active", filtre_finis: "Finished", filtre_tous: "All",
  rien_telecharge: "Nothing is downloading right now.", rien_telecharge_d: "As soon as a movie, show or album is requested, it appears here.",
  e_telechargement: "On its way", e_bloque: "Stalled", e_partage: "Sharing", e_pause: "Paused", e_attente: "Queued", e_verif: "Checking", e_erreur: "Error", e_fini: "Finished",
  reste: m => `${m} left`, pause: "Pause", reprise: "Resume", supprimer: "Remove", supprimer_t: n => `Remove “${n}”?`,
  supprimer_d: "The torrent is removed from the client. Radarr, Sonarr or Lidarr may download it again.", avec_fichiers: "Also delete the files", fait: "Done",
  agenda_sous: "Releases expected over the next two weeks", aujourdhui: "Today", demain: "Tomorrow", recu: "Already received",
  t_film: "Movie", t_serie: "Show", t_album: "Album",
  etat_sous: "Every app, live", ouvrir_origine: "Open the original interface", repond: ms => `responds in ${ms} ms`, ne_repond_pas: "not responding", non_sondee: "not monitored here",
  r_video: "Movies and shows", r_demandes: "Requests", r_films: "Movies", r_series: "Shows", "r_musique-auto": "Music (artist tracking)", r_musique: "Music",
  r_sites: "Indexers", r_telechargement: "Downloads", r_livres: "Books",
  reglages_sous: "How the Pont looks on this device, and what it connects to.", affichage: "Display",
  affichage_d: "The unified interface brings everything together. The classic one opens the usual home page, with one card per app. This choice only applies to this device.",
  interface: "Interface", unifiee: "Unified", classique: "Classic", langue: "Language", theme: "Theme", auto: "Auto", clair: "Light", sombre: "Dark",
  defaut_serveur: "Server default", defaut_serveur_d: "Used by devices that have not made their own choice. Change it in the server settings.",
  modifier_serveur: "Open the server settings", demo_classique: "The classic home page is not available in the demo. On your server, this button opens it.",
  apps: "Connected apps", apps_d: "The Pont plugs into these apps without replacing them: their data and settings stay where they are.",
  b_installe: "In place", b_absent: "Not installed", b_script: "Selectable in server settings", b_pont: "The Pont can read it", b_idee: "Not connected yet",
  l_pont: "“The Pont can read it”: install it yourself, then declare it in the server settings.", l_idee: "“Not connected yet”: an idea, nothing is wired.",
  voir_etat: "See app status", erreur_generique: "The Pont could not reach the server.", reessayer: "Try again", ok: "OK", fermer: "Close",
  admin_seul: "Administrators only.", progression: "Progress"
},
de: {
  nav_accueil: "Start", nav_decouvrir: "Entdecken", nav_encours: "Unterwegs", nav_calendrier: "Kalender", nav_etat: "Zustand der Apps", nav_reglages: "Einstellungen",
  chercher: "Film oder Serie suchen", invite: "Gast", classique_lien: "Klassische Startseite öffnen",
  bonjour: "Guten Tag", bonsoir: "Guten Abend", tout_ok: "Alles läuft", pannes: n => `${n} App${n > 1 ? "s antworten" : " antwortet"} nicht`,
  reprendre: "Weiterschauen", recents: "Neu hinzugefügt", musique: "Neue Musik", prochainement: "Demnächst", demandes: "Meine Wünsche",
  en_cours_titre: "Unterwegs", en_cours_sous: "Was gerade auf den Server kommt", via: "über", tout_voir: "Alle anzeigen", ouvrir: n => `${n} öffnen`,
  sans_lien_t: "Kein Jellyfin-Konto auf deinen Namen", sans_lien: n => `Bitte den Administrator, das Konto „${n}“ in Jellyfin anzulegen: Weiterschauen und Neuheiten erscheinen dann hier.`,
  rien_reprendre: "Gerade nichts zum Weiterschauen.", rien_demande: "Noch keine Wünsche.", rien_agenda: "In den nächsten 14 Tagen ist nichts geplant.",
  ne_repond: (n, m) => `${n} antwortet nicht (${m}).`,
  decouvrir_sous: "Was gerade angesagt ist, oder such einen Titel.", tous: "Alle", films: "Filme", series: "Serien", demander: "Anfragen", demande_ok: "Angefragt", regarder: "Ansehen",
  dispo: "Verfügbar", demande: "Angefragt", partiel: "Teilweise", voir_plus: "Mehr anzeigen", aucun_resultat: "Keine Treffer", aucun_resultat_d: "Versuch eine andere Schreibweise oder den Originaltitel.",
  invite_note: "Du bist nicht angemeldet: Du kannst stöbern, aber nichts anfragen. Öffne den Pont über seine übliche Adresse, um dich anzumelden.",
  demander_t: t => `„${t}“ anfragen`, demander_film: "Der Server sucht ihn, lädt ihn herunter und sortiert ihn ein. Er erscheint in Jellyfin, sobald er bereit ist.",
  demander_serie: "Alle Staffeln werden angefragt. Sie kommen nach und nach, wenn die Folgen verfügbar sind.", annuler: "Abbrechen", demande_envoyee: t => `Anfrage gesendet: ${t}`,
  compte_non_lie: "Dein Konto gibt es in Seerr noch nicht. Öffne Seerr einmal mit deinem Benutzernamen und versuch es dann erneut.",
  attente: "Wartet auf Freigabe", acceptee: "Freigegeben", encours: "Unterwegs", refusee: "Abgelehnt",
  reception: "Empfang", envoi: "Senden", client: "Client", filtre_cours: "Aktiv", filtre_finis: "Fertig", filtre_tous: "Alle",
  rien_telecharge: "Gerade wird nichts heruntergeladen.", rien_telecharge_d: "Sobald ein Film, eine Serie oder ein Album angefragt wird, erscheint es hier.",
  e_telechargement: "Unterwegs", e_bloque: "Hängt", e_partage: "Teilen", e_pause: "Pausiert", e_attente: "In der Warteschlange", e_verif: "Prüfung", e_erreur: "Fehler", e_fini: "Fertig",
  reste: m => `noch ${m}`, pause: "Pausieren", reprise: "Fortsetzen", supprimer: "Entfernen", supprimer_t: n => `„${n}“ entfernen?`,
  supprimer_d: "Der Torrent wird aus dem Client entfernt. Radarr, Sonarr oder Lidarr laden ihn vielleicht erneut herunter.", avec_fichiers: "Auch die Dateien löschen", fait: "Erledigt",
  agenda_sous: "Erwartete Veröffentlichungen der nächsten zwei Wochen", aujourdhui: "Heute", demain: "Morgen", recu: "Schon da",
  t_film: "Film", t_serie: "Serie", t_album: "Album",
  etat_sous: "Jede App, live", ouvrir_origine: "Originaloberfläche öffnen", repond: ms => `antwortet in ${ms} ms`, ne_repond_pas: "antwortet nicht", non_sondee: "hier nicht überwacht",
  r_video: "Filme und Serien", r_demandes: "Wünsche", r_films: "Filme", r_series: "Serien", "r_musique-auto": "Musik (Künstler verfolgen)", r_musique: "Musik",
  r_sites: "Suchseiten", r_telechargement: "Download", r_livres: "Bücher",
  reglages_sous: "Wie der Pont auf diesem Gerät aussieht und womit er verbunden ist.", affichage: "Anzeige",
  affichage_d: "Die vereinte Oberfläche bringt alles an einen Ort. Die klassische öffnet die gewohnte Startseite mit einer Karte pro App. Diese Wahl gilt nur für dieses Gerät.",
  interface: "Oberfläche", unifiee: "Vereint", classique: "Klassisch", langue: "Sprache", theme: "Design", auto: "Auto", clair: "Hell", sombre: "Dunkel",
  defaut_serveur: "Standard des Servers", defaut_serveur_d: "Gilt für Geräte, die nichts eigenes gewählt haben. Zu ändern in den Servereinstellungen.",
  modifier_serveur: "Servereinstellungen öffnen", demo_classique: "In der Demo gibt es die klassische Startseite nicht. Auf deinem Server öffnet dieser Knopf sie.",
  apps: "Verbundene Apps", apps_d: "Der Pont dockt an diese Apps an, ohne sie zu ersetzen: Ihre Daten und Einstellungen bleiben bei ihnen.",
  b_installe: "Vorhanden", b_absent: "Nicht installiert", b_script: "In den Servereinstellungen wählbar", b_pont: "Der Pont kann sie lesen", b_idee: "Noch nicht verbunden",
  l_pont: "„Der Pont kann sie lesen“: selbst installieren und dann in den Servereinstellungen angeben.", l_idee: "„Noch nicht verbunden“: eine Idee, nichts ist angeschlossen.",
  voir_etat: "Zustand der Apps ansehen", erreur_generique: "Der Pont konnte den Server nicht erreichen.", reessayer: "Erneut versuchen", ok: "OK", fermer: "Schließen",
  admin_seul: "Nur für Administratoren.", progression: "Fortschritt"
},
es: {
  nav_accueil: "Inicio", nav_decouvrir: "Descubrir", nav_encours: "En curso", nav_calendrier: "Calendario", nav_etat: "Estado de las aplicaciones", nav_reglages: "Ajustes",
  chercher: "Buscar una película o una serie", invite: "Invitado", classique_lien: "Abrir el inicio clásico",
  bonjour: "Buenos días", bonsoir: "Buenas noches", tout_ok: "Todo en orden", pannes: n => `${n} aplicaci${n > 1 ? "ones no responden" : "ón no responde"}`,
  reprendre: "Seguir viendo", recents: "Añadidos recientemente", musique: "Música reciente", prochainement: "Próximamente", demandes: "Mis peticiones",
  en_cours_titre: "En curso", en_cours_sous: "Lo que está llegando al servidor", via: "vía", tout_voir: "Ver todo", ouvrir: n => `Abrir ${n}`,
  sans_lien_t: "No hay ninguna cuenta de Jellyfin a tu nombre", sans_lien: n => `Pide al administrador que cree la cuenta «${n}» en Jellyfin: lo que estés viendo y las novedades aparecerán aquí.`,
  rien_reprendre: "Nada que retomar por ahora.", rien_demande: "Aún no hay peticiones.", rien_agenda: "Nada previsto en los próximos 14 días.",
  ne_repond: (n, m) => `${n} no responde (${m}).`,
  decouvrir_sous: "Lo que está de moda, o busca un título.", tous: "Todo", films: "Películas", series: "Series", demander: "Pedir", demande_ok: "Pedido", regarder: "Ver",
  dispo: "Disponible", demande: "Pedido", partiel: "Parcial", voir_plus: "Ver más", aucun_resultat: "Sin resultados", aucun_resultat_d: "Prueba con otra ortografía, o con el título original.",
  invite_note: "No has iniciado sesión: puedes explorar, pero no pedir. Abre el Pont desde su dirección habitual para iniciar sesión.",
  demander_t: t => `Pedir «${t}»`, demander_film: "El servidor la busca, la descarga y la ordena. Aparece en Jellyfin en cuanto está lista.",
  demander_serie: "Se piden todas las temporadas. Llegan a medida que los episodios están disponibles.", annuler: "Cancelar", demande_envoyee: t => `Petición enviada: ${t}`,
  compte_non_lie: "Tu cuenta aún no existe en Seerr. Abre Seerr una vez con tu usuario y vuelve a intentarlo.",
  attente: "Esperando aprobación", acceptee: "Aprobada", encours: "En camino", refusee: "Rechazada",
  reception: "Bajada", envoi: "Subida", client: "Cliente", filtre_cours: "Activas", filtre_finis: "Terminadas", filtre_tous: "Todas",
  rien_telecharge: "No se está descargando nada ahora mismo.", rien_telecharge_d: "En cuanto se pide una película, una serie o un álbum, aparece aquí.",
  e_telechargement: "En camino", e_bloque: "Atascado", e_partage: "Compartiendo", e_pause: "En pausa", e_attente: "En cola", e_verif: "Comprobando", e_erreur: "Error", e_fini: "Terminado",
  reste: m => `faltan ${m}`, pause: "Pausar", reprise: "Reanudar", supprimer: "Quitar", supprimer_t: n => `¿Quitar «${n}»?`,
  supprimer_d: "El torrent se quita del cliente. Radarr, Sonarr o Lidarr quizá lo vuelvan a descargar.", avec_fichiers: "Borrar también los archivos", fait: "Hecho",
  agenda_sous: "Estrenos previstos en las próximas dos semanas", aujourdhui: "Hoy", demain: "Mañana", recu: "Ya recibido",
  t_film: "Película", t_serie: "Serie", t_album: "Álbum",
  etat_sous: "Cada aplicación, en directo", ouvrir_origine: "Abrir la interfaz original", repond: ms => `responde en ${ms} ms`, ne_repond_pas: "no responde", non_sondee: "no vigilada aquí",
  r_video: "Películas y series", r_demandes: "Peticiones", r_films: "Películas", r_series: "Series", "r_musique-auto": "Música (seguimiento de artistas)", r_musique: "Música",
  r_sites: "Sitios de búsqueda", r_telechargement: "Descargas", r_livres: "Libros",
  reglages_sous: "Cómo se ve el Pont en este dispositivo y con qué se conecta.", affichage: "Visualización",
  affichage_d: "La interfaz unificada lo reúne todo en un solo lugar. La clásica abre el inicio de siempre, con una tarjeta por aplicación. Esta elección solo vale para este dispositivo.",
  interface: "Interfaz", unifiee: "Unificada", classique: "Clásica", langue: "Idioma", theme: "Tema", auto: "Auto", clair: "Claro", sombre: "Oscuro",
  defaut_serveur: "Opción por defecto del servidor", defaut_serveur_d: "Se aplica a los dispositivos que no han elegido. Se cambia en los ajustes del servidor.",
  modifier_serveur: "Abrir los ajustes del servidor", demo_classique: "En la demo, el inicio clásico no está disponible. En tu servidor, este botón lo abre.",
  apps: "Aplicaciones conectadas", apps_d: "El Pont se conecta a estas aplicaciones sin sustituirlas: sus datos y ajustes se quedan en ellas.",
  b_installe: "Instalada", b_absent: "No instalada", b_script: "A elegir en los ajustes del servidor", b_pont: "El Pont sabe leerla", b_idee: "Aún no conectada",
  l_pont: "«El Pont sabe leerla»: instálala tú mismo y luego indícala en los ajustes del servidor.", l_idee: "«Aún no conectada»: una idea, no hay nada conectado.",
  voir_etat: "Ver el estado de las aplicaciones", erreur_generique: "El Pont no ha podido contactar con el servidor.", reessayer: "Reintentar", ok: "OK", fermer: "Cerrar",
  admin_seul: "Solo para administradores.", progression: "Progreso"
},
it: {
  nav_accueil: "Home", nav_decouvrir: "Scopri", nav_encours: "In corso", nav_calendrier: "Calendario", nav_etat: "Stato delle app", nav_reglages: "Impostazioni",
  chercher: "Cerca un film o una serie", invite: "Ospite", classique_lien: "Apri la home classica",
  bonjour: "Buongiorno", bonsoir: "Buonasera", tout_ok: "Tutto in ordine", pannes: n => `${n} app non ${n > 1 ? "rispondono" : "risponde"}`,
  reprendre: "Continua a guardare", recents: "Aggiunti di recente", musique: "Musica recente", prochainement: "Prossimamente", demandes: "Le mie richieste",
  en_cours_titre: "In corso", en_cours_sous: "Quello che sta arrivando sul server", via: "tramite", tout_voir: "Vedi tutto", ouvrir: n => `Apri ${n}`,
  sans_lien_t: "Nessun account Jellyfin a tuo nome", sans_lien: n => `Chiedi all'amministratore di creare l'account «${n}» in Jellyfin: quello che stai guardando e le novità compariranno qui.`,
  rien_reprendre: "Niente da riprendere per ora.", rien_demande: "Ancora nessuna richiesta.", rien_agenda: "Niente in programma nei prossimi 14 giorni.",
  ne_repond: (n, m) => `${n} non risponde (${m}).`,
  decouvrir_sous: "Le tendenze del momento, oppure cerca un titolo.", tous: "Tutto", films: "Film", series: "Serie", demander: "Richiedi", demande_ok: "Richiesto", regarder: "Guarda",
  dispo: "Disponibile", demande: "Richiesto", partiel: "Parziale", voir_plus: "Mostra altro", aucun_resultat: "Nessun risultato", aucun_resultat_d: "Prova un'altra grafia, o il titolo originale.",
  invite_note: "Non hai effettuato l'accesso: puoi sfogliare, ma non richiedere. Apri il Pont dal suo indirizzo abituale per accedere.",
  demander_t: t => `Richiedi «${t}»`, demander_film: "Il server lo cerca, lo scarica e lo sistema. Compare in Jellyfin appena è pronto.",
  demander_serie: "Vengono richieste tutte le stagioni. Arrivano man mano che gli episodi sono disponibili.", annuler: "Annulla", demande_envoyee: t => `Richiesta inviata: ${t}`,
  compte_non_lie: "Il tuo account non esiste ancora in Seerr. Apri Seerr una volta con il tuo nome utente, poi riprova.",
  attente: "In attesa di approvazione", acceptee: "Approvata", encours: "In arrivo", refusee: "Rifiutata",
  reception: "Download", envoi: "Upload", client: "Client", filtre_cours: "Attivi", filtre_finis: "Terminati", filtre_tous: "Tutti",
  rien_telecharge: "Al momento non si sta scaricando niente.", rien_telecharge_d: "Appena si richiede un film, una serie o un album, compare qui.",
  e_telechargement: "In arrivo", e_bloque: "Bloccato", e_partage: "Condivisione", e_pause: "In pausa", e_attente: "In coda", e_verif: "Verifica", e_erreur: "Errore", e_fini: "Terminato",
  reste: m => `mancano ${m}`, pause: "Metti in pausa", reprise: "Riprendi", supprimer: "Rimuovi", supprimer_t: n => `Rimuovere «${n}»?`,
  supprimer_d: "Il torrent viene rimosso dal client. Radarr, Sonarr o Lidarr potrebbero scaricarlo di nuovo.", avec_fichiers: "Elimina anche i file", fait: "Fatto",
  agenda_sous: "Le uscite attese nelle prossime due settimane", aujourdhui: "Oggi", demain: "Domani", recu: "Già arrivato",
  t_film: "Film", t_serie: "Serie", t_album: "Album",
  etat_sous: "Ogni app, in diretta", ouvrir_origine: "Apri l'interfaccia originale", repond: ms => `risponde in ${ms} ms`, ne_repond_pas: "non risponde", non_sondee: "non monitorata qui",
  r_video: "Film e serie", r_demandes: "Richieste", r_films: "Film", r_series: "Serie", "r_musique-auto": "Musica (artisti seguiti)", r_musique: "Musica",
  r_sites: "Siti di ricerca", r_telechargement: "Download", r_livres: "Libri",
  reglages_sous: "Come appare il Pont su questo dispositivo, e a cosa è collegato.", affichage: "Aspetto",
  affichage_d: "L'interfaccia unificata riunisce tutto in un solo posto. Quella classica apre la home di sempre, con una scheda per app. La scelta vale solo per questo dispositivo.",
  interface: "Interfaccia", unifiee: "Unificata", classique: "Classica", langue: "Lingua", theme: "Tema", auto: "Auto", clair: "Chiaro", sombre: "Scuro",
  defaut_serveur: "Scelta predefinita del server", defaut_serveur_d: "Vale per i dispositivi che non hanno fatto una scelta propria. Si cambia nelle impostazioni del server.",
  modifier_serveur: "Apri le impostazioni del server", demo_classique: "Nella demo la home classica non è disponibile. Sul tuo server, questo pulsante la apre.",
  apps: "App collegate", apps_d: "Il Pont si collega a queste app senza sostituirle: i loro dati e le loro impostazioni restano dove sono.",
  b_installe: "Presente", b_absent: "Non installata", b_script: "Selezionabile nelle impostazioni del server", b_pont: "Il Pont sa leggerla", b_idee: "Non ancora collegata",
  l_pont: "«Il Pont sa leggerla»: installala tu, poi indicala nelle impostazioni del server.", l_idee: "«Non ancora collegata»: un'idea, niente è collegato.",
  voir_etat: "Vedi lo stato delle app", erreur_generique: "Il Pont non è riuscito a raggiungere il server.", reessayer: "Riprova", ok: "OK", fermer: "Chiudi",
  admin_seul: "Solo per gli amministratori.", progression: "Avanzamento"
},
"pt-BR": {
  nav_accueil: "Início", nav_decouvrir: "Descobrir", nav_encours: "Em andamento", nav_calendrier: "Calendário", nav_etat: "Estado dos aplicativos", nav_reglages: "Ajustes",
  chercher: "Buscar um filme ou uma série", invite: "Convidado", classique_lien: "Abrir o início clássico",
  bonjour: "Bom dia", bonsoir: "Boa noite", tout_ok: "Tudo em ordem", pannes: n => `${n} aplicativo${n > 1 ? "s não respondem" : " não responde"}`,
  reprendre: "Continuar assistindo", recents: "Adicionados recentemente", musique: "Música recente", prochainement: "Em breve", demandes: "Meus pedidos",
  en_cours_titre: "Em andamento", en_cours_sous: "O que está chegando ao servidor", via: "via", tout_voir: "Ver tudo", ouvrir: n => `Abrir ${n}`,
  sans_lien_t: "Nenhuma conta do Jellyfin no seu nome", sans_lien: n => `Peça ao administrador para criar a conta “${n}” no Jellyfin: o que você está assistindo e as novidades vão aparecer aqui.`,
  rien_reprendre: "Nada para retomar por enquanto.", rien_demande: "Nenhum pedido ainda.", rien_agenda: "Nada previsto nos próximos 14 dias.",
  ne_repond: (n, m) => `${n} não responde (${m}).`,
  decouvrir_sous: "O que está em alta, ou busque um título.", tous: "Tudo", films: "Filmes", series: "Séries", demander: "Pedir", demande_ok: "Pedido", regarder: "Assistir",
  dispo: "Disponível", demande: "Pedido", partiel: "Parcial", voir_plus: "Ver mais", aucun_resultat: "Nenhum resultado", aucun_resultat_d: "Tente outra grafia, ou o título original.",
  invite_note: "Você não entrou: pode navegar, mas não pedir. Abra o Pont pelo endereço de sempre para entrar.",
  demander_t: t => `Pedir “${t}”`, demander_film: "O servidor procura, baixa e organiza. Ele aparece no Jellyfin assim que estiver pronto.",
  demander_serie: "Todas as temporadas são pedidas. Elas chegam conforme os episódios ficam disponíveis.", annuler: "Cancelar", demande_envoyee: t => `Pedido enviado: ${t}`,
  compte_non_lie: "Sua conta ainda não existe no Seerr. Abra o Seerr uma vez com o seu usuário e tente de novo.",
  attente: "Aguardando aprovação", acceptee: "Aprovado", encours: "A caminho", refusee: "Recusado",
  reception: "Download", envoi: "Upload", client: "Cliente", filtre_cours: "Ativos", filtre_finis: "Concluídos", filtre_tous: "Todos",
  rien_telecharge: "Nada está sendo baixado agora.", rien_telecharge_d: "Assim que um filme, uma série ou um álbum é pedido, ele aparece aqui.",
  e_telechargement: "A caminho", e_bloque: "Travado", e_partage: "Compartilhando", e_pause: "Pausado", e_attente: "Na fila", e_verif: "Verificando", e_erreur: "Erro", e_fini: "Concluído",
  reste: m => `faltam ${m}`, pause: "Pausar", reprise: "Retomar", supprimer: "Remover", supprimer_t: n => `Remover “${n}”?`,
  supprimer_d: "O torrent é removido do cliente. Radarr, Sonarr ou Lidarr podem baixá-lo de novo.", avec_fichiers: "Apagar também os arquivos", fait: "Feito",
  agenda_sous: "Lançamentos previstos nas próximas duas semanas", aujourdhui: "Hoje", demain: "Amanhã", recu: "Já recebido",
  t_film: "Filme", t_serie: "Série", t_album: "Álbum",
  etat_sous: "Cada aplicativo, ao vivo", ouvrir_origine: "Abrir a interface original", repond: ms => `responde em ${ms} ms`, ne_repond_pas: "não responde", non_sondee: "não monitorado aqui",
  r_video: "Filmes e séries", r_demandes: "Pedidos", r_films: "Filmes", r_series: "Séries", "r_musique-auto": "Música (artistas seguidos)", r_musique: "Música",
  r_sites: "Sites de busca", r_telechargement: "Downloads", r_livres: "Livros",
  reglages_sous: "Como o Pont aparece neste aparelho, e ao que ele se conecta.", affichage: "Exibição",
  affichage_d: "A interface unificada reúne tudo num só lugar. A clássica abre o início de sempre, com um cartão por aplicativo. Essa escolha vale só para este aparelho.",
  interface: "Interface", unifiee: "Unificada", classique: "Clássica", langue: "Idioma", theme: "Tema", auto: "Auto", clair: "Claro", sombre: "Escuro",
  defaut_serveur: "Padrão do servidor", defaut_serveur_d: "Vale para os aparelhos que não fizeram a própria escolha. Muda-se nos ajustes do servidor.",
  modifier_serveur: "Abrir os ajustes do servidor", demo_classique: "Na demonstração, o início clássico não está disponível. No seu servidor, este botão o abre.",
  apps: "Aplicativos conectados", apps_d: "O Pont se conecta a esses aplicativos sem substituí-los: os dados e ajustes deles ficam onde estão.",
  b_installe: "Instalado", b_absent: "Não instalado", b_script: "À escolha nos ajustes do servidor", b_pont: "O Pont sabe lê-lo", b_idee: "Ainda não conectado",
  l_pont: "“O Pont sabe lê-lo”: instale você mesmo e depois indique-o nos ajustes do servidor.", l_idee: "“Ainda não conectado”: uma ideia, nada está ligado.",
  voir_etat: "Ver o estado dos aplicativos", erreur_generique: "O Pont não conseguiu falar com o servidor.", reessayer: "Tentar de novo", ok: "OK", fermer: "Fechar",
  admin_seul: "Só para administradores.", progression: "Progresso"
}
};
/* Langues proposées : celles des préréglages d'ArrMada (LANGUE). Un texte absent retombe sur l'anglais, puis le français. */
const LANGUES = [["fr", "FR", "Français"], ["en", "EN", "English"], ["de", "DE", "Deutsch"], ["es", "ES", "Español"], ["it", "IT", "Italiano"], ["pt-BR", "PT", "Português (Brasil)"]];
const langueNavigateur = () => { const n = (navigator.language || "fr").toLowerCase(); return n.startsWith("pt") ? "pt-BR" : (LANGUES.find(([k]) => n.startsWith(k)) || ["en"])[0]; };
const loc = o => o ? (o[lang] ?? (lang === "fr" ? undefined : o.en) ?? o.fr) : "";
let lang = "fr";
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
const ROUTES = [["accueil", "home", "nav_accueil"], ["decouvrir", "compass", "nav_decouvrir"], ["encours", "ship", "nav_encours"], ["calendrier", "calendar", "nav_calendrier"], ["reglages", "sliders", "nav_reglages"]];
const ROUTE_RAIL_PLUS = ["etat", "pulse", "nav_etat"];

function theme(v) {
  const r = document.documentElement;
  if (v === "clair") r.dataset.theme = "light"; else if (v === "sombre") r.dataset.theme = "dark"; else delete r.dataset.theme;
}
function lien(route, ic, cle, rail) {
  return h("a", { class: "nav" + (rail === "plus" ? " seulement-rail" : ""), href: "#/" + route, "data-route": route }, ico(ic), h("span", {}, t(cle)));
}
function coque() {
  const rail = h("nav", { class: "rail", "aria-label": "Navigation" },
    h("a", { class: "marque", href: "#/accueil" }, mark(), h("div", {}, h("b", {}, "Le Pont"), h("small", {}, me.navire || "ArrMada"))),
    ROUTES.slice(0, 4).map(r => lien(...r)), lien(...ROUTE_RAIL_PLUS, "plus"), lien(...ROUTES[4]),
    h("div", { class: "pied" }, me.classique || DEMO ? h("a", { href: "#/reglages", onclick: e => { e.preventDefault(); allerClassique(); } }, t("classique_lien")) : null));
  const nom = me.affiche || me.nom || t("invite");
  const haut = h("header", { class: "haut" },
    h("form", { class: "recherche", role: "search", onsubmit: e => { e.preventDefault(); const q = $("#q").value.trim(); location.hash = "#/decouvrir" + (q ? "?q=" + encodeURIComponent(q) : ""); } },
      ico("search"), h("label", { class: "cache-visuel", for: "q" }, t("chercher")), h("input", { id: "q", type: "search", placeholder: t("chercher"), autocomplete: "off", enterkeyhint: "search" })),
    h("div", { class: "profil" }, h("span", { class: "nom-profil" }, nom), h("span", { class: "pastille", "aria-hidden": "true" }, nom.slice(0, 1).toUpperCase())));
  const bas = h("nav", { class: "bas", "aria-label": "Navigation" }, ROUTES.map(r => lien(...r)));
  $("#app").replaceChildren(h("div", { class: "cadre" }, rail, h("main", {}, haut, h("div", { id: "vue" })), bas));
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
  const { route, q } = parseHash();
  const vue = VUES[route] || VUES.accueil;
  marquerNav(VUES[route] ? route : "accueil");
  document.title = "Le Pont" + (route !== "accueil" && VUES[route] ? " : " + t(({ decouvrir: "nav_decouvrir", encours: "nav_encours", calendrier: "nav_calendrier", etat: "nav_etat", reglages: "nav_reglages" })[route]) : "");
  const conteneur = $("#vue"); conteneur.replaceChildren(); window.scrollTo(0, 0);
  if (q && $("#q")) $("#q").value = q;
  vueActive = route;
  try { await vue(conteneur, q); } catch (e) { conteneur.replaceChildren(erreur(e)); }
}
function erreur(e) {
  return h("div", { class: "alerte" }, h("b", {}, t("erreur_generique")), h("div", {}, String(e.message || e)), h("p", {}, h("button", { class: "btn petit discret", onclick: naviguer }, t("reessayer"))));
}
const ouvrirAppli = (nom, url) => url ? h("a", { href: url }, t("ouvrir", nom)) : null;
const bloc = (titre, droite, ...contenu) => h("section", { class: "bloc" }, h("div", { class: "entete" }, h("h2", {}, titre), droite || null), contenu);
const panne = (nom, s) => h("div", { class: "alerte" }, t("ne_repond", nom, s.erreur));

/* ───────── feuille (demande, confirmation) ───────── */
function feuille(contenu, onFermer) {
  const fermer = () => { v.remove(); document.removeEventListener("keydown", cle); if (onFermer) onFermer(); };
  const cle = e => { if (e.key === "Escape") fermer(); };
  const v = h("div", { class: "voile", onclick: e => { if (e.target === v) fermer(); } }, h("div", { class: "feuille", role: "dialog", "aria-modal": "true" }, contenu(fermer)));
  document.addEventListener("keydown", cle); document.body.append(v);
  const premier = v.querySelector("button, input, a"); if (premier) premier.focus();
  return fermer;
}

/* ───────── vues ───────── */
const VUES = {};

VUES.accueil = async c => {
  const heure = new Date().getHours();
  const nom = me.affiche || me.nom;
  const titre = h("h1", {}, (heure < 18 ? t("bonjour") : t("bonsoir")) + (nom ? ", " + nom : ""));
  const etat = h("p", { class: "sous-titre" }, h("span", { class: "point" }), h("span", {}, "…"));
  c.append(titre, etat);
  const zone = h("div", {}, bloc(t("reprendre"), null, squelettes(6)), bloc(t("recents"), null, squelettes(8)));
  c.append(zone);
  const [home, sante] = await Promise.all([api("/api/home"), api("/api/health").catch(() => [])]);
  const ko = sante.filter(s => s.ok === false);
  etat.replaceChildren(h("span", { class: "point " + (ko.length ? "ko" : "ok") }), ko.length ? h("a", { href: "#/etat" }, t("pannes", ko.length)) : h("span", {}, t("tout_ok")));
  const L = me.liens || {};
  const parts = [];
  const jf = home.jellyfin, tel = home.telechargements;
  const enCours = tel && !tel.erreur && tel.actifs ? blocEnCours(tel) : null;
  if (jf) {
    if (jf.erreur) parts.push(bloc("Jellyfin", null, panne("Jellyfin", jf)), enCours);
    else if (!jf.lie) parts.push(bloc("Jellyfin", null, h("div", { class: "vide" }, h("b", {}, t("sans_lien_t")), t("sans_lien", me.nom || "?"))), enCours);
    else parts.push(
      bloc(t("reprendre"), ouvrirAppli("Jellyfin", L.jellyfin), jf.reprise.length ? h("div", { class: "rang" }, jf.reprise.map(i => carte(i))) : h("div", { class: "vide" }, t("rien_reprendre"))),
      enCours,
      bloc(t("recents"), null, h("div", { class: "rang" }, jf.recents.map(i => carte(i)))));
  } else parts.push(enCours);
  const mu = home.musique;
  if (mu) parts.push(bloc(t("musique"), ouvrirAppli("Navidrome", L.navidrome), mu.erreur ? panne("Navidrome", mu) : h("div", { class: "rang carre" }, mu.map(a => carte({ ...a, type: "album" }, { carre: true })))));
  const colonnes = [];
  if (home.calendrier) colonnes.push(bloc(t("prochainement"), h("a", { href: "#/calendrier" }, t("tout_voir")), home.calendrier.erreur ? panne("Radarr, Sonarr", home.calendrier) : listeAgenda(home.calendrier.slice(0, 5), true)));
  if (home.demandes) colonnes.push(bloc(t("demandes"), ouvrirAppli("Seerr", L.seerr), home.demandes.erreur ? panne("Seerr", home.demandes) : listeDemandes(home.demandes.slice(0, 5))));
  if (colonnes.length) parts.push(h("div", { class: "deux" }, colonnes));
  zone.replaceChildren(...parts.filter(Boolean));
};

function blocEnCours(tel) {
  return bloc(t("en_cours_titre"), h("a", { href: "#/encours" }, t("tout_voir")), h("div", { class: "routes" }, tel.elements.map(e => ligneRoute(e).el)));
}
function listeDemandes(l) {
  if (!l.length) return h("div", { class: "vide" }, t("rien_demande"));
  return h("ul", { class: "liste" }, l.map(d => h("li", {},
    h("div", { class: "mini" }, h("div", { class: "art", style: `background:linear-gradient(160deg,${palette(d.titre)[0]},${palette(d.titre)[1]})` }, d.titre.slice(0, 18)), d.image ? h("img", { src: d.image, alt: "" }) : null),
    h("div", {}, h("div", { class: "t" }, d.titre), h("div", { class: "s" }, [d.par && me.admin ? d.par : null, d.date].filter(Boolean).join(", "))),
    h("span", { class: "puce " + ({ dispo: "ok", encours: "lanterne", refusee: "ko" })[d.etat] }, t(d.etat === "dispo" ? "dispo" : d.etat)))));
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
      catch (e) { ok.disabled = false; toast(e.code === "compte-non-lie" ? t("compte_non_lie") : e.message, true); }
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
    chip.textContent = t(etat); chip.className = "puce" + (fin ? " ok" : x.etat === "bloque" ? " lanterne" : x.etat === "erreur" ? " ko" : "");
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
  catch (e) { toast(e.code === "réservé-aux-administrateurs" ? t("admin_seul") : e.message, true); }
}
function confirmerSuppression(x) {
  feuille(fermer => {
    const f = h("input", { type: "checkbox", id: "fich" });
    return [h("h2", {}, t("supprimer_t", x.titre || x.nom)), h("p", { style: "margin:0;color:var(--encre-2)" }, t("supprimer_d")),
      h("label", { style: "display:flex;gap:10px;align-items:center" }, f, t("avec_fichiers")),
      h("div", { class: "actions" }, h("button", { class: "btn discret", onclick: fermer }, t("annuler")),
        h("button", { class: "btn", onclick: async () => { try { await api("/api/downloads/supprimer", { id: x.id, fichiers: f.checked }); toast(t("fait")); fermer(); VUES._rafraichir && VUES._rafraichir(); } catch (e) { toast(e.message, true); } } }, t("supprimer")))];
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
    sousTitre.textContent = `${t("en_cours_sous")}, ${t("via")} ${r.client}`;
    afficher();
  };
  VUES._rafraichir = charger;
  await charger();
  minuteurs.push(setInterval(() => charger().catch(() => {}), 5000));
};

/* — Calendrier — */
VUES.calendrier = async c => {
  c.append(h("h1", {}, t("nav_calendrier")), h("p", { class: "sous-titre" }, t("agenda_sous")));
  const r = await api("/api/calendar");
  c.append(r.erreur ? panne("Radarr, Sonarr", r) : listeAgenda(r, true));
};

/* — État des applications — */
VUES.etat = async c => {
  c.append(h("h1", {}, t("nav_etat")), h("p", { class: "sous-titre" }, t("etat_sous")));
  const r = await api("/api/health");
  c.append(h("div", { class: "services" }, r.map(s => h("div", { class: "service" },
    h("div", { class: "l1" }, h("span", { class: "point " + (s.ok === true ? "ok" : s.ok === false ? "ko" : "") }), s.nom, s.ok ? h("span", { class: "ms" }, t("repond", s.ms)) : null),
    h("div", { class: "role" }, (s.role ? t("r_" + s.role) : "") + (s.ok === false ? `, ${t("ne_repond_pas")} (${s.motif})` : s.ok === null ? `, ${t("non_sondee")}` : "")),
    s.ouvrir ? h("a", { href: s.ouvrir, style: "font-size:14px" }, t("ouvrir_origine")) : null))));
};

/* — Réglages du Pont — */
VUES.reglages = async c => {
  const pref = cookie("pont_ui") || "";
  const interfaceActuelle = pref === "classique" ? "classique" : "unifiee";
  const segs = (valeurs, actuel, quand) => { const g = h("div", { class: "segments", role: "radiogroup" }, valeurs.map(([k, l]) => h("button", { type: "button", role: "radio", title: (LANGUES.find(x => x[0] === k) || [])[2] || null, "aria-checked": String(k === actuel), onclick: e => { g.querySelectorAll("button").forEach(b => b.setAttribute("aria-checked", String(b === e.currentTarget))); quand(k); } }, l))); return g; };
  const themeActuel = localStorageGet("pont_theme") || "auto";
  const ligne = (q, d, ctrl) => h("div", { class: "ligne-reglage" }, h("div", { class: "q" }, h("b", {}, q), d ? h("span", {}, d) : null), ctrl);
  c.append(h("h1", {}, t("nav_reglages")), h("p", { class: "sous-titre" }, t("reglages_sous")),
    h("div", { class: "panneau" }, h("h2", {}, t("affichage")), h("p", {}, t("affichage_d")),
      ligne(t("interface"), null, segs([["unifiee", t("unifiee")], ["classique", t("classique")]], interfaceActuelle, k => { if (k === "classique") allerClassique(); else { setCookie("pont_ui", "unifie"); toast(t("fait")); } })),
      ligne(t("langue"), null, segs(LANGUES.map(([k, court]) => [k, court]), lang, k => { lang = k; localStorageSet("pont_lang", k); document.documentElement.lang = k; coque(); naviguer(); })),
      ligne(t("theme"), null, segs([["auto", t("auto")], ["clair", t("clair")], ["sombre", t("sombre")]], themeActuel, k => { localStorageSet("pont_theme", k); theme(k); })),
      me.admin ? ligne(t("defaut_serveur"), t("defaut_serveur_d"), h("div", { style: "display:flex;gap:12px;align-items:center" }, h("span", { class: "puce" }, me.mode === "classique" ? t("classique") : t("unifiee")), me.reglages ? h("a", { class: "btn petit discret", href: me.reglages }, ico("external"), t("modifier_serveur")) : null)) : null),
    h("div", { class: "panneau", id: "apps" }, h("h2", {}, t("apps")), h("p", {}, t("apps_d")), h("div", { class: "squelette", style: "height:120px" })),
    h("p", {}, h("a", { href: "#/etat" }, t("voir_etat"))));
  const cat = await api("/api/catalog");
  const panneau = $("#apps");
  panneau.replaceChildren(h("h2", {}, t("apps")), h("p", {}, t("apps_d")),
    ...cat.map(k => h("div", { class: "cat" }, h("h3", {}, loc(k.titre)), k.choix.map(x => h("div", { class: "choix" + (x.actif ? " actif" : "") },
      h("div", { class: "n" }, x.nom, x.tag ? h("span", { class: "puce lanterne" }, loc(x.tag)) : null),
      h("div", { class: "d" }, loc(x.desc)),
      h("span", { class: "puce badge " + (x.niveau === "installe" ? "ok" : "") }, t("b_" + x.niveau)))))),
    h("div", { class: "legende" }, h("span", {}, t("l_pont")), h("span", {}, t("l_idee"))));
};
function localStorageGet(k) { try { return localStorage.getItem(k); } catch (_) { return null; } }
function localStorageSet(k, v) { try { localStorage.setItem(k, v); } catch (_) { /* stockage indisponible : le choix vaut pour cette visite */ } }

/* ───────── démarrage ───────── */
async function demarrer() {
  const p = new URLSearchParams(location.search);
  if (p.get("ui") === "unifie" || p.get("ui") === "classique") { setCookie("pont_ui", p.get("ui")); history.replaceState(null, "", location.pathname + location.hash); }
  lang = localStorageGet("pont_lang") || langueNavigateur();
  if (!TXT[lang]) lang = "en";
  theme(localStorageGet("pont_theme") || "auto");
  try { me = await api("/api/me"); } catch (e) { $("#app").replaceChildren(h("main", {}, erreur(e))); return; }
  if (!localStorageGet("pont_lang") && me.langue && TXT[me.langue]) lang = me.langue;
  document.documentElement.lang = lang;
  const pref = cookie("pont_ui");
  if (!DEMO && me.classique && (pref === "classique" || (!pref && me.mode === "classique"))) { location.replace(me.classique); return; }
  coque(); addEventListener("hashchange", naviguer); naviguer();
}
demarrer();
})();

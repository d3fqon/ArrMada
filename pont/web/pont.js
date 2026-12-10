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
}};
let lang = "fr";
const t = (k, ...a) => { const v = (TXT[lang] || TXT.fr)[k] ?? TXT.fr[k] ?? k; return typeof v === "function" ? v(...a) : v; };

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
  const segs = (valeurs, actuel, quand) => { const g = h("div", { class: "segments", role: "radiogroup" }, valeurs.map(([k, l]) => h("button", { type: "button", role: "radio", "aria-checked": String(k === actuel), onclick: e => { g.querySelectorAll("button").forEach(b => b.setAttribute("aria-checked", String(b === e.currentTarget))); quand(k); } }, l))); return g; };
  const themeActuel = localStorageGet("pont_theme") || "auto";
  const ligne = (q, d, ctrl) => h("div", { class: "ligne-reglage" }, h("div", { class: "q" }, h("b", {}, q), d ? h("span", {}, d) : null), ctrl);
  c.append(h("h1", {}, t("nav_reglages")), h("p", { class: "sous-titre" }, t("reglages_sous")),
    h("div", { class: "panneau" }, h("h2", {}, t("affichage")), h("p", {}, t("affichage_d")),
      ligne(t("interface"), null, segs([["unifiee", t("unifiee")], ["classique", t("classique")]], interfaceActuelle, k => { if (k === "classique") allerClassique(); else { setCookie("pont_ui", "unifie"); toast(t("fait")); } })),
      ligne(t("langue"), null, segs([["fr", "Français"], ["en", "English"]], lang, k => { lang = k; localStorageSet("pont_lang", k); document.documentElement.lang = k; coque(); naviguer(); })),
      ligne(t("theme"), null, segs([["auto", t("auto")], ["clair", t("clair")], ["sombre", t("sombre")]], themeActuel, k => { localStorageSet("pont_theme", k); theme(k); })),
      me.admin ? ligne(t("defaut_serveur"), t("defaut_serveur_d"), h("div", { style: "display:flex;gap:12px;align-items:center" }, h("span", { class: "puce" }, me.mode === "classique" ? t("classique") : t("unifiee")), me.reglages ? h("a", { class: "btn petit discret", href: me.reglages }, ico("external"), t("modifier_serveur")) : null)) : null),
    h("div", { class: "panneau", id: "apps" }, h("h2", {}, t("apps")), h("p", {}, t("apps_d")), h("div", { class: "squelette", style: "height:120px" })),
    h("p", {}, h("a", { href: "#/etat" }, t("voir_etat"))));
  const cat = await api("/api/catalog");
  const panneau = $("#apps");
  panneau.replaceChildren(h("h2", {}, t("apps")), h("p", {}, t("apps_d")),
    ...cat.map(k => h("div", { class: "cat" }, h("h3", {}, k.titre[lang] || k.titre.fr), k.choix.map(x => h("div", { class: "choix" + (x.actif ? " actif" : "") },
      h("div", { class: "n" }, x.nom, x.tag ? h("span", { class: "puce lanterne" }, x.tag[lang] || x.tag.fr) : null),
      h("div", { class: "d" }, x.desc[lang] || x.desc.fr),
      h("span", { class: "puce badge " + (x.niveau === "installe" ? "ok" : "") }, t("b_" + x.niveau)))))),
    h("div", { class: "legende" }, h("span", {}, t("l_pont")), h("span", {}, t("l_idee"))));
};
function localStorageGet(k) { try { return localStorage.getItem(k); } catch (_) { return null; } }
function localStorageSet(k, v) { try { localStorage.setItem(k, v); } catch (_) { /* stockage indisponible : le choix vaut pour cette visite */ } }

/* ───────── démarrage ───────── */
async function demarrer() {
  const p = new URLSearchParams(location.search);
  if (p.get("ui") === "unifie" || p.get("ui") === "classique") { setCookie("pont_ui", p.get("ui")); history.replaceState(null, "", location.pathname + location.hash); }
  lang = localStorageGet("pont_lang") || ((navigator.language || "fr").startsWith("fr") ? "fr" : "en");
  theme(localStorageGet("pont_theme") || "auto");
  try { me = await api("/api/me"); } catch (e) { $("#app").replaceChildren(h("main", {}, erreur(e))); return; }
  if (!localStorageGet("pont_lang") && me.langue && ["fr", "en"].includes(me.langue)) lang = me.langue;
  document.documentElement.lang = lang;
  const pref = cookie("pont_ui");
  if (!DEMO && me.classique && (pref === "classique" || (!pref && me.mode === "classique"))) { location.replace(me.classique); return; }
  coque(); addEventListener("hashchange", naviguer); naviguer();
}
demarrer();
})();

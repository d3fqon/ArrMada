/* Données fictives du Pont (films du domaine public, comme le catalogue libre d'ArrMada) : pour voir l'interface sans serveur. */
(() => {
const film = (id, titre, annee, extra = {}) => ({ id, titre, sous: String(annee), annee: String(annee), type: "movie", progres: 0, image: "", lien: "#", ...extra });
const jour = n => { const d = new Date(); d.setDate(d.getDate() + n); return d.toISOString().slice(0, 10); };
const DL = [
  { id: "a1".repeat(10), nom: "Metropolis.1927.Restored.1080p.BluRay.x265", etat: "telechargement", progres: 0.62, taille: 3.4e9, bas: 6.8e6, haut: 2.1e5, eta: 410, categorie: "radarr", arr: { appli: "radarr", libelle: "Metropolis (1927)" } },
  { id: "b2".repeat(10), nom: "Le.Voyage.dans.la.Lune.1902.Colorise.720p", etat: "telechargement", progres: 0.18, taille: 7.2e8, bas: 3.1e6, haut: 0, eta: 190, categorie: "radarr", arr: { appli: "radarr", libelle: "Le Voyage dans la Lune (1902)" } },
  { id: "c3".repeat(10), nom: "Arsene.Lupin.1971.S01E05.FRENCH.720p", etat: "bloque", progres: 0.91, taille: 1.1e9, bas: 0, haut: 0, eta: null, categorie: "tv-sonarr", arr: { appli: "sonarr", libelle: "Arsène Lupin, S01E05" } },
  { id: "d4".repeat(10), nom: "Satie.Gnossiennes.FLAC", etat: "partage", progres: 1, taille: 3.2e8, bas: 0, haut: 4.2e5, eta: null, categorie: "lidarr", arr: { appli: "lidarr", libelle: "Erik Satie, Gnossiennes" } },
  { id: "e5".repeat(10), nom: "Nosferatu.1922.1080p.x265", etat: "pause", progres: 0.33, taille: 2.6e9, bas: 0, haut: 0, eta: null, categorie: "radarr", arr: { appli: "radarr", libelle: "Nosferatu (1922)" } },
  { id: "f6".repeat(10), nom: "Debussy.La.Mer.MP3.320", etat: "attente", progres: 0, taille: 1.1e8, bas: 0, haut: 0, eta: null, categorie: "lidarr", arr: { appli: "lidarr", libelle: "Claude Debussy, La Mer" } },
];
const D = {
  me: { nom: "jeanmarie", affiche: "Jean-Marie", admin: true, authentifie: true, mode: "unifie", langue: "fr", classique: "", reglages: "#", navire: "jollyroger01",
        liens: { jellyfin: "#", seerr: "#", navidrome: "#", radarr: "#" }, logo: "",
        meteo: { ville: "Toulouse", t: 11, code: 3, jour: true, vent: 14, min: 7, max: 12 },
        soutien: "#",
        applis: [["jellyfin", "Jellyfin", "a_jellyfin", "lire"], ["navidrome", "Navidrome", "a_navidrome", "lire"], ["calibreweb", "Calibre-Web", "a_calibreweb", "lire"], ["invidious", "Invidious", "a_invidious", "lire"],
                 ["seerr", "Seerr", "a_seerr", "demander"], ["lidarr", "Lidarr", "a_lidarr", "demander"], ["bindery", "Bindery", "a_bindery", "demander"], ["metube", "MeTube", "a_metube", "demander"]].map(([id, nom, role, sorte]) => ({ id, nom, role, sorte, lien: "#" })), services: ["jellyfin", "seerr", "radarr", "sonarr", "lidarr", "navidrome", "torrent"], torrent: "qbittorrent" },
  reprise: [film("r1", "Metropolis", 1927, { progres: .62 }), film("r2", "Sherlock Jr.", 1924, { progres: .18 }), film("r3", "Arsène Lupin", 1971, { type: "episode", sous: "Arsène Lupin, S01E04", progres: .4 }),
            film("r4", "Nosferatu", 1922, { progres: .85 }), film("r5", "La Passion de Jeanne d'Arc", 1928, { progres: .07 }), film("r6", "Le Cabinet du docteur Caligari", 1920, { progres: .5 })],
  recents: [film("n1", "Le Voyage dans la Lune", 1902), film("n2", "Le Mécano de la General", 1926), film("n3", "Faust", 1926), film("n4", "L'Aurore", 1927), film("n5", "Les Temps modernes", 1936),
            film("n6", "La Grève", 1925, { type: "movie" }), film("n7", "Le Kid", 1921), film("n8", "Au bonheur des dames", 1930)],
  musique: [["Gnossiennes", "Erik Satie", 1890], ["La Mer", "Claude Debussy", 1905], ["Variations Goldberg", "Jean-Sébastien Bach", 1741], ["Peer Gynt", "Edvard Grieg", 1875], ["Les Quatre Saisons", "Antonio Vivaldi", 1725], ["Boléro", "Maurice Ravel", 1928]]
    .map(([titre, sous, annee], i) => ({ id: "m" + i, titre, sous, annee, image: "", lien: "#" })),
  demandes: [{ id: 1, type: "movie", titre: "Le Voyage dans la Lune", image: "", etat: "encours", par: "Jean-Marie", date: jour(-1) }, { id: 2, type: "movie", titre: "Nosferatu", image: "", etat: "attente", par: "Camille", date: jour(-2) },
             { id: 3, type: "tv", titre: "Arsène Lupin", image: "", etat: "dispo", par: "Jean-Marie", date: jour(-6) }, { id: 4, type: "movie", titre: "Le Cabinet du docteur Caligari", image: "", etat: "refusee", par: "Camille", date: jour(-9) }],
  calendrier: [{ date: jour(0), type: "serie", titre: "Arsène Lupin", sous: "S01E06 : Le Collier de la reine", present: false }, { date: jour(1), type: "film", titre: "Le Kid", sous: "", present: false },
               { date: jour(1), type: "album", titre: "Gymnopédies", sous: "Erik Satie", present: true }, { date: jour(3), type: "serie", titre: "Arsène Lupin", sous: "S01E07 : L'Aiguille creuse", present: false }, { date: jour(6), type: "film", titre: "Faust", sous: "", present: false },
               { date: jour(9), type: "album", titre: "Préludes, livre 2", sous: "Claude Debussy", present: false }],
  decouvrir: [["movie", 1, "Metropolis", 1927, 8.1, "dispo"], ["movie", 2, "Nosferatu", 1922, 7.9, "demande"], ["movie", 3, "Le Voyage dans la Lune", 1902, 8.0, "demande"], ["tv", 4, "Arsène Lupin", 1971, 7.6, "dispo"],
              ["movie", 5, "Sherlock Jr.", 1924, 8.2, "dispo"], ["movie", 6, "Les Temps modernes", 1936, 8.4, "aucun"], ["tv", 7, "Les Rois maudits", 1972, 8.3, "aucun"], ["movie", 8, "Le Kid", 1921, 8.2, "aucun"],
              ["movie", 9, "Le Dictateur", 1940, 8.4, "aucun"], ["tv", 10, "Thierry la Fronde", 1963, 7.4, "aucun"], ["movie", 11, "La Grande Illusion", 1937, 8.1, "aucun"], ["movie", 12, "Le Cuirassé Potemkine", 1925, 7.9, "partiel"]]
    .map(([type, id, titre, annee, note, statut]) => ({ type, id, titre, annee: String(annee), note, resume: "Un classique du domaine public, restauré et sous-titré en français.", image: "", statut, lien: "#" })),
  sante: [["jellyfin", "Jellyfin", "video", 42], ["seerr", "Seerr", "demandes", 88], ["radarr", "Radarr", "films", 31], ["sonarr", "Sonarr", "series", 35], ["lidarr", "Lidarr", "musique-auto", 38], ["navidrome", "Navidrome", "musique", 19],
          ["torrent", "qBittorrent", "telechargement", 27]].map(([id, nom, role, ms]) => ({ id, nom, role, ok: true, ms, ouvrir: "#" })),
};
const sleep = ms => new Promise(r => setTimeout(r, ms));
// le résumé de la grande affiche suit la langue choisie (comme le ferait Jellyfin)
const RESUME_METROPOLIS = {
  fr: "Dans la mégapole de 2026, le fils du maître de la ville découvre les ouvriers qui font tourner les machines sous terre. Le chef-d'œuvre de Fritz Lang, restauré.",
  en: "In the megacity of 2026, the son of the city's master discovers the workers who keep the machines running underground. Fritz Lang's masterpiece, restored.",
  de: "In der Megastadt des Jahres 2026 entdeckt der Sohn des Herrschers die Arbeiter, die unter der Erde die Maschinen am Laufen halten. Fritz Langs Meisterwerk, restauriert.",
  es: "En la megaciudad de 2026, el hijo del amo de la ciudad descubre a los obreros que mueven las máquinas bajo tierra. La obra maestra de Fritz Lang, restaurada.",
  it: "Nella megalopoli del 2026, il figlio del padrone della città scopre gli operai che fanno girare le macchine sottoterra. Il capolavoro di Fritz Lang, restaurato.",
  "pt-BR": "Na megalópole de 2026, o filho do senhor da cidade descobre os operários que fazem as máquinas funcionar debaixo da terra. A obra-prima de Fritz Lang, restaurada.",
};
const langueDemo = () => {   // même règle que le Pont : choix enregistré, sinon langue du navigateur
  let l = null; try { l = localStorage.getItem("pont_lang"); } catch (_) { /* stockage indisponible */ }
  const n = (l || navigator.language || "fr").toLowerCase();
  return n.startsWith("pt") ? "pt-BR" : ["fr", "en", "de", "es", "it"].find(k => n.startsWith(k)) || "en";
};
// domaine public : de quoi remplir l'onglet « Livres »
const LIVRES = [["Le tour du monde en quatre-vingts jours", "Jules Verne", "1872"], ["Vingt mille lieues sous les mers", "Jules Verne", "1870"],
  ["Les Trois Mousquetaires", "Alexandre Dumas", "1844"], ["Le Comte de Monte-Cristo", "Alexandre Dumas", "1844"], ["Les Misérables", "Victor Hugo", "1862"],
  ["Notre-Dame de Paris", "Victor Hugo", "1831"], ["Madame Bovary", "Gustave Flaubert", "1857"], ["Germinal", "Émile Zola", "1885"],
  ["Le Rouge et le Noir", "Stendhal", "1830"], ["Arsène Lupin, gentleman-cambrioleur", "Maurice Leblanc", "1907"], ["Le Fantôme de l'Opéra", "Gaston Leroux", "1910"],
  ["Les Fleurs du mal", "Charles Baudelaire", "1857"]];
window.PONT_DEMO_API = async (chemin, corps) => {
  await sleep(110);
  const [p, qs] = chemin.split("?"); const q = new URLSearchParams(qs || "");
  if (corps !== undefined) {
    if (p === "/api/request") { const x = D.decouvrir.find(d => d.id === corps.id); if (x) x.statut = "demande"; return { ok: true }; }
    const x = DL.find(d => d.id === corps.id);
    if (p === "/api/downloads/pause" && x) x.etat = "pause";
    if (p === "/api/downloads/reprise" && x) x.etat = "telechargement";
    if (p === "/api/downloads/supprimer" && x) DL.splice(DL.indexOf(x), 1);
    return { ok: true };
  }
  const bas = DL.reduce((a, d) => a + (d.etat === "telechargement" ? d.bas : 0), 0);
  // les navires avancent un peu à chaque rafraîchissement
  DL.forEach(d => { if (d.etat === "telechargement") { d.progres = Math.min(0.995, d.progres + 0.004); d.eta = Math.max(5, d.eta - 5); } });
  if (p === "/api/me") return D.me;
  if (p === "/api/home") {
    const actifs = DL.filter(d => ["telechargement", "bloque", "attente"].includes(d.etat));
    const series = [film("s1", "Arsène Lupin", 1971, { type: "series" }), film("s2", "Les Rois maudits", 1972, { type: "series" }), film("s3", "Thierry la Fronde", 1963, { type: "series" }), film("s4", "Belphégor", 1965, { type: "series" })];
    return { jellyfin: { lie: true, reprise: D.reprise.map((r, i) => i ? r : { ...r, resume: RESUME_METROPOLIS[langueDemo()] || RESUME_METROPOLIS.en }), films: D.recents, series, recents: D.recents.concat(series) }, musique: D.musique, demandes: D.demandes, calendrier: D.calendrier,
             telechargements: { client: "qBittorrent", bas, haut: 2.3e5, actifs: actifs.length, elements: actifs.slice(0, 3) } };
  }
  if (p === "/api/discover") { const s = (q.get("q") || "").toLowerCase(); return { resultats: D.decouvrir.filter(d => !s || d.titre.toLowerCase().includes(s)), pages: 1 }; }
  if (p === "/api/downloads") return { client: "qBittorrent", bas, haut: 2.3e5, elements: DL.map(d => ({ ...d })) };
  if (p === "/api/films" || p === "/api/series" || p === "/api/albums") {
    const base = p === "/api/albums" ? D.musique : p === "/api/films" ? D.recents.concat(D.reprise.filter(r => r.type === "movie")) : [film("s1", "Arsène Lupin", 1971, { type: "series" }), film("s2", "Les Rois maudits", 1972, { type: "series" }), film("s3", "Thierry la Fronde", 1963, { type: "series" }), film("s4", "Belphégor", 1965, { type: "series" })];
    const tri = q.get("tri"), l = base.slice();
    if (tri === "titre" || tri === "artiste") l.sort((a, b) => (tri === "artiste" ? a.sous : a.titre).localeCompare(tri === "artiste" ? b.sous : b.titre));
    if (tri === "annee") l.sort((a, b) => String(b.annee).localeCompare(String(a.annee)));
    if (tri === "hasard") l.sort(() => Math.random() - .5);
    return p === "/api/albums" ? { elements: l } : { lie: true, elements: l, total: l.length };
  }
  if (p === "/api/livres") {
    const l = LIVRES.map(([titre, sous, annee], i) => ({ id: String(i + 1), titre, sous, annee, image: "", lien: "#" })), tri = q.get("tri");
    if (tri === "titre") l.sort((a, b) => a.titre.localeCompare(b.titre));
    if (tri === "auteur") l.sort((a, b) => a.sous.localeCompare(b.sous));
    if (tri === "hasard") l.sort(() => Math.random() - .5);
    return { total: l.length, elements: l };
  }
  if (p === "/api/artistes") {
    const noms = [...new Set(D.musique.map(m => m.sous))].sort((a, b) => a.localeCompare(b));
    return { total: noms.length, elements: noms.map(n => ({ id: n, titre: n, sous: D.musique.filter(m => m.sous === n).length, image: "" })) };
  }
  if (p === "/api/artiste") { const n = q.get("id"); return { artiste: n, elements: D.musique.filter(m => m.sous === n) }; }
  if (p === "/api/calendar") return D.calendrier;
  if (p === "/api/requests") return D.demandes;
  if (p === "/api/health") return D.sante;
  if (p === "/api/catalog") return window.PONT_DEMO_CATALOG;
  throw new Error("inconnu");
};
})();

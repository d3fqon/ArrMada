/* Données fictives du Pont : des œuvres du domaine public en Europe (auteurs morts depuis plus de 70 ans) ou sous licence libre
   (CC BY, Blender Foundation), comme le catalogue libre d'ArrMada. Pour voir l'interface sans serveur.
   Affiches, portraits et illustrations : Wikimedia Commons, recadrés dans img/ (auteurs et licences : img/CREDITS.md, refait par img/fabriquer.py).
   « yt » : la même œuvre sur YouTube (lecture intégrée vérifiée depuis la France le 2026-12-11), lue dans le lecteur de la démo
   pour imiter au plus près une vraie installation ; sans « yt », « Lecture » explique que la démo ne lit pas ce titre. */
(() => {
const IMG = n => n.includes("/") ? n : "img/" + n + ".jpg";
const film = (id, titre, annee, img, extra = {}) => ({ id, titre, sous: String(annee), annee: String(annee), type: "movie", progres: 0, image: img ? IMG(img) : "", lien: "#", ...extra });
const jour = n => { const d = new Date(); d.setDate(d.getDate() + n); return d.toISOString().slice(0, 10); };
const DL = [
  { id: "a1".repeat(10), nom: "Le.Dernier.des.hommes.1924.Restaure.1080p.x265", etat: "telechargement", progres: 0.62, taille: 3.4e9, bas: 6.8e6, haut: 2.1e5, eta: 410, categorie: "radarr", arr: { appli: "radarr", libelle: "Le Dernier des hommes (1924)" } },
  { id: "b2".repeat(10), nom: "Le.Voyage.a.travers.l.impossible.1904.Colorise.720p", etat: "telechargement", progres: 0.18, taille: 7.2e8, bas: 3.1e6, haut: 0, eta: 190, categorie: "radarr", arr: { appli: "radarr", libelle: "Le Voyage à travers l'impossible (1904)" } },
  { id: "c3".repeat(10), nom: "Les.Vampires.1915.E05.Restaure.720p", etat: "bloque", progres: 0.91, taille: 1.1e9, bas: 0, haut: 0, eta: null, categorie: "tv-sonarr", arr: { appli: "sonarr", libelle: "Les Vampires, épisode 5" } },
  { id: "d4".repeat(10), nom: "Satie.Gnossiennes.FLAC", etat: "partage", progres: 1, taille: 3.2e8, bas: 0, haut: 4.2e5, eta: null, categorie: "lidarr", arr: { appli: "lidarr", libelle: "Erik Satie, Gnossiennes" } },
  { id: "e5".repeat(10), nom: "Le.Cuirasse.Potemkine.1925.1080p.x265", etat: "pause", progres: 0.33, taille: 2.6e9, bas: 0, haut: 0, eta: null, categorie: "radarr", arr: { appli: "radarr", libelle: "Le Cuirassé Potemkine (1925)" } },
  { id: "f6".repeat(10), nom: "Faure.Requiem.MP3.320", etat: "attente", progres: 0, taille: 1.1e8, bas: 0, haut: 0, eta: null, categorie: "lidarr", arr: { appli: "lidarr", libelle: "Gabriel Fauré, Requiem" } },
];
const SERIES = [film("s1", "Fantômas", 1913, "fantomas", { type: "series" }), film("s2", "Les Vampires", 1915, "vampires", { type: "series" }), film("s3", "Judex", 1916, "judex", { type: "series" })];
// Pages du capitaine : la démo de la page Réglages (demo/, même données fictives)
const DEMO_PAGES = { reglages: "../../demo/reglages.html", bilan: "../../demo/reglages.html#sante", disques: "../../demo/reglages.html#disques",
  appareils: "../../demo/appareils.html" };
const D = {
  me: { nom: "camille", affiche: "Camille", admin: true, authentifie: true, alertes: true, mode: "unifie", langue: "fr", classique: "", reglages: "../../demo/reglages.html?", navire: "ArrMada - Black Pearl",
        liens: { jellyfin: "#", seerr: "#", navidrome: "#", radarr: "#", lidarr: "#", bindery: "#", metube: "#", invidious: "#", calibreweb: "#" }, logo: "",
        // Manuels : en démo, le texte des manuels sur GitHub (sur un serveur, les pages et PDF de l'accueil classique)
        manuels: Object.fromEntries([["equipage", "Equipage", ["fr", "en", "de", "es", "it", "pt-BR"]], ["capitaine", "Capitaine", ["fr", "en"]]].map(([k, f, ls]) =>
          [k, Object.fromEntries(ls.map(l => [l, { html: `https://github.com/d3fqon/ArrMada/blob/main/ArrMada_Manuel_${f}${l === "fr" ? "" : "-" + l}.md` }]))])),
        admin_liens: [["pilotage", "reglages", "Réglages"], ["pilotage", "appareils", "Appareils"], ["pilotage", "authentik", "Authentik"], ["pilotage", "pi-hole", "Pi-hole"],
          ["surveillance", "bilan", "Bilan"], ["surveillance", "disques", "Disques"], ["surveillance", "uptime-kuma", "Uptime Kuma"], ["surveillance", "portainer", "Portainer"],
          ["coulisses", "prowlarr", "Prowlarr"], ["coulisses", "qbittorrent", "qBittorrent"], ["coulisses", "bazarr", "Bazarr"], ["coulisses", "radarr", "Radarr"], ["coulisses", "sonarr", "Sonarr"]]
          .map(([g, id, nom]) => ({ g, id, nom, url: DEMO_PAGES[id] || "#" })),
        meteo: { ville: "Saint-Malo", t: 11, code: 3, jour: true, vent: 14, min: 7, max: 12 },
        soutien: "#",
        applis: [["jellyfin", "Jellyfin", "a_jellyfin", "lire"], ["navidrome", "Navidrome", "a_navidrome", "lire"], ["calibreweb", "Calibre-Web", "a_calibreweb", "lire"], ["invidious", "Invidious", "a_invidious", "lire"],
                 ["seerr", "Seerr", "a_seerr", "demander"], ["lidarr", "Lidarr", "a_lidarr", "demander"], ["bindery", "Bindery", "a_bindery", "demander"], ["metube", "MeTube", "a_metube", "demander"]].map(([id, nom, role, sorte]) => ({ id, nom, role, sorte, lien: "#",
          // logos : ceux que le script télécharge aussi (dashboard-icons), ici lus directement en ligne
          icone: `https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/${{ seerr: "jellyseerr", calibreweb: "calibre-web" }[id] || id}.svg` })), services: ["jellyfin", "seerr", "radarr", "sonarr", "lidarr", "navidrome", "torrent", "calibreweb", "bindery", "metube", "invidious"], torrent: "qbittorrent" },
  reprise: [film("r1", "Nosferatu", 1922, "nosferatu", { progres: .62, yt: "8eFGkAEkgsM", fond: IMG("nosferatu-fond") }), film("r2", "Le Dernier des hommes", 1924, "dernier-des-hommes", { progres: .18 }),
            film("r3", "Fantômas", 1913, "fantomas", { type: "episode", sous: "Fantômas, épisode 2 : Juve contre Fantômas", progres: .4 }),
            film("r4", "Le Cabinet du docteur Caligari", 1920, "caligari", { progres: .85, yt: "tTVm9JH4Zyk" }), film("r5", "Cosmos Laundromat", 2015, "cosmos-laundromat", { progres: .07, yt: "Y-rmzh0PI3c" }),
            film("r6", "Spring", 2019, "spring", { progres: .5, yt: "WhWc3b3KhnY" })],
  recents: [film("n1", "Le Voyage dans la Lune", 1902, "voyage-lune", { yt: "ECtBjFRgHsQ" }), film("n2", "Nanouk l'Esquimau", 1922, "nanouk"), film("n3", "Faust", 1926, "faust", { yt: "4o692roU17s" }),
            film("n4", "L'Aurore", 1927, "aurore", { yt: "5kqZebUnA4o" }), film("n5", "Big Buck Bunny", 2008, "big-buck-bunny", { yt: "aqz-KE-bpKQ" }), film("n6", "La Grève", 1925, "greve", { yt: "hG_yM7We0C8" }),
            film("n7", "Sintel", 2010, "sintel", { yt: "eRsGyueVLvQ" }), film("n8", "Tears of Steel", 2012, "tears-of-steel", { yt: "R6MlUcmOul8" })],
  musique: [["Gnossiennes", "Erik Satie", 1890, "satie"], ["Requiem", "Gabriel Fauré", 1890, "faure"], ["Variations Goldberg", "Jean-Sébastien Bach", 1741, "bach"], ["Peer Gynt", "Edvard Grieg", 1875, "grieg"],
            ["Les Quatre Saisons", "Antonio Vivaldi", 1725, "vivaldi"], ["Boléro", "Maurice Ravel", 1928, "ravel"]]
    .map(([titre, sous, annee, img], i) => ({ id: "m" + i, titre, sous, annee, image: IMG(img), lien: "#" })),
  demandes: [{ id: 1, type: "movie", titre: "Le Voyage à travers l'impossible", image: IMG("voyage-impossible"), etat: "encours", par: "Camille", date: jour(-1) },
             { id: 2, type: "movie", titre: "Le Dernier des hommes", image: IMG("dernier-des-hommes"), etat: "attente", par: "Camille", date: jour(-2) },
             { id: 3, type: "tv", titre: "Les Vampires", image: IMG("vampires"), etat: "dispo", par: "Camille", date: jour(-6) },
             { id: 4, type: "movie", titre: "Le Cabinet du docteur Caligari", image: IMG("caligari"), etat: "refusee", par: "Camille", date: jour(-9) }],
  calendrier: [{ date: jour(0), type: "serie", titre: "Les Vampires", sous: "Épisode 6 : Les Yeux qui fascinent", present: false }, { date: jour(1), type: "film", titre: "Le Cuirassé Potemkine", sous: "", present: false },
               { date: jour(1), type: "album", titre: "Gymnopédies", sous: "Erik Satie", present: true }, { date: jour(3), type: "serie", titre: "Les Vampires", sous: "Épisode 7 : Satanas", present: false },
               { date: jour(6), type: "film", titre: "Le Voyage à travers l'impossible", sous: "", present: false }, { date: jour(9), type: "album", titre: "Nocturnes", sous: "Frédéric Chopin", present: false }],
  decouvrir: [["movie", 1, "Le Voyage à travers l'impossible", 1904, 7.6, "demande", "voyage-impossible"], ["movie", 2, "Nosferatu", 1922, 7.9, "dispo", "nosferatu"],
              ["movie", 3, "Le Dernier des hommes", 1924, 8.0, "demande", "dernier-des-hommes"], ["tv", 4, "Les Vampires", 1915, 7.4, "dispo", "vampires"],
              ["movie", 5, "Le Cuirassé Potemkine", 1925, 7.9, "partiel", "potemkine"], ["tv", 6, "Judex", 1916, 7.2, "aucun", "judex"], ["movie", 7, "Nanouk l'Esquimau", 1922, 7.6, "aucun", "nanouk"],
              ["movie", 8, "L'Aurore", 1927, 8.1, "dispo", "aurore"], ["movie", 9, "Faust", 1926, 8.1, "dispo", "faust"], ["tv", 10, "Fantômas", 1913, 7.0, "dispo", "fantomas"],
              ["movie", 11, "La Grève", 1925, 7.4, "dispo", "greve"], ["movie", 12, "Sintel", 2010, 7.4, "dispo", "sintel"]]
    .map(([type, id, titre, annee, note, statut, img]) => ({ type, id, titre, annee: String(annee), note, resume: "Un classique du domaine public, restauré et sous-titré en français.", image: IMG(img), statut, lien: "#" })),
  sante: [["jellyfin", "Jellyfin", "video", 42], ["seerr", "Seerr", "demandes", 88], ["radarr", "Radarr", "films", 31], ["sonarr", "Sonarr", "series", 35], ["lidarr", "Lidarr", "musique-auto", 38], ["navidrome", "Navidrome", "musique", 19],
          ["torrent", "qBittorrent", "telechargement", 27]].map(([id, nom, role, ms]) => ({ id, nom, role, ok: true, ms, ouvrir: "#" })),
};
const sleep = ms => new Promise(r => setTimeout(r, ms));
// le résumé de la grande affiche suit la langue choisie (comme le ferait Jellyfin)
const RESUME_HEROS = {   // Nosferatu (1922, F. W. Murnau)
  fr: "Un jeune clerc part en Transylvanie vendre une maison au mystérieux comte Orlok… qui le suit jusqu'à Wisborg. Le chef-d'œuvre muet de Murnau, restauré.",
  en: "A young clerk travels to Transylvania to sell a house to the mysterious Count Orlok… who follows him back to Wisborg. Murnau's silent masterpiece, restored.",
  de: "Ein junger Angestellter reist nach Transsilvanien, um dem geheimnisvollen Grafen Orlok ein Haus zu verkaufen … der ihm bis nach Wisborg folgt. Murnaus Stummfilm-Meisterwerk, restauriert.",
  es: "Un joven empleado viaja a Transilvania para vender una casa al misterioso conde Orlok… que lo sigue hasta Wisborg. La obra maestra muda de Murnau, restaurada.",
  it: "Un giovane impiegato va in Transilvania a vendere una casa al misterioso conte Orlok… che lo segue fino a Wisborg. Il capolavoro muto di Murnau, restaurato.",
  "pt-BR": "Um jovem funcionário viaja à Transilvânia para vender uma casa ao misterioso conde Orlok… que o segue até Wisborg. A obra-prima muda de Murnau, restaurada.",
};
const langueDemo = () => {   // choix enregistré (le Pont, ou la page d'accueil de la démo), sinon la langue du navigateur du visiteur
  let l = null; try { l = localStorage.getItem("pont_lang"); } catch (_) { /* stockage indisponible */ }
  const c = (document.cookie.match(/(?:^|;\s*)arrmada_lang=([a-zA-Z-]+)/) || [])[1];
  const n = (l || c || navigator.language || "fr").toLowerCase();
  return n.startsWith("pt") ? "pt-BR" : ["fr", "en", "de", "es", "it"].find(k => n.startsWith(k)) || "en";
};
D.me.langue = langueDemo();   // le compte du capitaine de démo parle la langue du visiteur
// domaine public : de quoi remplir l'onglet « Livres »
const LIVRES = [["Le Tour du monde en quatre-vingts jours", "Jules Verne", "1872", "livre-tour-du-monde"], ["Vingt mille lieues sous les mers", "Jules Verne", "1870", "livre-vingt-mille-lieues"],
  ["Les Trois Mousquetaires", "Alexandre Dumas", "1844", "livre-trois-mousquetaires"], ["Les Misérables", "Victor Hugo", "1862", "livre-miserables"],
  ["Madame Bovary", "Gustave Flaubert", "1857", "livre-bovary"], ["Germinal", "Émile Zola", "1885", "livre-germinal"], ["Le Fantôme de l'Opéra", "Gaston Leroux", "1910", "livre-fantome-opera"]];
/* Titres des albums de la démo (œuvres du domaine public ; durées indicatives) */
const PISTES = {
  "Gnossiennes": [["Gnossienne n° 1", 222], ["Gnossienne n° 2", 140], ["Gnossienne n° 3", 172], ["Gnossienne n° 4", 152], ["Gnossienne n° 5", 186], ["Gnossienne n° 6", 104]],
  "Requiem": [["Introït et Kyrie", 368], ["Offertoire", 520], ["Sanctus", 194], ["Pie Jesu", 214], ["Agnus Dei", 336], ["Libera me", 302], ["In paradisum", 206]],
  "Variations Goldberg": [["Aria", 233], ["Variatio 1", 112], ["Variatio 2", 98], ["Variatio 3. Canone all'Unisono", 124], ["Variatio 4", 54], ["Variatio 5", 86], ["Aria da capo", 186]],
  "Peer Gynt": [["Au matin", 236], ["La Mort d'Åse", 286], ["Danse d'Anitra", 214], ["Dans l'antre du roi de la montagne", 152], ["Chanson de Solveig", 330]],
  "Les Quatre Saisons": [["Le Printemps", 610], ["L'Été", 652], ["L'Automne", 668], ["L'Hiver", 548]],
  "Boléro": [["Boléro", 948]] };
const LIS = { possible: true, expediteur: "capitaine@gmail.com", adresse: "", dernier: {} };
// ── Démo « blockbusters » : faux films, séries, albums et livres (demo/parodies.json ; titres, résumés et jaquettes inventés
// par demo/parodies.py, clins d'œil sans rien reprendre des vraies œuvres). Restent deux films libres de la Blender Foundation,
// que « Lecture » joue vraiment, comme le catalogue libre d'un vrai navire.
const P = window.PONT_DEMO_PARODIES;
if (P) {
  const lg = langueDemo() === "fr" ? "fr" : "en", AFF = x => "../../demo/" + x, trouve = id => P.films.concat(P.series).find(x => x.id === id);
  const par = (id, extra = {}) => { const x = trouve(id); return { id: "p-" + id, titre: x.titre[lg], sous: String(x.annee), annee: String(x.annee), type: x.type === "tv" ? "series" : "movie",
    progres: 0, image: AFF(lg === "fr" ? x.image : x.image_en || x.image), fond: AFF(x.fond), resume: x.resume[lg], note: x.note, genre: x.genre[lg], lien: "#", ...extra }; };
  D.reprise = [par("futon", { progres: .62 }), par("anneaux-oignon", { progres: .18 }),
    par("trone-fourchettes", { type: "episode", sous: lg === "fr" ? "Saison 1, épisode 3 : Le dessert ne viendra pas" : "Season 1, episode 3: Dessert is not coming", progres: .4 }),
    par("napception", { progres: .85 }), D.reprise.find(r => r.titre === "Cosmos Laundromat"), par("reine-glacons", { progres: .5 })];
  D.recents = ["jurassic-parking", "etoiles-mer", "vengeurs-dimanche", "titanouille", "pottier", "dents-baignoire", "grandmatrice", "indiana-jaune",
    "intersteak", "dunette", "parrain-bapteme", "pirates-douche", "roi-lionel", "toy-storage", "mission-improbable", "oppenhamster"].map(id => par(id))
    .concat(D.recents.filter(r => ["Big Buck Bunny", "Sintel"].includes(r.titre)));
  SERIES.splice(0, SERIES.length, ...P.series.map(x => par(x.id)));
  D.musique = P.albums.map((a, i) => ({ id: "m" + i, titre: a.titre, sous: a.artiste, annee: a.annee, image: AFF(a.image), lien: "#" }));
  const pistes = ["Ouverture en fanfare", "Le refrain qui reste", "Ballade du mardi", "Solo de triangle", "Interlude (presque) silencieux", "Le grand final", "Bonus caché"];
  for (const a of D.musique) PISTES[a.titre] = pistes.slice(0, 5 + a.titre.length % 3).map((t, i) => [t, 150 + (a.titre.length * 37 + i * 53) % 190]);
  LIVRES.splice(0, LIVRES.length, ...P.livres.map(l => [l.titre, l.auteur, "", AFF(l.image)]));
  const stat = ["dispo", "demande", "aucun", "partiel", "dispo", "aucun"];
  D.decouvrir = P.films.concat(P.series).map((x, i) => ({ type: x.type, id: i + 1, titre: x.titre[lg], annee: String(x.annee), note: x.note, resume: x.resume[lg],
    image: AFF(lg === "fr" ? x.image : x.image_en || x.image), statut: stat[i % stat.length], lien: "#" }));
  const vedette = D.decouvrir.findIndex(x => /deadpoule/.test(x.image));   // en tête, à demander d'un clic (scène de la vidéo de présentation)
  if (vedette > 0) D.decouvrir.unshift({ ...D.decouvrir.splice(vedette, 1)[0], statut: "aucun" });
  const nom = id => trouve(id).titre[lg], img = id => { const x = trouve(id); return AFF(lg === "fr" ? x.image : x.image_en || x.image); };
  D.demandes = [{ id: 1, type: "movie", titre: nom("gladiateur-petanque"), image: img("gladiateur-petanque"), etat: "encours", par: "Camille", date: jour(-1) },
    { id: 2, type: "movie", titre: nom("top-gourde"), image: img("top-gourde"), etat: "attente", par: "Jack", date: jour(-2) },
    { id: 3, type: "tv", titre: nom("breaking-baguette"), image: img("breaking-baguette"), etat: "dispo", par: "Camille", date: jour(-6) },
    { id: 4, type: "movie", titre: nom("lents-tranquilles"), image: img("lents-tranquilles"), etat: "refusee", par: "Jack", date: jour(-9) }];
  const ep = (n, t) => (lg === "fr" ? `Épisode ${n} : ` : `Episode ${n}: `) + t;
  D.calendrier = [{ date: jour(0), type: "serie", titre: nom("choses-etranges"), sous: ep(4, lg === "fr" ? "La maille à l'envers" : "The purl stitch"), present: false },
    { date: jour(1), type: "film", titre: nom("gladiateur-petanque"), sous: "", present: false }, { date: jour(1), type: "album", titre: P.albums[0].titre, sous: P.albums[0].artiste, present: true },
    { date: jour(3), type: "serie", titre: nom("casa-papier-peint"), sous: ep(2, lg === "fr" ? "Le rouleau de trop" : "One roll too many"), present: false },
    { date: jour(6), type: "film", titre: nom("top-gourde"), sous: "", present: false }, { date: jour(9), type: "album", titre: P.albums[3].titre, sous: P.albums[3].artiste, present: false }];
  DL.splice(0, DL.length,
    { id: "a1".repeat(10), nom: "Gladiateur.de.Petanque.2000.MULTi.1080p.x265", etat: "telechargement", progres: 0.62, taille: 3.4e9, bas: 6.8e6, haut: 2.1e5, eta: 410, categorie: "radarr", arr: { appli: "radarr", libelle: nom("gladiateur-petanque") + " (2000)" } },
    { id: "b2".repeat(10), nom: "Top.Gourde.1986.VFF.720p", etat: "telechargement", progres: 0.18, taille: 7.2e8, bas: 3.1e6, haut: 0, eta: 190, categorie: "radarr", arr: { appli: "radarr", libelle: nom("top-gourde") + " (1986)" } },
    { id: "c3".repeat(10), nom: "Breaking.Baguette.S02E05.MULTi.720p", etat: "bloque", progres: 0.91, taille: 1.1e9, bas: 0, haut: 0, eta: null, categorie: "tv-sonarr", arr: { appli: "sonarr", libelle: nom("breaking-baguette") + " S02E05" } },
    { id: "d4".repeat(10), nom: "Daft.Pink-Random.Access.Mammouths.FLAC", etat: "partage", progres: 1, taille: 3.2e8, bas: 0, haut: 4.2e5, eta: null, categorie: "lidarr", arr: { appli: "lidarr", libelle: "Daft Pink, Random Access Mammouths" } },
    { id: "e5".repeat(10), nom: "Oppenhamster.2023.MULTi.2160p.x265", etat: "pause", progres: 0.33, taille: 2.6e9, bas: 0, haut: 0, eta: null, categorie: "radarr", arr: { appli: "radarr", libelle: nom("oppenhamster") + " (2023)" } },
    { id: "f6".repeat(10), nom: "Nirvanille-Nevermind.the.Biscuits.MP3.320", etat: "attente", progres: 0, taille: 1.1e8, bas: 0, haut: 0, eta: null, categorie: "lidarr", arr: { appli: "lidarr", libelle: "Nirvanille, Nevermind the Biscuits" } });
  const futon = trouve("futon").resume;   // grande affiche : résumé dans les six langues
  Object.assign(RESUME_HEROS, { fr: futon.fr, en: futon.en,
    de: "Ein Teenager reist auf einem umgebauten Schlafsofa durch die Zeit. Er muss dafür sorgen, dass sich seine Eltern kennenlernen … in einem Möbelhaus.",
    es: "Un adolescente viaja en el tiempo a bordo de un sofá cama trucado. Tiene que lograr que sus padres se conozcan… en una tienda de muebles.",
    it: "Un adolescente torna indietro nel tempo a bordo di un divano letto truccato. Deve far incontrare i suoi genitori… in un negozio di mobili.",
    "pt-BR": "Um adolescente volta no tempo a bordo de um sofá-cama turbinado. Ele precisa fazer os pais se conhecerem… numa loja de móveis." });
}
window.PONT_DEMO_API = async (chemin, corps) => {
  await sleep(110);
  const [p, qs] = chemin.split("?"); const q = new URLSearchParams(qs || "");
  if (p === "/api/liseuse") {   // démo : l'adresse reste dans la page, rien ne part
    const q = Math.floor(Date.now() / 1000);
    if (corps === undefined) return LIS;
    if (corps.action === "adresse") { LIS.adresse = corps.adresse ? corps.adresse.replace(/^(.{2}).*@/, "$1•••@") : ""; LIS.dernier = { etat: corps.adresse ? "adresse" : "efface", quand: q }; }
    if (corps.action === "envoi") { const l = LIVRES[+corps.id - 1]; LIS.dernier = { etat: "envoye", quand: q, livre: +corps.id, titre: l ? l[0] : "" }; }
    return { ok: true, quand: q };
  }
  if (corps !== undefined) {
    if (p.startsWith("/api/signaler/")) {   // démo : des fiches inventées autour du titre, rien n'est modifié
      const it = [...D.recents, ...(D.reprise || [])].find(x => x.id === corps.id) || { titre: "?", sous: "" };
      const an = +(it.sous || "").slice(0, 4) || 1950, nom = corps.q || it.titre;
      if (p.endsWith("/candidats")) return { id: corps.id, titre: it.titre, candidats: [
        { n: 0, titre: nom, annee: an, resume: it.resume || "", image: corps.q ? "" : it.image, actuel: !corps.q },
        { n: 1, titre: nom, annee: an + 57, resume: "Remake en couleur, même histoire, autre époque.", image: "", actuel: false },
        { n: 2, titre: nom + " : la série", annee: an + 70, resume: "Adaptation en série télévisée.", image: "", actuel: false }] };
      return { ok: true, titre: nom };
    }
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
  if (p === "/api/me") return /[?&]invite\b/.test(location.search)
    ? { ...D.me, nom: "", affiche: "", admin: false, authentifie: false, invite: true, liens: {}, applis: D.me.applis.filter(a => a.id === "invidious"), soutien: "", manuels: {}, admin_liens: [], reglages: "", classique: "" } : D.me;
  if (p === "/api/home") {
    const actifs = DL.filter(d => ["telechargement", "bloque", "attente"].includes(d.etat));
    const series = SERIES;
    if (/[?&]invite\b/.test(location.search)) return { jellyfin: { lie: true, reprise: [], films: D.recents, series: SERIES, recents: D.recents.concat(SERIES) }, musique: D.musique };
    return { jellyfin: { lie: true, reprise: D.reprise.map((r, i) => i ? r : { ...r, resume: RESUME_HEROS[langueDemo()] || RESUME_HEROS.en }), films: D.recents, series, recents: D.recents.concat(series) }, musique: D.musique, demandes: D.demandes, calendrier: D.calendrier,
             telechargements: { client: "qBittorrent", bas, haut: 2.3e5, actifs: actifs.length, elements: actifs.slice(0, 3) } };
  }
  if (p === "/api/discover") { const s = (q.get("q") || "").toLowerCase(); return { resultats: D.decouvrir.filter(d => !s || d.titre.toLowerCase().includes(s)), pages: 1 }; }
  if (p === "/api/downloads") return { client: "qBittorrent", bas, haut: 2.3e5, elements: DL.map(d => ({ ...d })) };
  if (p === "/api/films" || p === "/api/series" || p === "/api/albums") {
    const base = p === "/api/albums" ? D.musique : p === "/api/films" ? D.recents.concat(D.reprise.filter(r => r.type === "movie")) : SERIES;
    const tri = q.get("tri"), l = base.slice();
    if (tri === "titre" || tri === "artiste") l.sort((a, b) => (tri === "artiste" ? a.sous : a.titre).localeCompare(tri === "artiste" ? b.sous : b.titre));
    if (tri === "annee") l.sort((a, b) => String(b.annee).localeCompare(String(a.annee)));
    if (tri === "hasard") l.sort(() => Math.random() - .5);
    return p === "/api/albums" ? { elements: l } : { lie: true, elements: l, total: l.length };
  }
  if (p === "/api/livres") {
    const l = LIVRES.map(([titre, sous, annee, img], i) => ({ id: String(i + 1), titre, sous, annee, image: IMG(img), lien: "#" })), tri = q.get("tri");
    if (tri === "titre") l.sort((a, b) => a.titre.localeCompare(b.titre));
    if (tri === "auteur") l.sort((a, b) => a.sous.localeCompare(b.sous));
    if (tri === "hasard") l.sort(() => Math.random() - .5);
    return { total: l.length, elements: l };
  }
  if (p === "/api/artistes") {
    const noms = [...new Set(D.musique.map(m => m.sous))].sort((a, b) => a.localeCompare(b));
    return { total: noms.length, elements: noms.map(n => ({ id: n, titre: n, sous: D.musique.filter(m => m.sous === n).length, image: D.musique.find(m => m.sous === n).image })) };
  }
  if (p === "/api/artiste") { const n = q.get("id"); return { artiste: n, elements: D.musique.filter(m => m.sous === n) }; }
  if (p === "/api/album") {
    const a = D.musique.find(m => m.id === q.get("id")); if (!a) throw new Error("introuvable");
    return { ...a, pistes: (PISTES[a.titre] || [[a.titre, 300]]).map(([titre, duree], i) => ({ id: `${a.id}-${i}`, titre, artiste: a.sous, duree, piste: i + 1, type: "audio/flac", image: a.image })) };
  }
  if (p === "/api/livre") {
    const i = +q.get("id") - 1, l = LIVRES[i]; if (!l) throw new Error("introuvable");
    return { id: String(i + 1), titre: l[0], sous: l[1], annee: l[2], image: IMG(l[3]), resume: l[4] || "", formats: [{ format: "EPUB", taille: 6.1e5 + i * 9e4 }, { format: "PDF", taille: 2.4e6 + i * 3e5 }] };
  }
  if (p === "/api/calendar") return D.calendrier;
  if (p === "/api/requests") return D.demandes;
  if (p === "/api/health") return D.sante;
  if (p === "/api/catalog") return window.PONT_DEMO_CATALOG;
  throw new Error("inconnu");
};
})();

/* Choix d'un avatar, commun à la page Réglages et au Pont : la galerie d'ArrMada (catalogue.json, par catégories) ou une
   photo importée (recadrée en carré : glisser pour placer, curseur pour zoomer). Rend toujours une image JPEG 512×512 en
   base64 (sans « data: »), prête pour Jellyfin, et l'id de la galerie (ou « photo »).
   ArrAvatars.ouvrir({base: "/avatars/", langue: "fr", nom: "Hélène", note: "…", photo: true}) → Promise<{id, image} | null>
   (null : annulé). note : une ligne sous le titre (ex. les applis qui n'affichent pas l'avatar) ; photo: false : dessins
   seulement (assistant de premier lancement, profils préparés : seul l'id du dessin est gardé). */
(() => {
  const TXT = {
    fr: {titre: n => n ? `Avatar de ${n}` : "Choisir un avatar", photo: "📷 Importer une photo", annuler: "Annuler", fermer: "Fermer",
         recadrer: "Glisser pour placer, curseur pour zoomer", utiliser: "Utiliser cette photo", autre: "← Autre choix", zoom: "Zoom",
         illisible: "Photo illisible : choisir un fichier JPEG, PNG ou WebP.", charge: "Chargement…"},
    en: {titre: n => n ? `${n}'s avatar` : "Choose an avatar", photo: "📷 Import a photo", annuler: "Cancel", fermer: "Close",
         recadrer: "Drag to place, slider to zoom", utiliser: "Use this photo", autre: "← Other choice", zoom: "Zoom",
         illisible: "Unreadable photo: pick a JPEG, PNG or WebP file.", charge: "Loading…"},
    de: {titre: n => n ? `Avatar von ${n}` : "Avatar wählen", photo: "📷 Foto hochladen", annuler: "Abbrechen", fermer: "Schließen",
         recadrer: "Ziehen zum Platzieren, Regler zum Zoomen", utiliser: "Dieses Foto verwenden", autre: "← Andere Wahl", zoom: "Zoom",
         illisible: "Foto nicht lesbar: eine JPEG-, PNG- oder WebP-Datei wählen.", charge: "Wird geladen…"},
    es: {titre: n => n ? `Avatar de ${n}` : "Elegir un avatar", photo: "📷 Subir una foto", annuler: "Cancelar", fermer: "Cerrar",
         recadrer: "Arrastrar para colocar, control para ampliar", utiliser: "Usar esta foto", autre: "← Otra opción", zoom: "Zoom",
         illisible: "Foto ilegible: elegir un archivo JPEG, PNG o WebP.", charge: "Cargando…"},
    it: {titre: n => n ? `Avatar di ${n}` : "Scegli un avatar", photo: "📷 Carica una foto", annuler: "Annulla", fermer: "Chiudi",
         recadrer: "Trascina per posizionare, cursore per ingrandire", utiliser: "Usa questa foto", autre: "← Altra scelta", zoom: "Zoom",
         illisible: "Foto illeggibile: scegli un file JPEG, PNG o WebP.", charge: "Caricamento…"},
    "pt-BR": {titre: n => n ? `Avatar de ${n}` : "Escolher um avatar", photo: "📷 Enviar uma foto", annuler: "Cancelar", fermer: "Fechar",
         recadrer: "Arraste para posicionar, controle para ampliar", utiliser: "Usar esta foto", autre: "← Outra escolha", zoom: "Zoom",
         illisible: "Foto ilegível: escolha um arquivo JPEG, PNG ou WebP.", charge: "Carregando…"},
  };
  const CSS = `
.arrav-fond{position:fixed;inset:0;z-index:2147483000;background:rgba(0,0,0,.62);display:grid;place-items:center;padding:16px;color-scheme:light dark}
.arrav-boite{background:Canvas;color:CanvasText;border-radius:16px;width:min(820px,100%);max-height:min(88vh,900px);display:flex;flex-direction:column;box-shadow:0 20px 60px rgba(0,0,0,.45);font:15px/1.4 system-ui,sans-serif;overflow:hidden}
.arrav-tete{display:flex;align-items:center;gap:12px;padding:14px 18px;border-bottom:1px solid color-mix(in srgb,CanvasText 14%,transparent)}
.arrav-tete h2{margin:0;font-size:18px;flex:1}
.arrav-x{border:0;background:none;color:inherit;font-size:22px;cursor:pointer;width:36px;height:36px;border-radius:50%}
.arrav-x:hover{background:color-mix(in srgb,CanvasText 10%,transparent)}
.arrav-corps{overflow:auto;padding:14px 18px 20px}
.arrav-btn{display:inline-flex;align-items:center;gap:8px;border:1px solid color-mix(in srgb,CanvasText 25%,transparent);background:none;color:inherit;border-radius:999px;padding:9px 16px;font:inherit;cursor:pointer}
.arrav-btn.p{background:#2563eb;border-color:#2563eb;color:#fff}
.arrav-btn:hover{border-color:CanvasText}
.arrav-onglets{display:flex;gap:6px;flex-wrap:wrap;margin:14px 0 4px}
.arrav-onglets button{border:1px solid color-mix(in srgb,CanvasText 18%,transparent);background:none;color:inherit;border-radius:999px;padding:5px 12px;font:inherit;font-size:13px;cursor:pointer}
.arrav-onglets button[aria-pressed=true]{background:CanvasText;color:Canvas}
.arrav-cat h3{font-size:14px;margin:18px 0 8px;opacity:.8;font-weight:600}
.arrav-grille{display:grid;grid-template-columns:repeat(auto-fill,minmax(76px,1fr));gap:10px}
.arrav-grille button{border:0;padding:0;background:none;cursor:pointer;border-radius:50%;aspect-ratio:1;outline-offset:3px}
.arrav-grille img{width:100%;height:100%;border-radius:50%;display:block;transition:transform .12s}
.arrav-grille button:hover img,.arrav-grille button:focus-visible img{transform:scale(1.08)}
.arrav-grille button[aria-current=true]{outline:3px solid #2563eb}
.arrav-recadre{display:grid;justify-items:center;gap:14px;padding:6px 0}
.arrav-recadre canvas{width:260px;height:260px;border-radius:50%;touch-action:none;cursor:grab;background:#000}
.arrav-recadre input{width:240px}
.arrav-err{color:#dc2626;margin:10px 0 0}
.arrav-note{margin:10px 0 0;font-size:13px;opacity:.8}
.arrav-pied{display:flex;gap:10px;justify-content:center;flex-wrap:wrap}`;
  const el = (tag, props = {}, ...enfants) => {
    const e = document.createElement(tag);
    for (const [k, v] of Object.entries(props)) if (v != null) k.startsWith("on") ? e.addEventListener(k.slice(2), v) : e.setAttribute(k, v);
    e.append(...enfants.flat().filter(x => x != null)); return e;
  };
  const charger = src => new Promise((ok, ko) => { const i = new Image(); i.onload = () => ok(i); i.onerror = ko; i.src = src; });
  // Image (dessin ou photo) → JPEG 512×512 ; sx, sy, cote : le carré pris dans la source
  const versJpeg = (img, sx, sy, cote) => {
    const c = document.createElement("canvas"); c.width = c.height = 512;
    const g = c.getContext("2d"); g.fillStyle = "#fff"; g.fillRect(0, 0, 512, 512);
    g.drawImage(img, sx, sy, cote, cote, 0, 0, 512, 512);
    return c.toDataURL("image/jpeg", 0.88).split(",")[1];
  };
  let catalogue = null;
  window.ArrAvatars = {
    ouvrir({base = "/avatars/", langue = "fr", nom = "", actuel = "", note = "", photo = true} = {}) {
      const T = TXT[langue] || TXT[String(langue).slice(0, 2)] || TXT.en;
      const lg = TXT[langue] ? langue : (TXT[String(langue).slice(0, 2)] ? String(langue).slice(0, 2) : "en");
      if (!document.getElementById("arrav-css")) document.head.append(el("style", {id: "arrav-css"}, CSS));
      return new Promise(resoudre => {
        const corps = el("div", {class: "arrav-corps"});
        const fermer = r => { fond.remove(); document.removeEventListener("keydown", clavier); resoudre(r); };
        const clavier = e => { if (e.key === "Escape") fermer(null); };
        const fond = el("div", {class: "arrav-fond", onclick: e => { if (e.target === fond) fermer(null); }},
          el("div", {class: "arrav-boite", role: "dialog", "aria-modal": "true", "aria-label": T.titre(nom)},
            el("div", {class: "arrav-tete"}, el("h2", {}, T.titre(nom)), el("button", {class: "arrav-x", type: "button", "aria-label": T.fermer, onclick: () => fermer(null)}, "✕")),
            corps));
        document.addEventListener("keydown", clavier);
        document.body.append(fond);
        const fichier = el("input", {type: "file", accept: "image/jpeg,image/png,image/webp,image/gif", hidden: "", onchange: () => {
          const f = fichier.files[0]; if (!f) return;
          // lue en « data: » (les pages n'autorisent pas les images « blob: »)
          const lecteur = new FileReader();
          lecteur.onload = () => charger(lecteur.result).then(recadrer).catch(() => galerie(T.illisible));
          lecteur.onerror = () => galerie(T.illisible);
          lecteur.readAsDataURL(f);
        }});
        // Recadrage de la photo : un carré (côté = petit côté / zoom), déplacé au doigt ou à la souris
        const recadrer = img => {
          const min = Math.min(img.naturalWidth, img.naturalHeight);
          let zoom = 1, cx = img.naturalWidth / 2, cy = img.naturalHeight / 2, glisse = null;
          const can = el("canvas", {width: 520, height: 520, "aria-label": T.recadrer});
          const borne = () => { const d = min / zoom / 2; cx = Math.min(Math.max(cx, d), img.naturalWidth - d); cy = Math.min(Math.max(cy, d), img.naturalHeight - d); };
          const dessiner = () => { borne(); const cote = min / zoom; const g = can.getContext("2d"); g.clearRect(0, 0, 520, 520); g.drawImage(img, cx - cote / 2, cy - cote / 2, cote, cote, 0, 0, 520, 520); };
          can.addEventListener("pointerdown", e => { glisse = {x: e.clientX, y: e.clientY, cx, cy}; can.setPointerCapture(e.pointerId); can.style.cursor = "grabbing"; });
          can.addEventListener("pointermove", e => { if (!glisse) return; const k = (min / zoom) / can.clientWidth; cx = glisse.cx - (e.clientX - glisse.x) * k; cy = glisse.cy - (e.clientY - glisse.y) * k; dessiner(); });
          const lacher = () => { glisse = null; can.style.cursor = "grab"; };
          can.addEventListener("pointerup", lacher); can.addEventListener("pointercancel", lacher);
          can.addEventListener("wheel", e => { e.preventDefault(); zoom = Math.min(4, Math.max(1, zoom * (e.deltaY < 0 ? 1.1 : 0.9))); curseur.value = zoom; dessiner(); }, {passive: false});
          const curseur = el("input", {type: "range", min: 1, max: 4, step: 0.01, value: 1, "aria-label": T.zoom, oninput: e => { zoom = +e.target.value; dessiner(); }});
          corps.replaceChildren(el("div", {class: "arrav-recadre"}, el("div", {}, T.recadrer), can, curseur,
            el("div", {class: "arrav-pied"}, el("button", {class: "arrav-btn", type: "button", onclick: () => galerie()}, T.autre),
              el("button", {class: "arrav-btn p", type: "button", onclick: () => { const cote = min / zoom; fermer({id: "photo", image: versJpeg(img, cx - cote / 2, cy - cote / 2, cote)}); }}, T.utiliser))));
          dessiner();
        };
        const galerie = erreur => {
          corps.replaceChildren(...[photo ? el("div", {}, el("button", {class: "arrav-btn p", type: "button", onclick: () => { fichier.value = ""; fichier.click(); }}, T.photo), fichier) : null,
            note ? el("p", {class: "arrav-note"}, "ℹ️ " + note) : null, erreur ? el("p", {class: "arrav-err"}, erreur) : null, el("p", {}, T.charge)].filter(Boolean));
          (catalogue ? Promise.resolve(catalogue) : fetch(base + "catalogue.json").then(r => r.json()).then(c => (catalogue = c))).then(cat => {
            corps.lastChild.remove();
            const sections = cat.map(c => el("section", {class: "arrav-cat", id: "arrav-" + c.id}, el("h3", {}, c.titre[lg] || c.titre.en),
              el("div", {class: "arrav-grille"}, c.avatars.map(a => el("button", {type: "button", title: a, "aria-label": a, "aria-current": a === actuel ? "true" : null,
                onclick: () => charger(base + a + ".svg").then(img => fermer({id: a, image: versJpeg(img, 0, 0, img.naturalWidth || 200)}))},
                el("img", {src: base + a + ".svg", alt: "", loading: "lazy", width: 76, height: 76}))))));
            const onglets = el("div", {class: "arrav-onglets"}, cat.map(c => el("button", {type: "button", "aria-pressed": "false", onclick: e => {
              onglets.querySelectorAll("button").forEach(b => b.setAttribute("aria-pressed", String(b === e.currentTarget)));
              corps.querySelector("#arrav-" + c.id).scrollIntoView({behavior: "smooth", block: "start"}); }}, c.titre[lg] || c.titre.en)));
            corps.append(onglets, ...sections);
          }).catch(() => { corps.lastChild.textContent = "⚠️"; });
        };
        galerie();
      });
    },
  };
})();

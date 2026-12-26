// Démo en ligne : la visite « Premiers pas », juste après l'installation (installation → connexion → Le Pont), d'un seul tenant.
// Lancée depuis l'accueil de la démo (lien ...?visite) ; tant qu'elle dure (le temps de l'onglet), une barre flottante
// montre l'étape en cours, mène à la suivante et permet d'en sortir. Sans visite en cours : rien ne s'affiche.
(() => {
  const CLE = "arrmada_visite";
  const q = new URLSearchParams(location.search);
  try {
    if (q.has("visite")) sessionStorage.setItem(CLE, "1");
    if (sessionStorage.getItem(CLE) !== "1") return;
  } catch (e) { return; }
  const m = document.cookie.match(/(?:^|;\s*)arrmada_lang=([a-z]+)/);
  const EN = m ? m[1] !== "fr" : !/^fr/i.test((navigator.languages && navigator.languages[0]) || navigator.language || "");
  const T = (fr, en) => EN ? en : fr;
  // Chemins relatifs à la page qui charge ce fichier (demo/… ou pont/demo/…)
  const ICI = (document.currentScript && document.currentScript.src) || "";
  const BASE = ICI.replace(/visite\.js(\?.*)?$/, "");
  const ETAPES = [
    {f: "assistant.html", url: BASE + "assistant.html", nom: T("Installation", "Installation"), ico: "🧙"},
    {f: "connexion.html", url: BASE + "connexion.html", nom: T("Connexion", "Sign-in"), ico: "🔑"},
    {f: "pont-demo.html", url: BASE + "../pont/demo/pont-demo.html", nom: T("Le Pont", "The Deck"), ico: "🧭"},
  ];
  const page = location.pathname.split("/").pop();
  const n = ETAPES.findIndex(e => e.f === page);
  if (n < 0) return;
  const st = document.createElement("style");
  st.textContent = `#visite{position:fixed;left:10px;right:10px;margin:0 auto;width:fit-content;bottom:14px;z-index:2147483000;display:flex;align-items:center;gap:6px;flex-wrap:wrap;justify-content:center;
background:rgba(15,20,40,.92);backdrop-filter:blur(8px);color:#eef2fb;border:1px solid rgba(147,197,253,.45);border-radius:99px;
padding:6px 8px 6px 14px;font:600 13px/1.3 system-ui,-apple-system,"Segoe UI",sans-serif;box-shadow:0 10px 30px rgba(0,0,0,.45)}
#visite .v-t{color:#a9c1ff;margin-right:2px}#visite a,#visite span.v-e{color:#eef2fb;text-decoration:none;padding:4px 9px;border-radius:99px;white-space:nowrap}
#visite a:hover{background:rgba(255,255,255,.12)}#visite .v-fait{opacity:.7}#visite .v-ici{background:#2f62cf}
#visite .v-sep{opacity:.45}#visite a.v-suiv{background:#16a34a}#visite a.v-suiv:hover{background:#15803d}#visite a.v-x{opacity:.75;padding:4px 8px}
@media (max-width:560px){#visite .v-t{display:none}#visite{border-radius:16px}}`;
  const b = document.createElement("nav");
  b.id = "visite"; b.setAttribute("aria-label", T("Visite de la démo", "Demo tour"));
  const etapes = ETAPES.map((e, i) => i === n ? `<span class="v-e v-ici" aria-current="step">${e.ico} ${i + 1}. ${e.nom}</span>`
    : `<a class="${i < n ? "v-fait" : ""}" href="${e.url}">${i < n ? "✓" : e.ico} ${i + 1}. ${e.nom}</a>`).join('<span class="v-sep">›</span>');
  const suite = n < ETAPES.length - 1
    ? `<a class="v-suiv" href="${ETAPES[n + 1].url}">${T("Étape suivante", "Next step")} →</a>`
    : `<span class="v-e">${T("🏁 Fin de la visite : à vous de jouer !", "🏁 End of the tour: your turn!")}</span>`;
  b.innerHTML = `<span class="v-t">${T("Premiers pas", "First steps")}</span>${etapes}${suite}`
    + `<a class="v-x" href="${BASE}index.html" title="${T("Quitter la visite (toutes les pages de la démo)", "Leave the tour (all demo pages)")}" aria-label="${T("Quitter la visite", "Leave the tour")}">✕</a>`;
  b.querySelector(".v-x").addEventListener("click", () => { try { sessionStorage.removeItem(CLE); } catch (e) {} });
  const poser = () => {   // place gardée en bas de la page : la barre ne cache jamais un bouton
    document.head.appendChild(st); document.body.appendChild(b);
    const marge = () => { document.body.style.paddingBottom = (b.offsetHeight + 28) + "px"; };
    marge(); addEventListener("resize", marge);
  };
  if (document.body) poser(); else document.addEventListener("DOMContentLoaded", poser);
})();

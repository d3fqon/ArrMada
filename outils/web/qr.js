// QR code (octets, correction M, versions 1 à 10) rendu en SVG : sans bibliothèque ni téléchargement.
const QR = (() => {
  const BLOCS = [null, [10, 1, 16, 0, 0], [16, 1, 28, 0, 0], [26, 1, 44, 0, 0], [18, 2, 32, 0, 0], [24, 2, 43, 0, 0], [16, 4, 27, 0, 0],
    [18, 4, 31, 0, 0], [22, 2, 38, 2, 39], [22, 3, 36, 2, 37], [26, 4, 43, 1, 44]];   // correction par bloc, blocs × octets
  const ALIGN = [null, [], [6, 18], [6, 22], [6, 26], [6, 30], [6, 34], [6, 22, 38], [6, 24, 42], [6, 26, 46], [6, 28, 50]];
  const EXP = new Array(512), LOG = new Array(256);
  for (let i = 0, x = 1; i < 255; i++) { EXP[i] = x; LOG[x] = i; x <<= 1; if (x & 256) x ^= 0x11d; }
  for (let i = 255; i < 512; i++) EXP[i] = EXP[i - 255];
  const mul = (a, b) => a && b ? EXP[LOG[a] + LOG[b]] : 0;
  function rs(data, n) {   // octets de correction Reed-Solomon
    let g = [1];
    for (let i = 0; i < n; i++) { const h = new Array(g.length + 1).fill(0); g.forEach((c, j) => { h[j] ^= c; h[j + 1] ^= mul(c, EXP[i]); }); g = h; }
    const r = new Array(n).fill(0);
    for (const d of data) { const f = d ^ r.shift(); r.push(0); for (let j = 0; j < n; j++) r[j] ^= mul(g[j + 1], f); }
    return r;
  }
  const MASQUES = [(x, y) => (x + y) % 2 === 0, (x, y) => y % 2 === 0, x => x % 3 === 0, (x, y) => (x + y) % 3 === 0,
    (x, y) => (Math.floor(x / 3) + Math.floor(y / 2)) % 2 === 0, (x, y) => x * y % 2 + x * y % 3 === 0,
    (x, y) => (x * y % 2 + x * y % 3) % 2 === 0, (x, y) => ((x + y) % 2 + x * y % 3) % 2 === 0];
  function matrice(texte) {
    const oct = Array.from(new TextEncoder().encode(texte));
    let v = 1;
    for (; v <= 10; v++) { const b = BLOCS[v]; if (12 + (v < 10 ? 8 : 16) + oct.length * 8 <= (b[1] * b[2] + b[3] * b[4]) * 8 + 8) break; }
    if (v > 10) return null;
    const [ec, n1, d1, n2, d2] = BLOCS[v], cap = n1 * d1 + n2 * d2, bits = [];
    const pousser = (val, n) => { for (let i = n - 1; i >= 0; i--) bits.push((val >>> i) & 1); };
    pousser(4, 4); pousser(oct.length, v < 10 ? 8 : 16); oct.forEach(o => pousser(o, 8));
    if (bits.length > cap * 8) return null;
    pousser(0, Math.min(4, cap * 8 - bits.length));
    while (bits.length % 8) bits.push(0);
    const don = [];
    for (let i = 0; i < bits.length; i += 8) don.push(parseInt(bits.slice(i, i + 8).join(""), 2));
    for (let p = 0; don.length < cap; p ^= 1) don.push(p ? 0x11 : 0xEC);
    const blocs = [], corr = [];
    for (let b = 0, k = 0; b < n1 + n2; b++) { const n = b < n1 ? d1 : d2; blocs.push(don.slice(k, k + n)); k += n; corr.push(rs(blocs[b], ec)); }
    const flux = [];
    for (let i = 0; i < Math.max(d1, d2); i++) blocs.forEach(bl => { if (i < bl.length) flux.push(bl[i]); });
    for (let i = 0; i < ec; i++) corr.forEach(c => flux.push(c[i]));
    const N = 17 + 4 * v, M = Array.from({length: N}, () => new Array(N).fill(0)), F = Array.from({length: N}, () => new Array(N).fill(false));
    const fixe = (x, y, val) => { M[y][x] = val ? 1 : 0; F[y][x] = true; };
    for (let i = 0; i < N; i++) { fixe(6, i, i % 2 === 0); fixe(i, 6, i % 2 === 0); }
    for (const [cx, cy] of [[3, 3], [N - 4, 3], [3, N - 4]])
      for (let dy = -4; dy <= 4; dy++) for (let dx = -4; dx <= 4; dx++) {
        const x = cx + dx, y = cy + dy, d = Math.max(Math.abs(dx), Math.abs(dy));
        if (x >= 0 && x < N && y >= 0 && y < N) fixe(x, y, d !== 2 && d !== 4);
      }
    const al = ALIGN[v], na = al.length;
    for (let i = 0; i < na; i++) for (let j = 0; j < na; j++) {
      if ((i === 0 && j === 0) || (i === 0 && j === na - 1) || (i === na - 1 && j === 0)) continue;
      for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) fixe(al[i] + dx, al[j] + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
    }
    const format = m => {
      const d = m;   // correction M : 00
      let r = d; for (let i = 0; i < 10; i++) r = (r << 1) ^ ((r >>> 9) * 0x537);
      const b = ((d << 10) | r) ^ 0x5412, bit = i => (b >>> i) & 1;
      for (let i = 0; i <= 5; i++) fixe(8, i, bit(i));
      fixe(8, 7, bit(6)); fixe(8, 8, bit(7)); fixe(7, 8, bit(8));
      for (let i = 9; i < 15; i++) fixe(14 - i, 8, bit(i));
      for (let i = 0; i < 8; i++) fixe(N - 1 - i, 8, bit(i));
      for (let i = 8; i < 15; i++) fixe(8, N - 15 + i, bit(i));
      fixe(8, N - 8, 1);
    };
    format(0);
    if (v >= 7) {
      let r = v; for (let i = 0; i < 12; i++) r = (r << 1) ^ ((r >>> 11) * 0x1F25);
      const b = (v << 12) | r;
      for (let i = 0; i < 18; i++) { const bit = (b >>> i) & 1, a = N - 11 + i % 3, c = Math.floor(i / 3); fixe(a, c, bit); fixe(c, a, bit); }
    }
    for (let i = 0, d = N - 1; d >= 1; d -= 2) {
      if (d === 6) d = 5;
      for (let k = 0; k < N; k++) for (let j = 0; j < 2; j++) {
        const x = d - j, y = ((d + 1) & 2) === 0 ? N - 1 - k : k;
        if (!F[y][x] && i < flux.length * 8) { M[y][x] = (flux[i >>> 3] >>> (7 - (i & 7))) & 1; i++; }
      }
    }
    // Masque : le moins pénalisé (longues séries, carrés 2×2, déséquilibre clair/foncé)
    let meilleur = null, score = Infinity;
    for (let m = 0; m < 8; m++) {
      const T = M.map((l, y) => l.map((c, x) => F[y][x] ? c : c ^ (MASQUES[m](x, y) ? 1 : 0)));
      let p = 0, noirs = 0;
      for (let y = 0; y < N; y++) for (let s = 0; s < 2; s++) {
        let run = 1;
        for (let x = 1; x <= N; x++) {
          const a = s ? T[x - 1]?.[y] : T[y][x - 1], b = x < N ? (s ? T[x][y] : T[y][x]) : -1;
          if (a === b) run++; else { if (run >= 5) p += run - 2; run = 1; }
        }
      }
      for (let y = 0; y < N - 1; y++) for (let x = 0; x < N - 1; x++) { const c = T[y][x]; if (c === T[y][x + 1] && c === T[y + 1][x] && c === T[y + 1][x + 1]) p += 3; }
      T.forEach(l => l.forEach(c => { noirs += c; }));
      p += Math.floor(Math.abs(noirs * 20 - N * N * 10) / (N * N)) * 10;
      if (p < score) { score = p; meilleur = [m, T]; }
    }
    const [m, T] = meilleur;
    T.forEach((l, y) => l.forEach((c, x) => { M[y][x] = c; }));
    format(m);
    return M;
  }
  return texte => {   // SVG (marge de 4 modules), ou "" si le texte est trop long
    const M = matrice(texte); if (!M) return "";
    const N = M.length; let d = "";
    M.forEach((l, y) => l.forEach((c, x) => { if (c) d += `M${x + 4},${y + 4}h1v1h-1z`; }));
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${N + 8} ${N + 8}" shape-rendering="crispEdges"><rect width="100%" height="100%" fill="#fff"/><path d="${d}" fill="#000"/></svg>`;
  };
})();
// Lien d'abonnement de l'appli ntfy (Android) : « sujet » ou « https://serveur/sujet »
const lienNtfy = v => { v = String(v || "").trim().replace(/\/+$/, ""); if (!v) return "";
  const m = v.match(/^(https?):\/\/([^/]+)\/(.+)$/); return m ? `ntfy://${m[2]}/${m[3]}${m[1] === "http" ? "?secure=false" : ""}` : `ntfy://ntfy.sh/${v}`; };
const sujetNtfy = v => String(v || "").trim().replace(/\/+$/, "").replace(/^https?:\/\/[^/]+\//, "");   // ce que l'appli demande
// Copie dans le presse-papiers, aussi en http sur le réseau local (pas d'API presse-papiers) et sur iPhone : même
// méthode que le bandeau de l'accueil classique. Dernier recours : le texte s'affiche, prêt à copier à la main.
function copierTexte(v, fait) {
  const secours = () => {
    const t = document.createElement("textarea"), c = x => { x.clipboardData.setData("text/plain", v); x.preventDefault(); }; let ok = false;
    t.value = v; t.setAttribute("readonly", "");
    t.style.cssText = "position:fixed;top:0;left:0;width:2em;height:2em;padding:0;border:0;outline:0;background:transparent;color:transparent;font-size:16px";
    document.body.appendChild(t); t.focus({preventScroll: true}); t.select(); t.setSelectionRange(0, v.length);
    document.addEventListener("copy", c); try { ok = document.execCommand("copy"); } catch (_) {} document.removeEventListener("copy", c); t.remove();
    ok ? fait() : window.prompt("📋", v);
  };
  const n = window.isSecureContext ? navigator.clipboard : null; n ? n.writeText(v).then(fait, secours) : secours();
}
function boutonCopie(b, v, copie) {   // comme le bandeau de l'accueil classique : « ✓ copié » en vert une seconde et demie
  b.dataset.ok = copie; b.onclick = () => copierTexte(v, () => { b.classList.add("copie"); setTimeout(() => b.classList.remove("copie"), 1500); });
  b.onkeydown = e => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); b.click(); } };
}

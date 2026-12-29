#!/usr/bin/env python3
# Généré par __SCRIPT__ : partage de la place entre films, séries, musique et livres (QUOTAS_ACTIFS).
# Lancé par cleanup-by-space.sh (toutes les 2 h, et boutons « Aperçu » / « Lancer le ménage » de l'onglet Stockage).
#   1. mesure la place de chaque sorte (Radarr, Sonarr, dossiers musique et livres) et son quota permis : reglages/quotas.json ;
#   2. QUOTA_ECONOME : à 90 % de son quota, ce qui n'est pas encore téléchargé passe en qualité légère (films, séries :
#      profil « __ECO__ » ; musique : profil MP3) ; retour à la normale sous 75 %, seulement pour ce que ce script a changé ;
#   3. --menage, disque au-delà du seuil du ménage : retire dans les séries et la musique qui dépassent leur quota (les
#      films : cleanup-by-space.sh, d'après quotas.json).
# Options : --menage ; --essai (rien n'est supprimé) ; --apercu (ni suppression ni changement de profil) ;
#   --candidats FICHIER (une ligne JSON par élément retenu) ; --deja OCTETS (déjà libéré par le ménage, en essai).
# Dernière ligne de sortie : octets libérés. « quotas.py etat » : résumé lisible, sans rien changer.
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=cleanup-by-space.service
import datetime, json, os, sqlite3, stat, sys, time, urllib.parse, urllib.request

ENV, MEDIA, SORTIE, ETAT = "__ENV__", "__MEDIA__", "__SORTIE__", "__ETAT__"
NAS_SEUL, NAS_PLACE = "__NAS_SEUL__" == "true", int("__NAS_PLACE__" or 0)
NAVIDROME_DB, SUIVIS, ALERTE = "__NAVIDROME_DB__", "__SUIVIS__", "__ALERTE__"
PROFIL, ECO, FLAC, MP3 = "__PROFIL__", "__ECO__", "ArrMada FLAC", "ArrMada MP3"
RADARR, SONARR, LIDARR = "http://127.0.0.1:7878/api/v3", "http://127.0.0.1:8989/api/v3", "http://127.0.0.1:8686/api/v1"
JELLYFIN = "http://127.0.0.1:8096"
GO = 1000 ** 3
TYPES = [("films", "🎬", "films", "QUOTA_FILMS"), ("series", "📺", "séries", "QUOTA_SERIES"),
         ("musique", "🎵", "musique", "QUOTA_MUSIQUE"), ("livres", "📖", "livres", "QUOTA_LIVRES")]
PARTS = {"QUOTA_FILMS": 35, "QUOTA_SERIES": 35, "QUOTA_MUSIQUE": 13, "QUOTA_LIVRES": 2}   # défauts du script
maintenant = datetime.datetime.now(datetime.timezone.utc)

cles = {}
for l in open(ENV, encoding="utf-8"):
    k, s, v = l.rstrip("\n").partition("=")
    if s: cles[k] = v
oui = lambda k, d="true": cles.get(k, d) == "true"
def nombre(k, d):
    try: return int(float(str(cles.get(k, d)).replace(",", ".")))
    except ValueError: return d

args, CANDIDATS, DEJA = sys.argv[1:], None, 0
if "--candidats" in args: CANDIDATS = args[args.index("--candidats") + 1]
if "--deja" in args: DEJA = int(args[args.index("--deja") + 1] or 0)
ETAT_SEUL, APERCU = args[:1] == ["etat"], "--apercu" in args
ESSAI = "--essai" in args or APERCU or ETAT_SEUL
MENAGE = "--menage" in args and not ETAT_SEUL
SEUIL, CIBLE = nombre("CLEANUP_THRESHOLD_PERCENT", 85), nombre("CLEANUP_TARGET_PERCENT", 75)
JAMAIS_VU, MIN_VU, MAX_PAR_SORTE = nombre("CLEANUP_UNWATCHED_DAYS", 90), max(30, nombre("CLEANUP_MIN_AGE_DAYS", 30)), nombre("CLEANUP_MAX_DELETIONS", 5)
MUSIQUE_JOURS = max(90, JAMAIS_VU)


def dire(m):
    print(f"[quotas] {m}", file=sys.stderr, flush=True)


def api(url, cle, methode="GET", corps=None):
    donnees = json.dumps(corps).encode() if corps is not None else None
    req = urllib.request.Request(url, data=donnees, method=methode, headers={"X-Api-Key": cle, "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=120) as r:
        b = r.read()
    return json.loads(b) if b else None


radarr = lambda c, m="GET", b=None: api(RADARR + c, cles.get("RADARR_API_KEY", ""), m, b)
sonarr = lambda c, m="GET", b=None: api(SONARR + c, cles.get("SONARR_API_KEY", ""), m, b)
lidarr = lambda c, m="GET", b=None: api(LIDARR + c, cles.get("LIDARR_API_KEY", ""), m, b)


def jellyfin(chemin, **params):
    req = urllib.request.Request(f"{JELLYFIN}{chemin}?{urllib.parse.urlencode(params)}",
                                 headers={"Authorization": f'MediaBrowser Token="{cles.get("JELLYFIN_API_KEY", "")}"'})
    with urllib.request.urlopen(req, timeout=120) as r:
        return json.loads(r.read())


def date(s):
    try: return datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
    except (AttributeError, ValueError): return None


def jours(d):
    return (maintenant - d).days if d else 10 ** 4


def essayer(f, defaut=None):
    try: return f()
    except Exception as e:
        dire(f"injoignable ou réponse inattendue ({e})"); return defaut


def taille_dossier(d):
    """Octets des fichiers sous d, sans suivre les liens ni entrer dans un autre disque (collection du NAS)."""
    total = 0
    for racine, dossiers, fichiers in os.walk(d):
        dossiers[:] = [x for x in dossiers if not os.path.islink(os.path.join(racine, x)) and not os.path.ismount(os.path.join(racine, x))
                       and not (racine == d and x == "NAS")]
        for f in fichiers:
            try: st = os.lstat(os.path.join(racine, f))
            except OSError: continue
            if stat.S_ISREG(st.st_mode): total += st.st_size
    return total


# ── 1. Mesure ────────────────────────────────────────────────────────────────────────────────────────────────────
films = essayer(lambda: radarr("/movie"))
series = essayer(lambda: sonarr("/series"))
octets = {"films": sum(m.get("sizeOnDisk", 0) for m in films) if films is not None else None,
          "series": sum((s.get("statistics") or {}).get("sizeOnDisk", 0) for s in series) if series is not None else None,
          "musique": taille_dossier(os.path.join(MEDIA, "musique")), "livres": taille_dossier(os.path.join(MEDIA, "livres"))}
st = os.statvfs(MEDIA)
if NAS_SEUL and NAS_PLACE > 0:
    capacite, utilise = NAS_PLACE * GO, sum(v or 0 for v in octets.values())
else:
    capacite, utilise = st.f_blocks * st.f_frsize, (st.f_blocks - st.f_bfree) * st.f_frsize
libre_df = st.f_bavail * st.f_frsize


def occupation(libere=0):
    """% occupé, calculé comme df (arrondi au-dessus) ; libere : place déjà rendue (simulée en essai)."""
    u = max(0, utilise - (libere + DEJA if ESSAI else 0))
    if NAS_SEUL and NAS_PLACE > 0: return -(-u * 100 // capacite)
    return -(-u * 100 // max(1, u + libre_df + (libere + DEJA if ESSAI else 0)))


unite = "Go" if cles.get("QUOTAS_UNITE") == "Go" else "%"
quota = {t: (nombre(k, PARTS[k]) * GO if unite == "Go" else capacite * nombre(k, PARTS[k]) // 100) for t, _, _, k in TYPES}
try: etat = json.load(open(ETAT, encoding="utf-8"))
except (OSError, ValueError): etat = {}
for t in ("films", "series", "musique"): etat.setdefault(t, {"actif": False, "ids": []})


# ── 2. Qualité plus légère à l'approche du quota ───────────────────────────────────────────────────────────────
def profils(f):
    return {p["name"]: p["id"] for p in f("/qualityprofile")}


def econome(t, actif):
    """Passe en qualité légère ce qui n'a encore aucun fichier (actif), ou rend la qualité normale à ce qui a été changé."""
    e = etat[t]
    if t == "films":
        f, objets, editeur, champ, normal, leger = radarr, films, "/movie/editor", "movieIds", PROFIL, ECO
        vide = lambda o: not o.get("hasFile") and o.get("monitored")
    elif t == "series":
        f, objets, editeur, champ, normal, leger = sonarr, series, "/series/editor", "seriesIds", PROFIL, ECO
        vide = lambda o: (o.get("statistics") or {}).get("episodeFileCount", 0) == 0
    else:
        f, editeur, champ, normal, leger = lidarr, "/artist/editor", "artistIds", FLAC, MP3
        objets = essayer(lambda: lidarr("/artist"))
        vide = lambda o: (o.get("statistics") or {}).get("trackFileCount", 0) == 0
    if objets is None: return
    p = essayer(lambda: profils(f), {})
    if normal not in p or leger not in p: return   # profil absent (déjà en qualité DVD, ou musique sans FLAC) : rien à faire
    if actif:
        ids = [o["id"] for o in objets if vide(o) and o.get("qualityProfileId") == p[normal]]
        if ids and essayer(lambda: f(editeur, "PUT", {champ: ids, "qualityProfileId": p[leger]}), False) is not False:
            e["ids"] = sorted(set(e["ids"]) | set(ids))
            dire(f"{t} : {len(ids)} élément(s) pas encore téléchargé(s) passé(s) en qualité légère « {leger} »")
    else:
        par_id = {o["id"]: o for o in objets}
        ids = [i for i in e["ids"] if i in par_id and vide(par_id[i]) and par_id[i].get("qualityProfileId") == p[leger]]
        if ids and essayer(lambda: f(editeur, "PUT", {champ: ids, "qualityProfileId": p[normal]}), False) is False:
            return   # appli qui refuse ou ne répond pas : la liste est gardée, nouvel essai au prochain passage
        if ids: dire(f"{t} : {len(ids)} élément(s) rendu(s) à la qualité normale « {normal} »")
        e["ids"] = []   # ce qui a été téléchargé entre-temps garde sa qualité légère (sinon il serait retéléchargé)


if not APERCU and not ETAT_SEUL:
    for t in ("films", "series", "musique"):
        e, o, q = etat[t], octets[t], quota[t]
        if o is None: continue
        # quotas coupés, quota à 0, qualité légère ou téléchargements décochés : retour à la qualité normale
        voulu = oui("QUOTAS_ACTIFS") and q > 0 and oui("QUOTA_ECONOME") and oui("TELECHARGEMENTS") and (o >= q * 0.9 or (e["actif"] and o >= q * 0.75))
        if voulu or e["actif"] or e["ids"]:   # e["ids"] : un retour à la qualité normale encore à faire (appli injoignable)
            econome(t, voulu)
        if voulu != e["actif"]:
            dire(f"{t} : {o / GO:.0f} Go pour {q / GO:.0f} Go permis, qualité {'légère' if voulu else 'normale'} pour la suite")
        e["actif"] = voulu

if not oui("QUOTAS_ACTIFS"):   # quotas coupés : seulement le retour à la qualité normale ci-dessus, ni ménage ni bilan
    if not APERCU:
        try:
            with open(ETAT + ".tmp", "w", encoding="utf-8") as f: json.dump(etat, f)
            os.replace(ETAT + ".tmp", ETAT)
        except OSError as x: dire(f"état non enregistré : {x}")
    print(0); sys.exit(0)

# ── 3. Ménage dans les sortes qui dépassent leur quota ────────────────────────────────────────────────────────────
libere, partis, sans_issue = 0, [], []


def noter(t, titre, raison, taille):
    global libere
    libere += taille; octets[t] -= taille
    partis.append({"titre": titre, "raison": raison, "octets": taille, "type": t})
    dire(f"{'[ESSAI] partirait' if ESSAI else 'supprimé'} ({raison}) : {titre} ({taille / GO:.1f} Go)")


def candidats_series():
    utilisateurs = [u["Id"] for u in jellyfin("/Users")]
    tvdb_de, saisons = {}, {}
    for u in utilisateurs:   # tous : un profil limité (enfant) ne voit pas toutes les bibliothèques
        for it in jellyfin("/Items", userId=u, IncludeItemTypes="Series", Recursive="true", Fields="ProviderIds").get("Items", []):
            t = (it.get("ProviderIds") or {}).get("Tvdb")
            if t and str(t).isdigit(): tvdb_de[it["Id"]] = int(t)
    connues = set(tvdb_de.values())
    for u in utilisateurs:
        for ep in jellyfin("/Items", userId=u, IncludeItemTypes="Episode", Recursive="true").get("Items", []):
            t, n = tvdb_de.get(ep.get("SeriesId")), ep.get("ParentIndexNumber")
            if t is None or n is None: continue
            x = saisons.setdefault((t, n), {"eps": set(), "vus": set(), "dernier": None})
            x["eps"].add(ep["Id"])
            ud = ep.get("UserData") or {}
            if ud.get("Played") or ud.get("PlayCount", 0) > 0:
                x["vus"].add(ep["Id"]); d = date(ud.get("LastPlayedDate")) or maintenant   # vu, sans date connue : on garde
                if d and (x["dernier"] is None or d > x["dernier"]): x["dernier"] = d
    classique = next((g["id"] for g in sonarr("/tag") if g["label"] == "classique"), None)
    out = []
    for s in series:
        taille = (s.get("statistics") or {}).get("sizeOnDisk", 0)
        if not taille or (classique is not None and classique in s.get("tags", [])): continue
        if s.get("tvdbId") not in connues: continue   # inconnue de Jellyfin : impossible de savoir si elle est regardée
        siennes = {n: v for (t, n), v in saisons.items() if t == s.get("tvdbId")}
        if not any(v["vus"] for v in siennes.values()):
            age = jours(date(s.get("added")))
            if age >= JAMAIS_VU: out.append((0, -age, s, None, taille, f"jamais commencée, arrivée il y a {age} j"))
            continue
        derniere = max((se["seasonNumber"] for se in s.get("seasons", [])), default=0)
        for se in s.get("seasons", []):
            n, ts = se["seasonNumber"], (se.get("statistics") or {}).get("sizeOnDisk", 0)
            v = siennes.get(n)
            if not ts or not v or v["vus"] != v["eps"]: continue
            if n == derniere and s.get("status") != "ended": continue   # saison en cours de diffusion
            j = jours(v["dernier"])
            if j >= MIN_VU: out.append((1, -j, s, n, ts, f"saison {n} vue en entier, la dernière fois il y a {j} j"))
    return sorted(out, key=lambda c: (c[0], c[1]))


def retirer_serie(c):
    _, _, s, n, taille, raison = c
    titre = s["title"] if n is None else f"{s['title']} (saison {n})"
    if not ESSAI:
        if n is None:
            sonarr(f"/series/{s['id']}?deleteFiles=true&addImportListExclusion=true", "DELETE")
        else:
            complet = sonarr(f"/series/{s['id']}")
            for se in complet.get("seasons", []):
                if se["seasonNumber"] == n: se["monitored"] = False
            sonarr(f"/series/{s['id']}", "PUT", complet)   # plus surveillée d'abord : elle ne revient pas toute seule
            ids = [f["id"] for f in sonarr(f"/episodefile?seriesId={s['id']}") if f.get("seasonNumber") == n]
            if ids: sonarr("/episodefile/bulk", "DELETE", {"episodeFileIds": ids})
    noter("series", "📺 " + titre, raison, taille)


def ecoutes_par_dossier():
    """Lectures cumulées (tous profils Navidrome) par dossier d'album, chemins relatifs au dossier musique."""
    c = sqlite3.connect(f"file:{NAVIDROME_DB}?mode=ro", uri=True, timeout=30)
    par = {}
    req = ("SELECT mf.path, a.play_count FROM media_file mf JOIN annotation a ON a.item_id = mf.id AND a.item_type = 'media_file'"
           " UNION ALL SELECT mf.path, a.play_count FROM media_file mf JOIN annotation a ON a.item_id = mf.album_id AND a.item_type = 'album'")
    for chemin, n in c.execute(req):
        if n: par[os.path.dirname(chemin)] = par.get(os.path.dirname(chemin), 0) + n
    c.close()
    return par


def candidats_musique():
    try: suivis = {l.strip().casefold() for l in open(SUIVIS, encoding="utf-8") if l.strip()}
    except OSError: suivis = set()
    ecoutes = ecoutes_par_dossier()
    artistes = {a["id"]: a for a in lidarr("/artist")}
    classique = next((g["id"] for g in lidarr("/tag") if g["label"] == "classique"), None)
    out = []
    for al in lidarr("/album"):
        taille = (al.get("statistics") or {}).get("sizeOnDisk", 0)
        a = artistes.get(al.get("artistId"))
        if not taille or not a or a.get("artistName", "").casefold() in suivis: continue
        if classique is not None and classique in a.get("tags", []): continue
        fichiers = lidarr(f"/trackfile?albumId={al['id']}")
        if not fichiers: continue
        age = min(jours(date(f.get("dateAdded"))) for f in fichiers)
        if age < MUSIQUE_JOURS: continue
        dossiers = {os.path.dirname(f["path"].split("/data/musique/", 1)[-1]) for f in fichiers}
        if any(ecoutes.get(d) for d in dossiers): continue
        out.append((-age, al, a, [f["id"] for f in fichiers], taille, f"jamais écouté, arrivé il y a {age} j"))
    return sorted(out, key=lambda c: c[0])


def retirer_album(c):
    _, al, a, ids, taille, raison = c
    if not ESSAI:
        lidarr("/album/monitor", "PUT", {"albumIds": [al["id"]], "monitored": False})
        lidarr("/trackfile/bulk", "DELETE", {"trackFileIds": ids})
    noter("musique", f"🎵 {a.get('artistName', '?')} — {al.get('title', '?')}", raison, taille)


usage = occupation()
if MENAGE and oui("QUOTAS_ACTIFS") and usage >= SEUIL:
    sortes = [(t, octets[t] / quota[t]) for t in ("series", "musique")
              if octets[t] is not None and quota[t] > 0 and octets[t] > quota[t] and oui("QUOTA_MENAGE_" + t.upper())]
    for t, _ in sorted(sortes, key=lambda x: -x[1]):
        dire(f"{t} : {octets[t] / GO:.0f} Go pour {quota[t] / GO:.0f} Go permis, disque à {usage} % : ménage de cette sorte")
        liste = essayer(candidats_series if t == "series" else candidats_musique, [])
        n = 0
        for c in liste:
            if octets[t] <= quota[t] * 0.9 or occupation(libere) < CIBLE or n >= MAX_PAR_SORTE: break
            if essayer(lambda: (retirer_serie if t == "series" else retirer_album)(c) or True, False): n += 1
        if n == 0: sans_issue.append(t)
    if sans_issue and not ESSAI:
        rappel = ETAT + ".alerte"
        if not os.path.exists(rappel) or time.time() - os.path.getmtime(rappel) > 86400:   # une alerte par jour au plus
            open(rappel, "w").close()
            noms = " et ".join({"series": "les séries", "musique": "la musique"}[t] for t in sans_issue)
            os.system(f'"{ALERTE}" "disque presque plein" "Disque à {usage} % : {noms} dépasse(nt) leur quota, mais rien n\'est à retirer '
                      f'(tout est regardé ou récent). Agrandir la place ou faire le tri à la main (page Réglages, onglet Stockage)." 4 >/dev/null 2>&1')

# ── Sorties ──────────────────────────────────────────────────────────────────────────────────────────────────────
if CANDIDATS and partis:
    with open(CANDIDATS, "a", encoding="utf-8") as f:
        for p in partis: f.write(json.dumps(p, ensure_ascii=False) + "\n")
resume = {"date": int(time.time()), "actif": oui("QUOTAS_ACTIFS"), "unite": unite, "capacite": capacite, "usage": occupation(libere),
          "seuil": SEUIL, "types": {t: {"octets": octets[t], "quota": quota[t], "part": nombre(k, PARTS[k]), "econome": etat.get(t, {}).get("actif", False),
                                         "menage": t != "livres" and oui("QUOTA_MENAGE_" + t.upper())} for t, _, _, k in TYPES}}
if ETAT_SEUL:
    print(f"Disque des médias : {resume['usage']} % de {capacite / GO:.0f} Go (ménage au-delà de {SEUIL} %)")
    for t, ic, nom, k in TYPES:
        o, q = octets[t], quota[t]
        print(f"  {ic} {nom} : {'?' if o is None else f'{o / GO:.1f}'} Go pour {q / GO:.0f} Go permis ({nombre(k, PARTS[k])} {unite})"
              + (" · qualité légère" if resume['types'][t]['econome'] else ""))
    sys.exit(0)
if not APERCU:
    try:
        with open(ETAT + ".tmp", "w", encoding="utf-8") as f: json.dump(etat, f)
        os.replace(ETAT + ".tmp", ETAT)
    except OSError as e: dire(f"état non enregistré : {e}")
try:
    with open(SORTIE + ".tmp", "w", encoding="utf-8") as f: json.dump(resume, f, ensure_ascii=False)
    os.chmod(SORTIE + ".tmp", 0o644); os.replace(SORTIE + ".tmp", SORTIE)
except OSError as e: dire(f"{SORTIE} non écrit : {e}")
print(libere)

#!/usr/bin/env python3
# Généré par __SCRIPT__ : copies orphelines et fichiers illisibles, à chaque passage du ménage (cleanup-by-space).
#  1. Copies orphelines : ce qui occupe downloads sans être dans la bibliothèque. Torrent terminé dont aucun fichier n'a
#     de lien vers la bibliothèque (film retiré par le ménage, épisode ou album retiré par les quotas, meilleure version
#     arrivée), import bloqué ou en échec dans la file de Radarr, Sonarr ou Lidarr, fichier qu'aucun torrent ne tient plus.
#     D'abord, remonter dans la bibliothèque (import manuel : l'appli reconnaît le film, l'épisode ou l'album qu'elle
#     attend) ; sinon, ou si c'est déjà tenté sans succès, retiré avec ses fichiers. Jamais avant la fin du partage
#     minimum d'un tracker privé (liste écrite par partage-ratio : torrents.tsv), ni une copie de la réserve d'archive.
#  2. Fichiers illisibles : chaque fichier vidéo ou audio de la bibliothèque est lu une fois (ffprobe), puis de nouveau
#     s'il change ; illisible (vide, coupé, en-tête cassé) deux passages de suite : retiré par son appli, qui en cherche
#     une autre version (téléchargements actifs). Un fichier qu'aucune appli ne suit est seulement signalé.
# Usage : orphelins.py [--essai] [--sans-copies] [--sans-verif]   Bilan : reglages/orphelins.json ; dernière ligne de la
# sortie : octets rendus au disque (lue par le ménage).
import json, os, re, shutil, subprocess, sys, time, urllib.parse, urllib.request

MEDIA = "__MEDIA__"
BASE = "__BASE__"
DL = os.path.join(MEDIA, "downloads")
ESSAI = "--essai" in sys.argv
COPIES = "--sans-copies" not in sys.argv
VERIF = "--sans-verif" not in sys.argv
CHERCHER = os.environ.get("TELECHARGEMENTS", "true") == "true"
ETAT_F = os.path.join(BASE, "reglages", "orphelins-etat.json")
SORTIE = os.path.join(BASE, "reglages", "orphelins.json")
TSV = os.path.join(BASE, "reglages", "torrents.tsv")
DELAI = 6 * 3600                  # terminé depuis 6 h (l'appli a eu le temps d'importer)
DELAI_LIBRE = 24 * 3600           # fichier sans torrent : pas touché depuis un jour
VERIF_MAX, VERIF_S = 400, 900     # fichiers lus par passage, et temps maximal
EXT_V = {".mkv", ".mp4", ".avi", ".m4v", ".mov", ".ts", ".webm", ".wmv", ".mpg", ".mpeg"}
EXT_A = {".flac", ".mp3", ".m4a", ".ogg", ".opus", ".wav", ".aac", ".wma", ".alac"}
EXT_T = {".!qb", ".part", ".partial", ".tmp"}   # restes d'un téléchargement interrompu
CATS = re.compile(r"^(tv-)?(radarr|sonarr|lidarr)")


def log(m): print("[orphelins] " + m, file=sys.stderr, flush=True)


ENV = {}
try:
    for l in open(os.path.join(BASE, ".env.generated")):
        k, _, v = l.rstrip("\n").partition("=")
        ENV[k] = v
except OSError: pass
APPS = {"radarr": ("http://127.0.0.1:7878/api/v3", ENV.get("RADARR_API_KEY", "")),
        "sonarr": ("http://127.0.0.1:8989/api/v3", ENV.get("SONARR_API_KEY", "")),
        "lidarr": ("http://127.0.0.1:8686/api/v1", ENV.get("LIDARR_API_KEY", ""))}


def api(app, chemin, donnees=None, methode=None):
    u, k = APPS[app]
    if not k: raise OSError(app + " : pas de clé")
    req = urllib.request.Request(u + chemin, data=None if donnees is None else json.dumps(donnees).encode(), method=methode,
                                 headers={"X-Api-Key": k, "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as r:
        b = r.read()
        return json.loads(b) if b.strip() else None


def installee(app):
    """L'appli fait-elle partie du navire ? (compose) Une appli installée mais injoignable peut attendre ce fichier."""
    try: return re.search(rf"^  {app}:\s*$", open(os.path.join(BASE, "docker-compose.yml")).read(), re.M) is not None
    except OSError: return True


def joignable(app):
    try: api(app, "/system/status"); return True
    except Exception: return False


QB_IP = None
def qb(chemin, donnees=None):
    global QB_IP
    if QB_IP is None:
        QB_IP = subprocess.run(["podman", "inspect", "-f", "{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}", "gluetun"],
                               capture_output=True, text=True).stdout.strip()
    if not QB_IP: raise OSError("qBittorrent injoignable")
    cmd = ["podman", "unshare", "--rootless-netns", "curl", "-sf", "-m", "60"] + (["--data", donnees] if donnees else [])
    r = subprocess.run(cmd + [f"http://{QB_IP}:8080/api/v2/{chemin}"], capture_output=True, text=True)
    if r.returncode: raise OSError("qBittorrent injoignable")
    return json.loads(r.stdout) if r.stdout.strip() else None


def hote(p): return MEDIA + p[len("/data"):] if p and p.startswith("/data/") else None
def appli(p): return "/data" + p[len(MEDIA):]


def fichiers(p):
    if os.path.isfile(p): yield p; return
    for r, ds, fs in os.walk(p):
        for f in fs: yield os.path.join(r, f)


def plus_gros(p):
    best = (-1, None)
    for f in fichiers(p):
        try: s = os.lstat(f).st_size
        except OSError: continue
        if s > best[0]: best = (s, f)
    return best[1]


def lie(p):
    f = plus_gros(p)
    try: return f is not None and os.stat(f).st_nlink > 1
    except OSError: return True   # illisible en ce moment : dans le doute, pas une copie orpheline


def taille(p):
    t = 0
    for f in fichiers(p):
        try: t += os.lstat(f).st_blocks * 512   # place réelle (qBittorrent réserve parfois sans écrire)
        except OSError: pass
    return t


def recent(p, delai):
    try:
        m = max([os.lstat(p).st_mtime] + [os.lstat(f).st_mtime for f in fichiers(p)])
    except (OSError, ValueError): return True
    return time.time() - m < delai


def nature(p):
    ext = {os.path.splitext(f)[1].lower() for f in fichiers(p)}
    return ["lidarr"] if ext & EXT_A and not ext & EXT_V else ["radarr", "sonarr"]


def importer(app, q):
    """Import manuel : les fichiers que l'appli reconnaît (film, épisodes, album attendus), sans refus définitif."""
    try: items = api(app, "/manualimport?" + urllib.parse.urlencode(dict(q, filterExistingFiles="true"))) or []
    except Exception as x: log(f"{app} : import impossible à préparer ({x})"); return None
    ok = []
    for it in items:
        if any(r.get("type") == "permanent" for r in it.get("rejections") or []): continue
        base = {"path": it["path"], "quality": it.get("quality"), "downloadId": it.get("downloadId"), "indexerFlags": it.get("indexerFlags", 0)}
        if app == "radarr" and it.get("movie"):
            ok.append(dict(base, movieId=it["movie"]["id"], languages=it.get("languages") or [], releaseGroup=it.get("releaseGroup")))
        elif app == "sonarr" and it.get("series") and it.get("episodes"):
            ok.append(dict(base, seriesId=it["series"]["id"], episodeIds=[e["id"] for e in it["episodes"]], languages=it.get("languages") or [],
                           releaseGroup=it.get("releaseGroup"), releaseType=it.get("releaseType", "singleEpisode")))
        elif app == "lidarr" and it.get("artist") and it.get("album") and it.get("tracks"):
            ok.append(dict(base, artistId=it["artist"]["id"], albumId=it["album"]["id"], albumReleaseId=it.get("albumReleaseId"),
                           trackIds=[t["id"] for t in it["tracks"]], disableReleaseSwitching=False))
    if ok and not ESSAI:
        try: api(app, "/command", {"name": "ManualImport", "files": ok, "importMode": "copy"}, "POST")
        except Exception as x: log(f"{app} : import refusé ({x})"); return None
    return len(ok)


def etat():
    try: return json.load(open(ETAT_F))
    except (OSError, ValueError): return {}


def copies(e, bilan):
    """Copies orphelines. Rend les octets libérés."""
    tent = e.setdefault("tentatives", {})
    try: torrents = qb("torrents/info") or []
    except OSError as x: log(f"{x} : copies orphelines non vérifiées."); return 0
    try: vide = not os.listdir(DL)
    except OSError: vide = True
    if torrents and vide:   # disque des téléchargements pas monté : tout paraîtrait orphelin
        log("dossier des téléchargements vide ou illisible alors que qBittorrent a des torrents : rien n'est examiné."); return 0
    garder = {}
    try:
        for l in open(TSV):
            c = l.rstrip("\n").split("\t")
            if len(c) >= 2: garder[c[0]] = c[1] == "1"
    except OSError: pass
    ok = {a: joignable(a) for a in APPS}
    files = {}
    for a in APPS:
        if not ok[a]: continue
        try: files[a] = {r["downloadId"].lower(): r for r in (api(a, "/queue?pageSize=5000") or {}).get("records", []) if r.get("downloadId")}
        except Exception: ok[a] = False
    now, libere, vus = time.time(), 0, set()
    cands = []   # (clé, nom, chemin machine, applis à essayer, hash, file (appli, id), à garder)
    for t in torrents:
        p = hote(t.get("content_path", ""))
        if p and p.startswith(DL + "/"): vus.add(p[len(DL) + 1:].split("/")[0])
        m = CATS.match(t.get("category") or "")
        if not m or not p or t.get("progress") != 1 or not 0 < t.get("completion_on", 0) < now - DELAI: continue
        app = m.group(2)
        if not ok[app]: continue
        q = files[app].get(t["hash"])
        if q and q.get("trackedDownloadState") not in ("importBlocked", "importFailed"): continue   # import en cours
        if lie(p): continue
        cands.append((t["hash"], t["name"], p, [app], t["hash"], (app, q["id"]) if q else None, garder.get(t["hash"], t.get("private", False))))
    try: entrees = os.listdir(DL)
    except OSError: entrees = []
    if not torrents and entrees:   # qBittorrent vide mais dossiers présents : il recharge sans doute ses torrents
        log("qBittorrent ne liste aucun torrent : dossiers de téléchargements non examinés ce passage-ci.")
        entrees = []
    for n in entrees:
        p = os.path.join(DL, n)
        if n in vus or n in ("_Rangé", "_Sorted") or n.startswith(".") or os.path.islink(p) or recent(p, DELAI_LIBRE) or lie(p): continue
        if not any(os.path.splitext(f)[1].lower() in EXT_V | EXT_A for f in fichiers(p)) and taille(p) < 50e6: continue
        applis = [a for a in nature(p) if installee(a)]
        if not all(ok[a] for a in applis): continue   # appli attendue mais injoignable : elle le reprendra peut-être
        cands.append(("f:" + n, n, p, applis, None, None, False))
    for cle, nom, p, applis, h, fq, garde in cands:
        o = taille(p)
        if tent.get(cle, 0) < 2:
            n, panne = None, False
            for a in applis:
                n = importer(a, {"downloadId": h.upper()} if fq else {"folder": appli(p)})
                if n: break
                panne = panne or n is None
            if n:
                tent[cle] = tent.get(cle, 0) + 1
                bilan["repris"].append({"nom": nom, "appli": a, "octets": o})
                log(f"remonté dans la bibliothèque ({a}) : {nom}" + (" [essai]" if ESSAI else ""))
                continue
            if panne: continue   # l'appli n'a pas répondu (elle n'a pas dit non) : rien n'est retiré, nouvel essai plus tard
        if garde:
            bilan["attente"].append({"nom": nom, "octets": o, "raison": "partage minimum du tracker en cours"})
            continue
        bilan["retires"].append({"nom": nom, "octets": o})
        if ESSAI: libere += o; continue
        try:
            if h:
                qb("torrents/delete", f"hashes={h}&deleteFiles=true")
                if fq:
                    try: api(fq[0], f"/queue/{fq[1]}?removeFromClient=false&blocklist=false", methode="DELETE")
                    except Exception: pass
            else:
                try: shutil.rmtree(p) if os.path.isdir(p) else os.remove(p)
                except PermissionError:   # écrit par un conteneur (son utilisateur à lui) : effacé depuis son espace
                    if subprocess.run(["podman", "unshare", "rm", "-rf", "--", p], capture_output=True).returncode or os.path.lexists(p): raise
            libere += o; tent.pop(cle, None)
            log(f"retiré (copie hors bibliothèque, {o / 1e9:.1f} Go) : {nom}")
        except (OSError, Exception) as x:
            bilan["retires"].pop(); log(f"retrait impossible : {nom} ({x})")
    vivants = {c[0] for c in cands}
    e["tentatives"] = {k: v for k, v in tent.items() if k in vivants}
    return libere


def lisible(f):
    """Faux si vide, reste de téléchargement, en-tête illisible, ou coupé avant la fin (téléchargement interrompu)."""
    try:
        if os.path.getsize(f) == 0: return False
    except OSError: return True   # disparu entre-temps : rien à dire
    ext = os.path.splitext(f)[1].lower()
    if ext in EXT_T: return False
    def lance(cmd):
        try: return subprocess.run(cmd, capture_output=True, text=True, timeout=180)
        except (OSError, subprocess.TimeoutExpired): return None   # pas de ffmpeg ou disque lent : pas de verdict
    # Disque ou NAS qui décroche : ce n'est pas la faute du fichier, pas de verdict
    def acces(r): return re.search(r"Input/output error|Permission denied|Stale file handle|No such file|not connected|timed out", r.stderr, re.I)
    r = lance(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "default=nw=1:nk=1", f])
    if r is None or acces(r): return True
    try: duree = float(r.stdout.strip().splitlines()[0])
    except (ValueError, IndexError): return r.returncode == 0   # lu, mais sans durée annoncée : pas une preuve de casse
    if r.returncode or duree < 1: return False
    if ext in EXT_A:   # audio (quelques Mo) : lu en entier, sans décoder ; la durée lue doit valoir celle annoncée
        r = lance(["ffmpeg", "-nostdin", "-v", "error", "-stats", "-i", f, "-map", "0:a", "-c", "copy", "-f", "null", "-"])
        if r is None or acces(r): return True
        t = re.findall(r"time=(\d+):(\d+):([\d.]+)", r.stderr)
        if not t: return False
        h, m, sec = t[-1]
        return int(h) * 3600 + int(m) * 60 + float(sec) >= duree * 0.9 - 2
    # vidéo : seules les 10 dernières secondes sont lues (un fichier coupé s'arrête avant)
    r = lance(["ffmpeg", "-nostdin", "-v", "error", "-sseof", "-10", "-i", f, "-map", "0:v:0", "-c", "copy", "-f", "null", "-"])
    return r is None or not re.search(r"ended prematurely|Invalid data found|truncat", r.stderr, re.I)


def proprietaire(app, cible):
    """(id du fichier, id à rechercher) du fichier « cible » (chemin vu par l'appli) dans son appli, ou None."""
    try:
        if app == "radarr":
            for m in api(app, "/movie") or []:
                mf = m.get("movieFile") or {}
                if mf.get("path") == cible: return ("/moviefile/" + str(mf["id"]), {"name": "MoviesSearch", "movieIds": [m["id"]]})
        elif app == "sonarr":
            for s in api(app, "/series") or []:
                if not cible.startswith(s.get("path", "\0") + "/"): continue
                for ef in api(app, f"/episodefile?seriesId={s['id']}") or []:
                    if ef.get("path") == cible:
                        eps = [x["id"] for x in api(app, f"/episode?seriesId={s['id']}") or [] if x.get("episodeFileId") == ef["id"]]
                        return ("/episodefile/" + str(ef["id"]), {"name": "EpisodeSearch", "episodeIds": eps})
        elif app == "lidarr":
            for ar in api(app, "/artist") or []:
                if not cible.startswith(ar.get("path", "\0") + "/"): continue
                for tf in api(app, f"/trackfile?artistId={ar['id']}") or []:
                    if tf.get("path") == cible: return ("/trackfile/" + str(tf["id"]), {"name": "AlbumSearch", "albumIds": [tf["albumId"]]})
    except Exception as x: log(f"{app} : propriétaire introuvable ({x})")
    return None


def verifier(e, bilan):
    vus = e.setdefault("lus", {})
    racines = []
    for a in APPS:
        try: racines += [(a, hote(r["path"])) for r in api(a, "/rootfolder") or [] if hote(r["path"])]
        except Exception: pass
    debut, n, tous = time.time(), 0, set()
    for a, rac in racines:
        for r, ds, fs in os.walk(rac):
            ds[:] = [d for d in ds if not d.startswith(".")]
            for f in fs:
                p = os.path.join(r, f)
                ext = os.path.splitext(f)[1].lower()
                if ext not in EXT_V | EXT_A | EXT_T: continue
                tous.add(p)
                try: st = os.stat(p)
                except OSError: continue
                sig = f"{st.st_size}:{int(st.st_mtime)}"
                v = vus.get(p)
                if v and v[0] == sig and v[1] == "ok": continue
                if n >= VERIF_MAX or time.time() - debut > VERIF_S: continue
                n += 1
                if lisible(p): vus[p] = [sig, "ok"]; continue
                if not (v and v[0] == sig and v[1] == "suspect"):
                    vus[p] = [sig, "suspect"]   # confirmé au prochain passage (pas sur un accroc de lecture)
                    bilan["illisibles"].append({"nom": os.path.relpath(p, MEDIA), "action": "illisible, vérifié de nouveau au prochain passage"}); continue
                nom = os.path.relpath(p, MEDIA)
                pr = proprietaire(a, appli(p))
                if not pr:
                    bilan["illisibles"].append({"nom": nom, "action": "signalé (aucune appli ne le suit)"}); continue
                act = "retiré" + (", autre version cherchée" if CHERCHER else "")
                if not ESSAI:
                    try:
                        api(a, pr[0], methode="DELETE")
                        if CHERCHER and (pr[1].get("movieIds") or pr[1].get("episodeIds") or pr[1].get("albumIds")): api(a, "/command", pr[1], "POST")
                        vus.pop(p, None)
                        log(f"illisible, {act} ({a}) : {nom}")
                    except Exception as x: act = f"retrait refusé ({x})"
                bilan["illisibles"].append({"nom": nom, "action": act + (" [essai]" if ESSAI else "")})
    e["lus"] = {k: v for k, v in vus.items() if k in tous}
    bilan["lus"] = n
    bilan["suivis"] = len(tous)


def main():
    e = etat()
    bilan = {"date": int(time.time()), "essai": ESSAI, "repris": [], "retires": [], "attente": [], "illisibles": [], "lus": 0, "suivis": 0}
    libere = copies(e, bilan) if COPIES else 0
    if VERIF: verifier(e, bilan)
    if not ESSAI:
        os.makedirs(os.path.dirname(ETAT_F), exist_ok=True)
        json.dump(e, open(ETAT_F + ".tmp", "w")); os.replace(ETAT_F + ".tmp", ETAT_F)
    bilan["libere"] = libere
    json.dump(bilan, open(SORTIE + ".tmp", "w"), ensure_ascii=False); os.chmod(SORTIE + ".tmp", 0o644); os.replace(SORTIE + ".tmp", SORTIE)
    log(f"bilan : {len(bilan['repris'])} remonté(s), {len(bilan['retires'])} retiré(s) ({libere / 1e9:.0f} Go), "
        f"{len(bilan['attente'])} en attente du partage minimum, {len(bilan['illisibles'])} illisible(s), {bilan['lus']} fichier(s) lu(s)")
    print(libere)


if __name__ == "__main__":
    main()

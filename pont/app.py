# Le Pont : l'interface unifiée d'ArrMada (Projet_ArrMada_deploy-stack.sh).
#
# Un petit serveur sans dépendance (bibliothèque standard de Python) qui se place AU-DESSUS des applis déjà installées
# (Jellyfin, Seerr, Radarr, Sonarr, Lidarr, Navidrome, qBittorrent…) et leur parle par leurs API : aucune n'est
# remplacée, aucune n'est modifiée. Il ne garde aucune base de données : tout vient des applis, quelques secondes en cache.
#
#   - L'identité vient d'Authentik (en-têtes X-authentik-*), crue seulement si Traefik a ajouté le jeton
#     (même mécanisme que appareils-web : sans jeton, la requête est anonyme et ne peut rien demander ni piloter).
#   - Les clés d'API restent ici, côté serveur : le navigateur ne les voit jamais.
#   - Un service absent ou en panne ne casse pas la page : sa partie est simplement vide, avec le motif.
#   - Les gestes (demander un film, mettre un torrent en pause) exigent un en-tête X-Pont et un Origin identique à l'hôte.
#
# Configuration : /data/services.json, écrit par le script (voir pont_ecrire_config dans Projet_ArrMada_deploy-stack.sh).
import base64
import hashlib
import json
import os
import re
import secrets
import socket
import sqlite3
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from contextlib import closing
from datetime import date, datetime, timedelta, timezone
from http import cookiejar
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))
WEB = os.path.join(HERE, "web")
CONFIG_PATH = os.environ.get("PONT_CONFIG", "/data/services.json")
TOKEN = os.environ.get("APPAREILS_TOKEN", "")      # ajouté par Traefik : prouve que la requête est passée par Authentik
PORT = int(os.environ.get("PONT_PORT", "8080"))
UA = "ArrMada-Pont/1"
LIVRES = os.environ.get("PONT_LIVRES", "/livres")   # bibliothèque Calibre, en lecture seule
ENVOIS = os.environ.get("PONT_ENVOIS", "/envois")   # demandes d'envoi sur les liseuses, lues par root (arrmada-liseuse)


# ───────────────────────────── configuration ─────────────────────────────
def charger_config():
    try:
        with open(CONFIG_PATH, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return {"services": {}}


class Config:
    """Relit services.json quand il change : le script l'écrit tard, une fois les applis prêtes."""
    def __init__(self):
        self._m = None
        self._d = {"services": {}}

    def get(self, cle, defaut=None):
        try:
            m = os.stat(CONFIG_PATH).st_mtime
        except OSError:
            m = None
        if m != self._m:
            self._m, self._d = m, charger_config()
        return self._d.get(cle, defaut)

    def __getitem__(self, cle):
        self.get(cle)
        return self._d[cle]


CFG = Config()


# Livres ou musique masqués (PONT_LIVRES / PONT_MUSIQUE=false, page Réglages) : la famille ne voit ni l'onglet, ni les
# applis qui vont avec. Le suivi du serveur (état, catalogue du capitaine) lit CFG["services"] directement et les garde.
MASQUABLES = {"livres": ("calibreweb", "bindery"), "musique": ("navidrome", "airsonic", "lidarr")}


def masque(nom):
    return any(nom in applis_ and CFG.get(cle, True) is False for cle, applis_ in MASQUABLES.items())


def svc(nom):
    return {} if masque(nom) else (CFG.get("services") or {}).get(nom) or {}


# ───────────────────────────── appels HTTP ─────────────────────────────
class Upstream(Exception):
    """Une appli ne répond pas (ou mal) : le motif est montré tel quel, sans jamais citer de clé."""


_SANS_PROXY = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def http(method, url, headers=None, body=None, timeout=6, opener=None, brut=False, limite=8_000_000):
    h = {"User-Agent": UA, "Accept": "application/json"}
    h.update(headers or {})
    data = None
    if body is not None:
        if isinstance(body, (bytes, bytearray)):
            data = bytes(body)
        elif isinstance(body, str):
            data = body.encode()
        else:
            data = json.dumps(body).encode()
            h.setdefault("Content-Type", "application/json")
    req = urllib.request.Request(url, data=data, method=method, headers=h)
    try:
        with (opener or _SANS_PROXY).open(req, timeout=timeout) as r:
            contenu = r.read(limite)
            if brut:
                return r.status, dict(r.headers), contenu
            if not contenu:
                return None
            try:
                return json.loads(contenu)
            except ValueError:
                return contenu.decode("utf-8", "replace")
    except urllib.error.HTTPError as e:
        raise Upstream(f"HTTP {e.code}") from None
    except (urllib.error.URLError, socket.timeout, TimeoutError, OSError) as e:
        raison = getattr(e, "reason", e)
        raise Upstream(f"injoignable ({type(raison).__name__})") from None


_cache = {}


def en_cache(cle, ttl, fn):
    """Petit cache en mémoire : un vieux PC n'a pas à refaire la même question à Jellyfin vingt fois par minute."""
    maintenant = time.time()
    v = _cache.get(cle)
    if v and maintenant - v[0] < ttl:
        return v[1]
    val = fn()
    if len(_cache) > 600:
        _cache.clear()
    _cache[cle] = (maintenant, val)
    return val


def isole(fn):
    """Exécute une section de page ; en cas de panne, renvoie {'erreur': motif} au lieu de casser toute la page."""
    try:
        return fn()
    except Upstream as e:
        return {"erreur": str(e)}
    except Exception as e:  # noqa: BLE001 : une réponse inattendue d'une appli ne doit jamais faire tomber le Pont
        return {"erreur": f"réponse inattendue ({type(e).__name__})"}


# ───────────────────────────── Jellyfin ─────────────────────────────
def jf(chemin):
    s = svc("jellyfin")
    if not s:
        raise Upstream("non installé")
    return http("GET", s["url"] + chemin, {"Authorization": f'MediaBrowser Token="{s.get("key", "")}"'})


def jf_utilisateur(nom):
    """Compte Jellyfin portant le même nom que le compte Authentik (sinon rien : jamais de repli sur un autre profil,
    pour qu'un enfant ne voie pas les ajouts réservés aux adultes)."""
    if not nom:
        return None
    for u in en_cache("jf-users", 120, lambda: jf("/Users")) or []:
        if u.get("Name", "").lower() == nom.lower() and not (u.get("Policy") or {}).get("IsDisabled"):
            return u["Id"]
    return None


def jf_avatar_tag(nom):
    """Empreinte de l'avatar Jellyfin de la personne (change avec l'image : sert à rafraîchir le navigateur), ou ""."""
    for u in en_cache("jf-users", 120, lambda: jf("/Users")) or []:
        if nom and u.get("Name", "").lower() == nom.lower():
            return u.get("PrimaryImageTag") or ""
    return ""


RE_B64 = re.compile(r"^[A-Za-z0-9+/]+={0,2}$")


def avatar_poser(moi, corps):
    """Avatar choisi dans Mes préférences (galerie d'ArrMada ou photo recadrée par le navigateur) : une image JPEG ou PNG
    en base64, posée telle quelle sur le compte Jellyfin de la personne (Jellyfin attend justement du base64)."""
    b64 = corps.get("image") if isinstance(corps, dict) else None
    if not (isinstance(b64, str) and 100 < len(b64) <= 900_000 and RE_B64.match(b64)):
        raise ValueError("image invalide")
    tete = base64.b64decode(b64[:16])
    ctype = "image/jpeg" if tete[:3] == b"\xff\xd8\xff" else "image/png" if tete[:8] == b"\x89PNG\r\n\x1a\n" else None
    if not ctype:
        raise ValueError("image invalide")
    uid = jf_utilisateur(moi["nom"])
    if not uid:
        raise LookupError("sans compte Jellyfin")
    s = svc("jellyfin")
    http("POST", f'{s["url"]}/UserImage?userId={uid}', {**jf_entete(uid), "Content-Type": ctype}, b64.encode(), timeout=20)
    _cache.pop("jf-users", None)
    return {"ok": True}


def jf_uid(moi):
    """Compte Jellyfin de la personne : le sien (même nom qu'Authentik) ou, pour l'Invité, le compte « Invité » préparé par
    le script (masqué, sans mot de passe connu : personne ne s'en sert directement dans Jellyfin)."""
    if moi.get("invite"):
        i = str((CFG.get("invite") or {}).get("jellyfin") or "")
        return i if RE_ID.match(i) else None
    return jf_utilisateur(moi.get("nom", ""))


def jf_item(i):
    ud = i.get("UserData") or {}
    img = i["Id"]
    if i.get("Type") == "Episode" and i.get("SeriesId"):
        img = i["SeriesId"]
    sous = ""
    if i.get("Type") == "Episode":
        sous = f'{i.get("SeriesName", "")} · S{int(i.get("ParentIndexNumber") or 0):02d}E{int(i.get("IndexNumber") or 0):02d}'
    elif i.get("ProductionYear"):
        sous = str(i["ProductionYear"])
    pub = svc("jellyfin").get("public", "")
    fond = i["Id"] if i.get("BackdropImageTags") else (i.get("ParentBackdropItemId") or "")
    return {"id": i["Id"], "titre": i.get("Name", ""), "sous": sous, "type": (i.get("Type") or "").lower(),
            "progres": round((ud.get("PlayedPercentage") or 0) / 100, 3), "image": f"/img/jellyfin/{img}",
            "fond": f"/img/jellyfin-fond/{fond}" if RE_ID.match(fond or "") else "",
            "resume": (i.get("Overview") or "")[:400], "vu": bool(ud.get("Played")),
            "lien": f'{pub}/web/#/details?id={i["Id"]}' if pub else ""}


def accueil_jellyfin(moi):
    uid = jf_uid(moi)
    if not uid:
        return {"lie": False, "reprise": [], "recents": []}
    champs = "&Fields=Overview,ParentBackdropItemId,BackdropImageTags"
    reprise = {} if moi.get("invite") else jf(f"/Users/{uid}/Items/Resume?Limit=12&MediaTypes=Video&EnableTotalRecordCount=false{champs}")
    films = jf(f"/Users/{uid}/Items/Latest?Limit=20&IncludeItemTypes=Movie&EnableImages=true{champs}")
    series = jf(f"/Users/{uid}/Items/Latest?Limit=20&IncludeItemTypes=Series&EnableImages=true{champs}")
    films, series = [jf_item(i) for i in films or []], [jf_item(i) for i in series or []]
    return {"lie": True, "reprise": [jf_item(i) for i in (reprise or {}).get("Items", [])],
            "films": films, "series": series, "recents": films + series}


BIBLI_TRIS = {"recent": "DateCreated&SortOrder=Descending", "titre": "SortName&SortOrder=Ascending",
              "annee": "ProductionYear,SortName&SortOrder=Descending", "hasard": "Random"}


def bibliotheque(moi, sorte, tri="recent", debut=0, nombre=60):
    """Films ou séries de la bibliothèque Jellyfin, vus avec les droits du compte de la personne (contrôle parental compris)."""
    uid = jf_uid(moi)
    if not uid:
        return {"lie": False, "elements": [], "total": 0}
    genre = {"films": "Movie", "series": "Series"}[sorte]
    r = jf(f"/Users/{uid}/Items?IncludeItemTypes={genre}&Recursive=true&SortBy={BIBLI_TRIS.get(tri, BIBLI_TRIS['recent'])}"
           f"&StartIndex={debut}&Limit={nombre}&Fields=Overview,BackdropImageTags&EnableImages=true")
    return {"lie": True, "elements": [jf_item(i) for i in (r or {}).get("Items", [])], "total": (r or {}).get("TotalRecordCount", 0)}


# ───────────────────────────── Lecture intégrée (Jellyfin) ─────────────────────────────
# Le navigateur ne voit jamais la clé Jellyfin : le Pont demande à Jellyfin comment lire le titre pour le compte de la
# personne (droits et contrôle parental compris), puis relaie le flux sous /lecture/<id>/…
PROFIL_NAVIGATEUR = {
    "Name": "Le Pont", "MaxStreamingBitrate": 40_000_000, "MaxStaticBitrate": 100_000_000,
    "DirectPlayProfiles": [{"Container": "mp4,m4v", "Type": "Video", "VideoCodec": "h264", "AudioCodec": "aac,mp3"},
                           {"Container": "webm", "Type": "Video", "VideoCodec": "vp8,vp9,av1", "AudioCodec": "opus,vorbis"}],
    "TranscodingProfiles": [{"Container": "ts", "Type": "Video", "Protocol": "hls", "VideoCodec": "h264", "AudioCodec": "aac",
                             "Context": "Streaming", "MaxAudioChannels": "2", "BreakOnNonKeyFrames": True, "MinSegments": 1}],
    "ContainerProfiles": [], "CodecProfiles": [],
    # sous-titres texte : fichier WebVTT à côté de la vidéo ; sous-titres image (DVD, Blu-ray) : incrustés par Jellyfin
    "SubtitleProfiles": [{"Format": "vtt", "Method": "External"}] + [{"Format": f, "Method": "Encode"}
                                                                     for f in ("ass", "ssa", "pgssub", "dvdsub", "dvbsub")]}
RE_REL = re.compile(r"^[A-Za-z0-9_-]{1,64}(\.[A-Za-z0-9]{1,6})?(/[A-Za-z0-9_-]{1,64}(\.[A-Za-z0-9]{1,6})?){0,5}$")
CLES_INTERDITES = ("api_key", "apikey", "livestreamid", "userid")   # clé ; flux en direct d'autrui ; autre compte


def jf_entete(uid=""):
    s = svc("jellyfin")
    return {"Authorization": f'MediaBrowser Client="Le Pont", Device="Navigateur", DeviceId="pont-{uid[:12]}", '
                             f'Version="1", Token="{s.get("key", "")}"'}


def jf_acces(uid, item):
    """L'élément existe-t-il pour ce compte ? (Jellyfin répond 404 sinon : contrôle parental, bibliothèque non partagée.)"""
    def lire():
        i = jf(f"/Users/{uid}/Items/{item}") or {}
        if str(i.get("Id", "")).replace("-", "").lower() != item.lower():   # Jellyfin répond « dossier racine » à l'id nul
            raise Upstream("introuvable")
        return i
    return en_cache(f"acc-{uid}-{item}", 300, lire)   # 5 min : un contrôle parental resserré ne tarde pas à s'appliquer


def rel_jf(url, item):
    """Adresse Jellyfin « /videos/<id>/… » → partie relayable par le Pont, sans clé d'accès ; None si inattendue."""
    parts = urllib.parse.urlsplit(url)
    morceaux = parts.path.split("/", 3)            # ['', 'videos', '<id, avec ou sans tirets>', reste]
    if len(morceaux) != 4 or morceaux[1].lower() != "videos" or morceaux[2].replace("-", "").lower() != item.lower():
        return None
    reste = morceaux[3]
    if not RE_REL.match(reste):
        return None
    q = [(k, v) for k, v in urllib.parse.parse_qsl(parts.query, keep_blank_values=True) if k.lower() not in CLES_INTERDITES]
    return reste + ("?" + urllib.parse.urlencode(q) if q else "")


def lecture(moi, item, profondeur=0, audio=None, reprise=None):
    uid = jf_uid(moi)
    if not uid:
        raise PermissionError("compte-jellyfin-introuvable")
    i = jf(f"/Users/{uid}/Items/{item}") or {}   # sans cache : la position de reprise doit être fraîche
    if str(i.get("Id", "")).replace("-", "").lower() != item.lower():
        raise ValueError("non-lisible")
    genre = i.get("Type")
    if genre == "Series" and not profondeur:      # une série : l'épisode suivant (ou le premier)
        r = jf(f"/Shows/NextUp?SeriesId={item}&UserId={uid}&Limit=1&EnableTotalRecordCount=false")
        eps = (r or {}).get("Items") or (jf(f"/Shows/{item}/Episodes?UserId={uid}&Limit=1") or {}).get("Items") or []
        if not eps:
            raise ValueError("aucun-episode")
        return lecture(moi, eps[0]["Id"], 1, audio, reprise)
    if genre not in ("Movie", "Episode", "Video", "MusicVideo"):
        raise ValueError("non-lisible")
    ud = i.get("UserData") or {}
    duree = (i.get("RunTimeTicks") or 0) / 1e7
    depart = (ud.get("PlaybackPositionTicks") or 0) / 1e7
    if not duree or depart > duree * 0.95 or moi.get("invite"):     # l'Invité repart toujours du début
        depart = 0
    if reprise is not None:   # bande son changée en cours de route : même endroit
        depart = min(reprise, duree)
    s = svc("jellyfin")
    def demander(**plus):
        r = http("POST", f'{s["url"]}/Items/{item}/PlaybackInfo?userId={uid}', jf_entete(uid), timeout=30, body={
            "UserId": uid, "DeviceProfile": PROFIL_NAVIGATEUR, "StartTimeTicks": int(depart * 1e7), "AutoOpenLiveStream": True,
            "MaxStreamingBitrate": 40_000_000, "EnableDirectPlay": True, "EnableDirectStream": True, "EnableTranscoding": True,
            "AllowVideoStreamCopy": True, "AllowAudioStreamCopy": True, **plus}) or {}
        if r.get("ErrorCode"):
            raise Upstream(str(r["ErrorCode"]))
        ms = (r.get("MediaSources") or [None])[0]
        if not ms:
            raise Upstream("aucune source")
        return r, ms
    r, ms = demander()
    # Bande son : celle du profil (Jellyfin), ou celle choisie dans le lecteur. Un fichier lu tel quel par le navigateur
    # joue toujours sa première piste : une autre passe par la conversion.
    sons = [x for x in ms.get("MediaStreams") or [] if x.get("Type") == "Audio"]
    voulu = audio if any(x.get("Index") == audio for x in sons) else ms.get("DefaultAudioStreamIndex")
    premiere = not sons or voulu in (None, sons[0].get("Index"))
    if voulu != ms.get("DefaultAudioStreamIndex") or (not premiere and (ms.get("SupportsDirectPlay") or not ms.get("TranscodingUrl"))):
        r, ms = demander(MediaSourceId=ms.get("Id", ""), AudioStreamIndex=voulu, **({} if premiere else {"EnableDirectPlay": False, "EnableDirectStream": False}))
    session, base = r.get("PlaySessionId", ""), f"/lecture/{item}/"
    if ms.get("SupportsDirectPlay") or (ms.get("SupportsDirectStream") and not ms.get("TranscodingUrl")):
        mode, source = "direct", base + "stream?" + urllib.parse.urlencode({"static": "true", "mediaSourceId": ms.get("Id", ""),
                                                                           "playSessionId": session})
    else:
        rel = rel_jf(ms.get("TranscodingUrl") or "", item)
        if rel is None:
            raise Upstream("lecture impossible dans le navigateur")
        mode, source = ("hls" if rel.split("?")[0].lower().endswith(".m3u8") else "progressif"), base + rel
    # Sous-titres « si besoin » : Jellyfin les choisit d'après la langue du profil, pas d'après la bande son choisie ici
    st_defaut = ms.get("DefaultSubtitleStreamIndex")
    if audio is not None and sons:
        try:
            c = (jf(f"/Users/{uid}") or {}).get("Configuration") or {}
        except Upstream:   # le choix de Jellyfin suffira
            c = {}
        if c.get("SubtitleMode") == "Smart":
            norme = lambda v: {"fra": "fre", "deu": "ger"}.get(v or "", v or "")
            veut, entend = norme(c.get("SubtitleLanguagePreference")), norme(next((x.get("Language") for x in sons if x.get("Index") == voulu), ""))
            st_defaut = None if veut == entend else next((x.get("Index") for x in ms["MediaStreams"] if x.get("Type") == "Subtitle"
                                                          and norme(x.get("Language")) == veut and not x.get("IsForced")), None)
    pistes = []
    for st in ms.get("MediaStreams") or []:
        if st.get("Type") == "Subtitle" and st.get("DeliveryMethod") == "External" and st.get("DeliveryUrl"):
            rel = rel_jf(st["DeliveryUrl"], item)
            if rel:
                pistes.append({"src": base + rel, "langue": st.get("Language") or "", "nom": st.get("DisplayTitle") or st.get("Language") or "?",
                               "defaut": st.get("Index") == st_defaut})
    f = jf_item(i)
    return {"id": item, "titre": f["titre"], "sous": f["sous"], "type": f["type"], "mode": mode, "source": source,
            "depart": round(depart, 1) if mode != "progressif" else 0, "duree": round(duree, 1), "session": session,
            "sons": [{"index": x.get("Index"), "langue": x.get("Language") or "", "nom": x.get("DisplayTitle") or x.get("Language") or "?",
                      "titre": x.get("Title") or "", "actif": x.get("Index") == voulu} for x in sons],
            "pistes": pistes, "fiche": f["lien"]}


def lecture_progres(moi, corps):
    """Position de lecture enregistrée dans Jellyfin (pour « Reprendre ») ; « fini » marque le titre comme vu.
    L'Invité ne laisse aucune trace : rien n'est enregistré."""
    if moi.get("invite"):
        return {"ok": True}
    uid = jf_uid(moi)
    item = str(corps.get("id", ""))
    if not uid or not RE_ID.match(item):
        raise ValueError("identifiant invalide")
    jf_acces(uid, item)
    try:
        position = max(0.0, min(float(corps.get("position") or 0), 400_000.0))
    except (TypeError, ValueError):
        raise ValueError("position invalide") from None
    fini = bool(corps.get("fini"))
    donnees = {"PlaybackPositionTicks": 0 if fini else int(position * 1e7),
               "LastPlayedDate": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")}
    if fini:
        donnees["Played"] = True
    http("POST", f'{svc("jellyfin")["url"]}/UserItems/{item}/UserData?userId={uid}', jf_entete(uid), body=donnees, timeout=10)
    return {"ok": True}


def lecture_fin(moi, corps):
    """Fin de lecture : Jellyfin peut arrêter tout de suite la conversion en cours (sinon, il le fait seul un peu plus tard)."""
    uid, session = jf_uid(moi), str(corps.get("session", ""))
    if uid and re.fullmatch(r"[0-9A-Za-z-]{8,64}", session):
        try:
            http("DELETE", f'{svc("jellyfin")["url"]}/Videos/ActiveEncodings?deviceId=pont-{uid[:12]}&playSessionId={session}',
                 jf_entete(uid), timeout=5)
        except Upstream:
            pass
    return {"ok": True}


# ───────────────────────────── Seerr ─────────────────────────────
def sr(chemin, methode="GET", corps=None, utilisateur_id=None):
    s = svc("seerr")
    if not s:
        raise Upstream("non installé")
    h = {"X-Api-Key": s.get("key", "")}
    if utilisateur_id:
        h["X-Api-User"] = str(utilisateur_id)
    return http(methode, s["url"] + chemin, h, corps)


def sr_utilisateur(nom):
    if not nom:
        return None
    r = en_cache("sr-users", 120, lambda: sr("/api/v1/user?take=200")) or {}
    for u in r.get("results", []):
        if nom.lower() in {str(u.get(k, "")).lower() for k in ("jellyfinUsername", "username", "displayName", "plexUsername")}:
            return u["id"]
    return None


_STATUT_SEERR = {2: "demande", 3: "demande", 4: "partiel", 5: "dispo"}


def sr_media(m):
    t = m.get("mediaType")
    if t not in ("movie", "tv"):
        return None
    info = m.get("mediaInfo") or {}
    date_ = (m.get("releaseDate") or m.get("firstAirDate") or "")[:4]
    pub = svc("seerr").get("public", "")
    return {"id": m["id"], "type": t, "titre": m.get("title") or m.get("name") or "", "annee": date_,
            "note": round(m.get("voteAverage") or 0, 1), "resume": (m.get("overview") or "")[:280],
            "image": f'/img/tmdb/w342{m["posterPath"]}' if m.get("posterPath") else "",
            "statut": _STATUT_SEERR.get(info.get("status"), "aucun"),
            "lien": info.get("mediaUrl") or (f"{pub}/{t}/{m['id']}" if pub else "")}


def decouvrir(requete, page=1):
    langue = CFG.get("langue", "fr")
    if requete:
        r = sr(f"/api/v1/search?query={urllib.parse.quote(requete)}&page={page}&language={langue}")
    else:
        r = sr(f"/api/v1/discover/trending?page={page}&language={langue}")
    return {"resultats": [x for x in (sr_media(m) for m in (r or {}).get("results", [])) if x],
            "pages": (r or {}).get("totalPages", 1)}


def demander(identite, corps):
    t, mid = corps.get("type"), corps.get("id")
    if t not in ("movie", "tv") or not isinstance(mid, int):
        raise ValueError("demande invalide")
    uid = sr_utilisateur(identite["nom"])
    if not uid:
        raise PermissionError("compte-non-lie")
    envoi = {"mediaType": t, "mediaId": mid}
    if t == "tv":
        saisons = corps.get("saisons", "all")
        if saisons != "all" and not (isinstance(saisons, list) and 0 < len(saisons) <= 100
                                     and all(isinstance(x, int) and 0 <= x <= 1000 for x in saisons)):
            raise ValueError("saisons invalides")
        envoi["seasons"] = saisons
    sr("/api/v1/request", "POST", envoi, uid)
    _cache.pop(f"sr-req-{uid}", None)
    return {"ok": True}


def titre_tmdb(t, tid):
    def lire():
        d = sr(f"/api/v1/{t}/{tid}?language={CFG.get('langue', 'fr')}") or {}
        return {"titre": d.get("title") or d.get("name") or f"#{tid}",
                "image": f'/img/tmdb/w185{d["posterPath"]}' if d.get("posterPath") else ""}
    try:
        return en_cache(f"tt-{t}-{tid}", 86400, lire)
    except Upstream:
        return {"titre": f"#{tid}", "image": ""}


def mes_demandes(identite):
    moi = sr_utilisateur(identite["nom"])
    if moi is None:
        return []
    # Filtré par Seerr : dans un équipage nombreux, les 40 dernières demandes de tout le monde cacheraient les siennes
    r = en_cache(f"sr-req-{moi}", 20, lambda: sr(f"/api/v1/request?take=40&skip=0&sort=added&filter=all&requestedBy={moi}")) or {}
    sortie = []
    for q in r.get("results", []):
        if (q.get("requestedBy") or {}).get("id") != moi:
            continue
        m = q.get("media") or {}
        t = m.get("mediaType")
        if t not in ("movie", "tv") or not m.get("tmdbId"):
            continue
        info = titre_tmdb(t, m["tmdbId"])
        etat = {1: "attente", 3: "refusee"}.get(q.get("status"), "acceptee")
        if m.get("status") == 5:
            etat = "dispo"
        elif m.get("status") in (3, 4) and etat == "acceptee":
            etat = "encours"
        sortie.append({"id": q["id"], "type": t, "titre": info["titre"], "image": info["image"], "etat": etat,
                       "par": (q.get("requestedBy") or {}).get("displayName", ""), "date": (q.get("createdAt") or "")[:10]})
        if len(sortie) >= 12:
            break
    return sortie


# ───────────────────────────── Signaler un problème ─────────────────────────────
# But : que la famille répare elle-même, au lieu de « prévenir le capitaine » qui ne saurait pas quoi en faire.
#  - Mauvaise fiche (titre, affiche, résumé d'un autre film) : Jellyfin cherche les fiches qui pourraient correspondre
#    (RemoteSearch), la personne choisit la bonne, Jellyfin la pose (RemoteSearch/Apply) avec ses images.
#  - Mauvais fichier (ce n'est pas le bon film, l'image saute, pas de son) : Radarr/Sonarr mettent cette version sur
#    liste noire, l'effacent et en cherchent une autre ; elle arrive toute seule comme une demande.
#  - Autre chose : un message court part sur les téléphones du capitaine (ntfy), seulement s'il a des alertes.
_signal_choix = {}   # (personne, élément) -> (date, résultats bruts de Jellyfin) : on n'applique que ce qu'on a proposé
_signal_dernier = {}  # (personne, élément, action) -> date : une seule demande toutes les 10 min (pas de rafale)


def _signal_frein(moi, ident, action, delai=600):
    cle = (moi.get("nom", ""), ident, action)
    if time.time() - _signal_dernier.get(cle, 0) < delai:
        raise PermissionError("deja-demande")
    if len(_signal_dernier) > 500:
        _signal_dernier.clear()
    _signal_dernier[cle] = time.time()


def _signal_element(moi, ident):
    """L'élément tel que la personne le voit (contrôle parental de son compte compris) ; un épisode renvoie aussi sa série."""
    if not RE_ID.match(ident or ""):
        raise ValueError("identifiant invalide")
    uid = jf_uid(moi)
    if not uid:
        raise PermissionError("compte-jellyfin-introuvable")
    i = jf(f"/Users/{uid}/Items/{ident}?Fields=Path,ProviderIds") or {}
    if i.get("Type") not in ("Movie", "Series", "Episode"):
        raise ValueError("ni film ni série")
    return uid, i


def _image_candidat(url):
    m = re.match(r"^https://image\.tmdb\.org/t/p/[a-z0-9]+(/[A-Za-z0-9_-]{5,80}\.(?:jpg|png|webp))$", url or "")
    return f"/img/tmdb/w185{m.group(1)}" if m else ""


def signal_candidats(moi, corps):
    uid, i = _signal_element(moi, str(corps.get("id", "")))
    if i["Type"] == "Episode":   # une mauvaise fiche d'épisode vient presque toujours de la série entière
        if not RE_ID.match(i.get("SeriesId") or ""):
            raise ValueError("série introuvable")
        i = jf(f"/Users/{uid}/Items/{i['SeriesId']}?Fields=ProviderIds") or {}
    recherche = str(corps.get("q") or "").strip()[:120]
    info = {"Name": recherche or i.get("Name", "")}
    if not recherche and i.get("ProductionYear"):
        info["Year"] = i["ProductionYear"]
    s = svc("jellyfin")

    def chercher(info):
        r = http("POST", f'{s["url"]}/Items/RemoteSearch/{i["Type"]}', {"Authorization": f'MediaBrowser Token="{s.get("key", "")}"'},
                 {"SearchInfo": info, "ItemId": i["Id"], "IncludeDisabledProviders": False}, timeout=20) or []
        return [x for x in r if isinstance(x, dict) and x.get("ProviderIds")]
    res = chercher(info)
    if len(res) <= 1 and "Year" in info:   # avec l'année, Jellyfin ne rend souvent que la fiche actuelle : on élargit au seul titre
        res += chercher({"Name": info["Name"]})
    actuels = {(k.lower(), str(v)) for k, v in (i.get("ProviderIds") or {}).items() if v}
    vus, uniques, actuel_vu = set(), [], False
    for r in res:   # même fiche rendue deux fois (élargissement, deux sources qui se recoupent) : une seule ligne
        ids = {(k.lower(), str(v)) for k, v in r["ProviderIds"].items() if v}
        if ids & actuels:   # la fiche actuelle, vue par deux sources (l'une n'a que l'IMDb, l'autre que TMDb) : une fois
            if actuel_vu:
                continue
            actuel_vu = True
        if not ids & vus:
            vus |= ids
            uniques.append(r)
    res = uniques[:12]
    if len(_signal_choix) > 300:
        _signal_choix.clear()
    liste = secrets.token_hex(6)   # deux recherches de suite : le numéro choisi vaut pour la liste affichée, pas pour l'autre
    _signal_choix[(moi.get("nom", ""), i["Id"])] = (time.time(), res, liste)
    return {"id": i["Id"], "liste": liste, "titre": i.get("Name", ""), "annee": i.get("ProductionYear") or "", "type": i["Type"].lower(),
            "candidats": [{"n": n, "titre": r.get("Name", ""), "annee": r.get("ProductionYear") or "",
                           "resume": (r.get("Overview") or "")[:280], "image": _image_candidat(r.get("ImageUrl")),
                           "actuel": any((k.lower(), str(v)) in actuels for k, v in r["ProviderIds"].items() if v)}
                          for n, r in enumerate(res)]}


def signal_corriger(moi, corps):
    ident, n = str(corps.get("id", "")), corps.get("n")
    if not RE_ID.match(ident) or not isinstance(n, int):
        raise ValueError("choix invalide")
    # Le droit de voir l'élément a été vérifié en proposant les fiches ; on n'applique que l'une d'elles, à cette personne.
    quand, res, liste = _signal_choix.get((moi.get("nom", ""), ident), (0, [], ""))
    if time.time() - quand > 1800 or not 0 <= n < len(res) or corps.get("liste") != liste:
        raise PermissionError("choix-expire")
    s = svc("jellyfin")
    http("POST", f'{s["url"]}/Items/RemoteSearch/Apply/{ident}?ReplaceAllImages=true',
         {"Authorization": f'MediaBrowser Token="{s.get("key", "")}"'}, res[n], timeout=60)
    _signal_choix.pop((moi.get("nom", ""), ident), None)
    _cache.clear()   # titres et affiches changent partout (accueil, bibliothèque)
    return {"ok": True, "titre": res[n].get("Name", "")}


def _meme_fichier(f, element):
    """Le fichier de Radarr/Sonarr est-il celui que lit Jellyfin ? Même nom, et même taille quand les deux la donnent
    (« 01.mkv » ou « movie.mkv » existe dans plusieurs dossiers : on n'efface pas celui d'un autre titre)."""
    a, b = (f or {}).get("path") or "", element.get("Path") or ""
    if not a or not b or os.path.basename(a.replace("\\", "/")) != os.path.basename(b.replace("\\", "/")):
        return False
    ta, tb = (f or {}).get("size"), ((element.get("MediaSources") or [{}])[0] or {}).get("Size")
    return not ta or not tb or ta == tb


def signal_fichier(moi, corps):
    """Autre version : celle-ci part sur la liste noire de Radarr/Sonarr (elle ne reviendra pas), le fichier est effacé et une
    nouvelle recherche part. Retrouvé par le nom et la taille du fichier (les dossiers ne portent pas le même nom dans chaque conteneur)."""
    uid, i = _signal_element(moi, str(corps.get("id", "")))
    if i["Type"] == "Movie":
        film = next((m for m in arr("radarr", "/api/v3/movie") or [] if _meme_fichier(m.get("movieFile"), i)), None)
        if not film:
            raise LookupError("introuvable")
        _signal_frein(moi, i["Id"], "fichier")
        hist = arr("radarr", f'/api/v3/history/movie?movieId={film["id"]}&eventType=1') or []
        if hist:
            arr("radarr", f'/api/v3/history/failed/{max(hist, key=lambda h: h.get("date", ""))["id"]}', "POST")
        arr("radarr", f'/api/v3/moviefile/{film["movieFile"]["id"]}', "DELETE")
        arr("radarr", "/api/v3/command", "POST", {"name": "MoviesSearch", "movieIds": [film["id"]]})
        return {"ok": True, "titre": film.get("title", "")}
    if i["Type"] == "Episode":
        serie = (jf(f"/Users/{uid}/Items/{i['SeriesId']}?Fields=ProviderIds") or {}) if RE_ID.match(i.get("SeriesId") or "") else {}
        tvdb = str((serie.get("ProviderIds") or {}).get("Tvdb") or "")
        series = arr("sonarr", f"/api/v3/series?tvdbId={tvdb}") if tvdb.isdigit() else arr("sonarr", "/api/v3/series")
        for se in series or []:
            fichier = next((f for f in arr("sonarr", f'/api/v3/episodefile?seriesId={se["id"]}') or [] if _meme_fichier(f, i)), None)
            if not fichier:
                continue
            _signal_frein(moi, i["Id"], "fichier")
            eps = [e["id"] for e in arr("sonarr", f'/api/v3/episode?episodeFileId={fichier["id"]}') or []]
            hist = [h for h in arr("sonarr", f'/api/v3/history/series?seriesId={se["id"]}&eventType=1') or [] if h.get("episodeId") in eps]
            if hist:
                arr("sonarr", f'/api/v3/history/failed/{max(hist, key=lambda h: h.get("date", ""))["id"]}', "POST")
            arr("sonarr", f'/api/v3/episodefile/{fichier["id"]}', "DELETE")
            arr("sonarr", "/api/v3/command", "POST", {"name": "EpisodeSearch", "episodeIds": eps})
            return {"ok": True, "titre": se.get("title", "")}
        raise LookupError("introuvable")
    raise ValueError("une série entière ne se remplace pas d'un coup : ouvrir l'épisode")


def signal_note(moi, corps):
    n = CFG.get("ntfy") or {}
    if not n.get("serveur") or not n.get("sujet"):
        raise LookupError("pas-d-alertes")
    _uid, i = _signal_element(moi, str(corps.get("id", "")))
    texte = re.sub(r"\s+", " ", str(corps.get("texte") or "")).strip()[:500]
    if not texte:
        raise ValueError("message vide")
    _signal_frein(moi, i["Id"], "note", 120)
    titre = i.get("Name", "") + (f' ({i["ProductionYear"]})' if i.get("ProductionYear") else "")
    if i["Type"] == "Episode":
        titre = f'{i.get("SeriesName", "")} S{int(i.get("ParentIndexNumber") or 0):02d}E{int(i.get("IndexNumber") or 0):02d}'
    qui = moi.get("affiche") or moi.get("nom", "")
    http("POST", f'{n["serveur"].rstrip("/")}/{n["sujet"]}',
         {"Title": "=?UTF-8?B?" + base64.b64encode(f"Problème signalé : {titre}".encode()).decode() + "?=", "Tags": "warning", "Content-Type": "text/plain; charset=utf-8"},
         f"{qui} : {texte}", opener=urllib.request.build_opener(), timeout=10)
    return {"ok": True}


# ───────────────────────────── Radarr / Sonarr / Lidarr ─────────────────────────────
def arr(nom, chemin, methode="GET", corps=None):
    s = svc(nom)
    if not s:
        raise Upstream("non installé")
    return http(methode, s["url"] + chemin, {"X-Api-Key": s.get("key", "")}, corps, timeout=15 if methode != "GET" else 6)


def file_arr():
    """Files d'attente des trois applis, indexées par empreinte du torrent (pour les relier au client)."""
    sortie = {}

    def un(nom, version, extra, etiquette):
        try:
            r = arr(nom, f"/api/{version}/queue?page=1&pageSize=100{extra}") or {}
        except Upstream:
            return
        for q in r.get("records", []):
            sortie[str(q.get("downloadId", "")).lower()] = {"appli": nom, "libelle": etiquette(q),
                                                             "statut": q.get("trackedDownloadState", ""),
                                                             "avert": q.get("trackedDownloadStatus", "ok") != "ok"}
    un("radarr", "v3", "&includeMovie=true", lambda q: (q.get("movie") or {}).get("title") or q.get("title", ""))
    un("sonarr", "v3", "&includeSeries=true&includeEpisode=true",
       lambda q: f'{(q.get("series") or {}).get("title", "")} · S{int((q.get("episode") or {}).get("seasonNumber") or 0):02d}'
                 f'E{int((q.get("episode") or {}).get("episodeNumber") or 0):02d}')
    un("lidarr", "v1", "&includeArtist=true&includeAlbum=true",
       lambda q: f'{(q.get("artist") or {}).get("artistName", "")} — {(q.get("album") or {}).get("title", "")}')
    return sortie


def jour_local(utc):
    """« 2026-12-30T01:00:00Z » → la date d'ici : diffusé à 1 h en UTC, c'est encore la veille à New York."""
    try:
        return datetime.fromisoformat(str(utc).replace("Z", "+00:00")).astimezone().date().isoformat()
    except ValueError:
        return ""


def calendrier(jours=14):
    debut = date.today()
    fin = debut + timedelta(days=jours)
    d, f = debut.isoformat(), fin.isoformat()
    evts, pannes, essais = [], [], 0
    for nom, v, lib in (("radarr", "v3", "film"), ("sonarr", "v3", "serie"), ("lidarr", "v1", "album")):
        if not svc(nom):
            continue
        essais += 1
        try:
            extra = "&unmonitored=false" + ("&includeSeries=true" if nom == "sonarr" else "&includeArtist=true" if nom == "lidarr" else "")
            for x in arr(nom, f"/api/{v}/calendar?start={d}&end={f}{extra}") or []:
                if nom == "radarr":
                    quand = x.get("digitalRelease") or x.get("physicalRelease") or x.get("inCinemas") or ""
                    titre, sous, ok = x.get("title", ""), "", x.get("hasFile", False)
                elif nom == "sonarr":
                    quand = jour_local(x.get("airDateUtc")) or x.get("airDate") or ""
                    titre = (x.get("series") or {}).get("title", "")
                    sous = f'S{int(x.get("seasonNumber") or 0):02d}E{int(x.get("episodeNumber") or 0):02d} · {x.get("title", "")}'
                    ok = x.get("hasFile", False)
                else:
                    quand = x.get("releaseDate") or ""
                    titre, sous, ok = x.get("title", ""), (x.get("artist") or {}).get("artistName", ""), False
                if quand[:10] and d <= quand[:10] <= f:
                    evts.append({"date": quand[:10], "type": lib, "titre": titre, "sous": sous, "present": bool(ok)})
        except Upstream as e:
            pannes.append(f"{nom} : {e}")
    if pannes and len(pannes) == essais:      # tout est en panne : le dire, plutôt que d'afficher un calendrier vide
        raise Upstream("; ".join(pannes))
    evts.sort(key=lambda e: (e["date"], e["titre"]))
    return evts


# ───────────────────────────── Navidrome (API Subsonic) ─────────────────────────────
def nd_params():
    s = svc("navidrome")
    sel = secrets.token_hex(6)
    jeton = hashlib.md5((s.get("pass", "") + sel).encode()).hexdigest()  # noqa: S324 : imposé par le protocole Subsonic
    return urllib.parse.urlencode({"u": s.get("user", ""), "t": jeton, "s": sel, "v": "1.16.1", "c": "pont", "f": "json"})


ALBUM_TRIS = {"recent": "newest", "titre": "alphabeticalByName", "artiste": "alphabeticalByArtist", "hasard": "random",
              "frequent": "frequent"}


def albums_recents(tri="recent", debut=0, nombre=12):
    rep = nd("getAlbumList2", f'type={ALBUM_TRIS.get(tri, "newest")}&size={nombre}&offset={debut}')
    return [nd_album(a) for a in (rep.get("albumList2") or {}).get("album", [])]


def nd(methode, params=""):
    s = svc("navidrome")
    if not s:
        raise Upstream("non installé")
    r = http("GET", f'{s["url"]}/rest/{methode}?{params}{"&" if params else ""}{nd_params()}')
    rep = (r or {}).get("subsonic-response", {})
    if rep.get("status") != "ok":
        raise Upstream("Navidrome a refusé la connexion")
    return rep


def nd_album(a):
    pub = svc("navidrome").get("public", "")
    return {"id": a["id"], "titre": a.get("name", ""), "sous": a.get("artist", ""), "annee": a.get("year", ""),
            "image": f'/img/musique/{a["coverArt"]}' if a.get("coverArt") else "",
            "lien": f'{pub}/app/#/album/{a["id"]}/show' if pub else ""}


def artistes(tri="titre", debut=0, nombre=60):
    """Les artistes de la bibliothèque (un clic : leurs albums)."""
    tous = en_cache("nd-artistes", 120, lambda: [a for ix in (nd("getArtists").get("artists") or {}).get("index", [])
                                                  for a in ix.get("artist", [])])
    liste = sorted(tous, key=lambda a: (a.get("name") or "").casefold())
    if tri == "albums":
        liste.sort(key=lambda a: -(a.get("albumCount") or 0))
    elif tri == "hasard":
        liste = secrets.SystemRandom().sample(liste, len(liste))
    return {"total": len(liste), "elements": [
        {"id": a["id"], "titre": a.get("name", ""), "sous": a.get("albumCount") or 0,
         "image": f'/img/musique/{a.get("coverArt") or "ar-" + a["id"]}'} for a in liste[debut:debut + nombre]]}


def albums_artiste(ident):
    a = nd("getArtist", urllib.parse.urlencode({"id": ident})).get("artist") or {}
    albums = sorted(a.get("album", []), key=lambda x: -(x.get("year") or 0))
    return {"artiste": a.get("name", ""), "elements": [nd_album(x) for x in albums]}


def album(ident):
    """Un album et ses pistes, pour le lecteur de musique du Pont (le navigateur choisit : fichier d'origine s'il sait le
    lire, sinon MP3 converti par Navidrome)."""
    a = nd("getAlbum", urllib.parse.urlencode({"id": ident})).get("album") or {}
    if not a:
        raise Upstream("introuvable")
    pistes = [{"id": p["id"], "titre": p.get("title", ""), "artiste": p.get("artist", "") or a.get("artist", ""),
               "duree": p.get("duration") or 0, "piste": p.get("track") or 0, "disque": p.get("discNumber") or 0,
               "type": p.get("contentType", ""), "image": f'/img/musique/{p.get("coverArt") or a.get("coverArt")}' if p.get("coverArt") or a.get("coverArt") else ""}
              for p in a.get("song", []) if RE_MUSIQUE.match(str(p.get("id", "")))]
    return {**nd_album(a), "pistes": pistes}


# ───────────────────────────── Livres (bibliothèque Calibre, lecture seule) ─────────────────────────────
LIVRE_TRIS = {"recent": "b.timestamp DESC", "titre": "b.sort COLLATE NOCASE", "auteur": "b.author_sort COLLATE NOCASE, b.sort COLLATE NOCASE",
              "hasard": "random()"}


def calibre():
    db = os.path.join(LIVRES, "metadata.db")
    if not os.path.isfile(db):
        raise Upstream("bibliothèque introuvable")
    return sqlite3.connect(f"file:{db}?mode=ro", uri=True, timeout=5)


def livres(tri="recent", debut=0, nombre=60):
    pub = (svc("calibreweb") or {}).get("public", "")
    if not os.path.isfile(os.path.join(LIVRES, "metadata.db")):   # installation neuve : Calibre-Web n'a pas encore créé sa base
        return {"total": 0, "elements": []}
    with closing(calibre()) as c:
        total = c.execute("SELECT count(*) FROM books").fetchone()[0]
        lignes = c.execute(
            "SELECT b.id, b.title, (SELECT group_concat(replace(a.name, '|', ','), ', ') FROM books_authors_link l JOIN authors a ON a.id = l.author"
            " WHERE l.book = b.id), b.has_cover, substr(b.pubdate, 1, 4) FROM books b "
            f"ORDER BY {LIVRE_TRIS.get(tri, LIVRE_TRIS['recent'])} LIMIT ? OFFSET ?", (nombre, debut)).fetchall()
    return {"total": total, "elements": [
        {"id": str(i), "titre": titre or "", "sous": auteurs or "", "annee": an if an and an > "1000" else "",
         "image": f"/img/livre/{i}" if couv else "", "lien": f"{pub}/book/{i}" if pub else ""}
        for i, titre, auteurs, couv, an in lignes]}


def couverture(ident):
    with closing(calibre()) as c:
        r = c.execute("SELECT path, has_cover FROM books WHERE id = ?", (int(ident),)).fetchone()
    if not r or not r[1]:
        return None
    racine = os.path.realpath(LIVRES)
    f = os.path.realpath(os.path.join(racine, r[0], "cover.jpg"))
    if not f.startswith(racine + os.sep):
        return None
    with open(f, "rb") as fh:
        return fh.read(6_000_000)


# Formats proposés au navigateur (les autres restent dans Calibre-Web) ; PDF s'ouvre dans l'onglet, le reste se télécharge
# et s'ouvre dans l'appli de lecture du téléphone ou de l'ordinateur.
FORMATS_LIVRE = {"EPUB": "application/epub+zip", "PDF": "application/pdf", "KEPUB": "application/kepub+zip", "AZW3": "application/vnd.amazon.ebook",
                 "MOBI": "application/x-mobipocket-ebook", "CBZ": "application/vnd.comicbook+zip", "CBR": "application/vnd.comicbook-rar",
                 "FB2": "application/x-fictionbook+xml", "TXT": "text/plain; charset=utf-8"}


def livre(ident):
    """Fiche d'un livre : auteurs, résumé, formats disponibles (taille)."""
    with closing(calibre()) as c:
        r = c.execute("SELECT b.title, (SELECT group_concat(replace(a.name, '|', ','), ', ') FROM books_authors_link l JOIN authors a ON a.id = l.author"
                      " WHERE l.book = b.id), b.has_cover, substr(b.pubdate, 1, 4), (SELECT text FROM comments WHERE book = b.id) FROM books b WHERE b.id = ?",
                      (int(ident),)).fetchone()
        if not r:
            raise Upstream("introuvable")
        formats = c.execute("SELECT format, uncompressed_size FROM data WHERE book = ? ORDER BY format", (int(ident),)).fetchall()
    titre, auteurs, couv, an, resume = r
    resume = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", resume or "")).strip()   # Calibre garde le résumé en HTML
    return {"id": str(ident), "titre": titre or "", "sous": auteurs or "", "annee": an if an and an > "1000" else "",
            "image": f"/img/livre/{ident}" if couv else "", "resume": resume[:1200],
            "formats": [{"format": f.upper(), "taille": t or 0} for f, t in formats if f.upper() in FORMATS_LIVRE]}


def fichier_livre(ident, fmt):
    """Chemin du fichier d'un livre dans ce format (dans la bibliothèque, jamais ailleurs) et son nom pour le téléchargement."""
    with closing(calibre()) as c:
        r = c.execute("SELECT b.path, d.name FROM books b JOIN data d ON d.book = b.id WHERE b.id = ? AND upper(d.format) = ?",
                      (int(ident), fmt)).fetchone()
    if not r:
        return None, ""
    racine = os.path.realpath(LIVRES)
    f = os.path.realpath(os.path.join(racine, r[0], f"{r[1]}.{fmt.lower()}"))
    if not f.startswith(racine + os.sep) or not os.path.isfile(f):
        return None, ""
    return f, f"{r[1]}.{fmt.lower()}"


# Envoi sur la liseuse (Kindle, PocketBook) : le Pont dépose seulement une demande ; l'hôte (root) vérifie tout et envoie
# par la boîte du capitaine. L'état (adresse masquée, dernier envoi) revient dans /data/liseuses.json.
def liseuse(nom):
    try:
        with open(os.path.join(os.path.dirname(CONFIG_PATH), "liseuses.json"), encoding="utf-8") as f:
            d = json.load(f)
    except (OSError, ValueError):
        d = {}
    m = (d.get("membres") or {}).get(nom) or {}
    return {"possible": bool(d.get("possible")), "expediteur": d.get("expediteur", ""), "adresse": m.get("adresse", ""),
            "service": m.get("service", ""), "dernier": m.get("dernier") or {}}


RE_LISEUSE = re.compile(r"[A-Za-z0-9][A-Za-z0-9._%+-]{0,63}@(kindle\.com|free\.kindle\.com|pbsync\.com)")


def demande_liseuse(moi, corps):
    action = corps.get("action")
    if action == "adresse":
        a = str(corps.get("adresse", "")).strip().lower()
        if a and not RE_LISEUSE.fullmatch(a):
            raise ValueError("adresse-invalide")
        d = {"action": "adresse", "nom": moi["nom"], "adresse": a}
    elif action == "envoi":
        ident = str(corps.get("id", ""))
        if not ident.isdigit() or len(ident) > 9:
            raise ValueError("identifiant invalide")
        d = {"action": "envoi", "nom": moi["nom"], "livre": int(ident)}
    else:
        raise ValueError("action inconnue")
    try:
        en_attente = sum(n.endswith(".req") for n in os.listdir(ENVOIS))
    except OSError:
        raise Upstream("envoi indisponible")
    if en_attente >= 30:   # l'hôte ne suit plus : on n'empile pas
        raise PermissionError("occupe")
    try:
        n = secrets.token_hex(8)
        tmp = os.path.join(ENVOIS, f".{n}.tmp")
        with open(tmp, "x", encoding="utf-8") as f:
            json.dump(d, f)
        os.replace(tmp, os.path.join(ENVOIS, f"{n}.req"))
    except OSError:
        raise Upstream("envoi indisponible")
    return {"ok": True, "quand": int(time.time())}

# ───────────────────────────── clients de téléchargement (au choix) ─────────────────────────────
class Torrents:
    """Interface commune. Chaque client la remplit ; le reste du Pont ne sait pas lequel tourne.
    Éléments rendus : id, nom, etat (telechargement|bloque|partage|pause|attente|verif|erreur), progres 0..1,
    taille, bas, haut, eta (s ou None), categorie, hash."""
    nom = "?"

    def __init__(self, s):
        self.s = s
        self.url = s["url"].rstrip("/")

    def liste(self):
        raise NotImplementedError

    def agir(self, action, ident, supprimer_fichiers=False):
        raise NotImplementedError

    def vitesses(self, items):
        return sum(i["bas"] for i in items), sum(i["haut"] for i in items)

    def version(self):
        raise NotImplementedError


class QBittorrent(Torrents):
    nom = "qBittorrent"
    _ETATS = {"downloading": "telechargement", "forcedDL": "telechargement", "metaDL": "telechargement", "forcedMetaDL": "telechargement",
              "stalledDL": "bloque", "uploading": "partage", "forcedUP": "partage", "stalledUP": "partage",
              "pausedDL": "pause", "pausedUP": "pause", "stoppedDL": "pause", "stoppedUP": "pause",
              "queuedDL": "attente", "queuedUP": "attente", "checkingDL": "verif", "checkingUP": "verif",
              "checkingResumeData": "verif", "moving": "verif", "allocating": "verif", "error": "erreur", "missingFiles": "erreur"}

    def __init__(self, s):
        super().__init__(s)
        self.jar = cookiejar.CookieJar()
        self.op = urllib.request.build_opener(urllib.request.ProxyHandler({}), urllib.request.HTTPCookieProcessor(self.jar))

    def _appel(self, methode, chemin, corps=None, nouvel_essai=True):
        h = {"Referer": self.url}
        if methode == "POST" and isinstance(corps, dict):
            corps, h["Content-Type"] = urllib.parse.urlencode(corps), "application/x-www-form-urlencoded"
        try:
            return http(methode, self.url + chemin, h, corps, opener=self.op)
        except Upstream as e:
            if nouvel_essai and "403" in str(e) and self.s.get("user"):   # hors liste blanche du réseau : ouvrir une session
                http("POST", self.url + "/api/v2/auth/login", {"Referer": self.url},
                     urllib.parse.urlencode({"username": self.s["user"], "password": self.s.get("pass", "")}), opener=self.op)
                return self._appel(methode, chemin, corps, False)
            raise

    def liste(self):
        out = []
        for t in self._appel("GET", "/api/v2/torrents/info") or []:
            out.append({"id": t["hash"], "hash": t["hash"], "nom": t.get("name", ""), "etat": self._ETATS.get(t.get("state"), "attente"),
                        "progres": round(t.get("progress", 0), 4), "taille": t.get("size", 0), "bas": t.get("dlspeed", 0),
                        "haut": t.get("upspeed", 0), "eta": t.get("eta") if 0 <= t.get("eta", -1) < 8640000 else None,
                        "categorie": t.get("category", "")})
        return out

    def agir(self, action, ident, supprimer_fichiers=False):
        # qBittorrent 5 : stop/start (pause/resume avant) ; on essaie le nouveau nom puis l'ancien.
        if action in ("pause", "reprise"):
            nouveau, ancien = ("stop", "pause") if action == "pause" else ("start", "resume")
            try:
                self._appel("POST", f"/api/v2/torrents/{nouveau}", {"hashes": ident})
            except Upstream:
                self._appel("POST", f"/api/v2/torrents/{ancien}", {"hashes": ident})
        elif action == "supprimer":
            self._appel("POST", "/api/v2/torrents/delete", {"hashes": ident, "deleteFiles": "true" if supprimer_fichiers else "false"})

    def version(self):
        return self._appel("GET", "/api/v2/app/version")


class Transmission(Torrents):
    nom = "Transmission"
    _ETATS = {0: "pause", 1: "attente", 2: "verif", 3: "attente", 4: "telechargement", 5: "attente", 6: "partage"}

    def __init__(self, s):
        super().__init__(s)
        self.session = ""
        self.rpc_url = self.url + ("" if self.url.endswith("/rpc") else "/transmission/rpc")

    def _rpc(self, methode, args=None, essai=True):
        h = {"X-Transmission-Session-Id": self.session}
        if self.s.get("user"):
            import base64
            h["Authorization"] = "Basic " + base64.b64encode(f'{self.s["user"]}:{self.s.get("pass", "")}'.encode()).decode()
        try:
            r = http("POST", self.rpc_url, h, {"method": methode, "arguments": args or {}})
        except Upstream as e:
            if essai and "409" in str(e):     # Transmission demande d'abord un identifiant de session
                req = urllib.request.Request(self.rpc_url, data=b"{}", method="POST", headers=h)
                try:
                    _SANS_PROXY.open(req, timeout=6).close()
                except urllib.error.HTTPError as e2:
                    self.session = e2.headers.get("X-Transmission-Session-Id", "")
                except (urllib.error.URLError, OSError):
                    raise Upstream("injoignable") from None
                return self._rpc(methode, args, False)
            raise
        if not isinstance(r, dict) or r.get("result") != "success":
            raise Upstream("Transmission a refusé la demande")
        return r.get("arguments") or {}

    def liste(self):
        champs = ["id", "hashString", "name", "status", "percentDone", "totalSize", "rateDownload", "rateUpload", "eta", "labels", "error"]
        out = []
        for t in self._rpc("torrent-get", {"fields": champs}).get("torrents", []):
            etat = self._ETATS.get(t.get("status"), "attente")
            if t.get("error"):
                etat = "erreur"
            elif etat == "telechargement" and t.get("rateDownload", 0) == 0:
                etat = "bloque"
            out.append({"id": t["hashString"], "hash": t["hashString"], "nom": t.get("name", ""), "etat": etat,
                        "progres": round(t.get("percentDone", 0), 4), "taille": t.get("totalSize", 0),
                        "bas": t.get("rateDownload", 0), "haut": t.get("rateUpload", 0),
                        "eta": t["eta"] if t.get("eta", -1) >= 0 else None, "categorie": (t.get("labels") or [""])[0]})
        return out

    def agir(self, action, ident, supprimer_fichiers=False):
        if action == "pause":
            self._rpc("torrent-stop", {"ids": [ident]})
        elif action == "reprise":
            self._rpc("torrent-start", {"ids": [ident]})
        elif action == "supprimer":
            self._rpc("torrent-remove", {"ids": [ident], "delete-local-data": bool(supprimer_fichiers)})

    def version(self):
        return self._rpc("session-get", {"fields": ["version"]}).get("version", "")


class Deluge(Torrents):
    nom = "Deluge"
    _ETATS = {"Downloading": "telechargement", "Seeding": "partage", "Paused": "pause", "Checking": "verif", "Queued": "attente",
              "Error": "erreur", "Moving": "verif", "Allocating": "verif"}

    def __init__(self, s):
        super().__init__(s)
        self.jar = cookiejar.CookieJar()
        self.op = urllib.request.build_opener(urllib.request.ProxyHandler({}), urllib.request.HTTPCookieProcessor(self.jar))
        self.n = 0
        self.connecte = False

    def _rpc(self, methode, params=None, essai=True):
        self.n += 1
        try:
            r = http("POST", self.url + "/json", {}, {"method": methode, "params": params or [], "id": self.n}, opener=self.op)
        except Upstream:
            self.connecte = False
            raise
        if not isinstance(r, dict) or r.get("error"):
            if essai and methode != "auth.login":
                self._ouvrir()
                return self._rpc(methode, params, False)
            raise Upstream("Deluge a refusé la demande")
        return r.get("result")

    def _ouvrir(self):
        if not self._rpc("auth.login", [self.s.get("pass", "deluge")], False):
            raise Upstream("mot de passe Deluge refusé")
        hotes = self._rpc("web.get_hosts", [], False) or []
        if hotes and not self._rpc("web.connected", [], False):
            self._rpc("web.connect", [hotes[0][0]], False)
        self.connecte = True

    def liste(self):
        cles = ["name", "state", "progress", "total_size", "download_payload_rate", "upload_payload_rate", "eta", "label", "message"]
        r = self._rpc("web.update_ui", [cles, {}]) or {}
        out = []
        for h, t in (r.get("torrents") or {}).items():
            etat = self._ETATS.get(t.get("state"), "attente")
            if etat == "telechargement" and t.get("download_payload_rate", 0) == 0:
                etat = "bloque"
            out.append({"id": h, "hash": h, "nom": t.get("name", ""), "etat": etat, "progres": round(t.get("progress", 0) / 100, 4),
                        "taille": t.get("total_size", 0), "bas": t.get("download_payload_rate", 0), "haut": t.get("upload_payload_rate", 0),
                        "eta": t["eta"] if t.get("eta", 0) > 0 else None, "categorie": t.get("label", "")})
        return out

    def agir(self, action, ident, supprimer_fichiers=False):
        if action == "pause":
            self._rpc("core.pause_torrent", [[ident]])
        elif action == "reprise":
            self._rpc("core.resume_torrent", [[ident]])
        elif action == "supprimer":
            self._rpc("core.remove_torrent", [ident, bool(supprimer_fichiers)])

    def version(self):
        return self._rpc("daemon.get_version") or ""


CLIENTS = {"qbittorrent": QBittorrent, "transmission": Transmission, "deluge": Deluge}
_client = None


def client():
    global _client
    s = svc("torrent")
    if not s:
        raise Upstream("non installé")
    if _client is None or _client.s is not s:
        _client = CLIENTS.get(s.get("kind", "qbittorrent"), QBittorrent)(s)
    return _client


_ARRET = re.compile(r"^(?:480p|576p|720p|1080p|1080i|2160p|4k|uhd|hdr\d*|dv|bluray|blu-ray|bdrip|brrip|bdremux|remux|web-dl|webdl|webrip|web|hdtv|dvdrip|dvd|"
                    r"x264|x265|h264|h265|h\.264|h\.265|hevc|avc|av1|xvid|truefrench|french|vff|vfq|vfi|vostfr|vo|multi|vf|subfrench|"
                    r"flac|mp3|aac|ac3|eac3|dts|dd5|atmos|320|v0|repack|proper|extended|unrated|remastered|restored|integrale|complete|internal)$", re.I)
_SAISON = re.compile(r"^s(\d{1,2})(?:e(\d{1,3}))?$", re.I)
_AN = re.compile(r"^(?:19|20)\d\d$")


def titre_propre(nom):
    """« Metropolis.1927.Restored.1080p.BluRay.x265-GRP » -> « Metropolis (1927) » ; « Show.S01E05.720p » -> « Show · S01E05 »."""
    t = re.sub(r"\[[^\]]*\]", " ", str(nom or ""))
    t = re.sub(r"\.(mkv|mp4|avi|m4v|iso|zip|rar)$", "", t, flags=re.I)
    if " " not in t.strip():
        t = t.replace(".", " ").replace("_", " ")
    mots = [m for m in re.split(r"[\s]+", t.replace("(", " ").replace(")", " ")) if m]
    fin = len(mots)
    saison = ""
    for i, m in enumerate(mots):
        if i == 0:
            continue
        sm = _SAISON.match(m)
        if sm:
            saison = f"S{int(sm.group(1)):02d}" + (f"E{int(sm.group(2)):02d}" if sm.group(2) else "")
            fin = i
            break
        if _ARRET.match(m):
            fin = i
            break
    avant = mots[:fin]
    annee = ""
    for i in range(len(avant) - 1, 0, -1):
        if _AN.match(avant[i]):
            annee = avant[i]
            avant = avant[:i]
            break
    base = " ".join(avant).strip(" -._") or str(nom or "")
    if saison:
        return f"{base} · {saison}"
    return f"{base} ({annee})" if annee else base


def telechargements():
    c = client()
    items = c.liste()
    liens = en_cache("file-arr", 10, file_arr)
    for t in items:
        t["arr"] = liens.get(str(t["hash"]).lower())
        t["titre"] = (t["arr"] or {}).get("libelle") or titre_propre(t["nom"])
    items.sort(key=lambda t: (t["etat"] not in ("telechargement", "bloque"), t["progres"] >= 1, -t["bas"], t["nom"].lower()))
    bas, haut = c.vitesses(items)
    return {"client": c.nom, "bas": bas, "haut": haut, "elements": items[:200]}


# ───────────────────────────── état des services ─────────────────────────────
def sonde(nom):
    s = svc(nom)
    t0 = time.time()
    try:
        if nom == "navidrome":
            http("GET", f'{s["url"]}/rest/ping.view?{nd_params()}', timeout=4)
        elif nom == "torrent":
            client().version()
        else:
            chemin = {"jellyfin": "/health", "seerr": "/api/v1/status"}.get(nom, "/ping")
            http("GET", s["url"] + chemin, timeout=4, brut=True)
        return {"ok": True, "ms": int((time.time() - t0) * 1000)}
    except Upstream as e:
        return {"ok": False, "motif": str(e)}


NOMS = {"jellyfin": "Jellyfin", "seerr": "Seerr", "radarr": "Radarr", "sonarr": "Sonarr", "lidarr": "Lidarr", "navidrome": "Navidrome",
        "prowlarr": "Prowlarr", "torrent": None, "plex": "Plex", "airsonic": "Airsonic-Advanced", "calibreweb": "Calibre-Web",
        "metube": "MeTube", "invidious": "Invidious", "bindery": "Bindery"}
ROLES = {"jellyfin": "video", "plex": "video", "seerr": "demandes", "radarr": "films", "sonarr": "series", "lidarr": "musique-auto",
         "navidrome": "musique", "airsonic": "musique", "prowlarr": "sites", "torrent": "telechargement", "calibreweb": "livres",
         "metube": "metube", "invidious": "youtube", "bindery": "livres-auto"}
SONDES = ("jellyfin", "seerr", "radarr", "sonarr", "lidarr", "navidrome", "prowlarr", "torrent")
# Conteneur de chaque service (état relevé chaque minute par stack-status.sh, comme les voyants de l'accueil classique)
CONTENEUR = {"torrent": "qbittorrent", "airsonic": "airsonic"}
# Coulisses (admin seulement) : tout le reste du navire, sous un nom lisible ; les conteneurs inconnus gardent le leur
COULISSES = {"gluetun": "VPN (Gluetun)", "bazarr": "Bazarr", "pihole": "Pi-hole", "authentik-server": "Authentik", "authentik-worker": "Authentik (tâches)",
             "authentik-redis": "Redis (Authentik)", "postgresql": "PostgreSQL", "uptimekuma": "Uptime Kuma", "portainer": "Portainer",
             "flaresolverr": "FlareSolverr", "crossseed": "cross-seed", "autobrr": "autobrr", "invidious-db": "PostgreSQL (Invidious)",
             "invidious-companion": "Invidious companion", "appareils-web": "Réglages et Appareils", "pont-web": "Le Pont",
             "traefik": "Traefik", "homer": "Accueil classique (Homer)", "plex": "Plex", "whisper": "Whisper"}


def sante(admin=False):
    applis = {a.get("id"): a for a in (systeme() or {}).get("applis", []) if isinstance(a, dict)}

    def par_conteneur(c):
        a = applis.get(c)
        if not a:
            return {"ok": None}
        return {"ok": True} if a.get("etat") == "ok" else {"ok": None, "demarre": True} if a.get("etat") == "wait" \
            else {"ok": False, "motif": str(a.get("statut") or "arrêté")[:60]}

    def un(nom):
        s = svc(nom)
        nom_aff = NOMS.get(nom) or (CLIENTS.get(s.get("kind"), CLIENTS["qbittorrent"]).nom if nom == "torrent" and s else nom)
        r = en_cache(f"sonde-{nom}", 15, lambda: sonde(nom)) if nom in SONDES and s.get("url") else par_conteneur(CONTENEUR.get(nom, nom))
        return {"id": nom, "nom": nom_aff, "role": ROLES.get(nom, ""), "ouvrir": s.get("public", ""), **r}
    services = list(CFG.get("services") or {})
    liste = [un(n) for n in services]
    if admin:
        vus = {CONTENEUR.get(n, n) for n in services}
        liste += [{"id": c, "nom": COULISSES.get(c, c), "role": "", "ouvrir": "", "coulisses": True, **par_conteneur(c)}
                  for c in applis if c not in vus]
    return liste


# ───────────────────────────── catalogue : le cœur et ses alternatives ─────────────────────────────
# niveau : "installe" (dans le navire), "script" (déjà au choix dans Réglages), "pont" (le Pont sait lui parler : à installer
# soi-même puis le déclarer), "idee" (une piste, rien n'est branché). Ce catalogue ne promet que ce qui existe.
CATALOGUE = [
    {"id": "video", "titre": {"fr": "Films et séries", "en": "Movies & shows"}, "choix": [
        {"id": "jellyfin", "nom": "Jellyfin", "niveau": "installe", "tag": {"fr": "Conseillé", "en": "Recommended"},
         "desc": {"fr": "Libre, sans compte en ligne, profils et contrôle parental.", "en": "Free software, no online account, profiles and parental controls."}},
        {"id": "plex", "nom": "Plex", "niveau": "script", "tag": {"fr": "Le plus répandu", "en": "Most widespread"},
         "desc": {"fr": "Applis sur tous les écrans ; compte plex.tv obligatoire, options payantes.", "en": "Apps on every screen; plex.tv account required, paid extras."}},
        {"id": "emby", "nom": "Emby", "niveau": "idee",
         "desc": {"fr": "Le cousin dont Jellyfin est né ; partiellement propriétaire.", "en": "The project Jellyfin forked from; partly proprietary."}}]},
    {"id": "musique", "titre": {"fr": "Musique", "en": "Music"}, "choix": [
        {"id": "navidrome", "nom": "Navidrome", "niveau": "installe", "tag": {"fr": "Conseillé", "en": "Recommended"},
         "desc": {"fr": "Léger et rapide, compatible avec les applis Subsonic.", "en": "Light and fast, works with Subsonic apps."}},
        {"id": "airsonic", "nom": "Airsonic-Advanced", "niveau": "script",
         "desc": {"fr": "Interface classique, podcasts ; plus lourd (Java).", "en": "Classic interface, podcasts; heavier (Java)."}},
        {"id": "gonic", "nom": "Gonic", "niveau": "idee",
         "desc": {"fr": "Minimaliste, très léger, API Subsonic.", "en": "Minimal and very light, Subsonic API."}}]},
    {"id": "telechargement", "titre": {"fr": "Client de téléchargement", "en": "Download client"}, "choix": [
        {"id": "qbittorrent", "nom": "qBittorrent", "niveau": "installe", "tag": {"fr": "Conseillé", "en": "Recommended"},
         "desc": {"fr": "Le plus complet, interface web soignée.", "en": "Most complete, polished web UI."}},
        {"id": "transmission", "nom": "Transmission", "niveau": "pont",
         "desc": {"fr": "Très léger et simple ; idéal sur un petit PC.", "en": "Very light and simple; ideal on a small PC."}},
        {"id": "deluge", "nom": "Deluge", "niveau": "pont",
         "desc": {"fr": "Léger, extensible par modules.", "en": "Light, extensible with plugins."}},
        {"id": "rtorrent", "nom": "rTorrent / ruTorrent", "niveau": "idee",
         "desc": {"fr": "Ultra léger, pour les habitués.", "en": "Ultra light, for power users."}}]},
    {"id": "demandes", "titre": {"fr": "Demandes", "en": "Requests"}, "choix": [
        {"id": "seerr", "nom": "Seerr", "niveau": "installe", "tag": {"fr": "Conseillé", "en": "Recommended"},
         "desc": {"fr": "Fusion d'Overseerr et de Jellyseerr, pour Jellyfin, Plex et Emby.", "en": "Merger of Overseerr and Jellyseerr, for Jellyfin, Plex and Emby."}}]},
    {"id": "sites", "titre": {"fr": "Sites de recherche", "en": "Indexers"}, "choix": [
        {"id": "prowlarr", "nom": "Prowlarr", "niveau": "installe", "tag": {"fr": "Conseillé", "en": "Recommended"},
         "desc": {"fr": "Se branche tout seul sur Radarr, Sonarr et Lidarr.", "en": "Plugs into Radarr, Sonarr and Lidarr by itself."}},
        {"id": "jackett", "nom": "Jackett", "niveau": "idee",
         "desc": {"fr": "L'ancêtre, encore très utilisé ; à brancher à la main.", "en": "The veteran, still widely used; wired by hand."}}]},
    {"id": "livres", "titre": {"fr": "Livres", "en": "Books"}, "choix": [
        {"id": "calibreweb", "nom": "Calibre-Web", "niveau": "installe", "tag": {"fr": "Conseillé", "en": "Recommended"},
         "desc": {"fr": "Bibliothèque de livres, liseuses et OPDS.", "en": "Book library, e-readers and OPDS."}},
        {"id": "kavita", "nom": "Kavita", "niveau": "idee",
         "desc": {"fr": "Moderne, BD et mangas en plus des livres.", "en": "Modern, comics and manga as well as books."}},
        {"id": "audiobookshelf", "nom": "Audiobookshelf", "niveau": "idee",
         "desc": {"fr": "Livres audio et podcasts.", "en": "Audiobooks and podcasts."}}]},
]


# Autres langues du catalogue (allemand, espagnol, italien, portugais du Brésil), rangées par texte français.
CATALOGUE_LANGUES = {
    "Films et séries": ("Filme und Serien", "Películas y series", "Film e serie", "Filmes e séries"),
    "Musique": ("Musik", "Música", "Musica", "Música"),
    "Client de téléchargement": ("Download-Client", "Cliente de descargas", "Client di download", "Cliente de download"),
    "Demandes": ("Wünsche", "Peticiones", "Richieste", "Pedidos"),
    "Sites de recherche": ("Suchseiten", "Sitios de búsqueda", "Siti di ricerca", "Sites de busca"),
    "Livres": ("Bücher", "Libros", "Libri", "Livros"),
    "Conseillé": ("Empfohlen", "Recomendado", "Consigliato", "Recomendado"),
    "Le plus répandu": ("Am weitesten verbreitet", "El más extendido", "Il più diffuso", "O mais difundido"),
    "Libre, sans compte en ligne, profils et contrôle parental.": (
        "Frei, ohne Online-Konto, mit Profilen und Jugendschutz.", "Libre, sin cuenta en línea, perfiles y control parental.",
        "Libero, senza account online, profili e parental control.", "Livre, sem conta online, perfis e controle parental."),
    "Applis sur tous les écrans ; compte plex.tv obligatoire, options payantes.": (
        "Apps für jeden Bildschirm; plex.tv-Konto Pflicht, kostenpflichtige Extras.", "Apps en todas las pantallas; cuenta plex.tv obligatoria, extras de pago.",
        "App su ogni schermo; account plex.tv obbligatorio, extra a pagamento.", "Apps em todas as telas; conta plex.tv obrigatória, extras pagos."),
    "Le cousin dont Jellyfin est né ; partiellement propriétaire.": (
        "Das Projekt, aus dem Jellyfin hervorging; teilweise proprietär.", "El proyecto del que nació Jellyfin; en parte privativo.",
        "Il progetto da cui è nato Jellyfin; in parte proprietario.", "O projeto do qual o Jellyfin nasceu; em parte proprietário."),
    "Léger et rapide, compatible avec les applis Subsonic.": (
        "Leicht und schnell, funktioniert mit Subsonic-Apps.", "Ligero y rápido, compatible con las apps Subsonic.",
        "Leggero e veloce, compatibile con le app Subsonic.", "Leve e rápido, compatível com os apps Subsonic."),
    "Interface classique, podcasts ; plus lourd (Java).": (
        "Klassische Oberfläche, Podcasts; schwerer (Java).", "Interfaz clásica, pódcasts; más pesado (Java).",
        "Interfaccia classica, podcast; più pesante (Java).", "Interface clássica, podcasts; mais pesado (Java)."),
    "Minimaliste, très léger, API Subsonic.": (
        "Minimalistisch, sehr leicht, Subsonic-API.", "Minimalista, muy ligero, API Subsonic.",
        "Minimale, leggerissimo, API Subsonic.", "Minimalista, muito leve, API Subsonic."),
    "Le plus complet, interface web soignée.": (
        "Der vollständigste, gepflegte Weboberfläche.", "El más completo, interfaz web cuidada.",
        "Il più completo, interfaccia web curata.", "O mais completo, interface web caprichada."),
    "Très léger et simple ; idéal sur un petit PC.": (
        "Sehr leicht und einfach; ideal für einen kleinen PC.", "Muy ligero y sencillo; ideal en un PC pequeño.",
        "Leggerissimo e semplice; ideale su un PC piccolo.", "Muito leve e simples; ideal num PC pequeno."),
    "Léger, extensible par modules.": (
        "Leicht, mit Plugins erweiterbar.", "Ligero, ampliable con módulos.", "Leggero, estendibile con plugin.", "Leve, expansível com plugins."),
    "Ultra léger, pour les habitués.": (
        "Ultraleicht, für Kenner.", "Ultraligero, para expertos.", "Ultraleggero, per esperti.", "Ultraleve, para quem já conhece."),
    "Fusion d'Overseerr et de Jellyseerr, pour Jellyfin, Plex et Emby.": (
        "Zusammenschluss von Overseerr und Jellyseerr, für Jellyfin, Plex und Emby.", "Fusión de Overseerr y Jellyseerr, para Jellyfin, Plex y Emby.",
        "Fusione di Overseerr e Jellyseerr, per Jellyfin, Plex ed Emby.", "Fusão do Overseerr e do Jellyseerr, para Jellyfin, Plex e Emby."),
    "Se branche tout seul sur Radarr, Sonarr et Lidarr.": (
        "Verbindet sich selbst mit Radarr, Sonarr und Lidarr.", "Se conecta solo a Radarr, Sonarr y Lidarr.",
        "Si collega da solo a Radarr, Sonarr e Lidarr.", "Conecta-se sozinho ao Radarr, Sonarr e Lidarr."),
    "L'ancêtre, encore très utilisé ; à brancher à la main.": (
        "Der Klassiker, noch viel genutzt; von Hand anzuschließen.", "El veterano, aún muy usado; se conecta a mano.",
        "Il veterano, ancora molto usato; da collegare a mano.", "O veterano, ainda muito usado; ligado à mão."),
    "Bibliothèque de livres, liseuses et OPDS.": (
        "Bücherbibliothek, E-Reader und OPDS.", "Biblioteca de libros, lectores electrónicos y OPDS.",
        "Biblioteca di libri, e-reader e OPDS.", "Biblioteca de livros, leitores digitais e OPDS."),
    "Moderne, BD et mangas en plus des livres.": (
        "Modern, Comics und Mangas zusätzlich zu Büchern.", "Moderno, cómics y manga además de libros.",
        "Moderno, fumetti e manga oltre ai libri.", "Moderno, HQs e mangás além dos livros."),
    "Livres audio et podcasts.": ("Hörbücher und Podcasts.", "Audiolibros y pódcasts.", "Audiolibri e podcast.", "Audiolivros e podcasts."),
}


# Applis montrées à la famille sur l'accueil (ordre d'affichage) : nom, icône (copiée de Homer dans /data/marque), rôle.
# Deux sortes : « lire » (regarder, écouter, lire : l'usage de tous les jours, mis en avant) et « demander » (ajouter un
# contenu ; le navire fait le reste tout seul, donc plus discret sur l'accueil).
APPLIS = [("jellyfin", "Jellyfin", "jellyfin.svg", "a_jellyfin", "lire"), ("plex", "Plex", "", "a_jellyfin", "lire"),
          ("navidrome", "Navidrome", "navidrome.svg", "a_navidrome", "lire"), ("airsonic", "Airsonic", "", "a_navidrome", "lire"),
          ("calibreweb", "Calibre-Web", "calibre-web.svg", "a_calibreweb", "lire"), ("invidious", "Invidious", "invidious.svg", "a_invidious", "lire"),
          ("seerr", "Seerr", "jellyseerr.svg", "a_seerr", "demander"), ("lidarr", "Lidarr", "lidarr.svg", "a_lidarr", "demander"),
          ("bindery", "Bindery", "bindery.svg", "a_bindery", "demander"), ("metube", "MeTube", "metube.svg", "a_metube", "demander")]
MARQUE = os.path.join(os.path.dirname(CONFIG_PATH), "marque")
RE_MARQUE = re.compile(r"^[a-z0-9-]{1,40}\.(svg|webp|png)$")


def applis():
    out = []
    for cle, nom, icone, role, sorte in APPLIS:
        s = svc(cle)
        if s and s.get("public"):
            a = {"id": cle, "nom": nom, "role": role, "sorte": sorte, "lien": s["public"]}
            if icone and os.path.isfile(os.path.join(MARQUE, icone)):
                a["icone"] = "/marque/" + icone
            out.append(a)
    return out


def admin_liens():
    """Cartes de la page Administration de l'accueil classique (Homer), écrites par le script dans services.json :
    groupe, id (nom de l'icône), nom affiché, adresse. Icône : celle de Homer, copiée dans marque/, si elle existe."""
    out = []
    for c in CFG.get("admin") or []:
        if not isinstance(c, dict) or not c.get("url") or not c.get("nom"):
            continue
        a = {"g": str(c.get("g", "")), "id": str(c.get("id", "")), "nom": str(c["nom"]), "url": str(c["url"])}
        icone = a["id"] + ".svg"
        if RE_MARQUE.match(icone) and os.path.isfile(os.path.join(MARQUE, icone)):
            a["icone"] = "/marque/" + icone
        out.append(a)
    return out


def manuels(admin):
    """Manuels posés par le script (accueil classique, assets/doc) : {"equipage": {"fr": {"html": …, "pdf": …}, …},
    "capitaine": {…}}. Le manuel du capitaine ne sert qu'à l'administrateur."""
    m = CFG.get("manuels") or {}
    out = {k: v for k, v in m.items() if isinstance(v, dict) and (k == "equipage" or (k == "capitaine" and admin))}
    return out


def logo():
    for nom in ("logo-anime.webp", "logo-anime.svg", "logo.svg"):
        if os.path.isfile(os.path.join(MARQUE, nom)):
            return "/marque/" + nom
    return ""


def meteo():
    """Météo de l'accueil : le relevé Open-Meteo que stack-status.sh garde déjà pour Homer (copié dans /data, 30 min)."""
    ville = CFG.get("ville", "")
    if not ville:
        return None
    try:
        with open(os.path.join(os.path.dirname(CONFIG_PATH), "meteo.json"), encoding="utf-8") as f:
            d = json.load(f)
        c, j = d["current"], d.get("daily") or {}
        return {"ville": ville, "t": round(c["temperature_2m"]), "code": int(c["weather_code"]), "jour": bool(c.get("is_day", 1)),
                "vent": round(c.get("wind_speed_10m") or 0),
                "min": round(j["temperature_2m_min"][0]) if j.get("temperature_2m_min") else None,
                "max": round(j["temperature_2m_max"][0]) if j.get("temperature_2m_max") else None}
    except (OSError, ValueError, KeyError, TypeError, IndexError):
        return None


def systeme():
    """Disque, CPU, RAM et VPN : les mesures du bandeau de Homer, écrites chaque minute par stack-status.sh (systeme.json)."""
    try:
        with open(os.path.join(os.path.dirname(CONFIG_PATH), "systeme.json"), encoding="utf-8") as f:
            d = json.load(f)
        return d if time.time() - d.get("maj", 0) < 600 else None   # plus de 10 min : relevé périmé, rien d'affiché
    except (OSError, ValueError, AttributeError):
        return None


def _traduire_catalogue():
    for cat in CATALOGUE:
        for bloc in [cat["titre"]] + [c[k] for c in cat["choix"] for k in ("tag", "desc") if k in c]:
            for lg, txt in zip(("de", "es", "it", "pt-BR"), CATALOGUE_LANGUES.get(bloc["fr"], ())):
                bloc.setdefault(lg, txt)


_traduire_catalogue()


def catalogue():
    services = CFG.get("services") or {}
    kind = (services.get("torrent") or {}).get("kind", "qbittorrent")
    out = []
    for cat in CATALOGUE:
        choix = []
        for c in cat["choix"]:
            actif = c["id"] in services or (cat["id"] == "telechargement" and c["id"] == kind and "torrent" in services)
            niveau = c["niveau"]
            if actif:
                niveau = "installe"
            elif niveau == "installe":
                niveau = "absent"          # prévu dans le navire mais pas actif (version légère, option coupée…)
            choix.append({**c, "niveau": niveau, "actif": actif})
        out.append({**cat, "choix": choix})
    return out


# ───────────────────────────── page, identité, routage ─────────────────────────────
RE_AVATAR = re.compile(r"^([a-z0-9-]{1,40}\.svg|catalogue\.json|galerie\.js)$")
TYPES = {".json": "application/json; charset=utf-8", ".html": "text/html; charset=utf-8", ".css": "text/css; charset=utf-8", ".js": "text/javascript; charset=utf-8",
         ".svg": "image/svg+xml", ".png": "image/png", ".webp": "image/webp", ".woff2": "font/woff2", ".webmanifest": "application/manifest+json"}
STATIQUES = {"/": "index.html", "/pont.css": "pont.css", "/pont.js": "pont.js", "/favicon.svg": "favicon.svg",
             "/manifest.webmanifest": "manifest.webmanifest",
             "/fonts/Bitter.woff2": "fonts/Bitter.woff2", "/fonts/DMSans.woff2": "fonts/DMSans.woff2",
             "/vendor/hls.light.min.js": "vendor/hls.light.min.js"}
RE_ID = re.compile(r"^[0-9a-fA-F]{32}$")
RE_TMDB = re.compile(r"^/[A-Za-z0-9_-]{5,80}\.(jpg|png|webp)$")
RE_MUSIQUE = re.compile(r"^[A-Za-z0-9._-]{1,80}$")
# Invité : porte ouverte par le script (INVITE, jamais sur un serveur exposé à Internet). Le cookie arrmada_invite fait passer
# Traefik par une route SANS Authentik ; le Pont ne donne alors que la lecture (API_INVITE), sans rien enregistrer.
RE_COOKIE_INVITE = re.compile(r"(?:^|;)\s*arrmada_invite=1(?:;|$)")
API_INVITE = {"/api/me", "/api/home", "/api/films", "/api/series", "/api/albums", "/api/artistes", "/api/artiste", "/api/album",
              "/api/livres", "/api/livre", "/api/lecture"}


def invite_ouvert():
    return bool((CFG.get("invite") or {}).get("actif"))
_images, _images_poids = {}, 0
IMAGES_MAX = 64_000_000   # octets gardés en mémoire (vieux PC, 4 Go)


def image(cle, charge):
    global _images_poids
    v = _images.get(cle)
    if v is None:
        v = charge()
        if _images_poids + len(v[2]) > IMAGES_MAX:
            _images.clear()
            _images_poids = 0
        _images[cle] = v
        _images_poids += len(v[2])
    return v


class H(BaseHTTPRequestHandler):
    server_version = "pont"
    timeout = 30   # demande jamais terminée : lâchée (les flux, eux, attendent plus longtemps : attendre_lecteur)

    def attendre_lecteur(self):
        """Film ou musique en pause : le navigateur ne lit plus rien, parfois longtemps ; ce n'est pas une panne."""
        self.connection.settimeout(3 * 3600)

    def log_message(self, *a):
        pass

    def envoyer(self, code, corps, ctype="application/json; charset=utf-8", cache="no-store", extra=None):
        if isinstance(corps, (dict, list)):
            corps = json.dumps(corps, ensure_ascii=False).encode()
        elif isinstance(corps, str):
            corps = corps.encode()
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(corps)))
        self.send_header("Cache-Control", cache)
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("Referrer-Policy", "same-origin")
        self.send_header("Content-Security-Policy", "default-src 'self'; img-src 'self' data:; media-src 'self' blob:; style-src 'self' 'unsafe-inline'; "
                         "script-src 'self'; connect-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'")
        for k, v in (extra or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(corps)

    def identite(self):
        """Nom et rôle, crus seulement si Traefik a ajouté le jeton ; sinon l'Invité (porte ouverte par le script, cookie posé
        par /invite) ou anonyme (rien à demander ni à piloter)."""
        passe = bool(TOKEN) and secrets.compare_digest(self.headers.get("X-Appareils-Token", ""), TOKEN)
        if not passe:
            if invite_ouvert() and RE_COOKIE_INVITE.search(self.headers.get("Cookie", "")):
                return {"nom": "", "admin": False, "authentifie": False, "invite": True}
            return {"nom": "", "admin": False, "authentifie": False}
        groupes = self.headers.get("X-authentik-groups", "").split("|")
        return {"nom": self.headers.get("X-authentik-username", "").strip(),
                "affiche": self.headers.get("X-authentik-name", "").strip(),
                "admin": CFG.get("groupe_admin", "authentik Admins") in groupes, "authentifie": True}

    # -- GET --
    def do_GET(self):
        chemin, _, qs = self.path.partition("?")
        q = urllib.parse.parse_qs(qs)
        if chemin == "/sante":
            return self.envoyer(200, b"ok", "text/plain")
        if chemin == "/favicon.svg":   # icône d'onglet : celle de l'accueil classique (logo fixe), copiée dans /marque
            try:
                with open(os.path.join(MARQUE, "logo.svg"), "rb") as f:
                    return self.envoyer(200, f.read(), "image/svg+xml", "no-cache")
            except OSError:
                pass   # Pont lancé sans le script : icône par défaut, plus bas
        if chemin in STATIQUES:
            nom = STATIQUES[chemin]
            try:
                with open(os.path.join(WEB, nom), "rb") as f:
                    return self.envoyer(200, f.read(), TYPES.get(os.path.splitext(nom)[1], "application/octet-stream"), "no-cache")
            except OSError:
                return self.envoyer(404, b"", "text/plain")
        if chemin.startswith("/img/"):
            return self.route_image(chemin)
        if chemin.startswith("/avatars/") and RE_AVATAR.match(chemin[9:]):   # galerie des avatars (posée par le script)
            try:
                with open(os.path.join(WEB, "avatars", chemin[9:]), "rb") as f:
                    return self.envoyer(200, f.read(), TYPES.get(os.path.splitext(chemin)[1], "application/octet-stream"), "public, max-age=86400")
            except OSError:
                return self.envoyer(404, b"", "text/plain")
        if chemin.startswith("/marque/"):
            nom = chemin[8:]
            if RE_MARQUE.match(nom):
                try:
                    with open(os.path.join(MARQUE, nom), "rb") as f:
                        return self.envoyer(200, f.read(), TYPES.get(os.path.splitext(nom)[1], "application/octet-stream"), "public, max-age=86400")
                except OSError:
                    pass
            return self.envoyer(404, b"", "text/plain")
        if chemin.startswith("/lecture/"):
            return self.relayer(chemin, qs)
        if chemin in ("/invite", "/invite/", "/invite/sortir"):
            return self.porte_invite(chemin.endswith("sortir"))
        if chemin.startswith("/musique/"):
            return self.musique(chemin[9:], q)
        if chemin.startswith("/livre/"):
            return self.fichier_livre(chemin)
        if not chemin.startswith("/api/"):
            return self.envoyer(404, b"", "text/plain")
        moi = self.identite()
        if moi.get("invite") and chemin not in API_INVITE:
            return self.envoyer(403, {"erreur": "invite"})
        if TOKEN and not moi["authentifie"] and not moi.get("invite") and chemin != "/api/me":   # demande qui n'est pas passée par Traefik
            return self.envoyer(401, {"erreur": "connexion-requise"})
        if chemin == "/api/me":
            return self.envoyer(200, self.moi(moi))
        if chemin == "/api/avatar":
            uid = svc("jellyfin") and moi.get("nom") and isole(lambda: jf_utilisateur(moi["nom"]))
            if not isinstance(uid, str):
                return self.envoyer(404, b"", "text/plain")
            try:
                _, ent, img = http("GET", f'{svc("jellyfin")["url"]}/Users/{uid}/Images/Primary?maxWidth=160&quality=90', jf_entete(uid), brut=True, limite=2_000_000)
            except Upstream:
                return self.envoyer(404, b"", "text/plain")
            return self.envoyer(200, img, ent.get("Content-Type", "image/jpeg"), "private, max-age=86400")
        if chemin == "/api/home":
            return self.envoyer(200, {
                "jellyfin": isole(lambda: accueil_jellyfin(moi)) if svc("jellyfin") else None,
                "musique": isole(lambda: en_cache("albums", 60, albums_recents)) if svc("navidrome") else None,
                "demandes": isole(lambda: mes_demandes(moi)) if svc("seerr") and moi["authentifie"] else None,
                "calendrier": isole(lambda: en_cache("cal", 300, calendrier)) if any(svc(n) for n in ("radarr", "sonarr", "lidarr")) and not moi.get("invite") else None,
                "telechargements": isole(lambda: self.resume_tel()) if svc("torrent") and not moi.get("invite") else None})
        if chemin in ("/api/films", "/api/series", "/api/albums"):
            tri = (q.get("tri") or ["recent"])[0]
            brut = (q.get("debut") or ["0"])[0]
            debut = min(100000, int(brut)) if brut.isdigit() else 0
            if chemin == "/api/albums":
                if not svc("navidrome"):
                    return self.envoyer(200, {"erreur": "non installé"})
                return self.envoyer(200, isole(lambda: {"elements": en_cache(f"alb-{tri}-{debut}", 0 if tri == "hasard" else 60,
                                                                             lambda: albums_recents(tri, debut, 60))}))
            if not svc("jellyfin"):
                return self.envoyer(200, {"erreur": "non installé"})
            return self.envoyer(200, isole(lambda: bibliotheque(moi, chemin[5:], tri, debut)))
        if chemin == "/api/lecture":
            item = (q.get("id") or [""])[0]
            if not RE_ID.match(item) or not svc("jellyfin"):
                return self.envoyer(400, {"erreur": "identifiant invalide"})
            try:
                son, reprise = (q.get("son") or [""])[0], (q.get("position") or [""])[0]
                return self.envoyer(200, lecture(moi, item, audio=int(son) if re.fullmatch(r"\d{1,3}", son) else None,
                                                 reprise=float(reprise) if re.fullmatch(r"\d{1,6}", reprise) else None))
            except PermissionError as e:
                return self.envoyer(403, {"erreur": str(e)})
            except ValueError as e:
                return self.envoyer(400, {"erreur": str(e)})
            except Upstream as e:
                return self.envoyer(502, {"erreur": str(e)})
        if chemin in ("/api/livres", "/api/artistes"):
            tri = (q.get("tri") or ["recent"])[0]
            brut = (q.get("debut") or ["0"])[0]
            debut = min(100000, int(brut)) if brut.isdigit() else 0
            if chemin == "/api/livres":
                return self.envoyer(200, isole(lambda: livres(tri, debut)) if svc("calibreweb") else {"erreur": "non installé"})
            return self.envoyer(200, isole(lambda: artistes(tri, debut)) if svc("navidrome") else {"erreur": "non installé"})
        if chemin == "/api/artiste":
            ident = (q.get("id") or [""])[0]
            if not RE_MUSIQUE.match(ident) or not svc("navidrome"):
                return self.envoyer(400, {"erreur": "identifiant invalide"})
            return self.envoyer(200, isole(lambda: albums_artiste(ident)))
        if chemin == "/api/album":
            ident = (q.get("id") or [""])[0]
            if not RE_MUSIQUE.match(ident) or not svc("navidrome"):
                return self.envoyer(400, {"erreur": "identifiant invalide"})
            return self.envoyer(200, isole(lambda: album(ident)))
        if chemin == "/api/livre":
            ident = (q.get("id") or [""])[0]
            if not ident.isdigit() or len(ident) > 9 or not svc("calibreweb"):
                return self.envoyer(400, {"erreur": "identifiant invalide"})
            return self.envoyer(200, isole(lambda: livre(ident)))
        if chemin == "/api/liseuse":
            if not moi["authentifie"] or not moi["nom"]:
                return self.envoyer(401, {"erreur": "connexion-requise"})
            return self.envoyer(200, liseuse(moi["nom"]))
        if chemin == "/api/discover":
            requete = (q.get("q") or [""])[0].strip()[:120]
            brut = (q.get("page") or ["1"])[0]
            page = max(1, min(20, int(brut))) if brut.isdigit() else 1
            return self.envoyer(200, isole(lambda: en_cache(f"dec-{requete}-{page}", 30, lambda: decouvrir(requete, page))))
        if chemin == "/api/downloads":
            return self.envoyer(200, isole(telechargements) if svc("torrent") else {"erreur": "non installé"})
        if chemin == "/api/calendar":
            return self.envoyer(200, isole(lambda: en_cache("cal", 300, calendrier)))
        if chemin == "/api/requests":
            return self.envoyer(200, isole(lambda: mes_demandes(moi)))
        if chemin == "/api/health":
            return self.envoyer(200, sante(moi.get("admin")))
        if chemin == "/api/systeme":
            return self.envoyer(200, systeme())
        if chemin == "/api/catalog":
            return self.envoyer(200, catalogue())
        return self.envoyer(404, {"erreur": "inconnu"})

    def resume_tel(self):
        t = en_cache("tel", 5, telechargements)
        actifs = [e for e in t["elements"] if e["etat"] in ("telechargement", "bloque", "attente", "verif")]
        return {"client": t["client"], "bas": t["bas"], "haut": t["haut"], "actifs": len(actifs), "elements": actifs[:5]}

    def moi(self, moi):
        if moi.get("invite"):     # l'Invité : regarder, écouter, lire ; ni réglages, ni coulisses, et des applis seulement
        # Invidious (ouvert à la maison, sans compte) : Jellyfin, Navidrome, Calibre-Web… demanderaient un compte qu'il n'a pas
            return {"nom": "", "affiche": "", "admin": False, "authentifie": False, "invite": True, "mode": "unifie",
                    "langue": "", "classique": "", "reglages": "",  # langue vide : l'ami de passage garde celle de son navigateur
                    "navire": CFG.get("navire", "ArrMada"),
                    "liens": {}, "applis": [a for a in applis() if a["id"] == "invidious"], "logo": logo(), "meteo": meteo(), "soutien": "",
                    "services": sorted(n for n in (CFG.get("services") or {}) if n in ("jellyfin", "navidrome", "calibreweb") and not masque(n)),
                    "torrent": "", "manuels": {}, "admin_liens": []}
        liens = {n: s.get("public", "") for n, s in (CFG.get("services") or {}).items() if s.get("public") and not masque(n)}
        return {"nom": moi["nom"], "affiche": moi.get("affiche") or moi["nom"], "admin": moi["admin"], "authentifie": moi["authentifie"],
                "invite": False, "invite_ouvert": invite_ouvert(), "avatar": isole(lambda: jf_avatar_tag(moi["nom"])) if svc("jellyfin") and moi["nom"] else "",
                "mode": CFG.get("mode", "unifie"), "langue": CFG.get("langue", "fr"), "classique": CFG.get("url_classique", ""),
                "reglages": CFG.get("url_reglages", ""), "compte": CFG.get("url_compte", "") if moi["authentifie"] else "", "navire": CFG.get("navire", "ArrMada"), "liens": liens,
                "applis": applis(), "logo": logo(), "meteo": meteo(), "soutien": CFG.get("soutien", ""),
                "services": sorted(n for n in (CFG.get("services") or {}) if not masque(n)),
                "torrent": (svc("torrent") or {}).get("kind", ""), "manuels": manuels(moi["admin"]),
                "alertes": bool((CFG.get("ntfy") or {}).get("sujet")),   # « Signaler » : message au capitaine possible
                "admin_liens": admin_liens() if moi["admin"] else []}

    def porte_invite(self, sortir):
        """/invite : entrée de l'Invité (bouton de la page de connexion) ; /invite/sortir : retour à la connexion normale."""
        if sortir or not invite_ouvert():
            return self.envoyer(303, b"", "text/plain", extra={"Location": "/", "Set-Cookie": "arrmada_invite=; Max-Age=0; Path=/; HttpOnly; SameSite=Lax"})
        return self.envoyer(303, b"", "text/plain", extra={"Location": "/#/accueil",
                                                          "Set-Cookie": "arrmada_invite=1; Max-Age=2592000; Path=/; HttpOnly; SameSite=Lax"})

    def peut_lire(self):
        moi = self.identite()
        return moi["authentifie"] or moi.get("invite")

    def musique(self, ident, q):
        """Une piste, relayée depuis Navidrome : fichier d'origine (le navigateur sait le lire) ou MP3 converti."""
        if not RE_MUSIQUE.match(ident) or not svc("navidrome"):
            return self.envoyer(404, b"", "text/plain")
        if not self.peut_lire():
            return self.envoyer(403, b"", "text/plain")
        conv = (q.get("format") or ["raw"])[0] == "mp3"
        p = urllib.parse.urlencode({"id": ident, "format": "mp3" if conv else "raw", **({"maxBitRate": "192"} if conv else {})})
        url = f'{svc("navidrome")["url"]}/rest/stream?{p}&{nd_params()}'
        entetes = {"User-Agent": UA}
        if self.headers.get("Range") and not conv:
            entetes["Range"] = self.headers["Range"]
        try:
            r = _SANS_PROXY.open(urllib.request.Request(url, headers=entetes), timeout=60)
        except urllib.error.HTTPError as e:
            return self.envoyer(e.code if e.code in (404, 416) else 502, b"", "text/plain")
        except (urllib.error.URLError, socket.timeout, TimeoutError, OSError):
            return self.envoyer(502, b"", "text/plain")
        with r:
            ctype = r.headers.get("Content-Type", "")
            if not ctype.startswith("audio/") and ctype not in ("application/ogg", "application/octet-stream"):
                return self.envoyer(502, b"", "text/plain")     # Navidrome a répondu une erreur (en JSON) au lieu du son
            self.transmettre(r, ("Content-Type", "Content-Length", "Content-Range", "Accept-Ranges"))

    def fichier_livre(self, chemin):
        """/livre/<id>/<FORMAT> : le fichier du livre, lu dans la bibliothèque Calibre (lecture seule)."""
        parts = chemin.split("/")       # ['', 'livre', id, FORMAT]
        if len(parts) != 4 or not parts[2].isdigit() or len(parts[2]) > 9 or parts[3].upper() not in FORMATS_LIVRE or not svc("calibreweb"):
            return self.envoyer(404, b"", "text/plain")
        if not self.peut_lire():
            return self.envoyer(403, b"", "text/plain")
        fmt = parts[3].upper()
        try:
            f, nom = fichier_livre(parts[2], fmt)
        except (OSError, sqlite3.Error, Upstream):
            f, nom = None, ""
        if not f:
            return self.envoyer(404, b"", "text/plain")
        dispo = "inline" if fmt in ("PDF", "TXT") else "attachment"
        ascii_ = re.sub(r'[^A-Za-z0-9._ -]', "_", nom) or f"livre.{fmt.lower()}"
        self.attendre_lecteur()
        try:
            with open(f, "rb") as fh:
                taille = os.fstat(fh.fileno()).st_size
                self.send_response(200)
                self.send_header("Content-Type", FORMATS_LIVRE[fmt])
                self.send_header("Content-Length", str(taille))
                self.send_header("Content-Disposition", f'{dispo}; filename="{ascii_}"; filename*=UTF-8\'\'{urllib.parse.quote(nom)}')
                self.send_header("Cache-Control", "private, max-age=3600")
                self.send_header("X-Content-Type-Options", "nosniff")
                self.end_headers()
                while True:
                    bloc = fh.read(262144)
                    if not bloc:
                        break
                    self.wfile.write(bloc)
        except (BrokenPipeError, ConnectionResetError, socket.timeout, TimeoutError):
            pass
        except OSError:
            return self.envoyer(404, b"", "text/plain")

    def transmettre(self, r, entetes):
        """Recopie une réponse en flux (son, vidéo) : la personne peut fermer ou sauter plus loin à tout moment."""
        self.attendre_lecteur()
        try:
            self.send_response(r.status)
            for k in entetes:
                if r.headers.get(k):
                    self.send_header(k, r.headers[k])
            self.send_header("Cache-Control", "no-store")
            self.send_header("X-Content-Type-Options", "nosniff")
            self.end_headers()
            while True:
                bloc = r.read(262144)
                if not bloc:
                    break
                self.wfile.write(bloc)
        except (BrokenPipeError, ConnectionResetError, socket.timeout, TimeoutError):
            pass

    def relayer(self, chemin, qs):
        """Flux vidéo et sous-titres de Jellyfin, relayés pour une personne connectée qui a le droit de voir ce titre."""
        parts = chemin.split("/", 3)          # ['', 'lecture', id, reste]
        if len(parts) != 4 or not RE_ID.match(parts[2]) or not RE_REL.match(parts[3]) or not svc("jellyfin"):
            return self.envoyer(404, b"", "text/plain")
        item, reste = parts[2], parts[3]
        moi = self.identite()
        uid = jf_uid(moi) if moi["authentifie"] or moi.get("invite") else None
        if not uid:
            return self.envoyer(403, b"", "text/plain")
        try:
            jf_acces(uid, item)
        except Upstream:
            return self.envoyer(404, b"", "text/plain")
        q = [(k, v) for k, v in urllib.parse.parse_qsl(qs, keep_blank_values=True) if k.lower() not in CLES_INTERDITES]
        url = f'{svc("jellyfin")["url"]}/Videos/{item}/{reste}' + ("?" + urllib.parse.urlencode(q) if q else "")
        entetes = {"User-Agent": UA, **jf_entete(uid)}
        if self.headers.get("Range"):
            entetes["Range"] = self.headers["Range"]
        try:
            r = _SANS_PROXY.open(urllib.request.Request(url, headers=entetes), timeout=90)
        except urllib.error.HTTPError as e:
            return self.envoyer(e.code if e.code in (400, 404, 416) else 502, b"", "text/plain")
        except (urllib.error.URLError, socket.timeout, TimeoutError, OSError):
            return self.envoyer(502, b"", "text/plain")
        with r:
            ctype = r.headers.get("Content-Type", "application/octet-stream")
            if reste.lower().endswith(".m3u8") or "mpegurl" in ctype.lower():
                liste = r.read(4_000_000).decode("utf-8", "replace")
                liste = re.sub(r"(?i)([?&])(api_key|apikey)=[^&\s\"#]*&?", r"\1", liste).replace("?\n", "\n").replace("&\n", "\n")
                return self.envoyer(200, liste, "application/vnd.apple.mpegurl")
            self.attendre_lecteur()
            try:
                self.send_response(r.status)
                for k in ("Content-Type", "Content-Length", "Content-Range", "Accept-Ranges"):
                    if r.headers.get(k):
                        self.send_header(k, r.headers[k])
                self.send_header("Cache-Control", "no-store")
                self.send_header("X-Content-Type-Options", "nosniff")
                self.end_headers()
                while True:
                    bloc = r.read(262144)
                    if not bloc:
                        break
                    self.wfile.write(bloc)
            except (BrokenPipeError, ConnectionResetError, socket.timeout, TimeoutError):
                pass        # la personne a fermé le lecteur ou sauté plus loin

    def route_image(self, chemin):
        if TOKEN and not self.peut_lire():
            return self.envoyer(403, b"", "text/plain")
        parts = chemin.split("/")      # ['', 'img', type, ...]
        try:
            if len(parts) == 4 and parts[2] == "jellyfin" and RE_ID.match(parts[3]):
                s = svc("jellyfin")
                st, h, corps = image(("jf", parts[3]), lambda: http(
                    "GET", f'{s["url"]}/Items/{parts[3]}/Images/Primary?maxWidth=400&quality=85',
                    {"Authorization": f'MediaBrowser Token="{s.get("key", "")}"', "Accept": "image/*"}, brut=True, limite=3_000_000))
            elif len(parts) == 4 and parts[2] == "jellyfin-fond" and RE_ID.match(parts[3]):
                s = svc("jellyfin")
                st, h, corps = image(("jff", parts[3]), lambda: http(
                    "GET", f'{s["url"]}/Items/{parts[3]}/Images/Backdrop?maxWidth=1280&quality=80',
                    {"Authorization": f'MediaBrowser Token="{s.get("key", "")}"', "Accept": "image/*"}, brut=True, limite=4_000_000))
            elif len(parts) >= 5 and parts[2] == "tmdb" and parts[3] in ("w185", "w342", "w500") and RE_TMDB.match("/" + "/".join(parts[4:])):
                fichier = "/".join(parts[4:])
                st, h, corps = image(("tm", parts[3], fichier), lambda: http(
                    "GET", f"https://image.tmdb.org/t/p/{parts[3]}/{fichier}", {"Accept": "image/*"},
                    opener=urllib.request.build_opener(), brut=True, limite=3_000_000))
            elif len(parts) == 4 and parts[2] == "livre" and parts[3].isdigit() and len(parts[3]) < 10 and svc("calibreweb"):
                try:
                    corps = couverture(parts[3])
                except (OSError, sqlite3.Error):
                    corps = None
                if not corps:
                    return self.envoyer(404, b"", "text/plain")
                return self.envoyer(200, corps, "image/jpeg", "private, max-age=86400")
            elif len(parts) == 4 and parts[2] == "musique" and RE_MUSIQUE.match(parts[3]) and svc("navidrome"):
                s = svc("navidrome")
                st, h, corps = image(("nd", parts[3]), lambda: http(
                    "GET", f'{s["url"]}/rest/getCoverArt?id={urllib.parse.quote(parts[3])}&size=300&{nd_params()}',
                    {"Accept": "image/*"}, brut=True, limite=3_000_000))
            else:
                return self.envoyer(404, b"", "text/plain")
        except Upstream:
            return self.envoyer(404, b"", "text/plain")
        ctype = h.get("Content-Type", "image/jpeg")
        if not ctype.startswith("image/"):
            return self.envoyer(404, b"", "text/plain")
        return self.envoyer(200, corps, ctype, "private, max-age=86400")

    # -- POST --
    def do_POST(self):
        moi = self.identite()
        origine = self.headers.get("Origin", "")
        if self.headers.get("X-Pont") != "1" or (origine and urllib.parse.urlsplit(origine).netloc != self.headers.get("Host", "")):
            return self.envoyer(403, {"erreur": "requête refusée"})
        if moi.get("invite"):
            if self.path not in ("/api/lecture/progres", "/api/lecture/fin"):   # l'Invité ne fait rien d'autre que lire
                return self.envoyer(403, {"erreur": "invite"})
        elif not moi["authentifie"] or not moi["nom"]:
            return self.envoyer(401, {"erreur": "connexion-requise"})
        try:
            n = max(0, int(self.headers.get("Content-Length", "0")))
            corps = json.loads(self.rfile.read(min(n, 1_000_000 if self.path == "/api/avatar" else 20000)) or b"{}")
        except ValueError:
            return self.envoyer(400, {"erreur": "corps invalide"})
        if not isinstance(corps, dict):
            return self.envoyer(400, {"erreur": "corps invalide"})
        try:
            if self.path == "/api/lecture/progres":
                return self.envoyer(200, lecture_progres(moi, corps))
            if self.path == "/api/lecture/fin":
                return self.envoyer(200, lecture_fin(moi, corps))
            if self.path == "/api/liseuse":
                return self.envoyer(200, demande_liseuse(moi, corps))
            if self.path == "/api/avatar":
                if not svc("jellyfin"):
                    return self.envoyer(404, {"erreur": "non installé"})
                try:
                    return self.envoyer(200, avatar_poser(moi, corps))
                except ValueError as e:
                    return self.envoyer(400, {"erreur": str(e)})
                except LookupError as e:
                    return self.envoyer(404, {"erreur": str(e)})
            if self.path == "/api/request":
                return self.envoyer(200, demander(moi, corps))
            if self.path in ("/api/signaler/candidats", "/api/signaler/corriger", "/api/signaler/fichier", "/api/signaler/note"):
                if not svc("jellyfin"):
                    return self.envoyer(404, {"erreur": "non installé"})
                fn = {"candidats": signal_candidats, "corriger": signal_corriger, "fichier": signal_fichier, "note": signal_note}[self.path.rsplit("/", 1)[1]]
                try:
                    return self.envoyer(200, fn(moi, corps))
                except LookupError as e:
                    return self.envoyer(404, {"erreur": str(e)})
            if self.path in ("/api/downloads/pause", "/api/downloads/reprise", "/api/downloads/supprimer"):
                if not moi["admin"]:
                    return self.envoyer(403, {"erreur": "réservé-aux-administrateurs"})
                ident = str(corps.get("id", ""))
                if not re.fullmatch(r"[0-9A-Za-z]{8,64}", ident):
                    return self.envoyer(400, {"erreur": "identifiant invalide"})
                client().agir(self.path.rsplit("/", 1)[1], ident, bool(corps.get("fichiers")))
                _cache.pop("tel", None)
                return self.envoyer(200, {"ok": True})
        except PermissionError as e:
            return self.envoyer(409, {"erreur": str(e)})
        except ValueError as e:
            return self.envoyer(400, {"erreur": str(e)})
        except Upstream as e:
            return self.envoyer(502, {"erreur": str(e)})
        return self.envoyer(404, {"erreur": "inconnu"})


def main():
    srv = ThreadingHTTPServer(("0.0.0.0", PORT), H)
    srv.daemon_threads = True
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    sys.exit(main())

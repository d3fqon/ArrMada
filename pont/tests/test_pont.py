# Tests du Pont : de FAUX Jellyfin, Seerr, Radarr, Navidrome, qBittorrent, Transmission et Deluge (serveurs locaux minimaux)
# vérifient que chaque adaptateur parle bien l'API de l'appli et que les règles de sécurité tiennent.
#   python3 -I -m unittest discover -s pont/tests -v
import json
import os
import sys
import tempfile
import threading
import unittest
import urllib.error
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
os.environ["APPAREILS_TOKEN"] = "jeton-de-test"

APP = None            # module app, chargé une fois les faux serveurs lancés
HASH = "a" * 40
JF_USER = "b" * 32
FILM = "a1" * 16                   # titre que seule Alice peut voir
FILM_TIRETS = "a1a1a1a1-a1a1-a1a1-a1a1-a1a1a1a1a1a1"   # Jellyfin écrit souvent les id avec des tirets
ENREG = []            # appels reçus par les faux serveurs : (service, méthode, chemin, en-têtes utiles, corps)


def faux(handler_fn):
    class Hd(BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def rep(self, obj, code=200, ctype="application/json", extra=None):
            corps = obj if isinstance(obj, bytes) else json.dumps(obj).encode()
            self.send_response(code)
            self.send_header("Content-Type", ctype)
            self.send_header("Content-Length", str(len(corps)))
            for k, v in (extra or {}).items():
                self.send_header(k, v)
            self.end_headers()
            self.wfile.write(corps)

        def corps(self):
            n = int(self.headers.get("Content-Length", "0"))
            return self.rfile.read(n).decode() if n else ""

        def do_GET(self):
            handler_fn(self, "GET", self.path, "")

        def do_POST(self):
            handler_fn(self, "POST", self.path, self.corps())

        def do_DELETE(self):
            handler_fn(self, "DELETE", self.path, "")
    srv = ThreadingHTTPServer(("127.0.0.1", 0), Hd)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv, f"http://127.0.0.1:{srv.server_address[1]}"


def f_jellyfin(h, m, p, b):
    ENREG.append(("jf", m, p, h.headers.get("Authorization"), b))
    if p == "/health":
        return h.rep(b"Healthy", ctype="text/plain")
    if p == "/Users":
        return h.rep([{"Id": JF_USER, "Name": "Alice", "Policy": {"IsDisabled": False}},
                      {"Id": "c" * 32, "Name": "Enfant", "Policy": {"IsDisabled": False}}])
    if p.startswith(f"/Users/{JF_USER}/Items/Resume"):
        return h.rep({"Items": [{"Id": "d" * 32, "Name": "Pilote", "Type": "Episode", "SeriesName": "Bref", "SeriesId": "e" * 32,
                                 "ParentIndexNumber": 1, "IndexNumber": 2, "UserData": {"PlayedPercentage": 42.5}}]})
    if p.startswith(f"/Users/{JF_USER}/Items/Latest"):
        return h.rep([{"Id": "f" * 32, "Name": "Le Voyage", "Type": "Movie", "ProductionYear": 2001}])
    if p.startswith(f"/Users/{JF_USER}/Items?"):
        return h.rep({"TotalRecordCount": 61, "Items": [{"Id": "1" * 32, "Name": "Metropolis", "Type": "Movie", "ProductionYear": 1927,
                                                         "BackdropImageTags": ["x"], "Overview": "Un film.", "UserData": {"Played": True}}]})
    if p.startswith("/Items/") and "/Images/Primary" in p:
        return h.rep(b"\xff\xd8\xff-jpeg", ctype="image/jpeg")
    # Signaler un problème
    if p.startswith(f"/Users/{JF_USER}/Items/{SIG}"):
        return h.rep({"Id": SIG, "Name": "Blanche-Neige", "Type": "Movie", "ProductionYear": 2025, "ProviderIds": {"Tmdb": "1937"},
                      "Path": "/data/media/films/Blanche-Neige (1937)/Blanche-Neige.1937.1080p.mkv"})
    if p == "/sujet-test":   # ntfy
        return h.rep({"id": "x"})
    if p == "/Items/RemoteSearch/Movie":
        return h.rep([{"Name": "Blanche-Neige et les Sept Nains", "ProductionYear": 1937, "ProviderIds": {"Tmdb": "1937"},
                       "ImageUrl": "https://image.tmdb.org/t/p/original/abcdef123.jpg", "SearchProviderName": "TheMovieDb"},
                      {"Name": "Blanche-Neige", "ProductionYear": 2025, "ProviderIds": {"Tmdb": "447273"}, "Overview": "Le remake.",
                       "ImageUrl": "https://ailleurs.example/x.jpg", "SearchProviderName": "TheMovieDb"},
                      {"Name": "Sans identifiant"}])
    if p.startswith(f"/Items/RemoteSearch/Apply/{SIG}"):
        return h.rep(b"", 204, ctype="text/plain")
    # lecture intégrée
    if p.startswith(f"/Users/{JF_USER}/Items/{FILM}"):
        return h.rep({"Id": FILM_TIRETS, "Name": "Metropolis", "Type": "Movie", "RunTimeTicks": 9_000 * 10**7,
                      "UserData": {"PlaybackPositionTicks": 1_200 * 10**7}})
    if p.startswith(f"/Users/{JF_USER}/Items/{'0' * 32}"):   # Jellyfin répond « dossier racine » à l'id nul
        return h.rep({"Id": "e9" * 16, "Name": "Media Folders", "Type": "UserRootFolder"})
    if p.startswith(f"/Items/{FILM}/PlaybackInfo") and m == "POST":
        return h.rep({"PlaySessionId": "sess1234abcd", "MediaSources": [{
            "Id": FILM, "SupportsDirectPlay": False, "SupportsDirectStream": False, "SupportsTranscoding": True,
            "TranscodingUrl": f"/videos/{FILM_TIRETS}/master.m3u8?DeviceId=x&MediaSourceId={FILM}&ApiKey=CLE-JF&PlaySessionId=sess1234abcd",
            "DefaultAudioStreamIndex": 1,
            "MediaStreams": [{"Type": "Audio", "Index": 1, "Language": "fra", "DisplayTitle": "French"}, {"Type": "Audio", "Index": 3, "Language": "eng", "DisplayTitle": "English"},
                             {"Type": "Subtitle", "Index": 2, "Language": "fre", "DisplayTitle": "Français", "DeliveryMethod": "External",
                              "DeliveryUrl": f"/Videos/{FILM_TIRETS}/{FILM}/Subtitles/2/0/Stream.vtt?api_key=CLE-JF"}]}]})
    if p.startswith(f"/Videos/{FILM}/master.m3u8"):
        return h.rep(b"#EXTM3U\nmain.m3u8?DeviceId=x&api_key=CLE-JF&PlaySessionId=s\n", ctype="application/vnd.apple.mpegurl")
    if p.startswith(f"/Videos/{FILM}/hls1/main/0.ts"):
        return h.rep(b"TS" * 100, 206, "video/mp2t", {"Content-Range": "bytes 0-199/400", "Accept-Ranges": "bytes"})
    if p.startswith(f"/UserItems/{FILM}/UserData") and m == "POST":
        return h.rep({})
    h.rep({}, 404)


def f_seerr(h, m, p, b):
    ENREG.append(("sr", m, p, h.headers.get("X-Api-User"), b))
    if p.startswith("/api/v1/status"):
        return h.rep({"version": "x"})
    if p.startswith("/api/v1/discover/trending") or p.startswith("/api/v1/search"):
        return h.rep({"totalPages": 3, "results": [
            {"id": 603, "mediaType": "movie", "title": "Matrix", "releaseDate": "1999-03-31", "voteAverage": 8.2, "posterPath": "/abcde.jpg",
             "mediaInfo": {"status": 5, "mediaUrl": "http://jf/web/#/details?id=1"}},
            {"id": 1399, "mediaType": "tv", "name": "GoT", "firstAirDate": "2011-04-17", "posterPath": "/fghij.jpg", "mediaInfo": {"status": 3}},
            {"id": 9, "mediaType": "person", "name": "Quelqu'un"}]})
    if p.startswith("/api/v1/user"):
        return h.rep({"results": [{"id": 7, "username": "alice", "jellyfinUsername": "Alice"}, {"id": 1, "username": "admin"}]})
    if p == "/api/v1/request" and m == "POST":
        return h.rep({"id": 55})
    if p.startswith("/api/v1/request"):
        return h.rep({"results": [
            {"id": 1, "status": 2, "createdAt": "2026-12-01T10:00:00Z", "requestedBy": {"id": 7, "displayName": "Alice"},
             "media": {"mediaType": "movie", "tmdbId": 603, "status": 3}},
            {"id": 2, "status": 1, "createdAt": "2026-12-02T10:00:00Z", "requestedBy": {"id": 99, "displayName": "Autre"},
             "media": {"mediaType": "movie", "tmdbId": 11, "status": 1}}]})
    if p.startswith("/api/v1/movie/") or p.startswith("/api/v1/tv/"):
        return h.rep({"title": "Matrix", "posterPath": "/abcde.jpg"})
    h.rep({}, 404)


def f_radarr(h, m, p, b):
    ENREG.append(("radarr", m, p, h.headers.get("X-Api-Key"), b))
    if p == "/ping":
        return h.rep({"status": "OK"})
    if p.startswith("/api/v3/queue"):
        return h.rep({"records": [{"downloadId": HASH.upper(), "movie": {"title": "Le Voyage"}, "trackedDownloadState": "downloading",
                                   "trackedDownloadStatus": "ok"}]})
    if p == "/api/v3/movie":
        return h.rep([{"id": 3, "title": "Autre", "movieFile": {"id": 30, "path": "/movies/Autre (2000)/Autre.mkv"}},
                      {"id": 7, "title": "Blanche-Neige", "movieFile": {"id": 70, "path": "/movies/Blanche-Neige (1937)/Blanche-Neige.1937.1080p.mkv"}}])
    if p.startswith("/api/v3/history/movie?movieId=7"):
        return h.rep([{"id": 501, "date": "2026-12-01T10:00:00Z"}, {"id": 502, "date": "2026-12-20T10:00:00Z"}])
    if p.startswith("/api/v3/history/failed/") or p.startswith("/api/v3/moviefile/") or p == "/api/v3/command":
        return h.rep({})
    if p.startswith("/api/v3/calendar"):
        import datetime as d
        demain = (d.date.today() + d.timedelta(days=1)).isoformat()
        return h.rep([{"title": "Sortie", "digitalRelease": demain + "T00:00:00Z", "hasFile": False}])
    h.rep({}, 404)


def f_navidrome(h, m, p, b):
    if p.startswith("/rest/ping.view"):
        return h.rep({"subsonic-response": {"status": "ok"}})
    if p.startswith("/rest/getAlbumList2"):
        q = urllib.parse.parse_qs(urllib.parse.urlsplit(p).query)
        ENREG.append(("nd", "GET", p, q.get("u", [""])[0], q.get("t", [""])[0] + "/" + q.get("s", [""])[0]))
        return h.rep({"subsonic-response": {"status": "ok", "albumList2": {"album": [
            {"id": "al-1", "name": "Powerslave", "artist": "Iron Maiden", "year": 1984, "coverArt": "al-1"}]}}})
    if p.startswith("/rest/getArtists"):
        return h.rep({"subsonic-response": {"status": "ok", "artists": {"index": [
            {"name": "I", "artist": [{"id": "ar-1", "name": "Iron Maiden", "albumCount": 2, "coverArt": "ar-1"}]},
            {"name": "A", "artist": [{"id": "ar-2", "name": "ABBA", "albumCount": 5}]}]}}})
    if p.startswith("/rest/getArtist"):
        return h.rep({"subsonic-response": {"status": "ok", "artist": {"id": "ar-1", "name": "Iron Maiden", "album": [
            {"id": "al-1", "name": "Powerslave", "artist": "Iron Maiden", "year": 1984, "coverArt": "al-1"},
            {"id": "al-2", "name": "Fear of the Dark", "artist": "Iron Maiden", "year": 1992}]}}})
    if p.startswith("/rest/getCoverArt"):
        return h.rep(b"\x89PNG-fake", ctype="image/png")
    h.rep({}, 404)


QB = {"stopped": []}


def f_qbit(h, m, p, b):
    ENREG.append(("qb", m, p, "", b))
    if p == "/api/v2/app/version":
        return h.rep(b"v5.0.0", ctype="text/plain")
    if p == "/api/v2/torrents/info":
        return h.rep([{"hash": HASH, "name": "Le.Voyage.2001", "state": "downloading", "progress": 0.5, "size": 4_000_000_000,
                       "dlspeed": 3_000_000, "upspeed": 100, "eta": 600, "category": "radarr"},
                      {"hash": "9" * 40, "name": "Vieux", "state": "stoppedUP", "progress": 1, "size": 10, "dlspeed": 0, "upspeed": 0,
                       "eta": 8640000, "category": ""}])
    if p == "/api/v2/torrents/stop":
        QB["stopped"].append(b)
        return h.rep(b"", ctype="text/plain")
    if p == "/api/v2/torrents/resume":
        QB["resumed"] = b
        return h.rep(b"", ctype="text/plain")
    h.rep({}, 404)


TR = {"sid": "SESSION-1", "stopped": None}


def f_transmission(h, m, p, b):
    if h.headers.get("X-Transmission-Session-Id") != TR["sid"]:
        return h.rep(b"", 409, "text/plain", {"X-Transmission-Session-Id": TR["sid"]})
    req = json.loads(b or "{}")
    if req.get("method") == "torrent-get":
        return h.rep({"result": "success", "arguments": {"torrents": [
            {"id": 1, "hashString": "1" * 40, "name": "Debian", "status": 4, "percentDone": 0.25, "totalSize": 100, "rateDownload": 0,
             "rateUpload": 0, "eta": -1, "labels": ["linux"], "error": 0}]}})
    if req.get("method") == "torrent-stop":
        TR["stopped"] = req["arguments"]
        return h.rep({"result": "success", "arguments": {}})
    if req.get("method") == "session-get":
        return h.rep({"result": "success", "arguments": {"version": "4.0.6"}})
    h.rep({"result": "erreur"})


DL = {"logged": False}


def f_deluge(h, m, p, b):
    req = json.loads(b or "{}")
    meth = req.get("method")
    if meth == "auth.login":
        DL["logged"] = req["params"] == ["secret"]
        return h.rep({"result": DL["logged"], "error": None, "id": req["id"]}, extra={"Set-Cookie": "_session_id=abc; Path=/"})
    if not DL["logged"] or "_session_id=abc" not in (h.headers.get("Cookie") or ""):
        return h.rep({"result": None, "error": {"message": "Not authenticated", "code": 1}, "id": req["id"]})
    if meth == "web.get_hosts":
        return h.rep({"result": [["hostid", "127.0.0.1", 58846, "localclient"]], "error": None, "id": req["id"]})
    if meth == "web.connected":
        return h.rep({"result": True, "error": None, "id": req["id"]})
    if meth == "web.update_ui":
        return h.rep({"result": {"torrents": {"2" * 40: {"name": "Ubuntu", "state": "Downloading", "progress": 12.5, "total_size": 1000,
                                                         "download_payload_rate": 500, "upload_payload_rate": 0, "eta": 90, "label": "linux"}}},
                      "error": None, "id": req["id"]})
    if meth == "core.pause_torrent":
        DL["paused"] = req["params"]
        return h.rep({"result": None, "error": None, "id": req["id"]})
    h.rep({"result": None, "error": {"message": "?"}, "id": req["id"]})


def requete(base, chemin, methode="GET", corps=None, identite=None, extra=None):
    h = {"Accept": "application/json"}
    if identite:
        h.update({"X-Appareils-Token": "jeton-de-test", "X-authentik-username": identite[0],
                  "X-authentik-groups": "authentik Admins|autre" if identite[1] else "autre"})
    h.update(extra or {})
    data = None
    if corps is not None:
        data, h["Content-Type"] = json.dumps(corps).encode(), "application/json"
    req = urllib.request.Request(base + chemin, data=data, method=methode, headers=h)
    try:
        with urllib.request.build_opener(urllib.request.ProxyHandler({})).open(req, timeout=10) as r:
            c = r.read()
            return r.status, (json.loads(c) if r.headers.get("Content-Type", "").startswith("application/json") else c), dict(r.headers)
    except urllib.error.HTTPError as e:
        c = e.read()
        try:
            c = json.loads(c)
        except ValueError:
            pass
        return e.code, c, dict(e.headers)


SIG = "5" * 32


class Base(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        global APP
        cls.fakes = {n: faux(f) for n, f in (("jf", f_jellyfin), ("sr", f_seerr), ("radarr", f_radarr), ("nd", f_navidrome),
                                              ("qb", f_qbit), ("tr", f_transmission), ("dl", f_deluge))}
        u = {n: v[1] for n, v in cls.fakes.items()}
        cls.cfg = {"mode": "unifie", "langue": "fr", "groupe_admin": "authentik Admins", "url_classique": "http://nav.local/",
                   "url_reglages": "http://reglages.nav.home/", "services": {
                       "jellyfin": {"url": u["jf"], "key": "CLE-JF", "public": "http://jellyfin.nav.home"},
                       "seerr": {"url": u["sr"], "key": "CLE-SR", "public": "http://seerr.nav.home"},
                       "radarr": {"url": u["radarr"], "key": "CLE-RADARR"},
                       "navidrome": {"url": u["nd"], "user": "admin", "pass": "mdp", "public": "http://navidrome.nav.home"},
                       "torrent": {"kind": "qbittorrent", "url": u["qb"]}},
                   "admin": [{"g": "surveillance", "id": "portainer", "nom": "Portainer", "url": "http://portainer.nav.home"}, {"g": "pilotage"}],
                   "manuels": {"equipage": {"fr": {"html": "http://nav.local/assets/doc/ArrMada_Manuel_Equipage.html"}},
                               "capitaine": {"fr": {"html": "http://nav.local/assets/doc/ArrMada_Manuel_Capitaine.html"}}}}
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
            json.dump(cls.cfg, f)
        os.environ["PONT_CONFIG"] = f.name
        os.environ["PONT_PORT"] = "0"
        import importlib
        import app as m
        APP = importlib.reload(m)
        cls.srv = ThreadingHTTPServer(("127.0.0.1", 0), APP.H)
        threading.Thread(target=cls.srv.serve_forever, daemon=True).start()
        cls.base = f"http://127.0.0.1:{cls.srv.server_address[1]}"

    def setUp(self):
        ENREG.clear()
        APP._cache.clear()
        APP._images.clear()

    def avec_client(self, kind, url, **plus):
        APP.CFG["services"]["torrent"] = {"kind": kind, "url": url, **plus}
        APP._client = None
        APP._cache.clear()


ALICE = ("alice", False)
ADMIN = ("admin", True)


class TestIdentite(Base):
    def test_sans_jeton_anonyme(self):
        _, moi, _ = requete(self.base, "/api/me", extra={"X-authentik-username": "alice", "X-authentik-groups": "authentik Admins"})
        self.assertFalse(moi["authentifie"])
        self.assertFalse(moi["admin"])
        self.assertEqual(moi["nom"], "")

    def test_anonyme_ne_lit_rien(self):   # demande arrivée sans passer par Traefik (autre conteneur)
        for ch in ("/api/home", "/api/downloads", "/api/systeme", "/api/health", "/api/catalog", "/api/livres", "/api/discover", "/api/calendar"):
            self.assertEqual(requete(self.base, ch)[0], 401, ch)
        self.assertEqual(requete(self.base, f"/img/jellyfin/{'f' * 32}")[0], 403)

    def test_avec_jeton(self):
        _, moi, _ = requete(self.base, "/api/me", identite=ADMIN)
        self.assertTrue(moi["admin"])
        self.assertEqual(moi["mode"], "unifie")
        self.assertEqual(moi["classique"], "http://nav.local/")
        self.assertNotIn("CLE-JF", json.dumps(moi))    # aucune clé ne sort jamais

    def test_administration_et_manuel_du_capitaine_reserves_a_l_admin(self):
        _, moi, _ = requete(self.base, "/api/me", identite=ALICE)
        self.assertEqual(moi["admin_liens"], [])
        self.assertEqual(sorted(moi["manuels"]), ["equipage"])
        _, moi, _ = requete(self.base, "/api/me", identite=ADMIN)
        self.assertEqual([a["nom"] for a in moi["admin_liens"]], ["Portainer"])   # carte incomplète écartée
        self.assertEqual(sorted(moi["manuels"]), ["capitaine", "equipage"])

    def test_en_tetes_de_securite_et_page(self):
        code, page, h = requete(self.base, "/")
        self.assertIn(code, (200, 404))
        self.assertIn("frame-ancestors 'none'", h["Content-Security-Policy"])


class TestAccueil(Base):
    def test_jellyfin_lie_par_le_nom(self):
        _, r, _ = requete(self.base, "/api/home", identite=ALICE)
        self.assertTrue(r["jellyfin"]["lie"])
        reprise = r["jellyfin"]["reprise"][0]
        self.assertEqual(reprise["sous"], "Bref · S01E02")
        self.assertAlmostEqual(reprise["progres"], 0.425)
        self.assertEqual(reprise["image"], f"/img/jellyfin/{'e' * 32}")      # affiche de la série
        self.assertTrue(r["jellyfin"]["recents"][0]["lien"].startswith("http://jellyfin.nav.home/web/#/details?id="))

    def test_compte_sans_equivalent_jellyfin_ne_voit_rien_de_personnel(self):
        _, r, _ = requete(self.base, "/api/home", identite=("inconnu", False))
        self.assertFalse(r["jellyfin"]["lie"])
        self.assertEqual(r["jellyfin"]["recents"], [])
        self.assertFalse(any("Latest" in e[2] for e in ENREG if e[0] == "jf"))

    def test_une_appli_en_panne_ne_casse_pas_la_page(self):
        s = APP.CFG["services"]["radarr"]["url"]
        APP.CFG["services"]["radarr"]["url"] = "http://127.0.0.1:9"
        try:
            _, r, _ = requete(self.base, "/api/home", identite=ALICE)
        finally:
            APP.CFG["services"]["radarr"]["url"] = s
        self.assertIn("erreur", r["calendrier"])
        self.assertTrue(r["jellyfin"]["lie"])

    def test_musique_signee_subsonic(self):
        _, r, _ = requete(self.base, "/api/home", identite=ALICE)
        self.assertEqual(r["musique"][0]["titre"], "Powerslave")
        self.assertEqual(r["musique"][0]["image"], "/img/musique/al-1")
        u, ts = [e for e in ENREG if e[0] == "nd"][0][3:]
        import hashlib
        t, s = ts.split("/")
        self.assertEqual(u, "admin")
        self.assertEqual(t, hashlib.md5(("mdp" + s).encode()).hexdigest())

    def test_calendrier(self):
        _, r, _ = requete(self.base, "/api/calendar", identite=ALICE)
        self.assertEqual(r[0]["titre"], "Sortie")
        self.assertEqual(r[0]["type"], "film")

    def test_demandes_filtrees_par_utilisateur(self):
        _, r, _ = requete(self.base, "/api/requests", identite=ALICE)
        self.assertEqual([x["titre"] for x in r], ["Matrix"])
        self.assertEqual(r[0]["etat"], "encours")
        _, r, _ = requete(self.base, "/api/requests", identite=ADMIN)
        self.assertEqual(r, [])   # « Mes demandes » pour tous, administrateur compris : seulement les siennes


class TestDecouvrir(Base):
    def test_resultats_et_statuts(self):
        _, r, _ = requete(self.base, "/api/discover?q=matrix", identite=ALICE)
        self.assertEqual([x["statut"] for x in r["resultats"]], ["dispo", "demande"])      # la « personne » est écartée
        self.assertEqual(r["resultats"][0]["image"], "/img/tmdb/w342/abcde.jpg")
        self.assertEqual(r["resultats"][0]["annee"], "1999")
        self.assertTrue(any("/api/v1/search?query=matrix" in e[2] for e in ENREG))

    def test_requete_encodee(self):
        requete(self.base, "/api/discover?q=" + urllib.parse.quote("l'été & co"), identite=ALICE)
        self.assertTrue(any("query=l%27%C3%A9t%C3%A9%20%26%20co" in e[2] for e in ENREG))

    def test_demander_au_nom_de_l_utilisateur(self):
        c, r, _ = requete(self.base, "/api/request", "POST", {"type": "movie", "id": 603}, ALICE, {"X-Pont": "1"})
        self.assertEqual(c, 200)
        envoi = [e for e in ENREG if e[0] == "sr" and e[1] == "POST"][0]
        self.assertEqual(envoi[3], "7")                                  # X-Api-User = compte Seerr d'Alice
        self.assertEqual(json.loads(envoi[4]), {"mediaType": "movie", "mediaId": 603})

    def test_demander_une_serie(self):
        requete(self.base, "/api/request", "POST", {"type": "tv", "id": 1399, "saisons": [1, 2]}, ALICE, {"X-Pont": "1"})
        envoi = [e for e in ENREG if e[0] == "sr" and e[1] == "POST"][0]
        self.assertEqual(json.loads(envoi[4])["seasons"], [1, 2])

    def test_compte_non_lie_refuse(self):
        c, r, _ = requete(self.base, "/api/request", "POST", {"type": "movie", "id": 603}, ("inconnu", False), {"X-Pont": "1"})
        self.assertEqual((c, r["erreur"]), (409, "compte-non-lie"))
        self.assertFalse([e for e in ENREG if e[1] == "POST"])

    def test_signaler_fiches_proposees(self):
        c, r, _ = requete(self.base, "/api/signaler/candidats", "POST", {"id": SIG}, ALICE, {"X-Pont": "1"})
        self.assertEqual(c, 200)
        self.assertEqual([x["titre"] for x in r["candidats"]], ["Blanche-Neige et les Sept Nains", "Blanche-Neige"])   # sans identifiant : écartée
        self.assertEqual([x["actuel"] for x in r["candidats"]], [True, False])
        self.assertEqual(r["candidats"][0]["image"], "/img/tmdb/w185/abcdef123.jpg")
        self.assertEqual(r["candidats"][1]["image"], "")                                  # image hors TMDb : pas de proxy ouvert
        envoi = [e for e in ENREG if e[0] == "jf" and e[1] == "POST"][0]
        self.assertEqual(json.loads(envoi[4])["SearchInfo"], {"Name": "Blanche-Neige", "Year": 2025})
        requete(self.base, "/api/signaler/candidats", "POST", {"id": SIG, "q": "Blanche Neige 1937"}, ALICE, {"X-Pont": "1"})
        self.assertEqual(json.loads([e for e in ENREG if e[0] == "jf" and e[1] == "POST"][-1][4])["SearchInfo"], {"Name": "Blanche Neige 1937"})

    def test_signaler_corriger_seulement_une_fiche_proposee(self):
        c, r, _ = requete(self.base, "/api/signaler/corriger", "POST", {"id": SIG, "n": 0}, ALICE, {"X-Pont": "1"})
        self.assertEqual((c, r["erreur"]), (409, "choix-expire"))                         # rien proposé : rien appliqué
        vieille = requete(self.base, "/api/signaler/candidats", "POST", {"id": SIG}, ALICE, {"X-Pont": "1"})[1]["liste"]
        liste = requete(self.base, "/api/signaler/candidats", "POST", {"id": SIG}, ALICE, {"X-Pont": "1"})[1]["liste"]
        for mauvais in ({"n": 5, "liste": liste}, {"n": 0, "liste": vieille}, {"n": 0}):   # hors liste ; liste d'une recherche précédente
            c, r, _ = requete(self.base, "/api/signaler/corriger", "POST", {"id": SIG, **mauvais}, ALICE, {"X-Pont": "1"})
            self.assertEqual(c, 409, mauvais)
        c, r, _ = requete(self.base, "/api/signaler/corriger", "POST", {"id": SIG, "n": 0, "liste": liste}, ALICE, {"X-Pont": "1"})
        self.assertEqual((c, r["titre"]), (200, "Blanche-Neige et les Sept Nains"))
        envoi = [e for e in ENREG if e[0] == "jf" and "/RemoteSearch/Apply/" in e[2]][0]
        self.assertIn("ReplaceAllImages=true", envoi[2])
        self.assertEqual(json.loads(envoi[4])["ProviderIds"], {"Tmdb": "1937"})

    def test_signaler_autre_version(self):
        c, r, _ = requete(self.base, "/api/signaler/fichier", "POST", {"id": SIG}, ALICE, {"X-Pont": "1"})
        self.assertEqual((c, r["titre"]), (200, "Blanche-Neige"))
        actes = [(e[1], e[2]) for e in ENREG if e[0] == "radarr" and e[1] != "GET"]
        self.assertEqual(actes, [("POST", "/api/v3/history/failed/502"), ("DELETE", "/api/v3/moviefile/70"), ("POST", "/api/v3/command")])
        self.assertEqual(json.loads([e for e in ENREG if e[2] == "/api/v3/command"][0][4]), {"name": "MoviesSearch", "movieIds": [7]})
        c, r, _ = requete(self.base, "/api/signaler/fichier", "POST", {"id": SIG}, ALICE, {"X-Pont": "1"})
        self.assertEqual((c, r["erreur"]), (409, "deja-demande"))                         # pas de rafale

    def test_meme_nom_autre_film(self):   # « movie.mkv » d'un autre dossier : jamais effacé à sa place
        jf = {"Path": "/media/films/A/movie.mkv", "MediaSources": [{"Size": 1000}]}
        self.assertTrue(APP._meme_fichier({"path": "/movies/A/movie.mkv", "size": 1000}, jf))
        self.assertTrue(APP._meme_fichier({"path": "/movies/A/movie.mkv"}, jf))
        self.assertFalse(APP._meme_fichier({"path": "/movies/B/movie.mkv", "size": 2000}, jf))
        self.assertFalse(APP._meme_fichier(None, jf))

    def test_corps_inattendu(self):
        for corps in ([], "x", 3):
            self.assertEqual(requete(self.base, "/api/request", "POST", corps, ALICE, {"X-Pont": "1"})[0], 400, corps)

    def test_signaler_message_sans_alertes(self):
        c, r, _ = requete(self.base, "/api/signaler/note", "POST", {"id": SIG, "texte": "pas de son"}, ALICE, {"X-Pont": "1"})
        self.assertEqual((c, r["erreur"]), (404, "pas-d-alertes"))
        APP.CFG.get("ntfy"); APP.CFG._d["ntfy"] = {"serveur": self.fakes["jf"][1], "sujet": "sujet-test"}
        try:
            c, r, _ = requete(self.base, "/api/signaler/note", "POST", {"id": SIG, "texte": "pas   de\nson"}, ALICE, {"X-Pont": "1"})
        finally:
            APP.CFG._d.pop("ntfy")
        self.assertEqual(c, 200)
        envoi = [e for e in ENREG if e[2] == "/sujet-test"][0]
        self.assertEqual(envoi[4], "alice : pas de son")

    def test_csrf(self):
        c, _, _ = requete(self.base, "/api/request", "POST", {"type": "movie", "id": 603}, ALICE)                       # sans X-Pont
        self.assertEqual(c, 403)
        c, _, _ = requete(self.base, "/api/request", "POST", {"type": "movie", "id": 603}, ALICE,
                          {"X-Pont": "1", "Origin": "http://mechant.example"})
        self.assertEqual(c, 403)
        c, _, _ = requete(self.base, "/api/request", "POST", {"type": "movie", "id": 603}, None, {"X-Pont": "1"})       # anonyme
        self.assertEqual(c, 401)

    def test_entrees_invalides(self):
        for corps in ({"type": "movie", "id": "603"}, {"type": "person", "id": 1}, {}):
            c, _, _ = requete(self.base, "/api/request", "POST", corps, ALICE, {"X-Pont": "1"})
            self.assertEqual(c, 400)


class TestImages(Base):
    def test_jellyfin_cle_cote_serveur(self):
        c, corps, h = requete(self.base, f"/img/jellyfin/{'f' * 32}", identite=ALICE)
        self.assertEqual((c, h["Content-Type"]), (200, "image/jpeg"))
        self.assertTrue(any(e[3] == 'MediaBrowser Token="CLE-JF"' for e in ENREG))

    def test_identifiants_non_conformes_refuses(self):
        for ch in ("/img/jellyfin/../../etc/passwd", "/img/jellyfin/zz", "/img/tmdb/w9999/abcde.jpg", "/img/tmdb/w342/..%2Fx.jpg",
                   "/img/musique/a%2Fb", "/img/inconnu/x"):
            self.assertEqual(requete(self.base, ch, identite=ALICE)[0], 404, ch)

    def test_pochette_musique(self):
        c, _, h = requete(self.base, "/img/musique/al-1", identite=ALICE)
        self.assertEqual((c, h["Content-Type"]), (200, "image/png"))


class TestClientsTorrent(Base):
    def verifier_liste(self, nom):
        _, r, _ = requete(self.base, "/api/downloads", identite=ALICE)
        self.assertEqual(r["client"], nom)
        return r

    def test_qbittorrent_et_liens_radarr(self):
        self.avec_client("qbittorrent", self.cfg["services"]["torrent"]["url"])
        r = self.verifier_liste("qBittorrent")
        t = r["elements"][0]
        self.assertEqual((t["etat"], t["progres"], t["eta"]), ("telechargement", 0.5, 600))
        self.assertEqual(t["arr"]["libelle"], "Le Voyage")          # empreinte reliée à la file de Radarr (casse ignorée)
        self.assertEqual(r["elements"][1]["etat"], "pause")
        self.assertIsNone(r["elements"][1]["eta"])
        self.assertEqual(r["bas"], 3_000_000)

    def test_pause_reservee_aux_administrateurs(self):
        self.avec_client("qbittorrent", self.cfg["services"]["torrent"]["url"])
        c, _, _ = requete(self.base, "/api/downloads/pause", "POST", {"id": HASH}, ALICE, {"X-Pont": "1"})
        self.assertEqual(c, 403)
        c, _, _ = requete(self.base, "/api/downloads/pause", "POST", {"id": HASH}, ADMIN, {"X-Pont": "1"})
        self.assertEqual(c, 200)
        self.assertIn(f"hashes={HASH}", QB["stopped"][-1])
        c, _, _ = requete(self.base, "/api/downloads/pause", "POST", {"id": "x; rm -rf"}, ADMIN, {"X-Pont": "1"})
        self.assertEqual(c, 400)

    def test_qbittorrent_ancien_nom_pause_en_repli(self):
        # qBittorrent 4 n'a pas /stop : le Pont retombe sur /pause (le faux serveur répond 404 à /pause : on vérifie l'essai)
        self.avec_client("qbittorrent", self.cfg["services"]["torrent"]["url"])
        requete(self.base, "/api/downloads/reprise", "POST", {"id": HASH}, ADMIN, {"X-Pont": "1"})
        self.assertTrue(any(e[2] == "/api/v2/torrents/resume" for e in ENREG) or any(e[2] == "/api/v2/torrents/start" for e in ENREG))

    def test_transmission_poignee_de_session(self):
        self.avec_client("transmission", self.fakes["tr"][1])
        r = self.verifier_liste("Transmission")
        t = r["elements"][0]
        self.assertEqual((t["nom"], t["etat"], t["progres"], t["categorie"]), ("Debian", "bloque", 0.25, "linux"))   # 0 octet/s = bloqué
        self.assertIsNone(t["eta"])
        c, _, _ = requete(self.base, "/api/downloads/pause", "POST", {"id": "1" * 40}, ADMIN, {"X-Pont": "1"})
        self.assertEqual(c, 200)
        self.assertEqual(TR["stopped"], {"ids": ["1" * 40]})

    def test_deluge_session_et_pourcentage(self):
        self.avec_client("deluge", self.fakes["dl"][1], **{"pass": "secret"})
        r = self.verifier_liste("Deluge")
        t = r["elements"][0]
        self.assertEqual((t["nom"], t["etat"], t["progres"], t["eta"]), ("Ubuntu", "telechargement", 0.125, 90))
        c, _, _ = requete(self.base, "/api/downloads/pause", "POST", {"id": "2" * 40}, ADMIN, {"X-Pont": "1"})
        self.assertEqual(c, 200)
        self.assertEqual(DL["paused"], [["2" * 40]])

    def test_deluge_mauvais_mot_de_passe(self):
        self.avec_client("deluge", self.fakes["dl"][1], **{"pass": "faux"})
        _, r, _ = requete(self.base, "/api/downloads", identite=ALICE)
        self.assertIn("erreur", r)


class TestSanteEtCatalogue(Base):
    def test_sante(self):
        self.avec_client("qbittorrent", self.cfg["services"]["torrent"]["url"])
        _, r, _ = requete(self.base, "/api/health", identite=ALICE)
        par = {s["id"]: s for s in r}
        self.assertTrue(par["jellyfin"]["ok"])
        self.assertTrue(par["torrent"]["ok"])
        self.assertEqual(par["torrent"]["nom"], "qBittorrent")

    def test_catalogue_ne_promet_que_ce_qui_existe(self):
        self.avec_client("transmission", self.fakes["tr"][1])
        _, r, _ = requete(self.base, "/api/catalog", identite=ALICE)
        dl = {c["id"]: c for cat in r if cat["id"] == "telechargement" for c in cat["choix"]}
        self.assertEqual(dl["transmission"]["niveau"], "installe")
        self.assertEqual(dl["qbittorrent"]["niveau"], "absent")
        self.assertEqual(dl["deluge"]["niveau"], "pont")
        self.assertEqual(dl["rtorrent"]["niveau"], "idee")
        video = {c["id"]: c for cat in r if cat["id"] == "video" for c in cat["choix"]}
        self.assertEqual((video["jellyfin"]["niveau"], video["plex"]["niveau"], video["emby"]["niveau"]), ("installe", "script", "idee"))


class TestTitres(unittest.TestCase):
    def test_nom_de_torrent_devient_un_titre(self):
        cas = {
            "Metropolis.1927.Restored.1080p.BluRay.x265-GRP": "Metropolis (1927)",
            "Arsene.Lupin.1971.S01E05.FRENCH.720p": "Arsene Lupin · S01E05",
            "The.Office.US.S03.COMPLETE.720p": "The Office US · S03",
            "Blade.Runner.2049.2017.2160p.UHD.BluRay.x265": "Blade Runner 2049 (2017)",
            "1917.2019.1080p.WEB-DL": "1917 (2019)",
            "[YTS] Amelie (2001) [1080p]": "Amelie (2001)",
            "Satie.Gnossiennes.FLAC": "Satie Gnossiennes",
            "Film sans rien": "Film sans rien",
        }
        for brut, attendu in cas.items():
            self.assertEqual(APP.titre_propre(brut), attendu, brut)

    def test_api_donne_un_titre_sans_le_nom_brut(self):
        self.assertEqual(APP.titre_propre(""), "")


class TestStatiqueEtConfig(Base):
    def test_polices_servies(self):
        for nom in ("Bitter", "DMSans"):
            st, corps, h = requete(self.base, f"/fonts/{nom}.woff2")
            self.assertEqual(st, 200)
            self.assertEqual(h.get("Content-Type"), "font/woff2")
            self.assertGreater(len(corps), 1000)

    def test_config_rechargee_quand_le_fichier_change(self):
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            chemin = os.path.join(d, "services.json")
            ancien = APP.CONFIG_PATH
            APP.CONFIG_PATH = chemin
            try:
                c = APP.Config()
                self.assertEqual(c.get("services"), {})          # fichier absent : rien, sans erreur
                with open(chemin, "w") as f:
                    json.dump({"mode": "classique", "services": {"radarr": {}}}, f)
                self.assertEqual(c.get("mode"), "classique")     # écrit après le démarrage : relu
                self.assertIn("radarr", c["services"])
            finally:
                APP.CONFIG_PATH = ancien


class Lecture(Base):
    """Lecture intégrée : le navigateur ne reçoit jamais la clé Jellyfin et ne lit que ce que le compte a le droit de voir."""

    def test_preparer_puis_relayer_sans_cle(self):
        c, r, _ = requete(self.base, f"/api/lecture?id={FILM}", identite=ALICE)
        self.assertEqual(c, 200, r)
        self.assertEqual((r["mode"], r["depart"], r["duree"]), ("hls", 1200.0, 9000.0))
        self.assertTrue(r["source"].startswith(f"/lecture/{FILM}/master.m3u8?"))
        self.assertEqual(r["pistes"][0]["src"], f"/lecture/{FILM}/{FILM}/Subtitles/2/0/Stream.vtt")
        self.assertNotIn("CLE-JF", json.dumps(r))
        appel = [e for e in ENREG if "PlaybackInfo" in e[2]][0]
        self.assertIn(f"userId={JF_USER}", appel[2])          # les droits sont ceux d'Alice, pas de l'administrateur
        c, liste, h = requete(self.base, r["source"], identite=ALICE)
        self.assertEqual(c, 200)
        self.assertNotIn(b"CLE-JF", liste)
        self.assertIn(b"main.m3u8?DeviceId=x&PlaySessionId=s", liste)
        c, seg, h = requete(self.base, f"/lecture/{FILM}/hls1/main/0.ts", identite=ALICE, extra={"Range": "bytes=0-199"})
        self.assertEqual((c, len(seg), h.get("Content-Range")), (206, 200, "bytes 0-199/400"))
        requete(self.base, f"/lecture/{FILM}/hls1/main/0.ts?LiveStreamId=autre&UserId={'c' * 32}&api_key=x&PlaySessionId=s", identite=ALICE)
        dernier = [e for e in ENREG if e[2].startswith(f"/Videos/{FILM}/hls1")][-1][2]
        self.assertEqual(dernier, f"/Videos/{FILM}/hls1/main/0.ts?PlaySessionId=s")         # rien d'autre ne passe
        relais = [e for e in ENREG if e[2].startswith(f"/Videos/{FILM}/")]
        self.assertTrue(relais and all('Token="CLE-JF"' in e[3] for e in relais))   # la clé voyage seulement côté serveur

    def test_bande_son(self):
        c, r, _ = requete(self.base, f"/api/lecture?id={FILM}", identite=ALICE)
        # bande son : les deux proposées ; l'autre redemandée à Jellyfin, au même endroit ; une piste inconnue est ignorée
        self.assertEqual([(x["index"], x["actif"]) for x in r["sons"]], [(1, True), (3, False)])
        c, r2, _ = requete(self.base, f"/api/lecture?id={FILM}&son=3&position=600", identite=ALICE)
        self.assertEqual((c, r2["depart"], [x["index"] for x in r2["sons"] if x["actif"]]), (200, 600, [3]))
        dem = [e for e in ENREG if "PlaybackInfo" in str(e[2])][-1]
        self.assertEqual(json.loads(dem[-1])["AudioStreamIndex"], 3)
        c, r2, _ = requete(self.base, f"/api/lecture?id={FILM}&son=77", identite=ALICE)
        self.assertEqual([x["index"] for x in r2["sons"] if x["actif"]], [1])

    def test_refus(self):
        self.assertEqual(requete(self.base, f"/api/lecture?id={FILM}")[0], 401)            # anonyme : rien à lire
        for qui in (None, ("enfant", False), ("inconnu", False)):     # anonyme, compte sans droit sur ce titre, compte sans Jellyfin
            c, _, _ = requete(self.base, f"/lecture/{FILM}/master.m3u8", identite=qui)
            self.assertIn(c, (403, 404), qui)
        for chemin in (f"/lecture/{FILM}/../../Users", f"/lecture/{'0' * 32}/master.m3u8", "/lecture/zz/master.m3u8",
                       f"/lecture/{FILM}/a%2Fb.ts", f"/lecture/{FILM}/" + "/".join(["a"] * 9)):
            self.assertIn(requete(self.base, chemin, identite=ALICE)[0], (400, 403, 404), chemin)
        self.assertEqual(requete(self.base, f"/api/lecture?id={'0' * 32}", identite=ALICE)[0], 400)
        self.assertFalse([e for e in ENREG if e[2].startswith(f"/Videos/{'0' * 32}")])

    def test_position_enregistree_pour_la_personne(self):
        c, r, _ = requete(self.base, "/api/lecture/progres", "POST", {"id": FILM, "position": 1834.4}, ALICE, {"X-Pont": "1"})
        self.assertEqual(c, 200, r)
        appel = [e for e in ENREG if e[2].startswith(f"/UserItems/{FILM}/UserData")][-1]
        self.assertIn(f"userId={JF_USER}", appel[2])
        self.assertEqual(json.loads(appel[4])["PlaybackPositionTicks"], 18_344_000_000)
        requete(self.base, "/api/lecture/progres", "POST", {"id": FILM, "position": 8900, "fini": True}, ALICE, {"X-Pont": "1"})
        fin = json.loads([e for e in ENREG if e[2].startswith(f"/UserItems/{FILM}/UserData")][-1][4])
        self.assertEqual((fin["Played"], fin["PlaybackPositionTicks"]), (True, 0))
        self.assertNotEqual(requete(self.base, "/api/lecture/progres", "POST", {"id": "../x", "position": 1}, ALICE, {"X-Pont": "1"})[0], 200)


class Livres(Base):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        import sqlite3
        cls.dossier = tempfile.mkdtemp()
        db = sqlite3.connect(os.path.join(cls.dossier, "metadata.db"))
        db.executescript("""CREATE TABLE books (id INTEGER PRIMARY KEY, title TEXT, sort TEXT, author_sort TEXT, timestamp TEXT, pubdate TEXT, path TEXT, has_cover BOOL);
            CREATE TABLE authors (id INTEGER PRIMARY KEY, name TEXT); CREATE TABLE books_authors_link (id INTEGER PRIMARY KEY, book INTEGER, author INTEGER);
            INSERT INTO books VALUES (1, 'Germinal', 'Germinal', 'Zola, Émile', '2026-01-02', '1885-01-01', 'Emile Zola/Germinal (1)', 1);
            INSERT INTO books VALUES (2, 'Notre-Dame de Paris', 'Notre-Dame de Paris', 'Hugo, Victor', '2026-01-03', '0101-01-01', 'Victor Hugo/Notre-Dame (2)', 0);
            INSERT INTO books VALUES (3, 'Piège', 'Piege', 'x', '2026-01-01', '', '../../etc', 1);
            INSERT INTO authors VALUES (1, 'Émile Zola'), (2, 'Hugo| Victor');
            INSERT INTO books_authors_link VALUES (1, 1, 1), (2, 2, 2);""")
        db.commit(); db.close()
        os.makedirs(os.path.join(cls.dossier, "Emile Zola", "Germinal (1)"))
        with open(os.path.join(cls.dossier, "Emile Zola", "Germinal (1)", "cover.jpg"), "wb") as f:
            f.write(b"\xff\xd8\xff-couverture")
        APP.LIVRES = cls.dossier
        APP.CFG["services"]["calibreweb"] = {"url": "http://cw", "public": "http://calibreweb.nav.home"}

    def test_liste_et_tri(self):
        c, r, _ = requete(self.base, "/api/livres?tri=recent", identite=ALICE)
        self.assertEqual((c, r["total"], r["elements"][0]["titre"]), (200, 3, "Notre-Dame de Paris"))
        nd = r["elements"][0]
        self.assertEqual((nd["sous"], nd["annee"], nd["image"], nd["lien"]), ("Hugo, Victor", "", "", "http://calibreweb.nav.home/book/2"))
        r = requete(self.base, "/api/livres?tri=auteur", identite=ALICE)[1]
        self.assertEqual([e["titre"] for e in r["elements"]], ["Notre-Dame de Paris", "Piège", "Germinal"])
        self.assertEqual(r["elements"][2]["annee"], "1885")

    def test_bibliotheque_pas_encore_creee(self):
        ancien, APP.LIVRES = APP.LIVRES, tempfile.mkdtemp()
        try:
            c, r, _ = requete(self.base, "/api/livres", identite=ALICE)
            self.assertEqual((c, r), (200, {"total": 0, "elements": []}))        # écran « bibliothèque vide », pas une panne
        finally:
            APP.LIVRES = ancien

    def test_couverture_et_chemins(self):
        c, corps, h = requete(self.base, "/img/livre/1", identite=ALICE)
        self.assertEqual((c, corps, h["Content-Type"]), (200, b"\xff\xd8\xff-couverture", "image/jpeg"))
        for x in ("2", "3", "999", "../1", "1a", "-1"):          # sans couverture, chemin hors bibliothèque, inconnu, malformé
            self.assertEqual(requete(self.base, f"/img/livre/{x}", identite=ALICE)[0], 404, x)


class Artistes(Base):
    def test_artistes_puis_leurs_albums(self):
        c, r, _ = requete(self.base, "/api/artistes", identite=ALICE)
        self.assertEqual((c, r["total"], [a["titre"] for a in r["elements"]]), (200, 2, ["ABBA", "Iron Maiden"]))
        self.assertEqual(r["elements"][1]["image"], "/img/musique/ar-1")
        self.assertEqual(r["elements"][0]["image"], "/img/musique/ar-ar-2")
        c, r, _ = requete(self.base, "/api/artiste?id=ar-1", identite=ALICE)
        self.assertEqual([a["titre"] for a in r["elements"]], ["Fear of the Dark", "Powerslave"])      # du plus récent au plus ancien
        self.assertEqual(requete(self.base, "/api/artiste?id=../x", identite=ALICE)[0], 400)


if __name__ == "__main__":
    unittest.main()


class TestBibliotheque(Base):
    def test_films_tries_et_pagines_avec_le_compte_de_la_personne(self):
        _, r, _ = requete(self.base, "/api/films?tri=titre&debut=60", identite=ALICE)
        self.assertTrue(r["lie"])
        self.assertEqual(r["total"], 61)
        f = r["elements"][0]
        self.assertEqual((f["titre"], f["vu"], f["fond"]), ("Metropolis", True, "/img/jellyfin-fond/" + "1" * 32))
        appel = [e for e in ENREG if e[0] == "jf" and "/Items?" in e[2]][0][2]
        self.assertIn(f"/Users/{JF_USER}/Items?IncludeItemTypes=Movie", appel)
        self.assertIn("SortBy=SortName", appel)
        self.assertIn("StartIndex=60", appel)

    def test_tri_inconnu_et_debut_invalide(self):
        requete(self.base, "/api/series?tri=;DROP&debut=-5", identite=ALICE)
        appel = [e for e in ENREG if e[0] == "jf" and "/Items?" in e[2]][0][2]
        self.assertIn("IncludeItemTypes=Series", appel)
        self.assertIn("SortBy=DateCreated", appel)
        self.assertIn("StartIndex=0", appel)

    def test_compte_sans_jellyfin(self):
        _, r, _ = requete(self.base, "/api/films", identite=("inconnu", False))
        self.assertEqual((r["lie"], r["elements"]), (False, []))

    def test_albums_par_artiste(self):
        _, r, _ = requete(self.base, "/api/albums?tri=artiste&debut=60", identite=ALICE)
        self.assertEqual(r["elements"][0]["titre"], "Powerslave")
        appel = [e for e in ENREG if e[0] == "nd"][0][2]
        self.assertIn("type=alphabeticalByArtist", appel)
        self.assertIn("offset=60", appel)

    def test_accueil_separe_films_et_series(self):
        _, r, _ = requete(self.base, "/api/home", identite=ALICE)
        self.assertIn("films", r["jellyfin"])
        self.assertIn("series", r["jellyfin"])


class TestMarqueEtMeteo(Base):
    def test_applis_logo_meteo(self):
        d = os.path.dirname(APP.CONFIG_PATH)
        with tempfile.TemporaryDirectory() as m:
            ancien, APP.MARQUE = APP.MARQUE, m
            for n in ("logo-anime.webp", "jellyfin.svg"):
                with open(os.path.join(m, n), "wb") as f:
                    f.write(b"<svg/>" if n.endswith("svg") else b"RIFF....WEBP")
            meteo = os.path.join(d, "meteo.json")
            with open(meteo, "w") as f:
                json.dump({"current": {"temperature_2m": 10.6, "weather_code": 3, "is_day": 1, "wind_speed_10m": 14.2},
                           "daily": {"temperature_2m_min": [6.8], "temperature_2m_max": [12.1]}}, f)
            APP.CFG.get("services"); APP.CFG._d["ville"] = "Toulouse"
            APP.CFG["services"]["metube"] = {"public": "http://metube.nav.home"}
            APP.CFG["services"]["lidarr"] = {"url": "http://lidarr:8686", "key": "k", "public": "http://lidarr.nav.home"}
            try:
                _, me, _ = requete(self.base, "/api/me", identite=ALICE)
                self.assertEqual(me["logo"], "/marque/logo-anime.webp")
                self.assertEqual(me["meteo"], {"ville": "Toulouse", "t": 11, "code": 3, "jour": True, "vent": 14, "min": 7, "max": 12})
                ids = [a["id"] for a in me["applis"]]
                self.assertEqual(ids[:2], ["jellyfin", "navidrome"])
                self.assertIn("metube", ids)
                self.assertNotIn("radarr", ids)                       # pas d'outil d'administration parmi les applis
                sortes = {a["id"]: a["sorte"] for a in me["applis"]}
                self.assertEqual((sortes["jellyfin"], sortes["metube"]), ("lire", "demander"))
                self.assertEqual(sortes["lidarr"], "demander")        # Lidarr : pour demander de la musique, parmi les applis
                self.assertEqual(me["soutien"], APP.CFG.get("soutien", ""))
                APP.CFG._d["soutien"] = "http://192.0.2.10/assets/soutien.html"
                self.assertEqual(requete(self.base, "/api/me", identite=ALICE)[1]["soutien"], "http://192.0.2.10/assets/soutien.html")
                APP.CFG._d.pop("soutien", None)
                self.assertEqual(me["applis"][0]["icone"], "/marque/jellyfin.svg")
                st, corps, h = requete(self.base, "/marque/jellyfin.svg")
                self.assertEqual((st, h.get("Content-Type")), (200, "image/svg+xml"))
                for mauvais in ("/marque/../services.json", "/marque/%2e%2e%2fservices.json", "/marque/x.json", "/marque/absent.svg"):
                    self.assertEqual(requete(self.base, mauvais)[0], 404, mauvais)
                APP.CFG._d["ville"] = ""
                self.assertIsNone(requete(self.base, "/api/me", identite=ALICE)[1]["meteo"])
            finally:
                APP.MARQUE = ancien
                APP.CFG._d.pop("ville", None)
                APP.CFG["services"].pop("metube", None)
                os.remove(meteo)


class TestLiseuse(Base):
    """Envoi sur la liseuse : le Pont ne fait que déposer une demande validée ; l'état revient de l'hôte, masqué."""
    def setUp(self):
        super().setUp()
        self.envois = tempfile.mkdtemp()
        APP.ENVOIS = self.envois
        with open(os.path.join(os.path.dirname(os.environ["PONT_CONFIG"]), "liseuses.json"), "w") as f:
            json.dump({"possible": True, "expediteur": "cap@gmail.com", "membres": {
                "alice": {"adresse": "al•••@kindle.com", "service": "kindle", "dernier": {"etat": "envoye", "quand": 5, "livre": 1}}}}, f)

    def demandes(self):
        out = []
        for n in sorted(os.listdir(self.envois)):
            with open(os.path.join(self.envois, n)) as f:
                out.append((n.endswith(".req"), json.load(f)))
        return out

    def test_etat_par_membre(self):
        c, r, _ = requete(self.base, "/api/liseuse", identite=ALICE)
        self.assertEqual((c, r["possible"], r["adresse"], r["expediteur"], r["dernier"]["etat"]), (200, True, "al•••@kindle.com", "cap@gmail.com", "envoye"))
        self.assertEqual(requete(self.base, "/api/liseuse", identite=("bob", False))[1]["adresse"], "")   # rien de l'adresse d'alice
        self.assertEqual(requete(self.base, "/api/liseuse")[0], 401)                                       # anonyme

    def test_demandes_deposees(self):
        X = {"X-Pont": "1"}
        self.assertEqual(requete(self.base, "/api/liseuse", "POST", {"action": "envoi", "id": "12"}, ALICE, X)[0], 200)
        self.assertEqual(requete(self.base, "/api/liseuse", "POST", {"action": "adresse", "adresse": " Moi@Kindle.com "}, ALICE, X)[0], 200)
        d = sorted([x[1] for x in self.demandes()], key=lambda x: x["action"])
        self.assertTrue(all(x[0] for x in self.demandes()))
        self.assertEqual(d, [{"action": "adresse", "nom": "alice", "adresse": "moi@kindle.com"}, {"action": "envoi", "nom": "alice", "livre": 12}])

    def test_refus(self):
        X = {"X-Pont": "1"}
        for corps in ({"action": "adresse", "adresse": "moi@gmail.com"}, {"action": "envoi", "id": "../1"}, {"action": "envoi", "id": "1" * 10},
                      {"action": "tout"}):
            self.assertEqual(requete(self.base, "/api/liseuse", "POST", corps, ALICE, X)[0], 400, corps)
        self.assertEqual(requete(self.base, "/api/liseuse", "POST", {"action": "envoi", "id": "1"}, ALICE)[0], 403)        # sans X-Pont
        self.assertEqual(requete(self.base, "/api/liseuse", "POST", {"action": "envoi", "id": "1"}, None, X)[0], 401)      # anonyme
        self.assertEqual(self.demandes(), [])
        for i in range(30):
            open(os.path.join(self.envois, f"{i}.req"), "w").write("{}")
        self.assertEqual(requete(self.base, "/api/liseuse", "POST", {"action": "envoi", "id": "1"}, ALICE, X)[0], 409)      # hôte en retard

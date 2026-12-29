#!/usr/bin/env python3
"""Tests des outils qui suppriment des médias (services simulés, aucun accès réseau) : dans le doute, rien ne part.
Lancer : python3 -I -B -m unittest discover -s outils/tests"""
import contextlib, datetime, io, json, os, re, sys, tempfile, unittest, urllib.parse
from unittest import mock

SCRIPTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scripts")
IL_Y_A = lambda j: (datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(days=j)).isoformat()


def source(nom, valeurs):
    with open(os.path.join(SCRIPTS, nom), encoding="utf-8") as f: s = f.read()
    for k, v in valeurs.items(): s = s.replace(f"__{k}__", str(v))
    reste = re.sub(r"__(name|main|file)__", "", s)
    assert not re.search(r'"__[A-Z_]+__"', reste), "jeton non rempli : " + str(re.findall(r'"__[A-Z_]+__"', reste))
    return compile(s, nom, "exec")


class Reponse(io.BytesIO):
    def __enter__(self): return self
    def __exit__(self, *a): self.close()


class Menage(unittest.TestCase):
    """series-menage.py et quotas.py : une série n'est « jamais commencée » que si Jellyfin la connaît."""
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(); self.d = self.tmp.name
        for x in ("musique", "livres"): os.mkdir(os.path.join(self.d, x))
        self.env = os.path.join(self.d, "env")
        with open(self.env, "w") as f:
            f.write("SONARR_API_KEY=a\nRADARR_API_KEY=b\nLIDARR_API_KEY=c\nJELLYFIN_API_KEY=d\nQUOTAS_ACTIFS=true\nQUOTAS_UNITE=Go\nQUOTA_SERIES=1\n"
                    "QUOTA_ECONOME=false\nQUOTA_MENAGE_SERIES=true\nCLEANUP_THRESHOLD_PERCENT=0\nCLEANUP_TARGET_PERCENT=0\n")
        self.supprimees = []
        self.series = [{"id": i, "title": t, "tvdbId": 100 + i, "tags": [1], "added": IL_Y_A(400), "status": "ended",
                        "seasons": [{"seasonNumber": 1, "statistics": {"sizeOnDisk": 5 * 10 ** 9}}],
                        "statistics": {"sizeOnDisk": 5 * 10 ** 9}} for i, t in enumerate(("Oubliée", "Des parents", "Inconnue", "Sans date"), 1)]
        # Le premier profil (enfant) ne voit que « Oubliée » ; « Inconnue » n'est identifiée par personne
        self.vues = {"enfant": [1], "parent": [1, 2, 4]}

    def tearDown(self): self.tmp.cleanup()

    def ouvrir(self, req, timeout=None):
        u = urllib.parse.urlparse(req.full_url); q = dict(urllib.parse.parse_qsl(u.query)); m = req.get_method(); r = []
        if u.port == 8096:
            if u.path == "/Users": r = [{"Id": "enfant"}, {"Id": "parent"}]
            elif q["IncludeItemTypes"] == "Series": r = {"Items": [{"Id": f"s{i}", "ProviderIds": {"Tvdb": str(100 + i)}} for i in self.vues[q["userId"]]]}
            elif q["userId"] == "parent":
                r = {"Items": [{"Id": "e2", "SeriesId": "s2", "ParentIndexNumber": 1, "UserData": {"Played": True, "LastPlayedDate": IL_Y_A(3)}},
                               {"Id": "e4", "SeriesId": "s4", "ParentIndexNumber": 1, "UserData": {"Played": True}}]}
            else: r = {"Items": []}
        elif m == "DELETE": self.supprimees.append(u.path.rsplit("/", 1)[-1])
        elif u.path.endswith("/tag"): r = [{"id": 1, "label": "auto"}]
        elif u.path.endswith("/series"): r = self.series
        return Reponse(json.dumps(r).encode())

    def lancer(self, nom, valeurs, args=()):
        code, sortie = source(nom, valeurs), io.StringIO()
        with mock.patch("urllib.request.urlopen", self.ouvrir), mock.patch.object(sys, "argv", [nom, *args]), \
                contextlib.redirect_stdout(sortie), contextlib.redirect_stderr(sortie):
            try: exec(code, {"__name__": "__main__", "__file__": nom})
            except SystemExit: pass
        return sortie.getvalue()

    def test_series_menage(self):
        for place in (1000, 1):   # sous le plafond, puis très au-dessus
            self.supprimees = []
            t = self.lancer("series-menage.py", {"TAG": "auto", "JOURS": 90, "PLACE": place, "UNITE": "Go", "MENAGE": "true", "ESSAI": "false", "MEDIA": self.d,
                                                 "NAS_SEUL": "false", "NAS_PLACE": 0, "ENV": self.env, "ALERTE": "/bin/true"})
            self.assertEqual(self.supprimees, ["1"], t)

    def test_quotas(self):
        t = self.lancer("quotas.py", {"ENV": self.env, "MEDIA": self.d, "SORTIE": self.d + "/quotas.json", "ETAT": self.d + "/etat.json", "NAS_SEUL": "false",
                                      "NAS_PLACE": 0, "NAVIDROME_DB": "", "SUIVIS": "", "ALERTE": "/bin/true", "PROFIL": "p", "ECO": "e"}, ["--menage"])
        self.assertEqual(self.supprimees, ["1"], t)


class Orphelins(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(); d = self.tmp.name
        self.dl = os.path.join(d, "media", "downloads"); os.makedirs(self.dl); os.makedirs(os.path.join(d, "reglages"))
        with open(os.path.join(d, "docker-compose.yml"), "w") as f: f.write("services:\n  radarr:\n  sonarr:\n")
        self.g = {"__name__": "orphelins"}
        exec(source("orphelins.py", {"MEDIA": os.path.join(d, "media"), "BASE": d}), self.g)
        self.g["log"] = lambda m: None
        self.film = os.path.join(self.dl, "Film libre"); os.mkdir(self.film)
        f = os.path.join(self.film, "film.mkv")
        with open(f, "wb") as h: h.write(b"x" * 1000)
        for p in (f, self.film): os.utime(p, (1, 1))
        self.pannes, self.qb = set(), []
        self.torrents = [{"hash": "aa", "name": "Film libre", "content_path": "/data/downloads/Film libre", "category": "radarr", "progress": 1, "completion_on": 1}]
        def api(app, chemin, donnees=None, methode=None):
            if app in self.pannes or (app, chemin.split("?")[0]) in self.pannes: raise OSError("panne")
            return {"records": []} if chemin.startswith("/queue") else []
        def qb(chemin, donnees=None):
            if chemin == "torrents/info": return self.torrents
            self.qb.append(donnees)
        self.g["api"], self.g["qb"] = api, qb

    def tearDown(self): self.tmp.cleanup()

    def passer(self):
        b = {"repris": [], "retires": [], "attente": [], "illisibles": []}
        self.g["copies"]({}, b); return b

    def test_refusee_par_l_appli(self):   # l'appli répond et n'en veut pas : retiré
        self.passer(); self.assertEqual(self.qb, ["hashes=aa&deleteFiles=true"])

    def test_import_en_panne(self):       # l'appli répond, sauf pour l'import : gardé
        self.pannes = {("radarr", "/manualimport")}
        self.passer(); self.assertEqual(self.qb, [])

    def test_dossier_sans_torrent(self):
        autre = dict(self.torrents[0], hash="bb", content_path="/data/downloads/Autre", category="")
        self.torrents = [autre]
        self.pannes = {"sonarr"}          # peut-être une série attendue par Sonarr, injoignable : gardé
        self.passer(); self.assertTrue(os.path.isdir(self.film))
        self.pannes = set()
        self.passer(); self.assertFalse(os.path.isdir(self.film))

    def test_disque_absent(self):         # disque des téléchargements pas monté : aucun torrent retiré
        os.rename(self.film, os.path.join(self.tmp.name, "ailleurs"))
        self.passer(); self.assertEqual(self.qb, [])

    def test_partage_minimum(self):
        self.torrents[0]["private"] = True
        self.passer(); self.assertEqual(self.qb, [])

    def verdict(self, stdout="", stderr="", code=0):
        r = mock.Mock(stdout=stdout, stderr=stderr, returncode=code)
        with mock.patch.object(self.g["subprocess"], "run", return_value=r): return self.g["lisible"](os.path.join(self.film, "film.mkv"))

    def test_lisible(self):
        self.assertFalse(self.verdict(stderr="film.mkv: Invalid data found when processing input", code=1))
        self.assertFalse(self.verdict(stderr="moov atom not found", code=1))
        self.assertTrue(self.verdict(stderr="film.mkv: Input/output error", code=1))   # NAS qui décroche
        self.assertTrue(self.verdict(stdout="N/A\n"))                                  # durée inconnue
        self.assertTrue(self.verdict(stdout="5400.0\n"))


if __name__ == "__main__":
    unittest.main()

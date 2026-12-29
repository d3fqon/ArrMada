"""Ménage des films (cleanup-by-space.sh, généré par etapes/09-menage.sh) contre de faux Radarr et Jellyfin."""
import http.server, json, os, re, shutil, subprocess, tempfile, threading, unittest

RACINE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


class Faux(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass

    def rendre(self, code, d=None):
        b = json.dumps(d if d is not None else {}).encode()
        self.send_response(code); self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)

    def do_GET(self):
        m, p = self.server.monde, self.path
        if p.endswith("/movie"): self.rendre(200, m["films"])
        elif p.endswith("/tag"): self.rendre(200, m["tags"])
        elif p.endswith("/importlist"): self.rendre(200, m["listes"])
        elif "/importlist/" in p:
            l = [l for l in m["listes"] if str(l["id"]) == p.rsplit("/", 1)[1]]; self.rendre(200 if l else 404, l[0] if l else None)
        elif p.startswith("/Users"): self.rendre(200, [{"Id": u} for u in m["vus"]])
        elif p.startswith("/Items"):
            u = re.search(r"userId=(\w+)", p)[1]
            if m["vus"][u] is None: self.rendre(500); return
            self.rendre(200, {"Items": [{"Name": f["title"], "ProviderIds": {"Tmdb": str(f["tmdbId"])}, "UserData": {"PlayCount": m["vus"][u].get(f["tmdbId"], 0)}} for f in m["films"]]})
        else: self.rendre(404)

    def do_POST(self):
        self.server.monde["tags"].append({"id": 7, "label": json.loads(self.rfile.read(int(self.headers["Content-Length"])))["label"]})
        self.rendre(201, {"id": 7})

    def do_PUT(self):
        d = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        m = self.server.monde
        if "/importlist/" in self.path and d["id"] in m["put_refuse"]: self.rendre(500); return
        m["puts"].append(d)
        if "/movie/" in self.path: m["films"] = [d if f["id"] == d["id"] else f for f in m["films"]]
        self.rendre(202, d)

    def do_DELETE(self):
        m = self.server.monde
        if m["refuse"]: self.rendre(500); return
        m["effaces"].append(int(re.search(r"/movie/(\d+)", self.path)[1])); self.rendre(200)


def film(i, titre, note=6.0, votes=10, tags=()):
    return {"id": i, "tmdbId": 100 + i, "title": titre, "added": "2020-01-01T00:00:00Z", "sizeOnDisk": 5 * 10**9, "tags": list(tags),
            "ratings": {"tmdb": {"value": note, "votes": votes}}}


@unittest.skipUnless(shutil.which("jq") and shutil.which("curl"), "jq et curl nécessaires")
class MenageFilms(unittest.TestCase):
    def setUp(self):
        self.d = tempfile.mkdtemp(); self.addCleanup(shutil.rmtree, self.d, True)
        for x in ("reglages", "scripts", "media"): os.mkdir(os.path.join(self.d, x))
        self.s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), Faux); threading.Thread(target=self.s.serve_forever, daemon=True).start()
        self.addCleanup(self.s.server_close); self.addCleanup(self.s.shutdown)
        self.m = self.s.monde = {"films": [film(1, "Vu par Lina"), film(2, "Jamais vu"), film(3, "Protégé", tags=[1])], "tags": [{"id": 1, "label": "classique"}],
                                 "vus": {"papa": {}, "lina": {101: 2}}, "listes": [], "puts": [], "put_refuse": [], "refuse": False, "effaces": []}

    def lancer(self, **plus):
        env = {"JELLYFIN_API_KEY": "x", "RADARR_API_KEY": "x", "CLEANUP_ENABLED": "true", "CLEANUP_DRY_RUN": "false", "ORPHELINS_MENAGE": "false", "FICHIERS_VERIF": "false",
               "QUOTAS_ACTIFS": "false", "CLEANUP_BAD_ENABLED": "true", "CLEANUP_BAD_RATING_THRESHOLD": "5", "CLEANUP_BAD_MAX_AGE_DAYS": "30",
               "CLEANUP_UNWATCHED_ENABLED": "true", "CLEANUP_UNWATCHED_DAYS": "90", "CLEANUP_CLASSIC_RATING_THRESHOLD": "8", "CLEANUP_CLASSIC_VOTES_THRESHOLD": "5000",
               "CLEANUP_THRESHOLD_PERCENT": "101", "CLEANUP_TARGET_PERCENT": "100", "CLEANUP_CRITICAL_PERCENT": "102", "CLEANUP_MIN_AGE_DAYS": "30", "CLEANUP_MAX_DELETIONS": "5", **plus}
        envf = os.path.join(self.d, "env")
        with open(envf, "w") as f: f.write("".join(f"{k}={v}\n" for k, v in env.items()))
        with open(os.path.join(self.d, "scripts", "quotas.py"), "w") as f: f.write("print(0)\n")
        with open(os.path.join(RACINE, "etapes", "09-menage.sh"), encoding="utf-8") as f: etape = f.read()
        doc = etape[etape.index("<<CLEANUPSCRIPT\n"):etape.index("\nCLEANUPSCRIPT\n") + len("\nCLEANUPSCRIPT\n")]
        var = {"ENV_FILE": envf, "BASE_DIR": self.d, "MEDIA_ROOT": os.path.join(self.d, "media"), "SCRIPT_NAME": "essai", "BLOCKBUSTERS_TAG": "auto", "NAVIRE_NOM": "Essai",
               "STOCKAGE_NAS_SEUL": "false", "STOCKAGE_NAS_PLACE": "0", "PATH": os.environ["PATH"]}
        script = subprocess.run(["bash", "-uc", "cat " + doc], env=var, capture_output=True, text=True, check=True).stdout
        script = script.replace("127.0.0.1:7878", f"127.0.0.1:{self.s.server_port}").replace("127.0.0.1:8096", f"127.0.0.1:{self.s.server_port}")
        r = subprocess.run(["bash"], input=script, env={"PATH": os.environ["PATH"], "XDG_RUNTIME_DIR": self.d}, capture_output=True, text=True, timeout=60)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        return r.stdout

    def test_seul_le_jamais_vu_part(self):
        self.lancer(); self.assertEqual(self.m["effaces"], [2])

    def test_un_profil_illisible_rien_ne_part(self):
        self.m["vus"]["lina"] = None   # « Vu par Lina » passerait pour jamais vu
        self.lancer(); self.assertEqual(self.m["effaces"], [])

    def test_refus_de_radarr_non_compte(self):
        self.m["refuse"] = True
        self.assertIn("Terminé : 0 film(s)", self.lancer())

    def test_etiquette_classique_absente_recreee(self):
        self.m["tags"].clear(); self.m["films"] = [film(4, "Chef-d'œuvre", 8.7, 20000), film(2, "Jamais vu")]
        self.lancer(); self.assertEqual(self.m["effaces"], [2]); self.assertEqual(self.m["films"][0]["tags"], [7])

    def test_reprise_des_listes_ratee_retentee(self):
        self.m["listes"] = [{"id": 5, "name": "Blockbusters A", "enableAuto": False}, {"id": 6, "name": "Blockbusters B", "enableAuto": False}]
        self.m["put_refuse"] = [6]; pause = os.path.join(self.d, "reglages", "listes-en-pause")
        with open(pause, "w") as f: f.write("5\n6\n9\n")   # 9 : liste effacée de Radarr
        self.lancer()
        with open(pause) as f: self.assertEqual(f.read().split(), ["6"])
        self.m["put_refuse"] = []; self.lancer(); self.assertFalse(os.path.exists(pause))


if __name__ == "__main__":
    unittest.main()

#!/usr/bin/env python3
"""Chasse à la demande du Turbo : petits torrents très attendus, dans la limite du jour (Prowlarr et qBittorrent simulés)."""
import io, json, os, sys, tempfile, unittest, urllib.request
from unittest import mock

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
A = '<a:attr xmlns:a="x" name="{}" value="{}"/>'


def item(nom, sources, attendent, go):
    return (f"<item><title>{nom}</title><guid>{nom}</guid><size>{int(go * 1e9)}</size><link>http://gluetun:9696/dl/{nom}</link>"
            + A.format("seeders", sources) + A.format("peers", 2 * sources + attendent) + "</item>").replace("<a:attr", "<attr").replace(' xmlns:a="x"', "")


FLUX = "<rss>" + "".join([item("demande", 1, 30, 2), item("moyen", 4, 12, 3), item("peu-attendu", 1, 3, 1),
                          item("trop-de-sources", 9, 90, 1), item("trop-gros", 1, 50, 40), item("hors-budget", 2, 9, 9)]) + "</rss>"


class Chasse(unittest.TestCase):
    def lancer(self, budget, torrents=()):
        ajoutes = []

        def ouvrir(req, timeout=0):
            u = req.full_url
            if u.endswith("/torrents/info"): r = json.dumps(list(torrents))
            elif u.endswith("/api/v1/indexer"): r = json.dumps([{"id": 1, "enable": True, "definitionName": "c411"}])
            elif "t=search" in u: r = FLUX
            elif "/dl/" in u: r = "d" + u.rsplit("/", 1)[1]
            else:
                ajoutes.append(req.data.decode()); r = "Ok."
            return io.BytesIO(r.encode())

        with tempfile.TemporaryDirectory() as d:
            env = os.path.join(d, "env")
            with open(env, "w") as f: f.write("PROWLARR_API_KEY=x\n")
            with open(os.path.join(RACINE, "outils", "scripts", "c411-varie.py"), encoding="utf-8") as f:
                code = f.read().replace("__ENV__", env).replace("__BASE__/debit/c411-varie.json", os.path.join(d, "etat.json"))
            with mock.patch.object(sys, "argv", ["c", "1.2.3.4", "chasse", str(budget), "false"]), \
                    mock.patch.object(urllib.request, "urlopen", ouvrir), mock.patch("time.sleep"), mock.patch("builtins.print"):
                exec(compile(code, "c411-varie.py", "exec"), {"__name__": "__main__"})
        return [c.split("\r\n\r\nd", 1)[1].split("\r\n")[0] for c in ajoutes]

    def test_plus_demandes_dans_le_budget(self):
        self.assertEqual(self.lancer(10), ["demande", "moyen"])

    def test_budget_du_jour_deja_pris(self):
        self.assertEqual(self.lancer(5, [{"name": "x", "category": "chasse", "size": 5 * 10**9, "added_on": 4e9, "downloaded": 0, "uploaded": 0}]), [])


if __name__ == "__main__": unittest.main()

#!/usr/bin/env python3
"""Chasse à la demande : petits torrents très attendus, dans la limite du jour (Prowlarr et qBittorrent simulés)."""
import io, json, os, subprocess, sys, tempfile, time, unittest, urllib.request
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


ECHEANCE = r'''
set -euo pipefail
eval "$(sed -n '/^chasse_fin()/,/^}/p' "$1/etapes/01-config.sh"; sed -n '/^chasse_echue()/,/^}/p' "$1/outils/scripts/partage-ratio.sh" | sed "s|__BASE__|$2|g")"
log() { :; }
mkdir -p "$2/debit" "$2/reglages/demandes"
a=$(chasse_fin "" 3 "$2/etat"); [[ $(chasse_fin "" 3 "$2/etat") == "$a" ]] && (( a > $3 + 10000 )) && echo duree
[[ $(chasse_fin "" toujours "$2/etat") == 0 ]] && echo sans-limite
CHASSE=10 CHASSE_FIN=0; chasse_echue; echo "$CHASSE"
CHASSE_FIN=$(chasse_fin 2001-01-01T09:00 toujours "$2/etat"); chasse_echue; echo "$CHASSE"
cat "$2/reglages/demandes/chasse-fin.json"; rm "$2/reglages/demandes/chasse-fin.json"
chasse_echue; [[ -e "$2/reglages/demandes/chasse-fin.json" ]] || echo une-seule-demande
'''


class Echeance(unittest.TestCase):
    def test_duree_date_et_arret(self):
        with tempfile.TemporaryDirectory() as d:
            r = subprocess.run(["bash", "-c", ECHEANCE, "c", RACINE, d, str(int(time.time()))], capture_output=True, text=True)
        self.assertEqual(r.stdout.split("\n")[:-1], ["duree", "sans-limite", "10", "0",
                         '{"retirer":["CHASSE_DEMANDE_GO","CHASSE_DUREE","CHASSE_JUSQUA"]}', "une-seule-demande"], r.stderr)


if __name__ == "__main__": unittest.main()

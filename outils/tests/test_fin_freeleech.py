#!/usr/bin/env python3
"""Fin d'un freeleech C411 : les torrents gratuits pas finis sont mis en pause, puis repris au suivant
(qBittorrent est simulé)."""
import json, os, subprocess, tempfile, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
CONTROLE = r'''
set -euo pipefail
PROFIL_C411=$2 QB=http://qb FL_M=$3
log() { :; }
qb() { echo "${@: -1} ${@: -2:1}" >&2; }
eval "$(sed -n '/^fin_freeleech() {/,/^fin_freeleech$/p' "$1/outils/scripts/partage-ratio.sh")"
'''
T = lambda h, **k: {"hash": h, "category": "freeleech", "progress": 0.5, "state": "downloading", "tags": "c411-varie, gratuit-films", **k}
LISTE = [T("a"), T("fini", progress=1), T("autre", category="radarr"), T("flux", tags="autobrr"),
         T("auto", tags="gratuit-films", tracker="https://tk.c411.tw/x"), T("tl", tags="autobrr", tracker="https://tracker.torrentleech.org/x"),
         T("attente", state="stoppedDL", tags="c411-varie, freeleech-attente")]


class FinFreeleech(unittest.TestCase):
    def appels(self, profil, actif=True):
        with tempfile.TemporaryDirectory() as d:
            p, m = os.path.join(d, "profil.json"), os.path.join(d, "actif")
            with open(p, "w") as f: json.dump(profil, f)
            if actif: open(m, "w").close()
            r = subprocess.run(["bash", "-c", CONTROLE, "c", RACINE, p, m], env={**os.environ, "list": json.dumps(LISTE)}, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            self.marque = os.path.exists(m)
            return r.stderr.split("\n")[:-1]

    def test_termine(self):
        self.assertEqual(self.appels({"etat": "ok", "freeleech": False}),
                         ["http://qb/torrents/stop hashes=a|auto", "http://qb/torrents/addTags hashes=a|auto&tags=freeleech-attente"])
        self.assertFalse(self.marque)

    def test_une_seule_fois(self):
        self.assertEqual(self.appels({"etat": "ok", "freeleech": False}, actif=False), [])

    def test_revenu(self):
        self.assertEqual(self.appels({"etat": "ok", "freeleech": True}, actif=False),
                         ["http://qb/torrents/start hashes=attente", "http://qb/torrents/removeTags hashes=attente&tags=freeleech-attente"])
        self.assertTrue(self.marque)

    def test_compte_illisible(self):
        self.assertEqual(self.appels({"etat": "injoignable", "freeleech": False}), [])
        self.assertTrue(self.marque)

if __name__ == "__main__": unittest.main()

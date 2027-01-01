#!/usr/bin/env python3
"""Retrait des torrents gratuits et du partage croisé : finis, ou restés incomplets 2 jours (sous « set -u »)."""
import json, os, subprocess, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
CONTROLE = r'''
set -uo pipefail
gf="" fini='(.progress == 1 and (.state | test("^(stopped|paused)")))'
eval "$(sed -n '/^vieux=\$(( /,/^h=\$(jq /p' "$1/outils/scripts/partage-ratio.sh" | sed 's/__BASE__//g')"
echo "$h"
'''
T = lambda h, **k: {"hash": h, "category": "freeleech", "progress": 0.5, "state": "stalledDL", "added_on": 0, "seeding_time": 0, "mn": 0, **k}


class Retrait(unittest.TestCase):
    def test_incomplets_anciens(self):
        liste = [T("vieux"), T("chasse", category="chasse"), T("recent", added_on=4 * 10**9), T("radarr", category="radarr")]
        r = subprocess.run(["bash", "-c", CONTROLE, "c", RACINE], env={**os.environ, "list": json.dumps(liste)}, capture_output=True, text=True)
        self.assertEqual((r.stdout.strip(), r.stderr), ("vieux|chasse", ""))


if __name__ == "__main__": unittest.main()

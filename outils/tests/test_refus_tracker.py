#!/usr/bin/env python3
"""Refus d'un tracker privé : un torrent retiré du site ne doit pas passer pour un refus du compte (qBittorrent et
le tracker sont simulés)."""
import os, subprocess, tempfile, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
CONTROLE = r'''
set -uo pipefail
REFUS=$2/refus.txt port=6881 QB=http://qb list='[{"hash":"aa","private":true,"progress":0.5,"state":"stalledDL","tags":""},{"hash":"bb","private":true,"progress":0.5,"state":"stalledDL","tags":""}]'
touch "$REFUS"
log() { :; }
qb() { echo '[{"url":"https://t.example/announce","status":4}]'; }
podman() { local u=${@: -1}; [[ "$u" == *event=stopped ]] && return 0; [[ "$u" == *info_hash=%aa* ]] && printf 'd14:failure reason%d:%se' "${#A}" "$A" || printf 'd14:failure reason%d:%se' "${#B}" "$B"; }
eval "$(sed -n '/^declare -A vu=()/,/^done < <(/p' "$1/outils/scripts/partage-ratio.sh")"
'''


class Refus(unittest.TestCase):
    def lire(self, a, b):
        with tempfile.TemporaryDirectory() as d:
            r = subprocess.run(["bash", "-c", CONTROLE, "c", RACINE, d], env={**os.environ, "A": a, "B": b}, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            with open(os.path.join(d, "refus.txt")) as f: return f.read()

    def test_torrent_retire_ignore(self):
        for motif in ("Torrent removed: dead torrent", "unregistered torrent", "Torrent not found"):
            self.assertEqual(self.lire(motif, motif), "", motif)

    def test_refus_du_compte_vu_malgre_un_torrent_retire(self):
        self.assertIn("Download disabled: ratio too low", self.lire("Torrent removed: dead torrent", "Download disabled: ratio too low"))


if __name__ == "__main__": unittest.main()

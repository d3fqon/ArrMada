#!/usr/bin/env python3
"""Chiffres du profil TorrentLeech : les milliers peuvent être séparés par une virgule, un point, une apostrophe ou un espace."""
import os, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
with open(os.path.join(RACINE, "outils", "scripts", "torrentleech-profil.py"), encoding="utf-8") as f:
    M = {"__name__": "lecture"}
    exec(compile(f.read(), "t.py", "exec"), M)


class Nombres(unittest.TestCase):
    def test_points(self):
        for brut, attendu in (("2'878.83", 2878.83), ("2&#039;878.83", 2878.83), ("2 878,83", 2878.83), ("2,149.75", 2149.75), ("2.149,75", 2149.75), ("468", 468.0)):
            self.assertEqual(M["nombre"](r'class="p">\s*([\d.,]+)', f'<span class="p">{brut}</span>'), attendu, brut)

    def test_octets(self):
        self.assertEqual(M["octets"]("1'024.50 GB"), 1024500000000)
        self.assertEqual(M["octets"]("257.66 GB"), 257660000000)


if __name__ == "__main__": unittest.main()

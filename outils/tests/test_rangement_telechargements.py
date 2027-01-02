#!/usr/bin/env python3
"""Téléchargements rangés par catégorie : des raccourcis seulement, aucun fichier déplacé ni supprimé."""
import os, tempfile, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")


class Rangement(unittest.TestCase):
    def test_raccourcis_par_categorie(self):
        with tempfile.TemporaryDirectory() as dl:
            for f in ("Un.Film.mkv", "Serie.S01E02.mkv", "Album/piste.flac", "freeleech/Jeu/setup.bin", "freeleech/Encours/x.mkv", "cross-seed/y.mkv"):
                os.makedirs(os.path.dirname(os.path.join(dl, f)), exist_ok=True)
                open(os.path.join(dl, f), "w").close()
            with open(os.path.join(RACINE, "outils", "scripts", "telechargements-rangement.py"), encoding="utf-8") as f:
                code = f.read().replace('"__DL__"', repr(dl)).replace('"__L__"', '"fr"')
            m = {"__name__": "rangement"}
            exec(compile(code, "r.py", "exec"), m)
            t = lambda p, **k: {"content_path": "/data/downloads/" + p, "progress": 1, "tags": "", "category": "", **k}
            liste = [t("freeleech/Jeu", tags="c411-varie, gratuit-jeux"), t("freeleech/Encours", progress=0.5)]
            m["ranger"](liste)
            vus = lambda: sorted(os.path.relpath(os.path.join(r, n), os.path.join(dl, "_Rangé")) for r, ds, fs in os.walk(os.path.join(dl, "_Rangé"))
                                 for n in ds + fs if os.path.islink(os.path.join(r, n)))
            self.assertEqual(vus(), ["Films/Un.Film.mkv", "Jeux/Jeu", "Musique/Album", "Séries/Serie.S01E02.mkv"])
            self.assertTrue(os.path.exists(os.path.join(dl, "_Rangé", "Jeux", "Jeu", "setup.bin")))
            os.remove(os.path.join(dl, "Un.Film.mkv"))
            m["ranger"](liste)
            self.assertNotIn("Films/Un.Film.mkv", vus())
            self.assertFalse(os.path.exists(os.path.join(dl, "_Rangé", "Films")))
            self.assertTrue(os.path.exists(os.path.join(dl, "Album", "piste.flac")))


if __name__ == "__main__": unittest.main()

#!/usr/bin/env python3
"""Livres rangés par auteur : un seul dossier, quelle que soit l'écriture du nom."""
import json, os, re, subprocess, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
with open(os.path.join(RACINE, "outils", "scripts", "livres-rangement.sh"), encoding="utf-8") as f:
    SCRIPT = f.read()
FILTRE = re.search(r"voulus=\$\(jq -r --argjson r \"\$REGLES\" '\n(.*?)' <<<\"\$livres\"\)", SCRIPT, re.S).group(1)


class Auteurs(unittest.TestCase):
    def test_un_dossier_par_auteur(self):
        noms = {"Guillaume Musso": "Guillaume Musso", "Musso, Guillaume": "Guillaume Musso", "Joël Dicker": "Joël Dicker",
                "Dicker": "Joël Dicker", "Dicker, Joël": "Joël Dicker", "Joël Dicker, Chris Harper": "Joël Dicker",
                "Virginie Grimaldi": "Virginie Grimaldi", "Virginie, Grimaldi": "Virginie Grimaldi",
                "Da Costa, Mélissa": "Mélissa Da Costa", "Annie Ernaux, Marc Marie, Alison L. Strayer - translator": "Annie Ernaux",
                "Voltaire": "Voltaire", "Jules Verne & Autre": "Jules Verne"}
        livres = [{"id": i, "title": str(i), "authors": a, "tags": ["Romans"], "formats": [f"/calibre-library/{i}.epub"]} for i, a in enumerate(noms)]
        r = subprocess.run(["jq", "-r", "--argjson", "r", '[["Romans","x"]]', FILTRE], input=json.dumps(livres), capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        vus = {int(l.split("\t")[0].split(".")[0]): l.split("\t")[1].split("/")[1] for l in r.stdout.splitlines()}
        self.assertEqual({a: vus[i] for i, a in enumerate(noms)}, noms)


if __name__ == "__main__": unittest.main()

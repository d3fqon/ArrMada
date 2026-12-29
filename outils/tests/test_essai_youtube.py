#!/usr/bin/env python3
"""Tests complets : YouTube n'est interrogé qu'une fois par jour au plus, et plus du tout après un essai réussi tant que
MeTube et Invidious n'ont pas changé (rien n'est vraiment interrogé ici)."""
import os, subprocess, tempfile, time, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
BANC = r'''
set -Eeuo pipefail
cd "$1"; . <(sed -n '/^ecrire_fichier()/,/^}/p' lib/utilitaires.sh); . etapes/16-tests.sh
E2E_YOUTUBE_ETAT=$2 LIGHT=$3
log() { echo "log $*"; }; warn() { echo "warn $*"; }
user_podman() { echo "$IMAGES"; [[ "$IMAGES" != absentes ]]; }
e2e_invidious() { echo INTERROGE-invidious; if [[ "$RESULTAT" == OK ]]; then e2e_ok x; else e2e_ko x; fi; }
e2e_metube() { echo INTERROGE-metube; [[ "$RESULTAT" != coupe ]] || exit 9; e2e_ok y; }
E2E_RESULTS=(KO)   # un échec d'un autre test ne doit pas compter
e2e_youtube
'''


class EssaiYouTube(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(); self.etat = os.path.join(self.tmp.name, "essai-youtube")

    def tearDown(self): self.tmp.cleanup()

    def lancer(self, resultat="OK", images="v1", leger="false", code=0):
        r = subprocess.run(["bash", "-c", BANC, "banc", RACINE, self.etat, leger], capture_output=True, text=True,
                           env={**os.environ, "RESULTAT": resultat, "IMAGES": images})
        self.assertEqual(r.returncode, code, r.stdout + r.stderr)
        return r.stdout.count("INTERROGE")

    def vieillir(self, secondes):
        with open(self.etat) as f: _, reste = f.read().split(" ", 1)
        with open(self.etat, "w") as f: f.write(f"{int(time.time()) - secondes} {reste}")

    def test_reussi_vaut_pour_la_suite(self):
        self.assertEqual(self.lancer(), 2)
        self.assertEqual(self.lancer(), 0)
        self.vieillir(40 * 86400); self.assertEqual(self.lancer(), 0)

    def test_reussi_puis_nouvelle_version(self):
        self.lancer()
        self.assertEqual(self.lancer(images="v2"), 0)   # le même jour : jamais deux essais
        self.vieillir(86401); self.assertEqual(self.lancer(images="v2"), 2)

    def test_echoue_un_essai_par_jour(self):
        self.assertEqual(self.lancer("KO"), 2)
        self.vieillir(86000); self.assertEqual(self.lancer("KO"), 0)
        self.vieillir(86401); self.assertEqual(self.lancer("KO"), 2)

    def test_interrompu_compte_comme_un_essai(self):
        self.lancer("coupe", code=9)
        self.assertEqual(self.lancer(), 0)

    def test_version_legere_sans_invidious(self): self.assertEqual(self.lancer(leger="true"), 1)

    def test_images_inconnues_ou_etat_illisible(self):
        self.lancer(images="absentes"); self.vieillir(86401)
        self.assertEqual(self.lancer(images="absentes"), 2)
        with open(self.etat, "w") as f: f.write("n'importe quoi")
        self.assertEqual(self.lancer(), 2)
        self.vieillir(-9999); self.assertEqual(self.lancer(), 2)   # horloge reculée


if __name__ == "__main__": unittest.main()

#!/usr/bin/env python3
"""Paliers des torrents gratuits et de qBittorrent : valeurs, Turbo, petite ligne, réglages faits à la main respectés
(qBittorrent est simulé)."""
import json, os, subprocess, tempfile, time, unittest

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
USINE = {"max_active_downloads": 3, "max_active_uploads": 3, "max_active_torrents": 5,
         "max_connec": 500, "max_connec_per_torrent": 100, "max_uploads": 20, "max_uploads_per_torrent": 4}

PALIERS = r'''
set -Eeuo pipefail
cd "$1"
eval "$(sed -n '/^freeleech_palier()/,/^}/p; /^qbit_palier()/,/^}/p' etapes/01-config.sh)"
PARTAGE_DISQUES_GO=$2
freeleech_palier "$3"; qbit_palier "$3"
'''

FILE = r'''
set -uo pipefail
eval "$(sed -n '/^file_attente()/,/^}/p' "$1/outils/scripts/debit-auto.sh")"
DIR=$2 QB=http://qb cap_d=$3 cap_u=$4 PALIER=$5 QBIT=$6
log() { :; }
qb() {
  local a; for a in "$@"; do [[ "$a" == json=* ]] && { jq -c -s '.[0] + .[1]' "$DIR/prefs" <(echo "${a#json=}") > "$DIR/n" && mv "$DIR/n" "$DIR/prefs"; return 0; }; done
  cat "$DIR/prefs"
}
file_attente
'''

NUIT = r'''
set -uo pipefail
eval "$(sed -n '/^file_attente()/,/^}/p; /^nuit_turbo()/,/^}/p; /^turbo_de_nuit()/,/^}/p; /^dans_plage()/,/^}/p' "$1/outils/scripts/debit-auto.sh")"
DIR=$2 QB=http://qb cap_d=600 cap_u=600 PALIER=normal QBIT=$3 NUIT=$4 h=$5 petite=$6 CREUSES=1-8 QBIT_NUIT=$7 TURBO_FIN=${8:-0}
log() { :; }
qb() {
  local a; for a in "$@"; do [[ "$a" == json=* ]] && { jq -c -s '.[0] + .[1]' "$DIR/prefs" <(echo "${a#json=}") > "$DIR/n" && mv "$DIR/n" "$DIR/prefs"; return 0; }; done
  cat "$DIR/prefs"
}
turbo_de_nuit || file_attente
'''

ECHEANCE = r'''
set -euo pipefail
eval "$(sed -n '/^turbo_echeance()/,/^}/p; /^turbo_fin()/,/^}/p' "$1/etapes/01-config.sh"; sed -n '/^turbo_echu()/,/^}/p' "$1/outils/scripts/debit-auto.sh")"
e=$2/etat now=$(date +%s)
a=$(turbo_echeance 48 "$e"); (( a >= now + 48 * 3600 )) && echo 48h
sleep 1; [[ $(turbo_echeance 48 "$e") == "$a" ]] && echo gardée
(( $(turbo_echeance 3 "$e") < a )) && echo nouvelle
echo "3 $(( now - 5 ))" > "$e"; [[ $(turbo_echeance 3 "$e") == 0 ]] && echo échue
turbo_echeance non "$e"
d=$(date -d @$(( now + 7200 )) +%Y-%m-%dT%H:%M); f=$(turbo_fin "$d" non "$e"); (( f > now + 7000 && f <= now + 7200 )) && echo date
[[ $(turbo_fin 2001-01-01T09:00 non "$e") == 0 ]] && echo passée
DIR=$2 DEMANDES=$2 TURBO_FIN=$(( now - 5 )); log() { :; }
turbo_echu; [[ $(cat "$2/turbo-fin.json") == '{"retirer":["TURBO_DUREE","TURBO_JUSQUA"]}' ]]; rm "$2/turbo-fin.json"
turbo_echu; [[ -e "$2/turbo-fin.json" ]] || echo 1-demande
'''


def paliers(disques, nom):
    r = subprocess.run(["bash", "-c", PALIERS, "p", RACINE, str(disques), nom], capture_output=True, text=True, check=True)
    gratuits, qbit = r.stdout.split("\n")[:2]
    return [int(x) for x in gratuits.split()], qbit


class Paliers(unittest.TestCase):
    def test_turbo(self):
        self.assertEqual(paliers(67817, "turbo")[0], [20000, 100, 200])   # borné au maximum de la page Réglages
        self.assertEqual(paliers(4000, "turbo")[0], [1200, 100, 200])
        self.assertEqual(paliers(67817, "maximum")[0], [5080, 40, 60])


class LimitesQbittorrent(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(); self.d = self.tmp.name
        self.ecrire(USINE)

    def tearDown(self): self.tmp.cleanup()

    def ecrire(self, v):
        with open(os.path.join(self.d, "prefs"), "w") as f: json.dump(v, f)

    def appliquer(self, palier, qbit=None, cap=(600, 600)):
        qbit = qbit or paliers(8000, palier)[1]
        r = subprocess.run(["bash", "-c", FILE, "f", RACINE, self.d, str(cap[0]), str(cap[1]), palier, qbit], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        with open(os.path.join(self.d, "prefs")) as f: return json.load(f)

    def test_valeurs_d_usine_remplacees(self):
        p = self.appliquer("maximum")
        self.assertEqual((p["max_uploads"], p["max_active_uploads"], p["max_connec"]), (150, 100, 800))

    def test_reglage_a_la_main_garde_tant_que_le_palier_ne_change_pas(self):
        p = self.appliquer("normal")
        p["max_uploads"] = 33; self.ecrire(p)
        self.assertEqual(self.appliquer("normal")["max_uploads"], 33)
        self.assertEqual(self.appliquer("normal")["max_uploads"], 33)
        self.assertEqual(self.appliquer("turbo")["max_uploads"], 500)

    def test_deja_regle_a_la_main_avant_la_mise_a_jour(self):
        self.ecrire({**USINE, "max_uploads": 7, "max_active_downloads": 12})
        p = self.appliquer("maximum")
        self.assertEqual((p["max_uploads"], p["max_active_downloads"]), (7, 12))

    def test_petite_ligne_sauf_turbo(self):
        p = self.appliquer("maximum", cap=(20, 2))
        self.assertEqual((p["max_active_downloads"], p["max_uploads"]), (2, 10))
        p = self.appliquer("turbo", cap=(20, 2))
        self.assertEqual((p["max_active_downloads"], p["max_uploads"]), (40, 500))

    def test_sur_mesure_pas_rabaisse(self):
        self.assertEqual(self.appliquer("sur_mesure", "9 9 18 250 60 70 6", cap=(20, 2))["max_uploads"], 70)

    def heure(self, h, nuit="auto", petite=0, fin=0):
        r = subprocess.run(["bash", "-c", NUIT, "n", RACINE, self.d, paliers(8000, "normal")[1], nuit, str(h), str(petite), paliers(8000, "turbo")[1], str(fin)], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        with open(os.path.join(self.d, "prefs")) as f: return json.load(f)

    def test_turbo_la_nuit_puis_limites_du_jour(self):
        p = self.heure(14); p["max_uploads"] = 33; self.ecrire(p)   # retouche faite dans la journée
        for h in (2, 3):
            p = self.heure(h)
            self.assertEqual((p["max_uploads"], p["max_active_downloads"]), (500, 40))
        p = self.heure(9)
        self.assertEqual((p["max_uploads"], p["max_active_downloads"]), (33, 5))
        self.assertEqual(self.heure(10)["max_uploads"], 33)

    def test_pas_de_turbo_de_nuit_sur_petite_ligne_ni_coupe(self):
        self.assertEqual(self.heure(2, petite=1)["max_uploads"], 40)
        self.assertEqual(self.heure(2, nuit="false")["max_uploads"], 40)
        self.assertEqual(self.heure(2, nuit="true", petite=1)["max_uploads"], 500)
        self.assertEqual(self.heure(2, nuit="false")["max_uploads"], 40)   # coupé en pleine nuit : limites du jour remises

    def test_turbo_temporaire_puis_reglages_d_avant(self):
        p = self.heure(14); p["max_uploads"] = 33; self.ecrire(p)
        p = self.heure(14, nuit="false", petite=1, fin=int(time.time()) + 600)
        self.assertEqual(p["max_uploads"], 500)   # à toute heure, même sur une petite ligne
        self.assertEqual(self.heure(14, fin=int(time.time()) - 1)["max_uploads"], 33)

    def test_echeance_et_demande_de_retour(self):
        r = subprocess.run(["bash", "-c", ECHEANCE, "e", RACINE, self.d], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertEqual(r.stdout.split(), ["48h", "gardée", "nouvelle", "échue", "0", "date", "passée", "1-demande"])


if __name__ == "__main__": unittest.main()

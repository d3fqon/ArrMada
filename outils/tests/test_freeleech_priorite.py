#!/usr/bin/env python3
"""Priorité aux trackers en freeleech : détection, mise à l'écart des autres, retour exact à l'état d'avant."""
import importlib.util, os, unittest

chemin = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scripts", "freeleech-priorite.py")
spec = importlib.util.spec_from_file_location("fp", chemin)
fp = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fp)

PAUSE = 9
IDX = [{"id": 1, "name": "A", "privacy": "private", "enable": True, "priority": 40, "appProfileId": 1},
       {"id": 2, "name": "B", "privacy": "private", "enable": True, "priority": 40, "appProfileId": 1},
       {"id": 3, "name": "Public", "privacy": "public", "enable": True, "priority": 25, "appProfileId": 1}]


def appliquer(indexeurs, changer):
    return [{**i, **changer.get(str(i["id"]), {})} for i in indexeurs]


def flux(gratuits, total):
    item = '<item><t:attr xmlns:t="u" name="downloadvolumefactor" value="{}"/></item>'
    return "<rss>" + "".join(item.format(0 if n < gratuits else 1) for n in range(total)) + "</rss>"


class Freeleech(unittest.TestCase):
    def test_detection(self):
        self.assertTrue(fp.tout_gratuit(flux(30, 30)))
        self.assertFalse(fp.tout_gratuit(flux(12, 30)))   # quelques torrents gratuits : pas un freeleech
        self.assertFalse(fp.tout_gratuit(flux(5, 5)))     # trop peu pour le dire

    def test_priorite_puis_retour(self):
        changer, avant, ecartes = fp.plan(IDX, [1], "auto", False, {}, set(), PAUSE, 1)
        self.assertEqual((changer["1"]["priority"], changer["2"]["priority"], ecartes), (1, 50, []))
        self.assertNotIn("3", changer)
        apres = appliquer(IDX, changer)
        changer, avant, _ = fp.plan(apres, [], "auto", False, avant, set(), PAUSE, 1)
        self.assertEqual((appliquer(apres, changer), avant), (IDX, {}))

    def test_turbo_et_exclusif(self):
        changer, avant, ecartes = fp.plan(IDX, [1], "auto", True, {}, set(), PAUSE, 1)
        self.assertEqual((ecartes, changer["2"]["appProfileId"]), (["B"], PAUSE))
        self.assertEqual(fp.plan(IDX, [1], "exclusif", False, {}, set(), PAUSE, 1)[2], ["B", "Public"])
        apres = appliquer(IDX, changer)   # le 2e passe aussi en freeleech : les deux devant, plus rien d'écarté
        changer, avant, ecartes = fp.plan(apres, [1, 2], "auto", True, avant, set(), PAUSE, 1)
        self.assertEqual(([i["priority"] for i in appliquer(apres, changer)[:2]], ecartes), ([1, 1], []))
        self.assertEqual(appliquer(apres, changer)[1]["appProfileId"], 1)

    def test_tracker_bloque_intouche(self):
        changer = fp.plan(IDX, [1], "exclusif", True, {}, {"2"}, PAUSE, 1)[0]
        self.assertNotIn("2", changer)

    def test_etat_perdu(self):
        reste = [{**IDX[1], "appProfileId": PAUSE}]
        self.assertEqual(fp.plan(reste, [], "auto", False, {}, set(), PAUSE, 1)[0]["2"]["appProfileId"], 1)


if __name__ == "__main__": unittest.main()

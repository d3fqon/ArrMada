#!/usr/bin/env python3
# Généré par __SCRIPT__ : priorité aux trackers privés en freeleech (FREELEECH_PRIORITE), lancé par partage-ratio.sh
# toutes les 15 min. C411 : lu par son API (c411-profil.json) ; les autres : presque tous leurs derniers torrents sont
# gratuits. Pendant un freeleech, ces trackers passent devant dans Prowlarr ; les autres trackers privés reculent et, en
# Turbo (ou « exclusif » : tous les autres), ne sont plus interrogés que par une recherche à la main. Priorités et profils
# d'avant sont remis dès la fin. Rien n'est écarté si le tracker en freeleech est bloqué ou en panne.
import json, os, time, urllib.request
import xml.etree.ElementTree as ET

BASE, ENV = "__BASE__", "__ENV__"
MODE, TURBO = "__MODE__", "__TURBO__" == "true"
P = "http://127.0.0.1:9696"
ETAT, VU = BASE + "/debit/freeleech-priorite.json", BASE + "/reglages/freeleech-priorite.json"
PAUSE, PAUSE_RATIO = "ArrMada freeleech", "ArrMada ratio en pause"
MINIMUM, PART = 20, 0.9   # au moins 20 torrents récents, dont 90 % gratuits : freeleech de tout le site


def log(m):
    print(f"[freeleech-priorite] {m}", flush=True)


def lire_json(chemin, defaut):
    try:
        with open(chemin, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return defaut


def ecrire(chemin, v):
    with open(chemin + ".tmp", "w", encoding="utf-8") as f:
        json.dump(v, f, ensure_ascii=False)
    os.replace(chemin + ".tmp", chemin)


def tout_gratuit(xml):
    facteurs = [next((x.get("value") for x in it if x.tag.endswith("attr") and x.get("name") == "downloadvolumefactor"), "1")
                for it in ET.fromstring(xml).iter("item")]
    return len(facteurs) >= MINIMUM and sum(float(f) == 0 for f in facteurs) >= PART * len(facteurs)


def plan(indexeurs, gratuits, mode, turbo, avant, intouchables, pause, defaut):
    """(changements {id: {priority, appProfileId}}, valeurs d'avant à retenir, noms mis de côté)."""
    changer, retenir, ecartes = {}, {}, []
    for i in indexeurs:
        n = str(i["id"])
        if n in intouchables:   # bloqué par la protection du ratio : on n'y touche pas, on se souvient
            if n in avant:
                retenir[n] = avant[n]
            continue
        actuel = {"priority": i.get("priority", 25), "appProfileId": i.get("appProfileId", defaut)}
        base = avant.get(n) or {**actuel, "appProfileId": defaut if actuel["appProfileId"] == pause else actuel["appProfileId"]}
        voulu = dict(base)
        if gratuits and mode != "false" and i.get("enable"):
            prive = i.get("privacy") != "public"
            if i["id"] in gratuits:
                voulu["priority"] = 1
            else:
                if prive:
                    voulu["priority"] = 50
                if mode == "exclusif" or (mode == "auto" and turbo and prive):
                    voulu["appProfileId"] = pause
                    ecartes.append(i["name"])
        if voulu != actuel:
            changer[n] = voulu
        if voulu != base:
            retenir[n] = base
    return changer, retenir, ecartes


def main():
    with open(ENV, encoding="utf-8") as f:
        cle = next((l.split("=", 1)[1].strip().strip('"') for l in f if l.startswith("PROWLARR_API_KEY=")), "")

    def prowlarr(chemin, corps=None, methode=None):
        r = urllib.request.Request(P + chemin, data=None if corps is None else json.dumps(corps).encode(), method=methode,
                                   headers={"X-Api-Key": cle, "Content-Type": "application/json"})
        with urllib.request.urlopen(r, timeout=90) as x:
            return x.read()

    etat = lire_json(ETAT, {})
    avant, vus = etat.get("avant", {}), etat.get("freeleech", [])
    if not cle or (MODE == "false" and not avant):
        return
    indexeurs = json.loads(prowlarr("/api/v1/indexer"))
    profils = json.loads(prowlarr("/api/v1/appprofile"))
    pause = next((p["id"] for p in profils if p["name"] == PAUSE), None)
    defaut = min(p["id"] for p in profils if p["name"] not in (PAUSE, PAUSE_RATIO))
    ratio = next((p["id"] for p in profils if p["name"] == PAUSE_RATIO), None)
    try:
        with open(BASE + "/debit/ratio-garde.txt", encoding="utf-8") as f:
            intouchables = {l.split("\t")[0] for l in f if l.strip()}
    except OSError:
        intouchables = set()
    intouchables |= {str(i["id"]) for i in indexeurs if ratio and i.get("appProfileId") == ratio}
    en_panne = {s["indexerId"] for s in json.loads(prowlarr("/api/v1/indexerstatus")) if s.get("disabledTill")}

    gratuits = []
    for i in indexeurs if MODE != "false" else []:
        if not i.get("enable") or i.get("privacy") != "private" or str(i["id"]) in intouchables:
            continue
        if str(i.get("definitionName", "")).lower() == "c411":
            c = lire_json(BASE + "/reglages/c411-profil.json", {})
            ok = c.get("etat") == "ok" or (c.get("etat") in ("injoignable", "erreur") and c.get("maj", 0) > time.time() - 7200)
            if ok and c.get("freeleech") and c.get("dl_permis", True):
                gratuits.append(i["id"])
            continue
        try:
            if tout_gratuit(prowlarr(f"/{i['id']}/api?t=search&limit=100")):
                gratuits.append(i["id"])
        except (OSError, ET.ParseError, ValueError):   # pas de réponse : on garde ce qu'on savait
            if i["id"] in vus:
                gratuits.append(i["id"])
    utiles = [n for n in gratuits if n not in en_panne]   # tous en panne : rien n'est écarté en attendant
    if utiles and pause is None:
        pause = json.loads(prowlarr("/api/v1/appprofile", {"name": PAUSE, "enableRss": False, "enableAutomaticSearch": False,
                                                           "enableInteractiveSearch": True, "minimumSeeders": 1}, "POST"))["id"]
    changer, retenir, ecartes = plan(indexeurs, utiles, MODE, TURBO, avant, intouchables, pause, defaut)
    par_id = {str(i["id"]): i for i in indexeurs}
    for n, v in changer.items():
        try:
            prowlarr(f"/api/v1/indexer/{n}?forceSave=true", {**par_id[n], **v}, "PUT")
        except OSError as e:
            log(f"{par_id[n]['name']} : priorité non changée ({type(e).__name__}).")
            retenir.setdefault(n, avant.get(n) or {k: par_id[n].get(k) for k in v})
    noms = [i["name"] for i in indexeurs if i["id"] in utiles]
    ecrire(ETAT, {"avant": retenir, "freeleech": gratuits})
    precedent = lire_json(VU, {})
    ecrire(VU, {"freeleech": noms, "ecartes": ecartes, "maj": int(time.time())})
    if (noms, ecartes) != (precedent.get("freeleech", []), precedent.get("ecartes", [])):
        if noms:
            log(f"Freeleech sur {', '.join(noms)} : prioritaire" + (f" ; mis de côté : {', '.join(ecartes)}." if ecartes else "."))
        else:
            log("Plus de freeleech : priorités d'avant remises.")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError) as e:   # jamais l'adresse (elle porte la clé)
        log(f"passage reporté ({type(e).__name__}).")

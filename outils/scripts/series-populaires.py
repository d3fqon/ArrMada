#!/usr/bin/env python3
# Généré par __SCRIPT__ : séries à succès du moment d'après TVmaze (site public, sans compte), écrites dans
# __SORTIE__ pour la liste Sonarr « Séries à succès ». Journal : journalctl --user -u series-populaires
import datetime, json, os, time, urllib.error, urllib.request
NOTE, POPULARITE, PAR_SEMAINE, ANS = float("__NOTE__"), int("__POP__"), int("__SEMAINE__"), int("__ANS__")
SORTIE, ETAT, ENV = "__SORTIE__", "__ETAT__", "__ENV__"
TAG, PLACE, UNITE, MEDIA, NAS_SEUL, NAS_PLACE = "__TAG__", int("__PLACE__"), "__UNITE__", "__MEDIA__", "__NAS_SEUL__" == "true", int("__NAS_PLACE__" or 0)
MARGE = 20 * 1000 ** 3   # place à prévoir pour une nouvelle série
TYPES = {"Scripted", "Animation", "Documentary"}   # ni jeux, ni télé-réalité, ni talk-shows, ni journaux, ni sport
JOURS_SCAN = 14        # épisodes diffusés ces N derniers jours = séries en cours
JOURS_PROPOSEE = 14    # une série reste proposée à Sonarr N jours, puis plus jamais
UN_JOUR = datetime.timedelta(days=1)


def dire(m):
    print(f"[series-populaires] {m}", flush=True)


def lire(url):
    for _ in range(4):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "ArrMada (serveur multimédia familial)"})
            with urllib.request.urlopen(req, timeout=30) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return []
            time.sleep(10 if e.code == 429 else 3)   # 429 = trop de demandes (20 par 10 s)
        except Exception:
            time.sleep(3)
    raise RuntimeError(url)


def ecrire(chemin, donnees):
    tmp = chemin + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(donnees, f, ensure_ascii=False, indent=1)
    os.replace(tmp, chemin)


aujourdhui = datetime.date.today()
series = {}
try:
    for i in range(1, JOURS_SCAN + 1):
        d = (aujourdhui - i * UN_JOUR).isoformat()
        for chemin in [f"schedule/web?date={d}"] + [f"schedule?country={p}&date={d}" for p in ("US", "GB", "FR")]:
            for ep in lire("https://api.tvmaze.com/" + chemin) or []:
                s = (ep.get("_embedded") or {}).get("show") or ep.get("show")
                if s and s.get("id"):
                    series[s["id"]] = s
            time.sleep(0.6)
except RuntimeError as e:
    dire(f"TVmaze injoignable ({e}) : liste inchangée, nouvel essai demain")
    raise SystemExit(0)

debut = (aujourdhui - ANS * 365 * UN_JOUR).isoformat()


def note(s):
    return (s.get("rating") or {}).get("average") or 0


def retenue(s):
    return (s.get("type") in TYPES and note(s) >= NOTE and (s.get("weight") or 0) >= POPULARITE
            and (s.get("externals") or {}).get("thetvdb") and (s.get("premiered") or "0") >= debut)


candidates = sorted(filter(retenue, series.values()), key=lambda s: (s.get("weight") or 0, note(s)), reverse=True)
try:
    with open(ETAT, encoding="utf-8") as f:
        etat = json.load(f)
except (OSError, ValueError):
    etat = {}
semaine = (aujourdhui - 7 * UN_JOUR).isoformat()
cette_semaine = sum(1 for v in etat.values() if v["date"] > semaine)


def place_series():
    """(place des séries automatiques, plafond), en octets (même calcul que series-menage.py)"""
    cle = next((l.split("=", 1)[1].strip() for l in open(ENV, encoding="utf-8") if l.startswith("SONARR_API_KEY=")), "")
    def sonarr(chemin):
        req = urllib.request.Request("http://127.0.0.1:8989/api/v3" + chemin, headers={"X-Api-Key": cle})
        with urllib.request.urlopen(req, timeout=30) as r:
            return json.load(r)
    tag = next((t["id"] for t in sonarr("/tag") if t["label"] == TAG), None)
    place = sum((s.get("statistics") or {}).get("sizeOnDisk", 0) for s in sonarr("/series") if tag is not None and tag in s.get("tags", []))
    if UNITE == "Go": return place, PLACE * 1000 ** 3
    if NAS_SEUL and NAS_PLACE > 0: total = NAS_PLACE * 1000 ** 3
    else:
        st = os.statvfs(MEDIA); total = st.f_blocks * st.f_frsize
    return place, total * PLACE // 100


try:
    place, plafond = place_series()
    if place + MARGE > plafond:
        dire(f"plafond des séries automatiques presque atteint ({place / 1e9:.0f} Go sur {plafond / 1e9:.0f} Go) : pas de nouvelle série")
        cette_semaine = PAR_SEMAINE
except Exception as e:
    dire(f"Sonarr injoignable ({e}) : pas de nouvelle série aujourd'hui (place inconnue)")
    cette_semaine = PAR_SEMAINE
for s in candidates:
    tvdb = str(s["externals"]["thetvdb"])
    if tvdb in etat:
        continue
    if cette_semaine >= PAR_SEMAINE:
        dire(f"« {s['name']} » et les suivantes attendront (déjà {PAR_SEMAINE} nouvelle(s) cette semaine, ou plus de place)")
        break
    etat[tvdb] = {"date": aujourdhui.isoformat(), "titre": s["name"]}
    cette_semaine += 1
    dire(f"nouvelle : « {s['name']} » ({s.get('premiered', '?')[:4]}, note {note(s)}, popularité {s.get('weight')})")
limite = (aujourdhui - JOURS_PROPOSEE * UN_JOUR).isoformat()
liste = [{"tvdbId": int(k), "title": v["titre"]} for k, v in etat.items() if v["date"] > limite]
ecrire(ETAT, etat)
ecrire(SORTIE, liste)
dire(f"{len(candidates)} série(s) à succès en ce moment ; {len(liste)} proposée(s) à Sonarr")

# Synchro immédiate de Sonarr (sinon à sa prochaine synchro, jusqu'à 6 h plus tard)
try:
    cle = next((l.split("=", 1)[1].strip() for l in open(ENV, encoding="utf-8") if l.startswith("SONARR_API_KEY=")), "")
    req = urllib.request.Request("http://127.0.0.1:8989/api/v3/command", data=b'{"name":"ImportListSync"}', method="POST",
                                 headers={"X-Api-Key": cle, "Content-Type": "application/json"})
    urllib.request.urlopen(req, timeout=30).close()
except Exception as e:
    dire(f"Sonarr injoignable ({e}) : il lira la liste à sa prochaine synchro")

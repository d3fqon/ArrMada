#!/usr/bin/env python3
# Généré par __SCRIPT__ : ménage des séries ajoutées automatiquement (étiquette « __TAG__ » dans Sonarr), toutes les 2 h.
# Les séries demandées (Seerr, ajout à la main) ne sont jamais touchées ; retirer l'étiquette dans Sonarr protège une
# série automatique. Journal : journalctl --user -u series-menage (en __USER__)
#   1. une série jamais commencée (aucun épisode vu, tous profils Jellyfin) au bout de JOURS jours part ;
#   2. place des séries automatiques au-delà du plafond (PLACE en Go ou en % du disque des médias) : les moins
#      regardées partent (jamais commencées d'abord, puis celles abandonnées depuis le plus longtemps) jusqu'à
#      repasser sous 90 % du plafond. Jamais une série regardée ces 14 derniers jours ni arrivée depuis moins de 7 jours.
# Le plafond sert aussi à series-populaires.py : plus de nouvelle série quand il est (presque) atteint.
# « series-menage.py etat » : place, plafond et liste des séries, sans rien supprimer.
import datetime, json, os, sys, urllib.parse, urllib.request
TAG, JOURS, PLACE, UNITE = "__TAG__", int("__JOURS__"), int("__PLACE__"), "__UNITE__"
MENAGE, ESSAI = "__MENAGE__" == "true", "__ESSAI__" == "true"
MEDIA, NAS_SEUL, NAS_PLACE, ENV, ALERTE = "__MEDIA__", "__NAS_SEUL__" == "true", int("__NAS_PLACE__" or 0), "__ENV__", "__ALERTE__"
SONARR, JELLYFIN = "http://127.0.0.1:8989/api/v3", "http://127.0.0.1:8096"
MAX_PAR_PASSAGE, PROTEGE_VUE, PROTEGE_ARRIVEE = 3, 14, 7
GO = 1000 ** 3
maintenant = datetime.datetime.now(datetime.timezone.utc)
cles = {}
for l in open(ENV, encoding="utf-8"):
    k, s, v = l.rstrip("\n").partition("=")
    if s: cles[k] = v


def dire(m):
    print(f"[series-menage] {m}", flush=True)


def api(url, entetes, methode="GET"):
    req = urllib.request.Request(url, method=methode, headers=entetes)
    with urllib.request.urlopen(req, timeout=60) as r:
        corps = r.read()
    return json.loads(corps) if corps else None


def sonarr(chemin, methode="GET"):
    return api(SONARR + chemin, {"X-Api-Key": cles.get("SONARR_API_KEY", "")}, methode)


def jellyfin(chemin, **params):
    return api(f"{JELLYFIN}{chemin}?{urllib.parse.urlencode(params)}",
               {"Authorization": f'MediaBrowser Token="{cles.get("JELLYFIN_API_KEY", "")}"'})


def date(s):
    try: return datetime.datetime.fromisoformat(s.replace("Z", "+00:00"))
    except (AttributeError, ValueError): return None


def jours(d):
    return (maintenant - d).days if d else 10 ** 4


def plafond():
    """Plafond en octets : PLACE Go, ou PLACE % du disque des médias (tout sur le NAS : de la place accordée)."""
    if UNITE == "Go": return PLACE * GO
    if NAS_SEUL and NAS_PLACE > 0: total = NAS_PLACE * GO
    else:
        st = os.statvfs(MEDIA); total = st.f_blocks * st.f_frsize
    return total * PLACE // 100


try:
    tag = next((t["id"] for t in sonarr("/tag") if t["label"] == TAG), None)
    series = [s for s in sonarr("/series") if tag is not None and tag in s.get("tags", [])]
except Exception as e:
    dire(f"Sonarr injoignable ({e}) : nouvel essai au prochain passage"); sys.exit(0)
place = sum((s.get("statistics") or {}).get("sizeOnDisk", 0) for s in series)
limite = plafond()
dire(f"{len(series)} série(s) automatique(s), {place / GO:.1f} Go sur {limite / GO:.0f} Go permis "
     f"({PLACE} {'Go' if UNITE == 'Go' else '% du disque'})")
if not series or (not MENAGE and sys.argv[1:] != ["etat"]): sys.exit(0)

# Ce que la famille a regardé, tous profils : épisodes vus par série (identifiant TVDB) et date du dernier
vus, dernier = {}, {}
try:
    utilisateurs = [u["Id"] for u in jellyfin("/Users")]
    tvdb_de = {}
    for u in utilisateurs:   # tous : un profil limité (enfant) ne voit pas toutes les bibliothèques
        for it in jellyfin("/Items", userId=u, IncludeItemTypes="Series", Recursive="true", Fields="ProviderIds").get("Items", []):
            t = (it.get("ProviderIds") or {}).get("Tvdb")
            if t: tvdb_de[it["Id"]] = int(t)
    for u in utilisateurs:
        for ep in jellyfin("/Items", userId=u, IncludeItemTypes="Episode", Recursive="true", Filters="IsPlayed").get("Items", []):
            t = tvdb_de.get(ep.get("SeriesId"))
            if t is None: continue
            vus[t] = vus.get(t, 0) + 1
            d = date((ep.get("UserData") or {}).get("LastPlayedDate")) or maintenant   # vu, sans date connue : on garde
            if d and (t not in dernier or d > dernier[t]): dernier[t] = d
except Exception as e:
    dire(f"Jellyfin injoignable ({e}) : ménage reporté (sans savoir ce qui a été vu, rien n'est supprimé)"); sys.exit(0)

# Inconnue de Jellyfin (pas encore scannée, mal identifiée) : impossible de savoir si elle est regardée, jamais retirée
connues = set(tvdb_de.values())
for s in series:
    s["_connue"] = s["tvdbId"] in connues
    s["_vus"], s["_dernier"], s["_age"] = vus.get(s["tvdbId"], 0), dernier.get(s["tvdbId"]), jours(date(s.get("added")))
    s["_taille"] = (s.get("statistics") or {}).get("sizeOnDisk", 0)
if sys.argv[1:] == ["etat"]:
    for s in sorted(series, key=lambda s: -s["_taille"]):
        vu = f"{s['_vus']} épisode(s) vu(s), le dernier il y a {jours(s['_dernier'])} j" if s["_vus"] else "jamais commencée" if s["_connue"] else "inconnue de Jellyfin (gardée)"
        print(f"  {s['title']} : {s['_taille'] / GO:.1f} Go, arrivée il y a {s['_age']} j, {vu}")
    sys.exit(0)

partis = []


def retirer(s, raison):
    global place
    if ESSAI:
        dire(f"[ESSAI] supprimerait ({raison}) : {s['title']} ({s['_taille'] / GO:.1f} Go)")
    else:
        try:
            sonarr(f"/series/{s['id']}?deleteFiles=true&addImportListExclusion=true", "DELETE")
            dire(f"supprimée ({raison}) : {s['title']} ({s['_taille'] / GO:.1f} Go)")
        except Exception as e:
            dire(f"échec de la suppression de {s['title']} : {e}"); return
    place -= s["_taille"]   # en essai aussi : on simule la place libérée
    partis.append(s["id"])


# 1. Jamais commencées au bout de JOURS jours
for s in sorted(series, key=lambda s: -s["_age"]):
    if s["_connue"] and s["_vus"] == 0 and s["_age"] >= JOURS:
        retirer(s, f"jamais commencée, arrivée il y a {s['_age']} j")

# 2. Au-delà du plafond : les moins regardées, jusqu'à 90 % du plafond
if place > limite:
    candidates = [s for s in series if s["id"] not in partis and s["_connue"] and s["_taille"] > 0 and s["_age"] >= PROTEGE_ARRIVEE
                  and (s["_vus"] == 0 or jours(s["_dernier"]) >= PROTEGE_VUE)]
    candidates.sort(key=lambda s: (s["_vus"] > 0, -s["_age"] if s["_vus"] == 0 else -jours(s["_dernier"])))
    n = 0
    for s in candidates:
        if place <= limite * 9 // 10 or n >= MAX_PAR_PASSAGE: break
        raison = "plafond des séries atteint, " + (f"jamais commencée" if s["_vus"] == 0 else f"plus regardée depuis {jours(s['_dernier'])} j")
        retirer(s, raison); n += 1
    if place > limite:
        dire(f"toujours {place / GO:.1f} Go pour {limite / GO:.0f} Go permis : séries en cours de visionnage ou toutes récentes, gardées")
        rappel = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".series-menage-alerte")
        deja = os.path.exists(rappel) and (maintenant.timestamp() - os.path.getmtime(rappel)) < 86400
        if n == 0 and place > limite * 11 // 10 and not deja and not ESSAI:   # une alerte par jour au plus
            open(rappel, "w").close()
            os.system(f'"{ALERTE}" "séries automatiques" "Les séries automatiques prennent {place / GO:.0f} Go pour {limite / GO:.0f} Go permis, '
                      f'et toutes sont regardées en ce moment : agrandir le plafond (page Réglages, Films et séries) ou faire le tri dans Sonarr." 3 >/dev/null 2>&1')
dire(f"terminé : {len(partis)} série(s) {'repérée(s) [essai]' if ESSAI else 'supprimée(s)'}, {place / GO:.1f} Go de séries automatiques{' (après ce ménage)' if ESSAI and partis else ''}")

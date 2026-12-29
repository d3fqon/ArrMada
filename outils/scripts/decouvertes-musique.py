#!/usr/bin/env python3
# decouvertes-musique — suggestions musicales selon les goûts de chacun. Généré par __SCRIPT__ ; lancé chaque jour par
# decouvertes-musique.timer (à la main : systemctl --user start decouvertes-musique ; journal :
# journalctl _SYSTEMD_USER_UNIT=decouvertes-musique.service). Rien ne sort de la maison : les goûts sont lus dans
# Navidrome, les artistes proches viennent de son agent Last.fm intégré (sans compte).
#   1. Une fois par semaine et par personne : ses artistes préférés (écoutes, favoris) -> artistes proches absents de
#      la bibliothèque -> les N meilleurs sont ajoutés à Lidarr (dernier album seulement, étiquette « decouverte »).
#   2. Chaque jour : playlist « Découvertes » de chacun dans Navidrome = meilleurs titres de ses artistes découverts
#      déjà arrivés (les plus récents d'abord).
# Comptes lus : admin + comptes de la famille (mot de passe = nom en minuscules, réglage d'origine). Un compte dont le
# mot de passe a changé est simplement sauté. Un artiste déjà proposé n'est jamais reproposé, même retiré de Lidarr.
import json, os, sys, time, hashlib, secrets, urllib.request, urllib.parse

BASE = "__BASE__"
DOMAINE = "__DOMAINE__"
PAR_SEMAINE = int(os.environ.get("DECOUVERTES_PAR_SEMAINE", "__N__"))
ESSAI = os.environ.get("DECOUVERTES_ESSAI") == "1"          # essai : rien n'est ajouté ni écrit
ETAT = os.environ.get("DECOUVERTES_ETAT") or os.path.join(BASE, "navidrome", ".decouvertes.json")
PLAYLIST = "Découvertes"
TITRES_PAR_ARTISTE = 5
SEUIL_GOUT = 6          # score minimal d'un artiste pour servir de point de départ (≈ 6 écoutes, ou un favori)

def log(*a):
    print("[decouvertes]", *a, flush=True)

def env(cle):
    for l in open(os.path.join(BASE, ".env.generated")):
        if l.startswith(cle + "="):
            return l.split("=", 1)[1].strip().strip('"')
    return ""

def http(url, data=None, headers=None, timeout=30, methode=None):
    req = urllib.request.Request(url, data=data, headers=headers or {}, method=methode)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read() or b"null")

def nd(user, pw, vue, **p):   # API Subsonic de Navidrome (par Traefik, route /rest)
    sel = secrets.token_hex(6)
    q = [("u", user), ("t", hashlib.md5((pw + sel).encode()).hexdigest()), ("s", sel), ("v", "1.16.1"), ("c", "decouvertes"), ("f", "json")]
    for k, v in p.items():
        q += [(k, x) for x in v] if isinstance(v, list) else [(k, v)]
    r = http("http://127.0.0.1/rest/%s.view?%s" % (vue, urllib.parse.urlencode(q)), headers={"Host": "navidrome." + DOMAINE})
    r = r["subsonic-response"]
    if r.get("status") != "ok":
        raise PermissionError(r.get("error", {}).get("message", "refus"))
    return r

def lidarr(chemin, corps=None, methode=None):
    return http("http://127.0.0.1:8686/api/v1/" + chemin, data=json.dumps(corps).encode() if corps is not None else None,
                headers={"X-Api-Key": LK, "Content-Type": "application/json"}, timeout=60, methode=methode)

def cle(nom):
    return "".join(c for c in nom.lower() if c.isalnum())

def gouts(u, pw):   # {artistId: (nom, score)} : écoutes + favoris
    s = {}
    def ajoute(aid, nom, pts):
        if aid and nom and cle(nom) not in ("variousartists", "artistesdivers"):
            s[aid] = (nom, s.get(aid, (nom, 0))[1] + pts)
    for a in nd(u, pw, "getAlbumList2", type="frequent", size="100").get("albumList2", {}).get("album", []):
        ajoute(a.get("artistId"), a.get("artist"), a.get("playCount", 0))
    st = nd(u, pw, "getStarred2").get("starred2", {})
    for a in st.get("artist", []): ajoute(a.get("id"), a.get("name"), 15)
    for a in st.get("album", []):  ajoute(a.get("artistId"), a.get("artist"), 8)
    for t in st.get("song", []):   ajoute(t.get("artistId"), t.get("artist"), 3)
    return {k: v for k, v in s.items() if v[1] >= SEUIL_GOUT}

def place_manque():
    """Vrai si de nouveaux artistes rempliraient un disque déjà chargé : près du seuil du ménage, ou musique à 90 % de
    son quota. Rien n'est mémorisé : les suggestions reprennent d'elles-mêmes dès que la place revient."""
    try:
        q = json.load(open(os.path.join(BASE, "reglages", "quotas.json")))
        if time.time() - q.get("date", 0) < 6 * 3600:
            m = q.get("types", {}).get("musique", {})
            if (m.get("quota") or 0) > 0 and (m.get("octets") or 0) >= m["quota"] * 0.9:
                return "musique à %d %% de son quota" % (100 * m["octets"] // m["quota"])
            if q.get("usage", 0) >= q.get("seuil", 100) - 5:
                return "disque à %s %% (ménage à %s %%)" % (q["usage"], q["seuil"])
            return None
    except (OSError, ValueError, TypeError, KeyError):
        pass
    try:
        d = os.statvfs(env("MEDIA_ROOT") or "/srv/media")
        pct = 100 - 100 * d.f_bavail // max(d.f_blocks, 1)
        seuil = int(env("CLEANUP_THRESHOLD_PERCENT") or 85)
        return "disque à %d %% (ménage à %d %%)" % (pct, seuil) if pct >= seuil - 5 else None
    except (OSError, ValueError):
        return "place du disque illisible"

def main():
    global LK
    LK = env("LIDARR_API_KEY")
    comptes = [("admin", env("AUTHENTIK_BOOTSTRAP_PASSWORD"))]
    try:
        comptes += [(l.split("|")[0].lower(),) * 2 for l in open(os.path.join(BASE, "navidrome", ".comptes-famille")) if "|" in l]
    except OSError:
        pass
    try:
        etat = json.load(open(ETAT))
    except (OSError, ValueError):
        etat = {"proposes": {}, "personnes": {}}
    maintenant = int(time.time())
    try:
        suivis = lidarr("artist")
        racines = lidarr("rootfolder")
    except Exception as e:
        log("Lidarr injoignable (%s) : rien à faire aujourd'hui." % e); return
    connus = {cle(a["artistName"]) for a in suivis} | {cle(n) for n in etat["proposes"]}
    racine = next((r for r in racines if r.get("path", "").rstrip("/") == "/data/musique"), racines[0] if racines else None)
    tag = None
    manque = place_manque() if PAR_SEMAINE > 0 else None
    for u, pw in comptes:
        try:
            biblio = {cle(a["name"]): a["id"] for i in nd(u, pw, "getArtists").get("artists", {}).get("index", []) for a in i.get("artist", [])}
        except PermissionError:
            log("%s : mot de passe changé, compte sauté." % u); continue
        except Exception as e:
            log("Navidrome injoignable (%s)." % e); break   # ce qui est déjà ajouté reste noté
        moi = etat["personnes"].setdefault(u, {"dernier": 0, "artistes": []})
        # 1. Nouvelles suggestions, une fois par semaine
        if PAR_SEMAINE > 0 and maintenant - moi["dernier"] >= 6 * 86400 and manque:
            log("%s : pas de nouvel artiste cette fois, %s." % (u, manque))
        elif PAR_SEMAINE > 0 and maintenant - moi["dernier"] >= 6 * 86400:
            g = sorted(gouts(u, pw).items(), key=lambda x: -x[1][1])[:6]
            cand = {}
            for rang, (aid, (nom, score)) in enumerate(g):
                try:
                    sim = nd(u, pw, "getArtistInfo2", id=aid, count="15", includeNotPresent="true").get("artistInfo2", {}).get("similarArtist", [])
                except Exception:
                    continue
                for i, a in enumerate(sim):
                    n = a.get("name", ""); k = cle(n)
                    if not k or k in biblio or k in connus:
                        continue
                    pts, src = cand.get(k, (0, None, []))[0], cand.get(k, (0, n, []))[2]
                    cand[k] = (pts + (6 - rang) * (15 - i), n, src + [nom])
            choix = sorted(cand.values(), key=lambda x: -x[0])
            ajoutes = 0
            for pts, n, src in choix:
                if ajoutes >= PAR_SEMAINE:
                    break
                try:
                    res = lidarr("artist/lookup?" + urllib.parse.urlencode({"term": n}))
                except Exception:
                    continue
                a = next((x for x in res if cle(x.get("artistName", "")) == cle(n)), None)
                if not a or not racine:
                    continue
                if ESSAI:
                    log("%s : proposerait %s (proche de %s)" % (u, n, ", ".join(dict.fromkeys(src)))); ajoutes += 1; connus.add(cle(n)); continue
                if tag is None:
                    tags = lidarr("tag")
                    tag = next((t["id"] for t in tags if t["label"] == "decouverte"), None) or lidarr("tag", {"label": "decouverte"})["id"]
                a.update(monitored=True, monitorNewItems="none", rootFolderPath=racine["path"], tags=[tag],
                         qualityProfileId=racine.get("defaultQualityProfileId") or 1, metadataProfileId=racine.get("defaultMetadataProfileId") or 1,
                         addOptions={"monitor": "latest", "searchForMissingAlbums": True})
                try:
                    lidarr("artist", a)
                except Exception as e:
                    log("%s : ajout de %s refusé par Lidarr (%s)." % (u, n, e)); continue
                ajoutes += 1; connus.add(cle(n))
                etat["proposes"][n] = {"pour": u, "date": maintenant, "proche_de": list(dict.fromkeys(src))}
                moi["artistes"].append(n)
                log("%s : %s ajouté (proche de %s) — dernier album demandé à Lidarr." % (u, n, ", ".join(dict.fromkeys(src))))
            if ajoutes and not ESSAI:
                moi["dernier"] = maintenant
            elif not g:
                log("%s : pas encore assez d'écoutes ou de favoris pour deviner ses goûts." % u)
        # 2. Playlist « Découvertes » : meilleurs titres des artistes découverts déjà arrivés, les plus récents d'abord
        ids = []
        for n in reversed(moi["artistes"][-30:]):
            if cle(n) not in biblio:
                continue
            try:
                ts = nd(u, pw, "getTopSongs", artist=n, count=str(TITRES_PAR_ARTISTE)).get("topSongs", {}).get("song", [])
            except Exception:
                ts = []
            if not ts:   # titres connus de Last.fm absents : morceaux de l'album le plus récent
                try:
                    alb = sorted(nd(u, pw, "getArtist", id=biblio[cle(n)]).get("artist", {}).get("album", []), key=lambda x: -(x.get("year") or 0))
                    ts = nd(u, pw, "getAlbum", id=alb[0]["id"]).get("album", {}).get("song", [])[:TITRES_PAR_ARTISTE] if alb else []
                except Exception:
                    ts = []
            ids += [t["id"] for t in ts if t.get("id") not in ids]
        if ESSAI:
            log("%s : playlist %s = %d titre(s)" % (u, PLAYLIST, len(ids))); continue
        try:
            pl = next((p for p in nd(u, pw, "getPlaylists").get("playlists", {}).get("playlist", []) if p.get("name") == PLAYLIST and p.get("owner") == u), None)
            if ids:
                if pl:
                    nd(u, pw, "createPlaylist", playlistId=pl["id"], songId=ids)
                else:
                    nd(u, pw, "createPlaylist", name=PLAYLIST, songId=ids)
                    log("%s : playlist %s créée (%d titres)." % (u, PLAYLIST, len(ids)))
        except Exception as e:
            log("%s : playlist non mise à jour (%s)." % (u, e))
    if not ESSAI:
        tmp = ETAT + ".tmp"
        json.dump(etat, open(tmp, "w"), ensure_ascii=False, indent=1); os.replace(tmp, ETAT)

if __name__ == "__main__":
    main()

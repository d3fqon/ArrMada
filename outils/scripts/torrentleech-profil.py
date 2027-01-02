#!/usr/bin/env python3
# Généré par __SCRIPT__ : compte TorrentLeech lu sur le site (il n'a pas d'API), appelé par partage-ratio.
# Page du profil : envoyé, reçu, ratio, points, classe, hit and run ; page « Gifts » en décembre : cadeau du jour pris ou non.
# Rien n'est changé sur le compte, sauf si TORRENTLEECH_CADEAUX=true : le cadeau du jour est alors ouvert, par la même demande
# que le bouton du site (3 essais par jour au plus, puis le rappel de la page Réglages revient). Une lecture toutes les 6 heures, session gardée ;
# identifiants refusés : plus aucun essai avant 24 h (ou un changement du réglage), pour ne pas faire bloquer le compte.
# Par le réseau du VPN (conteneur qbittorrent). Identifiants et session passent par l'entrée standard de curl.
# Repères de la page inspirés de tracker-tracker (github.com/jordanlambrecht/tracker-tracker, GPL-3.0), vérifiés le 27/12/2026.
import datetime, hashlib, html, json, os, re, subprocess, sys, time, urllib.parse
CLE = "__BASE__/debit/torrentleech.cle"            # {"identifiant", "mdp", "jeton", "cadeaux"} en 600, écrit par le script
SESSION = "__BASE__/debit/torrentleech.session"    # témoins de connexion en 600
SORTIE = "__BASE__/reglages/torrentleech-profil.json"
SITE = "https://www.torrentleech.org"
PAUSE, PAUSE_REFUS = 6 * 3600, 24 * 3600

class Erreur(Exception):
    pass

def ecrire(chemin, texte, mode):
    fd = os.open(chemin + ".tmp", os.O_WRONLY | os.O_CREAT | os.O_TRUNC, mode)
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(texte)
    os.chmod(chemin + ".tmp", mode); os.replace(chemin + ".tmp", chemin)

def lire(chemin):
    try:
        d = json.load(open(chemin, encoding="utf-8"))
        return d if isinstance(d, dict) else {}
    except (OSError, ValueError):
        return {}

def requete(page, temoins, corps=None, clic=False):
    """Page demandée par curl dans le conteneur : (code, corps, témoins reçus)."""
    q = lambda s: '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
    conf = ["url = " + q(SITE + page), 'user-agent = "Mozilla/5.0 (X11; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0"']
    if temoins:
        conf.append("header = " + q("Cookie: " + "; ".join(f"{k}={v}" for k, v in temoins.items())))
    if clic:   # demande envoyée par un bouton de la page
        conf += ['header = "X-Requested-With: XMLHttpRequest"', 'header = "Accept: application/json"', "referer = " + q(SITE + "/")]
    if corps:
        conf.append("data = " + q(urllib.parse.urlencode(corps)))
    try:
        r = subprocess.run(["podman", "exec", "-i", "qbittorrent", "curl", "-s", "-i", "-m", "30", "--max-filesize", "3000000", "-K", "-"],
                           input="\n".join(conf) + "\n", capture_output=True, text=True, errors="replace", timeout=60)
    except (OSError, subprocess.SubprocessError):
        raise Erreur("injoignable")
    tete, _, texte = r.stdout.replace("\r\n", "\n").partition("\n\n")
    while re.match(r"HTTP/\S+ (?:1\d\d|200 Connection)", tete) and texte.startswith("HTTP/"):
        tete, _, texte = texte.partition("\n\n")
    m = re.match(r"HTTP/\S+ (\d{3})", tete)
    if not m:
        raise Erreur("injoignable")
    recus = dict(re.findall(r"^set-cookie:\s*([^=;\s]+)=([^;\n]*)", tete, re.I | re.M))
    return int(m[1]), texte, {k: v for k, v in recus.items() if v and v != "deleted"}

def connexion(c):
    corps = {"username": c["identifiant"], "password": c["mdp"]}
    if c.get("jeton"):
        corps["alt2FAToken"] = c["jeton"]
    code, texte, temoins = requete("/user/account/login/", {}, corps)
    if code in (301, 302, 303) and temoins:
        return temoins
    if code == 200 and re.search(r"One Time Password", texte, re.I):
        raise Erreur("jeton")
    if code == 200 and re.search(r'name="login-form"', texte, re.I):
        raise Erreur("identifiants")
    raise Erreur("injoignable" if code >= 500 else "erreur")   # 403 : protection du site

def page(chemin, c, etat):
    """Page lue avec la session gardée ; expirée : une seule nouvelle connexion."""
    for _ in range(2):
        if not etat["temoins"]:
            etat["temoins"] = connexion(c); etat["neuf"] = True
        code, texte, recus = requete(chemin, etat["temoins"])
        etat["temoins"].update(recus)
        if code >= 500:
            raise Erreur("injoignable")
        if code == 200 and "/user/account/logout" in texte:
            return texte
        if code not in (200, 301, 302, 303, 401) or etat.get("neuf"):
            break
        etat["temoins"] = {}
    raise Erreur("erreur")

U = {"": 1, "K": 1e3, "M": 1e6, "G": 1e9, "T": 1e12, "P": 1e15}
def octets(t):
    m = re.fullmatch(r"([\d,]+(?:\.\d+)?)\s*([KMGTP]?)i?B", re.sub(r"(?<=\d)['’\u00a0\u202f ](?=\d{3})", "", t.strip()), re.I)
    return round(float(m[1].replace(",", "")) * U[m[2].upper()]) if m else None

def nombre(motif, t):
    m = re.search(motif, re.sub(r"(?<=\d)(?:['’\u00a0\u202f ]|&#0?39;)(?=\d{3})", "", t), re.S)
    if not m: return None
    # « 2,149.75 » comme « 2.149,75 » : le dernier signe n'est décimal que s'il précède un ou deux chiffres
    entier, sep, fin = m[1].rpartition(max(".,", key=m[1].rfind))
    if not sep or len(fin) > 2: entier, fin = m[1], ""
    try: return float(entier.replace(",", "").replace(".", "") + "." + fin)
    except ValueError: return None

def profil(t):
    """Chiffres du profil ; envoyé ou reçu introuvable : la page a changé, on le dit plutôt que d'afficher un faux ratio."""
    t = re.sub(r"<!--.*?-->", "", t, flags=re.S)
    v = {}
    for cle, bloc in (("envoye", "profile-uploaded"), ("recu", "profile-downloaded")):
        m = re.search(r'class="' + bloc + r'".*?class="[^"]*profile-info-details[^"]*"[^>]*>([^<]*)<', t, re.S)
        v[cle] = octets(html.unescape(m[1])) if m else None
        if v[cle] is None:
            raise Erreur("page")
    v["ratio"] = int(v["envoye"] / v["recu"] * 100) / 100 if v["recu"] else None   # rien reçu : ratio infini
    v["points"] = nombre(r'class="total-TL-points">\s*([\d.,]+)', t)
    hnr = nombre(r'title="Hit and Run".*?</i>\s*([\d,]+)', t)
    v["hnr"] = None if hnr is None else int(hnr)
    m = re.search(r'class="[^"]*label-user-class[^"]*"[^>]*>\s*([^<]{1,40}?)\s*<', t)
    v["classe"] = html.unescape(m[1]) if m else ""
    return v

def cadeau(t, jour):
    """Calendrier de Noël : cadeau du jour (heure GMT). « disabled » sur la case du jour et un texte : déjà pris."""
    m = re.search(r'<div id="' + jour + r'" class="([^"]*)">\s*<span class="gift-content">(.*?)</span>', t, re.S)
    if not m:
        return None
    texte = " ".join(html.unescape(re.sub(r"<[^>]+>", " ", m[2])).split())[:80]
    return {"jour": jour, "pris": "disabled" in m[1].split() and bool(texte), "texte": texte}

def ouvrir(t, jour, etat):
    """Cadeau du jour ouvert (bouton de la page Gifts) ; le résultat se lit ensuite sur la page."""
    m = re.search(r"giftUserID\s*=\s*(\d+)", t)
    if not m:
        return "bouton introuvable"
    code, texte, recus = requete("/user/account/claim.gift", etat["temoins"], {"date": jour, "userID": m[1]}, clic=True)
    etat["temoins"].update(recus)
    try:
        rep = json.loads(texte)
        return " ".join(str(rep.get("error") or rep.get("info") or rep.get("success") or "").split())[:120] if isinstance(rep, dict) else ""
    except ValueError:
        return f"HTTP {code}"

def main():
    c = lire(CLE)
    if not c.get("identifiant") or not c.get("mdp"):
        for f in (SORTIE, SESSION):
            if os.path.exists(f): os.remove(f)
        return
    avant, maintenant = lire(SORTIE), int(time.time())
    empreinte = hashlib.sha256(json.dumps([c["identifiant"], c["mdp"], c.get("jeton")]).encode()).hexdigest()[:16]
    jour = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d")
    noel = "12-15" <= jour[5:] or jour[5:] == "01-01"
    s = lire(SESSION)
    if s.get("compte") == empreinte and "force" not in sys.argv:
        attente = PAUSE_REFUS if avant.get("etat") in ("identifiants", "jeton") else PAUSE
        cad = avant.get("cadeau") or {}
        a_ouvrir = c.get("cadeaux") is True and not cad.get("pris") and cad.get("essais", 0) < 3
        nouveau_jour = noel and avant.get("etat") == "ok" and (cad.get("jour") != jour or a_ouvrir) and maintenant - avant.get("essai", 0) > 3600
        if maintenant - avant.get("essai", 0) < attente and not nouveau_jour:
            return
    etat = {"temoins": s.get("temoins") or {} if s.get("compte") == empreinte else {}}
    chemin = "/profile/" + urllib.parse.quote(c["identifiant"], safe="")
    try:
        d = profil(page(chemin, c, etat))
        if noel:
            t = page(chemin + "/gifts", c, etat)
            d["cadeau"] = k = cadeau(t, jour)
            if k and c.get("cadeaux") is True and not k["pris"]:
                vieux = avant.get("cadeau") or {}
                n = vieux.get("essais", 0) if vieux.get("jour") == jour else 0
                if n < 3:
                    rep, n = ouvrir(t, jour, etat), n + 1
                    k = d["cadeau"] = cadeau(page(chemin + "/gifts", c, etat), jour) or k
                    print(f"TorrentLeech : cadeau du jour ouvert ({k['texte']})." if k["pris"] else f"TorrentLeech : cadeau du jour pas ouvert ({rep or 'sans réponse'}).")
                    if not k["pris"]: k["raison"] = rep
                k["essais"] = n
        d.update(etat="ok", maj=maintenant, essai=maintenant)
    except Erreur as e:
        d = {**(avant if s.get("compte") == empreinte else {}), "etat": str(e), "essai": maintenant}
        if avant.get("etat") != str(e):
            print(f"Compte TorrentLeech pas lu ({e}).")
    ecrire(SESSION, json.dumps({"compte": empreinte, "temoins": etat["temoins"]}), 0o600)
    ecrire(SORTIE, json.dumps(d, ensure_ascii=False), 0o644)

if __name__ == "__main__":
    main()

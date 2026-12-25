#!/usr/bin/env python3
# Généré par __SCRIPT__ : inscriptions ouvertes sur les trackers privés (trackers-inscriptions.timer, toutes les 6 h).
import html, json, os, re, subprocess, time
SORTIE = "__BASE__/reglages/inscriptions.json"
ALERTE = "__BASE__/scripts/alerte.sh"
COMPTES = set("__COMPTES__".split())          # trackers déjà renseignés (clé, passkey…) : pas à signaler
LANGUES = set("__LANGUES__".split())          # langues affichées (LANGUE, + toutes si TRACKERS_AUTRES_LANGUES)
SITES = [  # identifiant | nom | page d'inscription | langue (int = international, livres, musique)
 ("C411", "C411", "https://c411.org/register", "fr"),
 ("TOS", "The Old School", "https://theoldschool.cc/register", "fr"),
 ("GENFREE", "Generation-Free", "https://generation-free.org/register", "fr"),
 ("ABN", "ABN", "https://abn.lol/Home/Register", "fr"),
 ("HDF", "HD-Forever", "https://hdf.world/register.php", "fr"),
 ("YGG", "YggReborn", "https://yggreborn.org/register", "fr"),
 ("SYNDIKAT", "TorrentSyndikat", "https://torrent-syndikat.org/signup.php", "de"),
 ("DASUNERWARTETE", "Das Unerwartete", "https://dasunerwartete.biz/register", "de"),
 ("HDOLIMPO", "HD-Olimpo", "https://hd-olimpo.club/register", "es"),
 ("TORRENTEROS", "Torrenteros", "https://torrenteros.org/register", "es"),
 ("SHAREISLAND", "ShareIsland", "https://shareisland.org/register", "it"),
 ("ITATORRENTS", "ItaTorrents", "https://itatorrents.xyz/register", "it"),
 ("ASC", "Amigos Share Club", "https://cliente.amigos-share.club/register", "pt-BR"),
 ("CAPYBARA", "CapybaraBR", "https://capybarabr.com/register", "pt-BR"),
 ("TORRENTLEECH", "TorrentLeech", "https://www.torrentleech.org/user/account/signup", "int"),
 ("FILELIST", "FileList", "https://filelist.io/signup.php", "int"),
 ("IPTORRENTS", "IPTorrents", "https://iptorrents.com/signup.php", "int"),
 ("BLUTOPIA", "Blutopia", "https://blutopia.cc/register", "int"),
 ("AITHER", "Aither", "https://aither.cc/register", "int"),
 ("BEYONDHD", "BeyondHD", "https://beyond-hd.me/register", "int"),
 ("ONLYENCODES", "OnlyEncodes+", "https://onlyencodes.cc/register", "int"),
 ("MAM", "MyAnonamouse", "https://www.myanonamouse.net/signup.php", "int"),
 ("ORPHEUS", "Orpheus", "https://orpheus.network/register.php", "int"),
 ("REDACTED", "Redacted", "https://redacted.sh/register.php", "int"),
]
MOTS = r"(?:regist\w*|inscri\w*|sign-?\s?ups?|cadastro|anmeldung)"
ETAT = r"(?:disabled|closed|ferm[ée]e?s?|d[ée]sactiv[ée]e?s?|desativad[oa]|deshabilitad[oa]|cerrad[oa]s?|chius[eoa]|geschlossen|fechad[oa]s?)"
FERME = re.compile(MOTS + r"[^.!?]{0,60}?" + ETAT + "|" + ETAT + r"[^.!?]{0,30}?" + MOTS
    + r"|invite[ -]?only|invitation (?:is )?required|need an? invite|invite code|code d'invitation|uniquement sur invitation|besoin d'une invitation"
    + r"|necesitar[áa]s una invitaci[óo]n|mit einladung|su invito|precisar de um convite|registro restrito|limit \(?\d*\)? has been exceeded|geschlossene community", re.I)
VENTE = re.compile(r"for sale|zum verkauf|à vendre|domain erwerben|buy this domain", re.I)

def sonde(url):
    r = subprocess.run(["curl", "-s", "-L", "-m", "25", "--max-filesize", "3000000", "--doh-url", "https://cloudflare-dns.com/dns-query",
        "-A", "Mozilla/5.0 (X11; Linux x86_64; rv:128.0) Gecko/20100101 Firefox/128.0", "-w", "\n%{http_code} %{url_effective}", url],
        capture_output=True, text=True, errors="ignore")
    corps, _, fin = r.stdout.rpartition("\n"); code, _, final = fin.partition(" ")
    if not code.startswith("2"): return "inconnu", "injoignable" if code in ("", "000") else f"HTTP {code}"
    t = html.unescape(re.sub(r"<script.*?</script>|<style.*?</style>", " ", corps, flags=re.S | re.I))
    t = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", t))
    if VENTE.search(t): return "inconnu", "domaine à vendre"
    if FERME.search(t): return "ferme", ""
    if re.search(r"/log-?in|/signin", final, re.I): return "ferme", "renvoi vers la connexion"
    mdp = [x for x in re.findall(r"<input[^>]*>", corps, re.I) if re.search(r"type=[\"']?password", x, re.I) and not re.search(r"\sdisabled(?=[\s>=/])", x)]
    return ("ouvert", "") if len(mdp) >= 2 else ("inconnu", "page sans formulaire lisible")

try: avant = {s["id"]: s for s in json.load(open(SORTIE)).get("sites", [])}
except Exception: avant = {}
maintenant, sites, nouveaux = int(time.time()), [], []
for i, nom, url, lang in SITES:
    etat, detail = sonde(url)
    a = avant.get(i, {})
    if etat == "inconnu" and a.get("etat") in ("ouvert", "ferme") and maintenant - a.get("vu", 0) < 2 * 86400:
        etat, vu = a["etat"], a.get("vu", 0)   # un raté passager (site lent) ne change rien pendant 2 jours
    else: vu = maintenant if etat != "inconnu" else a.get("vu", 0)
    depuis = a.get("depuis", maintenant) if a.get("etat") == etat else maintenant
    signaler = etat == "ouvert" and i not in COMPTES and (lang == "int" or lang in LANGUES)
    if signaler and a.get("etat") != "ouvert" and avant: nouveaux.append(nom)
    sites.append({"id": i, "nom": nom, "url": url, "lang": lang, "etat": etat, "detail": detail, "depuis": depuis, "vu": vu,
                  "compte": i in COMPTES, "signaler": signaler})
with open(SORTIE + ".tmp", "w", encoding="utf-8") as f: json.dump({"maj": maintenant, "sites": sites}, f, ensure_ascii=False)
os.chmod(SORTIE + ".tmp", 0o644); os.replace(SORTIE + ".tmp", SORTIE)
if nouveaux:
    subprocess.run([ALERTE, "Inscriptions ouvertes", "Inscriptions ouvertes sur " + ", ".join(nouveaux)
        + " (souvent pour peu de temps). Page Réglages, rubrique Trackers privés.", "3"], capture_output=True)

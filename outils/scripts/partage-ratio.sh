#!/usr/bin/env bash
# Généré par __SCRIPT__ : partage et ratio des trackers privés (lancé par partage-ratio.timer, en __USER__).
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=partage-ratio.service
set -uo pipefail
log() { echo "[partage-ratio] $*"; }
MIN_J=__MIN__ RATIO=__RATIO__ MAX_J=__MAX__ FL=__FL__ FL_GO=__FLGO__ SEUIL=__SEUIL__
GARDE=__GARDE__ ABANDON_H=__ABANDON__ REPRISE_H=__REPRISE__ ZEN=__ZEN__
ZEN_RE="__ZENRE__"   # trackers au partage sans fin en bibliothèque (Zen de C411, points de bonus) : morceaux d'adresse
ARCH_GO=__ARCH__ PRIO="__PRIO__"
FL_GARDE=__FLGARDE__   # torrents gratuits : auto (règle commune), 90 | 180 | 365 (jours), place (jusqu'à la place pleine), toujours
TURBO=__TURBO__
VARIE=__VARIE__ FL_JOUR=__FLJOUR__ FL_TAILLE=__FLTAILLE__ ADULTE=__ADULTE__   # C411, une catégorie après l'autre (point 4 bis)
REFUS="__BASE__/debit/trackers-refus.txt" GARDE_ETAT="__BASE__/debit/ratio-garde.txt"
ip=$(podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' gluetun 2>/dev/null)
[[ -n "$ip" ]] || exit 0
QB="http://${ip}:8080/api/v2"
qb() { podman unshare --rootless-netns curl -sf -m 30 "$@"; }
list=$(qb "${QB}/torrents/info") || { log "qBittorrent injoignable : passage reporté."; exit 0; }
# « _Rangé » dans les téléchargements : raccourcis par catégorie, pour retrouver un jeu ou un logiciel
printf '%s' "$list" | podman unshare python3 -I "__BASE__/scripts/telechargements-rangement.py" || true
min=$(( MIN_J * 86400 )) maxm=$(( MAX_J * 1440 ))
# 0. Compte C411 lu par son API (GET /api/user/profile ; clé avec le droit « Profil (lecture) », écrite par le script dans
#    CLE_C411 en 600) : vrai ratio (crédit compris), Zen, téléchargement permis ou bloqué -> PROFIL_C411 pour la page
#    Réglages. Par le réseau du VPN (conteneur qbittorrent) : des box bloquent c411.org ; adresse de secours c411.tw si
#    la principale ne répond pas. La clé passe par l'entrée standard (jamais dans la liste des processus).
#    Téléchargement bloqué par le site : ligne « api.c411.org » dans REFUS, comme un refus lu à l'annonce (points 5 à 7).
CLE_C411="__BASE__/debit/c411.cle" PROFIL_C411="__BASE__/reglages/c411-profil.json"
c411_profil() {
  [[ -s "$CLE_C411" ]] || { rm -f "$PROFIL_C411"; sed -i '/^api\.c411\.org	/d' "$REFUS" 2>/dev/null; return 0; }
  local u rep code="000" etat
  for u in https://c411.org https://c411.tw; do
    rep=$(printf 'header = "Authorization: Bearer %s"\n' "$(<"$CLE_C411")" \
      | podman exec -i qbittorrent curl -s -m 20 -K - -w '\n%{http_code}' "${u}/api/user/profile" 2>/dev/null) || true
    code=${rep##*$'\n'}; rep=${rep%$'\n'*}
    [[ "$code" =~ ^[1-5][0-9][0-9]$ ]] && break   # le site a répondu (même par une erreur) : pas d'adresse de secours
    code="000"
  done
  case "$code" in
    200) etat=ok ;; 401) etat=cle_invalide ;; 403) etat=sans_profil ;; 429) return 0 ;; 000) etat=injoignable ;; *) etat=erreur ;;
  esac
  if [[ "$etat" == ok ]] && jq -e '.transfer.uploaded.total != null' <<<"$rep" >/dev/null 2>&1; then
    jq -c '{etat: "ok", maj: (now | floor), essai: (now | floor), envoye: .transfer.uploaded.total, recu: .transfer.downloaded.total,
        credit_envoye: (.transfer.uploaded.credit // 0), credit_recu: (.transfer.downloaded.credit // 0),
        ratio: (if (.transfer.downloaded.total // 0) > 0 then ((.transfer.uploaded.total / .transfer.downloaded.total) * 100 | floor) / 100 else null end),
        zen: {solde: (.zen.balance // null), gagne: (.zen.totalEarned // null), depense: (.zen.totalSpent // null)},
        dl_permis: (.download.allowed != false), dl_motif: (.download.blockedReason // ""),
        freeleech: ((.freeleech.active // false) == true), freeleech_sources: (.freeleech.sources // []),
        niveau: (.level.level // null), classe: (.class.slug // null)}' <<<"$rep" > "${PROFIL_C411}.tmp" 2>/dev/null \
      && chmod 644 "${PROFIL_C411}.tmp" && mv -f "${PROFIL_C411}.tmp" "$PROFIL_C411" || return 0
  else
    [[ "$etat" == ok ]] && etat=erreur
    { jq -c --arg e "$etat" '. + {etat: $e, essai: (now | floor)}' "$PROFIL_C411" 2>/dev/null || jq -nc --arg e "$etat" '{etat: $e, essai: (now | floor)}'; } \
      > "${PROFIL_C411}.tmp" && chmod 644 "${PROFIL_C411}.tmp" && mv -f "${PROFIL_C411}.tmp" "$PROFIL_C411"
    return 0
  fi
  local avant; avant=$(grep -c '^api\.c411\.org	' "$REFUS" 2>/dev/null)
  if jq -e '.dl_permis == false' "$PROFIL_C411" >/dev/null; then
    if [[ "${avant:-0}" == 0 ]]; then
      local m; m=$(jq -r '.dl_motif' "$PROFIL_C411")
      [[ "$m" == insufficient_balance ]] && m="solde insuffisant" || m="${m:-raison non précisée}"
      printf 'api.c411.org\t%s\t%s (compte C411)\n' "$(date +%s)" "$m" >> "$REFUS"
      log "C411 bloque le téléchargement (${m}, lu par l'API) : téléchargements C411 en pause, le partage continue."
    fi
  elif [[ "${avant:-0}" != 0 ]]; then
    sed -i '/^api\.c411\.org	/d' "$REFUS"; log "C411 accepte de nouveau le téléchargement (lu par l'API)."
  fi
}
touch "$REFUS"; c411_profil
[[ -s "__BASE__/debit/torrentleech.cle" ]] && while IFS= read -r l; do log "$l"; done < <(timeout 240 python3 -I "__BASE__/scripts/torrentleech-profil.py" 2>&1 | tail -n 3)   # compte TorrentLeech (toutes les 6 h)
# Partage minimum (.mn, secondes) et ratio visé (.rv) de chaque torrent : ceux de son tracker (réglés à la main, ou
# communs ; jamais sous la règle du site), sinon MIN_J et RATIO ; .trk = nom de son tracker (trackers-regles.json :
# nom, morceaux d'adresse, secondes, ratio ; écrit par le script depuis TRACKERS_REGLES et TRACKERS_PERSO)
REGLES=$(cat "__BASE__/scripts/trackers-regles.json" 2>/dev/null) || REGLES='[]'
jq -e 'type == "array"' <<<"${REGLES:-x}" >/dev/null 2>&1 || { log "règles des trackers illisibles (trackers-regles.json) : règle commune pour tous, relancer le script."; REGLES='[]'; }
list=$(jq -c --argjson m "$min" --argjson r "$RATIO" --argjson R "${REGLES:-[]}" 'map(. + ((((.tracker // "") + " " + (.magnet_uri // "")) | ascii_downcase) as $t
  | [$R[] | select(any(.m[]; . as $x | $t | contains($x)))] as $ok | {mn: ($ok[0].s // $m), rv: ($ok[0].r // $r), trk: ($ok[0].n // "")}))' <<<"$list") || exit 0
# MAX_J=0 : partage sans fin des torrents privés dont le fichier est encore dans la bibliothèque (lien physique : il ne
# prend aucune place en plus) ; une copie sortie de la bibliothèque reprend la règle des 30 jours.
declare -A LIE=()
lie() {   # $1 = chemin vu par qBittorrent : vrai si le plus gros fichier a un autre lien (la bibliothèque)
  [[ -n "${LIE[$1]:-}" ]] && return "${LIE[$1]}"
  local p="__DL__${1#/data/downloads}" n r=1
  # nombre de liens du plus gros fichier (sans passer par son nom, qui peut contenir n'importe quoi)
  n=$(find "$p" -type f -printf '%s\t%n\n' 2>/dev/null | sort -rn 2>/dev/null | head -1 | cut -f2)
  (( ${n:-1} > 1 )) && r=0
  LIE[$1]=$r; return "$r"
}
sf="|"
# ZEN=true (C411_ZEN, PARTAGE_BONUS) : même partage sans fin pour les torrents de la bibliothèque des trackers de ZEN_RE,
# quel que soit MAX_J (les Zen de C411 se gagnent chaque nuit par torrent seedé, au prorata de la journée ; les points
# de bonus des autres, au temps de partage : démarrés de force, ils comptent en entier).
(( MAX_J == 0 )) && maxm=$(( 30 * 1440 ))
if (( MAX_J == 0 )) || [[ "$ZEN" == true ]]; then
  tous=false; (( MAX_J == 0 )) && tous=true
  while IFS=$'\t' read -r h p; do lie "$p" && sf+="${h}|"; done \
    < <(jq -r --argjson m "$min" --argjson tous "$tous" --arg zre "${ZEN_RE:-^$}" '.[] | select(.private == true and .progress == 1 and .seeding_time >= .mn and .category != "freeleech"
         and ($tous or (((.tracker // "") + " " + (.magnet_uri // "")) | test($zre; "i")))) | "\(.hash)\t\(.content_path)"' <<<"$list")
fi
# Torrents gratuits gardés plus longtemps que la règle commune (FREELEECH_GARDE) : en partage sans limite jusqu'à leur
# durée (jours), ou sans fin (place, toujours) ; jamais retirés par le point 3 tant qu'ils sont dans gf.
gf="|"
if [[ "$FL_GARDE" != auto ]]; then
  lim=0; [[ "$FL_GARDE" =~ ^[0-9]+$ ]] && lim=$(( FL_GARDE * 86400 ))
  while IFS= read -r h; do gf+="${h}|"; done \
    < <(jq -r --argjson l "$lim" '.[] | select(.category == "freeleech" and .private == true and .progress == 1 and ($l == 0 or .seeding_time < $l)) | .hash' <<<"$list")
  sf+="${gf#|}"
fi
# Réserve d'archive (ARCH_GO, réglage PARTAGE_ARCHIVE_GO) : copies privées sorties de la bibliothèque (film remplacé
# ou supprimé : seul le torrent garde le fichier), partage minimum fait. Elles restent en partage sans limite tant
# qu'elles tiennent dans la réserve : d'abord celles des trackers prioritaires (PRIO), puis les moins seedées par les
# autres (là où chaque envoi compte). La réserve cède quand le disque dépasse le seuil du ménage moins 5 % : les
# copies qui n'y tiennent plus reprennent la règle commune (ratio visé ou 30 jours), puis Radarr, Sonarr… les retirent.
sa="|" arch_n=0 arch_o=0 orph_n=0 orph_o=0 cede=false
if (( ARCH_GO > 0 )); then
  read -r taille util < <(df -B1 --output=size,used __DL__ 2>/dev/null | tail -1)
  budget=$(( ARCH_GO * 1000000000 ))
  declare -a orph=()
  while IFS=$'\t' read -r _ _ o h p; do
    lie "$p" && continue
    orph+=("${o} ${h}"); orph_n=$(( orph_n + 1 )) orph_o=$(( orph_o + o ))
  done < <(jq -r --argjson m "$min" --arg p "$PRIO" '($p | split(",") | map(select(. != ""))) as $ps | .[]
      | select(.private == true and .progress == 1 and .seeding_time >= .mn and .category != "freeleech" and .category != "cross-seed")
      | (((.tracker // "") + " " + (.magnet_uri // "")) | ascii_downcase) as $t
      | "\(if any($ps[]; . as $x | $t | contains($x)) then 0 else 1 end)\t\(.num_complete)\t\(.size)\t\(.hash)\t\(.content_path)"' <<<"$list" \
      | sort -t$'\t' -k1,1n -k2,2n)
  if [[ -n "${taille:-}" ]]; then
    marge=$(( taille / 100 * (SEUIL - 5) - util ))   # octets avant le seuil d'alerte (négatif : à rendre)
    (( marge < 0 && orph_o + marge < budget )) && { budget=$(( orph_o + marge )); cede=true; }
  fi
  for x in "${orph[@]}"; do
    o=${x%% *}; (( arch_o + o <= budget )) || continue
    sa+="${x#* }|"; arch_n=$(( arch_n + 1 )) arch_o=$(( arch_o + o ))
  done
fi
garde='(.hash as $h | $sf | contains("|" + $h + "|"))'   # .hash lu avant le « | » (sinon lu sur $sf : erreur)
arch='(.hash as $h | $sa | contains("|" + $h + "|"))'
fini='(.state == "pausedUP" or .state == "stoppedUP")'
demarrer() { qb -o /dev/null --data "hashes=$1" "${QB}/torrents/start" || qb -o /dev/null --data "hashes=$1" "${QB}/torrents/resume"; }
# Protection du ratio (RATIO_GARDE) : trackers qui refusent le téléchargement (relevés au point 5 d'un passage
# précédent). Tout torrent fini venant d'eux reste en partage sans limite, démarré de force, même arrêté : c'est
# l'envoi qui rend la marge. « tronc » = nom du site sans sous-domaine ni extension (tk.c411.tw et c411.org : c411).
# (et « exemple » pour tracker.exemple.co.uk : « co » se retrouverait dans presque toutes les adresses)
tronc() { awk -F. '{ i = NF - 1; if (NF >= 3 && $i ~ /^(co|com|org|net|ac|gov|edu)$/) i--; print (NF >= 2 ? $i : $1) }' <<<"$1"; }
troncs=""
if [[ "$GARDE" == true && -s "$REFUS" ]]; then
  troncs=$(cut -f1 "$REFUS" | while IFS= read -r x; do [[ -n "$x" ]] && tronc "$x"; done | sort -u | paste -sd'|')
fi
if [[ -n "$troncs" ]]; then
  vise=$(jq -r --arg t "$troncs" '($t | split("|")) as $ts | .[] | select(.private == true and .progress == 1
         and (((.tracker // "") + " " + (.magnet_uri // "")) as $x | any($ts[]; . as $y | $x | contains($y)))) | .hash' <<<"$list")
  for h in $vise; do sf+="${h}|"; done
  h=$(jq -r --arg sf "$sf" "[.[] | select(${garde} and ${fini}) | .hash] | join(\"|\")" <<<"$list")
  [[ -n "$h" ]] && demarrer "$h" && log "$(tr '|' '\n' <<<"$h" | wc -l) torrent(s) relancé(s) : leur tracker bloque le téléchargement, le partage remonte la marge."
fi
# 1. Partage minimum : sans limite, démarrés de force (le temps de partage ne compte que torrent actif)
h=$(jq -r --argjson m "$min" --arg sf "$sf" "[.[] | select(.private == true and .progress == 1 and (.seeding_time < .mn or ${garde}) and (.ratio_limit != -1 or .seeding_time_limit != -1)) | .hash] | join(\"|\")" <<<"$list")
[[ -n "$h" ]] && qb -o /dev/null --data "hashes=${h}&ratioLimit=-1&seedingTimeLimit=-1&inactiveSeedingTimeLimit=-1&shareLimitAction=Default&shareLimitsMode=Default" "${QB}/torrents/setShareLimits" \
  && log "$(tr '|' '\n' <<<"$h" | wc -l) torrent(s) privé(s) en partage minimum (${MIN_J} jours) : sans limite."
h=$(jq -r --arg sf "$sf" --arg sa "$sa" "[.[] | select(${arch} and (${garde} | not) and (.ratio_limit != -1 or .seeding_time_limit != -1)) | .hash] | join(\"|\")" <<<"$list")
[[ -n "$h" ]] && qb -o /dev/null --data "hashes=${h}&ratioLimit=-1&seedingTimeLimit=-1&inactiveSeedingTimeLimit=-1&shareLimitAction=Default&shareLimitsMode=Default" "${QB}/torrents/setShareLimits" \
  && log "$(tr '|' '\n' <<<"$h" | wc -l) copie(s) sortie(s) de la bibliothèque gardée(s) en partage (réserve d'archive)."
h=$(jq -r --arg sa "$sa" "[.[] | select(${arch} and ${fini}) | .hash] | join(\"|\")" <<<"$list")
[[ -n "$h" ]] && demarrer "$h" && log "$(tr '|' '\n' <<<"$h" | wc -l) copie(s) de la réserve d'archive relancée(s)."
h=$(jq -r --argjson m "$min" --arg sf "$sf" "[.[] | select(.private == true and .progress == 1 and (.seeding_time < .mn or ${garde}) and .force_start != true) | .hash] | join(\"|\")" <<<"$list")
[[ -n "$h" ]] && qb -o /dev/null --data "hashes=${h}&value=true" "${QB}/torrents/setForceStart" \
  && log "$(tr '|' '\n' <<<"$h" | wc -l) torrent(s) privé(s) démarré(s) de force (partage minimum)."
# 2. Au-delà : jusqu'au ratio visé ou au plus MAX_J jours, file d'attente normale
for rv in $(jq -r '[.[] | select(.private == true) | .rv] | unique | .[]' <<<"$list"); do   # un passage par ratio visé
  h=$(jq -r --argjson r "$rv" --argjson x "$maxm" --arg sf "$sf" --arg sa "$sa" "[.[] | select(.private == true and .progress == 1 and .rv == \$r and .seeding_time >= .mn and (${garde} | not) and (${arch} | not) and (.ratio_limit != \$r or .seeding_time_limit != \$x)) | .hash] | join(\"|\")" <<<"$list")
  [[ -n "$h" ]] && qb -o /dev/null --data "hashes=${h}&ratioLimit=${rv}&seedingTimeLimit=${maxm}&inactiveSeedingTimeLimit=-2&shareLimitAction=Default&shareLimitsMode=Default" "${QB}/torrents/setShareLimits" \
    && log "$(tr '|' '\n' <<<"$h" | wc -l) torrent(s) privé(s) : partage minimum fait, suite jusqu'au ratio ${rv} ($(( maxm / 1440 )) jours au plus)."
done
h=$(jq -r --argjson m "$min" --arg sf "$sf" "[.[] | select(.private == true and .seeding_time >= .mn and (${garde} | not) and .force_start == true) | .hash] | join(\"|\")" <<<"$list")
[[ -n "$h" ]] && qb -o /dev/null --data "hashes=${h}&value=false" "${QB}/torrents/setForceStart"
# Arrêtés trop tôt par les anciennes limites globales (ratio 1 ou 7 jours, limites « -2 » jamais posées ici) : relancés
# une fois jusqu'au ratio visé. Un torrent arrêté à la main après ce passage n'est jamais relancé.
h=$(jq -r --argjson x "$(( maxm * 60 ))" "[.[] | select(.private == true and .progress == 1 and ${fini} and .ratio_limit == -2 and .seeding_time_limit == -2 and .ratio < .rv and .seeding_time < \$x) | .hash] | join(\"|\")" <<<"$list")
[[ -n "$h" ]] && demarrer "$h" && log "$(tr '|' '\n' <<<"$h" | wc -l) torrent(s) privé(s) arrêté(s) avant leur ratio visé : relancé(s)."
# État pour la page Réglages (rubrique Partage et ratio) ; changement de la réserve d'archive noté au journal
ETAT_P="__BASE__/reglages/partage-etat.json"
avant=$(jq -r '"\(.archive.n // -1) \(.archive.cede // false)"' "$ETAT_P" 2>/dev/null)
jq -n --argjson an "$arch_n" --argjson ao "$arch_o" --argjson on "$orph_n" --argjson oo "$orph_o" --argjson b "$(( ARCH_GO * 1000000000 ))" --argjson c "$cede" \
  --argjson np "$(jq '[.[] | select(.private == true and .progress == 1)] | length' <<<"$list")" \
  --argjson ns "$(jq '[.[] | select(.private == true and .progress == 1 and (.state | test("^(stopped|paused)") | not))] | length' <<<"$list")" \
  --argjson up "$(jq '[.[] | select(.private == true) | .uploaded] | add // 0' <<<"$list")" \
  --argjson dn "$(jq '[.[] | select(.private == true) | .downloaded] | add // 0' <<<"$list")" \
  --argjson pt "$(jq -c '[.[] | select(.private == true and (.trk // "") != "")] | group_by(.trk)
      | map({key: .[0].trk, value: {n: length, envoye: (map(.uploaded) | add), recu: (map(.downloaded) | add)}}) | from_entries' <<<"$list")" \
  --argjson au "$(jq -c '[.[] | select(.private == true and (.trk // "") == "")] | {n: length, envoye: (map(.uploaded) | add // 0), recu: (map(.downloaded) | add // 0)}' <<<"$list")" \
  '{maj:(now|floor), prives:$np, en_partage:$ns, envoye:$up, recu:$dn, par_tracker:$pt, autres:$au, archive:{n:$an, octets:$ao, budget:$b, cede:$c, hors_n:($on - $an), hors_octets:($oo - $ao)}}' \
  > "${ETAT_P}.tmp" 2>/dev/null && mv -f "${ETAT_P}.tmp" "$ETAT_P"
if (( ARCH_GO > 0 )) && [[ "$avant" != "$arch_n $cede" ]]; then
  log "Réserve d'archive : ${arch_n} copie(s), $(( arch_o / 1000000000 )) Go sur ${ARCH_GO} Go$( (( orph_n > arch_n )) && echo " ; $(( orph_n - arch_n )) autre(s) hors réserve, règle commune")$( [[ $cede == true ]] && echo " (réserve réduite : disque proche du seuil du ménage, ${SEUIL} %)")."
fi
# Torrents (hash, à garder 0|1, chemin) pour le ménage (cleanup-by-space, orphelins.py) : à garder = pas fini, partage
# minimum d'un tracker privé pas encore fait, ou copie de la réserve d'archive. Un film dont le fichier est encore tenu
# par son torrent n'est supprimé qu'avec lui ; une copie sortie de la bibliothèque n'est retirée qu'une fois libre.
jq -r --arg dl "__DL__" --arg sa "$sa" '.[] | select(.category != "freeleech") | [.hash, (if .progress < 1 or (.private == true and .seeding_time < .mn) or (.hash as $x | $sa | contains("|" + $x + "|")) then 1 else 0 end),
    ($dl + (.content_path | ltrimstr("/data/downloads")))] | @tsv' <<<"$list" > "__BASE__/reglages/torrents.tsv.tmp" 2>/dev/null \
  && mv -f "__BASE__/reglages/torrents.tsv.tmp" "__BASE__/reglages/torrents.tsv"
# 3. Partage croisé et torrents gratuits : retirés avec leurs fichiers une fois arrêtés (partage fait) ; torrent gratuit
#    resté incomplet 2 jours (plus personne pour l'envoyer) : retiré aussi.
vieux=$(( $(date +%s) - 2 * 86400 ))
h=$(jq -r --argjson v "$vieux" --arg gf "$gf" "[.[] | select((.hash as \$x | \$gf | contains(\"|\" + \$x + \"|\") | not) and (((.category == \"cross-seed\" or .category == \"freeleech\") and ${fini} and .seeding_time >= .mn) or ((.category == \"freeleech\" or .category == \"chasse\") and .progress < 1 and .added_on < \$v))) | .hash] | join(\"|\")" <<<"$list")
if [[ -n "$h" ]]; then
  jq -r --arg h "|$h|" '.[] | select(.hash as $x | $h | contains("|" + $x + "|")) | "retiré (\(.category)) : \(.name), ratio \(.ratio * 100 | floor / 100)"' <<<"$list" | while IFS= read -r l; do log "$l"; done
  qb -o /dev/null --data "hashes=${h}&deleteFiles=true" "${QB}/torrents/delete" || log "retrait refusé par qBittorrent."
fi
# Étiquette de famille (gratuit-jeux, gratuit-films…) des torrents gratuits qui n'en ont pas : lue ci-dessous et par la page Réglages
if jq -e 'any(.[]; .category == "freeleech" and (.tags | contains("gratuit-") | not))' <<<"$list" >/dev/null; then
  podman unshare --rootless-netns python3 -I "__BASE__/scripts/c411-varie.py" "$ip" classer || true
  t=$(qb "${QB}/torrents/info?category=freeleech" | jq -c 'map({key: .hash, value: .tags}) | from_entries') \
    && [[ -n "$t" ]] && list=$(jq -c --argjson t "$t" 'map(.tags = ($t[.hash] // .tags))' <<<"$list")
fi
# 3 bis. Torrents gratuits retirés avec leurs fichiers, partage minimum fait seulement (jamais avant : règle des trackers) :
#    bouton « Nettoyer » de la page Réglages (NET, une famille ou « tout ») ; garde « place » : quand leur place est pleine à
#    95 % ou que le disque approche du seuil du ménage, ceux qui n'échangent plus rien depuis le plus longtemps, jusqu'à
#    rendre un dixième de leur place.
NET="__BASE__/debit/gratuits-nettoyer" net_n=0 net_o=0 net=false choix='[]'
pct=$(df --output=pcent __DL__ 2>/dev/null | tail -1 | tr -dc '0-9' || true)
libres='[.[] | select(.category == "freeleech" and .progress == 1 and .seeding_time >= .mn)]'
if [[ -e "$NET" ]]; then
  net=true; fam=$(head -c 20 "$NET" | tr -cd 'a-z')
  choix=$(jq -c --arg f "${fam:-tout}" "$libres"' | map(select($f == "tout" or any(.tags | split(",")[]; gsub(" "; "") == "gratuit-" + $f)))' <<<"$list")
elif [[ "$FL_GARDE" == place ]]; then
  choix=$(jq -c --argjson b "$(( FL_GO * 1073741824 ))" --argjson plein "$( [[ -n "$pct" ]] && (( pct >= SEUIL - 7 )) && echo true || echo false )" "
    ([.[] | select(.category == \"freeleech\") | .size] | add // 0) as \$pris
    | (if \$pris >= \$b * 0.95 then \$pris - \$b * 0.85 elif \$plein then \$pris * 0.1 else 0 end) as \$rendre
    | ${libres} | sort_by(.last_activity) | reduce .[] as \$t ({o: 0, l: []}; if .o < \$rendre then {o: (.o + \$t.size), l: (.l + [\$t])} else . end) | .l" <<<"$list")
fi
h=$(jq -r 'map(.hash) | join("|")' <<<"${choix:-[]}")
if [[ -n "$h" ]]; then
  if qb -o /dev/null --data "hashes=${h}&deleteFiles=true" "${QB}/torrents/delete"; then
    read -r net_n net_o < <(jq -r '"\(length) \(map(.size) | add // 0)"' <<<"$choix")
    list=$(jq -c --arg h "|$h|" 'map(select(.hash as $x | $h | contains("|" + $x + "|") | not))' <<<"$list")
    log "${net_n} torrent(s) gratuit(s) retiré(s), $(( net_o / 1000000000 )) Go rendus ($( [[ $net == true ]] && echo "demandé depuis la page Réglages" || echo "place pleine" ))."
  else log "torrents gratuits : retrait refusé par qBittorrent."; net=false; fi
fi
[[ "$net" == true ]] && rm -f "$NET"
# État pour la page Réglages : place prise, part qui peut partir (partage minimum fait), dernier nettoyage
GRAT="__BASE__/reglages/gratuits.json"
[[ "$net" == true ]] || (( net_n > 0 )) && dern=$(jq -nc --argjson n "$net_n" --argjson o "$net_o" '{n: $n, octets: $o, quand: (now | floor)}') || dern=$(jq -c '.nettoye // null' "$GRAT" 2>/dev/null)
jq -c --argjson d "${dern:-null}" --argjson b "$FL_GO" --arg g "$FL_GARDE" "{maj: (now | floor), garde: \$g, budget_go: \$b, nettoye: \$d}
  + ([.[] | select(.category == \"freeleech\")] | {n: length, octets: (map(.size) | add // 0)}) + (${libres} | {libre_n: length, libre_octets: (map(.size) | add // 0)})
  + {familles: ([.[] | select(.category == \"freeleech\") | . + {f: ((.tags | capture(\"gratuit-(?<f>[a-z]+)\").f) // \"autre\"), l: (.progress == 1 and .seeding_time >= .mn)}]
     | group_by(.f) | map({key: .[0].f, value: {n: length, octets: (map(.size) | add), libre_n: (map(select(.l)) | length), libre_octets: (map(select(.l) | .size) | add // 0)}}) | from_entries)}" <<<"$list" \
  > "${GRAT}.tmp" 2>/dev/null && chmod 644 "${GRAT}.tmp" && mv -f "${GRAT}.tmp" "$GRAT"
# Films et séries gratuits terminés, à proposer dans « Faire entrer sa collection » (arrmada-arrivages ; jamais la famille adulte)
jq -c --arg dl "__DL__" '[.[] | select(.category == "freeleech" and .progress == 1)
    | ((.tags | capture("gratuit-(?<f>[a-z]+)").f) // "") as $f | ({films: "films", spectacles: "films", series: "series", emissions: "series"}[$f]) as $g | select($g)
    | {genre: $g, chemin: ($dl + (.content_path | ltrimstr("/data/downloads")))}]' <<<"$list" > "__BASE__/reglages/gratuits-videos.json.tmp" 2>/dev/null \
  && mv -f "__BASE__/reglages/gratuits-videos.json.tmp" "__BASE__/reglages/gratuits-videos.json"
# 4. autobrr : en pause si les torrents gratuits ont atteint leur place ou si le disque approche du seuil du ménage
if [[ "$FL" == true ]]; then
  go=$(jq '[.[] | select(.category == "freeleech") | .size] | add // 0 | . / 1073741824 | floor' <<<"$list")
  pct=$(df --output=pcent __DL__ 2>/dev/null | tail -1 | tr -dc '0-9' || true); pct=${pct:-100}   # mesure ratée : rien n'est relancé
  voulu=null
  if (( go >= FL_GO || pct >= SEUIL - 5 )); then voulu=false; elif (( go * 100 < FL_GO * $( [[ $FL_GARDE == place ]] && echo 96 || echo 80 ) && pct < SEUIL - $( [[ $FL_GARDE == place ]] && echo 6 || echo 10 ) )); then voulu=true; fi
  if [[ "$voulu" != null ]]; then
    A="http://127.0.0.1:7474/api" J=$(mktemp)
    pw=$(awk -F= '$1=="AUTHENTIK_BOOTSTRAP_PASSWORD"{print substr($0, index($0, "=") + 1)}' "__ENV__")
    if curl -sf -m 15 -c "$J" -H 'Content-Type: application/json' -X POST -d "$(jq -nc --arg p "$pw" '{username: "admin", password: $p}')" "${A}/auth/login" >/dev/null; then
      f=$(curl -sf -m 15 -b "$J" "${A}/filters" | jq -c '[.[]? | select(.name == "ArrMada : freeleech")][0] // empty')
      if [[ -n "$f" && "$(jq -r .enabled <<<"$f")" != "$voulu" ]]; then
        curl -sf -m 15 -b "$J" -H 'Content-Type: application/json' -X PUT -d "{\"enabled\":${voulu}}" "${A}/filters/$(jq -r .id <<<"$f")/enabled" >/dev/null \
          && log "autobrr $( [[ $voulu == true ]] && echo "repris" || echo "en pause" ) : torrents gratuits ${go} Go sur ${FL_GO}, disque à ${pct} % (ménage à ${SEUIL} %)."
      fi
    fi
    rm -f "$J"
  fi
fi
# 4 ter. Freeleech de tout le site terminé : les torrents gratuits de C411 pas finis seraient décomptés, ils sont mis
#    en pause (étiquette « freeleech-attente ») et repris au freeleech suivant. Une seule fois, à la fin (marque FL_M) :
#    ensuite, un torrent gratuit à lui seul se télécharge normalement. Compte non lu à l'instant : rien ne bouge.
FL_M="__BASE__/debit/freeleech-c411.actif"
fin_freeleech() {
  local fl h
  fl=$(jq -r 'if .etat == "ok" then .freeleech else empty end' "$PROFIL_C411" 2>/dev/null) || return 0
  if [[ "$fl" == true ]]; then
    : > "$FL_M"
    h=$(jq -r '[.[] | select(.tags | contains("freeleech-attente")) | .hash] | join("|")' <<<"$list")
    [[ -n "$h" ]] || return 0
    qb -o /dev/null --data "hashes=${h}" "${QB}/torrents/start" || qb -o /dev/null --data "hashes=${h}" "${QB}/torrents/resume" || return 0
    qb -o /dev/null --data "hashes=${h}&tags=freeleech-attente" "${QB}/torrents/removeTags" || true
    log "Freeleech C411 revenu : torrents en attente repris."
  elif [[ "$fl" == false && -e "$FL_M" ]]; then
    h=$(jq -r '[.[] | select(.category == "freeleech" and .progress < 1 and ((.tags | contains("c411-varie")) or ((.tracker // "") | contains("c411"))) and (.state | test("^(stopped|paused)") | not)) | .hash] | join("|")' <<<"$list")
    if [[ -n "$h" ]]; then
      qb -o /dev/null --data "hashes=${h}" "${QB}/torrents/stop" || qb -o /dev/null --data "hashes=${h}" "${QB}/torrents/pause" || return 0
      qb -o /dev/null --data "hashes=${h}&tags=freeleech-attente" "${QB}/torrents/addTags" || true
      log "Freeleech C411 terminé : torrents gratuits pas finis mis en pause."
    fi
    rm -f "$FL_M"
  fi
}
fin_freeleech
# 4 bis. C411 entièrement gratuit (freeleech de tout le site, lu par l'API) et C411_GRATUITS_VARIES : c411-varie.py prend
#    les torrents du jour dans les catégories que la bibliothèque ne prend pas, une de chaque ; le flux C411 d'autobrr
#    (le premier sorti prend la place) est coupé pendant ce temps, puis remis (marque VARIE_M : jamais un flux coupé à la main).
#    En turbo, le flux reste : les nouveautés ET les catégories variées.
VARIE_M="__BASE__/debit/c411-varie.actif" varie=false
[[ "$FL" == true && "$VARIE" == true ]] && jq -e '(.etat == "ok" or ((.etat == "injoignable" or .etat == "erreur") and (.maj // 0) > now - 7200)) and .freeleech == true and .dl_permis == true' "$PROFIL_C411" >/dev/null 2>&1 && varie=true   # site muet un moment (moins de 2 h) : dernier état lu
couper=$varie; [[ "$TURBO" == true ]] && couper=false
if [[ "$couper" == true && ! -e "$VARIE_M" ]] || [[ "$couper" == false && -e "$VARIE_M" ]]; then
  A="http://127.0.0.1:7474/api" J=$(mktemp) ok=false
  pw=$(awk -F= '$1=="AUTHENTIK_BOOTSTRAP_PASSWORD"{print substr($0, index($0, "=") + 1)}' "__ENV__")
  if curl -sf -m 15 -c "$J" -H 'Content-Type: application/json' -X POST -d "$(jq -nc --arg p "$pw" '{username: "admin", password: $p}')" "${A}/auth/login" >/dev/null \
    && f=$(curl -sf -m 15 -b "$J" "${A}/feeds"); then
    ok=true
    for id in $(jq -r --argjson v "$couper" '.[]? | select((.name | ascii_downcase | startswith("c411")) and .enabled == $v) | .id' <<<"$f"); do
      curl -sf -m 15 -b "$J" -H 'Content-Type: application/json' -X PATCH -d "{\"enabled\":$( [[ $couper == true ]] && echo false || echo true )}" "${A}/feeds/${id}/enabled" >/dev/null || ok=false
    done
  fi
  rm -f "$J"
  if [[ "$ok" == true ]]; then
    if [[ "$couper" == true ]]; then : > "$VARIE_M"; log "C411 entièrement gratuit : catégories variées, ${FL_JOUR} torrent(s) par jour (flux C411 d'autobrr coupé)."
    else rm -f "$VARIE_M"; log "C411 : flux C411 d'autobrr remis$( [[ $varie == true ]] && echo " (turbo : avec les catégories variées)" || echo ", fin des catégories variées" )."; fi
  else log "autobrr : flux C411 non modifié, nouvel essai au prochain passage."; fi
fi
if [[ "$varie" == true ]] && (( go < FL_GO && pct < SEUIL - 5 )); then
  podman unshare --rootless-netns python3 -I "__BASE__/scripts/c411-varie.py" "$ip" "$FL_JOUR" "$FL_TAILLE" "$(( FL_GO - go ))" "$ADULTE" || true
fi
# 4 quater. Chasse à la demande (CHASSE_DEMANDE_GO par jour, 0 : jamais) : petits torrents C411 très attendus.
#    Ils comptent dans le « reçu » : rien sous un ratio de 4, sans compte lu dans les 2 h ou disque presque plein.
CHASSE=__CHASSE__ CHASSE_FIN=__CHASSE_FIN__
chasse_echue() {   # durée ou date atteinte : plus de chasse, et une demande comme celle de la page Réglages la coupe
  (( CHASSE_FIN > 0 && $(date +%s) >= CHASSE_FIN )) || return 0
  CHASSE=0
  [[ "$(cat "__BASE__/debit/chasse-fin" 2>/dev/null)" == "$CHASSE_FIN" ]] && return 0
  echo '{"retirer":["CHASSE_DEMANDE_GO","CHASSE_DUREE","CHASSE_JUSQUA"]}' > "__BASE__/reglages/demandes/.chasse-fin" \
    && mv -f "__BASE__/reglages/demandes/.chasse-fin" "__BASE__/reglages/demandes/chasse-fin.json" \
    && echo "$CHASSE_FIN" > "__BASE__/debit/chasse-fin" && log "Chasse à la demande terminée."
}
chasse_echue
if (( CHASSE > 0 && pct < SEUIL - 5 )) \
   && jq -e '(.maj // 0) > now - 7200 and .dl_permis == true and (.ratio // 0) >= 4' "$PROFIL_C411" >/dev/null 2>&1; then
  podman unshare --rootless-netns python3 -I "__BASE__/scripts/c411-varie.py" "$ip" chasse "$CHASSE" "$ADULTE" || true
fi
# 5. Refus d'un tracker privé : un tracker qui bloque le téléchargement (marge ou ratio épuisé, compte suspendu...)
#    donne son motif, mais qBittorrent n'affiche que « timed out ». Quand un torrent privé reste sans aucun tracker
#    fonctionnel, une annonce de contrôle (au plus toutes les 6 h par tracker, par le VPN) lit le motif ; l'annonce est
#    aussitôt retirée (event=stopped) si le tracker l'accepte. Motifs dans __BASE__/debit/trackers-refus.txt, lus par
#    le bilan de santé (arrmada-doctor-doctor) ; ligne effacée dès que le tracker accepte à nouveau.
REFUS="__BASE__/debit/trackers-refus.txt"; mkdir -p "${REFUS%/*}"; touch "$REFUS"
port=$(qb "${QB}/app/preferences" | jq -r '.listen_port // 6881') || port=6881
declare -A vu=()
RETIRES="${REFUS%/*}/torrents-retires.txt"   # torrents que leur site a retirés : ils ne disent rien du compte
while IFS= read -r h; do
  tr_json=$(qb "${QB}/torrents/trackers?hash=${h}") || continue
  jq -e '[.[] | select(.url | test("^https?://")) | .status] | length > 0 and all(. != 2)' <<<"$tr_json" >/dev/null || continue
  grep -qxF "$h" "$RETIRES" 2>/dev/null && continue
  url=$(jq -r '[.[] | select(.url | test("^https?://")) | .url][0]' <<<"$tr_json"); hote=${url#*://}; hote=${hote%%/*}
  [[ -n "${vu[$hote]:-}" ]] && continue; vu[$hote]=1
  dern=$(awk -F'\t' -v h="$hote" '$1==h{print $2}' "$REFUS"); [[ -n "$dern" ]] && (( $(date +%s) - dern < 21600 )) && continue
  q="info_hash=$(sed 's/../%&/g' <<<"$h")&peer_id=-qB5310-arrmadactl00&port=${port}&uploaded=0&downloaded=0&left=1&compact=1&numwant=0"
  rep=$(podman exec qbittorrent curl -s -m 30 "${url}?${q}" 2>/dev/null </dev/null | tr -c '[:print:]' ' ') || continue
  [[ -n "$rep" ]] || continue
  grep -v "^${hote}	" "$REFUS" > "${REFUS}.tmp"
  if [[ "$rep" == *"failure reason"* ]]; then
    r=${rep#*failure reason}; n=${r%%:*}; r=${r#*:}; [[ "$n" =~ ^[0-9]+$ ]] && r=${r:0:n}
    # Motif propre à ce torrent (retiré du site, inconnu) : ce n'est pas un refus, un autre torrent sera interrogé
    if grep -qiE 'torrent (has been |was |is )?(removed|deleted|not found|not registered|unregistered)|(dead|unregistered|unknown|nuked|trumped) torrent|^unregistered' <<<"$r"; then
      echo "$h" >> "$RETIRES"; unset 'vu[$hote]'; rm -f "${REFUS}.tmp"
      log "${hote} : un torrent retiré du site (« ${r} »), les autres ne sont pas concernés."
      continue
    fi
    printf '%s\t%s\t%s\n' "$hote" "$(date +%s)" "$r" >> "${REFUS}.tmp"
    log "${hote} refuse le téléchargement : « ${r} » (le partage continue ; voir le site du tracker)."
  else
    podman exec qbittorrent curl -s -m 30 -o /dev/null "${url}?${q}&event=stopped" 2>/dev/null </dev/null || true
  fi
  mv -f "${REFUS}.tmp" "$REFUS"
done < <(jq -r '.[] | select(.private == true and .progress < 1 and (.state == "stalledDL" or .state == "metaDL" or ((.tags // "") | split(", ") | index("tracker-bloque")))) | .hash' <<<"$list")
# 6. Pendant un refus (marge épuisée...), les téléchargements de ce tracker sont mis en pause (étiquette tracker-bloque) :
#    ils libèrent la file au lieu d'attendre pour rien. Repris quand plus aucun tracker ne refuse (contrôle ci-dessus,
#    qui teste aussi les torrents en pause).
bloques=$(cut -f1 "$REFUS" | while IFS= read -r x; do [[ -n "$x" ]] && tronc "$x"; done | sort -u | paste -sd'|')   # api.c411.org : c411
h=$(jq -r --arg b "$bloques" '($b | split("|") | map(select(. != ""))) as $hs | [.[] | select(.private == true and .progress < 1
      and (.state | test("^(stopped|paused)") | not) and (((.tracker // "") + " " + (.magnet_uri // "")) as $t | any($hs[]; . as $x | $t | contains($x))))
      | .hash] | join("|")' <<<"$list")
if [[ -n "$h" ]]; then
  qb -o /dev/null --data "hashes=${h}&tags=tracker-bloque" "${QB}/torrents/addTags" \
    && { qb -o /dev/null --data "hashes=${h}" "${QB}/torrents/stop" || qb -o /dev/null --data "hashes=${h}" "${QB}/torrents/pause"; } \
    && log "$(tr '|' '\n' <<<"$h" | wc -l) téléchargement(s) mis en pause : tracker qui refuse (${bloques//|/, })."
fi
[[ -z "$bloques" ]] && h=$(jq -r '[.[] | select((.tags // "") | split(", ") | index("tracker-bloque")) | .hash] | join("|")' <<<"$list") || h=""
if [[ -n "$h" ]]; then
  demarrer "$h" && qb -o /dev/null --data "hashes=${h}&tags=tracker-bloque" "${QB}/torrents/removeTags" \
    && log "$(tr '|' '\n' <<<"$h" | wc -l) téléchargement(s) repris : le tracker accepte de nouveau."
fi
# 7. Protection du ratio (RATIO_GARDE) : tant qu'un tracker refuse, ses recherches automatiques sont coupées dans
#    Prowlarr (profil « ArrMada ratio en pause » : ni veille ni recherche automatique, recherche manuelle possible),
#    ses téléchargements bloqués encore vides sont rendus au bout de ABANDON_H heures (Radarr, Sonarr… les cherchent
#    ailleurs ; un seul est gardé pour savoir quand il accepte de nouveau), et le profil d'avant revient REPRISE_H heures
#    après le déblocage. État : GARDE_ETAT (id, tronc, profil d'avant, coupé le, débloqué le).
K=$(awk -F= '$1=="PROWLARR_API_KEY"{print $2}' "__ENV__" 2>/dev/null) P="http://127.0.0.1:9696/api/v1" NOM_PAUSE="ArrMada ratio en pause"
papi() { curl -sf -m 60 -H "X-Api-Key: ${K}" "${P}/$1"; }
penvoi() { curl -sf -m 60 -X "$1" -H "X-Api-Key: ${K}" -H "Content-Type: application/json" -d "$3" "${P}/$2"; }
touch "$GARDE_ETAT"; now=$(date +%s)
if [[ -n "$K" ]] && idx=$(papi indexer); then
  if [[ -n "$troncs" ]]; then
    pause=$(papi appprofile | jq -r --arg n "$NOM_PAUSE" '[.[] | select(.name == $n)][0].id // empty')
    [[ -n "$pause" ]] || pause=$(penvoi POST appprofile "$(jq -nc --arg n "$NOM_PAUSE" '{name:$n, enableRss:false, enableAutomaticSearch:false, enableInteractiveSearch:true, minimumSeeders:1}')" | jq -r '.id // empty')
    while IFS=$'\t' read -r id tr ap nom; do
      [[ -n "$id" && -n "$pause" && "$ap" != "$pause" ]] || continue
      ij=$(papi "indexer/${id}") || continue
      if penvoi PUT "indexer/${id}?forceSave=true" "$(jq -c --argjson p "$pause" '.appProfileId = $p' <<<"$ij")" >/dev/null; then
        awk -F'\t' -v i="$id" '$1 != i' "$GARDE_ETAT" > "${GARDE_ETAT}.tmp"; printf '%s\t%s\t%s\t%s\t0\n' "$id" "$tr" "$ap" "$now" >> "${GARDE_ETAT}.tmp"
        mv -f "${GARDE_ETAT}.tmp" "$GARDE_ETAT"; log "${nom} : recherches automatiques coupées (le tracker bloque le téléchargement)."
      fi
    done < <(jq -r --arg t "$troncs" '($t | split("|")) as $ts | .[] | (((.name // "") + " " + ((.indexerUrls // []) | join(" ")))
             | ascii_downcase) as $x | ([$ts[] | select(. as $y | $x | contains($y))][0] // empty) as $tr | "\(.id)\t\($tr)\t\(.appProfileId)\t\(.name)"' <<<"$idx")
  fi
  # Reprise : tracker débloqué depuis REPRISE_H heures (ou protection coupée) -> profil d'avant
  while IFS=$'\t' read -r id tr ap coupe libre; do
    [[ -n "$id" ]] || continue
    if [[ "$GARDE" == true && "|${troncs}|" == *"|${tr}|"* ]]; then libre=0
    elif [[ "$GARDE" == true ]] && (( libre == 0 )); then libre=$now
    fi
    if [[ "$GARDE" != true ]] || (( libre > 0 && now - libre >= REPRISE_H * 3600 )); then
      ij=$(papi "indexer/${id}") || { printf '%s\t%s\t%s\t%s\t%s\n' "$id" "$tr" "$ap" "$coupe" "$libre"; continue; }
      if penvoi PUT "indexer/${id}?forceSave=true" "$(jq -c --argjson p "$ap" '.appProfileId = $p' <<<"$ij")" >/dev/null; then
        log "$(jq -r .name <<<"$ij") : recherches automatiques reprises (tracker débloqué)." >&2; continue
      fi
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$id" "$tr" "$ap" "$coupe" "$libre"
  done < "$GARDE_ETAT" > "${GARDE_ETAT}.tmp" && mv -f "${GARDE_ETAT}.tmp" "$GARDE_ETAT"
fi
# 8. Adresse de secours de C411 (tk.c411.tw, même passkey) ajoutée aux torrents qui ne connaissent que c411.org :
#    même niveau que l'adresse principale, donc interrogée seulement si celle-ci ne répond plus (procédure du site).
#    Seulement les torrents qui annoncent avec une passkey de c411.org ; 200 au plus par passage (une requête chacun).
if md=$(qb "${QB}/sync/maindata"); then
  n=0
  while IFS=$'\t' read -r h pk; do
    qb -o /dev/null --data-urlencode "hash=${h}" --data-urlencode "urls=https://tk.c411.tw/announce/${pk}" "${QB}/torrents/addTrackers" && n=$(( n + 1 ))
  done < <(jq -r '(.trackers // {}) | to_entries | (map(select(.key | test("^https?://tk\\.c411\\.tw/"))) | map(.value[]) | unique) as $ok
      | map(select(.key | test("^https?://(www\\.)?c411\\.org/announce/[0-9a-f]{32}")) | {pk: (.key | capture("/announce/(?<p>[0-9a-f]{32})").p), h: .value[]})
      | map(select(.h as $x | $ok | index($x) | not)) | unique_by(.h) | .[:200][] | "\(.h)\t\(.pk)"' <<<"$md" 2>/dev/null)
  (( n > 0 )) && log "${n} torrent(s) C411 : adresse de secours tk.c411.tw ajoutée (utilisée seulement si c411.org ne répond plus)."
fi
# Téléchargements bloqués encore vides : rendus (le plus récent gardé comme témoin du blocage)
if [[ -n "$troncs" ]]; then
  for tr in ${troncs//|/ }; do
    depuis=$(awk -F'\t' -v t="$tr" '$2 == t {print $4; exit}' "$GARDE_ETAT"); [[ -n "$depuis" ]] || continue
    (( now - depuis >= ABANDON_H * 3600 )) || continue
    h=$(jq -r --arg t "$tr" '[.[] | select(.private == true and .progress < 1 and .downloaded == 0 and ((.tags // "") | split(", ") | index("tracker-bloque"))
         and (((.tracker // "") + " " + (.magnet_uri // "")) | contains($t)))] | sort_by(.added_on) | .[:-1] | map(.hash) | join("|")' <<<"$list")
    [[ -n "$h" ]] || continue
    qb -o /dev/null --data "hashes=${h}&deleteFiles=true" "${QB}/torrents/delete" \
      && log "$(tr '|' '\n' <<<"$h" | wc -l) téléchargement(s) bloqué(s) sur ${tr} rendu(s) : Radarr, Sonarr… les chercheront ailleurs."
  done
fi
# 9. Freeleech sur un tracker privé : il passe devant les autres (freeleech-priorite.py ; priorités remises ensuite)
python3 -I "__BASE__/scripts/freeleech-priorite.py" || true
exit 0

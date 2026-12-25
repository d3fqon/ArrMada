#!/usr/bin/env bash
# Généré par __SCRIPT__ : priorité à la maison sur les petites connexions (debit-auto.timer, en __USER__).
#   debit-auto.sh          applique la règle de l'heure (toutes les 10 min)
#   debit-auto.sh mesure   remesure la connexion (chaque lundi vers 3 h 40, ou à la main)
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=debit-auto.service ; état : __BASE__/debit/etat.json
set -uo pipefail
export LC_NUMERIC=C   # sinon awk écrit « 7,9 » (locale française) et les calculs suivants lisent 7 ou 0
MODE="__MODE__"
SEUIL_DOWN=__SEUIL_DOWN__ SEUIL_UP=__SEUIL_UP__
CREUSES="__CREUSES__" CH_SEM="__CH_SEM__" CH_WE="__CH_WE__"
PART_CH=__PART_CH__ PART_NO=__PART_NO__
DIR="__BASE__/debit" HIST="__BASE__/debit/mesures.txt"
log() { echo "[debit-auto] $*"; }
ip=$(podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' gluetun 2>/dev/null)
QB="http://${ip:-0.0.0.0}:8080/api/v2"
qb() { [[ -n "$ip" ]] && podman unshare --rootless-netns curl -sf -m 15 "$@"; }
limites() {   # $1 = descente, $2 = montée, en octets/s (0 = illimité) ; ne touche à rien si déjà en place
  local d u
  d=$(qb "${QB}/transfer/downloadLimit") || return 1
  u=$(qb "${QB}/transfer/uploadLimit") || return 1
  [[ "$d" != "$1" ]] && { qb -o /dev/null --data "limit=$1" "${QB}/transfer/setDownloadLimit" || return 1; }
  [[ "$u" != "$2" ]] && { qb -o /dev/null --data "limit=$2" "${QB}/transfer/setUploadLimit" || return 1; }
  return 0
}
ms() { date +%s%3N; }   # millisecondes entières : pas de calcul flottant sur l'heure (awk l'écrirait 1.79e+09)
mesure() {
  # Torrents bridés à 1 Ko/s pendant la mesure (sinon ils occupent la ligne et faussent le résultat), puis on laisse
  # la ligne se vider quelques secondes. La règle de l'heure est réappliquée juste après.
  limites 1024 1024 && sleep 8 || log "qBittorrent injoignable : mesure faite sans brider les torrents (résultat peut-être sous-estimé)."
  local t0 fin n=0 o d u reste
  # Descente : requêtes de 25 Mo à la suite pendant ~8 s (le service refuse plus de 50 Mo par requête)
  t0=$(ms); fin=$(( t0 + 8000 ))
  while (( (reste = fin - $(ms)) > 500 )); do
    o=$(curl -s -o /dev/null -m "$(( reste / 1000 )).$(( reste % 1000 / 100 ))" -w '%{size_download}' "https://speed.cloudflare.com/__down?bytes=25000000" 2>/dev/null) || true
    o=${o%.*}; o=${o:-0}
    n=$(( n + o ))
    (( o > 0 )) || break
  done
  d=$(awk -v n="$n" -v ms="$(( $(ms) - t0 ))" 'BEGIN{printf "%.1f", n * 8 / 1e6 / (ms / 1000)}')
  # Montée : 50 Mo envoyés, arrêtés au bout de 8 s
  u=$(head -c 50000000 /dev/zero | curl -s -o /dev/null -m 8 -w '%{speed_upload}' --data-binary @- "https://speed.cloudflare.com/__up" 2>/dev/null) || true
  u=$(awk -v s="${u:-0}" 'BEGIN{printf "%.1f", s * 8 / 1e6}')
  if awk -v d="$d" -v u="$u" 'BEGIN{exit !(d > 0.1 && u > 0.05)}'; then
    echo "$(date '+%F %H:%M') $d $u" >> "$HIST"
    tail -n 4 "$HIST" > "$HIST.tmp" && mv -f "$HIST.tmp" "$HIST"   # 4 dernières mesures
    log "Mesure : ${d} Mb/s en descente, ${u} Mb/s en montée."
  else
    log "Mesure impossible (Internet coupé, ou service de mesure injoignable) : mesures précédentes gardées."
  fi
}
dans_plage() {   # $1 = "début-fin" (fin exclue, passage de minuit possible), $2 = heure → vrai si l'heure y est
  local a=${1%-*} b=${1#*-} h=$2
  if (( a <= b )); then (( h >= a && h < b )); else (( h >= a || h < b )); fi
}

[[ "${1:-}" == "mesure" ]] && mesure
[[ -s "$HIST" ]] || mesure   # 1re fois : pas encore de mesure
# Capacité = meilleure des 4 dernières mesures (une mesure faite pendant un gros usage de la maison sous-estime)
read -r cap_d cap_u < <(awk '{if ($3 > d) d = $3; if ($4 > u) u = $4} END{printf "%s %s\n", d + 0, u + 0}' "$HIST" 2>/dev/null)
cap_d=${cap_d:-0} cap_u=${cap_u:-0}
petite=$(awk -v d="$cap_d" -v u="$cap_u" -v sd="$SEUIL_DOWN" -v su="$SEUIL_UP" 'BEGIN{print (d > 0 && (d < sd || u < su)) ? 1 : 0}')
h=$((10#$(date +%H))); jour=$(date +%u)
if [[ "$MODE" == false ]] || [[ "$MODE" != true && "$petite" == 0 ]] || awk -v d="$cap_d" 'BEGIN{exit !(d == 0)}'; then
  periode="libre"; part_d=100; part_u=100
  [[ "$MODE" == false ]] && raison="priorité désactivée (DEBIT_PRIORITE=false)" || raison="connexion assez rapide (${cap_d} / ${cap_u} Mb/s)"
  awk -v d="$cap_d" 'BEGIN{exit !(d == 0)}' && raison="débit pas encore mesuré"
elif dans_plage "$CREUSES" "$h"; then
  periode="heures creuses"; part_d=100; part_u=90; raison="vannes ouvertes"
elif { (( jour >= 6 )) && dans_plage "$CH_WE" "$h"; } || { (( jour < 6 )) && dans_plage "$CH_SEM" "$h"; }; then
  periode="heures chargées"; part_d=$PART_CH; part_u=$PART_CH; raison="priorité à la maison"
else
  periode="heures normales"; part_d=$PART_NO; part_u=$PART_NO; raison="partage"
fi
# Octets/s ; 100 % = illimité (0) ; plancher de 8 Ko/s (les torrents restent connectés), assez bas pour ne pas
# dépasser la part voulue même sur une montée ADSL de 1 Mb/s (25 % = 31 Ko/s)
oct() { awk -v c="$1" -v p="$2" 'BEGIN{ if (p >= 100) { print 0; exit } v = int(c * 1e6 / 8 * p / 100); print (v < 8192 ? 8192 : v) }'; }
lim_d=$(oct "$cap_d" "$part_d"); lim_u=$(oct "$cap_u" "$part_u")
txt() { [[ "$1" == 0 ]] && echo "illimitée" || awk -v o="$1" 'BEGIN{m = o * 8 / 1e6; printf (m < 1 ? "limitée à %.2f Mb/s" : "limitée à %.1f Mb/s"), m}'; }
prec=$(jq -r '.periode // ""' "$DIR/etat.json" 2>/dev/null)
if limites "$lim_d" "$lim_u"; then
  [[ "$prec" != "$periode" ]] && log "${periode^} (${raison}) : torrents en descente $(txt "$lim_d"), en montée $(txt "$lim_u") (ligne : ${cap_d} / ${cap_u} Mb/s)."
  jq -n --arg p "$periode" --arg r "$raison" --argjson cd "$cap_d" --argjson cu "$cap_u" --argjson ld "$lim_d" --argjson lu "$lim_u" \
    --argjson pt "$petite" '{periode:$p, raison:$r, petite_connexion:($pt == 1), capacite_mbps:{descente:$cd, montee:$cu},
      limite_octets_s:{descente:$ld, montee:$lu}, maj:now|floor}' > "$DIR/etat.json.tmp" && mv -f "$DIR/etat.json.tmp" "$DIR/etat.json"
else
  log "qBittorrent injoignable (VPN en cours de connexion ?) : limites réappliquées au prochain passage."
fi
# File d'attente de qBittorrent selon la ligne : 3 téléchargements à la fois conviennent à une petite connexion, mais
# brident la fibre. Les torrents au point mort (moins de 2 Ko/s pendant 1 min : sans source, ou terminés que personne
# ne réclame) ne comptent plus dans les limites de téléchargements et de partages, mais libtorrent les compte toujours
# dans le plafond global de torrents actifs : ce plafond est donc large (sinon une poignée de torrents sans source
# occupe toutes les places et la file entière attend, y compris les partages utiles au ratio). Une limite changée à la main dans
# qBittorrent est ensuite respectée (seules les valeurs posées ici, ou d'usine, sont ajustées).
file_attente() {
  local cur d u t lent ref ad=3 au=6 at=15
  if   awk -v c="$cap_d" 'BEGIN{exit !(c >= 300)}'; then ad=8 au=15 at=40
  elif awk -v c="$cap_d" 'BEGIN{exit !(c >= 100)}'; then ad=5 au=10 at=25
  elif awk -v c="$cap_d" 'BEGIN{exit !(c > 0 && c < 30)}'; then ad=2 au=4 at=10; fi
  cur=$(qb "${QB}/app/preferences") || return 0
  read -r d u t lent < <(jq -r '"\(.max_active_downloads) \(.max_active_uploads) \(.max_active_torrents) \(.dont_count_slow_torrents)"' <<<"$cur")
  ref=$(cat "$DIR/file-attente.txt" 2>/dev/null) || ref="3 3 5"   # 3 3 5 = valeurs d'usine (et des petites configs)
  [[ "$d $u $t" == "$ref" ]] || return 0
  [[ "$d $u $t $lent" == "$ad $au $at true" ]] && return 0
  qb -o /dev/null --data-urlencode "json={\"max_active_downloads\":${ad},\"max_active_uploads\":${au},\"max_active_torrents\":${at},\"dont_count_slow_torrents\":true}" \
    "${QB}/app/setPreferences" || return 0
  echo "$ad $au $at" > "$DIR/file-attente.txt"
  log "File d'attente de qBittorrent : ${ad} téléchargements, ${au} partages et ${at} torrents actifs à la fois (ligne : ${cap_d} Mb/s) ; les torrents au point mort n'y comptent plus."
}
file_attente

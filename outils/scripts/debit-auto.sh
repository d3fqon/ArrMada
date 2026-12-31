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
PALIER="__PALIER__" QBIT="__QBIT__"   # palier de qBittorrent (page Réglages) et ses limites
NUIT="__NUIT__" QBIT_NUIT="__QBIT_TURBO__"   # turbo pendant les heures creuses (auto : connexion rapide seulement)
TURBO_FIN=__TURBO_FIN__ DEMANDES="__BASE__/reglages/demandes"   # Turbo temporaire : échéance (0 = aucun)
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
# Turbo temporaire échu : une demande comme celle de la page Réglages retire TURBO_DUREE et TURBO_JUSQUA et relance le script, qui reprend
# les réglages enregistrés (les limites de qBittorrent, elles, sont remises tout de suite ci-dessous)
turbo_echu() {
  (( ${TURBO_FIN:-0} > 0 && $(date +%s) >= ${TURBO_FIN:-0} )) || return 0
  [[ "$(cat "$DIR/turbo-fin" 2>/dev/null)" == "$TURBO_FIN" ]] && return 0
  echo '{"retirer":["TURBO_DUREE","TURBO_JUSQUA"]}' > "$DEMANDES/.turbo-fin" && mv -f "$DEMANDES/.turbo-fin" "$DEMANDES/turbo-fin.json" \
    && echo "$TURBO_FIN" > "$DIR/turbo-fin" && log "Turbo temporaire terminé : retour à vos réglages."
}
turbo_echu
if [[ "$PALIER" == turbo ]] || (( ${TURBO_FIN:-0} > $(date +%s) )); then   # débridage demandé : aucune limite, même aux heures de pointe
  periode="turbo"; part_d=100; part_u=100; raison="mode turbo : aucun bridage"
elif [[ "$MODE" == false ]] || [[ "$MODE" != true && "$petite" == 0 ]] || awk -v d="$cap_d" 'BEGIN{exit !(d == 0)}'; then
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
# Limites de qBittorrent selon son palier (page Réglages ; automatique : celui des torrents gratuits) : téléchargements, envois et torrents
# actifs, connexions et personnes servies à la fois. Sur une petite ligne, elles sont rabaissées (sauf en turbo). Les
# torrents au point mort (moins de 2 Ko/s pendant 1 min : sans source, ou terminés que personne ne réclame) ne comptent
# plus dans les limites de téléchargements et de partages, mais libtorrent les compte toujours dans le plafond global de
# torrents actifs : ce plafond est donc large (sinon une poignée de torrents sans source occupe toutes les places).
# Une limite changée à la main dans qBittorrent est respectée ; choisir un autre palier la remplace.
file_attente() {
  local cur ad au at mc mct mu mut actif lien ref_p="" ref_a="" ref_l="" vise_a vise_l
  read -r ad au at mc mct mu mut <<<"$QBIT"
  [[ -n "${mut:-}" ]] || return 0
  if [[ "$PALIER" != turbo && "$PALIER" != sur_mesure ]]; then
    if   awk -v c="$cap_d" 'BEGIN{exit !(c > 0 && c < 30)}'; then (( ad > 2 )) && ad=2
    elif awk -v c="$cap_d" 'BEGIN{exit !(c > 0 && c < 100)}'; then (( ad > 3 )) && ad=3; fi
    if   awk -v c="$cap_u" 'BEGIN{exit !(c > 0 && c < 20)}'; then (( mu > 10 )) && mu=10; (( mut > 4 )) && mut=4
    elif awk -v c="$cap_u" 'BEGIN{exit !(c > 0 && c < 100)}'; then (( mu > 40 )) && mu=40; fi
  fi
  cur=$(qb "${QB}/app/preferences") || return 0
  read -r actif lien < <(jq -r '"\(.max_active_downloads),\(.max_active_uploads),\(.max_active_torrents) \(.max_connec),\(.max_connec_per_torrent),\(.max_uploads),\(.max_uploads_per_torrent)"' <<<"$cur")
  [[ -n "${lien:-}" ]] || return 0
  vise_a="$ad,$au,$at" vise_l="$mc,$mct,$mu,$mut"
  if [[ -r "$DIR/qbit-limites.txt" ]]; then read -r ref_p ref_a ref_l < "$DIR/qbit-limites.txt" || true
  else
    # Première fois : seules les valeurs posées par ArrMada, ou d'usine, sont remplacées.
    ref_a=$(tr ' ' ',' < "$DIR/file-attente.txt" 2>/dev/null) || ref_a="3,3,5"
    ref_l="$lien"; [[ "$lien" == 200,50,20,4 || "$lien" == 500,100,20,4 ]] || ref_l=à-la-main
    ref_p="$PALIER"
  fi
  # Palier changé : ses valeurs remplacent tout. Sinon, seul ce qui n'a pas été retouché à la main suit.
  if [[ "$ref_p" == "$PALIER" ]]; then
    [[ "$actif" == "$ref_a" ]] || vise_a="$actif"
    [[ "$lien" == "$ref_l" ]] || vise_l="$lien"
  fi
  if [[ "$actif $lien" != "$vise_a $vise_l" ]]; then
    IFS=, read -r ad au at <<<"$vise_a"; IFS=, read -r mc mct mu mut <<<"$vise_l"
    qb -o /dev/null --data-urlencode "json={\"max_active_downloads\":${ad},\"max_active_uploads\":${au},\"max_active_torrents\":${at},\"max_connec\":${mc},\"max_connec_per_torrent\":${mct},\"max_uploads\":${mu},\"max_uploads_per_torrent\":${mut},\"dont_count_slow_torrents\":true}" \
      "${QB}/app/setPreferences" || return 0
    log "qBittorrent, palier ${PALIER} : ${ad} téléchargements, ${au} envois et ${at} torrents actifs, ${mc} connexions, ${mu} personnes servies à la fois."
  fi
  # Retenu : les valeurs posées (ce qui a été gardé à la main reste différent de la référence).
  [[ "$vise_a" == "$actif" && "$ref_p" == "$PALIER" && "$actif" != "$ref_a" ]] && vise_a="$ref_a"
  [[ "$vise_l" == "$lien" && "$ref_p" == "$PALIER" && "$lien" != "$ref_l" ]] && vise_l="$ref_l"
  echo "$PALIER $vise_a $vise_l" > "$DIR/qbit-limites.txt"
}
# Turbo la nuit (réglage « Turbo la nuit ») : pendant les heures creuses, qBittorrent prend les limites Turbo. Celles du
# jour (retouches à la main comprises) sont mises de côté puis remises au matin ; qbit-limites.txt n'est pas touché.
nuit_turbo() {
  [[ "$PALIER" != turbo ]] || return 1
  (( ${TURBO_FIN:-0} > $(date +%s) )) && return 0   # Turbo temporaire, à toute heure
  dans_plage "$CREUSES" "$h" || return 1
  [[ "$NUIT" == true ]] && return 0
  [[ "$NUIT" == auto && "$petite" == 0 ]] && awk -v d="$cap_d" 'BEGIN{exit !(d > 0)}'
}
turbo_de_nuit() {   # vrai tant que la nuit tient qBittorrent : les limites du jour attendront
  local cur ad au at mc mct mu mut jour_f="$DIR/qbit-jour.json"
  if nuit_turbo; then
    [[ -e "$jour_f" ]] && return 0
    cur=$(qb "${QB}/app/preferences") || return 0
    jq -ce '{max_active_downloads, max_active_uploads, max_active_torrents, max_connec, max_connec_per_torrent, max_uploads, max_uploads_per_torrent}
      | select(.max_connec != null)' <<<"$cur" > "$jour_f.tmp" && mv -f "$jour_f.tmp" "$jour_f" || return 0
    read -r ad au at mc mct mu mut <<<"$QBIT_NUIT"
    qb -o /dev/null --data-urlencode "json={\"max_active_downloads\":${ad},\"max_active_uploads\":${au},\"max_active_torrents\":${at},\"max_connec\":${mc},\"max_connec_per_torrent\":${mct},\"max_uploads\":${mu},\"max_uploads_per_torrent\":${mut},\"dont_count_slow_torrents\":true}" \
      "${QB}/app/setPreferences" || { rm -f "$jour_f"; return 0; }
    local quoi="turbo de nuit"; (( ${TURBO_FIN:-0} > $(date +%s) )) && quoi="Turbo temporaire"
    log "qBittorrent, ${quoi} : ${ad} téléchargements et ${au} envois à la fois, ${mc} connexions, ${mu} personnes servies."
    return 0
  fi
  [[ -e "$jour_f" ]] || return 1
  qb -o /dev/null --data-urlencode "json=$(< "$jour_f")" "${QB}/app/setPreferences" || return 0
  rm -f "$jour_f"; log "Fin du turbo : limites d'avant de qBittorrent remises."
  return 1
}
turbo_de_nuit || file_attente

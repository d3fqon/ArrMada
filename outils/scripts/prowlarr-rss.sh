#!/usr/bin/env bash
# Généré par __SCRIPT__ : veille (RSS) retirée aux sites qui exigent le contrôle Cloudflare (prowlarr-rss.timer,
# toutes les heures, en __USER__). Un site qui ne passe plus par FlareSolverr depuis 14 jours retrouve sa veille.
#   prowlarr-rss.sh [durée]   durée de journal de FlareSolverr lue (65m par défaut ; ex. 48h au premier passage)
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=prowlarr-rss.service ; état : __BASE__/scripts/prowlarr-cloudflare.txt
set -uo pipefail
PROTEGES="__VOULUS__,showRSS" ETAT="__BASE__/scripts/prowlarr-cloudflare.txt" JOURS=14 NOM="ArrMada recherches seulement"
K=$(awk -F= '$1=="PROWLARR_API_KEY"{print $2}' "__ENV__" 2>/dev/null) P="http://127.0.0.1:9696/api/v1"
log() { echo "[prowlarr-rss] $*"; }
api() { curl -sf -m 30 -H "X-Api-Key: ${K}" "${P}/$1"; }
envoi() { curl -sf -m 30 -X "$1" -H "X-Api-Key: ${K}" -H "Content-Type: application/json" -d "$3" "${P}/$2"; }
dom() { sed -E 's|^https?://||; s|[/:].*||; s|^www[0-9]*\.||'; }
p=$(cat /run/arrmada-deploy.pid 2>/dev/null) && [[ -n "$p" && -d "/proc/$p" ]] && exit 0   # déploiement en cours
[[ -n "$K" ]] || exit 0
now=$(date +%s); touch "$ETAT"
# 1. Sites passés par FlareSolverr (Prowlarr ne l'appelle que devant un contrôle Cloudflare) : date du dernier passage
while IFS= read -r d; do
  [[ -n "$d" ]] || continue
  awk -v d="$d" '$1 != d' "$ETAT" > "$ETAT.tmp"; echo "$d $now" >> "$ETAT.tmp"; mv -f "$ETAT.tmp" "$ETAT"
# Journal de FlareSolverr (« Incoming request … 'url': '…' ») ou de Byparr (« From: 127.0.0.1 at … : https://… »)
done < <(podman logs --since "${1:-65m}" flaresolverr 2>&1 | grep -oE "Incoming request => POST /v1 body: \{.*'url': '[^']*|^INFO: +From: [^ ]+ at [0-9: -]+: https?://[^ ]*" \
         | sed -E "s|.*'url': '||; s|^INFO: +From: [^ ]+ at [0-9: -]+: ||" | dom | sort -u)
# 2. Profils : celui de Prowlarr (veille + recherches) et « recherches seulement », créé au besoin
std=$(api appprofile | jq -r --arg n "$NOM" '[.[] | select(.name != $n)][0].id // empty')
rech=$(api appprofile | jq -r --arg n "$NOM" '[.[] | select(.name == $n)][0].id // empty')
[[ -n "$rech" ]] || rech=$(envoi POST appprofile "$(jq -nc --arg n "$NOM" '{name:$n, enableRss:false, enableAutomaticSearch:true,
  enableInteractiveSearch:true, minimumSeeders:1}')" | jq -r '.id // empty')
[[ -n "$std" && -n "$rech" ]] || { log "Prowlarr injoignable ou profils introuvables : nouvel essai dans 1 h."; exit 0; }
# 3. Chaque site sur le bon profil (un profil choisi à la main, autre que ces deux-là, n'est jamais touché)
limite=$(( now - JOURS * 86400 )) n=0
while IFS= read -r ij; do
  nom=$(jq -r .name <<<"$ij") cur=$(jq -r .appProfileId <<<"$ij")
  [[ "$cur" == "$std" || "$cur" == "$rech" ]] || continue
  d=$(jq -r '([.fields[]? | select(.name == "baseUrl") | .value | strings | select(. != "")][0]) // .indexerUrls[0] // ""' <<<"$ij" | dom)
  voulu=$std
  if ! tr ',' '\n' <<<"$PROTEGES" | grep -qxF -- "$nom" \
     && awk -v d="$d" -v l="$limite" '$1 == d && $2 >= l {ok = 1} END {exit !ok}' "$ETAT"; then voulu=$rech; fi
  [[ "$cur" == "$voulu" ]] && continue
  if envoi PUT "indexer/$(jq -r .id <<<"$ij")?forceSave=true" "$(jq -c --argjson a "$voulu" '.appProfileId = $a' <<<"$ij")" >/dev/null; then
    n=$((n + 1))
    log "$nom : $( [[ "$voulu" == "$rech" ]] && echo "veille retirée (contrôle Cloudflare à chaque lecture), recherches gardées" || echo "veille rétablie" )."
  fi
done < <(api indexer | jq -c '.[]?')
(( n == 0 )) || envoi POST command '{"name":"ApplicationIndexerSync"}' >/dev/null || true
exit 0

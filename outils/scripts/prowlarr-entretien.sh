#!/usr/bin/env bash
# Généré par __SCRIPT__ : entretien hebdomadaire de la liste d'indexeurs Prowlarr. Lancé par prowlarr-entretien.timer ;
# à la main : systemctl --user start prowlarr-entretien (en __USER__), journal : journalctl _SYSTEMD_USER_UNIT=prowlarr-entretien.service
set -uo pipefail
MAX_JOURS=__MAXJ__
FILTRE="__BASE__/scripts/prowlarr-filtre.jq"
PROTEGES="__VOULUS__"   # sites voulus (PROWLARR_SITES_VOULUS, C411, RuTracker) : jamais retirés
LANGUES="__LANGUES__"   # langues des sites publics retenus (SITES_AUTRES_LANGUES) : les autres sont retirés
K=$(awk -F= '$1=="PROWLARR_API_KEY"{print $2}' "__ENV__" 2>/dev/null)
P="http://127.0.0.1:9696/api/v1"
log() { echo "[prowlarr-entretien] $*"; }
api() { curl -sf -m "${2:-30}" -H "X-Api-Key: ${K}" "${P}/$1"; }
[[ -n "$K" ]] || { log "Clé API Prowlarr introuvable dans __ENV__."; exit 1; }
schema=$(api indexer/schema 90) || { log "Prowlarr injoignable : entretien reporté à la semaine prochaine."; exit 0; }
ap=$(api appprofile | jq -r '.[0].id // 1' 2>/dev/null) || ap=1
existing=$(api indexer | jq -r '.[]?.name' 2>/dev/null)
tag=$(api tag | jq -r '.[]? | select(.label == "flaresolverr") | .id' 2>/dev/null | head -1)
# 1. Retrait des sites en échec CONTINU depuis plus de MAX_JOURS (initialFailure = début de la série d'échecs)
removed=0; limite=$(date -u -d "-${MAX_JOURS} days" +%s)
# 0. Sites dont Prowlarr n'a plus la définition (retirés de son catalogue) : inutilisables, retirés
defs=$(jq -r '.[].definitionName // empty' <<<"$schema" | sort -u)
# Catalogue vide ou tronqué (Prowlarr qui démarre) : on ne conclut rien, sinon tous les sites partiraient avec leurs clés
(( $(grep -c . <<<"$defs") >= 100 )) || { log "Catalogue de Prowlarr incomplet : entretien reporté à la semaine prochaine."; exit 0; }
while IFS=$'\t' read -r id dn name; do
  [[ -n "$id" && -n "$dn" && -n "$name" ]] || continue
  tr ',' '\n' <<<"$PROTEGES" | grep -qxF -- "$name" && continue
  grep -qxF -- "$dn" <<<"$defs" && continue
  curl -sf -m 30 -X DELETE -H "X-Api-Key: ${K}" "${P}/indexer/${id}" >/dev/null \
    && { removed=$((removed+1)); log "retiré : ${name} (plus dans le catalogue de Prowlarr)"; existing=$(grep -vxF -- "$name" <<<"$existing"); }
done < <(api indexer | jq -r '.[]? | "\(.id)\t\(.definitionName // "")\t\(.name)"' 2>/dev/null)
# 0 bis. Sites publics d'une langue qui n'est plus retenue (interrupteur « autres langues » coupé) : retirés
while IFS=$'\t' read -r id name; do
  [[ -n "$id" ]] || continue
  tr ',' '\n' <<<"$PROTEGES" | grep -qxF -- "$name" && continue
  curl -sf -m 30 -X DELETE -H "X-Api-Key: ${K}" "${P}/indexer/${id}" >/dev/null \
    && { removed=$((removed+1)); log "retiré : ${name} (langue plus retenue)"; existing=$(grep -vxF -- "$name" <<<"$existing"); }
done < <(api indexer | jq -r --arg l "^(${LANGUES})" '.[]? | select(.privacy == "public" and ((.language // "") | test($l) | not)) | "\(.id)\t\(.name)"' 2>/dev/null)
while IFS=$'\t' read -r id since; do
  [[ -n "$id" && -n "$since" ]] || continue
  (( $(date -u -d "$since" +%s 2>/dev/null || echo "$limite") < limite )) || continue
  name=$(api "indexer/${id}" | jq -r '.name // empty' 2>/dev/null)
  [[ -n "$name" ]] || continue   # nom illisible : peut-être un site protégé
  tr ',' '\n' <<<"$PROTEGES" | grep -qxF -- "$name" && continue
  if curl -sf -m 30 -X DELETE -H "X-Api-Key: ${K}" "${P}/indexer/${id}" >/dev/null; then
    removed=$((removed+1)); log "retiré : ${name:-#$id} (en échec depuis le ${since%%T*})"
    existing=$(grep -vxF -- "$name" <<<"$existing")   # retenté plus bas : gardé s'il remarche
  fi
done < <(api indexerstatus | jq -r '.[]? | "\(.indexerId)\t\(.initialFailure // "")"' 2>/dev/null)
# 1 bis. Sites voulus en attente (ajoutés désactivés car injoignables) : nouvel essai d'activation (Prowlarr le teste)
while IFS= read -r ij; do
  name=$(jq -r '.name' <<<"$ij")
  tr ',' '\n' <<<"$PROTEGES" | grep -qxF -- "$name" || continue
  if curl -sf -m 150 -X PUT -H "X-Api-Key: ${K}" -H "Content-Type: application/json" -d "$(jq -c '.enable = true' <<<"$ij")" "${P}/indexer/$(jq -r .id <<<"$ij")" >/dev/null; then
    log "réactivé : ${name}"
  else log "toujours injoignable, gardé en attente : ${name}"; fi
done < <(api indexer | jq -c '.[]? | select(.enable == false)' 2>/dev/null)
# 2. Ajout des sites du catalogue qui passent le filtre et ne sont pas encore là (testés par Prowlarr, jusqu'à 45 s)
added=0; dead=0
while IFS= read -r ij; do
  name=$(jq -r '.name' <<<"$ij")
  grep -qxF -- "$name" <<<"$existing" && continue
  if curl -sf -m 45 -X POST -H "X-Api-Key: ${K}" -H "Content-Type: application/json" \
      -d "$(jq --argjson ap "$ap" --arg t "${tag:-}" '.enable = true | .appProfileId = $ap | .tags = (if $t == "" then [] else [($t | tonumber)] end)' <<<"$ij")" "${P}/indexer" >/dev/null; then
    added=$((added+1)); log "ajouté : ${name}"
  else dead=$((dead+1)); fi
done < <(jq -c -f "$FILTRE" <<<"$schema")
# 3. Envoi immédiat de la liste à Radarr, Sonarr, Lidarr et Bindery
curl -sf -m 30 -X POST -H "X-Api-Key: ${K}" -H "Content-Type: application/json" -d '{"name":"ApplicationIndexerSync"}' "${P}/command" >/dev/null \
  || log "envoi de la liste aux applications non déclenché (fait de toute façon par Prowlarr toutes les 6 h)."
total=$(api indexer | jq 'length' 2>/dev/null)
# Liste pour la page Réglages (rubrique Sites de recherche) : nom, langue, privé ou public
api indexer | jq -c "$(cat "__BASE__/scripts/prowlarr-sites.jq")" > "__BASE__/reglages/sites.json.tmp" 2>/dev/null \
  && chmod 644 "__BASE__/reglages/sites.json.tmp" && mv -f "__BASE__/reglages/sites.json.tmp" "__BASE__/reglages/sites.json"
log "Terminé : ${total:-?} site(s) actif(s) ; ${added} ajouté(s), ${removed} retiré(s), ${dead} site(s) du catalogue injoignable(s) ignoré(s)."

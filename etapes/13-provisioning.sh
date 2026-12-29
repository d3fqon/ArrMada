# shellcheck shell=bash
# ArrMada — 8. Réglage des applis par leurs API.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 8. PROVISIONING POST-DÉMARRAGE (API REST, pas de SQLite)
###############################################################################
arr_absents_non_surveilles() {
  # $1=port $2=clé $3=nom $4=champ. Un fichier qui disparaît (disque USB débranché, NAS d'appoint éteint, suppression à
  # la main) n'est plus « surveillé » : jamais retéléchargé en double. Rebranché, le disque est relu et le fichier retrouvé.
  local base="http://127.0.0.1:$1/api/v3" cur
  cur=$(curl -sf -m 15 -H "X-Api-Key: $2" "${base}/config/mediamanagement" 2>/dev/null) || { warn "$3 : réglages des médias illisibles (fichiers disparus)."; return 0; }
  [[ "$(jq -r ".$4" <<<"$cur")" == true ]] && return 0
  api_call PUT "${base}/config/mediamanagement" "$2" "$(jq -c ".$4 = true" <<<"$cur")" \
    && log "$3 : fichier disparu (disque débranché…) = plus surveillé, jamais retéléchargé." || warn "$3 : réglage des fichiers disparus refusé (${API_ERR})."
}

arr_disable_analytics_and_rootfolder() {
  # $1=port $2=apikey $3=rootfolder_path (vide = pas de dossier racine, ex. Prowlarr) $4=nom $5=apiver (v3 par défaut ; Lidarr/Readarr/Prowlarr = v1)
  local port="$1" key="$2" rootpath="$3" name="$4" apiver="${5:-v3}"
  local base="http://127.0.0.1:${port}/api/${apiver}" ok=1

  wait_for_port "$port" "$name" || return 0

  # Désactive l'envoi de données d'usage anonymes
  local host_cfg
  host_cfg=$(curl -sf -m 60 -H "X-Api-Key: ${key}" "${base}/config/host") || { warn "${name}: lecture config/host impossible."; return 0; }
  local host_id; host_id=$(jq -r '.id // 1' <<<"$host_cfg" 2>/dev/null) || host_id=1
  # Les versions récentes (Sonarr 4.0.20+, Radarr 6.4+, Prowlarr) refusent TOUTE modification de config/host (HTTP 400
  # "Allowed Hosts is required") tant que l'authentification n'est pas "Enabled" et que allowedHosts est vide.
  # Les noms du script y sont remis à chaque passage, ceux d'un ancien nom de machine (<appli>.<ancien>.home, après un
  # changement de pavillon) retirés, sinon l'appli répond « Invalid Hostname » ; un nom ajouté à la main est gardé.
  local new_cfg
  new_cfg=$(jq -c --arg ah "$(arr_allowed_hosts "${name,,}")" --arg n "${name,,}" \
    '.analyticsEnabled=false | if has("allowedHosts") then
       ((.allowedHosts // "") | split(",") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0))) as $cur |
       ($ah | split(",")) as $voulu |
       .allowedHosts = ($voulu + ($cur | map(select((test("^" + $n + "\\.[a-z0-9-]+\\.home$") | not) and (. as $h | $voulu | index($h) | not))))
                        | join(","))
     else . end' <<<"$host_cfg") \
    || { warn "${name}: réponse config/host inattendue (pas du JSON) — analytics non modifié."; return 0; }
  if [[ "$new_cfg" != "$(jq -c . <<<"$host_cfg")" ]]; then
    if api_call PUT "${base}/config/host/${host_id}" "$key" "$new_cfg"; then
      # La liste des noms acceptés n'est relue qu'au démarrage de l'appli : redémarrage si elle a changé
      if [[ "$(jq -r '.allowedHosts // ""' <<<"$new_cfg")" != "$(jq -r '.allowedHosts // ""' <<<"$host_cfg")" ]]; then
        log "${name} : noms d'accès mis à jour ($(jq -r '.allowedHosts' <<<"$new_cfg" | cut -d, -f1)), redémarrage."
        arrmada_appli restart "${name,,}" >/dev/null 2>&1 || warn "${name} : redémarrage impossible — à relancer pour appliquer les noms d'accès."
        wait_for_port "$port" "$name" || true
        # Port ouvert ≠ appli prête (sous Podman, le relais du port s'ouvre avant l'appli) : on attend que l'API réponde
        local _t; for _t in $(seq 1 60); do curl -sf -m 5 -H "X-Api-Key: ${key}" "${base}/system/status" >/dev/null 2>&1 && break; sleep 2; done
      fi
    else
      warn "${name}: échec désactivation analytics (${API_ERR})."; ok=0
    fi
  fi

  # Ajoute le RootFolder si absent
  local existing
  existing=$(curl -sf -m 60 -H "X-Api-Key: ${key}" "${base}/rootfolder" 2>/dev/null | jq -r '.[].path' 2>/dev/null) || existing=""
  if [[ -n "$rootpath" ]] && ! grep -qx "$rootpath" <<<"$existing"; then
    local rf_body="{\"path\":\"${rootpath}\"}"
    if [[ "$apiver" == "v1" ]]; then
      # Lidarr/Readarr exigent un nom + des profils par défaut dans le dossier racine
      local qp mp
      qp=$(curl -sf -m 60 -H "X-Api-Key: ${key}" "${base}/qualityprofile" | jq -r '.[0].id // 1' 2>/dev/null) || qp=1
      mp=$(curl -sf -m 60 -H "X-Api-Key: ${key}" "${base}/metadataprofile" | jq -r '.[0].id // 1' 2>/dev/null) || mp=1
      rf_body=$(jq -nc --arg n "$(basename "$rootpath")" --arg p "$rootpath" --argjson qp "$qp" --argjson mp "$mp" \
        '{name:$n, path:$p, defaultQualityProfileId:$qp, defaultMetadataProfileId:$mp, defaultMonitorOption:"all", defaultNewItemMonitorOption:"all", defaultTags:[]}')
    fi
    api_call POST "${base}/rootfolder" "$key" "$rf_body" \
      || { warn "${name}: échec ajout rootfolder ${rootpath} (${API_ERR})."; ok=0; }
  fi
  # N'annonce "OK" que si c'est vrai (sinon le warning ci-dessus est contredit par la ligne suivante).
  (( ok == 1 )) && log "${name} : analytics off${rootpath:+ + rootfolder ${rootpath}} OK."
  return 0
}

api_has_name() {
  # $1=url d'une collection (liste JSON) $2=clé API $3=nom recherché. 0 = un élément porte déjà ce nom : les ajouts sont
  # ainsi idempotents (relancer le script ne produit plus de HTTP 400 "Should be unique").
  curl -sf -m 30 -H "X-Api-Key: $2" "$1" 2>/dev/null | jq -e --arg n "$3" 'any(.[]?; .name == $n)' >/dev/null 2>&1
}

arr_add_download_client_qbit() {
  # $1=port $2=apikey $3=nom $4=category $5=apiver (v3 par défaut ; Lidarr/Readarr = v1)
  # $6=hôte de qBittorrent vu de l'appli : "gluetun" (défaut), "localhost" pour une appli qui partage le réseau de Gluetun
  # removeCompletedDownloads / removeFailedDownloads sont des propriétés du client (pas des « fields ») : le torrent
  # fini de partager (mis en pause par qBittorrent) et importé est retiré avec sa copie dans downloads/.
  # Options passées en préfixe d'appel (QB_PREMIER=true arr_add_download_client_qbit ...) :
  #   QB_NOM       nom du client dans l'appli (défaut « qBittorrent »)
  #   QB_PREMIER   true = chaque torrent envoyé est placé EN TÊTE de la file d'attente de qBittorrent (demandes de la
  #                famille) ; sinon en queue (téléchargements automatiques). Champs repérés par leur nom
  #                (recentMoviePriority/olderMoviePriority, recentTvPriority…) : rien de deviné par appli.
  #   QB_TAGS      ids de tags (JSON, ex. [3]) : client réservé aux films portant ce tag. Radarr choisit le client
  #                dont un tag correspond au film, sinon un client sans tag.
  #   QB_CATEGORIE catégorie qBittorrent imposée (sinon celle par défaut de l'appli : radarr, tv-sonarr, lidarr).
  local port="$1" key="$2" name="$3" category="$4" apiver="${5:-v3}" qhost="${6:-gluetun}"
  local base="http://127.0.0.1:${port}/api/${apiver}" cur new nomc="${QB_NOM:-qBittorrent}"
  local prio=0; [[ "${QB_PREMIER:-false}" == true ]] && prio=1
  wait_for_port "$port" "$name" || return 0
  cur=$(curl -sf -m 30 -H "X-Api-Key: ${key}" "${base}/downloadclient" 2>/dev/null | jq -c --arg n "$nomc" '[.[]? | select(.name == $n)][0] // empty' 2>/dev/null) || cur=""
  if [[ -z "$cur" ]]; then
    api_call POST "${base}/downloadclient?forceSave=true" "$key" "$(jq -n --arg cat "$category" --arg qhost "$qhost" --arg n "$nomc" '{
      enable: true, protocol: "torrent", priority: 1,
      name: $n, implementation: "QBittorrent",
      configContract: "QBittorrentSettings",
      removeCompletedDownloads: true, removeFailedDownloads: true,
      fields: [
        {name:"host",value:$qhost},
        {name:"port",value:8080},
        {name:"category",value:$cat},
        {name:"useSsl",value:false}
      ]
    }')" || { warn "${name}: échec ajout du client de téléchargement « ${nomc} » (${API_ERR})."; return 0; }
    cur=$(curl -sf -m 30 -H "X-Api-Key: ${key}" "${base}/downloadclient" 2>/dev/null | jq -c --arg n "$nomc" '[.[]? | select(.name == $n)][0] // empty' 2>/dev/null) || cur=""
    [[ -n "$cur" ]] || return 0
  fi
  # Création ou relance du script : options de retrait, place dans la file, tags et catégorie remis comme voulu
  # (seulement si quelque chose diffère : pas d'écriture inutile à chaque passage).
  new=$(jq -c --argjson prio "$prio" --argjson tags "${QB_TAGS:-[]}" --arg cat "${QB_CATEGORIE:-}" '
      .removeCompletedDownloads = true | .removeFailedDownloads = true | .tags = $tags
      | .fields |= map(
          if (.name | test("^(recent|older).*priority$"; "i")) then .value = $prio
          elif ($cat != "" and (.name | test("^(movie|tv|music)?category$"; "i"))) then .value = $cat
          else . end)' <<<"$cur") || return 0
  if [[ "$new" != "$(jq -c . <<<"$cur")" ]]; then
    api_call PUT "${base}/downloadclient/$(jq -r .id <<<"$cur")?forceSave=true" "$key" "$new" \
      && log "${name} : client « ${nomc} » réglé ($( ((prio)) && echo "torrents placés en tête de la file d'attente" || echo "torrents placés en fin de file d'attente" ), retirés de qBittorrent une fois partagés)." \
      || warn "${name}: réglages du client « ${nomc} » non appliqués (${API_ERR})."
  fi
  return 0
}

radarr_tag_id() {
  # $1 = libellé du tag Radarr → son id sur stdout (tag créé s'il n'existe pas). Vide si Radarr ne répond pas.
  local R="http://127.0.0.1:7878/api/v3" id
  id=$(curl -sf -m 15 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/tag" | jq -r --arg l "$1" '[.[] | select(.label == $l)][0].id // empty') || id=""
  [[ -n "$id" ]] || id=$(curl -sf -m 15 -X POST -H "X-Api-Key: ${RADARR_API_KEY}" -H "Content-Type: application/json" \
    -d "$(jq -nc --arg l "$1" '{label:$l}')" "${R}/tag" | jq -r '.id // empty') || id=""
  echo "$id"
}

prowlarr_link_app() {
  # $1=implementation(Sonarr/Radarr/Lidarr/Readarr) $2=baseUrl $3=apiKey $4=prowlarrUrl
  local impl="$1" burl="$2" key="$3" purl="${4:-http://gluetun:9696}"
  wait_for_port 9696 "Prowlarr" || return 0
  api_has_name "http://127.0.0.1:9696/api/v1/applications" "$PROWLARR_API_KEY" "$impl" && return 0   # déjà lié
  api_call POST "http://127.0.0.1:9696/api/v1/applications?forceSave=true" "$PROWLARR_API_KEY" "$(jq -n --arg impl "$impl" --arg burl "$burl" --arg key "$key" --arg purl "$purl" '{
      name: $impl, implementation: $impl, configContract: ($impl + "Settings"),
      syncLevel: "fullSync",
      fields: [
        {name:"prowlarrUrl",value:$purl},
        {name:"baseUrl",value:$burl},
        {name:"apiKey",value:$key}
      ]
    }')" || warn "Prowlarr: échec du lien vers ${impl} (${API_ERR})."
  return 0
}

prowlarr_flaresolverr() {
  # Déclare FlareSolverr comme « proxy d'indexeur » de Prowlarr, rattaché à l'étiquette « flaresolverr ». Tous les
  # sites ajoutés par ce script portent cette étiquette : Prowlarr ne passe par FlareSolverr que lorsqu'un site
  # répond par le contrôle Cloudflare, les autres sont interrogés directement. Affiche l'id de l'étiquette (seul sur
  # la sortie standard : les messages vont sur la sortie d'erreur).
  local P="http://127.0.0.1:9696/api/v1" H="X-Api-Key: ${PROWLARR_API_KEY}" CT="Content-Type: application/json" tag px
  tag=$(curl -sf -m 15 -H "$H" "${P}/tag" | jq -r '.[]? | select(.label == "flaresolverr") | .id' | head -1) || tag=""
  [[ -n "$tag" ]] || tag=$(curl -sf -m 15 -X POST -H "$H" -H "$CT" -d '{"label":"flaresolverr"}' "${P}/tag" | jq -r '.id // empty') || tag=""
  [[ -n "$tag" ]] || { warn "Prowlarr : étiquette flaresolverr non créée (sites Cloudflare injoignables)." >&2; return 0; }
  if ! curl -sf -m 15 -H "$H" "${P}/indexerProxy" | jq -e '.[]? | select(.implementation == "FlareSolverr")' >/dev/null 2>&1; then
    px=$(curl -sf -m 15 -H "$H" "${P}/indexerProxy/schema" | jq -c --argjson t "$tag" '.[] | select(.implementation == "FlareSolverr")
          | .name = "FlareSolverr" | .tags = [$t]
          | .fields |= map(if .name == "host" then .value = "http://localhost:8191/" elif .name == "requestTimeout" then .value = 120 else . end)') || px=""
    # forceSave : enregistré même si FlareSolverr démarre encore (Prowlarr le teste à chaque recherche de toute façon)
    [[ -n "$px" ]] && curl -sf -m 30 -X POST -H "$H" -H "$CT" -d "$px" "${P}/indexerProxy?forceSave=true" >/dev/null \
      && log "Prowlarr : FlareSolverr branché (sites protégés par Cloudflare)." >&2 \
      || warn "Prowlarr : FlareSolverr non déclaré (EZTV… resteraient bloqués par Cloudflare)." >&2
  fi
  # Étiquette posée sur les sites déjà en place qui ne l'ont pas (installations antérieures)
  local ix
  while IFS= read -r ix; do
    curl -sf -m 30 -X PUT -H "$H" -H "$CT" -d "$(jq -c --argjson t "$tag" '.tags = ((.tags // []) + [$t] | unique)' <<<"$ix")" \
      "${P}/indexer/$(jq -r .id <<<"$ix")?forceSave=true" >/dev/null || true
  done < <(curl -sf -m 30 -H "$H" "${P}/indexer" | jq -c --argjson t "$tag" '.[]? | select((.tags // []) | index($t) | not)')
  echo "$tag"
}

prowlarr_identifiants() {
  # $1 = nom du site dans Prowlarr : sa clé API (C411) ou son identifiant et son mot de passe (RuTracker) remis aux
  # valeurs des Réglages s'ils diffèrent. Les secrets passent par un fichier temporaire (600), jamais par les arguments.
  local P="http://127.0.0.1:9696/api/v1" id ij nv t
  ij=$(curl -sf -m 30 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer" | jq -c --arg n "$1" '[.[] | select(.name == $n)][0] // empty') || return 0
  [[ -n "$ij" ]] || return 0
  id=$(jq -r '.id' <<<"$ij")
  nv=$(jq -c --arg k "$C411_API_KEY" --arg u "$RUTRACKER_USER" --arg p "$RUTRACKER_PASSWORD" '.fields |= map(
        if .name == "apikey" and $k != "" then .value = $k elif .name == "username" and $u != "" then .value = $u
        elif .name == "password" and $p != "" then .value = $p else . end)' <<<"$ij") || return 0
  [[ "$(jq -cS '.fields' <<<"$nv")" == "$(jq -cS '.fields' <<<"$ij")" ]] && return 0
  t=$(mktemp) && chmod 600 "$t" && printf '%s' "$nv" > "$t" || return 0
  if curl -sf -m 150 -X PUT -H "X-Api-Key: ${PROWLARR_API_KEY}" -H "Content-Type: application/json" --data-binary "@${t}" "${P}/indexer/${id}?forceSave=true" >/dev/null; then
    log "Prowlarr : ${1} mis à jour avec la clé ou les identifiants des Réglages."
  else
    warn "Prowlarr : ${1} non mis à jour avec la nouvelle clé ou les nouveaux identifiants (Prowlarr > Indexers, à corriger à la main)."
  fi
  rm -f "$t"
}

prowlarr_sites_voulus() {
  # $1 = catalogue (schema), $2 = id de l'étiquette flaresolverr, $3 = profil d'application. Ajoute les sites de
  # PROWLARR_SITES_VOULUS et les trackers à compte (C411, RuTracker) qui manquent. Un site qui échoue au test d'ajout
  # (en panne, adresse du VPN refusée, contrôle Cloudflare non passé) est ajouté DÉSACTIVÉ (Prowlarr ne teste pas un
  # site désactivé) : l'entretien du lundi essaie de le réactiver, et ne retire jamais un site voulu.
  local schema=$1 tag=${2:-} ap=${3:-1} P="http://127.0.0.1:9696/api/v1" existing name ij voulus ok=0 attente=() absents=()
  existing=$(curl -sf -m 30 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer" | jq -r '.[]?.name' 2>/dev/null) || existing=""
  voulus=$(tr ',' '\n' <<<"$PROWLARR_SITES_VOULUS" | sed 's/^ *//; s/ *$//' | grep -v '^$') || voulus=""
  [[ -n "$C411_API_KEY" ]] && voulus+=$'\nC411'
  [[ -n "$RUTRACKER_USER" && -n "$RUTRACKER_PASSWORD" ]] && voulus+=$'\nRuTracker.org'
  while IFS= read -r name; do
    [[ -n "$name" ]] || continue
    if grep -qxF -- "$name" <<<"$existing"; then
      # Déjà là : clé ou identifiants changés dans les Réglages (nouvelle clé C411 avec d'autres droits…) recopiés
      [[ "$name" == C411 || "$name" == RuTracker.org ]] && prowlarr_identifiants "$name"
      continue
    fi
    ij=$(jq -c --arg n "$name" --argjson ap "$ap" --arg t "$tag" --arg k "$C411_API_KEY" --arg u "$RUTRACKER_USER" --arg p "$RUTRACKER_PASSWORD" '
          .[] | select(.name == $n) | .enable = true | .appProfileId = $ap
          | .tags = (if $t == "" then [] else [($t | tonumber)] end)
          | .fields |= map(if .name == "apikey" and $k != "" then .value = $k
                           elif .name == "username" and $u != "" then .value = $u
                           elif .name == "password" and $p != "" then .value = $p else . end)' <<<"$schema" | head -1)
    [[ -n "$ij" ]] || { absents+=("$name"); continue; }
    if curl -sf -m 150 -X POST -H "X-Api-Key: ${PROWLARR_API_KEY}" -H "Content-Type: application/json" -d "$ij" "${P}/indexer?forceSave=true" >/dev/null; then
      ok=$((ok+1))
    elif curl -sf -m 30 -X POST -H "X-Api-Key: ${PROWLARR_API_KEY}" -H "Content-Type: application/json" -d "$(jq -c '.enable = false' <<<"$ij")" "${P}/indexer" >/dev/null; then
      attente+=("$name")
    else warn "Prowlarr : site « ${name} » non ajouté."; fi
  done <<<"$voulus"
  (( ok )) && log "Prowlarr : ${ok} site(s) voulu(s) ajouté(s) (PROWLARR_SITES_VOULUS, C411, RuTracker)."
  (( ${#attente[@]} )) && log "Prowlarr : injoignable(s) aujourd'hui, ajouté(s) en attente (désactivé(s), réessayé(s) chaque lundi) : ${attente[*]}"
  (( ${#absents[@]} )) && warn "Prowlarr : absent(s) du catalogue, nom à vérifier dans Prowlarr > Indexeurs > Ajouter : ${absents[*]}"
  return 0
}

prowlarr_trackers_prives() {
  # $1 = catalogue (schema), $2 = profil d'application. Trackers privés renseignés (TRACKERS_PRIVES) : ajoutés, ou leurs
  # identifiants mis à jour s'ils ont changé. Partage minimum PARTAGE_PRIVE_JOURS (seedTime, ratio 100 : seul le temps compte),
  # transmis par Prowlarr à Radarr/Sonarr/Lidarr/Bindery, qui ne retirent le torrent qu'après. C411 aussi.
  local schema=$1 ap=${2:-1} P="http://127.0.0.1:9696/api/v1" H="X-Api-Key: ${PROWLARR_API_KEY}" CT="Content-Type: application/json"
  local existants nom var champs var2 val vals ij ix ajoutes=() majs=() refuses=()
  existants=$(curl -sf -m 30 -H "$H" "${P}/indexer") || return 0
  # Priorité 40 (au lieu de 25) : à qualité égale, Radarr/Sonarr prennent d'abord un site public, sans entamer la marge du
  # tracker privé. Une priorité changée à la main dans Prowlarr est respectée.
  local partage="(.fields |= map(if .name == \"torrentBaseSettings.seedTime\" then .value = (\$jours * 1440) elif .name == \"torrentBaseSettings.seedRatio\" then .value = 100 else . end)) | (if (.priority // 25) == 25 then .priority = 40 else . end)"
  while IFS='|' read -r nom var champs var2; do
    [[ -n "$nom" ]] || continue
    val=${!var-}; [[ -n "$val" ]] || continue
    # Deux champs : le second a son propre réglage (var2)
    if [[ -n "$var2" && -z "${!var2-}" ]]; then refuses+=("${nom} (second champ vide)"); continue; fi
    if [[ "$champs" == *,* ]]; then vals=$(jq -nc --arg a "${champs%%,*}" --arg b "${champs#*,}" --arg x "$val" --arg y "${!var2}" '{($a): $x, ($b): $y}')
    else vals=$(jq -nc --arg a "$champs" --arg x "$val" '{($a): $x}'); fi
    # Double authentification de TorrentLeech : jeton fixe du profil, dans son propre champ (vide : rien n'est touché)
    [[ "$var" == TRACKER_TORRENTLEECH && -n "$TRACKER_TORRENTLEECH_2FA" ]] && vals=$(jq -c --arg t "$TRACKER_TORRENTLEECH_2FA" '. + {alt2fatoken: $t}' <<<"$vals")
    ix=$(jq -c --arg n "$nom" '[.[] | select(.name == $n)][0] // empty' <<<"$existants")
    if [[ -n "$ix" ]]; then
      # Déjà là : identifiants remis à jour (et partage minimum), seulement si quelque chose change
      ij=$(jq -c --argjson v "$vals" --argjson jours "$(tracker_jours "$nom")" ".fields |= map(if \$v[.name] != null then .value = \$v[.name] else . end) | ${partage}" <<<"$ix")
      [[ "$(jq -S -c '[.fields, .priority]' <<<"$ij")" == "$(jq -S -c '[.fields, .priority]' <<<"$ix")" ]] && continue
      curl -sf -m 150 -X PUT -H "$H" -H "$CT" -d "$ij" "${P}/indexer/$(jq -r .id <<<"$ix")?forceSave=true" >/dev/null && majs+=("$nom") || refuses+=("$nom")
      continue
    fi
    ij=$(jq -c --arg n "$nom" --argjson ap "$ap" --argjson v "$vals" --argjson jours "$(tracker_jours "$nom")" ".[] | select(.name == \$n) | .enable = true | .appProfileId = \$ap | .tags = []
          | .fields |= map(if \$v[.name] != null then .value = \$v[.name] else . end) | ${partage}" <<<"$schema" | head -1)
    [[ -n "$ij" ]] || { refuses+=("${nom} (absent du catalogue Prowlarr)"); continue; }
    if curl -sf -m 150 -X POST -H "$H" -H "$CT" -d "$ij" "${P}/indexer?forceSave=true" >/dev/null; then ajoutes+=("$nom")
    else refuses+=("$nom"); fi
  done <<<"$TRACKERS_PRIVES"
  # C411 (ajouté par prowlarr_sites_voulus) : même partage minimum
  ix=$(jq -c '[.[] | select(.name == "C411")][0] // empty' <<<"$existants")
  if [[ -n "$ix" ]]; then
    ij=$(jq -c --argjson jours "$(tracker_jours C411)" "$partage" <<<"$ix")
    [[ "$(jq -S -c '[.fields, .priority]' <<<"$ij")" == "$(jq -S -c '[.fields, .priority]' <<<"$ix")" ]] \
      || curl -sf -m 150 -X PUT -H "$H" -H "$CT" -d "$ij" "${P}/indexer/$(jq -r .id <<<"$ix")?forceSave=true" >/dev/null || true
  fi
  (( ${#ajoutes[@]} )) && log "Prowlarr : tracker(s) privé(s) ajouté(s) : ${ajoutes[*]} (partage minimum ${PARTAGE_PRIVE_JOURS} jours, plus si la règle du site l'exige)."
  (( ${#majs[@]} )) && log "Prowlarr : identifiants mis à jour : ${majs[*]}."
  (( ${#refuses[@]} )) && warn "Prowlarr : tracker(s) privé(s) refusé(s) (identifiants faux, compte désactivé ou site en panne) : ${refuses[*]}. À revoir dans Réglages > Trackers privés, puis relancer."
  return 0
}

prowlarr_add_public_indexers() {
  # Active les indexeurs "public" (sans compte) du catalogue DÉJÀ intégré à Prowlarr (/api/v1/indexer/schema, aucune
  # liste de trackers en dur), filtrés pour une stack familiale : langue FR/EN, au moins une catégorie films/séries/
  # musique/livres, et pas de sites adultes/anime/étrangers (qui noient les résultats). Prowlarr teste chaque site à
  # l'ajout (via le VPN, jusqu'à 45 s pour un site mort) : les ajouts tournent donc 8 par 8 en parallèle, et seuls
  # les sites qui répondent sont gardés.
  wait_for_port 9696 "Prowlarr" || return 0
  local P="http://127.0.0.1:9696/api/v1" schema ap existing_idx
  schema=$(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer/schema") \
    || { warn "Prowlarr: catalogue d'indexeurs inaccessible."; return 0; }
  # Sans profil d'application (appProfileId > 0), Prowlarr refuse TOUT ajout (HTTP 400)
  ap=$(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/appprofile" | jq -r '.[0].id // 1' 2>/dev/null) || ap=1
  # Sites dont Prowlarr n'a plus la définition (retirés de son catalogue) : inutilisables, en erreur au bilan, retirés
  local _defs _id _dn _nom
  _defs=$(jq -r '.[].definitionName // empty' <<<"$schema" | sort -u)
  while IFS=$'\t' read -r _id _dn _nom; do
    [[ -n "$_id" && -n "$_dn" ]] || continue
    grep -qxF -- "$_dn" <<<"$_defs" && continue
    curl -sf -m 30 -X DELETE -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer/${_id}" >/dev/null \
      && log "Prowlarr : « ${_nom} » retiré (le site n'est plus dans le catalogue de Prowlarr)."
  done < <(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer" 2>/dev/null | jq -r '.[]? | "\(.id)\t\(.definitionName // "")\t\(.name)"' 2>/dev/null)
  # Sites publics d'une langue plus retenue (interrupteur « Sites publics dans les autres langues aussi » coupé) : retirés
  while IFS=$'\t' read -r _id _nom; do
    [[ -n "$_id" ]] || continue
    tr ',' '\n' <<<"${_proteges:-}" | grep -qxF -- "$_nom" && continue
    curl -sf -m 30 -X DELETE -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer/${_id}" >/dev/null \
      && log "Prowlarr : « ${_nom} » retiré (langue plus retenue)."
  done < <(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer" 2>/dev/null \
    | jq -r --arg l "^(${SITES_LANGUES})" '.[]? | select(.privacy == "public" and ((.language // "") | test($l) | not)) | "\(.id)\t\(.name)"' 2>/dev/null)
  existing_idx=$(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer" 2>/dev/null | jq -r '.[]?.name' 2>/dev/null) || existing_idx=""
  local tag; tag=$(prowlarr_flaresolverr) || tag=""
  [[ "$tag" =~ ^[0-9]+$ ]] || tag=""

  local tmp; tmp=$(mktemp -d)
  local n=0 already=0 indexer_json name pids=()
  while IFS= read -r indexer_json; do
    name=$(jq -r '.name' <<<"$indexer_json")
    if grep -qxF -- "$name" <<<"$existing_idx"; then already=$((already+1)); continue; fi
    n=$((n+1))
    ( curl -sf -m 45 -X POST -H "X-Api-Key: ${PROWLARR_API_KEY}" -H "Content-Type: application/json" \
        -d "$(jq --argjson ap "$ap" --arg t "$tag" '.enable=true | .appProfileId=$ap | .tags=(if $t == "" then [] else [($t|tonumber)] end)' <<<"$indexer_json")" "${P}/indexer" >/dev/null \
      && touch "${tmp}/ok.${n}" || touch "${tmp}/ko.${n}" ) &
    pids+=("$!")
    # "wait" sans argument attendrait aussi le jq qui alimente cette boucle (interblocage) : on attend nos seuls PID
    if (( ${#pids[@]} >= 8 )); then wait "${pids[@]}" || true; pids=(); fi
  done < <(jq -c -f "${BASE_DIR}/scripts/prowlarr-filtre.jq" <<<"$schema")   # même filtre que l'entretien hebdomadaire
  (( ${#pids[@]} )) && { wait "${pids[@]}" || true; }
  local count failed
  count=$(find "$tmp" -name 'ok.*' | wc -l); failed=$(find "$tmp" -name 'ko.*' | wc -l); rm -rf "$tmp"
  log "Prowlarr : ${count} indexeur(s) public(s) activé(s), ${already} déjà en place (${failed} site(s) injoignable(s) ignoré(s) — normal, beaucoup de trackers publics sont morts)."
  prowlarr_sites_voulus "$schema" "$tag" "$ap"
  prowlarr_trackers_prives "$schema" "$ap"

  # Pousse immédiatement la liste vers les apps liées au lieu d'attendre le sync périodique
  curl -sf -m 60 -X POST -H "X-Api-Key: ${PROWLARR_API_KEY}" -H "Content-Type: application/json" \
    -d '{"name":"ApplicationIndexerSync"}' "${P}/command" >/dev/null \
    || warn "Prowlarr: échec du déclenchement du sync vers les apps."
  local _sites
  if _sites=$(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexer" 2>/dev/null | jq -c -f "${BASE_DIR}/scripts/prowlarr-sites.jq" 2>/dev/null) && [[ -n "$_sites" ]]; then
    ecrire_fichier "${BASE_DIR}/reglages/sites.json" <<<"$_sites" || true
  fi
  return 0
}

get_first_id() {
  # $1=port $2=apikey $3=endpoint(qualityprofile|metadataprofile) $4=apiver
  # Ne fait JAMAIS échouer le script appelant : retombe sur l'id 1 si l'appli
  # ne répond pas encore (évite un arrêt total du script sous set -e).
  curl -sf -m 60 -H "X-Api-Key: $2" "http://127.0.0.1:$1/api/${4:-v3}/$3" 2>/dev/null | jq '.[0].id // 1' 2>/dev/null || echo 1
}

radarr_list_upsert() {
  # $1=nom $2=implementation Radarr $3=filtre jq appliqué à chaque champ (.name/.value) du modèle. Crée la liste, ou
  # la met à jour si elle existe (relancer le script applique donc un changement de réglage). Les champs sont repérés
  # dans le modèle fourni par Radarr lui-même (/importlist/schema) : pas de nom de champ deviné.
  local name="$1" impl="$2" setf="$3" R="http://127.0.0.1:7878/api/v3" tmpl cur body qp tag
  tmpl=$(curl -sf -m 30 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/importlist/schema" \
    | jq -c --arg i "$impl" '[.[] | select(.implementation == $i)][0] // empty') || tmpl=""
  [[ -n "$tmpl" ]] || { warn "Radarr : type de liste ${impl} inconnu de cette version — liste « ${name} » non créée."; return 0; }
  cur=$(curl -sf -m 15 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/importlist" \
    | jq -c --arg n "$name" '[.[] | select(.name == $n)][0] // empty') || cur=""
  qp=$(arr_profile_id 7878 "$RADARR_API_KEY")
  tag=$(radarr_tag_id "$BLOCKBUSTERS_TAG")
  # minimumAvailability "released" = sorti en VOD/Blu-ray : jamais de version filmée au cinéma (CAM/TS).
  body=$(jq -c --arg n "$name" --argjson qp "$qp" --argjson tag "${tag:-null}" '
      .name = $n | .enabled = true | .enableAuto = true | .searchOnAdd = true
      | .monitor = "movieOnly" | .rootFolderPath = "/data/films" | .qualityProfileId = $qp
      | .minimumAvailability = "released" | .tags = (if $tag then [$tag] else [] end)
      | .fields |= map('"$setf"')' <<<"${cur:-$tmpl}") || { warn "Radarr : liste « ${name} » : modèle inattendu."; return 0; }
  if [[ -n "$cur" ]]; then
    api_call PUT "${R}/importlist/$(jq -r .id <<<"$cur")?forceSave=true" "$RADARR_API_KEY" "$body" \
      && log "Radarr : liste « ${name} » à jour." || warn "Radarr : liste « ${name} » non mise à jour (${API_ERR})."
  else
    api_call POST "${R}/importlist?forceSave=true" "$RADARR_API_KEY" "$body" \
      && log "Radarr : liste « ${name} » activée (ajout + recherche automatiques)." \
      || warn "Radarr : liste « ${name} » non créée (${API_ERR}) — à faire à la main (Paramètres > Listes)."
  fi
  return 0
}

arr_tag_id() {
  # $1=port $2=clé API $3=libellé → id du tag (créé s'il n'existe pas) ; vide si l'appli ne répond pas. API v3.
  local R="http://127.0.0.1:$1/api/v3" id
  id=$(curl -sf -m 15 -H "X-Api-Key: $2" "${R}/tag" | jq -r --arg l "$3" '[.[] | select(.label == $l)][0].id // empty') || id=""
  [[ -n "$id" ]] || id=$(curl -sf -m 15 -X POST -H "X-Api-Key: $2" -H "Content-Type: application/json" \
    -d "$(jq -nc --arg l "$3" '{label:$l}')" "${R}/tag" | jq -r '.id // empty') || id=""
  echo "$id"
}

sonarr_series_populaires() {
  # Liste Sonarr « Séries à succès (TVmaze) » (type « liste personnalisée ») : lit homer/series-populaires.json, tenu à
  # jour chaque matin par scripts/series-populaires.py. Désactivée : la liste est retirée, les séries déjà là restent.
  wait_for_port 8989 "Sonarr" || return 0
  local R="http://127.0.0.1:8989/api/v3" nom="Séries à succès (TVmaze)" cur tmpl body qp tag
  cur=$(curl -sf -m 15 -H "X-Api-Key: ${SONARR_API_KEY}" "${R}/importlist" \
    | jq -c --arg n "$nom" '[.[] | select(.name == $n)][0] // empty') || cur=""
  if [[ "$SERIES_POPULAIRES" != true ]]; then
    if [[ -n "$cur" ]]; then
      curl -sf -m 15 -o /dev/null -X DELETE -H "X-Api-Key: ${SONARR_API_KEY}" "${R}/importlist/$(jq -r .id <<<"$cur")" \
        && log "Sonarr : liste « ${nom} » retirée (SERIES_POPULAIRES=false) ; les séries déjà ajoutées restent." || true
    fi
    return 0
  fi
  tmpl=$(curl -sf -m 30 -H "X-Api-Key: ${SONARR_API_KEY}" "${R}/importlist/schema" \
    | jq -c '[.[] | select(.implementation == "CustomImport")][0] // empty') || tmpl=""
  [[ -n "$cur" || -n "$tmpl" ]] || { warn "Sonarr : type « liste personnalisée » inconnu de cette version — séries à succès non activées."; return 0; }
  qp=$(arr_profile_id 8989 "$SONARR_API_KEY")
  tag=$(arr_tag_id 8989 "$SONARR_API_KEY" "$SERIES_TAG")
  # Première saison seulement, saisons suivantes non surveillées : la famille demande la suite dans Seerr si elle accroche.
  body=$(jq -c --arg n "$nom" --argjson qp "$qp" --argjson tag "${tag:-null}" '
      .name = $n | .enableAutomaticAdd = true | .searchForMissingEpisodes = true
      | .shouldMonitor = "firstSeason" | .monitorNewItems = "none" | .rootFolderPath = "/data/series"
      | .qualityProfileId = $qp | .seriesType = "standard" | .seasonFolder = true
      | .tags = (if $tag then [$tag] else [] end)
      | .fields |= map(if .name == "baseUrl" then .value = "http://homer:8080/assets/series-populaires.json" else . end)' \
      <<<"${cur:-$tmpl}") || { warn "Sonarr : liste « ${nom} » : modèle inattendu."; return 0; }
  if [[ -n "$cur" ]]; then
    api_call PUT "${R}/importlist/$(jq -r .id <<<"$cur")?forceSave=true" "$SONARR_API_KEY" "$body" \
      && log "Sonarr : liste « ${nom} » à jour." || warn "Sonarr : liste « ${nom} » non mise à jour (${API_ERR})."
  else
    api_call POST "${R}/importlist?forceSave=true" "$SONARR_API_KEY" "$body" \
      && log "Sonarr : liste « ${nom} » activée (première saison, ajout + recherche automatiques)." \
      || warn "Sonarr : liste « ${nom} » non créée (${API_ERR})."
  fi
  # Liste du jour tout de suite (environ 1 min, en arrière-plan : elle relance elle-même la synchro de Sonarr)
  user_systemctl start --no-block series-populaires.service || true
  return 0
}

radarr_add_blockbuster_lists() {
  wait_for_port 7878 "Radarr" || return 0
  local R="http://127.0.0.1:7878/api/v3" old
  # Ancienne liste du script (« Sorties cinéma ») : mal configurée (ajout automatique jamais activé, type de liste
  # ignoré), remplacée par celle ci-dessous. La supprimer ne supprime aucun film.
  old=$(curl -sf -m 15 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/importlist" \
    | jq -r '[.[] | select(.name == "Sorties cinéma (TMDB Now Playing)")][0].id // empty') || old=""
  [[ -n "$old" ]] && curl -sf -m 15 -o /dev/null -X DELETE -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/importlist/${old}" \
    && log "Radarr : ancienne liste « Sorties cinéma » retirée (remplacée par les blockbusters)."
  if [[ "$BLOCKBUSTERS_ENABLED" != true ]]; then log "Radarr : blockbusters automatiques désactivés (BLOCKBUSTERS_ENABLED=false)."; return 0; fi
  # TMDb « Popular » (type 2) filtré : populaires en ce moment ET beaucoup de votes = les gros succès, pas l'obscur
  # film du moment. Radarr en lit 3 pages (60 films) à chaque synchro.
  radarr_list_upsert "Blockbusters (TMDb populaires)" "TMDbPopularImport" \
    "(.name | ascii_downcase) as \$k
     | if   (\$k | endswith(\"listtype\"))       then .value = 2
       elif (\$k | endswith(\"minvotes\"))       then .value = \"${BLOCKBUSTERS_MIN_VOTES}\"
       elif (\$k | endswith(\"minvoteaverage\")) then .value = \"${BLOCKBUSTERS_MIN_RATING}\"
       else . end"
  if [[ "$BLOCKBUSTERS_IMDB_POPULAR" == true ]]; then
    radarr_list_upsert "Blockbusters (IMDb Popular)" "IMDbListImport" \
      'if ((.name | ascii_downcase) | endswith("listid")) then .value = "popular" else . end'
  fi
  # Synchro immédiate (sinon à la prochaine synchro périodique, jusqu'à 12 h plus tard)
  curl -sf -m 15 -o /dev/null -X POST -H "X-Api-Key: ${RADARR_API_KEY}" -H "Content-Type: application/json" \
    -d '{"name":"ImportListSync"}' "${R}/command" || true
  return 0
}

lidarr_add_artist() {
  # $1 = nom de l'artiste à chercher et monitorer — TOUTE la discographie
  # (existante + futurs albums), avec recherche/téléchargement immédiat.
  local name="$1"
  wait_for_port 8686 "Lidarr" || return 0
  local lookup artist qp mp
  lookup=$(curl -sf -m 60 -H "X-Api-Key: ${LIDARR_API_KEY}" -G --data-urlencode "term=${name}" \
    "http://127.0.0.1:8686/api/v1/artist/lookup") || { warn "Lidarr: recherche '${name}' impossible."; return 0; }
  artist=$(jq -c '.[0]' <<<"$lookup")
  [[ "$artist" == "null" || -z "$artist" ]] && { warn "Lidarr: artiste '${name}' introuvable."; return 0; }
  # Déjà suivi (relance du script) : rien à faire, au lieu d'un HTTP 400 "This artist has already been added".
  if curl -sf -m 60 -H "X-Api-Key: ${LIDARR_API_KEY}" "http://127.0.0.1:8686/api/v1/artist" 2>/dev/null \
      | jq -e --arg id "$(jq -r '.foreignArtistId // ""' <<<"$artist")" 'any(.[]?; .foreignArtistId == $id)' >/dev/null 2>&1; then
    log "Lidarr : ${name} déjà suivi."
    return 0
  fi

  qp=${LIDARR_QP_SUIVIS:-$(get_first_id 8686 "$LIDARR_API_KEY" qualityprofile v1)}   # profil des artistes suivis
  mp=$(get_first_id 8686 "$LIDARR_API_KEY" metadataprofile v1)

  jq --arg root "/data/musique" --argjson qp "$qp" --argjson mp "$mp" '
    .monitored=true | .monitorNewItems="all" | .rootFolderPath=$root |
    .qualityProfileId=$qp | .metadataProfileId=$mp |
    .addOptions={monitor:"all", searchForMissingAlbums:true}
  ' <<<"$artist" > "${ENV_FILE}.artist.json"
  api_call POST "http://127.0.0.1:8686/api/v1/artist" "$LIDARR_API_KEY" "$(cat "${ENV_FILE}.artist.json")" \
    && log "Lidarr : ${name} ajouté — discographie complète monitorée, recherche lancée." \
    || warn "Lidarr: échec ajout de l'artiste '${name}' (${API_ERR})."
  rm -f "${ENV_FILE}.artist.json"
  return 0
}

lidarr_rangement() {
  # Rangement de la musique et pochettes, réglés une seule fois (un choix fait ensuite dans Lidarr est gardé) :
  #   - renommage activé : un dossier par album, « Artiste/Album (année)/Artiste - Album - 05 - Titre.flac » (Lidarr exige le
  #     numéro de piste dans le nom ; album, année… restent dans les tags du fichier). Sans lui (défaut de Lidarr),
  #     chaque morceau garde le nom du torrent, tous les albums en vrac dans le dossier de l'artiste, et Navidrome ne
  #     peut donner à chaque album sa pochette. Albums de plusieurs CD : numéro de disque dans le nom (« 2-05 ») plutôt
  #     qu'un sous-dossier « CD 02 », où Navidrome ne trouverait pas la pochette de l'album ;
  #   - images Kodi/Emby : folder.jpg (pochette officielle) dans chaque album, que Navidrome affiche en priorité ; même
  #     un album sans pochette dans ses fichiers en a une. Pas de .nfo (inutiles ici). Les fichiers de musique ne sont
  #     jamais retouchés (tags) : un fichier encore en partage abîmerait le torrent ;
  #   - musique déjà là (machine installée avant ce réglage) : rangée dans ses dossiers d'album. La copie de downloads/
  #     n'est pas touchée et continue d'être partagée ; favoris et écoutes de Navidrome sont gardés.
  local L="http://127.0.0.1:8686/api/v1" K="$LIDARR_API_KEY" fait=/etc/arrmada/lidarr-rangement.fait n m a ids
  [[ -e "$fait" ]] && return 0
  wait_for_port 8686 "Lidarr" || return 0
  n=$(curl -sf -m 15 -H "X-Api-Key: ${K}" "${L}/config/naming") || { warn "Lidarr : nommage illisible — musique non rangée par album."; return 0; }
  n=$(jq -c '.renameTracks = true
    | .standardTrackFormat  = "{Album Title} ({Release Year})/{Artist Name} - {Album Title} - {track:00} - {Track Title}"
    | .multiDiscTrackFormat = "{Album Title} ({Release Year})/{Artist Name} - {Album Title} - {medium}-{track:00} - {Track Title}"' <<<"$n")
  api_call PUT "${L}/config/naming/$(jq -r '.id' <<<"$n")" "$K" "$n" \
    || { warn "Lidarr : renommage non activé (${API_ERR}) — musique non rangée par album."; return 0; }
  m=$(curl -sf -m 15 -H "X-Api-Key: ${K}" "${L}/metadata" | jq -c '[.[] | select(.implementation == "XbmcMetadata")][0] // empty') || m=""
  if [[ -n "$m" ]]; then
    api_call PUT "${L}/metadata/$(jq -r '.id' <<<"$m")" "$K" "$(jq -c '.enable = true | .fields |= map(
        if   .name == "artistMetadata" or .name == "albumMetadata" then .value = false
        elif .name == "artistImages"   or .name == "albumImages"   then .value = true else . end)' <<<"$m")" \
      || warn "Lidarr : pochettes (folder.jpg) non activées (${API_ERR})."
  else warn "Lidarr : métadonnées Kodi/Emby introuvables — pas de folder.jpg par album."; fi
  # Musique déjà là : chaque artiste renommé (commandes en file dans Lidarr, faites en arrière-plan), puis images posées.
  for a in $(curl -sf -m 30 -H "X-Api-Key: ${K}" "${L}/artist" | jq -r '.[].id' 2>/dev/null); do
    ids=$(curl -sf -m 60 -H "X-Api-Key: ${K}" "${L}/rename?artistId=${a}" | jq -c '[.[].trackFileId]' 2>/dev/null) || continue
    [[ "$ids" != "[]" ]] || continue
    api_call POST "${L}/command" "$K" "{\"name\":\"RenameFiles\",\"artistId\":${a},\"files\":${ids}}" || true
  done
  api_call POST "${L}/command" "$K" '{"name":"RefreshArtist"}' || true
  mkdir -p /etc/arrmada && : > "$fait"
  log "Lidarr : musique rangée par album, pochette folder.jpg dans chaque dossier (Navidrome)."
  return 0
}

arr_rangement() {
  # Noms des films et des épisodes, réglés une seule fois (un choix fait ensuite dans Radarr ou Sonarr est gardé) :
  #   - Radarr en français (titres, dossiers, fichiers) : « Le Voyage de Chihiro (2001) - Bluray-1080p.mkv » ; le
  #     dossier de genre est l'affaire de films-rangement (FILMS_PAR_GENRE) ;
  #   - Sonarr : « Série (année)/Saison 01/Série - S01E05 - Titre de l'épisode.mkv » (titres d'épisodes tels que TheTVDB
  #     les donne : Sonarr n'a pas de réglage de langue) ;
  #   - fichiers déjà là : renommés et rangés de même. Sans renommage (défaut des deux), chaque fichier garde le nom du
  #     torrent (« [ Torrent9.red ] Le.Brio.2017.FRENCH.720p… »). Les copies de downloads/ ne sont pas touchées.
  local fait=/etc/arrmada/arr-rangement.fait R="http://127.0.0.1:7878/api/v3" S="http://127.0.0.1:8989/api/v3" j ids fr
  [[ -e "$fait" ]] && return 0
  wait_for_port 7878 "Radarr" || return 0
  wait_for_port 8989 "Sonarr" || return 0
  fr=$(curl -sf -m 15 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/language" | jq -r '[.[] | select(.name == $n)][0].id // empty' --arg n "$L_RADARR_NOM") || fr=""
  j=$(curl -sf -m 15 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/config/ui") && [[ -n "$fr" ]] \
    && api_call PUT "${R}/config/ui/$(jq -r '.id' <<<"$j")" "$RADARR_API_KEY" "$(jq -c --argjson l "$fr" '.movieInfoLanguage = $l' <<<"$j")" \
    || warn "Radarr : infos des films non passées en ${L_RADARR_NOM} (${API_ERR:-langue introuvable})."
  j=$(curl -sf -m 15 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/config/naming") || { warn "Radarr : nommage illisible — fichiers non renommés."; return 0; }
  api_call PUT "${R}/config/naming/$(jq -r '.id' <<<"$j")" "$RADARR_API_KEY" "$(jq -c '.renameMovies = true
      | .movieFolderFormat = "{Movie Title:\($l)} ({Release Year})"
      | .standardMovieFormat = "{Movie Title:\($l)} ({Release Year}) - {Quality Title}"' --arg l "${L_ISO2^^}" <<<"$j")" \
    || { warn "Radarr : renommage non activé (${API_ERR})."; return 0; }
  j=$(curl -sf -m 15 -H "X-Api-Key: ${SONARR_API_KEY}" "${S}/config/naming") || { warn "Sonarr : nommage illisible — épisodes non renommés."; return 0; }
  api_call PUT "${S}/config/naming/$(jq -r '.id' <<<"$j")" "$SONARR_API_KEY" "$(jq -c '.renameEpisodes = true
      | .standardEpisodeFormat = "{Series Title} - S{season:00}E{episode:00} - {Episode Title}"
      | .dailyEpisodeFormat    = "{Series Title} - {Air-Date} - {Episode Title}"
      | .animeEpisodeFormat    = "{Series Title} - S{season:00}E{episode:00} - {Episode Title}"
      | .seriesFolderFormat    = "{Series TitleYear}"
      | .seasonFolderFormat    = "Saison {season:00}"
      | .specialsFolderFormat  = "Bonus"' <<<"$j")" \
    || { warn "Sonarr : renommage non activé (${API_ERR})."; return 0; }
  # Déjà là : fichiers des films renommés (titre français), séries déplacées vers leur nouveau dossier puis épisodes
  # renommés (commandes en file dans Radarr et Sonarr, faites en arrière-plan).
  ids=$(curl -sf -m 60 -H "X-Api-Key: ${RADARR_API_KEY}" "${R}/movie" | jq -c '[.[] | select(.hasFile) | .id]') || ids='[]'
  [[ "$ids" == "[]" ]] || api_call POST "${R}/command" "$RADARR_API_KEY" "{\"name\":\"RenameMovie\",\"movieIds\":${ids}}" || true
  ids=$(curl -sf -m 60 -H "X-Api-Key: ${SONARR_API_KEY}" "${S}/series" | jq -c '[.[].id]') || ids='[]'
  if [[ "$ids" != "[]" ]]; then
    api_call PUT "${S}/series/editor" "$SONARR_API_KEY" "{\"seriesIds\":${ids},\"rootFolderPath\":\"/data/series\",\"moveFiles\":true}" \
      || warn "Sonarr : dossiers des séries non renommés (${API_ERR})."
    api_call POST "${S}/command" "$SONARR_API_KEY" "{\"name\":\"RenameSeries\",\"seriesIds\":${ids}}" || true
  fi
  mkdir -p /etc/arrmada && : > "$fait"
  log "Radarr et Sonarr : films en français, fichiers et épisodes renommés proprement (rangement par genre : films-rangement)."
  return 0
}

lidarr_music_profiles() {
  # Qualité de la musique : deux profils Lidarr, tenus à jour à chaque lancement.
  #   « ArrMada FLAC » : sans perte 16 bits (FLAC, ALAC, APE, WavPack) ; MP3/AAC haute qualité accepté en attendant,
  #                      remplacé dès qu'une version sans perte sort. 24 bits (hi-res) exclu : 2 à 3 fois plus lourd,
  #                      aucune différence audible.
  #   « ArrMada MP3 »  : MP3/AAC/OGG 256-320 kb/s ou VBR V0/V2, jamais en dessous, jamais de FLAC.
  # Artistes suivis (LIDARR_ARTISTS) -> profil de MUSIQUE_QUALITE_SUIVIS ; tous les autres -> MUSIQUE_QUALITE_AUTRES
  # (profil par défaut du dossier musique, donc des artistes ajoutés à la main). Un artiste mis à la main sur l'autre
  # profil ArrMada le garde, sauf quand le réglage MUSIQUE_QUALITE_AUTRES change. Les profils d'origine de Lidarr
  # (Any, Lossless, Standard) sont retirés une fois inutilisés : l'écran d'ajout ne propose plus que les deux nôtres.
  # Remplit LIDARR_QP_SUIVIS et LIDARR_QP_AUTRES (ids), utilisés par lidarr_add_artist.
  LIDARR_QP_SUIVIS=""; LIDARR_QP_AUTRES=""
  wait_for_port 8686 "Lidarr" || return 0
  local L="http://127.0.0.1:8686/api/v1" K="$LIDARR_API_KEY" profs modele nom grp cut p id body
  profs=$(curl -sf -m 15 -H "X-Api-Key: ${K}" "${L}/qualityprofile") || { warn "Lidarr : profils de qualité illisibles — qualité de la musique non réglée."; return 0; }
  modele=$(jq -c '([.[] | select(.name == "Any")][0] // .[0]) // empty' <<<"$profs")
  [[ -n "$modele" ]] || { warn "Lidarr : aucun profil modèle — qualité de la musique non réglée."; return 0; }
  for nom in "ArrMada FLAC" "ArrMada MP3"; do
    if [[ "$nom" == "ArrMada FLAC" ]]; then grp='[1004,1005]'; cut=1005; else grp='[1003,1004]'; cut=1004; fi
    # Groupes autorisés : 1003 = MP3 256/V2, AAC 256, OGG Q7-Q8 ; 1004 = MP3 320/V0, AAC 320/VBR, OGG Q9-Q10 ;
    # 1005 = sans perte (sorti des versions 24 bits, placées à part et refusées). Tout le reste est refusé.
    p=$(jq -c --arg n "$nom" '[.[] | select(.name == $n)][0] // empty' <<<"$profs")
    [[ -n "$p" ]] || p=$(jq -c --arg n "$nom" 'del(.id) | .name = $n' <<<"$modele")
    body=$(jq -c --argjson m "$modele" --argjson g "$grp" --argjson c "$cut" '
      .upgradeAllowed = true | .cutoff = $c |
      .items = [ $m.items[] |
        if ((.items // []) | length) > 0 then
          (.id as $i | ($g | index($i)) != null) as $ok |
          if .id == 1005 then
            ( .items[] | select(.quality.name | test("24bit")) | .allowed = false ),
            ( .items |= map(select(.quality.name | test("24bit") | not) | .allowed = $ok) | .allowed = $ok )
          else .items |= map(.allowed = $ok) | .allowed = $ok end
        else .allowed = false end ]' <<<"$p") || { warn "Lidarr : profil ${nom} non calculé."; continue; }
    id=$(jq -r '.id // empty' <<<"$body")
    if [[ -n "$id" ]]; then
      api_call PUT "${L}/qualityprofile/${id}" "$K" "$body" || { warn "Lidarr : profil ${nom} non mis à jour (${API_ERR})."; continue; }
    else
      id=$(curl -sf -m 15 -X POST -H "X-Api-Key: ${K}" -H "Content-Type: application/json" -d "$body" "${L}/qualityprofile" | jq -r '.id // empty') \
        || id=""
      [[ -n "$id" ]] || { warn "Lidarr : profil ${nom} non créé."; continue; }
    fi
    if [[ "$nom" == "ArrMada FLAC" ]]; then local qp_flac=$id; else local qp_mp3=$id; fi
  done
  [[ -n "${qp_flac:-}" && -n "${qp_mp3:-}" ]] || return 0
  [[ "$MUSIQUE_QUALITE_SUIVIS" == mp3 ]] && LIDARR_QP_SUIVIS=$qp_mp3 || LIDARR_QP_SUIVIS=$qp_flac
  [[ "$MUSIQUE_QUALITE_AUTRES" == flac ]] && LIDARR_QP_AUTRES=$qp_flac || LIDARR_QP_AUTRES=$qp_mp3

  # Profil par défaut du dossier musique (artistes ajoutés à la main dans Lidarr)
  local rf
  rf=$(curl -sf -m 15 -H "X-Api-Key: ${K}" "${L}/rootfolder" | jq -c '[.[] | select(.path == "/data/musique")][0] // empty') || rf=""
  if [[ -n "$rf" && "$(jq -r '.defaultQualityProfileId' <<<"$rf")" != "$LIDARR_QP_AUTRES" ]]; then
    api_call PUT "${L}/rootfolder/$(jq -r '.id' <<<"$rf")" "$K" "$(jq -c --argjson q "$LIDARR_QP_AUTRES" 'del(.unmappedFolders) | .defaultQualityProfileId = $q' <<<"$rf")" \
      || warn "Lidarr : profil par défaut du dossier musique non réglé (${API_ERR})."
  fi

  # Artistes déjà là : suivis -> profil des suivis ; autres sur un profil d'origine (ou sur l'ancien profil « autres »
  # si le réglage vient de changer) -> profil des autres.
  local etat=/etc/arrmada/musique.etat avant="" suivis artistes ids_s ids_a ancien
  [[ -r "$etat" ]] && avant=$(sed -n 's/^AUTRES=//p' "$etat")
  case "$avant" in flac) ancien=$qp_flac ;; mp3) ancien=$qp_mp3 ;; *) ancien=$LIDARR_QP_AUTRES ;; esac
  suivis=$(tr '|' '\n' <<<"${LIDARR_ARTISTS:-}" | sed 's/^ *//; s/ *$//' | jq -R -s -c 'split("\n") | map(ascii_downcase | select(length > 0))')
  artistes=$(curl -sf -m 30 -H "X-Api-Key: ${K}" "${L}/artist") || artistes='[]'
  ids_s=$(jq -c --argjson s "$suivis" --argjson q "$LIDARR_QP_SUIVIS" \
    '[.[] | select((.artistName | ascii_downcase) as $n | $s | index($n)) | select(.qualityProfileId != $q) | .id]' <<<"$artistes")
  ids_a=$(jq -c --argjson s "$suivis" --argjson q "$LIDARR_QP_AUTRES" --argjson f "$qp_flac" --argjson m "$qp_mp3" --argjson anc "$ancien" \
    '[.[] | select((.artistName | ascii_downcase) as $n | ($s | index($n)) | not)
          | select(.qualityProfileId != $q and (.qualityProfileId == $anc or (.qualityProfileId != $f and .qualityProfileId != $m))) | .id]' <<<"$artistes")
  local ids q n
  for q in S A; do
    if [[ $q == S ]]; then ids=$ids_s; p=$LIDARR_QP_SUIVIS; else ids=$ids_a; p=$LIDARR_QP_AUTRES; fi
    n=$(jq 'length' <<<"$ids"); (( n > 0 )) || continue
    api_call PUT "${L}/artist/editor" "$K" "{\"artistIds\":${ids},\"qualityProfileId\":${p}}" \
      && log "Lidarr : ${n} artiste(s) passé(s) en $( [[ $p == "$qp_flac" ]] && echo FLAC || echo MP3 )." \
      || warn "Lidarr : changement de profil de ${n} artiste(s) refusé (${API_ERR})."
  done
  mkdir -p /etc/arrmada && printf 'AUTRES=%s\n' "$MUSIQUE_QUALITE_AUTRES" > "$etat"

  # Profils d'origine retirés s'ils ne servent plus (un profil encore utilisé est refusé par Lidarr : sans effet).
  artistes=$(curl -sf -m 30 -H "X-Api-Key: ${K}" "${L}/artist") || artistes='[]'
  jq -r '.[] | select(.name == "Any" or .name == "Lossless" or .name == "Standard") | .id' <<<"$profs" | while read -r id; do
    jq -e --argjson i "$id" 'any(.[]; .qualityProfileId == $i)' <<<"$artistes" >/dev/null && continue
    curl -sf -m 15 -o /dev/null -X DELETE -H "X-Api-Key: ${K}" "${L}/qualityprofile/${id}" || true
  done
  log "Lidarr : artistes suivis en $( [[ $LIDARR_QP_SUIVIS == "$qp_flac" ]] && echo "FLAC (MP3 320 en attendant)" || echo "MP3 haute qualité" ), autres en $( [[ $LIDARR_QP_AUTRES == "$qp_flac" ]] && echo "FLAC (MP3 320 en attendant)" || echo "MP3 haute qualité (256-320 kb/s)" )."
  return 0
}

ct_ip() { user_podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1" 2>/dev/null; }
netns_curl() {
  # curl lancé DANS le réseau rootless des conteneurs : joint les services sans port publié (Seerr, Navidrome...)
  user_podman unshare --rootless-netns curl "$@"
}

airsonic_provision() {
  # Airsonic-Advanced (AIRSONIC) : compte « admin » au mot de passe commun, puis un compte par membre de la famille
  # (identifiant = mot de passe = nom en minuscules, comme Navidrome ; un compte renommé n'est jamais recréé).
  # Airsonic crée admin/admin au 1er démarrage et GARDE chaque ancien mot de passe valable quand on en pose un nouveau :
  # le petit programme ci-dessous passe par sa page « Identifiants » pour poser le nouveau et supprimer tous les autres.
  [[ "$AIRSONIC_ACTIF" == true ]] || return 0
  local ip A Q r m n=0 users deja="${BASE_DIR}/airsonic/.comptes-famille" hexpw py
  py=$(cat <<'AIRSONIC_PY'
# Airsonic-Advanced : pose le nouveau mot de passe du compte argv[2] et supprime tous ses autres identifiants.
# Airsonic garde chaque ancien mot de passe valable (admin/admin compris) et ne propose aucune API pour les retirer :
# on passe donc par sa page « Identifiants », comme à la main. Le nouveau est chiffré de façon réversible
# (encrypted-AES-GCM), seule façon d'accepter la connexion par jeton des applis Subsonic.
# Entrée standard : le nouveau mot de passe, puis les anciens possibles (un par ligne ; jamais sur la ligne de commande).
# Affiche : deja (rien à faire), ok, ou refus (aucun mot de passe connu n'est accepté).
import re, sys, http.cookiejar, urllib.error, urllib.parse, urllib.request
from html.parser import HTMLParser
BASE, USER = sys.argv[1], sys.argv[2]
NOUVEAU, *ANCIENS = [l.rstrip("\n") for l in sys.stdin if l.rstrip("\n")]
REVERSIBLE = "encrypted-AES-GCM"


class SansRedirection(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k): return None


op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()), SansRedirection)
def get(chemin): return op.open(BASE + chemin, timeout=30).read().decode("utf-8", "replace")
def post(chemin, donnees):
    try: return op.open(urllib.request.Request(BASE + chemin, data=urllib.parse.urlencode(donnees).encode()), timeout=30).headers.get("Location", "")
    except urllib.error.HTTPError as e: return e.headers.get("Location", "") or str(e.code)
def jeton(page): return re.search(r'name="_csrf" value="([^"]+)"', page).group(1)
def connexion(mdp):
    return "error" not in post("/login", {"_csrf": jeton(get("/login")), "j_username": USER, "j_password": mdp})


class Formulaire(HTMLParser):
    """Champs du formulaire /credentialsSettings/update et lignes des identifiants Airsonic."""
    def __init__(s):
        super().__init__(); s.dedans = False; s.champs = []; s.liste = None; s.lignes = []; s.ligne = None
    def handle_starttag(s, t, a):
        a = dict(a)
        if t == "form": s.dedans = a.get("action") == "/credentialsSettings/update"
        if not s.dedans: return
        if t == "tr" and a.get("class") == "airsonic-cred": s.ligne = []; s.lignes.append(s.ligne)
        if t == "input" and a.get("name") and a.get("type") not in ("submit", "button", "reset", "checkbox"):
            s.champs.append((a["name"], a.get("value") or ""))
        if t == "select": s.liste = a.get("name"); s.premier = s.choisi = None
        if t == "option" and s.liste:
            if s.premier is None: s.premier = a.get("value")
            if "selected" in a: s.choisi = a.get("value")
    def handle_endtag(s, t):
        if t == "select" and s.liste: s.champs.append((s.liste, s.choisi or s.premier)); s.liste = None
        if t == "form": s.dedans = False
        if t == "tr": s.ligne = None
    def handle_data(s, d):
        if s.ligne is not None and d.strip(): s.ligne.append(d.strip())


def lire():
    f = Formulaire(); f.feed(get("/credentialsSettings.view")); return f


def encodeur(f, i): return dict(f.champs).get(f"credentials[{i}].encoder")


if connexion(NOUVEAU):
    f = lire()
    if len(f.lignes) == 1 and encodeur(f, f.lignes[0][0]) == REVERSIBLE:
        print("deja"); sys.exit(0)
elif not any(connexion(p) for p in ANCIENS):
    print("refus"); sys.exit(2)
page = get("/credentialsSettings.view")
post("/credentialsSettings.view", {"_csrf": jeton(page), "app": "AIRSONIC", "username": USER, "credential": NOUVEAU,
                                   "confirmCredential": NOUVEAU, "encoder": REVERSIBLE, "expiration": "", "comment": "ArrMada"})
f = lire()
numeros = [int(l[0]) for l in f.lignes if l and l[0].isdigit()]
if not numeros: print("refus"); sys.exit(2)
garde = max(numeros)   # le plus récent : celui qu'on vient d'ajouter
if encodeur(f, garde) != REVERSIBLE: print("refus"); sys.exit(2)
post("/credentialsSettings/update", f.champs + [(f"credentials[{i}].markedForDeletion", "true") for i in numeros if i != garde])
print("ok" if len(lire().lignes) == 1 else "refus")
AIRSONIC_PY
)
  ip=$(ct_ip airsonic) || ip=""
  [[ -n "$ip" ]] || { warn "Airsonic : conteneur introuvable — comptes à créer à la main."; return 0; }
  A="http://${ip}:4040"
  for _ in $(seq 1 60); do netns_curl -sf -m 5 -o /dev/null "${A}/login" && break; sleep 3; done   # Java : ~1 min au 1er démarrage
  as_ident() {   # $1 = compte, $2 = nouveau mot de passe, suite = anciens possibles
    printf '%s\n' "${@:2}" | user_podman unshare --rootless-netns python3 -I -c "$py" "$A" "$1" 2>/dev/null | tail -n1
  }
  r=$(as_ident admin "$AUTHENTIK_BOOTSTRAP_PASSWORD" "${ADMIN_PW_OLDS[@]}" admin) || r=""
  case "$r" in
    deja) log "Airsonic : compte admin déjà en place." ;;
    ok)   log "Airsonic : compte admin au mot de passe commun (admin/admin d'origine supprimé)." ;;
    *)    warn "Airsonic : mot de passe admin non posé (ni l'ancien ni le nouveau acceptés) — Airsonic > Réglages > Identifiants."
          (( ${#ADMIN_PW_OLDS[@]} )) && pw_rotate_fail "Airsonic"
          return 0 ;;
  esac
  hexpw=$(printf '%s' "$AUTHENTIK_BOOTSTRAP_PASSWORD" | od -An -tx1 | tr -d ' \n')
  Q="u=admin&p=enc:${hexpw}&v=1.15.0&c=arrmada&f=json"
  netns_curl -sf -m 30 -o /dev/null "${A}/rest/startScan.view?${Q}" || true   # 1re analyse de la musique tout de suite
  (( ${#MEMBRES[@]} )) || return 0
  users=$(netns_curl -sf -m 15 "${A}/rest/getUsers.view?${Q}" | jq -r '[."subsonic-response".users.user[]?.username | ascii_downcase]' 2>/dev/null) || users="[]"
  for m in "${MEMBRES[@]}"; do
    grep -qx "${m}" "$deja" 2>/dev/null && continue
    if ! jq -e --arg u "${m,,}" 'index($u)' <<<"$users" >/dev/null 2>&1; then
      netns_curl -sf -m 15 "${A}/rest/createUser.view?${Q}&username=${m,,}&password=enc:$(printf '%s' "${m,,}" | od -An -tx1 | tr -d ' \n')&email=${m,,}@arrmada.invalid&streamRole=true&playlistRole=true&downloadRole=true&coverArtRole=true&commentRole=true&podcastRole=true&settingsRole=true" \
        | jq -e '."subsonic-response".status == "ok"' >/dev/null 2>&1 || { warn "Airsonic : compte ${m,,} non créé."; continue; }
      # mot de passe chiffré de façon réversible (connexion par jeton des applis), comme pour admin
      [[ "$(as_ident "${m,,}" "${m,,}" "${m,,}")" =~ ^(ok|deja)$ ]] || warn "Airsonic : compte ${m,,} créé, mais les applis par jeton pourraient le refuser."
      n=$((n+1))
    fi
    echo "${m}" >> "$deja"
  done
  (( n )) && log "Airsonic : ${n} compte(s) de la famille créé(s) (identifiant = mot de passe = nom en minuscules, ex. profil1)."
  return 0
}

navidrome_plugins() {
  # Plugins de Navidrome (format .ndp, dernière version publiée sur GitHub, remplacée seulement si elle a changé) :
  #   - apple-music : biographies d'artistes en français, images, artistes proches, albums (agent en tête de ND_AGENTS) ;
  #   - nd-lyrics   : paroles synchronisées cherchées en ligne (lrc.red, LRCLIB) quand le fichier n'en a pas.
  # Réglés et activés une seule fois : un plugin désactivé ou réglé ensuite dans Navidrome (Plugins) reste comme on l'a laissé.
  #   - audiomuseai : « Mix instantané » de morceaux qui sonnent pareil, seulement avec l'analyse sonore (AUDIOMUSE).
  local D="${BASE_DIR}/navidrome/plugins" M="${BASE_DIR}/navidrome/plugins/.arrmada-actives" r repo id u t change=0 actifs
  local liste=("navidrome/apple-music-plugin apple-music" "J0R6IT0/navidrome-lyrics-plugin nd-lyrics")
  [[ "$AUDIOMUSE_ACTIF" == true ]] && liste+=("NeptuneHub/AudioMuse-AI-NV-plugin audiomuseai")
  install -d -o "$TARGET_USER" -g "$TARGET_USER" "$D"
  nd_cli() { user_podman exec navidrome /app/navidrome -n "$@" 2>&1 | grep -v -E 'No configuration file|cache' || true; }
  actif() { nd_cli plugin list | grep -qE "^$1[[:space:]].*[[:space:]]true([[:space:]]|$)"; }
  for r in "${liste[@]}"; do
    read -r repo id <<<"$r"
    u=$(curl -sf -m 20 "https://api.github.com/repos/${repo}/releases/latest" 2>/dev/null \
      | jq -r --arg f "${id}.ndp" '.assets[]? | select(.name == $f) | .browser_download_url' 2>/dev/null | head -1) || u=""
    if [[ -z "$u" ]]; then
      [[ -s "$D/${id}.ndp" ]] && log "Navidrome : plugin ${id} gardé (GitHub injoignable)." || warn "Navidrome : plugin ${id} non téléchargé (GitHub injoignable)."
      continue
    fi
    t="$D/.${id}.ndp.tmp"
    if curl -sfL -m 120 -o "$t" "$u" && python3 -I -c 'import sys,zipfile; z=zipfile.ZipFile(sys.argv[1]); z.getinfo("manifest.json"); z.getinfo("plugin.wasm")' "$t" 2>/dev/null; then
      if ! cmp -s "$t" "$D/${id}.ndp"; then
        mv -f "$t" "$D/${id}.ndp"; change=1; u=${u#*/download/}; log "Navidrome : plugin ${id} ${u%%/*} installé."
      fi
    else warn "Navidrome : plugin ${id} : téléchargement invalide, version précédente gardée."; fi
    rm -f "$t"
  done
  chown -R "$TARGET_USER:$TARGET_USER" "$D"
  (( change )) && nd_cli plugin rescan >/dev/null
  actifs=$(cat "$M" 2>/dev/null || true)
  if [[ " $actifs " != *" apple-music "* && -s "$D/apple-music.ndp" ]]; then
    nd_cli plugin edit apple-music --config '{"countries":"fr,us"}' >/dev/null
    nd_cli plugin enable apple-music >/dev/null
    actif apple-music && { actifs+=" apple-music"; change=1; } \
      || warn "Navidrome : plugin apple-music non activé (Navidrome → Plugins)."
  fi
  if [[ " $actifs " != *" nd-lyrics "* && -s "$D/nd-lyrics.ndp" ]]; then
    nd_cli plugin edit nd-lyrics --all-users --all-libraries --no-write-access >/dev/null   # musique en lecture seule
    nd_cli plugin enable nd-lyrics >/dev/null
    actif nd-lyrics && { actifs+=" nd-lyrics"; change=1; } \
      || warn "Navidrome : plugin nd-lyrics non activé (Navidrome → Plugins)."
  fi
  if [[ "$AUDIOMUSE_ACTIF" == true && " $actifs " != *" audiomuseai "* && -s "$D/audiomuseai.ndp" ]]; then
    nd_cli plugin edit audiomuseai --config "{\"apiUrl\":\"http://audiomuse:8000\",\"apiToken\":\"${AUDIOMUSE_API_TOKEN}\"}" >/dev/null
    nd_cli plugin enable audiomuseai >/dev/null
    actif audiomuseai && { actifs+=" audiomuseai"; change=1; } \
      || warn "Navidrome : plugin audiomuseai non activé (Navidrome → Plugins)."
  elif [[ "$AUDIOMUSE_ACTIF" != true && " $actifs " == *" audiomuseai "* ]]; then
    nd_cli plugin disable audiomuseai >/dev/null; actifs=${actifs/ audiomuseai/}; change=1   # analyse sonore retirée
  fi
  printf '%s\n' "$actifs" > "$M"; chown "$TARGET_USER:$TARGET_USER" "$M"
  # Le serveur ne relit ses plugins qu'au démarrage
  (( change )) && { arrmada_appli restart navidrome >/dev/null && log "Navidrome : plugins en place (${actifs# })."; }
  return 0
}

audiomuse_provision() {
  # Analyse sonore (AUDIOMUSE) : AudioMuse-AI est déjà relié à Navidrome (variables du compose). Il reste à planifier
  # l'analyse de la musique (chaque nuit, 2 h 30) et les playlists par ambiance (dimanche, 5 h 30), une seule fois :
  # une planification changée ensuite sur http://audiomuse.<domaine> (compte admin) est gardée.
  [[ "$AUDIOMUSE_ACTIF" == true ]] || return 0
  local A H="Authorization: Bearer ${AUDIOMUSE_API_TOKEN}" i cron
  A="http://$(ct_ip audiomuse):8000"
  for i in $(seq 1 60); do netns_curl -sf -m 5 -o /dev/null -H "$H" "${A}/api/config" && break; sleep 5; done
  cron=$(netns_curl -sf -m 15 -H "$H" "${A}/api/cron") \
    || { warn "AudioMuse-AI injoignable : analyse non planifiée (${SCHEMA}://audiomuse.${SSO_DOMAIN} → Scheduled tasks)."; return 0; }
  [[ "$(jq 'length' <<<"$cron" 2>/dev/null)" == 0 ]] || return 0
  netns_curl -sf -m 15 -o /dev/null -H "$H" -H "Content-Type: application/json" \
      -d '{"name":"Analyse de la musique (nuit)","task_type":"analysis","cron_expr":"30 2 * * *","enabled":true}' "${A}/api/cron" \
    && netns_curl -sf -m 15 -o /dev/null -H "$H" -H "Content-Type: application/json" \
      -d '{"name":"Playlists par ambiance","task_type":"clustering","cron_expr":"30 5 * * 0","enabled":true}' "${A}/api/cron" \
    && log "AudioMuse-AI : analyse de la musique chaque nuit (2 h 30), playlists par ambiance chaque dimanche (5 h 30)." \
    || warn "AudioMuse-AI : planification refusée (à faire sur ${SCHEMA}://audiomuse.${SSO_DOMAIN} → Scheduled tasks)."
  return 0
}

invidious_provision() {
  # Compte « admin » d'Invidious, créé directement en base : l'inscription par le site exige un captcha. Mot de passe
  # haché en bcrypt par PostgreSQL (pgcrypto, format lu par Invidious), remis au mot de passe commun à chaque passage
  # (suit donc ADMIN_PASSWORD sans avoir besoin de l'ancien). Puis abonnement aux INVIDIOUS_CHANNELS par l'API.
  local ip I tag sid c r ok=0 try
  ip=$(ct_ip invidious) || ip=""
  [[ -n "$ip" ]] || { warn "Invidious : conteneur introuvable — compte et abonnements à créer à la main."; return 0; }
  I="http://${ip}:3000"
  for try in $(seq 1 40); do netns_curl -sf -m 5 -o /dev/null "${I}/api/v1/stats" && break; sleep 3; done
  tag="q$(openssl rand -hex 6)"   # délimiteur $tag$…$tag$ : le mot de passe passe tel quel, sans échappement SQL
  if ! printf "CREATE EXTENSION IF NOT EXISTS pgcrypto;
INSERT INTO users (updated, notifications, subscriptions, email, preferences, password, token, watched, feed_needs_update)
VALUES (now(), '{}', '{}', 'admin', '{}', crypt(\$${tag}\$%s\$${tag}\$, gen_salt('bf', 10)), encode(gen_random_bytes(32), 'base64'), '{}', true)
ON CONFLICT (email) DO UPDATE SET password = EXCLUDED.password;\n" "$AUTHENTIK_BOOTSTRAP_PASSWORD" \
      | user_podman exec -i invidious-db psql -q -v ON_ERROR_STOP=1 -U invidious -d invidious >/dev/null 2>&1; then
    warn "Invidious : création du compte admin impossible (base invidious-db) — compte à créer à la main."; return 0
  fi
  (( ${#INVIDIOUS_CHANNELS[@]} )) || { log "Invidious : compte admin prêt (aucune chaîne dans INVIDIOUS_CHANNELS)."; return 0; }
  # Connexion : le cookie SID est posé pour le domaine invidious.${SSO_DOMAIN}, on le relit dans l'en-tête et on le
  # renvoie à la main (appel direct à l'IP du conteneur). Mot de passe envoyé par l'entrée standard (absent de ps).
  sid=$(printf '%s' "$AUTHENTIK_BOOTSTRAP_PASSWORD" | netns_curl -s -m 30 -D - -o /dev/null "${I}/login?type=invidious" \
        --data-urlencode "email=admin" --data-urlencode "password@-" -d "action=signin" 2>/dev/null \
        | sed -n 's/^[Ss]et-[Cc]ookie: SID=\([^;]*\).*/\1/p' | head -1) || sid=""
  [[ -n "$sid" ]] || { warn "Invidious : connexion du compte admin refusée — abonnements à faire à la main."; return 0; }
  for c in "${INVIDIOUS_CHANNELS[@]}"; do   # déjà abonné = sans effet ; la 1re fois, Invidious récupère les vidéos
    r=$(netns_curl -s -m 90 -o /dev/null -w '%{http_code}' -X POST -H "Cookie: SID=${sid}" "${I}/api/v1/auth/subscriptions/${c}") || r=000
    [[ "$r" == 204 ]] && ok=$((ok+1)) || warn "Invidious : abonnement à la chaîne ${c} refusé (HTTP ${r}) — identifiant à vérifier."
  done
  printf "DELETE FROM session_ids WHERE id = \$${tag}\$%s\$${tag}\$;\n" "$sid" \
    | user_podman exec -i invidious-db psql -q -U invidious -d invidious >/dev/null 2>&1 || true   # ferme la session du script
  log "Invidious : compte admin prêt, ${ok}/${#INVIDIOUS_CHANNELS[@]} chaîne(s) suivie(s) (page d'accueil « Populaire »)."
  return 0
}

navidrome_radios() {
  # Webradios de NAVIDROME_RADIOS ajoutées dans Navidrome (menu Radios) par l'API Subsonic, avec le compte admin.
  # Une radio déjà présente (même nom) est mise à jour si son adresse a changé ; celles ajoutées à la main sont gardées.
  (( ${#NAVIDROME_RADIOS[@]} )) || return 0
  local salt tok q list r name url home id cur ok=0
  salt=$(printf '%04x%04x' $RANDOM $RANDOM)
  tok=$(printf '%s' "${AUTHENTIK_BOOTSTRAP_PASSWORD}${salt}" | md5sum | cut -d' ' -f1)
  q="u=admin&t=${tok}&s=${salt}&v=1.16.1&c=ArrMada&f=json"
  nd_api() { curl -s -m 15 -H "Host: navidrome.${SSO_DOMAIN}" -G "http://127.0.0.1/rest/$1" --data "${q}" "${@:2}" 2>/dev/null; }
  list=$(nd_api getInternetRadioStations.view | jq -c '.["subsonic-response"] | select(.status == "ok") | [.internetRadioStations.internetRadioStation[]?]' 2>/dev/null) || list=""   # Navidrome lent (délai dépassé) : radios remises à la prochaine fois
  [[ -n "$list" ]] || { warn "Navidrome : liste des radios illisible (compte admin ?) — radios à ajouter à la main (menu Radios)."; return 0; }
  for r in "${NAVIDROME_RADIOS[@]}"; do
    IFS='|' read -r name url home _ <<<"$r"
    id=$(jq -r --arg n "$name" '[.[] | select(.name == $n)][0].id // empty' <<<"$list")
    cur=$(jq -r --arg n "$name" '[.[] | select(.name == $n)][0].streamUrl // empty' <<<"$list")
    if [[ -z "$id" ]]; then
      nd_api createInternetRadioStation.view --data-urlencode "name=${name}" --data-urlencode "streamUrl=${url}" --data-urlencode "homepageUrl=${home}" \
        | jq -e '.["subsonic-response"].status == "ok"' >/dev/null 2>&1 && ok=$((ok+1)) || warn "Navidrome : radio « ${name} » non ajoutée."
    elif [[ "$cur" != "$url" ]]; then
      nd_api updateInternetRadioStation.view --data-urlencode "id=${id}" --data-urlencode "name=${name}" --data-urlencode "streamUrl=${url}" --data-urlencode "homepageUrl=${home}" \
        | jq -e '.["subsonic-response"].status == "ok"' >/dev/null 2>&1 && ok=$((ok+1)) || warn "Navidrome : radio « ${name} » non mise à jour."
    else ok=$((ok+1)); fi
  done
  log "Navidrome : ${ok}/${#NAVIDROME_RADIOS[@]} webradio(s) en place (menu Radios)."
  navidrome_radios_logos
  return 0
}

navidrome_radio_logo_png() {
  # Logo $1 (URL) -> PNG carré $2 : SVG rendu par rsvg-convert ; image non carrée centrée sur fond blanc 400x400.
  local src=$1 out=$2 d ct dims
  d=$(mktemp -d) || return 1
  ct=$(curl -sfL -m 30 -A "Mozilla/5.0 (X11; Linux x86_64) ArrMada/1.0" -o "${d}/src" -w '%{content_type}' "$src" 2>/dev/null) || { rm -rf "$d"; return 1; }
  case "$ct" in
    *svg*)  rsvg-convert -w 400 "${d}/src" -o "${d}/img.png" 2>/dev/null || { rm -rf "$d"; return 1; } ;;
    image/png|image/jpeg) cp "${d}/src" "${d}/img.png" ;;
    *) rm -rf "$d"; return 1 ;;
  esac
  dims=$(python3 -I -c 'import struct,sys
d=open(sys.argv[1],"rb").read()
if d[:8]==b"\x89PNG\r\n\x1a\n": print(*struct.unpack(">II",d[16:24]), "png")
elif d[:2]==b"\xff\xd8":
    i=2
    while i+9<len(d):
        m,l=d[i+1],struct.unpack(">H",d[i+2:i+4])[0]
        if m in (0xC0,0xC1,0xC2):
            h,w=struct.unpack(">HH",d[i+5:i+9]); print(w,h,"jpeg"); break
        i+=2+l' "${d}/img.png" 2>/dev/null)
  read -r w h fmt <<<"$dims"
  [[ -n "$fmt" ]] || { rm -rf "$d"; return 1; }
  if [[ "$w" == "$h" && "$fmt" == png ]]; then cp "${d}/img.png" "$out"
  else
    local ix iy iw ih; read -r ix iy iw ih <<<"$([[ "$w" == "$h" ]] && echo "0 0 400 400" || echo "32 32 336 336")"
    printf '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400"><rect width="400" height="400" fill="#fff"/><image x="%s" y="%s" width="%s" height="%s" preserveAspectRatio="xMidYMid meet" href="data:image/%s;base64,%s"/></svg>' \
      "$ix" "$iy" "$iw" "$ih" "$fmt" "$(base64 -w0 "${d}/img.png")" > "${d}/carre.svg"
    rsvg-convert "${d}/carre.svg" -o "$out" 2>/dev/null || { rm -rf "$d"; return 1; }
  fi
  rm -rf "$d"
}

navidrome_radios_logos() {
  # Logos des radios de NAVIDROME_RADIOS, par l'API de Navidrome (téléversement d'image, Navidrome 0.6x) : seulement
  # pour une radio encore sans image ; un logo injoignable est simplement sauté (nouvel essai au passage suivant).
  local ip N tok list r name logo id f n=0 d
  ip=$(ct_ip navidrome) || ip=""; [[ -n "$ip" ]] || return 0
  N="http://${ip}:4533"
  tok=$(netns_curl -sf -m 15 -X POST -H "Content-Type: application/json" -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{username:"admin",password:$p}')" "${N}/auth/login" 2>/dev/null | jq -r '.token // empty')
  [[ -n "$tok" ]] || return 0
  list=$(netns_curl -sf -m 15 -H "x-nd-authorization: Bearer ${tok}" "${N}/api/radio?_end=1000" 2>/dev/null) || return 0
  d=$(mktemp -d); chmod 755 "$d"
  for r in "${NAVIDROME_RADIOS[@]}"; do
    IFS='|' read -r name _ _ logo <<<"$r"
    [[ -n "$logo" ]] || continue
    id=$(jq -r --arg n "$name" '[.[] | select(.name == $n and ((.uploadedImage // "") == ""))][0].id // empty' <<<"$list" 2>/dev/null)
    [[ -n "$id" ]] || continue
    f="${d}/${id}.png"
    navidrome_radio_logo_png "$logo" "$f" && chmod 644 "$f" \
      && netns_curl -sf -m 30 -o /dev/null -X POST -H "x-nd-authorization: Bearer ${tok}" -F "image=@${f};type=image/png" "${N}/api/radio/${id}/image" \
      && n=$((n+1)) || warn "Navidrome : logo de la radio « ${name} » non posé (nouvel essai au prochain passage)."
  done
  rm -rf "$d"
  (( n )) && log "Navidrome : ${n} logo(s) de radio posé(s)."
  return 0
}

navidrome_provision() {
  # 1er admin Navidrome par son API d'amorçage (n'existe que tant qu'aucun compte n'a été créé)
  local ip N r
  ip=$(ct_ip navidrome) || ip=""
  [[ -n "$ip" ]] || { warn "Navidrome: conteneur introuvable — compte à créer à la main."; return 0; }
  N="http://${ip}:4533"
  local try; for try in $(seq 1 30); do netns_curl -sf -m 5 -o /dev/null "${N}/ping" && break; sleep 3; done
  if ! netns_curl -sf -m 10 "${N}/app/" | grep -q 'firstTime\\":true'; then
    log "Navidrome : compte admin déjà en place."
    local old res t id u
    nd_login() { netns_curl -sf -m 15 -X POST -H "Content-Type: application/json" -d "$(jq -n --arg p "$1" '{username:"admin",password:$p}')" "${N}/auth/login" 2>/dev/null; }
    if (( ${#ADMIN_PW_OLDS[@]} )) && ! nd_login "$AUTHENTIK_BOOTSTRAP_PASSWORD" >/dev/null; then   # changement de mot de passe
      for old in "${ADMIN_PW_OLDS[@]}"; do
        res=$(nd_login "$old") || continue
        t=$(jq -r '.token' <<<"$res"); id=$(jq -r '.id' <<<"$res")
        u=$(netns_curl -sf -m 15 -H "x-nd-authorization: Bearer ${t}" "${N}/api/user/${id}") || u=""
        if [[ -n "$u" ]] && netns_curl -sf -m 15 -o /dev/null -X PUT -H "x-nd-authorization: Bearer ${t}" -H "Content-Type: application/json" \
            -d "$(jq -c --arg o "$old" --arg n "$AUTHENTIK_BOOTSTRAP_PASSWORD" '. + {password:$n, currentPassword:$o, changePassword:true}' <<<"$u")" \
            "${N}/api/user/${id}"; then
          log "Navidrome : nouveau mot de passe d'administration appliqué."
        else
          pw_rotate_fail "Navidrome"
        fi
        return 0
      done
      pw_rotate_fail "Navidrome (ni l'ancien ni le nouveau mot de passe acceptés)"
    fi
    return 0
  fi
  r=$(netns_curl -s -m 30 -o /dev/null -w '%{http_code}' -X POST -H "Content-Type: application/json" \
      -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{username:"admin",password:$p}')" "${N}/auth/createAdmin") || r=000
  [[ "$r" == 200 ]] && log "Navidrome : compte admin créé (même mot de passe qu'Authentik)." \
    || warn "Navidrome: création du compte admin refusée (HTTP ${r}) — à faire à la 1ère visite."
  return 0
}

navidrome_membres() {
  # Un compte Navidrome par membre de la famille (FAMILLE_MEMBRES) : sa musique, ses playlists, ses favoris, ses
  # « écoutés récemment ». Identifiant = mot de passe = nom en minuscules (profil1…) : simple à taper dans une appli, et
  # l'enjeu est faible (de la musique, aucun droit d'administration). Chacun peut le changer dans Navidrome.
  # Accès à toute la bibliothèque musicale. Un compte existant n'est jamais modifié ; un compte renommé n'est jamais
  # recréé (mémoire des comptes créés : nom d'origine|id).
  (( ${#MEMBRES[@]} )) || return 0
  local ip N t H users m n=0 r id deja="${BASE_DIR}/navidrome/.comptes-famille"
  ip=$(ct_ip navidrome) || ip=""
  [[ -n "$ip" ]] || return 0
  N="http://${ip}:4533"
  t=$(netns_curl -sf -m 15 -X POST -H "Content-Type: application/json" -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{username:"admin",password:$p}')" \
    "${N}/auth/login" 2>/dev/null | jq -r '.token // empty' 2>/dev/null) || t=""
  [[ -n "$t" ]] || { warn "Navidrome : connexion admin impossible — comptes de la famille non créés (relancer le script)."; return 0; }
  H="x-nd-authorization: Bearer ${t}"
  users=$(netns_curl -sf -m 15 -H "$H" "${N}/api/user") || users="[]"
  for m in "${MEMBRES[@]}"; do
    grep -q "^${m}|" "$deja" 2>/dev/null && continue
    id=$(jq -r --arg u "${m,,}" '.[]? | select((.userName // "" | ascii_downcase) == $u) | .id' <<<"$users")
    if [[ -n "$id" ]]; then echo "${m}|${id}" >> "$deja"; continue; fi
    if r=$(netns_curl -sf -m 15 -X POST -H "$H" -H "Content-Type: application/json" \
        -d "$(jq -n --arg u "${m,,}" --arg n "$m" --arg p "${m,,}" '{userName:$u, name:$n, password:$p, isAdmin:false}')" "${N}/api/user"); then
      echo "${m}|$(jq -r '.id // ""' <<<"$r" 2>/dev/null)" >> "$deja"; n=$((n+1))
    else
      warn "Navidrome : compte ${m,,} non créé."
    fi
  done
  (( n )) && log "Navidrome : ${n} compte(s) de la famille créé(s) (identifiant = mot de passe = nom en minuscules, ex. profil1)."
  return 0
}

navidrome_pont() {
  # Compte « pont » de Navidrome, réservé au Pont (PONT_ACTIF) : pas administrateur, il ne sert qu'à lire les albums
  # récents et les pochettes (API Subsonic, qui exige un compte). Mot de passe aléatoire, jamais celui d'ArrMada,
  # gardé dans navidrome/.pont-mdp (droits 600) et relu par pont_ecrire_config. S'il a été perdu, le script le remet.
  [[ "$PONT_ACTIF" == true ]] || return 0
  local ip N t H users id pw f="${BASE_DIR}/navidrome/.pont-mdp"
  ip=$(ct_ip navidrome) || ip=""
  [[ -n "$ip" ]] || return 0
  N="http://${ip}:4533"
  t=$(netns_curl -sf -m 15 -X POST -H "Content-Type: application/json" -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{username:"admin",password:$p}')" \
    "${N}/auth/login" 2>/dev/null | jq -r '.token // empty' 2>/dev/null) || t=""
  [[ -n "$t" ]] || { warn "Navidrome : connexion admin impossible — compte du Pont non créé (relancer le script)."; return 0; }
  H="x-nd-authorization: Bearer ${t}"
  users=$(netns_curl -sf -m 15 -H "$H" "${N}/api/user") || users="[]"
  id=$(jq -r '.[]? | select((.userName // "" | ascii_downcase) == "pont") | .id' <<<"$users")
  pw=$(cat "$f" 2>/dev/null) || pw=""
  if [[ -z "$id" ]]; then
    pw=$(openssl rand -hex 16)
    netns_curl -sf -m 15 -o /dev/null -X POST -H "$H" -H "Content-Type: application/json" \
      -d "$(jq -n --arg p "$pw" '{userName:"pont", name:"Le Pont", password:$p, isAdmin:false}')" "${N}/api/user" \
      || { warn "Navidrome : compte du Pont non créé."; return 0; }
    log "Navidrome : compte « pont » créé (lecture seule, non administrateur)."
  elif [[ -z "$pw" ]]; then   # compte déjà là mais mot de passe perdu : le remettre
    pw=$(openssl rand -hex 16)
    netns_curl -sf -m 15 -o /dev/null -X PUT -H "$H" -H "Content-Type: application/json" \
      -d "$(jq -c --arg p "$pw" '. + {password:$p, changePassword:true}' <<<"$(netns_curl -sf -m 15 -H "$H" "${N}/api/user/${id}")")" "${N}/api/user/${id}" \
      || { warn "Navidrome : mot de passe du compte du Pont non remis."; return 0; }
  else
    return 0
  fi
  ( umask 077; printf '%s\n' "$pw" > "$f" )
  return 0
}

bindery_provision() {
  # Bindery (remplaçant de Readarr) : compte admin, accès sans 2e login derrière Authentik (mode "local-only" : Traefik
  # est un proxy de confiance), dépôt des livres dans le dossier d'import de CWA, livres FR + EN, qBittorrent et
  # Prowlarr (Bindery importe lui-même les indexeurs de Prowlarr). Chaque réglage n'est posé que s'il manque.
  local B="http://127.0.0.1:8787/api/v1" CT="Content-Type: application/json" H st out id ok=1
  local try; for try in $(seq 1 40); do curl -sf -m 5 -o /dev/null "${B}/health" && break; sleep 3; done
  st=$(curl -sf -m 10 "${B}/auth/status") || { warn "Bindery ne répond pas — configuration à faire à la main (${SCHEMA}://bindery.${SSO_DOMAIN})."; return 0; }
  if [[ $(jq -r '.setupRequired' <<<"$st") == "true" ]]; then
    curl -sf -m 30 -X POST -H "$CT" -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{username:"admin",password:$p}')" "${B}/auth/setup" >/dev/null \
      || { warn "Bindery: création du compte admin refusée."; ok=0; }
  fi
  H="X-Api-Key: ${BINDERY_API_KEY}"
  curl -sf -m 10 -o /dev/null -H "$H" "${B}/setting" \
    || { warn "Bindery: clé API refusée (base créée avant ce script ?) — configuration à faire à la main."; return 0; }
  if (( ${#ADMIN_PW_OLDS[@]} )); then   # changement de mot de passe (inutile au quotidien derrière Authentik, mais aligné)
    local old pwok=0
    for old in "$AUTHENTIK_BOOTSTRAP_PASSWORD" "${ADMIN_PW_OLDS[@]}"; do   # 1er essai : déjà fait lors d'une relance
      curl -sf -m 15 -o /dev/null -X POST -H "$H" -H "$CT" -d "$(jq -n --arg o "$old" --arg n "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{currentPassword:$o,newPassword:$n}')" \
        "${B}/auth/password" && { pwok=1; break; }
    done
    (( pwok )) && log "Bindery : nouveau mot de passe d'administration appliqué." || pw_rotate_fail "Bindery"
  fi
  bset() {  # $1=clé $2=valeur : seulement si la valeur actuelle est vide
    local cur; cur=$(curl -sf -m 10 -H "$H" "${B}/setting/$1" | jq -r '.value // empty' 2>/dev/null) || cur=""
    [[ -n "$cur" ]] && return 0
    curl -sf -m 30 -X PUT -H "$H" -H "$CT" -d "$(jq -n --arg v "$2" '{value:$v}')" "${B}/setting/$1" >/dev/null \
      || { warn "Bindery: réglage $1 refusé."; ok=0; }
  }
  [[ $(jq -r '.mode' <<<"$st") == "local-only" ]] \
    || curl -sf -m 30 -X PUT -H "$H" -H "$CT" -d '{"mode":"local-only"}' "${B}/auth/mode" >/dev/null || ok=0
  bset import.mode external
  bset import.drop_folder /cwa-book-ingest
  out=$(curl -sf -m 10 -H "$H" "${B}/metadataprofile") || out="[]"
  id=$(jq -r '.[] | select(.allowedLanguages=="eng") | .id' <<<"$out" | head -1)
  [[ -n "$id" ]] && { curl -sf -m 30 -X PUT -H "$H" -H "$CT" -d "$(jq -c --argjson i "$id" --arg l "$([[ "$L_ISO3" == eng ]] && echo eng || echo "${L_ISO3},eng")" '.[] | select(.id==$i) | .allowedLanguages=$l' <<<"$out")" \
    "${B}/metadataprofile/${id}" >/dev/null || ok=0; }
  [[ $(curl -sf -m 10 -H "$H" "${B}/rootfolder" | jq 'length' 2>/dev/null) == "0" ]] \
    && { curl -sf -m 30 -X POST -H "$H" -H "$CT" -d '{"path":"/books"}' "${B}/rootfolder" >/dev/null || ok=0; }
  if [[ $(curl -sf -m 10 -H "$H" "${B}/downloadclient" | jq 'length' 2>/dev/null) == "0" ]]; then
    curl -sf -m 30 -X POST -H "$H" -H "$CT" \
      -d '{"name":"qBittorrent","type":"qbittorrent","host":"localhost","port":8080,"category":"books","enabled":true,"priority":1}' \
      "${B}/downloadclient" >/dev/null || { warn "Bindery: ajout de qBittorrent refusé."; ok=0; }
  fi
  # Bindery exige que la catégorie qBittorrent existe déjà (les *Arr, eux, la créent à la volée). Réponse 409 = déjà là.
  netns_curl -s -m 15 -o /dev/null --data "category=books&savePath=/data/downloads" \
    "http://$(ct_ip gluetun):8080/api/v2/torrents/createCategory" || true
  # Prowlarr par "gluetun" (IP privée, via /etc/hosts du réseau partagé) et PAS localhost : Bindery refuse de
  # télécharger un .torrent depuis une adresse loopback (protection anti-SSRF), tous les envois échoueraient.
  out=$(curl -sf -m 10 -H "$H" "${B}/prowlarr") || out="[]"
  id=$(jq -r '.[0].id // empty' <<<"$out")
  if [[ -z "$id" ]]; then
    id=$(curl -sf -m 30 -X POST -H "$H" -H "$CT" -d "$(jq -n --arg k "$PROWLARR_API_KEY" \
      '{name:"Prowlarr",url:"http://gluetun:9696",apiKey:$k,enabled:true,syncOnStartup:true}')" "${B}/prowlarr" | jq -r '.id // empty') || id=""
    [[ -n "$id" ]] || { warn "Bindery: liaison Prowlarr refusée."; ok=0; }
  elif [[ $(jq -r '.[0].url' <<<"$out") == *localhost* ]]; then   # installation antérieure
    curl -sf -m 30 -X PUT -H "$H" -H "$CT" -d "$(jq -c --arg k "$PROWLARR_API_KEY" '.[0] | .url="http://gluetun:9696" | .apiKey=$k' <<<"$out")" \
      "${B}/prowlarr/${id}" >/dev/null || warn "Bindery: adresse de Prowlarr non corrigée (envois de livres refusés)."
  fi
  [[ -n "$id" ]] && { curl -sf -m 120 -X POST -H "$H" "${B}/prowlarr/${id}/sync" >/dev/null || warn "Bindery: import des indexeurs Prowlarr non confirmé."; }
  # Beaucoup de sites (Internet Archive, sites FR) rangent les livres dans "Livres" (7000) et non "Ebook" (7020) :
  # sans la catégorie parente, Bindery ne les voit pas. Il écarte lui-même BD/magazines/audio ensuite.
  local ix
  while IFS= read -r ix; do
    [[ -n "$ix" ]] || continue
    curl -sf -m 30 -X PUT -H "$H" -H "$CT" -d "$(jq -c '.includeParentCategories=true' <<<"$ix")" "${B}/indexer/$(jq -r .id <<<"$ix")" >/dev/null || true
  done < <(curl -sf -m 10 -H "$H" "${B}/indexer" | jq -c '.[]? | select(.includeParentCategories != true)')
  # Ancienne install : Readarr encore déclaré dans Prowlarr (il pointe vers le port désormais occupé par Bindery)
  id=$(curl -sf -m 60 -H "X-Api-Key: ${PROWLARR_API_KEY}" "http://127.0.0.1:9696/api/v1/applications" | jq -r '.[] | select(.implementation=="Readarr") | .id' 2>/dev/null | head -1) || id=""
  [[ -n "$id" ]] && curl -sf -m 60 -X DELETE -H "X-Api-Key: ${PROWLARR_API_KEY}" "http://127.0.0.1:9696/api/v1/applications/${id}" >/dev/null || true
  (( ok == 1 )) && log "Bindery : admin, qBittorrent, indexeurs Prowlarr, livres FR/EN, dépôt dans la bibliothèque CWA configurés." \
    || warn "Bindery : configuration incomplète (voir ci-dessus) — relancer le script est sans risque."
  bindery_auteurs
  return 0
}

bindery_auteurs() {
  # Auteurs suivis (BINDERY_AUTEURS, séparés par |), ajoutés une seule fois chacun : la liste des déjà-ajoutés évite de
  # remettre un auteur que la famille a retiré dans Bindery (préconfigurer, jamais imposer). Déjà présent dans Bindery
  # (ajouté à la main) : noté, pas touché.
  #   - contemporain : toute l'œuvre suivie et cherchée tout de suite, puis chaque nouveau livre ;
  #   - grand classique (plus de 300 œuvres chez OpenLibrary : Hugo 4 600, Verne 11 500, Zola 4 400,
  #     Camus 500, rééditions, extraits et recueils compris) : profil de métadonnées « Classiques » qui ne garde que les
  #     œuvres à beaucoup d'éditions (les connues), et pas les « nouveautés » trouvées plus tard (des rééditions).
  # Bindery charge ensuite le catalogue de chaque auteur tout seul : quelques secondes pour un contemporain, 20 à 40 min
  # pour un grand classique. Pendant ce temps OpenLibrary répond lentement : les recherches sont donc faites AVANT les
  # ajouts, et un auteur introuvable est simplement retenté au passage suivant.
  [[ -n "${BINDERY_AUTEURS//[| ]/}" ]] || return 0
  local B="http://127.0.0.1:8787/api/v1" H="X-Api-Key: ${BINDERY_API_KEY}" CT="Content-Type: application/json"
  local fait=/etc/arrmada/bindery-auteurs.faits seuil=300 min_editions=40
  local nom cle r a profils std cla rf corps n_ajout=0 n_deja=0 n_echec=0 try
  local -a noms=() trouves=()
  mkdir -p /etc/arrmada; touch "$fait"
  IFS='|' read -ra noms <<<"$BINDERY_AUTEURS"
  for nom in "${noms[@]}"; do
    nom=$(sed 's/^ *//; s/ *$//' <<<"$nom"); [[ -n "$nom" ]] || continue
    cle=${nom,,}
    grep -qxF -- "$cle" "$fait" && continue                       # déjà ajouté un jour (peut-être retiré depuis : on respecte)
    r=""
    for try in 1 2 3; do
      r=$(curl -s -m 60 -G -H "$H" --data-urlencode "term=${nom}" "${B}/search/author") || r=""
      jq -e 'type == "array"' <<<"$r" >/dev/null 2>&1 && break
      r=""; sleep 10
    done
    [[ -n "$r" ]] || { warn "Bindery : recherche de l'auteur « ${nom} » impossible (OpenLibrary lent ?) — retentée au prochain passage."; n_echec=$((n_echec+1)); continue; }
    # Le nom exact (sans tenir compte des majuscules) plutôt que le 1er résultat ; à défaut le 1er (le plus connu)
    a=$(jq -c --arg n "$nom" '($n | ascii_downcase) as $n | (map(select((.authorName // "" | ascii_downcase) == $n)) + .)[0] // empty' <<<"$r")
    [[ -n "$a" ]] || { warn "Bindery : auteur « ${nom} » introuvable chez OpenLibrary (orthographe ?)."; n_echec=$((n_echec+1)); continue; }
    if [[ $(jq -r '.libraryAuthorId // empty' <<<"$a") != "" ]]; then
      printf '%s\n' "$cle" >>"$fait"; n_deja=$((n_deja+1)); continue
    fi
    trouves+=("$(jq -c --arg nom "$nom" '{nom:$nom, id:.foreignAuthorId, name:.authorName, livres:(.statistics.bookCount // 0)}' <<<"$a")")
  done
  if (( ${#trouves[@]} )); then
    profils=$(curl -sf -m 10 -H "$H" "${B}/metadataprofile") || profils="[]"
    std=$(jq -r '(map(select(.name != "Classiques")) | .[0].id) // empty' <<<"$profils")
    cla=$(jq -r 'map(select(.name == "Classiques"))[0].id // empty' <<<"$profils")
    if [[ -z "$cla" ]] && printf '%s\n' "${trouves[@]}" | jq -e --argjson s "$seuil" 'select(.livres > $s)' >/dev/null; then
      cla=$(curl -sf -m 30 -X POST -H "$H" -H "$CT" -d "$(jq -c --argjson m "$min_editions" --arg l "$([[ "$L_ISO3" == eng ]] && echo eng || echo "${L_ISO3},eng")" \
          '(map(select(.name != "Classiques"))[0] // {allowedLanguages:$l,unknownLanguageBehavior:"pass"})
           | del(.id, .createdAt) | .name="Classiques" | .minEditionCount=$m | .skipPartBooks=true' <<<"$profils")" \
          "${B}/metadataprofile" | jq -r '.id // empty') || cla=""
      [[ -n "$cla" ]] || warn "Bindery : profil « Classiques » non créé — les grands classiques seront suivis en entier."
    fi
    rf=$(curl -sf -m 10 -H "$H" "${B}/rootfolder" | jq -r '.[0].id // empty') || rf=""
    for a in "${trouves[@]}"; do
      nom=$(jq -r .nom <<<"$a")
      if (( $(jq -r .livres <<<"$a") > seuil )) && [[ -n "$cla" ]]; then
        corps=$(jq -c --argjson p "$cla" '{monitorMode:"all", monitorNewItems:"none", metadataProfileId:$p}' <<<"{}")
      else
        corps=$(jq -c --arg p "$std" '{monitorMode:"all", monitorNewItems:"all"} + (if $p != "" then {metadataProfileId:($p|tonumber)} else {} end)' <<<"{}")
      fi
      corps=$(jq -c --argjson c "$corps" --arg rf "$rf" '{foreignAuthorId:.id, authorName:.name, monitored:true, searchOnAdd:true,
          mediaType:"ebook"} + $c + (if $rf != "" then {rootFolderId:($rf|tonumber)} else {} end)' <<<"$a")
      # Bindery interroge OpenLibrary pendant l'ajout : près d'une minute quand un classique est en cours de chargement
      if curl -sf -m 180 -o /dev/null -X POST -H "$H" -H "$CT" -d "$corps" "${B}/author"; then
        printf '%s\n' "${nom,,}" >>"$fait"; n_ajout=$((n_ajout+1))
      else
        warn "Bindery : ajout de l'auteur « ${nom} » refusé — retenté au prochain passage."; n_echec=$((n_echec+1))
      fi
    done
  fi
  (( n_ajout + n_deja )) && log "Bindery : ${n_ajout} auteur(s) suivi(s) ajouté(s)$( (( n_deja )) && echo ", ${n_deja} déjà là" ) (BINDERY_AUTEURS) ; leurs livres arrivent au fil des recherches."
  (( n_ajout + n_deja + n_echec )) || log "Bindery : auteurs suivis déjà en place."
  return 0
}

calibreweb_provision() {
  # Calibre-Web Automated crée seul sa bibliothèque au 1er démarrage (~2 min). On aligne ensuite le mot de passe admin
  # (admin123 d'usine) sur celui d'Authentik et on passe l'interface en français. Fait une seule fois : si le mot de
  # passe n'est plus admin123, rien n'est touché.
  local db="${BASE_DIR}/cwa/app.db" py="/lsiopy/bin/python3" hash
  local try; for try in $(seq 1 80); do
    [[ -f "$db" ]] && [[ -n $(sqlite3 "file:${db}?mode=ro" 'select ifnull(config_calibre_dir,"") from settings' 2>/dev/null) ]] && break
    sleep 3
  done
  [[ -f "$db" ]] || { warn "Calibre-Web Automated : base absente après 4 min — mot de passe admin resté à admin123."; return 0; }
  # Bindery dépose TOUS les formats d'un téléchargement (epub + pdf + txt...) : par défaut ("new_record") chacun,
  # converti en epub, devenait une fiche en double. "ignore" = un format déjà présent est écarté, un nouveau
  # rejoint la fiche existante. Seulement si c'est encore le réglage d'usine.
  sqlite3 "${BASE_DIR}/cwa/cwa.db" "update cwa_settings set auto_ingest_automerge='ignore' where auto_ingest_automerge='new_record';" 2>/dev/null \
    || warn "Calibre-Web Automated : dédoublonnage à l'import non réglé (Réglages CWA > fusion automatique)."
  # Copie de chaque livre importé gardée dans processed_books/imported : un double de la bibliothèque (1,4 Go pour
  # 20 livres sur le navire d'essai). Coupée une fois (réglage remis à la main dans CWA : respecté). Les originaux
  # d'avant correction EPUB (fixed_originals) restent gardés ; processed_books n'est plus dans la sauvegarde.
  if [[ ! -f /etc/arrmada/cwa-copies.fait ]] \
    && sqlite3 "${BASE_DIR}/cwa/cwa.db" "update cwa_settings set auto_backup_imports=0;" 2>/dev/null; then
    touch /etc/arrmada/cwa-copies.fait; log "Calibre-Web Automated : plus de copie en double des livres importés."
  fi
  # Titre affiché en haut et dans l'onglet : « Bibliothèque de bord » plutôt que le nom du logiciel (titre d'usine
  # seulement ; un titre choisi dans Admin > Configuration est gardé). Lu au démarrage : conteneur relancé.
  if [[ "$(sqlite3 "file:${db}?mode=ro" 'select config_calibre_web_title from settings' 2>/dev/null)" =~ ^Calibre-Web( Automated)?$ ]]; then
    arrmada_appli stop -t 30 calibreweb >/dev/null 2>&1 || true
    sqlite3 "$db" "update settings set config_calibre_web_title='Bibliothèque de bord';" || warn "Calibre-Web Automated : titre non changé."
    arrmada_appli start calibreweb >/dev/null 2>&1 || warn "Calibre-Web Automated : redémarrage impossible."
  fi
  hash=$(sqlite3 "file:${db}?mode=ro" "select password from user where name='admin'" 2>/dev/null) || hash=""
  # Mot de passe d'usine (admin123) ou ancien mot de passe d'administration (changement en cours) -> nouveau posé
  if ! user_podman exec calibreweb "$py" -c 'import sys,werkzeug.security as w; sys.exit(0 if any(w.check_password_hash(sys.argv[1],p) for p in sys.argv[2:]) else 1)' \
      "$hash" admin123 "${ADMIN_PW_OLDS[@]}" 2>/dev/null; then
    log "Calibre-Web Automated : déjà configuré."; return 0
  fi
  hash=$(user_podman exec calibreweb "$py" -c 'import sys,werkzeug.security as w; print(w.generate_password_hash(sys.argv[1]))' \
    "$AUTHENTIK_BOOTSTRAP_PASSWORD" 2>/dev/null) || hash=""
  [[ -n "$hash" ]] || { warn "Calibre-Web Automated : mot de passe admin non changé (admin123)."; return 0; }
  arrmada_appli stop -t 30 calibreweb >/dev/null 2>&1 || true
  sqlite3 "$db" "update user set password='${hash}', locale='${L_SOULIGNE}' where name='admin'; update user set locale='${L_SOULIGNE}' where name='Guest';
                 update settings set config_default_locale='${L_SOULIGNE}', config_uploading=1;" \
    || warn "Calibre-Web Automated : réglages non écrits."
  arrmada_appli start calibreweb >/dev/null 2>&1 || warn "Calibre-Web Automated : redémarrage impossible."
  log "Calibre-Web Automated : bibliothèque prête, admin = mot de passe Authentik, interface en français."
  return 0
}

kuma_provision() {
  # Uptime Kuma n'a pas d'API REST : on parle son protocole socket.io avec le client embarqué dans son
  # propre conteneur. Crée l'admin (si l'assistant n'a pas été fait) puis un moniteur HTTP par service,
  # joint par son nom de conteneur. Les moniteurs déjà présents (même nom) ne sont pas recréés.
  local mons retires
  # Moniteurs des services absents (sans téléchargements : la chaîne torrent ; sans mode sourds : Bazarr) : pas créés, et
  # supprimés s'ils restent d'une installation précédente (sinon, alertes « en panne » pour des services retirés exprès).
  retires=$(jq -nc --argjson dl "$( [[ "$DL" == true ]] && echo true || echo false )" --argjson sourds "$( [[ "$BAZARR_ACTIF" == true ]] && echo true || echo false )" \
    --argjson plex "$( [[ "$PLEX_ACTIF" == true ]] && echo true || echo false )" --argjson airsonic "$( [[ "$AIRSONIC_ACTIF" == true ]] && echo true || echo false )" \
    --argjson whisper "$( [[ "$WHISPER_ACTIF" == true ]] && echo true || echo false )" \
    '(if $dl then [] else ["Seerr","qBittorrent","Sonarr","Radarr","Lidarr","Bindery","Prowlarr"] end) + (if $sourds then [] else ["Bazarr"] end)
     + (if $plex then [] else ["Plex"] end) + (if $airsonic then [] else ["Airsonic"] end) + (if $whisper then [] else ["Whisper"] end)')
  mons=$(jq -nc --arg ph "pihole.${SSO_DOMAIN}" --argjson retires "$retires" --argjson sourds "$( [[ "$BAZARR_ACTIF" == true ]] && echo true || echo false )" '[
    ["Jellyfin","http://jellyfin:8096/health"], ["Seerr","http://seerr:5055/api/v1/status"],
    ["Navidrome","http://navidrome:4533/ping"], ["Calibre-Web","http://calibreweb:8083/login"],
    ["Invidious","http://invidious:3000/api/v1/stats"], ["MeTube","http://metube:8081/"],
    ["qBittorrent","http://gluetun:8080/"], ["Sonarr","http://sonarr:8989/ping"],
    ["Radarr","http://radarr:7878/ping"], ["Lidarr","http://lidarr:8686/ping"],
    ["Bindery","http://gluetun:8787/api/v1/health"], ["Prowlarr","http://gluetun:9696/ping"],
    ["Authentik","http://authentik-server:9000/-/health/live/"], ["Portainer","http://portainer:9000/"],
    ["Pi-hole","http://pihole:80/admin/",{Host:$ph}], ["Homer","http://homer:8080/"], ["Appareils","http://appareils-web:8080/sante"]
  ] + (if $sourds then [["Bazarr","http://bazarr:6767/"]] else [] end) + [["Plex","http://plex:32400/identity"], ["Airsonic","http://airsonic:4040/login"], ["Whisper","http://whisper:9000/health"]]
    | map(select(.[0] as $n | $retires | index($n) | not))
    | map({name:.[0], url:.[1], headers:(if .[2] then (.[2]|tojson) else null end)})')   # Pi-hole n'accepte que son nom
  local out try
  for try in 1 2 3 4 5 6; do   # au 1er démarrage Kuma migre sa base pendant ~1 min : on réessaie tant qu'il ne répond pas
  # mot de passe transmis par l'environnement : jamais sur la ligne de commande (visible dans la liste des processus)
  out=$(KUMA_APPRISE="$APPRISE_URLS" KUMA_PW="$AUTHENTIK_BOOTSTRAP_PASSWORD" KUMA_OLDS="$(printf '%s\n' "${ADMIN_PW_OLDS[@]}" | jq -Rnc '[inputs | select(length > 0)]')" user_podman exec -i -e KUMA_PW -e KUMA_MONS="$mons" -e KUMA_RETIRES="$retires" \
      -e KUMA_TZ="$(timedatectl show -p Timezone --value 2>/dev/null || echo Europe/Paris)" -e KUMA_NTFY="$( [[ -n "$NTFY_SUJET" ]] && jq -nc --arg s "$NTFY_SERVEUR" --arg t "$NTFY_SUJET" '{server:$s, topic:$t}' )" -e KUMA_APPRISE -e KUMA_NUIT="$( [[ "$REDEMARRAGE_AUTO" == true ]] && echo "$REDEMARRAGE_HEURE" )" \
      -e KUMA_OLDS uptimekuma node - <<'JS' 2>&1
const { io } = require("/app/node_modules/socket.io-client");
const s = io("http://localhost:3001", { transports: ["websocket"], reconnection: false });
const emit = (ev, ...a) => new Promise(r => s.emit(ev, ...a, r));
const pw = process.env.KUMA_PW, mons = JSON.parse(process.env.KUMA_MONS);
const done = (m, c = 0) => { console.log(m); s.close(); process.exit(c); };
setTimeout(() => done("TIMEOUT", 1), 45000);
let list = null, notifs = null, maints = null;
s.on("monitorList", l => { list = l; });
s.on("maintenanceList", l => { maints = l; });
s.on("notificationList", l => { notifs = l; });
s.on("connect", async () => {
  const need = await new Promise(r => s.emit("needSetup", r));
  if (need) { const r = await emit("setup", "admin", pw); if (!r.ok) return done("SETUP " + r.msg, 1); }
  let l = await emit("login", { username: "admin", password: pw, token: "" }), rot = "";
  for (const old of JSON.parse(process.env.KUMA_OLDS || "[]")) {   // changement de mot de passe : ancien -> nouveau
    if (l.ok) break;
    l = await emit("login", { username: "admin", password: old, token: "" });
    if (!l.ok) continue;
    const c = await emit("changePassword", { currentPassword: old, newPassword: pw });
    rot = c.ok ? " PWOK" : " PWKO " + c.msg;
  }
  if (!l.ok) return done("LOGIN " + l.msg, 2);
  for (let i = 0; i < 50 && list === null; i++) await new Promise(r => setTimeout(r, 200));
  const byName = new Map(Object.values(list || {}).map(m => [m.name, m]));
  // Alertes (ALERTES_NTFY, ALERTES_AUTRES) : une notification par canal, par défaut et appliquée à tous les moniteurs.
  // Apprise est fourni par l'image d'Uptime Kuma ; le canal retiré des réglages est retiré ici aussi.
  const CANAUX = [
    { name: "ArrMada : téléphones (ntfy)", tag: "NTFY", v: process.env.KUMA_NTFY ? JSON.parse(process.env.KUMA_NTFY) : null,
      conf: v => ({ type: "ntfy", ntfyserverurl: v.server, ntfytopic: v.topic, ntfyPriority: 4, ntfyAuthenticationMethod: "none" }),
      pareil: (c, v) => c.ntfyserverurl === v.server && c.ntfytopic === v.topic },
    { name: "ArrMada : autres canaux (Apprise)", tag: "APPRISE", v: process.env.KUMA_APPRISE || null,
      conf: v => ({ type: "apprise", appriseURL: v }), pareil: (c, v) => c.appriseURL === v } ];
  for (let i = 0; i < 25 && notifs === null; i++) await new Promise(r => setTimeout(r, 200));
  const nids = []; let nmsg = "";
  for (const C of CANAUX) {
    const mine = (notifs || []).find(n => n.name === C.name);
    if (C.v) {
      let id = mine ? mine.id : null;
      if (!mine || !C.pareil(JSON.parse(mine.config || "{}"), C.v)) {
        const r = await emit("addNotification", { name: C.name, ...C.conf(C.v), isDefault: true, applyExisting: true, active: true }, id);
        if (r.ok) { id = r.id || id; nmsg += ` ${C.tag}ON`; } else nmsg += ` ${C.tag}KO ${r.msg}`;
      }
      if (id) nids.push(id);
    } else if (mine) {
      const r = await emit("deleteNotification", mine.id); if (r.ok) nmsg += ` ${C.tag}OFF`;
    }
  }
  let added = 0, failed = [];
  for (const m of mons) {
    const cur = byName.get(m.name);
    if (cur) {   // déjà là : l'en-tête (Host de Pi-hole, qui suit le nom de la machine) et l'ancien rythme (60 s) sont remis à jour
      const vieux = cur.interval === 60 && cur.retryInterval === 60;
      if ((m.headers && cur.headers !== m.headers) || vieux) {
        const r = await emit("editMonitor", { ...cur, ...(m.headers ? { headers: m.headers } : {}), ...(vieux ? { interval: 120, retryInterval: 120 } : {}) });
        if (!r.ok) failed.push(m.name + ": " + r.msg);
      }
      continue;
    }
    const r = await emit("add", { type: "http", name: m.name, url: m.url, headers: m.headers, method: "GET", interval: 120,   // toutes les 2 min : moitié moins d'écritures sur le disque
      retryInterval: 120, resendInterval: 0, maxretries: 2, timeout: 48, maxredirects: 10,
      accepted_statuscodes: ["200-399"], notificationIDList: Object.fromEntries(nids.map(i => [i, true])), ignoreTls: false, upsideDown: false,
      expiryNotification: false, active: true, conditions: [], kafkaProducerBrokers: [],
      kafkaProducerSaslOptions: { mechanism: "None" }, rabbitmqNodes: [], accepted_statuscodes_json: undefined });
    r.ok ? added++ : failed.push(m.name + ": " + r.msg);
  }
  for (const n of JSON.parse(process.env.KUMA_RETIRES || "[]")) {   // services retirés exprès : leur moniteur aussi
    const cur = byName.get(n);
    if (cur) { const r = await emit("deleteMonitor", cur.id); if (!r.ok) failed.push(n + " (suppression): " + r.msg); }
  }
  // Plages de maintenance (pas d'alerte pendant) : la mise à jour du dimanche (stack-update.timer, 4 h + 15 min au
  // hasard + téléchargement) et le déploiement en cours (ouverte/refermée par kuma_fenetre, 1 h au plus).
  // Rattachées à tous les moniteurs à chaque lancement.
  list = null; await emit("getMonitorList");
  for (let i = 0; i < 50 && list === null; i++) await new Promise(r => setTimeout(r, 200));
  for (let i = 0; i < 25 && maints === null; i++) await new Promise(r => setTimeout(r, 200));
  const ids = Object.values(list || {}).map(m => ({ id: m.id }));
  const quand = d => d.toISOString().slice(0, 19).replace("T", " ");
  const plages = [
    { title: "ArrMada : mise à jour du dimanche", description: "Mise à jour hebdomadaire des applis (redémarrages) : pas d'alerte.",
      strategy: "recurring-weekday", weekdays: [0], daysOfMonth: [], intervalDay: 1, dateRange: [],
      timeRange: [{ hours: 3, minutes: 55 }, { hours: 5, minutes: 15 }], timezoneOption: process.env.KUMA_TZ || "UTC", active: true },
    { title: "ArrMada : déploiement en cours", description: "Ouverte par le script de déploiement pendant qu'il tourne (1 h au plus).",
      strategy: "single", weekdays: [], daysOfMonth: [], intervalDay: 1, timeRange: [{ hours: 0, minutes: 0 }, { hours: 0, minutes: 0 }],
      dateRange: [quand(new Date(Date.now() - 60e3)), quand(new Date(Date.now() + 3600e3))], timezoneOption: "UTC", active: true } ];
  // Redémarrage de nuit (REDEMARRAGE_AUTO) : de 5 min avant à 25 min après l'heure, chaque nuit ; retirée sinon
  const NUIT = "ArrMada : redémarrage de nuit", hn = /^(\d{1,2}):(\d{2})$/.exec(process.env.KUMA_NUIT || "");
  if (hn) {
    const t0 = Math.max(0, +hn[1] * 60 + +hn[2] - 5), t1 = Math.min(23 * 60 + 59, +hn[1] * 60 + +hn[2] + 25);
    plages.push({ title: NUIT, description: "Redémarrage si un correctif du système l'exige : pas d'alerte.",
      strategy: "recurring-weekday", weekdays: [0, 1, 2, 3, 4, 5, 6], daysOfMonth: [], intervalDay: 1, dateRange: [],
      timeRange: [{ hours: Math.floor(t0 / 60), minutes: t0 % 60 }, { hours: Math.floor(t1 / 60), minutes: t1 % 60 }],
      timezoneOption: process.env.KUMA_TZ || "UTC", active: true });
  } else {
    const vieille = Object.values(maints || {}).find(m => m.title === NUIT);
    if (vieille) await emit("deleteMaintenance", vieille.id);
  }
  let mko = [];
  for (const p of plages) {
    const cur = Object.values(maints || {}).find(m => m.title === p.title);
    const r = cur ? await emit("editMaintenance", { ...p, id: cur.id }) : await emit("addMaintenance", p);
    if (!r.ok) { mko.push(p.title + ": " + r.msg); continue; }
    const a = await emit("addMonitorMaintenance", r.maintenanceID || cur.id, ids);
    if (!a.ok) mko.push(p.title + ": " + a.msg);
  }
  const mmsg = mko.length ? " MAINTKO " + mko.join("; ") : "";
  done(`OK ${need ? "setup" : "login"} added=${added}${failed.length ? " failed=" + failed.join("; ") : ""}${rot}${nmsg}${mmsg}`, failed.length ? 3 : 0);
});
s.on("connect_error", e => done("CONNECT " + e.message, 1));
JS
) || true
  [[ "$out" == *TIMEOUT* || "$out" == *CONNECT* || -z "$out" ]] || break
  sleep 20
  done
  case "$out" in
    *PWOK*) log "Uptime Kuma : nouveau mot de passe d'administration appliqué." ;;&
    *PWKO*) pw_rotate_fail "Uptime Kuma" ;;&
    *MAINTKO*) warn "Uptime Kuma : plages de maintenance non posées (${out##*MAINTKO }) — alertes possibles pendant les mises à jour." ;;&
    *NTFYKO*) _m=${out##*NTFYKO }; warn "Uptime Kuma : notification ntfy refusée (${_m%% APPRISE*})." ;;&
    *APPRISEKO*) warn "Uptime Kuma : notification « autres canaux » refusée (${out##*APPRISEKO })." ;;&
    *APPRISEOFF*) log "Uptime Kuma : autres canaux d'alerte retirés (ALERTES_AUTRES vide)." ;;&
    *APPRISEON*) log "Uptime Kuma : alertes envoyées aussi sur les autres canaux (Apprise) pour tous les moniteurs." ;;&
    *NTFYOFF*) log "Uptime Kuma : alertes sur les téléphones retirées (ALERTES_NTFY vide)." ;;&
    *NTFYON*) log "Uptime Kuma : alertes envoyées sur les téléphones (ntfy ${NTFY_SERVEUR}/${NTFY_SUJET}) pour tous les moniteurs." ;;&
    OK*failed=*) warn "Uptime Kuma : moniteurs partiellement ajoutés (${out#OK })." ;;
    OK*)         log "Uptime Kuma : compte admin (mot de passe Authentik) et moniteurs en place ($(sed -E 's/ (PW|NTFY|APPRISE|MAINT).*//' <<<"${out#OK }"))." ;;
    *LOGIN*)     warn "Uptime Kuma : compte existant avec un autre mot de passe — moniteurs à ajouter à la main."
                 (( ${#ADMIN_PW_OLDS[@]} )) && PW_ROTATE_FAIL=1 ;;
    *)           warn "Uptime Kuma : configuration automatique impossible ($(tail -n1 <<<"$out" | cut -c1-160)) — assistant à faire à la main." ;;
  esac
  return 0
}

arr_connect_jellyfin() {
  # $1=port $2=apikey $3=nom $4=apiver. Prévient Jellyfin à chaque import/renommage/suppression : le film ou l'épisode
  # apparaît tout de suite au lieu d'attendre le scan périodique. Les *Arr voient /data/..., Jellyfin /media/... (mapping).
  local port="$1" key="$2" name="$3" apiver="${4:-v3}" base sch
  base="http://127.0.0.1:${port}/api/${apiver}"
  [[ -n "${JELLYFIN_API_KEY:-}" ]] || return 0
  wait_for_port "$port" "$name" || return 0
  api_has_name "${base}/notification" "$key" "Jellyfin" && return 0
  sch=$(curl -sf -m 60 -H "X-Api-Key: ${key}" "${base}/notification/schema" | jq -c '.[] | select(.implementation=="MediaBrowser")' 2>/dev/null) || sch=""
  [[ -n "$sch" ]] || { warn "${name}: connexion Jellyfin non disponible dans cette version."; return 0; }
  api_call POST "${base}/notification?forceSave=true" "$key" "$(jq -c --arg k "$JELLYFIN_API_KEY" '
      .name = "Jellyfin"
      | .fields |= map(if .name=="host" then .value="jellyfin" elif .name=="port" then .value=8096
          elif .name=="apiKey" then .value=$k elif .name=="notify" then .value=false
          elif .name=="updateLibrary" then .value=true elif .name=="mapFrom" then .value="/data/"
          elif .name=="mapTo" then .value="/media/" else . end)
      | . as $n | reduce (keys[] | select(startswith("on")) | select(test("Grab|Health|ApplicationUpdate|ManualInteraction") | not)) as $e
          (.; if ($n["supports" + ($e[0:1] | ascii_upcase) + $e[1:]] // false) then .[$e] = true else . end)' <<<"$sch")" \
    && log "${name} : Jellyfin rafraîchi automatiquement à chaque import." \
    || warn "${name}: liaison Jellyfin refusée (${API_ERR})."
  return 0
}

arr_set_french_ui() {
  # $1=port $2=apikey $3=nom $4=apiver. Interface en français, semaine du lundi, dates JJ/MM/AAAA, heure 24 h.
  # Uniquement si l'interface est encore en anglais (valeur d'usine) : un choix fait à la main est respecté.
  local port="$1" key="$2" name="$3" apiver="${4:-v3}" base ui
  base="http://127.0.0.1:${port}/api/${apiver}"
  wait_for_port "$port" "$name" || return 0
  ui=$(curl -sf -m 60 -H "X-Api-Key: ${key}" "${base}/config/ui") || return 0
  # Sonarr/Radarr/Lidarr : langue = id numérique (1 anglais, 2 français) ; Prowlarr : code texte ("en", "fr")
  case $(jq -r '.uiLanguage // 1' <<<"$ui") in 1|en) ;; *) return 0 ;; esac
  [[ "$LANGUE" == en ]] && return 0   # LANGUE=en : interface d'usine (anglais), dates comprises
  local n="$L_ARR"   # id de la langue : Sonarr numérote le portugais du Brésil autrement ; Lidarr : pas sûr, laissé en anglais
  case "$port" in 8989) n="$L_ARR_S" ;; 8686) [[ "$LANGUE" == pt-BR ]] && return 0 ;; esac
  api_call PUT "${base}/config/ui/$(jq -r '.id // 1' <<<"$ui")" "$key" "$(jq -c --arg l "$L_SOULIGNE" --argjson n "$n" '.uiLanguage=(if (.uiLanguage|type)=="string" then $l else $n end) | .firstDayOfWeek=1
      | .shortDateFormat="DD/MM/YYYY" | .longDateFormat="dddd D MMMM YYYY" | .timeFormat="HH:mm"' <<<"$ui")" \
    || warn "${name}: interface non passée en ${L_RADARR_NOM} (${API_ERR})."
  return 0
}

step "Bootstrap Portainer (fenêtre de 5 min après démarrage, donc en premier)..."
portainer_bootstrap

arr_block_av1() {
  # $1=port $2=apikey $3=nom (Sonarr/Radarr, API v3). Les petits GPU Intel (HD 6xx et antérieurs) ne décodent pas l'AV1 :
  # un fichier AV1 à transcoder retombe sur le processeur (injouable en 4K, un seul flux en 1080p). Un format
  # personnalisé "AV1" noté -10000 dans chaque profil (score minimal 0) = ces versions ne sont jamais téléchargées.
  local base="http://127.0.0.1:$1/api/v3" key="$2" name="$3" id prof newp
  wait_for_port "$1" "$name" || return 0
  if ! api_has_name "${base}/customformat" "$key" "AV1"; then
    api_call POST "${base}/customformat" "$key" '{"name":"AV1","includeCustomFormatWhenRenaming":false,"specifications":[{"name":"AV1","implementation":"ReleaseTitleSpecification","negate":false,"required":true,"fields":[{"name":"value","value":"\\b(AV1|AV01)\\b"}]}]}' \
      || { warn "${name}: format AV1 non créé (${API_ERR})."; return 0; }
  fi
  id=$(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/customformat" | jq -r '[.[] | select(.name == "AV1")][0].id // empty') || id=""
  [[ -n "$id" ]] || { warn "${name}: format AV1 introuvable après création."; return 0; }
  while IFS= read -r prof; do
    [[ -z "$prof" ]] && continue
    newp=$(jq -c --argjson id "$id" 'if any(.formatItems[]?; .format == $id)
      then .formatItems |= map(if .format == $id then .score = -10000 else . end)
      else .formatItems += [{format: $id, name: "AV1", score: -10000}] end' <<<"$prof")
    [[ "$newp" == "$(jq -c . <<<"$prof")" ]] && continue
    api_call PUT "${base}/qualityprofile/$(jq -r .id <<<"$prof")" "$key" "$newp" \
      || warn "${name}: profil $(jq -r .name <<<"$prof") non mis à jour (${API_ERR})."
  done < <(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/qualityprofile" | jq -c '.[]')
  log "${name} : versions AV1 exclues de tous les profils."
}

arr_prefer_hevc() {
  # $1=port $2=apikey $3=nom (Sonarr/Radarr, API v3). Format "HEVC" (x265 / H.265 dans le nom de la version) : +100 dans
  # le profil ${ARR_PROFILE_NAME} si PREFER_HEVC=true, 0 sinon. +100 départage deux versions de même langue et même
  # qualité, sans jamais passer devant la VF (1000) ; le seuil du profil (1000) étant déjà atteint par une VF, un film
  # existant n'est jamais retéléchargé juste pour passer en HEVC.
  local base="http://127.0.0.1:$1/api/v3" key="$2" name="$3" id prof newp sc
  [[ "$PREFER_HEVC" == true ]] && sc=100 || sc=0
  wait_for_port "$1" "$name" || return 0
  id=$(arr_cf_upsert "$base" "$key" '{"name":"HEVC","includeCustomFormatWhenRenaming":false,"specifications":[{"name":"HEVC","implementation":"ReleaseTitleSpecification","negate":false,"required":true,"fields":[{"name":"value","value":"\\b(x265|HEVC|H\\.?265)\\b"}]}]}')
  [[ -n "$id" ]] || { warn "${name}: format HEVC non créé."; return 0; }
  prof=$(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/qualityprofile" | jq -c --arg n "$ARR_PROFILE_NAME" '[.[] | select(.name == $n)][0] // empty') || prof=""
  [[ -n "$prof" ]] || return 0
  newp=$(jq -c --argjson id "$id" --argjson sc "$sc" 'if any(.formatItems[]?; .format == $id)
    then .formatItems |= map(if .format == $id then .score = $sc else . end)
    else .formatItems += [{format: $id, name: "HEVC", score: $sc}] end' <<<"$prof")
  [[ "$newp" == "$(jq -c . <<<"$prof")" ]] || api_call PUT "${base}/qualityprofile/$(jq -r .id <<<"$prof")" "$key" "$newp" \
    || { warn "${name}: préférence HEVC non appliquée (${API_ERR})."; return 0; }
  log "${name} : HEVC (x265) $( [[ $sc -gt 0 ]] && echo "préféré à qualité et langue égales" || echo "ni préféré ni écarté (PREFER_HEVC=false)" )."
}

qbit_tune_small_disk() {
  # Limites adaptées à un seul disque dur et un petit processeur : moins de connexions et de torrents actifs à la fois
  # = moins d'accès disque dispersés qui ralentissent la lecture des films. Appliqué une fois (valeurs encore d'usine),
  # un réglage changé à la main dans qBittorrent est ensuite conservé.
  local QB cur prefs; QB="http://$(ct_ip gluetun):8080/api/v2"
  prefs=$(netns_curl -sf -m 15 "${QB}/app/preferences" 2>/dev/null) || prefs=""
  # Fichiers de reprise de tous les torrents réécrits d'un coup toutes les 60 min (valeur d'usine) : toutes les 120 min
  if [[ "$(jq -r '.save_resume_data_interval // empty' <<<"$prefs" 2>/dev/null)" == 60 ]]; then
    netns_curl -sf -m 15 -o /dev/null --data-urlencode 'json={"save_resume_data_interval":120}' "${QB}/app/setPreferences" \
      && log "qBittorrent : reprise des torrents enregistrée toutes les 2 h." || warn "qBittorrent : intervalle de reprise non changé."
  fi
  cur=$(jq -r '.max_connec // empty' <<<"$prefs" 2>/dev/null) || cur=""
  [[ "$cur" == "500" ]] || return 0
  netns_curl -sf -m 15 -o /dev/null --data-urlencode \
    'json={"max_connec":200,"max_connec_per_torrent":50,"max_uploads":20,"max_active_downloads":3,"max_active_uploads":3,"max_active_torrents":5}' \
    "${QB}/app/setPreferences" && log "qBittorrent : limites adaptées aux petites configs (3 téléchargements actifs, 200 connexions)." \
    || warn "qBittorrent : limites non appliquées."
}

autobrr_config() {
  # Torrents gratuits pour le ratio (FREELEECH) : compte admin d'autobrr (mot de passe d'administration commun, remis
  # d'aplomb s'il a changé), client qBittorrent, un flux Torznab par tracker privé de Prowlarr (flux des trackers
  # retirés supprimés) et le filtre « ArrMada : freeleech » (gratuits seulement, taille et nombre par jour plafonnés,
  # catégorie freeleech). Le filtre garde son état actif/en pause : c'est partage-ratio.timer qui le pilote (place).
  [[ "$FREELEECH_ACTIF" == true ]] || return 0
  wait_for_port 7474 "autobrr" || return 0
  local A="http://127.0.0.1:7474/api" J ids cl filtre fid corps idx prowl
  J=$(mktemp)
  ab() { curl -sf -m 30 -b "$J" -c "$J" -H 'Content-Type: application/json' "$@"; }
  local moi; moi=$(jq -nc --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{username: "admin", password: $p}')
  if [[ "$(curl -s -o /dev/null -w '%{http_code}' -m 15 "${A}/auth/onboard")" == 204 ]]; then
    ab -o /dev/null -X POST -d "$moi" "${A}/auth/onboard" || { warn "autobrr : compte admin non créé."; rm -f "$J"; return 0; }
  fi
  if ! ab -o /dev/null -X POST -d "$moi" "${A}/auth/login"; then
    printf '%s\n' "$AUTHENTIK_BOOTSTRAP_PASSWORD" | user_podman exec -i autobrr autobrrctl --config /config change-password admin >/dev/null 2>&1 || true
    ab -o /dev/null -X POST -d "$moi" "${A}/auth/login" || { warn "autobrr : connexion refusée, configuration sautée."; rm -f "$J"; return 0; }
  fi
  # Client qBittorrent (réseau du VPN, joint par le nom gluetun)
  cl=$(ab "${A}/downloaders" | jq -r '[.[]? | select(.type == "QBITTORRENT")][0].id // empty') || cl=""
  [[ -n "$cl" ]] || cl=$(ab -X POST -d '{"name":"qBittorrent","type":"QBITTORRENT","enabled":true,"host":"http://gluetun:8080","port":0,"tls":false,"tls_skip_verify":false,"username":"","password":"","settings":{"basic":{"auth":false},"rules":{"enabled":false}}}' \
    "${A}/downloaders" | jq -r '.id // empty') || cl=""
  [[ -n "$cl" ]] || { warn "autobrr : client qBittorrent non déclaré."; rm -f "$J"; return 0; }
  # Flux : un par tracker privé de Prowlarr
  prowl=$(curl -sf -m 30 -H "X-Api-Key: ${PROWLARR_API_KEY}" "http://127.0.0.1:9696/api/v1/indexer" \
    | jq -c '[.[]? | select(.enable and .protocol == "torrent" and .privacy != "public") | {id, name}]') || prowl=""
  [[ -n "$prowl" ]] || { warn "autobrr : Prowlarr injoignable, flux non mis à jour."; rm -f "$J"; return 0; }
  local flux; flux=$(ab "${A}/feeds") || flux="[]"
  local pid pnom url iid cats='[]' fl
  # Contenu pour adultes écarté partout : flux limités aux catégories Torznab hors adulte (6000) et hors « autre » (8000)
  [[ "$CONTENU_ADULTE" == partout ]] && cats='[1000,2000,3000,4000,5000,7000]'
  while IFS=$'\t' read -r pid pnom; do
    [[ -n "$pid" ]] || continue
    url="http://gluetun:9696/${pid}/api"
    fl=$(jq -c --arg u "$url" '[.[]? | select(.url == $u)][0] // empty' <<<"$flux")
    if [[ -n "$fl" ]]; then   # flux existant : catégories remises d'aplomb si le réglage a changé
      jq -e --argjson c "$cats" '(.categories // []) == $c' <<<"$fl" >/dev/null && continue
      ab -o /dev/null -X PUT -d "$(jq -c --argjson c "$cats" '.categories = $c' <<<"$fl")" "${A}/feeds/$(jq -r .id <<<"$fl")" \
        && log "autobrr : flux de « ${pnom} » : contenu pour adultes $([[ "$cats" == '[]' ]] && echo admis || echo écarté)." \
        || warn "autobrr : catégories du flux de « ${pnom} » non mises à jour."
      continue
    fi
    iid=$(ab -X POST -d "$(jq -nc --arg n "$pnom" '{name: $n, identifier: "torznab", identifier_external: $n, implementation: "torznab", enabled: true, base_url: "", settings: {}}')" \
      "${A}/indexer" | jq -r '.id // empty') || iid=""
    [[ -n "$iid" ]] && ab -o /dev/null -X POST -d "$(jq -nc --arg n "$pnom" --arg u "$url" --arg k "$PROWLARR_API_KEY" --argjson i "$iid" --argjson c "$cats" \
      '{name: $n, type: "TORZNAB", enabled: true, url: $u, api_key: $k, indexer_id: $i, interval: 15, timeout: 60, max_age: 86400, categories: $c,
        settings: {download_type: "TORRENT", cache_ttl_days: 31, max_pages: 1, process_order: "NEWEST_FIRST"}}')" "${A}/feeds" \
      && log "autobrr : flux de « ${pnom} » ajouté." || warn "autobrr : flux de « ${pnom} » non ajouté."
  done < <(jq -r '.[] | "\(.id)\t\(.name)"' <<<"$prowl")
  # Flux des trackers qui ne sont plus dans Prowlarr : retirés (avec leur indexeur autobrr)
  while IFS=$'\t' read -r url iid; do
    [[ -n "$iid" ]] || continue
    jq -e --arg u "$url" 'any(.[]; "http://gluetun:9696/\(.id)/api" == $u)' <<<"$prowl" >/dev/null && continue
    ab -o /dev/null -X DELETE "${A}/indexer/${iid}" && log "autobrr : flux retiré (${url##*/9696/}, tracker absent de Prowlarr)." || true
  done < <(jq -r '.[]? | select(.url | startswith("http://gluetun:9696/")) | "\(.url)\t\(.indexer.id // .indexer_id)"' <<<"$flux")
  # Filtre : gratuits seulement, plafonds, vers qBittorrent (catégorie freeleech)
  idx=$(ab "${A}/indexer" | jq -c '[.[]? | select(.implementation == "torznab") | {id, name, identifier}]') || idx="[]"
  filtre=$(ab "${A}/filters" | jq -c '[.[]? | select(.name == "ArrMada : freeleech")][0] // empty') || filtre=""
  if [[ -z "$filtre" ]]; then
    fid=$(ab -X POST -d '{"name":"ArrMada : freeleech","enabled":true,"resolutions":[],"codecs":[],"sources":[],"containers":[],"match_hdr":[],"except_hdr":[],"match_other":[],"except_other":[],"match_release_types":[],"formats":[],"quality":[],"media":[],"origins":[],"except_origins":[],"bonus":[],"announce_types":[],"external":[]}' \
      "${A}/filters" | jq -r '.id // empty') || fid=""
  else fid=$(jq -r .id <<<"$filtre"); fi
  [[ -n "$fid" ]] || { warn "autobrr : filtre non créé."; rm -f "$J"; return 0; }
  corps=$(ab "${A}/filters/${fid}" | jq -c --argjson idx "$idx" --argjson cl "$cl" --arg max "${FREELEECH_TAILLE_MAX} GB" --argjson n "$FREELEECH_PAR_JOUR" --arg sauf "$([[ "$CONTENU_ADULTE" == partout ]] && echo '*XXX*')" '
    del(.release_profile_duplicate) | .resolutions //= [] | .codecs //= [] | .sources //= [] | .containers //= [] | .match_hdr //= []
    | .except_hdr //= [] | .match_other //= [] | .except_other //= [] | .match_release_types //= [] | .formats //= [] | .quality //= []
    | .media //= [] | .origins //= [] | .except_origins //= [] | .bonus //= [] | .external //= []
    | .freeleech = true | .except_releases = $sauf | .max_size = $max | .max_downloads = $n | .max_downloads_unit = "DAY" | .indexers = $idx
    | .actions = [((.actions // [])[0] // {}) + {name: "qBittorrent", type: "QBITTORRENT", enabled: true, client_id: $cl, category: "freeleech",
                   save_path: "/data/downloads/freeleech", tags: "autobrr", paused: false, ignore_rules: false}]') || corps=""   # même action (son id) : pas une de plus à chaque passage
  [[ -n "$corps" ]] && ab -o /dev/null -X PUT -d "$corps" "${A}/filters/${fid}" \
    && log "autobrr : filtre freeleech à jour ($(jq length <<<"$idx") tracker(s) privé(s), ${FREELEECH_PAR_JOUR}/jour au plus, ${FREELEECH_TAILLE_MAX} Go au plus chacun)." \
    || warn "autobrr : filtre freeleech non mis à jour."
  # Doublons laissés par les versions d'avant (une action ajoutée à chaque passage : un torrent envoyé N fois) : retirés
  local aid n=0
  for aid in $(ab "${A}/filters/${fid}" | jq -r '.actions[1:][]?.id // empty'); do ab -o /dev/null -X DELETE "${A}/actions/${aid}" && n=$((n + 1)); done
  (( n == 0 )) || log "autobrr : ${n} action(s) en double retirée(s) du filtre freeleech."
  rm -f "$J"
  return 0
}

arr_cf_upsert() {
  # $1=url de base de l'API v3 $2=clé $3=format personnalisé complet (JSON, avec .name). Crée ou met à jour (par nom),
  # puis écrit son id sur stdout. Relancer le script remet donc la définition à jour (ex. regex corrigée).
  local base="$1" key="$2" body="$3" name id
  name=$(jq -r .name <<<"$body")
  id=$(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/customformat" | jq -r --arg n "$name" '[.[] | select(.name == $n)][0].id // empty') || id=""
  if [[ -z "$id" ]]; then
    id=$(curl -sf -m 30 -X POST -H "X-Api-Key: ${key}" -H "Content-Type: application/json" -d "$body" "${base}/customformat" \
      | jq -r '.id // empty') || id=""
  else
    api_call PUT "${base}/customformat/${id}" "$key" "$(jq -c --argjson id "$id" '.id = $id' <<<"$body")" || true
  fi
  [[ -n "$id" ]] && echo "$id"
  return 0
}

arr_quality_vf_profile() {
  # $1=port $2=clé $3=nom (Sonarr/Radarr, API v3). Crée/met à jour le profil ${ARR_PROFILE_NAME} :
  #  - qualités : 720p seulement, ou 720p + 1080p (ARR_ALLOW_1080P) ; jamais Remux/BR-DISK/Raw-HD (30-60 Go), ni 4K,
  #    ni CAM/TS (qualités à part, non cochées). Mise à niveau jusqu'à la meilleure qualité autorisée.
  #  - ARR_SD : qualité DVD (DVD, WEB 480p, Bluray 480p/576p ; pas DVD-R ni SDTV) classée AU-DESSUS du 720p, qui
  #    reste accepté à défaut ; limite (cutoff) = la première qualité DVD : un 720p est remplacé une fois par une
  #    version DVD, puis plus de mise à niveau de qualité (les formats VF, eux, continuent de s'améliorer).
  #  - ARR_LEGER (petit disque) : 720p, la qualité DVD acceptée SOUS lui, à défaut ; la taille, elle, est plafonnée
  #    (arr_tailles) : ce sont des 720p HDLight ou x265, la HD dans la place d'un DVD.
  #  - ARR_SECOURS (QUALITE_SECOURS_1080P) : 1080p accepté mais classé TOUT EN BAS, sous la qualité choisie : pris
  #    seulement quand rien d'autre n'existe, et remplacé une fois si la qualité choisie sort (limite inchangée).
  #  - ordre des qualités : toujours celui du modèle de l'appli (un retour du mode DVD au 720p remet tout en place).
  #  - langue (VF_ONLY) : format "VF" obligatoire (score mini), "VOSTFR" exclu, VFF/TRUEFRENCH préférées à la VFQ.
  # Les autres formats (AV1, voir arr_block_av1) gardent leur score.
  local port="$1" key="$2" name="$3" base="http://127.0.0.1:$1/api/v3"
  local vf vost vfq duo prof pid newp modele
  wait_for_port "$port" "$name" || return 0
  # Regex insensibles à la casse (Sonarr/Radarr). "VF" seul compte (VF, VFF, VFQ, VFI, VF2), comme MULTi (multi-pistes
  # avec VF sur les trackers FR) ; SUBFRENCH/VOSTFR ne contiennent pas "FRENCH" en mot entier.
  if [[ "$LANGUE" == fr || "$LANGUE" == en ]]; then
    vf=$(arr_cf_upsert "$base" "$key" '{"name":"VF","includeCustomFormatWhenRenaming":false,"specifications":[
        {"name":"Langue française","implementation":"LanguageSpecification","negate":false,"required":false,"fields":[{"name":"value","value":2},{"name":"exceptLanguage","value":false}]},
        {"name":"Titre VF","implementation":"ReleaseTitleSpecification","negate":false,"required":false,"fields":[{"name":"value","value":"\\b(TRUE)?FRENCH\\b|\\bVF[FQI2]?\\b|\\bVOF\\b|\\bMULTI(VF2?)?\\b"}]}]}')
    vost=$(arr_cf_upsert "$base" "$key" '{"name":"VOSTFR","includeCustomFormatWhenRenaming":false,"specifications":[
        {"name":"Sous-titrée seulement","implementation":"ReleaseTitleSpecification","negate":false,"required":true,"fields":[{"name":"value","value":"\\b(VOSTFR|VOST|SUBFRENCH|STFR)\\b"}]}]}')
    vfq=$(arr_cf_upsert "$base" "$key" '{"name":"VFQ seule","includeCustomFormatWhenRenaming":false,"specifications":[
        {"name":"VFQ","implementation":"ReleaseTitleSpecification","negate":false,"required":true,"fields":[{"name":"value","value":"\\bVFQ\\b"}]},
        {"name":"sans VFF","implementation":"ReleaseTitleSpecification","negate":true,"required":true,"fields":[{"name":"value","value":"\\b(VFF|VF2|TRUEFRENCH|VFI)\\b"}]}]}')
  else
    # Autres langues (de, es, it, pt-BR) : « version <langue> » (doublée) et « VOST <langue> » (VO sous-titrée seulement),
    # mêmes scores que VF/VOSTFR. Repérées par le titre seul (essayé dans Radarr : une condition de langue s'ajoute à
    # celle du titre au lieu de la compléter). Pas de MULTi : sur les sites publics, c'est presque toujours français +
    # anglais. Pas d'équivalent de la « VFQ seule ».
    vf=$(arr_cf_upsert "$base" "$key" "$(jq -nc --arg n "Version ${L_ABR}" --arg t "$L_VL" --arg s "$L_VOST" \
      '{name:$n, includeCustomFormatWhenRenaming:false, specifications:[
        {name:"Titre", implementation:"ReleaseTitleSpecification", negate:false, required:true, fields:[{name:"value", value:$t}]},
        {name:"pas sous-titrée seulement", implementation:"ReleaseTitleSpecification", negate:true, required:true, fields:[{name:"value", value:$s}]}]}')")
    vost=$(arr_cf_upsert "$base" "$key" "$(jq -nc --arg n "VOST ${L_ABR}" --arg s "$L_VOST" \
      '{name:$n, includeCustomFormatWhenRenaming:false, specifications:[
        {name:"Sous-titrée seulement", implementation:"ReleaseTitleSpecification", negate:false, required:true, fields:[{name:"value", value:$s}]}]}')")
    vfq=-1
  fi
  # Deux bandes son (DEUX_LANGUES ; en auto, arrmada-equipage pose et retire ces points, gardés ici tels quels) : +150, de quoi départager deux versions de même qualité et de même langue (HEVC : +100),
  # jamais passer devant la langue (1000) ; la limite du profil (1000) étant déjà atteinte par une VF, rien n'est repris.
  # MULTi seulement en français : ailleurs, c'est presque toujours français + anglais.
  local re_duo='\bDUAL([ ._-]?AUDIO)?\b'
  case "$LANGUE" in
    de) re_duo+='|\bGERMAN[ ._-]+(DL|ML)\b' ;;
    es) re_duo+='|\bESP?[ ._+-]+(EN|ENG|ING)\b' ;;
    it) re_duo+='|\bITA[ ._+-]+ENG\b|\bENG[ ._+-]+ITA\b' ;;
    fr) re_duo+='|\bMULTI(VF[FQI2]?)?\b|\bVF[FQI2]?[ ._+-]+VO\b' ;;
  esac
  duo=$(arr_cf_upsert "$base" "$key" "$(jq -nc --arg t "$re_duo" '{name:"Deux bandes son", includeCustomFormatWhenRenaming:false, specifications:[
    {name:"Titre", implementation:"ReleaseTitleSpecification", negate:false, required:true, fields:[{name:"value", value:$t}]}]}')")
  [[ -n "$vf" && -n "$vost" && -n "$vfq" ]] || { warn "${name}: formats VF/VOSTFR non créés — profil ${ARR_PROFILE_NAME} non configuré."; return 0; }

  # Profil existant (relance) ou modèle vierge de l'appli : la liste des qualités et des formats vient de l'appli
  # elle-même (aucun id de qualité en dur) ; un profil doit contenir TOUS les formats, d'où ce point de départ.
  prof=$(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/qualityprofile" | jq -c --arg n "$ARR_PROFILE_NAME" '[.[] | select(.name == $n)][0] // empty') || prof=""
  modele=$(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/qualityprofile/schema") \
    || { warn "${name}: modèle de profil illisible — profil ${ARR_PROFILE_NAME} non configuré."; return 0; }
  [[ -n "$prof" ]] || prof="$modele"
  newp=$(jq -c --arg n "$ARR_PROFILE_NAME" --argjson hd "$ARR_ALLOW_1080P" --argjson sd "$ARR_SD" --argjson leger "${ARR_LEGER:-false}" --argjson secours "$ARR_SECOURS" --argjson modele "$modele" --argjson vfonly "$( [[ "$VF_ONLY" == true ]] && echo true || echo false )" \
      --argjson vf "$vf" --argjson vost "$vost" --argjson vfq "$vfq" --argjson duo "${duo:--2}" --arg deux "$DEUX_LANGUES" --argjson vo "${PROFIL_VO:-false}" --argjson en "$( [[ "$LANGUE" == en ]] && echo true || echo false )" '
    def cle: if .quality then "q\(.quality.id)" else "g\(.name)" end;
    def dvd(q): ($sd or $leger) and ((q.name // "") | test("^(DVD|WEBDL-480p|WEBRip-480p|Bluray-480p|Bluray-576p)$"));
    def ok(q): (dvd(q) or q.resolution == 720 or (($hd or $secours) and q.resolution == 1080)) and ((q.name // "") | test("remux|raw|br-disk"; "i") | not);
    def est_dvd: if .quality then dvd(.quality) else any(.items[]; dvd(.quality)) end;
    def est_720: (if .quality then .quality.resolution else .items[0].quality.resolution end) == 720;
    def est_1080: (if .quality then .quality.resolution else .items[0].quality.resolution end) == 1080;
    def score(f): if $en then 0 elif f == $vf then 1000 elif f == $vfq then -300 elif f == $vost then (if $vo then 300 elif $vfonly then -10000 else 0 end) else null end;
    ([(.formatItems // [])[] | select(.format == $duo) | .score][0] // 0) as $duo_avant |
    ($modele.items | to_entries | map({key: (.value | cle), value: .key}) | from_entries) as $rang |
    .name = $n | .upgradeAllowed = true
    | .items |= (sort_by($rang[cle] // 9999)
                 | if $sd then [.[] | select((est_dvd or est_720) | not)] + [.[] | select(est_720)] + [.[] | select(est_dvd)]
                   elif $leger then [.[] | select(est_dvd)] + [.[] | select(est_dvd | not)] else . end   # DVD sous le 720p
                 | if $secours then [.[] | select(est_1080)] + [.[] | select(est_1080 | not)] else . end
                 | map(if .quality then .allowed = ok(.quality)
                       else (.items |= map(.allowed = ok(.quality))) | .allowed = any(.items[]; .allowed) end))
    | .cutoff = (if $sd then [.items[] | select(.allowed and est_dvd) | (.quality.id // .id)] | first
                 else [.items[] | select(.allowed) | (.quality.id // .id)] | last end)
    | .formatItems = ([(.formatItems // [])[] | select(.format as $f | [$vf, $vost, $vfq, $duo] | index($f) | not)]
                      + ([{format: $vf, name: "VF", score: score($vf)}, {format: $vost, name: "VOSTFR", score: score($vost)},
                         {format: $vfq, name: "VFQ seule", score: score($vfq)},
                         {format: $duo, name: "Deux bandes son", score: (if $en or $deux == "false" then 0 elif $deux == "true" then 150 else $duo_avant end)}] | map(select(.format > 0))))
    | .minFormatScore = (if $vfonly and ($vo | not) then 500 else 0 end)
    | .cutoffFormatScore = (if $en then 0 else 1000 end)   # LANGUE=en : formats VF neutres, pas de mise à niveau pour la langue
    | if has("language") then .language = {id: -1, name: "Any"} else . end   # Radarr : langue jugée par le format VF
    ' <<<"$prof") \
    || { warn "${name}: construction du profil impossible (réponse inattendue)."; return 0; }
  pid=$(jq -r '.id // empty' <<<"$prof")
  if [[ -n "$pid" ]]; then
    [[ "$newp" == "$(jq -c . <<<"$prof")" ]] || api_call PUT "${base}/qualityprofile/${pid}" "$key" "$(jq -c --argjson id "$pid" '.id = $id' <<<"$newp")" \
      || { warn "${name}: profil ${ARR_PROFILE_NAME} non mis à jour (${API_ERR})."; return 0; }
  else
    api_call POST "${base}/qualityprofile" "$key" "$(jq -c 'del(.id)' <<<"$newp")" \
      || { warn "${name}: profil ${ARR_PROFILE_NAME} non créé (${API_ERR})."; return 0; }
  fi
  local _vf=VF _vost=VOSTFR; [[ "$LANGUE" =~ ^(fr|en)$ ]] || { _vf="Version ${L_ABR}"; _vost="VOST ${L_ABR}"; }
  log "${name} : profil « ${ARR_PROFILE_NAME} » = ${ARR_QUALITE_TXT}$( if [[ "${PROFIL_VO:-false}" == true ]]; then echo ", VO acceptée (${_vost} préférée), ${_vf} toujours au-dessus"; elif [[ "$VF_ONLY" == true ]]; then echo ", ${_vf} obligatoire (${_vost} refusé)"; fi )."
  return 0
}

arr_tailles() {
  # $1=port $2=clé $3=nom : tailles maximales des qualités (TAILLES_NIVEAU, voir TAILLE_FICHIERS). Les tailles d'origine
  # sont gardées dans reglages/ à la première limite, et remises quand la limite n'a plus lieu d'être (grand disque, « non »).
  local base="http://127.0.0.1:$1/api/v3" key="$2" name="$3" orig="${BASE_DIR}/reglages/tailles-origine-${3,,}.json" defs body
  wait_for_port "$1" "$name" || return 0
  defs=$(curl -sf -m 15 -H "X-Api-Key: ${key}" "${base}/qualitydefinition" | jq -c .) || { warn "${name} : tailles des qualités illisibles."; return 0; }
  if [[ -z "$TAILLES_NIVEAU" ]]; then
    [[ -s "$orig" ]] || return 0
    body=$(jq -c --slurpfile o "$orig" '($o[0] | map({key: (.id | tostring), value: .}) | from_entries) as $m
      | map(($m[.id | tostring] // {}) as $x | if $x.id then .minSize = $x.minSize | .maxSize = $x.maxSize | .preferredSize = $x.preferredSize else . end)' <<<"$defs") || return 0
  else
    [[ -s "$orig" ]] || jq -c 'map({id, minSize, maxSize, preferredSize})' <<<"$defs" > "$orig"
    body=$(jq -c --argjson t "$TAILLES_VALEURS" '
      map((.quality.resolution // 0) as $r | (.quality.name // "") as $n
        | (if ($n | test("remux|raw|br-disk"; "i")) then null elif $r == 1080 then $t.hd elif $r == 720 then $t.m
           elif ($r == 480 or $r == 576 or $n == "DVD") then $t.sd else null end) as $v
        | if $v == null then . else (.minSize // 0) as $min | .maxSize = ([$v[0], $min + 1] | max)
            | .preferredSize = ([([$v[1], $min] | max), .maxSize - 0.5] | min) end)' <<<"$defs") || return 0
  fi
  if [[ "$body" != "$defs" ]]; then
    api_call PUT "${base}/qualitydefinition/update" "$key" "$body" || { warn "${name} : tailles des qualités non réglées (${API_ERR})."; return 0; }
  fi
  if [[ -n "$TAILLES_NIVEAU" ]]; then log "${name} : fichiers plafonnés (politique ${TAILLES_NIVEAU} : 720p à $(jq -r .m[0] <<<"$TAILLES_VALEURS") Mo par minute au plus)."
  else rm -f "$orig"; log "${name} : tailles d'origine des qualités remises."; fi
  return 0
}

arr_profile_id() {
  # $1=port $2=clé : id du profil ${ARR_PROFILE_NAME} (repli : le premier profil, comme avant)
  local id
  id=$(curl -sf -m 15 -H "X-Api-Key: $2" "http://127.0.0.1:$1/api/v3/qualityprofile" 2>/dev/null \
    | jq -r --arg n "$ARR_PROFILE_NAME" '[.[] | select(.name == $n)][0].id // empty' 2>/dev/null) || id=""
  if [[ -n "$id" ]]; then echo "$id"; else get_first_id "$1" "$2" qualityprofile v3; fi
}

if [[ "$DL" == true ]]; then   # sans téléchargements : ni *Arr, ni Prowlarr, ni qBittorrent
  step "Provisioning des applications Arr (peut échouer si les images ne sont pas encore prêtes — relance possible sans risque)..."
  arr_disable_analytics_and_rootfolder 8989 "$SONARR_API_KEY" "/data/series"  "Sonarr"
  arr_disable_analytics_and_rootfolder 7878 "$RADARR_API_KEY" "/data/films"   "Radarr"
  arr_disable_analytics_and_rootfolder 8686 "$LIDARR_API_KEY" "/data/musique" "Lidarr" "v1"

  # Demandes de la famille d'abord : un film ou une série demandé (Seerr, ou ajouté à la main dans Radarr/Sonarr) passe
  # en tête de la file d'attente de qBittorrent et démarre aussitôt ; les téléchargements automatiques (blockbusters,
  # découvertes musicales, livres de Bindery) restent derrière, en fin de file. Les blockbusters ont leur propre client
  # (tag « blockbuster-auto », catégorie radarr-auto) : Radarr l'utilise pour les films portant ce tag.
  QB_PREMIER=true arr_add_download_client_qbit 8989 "$SONARR_API_KEY" "Sonarr" "tv"
  QB_PREMIER=true arr_add_download_client_qbit 7878 "$RADARR_API_KEY" "Radarr" "movies"
  if wait_for_port 7878 "Radarr" && _tag_bb=$(radarr_tag_id "$BLOCKBUSTERS_TAG") && [[ -n "$_tag_bb" ]]; then
    QB_NOM="qBittorrent (automatique)" QB_TAGS="[${_tag_bb}]" QB_CATEGORIE="radarr-auto" \
      arr_add_download_client_qbit 7878 "$RADARR_API_KEY" "Radarr" "movies"
  else
    warn "Radarr : tag « ${BLOCKBUSTERS_TAG} » introuvable — les blockbusters ne sont pas encore relégués en fin de file d'attente."
  fi
  # Séries à succès (SERIES_POPULAIRES) : même client « automatique » en fin de file, pour les séries tagguées « serie-auto »
  if [[ "$SERIES_POPULAIRES" == true ]] && wait_for_port 8989 "Sonarr" && _tag_sp=$(arr_tag_id 8989 "$SONARR_API_KEY" "$SERIES_TAG") && [[ -n "$_tag_sp" ]]; then
    QB_NOM="qBittorrent (automatique)" QB_TAGS="[${_tag_sp}]" QB_CATEGORIE="tv-sonarr-auto" \
      arr_add_download_client_qbit 8989 "$SONARR_API_KEY" "Sonarr" "tv"
  fi
  arr_add_download_client_qbit 8686 "$LIDARR_API_KEY" "Lidarr" "music" "v1"
  arr_set_french_ui 8989 "$SONARR_API_KEY" "Sonarr"
  arr_set_french_ui 7878 "$RADARR_API_KEY" "Radarr"
  arr_set_french_ui 8686 "$LIDARR_API_KEY" "Lidarr" "v1"
  arr_absents_non_surveilles 8989 "$SONARR_API_KEY" "Sonarr" autoUnmonitorPreviouslyDownloadedEpisodes
  arr_absents_non_surveilles 7878 "$RADARR_API_KEY" "Radarr" autoUnmonitorPreviouslyDownloadedMovies
  arr_quality_vf_profile 8989 "$SONARR_API_KEY" "Sonarr"   # avant arr_block_av1 : le format AV1 s'applique aussi à ce profil
  # Profil « VO sous-titrée » (SERIES_VO_SECOURS) : même qualité, VO acceptée (VOSTFR préférée), VF toujours au-dessus
  [[ "$SERIES_VO_SECOURS" == true ]] && PROFIL_VO=true ARR_PROFILE_NAME="$ARR_PROFILE_VO" arr_quality_vf_profile 8989 "$SONARR_API_KEY" "Sonarr"
  arr_quality_vf_profile 7878 "$RADARR_API_KEY" "Radarr"
  # Profil « Économe » (QUOTA_ECONOME) : qualité DVD, 720p à défaut, jamais de 1080p. quotas.py y passe ce qui n'est pas
  # encore téléchargé quand une sorte approche de son quota. Inutile si la qualité choisie est déjà la qualité DVD.
  arr_tailles 8989 "$SONARR_API_KEY" "Sonarr"; arr_tailles 7878 "$RADARR_API_KEY" "Radarr"
  _eco=false; [[ "$QUOTAS_ACTIFS" == true && "$QUOTA_ECONOME" == true && "$ARR_SD" != true ]] && _eco=true
  if [[ "$_eco" == true ]]; then
    for _a in 8989:Sonarr 7878:Radarr; do
      _k=SONARR_API_KEY; [[ "${_a#*:}" == Radarr ]] && _k=RADARR_API_KEY
      ARR_PROFILE_NAME="$ARR_PROFILE_ECONOME" ARR_SD=true ARR_LEGER=false ARR_ALLOW_1080P=false ARR_SECOURS=false PROFIL_VO=false \
        ARR_QUALITE_TXT="qualité DVD (480p-576p), 720p à défaut, pour le partage de la place" arr_quality_vf_profile "${_a%%:*}" "${!_k}" "${_a#*:}"
    done
  fi
  arr_block_av1 8989 "$SONARR_API_KEY" "Sonarr"
  arr_block_av1 7878 "$RADARR_API_KEY" "Radarr"
  arr_prefer_hevc 8989 "$SONARR_API_KEY" "Sonarr"
  [[ "$SERIES_VO_SECOURS" == true ]] && ARR_PROFILE_NAME="$ARR_PROFILE_VO" arr_prefer_hevc 8989 "$SONARR_API_KEY" "Sonarr"
  arr_prefer_hevc 7878 "$RADARR_API_KEY" "Radarr"
  [[ "$_eco" == true ]] && { ARR_PROFILE_NAME="$ARR_PROFILE_ECONOME" arr_prefer_hevc 8989 "$SONARR_API_KEY" "Sonarr"; ARR_PROFILE_NAME="$ARR_PROFILE_ECONOME" arr_prefer_hevc 7878 "$RADARR_API_KEY" "Radarr"; }

  # Tout ce qui suit (Prowlarr, puis Bindery plus bas) partage le réseau de Gluetun — un seul
  # check, pas un timeout de 90s par appel.
  if check_gluetun_once; then
    arr_disable_analytics_and_rootfolder 9696 "$PROWLARR_API_KEY" "" "Prowlarr" "v1"
    arr_set_french_ui 9696 "$PROWLARR_API_KEY" "Prowlarr" "v1"
    qbit_tune_small_disk
    prowlarr_link_app "Sonarr" "http://sonarr:8989" "$SONARR_API_KEY"
    prowlarr_link_app "Radarr" "http://radarr:7878" "$RADARR_API_KEY"
    prowlarr_link_app "Lidarr" "http://lidarr:8686" "$LIDARR_API_KEY"

    step "Activation des indexeurs publics dans Prowlarr..."
    prowlarr_add_public_indexers
    partage_croise_config   # trackers privés tout juste ajoutés -> cross-seed
    autobrr_config
  else
    warn "Prowlarr : provisioning sauté (Gluetun indisponible, voir message ci-dessus)."
  fi
else
  step "Applications de téléchargement : absentes (TELECHARGEMENTS=false)."
fi

radarr_tag_classics() {
  # Crée (si besoin) le tag Radarr "classique" et l'applique aux films dont
  # le titre matche un des mots-clés. Un film tagué "classique" est protégé
  # à vie du ménage (espace disque ET purge des nanars), quels que soient sa
  # note ou son nombre de vues.
  # NB Marvel : pas de mot-clé fiable ("Marvel" n'apparaît dans quasi aucun
  # titre de film du MCU) — à tagger en une fois via l'UI Radarr (sélection
  # multiple > Edit > Tags > "classique"), 2 minutes pour toute la saga.
  wait_for_port 7878 "Radarr" || return 0
  local keywords=("Matrix" "Jurassic Park" "Terminator")

  local tag_id
  tag_id=$(curl -sf -m 60 -H "X-Api-Key: ${RADARR_API_KEY}" "http://127.0.0.1:7878/api/v3/tag" 2>/dev/null \
    | jq -r '.[] | select(.label=="classique") | .id' 2>/dev/null) || tag_id=""
  if [[ -z "$tag_id" ]]; then
    tag_id=$(curl -sf -m 60 -X POST -H "X-Api-Key: ${RADARR_API_KEY}" -H "Content-Type: application/json" \
      -d '{"label":"classique"}' "http://127.0.0.1:7878/api/v3/tag" 2>/dev/null | jq -r '.id' 2>/dev/null) || tag_id=""
  fi
  [[ -z "$tag_id" || "$tag_id" == "null" ]] && { warn "Radarr: impossible de créer le tag 'classique' — à faire à la main."; return 0; }

  local movies; movies=$(curl -sf -m 60 -H "X-Api-Key: ${RADARR_API_KEY}" "http://127.0.0.1:7878/api/v3/movie") || return 0
  local kw
  for kw in "${keywords[@]}"; do
    jq -c --arg kw "$kw" '.[] | select(.title | test($kw; "i"))' <<<"$movies" | while IFS= read -r m; do
      local mid mtitle mtags
      mid=$(jq -r '.id' <<<"$m")
      mtitle=$(jq -r '.title' <<<"$m")
      mtags=$(jq -c '.tags' <<<"$m")
      if ! jq -e --argjson t "$tag_id" 'index($t)' <<<"$mtags" >/dev/null 2>&1; then
        jq --argjson t "$tag_id" '.tags += [$t]' <<<"$m" | \
          curl -sf -m 60 -X PUT -H "X-Api-Key: ${RADARR_API_KEY}" -H "Content-Type: application/json" \
            -d @- "http://127.0.0.1:7878/api/v3/movie/${mid}" >/dev/null \
          && log "Radarr : '${mtitle}' tagué 'classique' (protégé du ménage)." \
          || warn "Radarr: échec tag sur '${mtitle}'."
      fi
    done
  done
  return 0  # une boucle sans aucune correspondance (normal au 1er lancement, bibliothèque vide) renvoie sinon un code non-nul et tue le script sous set -e
}

if [[ "$DL" == true ]]; then
  step "Blockbusters automatiques (Radarr) + artistes suivis (${LIDARR_ARTISTS:-aucun})..."
  radarr_add_blockbuster_lists
  sonarr_series_populaires
  arr_rangement           # noms propres (et français pour les films) avant l'arrivée des blockbusters
  lidarr_rangement        # avant les ajouts : la discographie arrive directement rangée par album, avec ses pochettes
  lidarr_music_profiles   # avant les ajouts : un artiste suivi arrive directement sur son profil
  IFS='|' read -ra _artists <<<"$LIDARR_ARTISTS"
  for _a in "${_artists[@]}"; do [[ -z "$_a" ]] || lidarr_add_artist "$_a"; done
  radarr_tag_classics
fi

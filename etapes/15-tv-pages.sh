# shellcheck shell=bash
# ArrMada — TV en direct, page de connexion, thèmes, équipage.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# TV EN DIRECT (Freebox multiposte) : relais local + chaînes et guide des programmes dans Jellyfin
###############################################################################
tv_freebox() {
  # Chaînes gratuites de la TNT diffusées par la Freebox sur le réseau de la maison (multiposte, compris dans
  # l'abonnement Free). La box n'envoie l'image qu'en RTSP/UDP, que Jellyfin (conteneur rootless) ne peut pas recevoir :
  # le relais tv-freebox (service systemd, utilisateur jetable) la reçoit sur la machine et la redonne en HTTP, sans
  # réencodage. Guide des programmes : xmltvfr.fr (gratuit, ~10 jours). Sans Freebox : relais et réglages retirés.
  local JF="http://127.0.0.1:8096" A CT="Content-Type: application/json" cfg id n=0 i ajout=0 chans t
  local url="http://host.containers.internal:${TV_PORT}/playlist.m3u" guide="https://xmltvfr.fr/xmltv/xmltv_tnt.xml.gz"
  A="Authorization: MediaBrowser Token=\"${JELLYFIN_API_KEY:-}\""
  if [[ "$TV_BOX" != freebox ]]; then
    if [[ -e /etc/systemd/system/tv-freebox.service ]]; then
      systemctl disable --now tv-freebox.service >/dev/null 2>&1 || true
      rm -f /etc/systemd/system/tv-freebox.service /usr/local/sbin/tv-freebox; systemctl daemon-reload
      log "TV en direct : plus de Freebox détectée, relais retiré."
    fi
    if [[ -n "${JELLYFIN_API_KEY:-}" ]] && cfg=$(curl -sf -m 15 -H "$A" "${JF}/System/Configuration/livetv"); then
      for id in $(jq -r --arg u "$url" '.TunerHosts[]? | select(.Url == $u) | .Id' <<<"$cfg"); do
        curl -sf -m 15 -o /dev/null -X DELETE -H "$A" "${JF}/LiveTv/TunerHosts?id=${id}" || true
      done
      for id in $(jq -r --arg g "$guide" '.ListingProviders[]? | select(.Path == $g) | .Id' <<<"$cfg"); do
        curl -sf -m 15 -o /dev/null -X DELETE -H "$A" "${JF}/LiveTv/ListingProviders?id=${id}" || true
      done
    fi
    return 0
  fi
  command -v ffmpeg >/dev/null || paquets_installer ffmpeg >/dev/null 2>&1 \
    || { warn "TV en direct : ffmpeg non installé (apt) — TV non activée."; return 0; }
  # Mode sourds et malentendants (pour tous, ou au moins un membre) : chaque chaîne sous-titrée existe aussi en version
  # « … sous-titrée » (télétexte de la box, incrusté dans l'image par le relais)
  local st=0 grp="" g f_n="${BASE_DIR}/jellyfin/.tv-freebox-chaines" avant=""
  [[ "$SOURDS_MALENTENDANTS" == true ]] && st=1
  jq -e '[.[]? | select(. == true)] | length > 0' "${BASE_DIR}/jellyfin/.sous-titres-equipage" >/dev/null 2>&1 && st=1
  if (( st )); then
    { python3 -c 'import PIL.ImageFont' 2>/dev/null && [[ -e /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf ]]; } \
      || paquets_installer python3-pil fonts-dejavu-core >/dev/null 2>&1 || warn "TV en direct : python3-pil non installé (apt) — pas de chaînes sous-titrées."
    for g in render video; do getent group "$g" >/dev/null && grp+="${grp:+ }$g"; done   # encodage par la carte graphique
  fi
  cat "${SCRIPT_DIR}/outils/sbin/tv-freebox" > /usr/local/sbin/tv-freebox
  chmod 755 /usr/local/sbin/tv-freebox
  cat > /etc/systemd/system/tv-freebox.service <<EOF
[Unit]
Description=ArrMada : relais des chaînes TV de la Freebox vers Jellyfin
After=network-online.target
Wants=network-online.target
[Service]
Environment=TV_PORT=${TV_PORT} TV_SOUS_TITRES=${st}
ExecStart=/usr/local/sbin/tv-freebox
${grp:+SupplementaryGroups=${grp}}
DynamicUser=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
NoNewPrivileges=yes
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload; systemctl enable tv-freebox.service >/dev/null 2>&1 || true
  systemctl restart tv-freebox.service || { warn "TV en direct : relais tv-freebox non démarré (journalctl -u tv-freebox)."; return 0; }
  for i in {1..10}; do
    # Sous-titres : le relais essaie chaque chaîne avant de donner sa liste (~25 s)
    n=$(curl -sf -m 180 "http://127.0.0.1:${TV_PORT}/playlist.m3u" | grep -c '^http') || n=0
    (( n > 0 )) && break; sleep 2
  done
  (( n > 0 )) || { warn "TV en direct : la Freebox ne donne aucune chaîne (option TV du forfait, Freebox Player branché ?)."; return 0; }
  [[ -n "${JELLYFIN_API_KEY:-}" ]] || { warn "TV en direct : clé API Jellyfin absente — chaînes non ajoutées."; return 0; }
  cfg=$(curl -sf -m 15 -H "$A" "${JF}/System/Configuration/livetv") || { warn "TV en direct : réglages TV de Jellyfin illisibles."; return 0; }
  if ! jq -e --arg u "$url" 'any(.TunerHosts[]?; .Url == $u)' <<<"$cfg" >/dev/null; then
    curl -sf -m 30 -o /dev/null -X POST -H "$A" -H "$CT" "${JF}/LiveTv/TunerHosts" -d "$(jq -nc --arg u "$url" \
      '{Type:"m3u", Url:$u, FriendlyName:"Freebox (TNT)", ImportFavoritesOnly:false, AllowHWTranscoding:true,
        AllowStreamSharing:true, EnableStreamLooping:false, TunerCount:0, IgnoreDts:true, ReadAtNativeFramerate:false}')" \
      && ajout=1 || warn "TV en direct : chaînes de la Freebox non ajoutées à Jellyfin."
  fi
  if ! jq -e --arg g "$guide" 'any(.ListingProviders[]?; .Path == $g)' <<<"$cfg" >/dev/null; then
    curl -sf -m 30 -o /dev/null -X POST -H "$A" -H "$CT" "${JF}/LiveTv/ListingProviders?validateListings=false&validateLogin=false" \
      -d "$(jq -nc --arg g "$guide" '{Type:"xmltv", Path:$g, EnableAllTuners:true, EnabledTuners:[]}')" \
      && ajout=1 || warn "TV en direct : guide des programmes non ajouté à Jellyfin."
  fi
  chans=$(curl -sf -m 15 -H "$A" "${JF}/LiveTv/Channels?Limit=1" | jq -r '.TotalRecordCount // 0') || chans=0
  avant=$(cat "$f_n" 2>/dev/null) || avant=""
  if (( ajout || chans == 0 )) || [[ "$avant" != "$n" && ( -n "$avant" || $st == 1 ) ]]; then   # première fois, ou liste changée : chaînes et programmes chargés tout de suite (sinon : chaque jour)
    t=$(curl -sf -m 15 -H "$A" "${JF}/ScheduledTasks" | jq -r '.[] | select(.Key == "RefreshGuide") | .Id') || t=""
    if [[ -n "$t" ]]; then
      curl -sf -m 15 -o /dev/null -X POST -H "$A" "${JF}/ScheduledTasks/Running/${t}" || true
      for i in {1..60}; do
        sleep 3
        [[ "$(curl -sf -m 15 -H "$A" "${JF}/ScheduledTasks/${t}" | jq -r '.State')" == Idle ]] && break
      done
    fi
    chans=$(curl -sf -m 15 -H "$A" "${JF}/LiveTv/Channels?Limit=1" | jq -r '.TotalRecordCount // 0') || chans=0
  fi
  echo "$n" > "$f_n" 2>/dev/null || true
  log "TV en direct : ${chans} chaîne(s) de la Freebox dans Jellyfin$( (( st )) && echo ", version sous-titrée comprise" ) (menu « TV en direct »), avec le guide des programmes."
  return 0
}
step "TV en direct (chaînes de la Freebox, si la machine est derrière une Freebox)..."
tv_freebox

###############################################################################
# TV EN DIRECT PAR INTERNET (sans Freebox) : chaînes gratuites du pays, flux iptv-org, logos et guide
###############################################################################
# Ajoute (ou retire) un tuner M3U et un guide XMLTV dans Jellyfin, puis charge les chaînes la première fois.
tv_jellyfin() {  # ajout|retrait <url m3u> <guide> <nom affiché>
  local JF="http://127.0.0.1:8096" A CT="Content-Type: application/json" cfg id ajout=0 chans t i
  A="Authorization: MediaBrowser Token=\"${JELLYFIN_API_KEY:-}\""
  [[ -n "${JELLYFIN_API_KEY:-}" ]] || { [[ "$1" == ajout ]] && warn "TV en direct : clé API Jellyfin absente — chaînes non ajoutées."; return 1; }
  cfg=$(curl -sf -m 15 -H "$A" "${JF}/System/Configuration/livetv") || { warn "TV en direct : réglages TV de Jellyfin illisibles."; return 1; }
  if [[ "$1" == retrait ]]; then
    for id in $(jq -r --arg u "$2" '.TunerHosts[]? | select(.Url == $u) | .Id' <<<"$cfg"); do
      curl -sf -m 15 -o /dev/null -X DELETE -H "$A" "${JF}/LiveTv/TunerHosts?id=${id}" || true
    done
    for id in $(jq -r --arg g "$3" '.ListingProviders[]? | select(.Path == $g) | .Id' <<<"$cfg"); do
      curl -sf -m 15 -o /dev/null -X DELETE -H "$A" "${JF}/LiveTv/ListingProviders?id=${id}" || true
    done
    return 0
  fi
  if ! jq -e --arg u "$2" 'any(.TunerHosts[]?; .Url == $u)' <<<"$cfg" >/dev/null; then
    curl -sf -m 30 -o /dev/null -X POST -H "$A" -H "$CT" "${JF}/LiveTv/TunerHosts" -d "$(jq -nc --arg u "$2" --arg n "$4" \
      '{Type:"m3u", Url:$u, FriendlyName:$n, ImportFavoritesOnly:false, AllowHWTranscoding:true,
        AllowStreamSharing:true, EnableStreamLooping:false, TunerCount:0, IgnoreDts:true, ReadAtNativeFramerate:false}')" \
      && ajout=1 || warn "TV en direct : chaînes (${4}) non ajoutées à Jellyfin."
  fi
  if ! jq -e --arg g "$3" 'any(.ListingProviders[]?; .Path == $g)' <<<"$cfg" >/dev/null; then
    curl -sf -m 30 -o /dev/null -X POST -H "$A" -H "$CT" "${JF}/LiveTv/ListingProviders?validateListings=false&validateLogin=false" \
      -d "$(jq -nc --arg g "$3" '{Type:"xmltv", Path:$g, EnableAllTuners:true, EnabledTuners:[]}')" \
      && ajout=1 || warn "TV en direct : guide des programmes (${4}) non ajouté à Jellyfin."
  fi
  chans=$(curl -sf -m 15 -H "$A" "${JF}/LiveTv/Channels?Limit=1" | jq -r '.TotalRecordCount // 0') || chans=0
  if (( ajout || chans == 0 )); then   # première fois : chaînes et programmes chargés tout de suite (sinon : chaque jour)
    t=$(curl -sf -m 15 -H "$A" "${JF}/ScheduledTasks" | jq -r '.[] | select(.Key == "RefreshGuide") | .Id') || t=""
    if [[ -n "$t" ]]; then
      curl -sf -m 15 -o /dev/null -X POST -H "$A" "${JF}/ScheduledTasks/Running/${t}" || true
      for i in {1..60}; do
        sleep 3
        [[ "$(curl -sf -m 15 -H "$A" "${JF}/ScheduledTasks/${t}" | jq -r '.State')" == Idle ]] && break
      done
    fi
  fi
  return 0
}

tv_internet() {
  # Chaînes gratuites du pays (équivalent de la TNT) par Internet : tv-internet (programme Python ci-dessous) choisit
  # dans une liste faite à la main par pays, essaie chaque flux (ffprobe), et écrit chaque matin la liste des chaînes
  # et leur guide dans le dossier de Jellyfin (lus par Jellyfin comme des fichiers : rien n'écoute sur le réseau).
  local d="${BASE_DIR}/jellyfin/config/tv-internet" url=/config/tv-internet/playlist.m3u guide=/config/tv-internet/guide.xml n
  if [[ "$TV_NET" != true ]]; then
    if [[ -e /etc/systemd/system/tv-internet.timer ]]; then
      systemctl disable --now tv-internet.timer >/dev/null 2>&1 || true
      rm -f /etc/systemd/system/tv-internet.{timer,service} /usr/local/sbin/tv-internet; systemctl daemon-reload
      tv_jellyfin retrait "$url" "$guide" || true
      log "TV en direct par Internet : retirée (TV_INTERNET=${TV_INTERNET})."
    fi
    return 0
  fi
  command -v ffprobe >/dev/null || paquets_installer ffmpeg >/dev/null 2>&1 \
    || { warn "TV en direct : ffmpeg non installé (apt) — TV par Internet non activée."; return 0; }
  cat "${SCRIPT_DIR}/outils/sbin/tv-internet" > /usr/local/sbin/tv-internet
  chmod 755 /usr/local/sbin/tv-internet
  install -d -m 755 "$d"
  cat > /etc/systemd/system/tv-internet.service <<EOF
[Unit]
Description=ArrMada : chaînes de TV gratuites par Internet (liste, essais, guide) pour Jellyfin
After=network-online.target
Wants=network-online.target
[Service]
Type=oneshot
Environment=TV_TIERS=$([[ "$TV_INTERNET_TIERS" == true ]] && echo 1 || echo 0)
ExecStart=/usr/local/sbin/tv-internet ${L_LOCALE} ${d}
TimeoutStartSec=30min
Nice=10
ProtectSystem=strict
ReadWritePaths=${d}
ProtectHome=yes
PrivateTmp=yes
NoNewPrivileges=yes
EOF
  cat > /etc/systemd/system/tv-internet.timer <<'EOF'
[Unit]
Description=ArrMada : chaînes de TV par Internet, chaque matin
[Timer]
OnCalendar=*-*-* 05:20
RandomizedDelaySec=30min
Persistent=true
[Install]
WantedBy=timers.target
EOF
  systemctl daemon-reload; systemctl enable tv-internet.timer >/dev/null 2>&1 || true; systemctl start tv-internet.timer || true
  # Premier passage tout de suite (1 à 3 minutes : chaque flux est essayé) ; ensuite, chaque matin.
  systemctl restart tv-internet.service || warn "TV en direct par Internet : liste des chaînes non faite (journalctl -u tv-internet)."
  n=$(grep -c '^http' "${d}/playlist.m3u" 2>/dev/null) || n=0
  if (( n == 0 )); then
    warn "TV en direct par Internet : aucune chaîne pour ${L_LOCALE} ($(journalctl -u tv-internet -n 1 -o cat 2>/dev/null | tail -1))."
    tv_jellyfin retrait "$url" "$guide" || true; return 0
  fi
  tv_jellyfin ajout "$url" "$guide" "Internet (${L_LOCALE})" || return 0
  log "TV en direct par Internet : ${n} chaîne(s) gratuite(s) dans Jellyfin (${L_LOCALE}$([[ "$TV_INTERNET_TIERS" == true ]] && echo ", rediffusions par des tiers en secours"))."
  return 0
}
step "TV en direct par Internet (chaînes gratuites du pays, sans Freebox)..."
tv_internet

seerr_provision() {
  # Assistant de 1ère connexion Seerr par API : Seerr n'a pas de port publié et passe par
  # Authentik côté navigateur, on lui parle donc directement dans le réseau rootless
  # (podman unshare --rootless-netns). Vu de Seerr, Jellyfin/Radarr/Sonarr s'appellent par
  # leur nom de conteneur (jellyfin:8096...) : "jollyroger01.local" ou "127.0.0.1" n'y existent pas.
  local ip S key out libs cfg ok=1
  [[ -n "${JELLYFIN_API_KEY:-}" ]] || { warn "Seerr: clé API Jellyfin absente — assistant Seerr à faire à la main (adresse jellyfin, port 8096)."; return 0; }
  ip=$(ct_ip seerr) || ip=""
  [[ -n "$ip" ]] || { warn "Seerr: conteneur introuvable — provisioning sauté."; return 0; }
  S="http://${ip}:5055/api/v1"
  sapi() {  # $1=méthode $2=chemin $3=corps JSON (optionnel) ; réponse sur stdout, échec si HTTP != 2xx
    netns_curl -sf -m 60 -X "$1" -H "Content-Type: application/json" \
      ${key:+-H "X-Api-Key: ${key}"} ${3:+-d "$3"} "${S}$2"
  }
  seerr_use_profile() {  # $1=radarr|sonarr $2=port $3=clé API de l'appli : demandes Seerr -> profil ${ARR_PROFILE_NAME}
    local qp qpn list s
    qp=$(arr_profile_id "$2" "$3")
    qpn=$(curl -sf -m 15 -H "X-Api-Key: $3" "http://127.0.0.1:$2/api/v3/qualityprofile" | jq -r --argjson i "$qp" '.[] | select(.id == $i) | .name' 2>/dev/null) || qpn=""
    [[ -n "$qpn" ]] || return 0
    list=$(sapi GET "/settings/$1" 2>/dev/null) || return 0
    while IFS= read -r s; do
      [[ -z "$s" ]] && continue
      [[ "$(jq -r .activeProfileId <<<"$s")" == "$qp" && "$(jq -r '.externalUrl // ""' <<<"$s")" == "${SCHEMA}://$1.${SSO_DOMAIN}" ]] && continue
      sapi PUT "/settings/$1/$(jq -r .id <<<"$s")" "$(jq -c --argjson qp "$qp" --arg n "$qpn" --arg ext "${SCHEMA}://$1.${SSO_DOMAIN}" '.activeProfileId = $qp | .activeProfileName = $n
          | .externalUrl = $ext | if has("activeAnimeProfileId") then .activeAnimeProfileId = $qp | .activeAnimeProfileName = $n else . end
          | del(.id)' <<<"$s")" >/dev/null \
        && log "Seerr : ${1^} -> profil « ${qpn} », liens vers ${SCHEMA}://$1.${SSO_DOMAIN}." || warn "Seerr : réglages ${1^} non changés (Paramètres > Services)."
    done < <(jq -c '.[]?' <<<"$list" 2>/dev/null)
    return 0
  }
  local try
  for try in $(seq 1 40); do sapi GET /status >/dev/null 2>&1 && break; sleep 3; done
  cfg=$(sapi GET /settings/public 2>/dev/null) || { warn "Seerr ne répond pas — assistant à faire à la main."; return 0; }
  if [[ $(jq -r '.initialized' <<<"$cfg") == "true" ]]; then
    # Seerr recopie le nom du serveur Jellyfin à chaque enregistrement de ces réglages : on les
    # ré-enregistre si le nom a changé (ex. ancien ID de conteneur avant que le script ne nomme Jellyfin).
    local jn
    jn=$(curl -sf -m 10 "http://127.0.0.1:8096/System/Info/Public" | jq -r '.ServerName // empty' 2>/dev/null) || jn=""
    key=$(jq -r '.main.apiKey // empty' "${BASE_DIR}/seerr/settings.json" 2>/dev/null) || key=""
    if [[ -n "$jn" && -n "$key" ]] && { [[ "$(jq -r '.jellyfin.name // empty' "${BASE_DIR}/seerr/settings.json" 2>/dev/null)" != "$jn" ]] \
        || [[ "$(jq -r '.jellyfin.externalHostname // empty' "${BASE_DIR}/seerr/settings.json" 2>/dev/null)" != "${SCHEMA}://jellyfin.${SSO_DOMAIN}" ]]; }; then
      sapi POST /settings/jellyfin "$(jq -n --arg k "$JELLYFIN_API_KEY" --arg e "${SCHEMA}://jellyfin.${SSO_DOMAIN}" '{apiKey:$k,externalHostname:$e}')" >/dev/null \
        || warn "Seerr: nom du serveur Jellyfin non rafraîchi."
    fi
    if [[ -n "$key" ]]; then
      seerr_use_profile radarr 7878 "$RADARR_API_KEY"
      seerr_use_profile sonarr 8989 "$SONARR_API_KEY"
    fi
    log "Seerr : déjà configuré."; return 0
  fi

  # 1. Connexion avec le compte admin Jellyfin : crée l'admin Seerr et choisit Jellyfin (serverType 2)
  if [[ $(jq -r '.mediaServerType' <<<"$cfg") != "2" ]]; then
    sapi POST /auth/jellyfin "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" \
      '{username:"admin",password:$p,hostname:"jellyfin",port:8096,useSsl:false,urlBase:"",email:"admin@local",serverType:2}')" >/dev/null \
      || { warn "Seerr: connexion à Jellyfin refusée — assistant à finir à la main (adresse jellyfin, port 8096, compte admin)."; return 0; }
  fi
  key=$(jq -r '.main.apiKey // empty' "${BASE_DIR}/seerr/settings.json" 2>/dev/null) || key=""
  [[ -n "$key" ]] || { warn "Seerr: clé API introuvable — fin de l'assistant à la main."; return 0; }

  # 2. Clé API Jellyfin + adresse vue des navigateurs (liens "Lire sur Jellyfin"), puis bibliothèques films/séries
  sapi POST /settings/jellyfin "$(jq -n --arg k "$JELLYFIN_API_KEY" --arg e "${SCHEMA}://jellyfin.${SSO_DOMAIN}" '{apiKey:$k,externalHostname:$e}')" >/dev/null \
    || { warn "Seerr: clé API Jellyfin refusée."; ok=0; }
  libs=$(sapi POST /settings/jellyfin/library/sync) || libs="[]"
  local id
  for id in $(jq -r '.[]? | select(.type=="movie" or .type=="show") | .id' <<<"$libs"); do
    sapi PUT "/settings/jellyfin/library/${id}" '{"enabled":true}' >/dev/null || ok=0
  done
  [[ -n "$(jq -r '.[]? | select(.type=="movie") | .id' <<<"$libs")" ]] || { warn "Seerr: bibliothèques Jellyfin non trouvées (à cocher dans Settings > Jellyfin)."; ok=0; }

  # 3. Radarr / Sonarr (par nom de conteneur), profil de qualité = ${ARR_PROFILE_NAME} (VF, qualité choisie)
  local qp qpn
  qp=$(arr_profile_id 7878 "$RADARR_API_KEY")
  qpn=$(curl -sf -H "X-Api-Key: ${RADARR_API_KEY}" http://127.0.0.1:7878/api/v3/qualityprofile | jq -r --argjson i "$qp" '.[]|select(.id==$i)|.name' 2>/dev/null) || qpn="Any"
  out=$(sapi GET /settings/radarr) || out="[]"
  if [[ $(jq 'length' <<<"$out") == "0" ]]; then
    sapi POST /settings/radarr "$(jq -n --arg k "$RADARR_API_KEY" --argjson qp "$qp" --arg qpn "$qpn" --arg ext "${SCHEMA}://radarr.${SSO_DOMAIN}" '{
        name:"Radarr",hostname:"radarr",port:7878,apiKey:$k,useSsl:false,baseUrl:"",
        activeProfileId:$qp,activeProfileName:$qpn,activeDirectory:"/data/films",
        is4k:false,isDefault:true,minimumAvailability:"released",externalUrl:$ext,
        syncEnabled:true,preventSearch:false,tags:[]}')" >/dev/null \
      || { warn "Seerr: ajout de Radarr refusé (Settings > Services)."; ok=0; }
  fi
  qp=$(arr_profile_id 8989 "$SONARR_API_KEY")
  qpn=$(curl -sf -H "X-Api-Key: ${SONARR_API_KEY}" http://127.0.0.1:8989/api/v3/qualityprofile | jq -r --argjson i "$qp" '.[]|select(.id==$i)|.name' 2>/dev/null) || qpn="Any"
  out=$(sapi GET /settings/sonarr) || out="[]"
  if [[ $(jq 'length' <<<"$out") == "0" ]]; then
    sapi POST /settings/sonarr "$(jq -n --arg k "$SONARR_API_KEY" --argjson qp "$qp" --arg qpn "$qpn" --arg ext "${SCHEMA}://sonarr.${SSO_DOMAIN}" '{
        name:"Sonarr",hostname:"sonarr",port:8989,apiKey:$k,useSsl:false,baseUrl:"",
        activeProfileId:$qp,activeProfileName:$qpn,activeDirectory:"/data/series",
        activeAnimeProfileId:$qp,activeAnimeProfileName:$qpn,activeAnimeDirectory:"/data/series",
        is4k:false,isDefault:true,enableSeasonFolders:true,seriesType:"standard",animeSeriesType:"anime",
        externalUrl:$ext,syncEnabled:true,preventSearch:false,tags:[],animeTags:[]}')" >/dev/null \
      || { warn "Seerr: ajout de Sonarr refusé (Settings > Services)."; ok=0; }
  fi

  # 4. Langue FR, demandes approuvées d'office (REQUEST 32 + AUTO_APPROVE 128), puis fin de l'assistant
  sapi POST /settings/main "{\"locale\":\"${L_TIRET}\",\"discoverRegion\":\"${L_PAYS}\",\"streamingRegion\":\"${L_PAYS}\",\"defaultPermissions\":160}" >/dev/null || ok=0
  sapi POST /settings/initialize >/dev/null || { warn "Seerr: fin de l'assistant non confirmée."; ok=0; }
  (( ok == 1 )) && log "Seerr : relié à Jellyfin, Radarr et Sonarr ; demandes approuvées automatiquement." \
    || warn "Seerr : configuration incomplète (voir ci-dessus) — relancer le script est sans risque."
  return 0
}

bazarr_provision() {
  # Mode sourds et malentendants : Bazarr branché sur Sonarr et Radarr (mêmes chemins /data), profil de langues
  # « Français (sourds et malentendants) » = SDH français voulu, français normal accepté en attendant (Bazarr continue
  # à chercher le SDH pendant days_to_upgrade_subs jours), sources sans compte (+ OpenSubtitles si un compte est donné).
  # Réglages posés par son API (comme son interface) ; un profil créé à la main dans Bazarr n'est jamais supprimé.
  # Sans mode sourds (seulement les séries en VO, SERIES_VO_SECOURS) : profil « Français », sans SDH, et jamais quand
  # l'audio est déjà en français (audio_exclude) ; films non concernés (toujours en VF).
  [[ "$BAZARR_ACTIF" == true ]] || return 0
  local sourds=false; [[ "$SOURDS_MALENTENDANTS" == true ]] && sourds=true
  wait_for_port 6767 "Bazarr" 240 || { warn "Bazarr ne répond pas — sous-titres à configurer à la main (${SCHEMA}://bazarr.${SSO_DOMAIN})."; return 0; }
  local B="http://127.0.0.1:6767/api" cfg="${BASE_DIR}/bazarr/config/config.yaml" key="" try cur pid prof
  local ln; ln=$(case "$LANGUE" in en) echo English ;; de) echo Deutsch ;; es) echo Español ;; it) echo Italiano ;; pt-BR) echo "Português (Brasil)" ;; *) echo Français ;; esac)
  local nom_profil="${ln} (sourds et malentendants)"; [[ "$sourds" == true ]] || nom_profil="${ln} (VO sous-titrée)"
  for try in $(seq 1 30); do   # clé créée par Bazarr au 1er démarrage
    key=$(awk '/^auth:/{f=1; next} f && /^[a-z]/{exit} f && $1=="apikey:"{print $2; exit}' "$cfg" 2>/dev/null | tr -d "'\"" || true)
    [[ -n "$key" ]] && break; sleep 2
  done
  [[ -n "$key" ]] || { warn "Bazarr : clé API introuvable dans ${cfg} — sous-titres à configurer à la main."; return 0; }
  cur=$(curl -sf -m 15 -H "X-API-KEY: ${key}" "${B}/system/languages/profiles") || cur="[]"
  pid=$(jq -r --arg n "$nom_profil" '[.[]? | select(.name == $n)][0].profileId // empty' <<<"$cur")
  [[ -n "$pid" ]] || pid=$(jq -r '([.[]?.profileId] | max // 0) + 1' <<<"$cur")
  # Deux souhaits pour la même langue : SDH (prioritaire, « cutoff » : Bazarr s'arrête quand il l'a) et normal.
  prof=$(jq -c --argjson id "$pid" --arg n "$nom_profil" --argjson cur "$cur" --argjson sourds "$sourds" --arg lang "$L_BAZARR" -n '
    def item(i; hi; ex): {id: i, language: $lang, hi: hi, forced: "False", audio_exclude: ex, audio_only_include: "False"};
    ($cur | map(select(.profileId != $id))) + [{profileId: $id, name: $n, cutoff: 1,
      items: (if $sourds then [item(1; "True"; "False"), item(2; "False"; "False")] else [item(1; "False"; "True")] end),
      mustContain: [], mustNotContain: [], originalFormat: false, tag: null}]')
  local args=(--data-urlencode "languages-enabled=${L_BAZARR}" --data-urlencode "languages-profiles=${prof}"
    --data-urlencode "settings-general-use_sonarr=true" --data-urlencode "settings-sonarr-ip=sonarr" --data-urlencode "settings-sonarr-port=8989"
    --data-urlencode "settings-sonarr-apikey=${SONARR_API_KEY}" --data-urlencode "settings-sonarr-base_url=/"
    --data-urlencode "settings-general-use_radarr=true" --data-urlencode "settings-radarr-ip=radarr" --data-urlencode "settings-radarr-port=7878"
    --data-urlencode "settings-radarr-apikey=${RADARR_API_KEY}" --data-urlencode "settings-radarr-base_url=/"
    --data-urlencode "settings-general-serie_default_enabled=true" --data-urlencode "settings-general-serie_default_profile=${pid}"
    --data-urlencode "settings-general-movie_default_enabled=${sourds}" --data-urlencode "settings-general-movie_default_profile=${pid}"
    --data-urlencode "settings-general-upgrade_subs=true" --data-urlencode "settings-general-days_to_upgrade_subs=14")
  # Sites sans compte : soustitreseu (français), gestdown et tvsubtitles (surtout anglais), yifysubtitles (films, toutes
  # langues) ; subf2m (toutes langues) et subtitulamostv (séries, espagnol) pour les autres langues des préréglages.
  local p sites="soustitreseu yifysubtitles gestdown tvsubtitles embeddedsubtitles"
  case "$LANGUE" in de|it|pt-BR) sites+=" subf2m" ;; es) sites+=" subf2m subtitulamostv" ;; esac
  for p in $sites; do args+=(--data-urlencode "settings-general-enabled_providers=${p}"); done
  # Whisper : seulement en dernier recours (aucun site n'a rien), pour les recherches automatiques ; 6 h au plus par fichier
  if [[ "$WHISPER_ACTIF" == true ]]; then
    args+=(--data-urlencode "settings-general-enabled_providers=whisperai" --data-urlencode "settings-whisperai-endpoint=http://whisper:9000"
      --data-urlencode "settings-whisperai-response=10" --data-urlencode "settings-whisperai-timeout=21600"
      --data-urlencode "settings-general-use_whisper_fallback=true" --data-urlencode "settings-general-use_whisper_fallback_series=true")
  else
    args+=(--data-urlencode "settings-general-use_whisper_fallback=false" --data-urlencode "settings-general-use_whisper_fallback_series=false")
  fi
  if [[ -n "$OPENSUBTITLES_USER" && -n "$OPENSUBTITLES_PASSWORD" ]]; then
    args+=(--data-urlencode "settings-general-enabled_providers=opensubtitlescom"
      --data-urlencode "settings-opensubtitlescom-username=${OPENSUBTITLES_USER}" --data-urlencode "settings-opensubtitlescom-password=${OPENSUBTITLES_PASSWORD}")
  fi
  curl -sf -m 60 -o /dev/null -X POST -H "X-API-KEY: ${key}" "${args[@]}" "${B}/system/settings" \
    || { warn "Bazarr : réglages refusés — sous-titres à configurer à la main (${SCHEMA}://bazarr.${SSO_DOMAIN})."; return 0; }
  # Bibliothèques lues tout de suite, puis 1re recherche (ensuite : toutes les 6 h, et à chaque film/épisode importé)
  for p in update_series update_movies wanted_search_missing_subtitles_series wanted_search_missing_subtitles_movies; do
    curl -sf -m 30 -o /dev/null -X POST -H "X-API-KEY: ${key}" "${B}/system/tasks?taskid=${p}" || true
  done
  [[ "$sourds" == true ]] || { log "Bazarr : sous-titres français pour les épisodes en VO (séries passées en VO sous-titrée)."; return 0; }
  log "Bazarr : sous-titres français (SDH en priorité) pour Sonarr et Radarr, sources $( [[ -n "$OPENSUBTITLES_USER" ]] && echo "sans compte + OpenSubtitles" || echo "sans compte (OPENSUBTITLES_USER pour plus de SDH)" )."
  return 0
}

step "Sous-titres (Bazarr) : $( if [[ "$SOURDS_MALENTENDANTS" == true ]]; then echo "mode sourds et malentendants"; elif [[ "$BAZARR_ACTIF" == true ]]; then echo "séries en VO sous-titrée"; else echo "désactivés"; fi )..."
[[ "$DL" == true ]] && bazarr_provision

step "Liaisons$( [[ "$DL" == true ]] && echo " *Arr -> Jellyfin,") Navidrome, livres$( [[ "$DL" == true ]] && echo " (Bindery -> CWA)")$([[ "$LIGHT" == true ]] || echo ", moniteurs Uptime Kuma")..."
if [[ "$DL" == true ]]; then   # sans téléchargements : ni Seerr, ni *Arr à relier
  step "Configuration de Seerr (Jellyfin, Radarr, Sonarr, demandes auto-approuvées)..."
  seerr_provision

  arr_connect_jellyfin 8989 "$SONARR_API_KEY" "Sonarr"
  arr_connect_jellyfin 7878 "$RADARR_API_KEY" "Radarr"
  if [[ "$JELLYFIN_MUSIC" == "true" ]]; then
    arr_connect_jellyfin 8686 "$LIDARR_API_KEY" "Lidarr" "v1"
  else   # pas de musique dans Jellyfin : Lidarr n'a plus à le prévenir (liaison d'une version précédente retirée)
    _nid=$(curl -sf -m 15 -H "X-Api-Key: ${LIDARR_API_KEY}" "http://127.0.0.1:8686/api/v1/notification" 2>/dev/null \
      | jq -r '.[]? | select(.name=="Jellyfin") | .id' 2>/dev/null | head -1) || _nid=""
    if [[ -n "$_nid" ]]; then
      curl -sf -m 15 -X DELETE -H "X-Api-Key: ${LIDARR_API_KEY}" "http://127.0.0.1:8686/api/v1/notification/${_nid}" >/dev/null 2>&1 \
        && log "Lidarr : liaison Jellyfin retirée (la musique est dans Navidrome)." || true
    fi
  fi
fi
navidrome_provision
navidrome_membres
navidrome_pont
navidrome_radios
audiomuse_provision
navidrome_plugins
airsonic_provision
[[ "$PLEX_ACTIF" == true && -x /usr/local/sbin/arrmada-plex ]] && while IFS= read -r _l; do [[ -n "$_l" ]] && log "Plex : ${_l#\[arrmada-plex\] }"; done < <(/usr/local/sbin/arrmada-plex 2>&1)
calibreweb_provision
[[ "$LIGHT" == true ]] || invidious_provision   # version légère : pas d'Invidious
[[ "$DL" != true ]] || { check_gluetun_once && bindery_provision; } || PW_ROTATE_FAIL=$(( ${#ADMIN_PW_OLDS[@]} ? 1 : PW_ROTATE_FAIL ))   # sauté : mot de passe à poser à la relance
# Disque à plateaux sous les applis : leurs bases (SQLite, PostgreSQL) écrivent sans arrêt ; un SSD les rend bien plus vives
# (sous Btrfs, Fedora : « /dev/sda3[/root] », le sous-volume entre crochets est retiré)
_dev=$(findmnt -no SOURCE --target "$BASE_DIR" 2>/dev/null | sed 's/\[.*//') || _dev=""; _pk=$(lsblk -no PKNAME "$_dev" 2>/dev/null | head -n1) || _pk=""
[[ "$(lsblk -dno ROTA "/dev/${_pk:-${_dev#/dev/}}" 2>/dev/null | tr -d ' ')" != 1 ]] \
  || log "Conseil : ${BASE_DIR} est sur un disque à plateaux ; le système et ${BASE_DIR} sur un SSD (même petit) rendent les applis bien plus vives, les films peuvent rester sur le gros disque (manuel du capitaine, 3.1)."
# Journal d'erreurs d'Uptime Kuma : il ne tourne jamais tout seul (409 Mo vus après une rafale de « write EPIPE ») ;
# au-delà de 20 Mo, il est vidé.
[[ ! -f "${BASE_DIR}/uptimekuma/error.log" ]] || (( $(stat -c %s "${BASE_DIR}/uptimekuma/error.log") < 20971520 )) \
  || { : > "${BASE_DIR}/uptimekuma/error.log"; log "Uptime Kuma : journal d'erreurs trop gros, vidé."; }
[[ "$LIGHT" == true ]] || kuma_provision        # version légère : pas d'Uptime Kuma

authentik_admin_account() {
  # Compte administrateur « admin » (comme partout ailleurs) au lieu du « akadmin » d'origine d'Authentik.
  # Installation d'avant ce changement : akadmin est RENOMMÉ (même compte : jeton API, groupes, sessions conservés).
  # Le blueprint de démarrage, désormais réglé sur « admin », a pu créer entre-temps un « admin » vierge : il est
  # supprimé avant le renommage, seulement s'il ne s'est jamais connecté.
  local AK="$1" AUTH="$2" CT="Content-Type: application/json" ak adm adm_login pk
  akuser() { curl -sf -m 15 -H "$AUTH" -G "${AK}/core/users/" --data-urlencode "username=$1" 2>/dev/null | jq -c '.results[0] // empty' 2>/dev/null; }
  ak=$(akuser akadmin) || ak=""
  adm=$(akuser admin) || adm=""
  if [[ -n "$ak" ]]; then
    if [[ -n "$adm" ]]; then
      adm_login=$(jq -r '.last_login // empty' <<<"$adm")
      if [[ -n "$adm_login" ]]; then
        warn "Authentik : « akadmin » et « admin » existent tous les deux (admin déjà utilisé) — akadmin laissé tel quel, à supprimer à la main."
        ak=""
      else
        curl -sf -m 15 -X DELETE -H "$AUTH" "${AK}/core/users/$(jq -r '.pk' <<<"$adm")/" >/dev/null 2>&1 \
          || { warn "Authentik : compte « admin » vierge non supprimé — akadmin garde son nom."; ak=""; }
      fi
    fi
    if [[ -n "$ak" ]]; then
      pk=$(jq -r '.pk' <<<"$ak")
      if curl -sf -m 15 -X PATCH -H "$AUTH" -H "$CT" -d '{"username":"admin","name":"Administrateur"}' "${AK}/core/users/${pk}/" >/dev/null 2>&1; then
        log "Authentik : compte « akadmin » renommé en « admin » (même identifiant que sur les autres services)."
      else
        warn "Authentik : renommage akadmin -> admin refusé — se connecter avec akadmin."
      fi
    fi
  fi
  if (( ${#ADMIN_PW_OLDS[@]} )); then
    pk=$(akuser admin | jq -r '.pk // empty' 2>/dev/null) || pk=""
    [[ -n "$pk" ]] || pk=$(akuser akadmin | jq -r '.pk // empty' 2>/dev/null) || pk=""
    if [[ -n "$pk" ]] && curl -sf -m 15 -X POST -H "$AUTH" -H "$CT" -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{password:$p}')" \
        "${AK}/core/users/${pk}/set_password/" >/dev/null 2>&1; then
      log "Authentik : nouveau mot de passe d'administration appliqué."
    else
      pw_rotate_fail "Authentik"
    fi
  fi
  return 0
}

# Libellé du bouton de l'Invité (INVITE), dans la langue du navire
invite_libelle() { case "$LANGUE" in en) echo "Enter as a guest" ;; de) echo "Als Gast eintreten" ;; es) echo "Entrar como invitado" ;; it) echo "Entra come ospite" ;; pt-BR) echo "Entrar como convidado" ;; *) echo "Entrer comme invité" ;; esac; }
# Bouton « Entrer comme invité » (INVITE) : c'est la seule source mise en avant de la page de connexion. Authentik écrit
# « Continue with <nom> » en anglais, quelle que soit la langue : la feuille de style remplace ce texte par le nôtre.
authentik_css_invite() {
  [[ "$INVITE_ACTIF" == true ]] || return 0
  cat <<INVITE_CSS_EOF

/* ArrMada : bouton de l'Invité (INVITE) — libellé « $(invite_libelle) » sans le « Continue with » d'Authentik */
.pf-c-button.pf-m-primary.source-button-promoted { font-size: 0 !important; min-height: 46px; display: flex; align-items: center; justify-content: center; gap: 0;
  background: transparent !important; color: var(--pf-global--primary-color--100, #06c) !important; border: 2px solid currentColor !important; box-shadow: none !important; }
.pf-c-button.pf-m-primary.source-button-promoted:hover { background: rgba(127,127,127,.12) !important; }
/* le ::after de PatternFly dessine le bord (position absolue en haut du bouton) : remis dans le flux pour être centré */
.pf-c-button.pf-m-primary.source-button-promoted::after { content: "🧭 $(invite_libelle)"; font-size: 1rem; line-height: 1.5; font-weight: 600;
  position: static !important; inset: auto !important; border: 0 !important; height: auto !important; }
INVITE_CSS_EOF
}
# Thème du jour : celui de la saison (THEME_SAISONS) ou le thème choisi. Mêmes dates que arrmada-theme-saison.
theme_du_jour() {
  local md; md=$((10#$(date +%m%d)))   # mois et jour : 1225 = 25 décembre
  if [[ "$THEME_SAISONS" == true ]] && (( md > 1130 || md < 107 )); then echo neige
  elif [[ "$THEME_SAISONS" == true ]] && (( md == 401 )); then echo avril
  elif [[ "$THEME_SAISONS" == true ]] && (( md > 1023 && md < 1103 )); then echo citrouille
  else echo "$THEME_CONNEXION"; fi
}
authentik_theme_css() {   # $1 = navire|brume|lanterne|minuit|braise|foret|oled|epure|aurore|matrix|neige|citrouille|avril : feuille de style de la page de connexion (marque d'Authentik)
  if [[ "$1" == avril ]]; then   # 1er avril (THEME_SAISONS) : le thème choisi, avec un poisson collé dans le dos de la carte
    authentik_theme_css "$THEME_CONNEXION"; cat <<'THEME_EOF'
/* ArrMada : poisson d'avril (1er avril, thèmes de saison) */
.pf-c-login__main { position: relative !important; }
.pf-c-login__main::after { content: ""; position: absolute; z-index: 5; pointer-events: none; top: 14px; right: 16px; width: 76px; height: 48px;
  background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='96' height='60' viewBox='0 0 96 60'%3E %3Cpath d='M8 30 C20 8 58 6 74 30 C58 54 20 52 8 30 Z' fill='%23fb923c' stroke='%23c2410c' stroke-width='2'/%3E %3Cpath d='M72 30 L92 14 L88 30 L92 46 Z' fill='%23fdba74' stroke='%23c2410c' stroke-width='2' stroke-linejoin='round'/%3E %3Cpath d='M34 16 C30 24 30 36 34 44 M46 15 C42 24 42 36 46 45' stroke='%23c2410c' stroke-width='1.6' fill='none'/%3E %3Ccircle cx='20' cy='27' r='4' fill='%23fff'/%3E%3Ccircle cx='19' cy='27' r='2' fill='%231f2937'/%3E %3Cpath d='M10 34 q3 3 6 1' stroke='%237c2d12' stroke-width='1.5' fill='none'/%3E %3Crect x='52' y='-2' width='14' height='26' rx='1' fill='%23fef3c7' fill-opacity='.75' transform='rotate(28 59 11)'/%3E %3C/svg%3E") no-repeat center / contain; transform: rotate(14deg); transform-origin: 70% 30%;
  filter: drop-shadow(1px 2px 2px rgba(0,0,0,.3)); animation: arrmada-poisson-colle 4s ease-in-out infinite; }
@keyframes arrmada-poisson-colle { 0%, 100% { transform: rotate(14deg); } 50% { transform: rotate(8deg); } }
ak-drawer::before { content: ""; position: fixed; z-index: 0; pointer-events: none; right: 0; bottom: 12vh; width: 150px; height: 50px;
  background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='150' height='50' viewBox='0 0 150 50'%3E %3Cg fill='%23fb923c' fill-opacity='.85'%3E %3Cpath d='M70 18 C64 8 46 8 40 18 C46 28 64 28 70 18 Z M38 18 L30 11 L32 18 L30 25 Z'/%3E %3Cpath d='M140 30 C134 20 116 20 110 30 C116 40 134 40 140 30 Z M108 30 L100 23 L102 30 L100 37 Z'/%3E %3Cpath d='M106 12 C101 5 88 5 84 12 C88 19 101 19 106 12 Z M82 12 L76 7 L78 12 L76 17 Z'/%3E%3C/g%3E %3Cg fill='%23fff'%3E%3Ccircle cx='65' cy='16' r='1.6'/%3E%3Ccircle cx='135' cy='28' r='1.6'/%3E%3Ccircle cx='102' cy='10.5' r='1.2'/%3E%3C/g%3E%3C/svg%3E") no-repeat center / contain; transform: translate3d(200px, 0, 0); animation: arrmada-banc 38s linear infinite 2s; }
@keyframes arrmada-banc { 0% { transform: translate3d(200px, 0, 0); } 15% { transform: translate3d(calc(-50vw + 75px), -12px, 0); }
  30% { transform: translate3d(calc(-100vw - 60px), 6px, 0); } 100% { transform: translate3d(calc(-100vw - 60px), 6px, 0); } }
@media (prefers-reduced-motion: reduce) { .pf-c-login__main::after, ak-drawer::before { animation: none; } }
ak-drawer::after { content: ""; position: fixed; z-index: 0; pointer-events: none; left: 7vw; bottom: 0; width: 60px; height: 240px;
  background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='60' height='240' viewBox='0 0 60 240'%3E%3Cg fill='none' stroke='%237dd3fc' stroke-opacity='.75' stroke-width='1.5'%3E %3Ccircle cx='20' cy='220' r='5'/%3E%3Ccircle cx='34' cy='180' r='3.5'/%3E%3Ccircle cx='16' cy='140' r='6'/%3E%3Ccircle cx='40' cy='100' r='3'/%3E%3Ccircle cx='24' cy='60' r='4.5'/%3E%3Ccircle cx='36' cy='20' r='2.5'/%3E%3C/g%3E%3C/svg%3E") no-repeat center / contain; transform: translate3d(0, 240px, 0); animation: arrmada-bulles 16s linear infinite; }
@keyframes arrmada-bulles { 0% { transform: translate3d(0, 240px, 0); opacity: 0; } 10% { opacity: 1; } 50% { transform: translate3d(14px, calc(-50vh + 120px), 0); }
  90% { opacity: 1; } 100% { transform: translate3d(-6px, -100vh, 0); opacity: 0; } }
@media (prefers-reduced-motion: reduce) { ak-drawer::after { animation: none; opacity: 0; } }
THEME_EOF
    return 0
  fi
  case "$1" in
    brume) cat <<'THEME_EOF'
/* ArrMada-theme:brume : clair, brume marine et lanterne */
html, body, :host { --ak-accent: #b4690a; }
body {
  background: radial-gradient(1100px 520px at 12% -5%, #fbfdfd 0%, rgba(251,253,253,0) 62%),
              radial-gradient(900px 520px at 100% 100%, #f3d9ac 0%, rgba(243,217,172,0) 58%),
              linear-gradient(165deg, #e8eeee 0%, #cfdede 100%) fixed !important;
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif;
}
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(250, 253, 253, 0.94) !important;
  --ak-c-login__main--Color: #0e2b33 !important;
  --ak-c-login__main--BoxShadow: 0 1px 0 rgba(255,255,255,.8) inset, 0 24px 60px -24px rgba(14,43,51,.35), 0 2px 8px rgba(14,43,51,.08) !important;
  --pf-global--Color--100: #0e2b33; --pf-global--Color--200: #3d5b63; --pf-global--Color--300: #5f7a80;
  --pf-global--BackgroundColor--100: #ffffff; --pf-global--BackgroundColor--200: #eef4f4;
  --pf-global--BorderColor--100: #c4d4d6; --pf-global--BorderColor--200: #d8e4e5;
  --pf-global--primary-color--100: #d98a1e; --pf-global--primary-color--200: #b4690a;
  --pf-global--active-color--100: #b4690a; --pf-global--link--Color: #8a4f06; --pf-global--link--Color--hover: #5f3503;
  --pf-global--danger-color--100: #b5341f;
  border-radius: 24px !important; overflow: hidden;
  border: 1px solid rgba(196, 212, 214, .9);
  backdrop-filter: blur(10px);
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; }
.pf-c-title, h1 { font-family: ui-serif, "Iowan Old Style", "Palatino Linotype", Georgia, serif; letter-spacing: -.01em; font-weight: 600; }
.pf-c-form-control { border-radius: 12px !important; min-height: 46px; background: #fff; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { --pf-c-form-control--focus--BorderBottomColor: #d98a1e; outline: 2px solid rgba(217,138,30,.45); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #d98a1e !important; color: #0e2b33 !important; border-radius: 12px !important; min-height: 46px; font-weight: 650; border: 0 !important; box-shadow: 0 6px 16px -8px rgba(181,105,10,.7); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #c97a12 !important; }
.pf-c-button.pf-m-secondary { border-radius: 12px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #1d4350 !important; }
THEME_EOF
    ;;
    lanterne) cat <<'THEME_EOF'
/* ArrMada-theme:lanterne : sombre, verre fumé et lueur de lanterne */
html, body, :host { --ak-accent: #f2ae48; }
body {
  background: radial-gradient(900px 480px at 50% -8%, rgba(242,174,72,.22) 0%, rgba(242,174,72,0) 62%),
              radial-gradient(700px 500px at 0% 100%, rgba(40,110,120,.28) 0%, rgba(40,110,120,0) 60%),
              #0a1b21 !important;
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif;
}
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(15, 38, 46, 0.82) !important;
  --ak-c-login__main--Color: #e8f1f1 !important;
  --ak-c-login__main--BoxShadow: 0 0 0 1px rgba(242,174,72,.18), 0 30px 80px -30px rgba(0,0,0,.8), 0 0 60px -30px rgba(242,174,72,.45) !important;
  --pf-global--Color--100: #e8f1f1; --pf-global--Color--200: #b4c9cc; --pf-global--Color--300: #8ca6aa;
  --pf-global--BackgroundColor--100: #0f262e; --pf-global--BackgroundColor--200: #14333c;
  --pf-global--BorderColor--100: #2d4f58; --pf-global--BorderColor--200: #22414a;
  --pf-global--primary-color--100: #f2ae48; --pf-global--primary-color--200: #ffc56e;
  --pf-global--active-color--100: #f2ae48; --pf-global--link--Color: #ffc56e; --pf-global--link--Color--hover: #ffe0a8;
  --pf-global--danger-color--100: #ff7a66;
  border-radius: 24px !important; overflow: hidden;
  backdrop-filter: blur(14px) saturate(1.2);
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; }
.pf-c-title, h1 { font-family: ui-serif, "Iowan Old Style", "Palatino Linotype", Georgia, serif; letter-spacing: -.01em; font-weight: 600; color: #fff3dc; }
.pf-c-form-control { border-radius: 12px !important; min-height: 46px; background: rgba(8, 24, 30, .7) !important; color: #e8f1f1 !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(242,174,72,.6); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #f2ae48 !important; color: #1b1203 !important; border-radius: 12px !important; min-height: 46px; font-weight: 650; border: 0 !important; box-shadow: 0 8px 24px -10px rgba(242,174,72,.8); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #ffc56e !important; }
.pf-c-button.pf-m-secondary { border-radius: 12px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #b4c9cc !important; }
THEME_EOF
    ;;
    minuit) cat <<'THEME_EOF'
/* ArrMada-theme:minuit : sombre, bleu nuit et violet doux */
html, body, :host { --ak-accent: #a99bff; }
body {
  background: radial-gradient(900px 520px at 80% -10%, rgba(120,100,255,.28) 0%, rgba(120,100,255,0) 60%), radial-gradient(700px 500px at 0% 100%, rgba(40,90,200,.25) 0%, rgba(40,90,200,0) 60%), #0b0d1f !important;
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif;
}
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(20,22,48,.82) !important;
  --ak-c-login__main--Color: #ecebff !important;
  --ak-c-login__main--BoxShadow: 0 0 0 1px rgba(169,155,255,.2), 0 30px 80px -30px rgba(0,0,0,.85), 0 0 70px -34px rgba(120,100,255,.6) !important;
  --pf-global--Color--100: #ecebff; --pf-global--Color--200: #b9b7e0; --pf-global--Color--300: #8e8bb8;
  --pf-global--BackgroundColor--100: #14163a; --pf-global--BackgroundColor--200: #1b1e48;
  --pf-global--BorderColor--100: #34386e; --pf-global--BorderColor--200: #272a58;
  --pf-global--primary-color--100: #a99bff; --pf-global--primary-color--200: #c2b8ff;
  --pf-global--active-color--100: #a99bff; --pf-global--link--Color: #c2b8ff; --pf-global--link--Color--hover: #e0daff;
  --pf-global--danger-color--100: #ff7d8f;
  border-radius: 24px !important; overflow: hidden;
  backdrop-filter: blur(14px);
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; }
.pf-c-title, h1 {  font-weight: 650; letter-spacing: -.01em; color: #ffffff; }
.pf-c-form-control { border-radius: 12px !important; min-height: 46px; background: rgba(10,12,34,.7) !important; color: #ecebff !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(169,155,255,.65); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #a99bff !important; color: #12102b !important; border-radius: 12px !important; min-height: 46px; font-weight: 650; border: 0 !important; box-shadow: 0 8px 24px -10px rgba(169,155,255,.8); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #c2b8ff !important; }
.pf-c-button.pf-m-secondary { border-radius: 12px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #b9b7e0 !important; }
THEME_EOF
    ;;
    braise) cat <<'THEME_EOF'
/* ArrMada-theme:braise : sombre, charbon et braise orange */
html, body, :host { --ak-accent: #ff8a3d; }
body {
  background: radial-gradient(900px 480px at 50% 115%, rgba(255,110,40,.32) 0%, rgba(255,110,40,0) 62%), radial-gradient(600px 400px at 100% 0%, rgba(190,50,30,.22) 0%, rgba(190,50,30,0) 60%), #140f0e !important;
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif;
}
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(33,25,23,.86) !important;
  --ak-c-login__main--Color: #f6ece6 !important;
  --ak-c-login__main--BoxShadow: 0 0 0 1px rgba(255,138,61,.2), 0 30px 80px -30px rgba(0,0,0,.85), 0 0 60px -34px rgba(255,110,40,.6) !important;
  --pf-global--Color--100: #f6ece6; --pf-global--Color--200: #cdb9ae; --pf-global--Color--300: #a08e84;
  --pf-global--BackgroundColor--100: #2a201d; --pf-global--BackgroundColor--200: #332723;
  --pf-global--BorderColor--100: #5a443b; --pf-global--BorderColor--200: #44332d;
  --pf-global--primary-color--100: #ff8a3d; --pf-global--primary-color--200: #ffa566;
  --pf-global--active-color--100: #ff8a3d; --pf-global--link--Color: #ffa566; --pf-global--link--Color--hover: #ffc79c;
  --pf-global--danger-color--100: #ff7a66;
  border-radius: 20px !important; overflow: hidden;
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; }
.pf-c-title, h1 { font-family: ui-serif, "Iowan Old Style", "Palatino Linotype", Georgia, serif; font-weight: 600; letter-spacing: -.01em; color: #fff1e4; }
.pf-c-form-control { border-radius: 10px !important; min-height: 46px; background: rgba(20,15,14,.75) !important; color: #f6ece6 !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(255,138,61,.65); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #ff8a3d !important; color: #1d0c02 !important; border-radius: 10px !important; min-height: 46px; font-weight: 650; border: 0 !important; box-shadow: 0 8px 22px -10px rgba(255,110,40,.8); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #ffa566 !important; }
.pf-c-button.pf-m-secondary { border-radius: 10px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #cdb9ae !important; }
THEME_EOF
    ;;
    foret) cat <<'THEME_EOF'
/* ArrMada-theme:foret : sombre, vert mousse et menthe */
html, body, :host { --ak-accent: #5fd4a4; }
body {
  background: radial-gradient(900px 520px at 20% -10%, rgba(70,190,140,.24) 0%, rgba(70,190,140,0) 60%), radial-gradient(700px 480px at 100% 100%, rgba(40,100,70,.3) 0%, rgba(40,100,70,0) 60%), #0a1511 !important;
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif;
}
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(16,32,26,.84) !important;
  --ak-c-login__main--Color: #e8f5ee !important;
  --ak-c-login__main--BoxShadow: 0 0 0 1px rgba(95,212,164,.18), 0 30px 80px -30px rgba(0,0,0,.85), 0 0 60px -34px rgba(95,212,164,.5) !important;
  --pf-global--Color--100: #e8f5ee; --pf-global--Color--200: #b3cfc2; --pf-global--Color--300: #86a597;
  --pf-global--BackgroundColor--100: #122820; --pf-global--BackgroundColor--200: #183329;
  --pf-global--BorderColor--100: #2f5748; --pf-global--BorderColor--200: #24443a;
  --pf-global--primary-color--100: #5fd4a4; --pf-global--primary-color--200: #86e6c0;
  --pf-global--active-color--100: #5fd4a4; --pf-global--link--Color: #86e6c0; --pf-global--link--Color--hover: #b4f3da;
  --pf-global--danger-color--100: #ff8a7a;
  border-radius: 22px !important; overflow: hidden;
  backdrop-filter: blur(12px);
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; }
.pf-c-title, h1 { font-family: ui-serif, "Iowan Old Style", "Palatino Linotype", Georgia, serif; font-weight: 600; letter-spacing: -.01em; color: #f2fff8; }
.pf-c-form-control { border-radius: 12px !important; min-height: 46px; background: rgba(8,20,15,.72) !important; color: #e8f5ee !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(95,212,164,.6); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #5fd4a4 !important; color: #04170f !important; border-radius: 12px !important; min-height: 46px; font-weight: 650; border: 0 !important; box-shadow: 0 8px 22px -10px rgba(95,212,164,.7); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #86e6c0 !important; }
.pf-c-button.pf-m-secondary { border-radius: 12px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #b3cfc2 !important; }
THEME_EOF
    ;;
    oled) cat <<'THEME_EOF'
/* ArrMada-theme:oled : noir profond, blanc cassé, sans couleur */
html, body, :host { --ak-accent: #f2f2f2; }
body {
  background: #000000 !important;
  font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif;
}
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: #0e0e0f !important;
  --ak-c-login__main--Color: #f2f2f2 !important;
  --ak-c-login__main--BoxShadow: 0 0 0 1px #2a2a2f, 0 30px 80px -30px rgba(255,255,255,.08) !important;
  --pf-global--Color--100: #f2f2f2; --pf-global--Color--200: #b4b4b8; --pf-global--Color--300: #86868c;
  --pf-global--BackgroundColor--100: #161618; --pf-global--BackgroundColor--200: #1d1d20;
  --pf-global--BorderColor--100: #3a3a40; --pf-global--BorderColor--200: #2a2a2f;
  --pf-global--primary-color--100: #f2f2f2; --pf-global--primary-color--200: #ffffff;
  --pf-global--active-color--100: #f2f2f2; --pf-global--link--Color: #d8d8dc; --pf-global--link--Color--hover: #ffffff;
  --pf-global--danger-color--100: #ff6b5e;
  border-radius: 18px !important; overflow: hidden;
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; }
.pf-c-title, h1 {  font-weight: 650; letter-spacing: -.01em; color: #ffffff; }
.pf-c-form-control { border-radius: 12px !important; min-height: 46px; background: #000000 !important; color: #f2f2f2 !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(255,255,255,.6); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #f2f2f2 !important; color: #0a0a0a !important; border-radius: 12px !important; min-height: 46px; font-weight: 650; border: 0 !important; box-shadow: none; }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #ffffff !important; }
.pf-c-button.pf-m-secondary { border-radius: 12px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #9a9aa0 !important; }
THEME_EOF
    ;;
    epure) cat <<'THEME_EOF'
/* ArrMada-theme:epure : sobre et neutre, une seule couleur d'accent */
html, body, :host { --ak-accent: #2f5bea; }
body { background: #f4f5f7 !important; font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif; }
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: #ffffff !important;
  --ak-c-login__main--Color: #14161a !important;
  --ak-c-login__main--BoxShadow: 0 1px 2px rgba(20,22,26,.06), 0 12px 32px -12px rgba(20,22,26,.18) !important;
  --pf-global--Color--100: #14161a; --pf-global--Color--200: #4a505a; --pf-global--Color--300: #6b7280;
  --pf-global--BackgroundColor--100: #ffffff; --pf-global--BackgroundColor--200: #f4f5f7;
  --pf-global--BorderColor--100: #cfd4dc; --pf-global--BorderColor--200: #e3e6eb;
  --pf-global--primary-color--100: #2f5bea; --pf-global--primary-color--200: #1f43c0;
  --pf-global--active-color--100: #2f5bea; --pf-global--link--Color: #1f43c0; --pf-global--link--Color--hover: #14308a;
  --pf-global--danger-color--100: #c0301f;
  border-radius: 16px !important; overflow: hidden; border: 1px solid #e3e6eb;
}
.pf-c-login__main-header { padding-bottom: 4px !important; }
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 56px !important; width: auto !important; }
.pf-c-title, h1 { font-weight: 650; letter-spacing: -.015em; }
.pf-c-form-control { border-radius: 10px !important; min-height: 44px; background: #fff; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(47,91,234,.45); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: #2f5bea !important; color: #ffffff !important; border-radius: 10px !important; min-height: 44px; font-weight: 600; border: 0 !important; }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #1f43c0 !important; }
.pf-c-button.pf-m-secondary { border-radius: 10px !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #4a505a !important; }
THEME_EOF
    ;;
    aurore) cat <<'THEME_EOF'
/* ArrMada-theme:aurore : sombre, aurore boréale en mouvement, verre dépoli */
html, body, :host { --ak-accent: #5eead4; }
html { background: #060a14 !important; }
body { background: #060a14 !important; font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif; }
body::before, body::after { content: ""; position: fixed; pointer-events: none; z-index: 0; will-change: transform; }
body::before { inset: -25%; filter: blur(60px) saturate(1.35); opacity: 1; animation: arrmada-aurore 26s ease-in-out infinite alternate;
  background: radial-gradient(38% 28% at 28% 32%, rgba(45,212,191,.85) 0%, rgba(45,212,191,0) 70%),
              radial-gradient(34% 26% at 70% 24%, rgba(139,92,246,.80) 0%, rgba(139,92,246,0) 70%),
              radial-gradient(40% 30% at 58% 70%, rgba(34,197,94,.50) 0%, rgba(34,197,94,0) 70%),
              radial-gradient(30% 24% at 18% 78%, rgba(56,189,248,.55) 0%, rgba(56,189,248,0) 70%) !important; }
body::after { inset: 0; opacity: .7;
  background: radial-gradient(1px 1px at 12% 18%, #fff 50%, transparent 51%), radial-gradient(1px 1px at 82% 12%, #fff 50%, transparent 51%),
              radial-gradient(1.5px 1.5px at 64% 38%, #dff 50%, transparent 51%), radial-gradient(1px 1px at 33% 62%, #fff 50%, transparent 51%),
              radial-gradient(1px 1px at 91% 72%, #fff 50%, transparent 51%), radial-gradient(1.5px 1.5px at 7% 88%, #eef 50%, transparent 51%),
              radial-gradient(1px 1px at 47% 8%, #fff 50%, transparent 51%), radial-gradient(1px 1px at 74% 91%, #fff 50%, transparent 51%),
              linear-gradient(180deg, rgba(6,10,20,0) 55%, rgba(6,10,20,.75) 100%) !important;
  background-size: 640px 520px, 700px 560px, 900px 700px, 560px 600px, 820px 640px, 760px 580px, 680px 720px, 600px 540px, 100% 100% !important; }
@keyframes arrmada-aurore { 0% { transform: translate3d(-4%, -2%, 0) rotate(-4deg) scale(1); } 50% { transform: translate3d(3%, 2%, 0) rotate(3deg) scale(1.08); } 100% { transform: translate3d(-2%, 4%, 0) rotate(-1deg) scale(1.02); } }
@media (prefers-reduced-motion: reduce) { body::before { animation: none; } }
ak-flow-executor { position: relative; z-index: 1; }
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(13, 18, 34, .52) !important;
  --ak-c-login__main--Color: #eef2ff !important;
  --ak-c-login__main--BoxShadow: inset 0 1px 0 rgba(255,255,255,.10), 0 0 0 1px rgba(255,255,255,.08), 0 40px 100px -40px rgba(0,0,0,.9), 0 0 80px -40px rgba(94,234,212,.45) !important;
  --pf-global--Color--100: #eef2ff; --pf-global--Color--200: #b8c2dc; --pf-global--Color--300: #8a95b3;
  --pf-global--BackgroundColor--100: rgba(10,14,28,.6); --pf-global--BackgroundColor--200: rgba(20,26,48,.6);
  --pf-global--BorderColor--100: rgba(255,255,255,.14); --pf-global--BorderColor--200: rgba(255,255,255,.08);
  --pf-global--primary-color--100: #5eead4; --pf-global--primary-color--200: #a78bfa;
  --pf-global--active-color--100: #5eead4; --pf-global--link--Color: #99f6e4; --pf-global--link--Color--hover: #ccfbf1;
  --pf-global--danger-color--100: #fb7185;
  border-radius: 28px !important; overflow: hidden; backdrop-filter: blur(22px) saturate(1.4); -webkit-backdrop-filter: blur(22px) saturate(1.4);
}
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 76px !important; width: auto !important; filter: drop-shadow(0 6px 18px rgba(0,0,0,.45)); }
.pf-c-title, h1 { font-weight: 700; letter-spacing: -.02em; color: #ffffff !important; }
label, .pf-c-form__label-text { color: #c7d0ea !important; font-weight: 600; }
.pf-c-form-control { border-radius: 14px !important; min-height: 48px; background: rgba(6,10,22,.55) !important; color: #eef2ff !important; border: 1px solid rgba(255,255,255,.12) !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(94,234,212,.55); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: linear-gradient(120deg, #5eead4 0%, #60a5fa 50%, #a78bfa 100%) !important; color: #0b1020 !important; border-radius: 14px !important; min-height: 48px; font-weight: 700; border: 0 !important; box-shadow: 0 10px 30px -12px rgba(94,234,212,.8); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { filter: brightness(1.08); }
.pf-c-button.pf-m-secondary { border-radius: 14px !important; background: rgba(255,255,255,.04) !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #94a3c4 !important; }
THEME_EOF
    ;;
    neige) cat <<'THEME_EOF'
/* ArrMada-theme:neige : nuit d'hiver, neige qui tombe, verre givré */
html, body, :host { --ak-accent: #93c5fd; }
html { background: #0a1428 !important; }
body { background: #0a1428 !important; font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif; }
html::before, body::before, body::after, html::after { content: ""; position: fixed; pointer-events: none; will-change: transform; }
body::before { inset: 0; z-index: 0; background: radial-gradient(70% 45% at 50% 110%, rgba(191,219,254,.35) 0%, rgba(191,219,254,0) 70%),
  radial-gradient(50% 35% at 85% 0%, rgba(129,140,248,.30) 0%, rgba(129,140,248,0) 70%),
  linear-gradient(180deg, #071023 0%, #0c1d3d 60%, #1b335c 100%) !important; }
html::before { left: 0; right: 0; top: -400px; height: calc(100% + 400px); z-index: 0; opacity: .8; background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='400' height='400'%3E%3Cg fill='%23fff'%3E%3Ccircle cx='130' cy='60' r='1.1' fill-opacity='0.38'/%3E%3Ccircle cx='214' cy='146' r='0.6' fill-opacity='0.53'/%3E%3Ccircle cx='15' cy='173' r='0.7' fill-opacity='0.38'/%3E%3Ccircle cx='170' cy='331' r='0.7' fill-opacity='0.43'/%3E%3Ccircle cx='251' cy='379' r='1.1' fill-opacity='0.49'/%3E%3Ccircle cx='391' cy='19' r='1.3' fill-opacity='0.45'/%3E%3Ccircle cx='58' cy='47' r='0.8' fill-opacity='0.64'/%3E%3Ccircle cx='72' cy='233' r='1.1' fill-opacity='0.48'/%3E%3Ccircle cx='219' cy='25' r='0.6' fill-opacity='0.42'/%3E%3Ccircle cx='272' cy='171' r='0.9' fill-opacity='0.55'/%3E%3Ccircle cx='181' cy='120' r='1.2' fill-opacity='0.59'/%3E%3Ccircle cx='98' cy='230' r='1.0' fill-opacity='0.66'/%3E%3Ccircle cx='292' cy='115' r='1.4' fill-opacity='0.39'/%3E%3Ccircle cx='167' cy='303' r='0.7' fill-opacity='0.52'/%3E%3Ccircle cx='16' cy='267' r='1.2' fill-opacity='0.55'/%3E%3Ccircle cx='350' cy='125' r='1.2' fill-opacity='0.56'/%3E%3Ccircle cx='232' cy='182' r='1.3' fill-opacity='0.68'/%3E%3Ccircle cx='190' cy='266' r='0.6' fill-opacity='0.60'/%3E%3Ccircle cx='259' cy='397' r='1.3' fill-opacity='0.45'/%3E%3Ccircle cx='154' cy='267' r='0.6' fill-opacity='0.51'/%3E%3Ccircle cx='67' cy='47' r='0.6' fill-opacity='0.62'/%3E%3Ccircle cx='52' cy='99' r='0.9' fill-opacity='0.65'/%3E%3Ccircle cx='32' cy='180' r='1.0' fill-opacity='0.66'/%3E%3Ccircle cx='328' cy='346' r='0.8' fill-opacity='0.50'/%3E%3Ccircle cx='144' cy='354' r='1.4' fill-opacity='0.40'/%3E%3Ccircle cx='70' cy='93' r='0.8' fill-opacity='0.52'/%3E%3Ccircle cx='236' cy='105' r='0.6' fill-opacity='0.50'/%3E%3Ccircle cx='148' cy='227' r='1.4' fill-opacity='0.59'/%3E%3Ccircle cx='206' cy='247' r='1.1' fill-opacity='0.37'/%3E%3Ccircle cx='360' cy='312' r='1.3' fill-opacity='0.63'/%3E%3Ccircle cx='157' cy='160' r='0.7' fill-opacity='0.57'/%3E%3Ccircle cx='25' cy='27' r='0.8' fill-opacity='0.41'/%3E%3Ccircle cx='136' cy='21' r='0.6' fill-opacity='0.40'/%3E%3Ccircle cx='41' cy='145' r='0.6' fill-opacity='0.66'/%3E%3Ccircle cx='246' cy='59' r='0.8' fill-opacity='0.47'/%3E%3Ccircle cx='146' cy='49' r='1.3' fill-opacity='0.70'/%3E%3Ccircle cx='186' cy='194' r='0.7' fill-opacity='0.39'/%3E%3Ccircle cx='137' cy='106' r='1.3' fill-opacity='0.41'/%3E%3Ccircle cx='9' cy='380' r='1.0' fill-opacity='0.40'/%3E%3Ccircle cx='217' cy='11' r='1.0' fill-opacity='0.69'/%3E%3Ccircle cx='345' cy='278' r='0.8' fill-opacity='0.48'/%3E%3Ccircle cx='67' cy='309' r='1.0' fill-opacity='0.62'/%3E%3Ccircle cx='132' cy='89' r='1.2' fill-opacity='0.69'/%3E%3Ccircle cx='341' cy='322' r='1.3' fill-opacity='0.61'/%3E%3Ccircle cx='91' cy='207' r='0.9' fill-opacity='0.36'/%3E%3Ccircle cx='11' cy='112' r='0.8' fill-opacity='0.59'/%3E%3Ccircle cx='383' cy='179' r='1.3' fill-opacity='0.70'/%3E%3Ccircle cx='382' cy='146' r='0.8' fill-opacity='0.43'/%3E%3Ccircle cx='79' cy='82' r='1.1' fill-opacity='0.67'/%3E%3Ccircle cx='336' cy='192' r='1.1' fill-opacity='0.63'/%3E%3Ccircle cx='34' cy='264' r='1.3' fill-opacity='0.62'/%3E%3Ccircle cx='300' cy='191' r='0.7' fill-opacity='0.63'/%3E%3Ccircle cx='133' cy='320' r='1.4' fill-opacity='0.49'/%3E%3Ccircle cx='161' cy='379' r='1.2' fill-opacity='0.41'/%3E%3Ccircle cx='51' cy='60' r='1.3' fill-opacity='0.63'/%3E%3Ccircle cx='58' cy='331' r='1.4' fill-opacity='0.58'/%3E%3Ccircle cx='140' cy='219' r='0.7' fill-opacity='0.35'/%3E%3Ccircle cx='388' cy='260' r='1.0' fill-opacity='0.68'/%3E%3Ccircle cx='174' cy='349' r='1.3' fill-opacity='0.42'/%3E%3Ccircle cx='101' cy='117' r='0.8' fill-opacity='0.56'/%3E%3Ccircle cx='104' cy='168' r='0.7' fill-opacity='0.67'/%3E%3Ccircle cx='142' cy='183' r='1.1' fill-opacity='0.67'/%3E%3Ccircle cx='168' cy='367' r='1.0' fill-opacity='0.54'/%3E%3Ccircle cx='209' cy='7' r='1.0' fill-opacity='0.41'/%3E%3Ccircle cx='2' cy='320' r='0.7' fill-opacity='0.52'/%3E%3Ccircle cx='290' cy='223' r='0.9' fill-opacity='0.53'/%3E%3Ccircle cx='222' cy='314' r='0.7' fill-opacity='0.55'/%3E%3Ccircle cx='99' cy='111' r='1.2' fill-opacity='0.53'/%3E%3Ccircle cx='225' cy='304' r='1.3' fill-opacity='0.51'/%3E%3Ccircle cx='245' cy='202' r='1.0' fill-opacity='0.59'/%3E%3C/g%3E%3C/svg%3E") repeat !important; animation: arrmada-neige-loin 28s linear infinite; }
body::after { left: 0; right: 0; top: -500px; height: calc(100% + 500px); z-index: 0; background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='500' height='500'%3E%3Cg fill='%23fff'%3E%3Ccircle cx='226' cy='267' r='2.0' fill-opacity='0.88'/%3E%3Ccircle cx='350' cy='438' r='2.5' fill-opacity='0.64'/%3E%3Ccircle cx='280' cy='472' r='2.4' fill-opacity='0.60'/%3E%3Ccircle cx='61' cy='221' r='1.5' fill-opacity='0.63'/%3E%3Ccircle cx='37' cy='335' r='2.3' fill-opacity='0.86'/%3E%3Ccircle cx='77' cy='358' r='2.2' fill-opacity='0.60'/%3E%3Ccircle cx='441' cy='484' r='1.7' fill-opacity='0.88'/%3E%3Ccircle cx='199' cy='244' r='2.6' fill-opacity='0.84'/%3E%3Ccircle cx='81' cy='216' r='2.0' fill-opacity='0.67'/%3E%3Ccircle cx='98' cy='159' r='2.3' fill-opacity='0.56'/%3E%3Ccircle cx='277' cy='220' r='1.4' fill-opacity='0.67'/%3E%3Ccircle cx='312' cy='256' r='1.5' fill-opacity='0.89'/%3E%3Ccircle cx='394' cy='486' r='1.5' fill-opacity='0.64'/%3E%3Ccircle cx='20' cy='389' r='1.7' fill-opacity='0.60'/%3E%3Ccircle cx='211' cy='456' r='2.4' fill-opacity='0.64'/%3E%3Ccircle cx='75' cy='460' r='2.1' fill-opacity='0.80'/%3E%3Ccircle cx='45' cy='29' r='2.2' fill-opacity='0.70'/%3E%3Ccircle cx='36' cy='469' r='2.2' fill-opacity='0.83'/%3E%3Ccircle cx='42' cy='428' r='1.5' fill-opacity='0.85'/%3E%3Ccircle cx='227' cy='170' r='2.1' fill-opacity='0.87'/%3E%3Ccircle cx='134' cy='65' r='2.0' fill-opacity='0.63'/%3E%3Ccircle cx='55' cy='81' r='1.5' fill-opacity='0.62'/%3E%3Ccircle cx='156' cy='153' r='2.3' fill-opacity='0.65'/%3E%3Ccircle cx='250' cy='89' r='1.8' fill-opacity='0.56'/%3E%3Ccircle cx='125' cy='8' r='2.3' fill-opacity='0.74'/%3E%3Ccircle cx='95' cy='237' r='2.5' fill-opacity='0.59'/%3E%3Ccircle cx='409' cy='216' r='2.0' fill-opacity='0.84'/%3E%3Ccircle cx='197' cy='253' r='2.2' fill-opacity='0.89'/%3E%3C/g%3E%3C/svg%3E") repeat !important; animation: arrmada-neige-moyen 16s linear infinite; }
html::after { left: -40px; right: -40px; top: -600px; height: calc(100% + 600px); z-index: 2; opacity: .75; filter: blur(1.5px); background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='600' height='600'%3E%3Cg fill='%23fff'%3E%3Ccircle cx='206' cy='499' r='4.8' fill-opacity='0.72'/%3E%3Ccircle cx='243' cy='209' r='3.1' fill-opacity='0.55'/%3E%3Ccircle cx='42' cy='445' r='3.6' fill-opacity='0.56'/%3E%3Ccircle cx='51' cy='505' r='5.2' fill-opacity='0.73'/%3E%3Ccircle cx='169' cy='145' r='3.7' fill-opacity='0.66'/%3E%3Ccircle cx='95' cy='267' r='3.7' fill-opacity='0.84'/%3E%3Ccircle cx='584' cy='328' r='3.6' fill-opacity='0.84'/%3E%3Ccircle cx='186' cy='214' r='3.0' fill-opacity='0.63'/%3E%3Ccircle cx='285' cy='302' r='3.5' fill-opacity='0.68'/%3E%3C/g%3E%3C/svg%3E") repeat !important; animation: arrmada-neige-pres 10s linear infinite; }
@keyframes arrmada-neige-loin { from { transform: translate3d(0, 0, 0); } to { transform: translate3d(-40px, 400px, 0); } }
@keyframes arrmada-neige-moyen { from { transform: translate3d(0, 0, 0); } to { transform: translate3d(30px, 500px, 0); } }
@keyframes arrmada-neige-pres { from { transform: translate3d(0, 0, 0); } 50% { transform: translate3d(25px, 300px, 0); } to { transform: translate3d(0, 600px, 0); } }
@media (prefers-reduced-motion: reduce) { html::before, body::after, html::after { animation: none; } }
ak-flow-executor { position: relative; z-index: 1; }
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(226, 236, 255, .14) !important;
  --ak-c-login__main--Color: #f1f5ff !important;
  --ak-c-login__main--BoxShadow: inset 0 1px 0 rgba(255,255,255,.25), 0 0 0 1px rgba(255,255,255,.16), 0 40px 100px -40px rgba(0,0,0,.85), 0 0 80px -30px rgba(147,197,253,.5) !important;
  --pf-global--Color--100: #f1f5ff; --pf-global--Color--200: #c7d4ee; --pf-global--Color--300: #9aaccf;
  --pf-global--BackgroundColor--100: rgba(8,16,36,.55); --pf-global--BackgroundColor--200: rgba(20,34,64,.55);
  --pf-global--BorderColor--100: rgba(255,255,255,.2); --pf-global--BorderColor--200: rgba(255,255,255,.1);
  --pf-global--primary-color--100: #93c5fd; --pf-global--primary-color--200: #bfdbfe;
  --pf-global--active-color--100: #93c5fd; --pf-global--link--Color: #bfdbfe; --pf-global--link--Color--hover: #e0ecff;
  --pf-global--danger-color--100: #fca5a5;
  border-radius: 28px !important; overflow: hidden; backdrop-filter: blur(18px) saturate(1.3); -webkit-backdrop-filter: blur(18px) saturate(1.3);
}
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 76px !important; width: auto !important; filter: drop-shadow(0 6px 18px rgba(0,0,0,.45)); }
.pf-c-title, h1 { font-weight: 700; letter-spacing: -.02em; color: #ffffff !important; }
label, .pf-c-form__label-text { color: #d6e2fa !important; font-weight: 600; }
.pf-c-form-control { border-radius: 14px !important; min-height: 48px; background: rgba(6,14,32,.55) !important; color: #f1f5ff !important; border: 1px solid rgba(255,255,255,.18) !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(147,197,253,.6); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: linear-gradient(120deg, #e0f2fe 0%, #93c5fd 55%, #a5b4fc 100%) !important; color: #0b1530 !important; border-radius: 14px !important; min-height: 48px; font-weight: 700; border: 0 !important; box-shadow: 0 10px 30px -12px rgba(147,197,253,.85); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { filter: brightness(1.06); }
.pf-c-button.pf-m-secondary { border-radius: 14px !important; background: rgba(255,255,255,.06) !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #a9bad9 !important; }
/* Le traîneau du Père Noël passe de temps en temps au-dessus de la carte */
ak-drawer::before { content: ""; position: fixed; z-index: 0; pointer-events: none; left: 0; top: 6px; width: 200px; height: 51px;
  background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='260' height='66' viewBox='0 0 260 66'%3E %3Cg fill='%23e6eeff' stroke='%23e6eeff' stroke-linecap='round' stroke-linejoin='round'%3E %3Cpath d='M72 48 C110 46 140 41 230 40' stroke-width='1' fill='none' stroke-opacity='.8'/%3E %3Cpath d='M38 36 C70 30 110 34 140 37' stroke-width='.9' fill='none' stroke-opacity='.7'/%3E %3Ccircle cx='19' cy='36' r='10'/%3E %3Cpath d='M8 58 L12 40 H52 L58 47 H72 L69 58 Z'/%3E %3Cpath d='M2 62 H70 Q80 62 82 54' stroke-width='2.4' fill='none'/%3E %3Cpath d='M24 58 v4 M56 58 v4' stroke-width='2'/%3E %3Cellipse cx='34' cy='36' rx='9' ry='10'/%3E %3Ccircle cx='35' cy='24' r='5'/%3E %3Cpath d='M30 22 L40 21 L44 13 Z'/%3E%3Ccircle cx='45' cy='13' r='2'/%3E %3Cellipse cx='108' cy='40' rx='15' ry='6.5'/%3E %3Cpath d='M118 37 L126 25 L131 27 L123 41 Z'/%3E %3Cellipse cx='132' cy='25' rx='6.5' ry='3.6' transform='rotate(12 132 25)'/%3E %3Cpath d='M93 37 l-5 -4' stroke-width='2.4'/%3E %3Cpath d='M126 23 l-3 -10 M124.5 18 l-5 -2 M129 22 l2 -10 M130 17 l5 -2' stroke-width='1.8' fill='none'/%3E %3Cpath d='M117 43 l7 4 l4 -3 M114 44 l6 8 M99 43 l-8 3 l-4 -2 M102 44 l-6 8' stroke-width='2.6' fill='none'/%3E%3Cellipse cx='158' cy='40' rx='15' ry='6.5'/%3E %3Cpath d='M168 37 L176 25 L181 27 L173 41 Z'/%3E %3Cellipse cx='182' cy='25' rx='6.5' ry='3.6' transform='rotate(12 182 25)'/%3E %3Cpath d='M143 37 l-5 -4' stroke-width='2.4'/%3E %3Cpath d='M176 23 l-3 -10 M174.5 18 l-5 -2 M179 22 l2 -10 M180 17 l5 -2' stroke-width='1.8' fill='none'/%3E %3Cpath d='M167 43 l7 4 l4 -3 M164 44 l6 8 M149 43 l-8 3 l-4 -2 M152 44 l-6 8' stroke-width='2.6' fill='none'/%3E%3Cellipse cx='208' cy='40' rx='15' ry='6.5'/%3E %3Cpath d='M218 37 L226 25 L231 27 L223 41 Z'/%3E %3Cellipse cx='232' cy='25' rx='6.5' ry='3.6' transform='rotate(12 232 25)'/%3E %3Cpath d='M193 37 l-5 -4' stroke-width='2.4'/%3E %3Cpath d='M226 23 l-3 -10 M224.5 18 l-5 -2 M229 22 l2 -10 M230 17 l5 -2' stroke-width='1.8' fill='none'/%3E %3Cpath d='M217 43 l7 4 l4 -3 M214 44 l6 8 M199 43 l-8 3 l-4 -2 M202 44 l-6 8' stroke-width='2.6' fill='none'/%3E%3Ccircle cx='239' cy='27' r='2.4' fill='%23f87171' stroke='none'/%3E %3C/g%3E%3C/svg%3E") no-repeat center / contain; filter: drop-shadow(0 0 6px rgba(191,219,254,.55));
  transform: translate3d(-300px, 0, 0); animation: arrmada-traineau 45s linear infinite 3s; }
@keyframes arrmada-traineau { 0% { transform: translate3d(-240px, 14px, 0) rotate(-3deg); }
  12% { transform: translate3d(calc(50vw - 100px), 0, 0) rotate(-1deg); }
  24% { transform: translate3d(calc(100vw + 40px), -40px, 0) rotate(-5deg); } 100% { transform: translate3d(calc(100vw + 40px), -40px, 0); } }
@media (max-width: 600px) { ak-drawer::before { width: 150px; height: 38px; top: 2px; } }
@media (prefers-reduced-motion: reduce) { ak-drawer::before { animation: none; } }
THEME_EOF
    ;;
    citrouille) cat <<'THEME_EOF'
/* ArrMada-theme:citrouille : crépuscule d'automne, feuilles qui tombent, citrouilles qui luisent */
html, body, :host { --ak-accent: #fb923c; }
html { background: #160b1f !important; }
body { background: #160b1f !important; font-family: system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", sans-serif; }
html::before, body::before, body::after, html::after { content: ""; position: fixed; pointer-events: none; will-change: transform; }
body::before { inset: 0; z-index: 0; background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='600' height='110'%3E%3Cg transform='translate(70 90) scale(1.6)'%3E%3Cellipse cx='-9' cy='0' rx='12' ry='14' fill='%23c2410c'/%3E%3Cellipse cx='9' cy='0' rx='12' ry='14' fill='%23c2410c'/%3E%3Cellipse cx='0' cy='0' rx='13' ry='15' fill='%23ea580c'/%3E%3Cpath d='M-1-14q2-8 7-9' stroke='%233f6212' stroke-width='3' fill='none'/%3E%3Cpath d='M-9-3l4-5 4 5zM1-3l4-5 4 5zM-10 5q10 9 20 0l-3 2-3-2-4 3-4-3-3 2z' fill='%23fde047'/%3E%3C/g%3E%3Cg transform='translate(190 90) scale(1.0)'%3E%3Cellipse cx='-9' cy='0' rx='12' ry='14' fill='%23c2410c'/%3E%3Cellipse cx='9' cy='0' rx='12' ry='14' fill='%23c2410c'/%3E%3Cellipse cx='0' cy='0' rx='13' ry='15' fill='%23ea580c'/%3E%3Cpath d='M-1-14q2-8 7-9' stroke='%233f6212' stroke-width='3' fill='none'/%3E%3Cpath d='M-9-3l4-5 4 5zM1-3l4-5 4 5zM-10 5q10 9 20 0l-3 2-3-2-4 3-4-3-3 2z' fill='%23fde047'/%3E%3C/g%3E%3Cg transform='translate(470 90) scale(1.3)'%3E%3Cellipse cx='-9' cy='0' rx='12' ry='14' fill='%23c2410c'/%3E%3Cellipse cx='9' cy='0' rx='12' ry='14' fill='%23c2410c'/%3E%3Cellipse cx='0' cy='0' rx='13' ry='15' fill='%23ea580c'/%3E%3Cpath d='M-1-14q2-8 7-9' stroke='%233f6212' stroke-width='3' fill='none'/%3E%3Cpath d='M-9-3l4-5 4 5zM1-3l4-5 4 5zM-10 5q10 9 20 0l-3 2-3-2-4 3-4-3-3 2z' fill='%23fde047'/%3E%3C/g%3E%3C/svg%3E") repeat-x left bottom / 600px 110px,
  radial-gradient(circle 46px at 80% 18%, rgba(254,243,199,.95) 0%, rgba(254,243,199,.95) 92%, rgba(254,215,170,0) 100%),
  radial-gradient(circle 160px at 80% 18%, rgba(254,215,170,.28) 0%, rgba(254,215,170,0) 100%),
  radial-gradient(80% 40% at 50% 105%, rgba(249,115,22,.45) 0%, rgba(249,115,22,0) 70%),
  linear-gradient(180deg, #1a0b2e 0%, #3b1240 45%, #7c2d12 100%) !important; animation: arrmada-lueur 5s ease-in-out infinite alternate; }
html::before { left: 0; right: 0; top: -520px; height: calc(100% + 520px); z-index: 0; background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='520' height='520'%3E%3Cg fill-opacity='0.55'%3E%3Cg transform='translate(3 137) rotate(144) scale(0.53)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f97316'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(205 156) rotate(30) scale(0.69)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23dc2626'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(444 81) rotate(282) scale(0.77)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23dc2626'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(203 170) rotate(54) scale(0.80)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23dc2626'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(334 23) rotate(321) scale(0.75)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23b45309'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(382 422) rotate(189) scale(0.54)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23dc2626'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(296 423) rotate(247) scale(0.50)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23ea580c'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(44 22) rotate(345) scale(0.69)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23b45309'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(435 290) rotate(225) scale(0.69)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23ea580c'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(254 2) rotate(269) scale(0.74)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23dc2626'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(467 48) rotate(268) scale(0.66)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23b45309'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(131 39) rotate(263) scale(0.58)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23ea580c'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(120 338) rotate(304) scale(0.64)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f97316'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(249 356) rotate(222) scale(0.73)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23ea580c'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(40 77) rotate(268) scale(0.58)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f59e0b'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(323 69) rotate(175) scale(0.64)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f97316'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E") repeat !important; animation: arrmada-feuilles-loin 30s linear infinite; }
html::after { left: -80px; right: -80px; top: -700px; height: calc(100% + 700px); z-index: 2; opacity: .85; filter: blur(1px); background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='700' height='700'%3E%3Cg fill-opacity='0.9'%3E%3Cg transform='translate(485 473) rotate(186) scale(1.25)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23b45309'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(326 537) rotate(198) scale(1.60)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f59e0b'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(685 655) rotate(165) scale(1.11)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23dc2626'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(678 315) rotate(76) scale(1.23)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23ea580c'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(52 63) rotate(94) scale(1.47)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f59e0b'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3Cg transform='translate(93 574) rotate(319) scale(1.35)'%3E%3Cpath d='M0-14C7-10 10-3 8 5 6 11 2 14 0 16-2 14-6 11-8 5-10-3-7-10 0-14Z' fill='%23f59e0b'/%3E%3Cpath d='M0-12V16' stroke='%233b1d0a' stroke-opacity='.45' stroke-width='1'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E") repeat !important; animation: arrmada-feuilles-pres 14s linear infinite; }
@keyframes arrmada-feuilles-loin { from { transform: translate3d(0, 0, 0); } 50% { transform: translate3d(-40px, 260px, 0); } to { transform: translate3d(0, 520px, 0); } }
@keyframes arrmada-feuilles-pres { from { transform: translate3d(0, 0, 0) rotate(0deg); } 25% { transform: translate3d(50px, 175px, 0) rotate(1deg); } 50% { transform: translate3d(0, 350px, 0); } 75% { transform: translate3d(-50px, 525px, 0) rotate(-1deg); } to { transform: translate3d(0, 700px, 0); } }
@keyframes arrmada-lueur { from { filter: brightness(.92); } to { filter: brightness(1.08); } }
@media (prefers-reduced-motion: reduce) { html::before, html::after, body::before { animation: none; } }
ak-flow-executor { position: relative; z-index: 1; }
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(28, 12, 30, .62) !important;
  --ak-c-login__main--Color: #fff7ed !important;
  --ak-c-login__main--BoxShadow: inset 0 1px 0 rgba(255,255,255,.08), 0 0 0 1px rgba(251,146,60,.22), 0 40px 100px -40px rgba(0,0,0,.9), 0 0 90px -30px rgba(249,115,22,.55) !important;
  --pf-global--Color--100: #fff7ed; --pf-global--Color--200: #fed7aa; --pf-global--Color--300: #d6a77a;
  --pf-global--BackgroundColor--100: rgba(20,8,22,.6); --pf-global--BackgroundColor--200: rgba(40,16,40,.6);
  --pf-global--BorderColor--100: rgba(251,146,60,.28); --pf-global--BorderColor--200: rgba(251,146,60,.14);
  --pf-global--primary-color--100: #fb923c; --pf-global--primary-color--200: #f59e0b;
  --pf-global--active-color--100: #fb923c; --pf-global--link--Color: #fdba74; --pf-global--link--Color--hover: #ffedd5;
  --pf-global--danger-color--100: #fda4af;
  border-radius: 24px !important; overflow: hidden; backdrop-filter: blur(16px) saturate(1.3); -webkit-backdrop-filter: blur(16px) saturate(1.3);
}
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 76px !important; width: auto !important; filter: drop-shadow(0 6px 18px rgba(0,0,0,.5)); }
.pf-c-title, h1 { font-weight: 700; letter-spacing: -.02em; color: #fff7ed !important; }
label, .pf-c-form__label-text { color: #fed7aa !important; font-weight: 600; }
.pf-c-form-control { border-radius: 12px !important; min-height: 48px; background: rgba(18,6,20,.6) !important; color: #fff7ed !important; border: 1px solid rgba(251,146,60,.25) !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 2px solid rgba(251,146,60,.6); outline-offset: 1px; }
.pf-c-button.pf-m-primary { background: linear-gradient(120deg, #fbbf24 0%, #f97316 55%, #dc2626 100%) !important; color: #1c0a00 !important; border-radius: 12px !important; min-height: 48px; font-weight: 700; border: 0 !important; box-shadow: 0 10px 30px -12px rgba(249,115,22,.9); }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { filter: brightness(1.07); }
.pf-c-button.pf-m-secondary { border-radius: 12px !important; background: rgba(255,255,255,.04) !important; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #d6a77a !important; }
/* Une sorcière passe sur son balai, des chauves-souris battent des ailes dans un coin */
ak-drawer::before, ak-drawer::after { content: ""; position: fixed; z-index: 0; pointer-events: none; }
ak-drawer::before { left: 0; top: 4px; width: 140px; height: 84px; background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='150' height='90' viewBox='0 -10 150 90'%3E %3Cg fill='%231a0d1f' stroke='%231a0d1f' stroke-linecap='round' stroke-linejoin='round'%3E %3Cpath d='M30 56 L140 46' stroke-width='3' fill='none'/%3E %3Cpath d='M32 56 L4 44 L8 52 L0 56 L8 60 L4 70 Z'/%3E %3Cpath d='M62 52 L56 38 Q60 24 74 22 L86 26 L92 44 L84 50 Z'/%3E %3Cpath d='M58 40 Q40 36 30 46 Q44 44 56 50 Z'/%3E %3Ccircle cx='80' cy='18' r='6'/%3E %3Cpath d='M71 13 L90 12 Q82 4 76 -3 Q70 -9 60 -7 Q68 0 71 13 Z'/%3E %3Cpath d='M64 13 H96' stroke-width='2.5'/%3E %3Cpath d='M86 28 L100 38 L104 46' stroke-width='3' fill='none'/%3E %3Cpath d='M78 50 L88 62 L96 60' stroke-width='3.5' fill='none'/%3E %3Cpath d='M38 48 q-2 -8 4 -10 l2 -5 l2 5 q6 2 3 10 Z'/%3E%3Cpath d='M36 50 q-8 2 -10 -4' stroke-width='2' fill='none'/%3E %3C/g%3E%3Ccircle cx='83' cy='17' r='1' fill='%23fbbf24'/%3E%3Ccircle cx='44' cy='40' r='.9' fill='%23fde047'/%3E%3C/svg%3E") no-repeat center / contain;
  filter: drop-shadow(0 0 5px rgba(251,146,60,.6)); transform: translate3d(-180px, 0, 0); animation: arrmada-sorciere 40s linear infinite 4s; }
@keyframes arrmada-sorciere { 0% { transform: translate3d(-180px, 40px, 0) rotate(-6deg); } 8% { transform: translate3d(calc(33vw - 70px), 0, 0) rotate(3deg); }
  16% { transform: translate3d(calc(66vw - 70px), 26px, 0) rotate(-4deg); } 24% { transform: translate3d(calc(100vw + 40px), -10px, 0) rotate(-8deg); }
  100% { transform: translate3d(calc(100vw + 40px), -10px, 0); } }
ak-drawer::after { right: 5vw; top: 16vh; width: 160px; height: 70px; background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='160' height='70' viewBox='0 0 160 70'%3E%3Cg fill='%231a0d1f'%3E%3Cpath transform='translate(4 20) scale(1)' d='M0 0 Q6 -10 14 -6 Q16 -2 18 -4 L20 -9 L22 -4 Q24 -2 26 -6 Q34 -10 40 0 Q34 -3 30 1 Q26 -2 24 2 Q20 6 16 2 Q14 -2 10 1 Q6 -3 0 0 Z'/%3E%3Cpath transform='translate(70 46) scale(0.8)' d='M0 0 Q6 -10 14 -6 Q16 -2 18 -4 L20 -9 L22 -4 Q24 -2 26 -6 Q34 -10 40 0 Q34 -3 30 1 Q26 -2 24 2 Q20 6 16 2 Q14 -2 10 1 Q6 -3 0 0 Z'/%3E%3Cpath transform='translate(112 14) scale(0.65)' d='M0 0 Q6 -10 14 -6 Q16 -2 18 -4 L20 -9 L22 -4 Q24 -2 26 -6 Q34 -10 40 0 Q34 -3 30 1 Q26 -2 24 2 Q20 6 16 2 Q14 -2 10 1 Q6 -3 0 0 Z'/%3E%3C/g%3E%3C/svg%3E") no-repeat center / contain;
  filter: drop-shadow(0 0 4px rgba(251,146,60,.45)); animation: arrmada-chauves-vol 13s ease-in-out infinite, arrmada-chauves-ailes .32s ease-in-out infinite alternate; }
@keyframes arrmada-chauves-vol { 0%, 100% { translate: 0 0; } 25% { translate: -40px 18px; } 50% { translate: -10px 40px; } 75% { translate: 25px 12px; } }
@keyframes arrmada-chauves-ailes { from { scale: 1 1; } to { scale: 1 .55; } }
@media (max-width: 600px) { ak-drawer::before { width: 100px; height: 60px; } ak-drawer::after { width: 110px; height: 48px; top: 2px; right: 2vw; } }
@media (prefers-reduced-motion: reduce) { ak-drawer::before, ak-drawer::after { animation: none; } }
THEME_EOF
    ;;
    matrix) cat <<'THEME_EOF'
/* ArrMada-theme:matrix : pluie de lettres vertes sur fond noir */
html, body, :host { --ak-accent: #22e06b; }
html { background: #000 !important; }
body { background: #000 !important; font-family: ui-monospace, "Cascadia Mono", "DejaVu Sans Mono", Menlo, Consolas, monospace; }
html::before, html::after, body::before, body::after { content: ""; position: fixed; left: 0; right: 0; pointer-events: none; will-change: transform; }
html::before { z-index: 0; top: -420px; height: calc(100% + 420px); background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='780' height='420' font-family='monospace' font-size='10' font-weight='700' text-anchor='middle' fill='%2322e06b'%3E%3Ctext x='6' y='165' fill-opacity='0.05'%3EY%3C/text%3E%3Ctext x='6' y='175' fill-opacity='0.08'%3E4%3C/text%3E%3Ctext x='6' y='185' fill-opacity='0.11'%3E6%3C/text%3E%3Ctext x='6' y='195' fill-opacity='0.15'%3E3%3C/text%3E%3Ctext x='-6' y='205' fill-opacity='0.2' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='6' y='215' fill-opacity='0.25'%3E=%3C/text%3E%3Ctext x='-6' y='225' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='-18' y='217' fill-opacity='0.06' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='18' y='227' fill-opacity='0.1'%3EE%3C/text%3E%3Ctext x='18' y='237' fill-opacity='0.16'%3E%25%3C/text%3E%3Ctext x='18' y='247' fill-opacity='0.23'%3E%40%3C/text%3E%3Ctext x='18' y='257' fill='%23d8ffe6' fill-opacity='0.35'%3E3%3C/text%3E%3Ctext x='30' y='23' fill-opacity='0.05'%3EL%3C/text%3E%3Ctext x='-30' y='33' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='30' y='43' fill-opacity='0.11'%3EM%3C/text%3E%3Ctext x='-30' y='53' fill-opacity='0.15' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='30' y='63' fill-opacity='0.2'%3E%40%3C/text%3E%3Ctext x='-30' y='73' fill-opacity='0.25' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='30' y='83' fill='%23d8ffe6' fill-opacity='0.35'%3E4%3C/text%3E%3Ctext x='42' y='316' fill-opacity='0.05'%3E%26gt%3B%3C/text%3E%3Ctext x='42' y='326' fill-opacity='0.07'%3E=%3C/text%3E%3Ctext x='42' y='336' fill-opacity='0.1'%3E%2A%3C/text%3E%3Ctext x='42' y='346' fill-opacity='0.13'%3E%2A%3C/text%3E%3Ctext x='42' y='356' fill-opacity='0.17'%3EF%3C/text%3E%3Ctext x='-42' y='366' fill-opacity='0.21' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='42' y='376' fill-opacity='0.25'%3EM%3C/text%3E%3Ctext x='42' y='386' fill='%23d8ffe6' fill-opacity='0.35'%3EP%3C/text%3E%3Ctext x='54' y='147' fill-opacity='0.06'%3E7%3C/text%3E%3Ctext x='54' y='157' fill-opacity='0.09'%3EA%3C/text%3E%3Ctext x='54' y='167' fill-opacity='0.13'%3E9%3C/text%3E%3Ctext x='-54' y='177' fill-opacity='0.18' transform='scale%28-1,1%29'%3EZ%3C/text%3E%3Ctext x='54' y='187' fill-opacity='0.24'%3E4%3C/text%3E%3Ctext x='54' y='197' fill='%23d8ffe6' fill-opacity='0.35'%3E%40%3C/text%3E%3Ctext x='66' y='418' fill-opacity='0.05'%3EP%3C/text%3E%3Ctext x='66' y='8' fill-opacity='0.06'%3E%26amp%3B%3C/text%3E%3Ctext x='-66' y='18' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='66' y='28' fill-opacity='0.1'%3E5%3C/text%3E%3Ctext x='66' y='38' fill-opacity='0.13'%3E%26lt%3B%3C/text%3E%3Ctext x='-66' y='48' fill-opacity='0.16' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='66' y='58' fill-opacity='0.19'%3EM%3C/text%3E%3Ctext x='-66' y='68' fill-opacity='0.23' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='66' y='78' fill-opacity='0.26'%3EX%3C/text%3E%3Ctext x='-66' y='88' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='78' y='236' fill-opacity='0.05'%3EA%3C/text%3E%3Ctext x='-78' y='246' fill-opacity='0.06' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='-78' y='256' fill-opacity='0.08' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='78' y='266' fill-opacity='0.1'%3EF%3C/text%3E%3Ctext x='-78' y='276' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='78' y='286' fill-opacity='0.16'%3E%2B%3C/text%3E%3Ctext x='78' y='296' fill-opacity='0.19'%3EK%3C/text%3E%3Ctext x='78' y='306' fill-opacity='0.23'%3E=%3C/text%3E%3Ctext x='78' y='316' fill-opacity='0.26'%3EK%3C/text%3E%3Ctext x='78' y='326' fill='%23d8ffe6' fill-opacity='0.35'%3ER%3C/text%3E%3Ctext x='-90' y='194' fill-opacity='0.05' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-90' y='204' fill-opacity='0.07' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-90' y='214' fill-opacity='0.1' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-90' y='224' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='-90' y='234' fill-opacity='0.17' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='90' y='244' fill-opacity='0.21'%3EZ%3C/text%3E%3Ctext x='-90' y='254' fill-opacity='0.25' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='90' y='264' fill='%23d8ffe6' fill-opacity='0.35'%3E8%3C/text%3E%3Ctext x='102' y='263' fill-opacity='0.06'%3E%2A%3C/text%3E%3Ctext x='102' y='273' fill-opacity='0.1'%3E%23%3C/text%3E%3Ctext x='102' y='283' fill-opacity='0.16'%3EY%3C/text%3E%3Ctext x='102' y='293' fill-opacity='0.23'%3E%26lt%3B%3C/text%3E%3Ctext x='-102' y='303' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='-114' y='106' fill-opacity='0.05' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-114' y='116' fill-opacity='0.06' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='114' y='126' fill-opacity='0.07'%3E0%3C/text%3E%3Ctext x='-114' y='136' fill-opacity='0.09' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='114' y='146' fill-opacity='0.11'%3ET%3C/text%3E%3Ctext x='114' y='156' fill-opacity='0.13'%3E4%3C/text%3E%3Ctext x='-114' y='166' fill-opacity='0.15' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='114' y='176' fill-opacity='0.18'%3EH%3C/text%3E%3Ctext x='114' y='186' fill-opacity='0.21'%3E%26amp%3B%3C/text%3E%3Ctext x='-114' y='196' fill-opacity='0.24' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='114' y='206' fill-opacity='0.27'%3E%26gt%3B%3C/text%3E%3Ctext x='114' y='216' fill='%23d8ffe6' fill-opacity='0.35'%3E%2A%3C/text%3E%3Ctext x='-126' y='159' fill-opacity='0.06' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='126' y='169' fill-opacity='0.09'%3EP%3C/text%3E%3Ctext x='126' y='179' fill-opacity='0.13'%3E%26lt%3B%3C/text%3E%3Ctext x='126' y='189' fill-opacity='0.18'%3EA%3C/text%3E%3Ctext x='126' y='199' fill-opacity='0.24'%3ED%3C/text%3E%3Ctext x='126' y='209' fill='%23d8ffe6' fill-opacity='0.35'%3E%C2%A6%3C/text%3E%3Ctext x='-138' y='353' fill-opacity='0.06' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='138' y='363' fill-opacity='0.1'%3E5%3C/text%3E%3Ctext x='138' y='373' fill-opacity='0.16'%3EH%3C/text%3E%3Ctext x='138' y='383' fill-opacity='0.23'%3EA%3C/text%3E%3Ctext x='138' y='393' fill='%23d8ffe6' fill-opacity='0.35'%3EE%3C/text%3E%3Ctext x='150' y='398' fill-opacity='0.05'%3EE%3C/text%3E%3Ctext x='150' y='408' fill-opacity='0.06'%3EC%3C/text%3E%3Ctext x='150' y='418' fill-opacity='0.08'%3EY%3C/text%3E%3Ctext x='-150' y='8' fill-opacity='0.1' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='150' y='18' fill-opacity='0.13'%3E%26gt%3B%3C/text%3E%3Ctext x='150' y='28' fill-opacity='0.16'%3E1%3C/text%3E%3Ctext x='150' y='38' fill-opacity='0.19'%3EK%3C/text%3E%3Ctext x='150' y='48' fill-opacity='0.23'%3EC%3C/text%3E%3Ctext x='150' y='58' fill-opacity='0.26'%3ER%3C/text%3E%3Ctext x='150' y='68' fill='%23d8ffe6' fill-opacity='0.35'%3ER%3C/text%3E%3Ctext x='-162' y='186' fill-opacity='0.06' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-162' y='196' fill-opacity='0.09' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='162' y='206' fill-opacity='0.13'%3ED%3C/text%3E%3Ctext x='162' y='216' fill-opacity='0.18'%3E0%3C/text%3E%3Ctext x='162' y='226' fill-opacity='0.24'%3ER%3C/text%3E%3Ctext x='162' y='236' fill='%23d8ffe6' fill-opacity='0.35'%3E5%3C/text%3E%3Ctext x='174' y='61' fill-opacity='0.05'%3EC%3C/text%3E%3Ctext x='174' y='71' fill-opacity='0.06'%3EB%3C/text%3E%3Ctext x='-174' y='81' fill-opacity='0.07' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='174' y='91' fill-opacity='0.09'%3EY%3C/text%3E%3Ctext x='174' y='101' fill-opacity='0.12'%3E5%3C/text%3E%3Ctext x='174' y='111' fill-opacity='0.14'%3EA%3C/text%3E%3Ctext x='-174' y='121' fill-opacity='0.17' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='174' y='131' fill-opacity='0.2'%3E%2A%3C/text%3E%3Ctext x='174' y='141' fill-opacity='0.23'%3E9%3C/text%3E%3Ctext x='174' y='151' fill-opacity='0.27'%3E%26amp%3B%3C/text%3E%3Ctext x='-174' y='161' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='-186' y='280' fill-opacity='0.05' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='186' y='290' fill-opacity='0.08'%3E6%3C/text%3E%3Ctext x='186' y='300' fill-opacity='0.11'%3E8%3C/text%3E%3Ctext x='186' y='310' fill-opacity='0.15'%3EC%3C/text%3E%3Ctext x='-186' y='320' fill-opacity='0.2' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-186' y='330' fill-opacity='0.25' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='186' y='340' fill='%23d8ffe6' fill-opacity='0.35'%3EF%3C/text%3E%3Ctext x='198' y='166' fill-opacity='0.05'%3E%24%3C/text%3E%3Ctext x='-198' y='176' fill-opacity='0.07' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='198' y='186' fill-opacity='0.09'%3ER%3C/text%3E%3Ctext x='198' y='196' fill-opacity='0.11'%3E%25%3C/text%3E%3Ctext x='198' y='206' fill-opacity='0.14'%3E%C2%A6%3C/text%3E%3Ctext x='-198' y='216' fill-opacity='0.18' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='198' y='226' fill-opacity='0.22'%3E9%3C/text%3E%3Ctext x='198' y='236' fill-opacity='0.26'%3E1%3C/text%3E%3Ctext x='198' y='246' fill='%23d8ffe6' fill-opacity='0.35'%3EB%3C/text%3E%3Ctext x='-210' y='397' fill-opacity='0.05' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='210' y='407' fill-opacity='0.08'%3E7%3C/text%3E%3Ctext x='210' y='417' fill-opacity='0.11'%3EN%3C/text%3E%3Ctext x='210' y='7' fill-opacity='0.15'%3E%C2%A6%3C/text%3E%3Ctext x='210' y='17' fill-opacity='0.2'%3E6%3C/text%3E%3Ctext x='-210' y='27' fill-opacity='0.25' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='-210' y='37' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='-222' y='50' fill-opacity='0.05' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='222' y='60' fill-opacity='0.06'%3E4%3C/text%3E%3Ctext x='222' y='70' fill-opacity='0.07'%3E:%3C/text%3E%3Ctext x='222' y='80' fill-opacity='0.09'%3EC%3C/text%3E%3Ctext x='222' y='90' fill-opacity='0.11'%3E%2B%3C/text%3E%3Ctext x='222' y='100' fill-opacity='0.13'%3E%26lt%3B%3C/text%3E%3Ctext x='222' y='110' fill-opacity='0.15'%3EF%3C/text%3E%3Ctext x='222' y='120' fill-opacity='0.18'%3EH%3C/text%3E%3Ctext x='222' y='130' fill-opacity='0.21'%3EC%3C/text%3E%3Ctext x='222' y='140' fill-opacity='0.24'%3E8%3C/text%3E%3Ctext x='222' y='150' fill-opacity='0.27'%3EY%3C/text%3E%3Ctext x='222' y='160' fill='%23d8ffe6' fill-opacity='0.35'%3E4%3C/text%3E%3Ctext x='234' y='219' fill-opacity='0.06'%3ED%3C/text%3E%3Ctext x='234' y='229' fill-opacity='0.09'%3E7%3C/text%3E%3Ctext x='234' y='239' fill-opacity='0.13'%3E9%3C/text%3E%3Ctext x='-234' y='249' fill-opacity='0.18' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='234' y='259' fill-opacity='0.24'%3E8%3C/text%3E%3Ctext x='234' y='269' fill='%23d8ffe6' fill-opacity='0.35'%3EE%3C/text%3E%3Ctext x='-246' y='48' fill-opacity='0.05' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='-246' y='58' fill-opacity='0.06' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='246' y='68' fill-opacity='0.07'%3E=%3C/text%3E%3Ctext x='-246' y='78' fill-opacity='0.09' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='246' y='88' fill-opacity='0.12'%3EC%3C/text%3E%3Ctext x='246' y='98' fill-opacity='0.14'%3E5%3C/text%3E%3Ctext x='-246' y='108' fill-opacity='0.17' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='246' y='118' fill-opacity='0.2'%3E%2A%3C/text%3E%3Ctext x='246' y='128' fill-opacity='0.23'%3E1%3C/text%3E%3Ctext x='246' y='138' fill-opacity='0.27'%3E%C2%A6%3C/text%3E%3Ctext x='246' y='148' fill='%23d8ffe6' fill-opacity='0.35'%3E:%3C/text%3E%3Ctext x='-258' y='57' fill-opacity='0.05' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-258' y='67' fill-opacity='0.07' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='-258' y='77' fill-opacity='0.1' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='258' y='87' fill-opacity='0.13'%3E8%3C/text%3E%3Ctext x='258' y='97' fill-opacity='0.17'%3EH%3C/text%3E%3Ctext x='258' y='107' fill-opacity='0.21'%3E%24%3C/text%3E%3Ctext x='258' y='117' fill-opacity='0.25'%3E%40%3C/text%3E%3Ctext x='-258' y='127' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='270' y='29' fill-opacity='0.05'%3E=%3C/text%3E%3Ctext x='270' y='39' fill-opacity='0.08'%3EK%3C/text%3E%3Ctext x='270' y='49' fill-opacity='0.11'%3E5%3C/text%3E%3Ctext x='270' y='59' fill-opacity='0.15'%3E5%3C/text%3E%3Ctext x='-270' y='69' fill-opacity='0.2' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='270' y='79' fill-opacity='0.25'%3E7%3C/text%3E%3Ctext x='270' y='89' fill='%23d8ffe6' fill-opacity='0.35'%3EP%3C/text%3E%3Ctext x='-282' y='213' fill-opacity='0.05' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='282' y='223' fill-opacity='0.07'%3EF%3C/text%3E%3Ctext x='-282' y='233' fill-opacity='0.09' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-282' y='243' fill-opacity='0.11' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='282' y='253' fill-opacity='0.14'%3EM%3C/text%3E%3Ctext x='282' y='263' fill-opacity='0.18'%3E%C2%A6%3C/text%3E%3Ctext x='282' y='273' fill-opacity='0.22'%3EL%3C/text%3E%3Ctext x='-282' y='283' fill-opacity='0.26' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='282' y='293' fill='%23d8ffe6' fill-opacity='0.35'%3E1%3C/text%3E%3Ctext x='294' y='18' fill-opacity='0.06'%3E1%3C/text%3E%3Ctext x='294' y='28' fill-opacity='0.1'%3E%23%3C/text%3E%3Ctext x='294' y='38' fill-opacity='0.16'%3E:%3C/text%3E%3Ctext x='-294' y='48' fill-opacity='0.23' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='294' y='58' fill='%23d8ffe6' fill-opacity='0.35'%3E=%3C/text%3E%3Ctext x='-306' y='279' fill-opacity='0.05' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='306' y='289' fill-opacity='0.06'%3ED%3C/text%3E%3Ctext x='-306' y='299' fill-opacity='0.07' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='306' y='309' fill-opacity='0.09'%3E8%3C/text%3E%3Ctext x='306' y='319' fill-opacity='0.12'%3ER%3C/text%3E%3Ctext x='-306' y='329' fill-opacity='0.14' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='306' y='339' fill-opacity='0.17'%3EH%3C/text%3E%3Ctext x='-306' y='349' fill-opacity='0.2' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='306' y='359' fill-opacity='0.23'%3EX%3C/text%3E%3Ctext x='306' y='369' fill-opacity='0.27'%3EL%3C/text%3E%3Ctext x='-306' y='379' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='318' y='94' fill-opacity='0.05'%3EK%3C/text%3E%3Ctext x='318' y='104' fill-opacity='0.08'%3EH%3C/text%3E%3Ctext x='318' y='114' fill-opacity='0.11'%3EP%3C/text%3E%3Ctext x='-318' y='124' fill-opacity='0.15' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='318' y='134' fill-opacity='0.2'%3E2%3C/text%3E%3Ctext x='-318' y='144' fill-opacity='0.25' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-318' y='154' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='-330' y='195' fill-opacity='0.06' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-330' y='205' fill-opacity='0.09' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-330' y='215' fill-opacity='0.13' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='-330' y='225' fill-opacity='0.18' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-330' y='235' fill-opacity='0.24' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='-330' y='245' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='342' y='322' fill-opacity='0.05'%3E5%3C/text%3E%3Ctext x='342' y='332' fill-opacity='0.07'%3E%C2%A6%3C/text%3E%3Ctext x='342' y='342' fill-opacity='0.1'%3E9%3C/text%3E%3Ctext x='342' y='352' fill-opacity='0.13'%3E%26amp%3B%3C/text%3E%3Ctext x='342' y='362' fill-opacity='0.17'%3EN%3C/text%3E%3Ctext x='-342' y='372' fill-opacity='0.21' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='-342' y='382' fill-opacity='0.25' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='342' y='392' fill='%23d8ffe6' fill-opacity='0.35'%3E:%3C/text%3E%3Ctext x='354' y='375' fill-opacity='0.05'%3E%C2%A6%3C/text%3E%3Ctext x='354' y='385' fill-opacity='0.08'%3E%40%3C/text%3E%3Ctext x='354' y='395' fill-opacity='0.11'%3E1%3C/text%3E%3Ctext x='354' y='405' fill-opacity='0.15'%3E%25%3C/text%3E%3Ctext x='-354' y='415' fill-opacity='0.2' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-354' y='5' fill-opacity='0.25' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='354' y='15' fill='%23d8ffe6' fill-opacity='0.35'%3ET%3C/text%3E%3Ctext x='-366' y='192' fill-opacity='0.05' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='366' y='202' fill-opacity='0.06'%3E1%3C/text%3E%3Ctext x='366' y='212' fill-opacity='0.07'%3EF%3C/text%3E%3Ctext x='366' y='222' fill-opacity='0.09'%3E0%3C/text%3E%3Ctext x='366' y='232' fill-opacity='0.11'%3E4%3C/text%3E%3Ctext x='366' y='242' fill-opacity='0.13'%3E:%3C/text%3E%3Ctext x='366' y='252' fill-opacity='0.15'%3E5%3C/text%3E%3Ctext x='366' y='262' fill-opacity='0.18'%3E4%3C/text%3E%3Ctext x='-366' y='272' fill-opacity='0.21' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='366' y='282' fill-opacity='0.24'%3E4%3C/text%3E%3Ctext x='366' y='292' fill-opacity='0.27'%3EF%3C/text%3E%3Ctext x='-366' y='302' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='378' y='332' fill-opacity='0.05'%3E%26gt%3B%3C/text%3E%3Ctext x='378' y='342' fill-opacity='0.06'%3E4%3C/text%3E%3Ctext x='378' y='352' fill-opacity='0.07'%3EL%3C/text%3E%3Ctext x='-378' y='362' fill-opacity='0.09' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-378' y='372' fill-opacity='0.11' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='378' y='382' fill-opacity='0.13'%3EM%3C/text%3E%3Ctext x='-378' y='392' fill-opacity='0.15' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='378' y='402' fill-opacity='0.18'%3E3%3C/text%3E%3Ctext x='378' y='412' fill-opacity='0.21'%3E6%3C/text%3E%3Ctext x='-378' y='2' fill-opacity='0.24' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='-378' y='12' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='378' y='22' fill='%23d8ffe6' fill-opacity='0.35'%3E%2A%3C/text%3E%3Ctext x='390' y='60' fill-opacity='0.05'%3EM%3C/text%3E%3Ctext x='-390' y='70' fill-opacity='0.07' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-390' y='80' fill-opacity='0.1' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='390' y='90' fill-opacity='0.13'%3E:%3C/text%3E%3Ctext x='390' y='100' fill-opacity='0.17'%3E%2B%3C/text%3E%3Ctext x='-390' y='110' fill-opacity='0.21' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='-390' y='120' fill-opacity='0.25' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-390' y='130' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-402' y='268' fill-opacity='0.05' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='-402' y='278' fill-opacity='0.07' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='402' y='288' fill-opacity='0.09'%3E7%3C/text%3E%3Ctext x='402' y='298' fill-opacity='0.11'%3EE%3C/text%3E%3Ctext x='402' y='308' fill-opacity='0.14'%3E%26gt%3B%3C/text%3E%3Ctext x='-402' y='318' fill-opacity='0.18' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='402' y='328' fill-opacity='0.22'%3E%26gt%3B%3C/text%3E%3Ctext x='-402' y='338' fill-opacity='0.26' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='402' y='348' fill='%23d8ffe6' fill-opacity='0.35'%3E9%3C/text%3E%3Ctext x='414' y='192' fill-opacity='0.05'%3E7%3C/text%3E%3Ctext x='-414' y='202' fill-opacity='0.06' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='414' y='212' fill-opacity='0.08'%3EP%3C/text%3E%3Ctext x='414' y='222' fill-opacity='0.1'%3E7%3C/text%3E%3Ctext x='414' y='232' fill-opacity='0.13'%3EC%3C/text%3E%3Ctext x='-414' y='242' fill-opacity='0.16' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='414' y='252' fill-opacity='0.19'%3E4%3C/text%3E%3Ctext x='-414' y='262' fill-opacity='0.23' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='414' y='272' fill-opacity='0.26'%3E=%3C/text%3E%3Ctext x='-414' y='282' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='-426' y='26' fill-opacity='0.05' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='426' y='36' fill-opacity='0.07'%3EK%3C/text%3E%3Ctext x='-426' y='46' fill-opacity='0.09' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='426' y='56' fill-opacity='0.11'%3ET%3C/text%3E%3Ctext x='426' y='66' fill-opacity='0.14'%3E=%3C/text%3E%3Ctext x='426' y='76' fill-opacity='0.18'%3EY%3C/text%3E%3Ctext x='426' y='86' fill-opacity='0.22'%3E%23%3C/text%3E%3Ctext x='-426' y='96' fill-opacity='0.26' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='426' y='106' fill='%23d8ffe6' fill-opacity='0.35'%3EZ%3C/text%3E%3Ctext x='438' y='385' fill-opacity='0.05'%3EL%3C/text%3E%3Ctext x='-438' y='395' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='438' y='405' fill-opacity='0.11'%3E%26lt%3B%3C/text%3E%3Ctext x='-438' y='415' fill-opacity='0.15' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='438' y='5' fill-opacity='0.2'%3EH%3C/text%3E%3Ctext x='-438' y='15' fill-opacity='0.25' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='438' y='25' fill='%23d8ffe6' fill-opacity='0.35'%3E%23%3C/text%3E%3Ctext x='-450' y='61' fill-opacity='0.05' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='450' y='71' fill-opacity='0.08'%3E:%3C/text%3E%3Ctext x='450' y='81' fill-opacity='0.11'%3E%26gt%3B%3C/text%3E%3Ctext x='450' y='91' fill-opacity='0.15'%3E%2B%3C/text%3E%3Ctext x='450' y='101' fill-opacity='0.2'%3E%2B%3C/text%3E%3Ctext x='-450' y='111' fill-opacity='0.25' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='-450' y='121' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-462' y='284' fill-opacity='0.06' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='462' y='294' fill-opacity='0.09'%3EH%3C/text%3E%3Ctext x='462' y='304' fill-opacity='0.13'%3EC%3C/text%3E%3Ctext x='462' y='314' fill-opacity='0.18'%3EZ%3C/text%3E%3Ctext x='-462' y='324' fill-opacity='0.24' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-462' y='334' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='474' y='31' fill-opacity='0.05'%3EK%3C/text%3E%3Ctext x='-474' y='41' fill-opacity='0.06' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='474' y='51' fill-opacity='0.07'%3E:%3C/text%3E%3Ctext x='-474' y='61' fill-opacity='0.09' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='474' y='71' fill-opacity='0.11'%3EF%3C/text%3E%3Ctext x='474' y='81' fill-opacity='0.13'%3E%2B%3C/text%3E%3Ctext x='474' y='91' fill-opacity='0.15'%3EM%3C/text%3E%3Ctext x='-474' y='101' fill-opacity='0.18' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='474' y='111' fill-opacity='0.21'%3E=%3C/text%3E%3Ctext x='474' y='121' fill-opacity='0.24'%3E%26lt%3B%3C/text%3E%3Ctext x='-474' y='131' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='474' y='141' fill='%23d8ffe6' fill-opacity='0.35'%3EY%3C/text%3E%3Ctext x='-486' y='270' fill-opacity='0.05' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='-486' y='280' fill-opacity='0.06' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='486' y='290' fill-opacity='0.07'%3E9%3C/text%3E%3Ctext x='486' y='300' fill-opacity='0.09'%3E6%3C/text%3E%3Ctext x='-486' y='310' fill-opacity='0.11' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='-486' y='320' fill-opacity='0.13' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='-486' y='330' fill-opacity='0.15' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='486' y='340' fill-opacity='0.18'%3E2%3C/text%3E%3Ctext x='486' y='350' fill-opacity='0.21'%3EM%3C/text%3E%3Ctext x='486' y='360' fill-opacity='0.24'%3EH%3C/text%3E%3Ctext x='486' y='370' fill-opacity='0.27'%3E=%3C/text%3E%3Ctext x='-486' y='380' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='-498' y='153' fill-opacity='0.05' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='-498' y='163' fill-opacity='0.07' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='-498' y='173' fill-opacity='0.1' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='-498' y='183' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='498' y='193' fill-opacity='0.17'%3EN%3C/text%3E%3Ctext x='498' y='203' fill-opacity='0.21'%3EF%3C/text%3E%3Ctext x='498' y='213' fill-opacity='0.25'%3EF%3C/text%3E%3Ctext x='498' y='223' fill='%23d8ffe6' fill-opacity='0.35'%3E1%3C/text%3E%3Ctext x='-510' y='360' fill-opacity='0.05' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='510' y='370' fill-opacity='0.07'%3E%26gt%3B%3C/text%3E%3Ctext x='-510' y='380' fill-opacity='0.09' transform='scale%28-1,1%29'%3EZ%3C/text%3E%3Ctext x='510' y='390' fill-opacity='0.11'%3EE%3C/text%3E%3Ctext x='-510' y='400' fill-opacity='0.14' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='510' y='410' fill-opacity='0.18'%3E2%3C/text%3E%3Ctext x='510' y='0' fill-opacity='0.22'%3EZ%3C/text%3E%3Ctext x='-510' y='10' fill-opacity='0.26' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='510' y='20' fill='%23d8ffe6' fill-opacity='0.35'%3EL%3C/text%3E%3Ctext x='522' y='258' fill-opacity='0.06'%3ED%3C/text%3E%3Ctext x='-522' y='268' fill-opacity='0.09' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-522' y='278' fill-opacity='0.13' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-522' y='288' fill-opacity='0.18' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-522' y='298' fill-opacity='0.24' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='522' y='308' fill='%23d8ffe6' fill-opacity='0.35'%3E%26gt%3B%3C/text%3E%3Ctext x='534' y='114' fill-opacity='0.05'%3EZ%3C/text%3E%3Ctext x='534' y='124' fill-opacity='0.06'%3E3%3C/text%3E%3Ctext x='534' y='134' fill-opacity='0.07'%3E9%3C/text%3E%3Ctext x='-534' y='144' fill-opacity='0.09' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='-534' y='154' fill-opacity='0.11' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='534' y='164' fill-opacity='0.13'%3E3%3C/text%3E%3Ctext x='534' y='174' fill-opacity='0.15'%3EB%3C/text%3E%3Ctext x='534' y='184' fill-opacity='0.18'%3EN%3C/text%3E%3Ctext x='534' y='194' fill-opacity='0.21'%3E5%3C/text%3E%3Ctext x='-534' y='204' fill-opacity='0.24' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='534' y='214' fill-opacity='0.27'%3E%C2%A6%3C/text%3E%3Ctext x='-534' y='224' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='546' y='371' fill-opacity='0.05'%3ET%3C/text%3E%3Ctext x='-546' y='381' fill-opacity='0.06' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='-546' y='391' fill-opacity='0.07' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='546' y='401' fill-opacity='0.09'%3E5%3C/text%3E%3Ctext x='546' y='411' fill-opacity='0.12'%3E7%3C/text%3E%3Ctext x='546' y='1' fill-opacity='0.14'%3ED%3C/text%3E%3Ctext x='546' y='11' fill-opacity='0.17'%3EM%3C/text%3E%3Ctext x='-546' y='21' fill-opacity='0.2' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='-546' y='31' fill-opacity='0.23' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='546' y='41' fill-opacity='0.27'%3E%24%3C/text%3E%3Ctext x='-546' y='51' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='558' y='377' fill-opacity='0.05'%3E1%3C/text%3E%3Ctext x='558' y='387' fill-opacity='0.06'%3EF%3C/text%3E%3Ctext x='-558' y='397' fill-opacity='0.07' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='558' y='407' fill-opacity='0.09'%3E2%3C/text%3E%3Ctext x='-558' y='417' fill-opacity='0.11' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='558' y='7' fill-opacity='0.13'%3E4%3C/text%3E%3Ctext x='558' y='17' fill-opacity='0.15'%3EP%3C/text%3E%3Ctext x='558' y='27' fill-opacity='0.18'%3EP%3C/text%3E%3Ctext x='-558' y='37' fill-opacity='0.21' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='558' y='47' fill-opacity='0.24'%3EN%3C/text%3E%3Ctext x='-558' y='57' fill-opacity='0.27' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='558' y='67' fill='%23d8ffe6' fill-opacity='0.35'%3E%26amp%3B%3C/text%3E%3Ctext x='570' y='324' fill-opacity='0.06'%3E1%3C/text%3E%3Ctext x='570' y='334' fill-opacity='0.09'%3E6%3C/text%3E%3Ctext x='570' y='344' fill-opacity='0.13'%3E%2A%3C/text%3E%3Ctext x='570' y='354' fill-opacity='0.18'%3EX%3C/text%3E%3Ctext x='570' y='364' fill-opacity='0.24'%3E=%3C/text%3E%3Ctext x='570' y='374' fill='%23d8ffe6' fill-opacity='0.35'%3E8%3C/text%3E%3Ctext x='582' y='93' fill-opacity='0.06'%3EM%3C/text%3E%3Ctext x='582' y='103' fill-opacity='0.1'%3E9%3C/text%3E%3Ctext x='582' y='113' fill-opacity='0.16'%3EN%3C/text%3E%3Ctext x='582' y='123' fill-opacity='0.23'%3E%2A%3C/text%3E%3Ctext x='-582' y='133' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='-594' y='101' fill-opacity='0.05' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='594' y='111' fill-opacity='0.06'%3E4%3C/text%3E%3Ctext x='594' y='121' fill-opacity='0.07'%3E%26lt%3B%3C/text%3E%3Ctext x='-594' y='131' fill-opacity='0.09' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='594' y='141' fill-opacity='0.12'%3E=%3C/text%3E%3Ctext x='-594' y='151' fill-opacity='0.14' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='-594' y='161' fill-opacity='0.17' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='594' y='171' fill-opacity='0.2'%3EZ%3C/text%3E%3Ctext x='-594' y='181' fill-opacity='0.23' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='594' y='191' fill-opacity='0.27'%3E8%3C/text%3E%3Ctext x='594' y='201' fill='%23d8ffe6' fill-opacity='0.35'%3EF%3C/text%3E%3Ctext x='-606' y='396' fill-opacity='0.06' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='-606' y='406' fill-opacity='0.09' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='606' y='416' fill-opacity='0.13'%3EH%3C/text%3E%3Ctext x='606' y='6' fill-opacity='0.18'%3EC%3C/text%3E%3Ctext x='-606' y='16' fill-opacity='0.24' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='-606' y='26' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-618' y='296' fill-opacity='0.05' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='618' y='306' fill-opacity='0.07'%3EH%3C/text%3E%3Ctext x='618' y='316' fill-opacity='0.1'%3E:%3C/text%3E%3Ctext x='618' y='326' fill-opacity='0.13'%3E6%3C/text%3E%3Ctext x='-618' y='336' fill-opacity='0.17' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='618' y='346' fill-opacity='0.21'%3E%26lt%3B%3C/text%3E%3Ctext x='618' y='356' fill-opacity='0.25'%3EE%3C/text%3E%3Ctext x='-618' y='366' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='-630' y='150' fill-opacity='0.05' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='630' y='160' fill-opacity='0.07'%3E%26amp%3B%3C/text%3E%3Ctext x='-630' y='170' fill-opacity='0.1' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='630' y='180' fill-opacity='0.13'%3E4%3C/text%3E%3Ctext x='630' y='190' fill-opacity='0.17'%3EB%3C/text%3E%3Ctext x='630' y='200' fill-opacity='0.21'%3EH%3C/text%3E%3Ctext x='-630' y='210' fill-opacity='0.25' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='630' y='220' fill='%23d8ffe6' fill-opacity='0.35'%3E%26amp%3B%3C/text%3E%3Ctext x='642' y='179' fill-opacity='0.05'%3E2%3C/text%3E%3Ctext x='-642' y='189' fill-opacity='0.07' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-642' y='199' fill-opacity='0.1' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='642' y='209' fill-opacity='0.13'%3ED%3C/text%3E%3Ctext x='642' y='219' fill-opacity='0.17'%3EN%3C/text%3E%3Ctext x='-642' y='229' fill-opacity='0.21' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='-642' y='239' fill-opacity='0.25' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='642' y='249' fill='%23d8ffe6' fill-opacity='0.35'%3E2%3C/text%3E%3Ctext x='654' y='280' fill-opacity='0.05'%3E4%3C/text%3E%3Ctext x='654' y='290' fill-opacity='0.06'%3EY%3C/text%3E%3Ctext x='654' y='300' fill-opacity='0.07'%3E9%3C/text%3E%3Ctext x='654' y='310' fill-opacity='0.09'%3E5%3C/text%3E%3Ctext x='654' y='320' fill-opacity='0.11'%3EY%3C/text%3E%3Ctext x='654' y='330' fill-opacity='0.13'%3EZ%3C/text%3E%3Ctext x='654' y='340' fill-opacity='0.15'%3EM%3C/text%3E%3Ctext x='-654' y='350' fill-opacity='0.18' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='654' y='360' fill-opacity='0.21'%3E%40%3C/text%3E%3Ctext x='654' y='370' fill-opacity='0.24'%3EZ%3C/text%3E%3Ctext x='654' y='380' fill-opacity='0.27'%3ET%3C/text%3E%3Ctext x='654' y='390' fill='%23d8ffe6' fill-opacity='0.35'%3EY%3C/text%3E%3Ctext x='666' y='104' fill-opacity='0.06'%3E=%3C/text%3E%3Ctext x='-666' y='114' fill-opacity='0.1' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='666' y='124' fill-opacity='0.16'%3E5%3C/text%3E%3Ctext x='666' y='134' fill-opacity='0.23'%3ET%3C/text%3E%3Ctext x='-666' y='144' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-678' y='26' fill-opacity='0.05' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='678' y='36' fill-opacity='0.08'%3ET%3C/text%3E%3Ctext x='-678' y='46' fill-opacity='0.11' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-678' y='56' fill-opacity='0.15' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='678' y='66' fill-opacity='0.2'%3EA%3C/text%3E%3Ctext x='678' y='76' fill-opacity='0.25'%3E6%3C/text%3E%3Ctext x='-678' y='86' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-690' y='22' fill-opacity='0.05' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='-690' y='32' fill-opacity='0.06' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='690' y='42' fill-opacity='0.07'%3EA%3C/text%3E%3Ctext x='690' y='52' fill-opacity='0.09'%3EE%3C/text%3E%3Ctext x='690' y='62' fill-opacity='0.11'%3EC%3C/text%3E%3Ctext x='690' y='72' fill-opacity='0.13'%3EB%3C/text%3E%3Ctext x='690' y='82' fill-opacity='0.15'%3E2%3C/text%3E%3Ctext x='-690' y='92' fill-opacity='0.18' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-690' y='102' fill-opacity='0.21' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='690' y='112' fill-opacity='0.24'%3EF%3C/text%3E%3Ctext x='-690' y='122' fill-opacity='0.27' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='690' y='132' fill='%23d8ffe6' fill-opacity='0.35'%3E%23%3C/text%3E%3Ctext x='-702' y='344' fill-opacity='0.06' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='702' y='354' fill-opacity='0.1'%3E%26amp%3B%3C/text%3E%3Ctext x='702' y='364' fill-opacity='0.16'%3EM%3C/text%3E%3Ctext x='702' y='374' fill-opacity='0.23'%3EM%3C/text%3E%3Ctext x='702' y='384' fill='%23d8ffe6' fill-opacity='0.35'%3E=%3C/text%3E%3Ctext x='714' y='188' fill-opacity='0.05'%3E:%3C/text%3E%3Ctext x='-714' y='198' fill-opacity='0.06' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='714' y='208' fill-opacity='0.07'%3E%26gt%3B%3C/text%3E%3Ctext x='714' y='218' fill-opacity='0.09'%3E%2B%3C/text%3E%3Ctext x='714' y='228' fill-opacity='0.11'%3E%2A%3C/text%3E%3Ctext x='714' y='238' fill-opacity='0.13'%3E%26lt%3B%3C/text%3E%3Ctext x='-714' y='248' fill-opacity='0.15' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='714' y='258' fill-opacity='0.18'%3E=%3C/text%3E%3Ctext x='714' y='268' fill-opacity='0.21'%3E%2B%3C/text%3E%3Ctext x='-714' y='278' fill-opacity='0.24' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='-714' y='288' fill-opacity='0.27' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='714' y='298' fill='%23d8ffe6' fill-opacity='0.35'%3EN%3C/text%3E%3Ctext x='726' y='261' fill-opacity='0.06'%3E3%3C/text%3E%3Ctext x='726' y='271' fill-opacity='0.09'%3EX%3C/text%3E%3Ctext x='-726' y='281' fill-opacity='0.13' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='726' y='291' fill-opacity='0.18'%3E4%3C/text%3E%3Ctext x='-726' y='301' fill-opacity='0.24' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='-726' y='311' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='-738' y='415' fill-opacity='0.05' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='738' y='5' fill-opacity='0.08'%3ER%3C/text%3E%3Ctext x='-738' y='15' fill-opacity='0.11' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='738' y='25' fill-opacity='0.15'%3EK%3C/text%3E%3Ctext x='-738' y='35' fill-opacity='0.2' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='738' y='45' fill-opacity='0.25'%3E:%3C/text%3E%3Ctext x='-738' y='55' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='750' y='134' fill-opacity='0.05'%3EN%3C/text%3E%3Ctext x='-750' y='144' fill-opacity='0.07' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='750' y='154' fill-opacity='0.1'%3EA%3C/text%3E%3Ctext x='750' y='164' fill-opacity='0.13'%3EK%3C/text%3E%3Ctext x='-750' y='174' fill-opacity='0.17' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='-750' y='184' fill-opacity='0.21' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='-750' y='194' fill-opacity='0.25' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='750' y='204' fill='%23d8ffe6' fill-opacity='0.35'%3ET%3C/text%3E%3Ctext x='762' y='231' fill-opacity='0.06'%3EH%3C/text%3E%3Ctext x='762' y='241' fill-opacity='0.09'%3EY%3C/text%3E%3Ctext x='-762' y='251' fill-opacity='0.13' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='762' y='261' fill-opacity='0.18'%3ET%3C/text%3E%3Ctext x='-762' y='271' fill-opacity='0.24' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='762' y='281' fill='%23d8ffe6' fill-opacity='0.35'%3E5%3C/text%3E%3Ctext x='774' y='90' fill-opacity='0.06'%3EL%3C/text%3E%3Ctext x='-774' y='100' fill-opacity='0.1' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='774' y='110' fill-opacity='0.16'%3E%25%3C/text%3E%3Ctext x='774' y='120' fill-opacity='0.23'%3EN%3C/text%3E%3Ctext x='-774' y='130' fill='%23d8ffe6' fill-opacity='0.35' transform='scale%28-1,1%29'%3E2%3C/text%3E%3C/svg%3E") repeat; animation: arrmada-pluie-loin 21s linear infinite; }
body::before { z-index: 0; top: -480px; height: calc(100% + 480px); background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='690' height='480' font-family='monospace' font-size='13' font-weight='700' text-anchor='middle' fill='%2322e06b'%3E%3Ctext x='7' y='148' fill-opacity='0.08'%3E=%3C/text%3E%3Ctext x='7' y='161' fill-opacity='0.09'%3ET%3C/text%3E%3Ctext x='7' y='174' fill-opacity='0.11'%3E8%3C/text%3E%3Ctext x='-7' y='187' fill-opacity='0.13' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='7' y='200' fill-opacity='0.15'%3E0%3C/text%3E%3Ctext x='-7' y='213' fill-opacity='0.18' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='7' y='226' fill-opacity='0.2'%3ER%3C/text%3E%3Ctext x='7' y='239' fill-opacity='0.24'%3EZ%3C/text%3E%3Ctext x='-7' y='252' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='7' y='265' fill-opacity='0.31'%3ET%3C/text%3E%3Ctext x='-7' y='278' fill-opacity='0.35' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='7' y='291' fill-opacity='0.39'%3E0%3C/text%3E%3Ctext x='7' y='304' fill-opacity='0.43'%3EF%3C/text%3E%3Ctext x='-7' y='317' fill-opacity='0.47' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='7' y='330' fill='%23d8ffe6' fill-opacity='0.6'%3E9%3C/text%3E%3Ctext x='22' y='400' fill-opacity='0.08'%3EY%3C/text%3E%3Ctext x='-22' y='413' fill-opacity='0.11' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='22' y='426' fill-opacity='0.14'%3E%23%3C/text%3E%3Ctext x='22' y='439' fill-opacity='0.18'%3E%26amp%3B%3C/text%3E%3Ctext x='22' y='452' fill-opacity='0.22'%3E%2B%3C/text%3E%3Ctext x='22' y='465' fill-opacity='0.27'%3E%C2%A6%3C/text%3E%3Ctext x='-22' y='478' fill-opacity='0.33' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='-22' y='11' fill-opacity='0.39' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='-22' y='24' fill-opacity='0.45' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='-22' y='37' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='37' y='29' fill-opacity='0.09'%3E0%3C/text%3E%3Ctext x='-37' y='42' fill-opacity='0.13' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='37' y='55' fill-opacity='0.19'%3EC%3C/text%3E%3Ctext x='37' y='68' fill-opacity='0.26'%3E:%3C/text%3E%3Ctext x='37' y='81' fill-opacity='0.33'%3EZ%3C/text%3E%3Ctext x='37' y='94' fill-opacity='0.42'%3EB%3C/text%3E%3Ctext x='-37' y='107' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='-52' y='24' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='52' y='37' fill-opacity='0.09'%3E=%3C/text%3E%3Ctext x='-52' y='50' fill-opacity='0.12' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='-52' y='63' fill-opacity='0.14' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='-52' y='76' fill-opacity='0.17' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-52' y='89' fill-opacity='0.2' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='52' y='102' fill-opacity='0.24'%3EH%3C/text%3E%3Ctext x='52' y='115' fill-opacity='0.28'%3EK%3C/text%3E%3Ctext x='52' y='128' fill-opacity='0.32'%3E=%3C/text%3E%3Ctext x='52' y='141' fill-opacity='0.37'%3E%C2%A6%3C/text%3E%3Ctext x='52' y='154' fill-opacity='0.42'%3EL%3C/text%3E%3Ctext x='-52' y='167' fill-opacity='0.47' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-52' y='180' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='67' y='133' fill-opacity='0.09'%3EC%3C/text%3E%3Ctext x='-67' y='146' fill-opacity='0.11' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='-67' y='159' fill-opacity='0.15' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='67' y='172' fill-opacity='0.19'%3EF%3C/text%3E%3Ctext x='67' y='185' fill-opacity='0.25'%3E%24%3C/text%3E%3Ctext x='67' y='198' fill-opacity='0.31'%3E%C2%A6%3C/text%3E%3Ctext x='67' y='211' fill-opacity='0.37'%3E1%3C/text%3E%3Ctext x='67' y='224' fill-opacity='0.44'%3EE%3C/text%3E%3Ctext x='67' y='237' fill='%23d8ffe6' fill-opacity='0.6'%3EM%3C/text%3E%3Ctext x='-82' y='200' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='-82' y='213' fill-opacity='0.09' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-82' y='226' fill-opacity='0.11' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='-82' y='239' fill-opacity='0.13' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='82' y='252' fill-opacity='0.15'%3E9%3C/text%3E%3Ctext x='-82' y='265' fill-opacity='0.18' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='82' y='278' fill-opacity='0.2'%3E2%3C/text%3E%3Ctext x='-82' y='291' fill-opacity='0.24' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='82' y='304' fill-opacity='0.27'%3E%25%3C/text%3E%3Ctext x='82' y='317' fill-opacity='0.31'%3EC%3C/text%3E%3Ctext x='82' y='330' fill-opacity='0.35'%3E%24%3C/text%3E%3Ctext x='82' y='343' fill-opacity='0.39'%3E4%3C/text%3E%3Ctext x='-82' y='356' fill-opacity='0.43' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='-82' y='369' fill-opacity='0.47' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-82' y='382' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='97' y='434' fill-opacity='0.08'%3E5%3C/text%3E%3Ctext x='97' y='447' fill-opacity='0.09'%3EL%3C/text%3E%3Ctext x='-97' y='460' fill-opacity='0.1' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='-97' y='473' fill-opacity='0.12' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='97' y='6' fill-opacity='0.14'%3EP%3C/text%3E%3Ctext x='97' y='19' fill-opacity='0.17'%3E1%3C/text%3E%3Ctext x='-97' y='32' fill-opacity='0.19' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='97' y='45' fill-opacity='0.22'%3ET%3C/text%3E%3Ctext x='97' y='58' fill-opacity='0.25'%3E%26amp%3B%3C/text%3E%3Ctext x='97' y='71' fill-opacity='0.28'%3EL%3C/text%3E%3Ctext x='97' y='84' fill-opacity='0.32'%3E1%3C/text%3E%3Ctext x='97' y='97' fill-opacity='0.36'%3E1%3C/text%3E%3Ctext x='-97' y='110' fill-opacity='0.39' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='97' y='123' fill-opacity='0.44'%3E3%3C/text%3E%3Ctext x='97' y='136' fill-opacity='0.48'%3ED%3C/text%3E%3Ctext x='97' y='149' fill='%23d8ffe6' fill-opacity='0.6'%3E5%3C/text%3E%3Ctext x='-112' y='147' fill-opacity='0.09' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='-112' y='160' fill-opacity='0.12' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-112' y='173' fill-opacity='0.17' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='-112' y='186' fill-opacity='0.22' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='112' y='199' fill-opacity='0.28'%3EB%3C/text%3E%3Ctext x='-112' y='212' fill-opacity='0.36' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='-112' y='225' fill-opacity='0.44' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='-112' y='238' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-127' y='109' fill-opacity='0.09' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='127' y='122' fill-opacity='0.11'%3E5%3C/text%3E%3Ctext x='127' y='135' fill-opacity='0.15'%3E%23%3C/text%3E%3Ctext x='127' y='148' fill-opacity='0.19'%3EN%3C/text%3E%3Ctext x='127' y='161' fill-opacity='0.25'%3EY%3C/text%3E%3Ctext x='127' y='174' fill-opacity='0.31'%3E5%3C/text%3E%3Ctext x='127' y='187' fill-opacity='0.37'%3E1%3C/text%3E%3Ctext x='-127' y='200' fill-opacity='0.44' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='127' y='213' fill='%23d8ffe6' fill-opacity='0.6'%3E%24%3C/text%3E%3Ctext x='142' y='194' fill-opacity='0.08'%3EE%3C/text%3E%3Ctext x='142' y='207' fill-opacity='0.09'%3E8%3C/text%3E%3Ctext x='142' y='220' fill-opacity='0.1'%3E%26amp%3B%3C/text%3E%3Ctext x='142' y='233' fill-opacity='0.12'%3ER%3C/text%3E%3Ctext x='-142' y='246' fill-opacity='0.14' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='142' y='259' fill-opacity='0.17'%3E%2B%3C/text%3E%3Ctext x='-142' y='272' fill-opacity='0.19' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='142' y='285' fill-opacity='0.22'%3E%2B%3C/text%3E%3Ctext x='142' y='298' fill-opacity='0.25'%3EH%3C/text%3E%3Ctext x='-142' y='311' fill-opacity='0.28' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='142' y='324' fill-opacity='0.32'%3EF%3C/text%3E%3Ctext x='-142' y='337' fill-opacity='0.36' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='142' y='350' fill-opacity='0.39'%3E9%3C/text%3E%3Ctext x='142' y='363' fill-opacity='0.44'%3EF%3C/text%3E%3Ctext x='142' y='376' fill-opacity='0.48'%3E%26amp%3B%3C/text%3E%3Ctext x='-142' y='389' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-157' y='96' fill-opacity='0.08' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-157' y='109' fill-opacity='0.11' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='157' y='122' fill-opacity='0.14'%3E9%3C/text%3E%3Ctext x='157' y='135' fill-opacity='0.18'%3EM%3C/text%3E%3Ctext x='-157' y='148' fill-opacity='0.22' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='157' y='161' fill-opacity='0.27'%3E6%3C/text%3E%3Ctext x='-157' y='174' fill-opacity='0.33' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='157' y='187' fill-opacity='0.39'%3EX%3C/text%3E%3Ctext x='157' y='200' fill-opacity='0.45'%3E0%3C/text%3E%3Ctext x='157' y='213' fill='%23d8ffe6' fill-opacity='0.6'%3E=%3C/text%3E%3Ctext x='172' y='256' fill-opacity='0.08'%3EL%3C/text%3E%3Ctext x='-172' y='269' fill-opacity='0.09' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-172' y='282' fill-opacity='0.1' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='172' y='295' fill-opacity='0.12'%3EF%3C/text%3E%3Ctext x='172' y='308' fill-opacity='0.14'%3E=%3C/text%3E%3Ctext x='172' y='321' fill-opacity='0.17'%3E%25%3C/text%3E%3Ctext x='172' y='334' fill-opacity='0.19'%3EZ%3C/text%3E%3Ctext x='172' y='347' fill-opacity='0.22'%3E%25%3C/text%3E%3Ctext x='172' y='360' fill-opacity='0.25'%3EB%3C/text%3E%3Ctext x='172' y='373' fill-opacity='0.28'%3E%2A%3C/text%3E%3Ctext x='172' y='386' fill-opacity='0.32'%3EH%3C/text%3E%3Ctext x='172' y='399' fill-opacity='0.36'%3E6%3C/text%3E%3Ctext x='172' y='412' fill-opacity='0.39'%3EF%3C/text%3E%3Ctext x='-172' y='425' fill-opacity='0.44' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='172' y='438' fill-opacity='0.48'%3E=%3C/text%3E%3Ctext x='172' y='451' fill='%23d8ffe6' fill-opacity='0.6'%3E1%3C/text%3E%3Ctext x='187' y='209' fill-opacity='0.08'%3EB%3C/text%3E%3Ctext x='187' y='222' fill-opacity='0.09'%3EN%3C/text%3E%3Ctext x='187' y='235' fill-opacity='0.11'%3EX%3C/text%3E%3Ctext x='-187' y='248' fill-opacity='0.13' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-187' y='261' fill-opacity='0.16' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='187' y='274' fill-opacity='0.19'%3EC%3C/text%3E%3Ctext x='187' y='287' fill-opacity='0.22'%3E6%3C/text%3E%3Ctext x='187' y='300' fill-opacity='0.26'%3E%2A%3C/text%3E%3Ctext x='187' y='313' fill-opacity='0.29'%3E%26lt%3B%3C/text%3E%3Ctext x='187' y='326' fill-opacity='0.33'%3ET%3C/text%3E%3Ctext x='187' y='339' fill-opacity='0.38'%3EZ%3C/text%3E%3Ctext x='-187' y='352' fill-opacity='0.42' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='187' y='365' fill-opacity='0.47'%3EB%3C/text%3E%3Ctext x='187' y='378' fill='%23d8ffe6' fill-opacity='0.6'%3E7%3C/text%3E%3Ctext x='-202' y='314' fill-opacity='0.08' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='202' y='327' fill-opacity='0.1'%3EX%3C/text%3E%3Ctext x='-202' y='340' fill-opacity='0.13' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='202' y='353' fill-opacity='0.16'%3EZ%3C/text%3E%3Ctext x='202' y='366' fill-opacity='0.2'%3ER%3C/text%3E%3Ctext x='-202' y='379' fill-opacity='0.24' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='202' y='392' fill-opacity='0.29'%3EY%3C/text%3E%3Ctext x='202' y='405' fill-opacity='0.34'%3E%C2%A6%3C/text%3E%3Ctext x='202' y='418' fill-opacity='0.4'%3EY%3C/text%3E%3Ctext x='-202' y='431' fill-opacity='0.46' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='202' y='444' fill='%23d8ffe6' fill-opacity='0.6'%3E4%3C/text%3E%3Ctext x='217' y='324' fill-opacity='0.09'%3E%26lt%3B%3C/text%3E%3Ctext x='217' y='337' fill-opacity='0.11'%3EE%3C/text%3E%3Ctext x='217' y='350' fill-opacity='0.15'%3E9%3C/text%3E%3Ctext x='217' y='363' fill-opacity='0.19'%3EZ%3C/text%3E%3Ctext x='217' y='376' fill-opacity='0.25'%3EL%3C/text%3E%3Ctext x='217' y='389' fill-opacity='0.31'%3E8%3C/text%3E%3Ctext x='217' y='402' fill-opacity='0.37'%3E%26lt%3B%3C/text%3E%3Ctext x='-217' y='415' fill-opacity='0.44' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='217' y='428' fill='%23d8ffe6' fill-opacity='0.6'%3EX%3C/text%3E%3Ctext x='232' y='218' fill-opacity='0.08'%3EB%3C/text%3E%3Ctext x='232' y='231' fill-opacity='0.09'%3EK%3C/text%3E%3Ctext x='-232' y='244' fill-opacity='0.1' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='232' y='257' fill-opacity='0.12'%3E%26gt%3B%3C/text%3E%3Ctext x='232' y='270' fill-opacity='0.14'%3E5%3C/text%3E%3Ctext x='-232' y='283' fill-opacity='0.17' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='232' y='296' fill-opacity='0.19'%3EM%3C/text%3E%3Ctext x='-232' y='309' fill-opacity='0.22' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='232' y='322' fill-opacity='0.25'%3E%40%3C/text%3E%3Ctext x='232' y='335' fill-opacity='0.28'%3E8%3C/text%3E%3Ctext x='232' y='348' fill-opacity='0.32'%3ER%3C/text%3E%3Ctext x='232' y='361' fill-opacity='0.36'%3E0%3C/text%3E%3Ctext x='232' y='374' fill-opacity='0.39'%3ED%3C/text%3E%3Ctext x='-232' y='387' fill-opacity='0.44' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='232' y='400' fill-opacity='0.48'%3E6%3C/text%3E%3Ctext x='-232' y='413' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-247' y='231' fill-opacity='0.08' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='247' y='244' fill-opacity='0.1'%3EY%3C/text%3E%3Ctext x='247' y='257' fill-opacity='0.13'%3EA%3C/text%3E%3Ctext x='247' y='270' fill-opacity='0.16'%3E%26amp%3B%3C/text%3E%3Ctext x='247' y='283' fill-opacity='0.2'%3E5%3C/text%3E%3Ctext x='247' y='296' fill-opacity='0.24'%3E%23%3C/text%3E%3Ctext x='-247' y='309' fill-opacity='0.29' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='247' y='322' fill-opacity='0.34'%3ED%3C/text%3E%3Ctext x='247' y='335' fill-opacity='0.4'%3E%2B%3C/text%3E%3Ctext x='247' y='348' fill-opacity='0.46'%3E7%3C/text%3E%3Ctext x='247' y='361' fill='%23d8ffe6' fill-opacity='0.6'%3EH%3C/text%3E%3Ctext x='262' y='423' fill-opacity='0.09'%3E%26lt%3B%3C/text%3E%3Ctext x='262' y='436' fill-opacity='0.12'%3E3%3C/text%3E%3Ctext x='262' y='449' fill-opacity='0.17'%3E9%3C/text%3E%3Ctext x='262' y='462' fill-opacity='0.22'%3EF%3C/text%3E%3Ctext x='262' y='475' fill-opacity='0.28'%3E%24%3C/text%3E%3Ctext x='-262' y='8' fill-opacity='0.36' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='262' y='21' fill-opacity='0.44'%3EN%3C/text%3E%3Ctext x='262' y='34' fill='%23d8ffe6' fill-opacity='0.6'%3E%40%3C/text%3E%3Ctext x='277' y='151' fill-opacity='0.08'%3ET%3C/text%3E%3Ctext x='-277' y='164' fill-opacity='0.09' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='277' y='177' fill-opacity='0.12'%3ET%3C/text%3E%3Ctext x='-277' y='190' fill-opacity='0.14' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='277' y='203' fill-opacity='0.17'%3E2%3C/text%3E%3Ctext x='277' y='216' fill-opacity='0.2'%3EP%3C/text%3E%3Ctext x='277' y='229' fill-opacity='0.24'%3E6%3C/text%3E%3Ctext x='277' y='242' fill-opacity='0.28'%3E%26gt%3B%3C/text%3E%3Ctext x='-277' y='255' fill-opacity='0.32' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='277' y='268' fill-opacity='0.37'%3EZ%3C/text%3E%3Ctext x='-277' y='281' fill-opacity='0.42' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='-277' y='294' fill-opacity='0.47' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='277' y='307' fill='%23d8ffe6' fill-opacity='0.6'%3E%C2%A6%3C/text%3E%3Ctext x='292' y='467' fill-opacity='0.09'%3EL%3C/text%3E%3Ctext x='-292' y='0' fill-opacity='0.11' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='292' y='13' fill-opacity='0.15'%3E3%3C/text%3E%3Ctext x='292' y='26' fill-opacity='0.19'%3EL%3C/text%3E%3Ctext x='292' y='39' fill-opacity='0.25'%3E%26gt%3B%3C/text%3E%3Ctext x='292' y='52' fill-opacity='0.31'%3E:%3C/text%3E%3Ctext x='-292' y='65' fill-opacity='0.37' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='292' y='78' fill-opacity='0.44'%3ED%3C/text%3E%3Ctext x='-292' y='91' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='307' y='162' fill-opacity='0.08'%3E8%3C/text%3E%3Ctext x='307' y='175' fill-opacity='0.11'%3E5%3C/text%3E%3Ctext x='307' y='188' fill-opacity='0.14'%3E2%3C/text%3E%3Ctext x='307' y='201' fill-opacity='0.18'%3E%23%3C/text%3E%3Ctext x='307' y='214' fill-opacity='0.22'%3E%24%3C/text%3E%3Ctext x='-307' y='227' fill-opacity='0.27' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='-307' y='240' fill-opacity='0.33' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='307' y='253' fill-opacity='0.39'%3E%26lt%3B%3C/text%3E%3Ctext x='307' y='266' fill-opacity='0.45'%3E3%3C/text%3E%3Ctext x='307' y='279' fill='%23d8ffe6' fill-opacity='0.6'%3E%24%3C/text%3E%3Ctext x='322' y='315' fill-opacity='0.09'%3E%26amp%3B%3C/text%3E%3Ctext x='-322' y='328' fill-opacity='0.12' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='322' y='341' fill-opacity='0.17'%3E%2A%3C/text%3E%3Ctext x='-322' y='354' fill-opacity='0.22' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='322' y='367' fill-opacity='0.28'%3EB%3C/text%3E%3Ctext x='322' y='380' fill-opacity='0.36'%3EZ%3C/text%3E%3Ctext x='322' y='393' fill-opacity='0.44'%3E0%3C/text%3E%3Ctext x='322' y='406' fill='%23d8ffe6' fill-opacity='0.6'%3E8%3C/text%3E%3Ctext x='-337' y='287' fill-opacity='0.08' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-337' y='300' fill-opacity='0.11' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='337' y='313' fill-opacity='0.14'%3E=%3C/text%3E%3Ctext x='337' y='326' fill-opacity='0.18'%3E%25%3C/text%3E%3Ctext x='337' y='339' fill-opacity='0.22'%3E3%3C/text%3E%3Ctext x='-337' y='352' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='337' y='365' fill-opacity='0.33'%3E7%3C/text%3E%3Ctext x='337' y='378' fill-opacity='0.39'%3EZ%3C/text%3E%3Ctext x='337' y='391' fill-opacity='0.45'%3EY%3C/text%3E%3Ctext x='337' y='404' fill='%23d8ffe6' fill-opacity='0.6'%3E0%3C/text%3E%3Ctext x='352' y='304' fill-opacity='0.08'%3E9%3C/text%3E%3Ctext x='352' y='317' fill-opacity='0.09'%3EZ%3C/text%3E%3Ctext x='352' y='330' fill-opacity='0.11'%3E5%3C/text%3E%3Ctext x='352' y='343' fill-opacity='0.13'%3ED%3C/text%3E%3Ctext x='352' y='356' fill-opacity='0.15'%3E0%3C/text%3E%3Ctext x='352' y='369' fill-opacity='0.18'%3E0%3C/text%3E%3Ctext x='352' y='382' fill-opacity='0.2'%3E7%3C/text%3E%3Ctext x='-352' y='395' fill-opacity='0.24' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-352' y='408' fill-opacity='0.27' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='-352' y='421' fill-opacity='0.31' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='-352' y='434' fill-opacity='0.35' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='352' y='447' fill-opacity='0.39'%3EB%3C/text%3E%3Ctext x='352' y='460' fill-opacity='0.43'%3ET%3C/text%3E%3Ctext x='352' y='473' fill-opacity='0.47'%3E9%3C/text%3E%3Ctext x='-352' y='6' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='367' y='285' fill-opacity='0.08'%3E%2A%3C/text%3E%3Ctext x='367' y='298' fill-opacity='0.09'%3EH%3C/text%3E%3Ctext x='367' y='311' fill-opacity='0.12'%3E3%3C/text%3E%3Ctext x='-367' y='324' fill-opacity='0.14' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='367' y='337' fill-opacity='0.17'%3E5%3C/text%3E%3Ctext x='367' y='350' fill-opacity='0.2'%3EM%3C/text%3E%3Ctext x='367' y='363' fill-opacity='0.24'%3EA%3C/text%3E%3Ctext x='367' y='376' fill-opacity='0.28'%3E%26gt%3B%3C/text%3E%3Ctext x='367' y='389' fill-opacity='0.32'%3EN%3C/text%3E%3Ctext x='367' y='402' fill-opacity='0.37'%3E%40%3C/text%3E%3Ctext x='367' y='415' fill-opacity='0.42'%3E%26lt%3B%3C/text%3E%3Ctext x='367' y='428' fill-opacity='0.47'%3E9%3C/text%3E%3Ctext x='367' y='441' fill='%23d8ffe6' fill-opacity='0.6'%3E7%3C/text%3E%3Ctext x='382' y='330' fill-opacity='0.09'%3EZ%3C/text%3E%3Ctext x='382' y='343' fill-opacity='0.12'%3E%2B%3C/text%3E%3Ctext x='-382' y='356' fill-opacity='0.17' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='-382' y='369' fill-opacity='0.22' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='-382' y='382' fill-opacity='0.28' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='382' y='395' fill-opacity='0.36'%3E%26amp%3B%3C/text%3E%3Ctext x='382' y='408' fill-opacity='0.44'%3E0%3C/text%3E%3Ctext x='382' y='421' fill='%23d8ffe6' fill-opacity='0.6'%3E%26amp%3B%3C/text%3E%3Ctext x='397' y='299' fill-opacity='0.08'%3EF%3C/text%3E%3Ctext x='397' y='312' fill-opacity='0.1'%3EX%3C/text%3E%3Ctext x='397' y='325' fill-opacity='0.12'%3EE%3C/text%3E%3Ctext x='397' y='338' fill-opacity='0.15'%3EL%3C/text%3E%3Ctext x='-397' y='351' fill-opacity='0.18' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='-397' y='364' fill-opacity='0.22' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='-397' y='377' fill-opacity='0.26' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='397' y='390' fill-opacity='0.31'%3E9%3C/text%3E%3Ctext x='-397' y='403' fill-opacity='0.36' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='397' y='416' fill-opacity='0.41'%3E%23%3C/text%3E%3Ctext x='-397' y='429' fill-opacity='0.46' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='397' y='442' fill='%23d8ffe6' fill-opacity='0.6'%3E5%3C/text%3E%3Ctext x='412' y='248' fill-opacity='0.08'%3EC%3C/text%3E%3Ctext x='-412' y='261' fill-opacity='0.1' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='412' y='274' fill-opacity='0.12'%3E3%3C/text%3E%3Ctext x='412' y='287' fill-opacity='0.15'%3E%2A%3C/text%3E%3Ctext x='412' y='300' fill-opacity='0.18'%3EH%3C/text%3E%3Ctext x='412' y='313' fill-opacity='0.22'%3E0%3C/text%3E%3Ctext x='412' y='326' fill-opacity='0.26'%3E%2A%3C/text%3E%3Ctext x='412' y='339' fill-opacity='0.31'%3E%24%3C/text%3E%3Ctext x='-412' y='352' fill-opacity='0.36' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='412' y='365' fill-opacity='0.41'%3E%25%3C/text%3E%3Ctext x='412' y='378' fill-opacity='0.46'%3EH%3C/text%3E%3Ctext x='-412' y='391' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-427' y='259' fill-opacity='0.08' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-427' y='272' fill-opacity='0.09' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='427' y='285' fill-opacity='0.11'%3EL%3C/text%3E%3Ctext x='427' y='298' fill-opacity='0.13'%3E%40%3C/text%3E%3Ctext x='427' y='311' fill-opacity='0.15'%3E%C2%A6%3C/text%3E%3Ctext x='-427' y='324' fill-opacity='0.18' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='427' y='337' fill-opacity='0.2'%3E%26gt%3B%3C/text%3E%3Ctext x='427' y='350' fill-opacity='0.24'%3E6%3C/text%3E%3Ctext x='427' y='363' fill-opacity='0.27'%3E%2A%3C/text%3E%3Ctext x='-427' y='376' fill-opacity='0.31' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-427' y='389' fill-opacity='0.35' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='427' y='402' fill-opacity='0.39'%3E%C2%A6%3C/text%3E%3Ctext x='-427' y='415' fill-opacity='0.43' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='427' y='428' fill-opacity='0.47'%3E%40%3C/text%3E%3Ctext x='-427' y='441' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='-442' y='473' fill-opacity='0.08' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='442' y='6' fill-opacity='0.11'%3E%2B%3C/text%3E%3Ctext x='442' y='19' fill-opacity='0.14'%3E%26amp%3B%3C/text%3E%3Ctext x='442' y='32' fill-opacity='0.18'%3EH%3C/text%3E%3Ctext x='-442' y='45' fill-opacity='0.22' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='442' y='58' fill-opacity='0.27'%3EB%3C/text%3E%3Ctext x='-442' y='71' fill-opacity='0.33' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='442' y='84' fill-opacity='0.39'%3E%23%3C/text%3E%3Ctext x='442' y='97' fill-opacity='0.45'%3E%2A%3C/text%3E%3Ctext x='442' y='110' fill='%23d8ffe6' fill-opacity='0.6'%3E4%3C/text%3E%3Ctext x='457' y='327' fill-opacity='0.08'%3E7%3C/text%3E%3Ctext x='-457' y='340' fill-opacity='0.1' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-457' y='353' fill-opacity='0.12' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='457' y='366' fill-opacity='0.15'%3E5%3C/text%3E%3Ctext x='457' y='379' fill-opacity='0.18'%3E:%3C/text%3E%3Ctext x='457' y='392' fill-opacity='0.22'%3E%2B%3C/text%3E%3Ctext x='457' y='405' fill-opacity='0.26'%3ET%3C/text%3E%3Ctext x='-457' y='418' fill-opacity='0.31' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='457' y='431' fill-opacity='0.36'%3EH%3C/text%3E%3Ctext x='457' y='444' fill-opacity='0.41'%3E3%3C/text%3E%3Ctext x='457' y='457' fill-opacity='0.46'%3E1%3C/text%3E%3Ctext x='-457' y='470' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='-472' y='262' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-472' y='275' fill-opacity='0.09' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='472' y='288' fill-opacity='0.1'%3E0%3C/text%3E%3Ctext x='472' y='301' fill-opacity='0.12'%3EM%3C/text%3E%3Ctext x='472' y='314' fill-opacity='0.14'%3E%2B%3C/text%3E%3Ctext x='472' y='327' fill-opacity='0.17'%3E6%3C/text%3E%3Ctext x='-472' y='340' fill-opacity='0.19' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='472' y='353' fill-opacity='0.22'%3E7%3C/text%3E%3Ctext x='-472' y='366' fill-opacity='0.25' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='472' y='379' fill-opacity='0.28'%3EF%3C/text%3E%3Ctext x='472' y='392' fill-opacity='0.32'%3E0%3C/text%3E%3Ctext x='472' y='405' fill-opacity='0.36'%3EC%3C/text%3E%3Ctext x='472' y='418' fill-opacity='0.39'%3EA%3C/text%3E%3Ctext x='-472' y='431' fill-opacity='0.44' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='472' y='444' fill-opacity='0.48'%3ET%3C/text%3E%3Ctext x='472' y='457' fill='%23d8ffe6' fill-opacity='0.6'%3E8%3C/text%3E%3Ctext x='487' y='49' fill-opacity='0.08'%3E1%3C/text%3E%3Ctext x='487' y='62' fill-opacity='0.1'%3E%2B%3C/text%3E%3Ctext x='487' y='75' fill-opacity='0.12'%3EN%3C/text%3E%3Ctext x='-487' y='88' fill-opacity='0.15' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-487' y='101' fill-opacity='0.18' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='487' y='114' fill-opacity='0.22'%3EE%3C/text%3E%3Ctext x='487' y='127' fill-opacity='0.26'%3EB%3C/text%3E%3Ctext x='487' y='140' fill-opacity='0.31'%3E%23%3C/text%3E%3Ctext x='487' y='153' fill-opacity='0.36'%3E%2B%3C/text%3E%3Ctext x='487' y='166' fill-opacity='0.41'%3EK%3C/text%3E%3Ctext x='-487' y='179' fill-opacity='0.46' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='487' y='192' fill='%23d8ffe6' fill-opacity='0.6'%3EK%3C/text%3E%3Ctext x='-502' y='151' fill-opacity='0.08' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='-502' y='164' fill-opacity='0.1' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-502' y='177' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-502' y='190' fill-opacity='0.16' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='502' y='203' fill-opacity='0.2'%3ED%3C/text%3E%3Ctext x='-502' y='216' fill-opacity='0.24' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='502' y='229' fill-opacity='0.29'%3EC%3C/text%3E%3Ctext x='502' y='242' fill-opacity='0.34'%3E=%3C/text%3E%3Ctext x='502' y='255' fill-opacity='0.4'%3EF%3C/text%3E%3Ctext x='502' y='268' fill-opacity='0.46'%3E6%3C/text%3E%3Ctext x='502' y='281' fill='%23d8ffe6' fill-opacity='0.6'%3EZ%3C/text%3E%3Ctext x='517' y='29' fill-opacity='0.08'%3E9%3C/text%3E%3Ctext x='517' y='42' fill-opacity='0.11'%3E1%3C/text%3E%3Ctext x='-517' y='55' fill-opacity='0.14' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='517' y='68' fill-opacity='0.18'%3E8%3C/text%3E%3Ctext x='-517' y='81' fill-opacity='0.22' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='517' y='94' fill-opacity='0.27'%3ET%3C/text%3E%3Ctext x='-517' y='107' fill-opacity='0.33' transform='scale%28-1,1%29'%3EZ%3C/text%3E%3Ctext x='-517' y='120' fill-opacity='0.39' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='517' y='133' fill-opacity='0.45'%3EB%3C/text%3E%3Ctext x='517' y='146' fill='%23d8ffe6' fill-opacity='0.6'%3EE%3C/text%3E%3Ctext x='532' y='100' fill-opacity='0.08'%3E5%3C/text%3E%3Ctext x='532' y='113' fill-opacity='0.09'%3E%26amp%3B%3C/text%3E%3Ctext x='-532' y='126' fill-opacity='0.11' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='532' y='139' fill-opacity='0.13'%3E8%3C/text%3E%3Ctext x='532' y='152' fill-opacity='0.15'%3EC%3C/text%3E%3Ctext x='-532' y='165' fill-opacity='0.18' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='532' y='178' fill-opacity='0.2'%3E%C2%A6%3C/text%3E%3Ctext x='532' y='191' fill-opacity='0.24'%3E3%3C/text%3E%3Ctext x='-532' y='204' fill-opacity='0.27' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='-532' y='217' fill-opacity='0.31' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='532' y='230' fill-opacity='0.35'%3EZ%3C/text%3E%3Ctext x='-532' y='243' fill-opacity='0.39' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-532' y='256' fill-opacity='0.43' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='532' y='269' fill-opacity='0.47'%3E%40%3C/text%3E%3Ctext x='-532' y='282' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='547' y='359' fill-opacity='0.08'%3E%40%3C/text%3E%3Ctext x='547' y='372' fill-opacity='0.1'%3E0%3C/text%3E%3Ctext x='547' y='385' fill-opacity='0.13'%3E%2B%3C/text%3E%3Ctext x='-547' y='398' fill-opacity='0.16' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='547' y='411' fill-opacity='0.2'%3EF%3C/text%3E%3Ctext x='547' y='424' fill-opacity='0.24'%3EN%3C/text%3E%3Ctext x='547' y='437' fill-opacity='0.29'%3EX%3C/text%3E%3Ctext x='-547' y='450' fill-opacity='0.34' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='547' y='463' fill-opacity='0.4'%3E6%3C/text%3E%3Ctext x='547' y='476' fill-opacity='0.46'%3E%26gt%3B%3C/text%3E%3Ctext x='547' y='9' fill='%23d8ffe6' fill-opacity='0.6'%3E1%3C/text%3E%3Ctext x='-562' y='275' fill-opacity='0.09' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='-562' y='288' fill-opacity='0.12' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-562' y='301' fill-opacity='0.17' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='-562' y='314' fill-opacity='0.22' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-562' y='327' fill-opacity='0.28' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='-562' y='340' fill-opacity='0.36' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='562' y='353' fill-opacity='0.44'%3E%26amp%3B%3C/text%3E%3Ctext x='562' y='366' fill='%23d8ffe6' fill-opacity='0.6'%3E%2A%3C/text%3E%3Ctext x='577' y='359' fill-opacity='0.08'%3E6%3C/text%3E%3Ctext x='577' y='372' fill-opacity='0.09'%3E6%3C/text%3E%3Ctext x='-577' y='385' fill-opacity='0.12' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='577' y='398' fill-opacity='0.14'%3E%2A%3C/text%3E%3Ctext x='577' y='411' fill-opacity='0.17'%3E:%3C/text%3E%3Ctext x='-577' y='424' fill-opacity='0.2' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='577' y='437' fill-opacity='0.24'%3EY%3C/text%3E%3Ctext x='577' y='450' fill-opacity='0.28'%3E%24%3C/text%3E%3Ctext x='-577' y='463' fill-opacity='0.32' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='577' y='476' fill-opacity='0.37'%3E%40%3C/text%3E%3Ctext x='-577' y='9' fill-opacity='0.42' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='577' y='22' fill-opacity='0.47'%3E1%3C/text%3E%3Ctext x='577' y='35' fill='%23d8ffe6' fill-opacity='0.6'%3EX%3C/text%3E%3Ctext x='-592' y='305' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='592' y='318' fill-opacity='0.09'%3E3%3C/text%3E%3Ctext x='592' y='331' fill-opacity='0.11'%3EP%3C/text%3E%3Ctext x='592' y='344' fill-opacity='0.13'%3EP%3C/text%3E%3Ctext x='592' y='357' fill-opacity='0.15'%3E%40%3C/text%3E%3Ctext x='592' y='370' fill-opacity='0.18'%3EN%3C/text%3E%3Ctext x='-592' y='383' fill-opacity='0.2' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='-592' y='396' fill-opacity='0.24' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-592' y='409' fill-opacity='0.27' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='592' y='422' fill-opacity='0.31'%3E=%3C/text%3E%3Ctext x='592' y='435' fill-opacity='0.35'%3E0%3C/text%3E%3Ctext x='-592' y='448' fill-opacity='0.39' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='592' y='461' fill-opacity='0.43'%3EN%3C/text%3E%3Ctext x='592' y='474' fill-opacity='0.47'%3E:%3C/text%3E%3Ctext x='-592' y='7' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='607' y='203' fill-opacity='0.08'%3E2%3C/text%3E%3Ctext x='-607' y='216' fill-opacity='0.09' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='607' y='229' fill-opacity='0.12'%3EK%3C/text%3E%3Ctext x='607' y='242' fill-opacity='0.14'%3EK%3C/text%3E%3Ctext x='607' y='255' fill-opacity='0.17'%3E2%3C/text%3E%3Ctext x='-607' y='268' fill-opacity='0.2' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='607' y='281' fill-opacity='0.24'%3E0%3C/text%3E%3Ctext x='-607' y='294' fill-opacity='0.28' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='-607' y='307' fill-opacity='0.32' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-607' y='320' fill-opacity='0.37' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='607' y='333' fill-opacity='0.42'%3E%26amp%3B%3C/text%3E%3Ctext x='607' y='346' fill-opacity='0.47'%3E:%3C/text%3E%3Ctext x='607' y='359' fill='%23d8ffe6' fill-opacity='0.6'%3E5%3C/text%3E%3Ctext x='-622' y='273' fill-opacity='0.09' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='622' y='286' fill-opacity='0.12'%3E8%3C/text%3E%3Ctext x='622' y='299' fill-opacity='0.17'%3EZ%3C/text%3E%3Ctext x='-622' y='312' fill-opacity='0.22' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='622' y='325' fill-opacity='0.28'%3E5%3C/text%3E%3Ctext x='622' y='338' fill-opacity='0.36'%3EL%3C/text%3E%3Ctext x='-622' y='351' fill-opacity='0.44' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='-622' y='364' fill='%23d8ffe6' fill-opacity='0.6' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='637' y='363' fill-opacity='0.08'%3E%2A%3C/text%3E%3Ctext x='637' y='376' fill-opacity='0.1'%3EM%3C/text%3E%3Ctext x='637' y='389' fill-opacity='0.13'%3E%26lt%3B%3C/text%3E%3Ctext x='-637' y='402' fill-opacity='0.16' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='-637' y='415' fill-opacity='0.2' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='637' y='428' fill-opacity='0.24'%3E%24%3C/text%3E%3Ctext x='637' y='441' fill-opacity='0.29'%3E%25%3C/text%3E%3Ctext x='-637' y='454' fill-opacity='0.34' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='-637' y='467' fill-opacity='0.4' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='637' y='0' fill-opacity='0.46'%3EN%3C/text%3E%3Ctext x='637' y='13' fill='%23d8ffe6' fill-opacity='0.6'%3EL%3C/text%3E%3Ctext x='652' y='110' fill-opacity='0.08'%3E3%3C/text%3E%3Ctext x='652' y='123' fill-opacity='0.11'%3EA%3C/text%3E%3Ctext x='652' y='136' fill-opacity='0.14'%3E%26amp%3B%3C/text%3E%3Ctext x='652' y='149' fill-opacity='0.18'%3E%2B%3C/text%3E%3Ctext x='652' y='162' fill-opacity='0.22'%3E%C2%A6%3C/text%3E%3Ctext x='652' y='175' fill-opacity='0.27'%3E%2B%3C/text%3E%3Ctext x='652' y='188' fill-opacity='0.33'%3E6%3C/text%3E%3Ctext x='652' y='201' fill-opacity='0.39'%3E9%3C/text%3E%3Ctext x='-652' y='214' fill-opacity='0.45' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='652' y='227' fill='%23d8ffe6' fill-opacity='0.6'%3EC%3C/text%3E%3Ctext x='-667' y='435' fill-opacity='0.08' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-667' y='448' fill-opacity='0.11' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='667' y='461' fill-opacity='0.14'%3E8%3C/text%3E%3Ctext x='-667' y='474' fill-opacity='0.18' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='667' y='7' fill-opacity='0.22'%3E%23%3C/text%3E%3Ctext x='667' y='20' fill-opacity='0.27'%3E%26gt%3B%3C/text%3E%3Ctext x='-667' y='33' fill-opacity='0.33' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='667' y='46' fill-opacity='0.39'%3EK%3C/text%3E%3Ctext x='-667' y='59' fill-opacity='0.45' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='667' y='72' fill='%23d8ffe6' fill-opacity='0.6'%3E%2B%3C/text%3E%3Ctext x='682' y='147' fill-opacity='0.08'%3EL%3C/text%3E%3Ctext x='682' y='160' fill-opacity='0.1'%3E%C2%A6%3C/text%3E%3Ctext x='682' y='173' fill-opacity='0.13'%3EX%3C/text%3E%3Ctext x='682' y='186' fill-opacity='0.16'%3E0%3C/text%3E%3Ctext x='682' y='199' fill-opacity='0.2'%3E%26gt%3B%3C/text%3E%3Ctext x='-682' y='212' fill-opacity='0.24' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='682' y='225' fill-opacity='0.29'%3EM%3C/text%3E%3Ctext x='682' y='238' fill-opacity='0.34'%3E=%3C/text%3E%3Ctext x='-682' y='251' fill-opacity='0.4' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='-682' y='264' fill-opacity='0.46' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='682' y='277' fill='%23d8ffe6' fill-opacity='0.6'%3E%26amp%3B%3C/text%3E%3C/svg%3E") repeat !important; opacity: .7; animation: arrmada-pluie-fond 13s linear infinite; }
body::after { z-index: 0; top: -640px; height: calc(100% + 640px); background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='924' height='640' font-family='monospace' font-size='18' font-weight='700' text-anchor='middle' fill='%2322e06b'%3E%3Ctext x='11' y='333' fill-opacity='0.14'%3E=%3C/text%3E%3Ctext x='-11' y='351' fill-opacity='0.17' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='11' y='369' fill-opacity='0.21'%3EH%3C/text%3E%3Ctext x='-11' y='387' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='11' y='405' fill-opacity='0.33'%3E%24%3C/text%3E%3Ctext x='11' y='423' fill-opacity='0.4'%3E%24%3C/text%3E%3Ctext x='11' y='441' fill-opacity='0.48'%3E=%3C/text%3E%3Ctext x='11' y='459' fill-opacity='0.57'%3E%C2%A6%3C/text%3E%3Ctext x='11' y='477' fill-opacity='0.66'%3E=%3C/text%3E%3Ctext x='-11' y='495' fill-opacity='0.76' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='11' y='513' fill='%23d8ffe6' fill-opacity='1.0'%3ER%3C/text%3E%3Ctext x='33' y='10' fill-opacity='0.13'%3E4%3C/text%3E%3Ctext x='33' y='28' fill-opacity='0.14'%3E6%3C/text%3E%3Ctext x='33' y='46' fill-opacity='0.16'%3E:%3C/text%3E%3Ctext x='33' y='64' fill-opacity='0.19'%3E%23%3C/text%3E%3Ctext x='33' y='82' fill-opacity='0.22'%3E9%3C/text%3E%3Ctext x='33' y='100' fill-opacity='0.25'%3EZ%3C/text%3E%3Ctext x='33' y='118' fill-opacity='0.29'%3E%2B%3C/text%3E%3Ctext x='-33' y='136' fill-opacity='0.32' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='33' y='154' fill-opacity='0.37'%3E%C2%A6%3C/text%3E%3Ctext x='-33' y='172' fill-opacity='0.41' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='33' y='190' fill-opacity='0.46'%3EN%3C/text%3E%3Ctext x='33' y='208' fill-opacity='0.51'%3E4%3C/text%3E%3Ctext x='-33' y='226' fill-opacity='0.57' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='33' y='244' fill-opacity='0.62'%3EL%3C/text%3E%3Ctext x='33' y='262' fill-opacity='0.68'%3E:%3C/text%3E%3Ctext x='33' y='280' fill-opacity='0.74'%3EZ%3C/text%3E%3Ctext x='-33' y='298' fill-opacity='0.8' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-33' y='316' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='-55' y='192' fill-opacity='0.13' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='55' y='210' fill-opacity='0.15'%3E%40%3C/text%3E%3Ctext x='55' y='228' fill-opacity='0.18'%3ER%3C/text%3E%3Ctext x='55' y='246' fill-opacity='0.22'%3E2%3C/text%3E%3Ctext x='55' y='264' fill-opacity='0.26'%3E0%3C/text%3E%3Ctext x='55' y='282' fill-opacity='0.31'%3EM%3C/text%3E%3Ctext x='-55' y='300' fill-opacity='0.37' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='55' y='318' fill-opacity='0.43'%3EM%3C/text%3E%3Ctext x='55' y='336' fill-opacity='0.49'%3E6%3C/text%3E%3Ctext x='-55' y='354' fill-opacity='0.56' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='55' y='372' fill-opacity='0.63'%3E%26gt%3B%3C/text%3E%3Ctext x='-55' y='390' fill-opacity='0.71' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='55' y='408' fill-opacity='0.79'%3E%24%3C/text%3E%3Ctext x='55' y='426' fill='%23d8ffe6' fill-opacity='1.0'%3E9%3C/text%3E%3Ctext x='-77' y='420' fill-opacity='0.13' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='77' y='438' fill-opacity='0.14'%3E%C2%A6%3C/text%3E%3Ctext x='-77' y='456' fill-opacity='0.17' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-77' y='474' fill-opacity='0.19' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='77' y='492' fill-opacity='0.23'%3E%C2%A6%3C/text%3E%3Ctext x='77' y='510' fill-opacity='0.26'%3E%2A%3C/text%3E%3Ctext x='77' y='528' fill-opacity='0.3'%3E3%3C/text%3E%3Ctext x='-77' y='546' fill-opacity='0.34' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='77' y='564' fill-opacity='0.39'%3EF%3C/text%3E%3Ctext x='-77' y='582' fill-opacity='0.44' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='77' y='600' fill-opacity='0.49'%3E6%3C/text%3E%3Ctext x='-77' y='618' fill-opacity='0.55' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='77' y='636' fill-opacity='0.61'%3EC%3C/text%3E%3Ctext x='-77' y='14' fill-opacity='0.67' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='77' y='32' fill-opacity='0.73'%3EE%3C/text%3E%3Ctext x='77' y='50' fill-opacity='0.8'%3E%25%3C/text%3E%3Ctext x='77' y='68' fill='%23d8ffe6' fill-opacity='1.0'%3E2%3C/text%3E%3Ctext x='-99' y='635' fill-opacity='0.14' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='99' y='13' fill-opacity='0.17'%3EA%3C/text%3E%3Ctext x='-99' y='31' fill-opacity='0.21' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='-99' y='49' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='-99' y='67' fill-opacity='0.33' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='99' y='85' fill-opacity='0.4'%3E%26gt%3B%3C/text%3E%3Ctext x='-99' y='103' fill-opacity='0.48' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='99' y='121' fill-opacity='0.57'%3EX%3C/text%3E%3Ctext x='-99' y='139' fill-opacity='0.66' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='99' y='157' fill-opacity='0.76'%3EM%3C/text%3E%3Ctext x='-99' y='175' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='-121' y='249' fill-opacity='0.14' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='-121' y='267' fill-opacity='0.19' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='121' y='285' fill-opacity='0.25'%3EL%3C/text%3E%3Ctext x='-121' y='303' fill-opacity='0.32' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='121' y='321' fill-opacity='0.41'%3E%24%3C/text%3E%3Ctext x='121' y='339' fill-opacity='0.51'%3EP%3C/text%3E%3Ctext x='121' y='357' fill-opacity='0.62'%3E4%3C/text%3E%3Ctext x='121' y='375' fill-opacity='0.74'%3E=%3C/text%3E%3Ctext x='121' y='393' fill='%23d8ffe6' fill-opacity='1.0'%3ER%3C/text%3E%3Ctext x='-143' y='396' fill-opacity='0.14' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='143' y='414' fill-opacity='0.17'%3EF%3C/text%3E%3Ctext x='143' y='432' fill-opacity='0.21'%3EK%3C/text%3E%3Ctext x='143' y='450' fill-opacity='0.27'%3EP%3C/text%3E%3Ctext x='143' y='468' fill-opacity='0.33'%3EF%3C/text%3E%3Ctext x='-143' y='486' fill-opacity='0.4' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='143' y='504' fill-opacity='0.48'%3E%24%3C/text%3E%3Ctext x='143' y='522' fill-opacity='0.57'%3E8%3C/text%3E%3Ctext x='143' y='540' fill-opacity='0.66'%3E%2A%3C/text%3E%3Ctext x='-143' y='558' fill-opacity='0.76' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='-143' y='576' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='-165' y='414' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='165' y='432' fill-opacity='0.15'%3E%26lt%3B%3C/text%3E%3Ctext x='165' y='450' fill-opacity='0.18'%3EE%3C/text%3E%3Ctext x='165' y='468' fill-opacity='0.22'%3E8%3C/text%3E%3Ctext x='165' y='486' fill-opacity='0.26'%3EH%3C/text%3E%3Ctext x='165' y='504' fill-opacity='0.31'%3E%2B%3C/text%3E%3Ctext x='165' y='522' fill-opacity='0.37'%3ET%3C/text%3E%3Ctext x='165' y='540' fill-opacity='0.43'%3EY%3C/text%3E%3Ctext x='-165' y='558' fill-opacity='0.49' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='165' y='576' fill-opacity='0.56'%3E7%3C/text%3E%3Ctext x='165' y='594' fill-opacity='0.63'%3E5%3C/text%3E%3Ctext x='165' y='612' fill-opacity='0.71'%3EK%3C/text%3E%3Ctext x='-165' y='630' fill-opacity='0.79' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='-165' y='8' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='187' y='15' fill-opacity='0.13'%3E5%3C/text%3E%3Ctext x='-187' y='33' fill-opacity='0.15' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-187' y='51' fill-opacity='0.18' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='187' y='69' fill-opacity='0.22'%3ET%3C/text%3E%3Ctext x='-187' y='87' fill-opacity='0.26' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-187' y='105' fill-opacity='0.31' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-187' y='123' fill-opacity='0.37' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='-187' y='141' fill-opacity='0.43' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='187' y='159' fill-opacity='0.49'%3EY%3C/text%3E%3Ctext x='187' y='177' fill-opacity='0.56'%3E%2A%3C/text%3E%3Ctext x='187' y='195' fill-opacity='0.63'%3E8%3C/text%3E%3Ctext x='-187' y='213' fill-opacity='0.71' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='187' y='231' fill-opacity='0.79'%3ER%3C/text%3E%3Ctext x='187' y='249' fill='%23d8ffe6' fill-opacity='1.0'%3E1%3C/text%3E%3Ctext x='209' y='473' fill-opacity='0.14'%3EY%3C/text%3E%3Ctext x='-209' y='491' fill-opacity='0.17' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='-209' y='509' fill-opacity='0.21' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='209' y='527' fill-opacity='0.27'%3E%26amp%3B%3C/text%3E%3Ctext x='209' y='545' fill-opacity='0.33'%3E2%3C/text%3E%3Ctext x='-209' y='563' fill-opacity='0.4' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='209' y='581' fill-opacity='0.48'%3EC%3C/text%3E%3Ctext x='209' y='599' fill-opacity='0.57'%3E9%3C/text%3E%3Ctext x='209' y='617' fill-opacity='0.66'%3E2%3C/text%3E%3Ctext x='209' y='635' fill-opacity='0.76'%3EB%3C/text%3E%3Ctext x='209' y='13' fill='%23d8ffe6' fill-opacity='1.0'%3EE%3C/text%3E%3Ctext x='231' y='533' fill-opacity='0.13'%3E=%3C/text%3E%3Ctext x='-231' y='551' fill-opacity='0.16' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='-231' y='569' fill-opacity='0.2' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='231' y='587' fill-opacity='0.25'%3EL%3C/text%3E%3Ctext x='231' y='605' fill-opacity='0.3'%3E%25%3C/text%3E%3Ctext x='231' y='623' fill-opacity='0.37'%3E3%3C/text%3E%3Ctext x='-231' y='1' fill-opacity='0.44' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='-231' y='19' fill-opacity='0.51' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='231' y='37' fill-opacity='0.59'%3ER%3C/text%3E%3Ctext x='231' y='55' fill-opacity='0.68'%3E5%3C/text%3E%3Ctext x='231' y='73' fill-opacity='0.77'%3EY%3C/text%3E%3Ctext x='-231' y='91' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='253' y='92' fill-opacity='0.13'%3E=%3C/text%3E%3Ctext x='253' y='110' fill-opacity='0.16'%3EP%3C/text%3E%3Ctext x='253' y='128' fill-opacity='0.19'%3E%2B%3C/text%3E%3Ctext x='253' y='146' fill-opacity='0.23'%3ED%3C/text%3E%3Ctext x='253' y='164' fill-opacity='0.28'%3E:%3C/text%3E%3Ctext x='253' y='182' fill-opacity='0.34'%3E8%3C/text%3E%3Ctext x='-253' y='200' fill-opacity='0.4' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='-253' y='218' fill-opacity='0.46' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='-253' y='236' fill-opacity='0.54' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='253' y='254' fill-opacity='0.61'%3EF%3C/text%3E%3Ctext x='253' y='272' fill-opacity='0.69'%3EF%3C/text%3E%3Ctext x='253' y='290' fill-opacity='0.78'%3EA%3C/text%3E%3Ctext x='-253' y='308' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EZ%3C/text%3E%3Ctext x='275' y='318' fill-opacity='0.14'%3E8%3C/text%3E%3Ctext x='275' y='336' fill-opacity='0.18'%3E%26gt%3B%3C/text%3E%3Ctext x='275' y='354' fill-opacity='0.23'%3EF%3C/text%3E%3Ctext x='275' y='372' fill-opacity='0.29'%3E0%3C/text%3E%3Ctext x='-275' y='390' fill-opacity='0.37' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='275' y='408' fill-opacity='0.45'%3ER%3C/text%3E%3Ctext x='275' y='426' fill-opacity='0.54'%3E8%3C/text%3E%3Ctext x='275' y='444' fill-opacity='0.64'%3E9%3C/text%3E%3Ctext x='-275' y='462' fill-opacity='0.75' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='275' y='480' fill='%23d8ffe6' fill-opacity='1.0'%3E7%3C/text%3E%3Ctext x='297' y='173' fill-opacity='0.13'%3E9%3C/text%3E%3Ctext x='297' y='191' fill-opacity='0.14'%3E%2A%3C/text%3E%3Ctext x='297' y='209' fill-opacity='0.16'%3EY%3C/text%3E%3Ctext x='297' y='227' fill-opacity='0.19'%3E7%3C/text%3E%3Ctext x='297' y='245' fill-opacity='0.22'%3E0%3C/text%3E%3Ctext x='-297' y='263' fill-opacity='0.25' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-297' y='281' fill-opacity='0.29' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='297' y='299' fill-opacity='0.32'%3E7%3C/text%3E%3Ctext x='297' y='317' fill-opacity='0.37'%3E%2B%3C/text%3E%3Ctext x='-297' y='335' fill-opacity='0.41' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='297' y='353' fill-opacity='0.46'%3E%2A%3C/text%3E%3Ctext x='-297' y='371' fill-opacity='0.51' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='-297' y='389' fill-opacity='0.57' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='297' y='407' fill-opacity='0.62'%3E%2A%3C/text%3E%3Ctext x='-297' y='425' fill-opacity='0.68' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='297' y='443' fill-opacity='0.74'%3EP%3C/text%3E%3Ctext x='-297' y='461' fill-opacity='0.8' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='297' y='479' fill='%23d8ffe6' fill-opacity='1.0'%3E%26gt%3B%3C/text%3E%3Ctext x='-319' y='500' fill-opacity='0.14' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='319' y='518' fill-opacity='0.17'%3ER%3C/text%3E%3Ctext x='319' y='536' fill-opacity='0.21'%3EL%3C/text%3E%3Ctext x='319' y='554' fill-opacity='0.27'%3EH%3C/text%3E%3Ctext x='-319' y='572' fill-opacity='0.33' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-319' y='590' fill-opacity='0.4' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='319' y='608' fill-opacity='0.48'%3EY%3C/text%3E%3Ctext x='319' y='626' fill-opacity='0.57'%3EL%3C/text%3E%3Ctext x='319' y='4' fill-opacity='0.66'%3E%C2%A6%3C/text%3E%3Ctext x='-319' y='22' fill-opacity='0.76' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='319' y='40' fill='%23d8ffe6' fill-opacity='1.0'%3EM%3C/text%3E%3Ctext x='341' y='334' fill-opacity='0.13'%3EB%3C/text%3E%3Ctext x='-341' y='352' fill-opacity='0.15' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='-341' y='370' fill-opacity='0.18' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='341' y='388' fill-opacity='0.22'%3ET%3C/text%3E%3Ctext x='-341' y='406' fill-opacity='0.26' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='-341' y='424' fill-opacity='0.31' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='341' y='442' fill-opacity='0.37'%3EY%3C/text%3E%3Ctext x='341' y='460' fill-opacity='0.43'%3ED%3C/text%3E%3Ctext x='341' y='478' fill-opacity='0.49'%3E%26gt%3B%3C/text%3E%3Ctext x='341' y='496' fill-opacity='0.56'%3EM%3C/text%3E%3Ctext x='-341' y='514' fill-opacity='0.63' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-341' y='532' fill-opacity='0.71' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='341' y='550' fill-opacity='0.79'%3E%2B%3C/text%3E%3Ctext x='-341' y='568' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='363' y='40' fill-opacity='0.13'%3E%2B%3C/text%3E%3Ctext x='363' y='58' fill-opacity='0.14'%3ED%3C/text%3E%3Ctext x='-363' y='76' fill-opacity='0.15' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='363' y='94' fill-opacity='0.17'%3E:%3C/text%3E%3Ctext x='-363' y='112' fill-opacity='0.2' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='363' y='130' fill-opacity='0.22'%3E3%3C/text%3E%3Ctext x='363' y='148' fill-opacity='0.25'%3EZ%3C/text%3E%3Ctext x='363' y='166' fill-opacity='0.28'%3E4%3C/text%3E%3Ctext x='363' y='184' fill-opacity='0.31'%3EB%3C/text%3E%3Ctext x='363' y='202' fill-opacity='0.35'%3EA%3C/text%3E%3Ctext x='363' y='220' fill-opacity='0.39'%3E0%3C/text%3E%3Ctext x='363' y='238' fill-opacity='0.43'%3E%40%3C/text%3E%3Ctext x='-363' y='256' fill-opacity='0.47' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='363' y='274' fill-opacity='0.51'%3E5%3C/text%3E%3Ctext x='363' y='292' fill-opacity='0.56'%3E%C2%A6%3C/text%3E%3Ctext x='363' y='310' fill-opacity='0.61'%3E%24%3C/text%3E%3Ctext x='363' y='328' fill-opacity='0.65'%3E9%3C/text%3E%3Ctext x='363' y='346' fill-opacity='0.71'%3E%26amp%3B%3C/text%3E%3Ctext x='363' y='364' fill-opacity='0.76'%3E3%3C/text%3E%3Ctext x='363' y='382' fill-opacity='0.81'%3EP%3C/text%3E%3Ctext x='363' y='400' fill='%23d8ffe6' fill-opacity='1.0'%3EM%3C/text%3E%3Ctext x='385' y='431' fill-opacity='0.13'%3E%26lt%3B%3C/text%3E%3Ctext x='-385' y='449' fill-opacity='0.16' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='385' y='467' fill-opacity='0.19'%3EP%3C/text%3E%3Ctext x='385' y='485' fill-opacity='0.23'%3E1%3C/text%3E%3Ctext x='385' y='503' fill-opacity='0.28'%3EE%3C/text%3E%3Ctext x='385' y='521' fill-opacity='0.34'%3E%2B%3C/text%3E%3Ctext x='385' y='539' fill-opacity='0.4'%3E9%3C/text%3E%3Ctext x='385' y='557' fill-opacity='0.46'%3ET%3C/text%3E%3Ctext x='385' y='575' fill-opacity='0.54'%3EZ%3C/text%3E%3Ctext x='385' y='593' fill-opacity='0.61'%3EF%3C/text%3E%3Ctext x='-385' y='611' fill-opacity='0.69' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='-385' y='629' fill-opacity='0.78' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='385' y='7' fill='%23d8ffe6' fill-opacity='1.0'%3EC%3C/text%3E%3Ctext x='407' y='114' fill-opacity='0.14'%3EH%3C/text%3E%3Ctext x='407' y='132' fill-opacity='0.17'%3EC%3C/text%3E%3Ctext x='407' y='150' fill-opacity='0.21'%3EH%3C/text%3E%3Ctext x='407' y='168' fill-opacity='0.27'%3EE%3C/text%3E%3Ctext x='407' y='186' fill-opacity='0.33'%3EE%3C/text%3E%3Ctext x='407' y='204' fill-opacity='0.4'%3E7%3C/text%3E%3Ctext x='407' y='222' fill-opacity='0.48'%3E%25%3C/text%3E%3Ctext x='407' y='240' fill-opacity='0.57'%3EZ%3C/text%3E%3Ctext x='-407' y='258' fill-opacity='0.66' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='407' y='276' fill-opacity='0.76'%3E:%3C/text%3E%3Ctext x='407' y='294' fill='%23d8ffe6' fill-opacity='1.0'%3E7%3C/text%3E%3Ctext x='429' y='527' fill-opacity='0.14'%3E%2A%3C/text%3E%3Ctext x='429' y='545' fill-opacity='0.19'%3EY%3C/text%3E%3Ctext x='429' y='563' fill-opacity='0.25'%3EC%3C/text%3E%3Ctext x='-429' y='581' fill-opacity='0.32' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='429' y='599' fill-opacity='0.41'%3E3%3C/text%3E%3Ctext x='429' y='617' fill-opacity='0.51'%3E3%3C/text%3E%3Ctext x='429' y='635' fill-opacity='0.62'%3E0%3C/text%3E%3Ctext x='429' y='13' fill-opacity='0.74'%3ED%3C/text%3E%3Ctext x='429' y='31' fill='%23d8ffe6' fill-opacity='1.0'%3E7%3C/text%3E%3Ctext x='451' y='436' fill-opacity='0.13'%3E5%3C/text%3E%3Ctext x='451' y='454' fill-opacity='0.14'%3EC%3C/text%3E%3Ctext x='-451' y='472' fill-opacity='0.15' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='451' y='490' fill-opacity='0.17'%3EP%3C/text%3E%3Ctext x='451' y='508' fill-opacity='0.19'%3E0%3C/text%3E%3Ctext x='-451' y='526' fill-opacity='0.21' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='451' y='544' fill-opacity='0.24'%3E:%3C/text%3E%3Ctext x='451' y='562' fill-opacity='0.27'%3ER%3C/text%3E%3Ctext x='451' y='580' fill-opacity='0.3'%3E2%3C/text%3E%3Ctext x='-451' y='598' fill-opacity='0.33' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='-451' y='616' fill-opacity='0.37' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='-451' y='634' fill-opacity='0.4' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='-451' y='12' fill-opacity='0.44' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='451' y='30' fill-opacity='0.48'%3EC%3C/text%3E%3Ctext x='451' y='48' fill-opacity='0.53'%3E1%3C/text%3E%3Ctext x='451' y='66' fill-opacity='0.57'%3E%25%3C/text%3E%3Ctext x='451' y='84' fill-opacity='0.62'%3E1%3C/text%3E%3Ctext x='451' y='102' fill-opacity='0.66'%3E4%3C/text%3E%3Ctext x='-451' y='120' fill-opacity='0.71' transform='scale%28-1,1%29'%3EB%3C/text%3E%3Ctext x='451' y='138' fill-opacity='0.76'%3EL%3C/text%3E%3Ctext x='451' y='156' fill-opacity='0.82'%3EX%3C/text%3E%3Ctext x='451' y='174' fill='%23d8ffe6' fill-opacity='1.0'%3E%25%3C/text%3E%3Ctext x='473' y='551' fill-opacity='0.13'%3EK%3C/text%3E%3Ctext x='-473' y='569' fill-opacity='0.14' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='473' y='587' fill-opacity='0.16'%3E9%3C/text%3E%3Ctext x='473' y='605' fill-opacity='0.18'%3E%26lt%3B%3C/text%3E%3Ctext x='-473' y='623' fill-opacity='0.21' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='473' y='1' fill-opacity='0.24'%3E%26amp%3B%3C/text%3E%3Ctext x='473' y='19' fill-opacity='0.27'%3E%26lt%3B%3C/text%3E%3Ctext x='473' y='37' fill-opacity='0.31'%3E%2B%3C/text%3E%3Ctext x='-473' y='55' fill-opacity='0.35' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='473' y='73' fill-opacity='0.39'%3EP%3C/text%3E%3Ctext x='473' y='91' fill-opacity='0.43'%3EM%3C/text%3E%3Ctext x='473' y='109' fill-opacity='0.48'%3E%25%3C/text%3E%3Ctext x='-473' y='127' fill-opacity='0.53' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='473' y='145' fill-opacity='0.58'%3ET%3C/text%3E%3Ctext x='473' y='163' fill-opacity='0.63'%3EP%3C/text%3E%3Ctext x='473' y='181' fill-opacity='0.69'%3EX%3C/text%3E%3Ctext x='-473' y='199' fill-opacity='0.75' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='473' y='217' fill-opacity='0.81'%3E%25%3C/text%3E%3Ctext x='-473' y='235' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-495' y='470' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='495' y='488' fill-opacity='0.14'%3E9%3C/text%3E%3Ctext x='-495' y='506' fill-opacity='0.15' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-495' y='524' fill-opacity='0.17' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='495' y='542' fill-opacity='0.19'%3EH%3C/text%3E%3Ctext x='495' y='560' fill-opacity='0.21'%3E%40%3C/text%3E%3Ctext x='495' y='578' fill-opacity='0.24'%3E8%3C/text%3E%3Ctext x='495' y='596' fill-opacity='0.27'%3E2%3C/text%3E%3Ctext x='495' y='614' fill-opacity='0.3'%3E6%3C/text%3E%3Ctext x='495' y='632' fill-opacity='0.33'%3E=%3C/text%3E%3Ctext x='495' y='10' fill-opacity='0.37'%3E6%3C/text%3E%3Ctext x='495' y='28' fill-opacity='0.4'%3EL%3C/text%3E%3Ctext x='495' y='46' fill-opacity='0.44'%3EF%3C/text%3E%3Ctext x='495' y='64' fill-opacity='0.48'%3E9%3C/text%3E%3Ctext x='495' y='82' fill-opacity='0.53'%3EM%3C/text%3E%3Ctext x='495' y='100' fill-opacity='0.57'%3EP%3C/text%3E%3Ctext x='495' y='118' fill-opacity='0.62'%3E:%3C/text%3E%3Ctext x='495' y='136' fill-opacity='0.66'%3EF%3C/text%3E%3Ctext x='495' y='154' fill-opacity='0.71'%3E%23%3C/text%3E%3Ctext x='-495' y='172' fill-opacity='0.76' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='495' y='190' fill-opacity='0.82'%3EP%3C/text%3E%3Ctext x='495' y='208' fill='%23d8ffe6' fill-opacity='1.0'%3E%26lt%3B%3C/text%3E%3Ctext x='517' y='249' fill-opacity='0.13'%3EF%3C/text%3E%3Ctext x='-517' y='267' fill-opacity='0.14' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='517' y='285' fill-opacity='0.16'%3E0%3C/text%3E%3Ctext x='517' y='303' fill-opacity='0.18'%3E%2A%3C/text%3E%3Ctext x='517' y='321' fill-opacity='0.2'%3EY%3C/text%3E%3Ctext x='517' y='339' fill-opacity='0.23'%3EM%3C/text%3E%3Ctext x='-517' y='357' fill-opacity='0.26' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='517' y='375' fill-opacity='0.29'%3EM%3C/text%3E%3Ctext x='517' y='393' fill-opacity='0.33'%3EH%3C/text%3E%3Ctext x='517' y='411' fill-opacity='0.37'%3E%23%3C/text%3E%3Ctext x='-517' y='429' fill-opacity='0.41' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='517' y='447' fill-opacity='0.45'%3EC%3C/text%3E%3Ctext x='517' y='465' fill-opacity='0.5'%3E5%3C/text%3E%3Ctext x='517' y='483' fill-opacity='0.54'%3EM%3C/text%3E%3Ctext x='517' y='501' fill-opacity='0.59'%3E%2A%3C/text%3E%3Ctext x='517' y='519' fill-opacity='0.64'%3E=%3C/text%3E%3Ctext x='517' y='537' fill-opacity='0.7'%3E4%3C/text%3E%3Ctext x='517' y='555' fill-opacity='0.75'%3EN%3C/text%3E%3Ctext x='517' y='573' fill-opacity='0.81'%3EK%3C/text%3E%3Ctext x='-517' y='591' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='-539' y='168' fill-opacity='0.13' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='-539' y='186' fill-opacity='0.14' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='539' y='204' fill-opacity='0.16'%3EY%3C/text%3E%3Ctext x='-539' y='222' fill-opacity='0.19' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='539' y='240' fill-opacity='0.22'%3E:%3C/text%3E%3Ctext x='-539' y='258' fill-opacity='0.25' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='539' y='276' fill-opacity='0.29'%3E3%3C/text%3E%3Ctext x='-539' y='294' fill-opacity='0.32' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='539' y='312' fill-opacity='0.37'%3E4%3C/text%3E%3Ctext x='-539' y='330' fill-opacity='0.41' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='-539' y='348' fill-opacity='0.46' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='539' y='366' fill-opacity='0.51'%3EK%3C/text%3E%3Ctext x='539' y='384' fill-opacity='0.57'%3E0%3C/text%3E%3Ctext x='-539' y='402' fill-opacity='0.62' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='539' y='420' fill-opacity='0.68'%3EN%3C/text%3E%3Ctext x='539' y='438' fill-opacity='0.74'%3E1%3C/text%3E%3Ctext x='539' y='456' fill-opacity='0.8'%3EY%3C/text%3E%3Ctext x='-539' y='474' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='-561' y='424' fill-opacity='0.13' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='561' y='442' fill-opacity='0.14'%3EP%3C/text%3E%3Ctext x='561' y='460' fill-opacity='0.16'%3E%26amp%3B%3C/text%3E%3Ctext x='561' y='478' fill-opacity='0.18'%3E%2A%3C/text%3E%3Ctext x='561' y='496' fill-opacity='0.2'%3E1%3C/text%3E%3Ctext x='561' y='514' fill-opacity='0.23'%3E%40%3C/text%3E%3Ctext x='-561' y='532' fill-opacity='0.26' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='-561' y='550' fill-opacity='0.29' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='-561' y='568' fill-opacity='0.33' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='561' y='586' fill-opacity='0.37'%3E9%3C/text%3E%3Ctext x='561' y='604' fill-opacity='0.41'%3E5%3C/text%3E%3Ctext x='561' y='622' fill-opacity='0.45'%3ET%3C/text%3E%3Ctext x='561' y='0' fill-opacity='0.5'%3E%24%3C/text%3E%3Ctext x='-561' y='18' fill-opacity='0.54' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='561' y='36' fill-opacity='0.59'%3E%26amp%3B%3C/text%3E%3Ctext x='561' y='54' fill-opacity='0.64'%3EE%3C/text%3E%3Ctext x='561' y='72' fill-opacity='0.7'%3EH%3C/text%3E%3Ctext x='561' y='90' fill-opacity='0.75'%3E%26lt%3B%3C/text%3E%3Ctext x='561' y='108' fill-opacity='0.81'%3EM%3C/text%3E%3Ctext x='561' y='126' fill='%23d8ffe6' fill-opacity='1.0'%3E%23%3C/text%3E%3Ctext x='583' y='464' fill-opacity='0.13'%3EK%3C/text%3E%3Ctext x='583' y='482' fill-opacity='0.15'%3E%C2%A6%3C/text%3E%3Ctext x='-583' y='500' fill-opacity='0.17' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='583' y='518' fill-opacity='0.2'%3E%23%3C/text%3E%3Ctext x='-583' y='536' fill-opacity='0.24' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='583' y='554' fill-opacity='0.28'%3EE%3C/text%3E%3Ctext x='583' y='572' fill-opacity='0.32'%3E5%3C/text%3E%3Ctext x='-583' y='590' fill-opacity='0.37' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='583' y='608' fill-opacity='0.42'%3E%24%3C/text%3E%3Ctext x='583' y='626' fill-opacity='0.47'%3E%23%3C/text%3E%3Ctext x='583' y='4' fill-opacity='0.53'%3EH%3C/text%3E%3Ctext x='583' y='22' fill-opacity='0.59'%3ET%3C/text%3E%3Ctext x='583' y='40' fill-opacity='0.66'%3EB%3C/text%3E%3Ctext x='583' y='58' fill-opacity='0.73'%3EA%3C/text%3E%3Ctext x='583' y='76' fill-opacity='0.8'%3ER%3C/text%3E%3Ctext x='583' y='94' fill='%23d8ffe6' fill-opacity='1.0'%3EF%3C/text%3E%3Ctext x='605' y='510' fill-opacity='0.14'%3ER%3C/text%3E%3Ctext x='605' y='528' fill-opacity='0.17'%3EX%3C/text%3E%3Ctext x='605' y='546' fill-opacity='0.21'%3EN%3C/text%3E%3Ctext x='-605' y='564' fill-opacity='0.27' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='-605' y='582' fill-opacity='0.33' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='605' y='600' fill-opacity='0.4'%3EY%3C/text%3E%3Ctext x='-605' y='618' fill-opacity='0.48' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='605' y='636' fill-opacity='0.57'%3E%40%3C/text%3E%3Ctext x='605' y='14' fill-opacity='0.66'%3EX%3C/text%3E%3Ctext x='-605' y='32' fill-opacity='0.76' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='-605' y='50' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='627' y='444' fill-opacity='0.14'%3EE%3C/text%3E%3Ctext x='627' y='462' fill-opacity='0.17'%3EN%3C/text%3E%3Ctext x='-627' y='480' fill-opacity='0.21' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='-627' y='498' fill-opacity='0.27' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='627' y='516' fill-opacity='0.33'%3E%40%3C/text%3E%3Ctext x='627' y='534' fill-opacity='0.4'%3E%26lt%3B%3C/text%3E%3Ctext x='627' y='552' fill-opacity='0.48'%3EK%3C/text%3E%3Ctext x='627' y='570' fill-opacity='0.57'%3E8%3C/text%3E%3Ctext x='-627' y='588' fill-opacity='0.66' transform='scale%28-1,1%29'%3EL%3C/text%3E%3Ctext x='627' y='606' fill-opacity='0.76'%3E0%3C/text%3E%3Ctext x='-627' y='624' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='-649' y='624' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='649' y='2' fill-opacity='0.14'%3E3%3C/text%3E%3Ctext x='649' y='20' fill-opacity='0.17'%3ED%3C/text%3E%3Ctext x='-649' y='38' fill-opacity='0.19' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='-649' y='56' fill-opacity='0.23' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='649' y='74' fill-opacity='0.26'%3E8%3C/text%3E%3Ctext x='649' y='92' fill-opacity='0.3'%3EM%3C/text%3E%3Ctext x='-649' y='110' fill-opacity='0.34' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='-649' y='128' fill-opacity='0.39' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='-649' y='146' fill-opacity='0.44' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='-649' y='164' fill-opacity='0.49' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='649' y='182' fill-opacity='0.55'%3EA%3C/text%3E%3Ctext x='-649' y='200' fill-opacity='0.61' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='649' y='218' fill-opacity='0.67'%3EP%3C/text%3E%3Ctext x='649' y='236' fill-opacity='0.73'%3EY%3C/text%3E%3Ctext x='649' y='254' fill-opacity='0.8'%3E2%3C/text%3E%3Ctext x='649' y='272' fill='%23d8ffe6' fill-opacity='1.0'%3EC%3C/text%3E%3Ctext x='671' y='15' fill-opacity='0.15'%3E8%3C/text%3E%3Ctext x='671' y='33' fill-opacity='0.2'%3EE%3C/text%3E%3Ctext x='671' y='51' fill-opacity='0.28'%3E6%3C/text%3E%3Ctext x='671' y='69' fill-opacity='0.37'%3E3%3C/text%3E%3Ctext x='-671' y='87' fill-opacity='0.47' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='-671' y='105' fill-opacity='0.59' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='671' y='123' fill-opacity='0.73'%3E%26gt%3B%3C/text%3E%3Ctext x='671' y='141' fill='%23d8ffe6' fill-opacity='1.0'%3E%C2%A6%3C/text%3E%3Ctext x='-693' y='183' fill-opacity='0.14' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='693' y='201' fill-opacity='0.17'%3E%24%3C/text%3E%3Ctext x='693' y='219' fill-opacity='0.21'%3E7%3C/text%3E%3Ctext x='693' y='237' fill-opacity='0.27'%3E%26gt%3B%3C/text%3E%3Ctext x='-693' y='255' fill-opacity='0.33' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='693' y='273' fill-opacity='0.4'%3ED%3C/text%3E%3Ctext x='693' y='291' fill-opacity='0.48'%3EE%3C/text%3E%3Ctext x='693' y='309' fill-opacity='0.57'%3EK%3C/text%3E%3Ctext x='-693' y='327' fill-opacity='0.66' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='693' y='345' fill-opacity='0.76'%3E4%3C/text%3E%3Ctext x='693' y='363' fill='%23d8ffe6' fill-opacity='1.0'%3EC%3C/text%3E%3Ctext x='715' y='417' fill-opacity='0.13'%3E%23%3C/text%3E%3Ctext x='-715' y='435' fill-opacity='0.14' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='715' y='453' fill-opacity='0.16'%3E2%3C/text%3E%3Ctext x='-715' y='471' fill-opacity='0.18' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='715' y='489' fill-opacity='0.2'%3EP%3C/text%3E%3Ctext x='715' y='507' fill-opacity='0.23'%3EK%3C/text%3E%3Ctext x='715' y='525' fill-opacity='0.26'%3EN%3C/text%3E%3Ctext x='715' y='543' fill-opacity='0.29'%3EX%3C/text%3E%3Ctext x='715' y='561' fill-opacity='0.33'%3EX%3C/text%3E%3Ctext x='715' y='579' fill-opacity='0.37'%3EZ%3C/text%3E%3Ctext x='-715' y='597' fill-opacity='0.41' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='715' y='615' fill-opacity='0.45'%3E:%3C/text%3E%3Ctext x='715' y='633' fill-opacity='0.5'%3EH%3C/text%3E%3Ctext x='715' y='11' fill-opacity='0.54'%3EX%3C/text%3E%3Ctext x='715' y='29' fill-opacity='0.59'%3EC%3C/text%3E%3Ctext x='715' y='47' fill-opacity='0.64'%3E5%3C/text%3E%3Ctext x='715' y='65' fill-opacity='0.7'%3E2%3C/text%3E%3Ctext x='715' y='83' fill-opacity='0.75'%3E3%3C/text%3E%3Ctext x='-715' y='101' fill-opacity='0.81' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='715' y='119' fill='%23d8ffe6' fill-opacity='1.0'%3E%2B%3C/text%3E%3Ctext x='-737' y='323' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='737' y='341' fill-opacity='0.15'%3E%26lt%3B%3C/text%3E%3Ctext x='737' y='359' fill-opacity='0.18'%3E%25%3C/text%3E%3Ctext x='-737' y='377' fill-opacity='0.21' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='737' y='395' fill-opacity='0.25'%3EX%3C/text%3E%3Ctext x='737' y='413' fill-opacity='0.29'%3E4%3C/text%3E%3Ctext x='-737' y='431' fill-opacity='0.34' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='-737' y='449' fill-opacity='0.39' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='737' y='467' fill-opacity='0.45'%3E%24%3C/text%3E%3Ctext x='-737' y='485' fill-opacity='0.51' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='737' y='503' fill-opacity='0.58'%3E%26lt%3B%3C/text%3E%3Ctext x='737' y='521' fill-opacity='0.64'%3ER%3C/text%3E%3Ctext x='737' y='539' fill-opacity='0.72'%3E%26lt%3B%3C/text%3E%3Ctext x='-737' y='557' fill-opacity='0.79' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='737' y='575' fill='%23d8ffe6' fill-opacity='1.0'%3E%C2%A6%3C/text%3E%3Ctext x='759' y='209' fill-opacity='0.13'%3EA%3C/text%3E%3Ctext x='759' y='227' fill-opacity='0.15'%3EF%3C/text%3E%3Ctext x='759' y='245' fill-opacity='0.17'%3E9%3C/text%3E%3Ctext x='-759' y='263' fill-opacity='0.2' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='-759' y='281' fill-opacity='0.24' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='759' y='299' fill-opacity='0.28'%3ET%3C/text%3E%3Ctext x='-759' y='317' fill-opacity='0.32' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='759' y='335' fill-opacity='0.37'%3E9%3C/text%3E%3Ctext x='-759' y='353' fill-opacity='0.42' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='759' y='371' fill-opacity='0.47'%3ER%3C/text%3E%3Ctext x='759' y='389' fill-opacity='0.53'%3E%C2%A6%3C/text%3E%3Ctext x='759' y='407' fill-opacity='0.59'%3E%2B%3C/text%3E%3Ctext x='759' y='425' fill-opacity='0.66'%3EK%3C/text%3E%3Ctext x='759' y='443' fill-opacity='0.73'%3E%2B%3C/text%3E%3Ctext x='759' y='461' fill-opacity='0.8'%3E%2B%3C/text%3E%3Ctext x='759' y='479' fill='%23d8ffe6' fill-opacity='1.0'%3EB%3C/text%3E%3Ctext x='781' y='153' fill-opacity='0.15'%3E8%3C/text%3E%3Ctext x='781' y='171' fill-opacity='0.2'%3E%C2%A6%3C/text%3E%3Ctext x='781' y='189' fill-opacity='0.28'%3ET%3C/text%3E%3Ctext x='-781' y='207' fill-opacity='0.37' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='-781' y='225' fill-opacity='0.47' transform='scale%28-1,1%29'%3E%23%3C/text%3E%3Ctext x='-781' y='243' fill-opacity='0.59' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='-781' y='261' fill-opacity='0.73' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='-781' y='279' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='-803' y='331' fill-opacity='0.13' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='-803' y='349' fill-opacity='0.16' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='803' y='367' fill-opacity='0.2'%3E%26gt%3B%3C/text%3E%3Ctext x='-803' y='385' fill-opacity='0.25' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='803' y='403' fill-opacity='0.3'%3EL%3C/text%3E%3Ctext x='803' y='421' fill-opacity='0.37'%3ET%3C/text%3E%3Ctext x='803' y='439' fill-opacity='0.44'%3E%2B%3C/text%3E%3Ctext x='803' y='457' fill-opacity='0.51'%3E2%3C/text%3E%3Ctext x='803' y='475' fill-opacity='0.59'%3EL%3C/text%3E%3Ctext x='803' y='493' fill-opacity='0.68'%3E=%3C/text%3E%3Ctext x='803' y='511' fill-opacity='0.77'%3EH%3C/text%3E%3Ctext x='803' y='529' fill='%23d8ffe6' fill-opacity='1.0'%3EX%3C/text%3E%3Ctext x='825' y='132' fill-opacity='0.13'%3EC%3C/text%3E%3Ctext x='825' y='150' fill-opacity='0.14'%3E%25%3C/text%3E%3Ctext x='-825' y='168' fill-opacity='0.15' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-825' y='186' fill-opacity='0.17' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='825' y='204' fill-opacity='0.19'%3E%2B%3C/text%3E%3Ctext x='825' y='222' fill-opacity='0.21'%3E%C2%A6%3C/text%3E%3Ctext x='-825' y='240' fill-opacity='0.24' transform='scale%28-1,1%29'%3E1%3C/text%3E%3Ctext x='825' y='258' fill-opacity='0.27'%3E%40%3C/text%3E%3Ctext x='825' y='276' fill-opacity='0.3'%3E%2A%3C/text%3E%3Ctext x='825' y='294' fill-opacity='0.33'%3E=%3C/text%3E%3Ctext x='-825' y='312' fill-opacity='0.37' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='825' y='330' fill-opacity='0.4'%3E4%3C/text%3E%3Ctext x='-825' y='348' fill-opacity='0.44' transform='scale%28-1,1%29'%3E%26gt%3B%3C/text%3E%3Ctext x='825' y='366' fill-opacity='0.48'%3E0%3C/text%3E%3Ctext x='825' y='384' fill-opacity='0.53'%3EC%3C/text%3E%3Ctext x='825' y='402' fill-opacity='0.57'%3E2%3C/text%3E%3Ctext x='825' y='420' fill-opacity='0.62'%3EL%3C/text%3E%3Ctext x='825' y='438' fill-opacity='0.66'%3EX%3C/text%3E%3Ctext x='-825' y='456' fill-opacity='0.71' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='825' y='474' fill-opacity='0.76'%3E4%3C/text%3E%3Ctext x='-825' y='492' fill-opacity='0.82' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='825' y='510' fill='%23d8ffe6' fill-opacity='1.0'%3E5%3C/text%3E%3Ctext x='-847' y='220' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='847' y='238' fill-opacity='0.14'%3EC%3C/text%3E%3Ctext x='847' y='256' fill-opacity='0.17'%3E%26lt%3B%3C/text%3E%3Ctext x='847' y='274' fill-opacity='0.19'%3E%23%3C/text%3E%3Ctext x='847' y='292' fill-opacity='0.23'%3EZ%3C/text%3E%3Ctext x='847' y='310' fill-opacity='0.26'%3E8%3C/text%3E%3Ctext x='847' y='328' fill-opacity='0.3'%3E3%3C/text%3E%3Ctext x='-847' y='346' fill-opacity='0.34' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='847' y='364' fill-opacity='0.39'%3EC%3C/text%3E%3Ctext x='-847' y='382' fill-opacity='0.44' transform='scale%28-1,1%29'%3E0%3C/text%3E%3Ctext x='-847' y='400' fill-opacity='0.49' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='-847' y='418' fill-opacity='0.55' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='-847' y='436' fill-opacity='0.61' transform='scale%28-1,1%29'%3EX%3C/text%3E%3Ctext x='847' y='454' fill-opacity='0.67'%3EM%3C/text%3E%3Ctext x='847' y='472' fill-opacity='0.73'%3E:%3C/text%3E%3Ctext x='-847' y='490' fill-opacity='0.8' transform='scale%28-1,1%29'%3E3%3C/text%3E%3Ctext x='847' y='508' fill='%23d8ffe6' fill-opacity='1.0'%3EF%3C/text%3E%3Ctext x='-869' y='446' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%24%3C/text%3E%3Ctext x='-869' y='464' fill-opacity='0.14' transform='scale%28-1,1%29'%3EC%3C/text%3E%3Ctext x='869' y='482' fill-opacity='0.15'%3ED%3C/text%3E%3Ctext x='869' y='500' fill-opacity='0.17'%3ET%3C/text%3E%3Ctext x='869' y='518' fill-opacity='0.2'%3E%26gt%3B%3C/text%3E%3Ctext x='869' y='536' fill-opacity='0.22'%3E9%3C/text%3E%3Ctext x='-869' y='554' fill-opacity='0.25' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='869' y='572' fill-opacity='0.28'%3E%23%3C/text%3E%3Ctext x='-869' y='590' fill-opacity='0.31' transform='scale%28-1,1%29'%3EN%3C/text%3E%3Ctext x='869' y='608' fill-opacity='0.35'%3E4%3C/text%3E%3Ctext x='869' y='626' fill-opacity='0.39'%3E%40%3C/text%3E%3Ctext x='-869' y='4' fill-opacity='0.43' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='-869' y='22' fill-opacity='0.47' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='869' y='40' fill-opacity='0.51'%3ED%3C/text%3E%3Ctext x='869' y='58' fill-opacity='0.56'%3E%25%3C/text%3E%3Ctext x='869' y='76' fill-opacity='0.61'%3EY%3C/text%3E%3Ctext x='-869' y='94' fill-opacity='0.65' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='-869' y='112' fill-opacity='0.71' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='869' y='130' fill-opacity='0.76'%3E=%3C/text%3E%3Ctext x='-869' y='148' fill-opacity='0.81' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='869' y='166' fill='%23d8ffe6' fill-opacity='1.0'%3E4%3C/text%3E%3Ctext x='891' y='509' fill-opacity='0.14'%3E0%3C/text%3E%3Ctext x='891' y='527' fill-opacity='0.18'%3E%23%3C/text%3E%3Ctext x='891' y='545' fill-opacity='0.23'%3EA%3C/text%3E%3Ctext x='891' y='563' fill-opacity='0.29'%3EL%3C/text%3E%3Ctext x='891' y='581' fill-opacity='0.37'%3E%24%3C/text%3E%3Ctext x='891' y='599' fill-opacity='0.45'%3E9%3C/text%3E%3Ctext x='891' y='617' fill-opacity='0.54'%3ED%3C/text%3E%3Ctext x='-891' y='635' fill-opacity='0.64' transform='scale%28-1,1%29'%3E%2A%3C/text%3E%3Ctext x='891' y='13' fill-opacity='0.75'%3E5%3C/text%3E%3Ctext x='-891' y='31' fill='%23d8ffe6' fill-opacity='1.0' transform='scale%28-1,1%29'%3EZ%3C/text%3E%3Ctext x='913' y='263' fill-opacity='0.13'%3E%2B%3C/text%3E%3Ctext x='913' y='281' fill-opacity='0.14'%3E9%3C/text%3E%3Ctext x='-913' y='299' fill-opacity='0.16' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='-913' y='317' fill-opacity='0.18' transform='scale%28-1,1%29'%3E%2B%3C/text%3E%3Ctext x='913' y='335' fill-opacity='0.21'%3EE%3C/text%3E%3Ctext x='913' y='353' fill-opacity='0.24'%3EN%3C/text%3E%3Ctext x='-913' y='371' fill-opacity='0.27' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-913' y='389' fill-opacity='0.31' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='-913' y='407' fill-opacity='0.35' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='913' y='425' fill-opacity='0.39'%3EE%3C/text%3E%3Ctext x='-913' y='443' fill-opacity='0.43' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='913' y='461' fill-opacity='0.48'%3E9%3C/text%3E%3Ctext x='913' y='479' fill-opacity='0.53'%3EE%3C/text%3E%3Ctext x='-913' y='497' fill-opacity='0.58' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='913' y='515' fill-opacity='0.63'%3E9%3C/text%3E%3Ctext x='-913' y='533' fill-opacity='0.69' transform='scale%28-1,1%29'%3E=%3C/text%3E%3Ctext x='-913' y='551' fill-opacity='0.75' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='-913' y='569' fill-opacity='0.81' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='913' y='587' fill='%23d8ffe6' fill-opacity='1.0'%3ED%3C/text%3E%3C/svg%3E") repeat !important; animation: arrmada-pluie 8s linear infinite;
  -webkit-mask-image: radial-gradient(ellipse at center, transparent 0, rgba(0,0,0,.35) 28%, #000 62%); mask-image: radial-gradient(ellipse at center, transparent 0, rgba(0,0,0,.35) 28%, #000 62%); }
html::after { z-index: 2; top: -900px; height: calc(100% + 900px); background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='1100' height='900' font-family='monospace' font-size='28' font-weight='700' text-anchor='middle' fill='%2322e06b'%3E%3Ctext x='-27' y='536' fill-opacity='0.13' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='-27' y='564' fill-opacity='0.18' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='27' y='592' fill-opacity='0.25'%3E%26gt%3B%3C/text%3E%3Ctext x='-27' y='620' fill-opacity='0.33' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='27' y='648' fill-opacity='0.43'%3EK%3C/text%3E%3Ctext x='27' y='676' fill-opacity='0.53'%3E%26amp%3B%3C/text%3E%3Ctext x='-27' y='704' fill-opacity='0.65' transform='scale%28-1,1%29'%3E5%3C/text%3E%3Ctext x='-27' y='732' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='82' y='783' fill-opacity='0.16'%3E%25%3C/text%3E%3Ctext x='82' y='811' fill-opacity='0.26'%3E2%3C/text%3E%3Ctext x='82' y='839' fill-opacity='0.41'%3E6%3C/text%3E%3Ctext x='-82' y='867' fill-opacity='0.58' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='82' y='895' fill='%23d8ffe6' fill-opacity='0.9'%3E9%3C/text%3E%3Ctext x='137' y='51' fill-opacity='0.16'%3EP%3C/text%3E%3Ctext x='-137' y='79' fill-opacity='0.26' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-137' y='107' fill-opacity='0.41' transform='scale%28-1,1%29'%3ET%3C/text%3E%3Ctext x='137' y='135' fill-opacity='0.58'%3EM%3C/text%3E%3Ctext x='137' y='163' fill='%23d8ffe6' fill-opacity='0.9'%3E%23%3C/text%3E%3Ctext x='192' y='764' fill-opacity='0.13'%3E7%3C/text%3E%3Ctext x='192' y='792' fill-opacity='0.18'%3E%26amp%3B%3C/text%3E%3Ctext x='-192' y='820' fill-opacity='0.25' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='192' y='848' fill-opacity='0.33'%3E:%3C/text%3E%3Ctext x='192' y='876' fill-opacity='0.43'%3EZ%3C/text%3E%3Ctext x='192' y='4' fill-opacity='0.53'%3E8%3C/text%3E%3Ctext x='-192' y='32' fill-opacity='0.65' transform='scale%28-1,1%29'%3ER%3C/text%3E%3Ctext x='192' y='60' fill='%23d8ffe6' fill-opacity='0.9'%3EA%3C/text%3E%3Ctext x='-247' y='678' fill-opacity='0.18' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='-247' y='706' fill-opacity='0.33' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='-247' y='734' fill-opacity='0.53' transform='scale%28-1,1%29'%3EH%3C/text%3E%3Ctext x='-247' y='762' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='302' y='508' fill-opacity='0.15'%3E%24%3C/text%3E%3Ctext x='302' y='536' fill-opacity='0.22'%3EN%3C/text%3E%3Ctext x='302' y='564' fill-opacity='0.33'%3EA%3C/text%3E%3Ctext x='302' y='592' fill-opacity='0.46'%3E2%3C/text%3E%3Ctext x='302' y='620' fill-opacity='0.61'%3ET%3C/text%3E%3Ctext x='302' y='648' fill='%23d8ffe6' fill-opacity='0.9'%3EL%3C/text%3E%3Ctext x='357' y='208' fill-opacity='0.16'%3EF%3C/text%3E%3Ctext x='357' y='236' fill-opacity='0.26'%3E%24%3C/text%3E%3Ctext x='-357' y='264' fill-opacity='0.41' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='357' y='292' fill-opacity='0.58'%3E3%3C/text%3E%3Ctext x='-357' y='320' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3E%40%3C/text%3E%3Ctext x='412' y='761' fill-opacity='0.16'%3E5%3C/text%3E%3Ctext x='412' y='789' fill-opacity='0.26'%3E9%3C/text%3E%3Ctext x='412' y='817' fill-opacity='0.41'%3E1%3C/text%3E%3Ctext x='-412' y='845' fill-opacity='0.58' transform='scale%28-1,1%29'%3E%C2%A6%3C/text%3E%3Ctext x='412' y='873' fill='%23d8ffe6' fill-opacity='0.9'%3E%40%3C/text%3E%3Ctext x='-467' y='86' fill-opacity='0.13' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='467' y='114' fill-opacity='0.17'%3EF%3C/text%3E%3Ctext x='467' y='142' fill-opacity='0.22'%3E:%3C/text%3E%3Ctext x='467' y='170' fill-opacity='0.29'%3E3%3C/text%3E%3Ctext x='467' y='198' fill-opacity='0.37'%3E4%3C/text%3E%3Ctext x='-467' y='226' fill-opacity='0.46' transform='scale%28-1,1%29'%3E6%3C/text%3E%3Ctext x='467' y='254' fill-opacity='0.56'%3EB%3C/text%3E%3Ctext x='-467' y='282' fill-opacity='0.67' transform='scale%28-1,1%29'%3EP%3C/text%3E%3Ctext x='467' y='310' fill='%23d8ffe6' fill-opacity='0.9'%3E%2A%3C/text%3E%3Ctext x='522' y='187' fill-opacity='0.18'%3EN%3C/text%3E%3Ctext x='522' y='215' fill-opacity='0.33'%3EZ%3C/text%3E%3Ctext x='-522' y='243' fill-opacity='0.53' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='-522' y='271' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3EF%3C/text%3E%3Ctext x='-577' y='523' fill-opacity='0.13' transform='scale%28-1,1%29'%3EA%3C/text%3E%3Ctext x='577' y='551' fill-opacity='0.17'%3ER%3C/text%3E%3Ctext x='-577' y='579' fill-opacity='0.22' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='577' y='607' fill-opacity='0.29'%3EE%3C/text%3E%3Ctext x='577' y='635' fill-opacity='0.37'%3E4%3C/text%3E%3Ctext x='-577' y='663' fill-opacity='0.46' transform='scale%28-1,1%29'%3E%26lt%3B%3C/text%3E%3Ctext x='577' y='691' fill-opacity='0.56'%3E%C2%A6%3C/text%3E%3Ctext x='577' y='719' fill-opacity='0.67'%3E4%3C/text%3E%3Ctext x='-577' y='747' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3E4%3C/text%3E%3Ctext x='632' y='640' fill-opacity='0.18'%3ET%3C/text%3E%3Ctext x='632' y='668' fill-opacity='0.33'%3E5%3C/text%3E%3Ctext x='632' y='696' fill-opacity='0.53'%3ER%3C/text%3E%3Ctext x='632' y='724' fill='%23d8ffe6' fill-opacity='0.9'%3E%26gt%3B%3C/text%3E%3Ctext x='-687' y='763' fill-opacity='0.14' transform='scale%28-1,1%29'%3E8%3C/text%3E%3Ctext x='687' y='791' fill-opacity='0.2'%3EM%3C/text%3E%3Ctext x='687' y='819' fill-opacity='0.28'%3E%2A%3C/text%3E%3Ctext x='-687' y='847' fill-opacity='0.38' transform='scale%28-1,1%29'%3E%25%3C/text%3E%3Ctext x='687' y='875' fill-opacity='0.5'%3EX%3C/text%3E%3Ctext x='-687' y='3' fill-opacity='0.64' transform='scale%28-1,1%29'%3E:%3C/text%3E%3Ctext x='687' y='31' fill='%23d8ffe6' fill-opacity='0.9'%3E%25%3C/text%3E%3Ctext x='742' y='647' fill-opacity='0.18'%3E4%3C/text%3E%3Ctext x='742' y='675' fill-opacity='0.33'%3EH%3C/text%3E%3Ctext x='-742' y='703' fill-opacity='0.53' transform='scale%28-1,1%29'%3EE%3C/text%3E%3Ctext x='742' y='731' fill='%23d8ffe6' fill-opacity='0.9'%3E%25%3C/text%3E%3Ctext x='797' y='242' fill-opacity='0.14'%3E%40%3C/text%3E%3Ctext x='797' y='270' fill-opacity='0.2'%3E3%3C/text%3E%3Ctext x='797' y='298' fill-opacity='0.28'%3EY%3C/text%3E%3Ctext x='797' y='326' fill-opacity='0.38'%3EP%3C/text%3E%3Ctext x='797' y='354' fill-opacity='0.5'%3EY%3C/text%3E%3Ctext x='797' y='382' fill-opacity='0.64'%3EE%3C/text%3E%3Ctext x='797' y='410' fill='%23d8ffe6' fill-opacity='0.9'%3EP%3C/text%3E%3Ctext x='-852' y='856' fill-opacity='0.14' transform='scale%28-1,1%29'%3EM%3C/text%3E%3Ctext x='852' y='884' fill-opacity='0.2'%3E%26gt%3B%3C/text%3E%3Ctext x='852' y='12' fill-opacity='0.28'%3E7%3C/text%3E%3Ctext x='852' y='40' fill-opacity='0.38'%3E%26lt%3B%3C/text%3E%3Ctext x='-852' y='68' fill-opacity='0.5' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='-852' y='96' fill-opacity='0.64' transform='scale%28-1,1%29'%3E9%3C/text%3E%3Ctext x='-852' y='124' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3ED%3C/text%3E%3Ctext x='-907' y='403' fill-opacity='0.14' transform='scale%28-1,1%29'%3E2%3C/text%3E%3Ctext x='907' y='431' fill-opacity='0.2'%3E5%3C/text%3E%3Ctext x='907' y='459' fill-opacity='0.28'%3EB%3C/text%3E%3Ctext x='907' y='487' fill-opacity='0.38'%3E%2B%3C/text%3E%3Ctext x='907' y='515' fill-opacity='0.5'%3E%24%3C/text%3E%3Ctext x='-907' y='543' fill-opacity='0.64' transform='scale%28-1,1%29'%3E7%3C/text%3E%3Ctext x='907' y='571' fill='%23d8ffe6' fill-opacity='0.9'%3E2%3C/text%3E%3Ctext x='-962' y='188' fill-opacity='0.14' transform='scale%28-1,1%29'%3EK%3C/text%3E%3Ctext x='962' y='216' fill-opacity='0.2'%3E9%3C/text%3E%3Ctext x='962' y='244' fill-opacity='0.28'%3EE%3C/text%3E%3Ctext x='-962' y='272' fill-opacity='0.38' transform='scale%28-1,1%29'%3EY%3C/text%3E%3Ctext x='962' y='300' fill-opacity='0.5'%3EN%3C/text%3E%3Ctext x='962' y='328' fill-opacity='0.64'%3E:%3C/text%3E%3Ctext x='-962' y='356' fill='%23d8ffe6' fill-opacity='0.9' transform='scale%28-1,1%29'%3E%26amp%3B%3C/text%3E%3Ctext x='1017' y='850' fill-opacity='0.16'%3EY%3C/text%3E%3Ctext x='1017' y='878' fill-opacity='0.26'%3E0%3C/text%3E%3Ctext x='1017' y='6' fill-opacity='0.41'%3E6%3C/text%3E%3Ctext x='1017' y='34' fill-opacity='0.58'%3E%2A%3C/text%3E%3Ctext x='1017' y='62' fill='%23d8ffe6' fill-opacity='0.9'%3EH%3C/text%3E%3Ctext x='1072' y='692' fill-opacity='0.18'%3E%23%3C/text%3E%3Ctext x='1072' y='720' fill-opacity='0.33'%3E:%3C/text%3E%3Ctext x='1072' y='748' fill-opacity='0.53'%3E8%3C/text%3E%3Ctext x='1072' y='776' fill='%23d8ffe6' fill-opacity='0.9'%3EH%3C/text%3E%3C/svg%3E") repeat; filter: blur(1.5px); opacity: .55; animation: arrmada-pluie-pres 5s linear infinite;
  -webkit-mask-image: radial-gradient(ellipse at center, transparent 0, transparent 38%, #000 75%); mask-image: radial-gradient(ellipse at center, transparent 0, transparent 38%, #000 75%); }
@keyframes arrmada-pluie-loin { to { transform: translateY(420px); } }
@keyframes arrmada-pluie-fond { to { transform: translateY(480px); } }
@keyframes arrmada-pluie { to { transform: translateY(640px); } }
@keyframes arrmada-pluie-pres { to { transform: translateY(900px); } }
@media (prefers-reduced-motion: reduce) { html::before, html::after, body::before, body::after { animation: none; } }
ak-flow-executor { position: relative; z-index: 1; }
.pf-c-login__main {
  --ak-c-login__main--BackgroundColor: rgba(0, 10, 4, .86) !important;
  --ak-c-login__main--Color: #c9ffd9 !important;
  --ak-c-login__main--BoxShadow: 0 0 0 1px rgba(34,224,107,.45), 0 0 40px -6px rgba(34,224,107,.45), 0 30px 80px -30px #000 !important;
  --pf-global--Color--100: #c9ffd9; --pf-global--Color--200: #7fdc9c; --pf-global--Color--300: #4fae6e;
  --pf-global--BackgroundColor--100: #000a04; --pf-global--BackgroundColor--200: #021208;
  --pf-global--BorderColor--100: #1d7a3e; --pf-global--BorderColor--200: #135a2c;
  --pf-global--primary-color--100: #22e06b; --pf-global--primary-color--200: #5dff98;
  --pf-global--active-color--100: #22e06b; --pf-global--link--Color: #5dff98; --pf-global--link--Color--hover: #b5ffcd;
  --pf-global--danger-color--100: #ff5f56;
  border-radius: 6px !important; overflow: hidden; backdrop-filter: blur(3px);
  font-family: ui-monospace, "Cascadia Mono", "DejaVu Sans Mono", Menlo, Consolas, monospace;
}
.pf-c-login__main-header img, .pf-c-login__main-header .branding-logo { max-height: 72px !important; width: auto !important; filter: drop-shadow(0 0 10px rgba(34,224,107,.55)); }
.pf-c-title, h1 { font-family: inherit; font-weight: 700; letter-spacing: .02em; color: #d8ffe6 !important; text-shadow: 0 0 12px rgba(34,224,107,.8); }
label, .pf-c-form__label-text { font-family: inherit; text-transform: uppercase; letter-spacing: .08em; font-size: .8em; color: #7fdc9c !important; }
.pf-c-form-control { border-radius: 2px !important; min-height: 46px; background: #000 !important; color: #5dff98 !important; caret-color: #5dff98; font-family: inherit; border: 1px solid #1d7a3e !important; }
.pf-c-form-control:focus-within, .pf-c-form-control:focus { outline: 1px solid #22e06b; box-shadow: 0 0 14px -2px rgba(34,224,107,.7); }
.pf-c-button.pf-m-primary { background: #22e06b !important; color: #001a08 !important; border-radius: 2px !important; min-height: 46px; font-weight: 800; letter-spacing: .12em; text-transform: uppercase; border: 0 !important; box-shadow: 0 0 18px -4px rgba(34,224,107,.9); font-family: inherit; }
.pf-c-button.pf-m-primary:hover, .pf-c-button.pf-m-primary:focus { background: #5dff98 !important; }
.pf-c-button.pf-m-secondary { border-radius: 2px !important; font-family: inherit; }
.pf-c-login__footer, .pf-c-login__footer a, [part="footer"] { color: #4fae6e !important; }
THEME_EOF
    ;;
    *) cat <<'THEME_EOF'
/* ArrMada : logo carré du navire, en taille raisonnable */
.pf-c-login__main-header .pf-c-brand, img.pf-c-brand, [part="branding"] img { max-height: 96px !important; width: auto !important; }
THEME_EOF
    ;;
  esac
  # Correctif commun (Authentik 2025+) : la carte ne lit plus --ak-c-login__main--BackgroundColor posé sur elle-même (elle
  # restait blanche, titre blanc sur blanc), le fond « carte au trésor » (body::before) passait devant le fond du thème, et
  # sur téléphone un voile blanc (.pf-c-login::before) recouvrait tout. Aurore, Matrix, Neige et Citrouille dessinent leur propre body::before.
  case "$1" in
    brume|lanterne|minuit|braise|foret|oled|epure|aurore|matrix|neige|citrouille) cat <<'THEME_EOF'
/* ArrMada : correctif commun des thèmes */
.pf-c-login__main { background-color: var(--ak-c-login__main--BackgroundColor) !important; color: var(--ak-c-login__main--Color) !important; box-shadow: var(--ak-c-login__main--BoxShadow) !important; }
.pf-c-login::before { background: transparent !important; }
THEME_EOF
    ;;
  esac
  case "$1" in brume|lanterne|minuit|braise|foret|oled|epure) echo 'body::before { background-image: none !important; }' ;; esac
}

authentik_provision_sso() {
  wait_for_port 9100 "Authentik" 420 || { warn "Authentik indisponible — SSO non configuré, à faire à la main dans son UI."; return 0; }
  local AK="http://127.0.0.1:9100/api/v3"
  local AUTH="Authorization: Bearer ${AUTHENTIK_BOOTSTRAP_TOKEN}"
  # Avatars : celui de Jellyfin, recopié par arrmada-equipage dans l'attribut « avatar » de chacun, sinon les initiales.
  # Jamais Gravatar, le réglage d'origine : il enverrait sur Internet une empreinte de l'e-mail de chaque membre.
  curl -sf -m 20 -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d '{"avatars": "attributes.avatar,initials"}' \
    "${AK}/admin/settings/" >/dev/null || warn "Authentik : réglage des avatars non appliqué (Gravatar reste actif)."

  # Flow d'autorisation par défaut, requis pour créer un provider
  # Ces flows sont créés par les blueprints du worker, APRÈS que le port 9100 réponde : on les attend
  # (sinon, au premier lancement, le SSO n'est pas configuré et tout renvoie 404 via Traefik).
  local flow_pk="" inv_pk="" _w
  for (( _w=0; _w<240; _w+=5 )); do
    flow_pk=$(curl -sf -H "$AUTH" -G "${AK}/flows/instances/" --data-urlencode "slug=default-provider-authorization-implicit-consent" \
      2>/dev/null | jq -r '.results[0].pk // empty' 2>/dev/null) || flow_pk=""
    # Déconnexion (menu du profil du Pont) : flow complet, qui ferme aussi la session Authentik (le flow « provider » ne
    # fermait que celle de l'appli : on était reconnecté aussitôt), puis ramène à la page de connexion
    inv_pk=$(curl -sf -H "$AUTH" -G "${AK}/flows/instances/" --data-urlencode "slug=default-invalidation-flow" \
      2>/dev/null | jq -r '.results[0].pk // empty' 2>/dev/null) || inv_pk=""
    [[ -n "$flow_pk" && -n "$inv_pk" ]] && break
    sleep 5
  done
  [[ -z "$flow_pk" || "$flow_pk" == "null" ]] && { warn "Authentik: flow d'autorisation introuvable — SSO non configuré, à faire à la main."; return 0; }
  authentik_admin_account "$AK" "$AUTH"

  # Provider proxy en mode "forward_domain" : protège tout le domaine SSO_DOMAIN
  # d'un coup, pas besoin d'un provider par service.
  local provider_pk
  provider_pk=$(curl -sf -H "$AUTH" -H "Content-Type: application/json" \
    "${AK}/providers/proxy/" 2>/dev/null | jq -r --arg n "${NODE_NAME}-domain" '.results[]? | select(.name==$n) | .pk' 2>/dev/null) || provider_pk=""
  if [[ -z "$provider_pk" && -n "${ANCIEN_NOM:-}" ]]; then   # machine renommée : on reprend le provider de l'ancien nom
    provider_pk=$(curl -sf -H "$AUTH" "${AK}/providers/proxy/" 2>/dev/null \
      | jq -r --arg n "${ANCIEN_NOM}-domain" '.results[]? | select(.name==$n) | .pk' 2>/dev/null) || provider_pk=""
    [[ -n "$provider_pk" ]] && { curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d "$(jq -n --arg n "${NODE_NAME}-domain" '{name:$n, mode:"forward_domain"}')" \
      "${AK}/providers/proxy/${provider_pk}/" >/dev/null 2>&1 || warn "Authentik : provider ${ANCIEN_NOM}-domain non renommé."; }
  fi
  if [[ -z "$provider_pk" || "$provider_pk" == "null" ]]; then
    provider_pk=$(curl -sf -X POST -H "$AUTH" -H "Content-Type: application/json" \
      -d "$(jq -n --arg flow "$flow_pk" --arg inv "$inv_pk" --arg host "${SCHEMA}://auth.${SSO_DOMAIN}" --arg cookie "${SSO_DOMAIN}" --arg name "${NODE_NAME}-domain" '{
        name: $name, authorization_flow: $flow, invalidation_flow: $inv, mode: "forward_domain",
        external_host: $host, cookie_domain: $cookie
      }')" "${AK}/providers/proxy/" 2>/dev/null | jq -r '.pk' 2>/dev/null) || provider_pk=""
  else
    # 3 essais : juste après un redémarrage, Authentik répond parfois une erreur passagère
    local _e _ok=false
    for _e in 1 2 3; do
      curl -sf -m 30 -X PATCH -H "$AUTH" -H "Content-Type: application/json" \
        -d "$(jq -n --arg host "${SCHEMA}://auth.${SSO_DOMAIN}" --arg cookie "${SSO_DOMAIN}" --arg inv "$inv_pk" '{mode: "forward_domain", external_host: $host, cookie_domain: $cookie, invalidation_flow: $inv}')" \
        "${AK}/providers/proxy/${provider_pk}/" >/dev/null 2>&1 && { _ok=true; break; }
      sleep 10
    done
    [[ "$_ok" == true ]] || warn "Authentik: mise à jour du provider SSO impossible."
  fi
  [[ -z "$provider_pk" || "$provider_pk" == "null" ]] && { warn "Authentik: échec création du provider SSO — à faire à la main."; return 0; }

  # Application liée à ce provider
  local app_exists
  if [[ -n "${ANCIEN_NOM:-}" ]] && curl -sf -o /dev/null -H "$AUTH" "${AK}/core/applications/${ANCIEN_NOM}/" 2>/dev/null; then
    curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d "$(jq -n --arg s "$NODE_NAME" '{slug:$s}')" \
      "${AK}/core/applications/${ANCIEN_NOM}/" >/dev/null 2>&1 || warn "Authentik : application ${ANCIEN_NOM} non renommée."
    local apk   # adresse e-mail de l'admin (admin@<ancien domaine>), purement indicative
    apk=$(curl -sf -H "$AUTH" -G "${AK}/core/users/" --data-urlencode "username=admin" 2>/dev/null | jq -r '.results[0].pk // empty') || apk=""
    [[ -n "$apk" ]] && { curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d "$(jq -n --arg e "$SSO_ADMIN_EMAIL" '{email:$e}')" \
      "${AK}/core/users/${apk}/" >/dev/null 2>&1 || true; }
  fi
  app_exists=$(curl -sf -H "$AUTH" -G "${AK}/core/applications/" --data-urlencode "slug=${NODE_NAME}" 2>/dev/null | jq -r '.pagination.count' 2>/dev/null) || app_exists="0"
  if [[ "$app_exists" == "0" ]]; then
    curl -sf -X POST -H "$AUTH" -H "Content-Type: application/json" \
      -d "$(jq -n --arg name "$DISPLAY_NAME" --arg slug "$NODE_NAME" --argjson p "$provider_pk" '{name:$name, slug:$slug, provider:$p}')" \
      "${AK}/core/applications/" >/dev/null 2>&1 \
      || warn "Authentik: échec création de l'application SSO — à faire à la main."
  else
    curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d "$(jq -n --arg name "$DISPLAY_NAME" '{name:$name}')" \
      "${AK}/core/applications/${NODE_NAME}/" >/dev/null 2>&1 || true
  fi
  # Titre de la page de connexion et de l'onglet (marque par défaut d'Authentik)
  local brand_uuid
  brand_uuid=$(curl -sf -H "$AUTH" "${AK}/core/brands/" 2>/dev/null | jq -r '[.results[] | select(.default)][0].brand_uuid // empty' 2>/dev/null) || brand_uuid=""
  [[ -n "$brand_uuid" ]] && { curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" \
      -d "$(jq -n --arg t "$DISPLAY_NAME" '{branding_title:$t}')" "${AK}/core/brands/${brand_uuid}/" >/dev/null 2>&1 \
      || warn "Authentik: titre de la page de connexion non appliqué."; }
  # Page de connexion aux couleurs du navire : logo d'ArrMada (servi par l'accueil), thème choisi (THEME_CONNEXION) et titre
  # « Bienvenue à bord ! ». Seulement tant que ce sont les réglages d'usine d'Authentik (ou les nôtres : la feuille de
  # style d'un thème contient « ArrMada » ; une feuille écrite à la main dans Authentik n'est jamais écrasée).
  if [[ -n "$brand_uuid" ]]; then
    local brand_cur
    brand_cur=$(curl -sf -H "$AUTH" "${AK}/core/brands/${brand_uuid}/" 2>/dev/null) || brand_cur=""
    if [[ -n "$brand_cur" ]] && jq -e '(.branding_logo | test("icon_left_brand|/assets/icons/logo")) and ((.branding_custom_css // "") == "" or ((.branding_custom_css // "") | contains("ArrMada")))' <<<"$brand_cur" >/dev/null 2>&1; then
      curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" "${AK}/core/brands/${brand_uuid}/" -d "$(jq -nc \
        --arg l "${SCHEMA}://accueil.${SSO_DOMAIN}/assets/icons/$([[ -s "${BASE_DIR}/homer/icons/logo-anime.webp" ]] && echo logo-anime.webp || echo logo.svg)" \
        --arg fav "${SCHEMA}://accueil.${SSO_DOMAIN}/assets/icons/logo.svg" \
        --arg c "$(authentik_theme_css "$(theme_du_jour)")$(authentik_css_invite)" \
        '{branding_logo:$l, branding_favicon:$fav, branding_custom_css:$c}')" >/dev/null 2>&1 || warn "Authentik : logo de la page de connexion non appliqué."
    fi
  fi
  # Fond des pages de connexion : la carte au trésor de l'accueil, tant que c'est le fond d'usine d'Authentik (ou le nôtre)
  if [[ -n "$brand_uuid" && -s "${BASE_DIR}/homer/icons/carte-tresor.svg" ]]; then
    local fond_cur
    fond_cur=$(curl -sf -H "$AUTH" "${AK}/core/brands/${brand_uuid}/" 2>/dev/null | jq -r '.branding_default_flow_background // ""' 2>/dev/null) || fond_cur="?"
    if [[ -z "$fond_cur" || "$fond_cur" == */flow_background.jpg || "$fond_cur" == *carte-tresor.svg ]]; then
      curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" "${AK}/core/brands/${brand_uuid}/" \
        -d "$(jq -nc --arg f "${SCHEMA}://accueil.${SSO_DOMAIN}/assets/icons/carte-tresor.svg" '{branding_default_flow_background:$f}')" >/dev/null 2>&1 \
        || warn "Authentik : fond « carte au trésor » de la page de connexion non appliqué."
    fi
  fi
  # Invité (INVITE) : bouton « Entrer comme invité » sous le formulaire de connexion. Authentik n'a pas de lien libre sur
  # cette page : c'est une source SAML (arrmada-invite) mise en avant, qui ne fait que renvoyer le navigateur vers
  # pont.<domaine>/invite, où Le Pont pose le cookie de l'Invité. Elle ne connecte personne à Authentik (ni à aucune autre
  # appli). INVITE=false (ou serveur exposé, ArrMageddOn) : bouton retiré, source effacée.
  local ident_pk src_pk pre_pk inv_corps
  ident_pk=$(curl -sf -H "$AUTH" "${AK}/stages/identification/" 2>/dev/null | jq -r '[.results[]? | select(.name=="default-authentication-identification")][0].pk // empty' 2>/dev/null) || ident_pk=""
  src_pk=$(curl -sf -H "$AUTH" "${AK}/sources/saml/arrmada-invite/" 2>/dev/null | jq -r '.pk // empty' 2>/dev/null) || src_pk=""
  if [[ "$INVITE_ACTIF" == true ]]; then
    pre_pk=$(curl -sf -H "$AUTH" -G "${AK}/flows/instances/" --data-urlencode "slug=default-source-pre-authentication" 2>/dev/null | jq -r '.results[0].pk // empty' 2>/dev/null) || pre_pk=""
    inv_corps=$(jq -nc --arg n "$(invite_libelle)" --arg u "${SCHEMA}://pont.${SSO_DOMAIN}/invite" --arg p "$pre_pk" \
      '{name: $n, slug: "arrmada-invite", enabled: true, promoted: true, pre_authentication_flow: $p, sso_url: $u, binding_type: "REDIRECT", allow_idp_initiated: false}')
    if [[ -n "$src_pk" ]]; then
      curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d "$inv_corps" "${AK}/sources/saml/arrmada-invite/" >/dev/null 2>&1 || src_pk=""
    elif [[ -n "$pre_pk" ]]; then
      src_pk=$(curl -sf -X POST -H "$AUTH" -H "Content-Type: application/json" -d "$inv_corps" "${AK}/sources/saml/" 2>/dev/null | jq -r '.pk // empty' 2>/dev/null) || src_pk=""
    fi
    if [[ -n "$src_pk" && -n "$ident_pk" ]] && curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" \
        -d "$(curl -sf -H "$AUTH" "${AK}/stages/identification/${ident_pk}/" | jq -c --arg s "$src_pk" '{sources: ((.sources // []) + [$s] | unique), show_source_labels: true}')" \
        "${AK}/stages/identification/${ident_pk}/" >/dev/null 2>&1; then
      log "Authentik : bouton « $(invite_libelle) » sur la page de connexion (Le Pont en lecture seule, sans mot de passe)."
    else
      warn "Authentik : bouton de l'Invité non posé sur la page de connexion (l'Invité peut entrer par ${SCHEMA}://pont.${SSO_DOMAIN}/invite)."
    fi
  elif [[ -n "$src_pk" ]]; then
    # user_fields est renvoyé tel quel : Authentik refuse (400) une liste de sources vide envoyée seule
    [[ -n "$ident_pk" ]] && curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" \
      -d "$(curl -sf -H "$AUTH" "${AK}/stages/identification/${ident_pk}/" | jq -c --arg s "$src_pk" '{user_fields, sources: [(.sources // [])[] | select(. != $s)]}')" \
      "${AK}/stages/identification/${ident_pk}/" >/dev/null 2>&1 || true
    curl -sf -X DELETE -H "$AUTH" "${AK}/sources/saml/arrmada-invite/" >/dev/null 2>&1 \
      && log "Authentik : bouton de l'Invité retiré de la page de connexion." || warn "Authentik : bouton de l'Invité non retiré (Répertoire > Fédération et connexion sociale)."
  fi
  # Mot de passe oublié : lien « Mot de passe oublié ? » sous le formulaire. C'est le flux de récupération d'Authentik,
  # réduit à une redirection vers reglages.<domaine>/oubli : le mot de passe admin est commun à toutes les applis, et la
  # récupération d'Authentik ne le changerait que chez elle. Un flux de récupération choisi à la main n'est pas remplacé.
  local oubli_st oubli_fl oubli_cur oubli_url="${SCHEMA}://reglages.${SSO_DOMAIN}/oubli"
  if [[ -n "$ident_pk" ]]; then
    oubli_st=$(curl -sf -H "$AUTH" -G "${AK}/stages/redirect/" --data-urlencode "name=arrmada-oubli-redirection" 2>/dev/null | jq -r '.results[0].pk // empty' 2>/dev/null) || oubli_st=""
    if [[ -z "$oubli_st" ]]; then
      oubli_st=$(curl -sf -X POST -H "$AUTH" -H "Content-Type: application/json" "${AK}/stages/redirect/" \
        -d "$(jq -nc --arg u "$oubli_url" '{name: "arrmada-oubli-redirection", mode: "static", target_static: $u, keep_context: false}')" 2>/dev/null | jq -r '.pk // empty' 2>/dev/null) || oubli_st=""
    else
      curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" "${AK}/stages/redirect/${oubli_st}/" \
        -d "$(jq -nc --arg u "$oubli_url" '{target_static: $u}')" >/dev/null 2>&1 || true
    fi
    oubli_fl=$(curl -sf -H "$AUTH" "${AK}/flows/instances/arrmada-oubli/" 2>/dev/null | jq -r '.pk // empty' 2>/dev/null) || oubli_fl=""
    [[ -z "$oubli_fl" ]] && oubli_fl=$(curl -sf -X POST -H "$AUTH" -H "Content-Type: application/json" "${AK}/flows/instances/" \
      -d '{"name": "Mot de passe oublié", "slug": "arrmada-oubli", "title": "Mot de passe oublié", "designation": "recovery", "authentication": "none"}' 2>/dev/null \
      | jq -r '.pk // empty' 2>/dev/null)
    if [[ -n "$oubli_st" && -n "$oubli_fl" ]] && ! curl -sf -H "$AUTH" -G "${AK}/flows/bindings/" --data-urlencode "target=${oubli_fl}" 2>/dev/null \
        | jq -e --arg s "$oubli_st" '.results[]? | select(.stage == $s)' >/dev/null 2>&1; then
      curl -sf -X POST -H "$AUTH" -H "Content-Type: application/json" "${AK}/flows/bindings/" \
        -d "$(jq -nc --arg f "$oubli_fl" --arg s "$oubli_st" '{target: $f, stage: $s, order: 0}')" >/dev/null 2>&1 || oubli_fl=""
    fi
    oubli_cur=$(curl -sf -H "$AUTH" "${AK}/stages/identification/${ident_pk}/" 2>/dev/null | jq -r '.recovery_flow // empty' 2>/dev/null) || oubli_cur="?"
    if [[ -n "$oubli_fl" && ( -z "$oubli_cur" || "$oubli_cur" == "$oubli_fl" ) ]]; then
      # user_fields et sources renvoyés tels quels : Authentik revalide l'étape entière, même pour un seul champ
      curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" "${AK}/stages/identification/${ident_pk}/" \
        -d "$(curl -sf -H "$AUTH" "${AK}/stages/identification/${ident_pk}/" | jq -c --arg f "$oubli_fl" '{recovery_flow: $f, user_fields, sources}')" >/dev/null 2>&1 \
        && log "Authentik : lien « Mot de passe oublié ? » sur la page de connexion (vers ${oubli_url})." \
        || warn "Authentik : lien « Mot de passe oublié ? » non posé (adresse directe : ${oubli_url})."
    elif [[ -z "$oubli_fl" ]]; then
      warn "Authentik : flux « mot de passe oublié » non créé (adresse directe : ${oubli_url})."
    fi
  fi
  if [[ "$(curl -sf -H "$AUTH" "${AK}/flows/instances/default-authentication-flow/" 2>/dev/null | jq -r '.title // empty')" == "Welcome to authentik!" ]]; then
    curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" -d '{"title":"🏴‍☠️ Bienvenue à bord !"}' \
      "${AK}/flows/instances/default-authentication-flow/" >/dev/null 2>&1 || true
  fi

  # Rattache le provider à l'outpost embarqué
  local outpost_pk current_providers
  local _try
  for _try in 1 2 3 4 5 6 7 8 9 10 11 12; do   # l'outpost embarqué est créé par le worker au démarrage : peut prendre un peu de temps
    outpost_pk=$(curl -sf -H "$AUTH" -G "${AK}/outposts/instances/" --data-urlencode "name=authentik Embedded Outpost" \
      2>/dev/null | jq -r '.results[0].pk // empty' 2>/dev/null) || outpost_pk=""
    [[ -n "$outpost_pk" ]] && break
    sleep 5
  done
  if [[ -n "$outpost_pk" && "$outpost_pk" != "null" ]]; then
    local outpost_json current_cfg
    outpost_json=$(curl -sf -H "$AUTH" "${AK}/outposts/instances/${outpost_pk}/" 2>/dev/null) || outpost_json="{}"
    current_providers=$(jq -c '.providers // []' <<<"$outpost_json" 2>/dev/null) || current_providers="[]"
    current_cfg=$(jq -c '.config // {}' <<<"$outpost_json" 2>/dev/null) || current_cfg="{}"
    # authentik_host : sans lui, l'outpost redirige le login vers le sous-domaine du service protégé (boucle).
    curl -sf -X PATCH -H "$AUTH" -H "Content-Type: application/json" \
      -d "$(jq -n --argjson cur "$current_providers" --argjson p "$provider_pk" --argjson cfg "$current_cfg" --arg host "${SCHEMA}://auth.${SSO_DOMAIN}" \
        '{providers: ($cur + [$p] | unique), config: ($cfg + {authentik_host: $host, authentik_host_insecure: false})}')" \
      "${AK}/outposts/instances/${outpost_pk}/" >/dev/null 2>&1 \
      && log "Authentik : SSO configuré et rattaché à l'outpost embarqué." \
      || warn "Authentik: échec du rattachement à l'outpost — à faire à la main (Applications > Outposts)."
  else
    warn "Authentik: outpost embarqué introuvable — à faire à la main (Applications > Outposts > ajouter l'application)."
  fi

  # Authentik met un moment à répondre après son démarrage : on attend qu'une route protégée redirige vers le login
  # (le contrôle de santé manuel ne sert plus qu'à presser Podman ; les routes viennent du fichier de traefik-routes.py).
  local code=""
  for (( _w=0; _w<180; _w+=5 )); do
    user_podman healthcheck run authentik-server >/dev/null 2>&1 || true
    sleep 5
    code=$(curl -s -o /dev/null -m 10 -w '%{http_code}' -H "Host: $( [[ "$DL" == true ]] && echo sonarr || echo portainer ).${SSO_DOMAIN}" http://127.0.0.1/ 2>/dev/null) || code="000"
    [[ "$code" == "302" ]] && break
  done
  [[ "$code" == "302" ]] && log "Traefik : routes protégées par Authentik actives." \
    || warn "Traefik : les routes protégées ne redirigent toujours pas vers Authentik (HTTP ${code}) — voir le bilan ci-dessous."
}

# Thèmes de saison (THEME_SAISONS) : les feuilles du thème choisi, de la neige et des citrouilles sont rangées dans
# /etc/arrmada/theme-connexion ; arrmada-theme-saison (minuterie, 0 h 05 et 12 h 05) pose celle du jour sur la marque
# d'Authentik, à la même condition que le script (feuille vide ou d'ArrMada : une feuille écrite à la main n'est jamais
# touchée). Sans Authentik (version légère) ou THEME_SAISONS=false : minuterie retirée, le thème choisi reste.
theme_saison_installer() {
  local D=/etc/arrmada/theme-connexion t
  if [[ "$THEME_SAISONS" != true || "${1:-}" == retirer ]]; then
    systemctl disable --now arrmada-theme-saison.timer >/dev/null 2>&1 || true
    rm -f /etc/systemd/system/arrmada-theme-saison.timer /etc/systemd/system/arrmada-theme-saison.service /usr/local/sbin/arrmada-theme-saison
    rm -rf /etc/arrmada/theme-connexion; systemctl daemon-reload; return 0
  fi
  install -d -m 755 "$D"
  for t in "$THEME_CONNEXION" neige citrouille avril; do   # contenu identique à celui posé par le script : pas de changement inutile
    printf '%s' "$(authentik_theme_css "$t")$(authentik_css_invite)" > "$D/${t}.css.tmp" && mv -f "$D/${t}.css.tmp" "$D/${t}.css" \
      || { warn "Thèmes de saison : feuille « ${t} » non écrite (disque plein ?)."; return 0; }
  done
  printf '%s\n' "$THEME_CONNEXION" > "$D/choisi"
  cat > /usr/local/sbin/arrmada-theme-saison <<'THEMESAISON'
#!/usr/bin/env bash
# arrmada-theme-saison — généré par @SCRIPT_NAME@ (arrmada-theme-saison.timer, chaque jour à 0 h 05 et 12 h 05).
# Pose sur la page de connexion le thème du jour : neige du 1er décembre au 6 janvier, citrouilles du 24 octobre au
# 2 novembre, poisson d'avril le 1er avril, sinon le thème choisi (Réglages > Famille). Ne touche jamais une feuille de style écrite à la main.
set -uo pipefail
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
D=/etc/arrmada/theme-connexion ENVF="@ENV@" AK=http://127.0.0.1:9100/api/v3
md=$((10#$(date +%m%d))); t=$(head -c 40 "$D/choisi" 2>/dev/null | tr -cd 'a-z'); t=${t:-navire}
if (( md > 1130 || md < 107 )); then t=neige; elif (( md == 401 )); then t=avril; elif (( md > 1023 && md < 1103 )); then t=citrouille; fi
[[ -s "$D/${t}.css" ]] || { echo "Feuille du thème « ${t} » absente : relancer le script."; exit 1; }
tok=$(awk -F= '$1=="AUTHENTIK_BOOTSTRAP_TOKEN"{sub(/^[^=]*=/, ""); print; exit}' "$ENVF" 2>/dev/null)
[[ -n "$tok" ]] || { echo "Jeton d'Authentik introuvable : rien à faire."; exit 0; }
H="Authorization: Bearer ${tok}"
uuid=$(curl -sf -m 15 -H "$H" "${AK}/core/brands/" | jq -r '[.results[] | select(.default)][0].brand_uuid // empty') || uuid=""
[[ -n "$uuid" ]] || { echo "Authentik ne répond pas : nouvel essai au prochain passage."; exit 0; }
cur=$(curl -sf -m 15 -H "$H" "${AK}/core/brands/${uuid}/") || { echo "Authentik ne répond pas : nouvel essai au prochain passage."; exit 0; }
css=$(jq -r '.branding_custom_css // ""' <<<"$cur")
[[ -z "$css" || "$css" == *ArrMada* ]] || { echo "Feuille de style personnelle dans Authentik : laissée telle quelle."; exit 0; }
[[ "$css" == "$(cat "$D/${t}.css")" ]] && exit 0
curl -sf -m 20 -X PATCH -H "$H" -H "Content-Type: application/json" "${AK}/core/brands/${uuid}/" \
  -d "$(jq -n --rawfile c "$D/${t}.css" '{branding_custom_css: $c}')" >/dev/null \
  && echo "Page de connexion : thème « ${t} »." || { echo "Authentik a refusé le changement de thème."; exit 1; }
THEMESAISON
  sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@ENV@|${ENV_FILE}|" /usr/local/sbin/arrmada-theme-saison
  chmod 750 /usr/local/sbin/arrmada-theme-saison
  cat > /etc/systemd/system/arrmada-theme-saison.service <<'EOF'
[Unit]
Description=Thème de saison de la page de connexion (neige, citrouilles, poisson d'avril)
After=network-online.target
[Service]
Type=oneshot
TimeoutStartSec=120
ExecStart=/usr/local/sbin/arrmada-theme-saison
EOF
  cat > /etc/systemd/system/arrmada-theme-saison.timer <<'EOF'
[Unit]
Description=Thème de saison de la page de connexion (chaque jour à 0 h 05 et 12 h 05)
[Timer]
OnCalendar=*-*-* 00,12:05:00
Persistent=true
[Install]
WantedBy=timers.target
EOF
  systemctl daemon-reload
  systemctl enable --now arrmada-theme-saison.timer >/dev/null 2>&1 || warn "Thèmes de saison : minuterie non activée."
}

# Fenêtre « Équipage » de la page Réglages : un membre = un compte de connexion (Authentik), de films (Jellyfin) et de
# musique (Navidrome), au même identifiant et au même mot de passe. La page dépose une demande dans reglages/equipage/
# (fichier 600, effacé à la lecture) ; arrmada-equipage (root) la fait et écrit l'état, sans mot de passe, dans
# reglages/equipage.json. Version légère (pas d'Authentik) : retiré.
equipage_installer() {
  if [[ "${1:-}" == retirer ]]; then
    systemctl disable --now arrmada-equipage.path arrmada-equipage-age.timer arrmada-equipage-avatars.timer arrmada-temps-ecran.service >/dev/null 2>&1 || true
    rm -f /etc/systemd/system/arrmada-equipage.path /etc/systemd/system/arrmada-equipage.service /etc/systemd/system/arrmada-equipage-{age,avatars}.{service,timer} \
      /etc/systemd/system/arrmada-temps-ecran.service /usr/local/sbin/arrmada-temps-ecran /usr/local/sbin/arrmada-equipage "${BASE_DIR}/reglages/equipage.json"
    rm -rf "${BASE_DIR}/reglages/equipage"; systemctl daemon-reload; return 0
  fi
  install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 700 "${BASE_DIR}/reglages/equipage"
  cat "${SCRIPT_DIR}/outils/sbin/arrmada-equipage" > /usr/local/sbin/arrmada-equipage
  sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@BASE_DIR@|${BASE_DIR}|; s|@USER@|${TARGET_USER}|; s|@PROFILS@|${JELLYFIN_PROFILES}|; s|@MEMBRES@|${FAMILLE_MEMBRES:-}|; s|@LANG3@|${L_ISO3}|; s|@SOURDS@|${SOURDS_MALENTENDANTS}|; s|@DEUX_LANGUES@|${DEUX_LANGUES}|; s|@PROFILS_ARR@|${ARR_PROFILE_NAME};${ARR_PROFILE_VO}|" /usr/local/sbin/arrmada-equipage
  chmod 750 /usr/local/sbin/arrmada-equipage
  cat > /etc/systemd/system/arrmada-equipage.path <<UNIT_EOF
[Unit]
Description=Fenêtre « Équipage » de la page Réglages (comptes de la famille)
[Path]
PathExistsGlob=${BASE_DIR}/reglages/equipage/*.req
[Install]
WantedBy=paths.target
UNIT_EOF
  cat > /etc/systemd/system/arrmada-equipage.service <<UNIT_EOF
[Unit]
Description=${DISPLAY_NAME} : comptes de l'équipage (connexion, films, musique)
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-equipage
TimeoutStartSec=10min
UNIT_EOF
  # Temps d'écran (fenêtre Équipage) : compté toutes les 20 s d'après les lectures en cours de Jellyfin
  cat "${SCRIPT_DIR}/outils/sbin/arrmada-temps-ecran" > /usr/local/sbin/arrmada-temps-ecran
  sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@ENVF@|${ENV_FILE}|" /usr/local/sbin/arrmada-temps-ecran
  chmod 750 /usr/local/sbin/arrmada-temps-ecran
  cat > /etc/systemd/system/arrmada-temps-ecran.service <<UNIT_EOF
[Unit]
Description=${DISPLAY_NAME} : temps d'écran de l'équipage (films et séries)
After=network-online.target
[Service]
ExecStart=/usr/local/sbin/arrmada-temps-ecran
Restart=always
RestartSec=30
Nice=10
[Install]
WantedBy=multi-user.target
UNIT_EOF
  # Chaque nuit : paliers d'âge suivis d'après l'année de naissance (anniversaires de 10, 12, 16 et 18 ans)
  cat > /etc/systemd/system/arrmada-equipage-age.service <<UNIT_EOF
[Unit]
Description=${DISPLAY_NAME} : paliers d'âge de l'équipage (année de naissance)
After=network-online.target
StartLimitIntervalSec=1h
StartLimitBurst=15
[Service]
Type=oneshot
# Rattrapée au démarrage de la machine, avant qu'Authentik ne réponde : nouvel essai toutes les 2 minutes
Restart=on-failure
RestartSec=2min
ExecStart=/usr/local/sbin/arrmada-equipage recalculer
TimeoutStartSec=10min
UNIT_EOF
  cat > /etc/systemd/system/arrmada-equipage-age.timer <<UNIT_EOF
[Unit]
Description=Paliers d'âge de l'équipage (chaque nuit)
[Timer]
OnCalendar=*-*-* 05:20
RandomizedDelaySec=10min
Persistent=true
[Install]
WantedBy=timers.target
UNIT_EOF
  # Toutes les 10 minutes : avatar changé dans Le Pont ou dans Jellyfin → recopié dans Authentik et sur la page Réglages
  cat > /etc/systemd/system/arrmada-equipage-avatars.service <<UNIT_EOF
[Unit]
Description=${DISPLAY_NAME} : avatars de l'équipage (Jellyfin vers Authentik)
After=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-equipage avatars
TimeoutStartSec=5min
Nice=10
UNIT_EOF
  cat > /etc/systemd/system/arrmada-equipage-avatars.timer <<UNIT_EOF
[Unit]
Description=Avatars de l'équipage (toutes les 10 minutes)
[Timer]
OnBootSec=5min
OnUnitActiveSec=10min
[Install]
WantedBy=timers.target
UNIT_EOF
  systemctl daemon-reload
  systemctl enable --now arrmada-equipage-age.timer >/dev/null 2>&1 || warn "Équipage : paliers d'âge non suivis (minuterie inactive)."
  systemctl enable --now arrmada-equipage-avatars.timer >/dev/null 2>&1 || warn "Équipage : avatars non recopiés dans Authentik (minuterie inactive)."
  systemctl enable arrmada-temps-ecran.service >/dev/null 2>&1 && systemctl restart arrmada-temps-ecran.service >/dev/null 2>&1 || warn "Équipage : temps d'écran non surveillé (service inactif)."
  systemctl enable --now arrmada-equipage.path >/dev/null 2>&1 || warn "Page Réglages : fenêtre Équipage inactive."
  systemctl start --no-block arrmada-equipage.service >/dev/null 2>&1 || true   # premier état (liste des membres)
}

if [[ "$LIGHT" == true ]]; then
  step "Connexion : identification intégrée à Traefik (version légère, pas d'Authentik)..."
  log "Pages d'administration protégées par Traefik : utilisateur admin, même mot de passe (déjà appliqué au compose)."
  theme_saison_installer retirer
  equipage_installer retirer
else
  step "Configuration du SSO (Authentik)..."
  authentik_provision_sso
  theme_saison_installer
  equipage_installer
  # Langues choisies par les membres -> Radarr, Sonarr (deux bandes son) et Bazarr (langues de sous-titres), remis ci-dessus
  while IFS= read -r _l; do [[ -z "$_l" ]] || log "Équipage : ${_l}"; done < <(timeout 180 /usr/local/sbin/arrmada-equipage langues 2>&1)
fi
if (( ${#ADMIN_PW_OLDS[@]} )); then
  if (( PW_ROTATE_FAIL )); then
    warn "Mot de passe d'administration : pas encore changé partout (voir plus haut) — l'ancien reste noté dans ${ENV_FILE} (ADMIN_PASSWORD_PREVIOUS) pour finir à la relance."
  else
    sed -i 's/^ADMIN_PASSWORD_PREVIOUS=.*/ADMIN_PASSWORD_PREVIOUS=/' "$ENV_FILE"
    log "Mot de passe d'administration : changé sur tous les services (ancien oublié)."
  fi
fi

final_check() {
  # Bilan automatique : évite les allers-retours de diagnostic — dit tout de suite ce qui ne va pas et pourquoi.
  log "Bilan de santé de la stack :"
  local ds dst
  IFS='|' read -r ds dst 2>/dev/null < "${BASE_DIR}/scripts/disque-sante.txt" || ds=""
  case "$ds" in
    ok)              log "  Disque(s) : ${dst}." ;;
    attention|panne) warn "  Disque(s) : ${dst}. Sauvegarder (5.3) puis prévoir le remplacement." ;;
    *)               log "  Disque(s) : santé non lisible (${dst:-SMART indisponible : boîtier USB ou machine virtuelle})." ;;
  esac
  local _od _ot _om _oc
  while IFS='|' read -r _od _ot _om _oc; do
    [[ -n "$_od" ]] && warn "  Disque interne ${_od} (${_om}) : contient déjà des données (${_oc}), pas utilisé. Pour l'effacer et l'ajouter à la bibliothèque : arrmada-stockage initialiser ${_od}"
  done < <(cat /var/lib/arrmada/disques-occupes.txt 2>/dev/null)
  [[ -n "$NTFY_SUJET" ]] && log "  Alertes : envoyées sur les téléphones abonnés à ${NTFY_SERVEUR}/${NTFY_SUJET} (appli ntfy)." \
    || { [[ -z "$APPRISE_URLS" ]] && log "  Alertes : désactivées (ALERTES_NTFY vide, page Réglages → Alertes)."; }
  [[ -n "$APPRISE_URLS" ]] && log "  Alertes : aussi sur $(wc -w <<<"$APPRISE_URLS") autre(s) canal(aux) (ALERTES_AUTRES, via Apprise)."
  local n st bad=0 code
  while IFS='|' read -r n st; do
    [[ -z "$n" ]] && continue
    if [[ "$st" == Up* && "$st" != *unhealthy* && "$st" != *starting* ]]; then continue; fi
    warn "  conteneur ${n} : ${st}  → su - ${TARGET_USER} -c 'XDG_RUNTIME_DIR=/run/user/${TARGET_UID} podman logs --tail 20 ${n}'"
    bad=1
  done < <(user_podman ps -a --format '{{.Names}}|{{.Status}}' 2>/dev/null || true)
  # Un conteneur jamais créé (image introuvable, port déjà pris...) n'apparaît pas dans "podman ps -a" : on compare donc
  # à la liste attendue, lue dans le compose généré (aucun nom en dur ici).
  local present
  present=$(user_podman ps -a --format '{{.Names}}' 2>/dev/null) || present=""
  while IFS= read -r n; do
    [[ -z "$n" ]] && continue
    grep -qxF -- "$n" <<<"$present" && continue
    warn "  conteneur ${n} : ABSENT (jamais créé — image introuvable ?)  → arrmada-appli start ${n}"
    bad=1
  done < <(awk '$1=="container_name:"{print $2}' "${BASE_DIR}/docker-compose.yml")
  if [[ "$(dig +short +time=3 +tries=1 "@${NODE_IP}" "test.${SSO_DOMAIN}" 2>/dev/null | head -1)" == "$NODE_IP" ]]; then
    log "  DNS Pi-hole : *.${SSO_DOMAIN} → ${NODE_IP} OK (pensez à mettre ${NODE_IP} comme DNS de vos appareils)."
  else
    warn "  DNS Pi-hole : *.${SSO_DOMAIN} ne résout pas via ${NODE_IP}. Test : dig @${NODE_IP} test.${SSO_DOMAIN}  | logs : podman logs pihole"
    bad=1
  fi
  # Routes protégées lues dans le compose (routers ayant le middleware de connexion) : rien en dur ici.
  #   complet : middleware authentik@docker, attendu = 302 vers auth.${SSO_DOMAIN} ;
  #   léger   : middleware connexion@docker (Traefik), attendu = 401 sans identifiants, et accès avec admin + mot de passe.
  local r sub hote redir mw ok_routes=() bad_routes=() code2
  [[ "$LIGHT" == true ]] && mw=connexion || mw=authentik
  while IFS= read -r r; do
    # Nom complet de la règle (la racine du Pont est le domaine lui-même : « sous-domaine.domaine » n'y existe pas)
    hote=$(grep -oP "routers\.${r}\.rule: Host\(.\K[^\`'\"]+" "${BASE_DIR}/docker-compose.yml" | head -1)
    hote=${hote//\$\{SSO_DOMAIN\}/$SSO_DOMAIN}; sub=${hote%%.*}
    [[ -z "$sub" ]] && continue
    [[ "$hote" == "$SSO_DOMAIN" ]] && sub=$hote
    read -r code redir < <(curl -s -o /dev/null -m 10 -w '%{http_code} %{redirect_url}\n' -H "Host: ${hote}" http://127.0.0.1/ 2>/dev/null || echo "000")
    if [[ "$LIGHT" == true ]]; then
      code2=$(curl -s -o /dev/null -m 10 -w '%{http_code}' -K <(printf 'user = "admin:%s"\n' "$AUTHENTIK_BOOTSTRAP_PASSWORD") -H "Host: ${hote}" http://127.0.0.1/ 2>/dev/null) || code2=000
      if [[ "$code" == "401" && "$code2" != "401" && "$code2" != "000" ]]; then ok_routes+=("$sub"); else bad_routes+=("${sub}:${code}/${code2}"); fi
    elif [[ "$code" == "302" && "$redir" == *"auth.${SSO_DOMAIN}"* ]]; then ok_routes+=("$sub"); else bad_routes+=("${sub}:${code}"); fi
  done < <(grep -oP "routers\.\K[a-z0-9-]+(?=\.middlewares: ${mw}@docker)" "${BASE_DIR}/docker-compose.yml" | sort -u)
  if (( ${#bad_routes[@]} == 0 )); then
    if [[ "$LIGHT" == true ]]; then log "  Traefik (version légère) : ${#ok_routes[@]} routes protégées demandent l'identifiant, et s'ouvrent avec admin + mot de passe."
    else log "  Traefik + SSO : ${#ok_routes[@]} routes protégées redirigent vers Authentik OK."; fi
  elif [[ "$LIGHT" == true ]]; then
    warn "  Traefik (version légère) : routes en échec (attendu 401 sans identifiants / accès avec) : ${bad_routes[*]} → podman logs traefik"; bad=1
  else
    warn "  Traefik + SSO : routes en échec (attendu 302 vers auth.${SSO_DOMAIN}) : ${bad_routes[*]}. Diagnostic : su - ${TARGET_USER} -c 'XDG_RUNTIME_DIR=/run/user/${TARGET_UID} podman logs --tail 20 traefik'"; bad=1
  fi
  # https:// -> http:// (port 443 de Traefik) : attendu = 302 vers la même adresse en http://. Seulement quand les
  # adresses sont en http (SCHEMA=http, ArrMada) : une version servie en https n'a pas ce renvoi.
  if [[ "$SCHEMA" == http ]]; then
    read -r code redir < <(curl -sk -o /dev/null -m 10 -w '%{http_code} %{redirect_url}\n' \
      --resolve "${NODE_NAME}.local:443:127.0.0.1" "https://${NODE_NAME}.local/" 2>/dev/null || echo "000")
    if [[ "$code" == 30[27] && "$redir" == "http://${NODE_NAME}.local/"* ]]; then
      log "  HTTPS : https://${NODE_NAME}.local renvoie bien vers http://${NODE_NAME}.local (Homer)."
    else
      warn "  HTTPS : https://${NODE_NAME}.local ne renvoie pas vers http:// (HTTP ${code} ${redir}) → podman logs traefik"; bad=1
    fi
  fi
  # Liens de secours : chaque port doit répondre par la page de l'appli (2xx/3xx) ou la fenêtre de connexion (401) ;
  # 404 = point d'entrée Traefik sans route, 000 = port fermé.
  local sn sko=() snb=0
  for sn in "${!SECOURS_URL[@]}"; do
    snb=$((snb+1))
    code=$(curl -s -o /dev/null -m 10 -w '%{http_code}' "${SECOURS_URL[$sn]/${NODE_IP}/127.0.0.1}" 2>/dev/null) || true
    [[ "$code" =~ ^(2..|3..|401)$ ]] || sko+=("${sn} (${code:-000})")
  done
  if (( ${#sko[@]} )); then warn "  Liens de secours (sans DNS) : $(( snb - ${#sko[@]} ))/${snb} répondent ; en panne : ${sko[*]}."
  else log "  Liens de secours (sans DNS) : ${snb}/${snb} répondent (http://${NODE_IP}:81xx, choisis seuls par l'accueil)."; fi
  # TV en direct (Freebox) : relais en marche et chaînes vues par Jellyfin
  if [[ "${TV_BOX:-}" == freebox ]]; then
    local tvn tvj
    tvn=$(curl -sf -m 15 "http://127.0.0.1:${TV_PORT}/playlist.m3u" | grep -c '^http') || tvn=0
    tvj=$(curl -sf -m 15 -H "Authorization: MediaBrowser Token=\"${JELLYFIN_API_KEY:-}\"" "http://127.0.0.1:8096/LiveTv/Channels?Limit=1" | jq -r '.TotalRecordCount // 0') || tvj=0
    if (( tvn > 0 && tvj > 0 )); then log "  TV en direct : ${tvj} chaîne(s) dans Jellyfin (Freebox : ${tvn})."
    else warn "  TV en direct : relais ${tvn} chaîne(s), Jellyfin ${tvj} (journalctl -u tv-freebox ; doc « La TV en direct »)."; fi
  fi
  # TV en direct par Internet : chaînes trouvées ce matin, et vues par Jellyfin
  if [[ "${TV_NET:-false}" == true ]]; then
    local tin
    tin=$(grep -c '^http' "${BASE_DIR}/jellyfin/config/tv-internet/playlist.m3u" 2>/dev/null) || tin=0
    if (( tin > 0 )); then log "  TV par Internet : ${tin} chaîne(s) en service ce matin ($(journalctl -u tv-internet -n 1 -o cat 2>/dev/null | sed 's/^tv-internet : //'))."
    else warn "  TV par Internet : aucune chaîne en service (journalctl -u tv-internet)."; fi
  fi
  if [[ "$TAILSCALE_ENABLED" == "true" ]]; then
    TS_STATE=$(tailscale status --json 2>/dev/null | jq -r '.BackendState // empty' 2>/dev/null) || TS_STATE=""
    if [[ "$TS_STATE" == "Running" ]]; then
      log "  Tailscale : connecté ($(tailscale ip -4 2>/dev/null | head -1)), SSH et pages web accessibles à distance."
    else
      warn "  Tailscale : NON connecté (état : ${TS_STATE:-absent}) — pas d'accès de secours. Relancer le script, ou : tailscale up --ssh"; bad=1
    fi
  fi
  if nft list table inet stack_filter >/dev/null 2>&1; then
    log "  Pare-feu : actif, $(grep -c '|autorise|' /etc/stack-appareils.txt 2>/dev/null) appareil(s) du LAN autorisé(s), objets connectés limités au DNS (commande « appareils »)."
  else
    warn "  Pare-feu : INACTIF — services exposés si la box laisse passer l'IPv6. Relancer : nft -f /etc/nftables.conf"; bad=1
  fi
  (( bad == 0 )) && log "  Tout est au vert." || warn "  Des points sont à revoir ci-dessus. Relancer ce script est sans risque (certains services mettent quelques minutes à devenir 'healthy')."
  return 0
}
final_check

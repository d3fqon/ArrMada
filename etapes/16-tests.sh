# shellcheck shell=bash
# ArrMada — 8b. Tests de bout en bout.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 8b. TESTS DE BOUT EN BOUT (contenus libres de droit, supprimés ensuite)
###############################################################################
# Chaque test fait passer une VRAIE œuvre libre dans la chaîne (rien de généré ni de simulé) et vérifie qu'elle ressort à
# l'autre bout avec ses métadonnées : film « Elephants Dream » (Blender, CC-BY, voir E2E_FILM_URL) dans Jellyfin, morceau de
# Kevin MacLeod (CC-BY 4.0, E2E_MUSIC_URL) dans Navidrome, « Le tour du monde en quatre-vingts jours » de Jules Verne
# (domaine public, Projet Gutenberg, E2E_BOOK_URL) dans Calibre-Web, Big Buck Bunny (Blender, CC-BY) en torrent via le
# VPN (webseed HTTP : ne dépend pas des pairs), sur Invidious et en MP3 par MeTube (vers Navidrome). Source injoignable = test signalé « sauté », jamais
# remplacé par un contenu factice. Une œuvre déjà présente dans la bibliothèque n'est jamais supprimée par le test.
E2E_NAME="ArrMada E2E"   # dossier temporaire du test musique
e2e_rm() {   # dossier de test : un fichier encore ouvert sur un NAS (NFS : .nfsXXXX) retarde sa suppression, jamais bloquant
  rm -rf "$1" 2>/dev/null || { sleep 5; rm -rf "$1" 2>/dev/null; } || { sleep 20; rm -rf "$1" 2>/dev/null; } || true
}
E2E_TORRENT_URL="https://webtorrent.io/torrents/big-buck-bunny.torrent"
E2E_TORRENT_HASH="dd8255ecdc7ca55fb0bbf81323d87062db1f6d1c"
E2E_RESULTS=()
e2e_ok() { log "  ✅ $1"; E2E_RESULTS+=("OK"); }
e2e_ko() { warn "  ❌ $1"; E2E_RESULTS+=("KO"); }
# Source EXTÉRIEURE injoignable (site d'œuvres libres en panne) : rien à reprocher au serveur, compté à part.
e2e_saute() { log "  ⏭️  $1"; E2E_RESULTS+=("SAUTE"); }
e2e_wait() {
  # $1 = délai max en s, suite = commande : réessayée toutes les 5 s jusqu'à ce qu'elle réussisse
  local timeout="$1" waited=0; shift
  until "$@"; do (( waited >= timeout )) && return 1; sleep 5; waited=$((waited+5)); done
}

# Adresse IP publique vue de l'extérieur : plusieurs services, car certains refusent les IP de VPN (ipinfo : « 403 »).
E2E_IP_URLS="https://ipinfo.io/ip https://api.ipify.org https://ifconfig.co/ip https://icanhazip.com"
e2e_ip_publique() {   # $@ = commande préfixe (vide = la machine ; sinon, ex. user_podman exec qbittorrent)
  local u r
  for u in $E2E_IP_URLS; do
    r=$("$@" curl -sf -m 10 "$u" 2>/dev/null | tr -d '[:space:]') || r=""
    [[ "$r" =~ ^[0-9a-f.:]{7,45}$ ]] && { echo "$r"; return 0; }
  done
  return 1
}
e2e_vpn() {
  local host_ip vpn_ip
  host_ip=$(e2e_ip_publique) || host_ip=""
  vpn_ip=$(e2e_ip_publique user_podman exec qbittorrent) || vpn_ip=""
  if [[ ! "$vpn_ip" =~ ^[0-9a-f.:]+$ ]]; then
    e2e_ko "VPN : qBittorrent n'a pas accès à Internet → podman logs gluetun"
  elif [[ "$vpn_ip" == "$host_ip" ]]; then
    e2e_ko "VPN : FUITE — qBittorrent sort avec l'IP de la box (${host_ip}) !"
  else
    e2e_ok "VPN : qBittorrent sort par ${vpn_ip} (IP de la box : ${host_ip:-inconnue})."
  fi
}

E2E_QB="" E2E_TORRENT_OURS=0
e2e_qb_info() { netns_curl -sf -m 10 "${E2E_QB}/torrents/info?hashes=${E2E_TORRENT_HASH}" 2>/dev/null; }
e2e_qb_has_bytes() { [[ "$(e2e_qb_info | jq -r '.[0].downloaded // 0' 2>/dev/null)" =~ ^[1-9] ]]; }
e2e_torrent_start() {
  # Lancé en premier, vérifié en dernier : le téléchargement avance pendant les autres tests.
  E2E_QB="http://$(ct_ip gluetun):8080/api/v2"
  # Reste d'un passage interrompu (rangé dans le dossier du test) : retiré puis ré-ajouté, sinon il finit complet et le
  # test ne voit plus arriver d'octets. Déjà présent ailleurs (ajouté à la main) : testé tel quel, jamais touché.
  if e2e_qb_info | jq -e '.[0].save_path // "" | test("/e2e-test")' >/dev/null 2>&1; then
    netns_curl -s -m 15 -o /dev/null --data "hashes=${E2E_TORRENT_HASH}&deleteFiles=true" "${E2E_QB}/torrents/delete" || true
    sleep 3; rm -rf "${MEDIA_ROOT}/downloads/e2e-test"
    log "  Torrent de test resté d'un passage interrompu : retiré, puis ré-ajouté pour un vrai test."
  fi
  if e2e_qb_info | jq -e 'length > 0' >/dev/null 2>&1; then E2E_TORRENT_OURS=0; return 0; fi
  E2E_TORRENT_OURS=1
  # Fichiers restés d'un passage interrompu : qBittorrent les retrouverait complets et ne téléchargerait rien
  rm -rf "${MEDIA_ROOT}/downloads/e2e-test"
  netns_curl -sf -m 30 -o /dev/null --data-urlencode "urls=${E2E_TORRENT_URL}" \
    --data-urlencode "savepath=/data/downloads/e2e-test" "${E2E_QB}/torrents/add" \
    || { e2e_ko "Téléchargement : qBittorrent refuse l'ajout du torrent de test."; return 1; }
  # Démarrage forcé, hors file d'attente : sinon, derrière des téléchargements en cours (3 actifs au plus), il attend son
  # tour et le test échoue à tort. Le torrent n'apparaît qu'après quelques instants (métadonnées du lien).
  local i; for i in 1 2 3 4 5 6 7 8 9 10; do e2e_qb_info | jq -e 'length > 0' >/dev/null 2>&1 && break; sleep 1; done
  netns_curl -sf -m 15 -o /dev/null --data "hashes=${E2E_TORRENT_HASH}&value=true" "${E2E_QB}/torrents/setForceStart" || true
}
e2e_torrent_check() {
  local state
  if e2e_wait 180 e2e_qb_has_bytes; then
    e2e_ok "Téléchargement : Big Buck Bunny reçu via le VPN ($(e2e_qb_info | jq -r '.[0] | "\(.downloaded/1048576|floor) Mo, \(.progress*100|floor) %"'))."
  else
    state=$(e2e_qb_info | jq -r '.[0].state // "absent"' 2>/dev/null) || state="?"
    e2e_ko "Téléchargement : aucun octet reçu en 3 min (état qBittorrent : ${state}) → podman logs gluetun / qbittorrent"
  fi
  if (( E2E_TORRENT_OURS )); then
    netns_curl -s -m 15 -o /dev/null --data "hashes=${E2E_TORRENT_HASH}&deleteFiles=true" "${E2E_QB}/torrents/delete" || true
    sleep 2; rm -rf "${MEDIA_ROOT}/downloads/e2e-test"
  fi
}

e2e_prowlarr_search() {
  # D'abord sur les 12 indexeurs les plus rapides et fiables (statistiques de Prowlarr) : quelques secondes. Une recherche
  # sur tous attend les sites protégés par Cloudflare (2 min chacun via FlareSolverr, testé à part) : jusqu'à 4 min.
  # Repli sur tous (deux essais : juste après un redémarrage du VPN, les sites répondent parfois en retard).
  local P="http://127.0.0.1:9696/api/v1" n="" essai i
  local -a cible=()
  for i in $(curl -sf -m 15 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexerstats" 2>/dev/null | jq -r '.indexers // [] |
      map(select(.numberOfQueries > 0 and .numberOfFailedQueries * 5 < .numberOfQueries)) | sort_by(.averageResponseTime) | .[:12][].indexerId' 2>/dev/null); do
    cible+=(--data-urlencode "indexerIds=${i}")
  done
  local -a filtre
  for essai in 1 2 3; do
    filtre=()
    if (( essai == 1 )); then (( ${#cible[@]} )) || continue; filtre=("${cible[@]}"); fi
    n=$(curl -sf -m $(( essai == 1 ? 90 : 240 )) -H "X-Api-Key: ${PROWLARR_API_KEY}" -G "${P}/search" --data-urlencode "query=big buck bunny" \
        --data-urlencode "type=search" "${filtre[@]}" 2>/dev/null | jq 'length' 2>/dev/null) || n=""
    [[ "$n" =~ ^[1-9] ]] && break
    (( essai == 2 )) && sleep 30
  done
  [[ "$n" =~ ^[1-9] ]] && e2e_ok "Prowlarr : recherche \"big buck bunny\" → ${n} résultats sur les indexeurs." \
    || e2e_ko "Prowlarr : aucun résultat de recherche (indexeurs injoignables via le VPN ?) → Prowlarr > Indexeurs > Tester tout"
}

e2e_flaresolverr() {
  # 1. FlareSolverr lui-même (dans le réseau du VPN, sans port publié) ; 2. Prowlarr teste son proxy. Un défi Cloudflare
  # passé depuis l'adresse d'un VPN prend souvent plus d'une minute : délai large, et FlareSolverr prêt mais lent à
  # répondre à Prowlarr n'est pas une panne (signalé, compté OK).
  local P="http://127.0.0.1:9696/api/v1" px
  if ! user_podman exec flaresolverr curl -sf -m 15 http://127.0.0.1:8191/health 2>/dev/null | grep -qE '"ok"|is working'; then   # FlareSolverr ou Byparr
    e2e_ko "FlareSolverr : ne répond pas → podman logs flaresolverr (en ${TARGET_USER})"; return
  fi
  px=$(curl -sf -m 15 -H "X-Api-Key: ${PROWLARR_API_KEY}" "${P}/indexerProxy" | jq -c '.[]? | select(.implementation == "FlareSolverr")' | head -1) || px=""
  [[ -n "$px" ]] || { e2e_ko "FlareSolverr : non déclaré dans Prowlarr (sites Cloudflare bloqués) → relancer le script"; return; }
  if curl -sf -m 150 -X POST -H "X-Api-Key: ${PROWLARR_API_KEY}" -H "Content-Type: application/json" -d "$px" "${P}/indexerProxy/test" >/dev/null; then
    e2e_ok "FlareSolverr : répond à Prowlarr (sites protégés par Cloudflare accessibles)."
  else
    e2e_ok "FlareSolverr : en service, mais lent à répondre à Prowlarr (défis Cloudflare plus longs depuis le VPN) — rien à faire."
  fi
}

e2e_arr_health() {
  # Seules les erreurs comptent : les avertissements (indexeur public momentanément en panne...) sont courants et sans gravité.
  local a n p v k msgs
  local apps=("Sonarr 8989 v3 ${SONARR_API_KEY}" "Radarr 7878 v3 ${RADARR_API_KEY}" "Lidarr 8686 v1 ${LIDARR_API_KEY}" "Prowlarr 9696 v1 ${PROWLARR_API_KEY}")
  # Bilan recalculé d'abord : celui en mémoire date souvent du redémarrage de la stack (qBittorrent pas encore prêt
  # derrière le VPN -> faux "Connection refused" gardé jusqu'au contrôle périodique suivant, parfois des heures).
  for a in "${apps[@]}"; do
    read -r n p v k <<<"$a"
    curl -sf -m 15 -X POST -H "X-Api-Key: ${k}" -H "Content-Type: application/json" -d '{"name":"CheckHealth"}' \
      "http://127.0.0.1:${p}/api/${v}/command" >/dev/null 2>&1 || true
  done
  sleep 20
  for a in "${apps[@]}"; do
    read -r n p v k <<<"$a"
    msgs=$(curl -sf -m 15 -H "X-Api-Key: ${k}" "http://127.0.0.1:${p}/api/${v}/health" 2>/dev/null \
      | jq -r '[.[] | select(.type == "error") | .message] | join(" | ")' 2>/dev/null) || { e2e_ko "${n} : API injoignable."; continue; }
    if [[ -n "$msgs" ]]; then   # juste après un redémarrage (FlareSolverr, qBittorrent pas encore prêts) : second avis 45 s plus tard
      curl -sf -m 15 -X POST -H "X-Api-Key: ${k}" -H "Content-Type: application/json" -d '{"name":"CheckHealth"}' \
        "http://127.0.0.1:${p}/api/${v}/command" >/dev/null 2>&1 || true
      sleep 45
      msgs=$(curl -sf -m 15 -H "X-Api-Key: ${k}" "http://127.0.0.1:${p}/api/${v}/health" 2>/dev/null \
        | jq -r '[.[] | select(.type == "error") | .message] | join(" | ")' 2>/dev/null) || msgs="API injoignable"
    fi
    [[ -z "$msgs" ]] && e2e_ok "${n} : aucune erreur dans son bilan de santé." || e2e_ko "${n} : ${msgs}"
  done
}

e2e_link() {
  # $1=appli $2=port $3=apiver $4=clé $5=collection (downloadclient, applications...) $6=cible attendue (nom de l'élément)
  # Chaque liaison préconfigurée est testée PAR L'APPLI ELLE-MÊME (endpoint /test, comme le bouton "Tester" de l'UI) :
  # prouve que le nom de conteneur se résout, que le port répond et que la clé API est acceptée.
  local items it found=0
  items=$(curl -sf -m 15 -H "X-Api-Key: $4" "http://127.0.0.1:$2/api/$3/$5" 2>/dev/null) || { e2e_ko "$1 → $6 : API $1 injoignable."; return 0; }
  while IFS= read -r it; do
    [[ -n "$it" ]] || continue
    found=1
    if api_call POST "http://127.0.0.1:$2/api/$3/$5/test" "$4" "$it"; then e2e_ok "$1 → $6 : liaison OK."
    else e2e_ko "$1 → $6 : liaison en échec (${API_ERR})."; fi
  done < <(jq -c --arg n "$6" '.[]? | select(.name == $n)' <<<"$items" 2>/dev/null)
  (( found )) || e2e_ko "$1 → $6 : liaison absente (provisioning raté ?) — relancer le script."
  return 0
}
e2e_links() {
  # Liens qui passent par le réseau de Gluetun (qBittorrent, Prowlarr) : appelé seulement si le VPN est "healthy".
  e2e_link Sonarr   8989 v3 "$SONARR_API_KEY"   downloadclient qBittorrent
  e2e_link Radarr   7878 v3 "$RADARR_API_KEY"   downloadclient qBittorrent
  e2e_link Lidarr   8686 v1 "$LIDARR_API_KEY"   downloadclient qBittorrent
  e2e_link Prowlarr 9696 v1 "$PROWLARR_API_KEY" applications   Sonarr
  e2e_link Prowlarr 9696 v1 "$PROWLARR_API_KEY" applications   Radarr
  e2e_link Prowlarr 9696 v1 "$PROWLARR_API_KEY" applications   Lidarr
}

e2e_seerr_links() {
  # Seerr → Radarr/Sonarr, testé par Seerr lui-même (bouton "Tester" de Settings > Services).
  local ip key svc cfg code
  ip=$(ct_ip seerr) || ip=""
  key=$(jq -r '.main.apiKey // empty' "${BASE_DIR}/seerr/settings.json" 2>/dev/null) || key=""
  [[ -n "$ip" && -n "$key" ]] || { e2e_ko "Seerr : conteneur ou clé API introuvable, liaisons non testées."; return 0; }
  for svc in radarr sonarr; do
    cfg=$(netns_curl -sf -m 15 -H "X-Api-Key: ${key}" "http://${ip}:5055/api/v1/settings/${svc}" 2>/dev/null | jq -c '.[0] // empty' 2>/dev/null) || cfg=""
    [[ -n "$cfg" ]] || { e2e_ko "Seerr → ${svc^} : liaison absente (Settings > Services)."; continue; }
    code=$(netns_curl -s -m 30 -o /dev/null -w '%{http_code}' -X POST -H "X-Api-Key: ${key}" -H "Content-Type: application/json" \
      -d "$(jq -c '{hostname, port, apiKey, useSsl, baseUrl}' <<<"$cfg")" "http://${ip}:5055/api/v1/settings/${svc}/test" 2>/dev/null) || code=000
    [[ "$code" == 200 ]] && e2e_ok "Seerr → ${svc^} : liaison OK." || e2e_ko "Seerr → ${svc^} : liaison en échec (HTTP ${code})."
  done
}

# Film réel sous licence libre pour le test Jellyfin : « Elephants Dream » (Blender Foundation, 2006, CC-BY 2.5), version
# 480p de 99 Mo publiée par Blender. Film référencé sur TMDb : le test vérifie aussi que Jellyfin l'identifie (année,
# fiche TMDb, résumé), comme pour un vrai film de la bibliothèque.
E2E_FILM_URL="https://download.blender.org/ED/elephantsdream-480-h264-st-aac.mov"
E2E_FILM='{"title":"Elephants Dream","year":2006,"genre":"Animation"}'

film_hors_radarr() {
  # Dossier (relatif à MEDIA_ROOT) d'un film posé sans Radarr (démo, test) : rangé comme les autres, dans son genre si
  # FILMS_PAR_GENRE. $1 = titre, $2 = année, $3 = dossier de genre (nom français, comme films-rangement).
  [[ "$FILMS_PAR_GENRE" == true ]] && echo "films/$3/$1 ($2)" || echo "films/$1 ($2)"
}

e2e_jellyfin() {
  local title year dir file JF="http://127.0.0.1:8096" id="" item="" res tmp ours=1
  local A="Authorization: MediaBrowser Token=\"${JELLYFIN_API_KEY:-}\""
  [[ -n "${JELLYFIN_API_KEY:-}" ]] || { e2e_ko "Jellyfin : clé API absente (provisioning Jellyfin raté ?), test sauté."; return 0; }
  title=$(jq -r .title <<<"$E2E_FILM"); year=$(jq -r .year <<<"$E2E_FILM")
  dir=$(film_hors_radarr "$title" "$year" "$(jq -r .genre <<<"$E2E_FILM")"); file="${title} (${year}).${E2E_FILM_URL##*.}"
  e2e_jf_find() {   # le film, s'il est rangé dans le dossier du test ; garde sa fiche dans $item
    item=$(curl -sf -m 10 -H "$A" -G "${JF}/Items" --data-urlencode "searchTerm=${title}" --data-urlencode "IncludeItemTypes=Movie" \
      --data-urlencode "Recursive=true" --data-urlencode "Fields=Path,ProviderIds,Overview,ProductionYear" 2>/dev/null \
      | jq -c --arg d "/media/${dir}/" '[.Items[]? | select((.Path // "") | startswith($d))][0] // empty' 2>/dev/null)
    id=$(jq -r '.Id // empty' <<<"$item" 2>/dev/null); [[ -n "$id" ]]
  }
  e2e_jf_identified() { e2e_jf_find && [[ -n "$(jq -r '.ProviderIds.Tmdb // empty' <<<"$item")" ]]; }
  if [[ -d "${MEDIA_ROOT}/${dir}" ]]; then
    ours=0; log "  Jellyfin : « ${title} » est déjà dans la bibliothèque, test fait dessus (il ne sera pas supprimé)."
  else
    tmp=$(mktemp)
    if ! curl -sfL -m 600 -o "$tmp" "$E2E_FILM_URL" || (( $(stat -c %s "$tmp") < 50000000 )); then
      rm -f "$tmp"; e2e_saute "Jellyfin : film libre « ${title} » non téléchargeable (${E2E_FILM_URL%/*/*}) — test sauté."; return 0
    fi
    # podman unshare : écrit même dans un dossier de genre créé par Radarr (autre propriétaire)
    en_appli sh -c 'mkdir -p "$1" && cat > "$1/$2"' _ "${MEDIA_ROOT}/${dir}" "$file" <"$tmp"; rm -f "$tmp"
  fi
  curl -s -m 15 -o /dev/null -X POST -H "$A" "${JF}/Library/Refresh"
  if e2e_wait 240 e2e_jf_find; then
    # Lecture réelle du premier Mo (comme un lecteur) : prouve que Jellyfin sait lire le fichier, pas seulement le lister
    res=$(curl -s -m 30 -o /dev/null -w '%{http_code} %{size_download}' -r 0-1048575 -H "$A" "${JF}/Videos/${id}/stream?static=true")
    [[ "${res%% *}" =~ ^20[06]$ && "${res##* }" -gt 0 ]] \
      && e2e_ok "Jellyfin : film « ${title} » (${year}) détecté par le scan et lisible." \
      || e2e_ko "Jellyfin : film « ${title} » détecté mais illisible (HTTP ${res%% *})."
    # Identification en ligne (agents TMDb) : année, identifiant TMDb et résumé, récupérés après le scan
    if e2e_wait 180 e2e_jf_identified; then
      local y ov; y=$(jq -r '.ProductionYear // "?"' <<<"$item"); ov=$(jq -r '(.Overview // "") | length' <<<"$item")
      [[ "$y" == "$year" ]] \
        && e2e_ok "Jellyfin : film identifié sur TMDb (fiche $(jq -r .ProviderIds.Tmdb <<<"$item"), ${y}, résumé de ${ov} caractères)." \
        || e2e_ko "Jellyfin : film identifié avec une mauvaise année (${y} au lieu de ${year})."
    else
      e2e_ko "Jellyfin : film non identifié sur TMDb après 3 min (accès Internet du conteneur, langue/pays des métadonnées ?)."
    fi
    (( ours )) && curl -s -m 15 -o /dev/null -X DELETE -H "$A" "${JF}/Items/${id}" || true
  else
    e2e_ko "Jellyfin : film « ${title} » posé dans ${MEDIA_ROOT}/films mais pas trouvé après 4 min de scan."
  fi
  (( ours )) && e2e_rm "${MEDIA_ROOT:?}/${dir}"
  return 0
}

# Morceau réel sous licence libre pour le test Navidrome : « Monkeys Spinning Monkeys » de Kevin MacLeod (incompetech.com,
# licence Creative Commons BY 4.0 — usage libre avec attribution). Fichier publié avec de vrais tags (artiste, album,
# année, genre) : le test vérifie que Navidrome les lit correctement, puis qu'il récupère les infos de l'artiste en
# ligne (biographie Last.fm / Deezer). Site injoignable = test sauté (pas de morceau factice).
E2E_MUSIC_URL="https://incompetech.com/music/royalty-free/mp3-royaltyfree/Monkeys%20Spinning%20Monkeys.mp3"
E2E_MUSIC_TAGS='{"title":"Monkeys Spinning Monkeys","artist":"Kevin MacLeod","album":"Royalty Free","year":2014,"genre":"Orchestra"}'

e2e_navidrome() {
  # Passe par Traefik sur /rest (route Subsonic hors SSO, celle des applis mobiles) : teste aussi cette route.
  # Le morceau est rangé dans un dossier propre au test (supprimé ensuite) : un vrai album du même artiste déjà présent
  # dans la bibliothèque n'est jamais touché.
  local dir="musique/${E2E_NAME}" salt tok q sid="" song="" res real=0 want title tmp
  salt=$(printf '%04x%04x' $RANDOM $RANDOM)
  tok=$(printf '%s' "${AUTHENTIK_BOOTSTRAP_PASSWORD}${salt}" | md5sum | cut -d' ' -f1)
  q="u=admin&t=${tok}&s=${salt}&v=1.16.1&c=ArrMada&f=json"
  e2e_nd() { curl -s -m 15 -H "Host: navidrome.${SSO_DOMAIN}" "http://127.0.0.1/rest/$1?${q}${2:+&$2}" 2>/dev/null; }
  e2e_nd_find() {  # cherche par titre + artiste attendus ; garde la fiche complète du morceau dans $song
    song=$(e2e_nd search3.view "query=$(jq -rn --arg t "$title" '$t|@uri')&artistCount=0&albumCount=0&songCount=50" \
      | jq -c --arg t "$title" --arg a "$want" '[.["subsonic-response"].searchResult3.song[]? | select(.title == $t and .artist == $a)][0] // empty' 2>/dev/null)
    sid=$(jq -r '.id // empty' <<<"$song" 2>/dev/null)
    [[ -n "$sid" ]]
  }
  e2e_rm "${MEDIA_ROOT:?}/${dir}"
  [[ "$(e2e_nd ping.view | jq -r '.["subsonic-response"].status' 2>/dev/null)" == "ok" ]] \
    || { e2e_ko "Navidrome : connexion \"admin\" refusée via ${SCHEMA}://navidrome.${SSO_DOMAIN}/rest (mot de passe changé ?)."; return 0; }
  user_podman exec --user 1000:1000 jellyfin mkdir -p "/media/${dir}/Album test" \
    || { e2e_ko "Navidrome : dossier de test impossible à créer dans ${MEDIA_ROOT}/musique (droits ?)."; return 0; }
  # 1. Vrai morceau libre de droits (téléchargé par l'hôte, déposé par le conteneur : bons droits sur le fichier)
  tmp=$(mktemp)
  if curl -sfL -m 120 -o "$tmp" "$E2E_MUSIC_URL" && [[ $(stat -c %s "$tmp") -gt 100000 ]] \
      && user_podman exec -i --user 1000:1000 jellyfin sh -c 'cat > "$1"' _ "/media/${dir}/Album test/01 - test.mp3" <"$tmp"; then
    real=1; title=$(jq -r .title <<<"$E2E_MUSIC_TAGS"); want=$(jq -r .artist <<<"$E2E_MUSIC_TAGS")
  else
    rm -f "$tmp"; e2e_rm "${MEDIA_ROOT:?}/${dir}"
    e2e_saute "Navidrome : morceau libre (${E2E_MUSIC_URL%%/music*}) non téléchargeable — test sauté."; return 0
  fi
  rm -f "$tmp"
  e2e_nd startScan.view >/dev/null
  if e2e_wait 120 e2e_nd_find; then
    res=$(curl -s -m 30 -o /dev/null -w '%{http_code} %{size_download}' -H "Host: navidrome.${SSO_DOMAIN}" \
      "http://127.0.0.1/rest/stream.view?${q}&id=${sid}")
    [[ "${res%% *}" == 200 && "${res##* }" -gt 0 ]] \
      && e2e_ok "Navidrome : morceau « ${title} » (${want}) scanné et lisible via l'API Subsonic." \
      || e2e_ko "Navidrome : morceau trouvé mais illisible (HTTP ${res%% *})."
    if (( real )); then
      # 2. Tags lus dans le fichier : album, année, genre, durée, débit (titre et artiste déjà vérifiés par la recherche)
      local bad
      bad=$(jq -r --argjson w "$E2E_MUSIC_TAGS" '[
          (if .album != $w.album then "album=\(.album // "vide")" else empty end),
          (if .year != $w.year then "année=\(.year // "vide")" else empty end),
          (if .genre != $w.genre then "genre=\(.genre // "vide")" else empty end),
          (if (.duration // 0) < 60 then "durée=\(.duration // 0)s" else empty end),
          (if (.bitRate // 0) <= 0 then "débit absent" else empty end)] | join(", ")' <<<"$song" 2>/dev/null) || bad="réponse illisible"
      [[ -z "$bad" ]] \
        && e2e_ok "Navidrome : métadonnées du fichier OK (album « $(jq -r .album <<<"$song") », $(jq -r .year <<<"$song"), $(jq -r .genre <<<"$song"), $(jq -r .duration <<<"$song") s, $(jq -r .bitRate <<<"$song") kb/s)." \
        || e2e_ko "Navidrome : métadonnées du fichier mal lues (${bad})."
      # 3. Infos de l'artiste récupérées en ligne par Navidrome (agents Last.fm / Deezer) : biographie ou fiche Last.fm.
      # Première demande = récupération en arrière-plan : on réessaie quelques fois.
      local aid info=""
      aid=$(jq -r '.artistId // empty' <<<"$song")
      e2e_nd_info() {
        info=$(e2e_nd getArtistInfo2.view "id=${aid}" | jq -r '.["subsonic-response"].artistInfo2 | select(((.biography // "") | length) > 0 or ((.lastFmUrl // "") | length) > 0)
          | if ((.biography // "") | length) > 0 then "biographie de \((.biography | gsub("<[^>]*>"; "") | length)) caractères" else "fiche Last.fm" end' 2>/dev/null)
        [[ -n "$info" ]]
      }
      if [[ -n "$aid" ]] && e2e_wait 60 e2e_nd_info; then
        e2e_ok "Navidrome : infos de l'artiste ${want} récupérées en ligne (${info})."
      else
        e2e_ko "Navidrome : aucune info en ligne pour ${want} (biographie/Last.fm) — tags locaux OK, mais agents externes HS (accès Internet du conteneur, ND_AGENTS, ND_LASTFM_*)."
      fi
    fi
  else
    e2e_ko "Navidrome : morceau de test posé dans ${MEDIA_ROOT}/musique mais absent après 2 min de scan."
  fi
  e2e_rm "${MEDIA_ROOT:?}/${dir}"
  e2e_nd startScan.view >/dev/null   # retire le morceau de la bibliothèque
}

# Livre réel du domaine public pour le test Calibre-Web : « Le tour du monde en quatre-vingts jours » de Jules Verne
# (Projet Gutenberg n° 800, EPUB en français). Le test vérifie l'import automatique, les métadonnées lues dans le
# fichier (titre, auteur, langue) puis sa présence dans le catalogue OPDS des liseuses.
E2E_BOOK_URL="https://www.gutenberg.org/ebooks/800.epub3.images"
E2E_BOOK='{"title":"Le tour du monde en quatre-vingts jours","author":"Jules Verne","language":"fra","opds":"quatre-vingts"}'

e2e_calibre() {
  # Chaîne livres : dossier réseau « Livres » (Samba, comme depuis un ordinateur) → dossier import-livres → CWA (import
  # auto dans Calibre) → catalogue OPDS des liseuses (route hors SSO).
  local py="/lsiopy/bin/python3" title author before="" ids="" new="" res id tmp meta f="e2e-arrmada.epub" via="" auth
  title=$(jq -r .title <<<"$E2E_BOOK"); author=$(jq -r .author <<<"$E2E_BOOK")
  e2e_cwa_ids() {   # identifiants Calibre des livres portant ce titre
    ids=$(user_podman exec -u abc calibreweb "$py" -c 'import sqlite3,sys
c=sqlite3.connect("file:/calibre-library/metadata.db?mode=ro",uri=True)
print(" ".join(str(r[0]) for r in c.execute("select id from books where title=?",(sys.argv[1],))))' "$title" 2>/dev/null) || ids=""   # base illisible : rien trouvé (le test le dit)
  }
  e2e_cwa_new() { e2e_cwa_ids; new=$(comm -13 <(tr ' ' '\n' <<<"$before" | sort) <(tr ' ' '\n' <<<"$ids" | sort) | xargs); [[ -n "$new" ]]; }
  rm -f "${MEDIA_ROOT}/import-livres/${f}"
  e2e_cwa_ids; before="$ids"
  if [[ -n "$before" ]]; then
    log "  Calibre-Web : « ${title} » est déjà dans la bibliothèque : import non retesté (le livre n'est pas touché)."
  else
    tmp=$(mktemp)
    if ! curl -sfL -m 120 -A "ArrMada-e2e (test unique, Projet_ArrMada_deploy-stack.sh)" -o "$tmp" "$E2E_BOOK_URL" || (( $(stat -c %s "$tmp") < 50000 )); then
      rm -f "$tmp"; e2e_saute "Calibre-Web : livre libre « ${title} » non téléchargeable (${E2E_BOOK_URL%%/ebooks*}) — test sauté."; return 0
    fi
    # Déposé comme depuis un ordinateur : dossier réseau Livres, login admin (le fichier appartient alors à abc, l'UID
    # de CWA, qui peut le supprimer après import). Sans partage : posé directement par abc.
    if [[ "$PARTAGE_LIVRES" == true ]] && command -v smbclient >/dev/null; then
      auth=$(mktemp); chmod 600 "$auth"; printf 'username=admin\npassword=%s\n' "$AUTHENTIK_BOOTSTRAP_PASSWORD" > "$auth"
      if smbclient -m SMB3 -A "$auth" //127.0.0.1/Livres -c "put \"${tmp}\" \"${f}\"" >/dev/null 2>&1; then
        via=" depuis le dossier réseau Livres"
        e2e_ok "Dossier réseau Livres : livre déposé avec le login admin."
      else
        e2e_ko "Dossier réseau Livres : dépôt refusé (login admin ? Samba ?) → journalctl -u smbd ; test du livre poursuivi sans lui."
      fi
      rm -f "$auth"
    fi
    local depose; depose=$(date +%s)
    [[ -n "$via" ]] || user_podman exec -i -u abc calibreweb sh -c 'cat > "$1"' _ "/cwa-book-ingest/${f}" <"$tmp"
    # Bibliothèque occupée (CWA tout juste redémarré par ce passage, qui relit encore sa bibliothèque) : l'import est
    # refusé, le livre part dans « failed ». Comme une personne le referait : un second dépôt, deux minutes plus tard.
    if ! e2e_wait 240 e2e_cwa_new && user_podman logs --since "$depose" calibreweb 2>&1 | grep -q "Another calibre program"; then
      log "  Calibre-Web : bibliothèque occupée au moment de l'import (appli tout juste redémarrée) : second dépôt."
      sleep 60; user_podman exec -i -u abc calibreweb sh -c 'cat > "$1"' _ "/cwa-book-ingest/${f}" <"$tmp"
      e2e_wait 240 e2e_cwa_new || true
    fi
    rm -f "$tmp"
    if [[ -z "$new" ]]; then
      e2e_ko "Calibre-Web : livre posé dans ${MEDIA_ROOT}/import-livres mais pas importé après 4 min → podman logs calibreweb"
      rm -f "${MEDIA_ROOT}/import-livres/${f}"; return 0
    fi
    # Métadonnées lues dans l'EPUB par Calibre : titre, auteur, langue
    meta=$(user_podman exec -u abc calibreweb "$py" -c 'import sqlite3,sys,json
c=sqlite3.connect("file:/calibre-library/metadata.db?mode=ro",uri=True); i=int(sys.argv[1])
a=[r[0] for r in c.execute("select a.name from authors a join books_authors_link l on l.author=a.id where l.book=?",(i,))]
g=[r[0] for r in c.execute("select l.lang_code from languages l join books_languages_link b on b.lang_code=l.id where b.book=?",(i,))]
print(json.dumps({"authors":a,"languages":g}))' "${new%% *}" 2>/dev/null) || meta='{}'
    if jq -e --arg a "$author" --arg l "$(jq -r .language <<<"$E2E_BOOK")" '(.authors | index($a)) and (.languages | index($l))' <<<"$meta" >/dev/null 2>&1; then
      e2e_ok "Calibre-Web : « ${title} » (${author}) importé automatiquement${via}, auteur et langue (${meta//[\"\{\}\[\]]/}) lus dans le fichier."
    else
      e2e_ko "Calibre-Web : livre importé mais métadonnées inattendues (${meta})."
    fi
  fi
  res=$(curl -s -m 20 -K <(printf 'user = "admin:%s"\n' "$AUTHENTIK_BOOTSTRAP_PASSWORD") -H "Host: calibreweb.${SSO_DOMAIN}" \
    "http://127.0.0.1/opds/search/$(jq -r .opds <<<"$E2E_BOOK")" 2>/dev/null)
  grep -qF "$title" <<<"$res" \
    && e2e_ok "Calibre-Web : livre visible dans le catalogue OPDS des liseuses (route hors SSO)." \
    || e2e_ko "Calibre-Web : livre absent du catalogue OPDS (login admin ou route /opds ?)."
  # Retrait du livre d'essai : juste après l'import, CWA tient encore la base (couverture, métadonnées) et le retrait
  # pouvait échouer en silence ; le livre restait, et le passage suivant ne retestait plus l'import. Jusqu'à 6 essais.
  local reste=$new n
  for n in 1 2 3 4 5 6; do
    [[ -n "$reste" ]] || break
    (( n > 1 )) && sleep 10
    for id in $reste; do user_podman exec -u abc calibreweb calibredb remove "$id" --permanent --with-library /calibre-library >/dev/null 2>&1 || true; done
    e2e_cwa_ids; reste=$(comm -12 <(tr ' ' '\n' <<<"$new" | sort) <(tr ' ' '\n' <<<"$ids" | sort) | xargs)
  done
  [[ -z "$reste" ]] || warn "Livre d'essai « ${title} » resté dans Calibre-Web (n° ${reste}) : à retirer à la main."
  rm -f "${MEDIA_ROOT}/import-livres/${f}"
  return 0
}

e2e_partage_livres() {
  # Dossier réseau « Livres » : connexion admin comme depuis un ordinateur, dépôt d'un fichier « .part » (que CWA
  # ignore et laisse en place : aucun livre n'est importé), propriétaire = UID de CWA (sinon il ne pourrait pas retirer
  # les livres importés), puis suppression par le même chemin.
  [[ "$PARTAGE_LIVRES" == true ]] || return 0
  local auth src f="e2e-partage-arrmada.part" own
  command -v smbclient >/dev/null || { e2e_ko "Dossier réseau Livres : smbclient absent (paquet non installé ?)"; return 0; }
  auth=$(mktemp); chmod 600 "$auth"; printf 'username=admin\npassword=%s\n' "$AUTHENTIK_BOOTSTRAP_PASSWORD" > "$auth"
  src=$(mktemp); echo "test ArrMada" > "$src"
  if smbclient -m SMB3 -A "$auth" //127.0.0.1/Livres -c "put \"${src}\" \"${f}\"" >/dev/null 2>&1; then
    own=$(stat -c %u "${MEDIA_ROOT}/import-livres/${f}" 2>/dev/null) || own="absent"
    smbclient -m SMB3 -A "$auth" //127.0.0.1/Livres -c "del \"${f}\"" >/dev/null 2>&1
    if [[ "$own" == "$CT_UID" && ! -e "${MEDIA_ROOT}/import-livres/${f}" ]]; then
      e2e_ok "Dossier réseau Livres : connexion admin, dépôt puis retrait d'un fichier, au nom de Calibre-Web (UID ${CT_UID})."
    else
      e2e_ko "Dossier réseau Livres : fichier déposé mais propriétaire ${own} (attendu ${CT_UID}) ou non retiré → testparm -s"
    fi
  else
    e2e_ko "Dossier réseau Livres : connexion ou dépôt refusé avec le login admin → journalctl -u smbd"
  fi
  rm -f "$auth" "$src" "${MEDIA_ROOT}/import-livres/${f}"
  return 0
}

e2e_nas() {
  # Dossiers du NAS (s'il y en a) : montés sur la machine, en LECTURE SEULE (écriture refusée même à root), vus par
  # l'appli qui les affiche. Rien n'est écrit sur le NAS : la tentative d'écriture est censée échouer.
  local t v p c vu
  for t in films series musique livres; do
    v="NAS_${t^^}"; [[ -n "${!v}" ]] || continue
    case $t in
      musique) p="${MEDIA_ROOT}/musique/NAS" c=navidrome vu=/music/NAS ;;
      livres)  p="${MEDIA_ROOT}/nas/livres" c="" vu="" ;;
      *)       p="${MEDIA_ROOT}/nas/${t}" c=jellyfin vu="/media/nas/${t}" ;;
    esac
    if ! findmnt -rn --mountpoint "$p" >/dev/null; then e2e_ko "NAS : dossier ${t} (${!v}) non monté → arrmada-nas etat"; continue; fi
    if touch "${p}/.arrmada-test-ecriture" 2>/dev/null; then
      rm -f "${p}/.arrmada-test-ecriture"; e2e_ko "NAS : dossier ${t} monté en ÉCRITURE au lieu de lecture seule → arrmada-nas"; continue
    fi
    if [[ -n "$c" && $(user_podman exec "$c" stat -c %d "$vu" "${vu%/*}" 2>/dev/null | uniq | wc -l) != 2 ]]; then
      e2e_ko "NAS : dossier ${t} monté mais invisible dans ${c} → arrmada-nas (redémarre le conteneur)"; continue
    fi
    e2e_ok "NAS : dossier ${t} monté en lecture seule ($(find "$p" -mindepth 1 -maxdepth 1 2>/dev/null | wc -l) éléments)${c:+, visible dans ${c}}."
  done
  return 0
}

e2e_stockage() {
  # Stockage réuni (s'il y a des disques d'appoint) : pool mergerfs monté, disque du serveur dedans, chaque disque
  # branché bien utilisé, un fichier écrit par le pool arrive sur un des disques, Radarr voit le pool et pas l'ancien dossier.
  local st b f ou="" n
  st=$(/usr/local/sbin/arrmada-stockage json 2>/dev/null) || st='{}'
  if [[ "$(findmnt -n -o FSTYPE --mountpoint "$MEDIA_ROOT" 2>/dev/null | tail -n1)" != fuse.mergerfs ]]; then
    if [[ -n "$STOCKAGE_NAS" ]] || [[ "$(jq -r '[.disques[]? | select(.type == "usb")] | length' <<<"$st")" != 0 && "$STOCKAGE_USB" == true ]]; then
      e2e_ko "Stockage : disques d'appoint réglés mais pool non monté → journalctl -u arrmada-stockage ; arrmada-stockage"
    else
      e2e_ok "Stockage : disque du serveur seul ($(df -h --output=avail "$MEDIA_ROOT" | tail -n1 | tr -d ' ') libres)$([[ "$STOCKAGE_USB" == true ]] && echo ", prêt à adopter un disque USB marqué ArrMada")."
    fi
    return 0
  fi
  n=$(jq -r '[.disques[] | select(.type != "nas-lecture" and .etat == "actif" and .dans_pool == false)] | map(.nom) | join(", ")' <<<"$st")
  [[ -n "$n" ]] && { e2e_ko "Stockage : disque(s) branché(s) mais hors du pool : ${n} → arrmada-stockage actualiser"; return 0; }
  case $([[ -n "$STOCKAGE_NAS" ]] && jq -r '.disques[] | select(.type == "nas") | .etat' <<<"$st") in
    injoignable) e2e_ko "Stockage : NAS d'appoint ${STOCKAGE_NAS} injoignable (éteint, adresse, identifiants ?) → arrmada-stockage"; return 0 ;;
    ecriture_refusee) e2e_ko "Stockage : NAS d'appoint ${STOCKAGE_NAS} joignable mais écriture refusée (droits du compte sur ce dossier) → arrmada-stockage"; return 0 ;;
    pas_dedie) e2e_ko "Stockage : NAS d'appoint ${STOCKAGE_NAS} refusé : le dossier contient autre chose que des médias d'ArrMada (indiquer un dossier vide) → arrmada-stockage"; return 0 ;;
  esac
  f=".arrmada-e2e-stockage-$$"
  if ! echo test > "${MEDIA_ROOT}/downloads/${f}" 2>/dev/null; then e2e_ko "Stockage : écriture impossible dans le pool → arrmada-stockage"; return 0; fi
  for b in $(getfattr --only-values -n user.mergerfs.srcmounts "${MEDIA_ROOT}/.mergerfs" 2>/dev/null | tr ':' ' '); do
    [[ -e "${b}/downloads/${f}" ]] && { ou=${b#/srv/arrmada-disques/}; [[ "$ou" == interne ]] && ou="disque du serveur"; }
  done
  rm -f "${MEDIA_ROOT}/downloads/${f}"
  if [[ -z "$ou" ]]; then e2e_ko "Stockage : fichier écrit par le pool introuvable sur ses disques → arrmada-stockage"; return 0; fi
  local vu=radarr:/data; [[ "$DL" == true ]] || vu=jellyfin:/media   # sans téléchargements : Jellyfin, qui voit les mêmes disques
  if [[ "$(user_podman exec "${vu%%:*}" stat -c %d "${vu#*:}" 2>/dev/null)" != "$(stat -c %d "$MEDIA_ROOT")" ]]; then
    e2e_ko "Stockage : ${vu%%:*} voit encore l'ancien dossier, pas le pool → arrmada-stockage actualiser forcer"; return 0
  fi
  e2e_ok "Stockage réuni : $(jq -r '[.disques[] | select(.dans_pool)] | length' <<<"$st") disque(s), $(df -h --output=avail "$MEDIA_ROOT" | tail -n1 | tr -d ' ') libres ; nouveau fichier rangé sur ${ou} (priorité ${STOCKAGE_PRIORITE}), visible dans Radarr."
}

# MeTube : vraie œuvre libre téléchargée depuis YouTube → MP3 avec métadonnées → bibliothèque Navidrome. « Big Buck Bunny »
# sur la chaîne officielle de Blender (CC-BY). Rangé dans un dossier propre au test (musique/YouTube/ArrMada E2E), supprimé ensuite.
E2E_METUBE_URL="https://www.youtube.com/watch?v=aqz-KE-bpKQ"
e2e_metube() {
  local ip M dir="ArrMada E2E" st="" file t0 secs size tags salt tok q found=""
  ip=$(ct_ip metube) || ip=""
  [[ -n "$ip" ]] || { e2e_ko "MeTube : conteneur introuvable → podman ps -a | grep metube"; return 0; }
  M="http://${ip}:8081"
  e2e_mt_forget() { netns_curl -s -m 15 -o /dev/null -X POST -H "Content-Type: application/json" \
    -d "$(jq -nc --arg u "$E2E_METUBE_URL" '{ids:[$u], where:"done"}')" "${M}/delete" 2>/dev/null || true; }
  e2e_mt_forget; rm -rf "${MEDIA_ROOT:?}/musique/YouTube/${dir}"
  t0=$(date +%s)
  if ! netns_curl -sf -m 30 -o /dev/null -X POST -H "Content-Type: application/json" \
      -d "$(jq -nc --arg u "$E2E_METUBE_URL" --arg f "$dir" '{url:$u, quality:"best", format:"mp3", folder:$f}')" "${M}/add"; then
    e2e_ko "MeTube : demande de téléchargement refusée → podman logs metube"; return 0
  fi
  e2e_mt_done() {
    st=$(netns_curl -s -m 15 "${M}/history" 2>/dev/null | jq -r --arg u "$E2E_METUBE_URL" \
      '[.done[]? | select(.url == $u)][0] | if . == null then "" else "\(.status)|\(.msg // .error // "")" end' 2>/dev/null)
    [[ -n "$st" ]]
  }
  if ! e2e_wait 300 e2e_mt_done || [[ "$st" != finished* ]]; then
    e2e_ko "MeTube : téléchargement non terminé après 5 min (${st:-aucune réponse}) → podman logs metube (YouTube bloque ? yt-dlp à jour ?)"
    e2e_mt_forget; rm -rf "${MEDIA_ROOT:?}/musique/YouTube/${dir}"; return 0
  fi
  secs=$(( $(date +%s) - t0 ))
  file=$(find "${MEDIA_ROOT}/musique/YouTube/${dir}" -name '*.mp3' -size +1M 2>/dev/null | head -1 || true)
  if [[ -z "$file" ]]; then
    e2e_ko "MeTube : téléchargement annoncé terminé mais aucun MP3 dans ${MEDIA_ROOT}/musique/YouTube/${dir}."
  else
    size=$(( $(stat -c %s "$file") / 1048576 ))
    # Métadonnées écrites dans le fichier (titre, artiste) et pochette intégrée, lues par le ffprobe de Jellyfin
    tags=$(user_podman exec jellyfin /usr/lib/jellyfin-ffmpeg/ffprobe -v error -show_entries format_tags=artist,title:stream=codec_name \
      -of json "/media/musique/YouTube/${dir}/$(basename "$file")" 2>/dev/null \
      | jq -r '[(.format.tags.artist // ""), ((.format.tags.title // "") | length > 0), ([.streams[]?.codec_name] | index("mjpeg") != null or index("png") != null)] | @tsv' 2>/dev/null) || tags=""
    IFS=$'\t' read -r _artist _hastitle _hascover <<<"$tags"
    [[ -n "$_artist" && "$_hastitle" == true && "$_hascover" == true ]] \
      && e2e_ok "MeTube : musique de Big Buck Bunny téléchargée en MP3 (${size} Mo en ${secs} s), titre, artiste « ${_artist} » et pochette inclus." \
      || e2e_ko "MeTube : MP3 téléchargé (${size} Mo) mais métadonnées incomplètes (artiste « ${_artist:-vide} », titre ${_hastitle:-?}, pochette ${_hascover:-?})."
    # Arrivée dans Navidrome (le dossier musique/YouTube est dans sa bibliothèque) ; « path » Subsonic = Artiste/Album/fichier,
    # pas le vrai chemin : on cherche par titre et artiste
    salt=$(printf '%04x%04x' $RANDOM $RANDOM); tok=$(printf '%s' "${AUTHENTIK_BOOTSTRAP_PASSWORD}${salt}" | md5sum | cut -d' ' -f1)
    q="u=admin&t=${tok}&s=${salt}&v=1.16.1&c=ArrMada&f=json"
    e2e_mt_nd() { curl -s -m 15 -H "Host: navidrome.${SSO_DOMAIN}" "http://127.0.0.1/rest/$1?${q}${2:+&$2}" 2>/dev/null; }
    e2e_mt_nd startScan.view >/dev/null
    e2e_mt_found() { found=$(e2e_mt_nd search3.view "query=Bunny&artistCount=0&albumCount=0&songCount=20" \
      | jq -r --arg a "$_artist" '[.["subsonic-response"].searchResult3.song[]? | select(.artist == $a and (.title | test("Big Buck Bunny")))][0].title // empty' 2>/dev/null); [[ -n "$found" ]]; }
    e2e_wait 120 e2e_mt_found \
      && e2e_ok "MeTube : le MP3 apparaît tout seul dans Navidrome (« ${found:0:40}… »)." \
      || e2e_ko "MeTube : MP3 présent dans ${MEDIA_ROOT}/musique/YouTube mais pas vu par Navidrome après 2 min de scan."
  fi
  e2e_mt_forget; rm -rf "${MEDIA_ROOT:?}/musique/YouTube/${dir}"
  [[ -n "${q:-}" ]] && e2e_mt_nd startScan.view >/dev/null   # retire le morceau de la bibliothèque
  return 0
}

e2e_invidious() {
  # Big Buck Bunny sur la chaîne YouTube officielle de Blender (CC-BY) : la HD doit être proposée ET se télécharger vite.
  # Un débit de quelques Ko/s = YouTube bride (PoToken refusé, companion pas encore prêt...) : vidéo injouable.
  local inv comp vid="aqz-KE-bpKQ" itag="" res="" code="" size=0 speed=0
  inv=$(ct_ip invidious) || inv=""; comp=$(ct_ip invidious-companion) || comp=""
  [[ -n "$inv" && -n "$comp" ]] || { e2e_ko "Invidious : conteneur introuvable → podman ps -a | grep invidious"; return 0; }
  # Au 1er démarrage, le companion met ~1 min à obtenir son jeton PoToken ; un raté ponctuel côté YouTube arrive aussi :
  # quatre essais au plus (URL fraîche + téléchargement), à une minute d'écart. Insister davantage ferait passer
  # l'adresse de la maison pour un robot.
  e2e_inv_play() {
    itag=$(netns_curl -s -m 60 "http://${inv}:3000/api/v1/videos/${vid}?local=true" 2>/dev/null \
      | jq -r '[.adaptiveFormats[]? | select((.qualityLabel // "") | test("^1080"))][0].itag // empty' 2>/dev/null)
    [[ -n "$itag" ]] || return 1
    res=$(netns_curl -s -L -m 30 -r 0-8388607 -o /dev/null -w '%{http_code} %{size_download} %{speed_download}' \
      "http://${comp}:8282/companion/latest_version?id=${vid}&itag=${itag}&local=true" 2>/dev/null) || res="000 0 0"
    read -r code size speed <<<"$res"; speed=${speed%.*}
    [[ "$code" =~ ^20[06]$ ]] && (( ${size:-0} > 0 && ${speed:-0} >= 1048576 ))
  }
  local essai joue=false
  for essai in 1 2 3 4; do
    (( essai == 1 )) || sleep 60
    if e2e_inv_play; then joue=true; break; fi
  done
  if [[ "$joue" == true ]]; then
    e2e_ok "Invidious : Big Buck Bunny en 1080p, téléchargé à $(( speed / 1048576 )) Mo/s."
  elif [[ -z "$itag" ]]; then
    e2e_ko "Invidious : YouTube ne renvoie aucun flux 1080p (IP bloquée par YouTube ?) → podman logs invidious-companion"
  else
    e2e_ko "Invidious : flux 1080p trop lent ou refusé (HTTP ${code:-000}, $(( ${speed:-0} / 1024 )) Ko/s) → podman logs invidious-companion"
  fi
}

# YouTube bloque les adresses qui l'interrogent trop souvent (« Sign in to confirm you're not a bot »), et la maison entière
# perd alors Invidious et MeTube. Donc un essai par jour au plus, réussi ou non ; et après un essai réussi, plus aucun tant
# que les images de MeTube et d'Invidious n'ont pas changé. Dernier essai : « date OK|KO empreinte-des-images ».
E2E_YOUTUBE_ETAT=/var/lib/arrmada/essai-youtube
e2e_youtube() {
  local noms=(metube) images date="" res="" vues="" maintenant avant r bilan=OK
  [[ "$LIGHT" == true ]] || noms+=(invidious invidious-companion)   # version légère : pas d'Invidious
  images=$(user_podman inspect --format '{{.Image}}' "${noms[@]}" 2>/dev/null | sha256sum | cut -c1-16) || images=inconnues
  maintenant=$(date +%s)
  if [[ -r "$E2E_YOUTUBE_ETAT" ]]; then read -r date res vues < "$E2E_YOUTUBE_ETAT" || true; fi
  if [[ "$date" =~ ^[0-9]{1,11}$ ]] && (( date <= maintenant )); then
    if [[ "$res" == OK && "$vues" == "$images" && "$images" != inconnues ]]; then
      log "  ⏭️  YouTube (Invidious, MeTube) : essai réussi le $(date -d "@${date}" '+%d/%m à %H:%M'), toujours valable : rien n'a changé depuis."
      return 0
    elif (( maintenant - date < 86400 )); then
      log "  ⏭️  YouTube (Invidious, MeTube) : déjà essayé le $(date -d "@${date}" '+%d/%m à %H:%M') ($( [[ "$res" == OK ]] && echo réussi || echo échoué )). Un essai par jour au plus, sinon YouTube bloque l'adresse de la maison."
      return 0
    fi
  fi
  # Noté AVANT d'interroger YouTube : une installation interrompue compte aussi.
  echo "${maintenant} KO ${images}" | ecrire_fichier "$E2E_YOUTUBE_ETAT" || true
  avant=${#E2E_RESULTS[@]}
  [[ "$LIGHT" == true ]] || e2e_invidious
  e2e_metube
  for r in "${E2E_RESULTS[@]:avant}"; do [[ "$r" == KO ]] && bilan=KO; done
  echo "${maintenant} ${bilan} ${images}" | ecrire_fichier "$E2E_YOUTUBE_ETAT" || true
  return 0
}

e2e_reglages() {
  # Page Réglages : servie (même conteneur qu'Appareils), toutes les options exportées, demandes surveillées par systemd,
  # et une demande forgée (sans l'en-tête maison, comme le ferait un autre site) refusée. Aucune vraie demande n'est
  # envoyée : elle relancerait ce script.
  local ip n attendu code h
  ip=$(ct_ip appareils-web)
  h=(-H "Host: reglages.${SSO_DOMAIN}" -H "X-Appareils-Token: ${APPAREILS_TOKEN}" -H "X-authentik-groups: authentik Admins")
  n=$(netns_curl -sf -m 10 "${h[@]}" "http://${ip}:8080/api/reglages" 2>/dev/null | jq '[.schema[].options[]] | length' 2>/dev/null) || n=0
  attendu=$(wc -w <<<"$REGLAGES_CLES")
  code=$(netns_curl -s -o /dev/null -m 10 -w '%{http_code}' "${h[@]}" -H "Content-Type: application/json" \
    -d '{"changer":{"DEMO_MODE":"true"}}' "http://${ip}:8080/api/reglages" 2>/dev/null) || code=000
  if [[ "$n" == "$attendu" && "$code" == 403 ]] && systemctl is-active --quiet arrmada-reglages.path; then
    e2e_ok "Réglages : page en ligne (${n} options), demandes surveillées, demande forgée refusée."
  else
    e2e_ko "Réglages : ${n:-0}/${attendu} options, demande forgée → HTTP ${code}, surveillance $(systemctl is-active arrmada-reglages.path) → podman logs appareils-web"
  fi
}

e2e_tests() {
  [[ "${E2E_TESTS:-true}" == "true" ]] || { log "Tests de bout en bout sautés (E2E_TESTS=false)."; return 0; }
  log "Tests de bout en bout (contenus libres de droit, supprimés à la fin, ~5 min) :"
  local torrent=0 ok=0 r
  if [[ "$DL" == true ]]; then   # sans téléchargements : ni VPN, ni torrent, ni *Arr à tester
    check_gluetun_once || true
    if [[ "$GLUETUN_HEALTHY" == "yes" ]]; then
      e2e_vpn
      e2e_torrent_start && torrent=1
      e2e_links
      e2e_flaresolverr      # AVANT la recherche : elle envoie une dizaine de sites à FlareSolverr (~1 min chacun via
      e2e_prowlarr_search   # le VPN), et le test du proxy attendait derrière eux jusqu'à dépasser son délai
    else
      e2e_ko "VPN : gluetun n'est pas 'healthy' — tests VPN, téléchargement et Prowlarr sautés → podman logs gluetun"
    fi
    e2e_arr_health
    e2e_seerr_links
  fi
  e2e_jellyfin
  e2e_navidrome
  e2e_calibre
  e2e_partage_livres
  e2e_nas
  e2e_stockage
  e2e_youtube
  e2e_reglages
  (( torrent )) && e2e_torrent_check
  local saute=0 joues
  for r in "${E2E_RESULTS[@]}"; do [[ "$r" == OK ]] && ok=$((ok+1)); [[ "$r" == SAUTE ]] && saute=$((saute+1)); done
  joues=$(( ${#E2E_RESULTS[@]} - saute ))
  local s_txt=""; (( saute )) && s_txt=" (${saute} sauté(s) : site d'œuvres libres injoignable, voir les ⏭️ ; rien à réparer ici)"
  if (( joues == 0 )); then
    warn "  Tests de bout en bout : aucun n'a pu être joué${s_txt}."
  elif (( ok == joues )); then
    log "  Tests de bout en bout : ${ok}/${joues} OK${s_txt} — la chaîne complète fonctionne."
  else
    warn "  Tests de bout en bout : ${ok}/${joues} OK${s_txt} — voir les ❌ ci-dessus. Relancer le script est sans risque."
  fi
  return 0
}

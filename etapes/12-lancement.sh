# shellcheck shell=bash
# ArrMada — 7. Lancement des applis.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 7. LANCEMENT DE LA STACK
###############################################################################
free_orphaned_port() {
  # Un arrêt forcé précédent ("kill -9", "podman rm -af") peut laisser un
  # process rootlessport orphelin sur un port dont la stack a besoin ("up -d"
  # échoue alors avec "address already in use"). On ne tue QUE :
  #   - un process nommé rootlessport,
  #   - sur lequel AUCUN conteneur de TARGET_USER ne publie légitimement ce port
  #     (podman interrogé EN TANT QUE TARGET_USER, sinon on ne voit rien).
  # Tout autre process qui occupe le port est seulement signalé, jamais tué.
  local port="$1" pid="" comm=""
  # 127.0.0.53/54 : écouteur local de systemd-resolved (Debian cloud, Ubuntu), sans conflit : Pi-hole publie le 53 sur l'IP du serveur.
  # TCP ET UDP (le 53 de Pi-hole est surtout en UDP) ; avec -u, la 1re colonne est le protocole : adresse locale = $5.
  pid=$(ss -Htulnp 2>/dev/null | awk -v p=":${port}\$" '
    $5 ~ p && $5 !~ /^127\.0\.0\.5[34](%[a-z0-9]+)?:/ {
      if (match($0, /pid=[0-9]+/)) print substr($0, RSTART+4, RLENGTH-4)
    }' | head -1) || pid=""
  [[ -z "$pid" ]] && return 0
  comm=$(ps -o comm= -p "$pid" 2>/dev/null | tr -d ' ') || comm=""
  if [[ "$comm" != "rootlessport" ]]; then
    warn "Port ${port} déjà utilisé par '${comm:-?}' (PID ${pid}) — pas touché, mais le service qui en a besoin ne pourra pas démarrer tant qu'il est occupé."
    return 0
  fi
  # Sortie capturée AVANT le grep : avec "podman ps | grep -q" sous pipefail, grep quitte dès la 1ère correspondance,
  # podman reçoit SIGPIPE, le pipeline "échoue" et un rootlessport parfaitement légitime était tué.
  local published
  published=$(user_podman ps --format '{{.Ports}}' 2>/dev/null) \
    || { warn "Port ${port} : impossible d'interroger podman pour ${TARGET_USER} — rootlessport (PID ${pid}) laissé en place par prudence."; return 0; }
  # Légitime : un conteneur en marche publie ce port, seul (« 0.0.0.0:8120->8120/tcp ») ou dans une plage de ports
  # consécutifs (« 0.0.0.0:8102-8117->8102-8117/tcp », ports de secours de Traefik : chercher « :8102-> » ne le voyait
  # pas, et le relais de Traefik, qui sert tous ses ports, était tué pendant une mise à jour)
  if awk -v p="$port" '{ while (match($0, /:[0-9]+(-[0-9]+)?->/)) { s = substr($0, RSTART + 1, RLENGTH - 3); $0 = substr($0, RSTART + RLENGTH)
         n = split(s, r, "-"); if (p + 0 >= r[1] + 0 && p + 0 <= r[n] + 0) f = 1 } } END { exit !f }' <<<"$published"; then
    return 0
  fi
  warn "Port ${port} occupé par un rootlessport orphelin (PID ${pid}) — libéré."
  kill -9 "$pid" 2>/dev/null || true
  sleep 1
  return 0
}
log "Vérification des ports (nettoyage des process orphelins d'un éventuel arrêt forcé précédent)..."
# Ports publiés sur l'hôte : lus dans le compose (une liste écrite à la main en oubliait), sinon les principaux
_ports=$(grep -oE '^\s*- "?((\$\{[A-Z_]+\}|[0-9.]+):)?[0-9]+:[0-9]+(/(tcp|udp))?' "${BASE_DIR}/docker-compose.yml" 2>/dev/null \
  | sed -E 's/^\s*- "?//; s#/(tcp|udp)$##; s/:[0-9]+$//; s/.*://' | sort -un)
for p in ${_ports:-53 80 443 8096 32400 9000 9100 9696 8787 8989 7878 8686}; do free_orphaned_port "$p"; done

step "Pré-téléchargement des images (pour que le 'up -d' qui suit soit quasi instantané et ne grignote pas la fenêtre de 5 min du bootstrap Portainer)..."
# Place libre où Podman range les images (dossier de TARGET_USER) : une première installation en télécharge ~15 Go.
# Disque presque plein = images coupées en plein milieu et erreurs obscures : on le dit clairement avant.
_libre_go=$(df -B1000000000 --output=avail "$(getent passwd "$TARGET_USER" | cut -d: -f6)" 2>/dev/null | tail -1 | tr -dc '0-9')
if [[ -n "$_libre_go" ]] && (( _libre_go < 20 )); then
  warn "Place libre pour les images des applis : ${_libre_go} Go seulement (il en faut ~15 pour une première installation) — faire de la place (podman image prune) si des téléchargements échouent."
fi
images_stack() {   # une image par ligne, variables remplacées
  if [[ -f "${SCRIPT_DIR}/machinerie/quadlet.py" ]]; then python3 -I "${SCRIPT_DIR}/machinerie/quadlet.py" --images "${BASE_DIR}/docker-compose.yml" "$ENV_FILE"
  else su - "$TARGET_USER" -c "cd ${BASE_DIR} && XDG_RUNTIME_DIR=/run/user/$(id -u "$TARGET_USER") podman-compose --env-file ${BASE_DIR}/.env.generated -f ${BASE_DIR}/docker-compose.yml config 2>/dev/null" | awk '$1=="image:"{print $2}' | sort -u
  fi
}
tirer_images() {   # 0 si toutes sont là
  local i rc=0
  while read -r i; do [[ -n "$i" ]] && { user_podman pull -q "$i" >/dev/null 2>&1 || { warn "Image ${i} : téléchargement impossible."; rc=1; }; }; done < <(images_stack)
  return "$rc"
}
if [[ "$MAJ_SURVEILLEES" == true ]]; then
  # Mises à jour surveillées : ici, seulement les images ABSENTES (nouvelle appli, première installation). Une nouvelle
  # version d'une appli déjà là passe par stack-maj.sh (vérifiée, sauvegarde, retour en arrière), jamais par un
  # « Appliquer » de la page Réglages.
  _manquantes=()
  while read -r _img; do
    [[ -n "$_img" ]] && ! user_podman image exists "$_img" 2>/dev/null && _manquantes+=("$_img")
  done < <(images_stack)
  for _img in "${_manquantes[@]}"; do
    user_podman pull -q "$_img" >/dev/null 2>&1 || { sleep 15; user_podman pull -q "$_img" >/dev/null 2>&1; } \
      || warn "Image ${_img} non téléchargée (registre indisponible ?) — 'up -d' réessaiera."
  done
  (( ${#_manquantes[@]} )) && log "Images ajoutées : ${#_manquantes[@]} (les autres gardent leur version ; nouvelles versions : dimanche, vérifiées)."
  [[ -x "${BASE_DIR}/scripts/stack-maj.sh" ]] && { su - "$TARGET_USER" -c "XDG_RUNTIME_DIR=/run/user/$(id -u "$TARGET_USER") ${BASE_DIR}/scripts/stack-maj.sh refiger" >/dev/null 2>&1 || warn "Images : versions en service non notées (stack-maj.sh refiger) ; refait au prochain passage."; }
else
  tirer_images || {
    warn "Pré-téléchargement partiellement échoué (souvent un registre distant temporairement indisponible) — nouvelle tentative dans 15s..."
    sleep 15
    tirer_images || warn "Toujours en échec après 2 tentatives — le démarrage réessaiera au besoin, juste plus lent."
  }
fi

step "Démarrage de la stack (images déjà en cache, devrait être rapide)..."
# Passage en version légère sur une machine déjà installée : « down » ne connaît que les services du NOUVEAU compose,
# les conteneurs retirés tourneraient donc encore (et garderaient leur RAM). On les supprime ; leurs données restent
# dans ${BASE_DIR} (authentik/, invidious/, uptimekuma/) et sont retrouvées en revenant à la version complète.
if [[ "$LIGHT" == true ]]; then
  for _c in $LIGHT_SANS; do
    if user_podman container exists "$_c" 2>/dev/null; then
      user_podman rm -f "$_c" >/dev/null 2>&1 && log "Version légère : conteneur ${_c} retiré (données gardées dans ${BASE_DIR})." || true
    fi
  done
fi
# Sans téléchargements : même chose pour le VPN et la chaîne torrent (données gardées : radarr/, sonarr/, qbittorrent/…).
if [[ "$DL" != true ]]; then
  for _c in $DL_SANS; do
    if user_podman container exists "$_c" 2>/dev/null; then
      user_podman rm -f "$_c" >/dev/null 2>&1 && log "Sans téléchargements : conteneur ${_c} retiré (données gardées dans ${BASE_DIR})." || true
    fi
  done
fi
# Honeygain ne fait plus partie d'ArrMada : conteneur, image, réseau et réglages d'une ancienne installation retirés.
if user_podman container exists honeygain 2>/dev/null; then
  user_podman rm -f honeygain >/dev/null 2>&1 && log "Honeygain (retiré d'ArrMada) : conteneur supprimé." || true
fi
user_podman rmi docker.io/honeygain/honeygain:latest >/dev/null 2>&1 || true
for _r in $(user_podman network ls --format '{{.Name}}' 2>/dev/null | grep -E '_honeygain_net$' || true); do
  user_podman network rm "$_r" >/dev/null 2>&1 || true
done
[[ -f "$REGLAGES_CONF" ]] && sed -i '/^HONEYGAIN_/d' "$REGLAGES_CONF"
rmdir "${BASE_DIR}/honeygain" 2>/dev/null || true
if [[ "$AUDIOMUSE_ACTIF" != true ]]; then
  for _c in audiomuse audiomuse-worker audiomuse-db; do
    user_podman container exists "$_c" 2>/dev/null && user_podman rm -f "$_c" >/dev/null 2>&1 \
      && log "Analyse sonore retirée : conteneur ${_c} supprimé (données gardées dans ${BASE_DIR}/audiomuse)." || true
  done
fi
for _c in $RATIO_SANS; do
  user_podman container exists "$_c" 2>/dev/null && user_podman rm -f "$_c" >/dev/null 2>&1 \
    && log "Partage et ratio : ${_c} retiré (réglage désactivé ou aucun tracker privé ; données gardées dans ${BASE_DIR}/${_c})." || true
done
if [[ "$WHISPER_ACTIF" != true ]] && user_podman container exists whisper 2>/dev/null; then
  user_podman rm -f whisper >/dev/null 2>&1 && log "Whisper retiré (modèle gardé dans ${BASE_DIR}/whisper)." || true
fi
if [[ "$BAZARR_ACTIF" != true ]] && user_podman container exists bazarr 2>/dev/null; then
  user_podman rm -f bazarr >/dev/null 2>&1 && log "Mode sourds et malentendants désactivé : Bazarr retiré (sous-titres déjà téléchargés gardés)." || true
fi
# Redémarrer toute la stack (down + up) coupe films, musique et accueil ~5 min. On ne le fait que si c'est utile :
# un « Appliquer » de la page Réglages qui ne change que des tâches de fond, ou une simple relance, laisse les applis
# tourner. Empreinte = ce que les conteneurs lisent à leur démarrage (compose, variables, fichiers montés écrits par
# ce script, service systemd). Redémarrage si elle diffère du dernier démarrage réussi, si un conteneur ne tourne pas,
# ou s'il tourne sur une ancienne image (nouvelle version téléchargée). ARRMADA_REDEMARRER=oui force le redémarrage.
EMPREINTE_STACK_F="${BASE_DIR}/.empreinte-stack"
empreinte_stack() {   # une ligne « sha256  fichier » par fichier lu par les conteneurs au démarrage
  local f
  for f in "${BASE_DIR}/docker-compose.yml" "${BASE_DIR}/.env.generated" "${USER_SYSTEMD_DIR}/podman-compose-stack.service" "${USER_SYSTEMD_DIR}/arrmada-stack.target" \
           "${BASE_DIR}/pihole/etc-dnsmasq/10-sso-wildcard.conf" "${BASE_DIR}/jellyfin/lien-accueil.sh" "${BASE_DIR}/authentik/bootstrap.yaml"; do
    [[ -f "$f" ]] && sha256sum "$f"
  done
  find "${BASE_DIR}/appareils/app" "${BASE_DIR}/pont/app" "${BASE_DIR}/traefik/plugins-local" "$QUADLET_DIR" -type f ! -path '*/__pycache__/*' ! -name '*.pyc' -print0 2>/dev/null \
    | sort -z | xargs -0r sha256sum   # sans les caches Python, recréés à chaque démarrage (faux « modifié »)
  return 0
}
stack_a_jour() {   # $1 = empreinte actuelle ; 0 = rien à redémarrer
  [[ "${ARRMADA_REDEMARRER:-}" != oui ]] || { STACK_POURQUOI="demandé (ARRMADA_REDEMARRER=oui)"; return 1; }
  [[ -f "$EMPREINTE_STACK_F" ]] || { STACK_POURQUOI="premier démarrage suivi"; return 1; }
  if [[ "$(cat "$EMPREINTE_STACK_F")" != "$1" ]]; then
    STACK_POURQUOI="modifié : $(diff <(cat "$EMPREINTE_STACK_F") <(printf '%s\n' "$1") | sed -n 's|^[<>] [0-9a-f]*  ||p' | sed "s|^${BASE_DIR}/||; s|^${USER_SYSTEMD_DIR}/||; s|^${QUADLET_DIR}/\(.*\)\.container$|\1|; s|^${QUADLET_DIR}/||" | sort -u | tr '\n' ' ')"
    return 1
  fi
  STACK_POURQUOI="service ou conteneur arrêté, ou nouvelle version d'image"
  [[ "$(user_systemctl is-active "$STACK_UNIT" 2>/dev/null)" == active ]] || return 1
  local etat n l st img id
  local -a noms imgs ids
  etat=$(user_podman ps -a --format '{{.Names}}|{{.State}}|{{.Image}}|{{.ImageID}}' 2>/dev/null) || return 1
  mapfile -t noms < <(grep -oP '^\s+container_name:\s*\K[A-Za-z0-9_.-]+' "${BASE_DIR}/docker-compose.yml" | sort -u)
  (( ${#noms[@]} )) || return 1
  for n in "${noms[@]}"; do
    l=$(grep -m1 "^${n}|" <<<"$etat") || return 1
    IFS='|' read -r _ st img id <<<"$l"
    [[ "$st" == running ]] || return 1
    imgs+=("$img"); ids+=("$id")
  done
  # Image actuelle de chaque tag (un seul appel) : différente de celle du conteneur = nouvelle version à appliquer
  local -a actuelles
  mapfile -t actuelles < <(user_podman image inspect --format '{{.Id}}' "${imgs[@]}" 2>/dev/null) || return 1
  (( ${#actuelles[@]} == ${#imgs[@]} )) || return 1
  for n in "${!imgs[@]}"; do [[ "${actuelles[$n]}" == "${ids[$n]}"* ]] || return 1; done
  return 0
}
# Passage de podman-compose à Quadlet (ou retour, ORCHESTRATION=compose) : l'ancien lanceur arrête ses
# conteneurs et disparaît, le nouveau prend le relais au redémarrage juste après. Les données ne bougent pas.
if [[ "$ORCH" == quadlet && -f "${USER_SYSTEMD_DIR}/podman-compose-stack.service" ]]; then
  log "Applis : passage à Quadlet, un service systemd par appli (arrêt puis redémarrage de toutes les applis)."
  user_systemctl stop podman-compose-stack.service >/dev/null 2>&1 || true
  user_systemctl disable podman-compose-stack.service >/dev/null 2>&1 || true
  rm -f "${USER_SYSTEMD_DIR}/podman-compose-stack.service"
  user_podman pod rm -f pod_containers >/dev/null 2>&1 || true   # le pod (vide) que podman-compose créait
  user_systemctl daemon-reload || true
  ARRMADA_REDEMARRER=oui
elif [[ "$ORCH" == compose && -f "${USER_SYSTEMD_DIR}/arrmada-stack.target" ]]; then
  log "Applis : retour à podman-compose (arrêt puis redémarrage de toutes les applis)."
  user_systemctl stop arrmada-stack.target >/dev/null 2>&1 || true
  user_systemctl disable arrmada-stack.target >/dev/null 2>&1 || true
  rm -f "${USER_SYSTEMD_DIR}/arrmada-stack.target" "${USER_SYSTEMD_DIR}/arrmada-reprise.service" "${USER_SYSTEMD_DIR}/arrmada-relance@.service"
  [[ -d "$QUADLET_DIR" ]] && find "$QUADLET_DIR" -maxdepth 1 -type f \( -name '*.container' -o -name '*.network' \) -delete
  rmdir "$QUADLET_DIR" 2>/dev/null || true
  user_systemctl daemon-reload || true
  ARRMADA_REDEMARRER=oui
fi
[[ "$ORCH" == quadlet ]] && { user_systemctl enable arrmada-stack.target >/dev/null 2>&1 || warn "arrmada-stack.target : activation au démarrage impossible."; }
# Sous Quadlet, appli par appli : seules celles dont l'unité ou un fichier surveillé qu'elles montent a changé, qui
# sont arrêtées ou dont l'image a une nouvelle version sont relancées (avec les passagers du VPN si Gluetun l'est).
# Les autres restent disponibles. Tout est relancé au premier passage, si le réseau ou la cible changent, ou sur demande.
EMPREINTE_APPLIS_F="${BASE_DIR}/.empreinte-applis"
SURVEILLES=("${BASE_DIR}/appareils/app" "${BASE_DIR}/pont/app" "${BASE_DIR}/traefik/plugins-local" "${BASE_DIR}/pihole/etc-dnsmasq/10-sso-wildcard.conf"
            "${BASE_DIR}/jellyfin/lien-accueil.sh" "${BASE_DIR}/authentik/bootstrap.yaml")   # fichiers écrits par ce script, lus au démarrage
empreinte_applis() {   # « nom empreinte hôte » par appli, puis « @pile » (cible, services d'appui, réseau)
  python3 -I "${SCRIPT_DIR}/machinerie/quadlet.py" --empreintes "$QUADLET_DIR" "${SURVEILLES[@]}" || return 1
  printf '@pile %s -\n' "$(cat "${USER_SYSTEMD_DIR}/arrmada-stack.target" "${USER_SYSTEMD_DIR}/arrmada-reprise.service" \
    "${USER_SYSTEMD_DIR}/arrmada-relance@.service" "$QUADLET_DIR"/*.network 2>/dev/null | sha256sum | cut -d' ' -f1)"
}
applis_a_relancer() {   # $1 = empreintes actuelles ; remplit RELANCER ; 1 = tout redémarrer (raison dans STACK_POURQUOI)
  RELANCER=()
  [[ "${ARRMADA_REDEMARRER:-}" != oui ]] || { STACK_POURQUOI="demandé (ARRMADA_REDEMARRER=oui)"; return 1; }
  if [[ ! -s "$EMPREINTE_APPLIS_F" ]]; then   # première fois : l'empreinte globale d'avant encore juste = rien à relancer
    stack_a_jour "$(empreinte_stack)" && { STACK_POURQUOI=""; return 0; }
    STACK_POURQUOI="premier démarrage suivi appli par appli (${STACK_POURQUOI% })"; return 1
  fi
  [[ "$(user_systemctl is-active arrmada-stack.target 2>/dev/null)" == active ]] || { STACK_POURQUOI="applis arrêtées"; return 1; }
  local n h r l st img id cur etat
  local -A empr_avant=() hote=() pourquoi=()
  while read -r n h r; do [[ -n "$n" ]] && empr_avant[$n]=$h; done < "$EMPREINTE_APPLIS_F"
  [[ "${empr_avant[@pile]:-}" == "$(awk '$1 == "@pile" {print $2}' <<<"$1")" ]] || { STACK_POURQUOI="réseau ou cible systemd modifiés"; return 1; }
  while read -r n h r; do
    [[ -n "$n" && "$n" != @pile ]] || continue
    hote[$n]=$r
    [[ "${empr_avant[$n]:-}" == "$h" ]] || pourquoi[$n]="modifiée"
  done <<<"$1"
  etat=$(user_podman ps -a --format '{{.Names}}|{{.State}}|{{.Image}}|{{.ImageID}}' 2>/dev/null) || { STACK_POURQUOI="état des conteneurs illisible"; return 1; }
  for n in "${!hote[@]}"; do
    [[ -z "${pourquoi[$n]:-}" ]] || continue
    l=$(grep -m1 "^${n}|" <<<"$etat") || { pourquoi[$n]="arrêtée"; continue; }
    IFS='|' read -r _ st img id <<<"$l"
    [[ "$st" == running ]] || { pourquoi[$n]="arrêtée"; continue; }
    cur=$(user_podman image inspect --format '{{.Id}}' "$img" 2>/dev/null) || cur=""
    [[ -n "$cur" && "$cur" == "$id"* ]] || pourquoi[$n]="nouvelle version"
  done
  for n in "${!hote[@]}"; do   # un passager suit son hôte (il perd le réseau quand l'hôte repart)
    r=${hote[$n]}
    [[ "$r" != - && -n "${pourquoi[$r]:-}" && -z "${pourquoi[$n]:-}" ]] && pourquoi[$n]="suit $r"
  done
  STACK_POURQUOI=""
  for n in $(printf '%s\n' "${!pourquoi[@]}" | sort); do RELANCER+=("$n"); STACK_POURQUOI+="${n} (${pourquoi[$n]}), "; done
  STACK_POURQUOI=${STACK_POURQUOI%, }
  return 0
}
applis_attendre() {   # attend la fin des démarrages, puis signale les applis en échec
  local t=0 ko
  while [[ -n "$(user_systemctl list-jobs --no-legend 2>/dev/null)" ]] && (( t < 180 )); do sleep 5; t=$((t+1)); done
  ko=$(user_systemctl list-units --failed --no-legend --plain 2>/dev/null | awk '$1 ~ /\.service$/{print $1}' | grep -xFf <(find "$QUADLET_DIR" -name '*.container' -printf '%f\n' | sed 's/\.container$/.service/') | tr '\n' ' ' || true)
  [[ -z "$ko" ]] || warn "Applis qui ne démarrent pas : ${ko}— voir : su - ${TARGET_USER} -c 'journalctl --user -u <appli> -n 50'"
}
STACK_POURQUOI=""
if [[ "$ORCH" == quadlet ]]; then
  _empreintes=$(empreinte_applis) || _empreintes=""
  [[ -n "$_empreintes" ]] || STACK_POURQUOI="empreintes illisibles"
  if [[ -n "$_empreintes" ]] && applis_a_relancer "$_empreintes"; then
    if (( ${#RELANCER[@]} == 0 )); then
      log "Applis inchangées (mêmes réglages, mêmes versions, tout tourne) : rien à relancer, tout reste disponible. (Tout relancer : ARRMADA_REDEMARRER=oui)"
    else
      log "Relance de ${#RELANCER[@]} appli(s) seulement, les autres restent disponibles : ${STACK_POURQUOI}."
      user_systemctl restart "${RELANCER[@]/%/.service}" || warn "Relance incomplète : ${RELANCER[*]}. Diagnostic : su - ${TARGET_USER} -c 'systemctl --user --failed'"
      applis_attendre
    fi
  else
    log "Redémarrage complet de la stack (${STACK_POURQUOI})."
    user_systemctl restart arrmada-stack.target || die "Impossible de démarrer arrmada-stack.target. Diagnostic : su - ${TARGET_USER} -c 'systemctl --user --failed'"
    applis_attendre   # la cible est prête tout de suite ; les applis démarrent en parallèle (images à télécharger la première fois)
  fi
  [[ -z "$_empreintes" ]] || printf '%s\n' "$_empreintes" > "$EMPREINTE_APPLIS_F"
else
  _empreinte=$(empreinte_stack)
  if stack_a_jour "$_empreinte"; then
    log "Stack inchangée (mêmes réglages, mêmes versions, tout tourne) : pas de redémarrage, les applis restent disponibles. (Forcer : ARRMADA_REDEMARRER=oui)"
  else
    log "Redémarrage complet de la stack (${STACK_POURQUOI% })."
    user_systemctl restart podman-compose-stack.service || die "Impossible de démarrer podman-compose-stack.service. Diagnostic : journalctl _SYSTEMD_USER_UNIT=podman-compose-stack.service -n 50"
    printf '%s\n' "$_empreinte" > "$EMPREINTE_STACK_F"
  fi
fi

# Contrôle DNS interne (aardvark-dns) : si les conteneurs ne se résolvent pas entre eux
# (Authentik : "failed to resolve host 'postgresql'"), on recharge les réseaux et on relance Authentik.
# Sonde : authentik-server -> postgresql (version complète, c'est Authentik qui en souffre le plus), seerr -> jellyfin
# (version légère, sans Authentik).
if [[ "$LIGHT" == true && "$DL" != true ]]; then _dns_de=jellyfin _dns_vers=navidrome _dns_relance="jellyfin"   # ni Authentik ni Seerr
elif [[ "$LIGHT" == true ]]; then _dns_de=seerr _dns_vers=jellyfin _dns_relance="seerr"
else _dns_de=authentik-server _dns_vers=postgresql _dns_relance="authentik-server authentik-worker"; fi
dns_ok() { user_podman exec "$_dns_de" getent hosts "$_dns_vers" >/dev/null 2>&1; }
_t=0; until dns_ok || (( _t >= 8 )); do sleep 5; _t=$((_t+1)); done
if ! dns_ok; then
  warn "DNS interne des conteneurs HS (${_dns_vers} introuvable depuis ${_dns_de}) — rechargement du réseau et relance de ${_dns_relance}..."
  pkill -u "$TARGET_USER" aardvark-dns 2>/dev/null || true   # processus DNS figé : Podman le relance au reload
  sleep 1
  user_podman network reload --all >/dev/null 2>&1 || true
  sleep 3
  # shellcheck disable=SC2086   # liste de noms
  arrmada_appli restart $_dns_relance >/dev/null 2>&1 || true
  sleep 10
  dns_ok || warn "DNS interne toujours HS. Vérifier : dpkg -l | grep -E 'netavark|aardvark' ; pgrep -a aardvark-dns ; si absent : apt install aardvark-dns puis relancer le script."
fi

API_ERR=""
api_call() {
  # $1=méthode $2=url $3=clé API $4=corps JSON. Renvoie 0 si HTTP 2xx ; sinon remplit API_ERR (code + début de réponse)
  # pour que le warning dise POURQUOI ça échoue (au lieu d'un "échec" muet).
  local out code
  out=$(curl -s -m 30 -o - -w '\n%{http_code}' -X "$1" -H "X-Api-Key: $3" -H "Content-Type: application/json" -d "$4" "$2" 2>&1) || true
  code=${out##*$'\n'}
  if [[ "$code" =~ ^2 ]]; then API_ERR=""; return 0; fi
  API_ERR="HTTP ${code}: $(printf '%s' "${out%$'\n'*}" | tr -d '\n' | cut -c1-160)"
  return 1
}

declare -A PORT_STATE=()   # port -> "up" | "down" : chaque port n'est attendu qu'UNE fois (sinon N fonctions x 90s en pure perte)
wait_for_port() {
  # $1 = port, $2 = nom, $3 = timeout en secondes (def 90)
  local port="$1" name="$2" timeout="${3:-90}" waited=0
  [[ "${PORT_STATE[$port]:-}" == "down" ]] && return 1   # déjà expiré une fois : on ne ré-attend pas
  [[ "${PORT_STATE[$port]:-}" == "up" ]] && return 0
  while ! curl -sf -o /dev/null "http://127.0.0.1:${port}"; do
    sleep 3; waited=$((waited+3))
    if (( waited >= timeout )); then
      PORT_STATE[$port]="down"
      local _cn; _cn=$(user_podman ps -a --format '{{.Names}} {{.Ports}}' 2>/dev/null | awk -v p=":${port}->" 'index($0,p){print $1; exit}') || _cn=""
      [[ -n "$_cn" ]] && { warn "Dernières lignes de log de ${_cn} :"; user_podman logs --tail 15 "$_cn" 2>&1 | sed 's/^/    /' || true; }
      warn "${name} ne répond toujours pas après ${timeout}s sur le port ${port} — provisioning de ce service sauté (les étapes suivantes qui en dépendent seront sautées sans nouvelle attente)."
      return 1
    fi
  done
  PORT_STATE[$port]="up"
  return 0
}

GLUETUN_HEALTHY=""
check_gluetun_once() {
  # Qbittorrent/Prowlarr/Bindery partagent le réseau de Gluetun : si le VPN
  # ne se connecte pas (identifiants invalides, pays non supporté...), les
  # attendre individuellement revient à perdre 90s par appel, PLUSIEURS
  # fois (chaque fonction de provisioning qui en dépend). On vérifie une
  # seule fois ici, en amont, et on réutilise le résultat partout ensuite.
  [[ -n "$GLUETUN_HEALTHY" ]] && return 0
  local tries=0 max=20 status  # 20 x 6s = 2 min max
  while (( tries < max )); do
    status=$(user_podman inspect --format '{{.State.Health.Status}}' gluetun 2>/dev/null) || status=""
    if [[ "$status" == "healthy" ]]; then
      GLUETUN_HEALTHY="yes"
      return 0
    fi
    tries=$((tries+1))
    sleep 6
  done
  GLUETUN_HEALTHY="no"
  # Cause dite clairement plutôt que "va lire les logs" (sortie capturée avant grep : voir free_orphaned_port).
  local glog
  glog=$(user_podman logs --tail 300 gluetun 2>&1) || glog=""
  if grep -q 'AUTH_FAILED' <<<"$glog"; then
    warn "Gluetun : le serveur ${VPN_PROVIDER} REFUSE les identifiants (AUTH_FAILED). Ils sont transmis tels quels au conteneur : corriger l'identifiant et le mot de passe VPN (page Réglages, rubrique VPN, ou VPN_USER / VPN_PASSWORD dans la section CONFIG) (certains fournisseurs ont des identifiants OpenVPN distincts de ceux du site ; abonnement expiré ou trop d'appareils connectés donnent la même erreur), puis relancer."
  elif grep -q 'TLS key negotiation failed' <<<"$glog"; then
    warn "Gluetun : le serveur ${VPN_PROVIDER} tiré au sort ne répond pas (TLS handshake failed) — serveur hors-service ou port UDP sortant filtré. Essayer d'autres pays (VPN_COUNTRIES) ou relancer : su - ${TARGET_USER} -c 'XDG_RUNTIME_DIR=/run/user/${TARGET_UID} podman restart gluetun'"
  fi
  warn "Gluetun (VPN) toujours pas 'healthy' après 2 min — identifiants VPN à vérifier (podman logs gluetun). qBittorrent/Prowlarr/Bindery sautés pour ce provisioning ; relance le script une fois le VPN réglé, c'est idempotent."
  return 1
}

portainer_env() {
  # Sans environnement, Portainer ouvre son assistant « Quick setup » à la 1re visite : on déclare d'office la stack
  # locale (socket Podman monté sur /var/run/docker.sock), comme le ferait l'option « Docker Standalone > Socket ».
  local jwt n old uid
  pt_login() { curl -s -m 15 -X POST -H "Content-Type: application/json" -d "$(jq -n --arg pw "$1" '{Username:"admin",Password:$pw}')" \
        http://127.0.0.1:9000/api/auth | jq -r '.jwt // empty' 2>/dev/null; }
  jwt=$(pt_login "$AUTHENTIK_BOOTSTRAP_PASSWORD") || jwt=""
  if [[ -z "$jwt" ]] && (( ${#ADMIN_PW_OLDS[@]} )); then   # changement de mot de passe : connexion avec l'ancien
    for old in "${ADMIN_PW_OLDS[@]}"; do
      jwt=$(pt_login "$old") || jwt=""
      [[ -n "$jwt" ]] || continue
      uid=$(curl -s -m 15 -H "Authorization: Bearer ${jwt}" http://127.0.0.1:9000/api/users | jq -r '.[] | select(.Username=="admin") | .Id' 2>/dev/null) || uid=""
      if [[ -n "$uid" ]] && curl -sf -m 15 -X PUT -H "Authorization: Bearer ${jwt}" -H "Content-Type: application/json" \
          -d "$(jq -n --arg o "$old" --arg n "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{password:$o,newPassword:$n}')" \
          "http://127.0.0.1:9000/api/users/${uid}/passwd" >/dev/null 2>&1; then
        log "Portainer : nouveau mot de passe d'administration appliqué."
      else
        pw_rotate_fail "Portainer"
      fi
      break
    done
  fi
  [[ -n "$jwt" ]] || { warn "Portainer : connexion admin impossible (mot de passe changé ?) — environnement local à ajouter à la main."; return 0; }
  n=$(curl -s -m 15 -H "Authorization: Bearer ${jwt}" http://127.0.0.1:9000/api/endpoints | jq 'length' 2>/dev/null) || n=""
  if [[ "$n" =~ ^[1-9] ]]; then
    log "Portainer : environnement déjà configuré."
  elif curl -sf -m 30 -H "Authorization: Bearer ${jwt}" -F Name=local -F EndpointCreationType=1 \
        http://127.0.0.1:9000/api/endpoints >/dev/null; then
    log "Portainer : environnement « local » créé (les conteneurs de la stack sont visibles directement)."
  else
    warn "Portainer : création de l'environnement local en échec — à faire dans l'assistant (Docker Standalone > Socket)."
  fi
  return 0
}

portainer_bootstrap() {
  # Portainer n'a pas de mode "sans auth" ni de délégation à un proxy — son
  # propre compte admin doit être créé une fois. On le fait ici avec le MÊME
  # mot de passe qu'Authentik, pour que ce soit au moins des identifiants
  # identiques si jamais tu passes dessus. Fenêtre de 5 minutes après le 1er
  # démarrage seulement, d'où l'appel tôt dans le provisioning.
  wait_for_port 9000 "Portainer" 120 || return 0
  local try code token hdr
  for try in 1 2; do
    code=$(curl -s -o /dev/null -m 15 -w '%{http_code}' http://127.0.0.1:9000/api/users/admin/check) || code="000"
    if [[ "$code" == "204" ]]; then
      log "Portainer : compte admin déjà en place."
      portainer_env; return 0
    fi
    # Portainer récent : la création du 1er admin exige un jeton à usage unique écrit dans ses logs à chaque démarrage
    # ("setup_token=..."), à renvoyer dans l'en-tête X-Setup-Token. Absent des versions plus anciennes -> pas d'en-tête.
    token=$(user_podman logs portainer 2>&1 | sed -n 's/.*setup_token=\([A-Za-z0-9._-]\{1,\}\).*/\1/p' | tail -1) || token=""
    hdr=(); [[ -n "$token" ]] && hdr=(-H "X-Setup-Token: ${token}")
    if curl -sf -X POST -H "Content-Type: application/json" "${hdr[@]}" \
        -d "$(jq -n --arg pw "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{Username:"admin",Password:$pw}')" \
        "http://127.0.0.1:9000/api/users/admin/init" >/dev/null 2>&1; then
      log "Portainer : compte admin créé (identifiants = ceux d'Authentik)."
      portainer_env; return 0
    fi
    if (( try == 1 )); then
      # Fenêtre de 5 min dépassée : Portainer se verrouille. Un redémarrage du conteneur rouvre la fenêtre.
      log "Portainer : fenêtre d'initialisation dépassée, redémarrage du conteneur et nouvel essai..."
      arrmada_appli restart portainer >/dev/null 2>&1 || true
      PORT_STATE[9000]=""
      wait_for_port 9000 "Portainer" 60 || return 0
    fi
  done
  warn "Portainer : compte admin non créé automatiquement — à créer à la 1ère visite (${SCHEMA}://portainer.${SSO_DOMAIN})."
  return 0
}

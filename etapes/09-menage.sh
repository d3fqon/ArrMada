# shellcheck shell=bash
# ArrMada — 6b. Ménage automatique par espace disque.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 6b. MÉNAGE AUTOMATIQUE PAR ESPACE DISQUE (films les moins regardés)
###############################################################################
# Ménage maison : Radarr seul ne sait pas ce qui a été regardé. Jellyfin fournit le
# nombre de lectures par film (tous profils cumulés) ; on trie du moins vu au plus vu et
# on supprime via l'API Radarr. La clé API Jellyfin est créée automatiquement par le
# provisioning (JELLYFIN_API_KEY dans .env.generated).
step "Génération du script de ménage par espace disque..."
# Quotas du disque (QUOTAS_ACTIFS) : scripts/quotas.py, lancé par le ménage ci-dessous (voir CONFIG).
cat "${SCRIPT_DIR}/outils/scripts/quotas.py" > "${BASE_DIR}/scripts/quotas.py"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|__MEDIA__|${MEDIA_ROOT}|; s|__SORTIE__|${BASE_DIR}/reglages/quotas.json|; s|__ETAT__|${BASE_DIR}/scripts/.quotas-etat.json|; s|__NAS_SEUL__|${STOCKAGE_NAS_SEUL}|; s|__NAS_PLACE__|${STOCKAGE_NAS_PLACE:-0}|; s|__NAVIDROME_DB__|${BASE_DIR}/navidrome/navidrome.db|; s|__SUIVIS__|${BASE_DIR}/scripts/artistes-suivis.txt|; s|__ALERTE__|${BASE_DIR}/scripts/alerte.sh|; s|__PROFIL__|${ARR_PROFILE_NAME}|; s|__ECO__|${ARR_PROFILE_ECONOME}|g" "${BASE_DIR}/scripts/quotas.py"
tr '|' '\n' <<<"$LIDARR_ARTISTS" | sed 's/^ *//; s/ *$//; /^$/d' > "${BASE_DIR}/scripts/artistes-suivis.txt"   # jamais touchés par le ménage
chmod 755 "${BASE_DIR}/scripts/quotas.py"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/quotas.py" "${BASE_DIR}/scripts/artistes-suivis.txt"
[[ "$QUOTAS_ACTIFS" == true ]] || rm -f "${BASE_DIR}/reglages/quotas.json"

cat > "${BASE_DIR}/scripts/cleanup-by-space.sh" <<CLEANUPSCRIPT
#!/usr/bin/env bash
set -euo pipefail
# Lecture du .env SANS "source" : les valeurs n'y sont pas quotées (format attendu par podman-compose) et un mot de
# passe contenant & ; \$ ou un espace serait exécuté comme une commande par bash (arrêt immédiat du ménage).
[[ -r "${ENV_FILE}" ]] || { echo "[cleanup-by-space] ${ENV_FILE} illisible — relance ${SCRIPT_NAME}." >&2; exit 1; }
while IFS='=' read -r _k _v; do
  [[ "\$_k" =~ ^[A-Za-z_][A-Za-z0-9_]*\$ ]] || continue
  printf -v "\$_k" '%s' "\$_v"
done < "${ENV_FILE}"

MEDIA_ROOT="${MEDIA_ROOT}"
RADARR_URL="http://127.0.0.1:7878/api/v3"
JELLYFIN_URL="http://127.0.0.1:8096"
log()  { echo "[cleanup-by-space] \$(date '+%F %T') \$*"; }
LISTES_PAUSE="${BASE_DIR}/reglages/listes-en-pause"   # ids des listes Radarr mises en pause par le ménage (lui seul les relance)
listes_films() {   # \$1 = pause | reprise : ajout automatique des listes « Blockbusters » coupé quand la place manque
  local l id ids="" rates=""
  if [[ "\$1" == reprise ]]; then
    [[ -s "\$LISTES_PAUSE" ]] || return 0
    ids=\$(cat "\$LISTES_PAUSE")
  else
    ids=\$(curl -sf -m 15 -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/importlist" \\
      | jq -r '.[] | select((.name | startswith("Blockbusters")) and .enableAuto) | .id') || return 0
    [[ -n "\$ids" ]] || return 0
  fi
  [[ "\${CLEANUP_DRY_RUN}" == "true" || "\$MANUEL" == apercu ]] && { log "[essai] Listes de films : \$1 (ids \$(echo \$ids))."; return 0; }
  for id in \$ids; do
    l=\$(curl -sf -m 15 -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/importlist/\${id}") || { rates+="\${id}"\$'\\n'; continue; }
    jq -c --argjson a "\$( [[ "\$1" == reprise ]] && echo true || echo false )" '.enableAuto = \$a' <<<"\$l" \\
      | curl -sf -m 15 -X PUT -H "X-Api-Key: \${RADARR_API_KEY}" -H "Content-Type: application/json" -d @- \\
        "\${RADARR_URL}/importlist/\${id}?forceSave=true" >/dev/null || { log "Liste \${id} : \$1 refusée par Radarr, nouvel essai au prochain passage."; rates+="\${id}"\$'\\n'; continue; }
    if [[ "\$1" == pause ]]; then echo "\$id" >> "\$LISTES_PAUSE"; log "Liste « \$(jq -r .name <<<"\$l") » en pause : plus de place pour de nouveaux films."
    else log "Liste « \$(jq -r .name <<<"\$l") » relancée : la place est revenue."; fi
  done
  # reprise : seules les listes vraiment relancées sortent de la liste (une liste effacée de Radarr en sort aussi)
  if [[ "\$1" == reprise ]]; then
    if [[ -n "\$rates" ]] && ids=\$(curl -sf -m 15 -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/importlist" | jq -r '.[].id'); then
      rates=\$(grep -xF -- "\$ids" <<<"\$rates" || true)
    fi
    if [[ -n "\${rates//[[:space:]]/}" ]]; then sed '/^\$/d' <<<"\$rates" > "\$LISTES_PAUSE"; else rm -f "\$LISTES_PAUSE"; fi
  fi
  return 0
}

# Tourne sans supervision (timer systemd) : un échec inattendu doit être
# explicite dans les logs (en root : journalctl _SYSTEMD_USER_UNIT=cleanup-by-space.service),
# pas un arrêt silencieux.
on_error() {
  local exit_code=\$? line_no="\$1" cmd="\$2"
  log "[ERREUR FATALE] Arrêt à la ligne \${line_no} (code \${exit_code}) — commande : \${cmd}"
}
trap 'on_error \${LINENO} "\${BASH_COMMAND}"' ERR
send_alert() {   # téléphones (ALERTES_NTFY) ; rien si pas configuré
  "${BASE_DIR}/scripts/alerte.sh" "disque presque plein" "\$1" 5 || true
}

# Boutons de la carte Santé du navire (arrmada-entretien) : APERCU=1 (rien n'est supprimé, liste et place gagnée pour la
# page) ou FORCER=1 (ménage pour de vrai, même en mode essai ou ménage désactivé). Résultat : reglages/menage.json.
MANUEL=""
[[ -n "\${APERCU:-}" ]] && { CLEANUP_DRY_RUN=true; MANUEL=apercu; }
[[ -n "\${FORCER:-}" ]] && { CLEANUP_DRY_RUN=false; MANUEL=reel; }
QUOTAS_PY="${BASE_DIR}/scripts/quotas.py"   # partage de la place (QUOTAS_ACTIFS) : qualité légère, ménage par sorte
# Copies orphelines et fichiers illisibles (orphelins.py), à chaque passage, même ménage désactivé : n'y passe que ce qui
# prend la place hors de la bibliothèque, et les fichiers illisibles (retirés seulement si leur appli en cherche un autre).
# Mode essai : la liste, sans rien changer. Aperçu : sans relire les fichiers (trop long pour un bouton).
oargs=()
[[ "\${CLEANUP_DRY_RUN}" == "true" ]] && oargs+=(--essai)
[[ "\${ORPHELINS_MENAGE:-true}" == "true" ]] || oargs+=(--sans-copies)
[[ "\${FICHIERS_VERIF:-true}" == "true" && "\$MANUEL" != apercu ]] || oargs+=(--sans-verif)
orph_libere=0
if [[ "\${ORPHELINS_MENAGE:-true}" == "true" || "\${FICHIERS_VERIF:-true}" == "true" ]]; then
  orph_libere=\$(TELECHARGEMENTS="\${TELECHARGEMENTS:-true}" python3 -I "${BASE_DIR}/scripts/orphelins.py" "\${oargs[@]}" | tail -1) || orph_libere=0
  [[ "\$orph_libere" =~ ^[0-9]+\$ ]] || orph_libere=0
fi
if [[ "\${CLEANUP_ENABLED:-true}" != "true" && -z "\$MANUEL" ]]; then
  python3 -I "\$QUOTAS_PY" >/dev/null || true   # qualité légère seulement (quotas coupés : retour à la qualité normale)
  listes_films reprise   # ménage coupé : rien ne doit rester en pause par lui
  log "Désactivé (CLEANUP_ENABLED=false), rien à faire."; exit 0
fi
candidats=\$(mktemp); trap 'rm -f "\$candidats"' EXIT
libere=\$orph_libere; usage_debut=null; lieu=""   # place déjà rendue par les copies orphelines (comptée en mode essai)

if [[ -z "\${JELLYFIN_API_KEY:-}" ]]; then
  log "JELLYFIN_API_KEY absente de ${ENV_FILE} (créée automatiquement par ${SCRIPT_NAME} quand Jellyfin répond)."
  log "Relance ${SCRIPT_NAME} une fois Jellyfin démarré."
  exit 0
fi

# Un seul ménage à la fois (minuterie et bouton « Lancer le ménage » de la page Réglages)
exec 7>"\${XDG_RUNTIME_DIR:-/tmp}/arrmada-menage.lock"; flock -n 7 || { log "Ménage déjà en cours."; exit 0; }
# Disques réunis prévus (médias du serveur rangés dans /srv/arrmada-disques/interne) mais absents : /srv/media est
# alors le dossier vide du disque système ; mesurer sa place et supprimer des films dont le disque est débranché, non.
if [[ -d /srv/arrmada-disques/interne && "\$(findmnt -n -o FSTYPE --mountpoint "\$MEDIA_ROOT" 2>/dev/null | tail -n1)" != fuse.mergerfs ]]; then
  log "Disques réunis absents (\$MEDIA_ROOT) : pas de ménage tant qu'ils ne sont pas revenus."; exit 0
fi
radarr_movies=\$(curl -sf -m 120 -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/movie") || { log "Radarr injoignable, on réessaiera au prochain passage du timer."; exit 0; }
films_total=\$(jq '[.[].sizeOnDisk // 0] | add // 0' <<<"\$radarr_movies"); films_libere=0

# Tag "classique" = protection totale (Matrix/Jurassic Park/Terminator taggés
# au provisioning, Marvel et le reste à tagger à la main dans Radarr).
# Étiquettes illisibles (Radarr qui redémarre…) : pas de ménage. Sans elles, aucun film ne paraissait protégé.
radarr_tags=\$(curl -sf -m 120 -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/tag") \\
  && jq -e 'type == "array"' <<<"\$radarr_tags" >/dev/null 2>&1 \\
  || { log "Radarr : étiquettes illisibles (protection « classique »), ménage remis au prochain passage."; exit 0; }
classic_tag_id=\$(jq -r '.[] | select(.label=="classique") | .id' <<<"\$radarr_tags")
# Étiquette effacée dans Radarr : recréée (la phase 0 la repose sur les films bien notés) ; sans elle, rien n'est protégé
if [[ -z "\$classic_tag_id" ]]; then
  classic_tag_id=\$(curl -sf -m 30 -X POST -H "X-Api-Key: \${RADARR_API_KEY}" -H "Content-Type: application/json" -d '{"label":"classique"}' "\${RADARR_URL}/tag" | jq -r '.id // empty') || classic_tag_id=""
  [[ -n "\$classic_tag_id" ]] || { log "Radarr : étiquette « classique » absente et impossible à recréer, ménage remis au prochain passage."; exit 0; }
  log "Étiquette « classique » absente de Radarr : recréée. Les films protégés à la main sont à étiqueter de nouveau."
fi
# Films ajoutés par les listes automatiques (blockbusters) : jamais auto-protégés par la note (presque tous ont une
# bonne note : le disque se remplirait de films protégés que personne ne regarde). Le tag "classique" posé à la main
# les protège quand même.
auto_tag_id=\$(jq -r '.[] | select(.label=="${BLOCKBUSTERS_TAG}") | .id' <<<"\$radarr_tags")
is_protected() {
  [[ -z "\$classic_tag_id" ]] && return 1
  jq -e --argjson t "\$classic_tag_id" '.tags | index(\$t)' <<<"\$1" >/dev/null 2>&1
}

deleted=0

###############################################################################
# Phase 0 — auto-tag "classique" continu : au-delà des exemples tagués au
# provisioning, tout film avec note ET votes élevés est protégé, y compris
# les films ajoutés depuis (sorties cinéma auto, etc.). Tourne à chaque
# passage pour rester à jour sans intervention.
###############################################################################
if [[ -n "\$classic_tag_id" ]]; then
  jq -c '.[]' <<<"\$radarr_movies" | while IFS= read -r m; do
    is_protected "\$m" && continue
    [[ -n "\$auto_tag_id" ]] && jq -e --argjson t "\$auto_tag_id" '.tags | index(\$t)' <<<"\$m" >/dev/null 2>&1 && continue
    rating=\$(jq -r '.ratings.tmdb.value // .ratings.imdb.value // 0' <<<"\$m")
    votes=\$(jq -r '.ratings.tmdb.votes // .ratings.imdb.votes // 0' <<<"\$m")
    is_classic=\$(awk -v r="\$rating" -v v="\$votes" -v tr="\${CLEANUP_CLASSIC_RATING_THRESHOLD}" -v tv="\${CLEANUP_CLASSIC_VOTES_THRESHOLD}" \\
      'BEGIN{print (r>=tr && v>=tv)?"1":"0"}')
    [[ "\$is_classic" == "1" ]] || continue
    mid=\$(jq -r '.id' <<<"\$m"); mtitle=\$(jq -r '.title' <<<"\$m")
    jq --argjson t "\$classic_tag_id" '.tags += [\$t]' <<<"\$m" | \\
      curl -sf -m 120 -X PUT -H "X-Api-Key: \${RADARR_API_KEY}" -H "Content-Type: application/json" \\
        -d @- "\${RADARR_URL}/movie/\${mid}" >/dev/null \\
      && log "Auto-tagué 'classique' : \${mtitle} (note \${rating}, \${votes} votes)" \\
      || true
  done
  # Recharge la liste : les tags viennent de changer pour certains films
  radarr_movies=\$(curl -sf -m 120 -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/movie") || true
fi

# --- Jellyfin : nombre de lectures cumulé (tous profils) par film, du moins vu au plus vu ---
jf_table() {
  local users uid tmp
  users=\$(curl -sf -m 120 -H "Authorization: MediaBrowser Token=\"\${JELLYFIN_API_KEY}\"" "\${JELLYFIN_URL}/Users" | jq -r '.[].Id') || return 1
  tmp=\$(mktemp)
  for uid in \$users; do
    curl -sf -m 120 -H "Authorization: MediaBrowser Token=\"\${JELLYFIN_API_KEY}\"" -G "\${JELLYFIN_URL}/Items" --data-urlencode "userId=\${uid}" --data-urlencode "IncludeItemTypes=Movie" --data-urlencode "Recursive=true" --data-urlencode "Fields=ProviderIds" \\
      | jq -c '[.Items[]? | select(.ProviderIds.Tmdb != null) | {tmdb: (.ProviderIds.Tmdb|tonumber), name: .Name, plays: (.UserData.PlayCount // 0)}]' >> "\$tmp" \\
      || { rm -f "\$tmp"; return 1; }   # un seul profil illisible : ses films passeraient pour jamais vus, donc pas de ménage
  done
  jq -s 'add // [] | group_by(.tmdb) | map({tmdb: .[0].tmdb, name: .[0].name, plays: (map(.plays)|add)}) | sort_by(.plays)' "\$tmp"
  rm -f "\$tmp"
  return 0
}
# Date illisible : âge 0 (jamais assez vieux pour partir), plutôt que 1970 (toujours assez vieux)
age_days_of() { local ts; ts=\$(date -d "\$1" +%s 2>/dev/null) || ts=\$(date +%s); echo \$(( ( \$(date +%s) - ts ) / 86400 )); }
removed_ids=" "
# Un film dont le fichier est encore partagé par son torrent (lien physique dans downloads) ne libère rien si le torrent
# garde sa copie : il part avec son torrent, ou reste tant que ce torrent doit partager (règle d'un tracker privé : le
# retirer avant serait un « hit and run »). Sans cela, disque plein, le ménage vidait la bibliothèque sans gagner un
# octet. Torrents : liste écrite par partage-ratio toutes les 15 minutes (hash, à garder 0|1, chemin).
TORRENTS_TSV="${BASE_DIR}/reglages/torrents.tsv"
qb_ip=\$(podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' gluetun 2>/dev/null || true)
torrents_du_film() {   # \$1 = JSON Radarr : une ligne « hash garder » par torrent qui partage le fichier (« - 1 » : inconnu)
  local p f d
  p=\$(jq -r '.movieFile.path // empty' <<<"\$1"); [[ "\$p" == /data/* ]] || return 0
  f="\${MEDIA_ROOT}\${p#/data}"; [[ -f "\$f" ]] || return 0
  (( \$(stat -c %h "\$f" 2>/dev/null || echo 1) > 1 )) || return 0
  while IFS= read -r -d '' d; do
    [[ -r "\$TORRENTS_TSV" ]] || { echo "- 1"; continue; }
    awk -F'\\t' -v d="\$d" 'index(d, \$3) == 1 && (length(d) == length(\$3) || substr(d, length(\$3) + 1, 1) == "/") {print \$1, \$2; t = 1; exit}
      END {if (!t) print "- 1"}' "\$TORRENTS_TSV"
  done < <(find "\${MEDIA_ROOT}/downloads" -xdev -type f -inum "\$(stat -c %i "\$f")" -print0 2>/dev/null)
  return 0
}
remove_movie() {
  # \$1 = JSON Radarr du film, \$2 = raison
  local mid mtitle th="" garde="" h g
  mid=\$(jq -r '.id' <<<"\$1"); mtitle=\$(jq -r '.title' <<<"\$1")
  removed_ids="\${removed_ids}\${mid} "
  while read -r h g; do
    [[ -n "\$h" ]] || continue
    if [[ "\$h" == - ]]; then garde="son fichier est encore partagé par un torrent inconnu"
    elif [[ "\$g" == 1 ]]; then garde="son torrent doit encore partager (règle du tracker)"
    else th+="\${th:+|}\${h}"; fi
  done <<<"\$(torrents_du_film "\$1")"
  [[ -n "\$th" && -z "\$qb_ip" && -z "\$garde" ]] && garde="qBittorrent injoignable, son torrent garderait la place"
  if [[ -n "\$garde" ]]; then
    log "Gardé (\${2}) : \${mtitle} — \${garde} : le supprimer ne libérerait rien."
    return 0
  fi
  if [[ "\${CLEANUP_DRY_RUN}" == "true" ]]; then
    log "[DRY-RUN] Supprimerait (\${2}) : \${mtitle}\$( [[ -n "\$th" ]] && echo ", avec son torrent")"
  else
    # D'abord le torrent (la copie de la bibliothèque reste jusqu'à la suppression du film) : refusé, le film reste
    if [[ -n "\$th" ]] && ! podman unshare --rootless-netns curl -sf -m 30 -o /dev/null --data "hashes=\${th}&deleteFiles=true" "http://\${qb_ip}:8080/api/v2/torrents/delete"; then
      log "Gardé (\${2}) : \${mtitle} — qBittorrent a refusé de retirer son torrent."; return 0
    fi
    curl -sf -m 120 -X DELETE -H "X-Api-Key: \${RADARR_API_KEY}" "\${RADARR_URL}/movie/\${mid}?deleteFiles=true&addImportExclusion=true" >/dev/null \\
      || { log "Échec suppression : \${mtitle} (Radarr a refusé ; place non comptée)"; return 0; }
    log "Supprimé (\${2}) : \${mtitle}\$( [[ -n "\$th" ]] && echo ", avec son torrent")"
  fi
  # Place gagnée, comptée aussi en mode essai (l'occupation simulée en tient compte, voir occupation)
  libere=\$(( libere + \$(jq -r '.sizeOnDisk // 0' <<<"\$1") )); films_libere=\$(( films_libere + \$(jq -r '.sizeOnDisk // 0' <<<"\$1") ))
  jq -nc --arg t "\$mtitle" --arg r "\$2" --argjson o "\$(jq -r '.sizeOnDisk // 0' <<<"\$1")" '{titre:\$t, raison:\$r, octets:\$o}' >> "\$candidats" || true
  deleted=\$((deleted+1))
  return 0
}

table=\$(jf_table) || table="[]"
if [[ "\$table" == "[]" ]]; then
  log "Jellyfin injoignable ou aucun film indexé : phases 1 et 2 sautées pour ce passage (aucun film supprimé)."
else

###############################################################################
# Phase 1 — nanars (mal notés, jamais vus) et films jamais regardés depuis
# longtemps. Tourne à CHAQUE passage, indépendamment de l'espace disque.
###############################################################################
log "Phase 1 : purge (nanars < \${CLEANUP_BAD_RATING_THRESHOLD} après \${CLEANUP_BAD_MAX_AGE_DAYS}j ; jamais vus après \${CLEANUP_UNWATCHED_DAYS}j)..."
while IFS= read -r item; do
  [[ -z "\$item" ]] && continue
  tmdb=\$(jq -r '.tmdb' <<<"\$item")
  movie=\$(jq -c --argjson t "\$tmdb" '.[] | select(.tmdbId==\$t)' <<<"\$radarr_movies" 2>/dev/null) || continue
  [[ -z "\$movie" ]] && continue
  is_protected "\$movie" && continue
  age=\$(age_days_of "\$(jq -r '.added' <<<"\$movie")")
  rating=\$(jq -r '.ratings.tmdb.value // .ratings.imdb.value // 10' <<<"\$movie")
  is_bad=\$(awk -v r="\$rating" -v t="\${CLEANUP_BAD_RATING_THRESHOLD}" 'BEGIN{print (r<t)?"1":"0"}')
  reason=""
  if [[ "\${CLEANUP_BAD_ENABLED:-true}" == "true" && "\$is_bad" == "1" ]] && (( age >= CLEANUP_BAD_MAX_AGE_DAYS )); then
    reason="nanar, note \${rating}, jamais vu, \${age}j"
  elif [[ "\${CLEANUP_UNWATCHED_ENABLED:-true}" == "true" ]] && (( age >= CLEANUP_UNWATCHED_DAYS )); then
    reason="jamais vu depuis \${age}j"
  fi
  [[ -z "\$reason" ]] && continue
  remove_movie "\$movie" "\$reason"
done <<<"\$(jq -c '.[] | select(.plays==0)' <<<"\$table")"

###############################################################################
# Phase 2 — espace disque : si toujours au-dessus du seuil, supprime les
# films les moins regardés jusqu'à repasser sous la cible.
###############################################################################
# Mesure du remplissage. Tout sur le NAS (STOCKAGE_NAS_SEUL) : part de la place accordée à ArrMada sur le NAS
# (STOCKAGE_NAS_PLACE) qu'occupent ses médias, mesurée une fois par passage (du), puis moins ce que le ménage a retiré ;
# jamais le remplissage du NAS entier (photos, documents de la famille). Sans place accordée : jamais « plein ».
NAS_SEUL="${STOCKAGE_NAS_SEUL}"; NAS_PLACE_GO="${STOCKAGE_NAS_PLACE:-0}"; NAS_DOSSIER="/srv/arrmada-disques/nas"
# Quotas du disque : d'abord les séries et la musique qui dépassent leur quota (quotas.py), puis les films seulement
# s'ils dépassent la leur (ou disque critique). Mesure et parts : reglages/quotas.json (onglet Stockage).
films_quota=""
if [[ "\${QUOTAS_ACTIFS:-true}" == "true" ]]; then
  qargs=(--menage --candidats "\$candidats" --deja "\$libere")
  [[ "\$MANUEL" == apercu ]] && qargs+=(--apercu)
  [[ "\${CLEANUP_DRY_RUN}" == "true" ]] && qargs+=(--essai)
  q=\$(python3 -I "\$QUOTAS_PY" "\${qargs[@]}" | tail -1) || q=0
  [[ "\$q" =~ ^[0-9]+\$ ]] || q=0
  libere=\$(( libere + q ))
  films_quota=\$(jq -r '.types.films.quota // empty' "${BASE_DIR}/reglages/quotas.json" 2>/dev/null) || films_quota=""
  [[ "\$films_quota" =~ ^[0-9]+\$ ]] || films_quota=""
else
  python3 -I "\$QUOTAS_PY" >/dev/null || true   # quotas coupés : rend la qualité normale à ce qui était passé en légère
fi
nas_octets=""
occupation() {
  if [[ "\$NAS_SEUL" != true ]]; then
    # Mode essai : rien n'est supprimé, l'occupation est simulée (place des films qui partiraient retirée)
    if [[ "\${CLEANUP_DRY_RUN}" == "true" ]]; then df -B1 --output=used,size "\$MEDIA_ROOT" | tail -1 | awk -v l="\$libere" '{printf "%d\\n", (\$1 - l) * 100 / \$2}'
    else timeout 60 df --output=pcent "\$MEDIA_ROOT" | tail -1 | tr -dc '0-9'; fi
    return
  fi
  (( NAS_PLACE_GO > 0 )) || { echo 0; return; }
  [[ -n "\$nas_octets" ]] || nas_octets=\$(timeout 900 du -sb "\$NAS_DOSSIER" 2>/dev/null | cut -f1)
  [[ -n "\$nas_octets" ]] || { echo 0; return; }   # NAS absent ou illisible : rien n'est supprimé
  echo \$(( (nas_octets - libere) * 100 / (NAS_PLACE_GO * 1000000000) ))
}
if [[ "\$NAS_SEUL" == true ]]; then
  lieu="la place accordée sur le NAS (\${NAS_PLACE_GO} Go)"
  (( NAS_PLACE_GO > 0 )) || log "Phase 2 : tout sur le NAS sans place accordée (STOCKAGE_NAS_PLACE=0) : pas de ménage par manque de place."
else lieu="\${MEDIA_ROOT}"; fi
usage_pct=\$(occupation); usage_debut=\$usage_pct
log "Phase 2 : utilisation de \${lieu} : \${usage_pct}%"

films_part=false   # films sous leur quota, disque pas critique : ils ne paient pas pour les autres sortes
if [[ -n "\$films_quota" ]] && (( usage_pct < CLEANUP_CRITICAL_PERCENT )); then
  if [[ "\${QUOTA_MENAGE_FILMS:-true}" != "true" ]] || (( films_total - films_libere <= films_quota )); then films_part=true; fi
fi
# Listes de films automatiques : en pause au seuil (ou films à leur quota), relancées 10 points sous le seuil et films
# sous 80 % de leur quota. Écart voulu : sans lui, chaque passage ajouterait des films que le suivant supprimerait.
if (( usage_pct >= CLEANUP_THRESHOLD_PERCENT )) || { [[ -n "\$films_quota" ]] && (( films_total - films_libere >= films_quota )); }; then
  listes_films pause
elif (( usage_pct < CLEANUP_THRESHOLD_PERCENT - 10 )) && { [[ -z "\$films_quota" ]] || (( (films_total - films_libere) * 10 < films_quota * 8 )); }; then
  listes_films reprise
fi
if (( usage_pct < CLEANUP_THRESHOLD_PERCENT )); then
  log "Sous le seuil (\${CLEANUP_THRESHOLD_PERCENT}%), pas de ménage par espace disque."
  [[ "\$MANUEL" == apercu ]] || rm -f "${BASE_DIR}/reglages/alerte-critique"
elif [[ "\$films_part" == true ]]; then
  log "Films : \$(( (films_total - films_libere) / 1000000000 )) Go pour \$(( films_quota / 1000000000 )) Go permis, sous leur quota (ou ménage des films désactivé) : pas de film supprimé pour la place."
else
  # Mode urgence : au-delà du seuil critique, on relâche les garde-fous
  # (âge minimum, nombre max de suppressions) — mais DRY_RUN reste toujours
  # respecté, jamais outrepassé automatiquement.
  eff_min_age="\$CLEANUP_MIN_AGE_DAYS"
  eff_max_del="\$CLEANUP_MAX_DELETIONS"
  if (( usage_pct >= CLEANUP_CRITICAL_PERCENT )); then
    eff_min_age=0
    eff_max_del=30
    log "[CRITIQUE] Disque à \${usage_pct}% (seuil critique \${CLEANUP_CRITICAL_PERCENT}%) — contraintes relâchées pour ce passage."
    marque="${BASE_DIR}/reglages/alerte-critique"   # une alerte par 24 h, pas une toutes les 2 h ; réarmée sous le seuil
    if [[ "\$MANUEL" != apercu && -z "\$(find "\$marque" -mmin -1440 2>/dev/null)" ]]; then touch "\$marque"; send_alert "[${NAVIRE_NOM}] Disque critique : \${usage_pct}% utilisé sur \${lieu}. Ménage en mode urgence\$( [[ "\${CLEANUP_DRY_RUN}" == "true" ]] && echo ' (DRY-RUN : rien ne sera réellement supprimé, vérifie les logs)' )."; fi
  fi

  while IFS= read -r item; do
    [[ -z "\$item" ]] && continue
    (( deleted >= eff_max_del )) && break
    usage_pct=\$(occupation)
    (( usage_pct < CLEANUP_TARGET_PERCENT )) && break
    [[ -n "\$films_quota" ]] && (( usage_pct < CLEANUP_CRITICAL_PERCENT && films_total - films_libere <= films_quota * 9 / 10 )) && break
    tmdb=\$(jq -r '.tmdb' <<<"\$item"); plays=\$(jq -r '.plays' <<<"\$item")
    movie=\$(jq -c --argjson t "\$tmdb" '.[] | select(.tmdbId==\$t)' <<<"\$radarr_movies" 2>/dev/null) || continue
    [[ -z "\$movie" ]] && continue
    is_protected "\$movie" && continue
    [[ "\$removed_ids" == *" \$(jq -r '.id' <<<"\$movie") "* ]] && continue
    age=\$(age_days_of "\$(jq -r '.added' <<<"\$movie")")
    (( age < eff_min_age )) && continue
    remove_movie "\$movie" "espace disque, \${plays} vue(s), ajouté il y a \${age}j"
  done <<<"\$(jq -c '.[]' <<<"\$table")"
fi

fi

log "Terminé : \${deleted} film(s) (plus séries et musique : voir [quotas]) \$( [[ "\${CLEANUP_DRY_RUN}" == "true" ]] && echo 'identifié(s) [dry-run]' || echo 'supprimé(s)' ) au total, \$(( libere / 1000000000 )) Go."
# Pour la carte Santé du navire : chaque passage à la main ou en mode essai, et chaque ménage automatique qui a supprimé
if [[ -n "\$MANUEL" || "\${CLEANUP_DRY_RUN}" == "true" ]] || (( deleted > 0 )); then
  mode=\${MANUEL:-\$( [[ "\${CLEANUP_DRY_RUN}" == "true" ]] && echo essai || echo auto )}
  sortie="${BASE_DIR}/reglages/menage.json"
  jq -s --arg m "\$mode" --argjson u "\${usage_debut:-null}" --argjson s "\${CLEANUP_THRESHOLD_PERCENT}" --argjson c "\${CLEANUP_TARGET_PERCENT}" \
    '{mode:\$m, date:(now|floor), usage:\$u, seuil:\$s, cible:\$c, total:(map(.octets) | add // 0), films:.}' "\$candidats" > "\$sortie.tmp" \
    && chmod 644 "\$sortie.tmp" && mv -f "\$sortie.tmp" "\$sortie" || true
fi
CLEANUPSCRIPT
chmod +x "${BASE_DIR}/scripts/cleanup-by-space.sh"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/cleanup-by-space.sh"
cat "${SCRIPT_DIR}/outils/scripts/orphelins.py" > "${BASE_DIR}/scripts/orphelins.py"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__MEDIA__|${MEDIA_ROOT}|; s|__BASE__|${BASE_DIR}|" "${BASE_DIR}/scripts/orphelins.py"
chmod +x "${BASE_DIR}/scripts/orphelins.py"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/orphelins.py"
command -v ffprobe >/dev/null || paquets_installer ffmpeg >/dev/null 2>&1 || warn "ffmpeg absent : fichiers illisibles non vérifiés."

cat > "${USER_SYSTEMD_DIR}/cleanup-by-space.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : ménage par espace disque (films les moins regardés)
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/cleanup-by-space.sh
EOF
cat > "${USER_SYSTEMD_DIR}/cleanup-by-space.timer" <<'EOF'
[Unit]
Description=Vérifie l'espace disque et déclenche le ménage si besoin
[Timer]
OnBootSec=15min
OnUnitActiveSec=2h
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl cleanup-by-space.timer

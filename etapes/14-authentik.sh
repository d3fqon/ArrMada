# shellcheck shell=bash
# ArrMada — 8a. Authentik (connexion unique), comptes.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 8a. PROVISIONING AUTHENTIK (SSO) — provider "domain-level" + application,
# rattachés à l'outpost embarqué. Un seul provider protège tous les services
# qui référencent la middleware authentik@docker (voir docker-compose.yml).
###############################################################################
jellyfin_provision() {
  # Assistant de 1er démarrage Jellyfin entièrement par API : langue, admin (mot de passe =
  # celui d'Authentik, masqué de l'écran de login), profils SANS mot de passe (cartes
  # cliquables), bibliothèques, accélération matérielle, clé API pour le ménage.
  wait_for_port 8096 "Jellyfin" 180 || return 0
  local JF="http://127.0.0.1:8096" CT="Content-Type: application/json"
  local AUTHH='Authorization: MediaBrowser Client="deploy-stack", Device="script", DeviceId="deploy-stack", Version="1.0"'
  local pub wiz tok A libs users uid name pol jf_ok=1
  local _t; for _t in $(seq 1 60); do pub=$(curl -sf -m 5 "${JF}/System/Info/Public") && break; sleep 3; done   # port ouvert avant la fin du démarrage (503)
  [[ -n "$pub" ]] || { warn "Jellyfin: infos publiques inaccessibles — provisioning sauté."; return 0; }
  wiz=$(jq -r '.StartupWizardCompleted' <<<"$pub" 2>/dev/null) || wiz=""
  if [[ "$wiz" != "true" ]]; then
    curl -sf -m 60 -X POST -H "$CT" -d "{\"UICulture\":\"${J_CULTURE}\",\"MetadataCountryCode\":\"${L_PAYS}\",\"PreferredMetadataLanguage\":\"${L_ISO2}\"}" "${JF}/Startup/Configuration" >/dev/null \
      || warn "Jellyfin: langue non appliquée."
    curl -sf -m 60 "${JF}/Startup/User" >/dev/null || true
    curl -sf -m 60 -X POST -H "$CT" -d "$(jq -n --arg p "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{Name:"admin",Password:$p}')" "${JF}/Startup/User" >/dev/null \
      || { warn "Jellyfin: création du compte admin impossible — assistant à finir à la main sur http://${NODE_NAME}.local:8096"; return 0; }
    curl -sf -m 60 -X POST -H "$CT" -d '{"EnableRemoteAccess":true,"EnableAutomaticPortMapping":false}' "${JF}/Startup/RemoteAccess" >/dev/null || true
    curl -sf -m 60 -X POST -d '' "${JF}/Startup/Complete" >/dev/null || warn "Jellyfin: fin de l'assistant non confirmée."
  fi

  local try
  jf_login() { curl -sf -m 60 -X POST -H "$AUTHH" -H "$CT" -d "$(jq -n --arg p "$1" '{Username:"admin",Pw:$p}')" "${JF}/Users/AuthenticateByName" 2>/dev/null; }
  local res old
  for try in 1 2 3 4 5 6; do   # Jellyfin peut redémarrer quelques secondes à la fin de l'assistant
    tok=$(jf_login "$AUTHENTIK_BOOTSTRAP_PASSWORD" | jq -r '.AccessToken' 2>/dev/null) || tok=""
    [[ -n "$tok" && "$tok" != "null" ]] && break
    for old in "${ADMIN_PW_OLDS[@]}"; do   # changement de mot de passe : connexion avec l'ancien, puis pose du nouveau
      res=$(jf_login "$old") || res=""
      [[ -n "$res" ]] || continue
      if curl -sf -m 60 -X POST -H "Authorization: MediaBrowser Token=\"$(jq -r '.AccessToken' <<<"$res")\"" -H "$CT" \
          -d "$(jq -n --arg o "$old" --arg n "$AUTHENTIK_BOOTSTRAP_PASSWORD" '{CurrentPw:$o,NewPw:$n}')" \
          "${JF}/Users/$(jq -r '.User.Id' <<<"$res")/Password" >/dev/null; then
        log "Jellyfin : nouveau mot de passe d'administration appliqué."
        tok=$(jf_login "$AUTHENTIK_BOOTSTRAP_PASSWORD" | jq -r '.AccessToken' 2>/dev/null) || tok=""
      else
        pw_rotate_fail "Jellyfin"; tok=$(jq -r '.AccessToken' <<<"$res")
      fi
      break 2
    done
    sleep 5
  done
  if [[ -z "$tok" || "$tok" == "null" ]]; then
    warn "Jellyfin: connexion admin impossible (compte créé à la main avec un autre mot de passe ?) — profils/bibliothèques à faire à la main."
    return 0
  fi
  A="Authorization: MediaBrowser Token=\"${tok}\""   # "X-Emby-Token" (ancien en-tête) est refusé (401) par les Jellyfin récents

  # Clé API dédiée au script de ménage (créée une seule fois, conservée dans .env.generated)
  if [[ -z "${JELLYFIN_API_KEY:-}" ]]; then
    curl -sf -m 60 -X POST -H "$A" "${JF}/Auth/Keys?app=deploy-stack" -d '' >/dev/null || true
    JELLYFIN_API_KEY=$(curl -sf -m 60 -H "$A" "${JF}/Auth/Keys" | jq -r '[.Items[]? | select(.AppName=="deploy-stack")][0].AccessToken // empty' 2>/dev/null) || JELLYFIN_API_KEY=""
    if [[ -n "$JELLYFIN_API_KEY" ]]; then
      sed -i "s|^JELLYFIN_API_KEY=.*|JELLYFIN_API_KEY=${JELLYFIN_API_KEY}|" "$ENV_FILE"
    else
      warn "Jellyfin: clé API non créée — le ménage par espace disque restera inactif (relance du script possible)."; jf_ok=0
    fi
  fi

  # Bibliothèques
  libs=$(curl -sf -m 60 -H "$A" "${JF}/Library/VirtualFolders") || libs="[]"
  add_lib() {  # $1=nom $2=type $3=chemin (bibliothèque reconnue par son nom ou son dossier : jamais de doublon)
    jq -e --arg n "$1" --arg p "$3" '.[]? | select(.Name==$n or any(.Locations[]?; . == $p))' <<<"$libs" >/dev/null 2>&1 && return 0
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -n --arg p "$3" '{LibraryOptions:{PathInfos:[{Path:$p}]}}')" \
      "${JF}/Library/VirtualFolders?name=$(jq -rn --arg n "$1" '$n|@uri')&collectionType=$2&refreshLibrary=true" >/dev/null \
      || { warn "Jellyfin: bibliothèque $1 non créée — à ajouter à la main (Tableau de bord > Bibliothèques)."; jf_ok=0; }
    return 0
  }
  # Nom réel d'une bibliothèque d'après son dossier (créée dans une autre langue : elle garde son nom)
  nom_biblio() { jq -r --arg p "$1" --arg d "$2" '[.[]? | select(any(.Locations[]?; . == $p)) | .Name][0] // $d' <<<"$libs" 2>/dev/null || echo "$2"; }
  add_lib "$BIB_FILMS" "movies" "/media/films"
  add_lib "$BIB_SERIES" "tvshows" "/media/series"
  [[ "$CATALOGUE_LIBRE" == true && "$CATALOGUE_FILMS" == true ]] && add_lib "$BIB_LIBRES" "movies" "/media/libres/films"   # catalogue libre (domaine public)
  local _bm; _bm=$(nom_biblio /media/musique "")
  if [[ "$JELLYFIN_MUSIC" == "true" ]]; then
    add_lib "$BIB_MUSIQUE" "music" "/media/musique"
  elif [[ -n "$_bm" ]]; then
    # Doublon avec Navidrome : la bibliothèque est retirée de Jellyfin (les fichiers restent dans /srv/media/musique)
    curl -sf -m 60 -X DELETE -H "$A" "${JF}/Library/VirtualFolders?name=$(jq -rn --arg n "$_bm" '$n|@uri')&refreshLibrary=true" >/dev/null \
      && log "Jellyfin : bibliothèque Musique retirée (la musique est dans Navidrome ; fichiers conservés)." \
      || warn "Jellyfin : bibliothèque Musique non retirée — Tableau de bord > Bibliothèques pour la supprimer."
  fi
  # Dossiers du NAS (lecture seule, montés par arrmada-nas) : ajoutés à la bibliothèque correspondante, retirés si le
  # réglage est vidé. Retirer un dossier ne supprime que les fiches Jellyfin, jamais les fichiers du NAS.
  nas_dossier() {  # $1=bibliothèque $2=chemin dans le conteneur $3=adresse du NAS (vide = pas de NAS)
    local present
    present=$(curl -sf -m 60 -H "$A" "${JF}/Library/VirtualFolders" | jq -r --arg n "$1" --arg p "$2" \
      '[.[]? | select(.Name==$n) | .Locations[]? | select(.==$p)] | length' 2>/dev/null) || present=""
    [[ -n "$present" ]] || return 0
    if [[ -n "$3" && "$present" == 0 ]]; then
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -n --arg n "$1" --arg p "$2" '{Name:$n, PathInfo:{Path:$p}}')" \
        "${JF}/Library/VirtualFolders/Paths?refreshLibrary=true" >/dev/null \
        && log "Jellyfin : dossier du NAS ajouté à la bibliothèque $1 ($3)." \
        || { warn "Jellyfin : dossier du NAS non ajouté à $1 — Tableau de bord > Bibliothèques > $1 > ajouter $2."; jf_ok=0; }
    elif [[ -z "$3" && "$present" != 0 ]]; then
      curl -sf -m 60 -X DELETE -H "$A" "${JF}/Library/VirtualFolders/Paths?name=$1&path=$(jq -rn --arg p "$2" '$p|@uri')&refreshLibrary=true" >/dev/null \
        && log "Jellyfin : dossier du NAS retiré de la bibliothèque $1 (fichiers du NAS intacts)." \
        || warn "Jellyfin : dossier du NAS non retiré de $1 — Tableau de bord > Bibliothèques."
    fi
    return 0
  }
  libs=$(curl -sf -m 60 -H "$A" "${JF}/Library/VirtualFolders" 2>/dev/null) || true   # avec celles créées à l'instant
  nas_dossier "$(nom_biblio /media/films "$BIB_FILMS")" "/media/nas/films" "$NAS_FILMS"
  nas_dossier "$(nom_biblio /media/series "$BIB_SERIES")" "/media/nas/series" "$NAS_SERIES"
  # (musique du NAS : sous /media/musique/NAS, donc déjà dans la bibliothèque Musique quand JELLYFIN_MUSIC=true)
  # Surveillance en temps réel : sans elle, Jellyfin ignore le signal "fichier ajouté" de Radarr/Sonarr/Lidarr
  # et un film n'apparaît qu'au scan programmé (12 h). Métadonnées en français si rien n'est choisi. Sous-titres
  # cherchés depuis Jellyfin gardés dans ses propres données : sur un groupe de disques (mergerfs), Jellyfin (root du
  # conteneur) n'a pas le droit d'écrire à côté des films ; Bazarr, lui, les y range sous l'identité des applis.
  local vf
  vf=$(curl -sf -m 60 -H "$A" "${JF}/Library/VirtualFolders") || vf="[]"
  while IFS= read -r v; do
    [[ -n "$v" ]] || continue
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c '{Id:.ItemId, LibraryOptions:(.LibraryOptions | .EnableRealtimeMonitor=true | .SaveSubtitlesWithMedia=false
        | .PreferredMetadataLanguage=(.PreferredMetadataLanguage // $l) | .MetadataCountryCode=(.MetadataCountryCode // $p))}' --arg l "$L_ISO2" --arg p "$L_PAYS" <<<"$v")" \
      "${JF}/Library/VirtualFolders/LibraryOptions" >/dev/null \
      || { warn "Jellyfin: surveillance temps réel non activée sur $(jq -r .Name <<<"$v")."; jf_ok=0; }
  done < <(jq -c '.[]? | select(.LibraryOptions.EnableRealtimeMonitor != true or .LibraryOptions.SaveSubtitlesWithMedia != false or .LibraryOptions.PreferredMetadataLanguage == null)' <<<"$vf")

  # Profils sans mot de passe
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  for name in $JELLYFIN_PROFILES; do
    jq -e --arg n "$name" '.[]? | select(.Name==$n)' <<<"$users" >/dev/null 2>&1 && continue
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -n --arg n "$name" '{Name:$n}')" "${JF}/Users/New" >/dev/null \
      || { warn "Jellyfin: profil ${name} non créé."; jf_ok=0; continue; }
    # Mot de passe vide garanti (connexion d'un clic), une seule fois : à la création
    uid=$(curl -sf -m 60 -H "$A" "${JF}/Users" | jq -r --arg n "$name" '.[]? | select(.Name==$n) | .Id' 2>/dev/null) || uid=""
    [[ -n "$uid" ]] && { curl -sf -m 60 -X POST -H "$A" -H "$CT" -d '{"ResetPassword":true}' "${JF}/Users/${uid}/Password" >/dev/null || true; }
  done
  # Profils visibles sur l'écran de connexion : les Jellyfin récents masquent les nouveaux comptes par défaut
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  for name in $JELLYFIN_PROFILES; do
    uid=$(jq -r --arg n "$name" '.[]? | select(.Name==$n and .Policy.IsHidden==true) | .Id' <<<"$users" 2>/dev/null) || uid=""
    [[ -n "$uid" ]] || continue
    pol=$(jq -c --arg n "$name" '.[] | select(.Name==$n) | .Policy | .IsHidden=false' <<<"$users")
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$pol" "${JF}/Users/${uid}/Policy" >/dev/null \
      || { warn "Jellyfin: profil ${name} toujours masqué de l'écran de connexion."; jf_ok=0; }
  done
  # Profils partagés TOUJOURS sans mot de passe (c'est leur raison d'être : un clic sur la TV) : si un mot de passe y a
  # été mis à la main, il est retiré (« HasPassword » ne sert à rien : les Jellyfin récents le mettent toujours à vrai).
  for name in $JELLYFIN_PROFILES; do
    curl -sf -m 60 -o /dev/null -X POST -H "$AUTHH" -H "$CT" -d "$(jq -cn --arg n "$name" '{Username:$n, Pw:""}')" "${JF}/Users/AuthenticateByName" && continue
    uid=$(jq -r --arg n "$name" '.[]? | select(.Name==$n) | .Id' <<<"$users" 2>/dev/null) || uid=""
    [[ -n "$uid" ]] || continue
    if curl -sf -m 60 -X POST -H "$A" -H "$CT" -d '{"ResetPassword":true}' "${JF}/Users/${uid}/Password" >/dev/null; then
      log "Jellyfin : mot de passe retiré du profil partagé ${name} (il doit rester sans mot de passe)."
    else warn "Jellyfin: profil ${name} protégé par un mot de passe (non retiré)."; jf_ok=0; fi
  done

  # Compte « Invité » du Pont (INVITE) : c'est par lui que Le Pont montre la bibliothèque à l'Invité (contrôle parental
  # possible dans Jellyfin, comme pour un enfant). Masqué de l'écran de connexion, mot de passe aléatoire jeté aussitôt :
  # personne ne s'y connecte dans Jellyfin. Le Pont ne lui écrit jamais de position de lecture (pas d'historique). Son id
  # est gardé (renommer le compte dans Jellyfin ne le recrée pas) ; INVITE=false le désactive sans l'effacer.
  local inv_f="${BASE_DIR}/jellyfin/.compte-invite" inv_id inv_nom
  inv_id=$(cut -d'|' -f2 "$inv_f" 2>/dev/null) || inv_id=""
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  [[ -n "$inv_id" ]] && ! jq -e --arg i "$inv_id" '.[]? | select(.Id==$i)' <<<"$users" >/dev/null 2>&1 && inv_id=""   # effacé à la main
  if [[ "$INVITE_ACTIF" == true && -z "$inv_id" ]]; then
    inv_nom=$(case "$LANGUE" in en) echo Guest ;; de) echo Gast ;; es) echo Invitado ;; it) echo Ospite ;; pt-BR) echo Convidado ;; *) echo Invité ;; esac)
    inv_id=$(jq -r --arg n "$inv_nom" '.[]? | select(.Name==$n) | .Id' <<<"$users" | head -1)
    [[ -n "$inv_id" ]] || inv_id=$(curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -n --arg n "$inv_nom" '{Name:$n}')" "${JF}/Users/New" | jq -r '.Id // empty' 2>/dev/null) || inv_id=""
    if [[ -n "$inv_id" ]]; then
      echo "${inv_nom}|${inv_id}" > "$inv_f"; chown "${TARGET_USER}:${TARGET_USER}" "$inv_f"; chmod 600 "$inv_f"
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -n --arg p "$(openssl rand -hex 24)" '{NewPw:$p}')" "${JF}/Users/${inv_id}/Password" >/dev/null || true
      log "Jellyfin : compte « ${inv_nom} » créé pour l'Invité du Pont (masqué, personne ne s'y connecte)."
    else warn "Jellyfin: compte de l'Invité non créé — l'Invité du Pont ne verra ni films ni séries."; jf_ok=0; fi
  fi
  if [[ -n "$inv_id" ]]; then
    # Toujours : masqué, sans droits ; actif seulement si INVITE l'est
    pol=$(curl -sf -m 60 -H "$A" "${JF}/Users/${inv_id}" | jq -c --argjson off "$([[ "$INVITE_ACTIF" == true ]] && echo false || echo true)" \
      '.Policy | .IsHidden=true | .IsAdministrator=false | .IsDisabled=$off | .EnableContentDeletion=false | .EnableContentDownloading=false
       | .EnableRemoteAccess=false | .EnableLiveTvManagement=false | .EnableCollectionManagement=false | .EnableSubtitleManagement=false
       | .EnablePublicSharing=false | .EnableSharedDeviceControl=false | .EnableRemoteControlOfOtherUsers=false' 2>/dev/null) || pol=""
    [[ -n "$pol" ]] && { curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$pol" "${JF}/Users/${inv_id}/Policy" >/dev/null || warn "Jellyfin: droits du compte de l'Invité non appliqués."; }
  fi

  # Comptes personnels de la famille (FAMILLE_MEMBRES) : créés UNE fois, PRÉPARÉS mais DÉSACTIVÉS (absents de l'écran
  # de connexion, connexion refusée). Les parents les activent eux-mêmes dans Jellyfin, en réglant mot de passe et
  # contrôle parental, quand ils le décident (doc 4.8) ; le script n'y retouche jamais (un compte activé le reste).
  # Mémoire des comptes créés (nom d'origine|id) : un profil renommé par les parents n'est jamais recréé.
  local m deja="${BASE_DIR}/jellyfin/.comptes-famille"
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  for m in "${MEMBRES[@]}"; do
    grep -q "^${m}|" "$deja" 2>/dev/null && continue
    uid=$(jq -r --arg n "$m" '.[]? | select(.Name==$n) | .Id' <<<"$users")   # déjà là (créé à la main, ou avant cette mémoire)
    if [[ -n "$uid" ]]; then echo "${m}|${uid}" >> "$deja"; continue; fi
    uid=$(curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -n --arg n "$m" '{Name:$n}')" "${JF}/Users/New" | jq -r '.Id // empty' 2>/dev/null) || uid=""
    [[ -n "$uid" ]] || { warn "Jellyfin: compte personnel ${m} non créé."; jf_ok=0; continue; }
    echo "${m}|${uid}" >> "$deja"
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d '{"ResetPassword":true}' "${JF}/Users/${uid}/Password" >/dev/null || true
    pol=$(curl -sf -m 60 -H "$A" "${JF}/Users/${uid}" | jq -c '.Policy | .IsDisabled=true | .IsHidden=false | .IsAdministrator=false | .EnableContentDeletion=false' 2>/dev/null) || pol=""
    [[ -n "$pol" ]] && { curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$pol" "${JF}/Users/${uid}/Policy" >/dev/null || true; }
    log "Jellyfin : compte personnel ${m} préparé, désactivé en attendant les parents (doc 4.8)$(case "${MEMBRE_TYPE[$m]}" in grand_ado) echo " (palier : « -16 ans »)" ;; ado) echo " (palier : « -12 ans »)" ;; enfant) echo " (palier : « -10 ans »)" ;; petit) echo " (palier : « tous publics »)" ;; esac)."
  done

  # Masque le compte admin de l'écran de login (il reste utilisable via "Connexion manuelle")
  uid=$(jq -r '.[]? | select(.Name=="admin") | .Id' <<<"$users" 2>/dev/null) || uid=""
  if [[ -n "$uid" ]]; then
    pol=$(curl -sf -m 60 -H "$A" "${JF}/Users/${uid}" | jq -c '.Policy | .IsHidden=true' 2>/dev/null) || pol=""
    [[ -n "$pol" ]] && { curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$pol" "${JF}/Users/${uid}/Policy" >/dev/null || true; }
  fi

  # Nom du serveur vu dans les applis et l'écran de connexion : sans lui, Jellyfin affiche
  # le nom d'hôte du conteneur (un ID du type a49a06e9e195). Suit le nom du navire (« ArrMada - … », ou l'ancien « ArrMada project - … ») ; laissé
  # tel quel s'il a été changé à la main.
  local sys sn
  sys=$(curl -sf -m 60 -H "$A" "${JF}/System/Configuration") || sys=""
  sn=$(jq -r '.ServerName // empty' <<<"$sys" 2>/dev/null) || sn=""
  if [[ -n "$sys" && "$sn" != "$DISPLAY_NAME" && ( -z "$sn" || "$sn" == "${PROJECT_NAME} project - "* || "$sn" == "${PROJECT_NAME} - "* ) ]]; then
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c --arg n "$DISPLAY_NAME" '.ServerName=$n' <<<"$sys")" \
      "${JF}/System/Configuration" >/dev/null || warn "Jellyfin: nom du serveur non appliqué."
  fi

  # Écran de connexion : message d'accueil pour la famille, bouton « Mot de passe oublié » masqué (profils sans mot de
  # passe : il ne sert qu'à égarer), coins arrondis, écran de démarrage avec les affiches. Un message écrit à la main
  # dans Jellyfin (Tableau de bord > Général > Personnalisation) est gardé : seul le nôtre (classe arrmada-bienvenue) est
  # tenu à jour.
  local brand
  brand=$(curl -sf -m 60 -H "$A" "${JF}/System/Configuration/branding") || brand=""
  if [[ -n "$brand" ]] && jq -e '(.LoginDisclaimer // "") == "" or ((.LoginDisclaimer // "") | contains("arrmada-bienvenue"))' <<<"$brand" >/dev/null; then
    curl -sf -m 60 -X POST -H "$A" -H "$CT" "${JF}/System/Configuration/branding" -d "$(jq -nc \
      --arg d '<div class="arrmada-bienvenue">🏴‍☠️ <b>Bienvenue à bord !</b><br>Cliquez sur votre profil, laissez le mot de passe <b>vide</b>, cochez « Se souvenir de moi », puis « Se connecter ».</div>' \
      --arg c '/* ArrMada : écran de connexion plus clair pour la famille (géré par le script) */
.arrmada-bienvenue { font-size: 1.1em; line-height: 1.5; padding: .9em 1.2em; border-radius: .8em; background: rgba(68,147,223,.15); border: 1px solid rgba(68,147,223,.4); max-width: 34em; margin: 0 auto; }
.btnForgotPassword { display: none !important; }
.cardImageContainer, .cardContent-button, .itemDetailImage { border-radius: .6em; }' \
      '{LoginDisclaimer:$d, CustomCss:$c, SplashscreenEnabled:true}')" >/dev/null || warn "Jellyfin : écran de connexion non personnalisé."
  fi

  # Accélération matérielle (VAAPI) si un GPU est présent. Les codecs décodés par le GPU sont lus dans vainfo : par
  # défaut Jellyfin ne coche que H.264 et VC-1, et un film HEVC/4K retombe alors sur le CPU (illisible sur un Pentium).
  if [[ -e /dev/dri/renderD128 ]]; then
    local enc va codecs=()
    va=$(user_podman exec jellyfin /usr/lib/jellyfin-ffmpeg/vainfo --display drm --device /dev/dri/renderD128 2>/dev/null | grep VAEntrypointVLD) || va=""
    [[ "$va" == *VAProfileH264* ]]   && codecs+=(h264)
    [[ "$va" == *VAProfileHEVC* ]]   && codecs+=(hevc)
    [[ "$va" == *VAProfileMPEG2* ]]  && codecs+=(mpeg2video)
    [[ "$va" == *VAProfileVC1* ]]    && codecs+=(vc1)
    [[ "$va" == *VAProfileVP8* ]]    && codecs+=(vp8)
    [[ "$va" == *VAProfileVP9* ]]    && codecs+=(vp9)
    [[ "$va" == *VAProfileAV1* ]]    && codecs+=(av1)
    (( ${#codecs[@]} )) || codecs=(h264 vc1)   # vainfo muet : défaut de Jellyfin
    # VAAPI n'existe que sur les puces Intel (0x8086) et AMD (0x1002). Une autre puce (Raspberry Pi et cartes ARM,
    # NVIDIA) a aussi un renderD128, mais VAAPI y échouerait : chaque film à convertir refuserait de se lancer.
    # vainfo muet sur Intel/AMD (pilote pas encore prêt) : on active quand même, avec les codecs par défaut.
    local gpu_vendor; gpu_vendor=$(cat /sys/class/drm/renderD128/device/vendor 2>/dev/null) || gpu_vendor=""
    enc=""
    if [[ -n "$va" || "$gpu_vendor" == 0x8086 || "$gpu_vendor" == 0x1002 ]]; then
      enc=$(curl -sf -m 60 -H "$A" "${JF}/System/Configuration/encoding") || enc=""
    else
      log "Jellyfin : puce graphique sans VAAPI (${gpu_vendor:-inconnue}) : conversion des films par le processeur."
    fi
    if [[ -n "$enc" ]]; then
      curl -sf -m 60 -X POST -H "$A" -H "$CT" \
        -d "$(jq -c --argjson c "$(printf '%s\n' "${codecs[@]}" | jq -R . | jq -sc .)" \
              --argjson h10 "$([[ "$va" == *HEVCMain10* ]] && echo true || echo false)" \
              --argjson v10 "$([[ "$va" == *VP9Profile2* ]] && echo true || echo false)" \
              '.HardwareAccelerationType="vaapi" | .VaapiDevice="/dev/dri/renderD128" | .EnableHardwareEncoding=true | .EnableTonemapping=true | .HardwareDecodingCodecs=$c | .EnableDecodingColorDepth10Hevc=$h10 | .EnableDecodingColorDepth10Vp9=$v10' <<<"$enc")" \
        "${JF}/System/Configuration/encoding" >/dev/null && log "Jellyfin : décodage GPU pour ${codecs[*]}." \
        || warn "Jellyfin: accélération matérielle non activée."
    fi
  fi
  # Transcodage économe (avec ou sans GPU) : ne transcode que ~3 min d'avance au lieu du film entier, et efface les
  # segments déjà lus. Moins de CPU/GPU gaspillé quand quelqu'un met en pause ou abandonne, moins d'écritures disque.
  local enc
  enc=$(curl -sf -m 60 -H "$A" "${JF}/System/Configuration/encoding") || enc=""
  # Transcodage en mémoire vive (TRANSCODE_RAM_MO) : morceaux déjà lus gardés 2 min au lieu de 12, pour qu'elle ne
  # se remplisse pas ; 12 min (valeur de Jellyfin) quand il repasse sur le disque.
  local garde=720; (( TRANSCODE_RAM_MO > 0 )) && garde=120
  if [[ -n "$enc" ]] && [[ "$(jq -r '.EnableThrottling' <<<"$enc")" != "true" || "$(jq -r '.SegmentKeepSeconds' <<<"$enc")" != "$garde" ]]; then
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c --argjson g "$garde" '.EnableThrottling=true | .EnableSegmentDeletion=true | .SegmentKeepSeconds=$g' <<<"$enc")" \
      "${JF}/System/Configuration/encoding" >/dev/null || warn "Jellyfin: limitation du transcodage non activée."
  fi
  # Mode sourds et malentendants : sous-titres français TOUJOURS affichés (même sur un film en VF) pour les profils de
  # SOURDS_PROFILS_JELLYFIN (vide = tous). Les comptes réglés sont notés : désactiver le mode leur rend le réglage
  # par défaut de Jellyfin (un compte réglé à la main n'est jamais touché).
  # Un membre réglé un par un dans la fenêtre 👥 Équipage (case « sous-titres toujours ») n'est plus touché ici.
  local marque_st="${BASE_DIR}/jellyfin/.sous-titres-toujours" cfg_u noms par_membre
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  par_membre=$(jq -c 'keys' "${BASE_DIR}/jellyfin/.sous-titres-equipage" 2>/dev/null) || par_membre="[]"
  if [[ "$SOURDS_MALENTENDANTS" == true ]]; then
    noms="${SOURDS_PROFILS_JELLYFIN:-$(jq -r '[.[]?.Name] | join(" ")' <<<"$users")}"
    for name in $noms; do
      uid=$(jq -r --arg n "$name" '.[]? | select(.Name==$n) | .Id' <<<"$users"); [[ -n "$uid" ]] || continue
      jq -e --arg u "$uid" 'index($u)' <<<"$par_membre" >/dev/null && continue
      cfg_u=$(jq -c --arg u "$uid" '.[] | select(.Id==$u) | .Configuration' <<<"$users")
      [[ "$(jq -r '.SubtitleMode + "|" + (.SubtitleLanguagePreference // "")' <<<"$cfg_u")" == "Always|${L_ISO3}" ]] && continue
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c --arg l "$L_ISO3" '.SubtitleMode="Always" | .SubtitleLanguagePreference=$l' <<<"$cfg_u")" \
        "${JF}/Users/${uid}/Configuration" >/dev/null && echo "$uid" >> "$marque_st" \
        || warn "Jellyfin: sous-titres non activés pour ${name}."
    done
    log "Jellyfin (sourds et malentendants) : sous-titres français toujours affichés pour : ${noms}."
  elif [[ -s "$marque_st" ]]; then
    for uid in $(sort -u "$marque_st"); do
      jq -e --arg u "$uid" 'index($u)' <<<"$par_membre" >/dev/null && continue
      cfg_u=$(jq -c --arg u "$uid" '.[]? | select(.Id==$u) | .Configuration' <<<"$users"); [[ -n "$cfg_u" ]] || continue
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c '.SubtitleMode="Default" | .SubtitleLanguagePreference=""' <<<"$cfg_u")" \
        "${JF}/Users/${uid}/Configuration" >/dev/null || true
    done
    rm -f "$marque_st"; log "Jellyfin : sous-titres rendus au réglage par défaut (mode sourds et malentendants désactivé)."
  fi
  # Séries en VO sous-titrée (SERIES_VO_SECOURS) : sous-titres français affichés d'eux-mêmes quand l'audio n'est pas en
  # français (mode « Smart » de Jellyfin), rien sur un film ou un épisode en VF. Seuls les comptes restés au réglage
  # par défaut sont touchés (notés, pour leur rendre ce réglage si l'option est coupée).
  local marque_vo="${BASE_DIR}/jellyfin/.sous-titres-vo"
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  if [[ "$SERIES_VO_SECOURS" == true ]]; then
    for uid in $(jq -r '.[]? | select(.Configuration.SubtitleMode == "Default") | .Id' <<<"$users"); do
      cfg_u=$(jq -c --arg u "$uid" '.[] | select(.Id==$u) | .Configuration' <<<"$users")
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c --arg l "$L_ISO3" '.SubtitleMode="Smart" | .SubtitleLanguagePreference=$l' <<<"$cfg_u")" \
        "${JF}/Users/${uid}/Configuration" >/dev/null && echo "$uid" >> "$marque_vo" || true
    done
  elif [[ -s "$marque_vo" ]]; then
    for uid in $(sort -u "$marque_vo"); do
      cfg_u=$(jq -c --arg u "$uid" '.[]? | select(.Id==$u and .Configuration.SubtitleMode == "Smart") | .Configuration' <<<"$users"); [[ -n "$cfg_u" ]] || continue
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c '.SubtitleMode="Default" | .SubtitleLanguagePreference=""' <<<"$cfg_u")" \
        "${JF}/Users/${uid}/Configuration" >/dev/null || true
    done
    rm -f "$marque_vo"
  fi
  # Piste audio française par défaut : sans ce réglage, Jellyfin joue la piste marquée « par défaut » dans le fichier,
  # souvent l'anglais sur un Blu-ray multilingue, même quand la VF est présente. Langue préférée = français et
  # « Lire la piste audio par défaut » décoché (sinon le marquage du fichier l'emporte). Une seule fois par compte
  # (noté) : un compte repassé ensuite en VO à la main garde son choix. Sans piste française, Jellyfin garde la VO.
  local marque_audio="${BASE_DIR}/jellyfin/.audio-francais" na=0
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  for uid in $(jq -r '.[]?.Id' <<<"$users"); do
    grep -qxF "$uid" "$marque_audio" 2>/dev/null && continue
    cfg_u=$(jq -c --arg u "$uid" '.[] | select(.Id==$u) | .Configuration' <<<"$users")
    if [[ -n "$(jq -r '.AudioLanguagePreference // ""' <<<"$cfg_u")" ]]; then
      echo "$uid" >> "$marque_audio"; continue   # langue déjà choisie à la main : on n'y touche pas
    fi
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c --arg l "$L_ISO3" '.AudioLanguagePreference=$l | .PlayDefaultAudioTrack=false' <<<"$cfg_u")" \
      "${JF}/Users/${uid}/Configuration" >/dev/null && { echo "$uid" >> "$marque_audio"; na=$((na+1)); } \
      || warn "Jellyfin: piste audio française non réglée pour un compte."
  done
  (( na )) && log "Jellyfin : piste audio française par défaut pour ${na} compte(s)."
  # Avatar des profils de la famille (tous les comptes sauf les administrateurs) plutôt que la silhouette grise : le
  # dessin de la galerie choisi pour un profil préparé (FAMILLE_MEMBRES « Nom:type:dessin »), sinon un dessin tiré d'après
  # le nom (toujours le même) ; galerie absente : le logo ArrMada. Posé sur un compte sans image (une seule fois : noté)
  # ou qui a encore le logo des versions d'avant (même fichier, octet pour octet) ; le dessin choisi pour un profil
  # préparé est reposé quand on le change. Tout autre avatar (page Réglages, Le Pont, Jellyfin) est gardé.
  # Jellyfin attend l'image en base64.
  local marque_avatar="${BASE_DIR}/jellyfin/.avatar-logo" marque_choix="${BASE_DIR}/jellyfin/.avatar-choisi" nv=0
  local logo_png="${BASE_DIR}/homer/icons/pwa-512x512.png" galerie="${BASE_DIR}/appareils/app/avatars" _av_nom _av_id _av_png _poser
  for uid in $(jq -r '.[]? | select(.Policy.IsAdministrator != true) | .Id' <<<"$users"); do
    _av_nom=$(jq -r --arg u "$uid" '.[] | select(.Id==$u) | .Name | ascii_downcase' <<<"$users")
    _av_id=${MEMBRE_AVATAR[$_av_nom]:-} _poser=""
    if [[ -n "$_av_id" ]]; then
      grep -qxF "$uid $_av_id" "$marque_choix" 2>/dev/null || _poser=choisi
    elif [[ -z "$(jq -r --arg u "$uid" '.[] | select(.Id==$u) | .PrimaryImageTag // ""' <<<"$users")" ]]; then
      grep -qxF "$uid" "$marque_avatar" 2>/dev/null || _poser=neuf
    elif [[ -s "$logo_png" ]] && cmp -s <(curl -sf -m 20 -H "$A" "${JF}/Users/${uid}/Images/Primary" 2>/dev/null) "$logo_png"; then
      _poser=logo
    fi
    [[ -n "$_poser" ]] || continue
    if [[ -z "$_av_id" && -f "${galerie}/catalogue.json" ]]; then
      _av_id=$(python3 -I -c 'import hashlib, json, sys
ids = [a for c in json.load(open(sys.argv[1], encoding="utf-8")) for a in c["avatars"]]
print(ids[int(hashlib.sha256(sys.argv[2].encode()).hexdigest(), 16) % len(ids)])' "${galerie}/catalogue.json" "$_av_nom" 2>/dev/null || true)
    fi
    _av_png=""
    if [[ -n "$_av_id" && -f "${galerie}/${_av_id}.svg" ]] && command -v rsvg-convert >/dev/null \
      && rsvg-convert -w 512 -h 512 "${galerie}/${_av_id}.svg" -o "${BASE_DIR}/jellyfin/.avatar.png" 2>/dev/null; then
      _av_png="${BASE_DIR}/jellyfin/.avatar.png"
    elif [[ "$_poser" == neuf && -s "$logo_png" ]]; then
      _av_png="$logo_png"
    fi
    [[ -n "$_av_png" ]] || continue
    base64 -w0 "$_av_png" | curl -sf -m 60 -X POST -H "$A" -H "Content-Type: image/png" --data-binary @- \
      "${JF}/UserImage?userId=${uid}" >/dev/null || { warn "Jellyfin: avatar non posé pour un compte."; continue; }
    nv=$((nv+1))
    grep -qxF "$uid" "$marque_avatar" 2>/dev/null || echo "$uid" >> "$marque_avatar"
    if [[ "$_poser" == choisi ]]; then
      { grep -v "^${uid} " "$marque_choix" 2>/dev/null || true; echo "$uid $_av_id"; } > "${marque_choix}.tmp" && mv -f "${marque_choix}.tmp" "$marque_choix"
    fi
  done
  rm -f "${BASE_DIR}/jellyfin/.avatar.png"
  (( nv )) && log "Jellyfin : avatar posé pour ${nv} compte(s) (dessins de la galerie)."
  # Accueil de Jellyfin : rangées dans l'ordre Mes médias, Continuer, À suivre, ajouts récents (Films puis Séries) et la
  # TV en direct en dernier (par défaut, Jellyfin la place avant les ajouts récents). Seulement pour un compte qui n'a pas
  # déjà son propre ordre (réglé à la main dans Paramètres > Accueil : il est gardé).
  local accueil='{"homesection0":"smalllibrarytiles","homesection1":"resume","homesection2":"nextup","homesection3":"latestmedia","homesection4":"livetv","homesection5":"resumeaudio","homesection6":"resumebook","homesection7":"none","homesection8":"none","homesection9":"none"}' prefs n=0
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  for uid in $(jq -r '.[]?.Id' <<<"$users"); do
    prefs=$(curl -sf -m 60 -H "$A" "${JF}/DisplayPreferences/usersettings?userId=${uid}&client=emby") || continue
    jq -e '.CustomPrefs.homesection0 // empty' <<<"$prefs" >/dev/null 2>&1 && continue
    curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$(jq -c --argjson o "$accueil" '.CustomPrefs = ((.CustomPrefs // {}) + $o)' <<<"$prefs")" \
      "${JF}/DisplayPreferences/usersettings?userId=${uid}&client=emby" >/dev/null && n=$((n+1))
  done
  (( n )) && log "Jellyfin : accueil rangé (films et séries récents, puis la TV en direct) pour ${n} compte(s)."
  # Version légère : pas de transcodage VIDÉO (un vieux processeur sature, et sur le réseau de la maison la bande
  # passante ne manque pas : le fichier est lu tel quel). Gardés : le transcodage audio (peu coûteux, indispensable
  # quand le navigateur ne lit pas le son DTS/AC3) et le remuxage (changement d'enveloppe MKV → MP4, presque gratuit).
  # Appliqué à tous les comptes ; ceux qu'on a coupés sont notés et retrouvent le transcodage en version complète
  # (un réglage fait à la main sur un autre compte n'est jamais touché).
  local marque="${BASE_DIR}/jellyfin/.sans-transcodage-video" ids
  users=$(curl -sf -m 60 -H "$A" "${JF}/Users") || users="[]"
  if [[ "$LIGHT" == true ]]; then
    ids=$(jq -r '.[]? | select(.Policy.EnableVideoPlaybackTranscoding != false) | .Id' <<<"$users")
    for uid in $ids; do
      pol=$(jq -c --arg u "$uid" '.[] | select(.Id==$u) | .Policy | .EnableVideoPlaybackTranscoding=false | .EnablePlaybackRemuxing=true' <<<"$users")
      curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$pol" "${JF}/Users/${uid}/Policy" >/dev/null && echo "$uid" >> "$marque" \
        || warn "Jellyfin: transcodage vidéo non coupé pour un compte."
    done
    [[ -n "$ids" ]] && log "Jellyfin (version légère) : transcodage vidéo coupé ($(wc -w <<<"$ids") compte(s)) ; les vidéos sont lues telles quelles."
  elif [[ -s "$marque" ]]; then
    for uid in $(sort -u "$marque"); do
      pol=$(jq -c --arg u "$uid" '.[]? | select(.Id==$u) | .Policy | .EnableVideoPlaybackTranscoding=true' <<<"$users")
      [[ -n "$pol" ]] && { curl -sf -m 60 -X POST -H "$A" -H "$CT" -d "$pol" "${JF}/Users/${uid}/Policy" >/dev/null || true; }
    done
    rm -f "$marque"; log "Jellyfin (version complète) : transcodage vidéo rétabli sur les comptes où la version légère l'avait coupé."
  fi
  (( jf_ok == 1 )) && log "Jellyfin : admin + profils (${JELLYFIN_PROFILES}) + bibliothèques configurés." \
    || warn "Jellyfin : configuration incomplète (voir les lignes ci-dessus) — relancer le script est sans risque."
  return 0
}

step "Configuration de Jellyfin (profils sans mot de passe, bibliothèques, transcodage matériel)..."
# Dossiers du NAS : conteneurs redémarrés s'ils ne voient pas encore un montage (ajouté depuis leur démarrage), avant
# que Jellyfin ne les ajoute à ses bibliothèques ; premiers livres copiés vers le dossier d'import de Calibre-Web.
# Lancé même sans NAS : un dossier tout juste retiré est ainsi lâché aussi par les conteneurs.
# Stockage réuni : un conteneur qui verrait encore le disque du serveur seul (démarré avant le pool) est redémarré.
while IFS= read -r _l; do [[ -n "$_l" ]] && log "  ${_l#\[arrmada-stockage\] }"; done < <(/usr/local/sbin/arrmada-stockage actualiser forcer 2>&1)
while IFS= read -r _l; do [[ -n "$_l" ]] && log "  ${_l#\[arrmada-nas\] }"; done < <(/usr/local/sbin/arrmada-nas 2>&1)
for _t in films series musique livres; do
  _v="NAS_${_t^^}"; [[ -n "${!_v}" ]] || continue
  case $_t in musique) _p="${MEDIA_ROOT}/musique/NAS" ;; *) _p="${MEDIA_ROOT}/nas/${_t}" ;; esac
  findmnt -rn --mountpoint "$_p" >/dev/null || warn "NAS : dossier ${_t} (${!_v}) injoignable — NAS éteint, adresse ou identifiants ? État : arrmada-nas etat"
done
jellyfin_provision

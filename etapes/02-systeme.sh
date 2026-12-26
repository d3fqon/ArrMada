# shellcheck shell=bash
# ArrMada — 1. Système et environnement.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 1. SYSTÈME & ENVIRONNEMENT
###############################################################################
# Sans téléchargements (TELECHARGEMENTS=false) : tout ce qui vit de la chaîne torrent est coupé ici, une fois pour toutes ;
# le reste du script suit ces interrupteurs (films à succès, découvertes, sous-titres Bazarr, ménage par Radarr, débit…).
if [[ "$DL" != true ]]; then
  AUTO_DOWNLOAD=false BLOCKBUSTERS_ENABLED=false DECOUVERTES=false SOURDS_MALENTENDANTS=false CLEANUP_ENABLED=false
  SERIES_VO_SECOURS=false SERIES_POPULAIRES=false
  DEBIT_PRIORITE=false VPN_DEBIT_MINI=0 LIDARR_ARTISTS="" BINDERY_AUTEURS=""
fi
# Bazarr (sous-titres) : mode sourds et malentendants, ou séries passées en VO sous-titrée (SERIES_VO_SECOURS)
BAZARR_ACTIF=false
[[ "$SOURDS_MALENTENDANTS" == true || "$SERIES_VO_SECOURS" == true ]] && BAZARR_ACTIF=true
# Whisper (WHISPER) : dernier recours de Bazarr, selon la machine (mêmes mesures que pour AudioMuse)
WHISPER_ACTIF=false WHISPER_RAISON=""
if [[ "$BAZARR_ACTIF" != true ]]; then WHISPER_RAISON="sans objet (ni mode sourds et malentendants, ni Bazarr)"
else
  case "${WHISPER,,}" in
    true)  WHISPER_ACTIF=true; WHISPER_RAISON="forcé (WHISPER=true)" ;;
    false) WHISPER_RAISON="désactivé (WHISPER=false)" ;;
    *)     _wh_manque=()
           [[ "$SOURDS_MALENTENDANTS" == true ]] || _wh_manque+=("mode sourds et malentendants éteint")
           [[ "$_am_avx2" == true ]] || _wh_manque+=("processeur sans AVX2")
           _wh_mem=11500000; [[ "$AUDIOMUSE_ACTIF" == true ]] && _wh_mem=15500000
           (( ${_am_mem_kb:-0} >= _wh_mem )) || _wh_manque+=("$(( ${_am_mem_kb:-0} / 1000000 )) Go de mémoire sur $(( (_wh_mem + 500000) / 1000000 ))")
           (( _am_coeurs >= 4 )) || _wh_manque+=("${_am_coeurs} cœurs sur 4")
           [[ "$LIGHT" != true ]] || _wh_manque+=("version légère")
           if (( ${#_wh_manque[@]} == 0 )); then WHISPER_ACTIF=true; WHISPER_RAISON="machine assez puissante"
           else WHISPER_RAISON="$( [[ "$SOURDS_MALENTENDANTS" == true ]] && echo "machine trop juste : " || echo "non installé : " )$(IFS=,; echo "${_wh_manque[*]}" | sed 's/,/, /g')"; fi ;;
  esac
fi
case "$WHISPER_MODELE" in
  base|small|medium) ;;
  *) if (( _am_coeurs >= 8 && ${_am_mem_kb:-0} >= 15500000 )); then WHISPER_MODELE=medium; else WHISPER_MODELE=small; fi ;;
esac
WHISPER_CPUS=$(( _am_coeurs > 4 ? _am_coeurs - 2 : (_am_coeurs > 2 ? _am_coeurs - 1 : 1) ))   # des cœurs restent libres pour la lecture
[[ "$PLEX" != non && "$PLEX_ACTIF" != true ]] && warn "Plex non installé : la version légère n'a pas assez de mémoire (Jellyfin reste là)."
[[ "$INTERFACE" != sans && "$LIGHT" != true && "$PONT_ACTIF" != true ]] && warn "Le Pont non installé : dossier pont/ introuvable à côté du script (${SCRIPT_DIR})."
[[ "$AIRSONIC" != non && "$AIRSONIC_ACTIF" != true ]] && warn "Airsonic-Advanced non installé : la version légère n'a pas assez de mémoire (Navidrome reste là)."
# Partage et ratio : valeurs hors bornes ramenées aux valeurs par défaut ; cross-seed et autobrr (auto) seulement avec
# au moins un tracker privé renseigné.
[[ "$PARTAGE_PRIVE_JOURS" =~ ^[1-9][0-9]{0,2}$ ]] || PARTAGE_PRIVE_JOURS=14
[[ "$PARTAGE_PRIVE_JOURS_MAX" == 0 ]] || { [[ "$PARTAGE_PRIVE_JOURS_MAX" =~ ^[1-9][0-9]{0,2}$ ]] && (( PARTAGE_PRIVE_JOURS_MAX >= PARTAGE_PRIVE_JOURS )); } || PARTAGE_PRIVE_JOURS_MAX=$(( PARTAGE_PRIVE_JOURS > 30 ? PARTAGE_PRIVE_JOURS : 30 ))
[[ "$PARTAGE_PRIVE_RATIO" =~ ^[0-9]{1,2}(\.[0-9]{1,2})?$ ]] || PARTAGE_PRIVE_RATIO=2
for _v in FREELEECH_GO:50 FREELEECH_PAR_JOUR:4 FREELEECH_TAILLE_MAX:15 RATIO_GARDE_ABANDON_H:12; do
  _n=${_v%%:*}; [[ "${!_n}" =~ ^[1-9][0-9]{0,4}$ ]] || printf -v "$_n" '%s' "${_v#*:}"
done
[[ "$RATIO_GARDE_REPRISE_H" =~ ^[0-9]{1,3}$ ]] || RATIO_GARDE_REPRISE_H=24
[[ "$PARTAGE_ARCHIVE_GO" =~ ^[0-9]{1,6}$ ]] || PARTAGE_ARCHIVE_GO=0
PARTAGE_PRIORITAIRES=$(tr 'A-Z' 'a-z' <<<"$PARTAGE_PRIORITAIRES" | tr -c 'a-z0-9.,-' ',' | tr -s ',' | sed 's/^,//; s/,$//')
_prive=false; [[ -n "$C411_API_KEY" ]] && _prive=true
while IFS='|' read -r _ _v _; do [[ -n "$_v" && -n "${!_v-}" ]] && _prive=true; done <<<"$TRACKERS_PRIVES"
# Trackers renseignés (C411 compris) : nom Prowlarr -> leur ligne de TRACKERS_REGLES
tracker_renseigne() {   # $1 = nom Prowlarr
  local n v
  [[ "$1" == C411 ]] && { [[ -n "$C411_API_KEY" ]]; return; }
  while IFS='|' read -r n v _; do [[ "$n" == "$1" ]] && { [[ -n "${!v-}" ]]; return; }; done <<<"$TRACKERS_PRIVES"
  return 1
}
tracker_perso() {   # $1 = nom Prowlarr, $2 = 1 (jours) | 2 (ratio) | 3 (sans fin) : valeur réglée à la main (TRACKERS_PERSO)
  local e n=${1% (API)}
  n=${n// /_}
  e=$(tr ',' '\n' <<<"$TRACKERS_PERSO" | awk -F= -v n="$n" '$1 == n {print $2; exit}')
  cut -d/ -f"$2" <<<"$e"
}
tracker_jours() {   # $1 = nom Prowlarr : partage minimum appliqué (le réglé à la main, sinon le commun ; jamais sous la règle du site)
  local j b; j=$(awk -F'|' -v n="$1" '$1 == n {print $3}' <<<"$TRACKERS_REGLES"); b=$(tracker_perso "$1" 1)
  [[ "$b" =~ ^[0-9]+$ ]] && (( b > 0 )) || b=$PARTAGE_PRIVE_JOURS
  [[ "$j" =~ ^[0-9]+$ ]] && (( j > b )) && echo "$j" || echo "$b"
}
tracker_ratio() {   # $1 = nom Prowlarr : ratio visé après le partage minimum
  local r; r=$(tracker_perso "$1" 2)
  [[ "$r" =~ ^[0-9]{1,2}(\.[0-9])?$ && "$r" != 0 ]] && echo "$r" || echo "$PARTAGE_PRIVE_RATIO"
}
tracker_permanent() {   # $1 = nom Prowlarr, $2 = colonne bonus (zen|oui|non) : partage sans fin en bibliothèque ?
  case "$(tracker_perso "$1" 3)" in oui) return 0 ;; non) return 1 ;; esac
  [[ ( "$2" == zen && "$C411_ZEN_ACTIF" == true ) || ( "$2" == oui && "$PARTAGE_BONUS_ACTIF" == true ) ]]
}
_bonus=false
while IFS='|' read -r _n _ _ _ _ _b; do [[ "$_b" == oui ]] && tracker_renseigne "$_n" && _bonus=true; done <<<"$TRACKERS_REGLES"
CROSS_SEED_ACTIF=false FREELEECH_ACTIF=false RATIO_GARDE_ACTIF=false C411_ZEN_ACTIF=false PARTAGE_BONUS_ACTIF=false
if [[ "$DL" == true ]]; then
  [[ "$PARTAGE_BONUS" == true || ( "$PARTAGE_BONUS" == auto && "$_bonus" == true ) ]] && PARTAGE_BONUS_ACTIF=true
  [[ "$RATIO_GARDE" == true || ( "$RATIO_GARDE" == auto && "$_prive" == true ) ]] && RATIO_GARDE_ACTIF=true
  [[ "$C411_ZEN" == true || ( "$C411_ZEN" == auto && -n "$C411_API_KEY" ) ]] && C411_ZEN_ACTIF=true
  [[ "$CROSS_SEED" == true || ( "$CROSS_SEED" == auto && "$_prive" == true ) ]] && CROSS_SEED_ACTIF=true
  [[ "$FREELEECH" == true || ( "$FREELEECH" == auto && "$_prive" == true ) ]] && FREELEECH_ACTIF=true
fi
ARR_PROFILE_VO="ArrMada VO"
# Préflight : identifiants du VPN. Sans eux, le VPN échoue en boucle et rien ne se télécharge.
# Un .ovpn perso SANS "auth-user-pass" s'authentifie par certificat (cas KeepSolid) : identifiants VPN inutiles.
_vpn_needs_login=1
if [[ "$VPN_PROVIDER" == "vpn unlimited" || "$VPN_PROVIDER" == "custom" ]] && [[ -s "$BASE_DIR/gluetun/custom.ovpn" ]] && ! grep -q '^[[:space:]]*auth-user-pass' "$BASE_DIR/gluetun/custom.ovpn"; then _vpn_needs_login=0; fi
_vpn_manque=""
for _v in VPN_USER VPN_PASSWORD; do
  [[ "$_vpn_needs_login" == 0 || "$DL" != true ]] && continue   # sans téléchargements (TELECHARGEMENTS=false) : pas de VPN
  [[ "${!_v}" == "CHANGEME" || -z "${!_v}" ]] && _vpn_manque+=" ${_v}"
done

# Les trois logos d'ArrMada, écrits dans le dossier $1 (icônes de Homer, aperçus de l'assistant) :
#   logo.svg         : la cassette et les tibias, fixes (vectorisation fidèle de l'ancien logo image, style « Jolly
#                      Roger ») : favicon, icônes d'appli, page de connexion, et bandeau si HOMER_LOGO=fixe ;
#   logo-anime.webp  : le pavillon qui flotte au vent, image animée calculée d'avance (48 images, 2,4 s en boucle,
#                      132 px de large) : presque rien pour le processeur. Fabriquée par
#                      ArrMada_Documentation_outils/fabriquer_logo_webp.py (numpy, Pillow), rangée dans outils/logos/ ;
#   logo-anime.svg   : le même drapeau en SVG animé (60 bandes qui suivent la vague), fabriqué par le même outil :
#                      net à toute taille, mais le navigateur recalcule chaque image (~60 % d'un cœur sans carte graphique).
# Les trois sont rangés tels quels dans outils/logos/ : rien n'est calculé à l'installation.
ecrire_logos() {
  local dir=$1
  mkdir -p "$dir"
  cat "${SCRIPT_DIR}/outils/logos/logo.svg" > "${dir}/logo.svg"
  cp -f "${SCRIPT_DIR}/outils/logos/logo-anime.webp" "${dir}/logo-anime.webp"
  cat "${SCRIPT_DIR}/outils/logos/logo-anime.svg" > "${dir}/logo-anime.svg"
  return 0
}

# Assistant de premier lancement : sur une machine neuve, une page web temporaire (http://<adresse du serveur>/, affichée
# ici) pose les questions essentielles (VPN, famille, options ; le mot de passe du capitaine est inventé), écrit
# /etc/arrmada/reglages.conf (le même fichier que la page Réglages) puis le script repart de zéro avec ces réglages.
# ARRMADA_ASSISTANT=non : jamais d'assistant (installation automatisée : remplir reglages.conf avant) ;
# ARRMADA_ASSISTANT=oui : assistant même si tout est déjà renseigné (refaire les premiers réglages).
# Easter egg de l'assistant : cocher les téléchargements (le VPN) joue « Hoist the Colours » (Pirates des Caraïbes,
# « Hissons nos couleurs » en français) dans la langue de l'équipage. Les pistes sont téléchargées ici en tâche de fond
# avec yt-dlp (le moteur de MeTube, qui n'existe pas encore sur une machine neuve), une fois pour toutes : lues ensuite
# par l'assistant lui-même, sans YouTube ni publicité. Rien ne bloque si YouTube ou GitHub ne répondent pas. Le temps de
# l'assistant seulement : pistes et yt-dlp sont effacés dès qu'il se termine (rien n'est gardé sur le serveur).
declare -A ABORDAGE_YT=([fr]=FXXUVW1x8mU [en]=ecRcT6TPuCs [de]=3Zf629oZARw [es]=vmjwR1mP23M [it]=VEMTu-FQAN0 [pt-BR]=pDxUtOJqtbY)
abordage_telecharger() {   # $1 = langue à télécharger en premier
  local d=/run/arrmada-abordage l x deja
  install -d -m 755 -o nobody -g nogroup "$d" 2>/dev/null || return 0
  # yt-dlp à jour (YouTube change souvent : celui de Debian prend vite du retard), rafraîchi au bout d'un mois
  if [[ ! -s "${d}/yt-dlp" ]] || [[ -n "$(find "${d}/yt-dlp" -mtime +30 2>/dev/null)" ]]; then
    # vérifié contre la liste d'empreintes de la même version (fichier tronqué ou abîmé en route : jamais lancé)
    curl -fsSL --retry 2 --max-time 120 -o "${d}/yt-dlp.tmp" https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp \
      && curl -fsSL --retry 2 --max-time 30 -o "${d}/yt-dlp.sums" https://github.com/yt-dlp/yt-dlp/releases/latest/download/SHA2-256SUMS \
      && [[ "$(awk '$2 == "yt-dlp" {print $1; exit}' "${d}/yt-dlp.sums")" == "$(sha256sum "${d}/yt-dlp.tmp" | cut -d' ' -f1)" ]] \
      && mv -f "${d}/yt-dlp.tmp" "${d}/yt-dlp" || rm -f "${d}/yt-dlp.tmp"
    rm -f "${d}/yt-dlp.sums"
  fi
  [[ -s "${d}/yt-dlp" ]] || return 0
  for l in "$1" fr en de es it pt-BR; do
    [[ -n "${ABORDAGE_YT[$l]:-}" ]] || continue
    deja=false; for x in m4a webm opus mp3; do [[ -s "${d}/${l}.${x}" ]] && deja=true; done
    [[ "$deja" == true ]] && continue
    # sans les droits de root : yt-dlp n'écrit que dans ce dossier
    timeout 300 setpriv --reuid=nobody --regid=nogroup --clear-groups -- env HOME="$d" python3 -I "${d}/yt-dlp" -q --no-warnings \
      --no-playlist --no-cache-dir -f 'bestaudio[ext=m4a]/bestaudio' --max-filesize 25M -o "${d}/${l}.%(ext)s" \
      "https://www.youtube.com/watch?v=${ABORDAGE_YT[$l]}" >/dev/null 2>&1 || true
  done
}

# arrmada-adresse : état de l'adresse du serveur, adresse fixe conseillée, passage en adresse fixe ou retour au DHCP.
# Écrit tôt : l'assistant de premier lancement s'en sert déjà.
ecrire_arrmada_adresse() {
  cat "${SCRIPT_DIR}/outils/sbin/arrmada-adresse" > /usr/local/sbin/arrmada-adresse
  sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|" /usr/local/sbin/arrmada-adresse
  chmod 755 /usr/local/sbin/arrmada-adresse
}
# État de l'adresse pour l'assistant et la page Réglages (JSON) ; « permis » faux : rien à proposer
etat_adresse_json() {
  if [[ "$ADRESSE_PERMISE" == true ]]; then
    /usr/local/sbin/arrmada-adresse etat 2>/dev/null | jq -c '. + {permis: true}' 2>/dev/null || echo '{"permis": true}'
  else echo '{"permis": false}'; fi
}

# QR code dessiné dans la page (assistant, page Réglages) : abonnement ntfy d'un coup d'appareil photo, même quand
# le sujet change sous les doigts. Posé à la place de la ligne /*@QR_JS@*/ de chaque page.
QR_JS=$(<"${SCRIPT_DIR}/outils/web/qr.js")
# Icônes dessinées, communes à l'assistant et à la page Réglages (posées à la place de la ligne /*@ICONES_JS@*/) :
# thème de chaque navire de la flotte, drapeaux des langues (les drapeaux en emoji ne s'affichent pas sous Windows),
# copyleft (œuvres libres) et copyright (œuvres protégées). Dessins simples, sans personnage : ni Dark Vador ni
# Albator (créations protégées), seulement le thème.
ICONES_JS=$(<"${SCRIPT_DIR}/outils/web/icones.js")
inserer_icones_js() { sed -i -e '/^\/\*@ICONES_JS@\*\/$/{r /dev/stdin' -e 'd}' "$1" <<<"$ICONES_JS"; }
inserer_qr_js() { sed -i -e '/^\/\*@QR_JS@\*\/$/{r /dev/stdin' -e 'd}' "$1" <<<"$QR_JS"; }

assistant_premier_lancement() {
  local dir=/run/arrmada-assistant port=80 ip k v rc
  # Machine neuve (image « cloud » de Debian, installation minimale) : ni Python ni jq ne sont garantis.
  if ! command -v python3 >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1 || ! command -v ping >/dev/null 2>&1; then
    log "Assistant : installation de Python, jq et ping…"; paquets_index && paquets_installer python3 jq iputils-ping >/dev/null
  fi
  rm -rf "$dir"; install -d -m 700 "$dir"
  printf '%s\n' "$REGLAGES_SCHEMA" > "${dir}/schema.json"
  printf '%s\n' "$REGLAGES_EN" > "${dir}/en.json"   # page en anglais : mêmes traductions que la page Réglages
  ecrire_logos "${dir}/logos"   # aperçus du logo de l'accueil
  [[ -d "${SCRIPT_DIR}/avatars" ]] && cp -R "${SCRIPT_DIR}/avatars" "${dir}/avatars"   # galerie des avatars (profils préparés)
  ecrire_arrmada_adresse; etat_adresse_json > "${dir}/reseau.json"   # étape « L'adresse du navire »
  # Étape « Le cap » : nom du navire (listes de la flotte ; tiré = nom au hasard, retiré si la langue change)
  { printf '%s\n' "${NAVIRES_FR[@]}" | jq -R 'split("|")' | jq -s .
    printf '%s\n' "${NAVIRES_EN[@]}" | jq -R 'split("|")' | jq -s .
  } | jq -s --argjson tire "$([[ "$(cat /etc/arrmada/navire-tire 2>/dev/null)" == "$NODE_NAME" ]] && echo true || echo false)" \
      '{fr: .[0], autres: .[1], tire: $tire}' > "${dir}/navires.json"
  cat "${SCRIPT_DIR}/outils/assistant/assistant.py" > "${dir}/assistant.py"
  cat "${SCRIPT_DIR}/outils/assistant/assistant.html" > "${dir}/assistant.html"
  inserer_qr_js "${dir}/assistant.html"
  inserer_icones_js "${dir}/assistant.html"
  # textes allemands, espagnols, italiens et portugais de l'assistant
  sed -i -e '/^\/\*@ASSISTANT_TR@\*\/$/{r '"${SCRIPT_DIR}/outils/assistant/traductions.js" -e 'd}' "${dir}/assistant.html"
  # Valeurs proposées : celles du script (ou déjà enregistrées) ; un secret n'est jamais renvoyé, seulement « déjà là »
  for k in LANGUE VPN_PROVIDER VPN_USER VPN_PASSWORD JELLYFIN_PROFILES FAMILLE_MEMBRES SOURDS_MALENTENDANTS SOURDS_PROFILS_JELLYFIN \
           OPENSUBTITLES_USER OPENSUBTITLES_PASSWORD WEATHER_CITY HOMER_LOGO ALERTES_NTFY CAPITAINE_EMAIL SMTP_SERVEUR \
           SMTP_COMPTE SMTP_MOT_DE_PASSE PLEX AIRSONIC AUTO_DOWNLOAD BLOCKBUSTERS_ENABLED BLOCKBUSTERS_MIN_VOTES BLOCKBUSTERS_MIN_RATING LIDARR_ARTISTS BINDERY_AUTEURS PONT_LIVRES PONT_MUSIQUE \
           DEMO_MODE CATALOGUE_LIBRE TELECHARGEMENTS LIGHT_MODE TAILSCALE_ENABLED TAILSCALE_AUTHKEY ADRESSAGE_IP IP_FIXE AVERT_IP_VU; do
    v=${!k-}; [[ "$v" == CHANGEME ]] && v=""
    [[ "$k" == LANGUE && -z "${REGLAGES_SOURCE[LANGUE]:-}" ]] && v="?${v}"   # jamais choisie : suivre le navigateur
    printf '%s\t%s\n' "$k" "$v"
  done | python3 -I -c '
import json, sys
schema = {o["cle"]: o for g in json.load(open(sys.argv[1], encoding="utf-8")) for o in g["options"]}
out = {}
for l in sys.stdin.read().splitlines():
    k, _, v = l.partition("\t")
    if k == "LANGUE" and v.startswith("?"): out[k] = {"v": v[1:], "defaut": True}; continue
    out[k] = {"v": "", "deja": v != ""} if schema.get(k, {}).get("type") == "secret" else {"v": v}
json.dump(out, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False)' "${dir}/schema.json" "${dir}/valeurs.json"
  ss -Hltn 'sport = :80' 2>/dev/null | grep -q . && port=8099   # port 80 déjà pris : un autre port
  ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "src") {print $(i + 1); exit}}' || true)
  [[ -n "$ip" ]] || ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  local url="http://${ip:-<adresse-du-serveur>}/"
  [[ $port == 80 ]] || url="http://${ip:-<adresse-du-serveur>}:${port}/"
  echo
  echo -e "\e[1;36m  ╔══════════════════════════════════════════════════════════════════╗\e[0m"
  echo -e "\e[1;36m  ║\e[0m  🏴‍☠️  \e[1mPremier lancement d'ArrMada : l'assistant vous attend\e[0m       \e[1;36m║\e[0m"
  echo -e "\e[1;36m  ╚══════════════════════════════════════════════════════════════════╝\e[0m"
  echo -e "   Depuis un ordinateur ou un téléphone de la maison, ouvrez :"
  echo -e "      \e[1;32m${url}\e[0m"
  echo -e "   L'installation démarre toute seule dès la dernière étape validée."
  echo -e "   Sans navigateur : Ctrl+C, puis créer ${REGLAGES_CONF} (une ligne LANGUE=fr suffit : œuvres libres seules ;"
  echo -e "   torrents : TELECHARGEMENTS=true, VPN_USER=… et VPN_PASSWORD=…, une ligne chacun) et relancer. Liste des réglages : manuel du capitaine, 4.10."
  echo -e "   \e[2mEnglish: open the address above from a computer or phone at home (language list at the top right).\e[0m"
  echo
  # Reprise d'un navire (facultatif) : sauvegardes ArrMada (dépôt .arrmada-sauvegarde) sur les disques USB branchés,
  # montés en lecture seule le temps de l'assistant ; ou celle du disque du serveur (assistant relancé à la main).
  local depots="[]" _dev _fs _mp _n=0
  mkdir -p /run/arrmada-import
  while IFS=$'\t' read -r _dev _fs _mp; do
    case "$_fs" in ext2|ext3|ext4|xfs|btrfs|exfat|vfat|ntfs|ntfs3) ;; *) continue ;; esac
    if [[ -z "$_mp" ]]; then
      _n=$((_n + 1)); _mp="/run/arrmada-import/d${_n}"; mkdir -p "$_mp"
      mount -o ro,nosuid,nodev,noexec "$_dev" "$_mp" 2>/dev/null || { rmdir "$_mp"; continue; }
    fi
    if [[ -f "${_mp}/.arrmada-sauvegarde/config" ]]; then
      depots=$(jq -c --arg c "${_mp}/.arrmada-sauvegarde" --arg d "disque USB ${_dev##*/}" '. + [{chemin: $c, disque: $d}]' <<<"$depots")
    elif [[ "$_mp" == /run/arrmada-import/* ]]; then umount "$_mp" 2>/dev/null; rmdir "$_mp" 2>/dev/null; fi
  done < <(lsblk -J -p -o NAME,FSTYPE,HOTPLUG,MOUNTPOINT 2>/dev/null | jq -r '.. | objects | select(.fstype != null and (.hotplug == true or .hotplug == "1")) | [.name, .fstype, (.mountpoint // "")] | @tsv')
  [[ -f /var/backups/arrmada/depot/config ]] && depots=$(jq -c '. + [{chemin: "/var/backups/arrmada/depot", disque: "disque du serveur"}]' <<<"$depots")
  if [[ "$depots" != "[]" ]] && ! command -v restic >/dev/null 2>&1; then
    log "Assistant : sauvegarde ArrMada trouvée, installation de restic pour pouvoir la reprendre…"; paquets_installer restic >/dev/null 2>&1 || warn "Assistant : restic non installé (réseau ?) — la sauvegarde trouvée ne pourra pas être reprise d'ici."
  fi
  command -v restic >/dev/null 2>&1 || depots="[]"
  jq -n --argjson d "$depots" --arg s "$SCRIPT_DIR" --argjson neuf "$([[ -f "${BASE_DIR}/.env.generated" ]] && echo false || echo true)" \
    '{depots: $d, script_dir: $s, neuf: $neuf}' > "${dir}/import.json"
  [[ "$depots" != "[]" ]] && log "Assistant : $(jq length <<<"$depots") sauvegarde(s) ArrMada trouvée(s), proposée(s) en page d'accueil de l'assistant."
  setsid bash -c "$(declare -p ABORDAGE_YT; declare -f abordage_telecharger); abordage_telecharger $( [[ "${LANGUE:-fr}" =~ ^(fr|en|de|es|it|pt-BR)$ ]] && echo "${LANGUE:-fr}" || echo fr )" </dev/null >/dev/null 2>&1 &
  local abordage_pid=$!
  rc=0; python3 -I "${dir}/assistant.py" "$dir" "$port" "$REGLAGES_CONF" "$NAVIRE_NOM" || rc=$?
  # Fin de l'assistant : la musique de l'abordage n'a plus rien à faire ici (téléchargement arrêté, pistes effacées)
  kill -- "-${abordage_pid}" 2>/dev/null || true
  rm -rf /run/arrmada-abordage
  for _mp in /run/arrmada-import/d*; do [[ -d "$_mp" ]] && { umount "$_mp" 2>/dev/null; rmdir "$_mp" 2>/dev/null; }; done
  if (( rc != 0 )); then
    rm -rf "$dir"
    die "Assistant interrompu : rien n'a été installé. Relancer le script pour le reprendre."
  fi
  grep -q '^restaure' "${dir}/fait" 2>/dev/null && log "Sauvegarde remise en place ($(cut -d' ' -f2- "${dir}/fait")) : l'installation repart avec elle."
  rm -rf "$dir"
  log "Premiers réglages enregistrés (${REGLAGES_CONF}) : l'installation démarre."
  # Le script repart de zéro pour que tout ce qui dépend des réglages (VPN, version légère…) soit recalculé.
  # Même processus (exec) : le verrou /run/arrmada-deploy.pid reste valable. Le mot de passe du capitaine n'est pas
  # demandé : inventé par le script (ADMIN_PASSWORD vide), il s'affiche dans le résumé final.
  exec env ARRMADA_ASSISTANT=non bash "${SCRIPT_DIR}/${SCRIPT_NAME}" "$@"
}
# Machine neuve (pas encore de .env.generated) : assistant si des identifiants VPN manquent ou si rien n'a encore été réglé
# (pas de reglages.conf : par défaut, œuvres libres seules, sans VPN, mais la langue et la famille restent à choisir).
if [[ "${ARRMADA_ASSISTANT:-}" == oui ]] || { [[ ( -n "$_vpn_manque" || ! -s "$REGLAGES_CONF" ) && "${ARRMADA_ASSISTANT:-}" != non && ! -f "${BASE_DIR}/.env.generated" ]]; }; then
  assistant_premier_lancement "$@"
fi
if [[ -n "$_vpn_manque" ]]; then
  die "Identifiants du VPN manquants (${_vpn_manque# }) : page Réglages, rubrique « VPN des téléchargements », ou lignes VPN_USER=… et VPN_PASSWORD=… dans ${REGLAGES_CONF}, puis relancer."
fi

# Peut contenir des mots de passe en clair : root écrit, TARGET_USER lit (comme .env.generated), personne d'autre.
{ chown "root:${TARGET_USER}" "$(readlink -f "$0")" && chmod 640 "$(readlink -f "$0")"; } 2>/dev/null || true
step "Mise à jour et installation des paquets système..."
paquets_index
paquets_installer podman podman-compose netavark aardvark-dns avahi-daemon uidmap slirp4netns \
  procps iproute2 dnsutils \
  fuse-overlayfs openssl jq curl sqlite3 dbus-user-session librsvg2-bin nftables arp-scan zram-tools unattended-upgrades smartmontools shellcheck \
  qrencode python3 iputils-ping wget >/dev/null
# Machine virtuelle : outils invités de l'hyperviseur, installés tout seuls (l'hôte voit l'adresse, arrête la VM
# proprement et fige le disque pendant ses sauvegardes). Un échec n'arrête rien.
_virt=$(systemd-detect-virt --vm 2>/dev/null) || _virt=""
_dnf=false; command -v apt-get >/dev/null 2>&1 || _dnf=true
case "$_virt" in
  kvm|qemu)  _invite=qemu-guest-agent _invite_svc=qemu-guest-agent ;;
  vmware)    _invite=open-vm-tools _invite_svc=$( [[ "$_dnf" == true ]] && echo vmtoolsd || echo open-vm-tools ) ;;
  oracle)    _invite=virtualbox-guest-utils _invite_svc=$( [[ "$_dnf" == true ]] && echo vboxservice || echo virtualbox-guest-utils ) ;;
  microsoft) _invite=hyperv-daemons _invite_svc="" ;;   # services lancés par udev, selon ce que l'hôte propose
  *)         _invite="" _invite_svc="" ;;
esac
if [[ -n "$_invite" ]]; then
  if ! paquet_present "$_invite"; then
    paquets_installer "$_invite" >/dev/null 2>&1 || true
    if paquet_present "$_invite"; then log "Machine virtuelle (${_virt}) : outils invités installés (${_invite})."
    else log "Machine virtuelle (${_virt}) : ${_invite} absent des dépôts de ce système, sans gravité (tout marche sans)."; _invite_svc=""; fi
  fi
  if [[ "$_invite" == qemu-guest-agent && ! -e /dev/virtio-ports/org.qemu.guest_agent.0 ]]; then
    # Le canal vient de l'hôte : sans lui, l'agent ne peut pas démarrer
    log "Machine virtuelle : agent QEMU prêt, mais pas activé sur l'hôte (Proxmox : VM > Options > QEMU Guest Agent, puis arrêter et rallumer la VM)."
  elif [[ -n "$_invite_svc" ]]; then
    systemctl enable "$_invite_svc" >/dev/null 2>&1 || true   # l'agent QEMU est lancé par udev : pas d'« enable » possible, sans gravité
    systemctl is-active -q "$_invite_svc" || systemctl start "$_invite_svc" >/dev/null 2>&1 || warn "Machine virtuelle : ${_invite_svc} ne démarre pas (sans gravité pour ArrMada)."
  fi
fi
ecrire_arrmada_appli
# Adresse du serveur (page Réglages, rubrique Réseau) : fixe, ou celle que prête la box. Avant le reste : Pi-hole,
# Tailscale et les adresses *.${SSO_DOMAIN} prennent l'adresse retenue ici. Sans coupure (voir arrmada-adresse).
ecrire_arrmada_adresse
ADRESSE_FIXE=""
if [[ "$ADRESSE_PERMISE" == true && "$ADRESSAGE_IP" == fixe ]]; then
  _cible=$IP_FIXE   # vide : celle déjà posée par ArrMada, sinon l'adresse conseillée
  [[ -n "$_cible" ]] || _cible=$(jq -r '"\(.ip)/\(.prefixe)"' /etc/arrmada/adresse-fixe.json 2>/dev/null) || _cible=""
  [[ -n "$_cible" ]] || _cible=$(/usr/local/sbin/arrmada-adresse etat 2>/dev/null | jq -r '.conseillee // empty') || _cible=""
  read -ra _dns <<<"$IP_DNS"
  _r=$(/usr/local/sbin/arrmada-adresse fixe "$_cible" "$IP_PASSERELLE" "${_dns[@]}" 2>&1) || true
  if [[ "$(jq -r '.ok // false' <<<"$_r" 2>/dev/null)" == true ]]; then
    ADRESSE_FIXE=$(jq -r .ip <<<"$_r")
    [[ "$(jq -r .change <<<"$_r")" == true ]] && log "Adresse du serveur : $(jq -r .message <<<"$_r")."
  else
    warn "Adresse fixe non changée : $(jq -r '.message // empty' <<<"$_r" 2>/dev/null || echo "$_r"). Rien n'a été touché."
    # L'adresse fixe déjà posée (s'il y en a une) reste celle du navire
    _ip=$(jq -r '.ip // empty' /etc/arrmada/adresse-fixe.json 2>/dev/null) || _ip=""
    [[ -n "$_ip" ]] && ip -4 -o addr show 2>/dev/null | grep -qF "inet ${_ip}/" && ADRESSE_FIXE=$_ip
  fi
elif [[ "$ADRESSE_PERMISE" == true && -f /etc/arrmada/adresse-fixe.json ]]; then
  _r=$(/usr/local/sbin/arrmada-adresse dhcp 2>&1) || true
  if [[ "$(jq -r '.ok // false' <<<"$_r" 2>/dev/null)" == true ]]; then log "Adresse du serveur : $(jq -r .message <<<"$_r")."
  else warn "Adresse du serveur : $(jq -r '.message // empty' <<<"$_r" 2>/dev/null || echo "$_r")."; fi
fi
# Relecture du script entier par shellcheck : faite par GitHub à chaque modification (vérifications.yml), plus ici :
# sur un script de cette taille, shellcheck dépasse 2,4 Go de mémoire, de quoi faire tuer une appli sur un petit PC.
# Les scripts générés (petits) sont relus à la fin. Détail : /var/log/arrmada-shellcheck.log
# Correctifs de sécurité Debian installés chaque matin (config Debian par défaut : dépôt security uniquement). Le
# redémarrage qu'exige un correctif du noyau est fait la nuit suivante par arrmada-redemarrage-nuit (REDEMARRAGE_AUTO).
# Les images des conteneurs, elles, sont mises à jour le dimanche.
if [[ "$OS_FAMILLE" == rhel ]]; then
  # Fedora/RHEL : dnf-automatic, correctifs de sécurité seulement, appliqués (même rôle qu'unattended-upgrades)
  mkdir -p /etc/dnf
  [[ -f /etc/dnf/automatic.conf ]] && backup_once /etc/dnf/automatic.conf
  printf '%s\n' '# ArrMada : correctifs de sécurité installés chaque jour (le redémarrage éventuel : la nuit, REDEMARRAGE_AUTO)' \
    '[commands]' 'upgrade_type = security' 'download_updates = yes' 'apply_updates = yes' 'reboot = never' \
    '[emitters]' 'emit_via = stdio' > /etc/dnf/automatic.conf
  for _t in dnf5-automatic.timer dnf-automatic.timer; do
    systemctl list-unit-files "$_t" 2>/dev/null | grep -q "^$_t" && { systemctl enable --now "$_t" >/dev/null 2>&1 || true; break; }
  done
else
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
fi
# Tailscale (chemin d'accès à distance) mis à jour avec les correctifs : son dépôt n'est pas dans la liste de Debian,
# il restait sinon à la version de l'installation. Liste ajoutée à celle de Debian (apt fusionne les listes).
if [[ -f /etc/apt/sources.list.d/tailscale.list || -f /etc/apt/sources.list.d/tailscale.sources ]]; then
  printf '%s\n' '// ArrMada : Tailscale suit les correctifs de sécurité' 'Unattended-Upgrade::Origins-Pattern { "origin=Tailscale"; };' \
    > /etc/apt/apt.conf.d/52arrmada-tailscale
fi

# Sous-réseau LAN : détecté automatiquement, ou normalisé (un CIDR invalide comme 192.168.1.0/16 fait planter Gluetun).
if [[ "$LAN_SUBNET" == "auto" ]]; then
  # Carte de la route par défaut uniquement : sinon un pont Docker/Podman rootful (10.88.0.0/16), un VPN ou une
  # 2e carte pouvait être pris pour le LAN (pare-feu et liste blanche qBittorrent faux).
  _lan_if=$(ip -4 route show default 2>/dev/null | awk '{for(i=1;i<NF;i++) if ($i=="dev") {print $(i+1); exit}}') || _lan_if=""
  LAN_SUBNET=$(ip -4 route show scope link ${_lan_if:+dev "$_lan_if"} 2>/dev/null | awk '$1 ~ /^[0-9.]+\/[0-9]+$/ && $1 !~ /^(10\.89|169\.254)/ {print $1; exit}') || LAN_SUBNET=""
  [[ -z "$LAN_SUBNET" ]] && LAN_SUBNET="192.168.0.0/16"
fi
# ip_dans_reseau 192.168.1.20 192.168.1.0/24 : vrai si l'adresse IPv4 est dans le réseau
ip_dans_reseau() {
  local a=$1 r=${2%/*} n=${2#*/} x y o1 o2 o3 o4
  [[ "$a" =~ ^[0-9]+(\.[0-9]+){3}$ && "$r" =~ ^[0-9]+(\.[0-9]+){3}$ && "$n" =~ ^[0-9]+$ ]] || return 1
  IFS=. read -r o1 o2 o3 o4 <<<"$a"; x=$(( (o1<<24) + (o2<<16) + (o3<<8) + o4 ))
  IFS=. read -r o1 o2 o3 o4 <<<"$r"; y=$(( (o1<<24) + (o2<<16) + (o3<<8) + o4 ))
  (( n == 0 )) && return 0
  (( (x >> (32 - n)) == (y >> (32 - n)) ))
}
normalize_cidr() {
  local ip="${1%/*}" bits="${1#*/}" a b c d n mask
  [[ "$1" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/[0-9]+$ ]] || return 1
  IFS=. read -r a b c d <<<"$ip"
  (( a<=255 && b<=255 && c<=255 && d<=255 && bits<=32 )) || return 1
  n=$(( (a<<24)|(b<<16)|(c<<8)|d ))
  mask=$(( bits==0 ? 0 : (0xFFFFFFFF << (32-bits)) & 0xFFFFFFFF ))
  n=$(( n & mask ))
  echo "$(( (n>>24)&255 )).$(( (n>>16)&255 )).$(( (n>>8)&255 )).$(( n&255 ))/${bits}"
}
LAN_SUBNET=$(normalize_cidr "$LAN_SUBNET") || die "LAN_SUBNET invalide : ${LAN_SUBNET} (attendu : 192.168.1.0/24 par exemple, ou \"auto\")."
log "Sous-réseau LAN utilisé : ${LAN_SUBNET}"

step "Activation d'Avahi (mDNS) pour exposer ${NODE_NAME}.local..."
# IPv4 uniquement : sinon les appareils reçoivent aussi l'adresse IPv6 PUBLIQUE de la machine pour ${NODE_NAME}.local,
# que le pare-feu ci-dessous refuse (accès local = IPv4). Ils passeraient par IPv6 d'abord, puis repli IPv4.
backup_once /etc/avahi/avahi-daemon.conf
sed -i -E 's/^#?use-ipv6=.*/use-ipv6=no/; s/^#?publish-aaaa-on-ipv4=.*/publish-aaaa-on-ipv4=no/' /etc/avahi/avahi-daemon.conf
systemctl enable avahi-daemon >/dev/null; systemctl restart avahi-daemon

# TV de la Freebox : détectée avant le pare-feu, qui doit laisser entrer l'image (UDP) envoyée par la box.
# Liste lue d'abord à l'adresse de la box (sans DNS), puis par son nom ; dans une variable (pas de « curl | grep -q » :
# avec pipefail, grep qui s'arrête tôt fait échouer curl, et la box passerait pour absente).
TV_BOX=""; _tv_gw=$(ip -4 route show default | awk '{print $3; exit}')
if [[ "$TV_FREEBOX" != false ]]; then
  _tv_liste=$(curl -sf -m 8 "http://${_tv_gw}/freeboxtv/playlist.m3u" 2>/dev/null || curl -sf -m 8 http://mafreebox.freebox.fr/freeboxtv/playlist.m3u 2>/dev/null || true)
  [[ "$_tv_liste" == *fbxtv_pub* ]] && TV_BOX=freebox
  unset _tv_liste
fi
mkdir -p /etc/arrmada
if [[ "$TV_BOX" == freebox ]]; then echo "port=${TV_PORT}" > /etc/arrmada/tv-freebox; else rm -f /etc/arrmada/tv-freebox; fi
TV_NET=false
[[ "$TV_INTERNET" == true || ( "$TV_INTERNET" == auto && "$TV_BOX" != freebox ) ]] && TV_NET=true
# ArrMada a été mis au point derrière une Freebox : sans elle, prévenir des fonctions non garanties (rappel dans le bilan final).
if [[ "$TV_FREEBOX" != false && "$TV_BOX" != freebox ]]; then
  warn "Pas de Freebox détectée. ArrMada a été pensé et testé derrière une Freebox : l'essentiel fonctionne ailleurs, mais la TV en direct passe par Internet (moins de chaînes), et le blocage de la pub et les adresses des services demandent de régler le DNS de la box (manuel du capitaine, 3.6). Box trop bridée : un routeur du commerce branché derrière elle devrait contourner ses limites."
fi

step "Pare-feu nftables : rien depuis Internet, et seuls les appareils de confiance du LAN accèdent aux services..."
# Les box (Freebox notamment) donnent à chaque appareil une adresse IPv6 PUBLIQUE et laissent souvent passer l'IPv6
# entrant : sans ce pare-feu, SSH, Jellyfin et Traefik seraient joignables depuis Internet. En entrée, seuls passent
# les réponses aux connexions sortantes et les appareils listés dans /etc/stack-appareils.txt (ordinateurs, tablettes,
# téléphones, reconnus par leur adresse MAC), triés automatiquement chaque minute (nom réseau, MAC privée, fabricant).
# Les objets connectés — souvent mal sécurisés et reliés à des services cloud — gardent le DNS Pi-hole mais ne voient
# ni Homer (mot de passe du bandeau), ni les services, ni SSH. Le User-Agent ne suffirait pas : il n'existe qu'en
# HTTP (rien pour SSH, DNS, applis Jellyfin/Subsonic) et se falsifie en une ligne.
# Corrections sans relancer ce script : « appareils », « appareils autoriser <ip> », « appareils bloquer <ip> ».
# Le torrent n'a besoin d'aucune ouverture ici : ses connexions entrantes arrivent par le tunnel VPN (port redirigé PIA),
# et le trafic entre conteneurs reste dans leur propre réseau, que ce pare-feu ne voit pas.
backup_once /etc/nftables.conf
cat "${SCRIPT_DIR}/outils/sbin/appareils" > /usr/local/sbin/appareils
sed -i "s|@LAN_SUBNET@|${LAN_SUBNET}|; s|@BASE_DIR@|${BASE_DIR}|; s|@OUBLI_JOURS@|${APPAREILS_OUBLI_JOURS}|" /usr/local/sbin/appareils; chmod 755 /usr/local/sbin/appareils
[[ -s /etc/stack-appareils.txt ]] || echo "# Appareils du LAN, triés par la commande « appareils » (mac|autorise ou bloque|manuel ou auto: raison|nom)" > /etc/stack-appareils.txt
if [[ -n ${SSH_CLIENT:-} ]]; then
  # L'appareil d'où vient la session SSH est « protégé » : toujours autorisé, non bloquable depuis l'interface web.
  ssh_ip=${SSH_CLIENT%% *}; ping -c1 -W1 "$ssh_ip" >/dev/null 2>&1 || true
  ssh_mac=$(ip neigh show "$ssh_ip" | awk '/lladdr/{print $5; exit}')
  if [[ -n $ssh_mac ]] && ! grep -q "^${ssh_mac}|autorise|protege|" /etc/stack-appareils.txt; then
    sed -i "/^${ssh_mac}|/d" /etc/stack-appareils.txt
    echo "${ssh_mac}|autorise|protege|$(getent hosts "$ssh_ip" | awk '{sub(/\.home$/,"",$2); print $2}')" >> /etc/stack-appareils.txt
  fi
fi
cat > /etc/systemd/system/appareils-scan.service <<'EOF'
[Unit]
Description=Tri des nouveaux appareils du LAN (pare-feu stack)
After=network-online.target nftables.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/appareils scan
EOF
cat > /etc/systemd/system/appareils-scan.timer <<'EOF'
[Unit]
Description=Tri des nouveaux appareils du LAN chaque minute
[Timer]
OnBootSec=30s
OnUnitActiveSec=1min
AccuracySec=5s
[Install]
WantedBy=timers.target
EOF
# Interface web (conteneur appareils-web, sans droits) : ses demandes sont appliquées ici, en root, après vérification.
cat > /etc/systemd/system/appareils-web.path <<EOF
[Unit]
Description=Demandes de l'interface web des appareils
[Path]
PathExistsGlob=${BASE_DIR}/appareils/demandes/*.req
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/appareils-web.service <<'EOF'
[Unit]
Description=Applique les demandes de l'interface web des appareils
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/appareils traiter
EOF
# Passerelle vers le NAS (TAILSCALE_PASSERELLE_NAS) : lue par « appareils », qui laisse passer de Tailscale vers ces
# adresses les seuls ports de partage, en se faisant passer pour ce serveur (le NAS n'a rien à connaître de Tailscale).
PASSERELLE_NAS=()
if [[ "$TAILSCALE_ENABLED" == true && -n "$TAILSCALE_PASSERELLE_NAS" ]]; then
  for _a in $TAILSCALE_PASSERELLE_NAS; do
    if ! [[ "$_a" =~ ^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)[0-9.]+$ ]] || ! normalize_cidr "${_a}/32" >/dev/null; then
      warn "Passerelle NAS : ${_a} ignorée (adresse IPv4 privée attendue, ex. 192.168.1.20)."; continue
    fi
    PASSERELLE_NAS+=("$_a")
  done
fi
if (( ${#PASSERELLE_NAS[@]} )); then
  printf '%s\n' "${PASSERELLE_NAS[@]}" > /etc/arrmada/passerelle-nas
  printf '%s\n' "# Généré par ${SCRIPT_NAME} : passerelle Tailscale vers le NAS (TAILSCALE_PASSERELLE_NAS)" "net.ipv4.ip_forward = 1" > /etc/sysctl.d/90-arrmada-passerelle-nas.conf
  sysctl -q -w net.ipv4.ip_forward=1 >/dev/null || warn "Passerelle NAS : routage non activé (sysctl)."
else
  rm -f /etc/arrmada/passerelle-nas
  if [[ -f /etc/sysctl.d/90-arrmada-passerelle-nas.conf ]]; then
    rm -f /etc/sysctl.d/90-arrmada-passerelle-nas.conf; sysctl -q -w net.ipv4.ip_forward=0 >/dev/null || true
  fi
fi
if [[ "$OS_FAMILLE" == rhel ]]; then
  # Fedora/RHEL : firewalld poserait ses propres règles par-dessus (conflit) ; le pare-feu d'ArrMada le remplace. Et
  # leur service nftables lit /etc/sysconfig/nftables.conf, pas /etc/nftables.conf : on l'y renvoie.
  if systemctl is-enabled -q firewalld 2>/dev/null || systemctl is-active -q firewalld 2>/dev/null; then
    systemctl disable --now firewalld >/dev/null 2>&1 || true
    log "firewalld arrêté : le pare-feu d'ArrMada (nftables) le remplace."
  fi
  if [[ "$(cat /etc/sysconfig/nftables.conf 2>/dev/null)" != *'include "/etc/nftables.conf"'* ]]; then
    [[ -f /etc/sysconfig/nftables.conf ]] && backup_once /etc/sysconfig/nftables.conf
    printf '%s\n' '# ArrMada : les règles du pare-feu sont dans /etc/nftables.conf' 'include "/etc/nftables.conf"' > /etc/sysconfig/nftables.conf
  fi
fi
appareils appliquer --force >/dev/null || die "Règles nftables invalides (/etc/nftables.conf)."
appareils scan || warn "Tri des appareils du LAN en échec (voir : appareils)."
systemctl daemon-reload; systemctl enable nftables >/dev/null 2>&1; systemctl enable --now appareils-scan.timer appareils-web.path >/dev/null 2>&1
log "Pare-feu actif : $(grep -c '|autorise|' /etc/stack-appareils.txt) appareil(s) autorisé(s), $(grep -c '|bloque|' /etc/stack-appareils.txt) objet(s) connecté(s) limité(s) au DNS."
log "  Les nouveaux appareils sont triés chaque minute. Voir/corriger : ${SCHEMA}://appareils.${SSO_DOMAIN} (admin) ou en SSH : appareils"

step "Swap compressé en RAM (zram) : ~2 à 3 fois plus de mémoire utile avant de toucher au disque..."
# Sur 4-8 Go de RAM, le pic (scan Jellyfin + import + transcodage) déborde parfois : en zram (compression zstd),
# ça reste en mémoire au lieu d'écrire sur un disque dur lent. Le swap disque existant reste en dernier recours.
# Relancé SEULEMENT si le réglage change ou si zram ne tourne pas : un redémarrage vide d'abord zram0 (souvent 1 à
# 2 Go de pages), ce qui fait ramer toute la machine, voire échoue quand la mémoire est déjà pleine.
if [[ "$OS_FAMILLE" == rhel ]]; then
  # Fedora/RHEL : zram-generator (déjà actif d'office sous Fedora) ; mêmes choix qu'avec zram-tools
  _zram_conf=$'# ArrMada\n[zram0]\nzram-size = ram / 2\ncompression-algorithm = zstd\nswap-priority = 100'
  if [[ "$(cat /etc/systemd/zram-generator.conf 2>/dev/null)" != "$_zram_conf" ]] || ! swapon --show=NAME --noheadings 2>/dev/null | grep -q zram; then
    [[ -f /etc/systemd/zram-generator.conf ]] && backup_once /etc/systemd/zram-generator.conf
    printf '%s\n' "$_zram_conf" > /etc/systemd/zram-generator.conf
    systemctl daemon-reload
    systemctl restart systemd-zram-setup@zram0.service 2>/dev/null || warn "zram indisponible sur ce noyau — swap disque seul (pas bloquant)."
  fi
else
backup_once /etc/default/zramswap
_zram_conf=$'ALGO=zstd\nPERCENT=50\nPRIORITY=100'
systemctl enable zramswap >/dev/null 2>&1 || true
if [[ "$(cat /etc/default/zramswap 2>/dev/null)" != "$_zram_conf" ]] || ! swapon --show=NAME --noheadings 2>/dev/null | grep -q zram; then
  printf '%s\n' "$_zram_conf" > /etc/default/zramswap
  systemctl restart zramswap 2>/dev/null || warn "zram indisponible sur ce noyau — swap disque seul (pas bloquant)."
else
  systemctl reset-failed zramswap 2>/dev/null || true   # un vieil échec (zram plein au redémarrage) ne doit pas rester affiché au bilan
fi
fi

step "Journal du disque (ext4) : écrit toutes les 60 s au lieu de 5 s..."
# Les bases (SQLite, PostgreSQL) forcent elles-mêmes l'écriture de ce qui compte : le reste (journaux, fichiers
# ordinaires) peut attendre. Moins de réveils du disque ; une coupure de courant perd au pire la dernière minute de
# ces écritures-là, jamais la cohérence du disque. Seulement si aucun commit= n'est déjà réglé (choix gardé).
# Première installation sans assistant : BASE_DIR n'existe pas encore (findmnt échouait et arrêtait le script) → son plus proche parent existant.
_bd="$BASE_DIR"; while [[ ! -e "$_bd" && "$_bd" != / ]]; do _bd=$(dirname "$_bd"); done
_pts=(/); _bmp=$(findmnt -no TARGET --target "$_bd" 2>/dev/null) || _bmp=""; [[ -n "$_bmp" && "$_bmp" != / ]] && _pts+=("$_bmp")
backup_once /etc/fstab
for _mp in "${_pts[@]}"; do
  [[ "$(findmnt -no FSTYPE --target "$_mp")" == ext4 ]] || continue
  if awk -v m="$_mp" '$1 !~ /^#/ && $2 == m && $3 == "ext4" && $4 !~ /(^|,)commit=/ {t=1} END {exit !t}' /etc/fstab; then
    awk -v m="$_mp" 'BEGIN{OFS="\t"} $1 !~ /^#/ && $2 == m && $3 == "ext4" && $4 !~ /(^|,)commit=/ {$4 = $4 ",commit=60"} {print}' /etc/fstab > /etc/fstab.arrmada \
      && cat /etc/fstab.arrmada > /etc/fstab && rm -f /etc/fstab.arrmada && systemctl daemon-reload
  fi
  _c=$(awk -v m="$_mp" '$1 !~ /^#/ && $2 == m {n = split($4, o, ","); for (i = 1; i <= n; i++) if (o[i] ~ /^commit=/) print substr(o[i], 8)}' /etc/fstab)
  [[ -z "$_c" ]] || findmnt -no OPTIONS --target "$_mp" | grep -q "commit=${_c}\b" \
    || mount -o "remount,commit=${_c}" "$_mp" || warn "Journal du disque : ${_mp} pas remonté (pris en compte au prochain démarrage)."
done
step "Sysctl : BBR, buffers TCP, inotify, ports non-privilégiés..."
# BBR et fq sont des modules noyau, pas chargés par défaut sur Debian —
# sans ça, appliquer les sysctl correspondants échoue (sysctl --system
# renvoie une erreur et, avec set -e, tue tout le script sans message).
if modprobe tcp_bbr 2>/dev/null; then
  echo "tcp_bbr" > /etc/modules-load.d/stack-bbr.conf   # persiste au reboot
else
  warn "Module tcp_bbr indisponible sur ce noyau — BBR sera ignoré, CUBIC restera actif (pas bloquant)."
fi
modprobe sch_fq 2>/dev/null || true

mkdir -p /etc/sysctl.d /etc/modules-load.d /etc/udev/rules.d   # parfois absents sur une install minimale
backup_once /etc/sysctl.d/99-stack-tuning.conf
cat > /etc/sysctl.d/99-stack-tuning.conf <<'EOF'
# --- Réseau ---
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_rmem=4096 87380 16777216
net.ipv4.tcp_wmem=4096 65536 16777216
# Autorise Podman rootless à binder 53 (Pi-hole) et 80 (Homer)
net.ipv4.ip_unprivileged_port_start=53
# --- Mémoire : avec un swap zram (en RAM, compressé), swapper tôt est peu coûteux et garde le cache disque ---
vm.swappiness=100
# --- Écritures disque par petits paquets : par défaut le noyau laisse s'accumuler jusqu'à 20 % de la RAM (~1,5 Go sur
# 8 Go) de téléchargements pas encore écrits, puis vide tout d'un coup : sur disque dur, toutes les pages (Jellyfin,
# *Arr, bases de données) se figent plusieurs secondes pendant ce vidage. 64 Mo / 256 Mo = vidages courts et fréquents.
vm.dirty_background_bytes=67108864
vm.dirty_bytes=268435456
# --- Fichiers/inotify (Sonarr/Radarr surveillent beaucoup de fichiers) ---
fs.inotify.max_user_watches=1048576
fs.inotify.max_user_instances=1024
EOF
echo 53 > /proc/sys/net/ipv4/ip_unprivileged_port_start 2>/dev/null || true   # effet immédiat, même sans sysctl
if command -v sysctl &>/dev/null; then
  sysctl --system >/dev/null 2>&1 || warn "sysctl --system a renvoyé au moins une erreur (ex: BBR indisponible) — vérifiable avec 'sysctl --system', pas bloquant pour la suite."
else
  warn "Commande 'sysctl' introuvable même après installation de procps — tuning réseau/inotify non appliqué (probable conteneur très restreint), pas bloquant pour la suite."
fi

# SSH : pas de transfert graphique X11 (serveur sans écran, surface d'attaque en moins). Les mots de passe restent
# acceptés tant qu'aucune clé n'est installée, pour ne pas fermer la porte : voir la doc (Sécurité).
if [[ -d /etc/ssh/sshd_config.d ]]; then
  printf '# Généré par Projet_ArrMada_deploy-stack.sh\nX11Forwarding no\n' > /etc/ssh/sshd_config.d/99-stack.conf
  if sshd -t 2>/dev/null; then systemctl reload "$(service_nom ssh)" 2>/dev/null || true
  else rm -f /etc/ssh/sshd_config.d/99-stack.conf; warn "SSH : configuration refusée par sshd -t, réglage X11 ignoré."; fi
fi

step "Optimisation stockage : noatime,nodiratime sur / ..."
backup_once /etc/fstab
if ! grep -qE '^\S+\s+/\s+\S+\s+[^ ]*noatime' /etc/fstab; then
  awk '
    $2=="/" && $4 !~ /noatime/ { $4=$4",noatime,nodiratime" }
    { print }
  ' /etc/fstab > /etc/fstab.new && mv /etc/fstab.new /etc/fstab
  log "  -> fstab mis à jour (remount au prochain reboot, ou: mount -o remount /)"
else
  log "  -> déjà en place, rien à faire."
fi

step "Règle udev : scheduler I/O (none pour nvme, mq-deadline pour ssd, bfq pour disque dur)..."
# Disque dur (rotatif) : BFQ sert en priorité les petites lectures interactives (pages web, base SQLite des *Arr,
# lecture d'un film) devant les grosses écritures de fond (torrents) ; mq-deadline les sert dans l'ordre d'arrivée, d'où
# des pages qui mettent plusieurs secondes à s'afficher pendant un téléchargement. Module chargé aussi au démarrage.
if modprobe bfq 2>/dev/null; then echo bfq > /etc/modules-load.d/stack-bfq.conf; fi
cat > /etc/udev/rules.d/60-ioschedulers.rules <<'EOF'
ACTION=="add|change", KERNEL=="nvme[0-9]n[0-9]", ATTR{queue/scheduler}="none"
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq", ATTR{bdi/read_ahead_kb}="1024"
EOF
if command -v udevadm &>/dev/null; then
  udevadm control --reload-rules && udevadm trigger
else
  warn "udevadm introuvable — règle udev écrite mais pas rechargée à chaud (s'appliquera quand même au prochain reboot, paquet 'udev' probablement absent de cette install minimale)."
fi

step "journald : limitation stricte des logs (50M, volatile)..."
backup_once /etc/systemd/journald.conf
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/99-stack.conf <<'EOF'
[Journal]
Storage=volatile
SystemMaxUse=50M
RuntimeMaxUse=50M
EOF
systemctl restart systemd-journald

step "Podman : limitation des logs conteneurs (5MB, k8s-file)..."
mkdir -p /etc/containers
if [[ -f /etc/containers/containers.conf ]]; then
  backup_once /etc/containers/containers.conf
fi
_cc_before=$(cat /etc/containers/containers.conf 2>/dev/null || true)
cat > /etc/containers/containers.conf <<'EOF'
[containers]
log_driver = "k8s-file"
log_size_max = 5242880

[engine]
# Événements Podman dans un fichier (en RAM, sous /run/user) et PAS dans journald : avec journald en "volatile"
# (ci-dessus), un utilisateur rootless ne peut pas relire le journal, et "podman events" resterait vide.
events_logger = "file"
EOF
# SELinux (Fedora, RHEL…) : sans étiquette, les applis ne pourraient rien lire ni écrire dans les dossiers montés
# (bibliothèque, NAS, disques réunis : on ne peut pas tous les ré-étiqueter). Les conteneurs tournent donc sans
# étiquette SELinux, comme sous Debian ; ils restent isolés par Podman rootless (espaces de noms, capacités).
if command -v selinuxenabled >/dev/null 2>&1 && selinuxenabled; then
  sed -i '/^\[containers\]$/a label = false' /etc/containers/containers.conf
fi
PODMAN_CONF_CHANGED=0
[[ "$_cc_before" == "$(cat /etc/containers/containers.conf)" ]] || PODMAN_CONF_CHANGED=1

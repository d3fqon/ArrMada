# shellcheck shell=bash
# ArrMada — 4. Pré-configuration des services (avant premier démarrage).
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 4. PRÉ-CONFIGURATION DES SERVICES (avant premier démarrage)
###############################################################################
step "Pré-configuration qBittorrent (pas d'auth WebUI depuis le LAN, limites de seed)..."
# Partage : chaque torrent est partagé jusqu'au ratio 1 (autant envoyé que reçu) ou 7 jours, puis mis en pause. Radarr,
# Sonarr et Lidarr le retirent alors avec sa copie dans downloads/ (removeCompletedDownloads) ; les livres de Bindery
# sont retirés par torrents-menage.timer. Sans ce retrait, la copie (lien physique du film) garderait la place disque
# même après le ménage de la bibliothèque.
if [[ -f "${BASE_DIR}/qbittorrent/qBittorrent/qBittorrent.conf" ]]; then
  log "  -> qBittorrent.conf déjà présent, conservé (relance du script)."
else
cat > "${BASE_DIR}/qbittorrent/qBittorrent/qBittorrent.conf" <<EOF
[Preferences]
WebUI\AuthSubnetWhitelistEnabled=true
WebUI\AuthSubnetWhitelist=${LAN_SUBNET}, ${COMPOSE_SUBNET}, 127.0.0.1/32
WebUI\LocalHostAuth=false
Downloads\SavePath=/data/downloads
General\Locale=${L_SOULIGNE}

[BitTorrent]
Session\GlobalMaxRatio=1
Session\GlobalMaxSeedingMinutes=10080
Session\ShareLimitAction=Stop

[LegalNotice]
Accepted=true
EOF
fi

arr_allowed_hosts() {
  # $1 = nom du service en minuscules. Noms d'hôte par lesquels l'app est légitimement jointe : sous-domaine SSO (Traefik),
  # nom du conteneur (appels entre apps), gluetun (apps qui partagent son réseau), loopback (provisioning de ce script).
  echo "$1.${SSO_DOMAIN},$1,gluetun,localhost,127.0.0.1"
}
gen_arr_config() {
  # $1 = dossier, $2 = api key, $3 = port, $4 = nom
  # Relance du script : si config.xml existe déjà avec la même clé, on n'y touche pas (l'app en est propriétaire),
  # sauf pour migrer l'ancien "None" que les versions récentes refusent (popup "Authentification requise").
  if grep -q "<ApiKey>$2</ApiKey>" "${BASE_DIR}/$1/config.xml" 2>/dev/null; then
    local relance=0
    if grep -q "<AuthenticationMethod>None</AuthenticationMethod>" "${BASE_DIR}/$1/config.xml"; then
      sed -i 's|<AuthenticationMethod>None</AuthenticationMethod>|<AuthenticationMethod>External</AuthenticationMethod>|' "${BASE_DIR}/$1/config.xml"
      log "$4 : authentification déléguée à Authentik (External)."; relance=1
    fi
    # Journal recopié ligne à ligne dans logs.db (page Système > Événements) : des écritures en base pour rien, les
    # fichiers journaux (logs/*.txt) gardent tout. Ajouté une fois ; remis à True à la main, il est respecté.
    if ! grep -q "<LogDbEnabled>" "${BASE_DIR}/$1/config.xml"; then
      sed -i 's|</Config>|  <LogDbEnabled>False</LogDbEnabled>\n</Config>|' "${BASE_DIR}/$1/config.xml"
      log "$4 : journal en base coupé (fichiers journaux gardés)."; relance=1
    fi
    (( relance )) && { arrmada_appli restart "$1" >/dev/null 2>&1 || true; }   # sans effet si le conteneur n'existe pas encore
    return 0
  fi
  # AuthenticationMethod "External" : l'app ne demande aucun login et laisse l'authentification au reverse proxy
  # (Authentik devant chaque sous-domaine). "None" n'est plus accepté par les versions récentes des *Arr.
  cat > "${BASE_DIR}/$1/config.xml" <<EOF
<Config>
  <BindAddress>*</BindAddress>
  <Port>$3</Port>
  <SslPort>$(($3+1))</SslPort>
  <EnableSsl>False</EnableSsl>
  <LaunchBrowser>False</LaunchBrowser>
  <ApiKey>$2</ApiKey>
  <AuthenticationMethod>External</AuthenticationMethod>
  <AuthenticationRequired>DisabledForLocalAddresses</AuthenticationRequired>
  <AllowedHosts>$(arr_allowed_hosts "$1")</AllowedHosts>
  <Branch>main</Branch>
  <LogLevel>info</LogLevel>
  <LogDbEnabled>False</LogDbEnabled>
  <UrlBase></UrlBase>
  <InstanceName>$4</InstanceName>
</Config>
EOF
}
gen_arr_config "sonarr"   "$SONARR_API_KEY"   8989 "Sonarr"
gen_arr_config "radarr"   "$RADARR_API_KEY"   7878 "Radarr"
gen_arr_config "lidarr"   "$LIDARR_API_KEY"   8686 "Lidarr"
gen_arr_config "prowlarr" "$PROWLARR_API_KEY" 9696 "Prowlarr"


step "DNS wildcard Pi-hole pour le SSO (*.${SSO_DOMAIN} -> ${NODE_IP})..."
# no-hosts : Podman recopie le /etc/hosts de l'hôte dans le conteneur, où l'installateur Debian a mis
# « 127.0.1.1 ${NODE_NAME}.home ${NODE_NAME} » (domaine de la box). Pi-hole répondait alors 127.0.1.1 pour
# http://${SSO_DOMAIN} (inutilisable depuis les autres appareils), avant même la règle ci-dessous. Pi-hole n'a pas
# besoin de ce fichier : ses propres enregistrements (pi.hole, DNS locaux de l'interface) ne passent pas par lui.
cat > "${BASE_DIR}/pihole/etc-dnsmasq/10-sso-wildcard.conf" <<EOF
no-hosts
address=/.${SSO_DOMAIN}/${NODE_IP}
EOF
# N'a d'effet que si tes appareils utilisent Pi-hole comme DNS (déjà le cas
# si configuré pour le blocage de pub) — un réglage réseau hors de portée
# de ce script, voir la doc.

step "Accueil du terminal : adresses du serveur (écran de connexion, message après connexion), commande ll, invite..."
# 1. Écran de connexion de la console (avant le login). \4 = adresse IPv4 actuelle, insérée par agetty à l'affichage.
_os_nom=$(. /etc/os-release 2>/dev/null; echo "${NAME:-Linux}") || _os_nom=Linux
cat > /etc/issue <<ISSUE
${DISPLAY_NAME}  ·  ${_os_nom} \r  ·  \d \t

  Page d'accueil : http://${NODE_NAME}.local   ou   http://\4
  Autres services : http://<service>.${SSO_DOMAIN}  (l'appareil doit utiliser \4 comme DNS)
  Conseil : réserver cette adresse IP dans la box (le détail s'affiche après la connexion).

ISSUE
# 2. Message après connexion (console et SSH, via pam_motd) : recalculé à chaque connexion, il vérifie aussi que
#    l'adresse IP n'a pas changé depuis le déploiement (Pi-hole et les adresses *.${SSO_DOMAIN} en dépendent).
mkdir -p /etc/update-motd.d
cat "${SCRIPT_DIR}/outils/systeme/motd-20-arrmada" > /etc/update-motd.d/20-arrmada
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|__BASE__|${BASE_DIR}|; s|__DISPLAY__|${DISPLAY_NAME}|; s|__NODE__|${NODE_NAME}|g; s|__DOM__|${SSO_DOMAIN}|g; s|__SCHEMA__|${SCHEMA}|g; s|__USER__|${TARGET_USER}|; s|__SCRIPTPATH__|${SCRIPT_DIR}/${SCRIPT_NAME}|; s|__REBOOT__|$( [[ "$REDEMARRAGE_AUTO" == true ]] && echo "$REDEMARRAGE_HEURE" )|" /etc/update-motd.d/20-arrmada
if [[ "$TAILSCALE_ENABLED" == true ]]; then sed -i 's|^__TAILSCALE__||' /etc/update-motd.d/20-arrmada; else sed -i '/^__TAILSCALE__/d' /etc/update-motd.d/20-arrmada; fi
chmod 755 /etc/update-motd.d/20-arrmada
# Fedora/RHEL : pas de pam_motd qui lance /etc/update-motd.d ; le message s'affiche à l'ouverture d'un terminal
if [[ "$OS_FAMILLE" == rhel ]]; then
  printf '%s\n' '# ArrMada : message d'"'"'accueil (adresses, état) à chaque connexion' \
    'case $- in *i*) [ -x /etc/update-motd.d/20-arrmada ] && [ -z "${ARRMADA_MOTD_VU:-}" ] && ARRMADA_MOTD_VU=1 && export ARRMADA_MOTD_VU && /etc/update-motd.d/20-arrmada ;; esac' \
    > /etc/profile.d/zz-arrmada-motd.sh
fi
# ip-reservee : à taper une fois l'adresse réservée dans la box (le serveur ne peut pas le vérifier lui-même : une
# réservation reste un bail DHCP vu d'ici). Mémorise l'adresse ; le message d'accueil affiche alors ✓, ou ✗ si elle change.
mkdir -p /etc/arrmada
cat > /usr/local/sbin/ip-reservee <<'IPRES'
#!/bin/bash
ip=$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' | head -1 || true)
[[ -n "$ip" ]] || { echo "Adresse IP introuvable." >&2; exit 1; }
echo "$ip" > /etc/arrmada/ip-reservee && echo "Noté : ${ip} est réservée dans la box. L'avertissement du message d'accueil disparaît."
IPRES
chmod 755 /usr/local/sbin/ip-reservee
# 3. Commande ll et invite (prompt) sur deux lignes : heure, compte (rouge pour root), machine, dossier courant, code
#    d'erreur de la dernière commande. Version simple (sans caractères spéciaux) sur la console texte.
mkdir -p /etc/arrmada
cat > /etc/arrmada/bashrc.sh <<'BASHRC'
# Généré par le script ArrMada : alias et invite. Chargé par /etc/bash.bashrc et ~/.bashrc (root et utilisateur).
[[ $- == *i* ]] || return 0
alias ls='ls --color=auto' grep='grep --color=auto'
alias ll='ls -altr --color=auto'   # tout, détaillé, du plus ancien au plus récent (le dernier modifié en bas)
alias la='ls -AhF --color=auto --group-directories-first'
alias l='ls -CF --color=auto'
__arrmada_prompt() {
  local s=$? e="" a b c u p
  if [[ "$TERM" == linux ]]; then a='+-' b='+-' c='-'; p='>'; else a='╭─' b='╰─' c='─'; p='❯'; fi
  (( EUID == 0 )) && { u='\[\e[1;31m\]'; p='#'; } || u='\[\e[1;32m\]'
  (( s != 0 )) && e=" \[\e[1;31m\]✗ ${s}\[\e[0m\]"
  [[ "$TERM" == linux && $s -ne 0 ]] && e=" \[\e[1;31m\]x ${s}\[\e[0m\]"
  PS1="\[\e[90m\]${a}\[\e[0m\] \[\e[36m\]\t\[\e[0m\] \[\e[90m\]${c}\[\e[0m\] ${u}\u\[\e[0m\]\[\e[90m\]@\[\e[0m\]\[\e[1;35m\]\h\[\e[0m\] \[\e[90m\]${c}\[\e[0m\] \[\e[1;34m\]\w\[\e[0m\]${e}\n\[\e[90m\]${b}\[\e[0m\]${u}${p}\[\e[0m\] "
}
[[ "$PROMPT_COMMAND" == *__arrmada_prompt* ]] || PROMPT_COMMAND="__arrmada_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
BASHRC
chmod 644 /etc/arrmada/bashrc.sh
_src='[ -r /etc/arrmada/bashrc.sh ] && . /etc/arrmada/bashrc.sh   # ArrMada : ll et invite'
for _rc in /etc/bash.bashrc /root/.bashrc "/home/${TARGET_USER}/.bashrc"; do
  [[ -f "$_rc" ]] && ! grep -qF '/etc/arrmada/bashrc.sh' "$_rc" && printf '\n%s\n' "$_src" >> "$_rc"
done

step "Génération Homer (logos locaux, menu, statut en direct, météo, identifiants, page d'aide)..."
# Logos : téléchargés UNE fois depuis dashboard-icons puis servis localement par Homer (aucun appel distant
# à l'affichage). Si le téléchargement échoue, la carte garde une icône Font Awesome.
HOMER_ICONS_URL="https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg"
mkdir -p "${BASE_DIR}/homer/icons"
homer_logo() {
  local f="${BASE_DIR}/homer/icons/$1.svg"
  [[ -s "$f" ]] && return 0
  if curl -sfL -m 20 -o "${f}.tmp" "${HOMER_ICONS_URL}/$1.svg" && grep -q '<svg' "${f}.tmp"; then mv -f "${f}.tmp" "$f"; return 0; fi
  rm -f "${f}.tmp"; return 1
}
# Logo ArrMada : cassette audio au-dessus de deux os croisés, blanc sur fond noir (style pavillon pirate « Jolly
# Roger »). Vectorisation fidèle (potrace) de l'ancien logo image, rangée en SVG dans outils/logos/ (rien à télécharger),
# puis déclinée en favicon et icônes d'appli. Homer cherche ces
# fichiers sous assets/icons/ (favicon.ico, apple-touch-icon.png, logo.svg) et assets/manifest.json (pwa-*.png) :
# sans eux, l'onglet du navigateur n'a pas d'icône (404), le dossier assets étant remplacé par le nôtre.
rm -f "${BASE_DIR}/scripts/.homer-logo-source" "${BASE_DIR}/homer/icons/logo.png"   # ancien logo téléchargé
ecrire_logos "${BASE_DIR}/homer/icons"
# Logo du bandeau choisi (HOMER_LOGO) ; favicon et icônes d'appli : toujours le logo fixe (logo.svg). Page de connexion :
# le pavillon animé (logo-anime.webp), voir authentik_provision_sso
case "$HOMER_LOGO" in
  anime)     HOMER_LOGO_FILE="icons/logo-anime.webp" ;;
  anime-svg) HOMER_LOGO_FILE="icons/logo-anime.svg" ;;
  *)         HOMER_LOGO_FILE="icons/logo.svg" ;;
esac
[[ -s "${BASE_DIR}/homer/${HOMER_LOGO_FILE}" ]] || { warn "Logo animé indisponible : logo fixe à la place."; HOMER_LOGO_FILE="icons/logo.svg"; }
for _px in 180 192 512 16 32 48; do
  rsvg-convert -w "$_px" -h "$_px" -o "${BASE_DIR}/homer/icons/logo-${_px}.png" "${BASE_DIR}/homer/icons/logo.svg" \
    || { warn "Logo : conversion PNG ${_px} px impossible (rsvg-convert)."; break; }
done
if [[ -s "${BASE_DIR}/homer/icons/logo-48.png" ]]; then
  mv -f "${BASE_DIR}/homer/icons/logo-180.png" "${BASE_DIR}/homer/icons/apple-touch-icon.png"
  mv -f "${BASE_DIR}/homer/icons/logo-192.png" "${BASE_DIR}/homer/icons/pwa-192x192.png"
  mv -f "${BASE_DIR}/homer/icons/logo-512.png" "${BASE_DIR}/homer/icons/pwa-512x512.png"
  # favicon.ico = conteneur ICO de 3 PNG (16, 32, 48 px), format lu par tous les navigateurs
  python3 -I - "${BASE_DIR}/homer/icons" <<'ICOEOF' || warn "Logo : création de favicon.ico impossible."
import struct, sys
d = sys.argv[1]
imgs = [open(f"{d}/logo-{s}.png", "rb").read() for s in (16, 32, 48)]
out, off = struct.pack("<HHH", 0, 1, len(imgs)), 6 + 16 * len(imgs)
for s, b in zip((16, 32, 48), imgs):
    out += struct.pack("<BBBBHHII", s, s, 0, 0, 1, 32, len(b), off); off += len(b)
open(f"{d}/favicon.ico", "wb").write(out + b"".join(imgs))
ICOEOF
  rm -f "${BASE_DIR}/homer/icons/logo-"{16,32,48}.png
fi
cat > "${BASE_DIR}/homer/manifest.json" <<EOF
{"name":"${DISPLAY_NAME}","short_name":"${PROJECT_NAME}","description":"Serveur multimédia","start_url":"../","scope":"../",
 "display":"standalone","background_color":"#000000","theme_color":"#000000","lang":"${L_TIRET}",
 "icons":[{"src":"./icons/pwa-192x192.png","sizes":"192x192","type":"image/png"},
          {"src":"./icons/pwa-512x512.png","sizes":"512x512","type":"image/png"},
          {"src":"./icons/logo.svg","sizes":"any","type":"image/svg+xml"}]}
EOF

# Icônes colorées du bandeau d'état (VPN, disque, processeur, mémoire), écrites ici : rien à télécharger.
# Bouclier vert (security-high) et barrette : thème Papirus (GPL-3.0) ; puce, cadenas ouvert et dossier ouvert : Flat Color Icons d'Icons8 (MIT).
# Les mêmes servent au Pont (copiées dans pont/data/marque) : un seul jeu d'icônes pour les deux accueils.
cat > "${BASE_DIR}/homer/icons/st-vpn.svg" <<'STICON'
<svg xmlns="http://www.w3.org/2000/svg" width="48" height="48" version="1"> <g style="opacity:0.2" transform="matrix(0.11631734,0,0,0.11343,6.2033863,1.9843744)"> <path d="m 153.00034,26.585781 c -3.08843,0 -6.18237,0.51471 -9.1349,1.556119 L 16.566632,73.029934 c -10.9028258,3.845169 -18.3151784,14.32115 -18.3151784,25.885431 0,49.504535 12.7255444,104.519855 35.0423344,153.636785 18.116448,39.87821 50.50828,94.45406 107.138492,123.62164 3.92272,2.01865 8.25938,3.05239 12.56806,3.05239 4.30867,0 8.64534,-1.03374 12.56805,-3.05239 56.62579,-29.17286 89.00424,-83.7503 107.12337,-123.62164 a 23.108569,23.10857 0 0 0 0.0155,0 c 22.3156,-49.12005 35.04233,-104.13858 35.04233,-153.636785 0,-11.564281 -7.41235,-22.040262 -18.31518,-25.885431 a 23.108569,23.10857 0 0 0 -0.0302,0 L 162.13524,28.1419 c -2.95561,-1.043801 -6.04293,-1.556119 -9.1349,-1.556119 z"/> </g> <g style="fill:#2aa830" transform="matrix(0.11631734,0,0,0.11343,6.2033863,0.98437463)"> <path style="fill:#2aa830" d="m 153.00034,26.585781 c -3.08843,0 -6.18237,0.51471 -9.1349,1.556119 L 16.566632,73.029934 c -10.9028258,3.845169 -18.3151784,14.32115 -18.3151784,25.885431 0,49.504535 12.7255444,104.519855 35.0423344,153.636785 18.116448,39.87821 50.50828,94.45406 107.138492,123.62164 3.92272,2.01865 8.25938,3.05239 12.56806,3.05239 4.30867,0 8.64534,-1.03374 12.56805,-3.05239 56.62579,-29.17286 89.00424,-83.7503 107.12337,-123.62164 a 23.108569,23.10857 0 0 0 0.0155,0 c 22.3156,-49.12005 35.04233,-104.13858 35.04233,-153.636785 0,-11.564281 -7.41235,-22.040262 -18.31518,-25.885431 a 23.108569,23.10857 0 0 0 -0.0302,0 L 162.13524,28.1419 c -2.95561,-1.043801 -6.04293,-1.556119 -9.1349,-1.556119 z"/> </g> <path style="opacity:0.2;fill:none;stroke:#000000;stroke-width:4;stroke-linecap:round;stroke-linejoin:round" d="m 16,25.000088 7,6 11,-14"/> <path style="fill:none;stroke:#ffffff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round" d="m 16,24 7,6 11,-14"/> <g style="opacity:0.2;fill:#ffffff" transform="matrix(0.11631734,0,0,0.11343,6.2033863,0.98437463)"> <path style="fill:#ffffff" transform="matrix(8.5971705,0,0,8.8160099,-53.331569,-8.6782565)" d="M 24,4 C 23.640762,4 23.28093,4.057654 22.9375,4.1757812 L 8.1308594,9.2675781 C 6.8626717,9.7037356 6,10.893342 6,12.205078 c 0,5.6153 1.4803422,11.854448 4.076172,17.425781 2.107257,4.523386 5.875815,10.714959 12.46289,14.023438 C 22.995343,43.883272 23.498826,44 24,44 Z"/> </g> <g style="opacity:0.2;fill:#ffffff" transform="matrix(0.11631734,0,0,0.11343,6.2033863,0.98437463)"> <path style="fill:#ffffff" transform="matrix(8.5971705,0,0,8.8160099,-53.331569,-8.6782565)" d="m 24,4 c -0.359238,0 -0.71907,0.057654 -1.0625,0.1757812 L 8.1308594,9.2675781 C 6.8626717,9.7037356 6,10.893342 6,12.205078 c 0,0.234809 0.039772,0.483803 0.044922,0.720703 0.1149909,-1.195536 0.9108254,-2.254056 2.0859375,-2.658203 L 22.9375,5.1757812 C 23.28093,5.0576542 23.640762,5 24,5 c 0.35965,0 0.718711,0.057383 1.0625,0.1757812 l 14.802734,5.0917968 a 2.6879273,2.6212051 0 0 1 0.0039,0 c 1.175112,0.404147 1.970946,1.462667 2.085937,2.658203 C 41.960233,12.688799 42,12.439963 42,12.205078 42,10.893342 41.137329,9.7037356 39.869141,9.2675781 a 2.6879273,2.6212051 0 0 0 -0.0039,0 L 25.0625,4.1757812 C 24.718711,4.0573829 24.35965,4 24,4 Z"/> </g> </svg>
STICON
cat > "${BASE_DIR}/homer/icons/st-vpn-off.svg" <<'STICON'
<svg version="1" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" enable-background="new 0 0 48 48"> <path fill="#424242" d="M24,4c-5.5,0-10,4.5-10,10v4h4v-4c0-3.3,2.7-6,6-6s6,2.7,6,6h4C34,8.5,29.5,4,24,4z"/> <path fill="#FB8C00" d="M36,44H12c-2.2,0-4-1.8-4-4V22c0-2.2,1.8-4,4-4h24c2.2,0,4,1.8,4,4v18C40,42.2,38.2,44,36,44z"/> <circle fill="#C76E00" cx="24" cy="31" r="3"/> </svg>
STICON
cat > "${BASE_DIR}/homer/icons/st-disque.svg" <<'STICON'
<svg version="1" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" enable-background="new 0 0 48 48"> <path fill="#FFA000" d="M38,12H22l-4-4H8c-2.2,0-4,1.8-4,4v24c0,2.2,1.8,4,4,4h31c1.7,0,3-1.3,3-3V16C42,13.8,40.2,12,38,12z"/> <path fill="#FFCA28" d="M42.2,18H15.3c-1.9,0-3.6,1.4-3.9,3.3L8,40h31.7c1.9,0,3.6-1.4,3.9-3.3l2.5-14C46.6,20.3,44.7,18,42.2,18z"/> </svg>
STICON
cat > "${BASE_DIR}/homer/icons/st-cpu.svg" <<'STICON'
<svg version="1" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48" enable-background="new 0 0 48 48"> <path fill="#FF9800" d="M44,18v-4H34V4h-4v10h-4V4h-4v10h-4V4h-4v10H4v4h10v4H4v4h10v4H4v4h10v10h4V34h4v10h4V34h4v10h4V34h10v-4H34 v-4h10v-4H34v-4H44z"/> <path fill="#4CAF50" d="M8,12v24c0,2.2,1.8,4,4,4h24c2.2,0,4-1.8,4-4V12c0-2.2-1.8-4-4-4H12C9.8,8,8,9.8,8,12z"/> <path fill="#37474F" d="M31,31H17c-1.1,0-2-0.9-2-2V19c0-1.1,0.9-2,2-2h14c1.1,0,2,0.9,2,2v10C33,30.1,32.1,31,31,31z"/> </svg>
STICON
cat > "${BASE_DIR}/homer/icons/st-ram.svg" <<'STICON'
<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" version="1.1"> <rect style="opacity:0.2" width="52" height="32" x="6" y="17" rx="2.6" ry="2.6"/> <rect style="fill:#419d45" width="52" height="32" x="6" y="16" rx="2.6" ry="2.6"/> <g style="opacity:0.2"> <rect width="9" height="15" x="9" y="24" rx="1" ry="1"/> <rect width="9" height="15" x="21" y="24" rx="1" ry="1"/> <rect width="9" height="15" x="34" y="24" rx="1" ry="1"/> <rect width="9" height="15" x="46" y="24" rx="1" ry="1"/> </g> <g style="opacity:0.2" transform="translate(0,1)"> <rect width="3" height="4" x="10" y="45"/> <rect width="3" height="4" x="14" y="45"/> <rect width="3" height="4" x="18" y="45"/> <rect width="3" height="4" x="22" y="45"/> <rect width="3" height="4" x="26" y="45"/> <rect width="3" height="4" x="31" y="45"/> <rect width="3" height="4" x="35" y="45"/> <rect width="3" height="4" x="39" y="45"/> <rect width="3" height="4" x="43" y="45"/> <rect width="3" height="4" x="47" y="45"/> <rect width="3" height="4" x="51" y="45"/> </g> <g style="fill:#f8c44e"> <rect width="3" height="4" x="10" y="45"/> <rect width="3" height="4" x="14" y="45"/> <rect width="3" height="4" x="18" y="45"/> <rect width="3" height="4" x="22" y="45"/> <rect width="3" height="4" x="26" y="45"/> <rect width="3" height="4" x="31" y="45"/> <rect width="3" height="4" x="35" y="45"/> <rect width="3" height="4" x="39" y="45"/> <rect width="3" height="4" x="43" y="45"/> <rect width="3" height="4" x="47" y="45"/> <rect width="3" height="4" x="51" y="45"/> </g> <g style="fill:#37474f"> <rect width="9" height="15" x="9" y="23" rx="1" ry="1"/> <rect width="9" height="15" x="21" y="23" rx="1" ry="1"/> <rect width="9" height="15" x="34" y="23" rx="1" ry="1"/> <rect width="9" height="15" x="46" y="23" rx="1" ry="1"/> </g> <path style="fill:#ffffff;opacity:0.1" d="M 8.5996 16 C 7.1592 16 6 17.159 6 18.6 L 6 19.6 C 6 18.159 7.1592 17 8.5996 17 L 55.4 17 C 56.841 17 58 18.159 58 19.6 L 58 18.6 C 58 17.159 56.841 16 55.4 16 L 8.5996 16 z"/> <g style="opacity:0.1;fill:#ffffff"> <path d="M 10,23 C 9.446,23 9,23.446 9,24 V 25 C 9,24.446 9.446,24 10,24 H 17 C 17.554,24 18,24.446 18,25 V 24 C 18,23.446 17.554,23 17,23 Z"/> <path d="M 22,23 C 21.446,23 21,23.446 21,24 V 25 C 21,24.446 21.446,24 22,24 H 29 C 29.554,24 30,24.446 30,25 V 24 C 30,23.446 29.554,23 29,23 Z"/> <path d="M 35,23 C 34.446,23 34,23.446 34,24 V 25 C 34,24.446 34.446,24 35,24 H 42 C 42.554,24 43,24.446 43,25 V 24 C 43,23.446 42.554,23 42,23 Z"/> <path d="M 47,23 C 46.446,23 46,23.446 46,24 V 25 C 46,24.446 46.446,24 47,24 H 54 C 54.554,24 55,24.446 55,25 V 24 C 55,23.446 54.554,23 54,23 Z"/> </g> </svg>
STICON

# Une ligne par carte : groupe|conteneur(s) surveillé(s)|nom|logo|icône de repli|url|résumé|description.
# Le résumé s'affiche à côté du nom ("Jellyfin – Films et séries") : nom + résumé <= ~26 caractères.
# Description sur 1 ligne : <= ~42 caractères (au-delà, coupée par "…" sur un écran 1366 px).
# Plusieurs conteneurs = la carte prend l'état du pire (ex. qBittorrent est injoignable si le VPN tombe).
# Les identifiants ne sont pas sur les cartes (texte cliquable = pas copiable) : voir le bandeau d'état.
PW="${AUTHENTIK_BOOTSTRAP_PASSWORD}"
HOMER_ITEMS=$(cat <<EOF
Multimédia|pont-web|Le Pont|pont|fas fa-compass|${SCHEMA}://pont.${SSO_DOMAIN}|Tout en un|Films, séries, musique, demandes et téléchargements au même endroit.
Multimédia|jellyfin|Jellyfin|jellyfin|fas fa-play-circle|${SCHEMA}://jellyfin.${SSO_DOMAIN}|Films et séries|Films, séries et TV en direct, comme un Netflix maison.
Multimédia|plex|Plex|plex|fas fa-play-circle|${SCHEMA}://plex.${SSO_DOMAIN}/web|Films et séries|Films et séries avec Plex (compte plex.tv).
Multimédia|navidrome|Navidrome|navidrome|fas fa-music|${SCHEMA}://navidrome.${SSO_DOMAIN}|Musique|Écouter de la musique, comme sur Spotify, et les radios en direct.
Multimédia|airsonic|Airsonic|airsonic|fas fa-music|${SCHEMA}://airsonic.${SSO_DOMAIN}|Musique|Écouter la musique avec Airsonic-Advanced.
Multimédia|calibreweb|Calibre-Web|calibre-web|fas fa-book|${SCHEMA}://calibreweb.${SSO_DOMAIN}|Livres|Lire des livres dans le navigateur ou sur une liseuse.
Multimédia|invidious invidious-companion invidious-db|Invidious|invidious|fab fa-youtube|${SCHEMA}://invidious.${SSO_DOMAIN}|YouTube|YouTube sans publicité ni compte Google.
Multimédia|metube|MeTube|metube|fab fa-youtube|${SCHEMA}://metube.${SSO_DOMAIN}|Télécharger|Télécharger une vidéo, ou seulement sa musique.
Demandes et téléchargements|seerr|Seerr|jellyseerr|fas fa-list|${SCHEMA}://seerr.${SSO_DOMAIN}|Demandes|Pour demander un film ou une série.
Demandes et téléchargements|lidarr|Lidarr|lidarr|fas fa-headphones|${SCHEMA}://lidarr.${SSO_DOMAIN}|Musique|Pour demander une discographie, un album ou un single.
Demandes et téléchargements|bindery gluetun|Bindery|bindery|fas fa-book-open|${SCHEMA}://bindery.${SSO_DOMAIN}|Livres|Suivre un auteur ou chercher un livre : il arrive dans Calibre-Web.
Demandes et téléchargements|radarr|Radarr|radarr|fas fa-film|${SCHEMA}://radarr.${SSO_DOMAIN}|Films|Les coulisses des films. Rien à y faire au quotidien.
Demandes et téléchargements|sonarr|Sonarr|sonarr|fas fa-tv|${SCHEMA}://sonarr.${SSO_DOMAIN}|Séries|Les coulisses des séries. Rien à y faire au quotidien.
Admin:Pilotage|appareils-web|Réglages|reglages|fas fa-sliders-h|${SCHEMA}://reglages.${SSO_DOMAIN}|Options|Tous les réglages du navire, en quelques clics
Admin:Pilotage|appareils-web|Appareils|appareils|fas fa-network-wired|${SCHEMA}://appareils.${SSO_DOMAIN}|Réseau|Autoriser ou bloquer un appareil
Admin:Pilotage|authentik-server authentik-worker postgresql authentik-redis|Authentik|authentik|fas fa-key|${SCHEMA}://auth.${SSO_DOMAIN}/if/admin/|SSO|Un seul compte pour tous les services
Admin:Pilotage|pihole|Pi-hole|pi-hole|fas fa-shield-alt|${SCHEMA}://pihole.${SSO_DOMAIN}/admin/|DNS|Bloque les pubs pour toute la maison
Admin:Surveillance|@bilan|Santé du navire|bilan|fas fa-stethoscope|${SCHEMA}://reglages.${SSO_DOMAIN}|Bilan du matin|Bilan refait chaque matin, mises à jour, sauvegarde, arrêt du serveur
Admin:Surveillance|@disques|Stockage|disques|fas fa-hdd|${SCHEMA}://reglages.${SSO_DOMAIN}|Disques|Place libre, part de chaque sorte de média, ménage, disques USB et NAS
Admin:Surveillance|uptimekuma|Uptime Kuma|uptime-kuma|fas fa-heartbeat|${SCHEMA}://kuma.${SSO_DOMAIN}|Supervision|Teste chaque service toutes les minutes
Admin:Surveillance|portainer|Portainer|portainer|fas fa-ship|${SCHEMA}://portainer.${SSO_DOMAIN}|Conteneurs|Redémarrer, voir les journaux
Admin:Coulisses des téléchargements|prowlarr flaresolverr gluetun|Prowlarr|prowlarr|fas fa-search|${SCHEMA}://prowlarr.${SSO_DOMAIN}|Indexeurs|Les sites où chercher films, séries et musique
Admin:Coulisses des téléchargements|qbittorrent gluetun$([[ "$CROSS_SEED_ACTIF" == true ]] && echo " crossseed")|qBittorrent|qbittorrent|fas fa-magnet|${SCHEMA}://qbittorrent.${SSO_DOMAIN}|Torrents|Téléchargements, toujours via le VPN
Admin:Coulisses des téléchargements|qbittorrent|Peer-to-Peer|ratio|fas fa-balance-scale|${SCHEMA}://reglages.${SSO_DOMAIN}|Partage|Trackers privés, partage, ratio de chaque site
Admin:Coulisses des téléchargements|autobrr|autobrr|autobrr|fas fa-bolt|${SCHEMA}://autobrr.${SSO_DOMAIN}|Ratio|Torrents gratuits des trackers privés
Admin:Coulisses des téléchargements|bazarr|Bazarr|bazarr|fas fa-closed-captioning|${SCHEMA}://bazarr.${SSO_DOMAIN}|Sous-titres|Sous-titres français, réglés d'office
EOF
)
# Version légère : pas de carte pour les services retirés (Authentik, Invidious, Uptime Kuma). Repérés par leur 1er
# conteneur (2e champ) : la carte disparaît aussi du statut (homer-cards.txt est dérivé de cette liste).
if [[ "$LIGHT" == true ]]; then
  HOMER_ITEMS=$(grep -vE '^[^|]*\|(authentik-server|invidious|uptimekuma)[ |]' <<<"$HOMER_ITEMS")
fi
[[ "$BAZARR_ACTIF" == true ]] || HOMER_ITEMS=$(grep -vE '^[^|]*\|bazarr\|' <<<"$HOMER_ITEMS")
# Autres lecteurs (PLEX, AIRSONIC) : carte seulement s'ils sont installés. « remplace » : leur carte prend la place de
# Jellyfin (ou Navidrome) sur l'accueil ; celui-ci, toujours là en coulisses, passe dans l'Administration.
[[ "$PLEX_ACTIF" == true ]] || HOMER_ITEMS=$(grep -vE '^[^|]*\|plex\|' <<<"$HOMER_ITEMS")
[[ "$AIRSONIC_ACTIF" == true ]] || HOMER_ITEMS=$(grep -vE '^[^|]*\|airsonic\|' <<<"$HOMER_ITEMS")
[[ "$PONT_ACTIF" == true ]] || HOMER_ITEMS=$(grep -vE '^[^|]*\|pont-web\|' <<<"$HOMER_ITEMS")
if [[ "$PLEX_ACTIF" == true && "$PLEX" == remplace ]]; then
  HOMER_ITEMS=$(sed -E -e 's/^Multimédia\|jellyfin\|([^|]*\|[^|]*\|[^|]*\|[^|]*)\|Films et séries\|.*/Admin:Pilotage|jellyfin|\1|Moteur|Le moteur des films : demandes, ménage, TV en direct/' <<<"$HOMER_ITEMS")
fi
if [[ "$AIRSONIC_ACTIF" == true && "$AIRSONIC" == remplace ]]; then
  HOMER_ITEMS=$(sed -E -e 's/^Multimédia\|navidrome\|([^|]*\|[^|]*\|[^|]*\|[^|]*)\|Musique\|.*/Admin:Pilotage|navidrome|\1|Moteur|Le moteur de la musique : découvertes, paroles, radios/' <<<"$HOMER_ITEMS")
fi
# cross-seed n'a pas de carte : son état passe par le voyant de qBittorrent (ajouté plus haut s'il est actif), pas par
# une pastille de plus dans le bandeau.
[[ "$FREELEECH_ACTIF" == true ]] || HOMER_ITEMS=$(grep -vE '^[^|]*\|autobrr\|' <<<"$HOMER_ITEMS")   # carte Bazarr : seulement s'il est installé
# Sans téléchargements : pas de carte pour la chaîne torrent (ni de port de secours, dérivé de cette liste)
[[ "$DL" == true ]] || HOMER_ITEMS=$(grep -vE '^[^|]*\|(seerr|lidarr|bindery|radarr|sonarr|bazarr|prowlarr|qbittorrent)[ |]' <<<"$HOMER_ITEMS")
# Liens de secours (appareils dont le DNS ne connaît pas *.${SSO_DOMAIN} : box qui impose ses DNS, Tailscale sans DNS…).
# Chaque service a aussi un port à lui sur le serveur, http://${NODE_IP}:81xx, servi par Traefik sans aucun nom à
# résoudre. Les cartes de l'accueil passent par assets/relais.html : sur chaque appareil, le navigateur essaie de joindre
# accueil.${SSO_DOMAIN} ; s'il y arrive -> adresse habituelle (SSO), sinon -> adresse de secours (test refait à chaque
# nouvel onglet). Le SSO d'Authentik ne marche que sous le domaine : en secours, les applis qui ont leur propre écran de
# connexion s'ouvrent directement (libre), les autres demandent la fenêtre du navigateur (admin + mot de passe commun).
# Les en-têtes X-authentik-* envoyés par le navigateur sont effacés sur ces ports (personne ne peut s'en faire passer).
# Le pare-feu les réserve, comme le reste, aux appareils de confiance (et à Tailscale).
declare -A SECOURS_PORT=([jellyfin]=8096 [plex]=32400 [airsonic]=8118 [navidrome]=8102 [calibreweb]=8103 [invidious]=8104 [seerr]=8105 [metube]=8106
  [radarr]=8107 [sonarr]=8108 [lidarr]=8109 [bindery]=8110 [bazarr]=8111 [reglages]=8112 [appareils]=8113 [kuma]=8114
  [portainer]=8115 [pihole]=8116 [prowlarr]=8117 [pont]=8120 [qbittorrent]=8080)
# qBittorrent sur 8080 : il refuse une adresse dont le port n'est pas le sien (8080), et sa protection contre les
# requêtes forgées (CSRF) exige que l'adresse du navigateur et celle qu'il reçoit soient les mêmes. Dans Traefik, ce
# point d'entrée écoute sur 8119 (8080 y est déjà pris).
declare -A SECOURS_INTERNE=([qbittorrent]=8119)
# hote : l'appli n'accepte que son nom habituel (*Arr : « Invalid Hostname » ; Pi-hole : 403) -> Traefik le lui présente.
declare -A SECOURS_MODE=([navidrome]=libre [airsonic]=libre [calibreweb]=libre [invidious]=libre [seerr]=libre [portainer]=libre
  [reglages]=page [appareils]=page [pont]=page [pihole]=hote [radarr]=hote [sonarr]=hote [lidarr]=hote [prowlarr]=hote
  [bazarr]=hote)   # les autres : admin (fenêtre du navigateur)
declare -A SECOURS_SVC=([kuma]=uptimekuma [reglages]=appareils [appareils]=appareils)   # service Traefik, si autre nom
declare -A SECOURS_URL=() SECOURS_NORMAL=()   # nom court (1re partie de l'adresse) -> adresses de secours / habituelle
SECOURS_CMD="" SECOURS_PORTS="" SECOURS_LABELS=""
while IFS='|' read -r _ _ _ _ _ _url _; do
  [[ "$_url" =~ ^https?://([a-z0-9-]+)\.${SSO_DOMAIN//./\\.}(/.*)?$ ]] || continue
  _n=${BASH_REMATCH[1]}; _p=${SECOURS_PORT[$_n]:-}; [[ -n "$_p" ]] || continue
  # Plusieurs cartes vers la même appli (Réglages, Bilan et Disques : reglages.<domaine>) : un seul lien de secours,
  # sinon le point d'entrée et le port de Traefik seraient déclarés plusieurs fois.
  [[ -n "${SECOURS_URL[$_n]:-}" ]] && continue
  SECOURS_URL[$_n]="http://${NODE_IP}:${_p}${BASH_REMATCH[2]}"; SECOURS_NORMAL[$_n]=$_url
  [[ "$_n" == jellyfin || "$_n" == plex ]] && continue   # Jellyfin, Plex : déjà joignables directement (ports 8096, 32400)
  case "${SECOURS_MODE[$_n]:-admin}" in
    libre) _mw="secours-propre@docker" ;;
    admin) _mw="secours-auth@docker,secours-propre@docker" ;;
    hote)  _mw="secours-auth@docker,secours-propre@docker,secours-hote-${_n}@docker" ;;
    page)  _mw="secours-auth@docker,secours-propre@docker,secours-admin@docker,secours-hote-${_n}@docker,appareils-jeton@docker" ;;
  esac
  # Le Pont en secours : le mot de passe commun vaut connexion « admin » (son compte Jellyfin, ses reprises), sinon il
  # verrait un anonyme, sans bibliothèque (« Aucun compte Jellyfin à ton nom »)
  [[ "$_n" == pont ]] && _mw="${_mw/secours-admin@docker/secours-admin@docker,secours-nom-admin@docker}"
  # Bouton « retour à l'accueil » (BOUTON_ACCUEIL), sauf sur les pages Réglages et Appareils, et sur Le Pont (qui est l'accueil)
  [[ "$BOUTON_ACCUEIL" == true && ! "$_n" =~ ^(reglages|appareils|pont)$ ]] && _mw+=",pavillon-secours@docker"
  SECOURS_CMD+="      - \"--entrypoints.s-${_n}.address=:${SECOURS_INTERNE[$_n]:-$_p}\""$'\n'
  SECOURS_PORTS+="      - \"${_p}:${SECOURS_INTERNE[$_n]:-$_p}\"   # secours : ${_n}"$'\n'
  # shellcheck disable=SC1078,SC1079  # chaîne volontairement sur plusieurs lignes (bloc YAML)
  SECOURS_LABELS+="      traefik.http.routers.s-${_n}.rule: PathPrefix(\`/\`)
      traefik.http.routers.s-${_n}.entrypoints: s-${_n}
      traefik.http.routers.s-${_n}.service: ${SECOURS_SVC[$_n]:-$_n}@docker
      traefik.http.routers.s-${_n}.middlewares: ${_mw}"$'\n'
  [[ "${SECOURS_MODE[$_n]:-}" == hote || "${SECOURS_MODE[$_n]:-}" == page ]] && \
    SECOURS_LABELS+="      traefik.http.middlewares.secours-hote-${_n}.headers.customrequestheaders.Host: ${_n}.\${SSO_DOMAIN}"$'\n'
done <<<"$HOMER_ITEMS"
# Documentation : deux manuels posés à côté du script (+ dossiers d'images et de polices), copiés dans homer/doc.
#   - ArrMada_Manuel_Equipage (la famille) : menus « Manuel en ligne » / « Manuel PDF » de l'accueil et de l'Aide rapide ;
#   - ArrMada_Manuel_Capitaine (l'administrateur) : menus « Manuel du capitaine » / « PDF du capitaine » de la page
#     Administration, qui a son propre menu (Homer : une page qui définit « links » remplace celui de l'accueil).
# Manuel absent = pas de lien. ?v= : empreinte du fichier, contre le cache de l'appli Homer.
HOMER_DOC_LINKS=""; HOMER_DOC_LINKS_ADMIN=""
rm -rf "${BASE_DIR}/homer/doc"
homer_lien_doc() {   # $1 = fichier, $2 = nom dans le menu, $3 = icône ; écrit l'entrée YAML (rien si le fichier manque)
  [[ -f "${SCRIPT_DIR}/$1" ]] || return 0
  mkdir -p "${BASE_DIR}/homer/doc"; cp -f "${SCRIPT_DIR}/$1" "${BASE_DIR}/homer/doc/"
  printf '\n  - name: "%s"\n    icon: "%s"\n    url: "assets/doc/%s?v=%s"\n    target: "_blank"' "$2" "$3" "$1" "$(md5sum "${SCRIPT_DIR}/$1" | cut -c1-8)"
}
HOMER_DOC_LINKS+=$(homer_lien_doc ArrMada_Manuel_Equipage.html "Manuel en ligne" "fas fa-book-open")
HOMER_DOC_LINKS+=$(homer_lien_doc ArrMada_Manuel_Equipage.pdf "Manuel PDF" "fas fa-file-pdf")
HOMER_DOC_LINKS_ADMIN+=$(homer_lien_doc ArrMada_Manuel_Capitaine.html "Manuel du capitaine" "fas fa-book-open")
HOMER_DOC_LINKS_ADMIN+=$(homer_lien_doc ArrMada_Manuel_Capitaine.pdf "PDF du capitaine" "fas fa-file-pdf")
# (Page « Soutenir ArrMada » : pas de lien dans ce menu, celui du pied de page suffit.)
if [[ -d "${BASE_DIR}/homer/doc" ]]; then
  for _d in images fonts; do   # captures et schémas, polices web (Inter, Inconsolata), communs aux deux manuels
    [[ -d "${SCRIPT_DIR}/ArrMada_Documentation_${_d}" ]] && cp -rf "${SCRIPT_DIR}/ArrMada_Documentation_${_d}" "${BASE_DIR}/homer/doc/"
  done
fi
[[ -n "$HOMER_DOC_LINKS" ]] || warn "Manuel de l'équipage absent (${SCRIPT_DIR}/ArrMada_Manuel_Equipage.html) : pas de lien Manuel dans le menu Homer."
[[ -n "$HOMER_DOC_LINKS_ADMIN" ]] || warn "Manuel du capitaine absent (${SCRIPT_DIR}/ArrMada_Manuel_Capitaine.html) : pas de lien dans le menu Administration."
# Menu du haut, commun aux pages (le manuel change selon la page : voir plus haut)
HOMER_MENU=$'  - name: "Accueil"\n    icon: "fas fa-home"\n    url: "#"\n  - name: "Administration"\n    icon: "fas fa-tools"\n    url: "#admin"\n  - name: "Aide rapide"\n    icon: "fas fa-question-circle"\n    url: "#aide"'
declare -A HOMER_GROUP_ICON=(["Multimédia"]="fas fa-photo-video" ["Demandes et téléchargements"]="fas fa-download"
  ["Pilotage"]="fas fa-compass" ["Surveillance"]="fas fa-heartbeat" ["Coulisses des téléchargements"]="fas fa-cogs")
# Cartes d'une page Homer : groupes « Admin:… » sur la page Administration (#admin), les autres sur l'accueil.
# $1 = admin|accueil. Chaque carte est aussi notée dans homer-cards.txt (voyants du bandeau, toutes pages confondues).
homer_cartes() {
  local grp cts name slug fa url short desc prev="" n
  while IFS='|' read -r grp cts name slug fa url short desc; do
    [[ -z "$grp" ]] && continue
    # Adresse de secours connue : la carte passe par la page relais (choix fait par le navigateur de chaque appareil)
    [[ "$url" =~ ^https?://([a-z0-9-]+)\. ]] && n=${BASH_REMATCH[1]} || n=""
    [[ -n "$n" && -n "${SECOURS_URL[$n]:-}" ]] && url="assets/relais.html?s=${n}"
    [[ "$slug" == disques ]] && url+=$([[ "$url" == *\?* ]] && echo "&" || echo "?")"v=disques#disques"   # vue « Stockage » de la page Réglages (voyant à part)
    [[ "$slug" == bilan ]] && url+=$([[ "$url" == *\?* ]] && echo "&" || echo "?")"v=bilan#sante"  # vue « Santé » de la page Réglages
    [[ "$slug" == ratio ]] && url+=$([[ "$url" == *\?* ]] && echo "&" || echo "?")"v=ratio#ratio"  # vue « Peer-to-Peer » de la page Réglages
    if [[ "$grp" == Admin:* ]]; then [[ "$1" == admin ]] || continue; grp=${grp#Admin:}; else [[ "$1" == accueil ]] || continue; fi
    if [[ "$grp" != "$prev" ]]; then
      printf '  - name: "%s"\n    icon: "%s"\n    items:\n' "$grp" "${HOMER_GROUP_ICON[$grp]}"; prev="$grp"
    fi
    printf '      - name: "%s – %s"\n' "$name" "$short"
    if homer_logo "$slug"; then printf '        logo: "assets/icons/%s.svg"\n' "$slug"; else printf '        icon: "%s"\n' "$fa"; fi
    printf '        url: "%s"\n        subtitle: "%s"\n' "$url" "$desc"
    printf '%s|%s\n' "$cts" "$url" >> "${BASE_DIR}/scripts/homer-cards.txt"   # lu par stack-status.sh
  done <<<"$HOMER_ITEMS"
}
# Choix de la langue (liste à côté des boutons de thème) : Homer n'a pas d'option pour un script à lui, et son cache
# hors-ligne (service worker) garde une copie de sa page. Le pied de page, lui, vient de config.yml, toujours relu :
# une image vide y charge langue.js (événement onerror, une seule fois par page).
LANGUE_CHARGEUR='<img hidden alt="" src="data:," onerror="this.remove();if(!window.arrmadaLangue){window.arrmadaLangue=1;var s=document.createElement(&quot;script&quot;);s.src=&quot;assets/langue.js&quot;;document.head.appendChild(s)}">'

{
  cat <<EOF
title: "${DISPLAY_NAME}"
documentTitle: "${DISPLAY_NAME}"   # titre de l'onglet du navigateur : court
subtitle: "Films, musique, livres et bien plus encore"
$([[ -n "$HOMER_LOGO_FILE" ]] && echo "logo: \"assets/${HOMER_LOGO_FILE}\"")
theme: default
defaults:
  colorTheme: dark   # sombre par défaut sur tous les navigateurs, même rendu partout (bouton demi-cercle du menu pour changer)
columns: "2"
stylesheet:
  - "assets/custom.css"
footer: '<p>$( if [[ "$SOUTIEN_ACTIF" == true ]]; then printf 'Pour soutenir le projet ArrMada, c&#8217;est par <a href="assets/soutien.html" target="_blank">ici</a>'; elif [[ -n "$ARRMADA_DEPOT" ]]; then printf '<a href="%s" target="_blank" rel="noopener">ArrMada</a>' "$(html_esc "$ARRMADA_DEPOT")"; else printf 'ArrMada'; fi )</p>${LANGUE_CHARGEUR}'

# Menu du haut (Homer n'a pas de sous-menus : noms explicites). "#admin" et "#aide" chargent assets/admin.yml et
# assets/aide.yml (pages Homer supplémentaires : même bandeau, autres cartes ; aide.yml garde ce menu, admin.yml a le
# sien, avec le manuel du capitaine). Manuels : voir HOMER_DOC_LINKS. Compte et déconnexion : carte Authentik.
links:
${HOMER_MENU}${HOMER_DOC_LINKS}

# Bandeau d'état : contenu remplacé chaque minute par assets/status.json (généré par stack-status.timer),
# qui colore aussi la LED de chaque carte (vert/orange/rouge).
message:
  url: "assets/status.json"
  # Homer (depuis 26.12) retire les onclick et <style> des messages distants : status.json est écrit par stack-status.sh
  # lui-même (rien venant du web), et sans eux plus de copie des identifiants au clic ni de mise en page du bandeau.
  sanitize: false
  refreshInterval: 10000   # 10 s : en changeant de page (Administration, Aide), Homer n'affiche le statut qu'au rafraîchissement suivant
  style: "is-dark"
  icon: "fas fa-heartbeat"
  title: "État des applications"
  content: "Chargement du statut…"

services:
EOF
  : > "${BASE_DIR}/scripts/homer-cards.txt"
  homer_cartes accueil
} > "${BASE_DIR}/homer/config.yml"
# Page « Administration » (lien du menu) : les outils du capitaine, rangés à part pour alléger l'accueil de la famille.
# Le bandeau d'état (identifiants, voyants) y est le même que sur l'accueil.
# Son menu remplace celui de l'accueil (Homer : clé « links » d'une page) : le manuel du capitaine au lieu de celui de l'équipage.
{ printf 'subtitle: "Administration"\ncolumns: "3"\nlinks:\n%s%s\nservices:\n' "$HOMER_MENU" "$HOMER_DOC_LINKS_ADMIN"; homer_cartes admin; } > "${BASE_DIR}/homer/admin.yml"
# Page relais des cartes (voir « Liens de secours ») : adresse habituelle si cet appareil joint accueil.${SSO_DOMAIN},
# adresse de secours sinon. Résultat gardé pour l'onglet (sessionStorage) : un seul essai, ~0,1 s, au 1er clic.
_relais_json=$(for _n in "${!SECOURS_URL[@]}"; do printf '%s\t%s\t%s\n' "$_n" "${SECOURS_NORMAL[$_n]}" "${SECOURS_URL[$_n]}"; done \
  | jq -Rnc '[inputs | split("\t") | {key: .[0], value: [.[1], .[2]]}] | from_entries')
printf '<svg xmlns="http://www.w3.org/2000/svg" width="1" height="1"/>\n' > "${BASE_DIR}/homer/relais.svg"
cat > "${BASE_DIR}/homer/relais.html" <<RELAIS
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${NAVIRE_NOM}</title>
<style>body{margin:0;height:100vh;display:grid;place-items:center;background:#1a1a1a;color:#bbb;font:16px system-ui,sans-serif}</style>
</head><body><p>Ouverture…</p>
<script>
// Généré par ${SCRIPT_NAME} : choisit, pour CET appareil, l'adresse habituelle ou l'adresse de secours (sans DNS).
const CARTES = ${_relais_json}, DOMAINE = "${SSO_DOMAIN}";
const c = CARTES[new URLSearchParams(location.search).get("s")];
const aller = u => location.replace(u + location.hash);   // l'ancre suit (#sante : carte Bilan)
if (!c) aller("./../");
else if (location.hostname.endsWith("." + DOMAINE)) aller(c[0]);   // accueil ouvert par son nom : le DNS marche
else {
  const memo = sessionStorage.getItem("arrmada-dns");
  if (memo) aller(memo === "ok" ? c[0] : c[1]);
  else {
    let fini = false;
    const fin = ok => { if (fini) return; fini = true; sessionStorage.setItem("arrmada-dns", ok ? "ok" : "secours"); aller(ok ? c[0] : c[1]); };
    const img = new Image();
    img.onload = () => fin(true); img.onerror = () => fin(false);
    setTimeout(() => fin(false), 2500);
    img.src = "${SCHEMA}://accueil." + DOMAINE + "/assets/relais.svg?" + Date.now();
  }
}
</script></body></html>
RELAIS
# Page « VPN en cours de reconnexion » : affichée à la place de qBittorrent/Prowlarr/Bindery quand Gluetun redémarre
# (Traefik retire alors leurs adresses, qui tombaient sur l'accueil : « No configuration found ») ou quand ils ne
# répondent pas (Bad Gateway). Se recharge seule jusqu'au retour du service. Voir les labels de homer et de gluetun.
cat > "${BASE_DIR}/homer/indisponible.html" <<'INDISPO'
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="15"><meta http-equiv="Cache-Control" content="no-store">
<title>Reconnexion en cours</title>
<style>body{margin:0;min-height:100vh;display:grid;place-items:center;background:#1b2430;color:#d8dde5;font:17px system-ui,sans-serif;text-align:center}
main{max-width:34em;padding:2em}h1{font-size:1.4em;margin:.3em 0}p{color:#aab3c0;line-height:1.5}.v{font-size:3em}small{color:#7d8796;font-size:.8em}</style>
</head><body><main><div class="v">⛵</div>
<h1>Le VPN hisse les voiles</h1>
<p>Cette page passe par le VPN (le tunnel qui protège les téléchargements), qui se reconnecte en ce moment.
Elle revient en général en une ou deux minutes, et se recharge toute seule : rien à faire.</p>
<p>Toujours là dans 5 minutes ? Prévenez le capitaine.<br><small>Capitaine : manuel, chapitre 6 (« Bad Gateway »).</small></p>
<script>
if (!/^fr/i.test(navigator.language || "")) {
  document.documentElement.lang = "en"; document.title = "Reconnecting";
  document.querySelector("h1").textContent = "The VPN is raising its sails";
  const p = document.querySelectorAll("p");
  p[0].textContent = "This page goes through the VPN (the tunnel that protects downloads), which is reconnecting right now. It usually comes back within a minute or two and reloads by itself: nothing to do.";
  p[1].innerHTML = "Still here in 5 minutes? Let the captain know.<br><small>Captain: manual, chapter 6 (« Bad Gateway »).</small>";
}
</script>
</main></body></html>
INDISPO
# Page « Soutenir ArrMada » : liens de dons de l'auteur (voir ARRMADA_DON_* dans la CONFIG), lien dans le menu
# Administration et en bas de l'accueil. Sans lien de don : les autres façons d'aider.
if [[ "$SOUTIEN_ACTIF" == true ]]; then
  _boutons="" _crypto=""
  # Don mensuel (PayPal, récurrent) en premier : quelques euros chaque mois font plus pour le projet qu'un don isolé
  [[ -n "$ARRMADA_DON_PAYPAL" ]] && _boutons+="<div class=\"d d1\"><b>💳 Don mensuel</b><span>Montant libre, chaque mois ou une seule fois. Le mensuel est le plus utile, même 1 ou 2 €.</span><a class=\"b\" href=\"$(html_esc "$ARRMADA_DON_PAYPAL")\" target=\"_blank\" rel=\"noopener\">Donner avec PayPal</a></div>"
  [[ -n "$ARRMADA_DON_CAFE" ]] && _boutons+="<div class=\"d\"><b>☕ Un café</b><span>Un petit geste ponctuel, en quelques secondes, sans compte.</span><a class=\"b\" href=\"$(html_esc "$ARRMADA_DON_CAFE")\" target=\"_blank\" rel=\"noopener\">Buy Me a Coffee</a></div>"
  [[ -z "$SOUTIEN_LIENS" ]] && _boutons+="<p class=\"n\">Pas encore de lien de don en place. En attendant, un « merci capitaine ! » fait aussi plaisir.</p>"
  # Cryptomonnaies : logo de la monnaie, QR code (avec le préfixe que comprennent les portefeuilles : bitcoin:, ethereum:…,
  # fabriqué par qrencode à l'installation) et adresse copiée d'un clic. Monnaie inconnue : pastille grise à son initiale.
  _cr_logo() {
    case "${1,,}" in
      bitcoin|btc)   echo '<svg viewBox="0 0 32 32"><circle cx="16" cy="16" r="16" fill="#f7931a"/><g transform="rotate(14 16 16)" fill="none" stroke="#fff" stroke-width="2.6" stroke-linejoin="round"><path d="M12 9h6a3.5 3.5 0 0 1 0 7h-6zM12 16h7a3.5 3.5 0 0 1 0 7h-7z"/><path d="M14 6v3M18 6v3M14 23v3M18 23v3"/></g></svg>' ;;
      ethereum|eth)  echo '<svg viewBox="0 0 32 32"><circle cx="16" cy="16" r="16" fill="#627eea"/><path d="M16 4.5 9 16.3l7 4.1 7-4.1z" fill="#fff"/><path d="M16 4.5v15.9l7-4.1z" fill="#c1ccf7"/><path d="M16 21.8 9 17.7l7 9.8 7-9.8z" fill="#fff"/><path d="M16 21.8v5.7l7-9.8z" fill="#c1ccf7"/></svg>' ;;
      litecoin|ltc)  echo '<svg viewBox="0 0 32 32"><circle cx="16" cy="16" r="16" fill="#345d9d"/><path d="M14 7h4l-2.6 10 4-1.5-.8 3-4 1.5-1 4H24l-1 3H10.6l1.6-6.1-2.4.9.8-3 2.4-.9z" fill="#fff"/></svg>' ;;
      monero|xmr)    echo '<svg viewBox="0 0 32 32"><circle cx="16" cy="16" r="16" fill="#ff6600"/><path d="M6 21V10l10 9 10-9v11h-4v-4l-6 5-6-5v4z" fill="#fff"/></svg>' ;;
      *)             printf '<svg viewBox="0 0 32 32"><circle cx="16" cy="16" r="16" fill="#5b6778"/><text x="16" y="21.5" font-size="15" font-weight="700" text-anchor="middle" fill="#fff" font-family="system-ui,sans-serif">%s</text></svg>' "$(html_esc "${1:0:1}")" ;;
    esac
  }
  _cr_uri() {
    case "${1,,}" in
      bitcoin|btc) echo "bitcoin:$2" ;; ethereum|eth) echo "ethereum:$2" ;; litecoin|ltc) echo "litecoin:$2" ;; monero|xmr) echo "monero:$2" ;; *) echo "$2" ;;
    esac
  }
  if [[ -n "$ARRMADA_DON_CRYPTO" ]]; then
    _crypto+="<h2>Ou en cryptomonnaie</h2><p class=\"n\">Scanner le QR code avec son portefeuille, ou cliquer sur l'adresse pour la copier.</p><div class=\"cg\">"
    IFS='|' read -ra _cr <<<"$ARRMADA_DON_CRYPTO"
    for _c in "${_cr[@]}"; do
      [[ "$_c" == *:* ]] || continue
      _qr=$(qrencode -t SVG -m 2 -l M -o - "$(_cr_uri "${_c%%:*}" "${_c#*:}")" 2>/dev/null | sed '/^<?xml/d; /^<!--/d') || _qr=""
      _crypto+="<div class=\"c\"><div class=\"ct\">$(_cr_logo "${_c%%:*}")<b>$(html_esc "${_c%%:*}")</b></div>${_qr:+<div class=\"qr\">${_qr}</div>}<code onclick=\"cp(this)\" title=\"Copier l'adresse\">$(html_esc "${_c#*:}")</code></div>"
    done
    _crypto+="</div>"
    command -v qrencode >/dev/null 2>&1 || warn "Page Soutenir : qrencode absent, adresses crypto sans QR code (apt install qrencode, puis relancer)."
  fi
  cat > "${BASE_DIR}/homer/soutien.html" <<SOUTIEN
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Soutenir ArrMada</title>
<link rel="icon" href="icons/favicon.ico"><link rel="icon" type="image/svg+xml" href="icons/logo.svg"><link rel="apple-touch-icon" href="icons/apple-touch-icon.png">
<style>*{box-sizing:border-box}body{margin:0;background:#1b2430;color:#d8dde5;font:clamp(16px,1.25vw,19px) system-ui,sans-serif}
main{max-width:66em;margin:0 auto;padding:1em 2em 1.4em}
.haut{display:flex;align-items:center;gap:.8em}.haut h1{font-size:1.6em;margin:0;flex:1;text-align:center;padding-right:7.5em}
.logo{width:56px;height:56px;object-fit:contain;vertical-align:middle;margin-right:.3em}
.acc{padding:.45em .85em;border-radius:10px;background:#2f3d4f;color:#d8dde5;text-decoration:none;font-size:.88em;font-weight:600;white-space:nowrap}.acc:hover{background:#3b4c62}
.intro{text-align:center;margin:.6em auto 0}
.fig{margin:0 auto;display:inline-block}.gif{height:clamp(118px,17vh,190px);max-width:100%;border-radius:10px;display:block;margin:auto}.coffre{width:200px;display:block;margin:auto}
.fig figcaption{margin-top:.35em;font-weight:700;color:#e3b341;font-size:.98em}
.intro p{color:#aab3c0;line-height:1.45;margin:.4em auto 0;max-width:46em;font-size:.95em}
h2{font-size:1.02em;margin:.9em 0 .45em;text-align:center;color:#d8dde5}
.dg{display:grid;grid-template-columns:repeat(auto-fit,minmax(15em,1fr));gap:1.1em;max-width:48em;margin:0 auto}
.d{background:#232f3e;border-radius:14px;padding:.9em 1.2em;display:flex;flex-direction:column;align-items:center;text-align:center;gap:.2em;border:1px solid #2f3d4f}
.d1{border-color:#e3b341}.d b{font-size:1.02em}.d span{font-size:.84em;color:#9aa5b3;line-height:1.4;flex:1}
.b{margin-top:.35em;display:block;width:100%;padding:.6em .8em;border-radius:9px;background:#2f3d4f;color:#d8dde5;font-weight:700;text-decoration:none;font-size:.93em}
.d1 .b{background:#e3b341;color:#1b2430}.b:hover{filter:brightness(1.1)}
.n{font-size:.84em;color:#8f9aa8;text-align:center;margin:-.2em 0 .6em}
.cg{display:grid;grid-template-columns:repeat(auto-fit,minmax(17.5em,1fr));gap:1.1em}
.c{background:#232f3e;border-radius:14px;padding:.75em .9em;display:grid;grid-template-columns:auto 1fr;gap:.35em .8em;align-items:center;border:1px solid #2f3d4f}
.qr{grid-row:1/3;background:#fff;border-radius:8px;padding:4px;line-height:0}.qr svg{width:clamp(88px,11vh,124px);height:clamp(88px,11vh,124px)}
.ct{display:flex;align-items:center;gap:.45em}.ct svg{width:22px;height:22px}.ct b{color:#d8dde5}
code{align-self:start;word-break:break-all;background:#0f151d;padding:.45em .6em;border-radius:8px;cursor:pointer;font-size:.72em;line-height:1.35}
code.ok{outline:2px solid #3fb950}a.r{color:#aab3c0}.pied{margin:1em 0 0}
@media (max-height:760px) and (min-width:761px){body{font-size:15px}.gif{height:100px}.qr svg{width:80px;height:80px}h2{margin:.6em 0 .35em}.intro p{margin-top:.25em}main{padding-top:.6em}.d{padding:.6em 1em}}
@media (max-width:760px){.haut{flex-direction:column;gap:.5em}.haut .acc{align-self:flex-start}.haut h1{padding-right:0;font-size:1.3em}}
</style>
</head><body><main>
<div class="haut"><a class="acc" href="/">🏠 Retour à l'accueil</a><h1><img class="logo" src="${HOMER_LOGO_FILE}" alt="">Soutenir ArrMada</h1></div>
<section class="intro"><figure class="fig">$( if [[ "$SOUTIEN_IMAGE_URL" =~ ^https://[A-Za-z0-9./_?=\&%-]+$ ]]; then printf '<img class="gif" src="%s" alt="" referrerpolicy="no-referrer" onerror="this.hidden=true;this.nextElementSibling.hidden=false">' "$(html_esc "$SOUTIEN_IMAGE_URL")"; fi )<div$( [[ "$SOUTIEN_IMAGE_URL" =~ ^https:// ]] && printf ' hidden' )>@@COFFRE@@</div>$( [[ -n "$SOUTIEN_LEGENDE" ]] && printf '<figcaption>« %s »</figcaption>' "$(html_esc "$SOUTIEN_LEGENDE")" )</figure>
<p>ArrMada est gratuit et libre. S'il vous rend service, un petit coup de pouce l'aide à vivre dans la durée.</p></section>
<h2>Faire un don</h2>
<div class="dg">${_boutons}</div>
${_crypto}
$( [[ -n "$ARRMADA_DEPOT" ]] && printf '<p>Une étoile sur <a class="r" href="%s" target="_blank" rel="noopener">le dépôt du projet</a>, un signalement de bug ou une idée : ça aide aussi.</p>' "$(html_esc "$ARRMADA_DEPOT")" )
<p class="n pied">Aucun paiement n'est jamais fait par le serveur : ces liens ouvrent simplement la page du service choisi.</p>
</main><script>function cp(e){var v=e.textContent,f=function(){e.classList.add('ok');setTimeout(function(){e.classList.remove('ok')},1500)},g=function(){var t=document.createElement('textarea'),o=false,c=function(x){x.clipboardData.setData('text/plain',v);x.preventDefault()};t.value=v;t.setAttribute('readonly','');t.style.cssText='position:fixed;top:0;left:0;width:2em;height:2em;padding:0;border:0;outline:0;background:transparent;color:transparent;font-size:16px';document.body.appendChild(t);t.focus({preventScroll:true});t.select();t.setSelectionRange(0,v.length);document.addEventListener('copy',c);try{o=document.execCommand('copy')}catch(x){}document.removeEventListener('copy',c);t.remove();o?f():window.prompt('📋',v)},n=window.isSecureContext?navigator.clipboard:null;n?n.writeText(v).then(f,g):g()}</script></body></html>
SOUTIEN
  # Coffre au trésor animé (dessin original), image de secours : sans lien d'image, ou si le lien ne répond plus
  _coffre=$(cat <<'COFFRE'
<svg class="coffre" viewBox="0 0 220 150" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="Un coffre au trésor qui crache des pièces d'or">
<style>
.p{animation:saut 2.4s ease-out infinite;transform-box:fill-box;transform-origin:center;opacity:0}
.p2{animation-delay:.4s}.p3{animation-delay:.8s}.p4{animation-delay:1.2s}.p5{animation-delay:1.6s}.p6{animation-delay:2s}
@keyframes saut{0%{opacity:0;transform:translate(0,30px) scale(.6)}15%{opacity:1}60%{opacity:1;transform:translate(var(--x),-58px) rotate(200deg)}100%{opacity:0;transform:translate(calc(var(--x)*1.4),-10px) rotate(360deg)}}
.cv{animation:clap 2.4s ease-in-out infinite;transform-origin:42px 78px}
@keyframes clap{0%,100%{transform:rotate(-26deg)}50%{transform:rotate(-34deg)}}
.ec{animation:luit 1.2s ease-in-out infinite alternate}@keyframes luit{from{opacity:.35}to{opacity:.9}}
@media (prefers-reduced-motion:reduce){.p,.cv,.ec{animation:none}.p{opacity:1}}
</style>
<ellipse cx="110" cy="140" rx="78" ry="7" fill="#0f151d"/>
<ellipse class="ec" cx="110" cy="80" rx="60" ry="14" fill="#ffd54a" opacity=".6"/>
<g fill="#e3b341" stroke="#a87b12" stroke-width="2">
<circle class="p p1" style="--x:-40px" cx="100" cy="82" r="8"/><circle class="p p2" style="--x:30px" cx="115" cy="82" r="7"/>
<circle class="p p3" style="--x:-15px" cx="108" cy="82" r="9"/><circle class="p p4" style="--x:48px" cx="120" cy="82" r="7"/>
<circle class="p p5" style="--x:-55px" cx="96" cy="82" r="7"/><circle class="p p6" style="--x:12px" cx="112" cy="82" r="8"/>
</g>
<rect x="42" y="82" width="136" height="54" rx="6" fill="#7a4a24" stroke="#4a2b12" stroke-width="3"/>
<rect x="42" y="98" width="136" height="7" fill="#c9a227"/><rect x="104" y="92" width="12" height="20" rx="2" fill="#c9a227" stroke="#7a5a10" stroke-width="2"/>
<path d="M60 82v54M160 82v54" stroke="#4a2b12" stroke-width="3"/>
<g class="cv"><path d="M42 80q0-30 68-30t68 30z" fill="#8a5630" stroke="#4a2b12" stroke-width="3"/><path d="M60 78q2-22 50-24M160 78q-2-22-50-24" stroke="#c9a227" stroke-width="5" fill="none"/></g>
</svg>
COFFRE
)
  COFFRE="$_coffre" python3 -I -c 'import os,sys; f=sys.argv[1]; t=open(f,encoding="utf-8").read(); open(f,"w",encoding="utf-8").write(t.replace("@@COFFRE@@",os.environ["COFFRE"]))' "${BASE_DIR}/homer/soutien.html"
else
  rm -f "${BASE_DIR}/homer/soutien.html"
fi
# Identifiants, affichés dans le bandeau d'état (stack-status.sh). Même modèle partout : chaque valeur est une pastille
# grise qu'un clic copie, et chaque ligne finit par « un clic pour copier » (l'infobulle "title" ne s'affiche pas sur
# téléphone). Le mot de passe est masqué (•••, contre les regards par-dessus l'épaule) : sa pastille copie le vrai,
# rangé dans data-v.
# Copie : navigator.clipboard en HTTPS ; en HTTP simple (il n'y existe pas), zone de texte invisible + execCommand, le
# texte étant AUSSI posé dans l'événement « copy » (Firefox Android ne copie pas toujours une sélection invisible) ; si
# le navigateur refuse tout, une petite fenêtre montre la valeur à copier à la main (appui long). Le texte affiché
# (•••) n'est pas celui à copier : la vraie valeur est dans data-v. ${PW} ne contient jamais de guillemets, < > & (voir ADMIN_PASSWORD).
# Texte court pour des personnes non techniques : quoi taper sur une page de connexion, quel profil choisir.
_cp="var e=event.target.closest('.st-cp');if(!e)return;var v=e.dataset.v||e.textContent,f=function(){e.classList.add('st-copied');setTimeout(function(){e.classList.remove('st-copied')},1500)},g=function(){var t=document.createElement('textarea'),o=false,c=function(x){x.clipboardData.setData('text/plain',v);x.preventDefault()};t.value=v;t.setAttribute('readonly','');t.style.cssText='position:fixed;top:0;left:0;width:2em;height:2em;padding:0;border:0;outline:0;background:transparent;color:transparent;font-size:16px';document.body.appendChild(t);t.focus({preventScroll:true});t.select();t.setSelectionRange(0,v.length);document.addEventListener('copy',c);try{o=document.execCommand('copy')}catch(x){}document.removeEventListener('copy',c);t.remove();o?f():window.prompt('📋',v)},n=window.isSecureContext?navigator.clipboard:null;n?n.writeText(v).then(f,g):g()"
_prof="${JELLYFIN_PROFILES%% *}"
# Sans profil partagé (JELLYFIN_PROFILES vide, choix de l'assistant ou de la page Réglages) : chacun son compte personnel
if [[ -n "$_prof" ]]; then
  _creds_famille="<div class=\"st-line\" title=\"Cliquer sur le profil pour le copier\" onclick=\"${_cp}\"><span>ℹ️ <b>Profil Jellyfin / Seerr :</b> <code class=\"st-cp\">${_prof}</code>, sans mot de passe</span><span class=\"st-hint\">👆 clic = copié</span></div>"
  _qui_seerr="profil ${_prof}, sans mot de passe"
  _qui_jellyfin="cliquer sur le profil « ${JELLYFIN_PROFILES} », laisser le mot de passe vide, puis Se connecter (cocher Se souvenir de moi : plus rien à faire ensuite)"
else
  _creds_famille="<div class=\"st-line\"><span>ℹ️ <b>Jellyfin / Seerr :</b> chacun avec son compte personnel, allumé par les parents</span></div>"
  _qui_seerr="avec son compte Jellyfin personnel"
  _qui_jellyfin="se connecter avec son compte personnel, allumé par les parents (cocher Se souvenir de moi : plus rien à faire ensuite)"
fi
cat > "${BASE_DIR}/scripts/homer-creds.html" <<EOF
<div class="st-line" title="Cliquer sur l'utilisateur ou le mot de passe pour le copier" onclick="${_cp}"><span>🔑 <b>Se connecter :</b> utilisateur <code class="st-cp">admin</code>, mot de passe <code class="st-cp st-mask" data-v="${PW}">••••••••••</code></span><span class="st-hint">👆 clic = copié</span></div>
${_creds_famille}
EOF
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/homer-creds.html"; chmod 600 "${BASE_DIR}/scripts/homer-creds.html"

# Page "Aide" (lien du menu) : remplace seulement la liste des services, garde menu et bandeau d'état.
# Qualité : sd / false (720p) / true (1080p) / auto = selon la politique de stockage (STOCKAGE_QUALITE)
ARR_ALLOW_1080P=false; ARR_SD=false; ARR_LEGER=false
case "${QUALITY_ALLOW_1080P,,}" in
  leger) ARR_LEGER=true ;;
  sd) ARR_SD=true ;;
  true) ARR_ALLOW_1080P=true ;;
  auto) case "$STOCKAGE_QUALITE" in leger) ARR_LEGER=true ;; sd) ARR_SD=true ;; true) ARR_ALLOW_1080P=true ;; esac ;;   # politique de stockage
esac
# Tailles maximales (Mo par minute, quality definitions de Radarr et Sonarr : réglage global de l'appli) : [plafond, visée]
# pour la qualité DVD, le 720p et le 1080p. Mini ou 720p léger : 2,6 Go au plus pour un film de 2 h en 720p (HDLight,
# x265 : la HD dans la place d'un DVD) ; Économe : 4,2 Go. Sinon : tailles d'origine (gardées à la première limite).
TAILLE_FICHIERS="${TAILLE_FICHIERS:-auto}"; TAILLES_NIVEAU=""
if [[ "$TAILLE_FICHIERS" != non ]]; then
  if [[ "$ARR_LEGER" == true || "$STOCKAGE_PALIER" == mini ]]; then TAILLES_NIVEAU=mini TAILLES_VALEURS='{"sd":[12,7],"m":[22,12],"hd":[32,18]}'
  elif [[ "$STOCKAGE_PALIER" == econome ]]; then TAILLES_NIVEAU=econome TAILLES_VALEURS='{"sd":[17,10],"m":[35,18],"hd":[50,28]}'; fi
fi
# Textes de la page d'aide qui dépendent des réglages
ARR_SECOURS=false; [[ "$ARR_ALLOW_1080P" != true && "${QUALITE_SECOURS_1080P,,}" == true ]] && ARR_SECOURS=true
if [[ "$ARR_LEGER" == true ]]; then AIDE_QUALITE="720p léger, aussi peu de place qu'un DVD (qualité DVD quand il n'existe rien d'autre$( [[ $ARR_SECOURS == true ]] && echo ", 1080p en dernier recours" ))"
elif [[ "$ARR_SD" == true ]]; then AIDE_QUALITE="qualité DVD (720p quand il n'existe rien d'autre$( [[ $ARR_SECOURS == true ]] && echo ", 1080p en dernier recours" ))"
elif [[ "$ARR_ALLOW_1080P" == true ]]; then AIDE_QUALITE="haute définition (720p à 1080p)"
else AIDE_QUALITE="haute définition (720p$( [[ $ARR_SECOURS == true ]] && echo ", 1080p quand il n'existe rien d'autre" ))"; fi
# Libellé court de la qualité choisie (journal, résumé final)
if [[ "$ARR_LEGER" == true ]]; then ARR_QUALITE_TXT="720p léger (HDLight, x265), qualité DVD à défaut"
elif [[ "$ARR_SD" == true ]]; then ARR_QUALITE_TXT="qualité DVD (480p-576p), 720p à défaut"
elif [[ "$ARR_ALLOW_1080P" == true ]]; then ARR_QUALITE_TXT="720p à 1080p"; else ARR_QUALITE_TXT="720p"; fi
[[ "$ARR_SECOURS" == true ]] && ARR_QUALITE_TXT+=", 1080p en dernier recours (remplacé si la qualité choisie sort)"
[[ "$ARR_SD" != true && "$ARR_LEGER" != true && "$ARR_ALLOW_1080P" != true && "$ARR_SECOURS" != true ]] && ARR_QUALITE_TXT+=" uniquement"
[[ -n "$TAILLES_NIVEAU" ]] && ARR_QUALITE_TXT+=", fichiers plafonnés ($( [[ $TAILLES_NIVEAU == mini ]] && echo "~2,6" || echo "~4,2" ) Go au plus pour un film de 2 h en 720p)"
_mq() { [[ "$1" == flac ]] && echo "en FLAC, qualité CD (un MP3 en attendant)" || echo "en MP3 de bonne qualité"; }
AIDE_MUSIQUE="Les artistes suivis arrivent $(_mq "$MUSIQUE_QUALITE_SUIVIS"), les autres $(_mq "$MUSIQUE_QUALITE_AUTRES"). Les vidéos YouTube passées en musique par MeTube y sont aussi"
_adj=$(case "$LANGUE" in de) echo allemande ;; es) echo espagnole ;; it) echo italienne ;; pt-BR) echo brésilienne ;; *) echo française ;; esac)
if [[ "$LANGUE" == en ]]; then AIDE_LANGUE="en version originale"
elif [[ "$VF_ONLY" == true ]]; then AIDE_LANGUE="en version ${_adj} uniquement (un film pas encore traduit attend sa version ${_adj})"
else AIDE_LANGUE="en version ${_adj} de préférence, sinon en version originale (un film pas encore traduit attend sa version ${_adj})"; fi
unset _adj
if [[ "$BLOCKBUSTERS_ENABLED" == true ]]; then
  AIDE_BLOCKBUSTERS="Les gros succès du moment arrivent tout seuls dès leur sortie en VOD ; les autres films se demandent dans Seerr"
else
  AIDE_BLOCKBUSTERS="Seuls les films demandés dans Seerr sont téléchargés"
fi
if [[ "$CLEANUP_ENABLED" == true ]]; then
  AIDE_MENAGE="Pour garder de la place, le serveur supprime tout seul"
  [[ "$CLEANUP_UNWATCHED_ENABLED" == true ]] && AIDE_MENAGE+=" les films jamais regardés au bout de ${CLEANUP_UNWATCHED_DAYS} jours,"
  [[ "$CLEANUP_BAD_ENABLED" == true ]] && AIDE_MENAGE+=" les films mal notés jamais vus au bout de ${CLEANUP_BAD_MAX_AGE_DAYS} jours,"
  AIDE_MENAGE+=" et les moins regardés si le disque se remplit ; les grands classiques sont toujours gardés"
else
  AIDE_MENAGE="Aucun film n'est supprimé automatiquement"
fi
if [[ -f "${SCRIPT_DIR}/ArrMada_Manuel_Equipage.html" ]]; then
  AIDE_DOC=$'      - name: "Manuel de l\'équipage"\n        icon: "fas fa-book-open"\n        subtitle: "Le mode d\'emploi complet de la famille, en ligne ou en PDF (menus Manuel en ligne et Manuel PDF). Celui du capitaine est sur la page Administration"\n        url: "assets/doc/ArrMada_Manuel_Equipage.html"\n        target: "_blank"'
else
  AIDE_DOC=""
fi
# Mode sourds et malentendants : entrée « Sous-titres » dans « Bon à savoir »
if [[ "$SOURDS_MALENTENDANTS" == true ]]; then
  AIDE_SOUSTITRES=$'      - name: "Sous-titres"\n        icon: "fas fa-closed-captioning"\n        subtitle: "Chaque film et épisode reçoit tout seul un sous-titre français, de préférence pour sourds et malentendants (SDH : bruits, musique, qui parle). Dans Jellyfin, bouton CC pendant la lecture pour choisir la piste ; un sous-titre manquant peut arriver quelques heures après le film"\n        url: "'"${SCHEMA}"'://bazarr.'"${SSO_DOMAIN}"'"'$'\n'
else
  AIDE_SOUSTITRES=""
fi
# Étape « Se connecter » : page de connexion unique d'Authentik (complet) ou fenêtre du navigateur (léger, Traefik).
if [[ "$LIGHT" == true ]]; then
  AIDE_CONNEXION=$'      - name: "2. Se connecter"\n        icon: "fas fa-key"\n        subtitle: "Les pages d\'administration ouvrent une petite fenêtre « identifiant / mot de passe » : utilisateur admin et le mot de passe affichés en haut de l\'accueil (masqué : ••••) ; un clic sur l\'un ou l\'autre le copie. Laisser le navigateur l\'enregistrer : il ne le redemandera plus"'
else
  AIDE_CONNEXION=$'      - name: "2. Se connecter une fois"\n        icon: "fas fa-key"\n        subtitle: "Page de connexion : utilisateur admin et le mot de passe affichés en haut de l\'accueil (masqué : ••••) : un clic sur l\'un ou l\'autre le copie, il n\'y a plus qu\'à coller. Une fois suffit pour tous les services"\n        url: "'"${SCHEMA}"'://auth.'"${SSO_DOMAIN}"'"'
fi
AIDE_LIVRES=""
if [[ "$PARTAGE_LIVRES" == true ]]; then
  _unc='\\\\'"${NODE_NAME}"'.local\\Livres'   # YAML entre guillemets : \\ = \
  AIDE_LIVRES=$(printf '      - name: "Livres : déposer depuis un ordinateur"\n        icon: "fas fa-folder-open"\n        subtitle: "%s"' \
    "Glisser les livres (epub, pdf, mobi, cbz…) dans le dossier réseau ${_unc} (Windows : barre d'adresse de l'Explorateur) ou smb://${NODE_NAME}.local/Livres (Mac : Finder › Aller › Se connecter au serveur). Identifiant admin et le mot de passe affiché en haut. Ils arrivent seuls dans Calibre-Web, en 1 à 2 min. Pour piocher un livre : dossier « Bibliothèque », même adresse, rangé par genre puis auteur")
fi
AIDE_TV=""
[[ "$TV_NET" == true ]] && AIDE_TV=$'      - name: "7. Regarder la TV"\n        icon: "fas fa-tv"\n        subtitle: "Dans Jellyfin, rubrique « TV en direct » : les grandes chaînes gratuites, reçues par Internet, avec le programme (Guide). Liste refaite chaque matin : une chaîne absente ne répondait pas"\n        url: "'"${SCHEMA}"'://jellyfin.'"${SSO_DOMAIN}"'"'
[[ "$TV_BOX" == freebox ]] && AIDE_TV=$'      - name: "7. Regarder la TV"\n        icon: "fas fa-tv"\n        subtitle: "Dans Jellyfin, rubrique « TV en direct » : les chaînes de la TNT diffusées par la Freebox, avec le programme du moment et des jours suivants (Guide). TF1 et M6 n\'y sont pas : Free ne les partage pas sur le réseau de la maison"\n        url: "'"${SCHEMA}"'://jellyfin.'"${SSO_DOMAIN}"'"'
cat > "${BASE_DIR}/homer/aide.yml" <<EOF
subtitle: "Aide rapide"
columns: "3"
services:
  - name: "Premiers pas"
    icon: "fas fa-flag-checkered"
    items:
      - name: "1. Régler la box"
        icon: "fas fa-network-wired"
        subtitle: "Dans la box (ou sur chaque appareil), indiquer ${NODE_IP} comme « serveur DNS » : les adresses *.${SSO_DOMAIN} marchent alors partout. Sinon, pas de panique : ouvert par http://${NODE_IP}, l'accueil passe seul par des adresses de secours (connexion à faire dans chaque appli)"
${AIDE_CONNEXION}
      - name: "3. Demander un film"
        icon: "fas fa-list"
        subtitle: "Dans Seerr (${_qui_seerr}) : il est téléchargé puis apparaît tout seul dans Jellyfin"
        url: "${SCHEMA}://seerr.${SSO_DOMAIN}"
      - name: "4. Regarder"
        icon: "fas fa-play-circle"
        subtitle: "Jellyfin : ${_qui_jellyfin}"
        url: "${SCHEMA}://jellyfin.${SSO_DOMAIN}"
      - name: "5. Demander un livre"
        icon: "fas fa-book-open"
        subtitle: "Dans Bindery : suivre un auteur ou chercher un titre ; le livre arrive seul dans Calibre-Web"
        url: "${SCHEMA}://bindery.${SSO_DOMAIN}"
      - name: "6. Télécharger depuis YouTube"
        icon: "fas fa-download"
        subtitle: "Dans MeTube (en anglais) : coller le lien de la vidéo, choisir Type « Video » (ou « Audio » pour la musique seule), puis « Download ». Une fois dans « Completed », cliquer sur le titre pour récupérer le fichier ; la musique arrive aussi toute seule dans Navidrome"
        url: "${SCHEMA}://metube.${SSO_DOMAIN}"
${AIDE_TV}
  - name: "Applis mobiles et liseuses"
    icon: "fas fa-mobile-alt"
    items:
      - name: "📲 Installer sur cet appareil"
        icon: "fas fa-download"
        subtitle: "Raccourci sur le bureau ou l'écran d'accueil, applis Jellyfin et musique réglées en deux gestes, radios et toute la musique dans VLC"
        url: "assets/appareil.html"
      - name: "Films et séries : Jellyfin"
        icon: "fas fa-play-circle"
        subtitle: "Appli « Jellyfin » (Android, Android TV, Fire TV), Streamyfin (iPhone, iPad) ou Swiftfin (Apple TV). Le serveur apparaît souvent tout seul (« serveurs trouvés ») ; sinon, taper simplement ${NODE_IP}"
      - name: "Musique : appli Subsonic"
        icon: "fas fa-music"
        subtitle: "Symfonium (Android), Amperfy (iPhone) ou Substreamer (Android, iPhone). Serveur : ${SCHEMA}://navidrome.${SSO_DOMAIN}, login admin. Radios (France Inter, RTL, franceinfo, NRJ, Skyrock… 13 en tout) : menu Radios"
      - name: "YouTube sans pub : Invidious"
        icon: "fab fa-youtube"
        subtitle: "YouTube sans publicité, sans compte. Pour ouvrir une vidéo YouTube : dans le lien, remplacer www.youtube.com par invidious.${SSO_DOMAIN}. Pour la garder : copier son lien dans MeTube (étape 6). Applis : Clipious (Android), Yattee (iPhone)"
        url: "${SCHEMA}://invidious.${SSO_DOMAIN}"
      - name: "Livres : liseuse OPDS"
        icon: "fas fa-book-reader"
        subtitle: "KOReader, Moon+ Reader… ajouter le catalogue ${SCHEMA}://calibreweb.${SSO_DOMAIN}/opds avec le login Calibre-Web"
      - name: "Livres : Kobo"
        icon: "fas fa-tablet-alt"
        subtitle: "Calibre-Web : Admin › Configuration › activer la synchro Kobo, puis copier l'adresse du Profil dans Kobo eReader.conf"
        url: "${SCHEMA}://calibreweb.${SSO_DOMAIN}"
${AIDE_LIVRES}

  - name: "Bon à savoir"
    icon: "fas fa-info-circle"
    items:
      - name: "Couleur des voyants"
        icon: "fas fa-circle"
        subtitle: "Vert : en ligne · orange : démarrage en cours · rouge : en panne (mis à jour chaque minute)"
      - name: "VPN"
        icon: "fas fa-lock"
        subtitle: "Les téléchargements passent par le VPN, qui cache l'adresse de la maison. S'il est coupé, ils se mettent en pause tout seuls"
      - name: "Mises à jour"
        icon: "fas fa-sync"
        subtitle: "Automatiques le dimanche vers 4 h : courte coupure possible"
${AIDE_SOUSTITRES}      - name: "Les films sur le serveur"
        icon: "fas fa-film"
        subtitle: "En ${AIDE_QUALITE}, ${AIDE_LANGUE}. ${AIDE_BLOCKBUSTERS}. ${AIDE_MENAGE}."
      - name: "La musique sur le serveur"
        icon: "fas fa-music"
        subtitle: "${AIDE_MUSIQUE}"
      - name: "Invidious : page d'accueil"
        icon: "fas fa-fire"
        subtitle: "« Populaire » montre la dernière vidéo des chaînes suivies sur ce serveur (compte admin : Iron Maiden, Ultra Vomit, Powerwolf, Alestorm, AstronoGeek, e-penser, Les Kassos, Les Guignols). Pour en ajouter : se connecter (admin ou son propre compte) et s'abonner, ou importer ses abonnements YouTube (Préférences › Importer)"
        url: "${SCHEMA}://invidious.${SSO_DOMAIN}"
      - name: "Adresse en https:// ?"
        icon: "fas fa-unlock"
        subtitle: "Le serveur fonctionne en http:// (réseau local). https:// est renvoyé vers http:// ; si le navigateur prévient d'un certificat, accepter ou retaper l'adresse en http://"
      - name: "C'est lent ?"
        icon: "fas fa-tachometer-alt"
        subtitle: "Prévenir l'administrateur au moment où c'est lent (pas après) : il pourra voir tout de suite ce qui ralentit"
      - name: "Un service en rouge ?"
        icon: "fas fa-tools"
        subtitle: "Attendre 2 à 3 minutes (il est peut-être en train de redémarrer). Si ça dure, prévenir l'administrateur"
${AIDE_DOC}
EOF
# Version légère : retire les entrées de l'aide qui mènent à Invidious ; sans téléchargements, celles de Seerr, Bindery,
# du VPN, et les textes sur les films et la musique téléchargés (bloc « - name: » entier, jusqu'au suivant). Les étapes
# « Premiers pas » restantes sont renumérotées.
_aide_sans=""
[[ "$LIGHT" == true ]] && _aide_sans+='|invidious\.'
[[ "$DL" == true ]] || _aide_sans+='|seerr\.|bindery\.|name: "VPN"|name: "Les films sur le serveur"|name: "La musique sur le serveur"'
if [[ -n "$_aide_sans" ]]; then
  RE="${_aide_sans#|}" awk 'function flush(){ if (blk != "" && blk !~ ENVIRON["RE"]) { if (blk ~ /name: "[0-9]+\. /) { n++; sub(/name: "[0-9]+\. /, "name: \"" n ". ", blk) } printf "%s", blk }; blk="" }
       /^      - name: /{ flush(); blk=$0 "\n"; next }
       /^  - name: |^[a-z]/{ flush(); print; next }
       { if (blk != "") blk = blk $0 "\n"; else print }
       END{ flush() }' "${BASE_DIR}/homer/aide.yml" > "${BASE_DIR}/homer/aide.yml.tmp" \
    && mv -f "${BASE_DIR}/homer/aide.yml.tmp" "${BASE_DIR}/homer/aide.yml"
fi

# Page « Installer sur cet appareil » (accueil classique, assets/appareil.html ; liens depuis l'Aide et le Pont) :
# raccourci vers l'accueil, applis Jellyfin et musique, liste des radios et de toute la musique pour VLC, QR code. La
# page fabrique les fichiers à télécharger elle-même ; appareil.json lui donne les adresses du navire. À la maison,
# adresses de secours (IP:port) : elles marchent dans les applis même sans le DNS du navire.
cat "${SCRIPT_DIR}/outils/homer/appareil.html" > "${BASE_DIR}/homer/appareil.html"
if [[ "$ADRESSE_PERMISE" == true ]]; then _ap_jf="http://${NODE_IP}:${SECOURS_PORT[jellyfin]}" _ap_nd="http://${NODE_IP}:${SECOURS_PORT[navidrome]}"
else _ap_jf="${SCHEMA}://jellyfin.${SSO_DOMAIN}" _ap_nd="${SCHEMA}://navidrome.${SSO_DOMAIN}"; fi   # serveur loué : par le nom
printf '%s\n' "${NAVIDROME_RADIOS[@]}" | jq -R -s --arg nav "$DISPLAY_NAME" --arg noeud "$NODE_NAME" --arg jf "$_ap_jf" --arg nd "$_ap_nd" \
  --argjson simple "$([[ "${EXPOSITION:-false}" == true ]] && echo false || echo true)" --argjson musique "$APPAREIL_MUSIQUE" \
  '{navire: $nav, noeud: $noeud, jellyfin: $jf, navidrome: $nd, mdp_simple: $simple, musique: $musique, smb_compte: "famille", smb_mdp: "famille",
    qr: "appareil-qr.svg", radios: [split("\n")[] | select(length > 0) | split("|") | {nom: .[0], flux: .[1]}]}' \
  > "${BASE_DIR}/homer/appareil.json" || warn "Page « Installer sur cet appareil » : adresses non écrites."
qrencode -t SVG -m 1 -o "${BASE_DIR}/homer/appareil-qr.svg" "${SCHEMA}://${NODE_IP}/assets/appareil.html" 2>/dev/null \
  || rm -f "${BASE_DIR}/homer/appareil-qr.svg"
[[ "$ADRESSE_PERMISE" == true ]] || qrencode -t SVG -m 1 -o "${BASE_DIR}/homer/appareil-qr.svg" "${SCHEMA}://accueil.${SSO_DOMAIN}/assets/appareil.html" 2>/dev/null || true

# Version anglaise de l'accueil : config, admin, aide et page Soutenir traduits par traduire-en.py (le bandeau d'état
# l'est chaque minute par stack-status.sh). Traefik sert la version -en quand le navigateur préfère l'anglais, ou quand
# on l'a choisie (liste des langues à côté des boutons de thème, langue.js : cookie arrmada_lang, retenu un an) ; voir
# les routes homer-en du compose. Une autre langue = un autre traduire-XX.py, une route de plus et une ligne dans LANGUES.
cat "${SCRIPT_DIR}/outils/scripts/traduire-en.py" > "${BASE_DIR}/scripts/traduire-en.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/traduire-en.py"
for _f in config.yml admin.yml aide.yml soutien.html; do
  [[ -f "${BASE_DIR}/homer/${_f}" ]] && python3 -I "${BASE_DIR}/scripts/traduire-en.py" "${BASE_DIR}/homer/${_f}" "${BASE_DIR}/homer/${_f%.*}-en.${_f##*.}"
done
# Carte du Pont sur l'accueil anglais (celui des navigateurs non francophones) : son nom dans la langue de l'équipage
# (« pont » d'un navire : deck, Deck, cubierta, ponte, convés ; la passerelle, elle, est l'accueil classique).
case "$LANGUE" in
  de) _pont_nom="Das Deck – Alles in einem" ;; es) _pont_nom="La Cubierta – Todo en uno" ;;
  it) _pont_nom="Il Ponte – Tutto in uno" ;;  pt-BR) _pont_nom="O Convés – Tudo em um" ;; *) _pont_nom="The Deck – All in one" ;;
esac
[[ -f "${BASE_DIR}/homer/config-en.yml" ]] && sed -i "s|name: \"Le Pont – Tout en un\"|name: \"${_pont_nom}\"|" "${BASE_DIR}/homer/config-en.yml"
# Manuels en anglais (ArrMada_Manuel_*-en.html/.pdf posés à côté du script) : l'accueil anglais y renvoie à la place des
# manuels français. Sans eux, il garde les manuels français, marqués « (FR) ».
for _m in ArrMada_Manuel_Equipage ArrMada_Manuel_Capitaine; do
  for _x in html pdf; do
    [[ -f "${SCRIPT_DIR}/${_m}-en.${_x}" && -d "${BASE_DIR}/homer/doc" ]] || continue
    cp -f "${SCRIPT_DIR}/${_m}-en.${_x}" "${BASE_DIR}/homer/doc/"
    _v=$(md5sum "${SCRIPT_DIR}/${_m}-en.${_x}" | cut -c1-8)
    for _f in config-en.yml admin-en.yml aide-en.yml; do
      [[ -f "${BASE_DIR}/homer/${_f}" ]] || continue
      sed -i -E "s#assets/doc/${_m}\.${_x}(\?v=[0-9a-f]+)?\"#assets/doc/${_m}-en.${_x}?v=${_v}\"#g" "${BASE_DIR}/homer/${_f}"
    done
  done
done
for _f in config-en.yml admin-en.yml aide-en.yml; do
  [[ -f "${BASE_DIR}/homer/${_f}" ]] || continue
  [[ -f "${SCRIPT_DIR}/ArrMada_Manuel_Equipage-en.html" ]] && sed -i -E 's#"(Online manual|PDF manual|Crew manual) \(FR\)"#"\1"#; s# \(in French for now\)##' "${BASE_DIR}/homer/${_f}"
  [[ -f "${SCRIPT_DIR}/ArrMada_Manuel_Capitaine-en.html" ]] && sed -i -E "s#\"(Captain's manual|Captain's PDF) \(FR\)\"#\"\1\"#" "${BASE_DIR}/homer/${_f}"
done
# Manuel de l'équipage dans la langue des préréglages (LANGUE de, es, it, pt-BR : ArrMada_Manuel_Equipage-<LANGUE>.html/.pdf) :
# l'accueil anglais, celui que voient les navigateurs qui ne sont pas en français, y renvoie, avec un nom de menu dans la langue.
if [[ "$LANGUE" != fr && "$LANGUE" != en && -d "${BASE_DIR}/homer/doc" ]]; then
  case "$LANGUE" in
    de) _ml="Handbuch online"; _mp="Handbuch (PDF)" ;; es) _ml="Manual en línea"; _mp="Manual (PDF)" ;;
    it) _ml="Manuale online"; _mp="Manuale (PDF)" ;; *) _ml="Manual on-line"; _mp="Manual (PDF)" ;;
  esac
  for _x in html pdf; do
    [[ -f "${SCRIPT_DIR}/ArrMada_Manuel_Equipage-${LANGUE}.${_x}" ]] || continue
    cp -f "${SCRIPT_DIR}/ArrMada_Manuel_Equipage-${LANGUE}.${_x}" "${BASE_DIR}/homer/doc/"
    _v=$(md5sum "${SCRIPT_DIR}/ArrMada_Manuel_Equipage-${LANGUE}.${_x}" | cut -c1-8)
    for _f in config-en.yml aide-en.yml; do
      [[ -f "${BASE_DIR}/homer/${_f}" ]] || continue
      sed -i -E "s#assets/doc/ArrMada_Manuel_Equipage(-en)?\.${_x}(\?v=[0-9a-f]+)?\"#assets/doc/ArrMada_Manuel_Equipage-${LANGUE}.${_x}?v=${_v}\"#g" "${BASE_DIR}/homer/${_f}"
      if [[ $_x == html ]]; then sed -i "s#\"Online manual\"#\"${_ml}\"#" "${BASE_DIR}/homer/${_f}"; else sed -i "s#\"PDF manual\"#\"${_mp}\"#" "${BASE_DIR}/homer/${_f}"; fi
    done
  done
fi
cat > "${BASE_DIR}/homer/langue.html" <<'LANGUE'
<!DOCTYPE html>
<html><head><meta charset="utf-8"><title>ArrMada</title></head><body>
<script>var l = location.search.slice(1) === "en" ? "en" : "fr";
document.cookie = "arrmada_lang=" + l + "; path=/; max-age=31536000; SameSite=Lax";
var r = document.referrer, h = r.indexOf("#") > 0 ? r.slice(r.indexOf("#")) : "";
location.replace("/" + h);</script></body></html>
LANGUE
cat > "${BASE_DIR}/homer/langue.js" <<'LANGUEJS'
// Choix de la langue de l'accueil : une liste à côté des boutons de thème de Homer. Le choix est gardé un an dans le
// cookie arrmada_lang ; Traefik sert alors les fichiers de cette langue (routes homer-en). On reste sur la même page.
(function () {
  var LANGUES = [["fr", "Français"], ["en", "English"]];
  var servie = "fr";   // langue réellement servie par Traefik (assets/langue.txt suit les mêmes routes que config.yml)
  fetch("assets/langue.txt", { cache: "no-store" }).then(function (r) { return r.ok ? r.text() : "fr"; })
    .then(function (l) { servie = l.trim() || "fr"; var s = document.getElementById("arrmada-langue"); if (s) s.value = servie; })
    .catch(function () {});
  function poser() {
    var fin = document.querySelector("#bighead .navbar-end");
    if (!fin || document.getElementById("arrmada-langue")) return;
    var boite = document.createElement("label"), liste = document.createElement("select");
    boite.className = "navbar-item arrmada-langue";
    boite.title = "Langue / Language";
    boite.innerHTML = '<i class="fas fa-language" aria-hidden="true"></i>';
    liste.id = "arrmada-langue";
    liste.setAttribute("aria-label", "Langue / Language");
    LANGUES.forEach(function (l) { liste.add(new Option(l[1], l[0])); });
    liste.value = servie;
    liste.addEventListener("change", function () {
      // Cookie valable pour tout le domaine (accueil.x.home -> x.home : la page Réglages suit le même choix)
      var h = location.hostname, dom = /^[0-9.]+$|^\[/.test(h) || h.split(".").length < 3 ? "" : "; domain=" + h.replace(/^[^.]+\./, "");
      document.cookie = "arrmada_lang=; path=/; max-age=0";
      document.cookie = "arrmada_lang=" + liste.value + "; path=/; max-age=31536000; SameSite=Lax" + dom;
      location.reload();
    });
    boite.appendChild(liste);
    fin.insertBefore(boite, fin.firstChild);
  }
  new MutationObserver(poser).observe(document.documentElement, { childList: true, subtree: true });
  poser();
})();
LANGUEJS
echo fr > "${BASE_DIR}/homer/langue.txt"; echo en > "${BASE_DIR}/homer/langue-en.txt"
chown -R "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/homer"

cat "${SCRIPT_DIR}/outils/homer/custom.css" > "${BASE_DIR}/homer/custom.css"
# Version du CSS dans son URL : Homer (appli installable, service worker) garde sinon l'ancienne feuille
# de style en cache, même après Ctrl+F5. Change dès que le contenu du CSS change.
_cssv=$(md5sum "${BASE_DIR}/homer/custom.css" | cut -c1-8)
sed -i "s|\"assets/custom.css[^\"]*\"|\"assets/custom.css?v=${_cssv}\"|" "${BASE_DIR}/homer/config.yml"
# Valeur initiale, remplacée dès le 1er passage de stack-status.timer
[[ -f "${BASE_DIR}/homer/status.json" ]] || echo '{"content":"Statut en cours de calcul…"}' > "${BASE_DIR}/homer/status.json"
# Icônes des applis pour la page Réglages (mises à jour, onglet Santé) : celles de l'accueil, plus celles des services
# sans carte ; téléchargées une fois, ensemble. Une icône absente ou contenant un script est ignorée (📦 à la place).
_lg="${BASE_DIR}/appareils/app/logos" _lp=(); install -d -m 755 "$_lg"
for _s in logo authentik autobrr bazarr bindery calibre-web invidious jellyfin jellyseerr lidarr metube navidrome pi-hole portainer prowlarr \
          qbittorrent radarr sonarr uptime-kuma gluetun traefik postgresql redis flaresolverr homer plex airsonic; do
  [[ "$_s" != logo && -s "${_lg}/${_s}.svg" ]] && continue
  if [[ -s "${BASE_DIR}/homer/icons/${_s}.svg" ]]; then cp -f "${BASE_DIR}/homer/icons/${_s}.svg" "${_lg}/${_s}.tmp"
  else curl -sfL -m 20 -o "${_lg}/${_s}.tmp" "${HOMER_ICONS_URL}/${_s}.svg" & _lp+=($!); fi
done
for _p in "${_lp[@]}"; do wait "$_p" || true; done
for _f in "$_lg"/*.tmp; do
  [[ -e "$_f" ]] || continue
  if grep -q '<svg' "$_f" && ! grep -qiE '<script|javascript:|[[:space:]]on[a-z]+=' "$_f"; then mv -f "$_f" "${_f%.tmp}.svg"; else rm -f "$_f"; fi
done
cp -f "${SCRIPT_DIR}/outils/logos/logo-anime.webp" "$_lg/"   # carte ArrMada de l'onglet Santé
chmod 644 "$_lg"/*.{svg,webp} 2>/dev/null || true
# Fond de la page de connexion (Authentik) : vieille carte au trésor, une île par service avec son icône Homer
# (icônes intégrées à l'image : un fond d'écran ne charge rien d'autre). Servie par l'accueil : assets/icons/carte-tresor.svg.
cat "${SCRIPT_DIR}/outils/scripts/carte-tresor.py" > "${BASE_DIR}/scripts/carte-tresor.py"
python3 -I "${BASE_DIR}/scripts/carte-tresor.py" "${BASE_DIR}/homer/icons" "${BASE_DIR}/homer/icons/carte-tresor.svg" >/dev/null \
  || warn "Accueil : carte au trésor (fond de la page de connexion) non générée."
chown -R "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/homer"   # stack-status.sh (lancé en TARGET_USER) réécrit status.json
chmod -R 755 "${BASE_DIR}/homer"   # lisible par le conteneur (UID interne différent). Contient les identifiants par défaut : choix assumé, Homer n'est vu que du LAN

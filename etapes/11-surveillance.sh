# shellcheck shell=bash
# ArrMada — 6c-6f. Statut pour Homer, alertes, diagnostic, bilan de santé.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 6c. STATUT DES SERVICES POUR HOMER (bandeau d'état, rafraîchi chaque minute)
###############################################################################
step "Génération du statut des services pour Homer (timer chaque minute)..."
cat "${SCRIPT_DIR}/outils/scripts/stack-status.sh" > "${BASE_DIR}/scripts/stack-status.sh"
# Coordonnées de WEATHER_CITY, résolues une fois ici (géocodage Open-Meteo) ; vide = météo masquée.
WEATHER_LAT="" WEATHER_LON="" WEATHER_NAME="$WEATHER_CITY"
if [[ -n "$WEATHER_CITY" ]]; then
  read -r WEATHER_LAT WEATHER_LON < <(curl -sf -m 10 -G "https://geocoding-api.open-meteo.com/v1/search" \
    --data-urlencode "name=${WEATHER_CITY}" --data-urlencode "count=1" --data-urlencode "language=${L_ISO2}" \
    | jq -r '.results[0] | "\(.latitude) \(.longitude)"' 2>/dev/null) || true
  [[ "$WEATHER_LAT" =~ ^-?[0-9.]+$ ]] || { WEATHER_LAT="" WEATHER_LON=""; warn "Météo : ville « ${WEATHER_CITY} » introuvable (Open-Meteo) — météo masquée dans Homer."; }
fi
sed -i "s|__BASE_DIR__|${BASE_DIR}|; s|__MEDIA_ROOT__|${MEDIA_ROOT}|; s|__WEATHER_LAT__|${WEATHER_LAT}|; s|__WEATHER_LON__|${WEATHER_LON}|; s|__WEATHER_CITY__|${WEATHER_NAME}|; s|__TURBO_ACTIF__|${TURBO_ACTIF}|; s|__FREELEECH__|${FREELEECH}|" "${BASE_DIR}/scripts/stack-status.sh"
rm -f "${BASE_DIR}/scripts/.weather-cache.json"   # la ville a pu changer
chmod +x "${BASE_DIR}/scripts/stack-status.sh"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/stack-status.sh"

cat > "${USER_SYSTEMD_DIR}/stack-status.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : statut des services pour Homer
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/stack-status.sh
EOF
cat > "${USER_SYSTEMD_DIR}/stack-status.timer" <<'EOF'
[Unit]
Description=Rafraîchit le statut des services affiché dans Homer
[Timer]
OnBootSec=1min
OnUnitActiveSec=2min
AccuracySec=20s
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
user_systemctl enable --now stack-status.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."

###############################################################################
# 6e. ALERTES SUR LES TÉLÉPHONES (ntfy) ET SANTÉ DES DISQUES (SMART)
###############################################################################
step "Alertes ($( [[ -n "$ALERTES_NTFY$ALERTES_AUTRES" ]] && echo "activées :${ALERTES_NTFY:+ ntfy}${ALERTES_AUTRES:+ autres canaux}" || echo "désactivées" )) et santé des disques (SMART)..."
# ALERTES_NTFY : un nom de sujet (ntfy.sh, gratuit, sans compte) ou une adresse complète https://serveur/sujet.
NTFY_SERVEUR=""; NTFY_SUJET=""
if [[ "$ALERTES_NTFY" =~ ^(https?://[A-Za-z0-9.:-]+)/([A-Za-z0-9_-]{1,64})/?$ ]]; then
  NTFY_SERVEUR=${BASH_REMATCH[1]}; NTFY_SUJET=${BASH_REMATCH[2]}
elif [[ "$ALERTES_NTFY" =~ ^[A-Za-z0-9_-]{1,64}$ ]]; then
  NTFY_SERVEUR="https://ntfy.sh"; NTFY_SUJET=$ALERTES_NTFY
elif [[ -n "$ALERTES_NTFY" ]]; then
  warn "ALERTES_NTFY invalide (« ${ALERTES_NTFY} ») : un nom de sujet (lettres, chiffres, - et _) ou https://serveur/sujet. Alertes désactivées."
fi
# Autres canaux (ALERTES_AUTRES, format Apprise) : adresses rangées dans un fichier lisible par le seul compte
# ${TARGET_USER} (elles contiennent des jetons), jamais dans le script d'envoi lui-même.
APPRISE_CONF="${BASE_DIR}/scripts/alertes-apprise.txt"; APPRISE_URLS=""
if [[ -n "$ALERTES_AUTRES" ]]; then
  _ap_ok=true
  read -ra _aa <<<"$ALERTES_AUTRES"; for _u in "${_aa[@]}"; do [[ "$_u" =~ ^[a-z][a-z0-9+]{1,15}://.{1,300}$ ]] || _ap_ok=false; done
  [[ "$ALERTES_AUTRES" == *[\"\'\`\$\\]* || $(wc -w <<<"$ALERTES_AUTRES") -gt 5 ]] && _ap_ok=false
  if [[ "$_ap_ok" == true ]]; then
    APPRISE_URLS=$(tr -s '[:space:]' ' ' <<<"$ALERTES_AUTRES" | sed 's/^ //; s/ $//')
    command -v apprise >/dev/null || paquets_installer apprise >/dev/null 2>&1 \
      || warn "Alertes : paquet apprise non installé (réseau ?) — autres canaux inactifs jusqu'au prochain lancement."
  else
    warn "ALERTES_AUTRES invalide : jusqu'à 5 adresses Apprise (ex. tgram://JETON/ID, mailto://…) séparées par des espaces, sans guillemets ni \$ ni \\. Autres canaux désactivés."
  fi
fi
if [[ -n "$APPRISE_URLS" ]]; then
  ( umask 077; tr ' ' '\n' <<<"$APPRISE_URLS" > "$APPRISE_CONF" ); chown "${TARGET_USER}:${TARGET_USER}" "$APPRISE_CONF"; chmod 600 "$APPRISE_CONF"
else
  rm -f "$APPRISE_CONF"
fi
# Envoi d'une alerte, utilisable par tous les scripts du serveur (root ou ${TARGET_USER}) : alerte.sh "Titre" "Message" [priorité 1-5]
cat > "${BASE_DIR}/scripts/alerte.sh" <<ALERTESCRIPT
#!/usr/bin/env bash
# Généré par ${SCRIPT_NAME} : alerte envoyée sur les téléphones abonnés au sujet ntfy (réglage ALERTES_NTFY) et sur les
# autres canaux (ALERTES_AUTRES : e-mail, Telegram, Discord… via Apprise, adresses dans ${APPRISE_CONF}).
# Usage : alerte.sh "Titre" "Message" [priorité 1-5, défaut 4]. Sans canal configuré : ne fait rien.
# Code de retour 0 si au moins un canal a pris l'alerte (ou s'il n'y a aucun canal).
SERVEUR="${NTFY_SERVEUR}"; SUJET="${NTFY_SUJET}"; APPRISE_CONF="${APPRISE_CONF}"
titre="${NAVIRE_NOM} : \${1:-Alerte}"; prio=\${3:-4}; [[ "\$prio" =~ ^[1-5]\$ ]] || prio=4
[[ -n "\$SUJET" || -s "\$APPRISE_CONF" ]] || exit 0
envoye=1
if [[ -n "\$SUJET" ]]; then
  jq -nc --arg t "\$SUJET" --arg ti "\$titre" --arg m "\${2:-}" --argjson p "\$prio" \\
    '{topic:\$t, title:\$ti, message:\$m, priority:\$p, tags:["rotating_light"]}' \\
    | curl -sf -m 15 -H "Content-Type: application/json" -d @- "\$SERVEUR" >/dev/null 2>&1 && envoye=0
fi
if [[ -r "\$APPRISE_CONF" && -s "\$APPRISE_CONF" ]] && command -v apprise >/dev/null; then
  if (( prio >= 5 )); then type=failure; elif (( prio <= 3 )); then type=info; else type=warning; fi
  timeout 60 apprise -t "\$titre" -b "\${2:-}" -n "\$type" --config "\$APPRISE_CONF" >/dev/null 2>&1 && envoye=0
fi
exit \$envoye
ALERTESCRIPT
chmod 750 "${BASE_DIR}/scripts/alerte.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/alerte.sh"
# Message de bienvenue quand un canal change : prouve tout de suite que la chaîne marche jusqu'au téléphone
# (l'état garde une empreinte des adresses Apprise, jamais les adresses elles-mêmes).
_alertes_avant=$(cat /etc/arrmada/alertes.etat 2>/dev/null || true)
_alertes_maint="${NTFY_SUJET:+${NTFY_SERVEUR}/${NTFY_SUJET}}${APPRISE_URLS:+ apprise:$(sha256sum <<<"$APPRISE_URLS" | cut -c1-16)}"
if [[ -n "$_alertes_maint" && "$_alertes_avant" != "$_alertes_maint" ]]; then
  "${BASE_DIR}/scripts/alerte.sh" "alertes activées" "Vous recevrez désormais les alertes du serveur : service en panne, VPN coupé, disque plein ou fatigué, mise à jour à valider." 3 \
    && log "Alertes : message de test envoyé (${NTFY_SUJET:+ntfy ${NTFY_SERVEUR}/${NTFY_SUJET}}${NTFY_SUJET:+${APPRISE_URLS:+, }}${APPRISE_URLS:+$(wc -w <<<"$APPRISE_URLS") autre(s) canal(aux)})." \
    || warn "Alertes : envoi impossible (Internet ? serveur ntfy ? adresses Apprise ?) — essayer : ${BASE_DIR}/scripts/alerte.sh test essai 3"
fi
mkdir -p /etc/arrmada && printf '%s\n' "$_alertes_maint" > /etc/arrmada/alertes.etat

# Santé des disques : lecture SMART chaque jour et 5 min après le démarrage. Le résultat s'affiche sur le bandeau de
# l'accueil (« Disque à surveiller / en panne ») et une alerte part quand l'état s'aggrave : nouvel état plus grave,
# ou, sur un disque déjà « à surveiller », des secteurs défectueux en plus ou un test de surface raté. Un disque sans
# SMART (beaucoup de boîtiers USB, machine virtuelle, serveur virtuel loué) est noté « non lisible », sans alerte.
# Tests du disque par lui-même (disque-test.timer, dimanche 03:30) : test court (2 min) chaque semaine, test long
# (lecture de toute la surface, quelques heures sur un disque dur, sans couper le service) le premier dimanche du mois.
# Le test long trouve les secteurs illisibles avant qu'un fichier tombe dessus : utile surtout sur un disque d'occasion.
cat "${SCRIPT_DIR}/outils/sbin/disque-sante" > /usr/local/sbin/disque-sante
sed -i "s#__BASE__#${BASE_DIR}#g" /usr/local/sbin/disque-sante; chmod 755 /usr/local/sbin/disque-sante
cat > /etc/systemd/system/disque-sante.service <<'EOF'
[Unit]
Description=ArrMada : santé SMART des disques
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/disque-sante
TimeoutStartSec=30min
Nice=10
IOSchedulingClass=idle
EOF
cat > /etc/systemd/system/disque-sante.timer <<'EOF'
[Unit]
Description=ArrMada : santé SMART des disques, chaque jour et au démarrage
[Timer]
OnBootSec=5min
OnCalendar=*-*-* 07:00
Persistent=true
[Install]
WantedBy=timers.target
EOF
cat > /etc/systemd/system/disque-test.service <<'EOF'
[Unit]
Description=ArrMada : test des disques par eux-mêmes (court chaque semaine, long le premier dimanche du mois)
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/disque-sante test
EOF
# Pas de rattrapage au démarrage (Persistent=false) : un test long ne doit pas partir à une heure de visionnage
cat > /etc/systemd/system/disque-test.timer <<'EOF'
[Unit]
Description=ArrMada : test des disques, dimanche à 03:30
[Timer]
OnCalendar=Sun *-*-* 03:30
Persistent=false
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload; systemctl enable --now disque-sante.timer >/dev/null 2>&1 || warn "disque-sante.timer non activé — non bloquant."
systemctl enable --now disque-test.timer >/dev/null 2>&1 || warn "disque-test.timer non activé — non bloquant."
/usr/local/sbin/disque-sante >/dev/null 2>&1 || true

###############################################################################
# 6d. DIAGNOSTIC DE LENTEUR : commande « stack-diag » (root)
###############################################################################
step "Commande de diagnostic de lenteur : stack-diag..."
cat "${SCRIPT_DIR}/outils/sbin/stack-diag" > /usr/local/sbin/stack-diag
sed -i "s|__USER__|${TARGET_USER}|; s|__DOM__|${SSO_DOMAIN}|; s|__IP__|${NODE_IP}|; s|__NODE__|${NODE_NAME}|; s|__LIGHT__|${LIGHT}|; s|\${BASE_DIR:-/srv/containers}|${BASE_DIR}|" /usr/local/sbin/stack-diag
chmod 755 /usr/local/sbin/stack-diag

###############################################################################
# 6f. BILAN DE SANTÉ : commande « arrmada-doctor-doctor » (root) et carte « Santé du navire » de la page Réglages
#     (clin d'œil à « Doctor Doctor » d'UFO, que la sono joue avant chaque concert d'Iron Maiden : le signal que
#     l'équipage monte sur le pont)
###############################################################################
step "Bilan de santé : arrmada-doctor-doctor (chaque matin, à la demande sur la page Réglages)..."
rm -f /usr/local/sbin/arrmada-diagnostic   # ancien nom
cat "${SCRIPT_DIR}/outils/sbin/arrmada-doctor-doctor" > /usr/local/sbin/arrmada-doctor-doctor
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@USER@|${TARGET_USER}|g; s|@BASE_DIR@|${BASE_DIR}|g; s|@ENV@|${ENV_FILE}|; s|@REBOOT@|$( [[ "$REDEMARRAGE_AUTO" == true ]] && echo "$REDEMARRAGE_HEURE" )|; s|@MEDIA_ROOT@|${MEDIA_ROOT}|; s|@DOM@|${SSO_DOMAIN}|; s|@NODE@|${NODE_NAME}|; s|@LIGHT@|${LIGHT}|; s|@MAJ_SURV@|${MAJ_SURVEILLEES}|; s|@NTFY@|${NTFY_SUJET}|; s|@METEO@|${WEATHER_LAT}|; s|@TAILSCALE@|${TAILSCALE_ENABLED}|; s|@SOURDS@|${SOURDS_MALENTENDANTS}|; s|@VPN_PF@|${VPN_PF:-off}|; s|@VPN_FOURN@|${VPN_PROVIDER}|; s|@DL@|${DL}|" /usr/local/sbin/arrmada-doctor-doctor
chmod 755 /usr/local/sbin/arrmada-doctor-doctor
ln -sf arrmada-doctor-doctor /usr/local/sbin/arrmada-doctor   # raccourci
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/reglages/bilan"
cat > /etc/systemd/system/arrmada-bilan.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : bilan de santé (carte « Santé du navire » de la page Réglages)
[Service]
Type=oneshot
ExecStartPre=/bin/sh -c 'rm -f ${BASE_DIR}/reglages/bilan/*.req'
ExecStart=/usr/local/sbin/arrmada-doctor-doctor --page
TimeoutStartSec=300
EOF
cat > /etc/systemd/system/arrmada-bilan.timer <<'EOF'
[Unit]
Description=Bilan de santé quotidien du serveur
[Timer]
OnBootSec=10min
OnCalendar=*-*-* 07:00
RandomizedDelaySec=600
[Install]
WantedBy=timers.target
EOF
cat > /etc/systemd/system/arrmada-bilan.path <<EOF
[Unit]
Description=Bouton « Refaire le bilan » de la page Réglages
[Path]
PathExistsGlob=${BASE_DIR}/reglages/bilan/*.req
[Install]
WantedBy=paths.target
EOF
systemctl daemon-reload
systemctl enable --now arrmada-bilan.timer arrmada-bilan.path >/dev/null 2>&1 || warn "Bilan de santé : minuterie ou bouton de la page Réglages inactif."

# shellcheck shell=bash
# ArrMada — 6. Services systemd (utilisateur).
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 6. SERVICE SYSTEMD UTILISATEUR
###############################################################################
USER_SYSTEMD_DIR="/home/${TARGET_USER}/.config/systemd/user"
mkdir -p "$USER_SYSTEMD_DIR"
# Quadlet (Podman ≥ 4.4) : chaque appli devient un service systemd, traduit du compose par machinerie/quadlet.py.
# systemd la démarre dans l'ordre, la relance si elle tombe, et une appli se relance seule sans toucher aux autres.
# Sans Quadlet (Debian 12), sans le dossier machinerie/ à côté du script, ou avec ORCHESTRATION=compose (page Réglages) :
# podman-compose, comme avant. Une traduction impossible (clé inconnue du compose) garde aussi podman-compose.
QUADLET_DIR="/home/${TARGET_USER}/.config/containers/systemd/arrmada"
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/journaux"   # dernier journal de chaque appli avant son arrêt
ORCH=compose _partis=""
if [[ "$ORCHESTRATION" == quadlet && -x /usr/libexec/podman/quadlet && -f "${SCRIPT_DIR}/machinerie/quadlet.py" ]]; then
  _sain=(); (( $(podman --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || echo 0) >= 5 )) && _sain=(--sain)   # Notify=healthy compris
  if _partis=$(python3 -I "${SCRIPT_DIR}/machinerie/quadlet.py" "${BASE_DIR}/docker-compose.yml" "$ENV_FILE" "$QUADLET_DIR" --reprise "${_sain[@]}" 2>"${BASE_DIR}/journaux/quadlet.err"); then
    ORCH=quadlet
  else
    warn "Quadlet : traduction du compose impossible (${_partis} $(tail -n 2 "${BASE_DIR}/journaux/quadlet.err" 2>/dev/null)) — les applis restent lancées par podman-compose."; _partis=""
  fi
fi
[[ "$ORCHESTRATION" == quadlet && -x /usr/libexec/podman/quadlet && ! -f "${SCRIPT_DIR}/machinerie/quadlet.py" ]] \
  && warn "Dossier machinerie/ absent à côté du script (script copié seul ?) : les applis restent lancées par podman-compose. Installer avec l'archive complète (README)."
[[ "$ORCHESTRATION" == quadlet && ! -x /usr/libexec/podman/quadlet ]] && log "Podman sans Quadlet (version $(podman --version 2>/dev/null | awk '{print $3}')) : les applis restent lancées par podman-compose."
if [[ "$ORCH" == quadlet ]]; then
step "Services systemd des applis (Quadlet : un par appli, $(find "$QUADLET_DIR" -name '*.container' | wc -l) au total)..."
cat > "${USER_SYSTEMD_DIR}/arrmada-stack.target" <<EOF
[Unit]
Description=${DISPLAY_NAME} : stack multimédia (Podman, un service par appli)
Wants=network-online.target arrmada-reprise.service
After=network-online.target

[Install]
WantedBy=default.target
EOF
# Une appli dont d'autres partagent le réseau (Gluetun, le VPN) qui tombe : ses passagers arrêtés d'abord, puis elle
# relancée (elle les relance ensuite elle-même). Dans cet ordre, Podman peut recréer son conteneur.
cat > "${USER_SYSTEMD_DIR}/arrmada-relance@.service" <<'EOF'
[Unit]
Description=ArrMada : %i relancé avec les applis qui partagent son réseau

[Service]
Type=oneshot
# Relance ratée (VPN encore injoignable…) : nouvel essai, tant qu'il le faut
Restart=on-failure
RestartSec=30
ExecStartPre=/bin/sleep 10
# Stack arrêtée exprès entre-temps (mise à jour du dimanche qui copie les bases, déploiement) : rien à relancer
ExecStart=/bin/sh -c 'systemctl --user is-active -q arrmada-stack.target || exit 0; p=$$(systemctl --user show -p RequiredBy --value %i); [ -z "$$p" ] || systemctl --user stop $$p; systemctl --user restart %i'
EOF
cat > "${USER_SYSTEMD_DIR}/arrmada-reprise.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : versions d'avant remises si une mise à jour des applis a été coupée

[Service]
Type=oneshot
ExecStart=-/bin/bash ${BASE_DIR}/scripts/stack-maj.sh reprise
EOF
# Applis retirées du compose (version légère, réglage désactivé…) : arrêtées avant que leur service disparaisse
# shellcheck disable=SC2086   # une unité par mot
[[ -n "$_partis" ]] && { user_systemctl stop $_partis >/dev/null 2>&1 || true; }
else
step "Création du service systemd --user podman-compose-stack.service..."
cat > "${USER_SYSTEMD_DIR}/podman-compose-stack.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : stack multimédia (Podman)
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
TimeoutStartSec=900
# Arrêt (« down ») de ~40 conteneurs : 90 s par défaut ne suffisaient pas ; systemd coupait l'arrêt en route et laissait
# des conteneurs sans conmon (« conmon exited prematurely »), PostgreSQL à moitié arrêté et Authentik en boucle.
TimeoutStopSec=900
WorkingDirectory=${BASE_DIR}
# Mise à jour des applis coupée en plein téléchargement : versions d'avant remises (stack-maj.sh, plus bas)
ExecStartPre=-/bin/bash ${BASE_DIR}/scripts/stack-maj.sh reprise
ExecStart=/usr/bin/podman-compose --env-file ${BASE_DIR}/.env.generated -f ${BASE_DIR}/docker-compose.yml up -d
ExecStop=/usr/bin/podman-compose --env-file ${BASE_DIR}/.env.generated -f ${BASE_DIR}/docker-compose.yml down

[Install]
WantedBy=default.target
EOF
fi
chown -R "${TARGET_USER}:${TARGET_USER}" "/home/${TARGET_USER}/.config"

user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
# Sous Quadlet, arrmada-stack.target n'est activé qu'au moment du passage (plus bas, avant le redémarrage) : un script
# coupé avant laisse ainsi la machine sur podman-compose, entière, au lieu de deux lanceurs pour les mêmes applis.
if [[ "$ORCH" == compose ]]; then
  user_systemctl enable podman-compose-stack.service || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
fi
STACK_UNIT=$([[ "$ORCH" == quadlet ]] && echo arrmada-stack.target || echo podman-compose-stack.service)

step "Mises à jour des applis (dimanche 4 h$( [[ "$MAJ_SURVEILLEES" == true ]] && echo ", vérifiées avant installation" ))..."
# "podman auto-update" ne vérifie rien avant d'installer ni ne revient en arrière avec les réglages d'avant : stack-maj.sh
# fait le travail, avec Quadlet comme avec podman-compose : téléchargement, vérification de chaque
# nouvelle version (MAJ_SURVEILLEES), sauvegarde des réglages des applis concernées, redémarrage de la stack (les
# conteneurs sont recréés sur la nouvelle image), contrôle, et retour à la version d'avant d'une appli qui ne repart pas.
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/scripts/maj" "${BASE_DIR}/reglages/maj"
cat "${SCRIPT_DIR}/outils/scripts/stack-maj.sh" > "${BASE_DIR}/scripts/stack-maj.sh"
sed -i "s|__BASE__|${BASE_DIR}|; s|__SURV__|${MAJ_SURVEILLEES}|; s|__SCRIPT__|${SCRIPT_NAME}|" "${BASE_DIR}/scripts/stack-maj.sh"
chmod 755 "${BASE_DIR}/scripts/stack-maj.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/stack-maj.sh"
cat > "${USER_SYSTEMD_DIR}/stack-update.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : mise à jour des applis (vérifiée, avec retour en arrière)
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
# 4 h 30 : jusqu'à 3 h d'attente d'une sauvegarde en cours (stack-maj.sh), puis la mise à jour elle-même
TimeoutStartSec=16200
WorkingDirectory=${BASE_DIR}
ExecStart=${BASE_DIR}/scripts/stack-maj.sh
EOF
cat > "${USER_SYSTEMD_DIR}/stack-update.timer" <<'EOF'
[Unit]
Description=Mise à jour hebdomadaire des applis de la stack

[Timer]
OnCalendar=Sun 04:00
RandomizedDelaySec=900
Persistent=true

[Install]
WantedBy=timers.target
EOF
# Bouton « Installer » de la page Réglages (et arrmada-maj accepter) : une demande déposée dans reglages/maj/
cat > "${USER_SYSTEMD_DIR}/stack-maj-demande.path" <<EOF
[Unit]
Description=Demandes de retour en dernière version automatique (page Réglages)
[Path]
PathExistsGlob=${BASE_DIR}/reglages/maj/*.req
[Install]
WantedBy=default.target
EOF
cat > "${USER_SYSTEMD_DIR}/stack-maj-demande.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : installation d'une mise à jour acceptée
[Service]
Type=oneshot
# 4 h 30 : jusqu'à 3 h d'attente d'une sauvegarde en cours (stack-maj.sh), puis la mise à jour elle-même
TimeoutStartSec=16200
WorkingDirectory=${BASE_DIR}
ExecStart=${BASE_DIR}/scripts/stack-maj.sh demandes
EOF
rm -f "${USER_SYSTEMD_DIR}/podman-auto-update.service" "${USER_SYSTEMD_DIR}/podman-auto-update.timer"
own_root_items "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
user_systemctl enable --now stack-update.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
user_systemctl enable --now stack-maj-demande.path || warn "Mises à jour : bouton « Installer » de la page Réglages inactif."
# Commande d'administration (root ou ${TARGET_USER})
cat > /usr/local/sbin/arrmada-maj <<'ARRMAJ'
#!/usr/bin/env bash
# arrmada-maj — mises à jour des applis (généré par @SCRIPT_NAME@). En root ou en @USER@.
#   arrmada-maj [etat]             applis en mode dégradé et dernière mise à jour
#   arrmada-maj verifier           ce qui serait installé, ou passerait en mode dégradé, SANS rien installer
#   arrmada-maj accepter NOM|tout  installe la version qui attend (ex. arrmada-maj accepter radarr), en arrière-plan
#   arrmada-maj lancer             mise à jour complète tout de suite (comme le dimanche), en arrière-plan
#   arrmada-maj journal            les 40 dernières lignes du journal
U="@USER@" B="@BASE_DIR@"
en_u() { if [[ "$(id -un)" == "$U" ]]; then "$@"; else runuser -u "$U" -- env -C / "HOME=/home/$U" "XDG_RUNTIME_DIR=/run/user/$(id -u "$U")" "$@"; fi; }
case "${1:-etat}" in
  etat)
    [[ -r "$B/reglages/maj.json" ]] || { echo "Aucune mise à jour encore passée."; exit 0; }
    jq -r '"Vérification avant installation : " + (if .surveillees then "oui" else "non (MAJ_SURVEILLEES=false)" end),
      "Dernière mise à jour : " + (if .en_cours then "EN COURS — " else ((.derniere.debut // 0) | strflocaltime("%d/%m/%Y %H:%M")) + " — " end) + (.derniere.message // "aucune"),
      (if (.figees | length) == 0 then "Mode : dernière version automatique, pour toutes les applis."
       else "En mode dégradé (arrmada-maj accepter NOM : installer la nouvelle version et repasser en automatique) :" end),
      (.figees[] | "  • \(.conteneurs) reste en \(.de), la \(.vers) attend\(if .echec then " (elle a planté une fois)" else "" end)\n      " + (.raisons | join("\n      ")))' "$B/reglages/maj.json" ;;
  verifier) en_u "$B/scripts/stack-maj.sh" verifier ;;
  accepter)
    [[ "${2:-}" =~ ^[A-Za-z0-9_.:/@-]{1,120}$ ]] || { echo "Usage : arrmada-maj accepter NOM|tout (voir : arrmada-maj etat)"; exit 2; }
    f="$B/reglages/maj/$(date +%s%N).req"
    en_u sh -c 'printf "accepter %s\n" "$1" > "$2.tmp" && mv -f "$2.tmp" "$2"' _ "$2" "$f"
    echo "Demande envoyée : installation en arrière-plan (quelques minutes, les applis redémarrent). Suivre : arrmada-maj journal" ;;
  lancer) en_u systemctl --user start --no-block stack-update.service && echo "Mise à jour lancée en arrière-plan. Suivre : arrmada-maj journal" ;;
  journal) tail -n 40 "$B/scripts/maj/journal.txt" 2>/dev/null || echo "Journal vide." ;;
  *) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
ARRMAJ
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@USER@|${TARGET_USER}|g; s|@BASE_DIR@|${BASE_DIR}|" /usr/local/sbin/arrmada-maj
chmod 755 /usr/local/sbin/arrmada-maj

# Mise à jour d'ArrMada lui-même (script, manuels) : arrmada-navire. Vérifie chaque jour la dernière version publiée
# sur GitHub (jamais une pré-version), ne l'installe que sur demande (page Réglages ou commande), après une sauvegarde,
# avec un téléchargement vérifié (empreinte SHA-256) ; si le script de la nouvelle version échoue, l'ancienne revient
# toute seule (fichiers et réglages) et est relancée. Copie de développement (dossier git) : seulement l'avis.
cat "${SCRIPT_DIR}/outils/sbin/arrmada-navire" > /usr/local/sbin/arrmada-navire
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@SCRIPT@|${SCRIPT_DIR}/${SCRIPT_NAME}|; s|@DEPOT@|${ARRMADA_DEPOT%/}|; s|@BASE_DIR@|${BASE_DIR}|; s|@USER@|${TARGET_USER}|; s|@AUTO@|${ARRMADA_MAJ_AUTO}|" /usr/local/sbin/arrmada-navire
chmod 755 /usr/local/sbin/arrmada-navire

# Mot de passe d'administration oublié : arrmada-password (root, par SSH ou à l'écran du serveur ; commande et messages
# en anglais, à la demande du capitaine). L'affiche, ou en pose un nouveau (choisi ou inventé) dans chaque appli en
# relançant le script. Manuel du capitaine, 5.4. L'ancien nom (arrmada-mot-de-passe, décembre 2026) est retiré.
rm -f /usr/local/sbin/arrmada-mot-de-passe
if [[ -e /etc/systemd/system/arrmada-mot-de-passe.path ]]; then
  systemctl disable --now arrmada-mot-de-passe.path >/dev/null 2>&1 || true
  rm -f /etc/systemd/system/arrmada-mot-de-passe.path /etc/systemd/system/arrmada-mot-de-passe.service
fi
cat "${SCRIPT_DIR}/outils/sbin/arrmada-password" > /usr/local/sbin/arrmada-password
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@SCRIPT@|${SCRIPT_DIR}/${SCRIPT_NAME}|; s|@BASE_DIR@|${BASE_DIR}|g; s|@USER@|${TARGET_USER}|g" /usr/local/sbin/arrmada-password
chmod 755 /usr/local/sbin/arrmada-password
# E-mails du navire : pas de serveur de messagerie ici, on passe par celui de la boîte du capitaine. Serveur et compte
# vides = déduits de l'adresse (grands fournisseurs) ; seul le « mot de passe d'application » est à donner.
# Outlook/Hotmail et Proton refusent l'envoi par mot de passe (OAuth, Bridge) : prévenu, pas d'e-mail.
smtp_fournisseur() {   # $1 = adresse -> SMTP_EFFECTIF ; SMTP_NOTE (pourquoi rien), SMTP_AIDE (quel mot de passe) : en anglais
  local dom=${1##*@} app="" hab="" pop=""   # pour l'outil, _FR pour le journal du script
  dom=${dom,,}
  SMTP_EFFECTIF="" SMTP_NOTE="" SMTP_AIDE="" SMTP_NOTE_FR="" SMTP_AIDE_FR=""
  case "$dom" in
    gmail.com|googlemail.com) SMTP_EFFECTIF=smtp.gmail.com:465; app="myaccount.google.com/apppasswords" ;;
    yahoo.*|ymail.com|rocketmail.com) SMTP_EFFECTIF=smtp.mail.yahoo.com:465; app="Yahoo, Security" ;;
    aol.com|aol.fr) SMTP_EFFECTIF=smtp.aol.com:465; app="AOL, Security" ;;
    icloud.com|me.com|mac.com) SMTP_EFFECTIF=smtp.mail.me.com:587; app="account.apple.com" ;;
    orange.fr|wanadoo.fr) SMTP_EFFECTIF=smtp.orange.fr:465; hab=1 ;;
    free.fr) SMTP_EFFECTIF=smtp.free.fr:465; hab=1 ;;
    sfr.fr|neuf.fr|cegetel.net) SMTP_EFFECTIF=smtp.sfr.fr:465; hab=1 ;;
    laposte.net) SMTP_EFFECTIF=smtp.laposte.net:465; hab=1 ;;
    libero.it) SMTP_EFFECTIF=smtp.libero.it:465; hab=1 ;;
    gmx.com|gmx.us) SMTP_EFFECTIF=mail.gmx.com:587; pop=GMX ;;
    gmx.*) SMTP_EFFECTIF=mail.gmx.net:587; pop=GMX ;;
    web.de) SMTP_EFFECTIF=smtp.web.de:587; pop=WEB.DE ;;
    outlook.*|hotmail.*|live.*|msn.com|windowslive.com)
      SMTP_NOTE="Outlook/Hotmail no longer accepts e-mails sent with a password (OAuth only): use a Gmail address (or another) for the captain"
      SMTP_NOTE_FR="Outlook/Hotmail n'accepte plus l'envoi par mot de passe (OAuth seulement) : prendre une adresse Gmail (ou autre) pour le capitaine" ;;
    proton.me|protonmail.*|pm.me)
      SMTP_NOTE="Proton only sends through its Bridge app or a paid SMTP token: give the token's server and account in the expert options, or use a Gmail address"
      SMTP_NOTE_FR="Proton n'envoie que par son appli Bridge ou un jeton SMTP payant : donner le serveur et le compte du jeton (options expert), ou prendre une adresse Gmail" ;;
    "") ;;
    *) SMTP_NOTE="unknown provider (${dom}): give its outgoing server in the Settings page (expert options)"
       SMTP_NOTE_FR="fournisseur inconnu (${dom}) : donner son serveur d'envoi dans la page Réglages (options expert)" ;;
  esac
  if [[ -n "$app" ]]; then SMTP_AIDE="an « app password » (${app})"; SMTP_AIDE_FR="un « mot de passe d'application » (${app})"
  elif [[ -n "$hab" ]]; then SMTP_AIDE="the mailbox's usual password"; SMTP_AIDE_FR="le mot de passe habituel de la boîte"
  elif [[ -n "$pop" ]]; then SMTP_AIDE="the usual password, once « POP3/IMAP access » is allowed in ${pop}'s settings"
    SMTP_AIDE_FR="le mot de passe habituel, une fois l'accès POP3/IMAP autorisé dans les réglages de ${pop}"; fi
  [[ -n "$SMTP_SERVEUR" ]] && SMTP_EFFECTIF=$SMTP_SERVEUR SMTP_NOTE="" SMTP_NOTE_FR=""   # serveur donné à la main : il l'emporte
  return 0
}
smtp_fournisseur "$CAPITAINE_EMAIL"
[[ -n "$CAPITAINE_EMAIL" && -n "$SMTP_NOTE" ]] && warn "E-mail du capitaine : pas d'envoi possible pour ${CAPITAINE_EMAIL} : ${SMTP_NOTE_FR}."
[[ -n "$CAPITAINE_EMAIL" && -n "$SMTP_EFFECTIF" && -z "$SMTP_MOT_DE_PASSE" ]] \
  && warn "E-mail du capitaine : il manque le mot de passe pour l'envoi, ${SMTP_AIDE_FR} : page Réglages, Alertes."
# Lien « Mot de passe oublié ? » : la page (reglages.<domaine>/oubli, sans Authentik) dépose une demande, l'hôte envoie
# le lien. Réglages d'envoi (e-mail du capitaine, serveur SMTP) : root seul, lus par arrmada-password link.
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/reglages/oubli"
( umask 077; { printf 'ADRESSE=%q\nNAVIRE=%q\nALERTE=%q\nLANGUE=%q\n' "${SCHEMA}://reglages.${SSO_DOMAIN}/oubli" "$NAVIRE_NOM" "${BASE_DIR}/scripts/alerte.sh" "$LANGUE"
  printf 'EMAIL=%q\nSMTP_SERVEUR=%q\nSMTP_COMPTE=%q\nSMTP_MOT_DE_PASSE=%q\nSMTP_NOTE=%q\nSMTP_AIDE=%q\n' "$CAPITAINE_EMAIL" "$SMTP_EFFECTIF" \
    "${SMTP_COMPTE:-$CAPITAINE_EMAIL}" "$SMTP_MOT_DE_PASSE" "$SMTP_NOTE" "$SMTP_AIDE"
  [[ -n "${ALERTES_NTFY}${ALERTES_AUTRES}" ]] && echo "ALERTES=true" || echo "ALERTES=false"
  } > /etc/arrmada/oubli.conf )
# E-mail d'essai quand l'adresse, le serveur ou le mot de passe changent : une erreur de réglage se voit tout de suite,
# pas le jour où le capitaine a oublié son mot de passe. Réussi = mémorisé (empreinte), pas renvoyé au déploiement suivant.
if [[ -n "$CAPITAINE_EMAIL" && -n "$SMTP_EFFECTIF" && -n "$SMTP_MOT_DE_PASSE" ]]; then
  _mail_h=$(printf '%s\n' "$CAPITAINE_EMAIL" "$SMTP_EFFECTIF" "${SMTP_COMPTE:-$CAPITAINE_EMAIL}" "$SMTP_MOT_DE_PASSE" | sha256sum | cut -c1-32)
  if [[ "$(cat /var/lib/arrmada/mail-essai 2>/dev/null)" != "$_mail_h" ]]; then
    if _mail_r=$(/usr/local/sbin/arrmada-password mail-test 2>&1); then
      log "E-mail du capitaine : e-mail d'essai envoyé à ${CAPITAINE_EMAIL} (par ${SMTP_EFFECTIF})."
      mkdir -p /var/lib/arrmada; echo "$_mail_h" > /var/lib/arrmada/mail-essai
    else
      warn "E-mail du capitaine : l'e-mail d'essai n'est pas parti ($(grep -v '^Sending' <<<"$_mail_r" | tr '\n' ' ')). Corriger dans Réglages, Alertes ; en root : arrmada-password mail-test"
    fi
  fi
fi
cat > /etc/systemd/system/arrmada-password.path <<EOF
[Unit]
Description=Demandes « Mot de passe oublié ? » de la page de connexion
[Path]
PathExistsGlob=${BASE_DIR}/reglages/oubli/*.req
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/arrmada-password.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : lien « mot de passe oublié » envoyé au capitaine
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-password link web
EOF
systemctl daemon-reload; systemctl enable --now arrmada-password.path >/dev/null 2>&1 || warn "Lien « Mot de passe oublié ? » inactif (unité systemd)."
# Envoi d'un livre sur la liseuse (Kindle, PocketBook) depuis Le Pont : par la boîte du capitaine (Gmail, Yahoo…), comme
# « Mot de passe oublié ? ». Pas de serveur de messagerie ici. Le Pont dépose une demande dans pont/envois (seul dossier
# qu'il peut écrire) ; root la lit, vérifie tout (membre, adresse de liseuse, livre de la bibliothèque) et envoie.
# Adresses complètes : root seul (/etc/arrmada/liseuses.json) ; Le Pont n'en voit qu'une version masquée.
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/pont/envois"
cat "${SCRIPT_DIR}/outils/sbin/arrmada-liseuse" > /usr/local/sbin/arrmada-liseuse
sed -i "s|@BASE_DIR@|${BASE_DIR}|g; s|@MEDIA_ROOT@|${MEDIA_ROOT}|g; s|@USER@|${TARGET_USER}|g" /usr/local/sbin/arrmada-liseuse
chmod 755 /usr/local/sbin/arrmada-liseuse
cat > /etc/systemd/system/arrmada-liseuse.path <<EOF
[Unit]
Description=Livres à envoyer sur les liseuses (demandés depuis Le Pont)
[Path]
PathExistsGlob=${BASE_DIR}/pont/envois/*.req
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/arrmada-liseuse.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : livres envoyés sur les liseuses par e-mail
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-liseuse
EOF
systemctl daemon-reload; systemctl enable --now arrmada-liseuse.path >/dev/null 2>&1 || warn "Envoi sur les liseuses inactif (unité systemd)."
[[ -d "${BASE_DIR}/pont/data" ]] && { /usr/local/sbin/arrmada-liseuse maj >/dev/null 2>&1 || warn "Envoi sur les liseuses : état non écrit pour Le Pont."; }
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/reglages/navire"
cat > /etc/systemd/system/arrmada-navire.path <<EOF
[Unit]
Description=Mise à jour d'ArrMada demandée depuis la page Réglages
[Path]
PathExistsGlob=${BASE_DIR}/reglages/navire/*.req
[Install]
WantedBy=paths.target
EOF
# Journaux tenus en ajout (une installation complète à chaque mise à jour d'ArrMada) : rotation chaque mois, 6 gardés.
# copytruncate : les outils écrivent par « >> » sans rouvrir le fichier ; les droits restent ceux d'origine (root seul).
if [[ -d /etc/logrotate.d ]]; then
  cat > /etc/logrotate.d/arrmada <<'EOF'
/var/log/arrmada-navire.log /var/log/arrmada-password.log {
    monthly
    rotate 6
    maxsize 20M
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
}
EOF
  chmod 644 /etc/logrotate.d/arrmada
fi
cat > /etc/systemd/system/arrmada-navire.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : mise à jour d'ArrMada demandée depuis la page Réglages
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-navire demandes
TimeoutStartSec=4h
EOF
cat > /etc/systemd/system/arrmada-navire-verifier.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : nouvelle version d'ArrMada ?
After=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-navire auto
TimeoutStartSec=4h
EOF
cat > /etc/systemd/system/arrmada-navire-verifier.timer <<EOF
[Unit]
Description=Nouvelle version d'ArrMada ? (chaque nuit ; installée toute seule après le délai d'ARRMADA_MAJ_AUTO)
[Timer]
OnCalendar=*-*-* 03:30:00
RandomizedDelaySec=30min
Persistent=true
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
systemctl enable --now arrmada-navire.path arrmada-navire-verifier.timer >/dev/null 2>&1 || warn "Mise à jour d'ArrMada : vérification quotidienne non activée."
( /usr/local/sbin/arrmada-navire verifier >/dev/null 2>&1 & )   # état à jour pour la page, sans rien installer pendant le script

# Redémarrage de nuit pour les correctifs du système (REDEMARRAGE_AUTO)
cat "${SCRIPT_DIR}/outils/sbin/arrmada-redemarrage-nuit" > /usr/local/sbin/arrmada-redemarrage-nuit
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|g; s|@USER@|${TARGET_USER}|; s|@ENV@|${ENV_FILE}|; s|@HEURE@|${REDEMARRAGE_HEURE}|" /usr/local/sbin/arrmada-redemarrage-nuit
chmod 755 /usr/local/sbin/arrmada-redemarrage-nuit
cat > /etc/systemd/system/arrmada-redemarrage-nuit.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : redémarrage de nuit si un correctif du système l'exige
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-redemarrage-nuit
EOF
cat > /etc/systemd/system/arrmada-redemarrage-nuit.timer <<EOF
[Unit]
Description=Redémarrage de nuit si un correctif du système l'exige
[Timer]
OnCalendar=*-*-* ${REDEMARRAGE_HEURE}:00
# Jamais rattrapé au démarrage : une nuit manquée attend la suivante (pas de redémarrage en pleine journée)
Persistent=false
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
if [[ "$REDEMARRAGE_AUTO" == true ]]; then
  systemctl enable --now arrmada-redemarrage-nuit.timer >/dev/null 2>&1 || warn "Redémarrage de nuit : minuterie non activée."
  systemctl restart arrmada-redemarrage-nuit.timer 2>/dev/null || true   # l'heure a pu changer
else
  systemctl disable --now arrmada-redemarrage-nuit.timer >/dev/null 2>&1 || true
fi

# Veille de l'adresse : une box qui redonne une autre adresse au serveur (DHCP, après une coupure) laissait Pi-hole
# attaché à l'ancienne, donc la maison sans DNS, jusqu'à une relance du script à la main. Au démarrage puis toutes
# les 5 min : nouvelle adresse vue deux fois de suite (pas une adresse de passage) = script relancé tout seul.
# Rien à faire avec une adresse fixe posée par ArrMada (adresse-fixe.json) : c'est elle qui compte.
cat > /usr/local/sbin/arrmada-adresse-veille <<'VEILLE_EOF'
#!/usr/bin/env bash
# arrmada-adresse-veille — généré par @SCRIPT_NAME@ (arrmada-adresse-veille.timer) : relance le script si la box a
# donné une autre adresse au serveur.
set -uo pipefail
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
ENVF="@ENVF@" SCRIPT="@SCRIPT@" ETAT=/var/lib/arrmada/adresse-veille VERROU=/run/arrmada-deploy.pid
[[ -s /etc/arrmada/adresse-fixe.json ]] && exit 0
ancienne=$(awk -F= '$1=="NODE_IP"{print $2; exit}' "$ENVF" 2>/dev/null)
actuelle=$(ip route get 1.1.1.1 2>/dev/null | awk '/src/{for(i=1;i<=NF;i++) if ($i=="src") print $(i+1)}')
[[ -n "$ancienne" && -n "$actuelle" && "$actuelle" != "$ancienne" ]] || { rm -f "$ETAT"; exit 0; }
if [[ "$(cat "$ETAT" 2>/dev/null)" != "$actuelle" ]]; then
  mkdir -p "${ETAT%/*}"; echo "$actuelle" > "$ETAT"
  logger -t arrmada-adresse "adresse du serveur changée (${ancienne} → ${actuelle}) : relance du script si elle tient 5 min"; exit 0
fi
p=$(cat "$VERROU" 2>/dev/null); [[ -n "$p" ]] && grep -qaF "${SCRIPT##*/}" "/proc/${p}/cmdline" 2>/dev/null && exit 0
systemctl is-active -q arrmada-reglages.service && exit 0   # la page Réglages relance déjà le script
rm -f "$ETAT"; logger -t arrmada-adresse "adresse du serveur changée (${ancienne} → ${actuelle}) : le navire se remet à jour"
env -i PATH="$PATH" HOME=/root LANG=C.UTF-8 bash "$SCRIPT" > /var/log/arrmada-adresse-relance.log 2>&1 < /dev/null
VEILLE_EOF
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@ENVF@|${ENV_FILE}|; s|@SCRIPT@|${SCRIPT_DIR}/${SCRIPT_NAME}|" /usr/local/sbin/arrmada-adresse-veille
chmod 755 /usr/local/sbin/arrmada-adresse-veille
cat > /etc/systemd/system/arrmada-adresse-veille.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : relance du script si l'adresse du serveur a changé
After=network-online.target
Wants=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-adresse-veille
TimeoutStartSec=2h
EOF
cat > /etc/systemd/system/arrmada-adresse-veille.timer <<'EOF'
[Unit]
Description=Veille de l'adresse du serveur (au démarrage puis toutes les 5 min)
[Timer]
OnBootSec=2min
OnUnitInactiveSec=5min
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
systemctl enable --now arrmada-adresse-veille.timer >/dev/null 2>&1 || warn "Veille de l'adresse : minuterie non activée."

# Sauvegarde automatique de la configuration (SAUVEGARDE_AUTO) : restic, non chiffrée, chaque nuit avant le redémarrage
# de nuit. Copie locale (disque USB d'appoint, sinon NAS d'appoint, sinon disque du serveur) et, si demandé, une
# seconde copie hors de la maison (SAUVEGARDE_DISTANTE : Storage Box en SFTP, serveur restic REST).
if [[ "$SAUVEGARDE_AUTO" == true ]] && ! command -v restic >/dev/null 2>&1; then
  paquets_installer restic >/dev/null 2>&1 || warn "Sauvegarde : restic non installé (réseau ?) — relancer le script."
fi
( umask 077; printf '%s\n' "$SAUVEGARDE_DISTANTE" > /etc/arrmada/sauvegarde-distante )
cat "${SCRIPT_DIR}/outils/sbin/arrmada-sauvegarde" > /usr/local/sbin/arrmada-sauvegarde
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@USER@|${TARGET_USER}|; s|@BASE@|${BASE_DIR}|; s|@MEDIA@|${MEDIA_ROOT}|; s|@OU@|${SAUVEGARDE_OU}|; s|@SCRIPT_DIR@|${SCRIPT_DIR}|" /usr/local/sbin/arrmada-sauvegarde
chmod 700 /usr/local/sbin/arrmada-sauvegarde
cat > /etc/systemd/system/arrmada-sauvegarde.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : sauvegarde de la configuration
After=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-sauvegarde
TimeoutStartSec=7h
EOF
cat > /etc/systemd/system/arrmada-sauvegarde.timer <<EOF
[Unit]
Description=Sauvegarde de la configuration, chaque nuit à 2 h 30 (avant le redémarrage de nuit)
[Timer]
OnCalendar=*-*-* 02:30:00
# Serveur éteint à 2 h 30 : sauvegarde rattrapée au démarrage suivant, 15 min après
Persistent=true
RandomizedDelaySec=5min
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
if [[ "$SAUVEGARDE_AUTO" == true ]]; then
  systemctl enable --now arrmada-sauvegarde.timer >/dev/null 2>&1 || warn "Sauvegarde : minuterie non activée."
  # Première sauvegarde tout de suite (en arrière-plan, après l'installation) : pas d'attente jusqu'à la nuit
  [[ -s /var/lib/arrmada/sauvegarde.json ]] || systemd-run --on-active=20min --unit=arrmada-sauvegarde-premiere /usr/local/sbin/arrmada-sauvegarde >/dev/null 2>&1 || true
else
  systemctl disable --now arrmada-sauvegarde.timer >/dev/null 2>&1 || true
  [[ -s /var/lib/arrmada/sauvegarde.json ]] && jq '. + {etat:"desactive"}' /var/lib/arrmada/sauvegarde.json > /var/lib/arrmada/sauvegarde.json.tmp \
    && mv /var/lib/arrmada/sauvegarde.json.tmp /var/lib/arrmada/sauvegarde.json
fi

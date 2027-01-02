# shellcheck shell=bash
# ArrMada — 3b. Stockage : disques d'appoint, NAS, dossier « Livres ».
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 3b. STOCKAGE : DOSSIERS DU NAS (LECTURE SEULE) ET DOSSIER RÉSEAU « LIVRES »
###############################################################################
step "Stockage : disques d'appoint (USB, NAS), dossiers du NAS en lecture seule et dossier réseau « Livres »..."
# UID 1000 « dans les conteneurs » (abc de CWA, Bindery…) = 1000e UID de la plage subuid de TARGET_USER sur la machine
# (l'UID 0 des conteneurs étant TARGET_USER lui-même). Les livres copiés du NAS ou déposés par le réseau lui
# appartiennent : CWA peut les supprimer après import, exactement comme ceux de Bindery.
_sub_uid=$(awk -F: -v u="$TARGET_USER" '$1==u{print $2; exit}' /etc/subuid); _sub_gid=$(awk -F: -v u="$TARGET_USER" '$1==u{print $2; exit}' /etc/subgid)
CT_UID=$(( ${_sub_uid:-100000} + 999 )); CT_GID=$(( ${_sub_gid:-100000} + 999 ))
# Écrire dans la médiathèque sous l'identité des applis (uid 1000 des conteneurs) : celle qui possède ses dossiers.
# Pas « podman unshare » : à travers mergerfs (disques réunis), une écriture se fait avec l'identité de l'appelant SANS
# ses capacités (root du conteneur = ${TARGET_USER} sur l'hôte) : refusée dans les dossiers des applis.
en_appli() { setpriv --reuid="$CT_UID" --regid="$CT_GID" --clear-groups -- "$@"; }
_paquets=()
for _v in "$NAS_FILMS" "$NAS_SERIES" "$NAS_MUSIQUE" "$NAS_LIVRES" "$STOCKAGE_NAS"; do
  [[ -z "$_v" ]] && continue
  case $_v in sftp://*) _paquets+=(sshfs sshpass) ;; //*) _paquets+=(cifs-utils) ;; *) _paquets+=(nfs-common) ;; esac
done
_paquets+=(smbclient nfs-common avahi-utils sshpass)   # arrmada-nas-sonde : recherche des partages, essais d'accès
[[ "$PARTAGE_LIVRES" == true || "$DL" == true ]] && _paquets+=(samba smbclient wsdd2)   # (DL : dossier réseau « Arrivages »)   # wsdd2 : la machine apparaît dans « Réseau » sous Windows
[[ "$STOCKAGE_USB" == true || -n "$STOCKAGE_NAS" ]] && _paquets+=(mergerfs attr exfatprogs)
[[ "$STOCKAGE_DISQUES_INTERNES" == true ]] && _paquets+=(mergerfs attr)   # attr : réglage du pool à chaud
[[ "$STOCKAGE_NAS_SEUL" == true ]] && _paquets+=(rsync)   # déplacement des médias du serveur vers le NAS (reprise possible)
_manque=()
for _p in $(printf '%s\n' "${_paquets[@]}" | sort -u); do paquet_present "$_p" || _manque+=("$_p"); done
if (( ${#_manque[@]} )); then
  paquets_installer "${_manque[@]}" >/dev/null 2>&1 || warn "Stockage : paquets ${_manque[*]} non installés (réseau ?) — relancer le script."
fi

# ── Dossiers du NAS : liste et identifiants (root seul), lus par arrmada-nas
mkdir -p /etc/arrmada /var/lib/arrmada
( umask 077
  printf 'films=%s\nseries=%s\nmusique=%s\nlivres=%s\n' "$NAS_FILMS" "$NAS_SERIES" "$NAS_MUSIQUE" "$NAS_LIVRES" > /etc/arrmada/nas.conf
  if [[ -n "$NAS_UTILISATEUR" ]]; then
    printf 'username=%s\npassword=%s\n' "$NAS_UTILISATEUR" "$NAS_MOT_DE_PASSE" > /etc/arrmada/nas.cred
  else
    rm -f /etc/arrmada/nas.cred
  fi
  if [[ -n "$NAS_MOT_DE_PASSE" ]]; then printf '%s\n' "$NAS_MOT_DE_PASSE" > /etc/arrmada/nas.pass; else rm -f /etc/arrmada/nas.pass; fi
  # Dossier d'appoint : son propre compte s'il en a un (partage réservé à un compte qui peut y écrire), sinon celui du NAS
  _au=$NAS_UTILISATEUR _ap=$NAS_MOT_DE_PASSE
  [[ -n "$STOCKAGE_NAS_UTILISATEUR" ]] && { _au=$STOCKAGE_NAS_UTILISATEUR; _ap=$STOCKAGE_NAS_MOT_DE_PASSE; }
  if [[ -n "$_au" ]]; then printf 'username=%s\npassword=%s\n' "$_au" "$_ap" > /etc/arrmada/nas-appoint.cred; else rm -f /etc/arrmada/nas-appoint.cred; fi
  if [[ -n "$_ap" ]]; then printf '%s\n' "$_ap" > /etc/arrmada/nas-appoint.pass; else rm -f /etc/arrmada/nas-appoint.pass; fi
  unset _au _ap )
# SFTP (sftp://…) : ssh vers le NAS avec le mot de passe du NAS s'il est renseigné, sinon avec la clé de la machine
# (générée une fois). L'empreinte du NAS est retenue au premier contact (accept-new) : un NAS remplacé par un intrus
# serait refusé. Pour un NAS réinstallé : supprimer sa ligne dans /etc/arrmada/nas_known_hosts.
if [[ "$NAS_FILMS$NAS_SERIES$NAS_MUSIQUE$NAS_LIVRES$STOCKAGE_NAS" == *sftp://* ]]; then
  [[ -s /etc/arrmada/nas_ssh_ed25519 ]] || ssh-keygen -q -t ed25519 -N '' -C "arrmada@${NODE_NAME}" -f /etc/arrmada/nas_ssh_ed25519
  cat > /usr/local/sbin/arrmada-nas-ssh <<'NASSSH_EOF'
#!/bin/sh
# Généré par le script ArrMada : commande ssh des montages SFTP du NAS (option ssh_command de sshfs)
set -- -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/etc/arrmada/nas_known_hosts -o ConnectTimeout=10 \
  -o ServerAliveInterval=15 -o ServerAliveCountMax=3 -i /etc/arrmada/nas_ssh_ed25519 "$@"
P=/etc/arrmada/nas.pass; case "$0" in *-appoint) P=/etc/arrmada/nas-appoint.pass ;; esac   # dossier d'appoint : son compte
[ -s "$P" ] && exec sshpass -f "$P" ssh -o PubkeyAuthentication=no "$@"
exec ssh -o BatchMode=yes "$@"
NASSSH_EOF
  chmod 755 /usr/local/sbin/arrmada-nas-ssh
  ln -sf arrmada-nas-ssh /usr/local/sbin/arrmada-nas-ssh-appoint
  [[ "$NAS_FILMS$NAS_SERIES$NAS_MUSIQUE$NAS_LIVRES" != *sftp://* || -n "$NAS_UTILISATEUR" ]] || warn "NAS en SFTP : un identifiant est obligatoire (page Réglages, rubrique NAS) — dossier(s) SFTP de la collection non montés."
  [[ "$STOCKAGE_NAS" != sftp://* || -n "$STOCKAGE_NAS_UTILISATEUR$NAS_UTILISATEUR" ]] || warn "Dossier d'appoint en SFTP : un identifiant est obligatoire (page Réglages, rubrique NAS) — non monté."
  [[ -n "$NAS_MOT_DE_PASSE$STOCKAGE_NAS_MOT_DE_PASSE" ]] || log "NAS en SFTP sans mot de passe : clé du serveur à autoriser sur le NAS → $(cat /etc/arrmada/nas_ssh_ed25519.pub)"
fi
# ── Disques d'appoint : disque du serveur + disques USB marqués ArrMada + dossier d'appoint du NAS, réunis par mergerfs
#    sur ${MEDIA_ROOT}. Rien ne change pour les applis (mêmes chemins) ; brancher ou éjecter un disque se fait à chaud.
mkdir -p /etc/arrmada /var/lib/arrmada
if [[ "$STOCKAGE_NAS_SEUL" == true && -z "$STOCKAGE_NAS" ]]; then
  warn "« Tout sur le NAS » demandé sans dossier d'appoint : ignoré, tout reste sur le serveur (page Réglages, rubrique NAS : indiquer le dossier)."
  STOCKAGE_NAS_SEUL=false
fi
_prio=$STOCKAGE_PRIORITE; [[ "$STOCKAGE_NAS_SEUL" == true ]] && _prio=nas_seul   # remplace l'ordre de remplissage
printf 'usb=%s\nnas=%s\npriorite=%s\nmarge=%s\nplace=%s\ninternes=%s\n' "$STOCKAGE_USB" "$STOCKAGE_NAS" "$_prio" "$STOCKAGE_MARGE" "$STOCKAGE_NAS_PLACE" "$STOCKAGE_DISQUES_INTERNES" > /etc/arrmada/stockage.conf
chmod 600 /etc/arrmada/stockage.conf
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/reglages/ejecter"
# À travers mergerfs, le root d'un conteneur (Jellyfin, MeTube, Navidrome : ${TARGET_USER} vu de la machine) perd son
# passe-droit sur les fichiers d'abc (UID ${CT_UID}) : mergerfs agit avec l'UID de l'appelant, sans ses capacités. Il
# écrit donc dans les dossiers des médias (775, groupe d'abc) par son appartenance à ce groupe.
if [[ "$STOCKAGE_USB" == true || -n "$STOCKAGE_NAS" || "$STOCKAGE_DISQUES_INTERNES" == true ]]; then
  _ct_grp=$(getent group "$CT_GID" | cut -d: -f1) || _ct_grp=""
  if [[ -z "$_ct_grp" ]]; then groupadd -r -g "$CT_GID" arrmada-livres && _ct_grp=arrmada-livres; fi
  if [[ -n "$_ct_grp" ]] && ! id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qxF "$_ct_grp"; then
    usermod -aG "$_ct_grp" "$TARGET_USER" && log "Stockage : ${TARGET_USER} ajouté au groupe ${_ct_grp} (écriture des conteneurs root à travers le pool)."
  fi
fi
cat "${SCRIPT_DIR}/outils/sbin/arrmada-stockage" > /usr/local/sbin/arrmada-stockage
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@CONF@|/etc/arrmada/stockage.conf|; s|@CRED@|/etc/arrmada/nas-appoint.cred|; s|@MEDIA@|${MEDIA_ROOT}|g;
  s|@USER@|${TARGET_USER}|; s|@CUID@|${CT_UID}|; s|@CGID@|${CT_GID}|; s|@ENVF@|${BASE_DIR}/.env.generated|;
  s|@ETATWEB@|${BASE_DIR}/reglages/stockage.json|; s|@DEMANDES@|${BASE_DIR}/reglages/ejecter|" /usr/local/sbin/arrmada-stockage
chmod 755 /usr/local/sbin/arrmada-stockage
# Le pool : mergerfs au premier plan, piloté par systemd. Avant les conteneurs (user@), Samba et les dossiers du NAS
# en lecture seule, qui se montent PAR-DESSUS (sinon le pool les cacherait).
cat > /etc/systemd/system/arrmada-stockage.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : stockage réuni (disque du serveur, disques USB, NAS d'appoint)
After=local-fs.target network-online.target
Wants=network-online.target
Before=smbd.service arrmada-nas.service user@${TARGET_UID}.service
[Service]
Type=simple
ExecCondition=/usr/local/sbin/arrmada-stockage voulu
ExecStartPre=/usr/local/sbin/arrmada-stockage preparer
ExecStart=/usr/local/sbin/arrmada-stockage pool
ExecStartPost=/usr/local/sbin/arrmada-stockage attendre
ExecStopPost=/usr/local/sbin/arrmada-stockage arreter
Restart=on-failure
RestartSec=5
TimeoutStartSec=3min
[Install]
WantedBy=multi-user.target
EOF
for _u in "user@${TARGET_UID}" smbd; do
  mkdir -p "/etc/systemd/system/${_u}.service.d"
  printf '# Généré par %s : démarre après le stockage réuni (sinon il verrait le disque du serveur seul)\n[Unit]\nAfter=arrmada-stockage.service\n' \
    "$SCRIPT_NAME" > "/etc/systemd/system/${_u}.service.d/arrmada-stockage.conf"
done
# Branchement / débranchement d'un disque USB : vérification immédiate (udev), et toutes les 2 min (NAS revenu, disque raté)
cat > /etc/systemd/system/arrmada-stockage-verif.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : disques d'appoint (branchement USB, NAS d'appoint, état)
After=arrmada-stockage.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-stockage usb
TimeoutStartSec=15min
EOF
cat > /etc/systemd/system/arrmada-stockage-verif.timer <<'EOF'
[Unit]
Description=Disques d'appoint : vérification toutes les 2 min
[Timer]
OnBootSec=2min
OnUnitActiveSec=2min
[Install]
WantedBy=timers.target
EOF
cat > /etc/udev/rules.d/90-arrmada-stockage.rules <<'EOF'
# Généré par le script ArrMada : un disque USB branché ou débranché est vu tout de suite (arrmada-stockage)
SUBSYSTEM=="block", ENV{ID_BUS}=="usb", ACTION=="add|remove", RUN+="/usr/bin/systemctl --no-block start arrmada-stockage-verif.service"
EOF
# Bouton « Éjecter » de la page Réglages : le conteneur dépose une demande, arrmada-stockage la revérifie en root
cat > /etc/systemd/system/arrmada-stockage-demande.path <<EOF
[Unit]
Description=Demandes « Éjecter » de la page Réglages
[Path]
PathExistsGlob=${BASE_DIR}/reglages/ejecter/*.req
[Install]
WantedBy=paths.target
EOF
# Tout sur le NAS : déplacement des médias du serveur vers le NAS (lancé par arrmada-stockage actualiser quand il en
# reste ; peut durer des heures : priorité basse, jamais limité dans le temps, repris au passage suivant s'il s'arrête)
cat > /etc/systemd/system/arrmada-stockage-migration.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : déplacement des médias du serveur vers le NAS (tout sur le NAS)
After=arrmada-stockage.service
Requires=arrmada-stockage.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-stockage migrer
TimeoutStartSec=infinity
Nice=19
IOSchedulingClass=idle
EOF
cat > /etc/systemd/system/arrmada-stockage-demande.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : éjection d'un disque USB demandée par la page Réglages
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-stockage traiter
EOF
systemctl daemon-reload
udevadm control --reload-rules 2>/dev/null || true
systemctl enable arrmada-stockage.service >/dev/null 2>&1 || true
systemctl enable --now arrmada-stockage-demande.path >/dev/null 2>&1 || warn "Stockage : bouton Éjecter de la page Réglages inactif (arrmada-stockage-demande.path)."

# ── Sonde du NAS : partages du réseau local (liste déroulante de la page Réglages) et essai d'un accès, avec la cause
# d'un refus (compte inconnu, mot de passe, droits, écriture, NAS muet…). La page dépose une demande, la sonde (root)
# la revérifie ; résultat dans reglages/nas.json, sans aucun mot de passe. En console : arrmada-nas-sonde chercher.
cat "${SCRIPT_DIR}/outils/sbin/arrmada-nas-sonde" > /usr/local/sbin/arrmada-nas-sonde
sed -i "s|@REGL@|${BASE_DIR}/reglages|; s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@CUID@|${CT_UID}|; s|@CGID@|${CT_GID}|" /usr/local/sbin/arrmada-nas-sonde
chmod 755 /usr/local/sbin/arrmada-nas-sonde
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 700 "${BASE_DIR}/reglages/nas"   # demandes (mot de passe à essayer : 600)
rm -f "${BASE_DIR}/reglages/nas/"*.req
cat > /etc/systemd/system/arrmada-nas-sonde.path <<EOF
[Unit]
Description=Demandes de la page Réglages : partages du réseau, essai d'accès au NAS
[Path]
PathExistsGlob=${BASE_DIR}/reglages/nas/*.req
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/arrmada-nas-sonde.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : partages du réseau et essai d'accès au NAS (page Réglages)
After=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-nas-sonde traiter
TimeoutStartSec=300
RuntimeDirectory=arrmada-nas-sonde
RuntimeDirectoryMode=0700
PrivateTmp=yes
NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
ReadWritePaths=${BASE_DIR}/reglages /etc/arrmada
EOF
systemctl daemon-reload
systemctl enable --now arrmada-nas-sonde.path >/dev/null 2>&1 || warn "NAS : recherche et essai depuis la page Réglages inactifs (arrmada-nas-sonde.path)."
if [[ "$STOCKAGE_USB" == true || -n "$STOCKAGE_NAS" ]] || grep -q $'\tinterne$' /var/lib/arrmada/stockage-usb.list 2>/dev/null; then
  systemctl enable --now arrmada-stockage-verif.timer >/dev/null 2>&1 || warn "Stockage : vérification toutes les 2 min non activée."
else
  systemctl disable --now arrmada-stockage-verif.timer >/dev/null 2>&1 || true
fi
if [[ "$STOCKAGE_DISQUES_INTERNES" == true ]]; then
  while IFS= read -r _l; do [[ -n "$_l" ]] && log "  ${_l#\[arrmada-stockage\] }"; done < <(/usr/local/sbin/arrmada-stockage internes 2>&1)
fi
if command -v mergerfs >/dev/null; then
  while IFS= read -r _l; do [[ -n "$_l" ]] && log "  ${_l#\[arrmada-stockage\] }"; done < <(/usr/local/sbin/arrmada-stockage actualiser 2>&1)
  while IFS= read -r _l; do [[ -n "$_l" ]] && log "  ${_l}"; done < <(/usr/local/sbin/arrmada-stockage etat 2>&1 | head -n 8)
else
  warn "Stockage : mergerfs absent (installation ratée plus haut) — disques d'appoint inactifs, relancer le script."
fi

cat "${SCRIPT_DIR}/outils/sbin/arrmada-nas" > /usr/local/sbin/arrmada-nas
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@CONF@|/etc/arrmada/nas.conf|g; s|@CRED@|/etc/arrmada/nas.cred|g; s|@MEDIA_ROOT@|${MEDIA_ROOT}|;
  s|@USER@|${TARGET_USER}|; s|@TUID@|${TARGET_UID}|; s|@CUID@|${CT_UID}|; s|@CGID@|${CT_GID}|; s|@ENVF@|${BASE_DIR}/.env.generated|" /usr/local/sbin/arrmada-nas
chmod 755 /usr/local/sbin/arrmada-nas
cat > /etc/systemd/system/arrmada-nas.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : dossiers du NAS (montage, applis, livres)
After=network-online.target remote-fs.target
Wants=network-online.target
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-nas
Nice=10
IOSchedulingClass=idle
TimeoutStartSec=30min
EOF
cat > /etc/systemd/system/arrmada-nas.timer <<'EOF'
[Unit]
Description=Dossiers du NAS : NAS rallumé retrouvé, nouveaux livres copiés (toutes les 10 min)
[Timer]
OnBootSec=3min
OnUnitActiveSec=10min
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload
# Montages AVANT le (re)démarrage des conteneurs : ils les voient d'emblée. Le reste (applis, livres) après le démarrage.
while IFS= read -r _l; do [[ -n "$_l" ]] && log "  ${_l#\[arrmada-nas\] }"; done < <(/usr/local/sbin/arrmada-nas monter 2>&1)
if [[ -n "$NAS_FILMS$NAS_SERIES$NAS_MUSIQUE$NAS_LIVRES" ]]; then
  systemctl enable --now arrmada-nas.timer >/dev/null 2>&1 || warn "NAS : vérification toutes les 10 min non activée (arrmada-nas.timer)."
else
  systemctl disable --now arrmada-nas.timer >/dev/null 2>&1 || true
fi

# ── Dossier réseau « Livres » (Samba) = dossier import-livres de CWA, au nom de l'UID « abc » des conteneurs
APPAREIL_MUSIQUE=false   # dossier réseau Musique en place (page « Installer sur cet appareil »)
if [[ "$PARTAGE_LIVRES" == true || "$PARTAGE_MUSIQUE" == true || "$DL" == true ]] && command -v smbd >/dev/null; then
  # Compte Unix sans connexion ni dossier personnel, au même UID qu'abc : CWA peut supprimer ce qu'il a importé.
  _smb_u=$(getent passwd "$CT_UID" | cut -d: -f1) || _smb_u=""   # getent : code 2 si personne n'a cet UID
  if [[ -z "$_smb_u" ]]; then
    getent group "$CT_GID" >/dev/null || groupadd -r -g "$CT_GID" arrmada-livres
    useradd -r -M -d /nonexistent -s /usr/sbin/nologin -u "$CT_UID" -g "$CT_GID" -c "ArrMada - dossier reseau Livres" arrmada-livres 2>/dev/null   # (UID hors plage « système » : avertissement sans objet)
    _smb_u=arrmada-livres
  fi
  _smb_g=$(getent group "$CT_GID" | cut -d: -f1) || _smb_g=""; _smb_g=${_smb_g:-$CT_GID}
  backup_once /etc/samba/smb.conf
  _smb_neuf=$(cat <<EOF
# Généré par ${SCRIPT_NAME} (PARTAGE_LIVRES) — modifié à chaque passage : changer le script, pas ce fichier.
# Original de Debian : smb.conf.orig-deploy-stack
[global]
   workgroup = WORKGROUP
   server string = ${DISPLAY_NAME}
   server role = standalone server
   # Réseau local et Tailscale seulement (le pare-feu de la machine filtre en plus les appareils inconnus)
   hosts allow = 127.0.0.1 ::1 ${LAN_SUBNET} 100.64.0.0/10 fe80::/10 fd00::/8
   map to guest = never
   restrict anonymous = 2   # pas même la liste des partages sans identifiant
   username map = /etc/samba/arrmada-utilisateurs.map
   server min protocol = SMB2_10
   disable netbios = yes
   smb ports = 445
   load printers = no
   printing = bsd
   printcap name = /dev/null
   disable spoolss = yes
   log file = /var/log/samba/log.%m
   max log size = 1000
   logging = file
EOF
)
  if [[ "$PARTAGE_LIVRES" == true ]]; then _smb_neuf+=$'\n'$(cat <<EOF

[Livres]
   comment = Livres à déposer : ils arrivent seuls dans la Bibliothèque de bord (Calibre-Web)
   path = ${MEDIA_ROOT}/import-livres
   valid users = ${_smb_u}
   read only = no
   force user = ${_smb_u}
   force group = ${_smb_g}
   create mask = 0664
   directory mask = 0775
   # Fichiers cachés de macOS et Windows : jamais déposés (CWA les prendrait pour des livres illisibles)
   veto files = /._*/.DS_Store/Thumbs.db/desktop.ini/
   delete veto files = yes

[Bibliothèque]
   comment = Tous les livres de la Bibliothèque de bord, rangés par genre puis par auteur (lecture seule)
   path = ${MEDIA_ROOT}/livres-par-genre
   valid users = ${_smb_u}
   read only = yes
   force user = ${_smb_u}
EOF
); fi
  if [[ "$DL" == true ]]; then _smb_neuf+=$'\n'$(cat <<EOF

[Telechargements]
   comment = Tout ce que le navire a téléchargé, jeux et logiciels compris (lecture seule, compte admin)
   path = ${MEDIA_ROOT}/downloads
   valid users = ${_smb_u}
   read only = yes
   force user = ${_smb_u}

[Arrivages]
   comment = Films et séries à faire entrer dans la bibliothèque (page Réglages, Films et séries)
   path = ${MEDIA_ROOT}/arrivages
   valid users = ${_smb_u}
   read only = no
   force user = ${_smb_u}
   force group = ${_smb_g}
   create mask = 0664
   directory mask = 0775
   veto files = /._*/.DS_Store/Thumbs.db/desktop.ini/
   delete veto files = yes
EOF
); fi
  if [[ "$PARTAGE_MUSIQUE" == true ]]; then
    # Compte « famille » (lecture seule) : un compte Unix sans connexion, connu de Samba seulement
    id arrmada-famille >/dev/null 2>&1 || useradd -r -M -d /nonexistent -s /usr/sbin/nologin -c "ArrMada - dossier reseau Musique" arrmada-famille 2>/dev/null
    _smb_neuf+=$'\n'$(cat <<EOF

[Musique]
   comment = Toute la musique du navire (lecture seule)
   path = ${MEDIA_ROOT}/musique
   valid users = ${_smb_u} arrmada-famille
   read only = yes
   force user = ${_smb_u}
   veto files = /._*/.DS_Store/Thumbs.db/desktop.ini/
EOF
)
  fi
  printf '%s = admin\n' "$_smb_u" > /etc/samba/arrmada-utilisateurs.map   # identifiant « admin », comme partout
  [[ "$PARTAGE_MUSIQUE" == true ]] && printf 'arrmada-famille = famille\n' >> /etc/samba/arrmada-utilisateurs.map
  _smb_change=0
  [[ "$(cat /etc/samba/smb.conf 2>/dev/null)" == "$_smb_neuf" ]] || { printf '%s\n' "$_smb_neuf" > /etc/samba/smb.conf; _smb_change=1; }
  testparm -s /etc/samba/smb.conf >/dev/null 2>&1 || warn "Dossier réseau Livres : configuration Samba refusée (testparm -s)."
  # Mot de passe = mot de passe d'administration (resynchronisé à chaque passage : suit ses changements)
  printf '%s\n%s\n' "$AUTHENTIK_BOOTSTRAP_PASSWORD" "$AUTHENTIK_BOOTSTRAP_PASSWORD" | smbpasswd -s -a "$_smb_u" >/dev/null 2>&1 \
    || warn "Dossier réseau Livres : mot de passe Samba non posé (smbpasswd -a ${_smb_u})."
  if [[ "$PARTAGE_MUSIQUE" == true ]]; then
    printf 'famille\nfamille\n' | smbpasswd -s -a arrmada-famille >/dev/null 2>&1 && APPAREIL_MUSIQUE=true \
      || warn "Dossier réseau Musique : compte famille non posé (smbpasswd -a arrmada-famille)."
  elif id arrmada-famille >/dev/null 2>&1; then smbpasswd -x arrmada-famille >/dev/null 2>&1 || true; fi
  systemctl disable --now "$(service_nom nmbd)" >/dev/null 2>&1 || true   # NetBIOS inutile (adresse .local par Avahi, wsdd2 pour Windows)
  systemctl enable "$(service_nom smbd)" >/dev/null 2>&1 || true
  # SELinux (Fedora, RHEL…) : Samba n'écrit que dans les dossiers étiquetés pour lui ; ceux-ci sont aussi ceux des
  # applis (et parfois un NAS ou des disques réunis, qu'on ne peut pas étiqueter) → partage autorisé partout.
  if command -v selinuxenabled >/dev/null 2>&1 && selinuxenabled && [[ "$(getsebool samba_export_all_rw 2>/dev/null)" != *" on" ]]; then
    setsebool -P samba_export_all_rw on 2>/dev/null || warn "SELinux : samba_export_all_rw non activé, les dossiers réseau resteront en lecture seule."
  fi
  if (( _smb_change )) || ! systemctl is-active --quiet "$(service_nom smbd)"; then
    systemctl restart "$(service_nom smbd)" || warn "Dossier réseau Livres : Samba ne démarre pas → journalctl -u smbd"
  fi
  systemctl enable --now "$(service_nom wsdd2)" >/dev/null 2>&1 || true
  # Annonce sur le réseau (Finder du Mac, gestionnaires de fichiers Linux) : la machine apparaît d'elle-même
  cat > /etc/avahi/services/arrmada-smb.service <<'EOF'
<?xml version="1.0" standalone='no'?>
<!DOCTYPE service-group SYSTEM "avahi-service.dtd">
<service-group>
  <name replace-wildcards="yes">%h</name>
  <service><type>_smb._tcp</type><port>445</port></service>
</service-group>
EOF
  [[ "$PARTAGE_LIVRES" == true ]] && log "Dossiers réseau « Livres » (dépôt) et « Bibliothèque » (lecture seule) : \\\\\\\\${NODE_NAME}.local\\Livres (Windows) ou smb://${NODE_NAME}.local/Livres (Mac, Linux), identifiant admin."
  [[ "$DL" == true ]] && log "Dossier réseau « Telechargements » (tout le téléchargé, jeux compris, lecture seule) : smb://${NODE_NAME}.local/Telechargements, compte admin."
  [[ "$DL" == true ]] && log "Dossier réseau « Arrivages » (films et séries à faire entrer, page Réglages → Films et séries) : \\\\\\\\${NODE_NAME}.local\\Arrivages ou smb://${NODE_NAME}.local/Arrivages, identifiant admin."
  [[ "$APPAREIL_MUSIQUE" == true ]] && log "Dossier réseau « Musique » (lecture seule) : \\\\\\\\${NODE_NAME}.local\\Musique (Windows) ou smb://${NODE_NAME}.local/Musique, identifiant famille, mot de passe famille."
elif [[ "$PARTAGE_LIVRES" == true || "$PARTAGE_MUSIQUE" == true ]]; then
  warn "Dossiers réseau « Livres » / « Musique » : Samba absent (installation ratée plus haut) — relancer le script."
else
  systemctl disable --now "$(service_nom smbd)" "$(service_nom wsdd2)" >/dev/null 2>&1 || true
  rm -f /etc/avahi/services/arrmada-smb.service
fi

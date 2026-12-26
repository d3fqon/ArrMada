# shellcheck shell=bash
# ArrMada — 2. Podman sans root pour le compte utilisateur.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 2. PODMAN ROOTLESS POUR "user"
###############################################################################
step "Vérification subuid/subgid pour ${TARGET_USER}..."
grep -q "^${TARGET_USER}:" /etc/subuid 2>/dev/null || echo "${TARGET_USER}:100000:65536" >> /etc/subuid
grep -q "^${TARGET_USER}:" /etc/subgid 2>/dev/null || echo "${TARGET_USER}:100000:65536" >> /etc/subgid

# Accès au GPU (accélération matérielle Jellyfin) : groupes render/video.
for _g in render video; do
  getent group "$_g" >/dev/null 2>&1 && ! id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qx "$_g" && usermod -aG "$_g" "$TARGET_USER"
done
# Le gestionnaire systemd de TARGET_USER (il lance la pile au démarrage et à la mise à jour du dimanche) garde les
# groupes qu'il avait à son lancement : s'il lui manque render/video, Jellyfin démarré par lui ne voit pas le GPU
# (transcodage et TV en direct en échec : « Device creation failed »). Il est alors relancé ici, avant le démarrage
# des conteneurs (la pile est relancée plus bas de toute façon).
_um=$(pgrep -u "$TARGET_USER" -xo systemd 2>/dev/null || true)
if [[ -n "$_um" ]]; then
  _um_gids=" $(awk '/^Groups:/{$1=""; print}' "/proc/${_um}/status" 2>/dev/null) "; _um_manque=""
  for _g in render video; do
    _gid=$(getent group "$_g" | cut -d: -f3)
    [[ -n "$_gid" && "$_um_gids" != *" ${_gid} "* ]] && id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qx "$_g" && _um_manque+=" $_g"
  done
  if [[ -n "$_um_manque" ]]; then
    log "Gestionnaire systemd de ${TARGET_USER} lancé sans les groupes${_um_manque} : relancé pour donner le GPU à Jellyfin."
    systemctl restart "user@${TARGET_UID}.service" || warn "user@${TARGET_UID} non relancé : accélération matérielle de Jellyfin active seulement après un redémarrage (reboot)."
  fi
fi

step "Activation du linger pour ${TARGET_USER} (services persistants sans login)..."
loginctl enable-linger "$TARGET_USER"
# Force le démarrage immédiat de l'instance systemd --user plutôt que
# d'attendre qu'un "su -" la déclenche indirectement (pas garanti selon la
# config PAM du système) — crée /run/user/<uid> dont dépend tout le reste.
systemctl start "user@$(id -u "$TARGET_USER").service" 2>/dev/null || true
sleep 2

step "Activation du socket Podman rootless (utile pour Portainer)..."
# Le service API de Podman écrivait chaque requête dans le journal (« info ») : avertissements seulement.
_pdir="/home/${TARGET_USER}/.config/systemd/user/podman.service.d"
mkdir -p "$_pdir"
printf '[Service]\nEnvironment=LOGGING="--log-level=warn"\n' > "${_pdir}/arrmada.conf"
chown -R "${TARGET_USER}:" "/home/${TARGET_USER}/.config/systemd"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
user_systemctl enable --now podman.socket || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
# Le service API (podman system service) ne relit containers.conf qu'à son démarrage.
if [[ "${PODMAN_CONF_CHANGED:-0}" == "1" ]]; then
  user_systemctl try-restart podman.service || warn "podman.service (API) non redémarré — la nouvelle config Podman ne sera prise en compte qu'au prochain reboot."
fi

# shellcheck shell=bash
# ArrMada — Utilitaires : journal, étapes, attentes, paquets, appels aux API.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# Utilitaires
###############################################################################
log()  { echo -e "\e[1;32m[$(date '+%H:%M:%S')] [ArrMada]\e[0m $*"; }
warn() { echo -e "\e[1;33m[$(date '+%H:%M:%S')] [ArrMada][WARN]\e[0m $*"; }
(( ${#REGLAGES_IGNORES[@]} )) && warn "Réglages illisibles dans ${REGLAGES_CONF}, valeur par défaut gardée (attendu true ou false) : ${REGLAGES_IGNORES[*]}"
die()  { echo -e "\e[1;31m[$(date '+%H:%M:%S')] [ArrMada][ERREUR]\e[0m $*" >&2; exit 1; }
# Écrit l'entrée standard dans FICHIER (droits 644 par défaut) par un temporaire unique puis un renommage : jamais de
# fichier à moitié écrit, et root ne suit jamais un lien posé dans un dossier qui appartient à l'utilisateur.
ecrire_fichier() {   # ecrire_fichier FICHIER [DROITS]
  local t; t=$(mktemp "${1}.XXXXXX") || return 1
  if cat > "$t" && chmod "${2:-644}" "$t" && mv -f "$t" "$1"; then return 0; fi
  rm -f "$t"; return 1
}

# ---------------------------------------------------------------------------------------------------------------------
# Famille du système : debian (Debian 13, Ubuntu 24.04 : testés) ou rhel (Fedora 45, AlmaLinux 10 : testés ; RHEL et
# Rocky, mêmes paquets qu'Alma). Toutes les installations passent par ces fonctions : sous Debian, elles lancent
# exactement les mêmes commandes qu'avant (apt-get, dpkg) ; sous rhel, dnf et rpm, avec les noms de paquets traduits.
# Les différences (SELinux, firewalld, dnf-automatic, zram-generator, motd, EPEL) : docs/compatibilite-rhel.md.
# ---------------------------------------------------------------------------------------------------------------------
OS_FAMILLE=debian
if [[ -r /etc/os-release ]] && ! command -v apt-get >/dev/null 2>&1 && command -v dnf >/dev/null 2>&1; then
  case " $(. /etc/os-release; echo "${ID:-} ${ID_LIKE:-}") " in *" fedora "*|*" rhel "*|*" centos "*) OS_FAMILLE=rhel ;; esac
fi
# Nom Debian -> nom Fedora/RHEL (vide = inutile là-bas ; absent de la table = même nom)
declare -A PAQUET_RHEL=([dnsutils]=bind-utils [iputils-ping]=iputils [librsvg2-bin]=librsvg2-tools [zram-tools]=zram-generator
  [unattended-upgrades]=dnf-automatic [sqlite3]=sqlite [avahi-utils]=avahi-tools [avahi-daemon]=avahi [nfs-common]=nfs-utils
  [dbus-user-session]="" [uidmap]=shadow-utils [iproute2]=iproute [procps]=procps-ng [shellcheck]=ShellCheck
  [smbclient]=samba-client [wsdd2]=wsdd [sshfs]=fuse-sshfs [ffmpeg]=ffmpeg-free [apprise]=python3-apprise
  [virtualbox-guest-utils]=virtualbox-guest-additions)
paquets_rhel() { local p; for p in "$@"; do if [[ -v "PAQUET_RHEL[$p]" ]]; then [[ -n "${PAQUET_RHEL[$p]}" ]] && echo "${PAQUET_RHEL[$p]}"; else echo "$p"; fi; done; }
# paquets_installer NOM… (noms Debian) : même code de retour qu'apt-get ; la sortie est celle de l'outil
paquets_installer() {
  if [[ "$OS_FAMILLE" == rhel ]]; then
    # Un paquet absent des dépôts ne doit pas faire échouer tout le lot : on installe ce qui existe, on va chercher le
    # reste ailleurs (paquet_rhel_ailleurs), et le code de retour signale ce qui manque encore.
    local l n rc=0; mapfile -t l < <(paquets_rhel "$@"); (( ${#l[@]} )) || return 0
    if dnf --version 2>/dev/null | grep -qi dnf5; then dnf install -y -q --skip-unavailable "${l[@]}"
    else dnf install -y -q --setopt=strict=0 "${l[@]}"; fi
    for n in "${l[@]}"; do
      rpm -q --whatprovides "$n" >/dev/null 2>&1 || paquet_rhel_ailleurs "$n" || { echo "Paquet introuvable : $n" >&2; rc=1; }
    done
    return "$rc"
  else apt-get install -y -qq "$@"; fi
}
# Paquets hors des dépôts Fedora/RHEL : mergerfs (RPM publié par le projet, pour la version du système ou la plus
# proche en dessous)
paquet_rhel_ailleurs() {
  case $1 in
    mergerfs)
      local j u id ver arch; id=$(. /etc/os-release; echo "${ID:-}"); ver=$(. /etc/os-release; echo "${VERSION_ID%%.*}"); arch=$(uname -m)
      j=$(curl -fsSL -m 30 https://api.github.com/repos/trapexit/mergerfs/releases/latest) || return 1
      if [[ "$id" == fedora ]]; then
        u=$(jq -r --arg a "$arch" --argjson n "${ver:-0}" '[.assets[] | select(.name | test("\\.fc[0-9]+\\." + $a + "\\.rpm$"))
          | {u: .browser_download_url, k: (.name | capture("\\.fc(?<k>[0-9]+)\\.").k | tonumber)} | select(.k <= $n)] | max_by(.k) | .u // empty' <<<"$j")
      else
        u=$(jq -r --arg a "$arch" --arg n "$ver" '[.assets[] | select(.name | test("\\.el" + $n + "\\." + $a + "\\.rpm$"))][0].browser_download_url // empty' <<<"$j")
      fi
      [[ -n "$u" ]] && dnf install -y -q "$u" ;;
    *) return 1 ;;
  esac
}
paquets_index() { if [[ "$OS_FAMILLE" == rhel ]]; then depots_rhel; dnf makecache -q; else apt-get update -qq; fi; }
# RHEL, Alma, Rocky : EPEL (podman-compose, arp-scan, qrencode…) et CRB (dont EPEL dépend). Rien à faire sous Fedora.
depots_rhel() {
  local id ver; id=$(. /etc/os-release; echo "${ID:-}"); ver=$(. /etc/os-release; echo "${VERSION_ID%%.*}")
  [[ "$id" == fedora ]] && return 0
  rpm -q epel-release >/dev/null 2>&1 || dnf install -y -q epel-release >/dev/null 2>&1 \
    || dnf install -y -q "https://dl.fedoraproject.org/pub/epel/epel-release-latest-${ver}.noarch.rpm" >/dev/null 2>&1 \
    || { warn "EPEL non installé : certains paquets manqueront."; return 0; }
  if command -v crb >/dev/null 2>&1; then crb enable >/dev/null 2>&1 || true
  else dnf config-manager --set-enabled crb >/dev/null 2>&1 || true; fi
}
paquet_present() { if [[ "$OS_FAMILLE" == rhel ]]; then local n; n=$(paquets_rhel "$1"); [[ -z "$n" ]] || rpm -q "$n" >/dev/null 2>&1; else dpkg -s "$1" >/dev/null 2>&1; fi; }
# Noms de services qui diffèrent (Debian -> Fedora/RHEL)
service_nom() { [[ "$OS_FAMILLE" == rhel ]] && case "$1" in ssh) echo sshd; return ;; smbd) echo smb; return ;; nmbd) echo nmb; return ;; wsdd2) echo wsdd; return ;; esac; echo "$1"; }

# Jalons majeurs avec pourcentage, pour ne pas donner l'impression que le
# script est bloqué sur les étapes longues (paquets, images...). TOTAL_STEPS
# doit matcher le nombre d'appels à step() plus bas (pas critique si décalé
# de 1-2 — c'est indicatif, pas une barre de progression exacte).
TOTAL_STEPS=$(cat "${SCRIPT_DIR}/${SCRIPT_NAME}" "${SCRIPT_DIR}"/lib/*.sh "${SCRIPT_DIR}"/etapes/*.sh 2>/dev/null | grep -cE '^[[:space:]]*step "') || TOTAL_STEPS=35   # compté dans le script et ses étapes : reste juste si on ajoute une étape
STEP_NUM=0
step() {
  STEP_NUM=$((STEP_NUM+1))
  local pct=$(( STEP_NUM * 100 / TOTAL_STEPS ))
  echo -e "\e[1;36m[$(date '+%H:%M:%S')] [ArrMada] [${STEP_NUM}/${TOTAL_STEPS} ~${pct}%]\e[0m $*"
}


backup_once() {
  # $1 = fichier à sauvegarder avant modification (si le fichier n'existe
  # pas encore — cas normal pour un fichier créé pour la 1ère fois — ne
  # rien faire, mais TOUJOURS retourner 0 : sinon le [[ ]] interne renvoie
  # son propre code d'échec, qui tue tout le script sous set -e).
  [[ -f "$1" && ! -f "$1.orig-deploy-stack" ]] && cp -a "$1" "$1.orig-deploy-stack"
  return 0
}

user_systemctl() {
  # Exécute "systemctl --user $*" pour TARGET_USER. "su -" ne déclenche pas
  # toujours pam_systemd (dépend de la config PAM du système), donc
  # XDG_RUNTIME_DIR n'est pas toujours défini automatiquement et
  # systemctl --user échoue avec "Failed to connect to bus" — peu importe
  # combien de temps on attend, ce n'est pas une histoire de timing. On le
  # fixe donc explicitement à chaque appel.
  local tries=0 max=6
  local uid; uid=$(id -u "$TARGET_USER")
  until su - "$TARGET_USER" -c "XDG_RUNTIME_DIR=/run/user/${uid} systemctl --user $*" 2>/dev/null; do
    tries=$((tries+1))
    if (( tries >= max )); then
      warn "systemctl --user $* a échoué après ${max} tentatives, même avec XDG_RUNTIME_DIR forcé. À relancer à la main : su - ${TARGET_USER} -c 'XDG_RUNTIME_DIR=/run/user/${uid} systemctl --user $*' ; si ça échoue encore : systemctl status user@${uid}.service"
      return 1
    fi
    sleep 2
  done
  return 0
}
# Minuteries de la chaîne torrent : actives avec les téléchargements (TELECHARGEMENTS=true), arrêtées sinon.
minuteries_dl() {
  if [[ "$DL" == true ]]; then
    user_systemctl enable --now "$@" || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
  else
    user_systemctl disable --now "$@" >/dev/null 2>&1 || true
  fi
}

user_podman() {
  # Les conteneurs sont rootless, sous TARGET_USER : un "podman ps"/"inspect"
  # lancé en root ne les voit PAS (stockage séparé). On exécute donc podman
  # en tant que TARGET_USER, avec HOME et XDG_RUNTIME_DIR explicites (runuser
  # ne les réinitialise pas) et depuis "/" (le cwd root n'est pas lisible
  # par l'utilisateur).
  runuser -u "$TARGET_USER" -- env -C / \
    "HOME=/home/${TARGET_USER}" "XDG_RUNTIME_DIR=/run/user/$(id -u "$TARGET_USER")" \
    podman "$@"
}

user_unshare_chown() {
  # Rootless : UID/GID "dans le conteneur" != UID hôte. Les images qui tournent en non-root (seerr, authentik,
  # apps linuxserver "abc") ne peuvent pas écrire dans un dossier appartenant à l'utilisateur hôte (vu comme root dans
  # le conteneur). "podman unshare chown" attribue le dossier à l'UID *interne* voulu. $1 = UID:GID interne, suite = chemins.
  # Calcul direct de l'UID vu de la machine (0 interne = TARGET_USER, n interne = début de la plage subuid + n - 1), puis
  # chown en root : marche aussi à travers le stockage réuni (mergerfs/FUSE refuse un chown venu d'un espace de noms).
  local owner="$1" iu ig hu hg su sg; shift
  iu=${owner%%:*} ig=${owner#*:}
  su=$(awk -F: -v u="$TARGET_USER" '$1==u{print $2; exit}' /etc/subuid); sg=$(awk -F: -v u="$TARGET_USER" '$1==u{print $2; exit}' /etc/subgid)
  if (( iu == 0 )); then hu=$TARGET_UID; else hu=$(( ${su:-100000} + iu - 1 )); fi
  if (( ig == 0 )); then hg=$(id -g "$TARGET_USER"); else hg=$(( ${sg:-100000} + ig - 1 )); fi
  chown "${hu}:${hg}" "$@" 2>/dev/null \
    || warn "chown ${owner} (machine : ${hu}:${hg}) $* a échoué — l'appli concernée pourrait ne pas pouvoir y écrire."
  return 0
}
# Démarrer, arrêter, relancer une appli (ou « tout » : la stack entière). Les applis sont lancées par systemd (Quadlet,
# machinerie/quadlet.py) ou, sur un Podman sans Quadlet (Debian 12), par podman-compose. Sous Quadlet, un « podman
# stop » serait aussitôt défait (systemd relance l'appli) et un « podman restart » se battrait avec lui : tout passe
# donc par ici, qui choisit. Copiée telle quelle dans /usr/local/bin/arrmada-appli pour les scripts générés.
#   arrmada_appli start|stop|restart [-t SECONDES] NOM…|tout
arrmada_appli() {
  local act=${1:-} t="" n u rc=0 cible
  shift || true
  [[ "${1:-}" == -t && $# -ge 3 ]] && { t=$2; shift 2; }
  [[ "$act" =~ ^(start|stop|restart)$ && $# -gt 0 ]] || { echo "usage : arrmada-appli start|stop|restart [-t SECONDES] NOM…|tout" >&2; return 2; }
  local -a run=()
  [[ "$(id -u)" == "$(id -u "$TARGET_USER")" ]] || run=(runuser -u "$TARGET_USER" -- env -C / "HOME=/home/${TARGET_USER}" "XDG_RUNTIME_DIR=/run/user/$(id -u "$TARGET_USER")")
  local quadlet=false
  [[ "$("${run[@]}" systemctl --user is-enabled arrmada-stack.target 2>/dev/null)" == enabled ]] && quadlet=true
  for n; do
    [[ "$n" =~ ^[a-z0-9][a-z0-9_.-]{0,62}$ ]] || { echo "arrmada-appli : nom refusé : ${n}" >&2; rc=2; continue; }
    if [[ "$n" == tout ]]; then
      if $quadlet; then cible=arrmada-stack.target; else cible=podman-compose-stack.service; fi
      "${run[@]}" systemctl --user "$act" "$cible" || rc=1
      continue
    fi
    u=$("${run[@]}" podman container inspect --format '{{index .Config.Labels "PODMAN_SYSTEMD_UNIT"}}' "$n" 2>/dev/null) || u=""
    [[ "$u" == podman-compose@* ]] && u=""   # étiquette que podman-compose pose aussi, sans service derrière
    if $quadlet && { [[ -n "$u" ]] || ! "${run[@]}" podman container exists "$n" 2>/dev/null; }; then
      "${run[@]}" systemctl --user "$act" "${u:-${n}.service}" || rc=1
    elif [[ "$act" == start ]] && ! "${run[@]}" podman container exists "$n" 2>/dev/null; then   # jamais créé
      "${run[@]}" podman-compose --env-file "${BASE_DIR}/.env.generated" -f "${BASE_DIR}/docker-compose.yml" up -d "$n" >/dev/null 2>&1 || rc=1
    else
      "${run[@]}" podman "$act" ${t:+-t "$t"} "$n" >/dev/null || rc=1
    fi
  done
  return "$rc"
}
ecrire_arrmada_appli() {
  { printf '#!/usr/bin/env bash\n# arrmada-appli — généré par %s : démarrer, arrêter, relancer une appli d%sArrMada (ou « tout »).\n' "$SCRIPT_NAME" "'"
    printf '# Usage : arrmada-appli start|stop|restart [-t SECONDES] NOM…|tout   (root ou %s)\nset -uo pipefail\n' "$TARGET_USER"
    printf 'export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin\nTARGET_USER=%q BASE_DIR=%q\n' "$TARGET_USER" "$BASE_DIR"
    declare -f arrmada_appli
    echo 'arrmada_appli "$@"'
  } > /usr/local/bin/arrmada-appli.tmp && chmod 755 /usr/local/bin/arrmada-appli.tmp && mv -f /usr/local/bin/arrmada-appli.tmp /usr/local/bin/arrmada-appli
}
own_root_items() {
  # Rend à TARGET_USER uniquement ce que CE SCRIPT (root) a créé. Jamais de "chown -R" aveugle : il écraserait les
  # fichiers des conteneurs (appartenant à des UID internes) et casserait les apps déjà démarrées lors d'une relance.
  # -xdev : ne descend jamais dans un partage du NAS monté sous MEDIA_ROOT (lecture seule, parfois des To de fichiers).
  find "$@" -xdev -user root -exec chown "${TARGET_USER}:${TARGET_USER}" {} + 2>/dev/null || true
  return 0
}

[[ $EUID -eq 0 ]] || die "Ce script doit être exécuté en root."
id -u "$TARGET_USER" &>/dev/null || die "L'utilisateur '$TARGET_USER' n'existe pas."
# Noyau en cours retiré (mise à jour du noyau sans redémarrage) : plus aucun module chargeable (pare-feu, réseau des
# conteneurs), et l'échec arriverait plus loin avec un message trompeur. Rien n'a encore été modifié à ce stade.
[[ -d "/lib/modules/$(uname -r)" ]] \
  || die "Le noyau en cours ($(uname -r)) n'est plus installé (mis à jour ou remplacé) : redémarrer la machine, puis relancer ce script. Rien n'a été modifié."
# Machine restée en UTC (image cloud ou de VM sans fuseau) : celui déduit de la langue, pour que les tâches de nuit
# (ménage, redémarrage, sauvegarde) tournent à l'heure de la maison, comme les applis
[[ -n "$NAVIRE_RENOMME" ]] && log "Navire renommé (page Réglages) : ${NAVIRE_RENOMME} ; toutes les adresses suivent le nouveau nom."
if [[ -n "${HOTE_TZ_UTC:-}" ]] && timedatectl set-timezone "$HOTE_TZ" 2>/dev/null; then
  log "Fuseau horaire de la machine : ${HOTE_TZ} (elle était en UTC)."
fi
if [[ "$OS_FAMILLE" == rhel ]]; then
  log "Famille Red Hat : testé sur Fedora 45 et AlmaLinux 10 (SELinux actif). Détails : docs/compatibilite-rhel.md."
fi
# Une seule exécution à la fois (y compris celle lancée par la page web « Réglages », qui attend la fin de celle-ci)
if _p=$(cat /run/arrmada-deploy.pid 2>/dev/null) && [[ -n "$_p" && "$_p" != "$$" ]] && grep -qaF "$SCRIPT_NAME" "/proc/${_p}/cmdline" 2>/dev/null; then
  die "Le script tourne déjà (PID ${_p}, lancé à la main ou par la page Réglages) : attendre qu'il finisse."
fi
echo "$$" > /run/arrmada-deploy.pid
[[ -n "$NODE_NAME" && "$NODE_NAME" != "localhost" ]] || die "Hostname non défini ou générique (localhost) — configure-le avant de lancer le script (ex. hostnamectl set-hostname blackpearl)."
# /etc/hosts suit le hostname (hostnamectl ne le fait pas sous Debian ; sinon « sudo: unable to resolve host » après un
# renommage). Seule la ligne 127.0.1.1 posée par l'installateur Debian est réécrite, en gardant son domaine (.home…).
if ! awk -v n="$NODE_NAME" '$1=="127.0.1.1" {for (i=2; i<=NF; i++) if ($i==n) f=1} END{exit !f}' /etc/hosts; then
  _dom=$(awk '$1=="127.0.1.1" {for (i=2; i<=NF; i++) if ($i ~ /\./) {sub(/^[^.]*\./, "", $i); print $i; exit}}' /etc/hosts)
  if grep -q '^127\.0\.1\.1[[:space:]]' /etc/hosts; then
    sed -i "s/^127\.0\.1\.1[[:space:]].*/127.0.1.1\t${_dom:+${NODE_NAME}.${_dom}\t}${NODE_NAME}/" /etc/hosts
  else
    sed -i "/^127\.0\.0\.1[[:space:]]/a 127.0.1.1\t${NODE_NAME}" /etc/hosts
  fi
fi

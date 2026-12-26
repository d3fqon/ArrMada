#!/usr/bin/env bash
# Généré par __SCRIPT__ : rebranche sur le réseau de Gluetun les services qui le partagent (vpn-voisins.timer, en __USER__).
#   vpn-voisins.sh            contrôle (chaque minute)
#   vpn-voisins.sh recherche  relance seulement les recherches de Radarr/Sonarr (après une longue coupure du VPN)
#   vpn-voisins.sh sans-recherche  rebranche sans relancer les recherches (appelé par vpn-debit.sh)
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=vpn-voisins.service
set -uo pipefail
log() { echo "[vpn-voisins] $*"; }
# Conteneurs (re)lancés dans une « scope » systemd à part : sinon leur relais (conmon) reste dans le groupe de cette
# tâche, que systemd vide à la fin de chaque passage — conteneurs tués avec lui, que podman croit pourtant démarrés.
hors_tache() { systemd-run --user --scope --quiet --collect -- "$@"; }
cle() { awk -F= -v k="$1" '$1==k{print $2}' "__ENV__" 2>/dev/null; }
relancer_recherches() {
  # Pendant la coupure, Prowlarr était injoignable : les recherches des demandes Seerr et des blockbusters ont échoué,
  # et Radarr/Sonarr ne les refont pas seuls (ils ne guettent ensuite que les nouveautés). Sites de recherche retestés
  # (Sonarr/Radarr les mettent sur la touche après des échecs), puis recherche de tout ce qui manque.
  local n port cmd k
  for _ in $(seq 1 40); do curl -sf -m 5 -o /dev/null http://127.0.0.1:9696/ping && break; sleep 3; done
  for n in "Radarr 7878 MissingMoviesSearch" "Sonarr 8989 MissingEpisodeSearch"; do
    read -r n port cmd <<<"$n"
    k=$(cle "${n^^}_API_KEY"); [[ -n "$k" ]] || continue
    curl -sf -m 180 -o /dev/null -X POST -H "X-Api-Key: $k" "http://127.0.0.1:${port}/api/v3/indexer/testall" || true
    if curl -sf -m 15 -o /dev/null -X POST -H "X-Api-Key: $k" -H "Content-Type: application/json" \
        -d "{\"name\":\"${cmd}\"}" "http://127.0.0.1:${port}/api/v3/command"; then
      log "${n} : sites de recherche retestés, recherche de tout ce qui manque relancée."
    else log "${n} injoignable : recherche non relancée."; fi
  done
}
[[ "${1:-}" == recherche ]] && { relancer_recherches; exit 0; }
# Pendant un déploiement, le script recrée lui-même les conteneurs : ne pas s'en mêler. Pendant un changement de
# serveur par vpn-debit.sh non plus (il rebranche lui-même, sans relancer les recherches).
p=$(cat /run/arrmada-deploy.pid 2>/dev/null) && [[ -n "$p" && -d "/proc/$p" ]] && exit 0
# Mise à jour des applis (stack-maj) ou sauvegarde en cours : elles arrêtent, figent et relancent les conteneurs elles-mêmes.
# Verrou tenu par l'autre tâche = verrou partagé refusé ici (simple test, rien n'est bloqué).
tenu() { [[ -r "$1" ]] && ! ( exec 7<"$1" && flock -s -n 7 ); }
tenu "$(dirname "$(readlink -f "$0")")/maj/verrou" && exit 0
tenu /run/arrmada-sauvegarde.lock && exit 0
if [[ "${1:-}" != sans-recherche ]]; then
  p=$(cat "${XDG_RUNTIME_DIR:-/tmp}/vpn-debit.pid" 2>/dev/null) && [[ -n "$p" && -d "/proc/$p" ]] && exit 0
fi
# Conteneur « fantôme » : son relais (conmon) a disparu, le processus avec. Podman le croit encore démarré, ou arrêté
# avec un code de sortie inconnu (-1) ; personne ne le relance (pas un arrêt voulu, pas un plantage vu par podman).
fantome() {   # $1 = état, $2 = PID, $3 = erreur notée par podman
  [[ "$1" == running && ! -d "/proc/${2:-0}" ]] && return 0
  [[ "$1" == exited && "$3" == *conmon* ]]
}
IFS='|' read -r gid gpid getat gerr < <(podman inspect -f '{{.Id}}|{{.State.Pid}}|{{.State.Status}}|{{.State.Error}}' gluetun 2>/dev/null) || exit 0
if fantome "$getat" "$gpid" "$gerr"; then
  log "Gluetun ne tourne plus sans que podman le sache (relais disparu) — relance."
  hors_tache /usr/local/bin/arrmada-appli restart gluetun >/dev/null 2>&1 \
    && log "Gluetun relancé ; ses voisins seront rebranchés au prochain passage." || log "Relance de Gluetun impossible."
  exit 0
fi
(( ${gpid:-0} > 0 )) || exit 0   # Gluetun arrêté : rien à rebrancher
gns=$(readlink "/proc/${gpid}/ns/net" 2>/dev/null) || exit 0
a_relancer=() a_demarrer=()
# Un seul appel à podman pour tous les conteneurs (un par conteneur coûtait ~2 s de processeur chaque minute)
while IFS='|' read -r c mode cpid cetat cerr; do
  [[ "$mode" == "container:${gid}" ]] || continue
  if fantome "$cetat" "$cpid" "$cerr"; then a_demarrer+=("$c"); continue; fi
  [[ "$cetat" == running ]] || continue   # arrêté pour de bon (à la main) : laissé tel quel
  ns=$(readlink "/proc/${cpid}/ns/net" 2>/dev/null) || continue
  [[ "$ns" == "$gns" ]] || a_relancer+=("$c")
done < <(podman ps -aq | xargs -r podman inspect -f '{{.Name}}|{{.HostConfig.NetworkMode}}|{{.State.Pid}}|{{.State.Status}}|{{.State.Error}}' 2>/dev/null)
if (( ${#a_demarrer[@]} )); then
  log "Arrêtés sans raison (relais disparu) : ${a_demarrer[*]} — relance."
  hors_tache /usr/local/bin/arrmada-appli restart "${a_demarrer[@]}" >/dev/null 2>&1
  a_relancer+=("${a_demarrer[@]}")
fi
(( ${#a_relancer[@]} )) || exit 0
(( ${#a_demarrer[@]} )) || log "Gluetun a redémarré sans eux : ${a_relancer[*]} encore sur l'ancien réseau — redémarrage."
if (( ${#a_demarrer[@]} == ${#a_relancer[@]} )) || hors_tache /usr/local/bin/arrmada-appli restart "${a_relancer[@]}" >/dev/null; then log "Rebranchés sur le VPN : ${a_relancer[*]}."
  [[ "${1:-}" == sans-recherche ]] || relancer_recherches
else log "Redémarrage incomplet : nouvel essai dans une minute."; fi

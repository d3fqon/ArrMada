#!/usr/bin/env bash
# Généré par __SCRIPT__ : change de serveur VPN quand le débit est anormalement bas (vpn-debit.timer, en __USER__).
#   vpn-debit.sh           contrôle (toutes les 30 min)
#   vpn-debit.sh mesure    mesure seulement, sans rien changer
#   vpn-debit.sh changer   change de serveur tout de suite (garde-fous ignorés)
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=vpn-debit.service ; mesures : __BASE__/debit/vpn-mesures.txt
set -uo pipefail
export LC_ALL=C   # « 1098756.35 » lu « 1098756 » en locale française : mesures fausses
MINI=__MINI__     # Mb/s ; 0 = contrôle désactivé
DIR="__BASE__/debit" HIST="__BASE__/debit/vpn-mesures.txt" ETAT="__BASE__/debit/vpn-etat.json"
LIGNE="__BASE__/debit/mesures.txt" ALERTE="__BASE__/scripts/alerte.sh"
log() { echo "[vpn-debit] $*"; }
# Conteneurs (re)lancés dans une « scope » systemd à part : sinon leur relais (conmon) reste dans le groupe de cette
# tâche, que systemd vide à la fin de chaque passage — conteneurs tués avec lui, que podman croit pourtant démarrés.
hors_tache() { systemd-run --user --scope --quiet --collect -- "$@"; }
p=$(cat /run/arrmada-deploy.pid 2>/dev/null) && [[ -n "$p" && -d "/proc/$p" ]] && exit 0   # déploiement en cours
VERROU="${XDG_RUNTIME_DIR:-/tmp}/vpn-debit.pid"   # vpn-voisins.sh ne s'en mêle pas pendant un changement
echo $$ > "$VERROU"; trap 'rm -f "$VERROU"' EXIT
mode=${1:-controle}
sain() { [[ "$(podman inspect -f '{{.State.Health.Status}}' gluetun 2>/dev/null)" == healthy ]]; }
ip=$(podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' gluetun 2>/dev/null)
qb_recu() {   # octets/s reçus par qBittorrent en ce moment (0 si injoignable)
  [[ -n "$ip" ]] || { echo 0; return; }
  podman unshare --rootless-netns curl -sf -m 10 "http://${ip}:8080/api/v2/transfer/info" 2>/dev/null \
    | jq -r '.dl_info_speed // 0' 2>/dev/null || echo 0
}
mesure() {   # débit du tunnel en Mb/s (mesure + torrents) ; échec = service de mesure injoignable
  local r q
  # Chronométré DANS le conteneur (/proc/uptime) : le temps de lancement de « podman exec » ne compte pas.
  r=$(podman exec gluetun sh -c 'a=$(cut -d" " -f1 /proc/uptime)
    n=$(timeout 20 wget -q -O - "https://speed.cloudflare.com/__down?bytes=25000000" 2>/dev/null | wc -c || true)
    b=$(cut -d" " -f1 /proc/uptime); echo "$n $a $b"' 2>/dev/null) || return 1
  q=$(qb_recu); [[ "$q" =~ ^[0-9]+$ ]] || q=0
  awk -v r="$r" -v q="$q" 'BEGIN{ split(r, x, " "); d = x[3] - x[2]
    if (x[1] < 100000 || d <= 0) exit 1; printf "%.1f", x[1] * 8 / 1e6 / d + q * 8 / 1e6 }'
}
ip_publique() {   # $1 = depuis (horodatage) : adresse publique annoncée par Gluetun
  podman logs --since "$1" gluetun 2>&1 | grep -o 'Public IP address is [0-9a-f.:]*' | tail -n 1 | cut -d' ' -f5
}
attendre_vpn() {   # VPN de nouveau sain avec une adresse publique (3 min au plus)
  local _; for _ in $(seq 1 36); do sleep 5; sain && [[ -n "$(ip_publique "$1")" ]] && return 0; done; return 1
}
changer() {
  # Redémarrage complet de Gluetun : il retire au sort un serveur des régions choisies. (Le changement « à chaud » par
  # son serveur de contrôle casse la redirection de port de PIA : certificat de l'ancien serveur réclamé au nouveau.)
  # Voisins rebranchés tout de suite, sans relancer les recherches : rien n'a échoué. Coupure d'environ une minute.
  local avant apres t0; avant=$(ip_publique 0); t0=$(date +%s)
  hors_tache /usr/local/bin/arrmada-appli restart gluetun >/dev/null || return 1
  attendre_vpn "$t0" || { log "Le VPN ne revient pas après le redémarrage (Gluetun s'en charge, vpn-voisins rebranchera)."; return 1; }
  __BASE__/scripts/vpn-voisins.sh sans-recherche
  apres=$(ip_publique "$t0")
  [[ -n "$avant" && "$avant" == "$apres" ]] && log "Tiré au sort : le même serveur (${apres})." || log "Nouveau serveur VPN : ${apres:-?} (avant : ${avant:-?})."
  # Changements automatiques comptés (répit de 2 h, 6 par jour) ; « vpn-debit.sh changer » à la main n'y entre pas.
  [[ "$mode" == controle ]] || return 0
  echo "$(date +%s) $(date +%F)" >> "$DIR/vpn-changements.txt"; tail -n 20 "$DIR/vpn-changements.txt" > "$DIR/vpn-changements.tmp" \
    && mv -f "$DIR/vpn-changements.tmp" "$DIR/vpn-changements.txt"
}
noter() {   # historique des 96 dernières mesures (deux jours) et état lisible
  echo "$(date '+%F %H:%M') $1 $2" >> "$HIST"; tail -n 96 "$HIST" > "$HIST.tmp" && mv -f "$HIST.tmp" "$HIST"
  jq -n --argjson v "$1" --argjson s "$2" --arg e "$3" '{debit_mbps:$v, seuil_mbps:$s, etat:$e, maj:now|floor}' \
    > "$ETAT.tmp" && mv -f "$ETAT.tmp" "$ETAT"
}

# Liste des serveurs du fournisseur, lue par Gluetun à son démarrage. PIA renomme et déplace ses serveurs : une liste
# vieille de quelques semaines fait réclamer à un serveur le certificat d'un autre (« certificate is valid for
# Server-10836-10a, not Server-10836-5a ») et la redirection de port échoue en boucle. Mise à jour par le tunnel.
PF=__PF__
FOURN=$(podman inspect -f '{{range .Config.Env}}{{println .}}{{end}}' gluetun 2>/dev/null | sed -n 's/^VPN_SERVICE_PROVIDER=//p' || true)
liste_serveurs() {
  [[ -n "$FOURN" && "$FOURN" != custom ]] || return 1
  # Dans Gluetun lui-même : passe par le tunnel, écrit dans son dossier /gluetun (plus simple qu'un conteneur
  # jetable en « --network container:gluetun », que l'ancien pod de podman-compose refusait).
  timeout 300 podman exec gluetun /gluetun-entrypoint update -providers "$FOURN" >/dev/null 2>&1
}
if [[ "$mode" == controle ]] && sain; then
  liste="__BASE__/gluetun/servers/${FOURN}.json"
  if [[ -n "$FOURN" && "$FOURN" != custom && ( ! -f "$liste" || -n "$(find "$liste" -mmin +10080 2>/dev/null)" ) ]]; then
    liste_serveurs && log "Liste des serveurs VPN mise à jour (chaque semaine ; prise en compte au prochain démarrage du VPN)."
  fi
  # Redirection de port en panne depuis plus de 10 min (sans elle, le partage des torrents est ralenti) : liste des
  # serveurs remise à jour si c'est un certificat, puis redémarrage du VPN. Au plus une réparation toutes les 2 h.
  if [[ "$PF" == on && -z "$(podman exec gluetun cat /tmp/gluetun/forwarded_port 2>/dev/null | tr -cd 0-9)" ]] \
     && (( $(date +%s) - $(podman inspect -f '{{.State.StartedAt.Unix}}' gluetun 2>/dev/null || date +%s) > 600 )); then
    err=$(podman logs --since 35m gluetun 2>&1 | grep 'ERROR \[port forwarding\]' | tail -n 1 | sed 's/.*ERROR \[port forwarding\] //')
    der=$(cat "$DIR/vpn-pf-reparation.txt" 2>/dev/null); der=${der:-0}
    if [[ -n "$err" ]] && (( $(date +%s) - der >= 7200 )); then
      date +%s > "$DIR/vpn-pf-reparation.txt"
      if [[ "$err" == *certificate* || "$err" == *x509* ]]; then
        log "Redirection de port en panne (liste des serveurs périmée : ${err##*: }) : liste mise à jour, puis redémarrage du VPN."
        # (message de Gluetun : « x509: certificate is valid for <nouveau nom>, not <nom de la liste> »)
        liste_serveurs || log "Mise à jour de la liste impossible : redémarrage quand même."
      else
        log "Redirection de port en panne (${err:0:160}) : redémarrage du VPN."
      fi
      changer || exit 0
      sleep 30; port=$(podman exec gluetun cat /tmp/gluetun/forwarded_port 2>/dev/null | tr -cd 0-9)
      log "$( [[ -n "$port" ]] && echo "Redirection de port rétablie : port ${port}." || echo "Toujours pas de port redirigé : nouvel essai dans 2 h." )"
      exit 0
    fi
  fi
fi
(( MINI > 0 )) || [[ "$mode" != controle ]] || exit 0

sain || { log "VPN pas prêt (en cours de connexion ?) : contrôle au prochain passage."; exit 0; }
[[ "$mode" == changer ]] && { changer; v=$(mesure) && log "Débit avec ce serveur : ${v} Mb/s."; exit 0; }
# Seuil : VPN_DEBIT_MINI, mais au plus 30 % de la ligne (debit-auto.sh la mesure chaque semaine) : sur une petite
# connexion, même un excellent VPN ne fera pas 25 Mb/s.
cap=$(awk '{if ($3 > d) d = $3} END{print d + 0}' "$LIGNE" 2>/dev/null); cap=${cap:-0}
seuil=$(awk -v m="$MINI" -v c="$cap" 'BEGIN{ s = (m > 0 ? m : 25); if (c > 0 && c * 0.3 < s) s = c * 0.3; printf "%.1f", s }')
lent() { awk -v v="$1" -v s="$seuil" 'BEGIN{exit !(v < s)}'; }
v=$(mesure) || { log "Mesure impossible (service de mesure injoignable dans le tunnel) : contrôle au prochain passage."; exit 0; }
if [[ "$mode" == mesure ]] || ! lent "$v"; then
  noter "$v" "$seuil" "$( lent "$v" && echo lent || echo normal )"
  log "VPN : ${v} Mb/s (seuil ${seuil} Mb/s)$( lent "$v" && echo " — lent" )."; exit 0
fi
log "VPN lent : ${v} Mb/s (seuil ${seuil} Mb/s) ; nouvelle mesure dans 90 s pour confirmer."
sleep 90
v=$(mesure) || exit 0
lent "$v" || { noter "$v" "$seuil" normal; log "Ralentissement passager : ${v} Mb/s, rien à changer."; exit 0; }
maintenant=$(date +%s)
dernier=$(tail -n 1 "$DIR/vpn-changements.txt" 2>/dev/null | cut -d' ' -f1 || true); dernier=${dernier:-0}
aujourdhui=$(grep -c " $(date +%F)$" "$DIR/vpn-changements.txt" 2>/dev/null); aujourdhui=${aujourdhui:-0}
if (( maintenant - dernier < 7200 )); then
  noter "$v" "$seuil" lent; log "Toujours lent (${v} Mb/s), mais serveur déjà changé il y a moins de 2 h : on patiente."; exit 0
fi
if (( aujourdhui >= 6 )); then
  noter "$v" "$seuil" lent; log "Toujours lent (${v} Mb/s) après ${aujourdhui} changements de serveur aujourd'hui : on arrête jusqu'à demain."
  exit 0
fi
for essai in 1 2; do
  log "Débit confirmé trop bas (${v} Mb/s < ${seuil}) : changement de serveur VPN (essai ${essai}/2)."
  changer || { log "Changement de serveur impossible : nouvel essai au prochain passage."; exit 0; }
  sleep 20   # le temps que les torrents se reconnectent
  v=$(mesure) || v=0
  lent "$v" || { noter "$v" "$seuil" "normal (serveur changé)"; log "Débit retrouvé : ${v} Mb/s."; exit 0; }
done
noter "$v" "$seuil" lent
log "Toujours lent (${v} Mb/s) avec deux nouveaux serveurs : la ligne de la maison ou le fournisseur VPN sont peut-être en cause."
[[ -x "$ALERTE" ]] && ! grep -q "^$(date +%F)$" "$DIR/vpn-alerte.txt" 2>/dev/null && {
  "$ALERTE" "VPN lent" "Débit du VPN : ${v} Mb/s (attendu : au moins ${seuil}), même après deux changements de serveur. Essayer d'autres régions dans les Réglages (VPN_REGIONS / VPN_COUNTRIES)." 3 || true
  date +%F > "$DIR/vpn-alerte.txt"; }
exit 0

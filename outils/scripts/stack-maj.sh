#!/usr/bin/env bash
# stack-maj.sh — généré par __SCRIPT__ : mises à jour surveillées des applis (stack-update.timer, dimanche 4 h).
#   stack-maj.sh                    télécharge les nouvelles versions, les vérifie, installe, contrôle le redémarrage
#   stack-maj.sh verifier           pareil SANS rien installer : dit ce qui serait installé, ou passerait en mode dégradé
#   stack-maj.sh accepter NOM|tout  installe la version qui attend (NOM = conteneur, ex. radarr) : retour en dernière version automatique
#   stack-maj.sh demandes           traite les demandes de la page Réglages (stack-maj-demande.path)
#   stack-maj.sh refiger            remet les applis en mode dégradé sur leur version, après un téléchargement fait ailleurs
# Mode normal : « dernière version automatique ». Une appli passe en MODE DÉGRADÉ (elle garde sa version, une alerte
# part, la nouvelle attend votre accord) si : sa version majeure change, l'image change de ports, de dossiers de données
# ou de compte utilisateur, ou ses notes de version parlent de « breaking change ». Une appli qui ne redémarre pas
# après sa mise à jour est remise à la version d'avant, réglages compris (et passe aussi en mode dégradé).
set -uo pipefail
BASE="__BASE__" SURV="__SURV__"
DIR="$BASE/scripts/maj" ETAT="$BASE/reglages/maj.json" DEM="$BASE/reglages/maj"
FIG="$DIR/figees.json" ACCEPT="$DIR/acceptees.txt" JOURNAL="$DIR/journal.txt" REPRISE="$DIR/reprise.tsv"
mkdir -p "$DIR/sauvegardes" "$DEM"; [[ -s "$FIG" ]] || echo '{}' > "$FIG"
DEBUT=$(date +%s)
note() { printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a "$JOURNAL"; }
alerte() { "$BASE/scripts/alerte.sh" "$@" >/dev/null 2>&1 || true; }
ecrire_etat() {   # $1 = en cours (true/false), $2 = résultat (ok, degrade, retour, echec), $3 = message
  jq -n --slurpfile f "$FIG" --argjson e "$1" --arg r "${2:-}" --arg m "${3:-}" --argjson d "$DEBUT" --arg s "$SURV" \
    '{maj:(now|floor), surveillees:($s == "true"), en_cours:$e, derniere:{debut:$d, resultat:$r, message:$m},
      figees:[$f[0] | to_entries[] | .value + {image:.key}]}' > "$ETAT.tmp" && chmod 644 "$ETAT.tmp" && mv -f "$ETAT.tmp" "$ETAT"
}
fig_set() { jq --arg r "$1" --argjson v "$2" '.[$r] = $v' "$FIG" > "$FIG.tmp" && mv -f "$FIG.tmp" "$FIG"; }
fig_del() { jq --arg r "$1" 'del(.[$r])' "$FIG" > "$FIG.tmp" && mv -f "$FIG.tmp" "$FIG"; }

refiger() {   # le déploiement ou un « podman pull » à la main a pu remettre la nouvelle version derrière le nom
  local ref id
  while IFS=$'\t' read -r ref id; do
    [[ -n "$id" ]] && podman image exists "$id" && podman tag "$id" "$ref" 2>/dev/null
  done < <(jq -r 'to_entries[] | [.key, .value.id_garde] | @tsv' "$FIG")
}

accepter() {   # $1 = nom de conteneur, image, ou « tout »
  local cible=$1 ref
  if [[ "$cible" == tout ]]; then jq -r 'keys[]' "$FIG" >> "$ACCEPT"
  else
    ref=$(jq -r --arg c "$cible" 'to_entries[] | select(.key == $c or (.value.conteneurs | split(" ") | index($c))) | .key' "$FIG" | head -n1)
    [[ -n "$ref" ]] || { echo "« ${cible} » n'est pas en mode dégradé (voir : arrmada-maj etat)."; return 1; }
    echo "$ref" >> "$ACCEPT"
  fi
  note "Acceptée : ${cible}."
}

# Coupure de courant pendant les téléchargements : les nouvelles versions sont derrière les noms sans avoir été vérifiées
# ni mises de côté pour le mode dégradé ; au démarrage suivant, elles tourneraient sans contrôle. Le nom de chaque image
# revient donc à sa version d'avant (notée dans reprise.tsv avant de télécharger) ; la mise à jour se refera dimanche.
# Appelé aussi avant chaque démarrage de la stack (arrmada-reprise.service, ou podman-compose-stack.service sans Quadlet).
reprise() {
  [[ -s "$REPRISE" ]] || return 0
  local ref id
  while IFS=$'\t' read -r ref id; do
    [[ -n "$id" ]] && podman image exists "$id" && podman tag "$id" "$ref" 2>/dev/null
  done < "$REPRISE"
  rm -f "$REPRISE"; note "↩ Mise à jour interrompue (coupure ?) : chaque appli garde sa version d'avant."
}

case "${1:-}" in
  refiger) refiger; exit 0 ;;
  reprise) exec 9>"$DIR/verrou"; flock -n 9 || exit 0; reprise; exit 0 ;;
  accepter) [[ "${2:-}" =~ ^[A-Za-z0-9_.:/@-]{1,120}$ ]] || { echo "Usage : stack-maj.sh accepter NOM|tout"; exit 2; }
            accepter "$2" || exit 1 ;;
  demandes)
    shopt -s nullglob; demande=0
    for f in "$DEM"/*.req; do
      read -r action cible < <(head -c 200 "$f" | tr -cd 'A-Za-z0-9_.:/@ -\n'); rm -f "$f"
      [[ "$action" == accepter && "$cible" =~ ^[A-Za-z0-9_.:/@-]{1,120}$ ]] && accepter "$cible" && demande=1
    done
    (( demande )) || exit 0 ;;
  verifier|"") ;;
  *) echo "Usage : stack-maj.sh [verifier | accepter NOM|tout | demandes | refiger | reprise]"; exit 2 ;;
esac
ESSAI=false; [[ "${1:-}" == verifier ]] && ESSAI=true

exec 9>"$DIR/verrou"; flock -n 9 || { echo "Une mise à jour est déjà en cours."; exit 0; }
# Une sauvegarde encore en cours (copie hors de la maison qui déborde sur 4 h) : attendre sa fin (3 h au plus), sinon
# les bases des applis seraient copiées pendant leur redémarrage. Elle-même ne démarre pas pendant une mise à jour.
if ! $ESSAI && exec 8</run/arrmada-sauvegarde.lock 2>/dev/null; then
  flock -s -n 8 || { note "Sauvegarde en cours : la mise à jour attend sa fin."; flock -s -w 10800 8; }
  exec 8<&-
fi
tail -n 2000 "$JOURNAL" > "$JOURNAL.tmp" 2>/dev/null && mv -f "$JOURNAL.tmp" "$JOURNAL"
reprise
$ESSAI || ecrire_etat true "" "Recherche des nouvelles versions…"
note "=== $($ESSAI && echo "Vérification (rien n'est installé)" || echo "Mise à jour") ==="

# Santé d'un conteneur : ok, demarre (lancé depuis moins de 90 s, ou contrôle de santé en cours), ko
sante() {
  local s h t
  IFS='|' read -r s h t < <(podman container inspect "$1" --format '{{.State.Status}}|{{if .State.Health}}{{.State.Health.Status}}{{end}}|{{.State.StartedAt}}' 2>/dev/null) || { echo ko; return; }
  [[ "$s" == running ]] || { echo ko; return; }
  [[ "$h" == unhealthy ]] && { echo ko; return; }
  [[ "$h" == starting ]] && { echo demarre; return; }
  t=$(date -d "${t% *}" +%s 2>/dev/null || echo 0)
  (( $(date +%s) - t < 90 )) && echo demarre || echo ok
}

# Version d'une image : son étiquette, sinon la variable NOM_VERSION de l'appli (METUBE_VERSION…), sinon sa date
version() {
  podman image inspect "$1" 2>/dev/null | jq -r '.[0] as $i | (($i.RepoTags // $i.NamesHistory // [""])[0] | split("/") | last | split(":")[0]
      | ascii_upcase | gsub("[^A-Z0-9]"; "_")) as $n
    | ($i.Config.Labels // {})["org.opencontainers.image.version"] as $l
    | if ($l // "") != "" and $l != "latest" then $l
      else ([$i.Config.Env[]? | select($n != "" and startswith($n + "_VERSION=")) | split("=")[1]][0] // "") as $v
      | if $v != "" then $v else "du " + ($i.Created[0:10] | split("-") | reverse | join("/")) end end' 2>/dev/null
}
# Commande de démarrage, sans le lanceur (tini, dumb-init) ni ses options : lui seul qui change ne change rien pour l'appli
demarrage() {
  podman image inspect "$1" 2>/dev/null | jq -c '(.[0].Config.Entrypoint // []) | if (.[0] // "" | test("(^|/)(tini|dumb-init|catatonit)$"))
    then .[1:] | until(length == 0 or (.[0] | startswith("-") | not); .[1:]) else . end' 2>/dev/null
}
# Version « majeure » : premier nombre de l'étiquette (v7.0.3 -> 7). Les versions datées (2026.11.0) n'en ont pas.
majeure() { local v=${1#v}; v=${v%%[!0-9]*}; [[ -n "$v" ]] && (( ${#v} < 4 )) && echo "$((10#$v))"; }
# Dépôt où lire les notes de version : celui de l'appli (les images linuxserver pointent vers leur emballage)
depot() {
  local src; src=$(podman image inspect "$1" --format '{{index .Config.Labels "org.opencontainers.image.source"}}' 2>/dev/null)
  src=${src%.git}; src=${src#https://github.com/}
  case "$src" in
    linuxserver/docker-radarr) echo Radarr/Radarr ;;     linuxserver/docker-sonarr) echo Sonarr/Sonarr ;;
    linuxserver/docker-lidarr) echo Lidarr/Lidarr ;;     linuxserver/docker-prowlarr) echo Prowlarr/Prowlarr ;;
    linuxserver/docker-bazarr) echo morpheus65535/bazarr ;;
    linuxserver/*|"") ;;
    */*) [[ "$src" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] && echo "$src" ;;
  esac
}
# Raisons de retenir une nouvelle version (une par ligne ; rien = feu vert). $1 = ancienne image, $2 = nouvelle
verifier() {
  local a=$1 n=$2 va vn ma mn champ x y repo cree notes
  va=$(version "$a")
  vn=$(version "$n")
  ma=$(majeure "$va"); mn=$(majeure "$vn")
  [[ -n "$ma" && -n "$mn" ]] && (( mn > ma )) && echo "nouvelle version majeure (${va} → ${vn}) : souvent des réglages qui changent"
  for champ in "ExposedPorts:ports réseau" "Volumes:dossiers de données" "User:compte utilisateur"; do
    x=$(podman image inspect "$a" --format "{{json .Config.${champ%%:*}}}" 2>/dev/null)
    y=$(podman image inspect "$n" --format "{{json .Config.${champ%%:*}}}" 2>/dev/null)
    [[ "$x" != "$y" ]] && echo "l'image change de ${champ#*:} (${x:-rien} → ${y:-rien})" | cut -c1-200
  done
  x=$(demarrage "$a"); y=$(demarrage "$n")
  [[ "$x" != "$y" ]] && echo "l'appli ne se lance plus de la même façon (${x:-rien} → ${y:-rien})" | cut -c1-200
  repo=$(depot "$n")
  if [[ -n "$repo" ]]; then
    cree=$(podman image inspect "$a" --format '{{.Created.UTC.Format "2006-01-02T15:04:05Z"}}' 2>/dev/null)
    notes=$(curl -sf -m 15 -H "Accept: application/vnd.github+json" "https://api.github.com/repos/${repo}/releases?per_page=20" 2>/dev/null \
      | jq -r --arg c "${cree:-9999}" '.[] | select(.draft | not) | select(.prerelease | not) | select(.published_at > $c) | "\(.tag_name): \(.body // "")"' 2>/dev/null \
      | grep -iE 'breaking[ -]?change|BREAKING|action required|manual (intervention|migration)|intervention manuelle' \
      | grep -viE "\bno(n|t)?[ -]+(any )?breaking|without breaking|aucun.{0,20}breaking" | head -n1 | tr -s '[:space:]' ' ' | cut -c1-160)
    [[ -n "$notes" ]] && echo "ses notes de version annoncent un changement à surveiller (${repo} « ${notes} »)"
  fi
}

# 1. Inventaire : conteneurs du compose, leur image et sa version actuelle
declare -A REF_CTS=() REF_ANCIEN=() AVANT=() VERS=() NOUV=()
while read -r c; do
  [[ -n "$c" ]] || continue
  IFS='|' read -r ref id < <(podman container inspect "$c" --format '{{.ImageName}}|{{.Image}}' 2>/dev/null) || continue
  [[ -n "$ref" && -n "$id" ]] || continue
  REF_CTS[$ref]+="${REF_CTS[$ref]:+ }$c"; REF_ANCIEN[$ref]=$id; AVANT[$c]=$(sante "$c")
done < <(awk '$1=="container_name:"{print $2}' "$BASE/docker-compose.yml")
for ref in "${!REF_ANCIEN[@]}"; do printf '%s\t%s\n' "$ref" "${REF_ANCIEN[$ref]}"; done > "$REPRISE"

# 2. Téléchargement et vérification, image par image
A_INSTALLER=() DEGRADES=() ERREURS=() NOUVELLES=()
for ref in "${!REF_CTS[@]}"; do
  ancien=${REF_ANCIEN[$ref]}
  if ! err=$(podman pull -q "$ref" 2>&1 >/dev/null); then
    ERREURS+=("$ref"); note "⚠ ${ref} : téléchargement impossible ($(tail -n1 <<<"$err" | cut -c1-120))"; continue
  fi
  nouveau=$(podman image inspect "$ref" --format '{{.Id}}' 2>/dev/null)
  if [[ -z "$nouveau" || "$nouveau" == "$ancien" ]]; then
    $ESSAI || { [[ "$(jq -r --arg r "$ref" '.[$r] // empty' "$FIG")" ]] && fig_del "$ref"; }
    continue
  fi
  vn=$(version "$nouveau")
  va=$(version "$ancien")
  raisons=""
  if grep -qxF -e "$ref" -e tout "$ACCEPT" 2>/dev/null; then note "${ref} : acceptée à la main, installée sans vérification."
  elif [[ "$(jq -r --arg r "$ref" '.[$r] | select(.echec) | .id_nouveau // empty' "$FIG")" == "$nouveau" ]]; then
    raisons=$(jq -r --arg r "$ref" '.[$r].raisons[]' "$FIG")   # version qui a déjà planté : pas retentée toute seule
  elif [[ "$SURV" == true ]]; then raisons=$(verifier "$ancien" "$nouveau")
  fi
  if [[ -n "$raisons" ]]; then
    DEGRADES+=("${REF_CTS[$ref]}")
    note "⏸ ${ref} (${REF_CTS[$ref]}) en mode dégradé, reste en ${va:-?} (la ${vn:-?} attend) : $(paste -sd';' <<<"$raisons")"
    podman tag "$ancien" "$ref"   # le nom reste sur la version actuelle : rien ne change au prochain démarrage
    if ! $ESSAI; then
      deja=$(jq -r --arg r "$ref" '.[$r].id_nouveau // empty' "$FIG")
      fig_set "$ref" "$(jq -n --arg c "${REF_CTS[$ref]}" --arg a "${va:-?}" --arg n "${vn:-?}" --arg g "$ancien" --arg i "$nouveau" \
        --arg rs "$raisons" --argjson d "$(jq --arg r "$ref" '.[$r].depuis // (now|floor)' "$FIG")" \
        --argjson e "$(jq --arg r "$ref" --arg i "$nouveau" '(.[$r].echec // false) and (.[$r].id_nouveau == $i)' "$FIG")" \
        '{conteneurs:$c, de:$a, vers:$n, id_garde:$g, id_nouveau:$i, raisons:($rs | split("\n") | map(select(length > 0))), depuis:$d, echec:$e}')"
      [[ "$deja" != "$nouveau" ]] && alerte "${REF_CTS[$ref]%% *} en mode dégradé" \
        "${REF_CTS[$ref]} reste en version ${va:-?} : la ${vn:-?} attend votre accord ($(paste -sd';' <<<"$raisons")). Lire ses notes de version, puis repasser en dernière version automatique : page Réglages (Santé du navire) > Installer, ou, dans un terminal du serveur : arrmada-maj accepter ${REF_CTS[$ref]%% *}" 3
    fi
  else
    A_INSTALLER+=("$ref"); VERS[$ref]=${vn:-?}; NOUV[$ref]=$nouveau; NOUVELLES+=("${REF_CTS[$ref]} ${va:-?} → ${vn:-?}")
    $ESSAI && podman tag "$ancien" "$ref"   # vérification seule : la nouvelle version n'est pas mise en place
  fi
done
rm -f "$REPRISE"   # chaque nom est sur la bonne version : ancienne (mode dégradé, vérification) ou nouvelle (à installer)

if $ESSAI; then
  echo; echo "Seraient installées        : $( ((${#NOUVELLES[@]})) && printf '%s ; ' "${NOUVELLES[@]}" || echo "aucune")"
  echo "Passeraient en mode dégradé : $( ((${#DEGRADES[@]})) && printf '%s ; ' "${DEGRADES[@]}" || echo "aucune")"
  ((${#ERREURS[@]})) && echo "Téléchargement impossible : ${ERREURS[*]}"
  exit 0
fi
: > "$ACCEPT"

if (( ${#A_INSTALLER[@]} == 0 )); then
  podman image prune -f >/dev/null 2>&1
  r=ok; m="Rien de nouveau."; ((${#DEGRADES[@]})) && { r=degrade; m="Rien d'installé. En mode dégradé (nouvelle version en attente de votre accord) : ${DEGRADES[*]}."; }
  note "$m"; ecrire_etat false "$r" "$m"; exit 0
fi

# 3. Sauvegarde des réglages des applis concernées (stack arrêtée : bases cohérentes), puis redémarrage
SAUV="$DIR/sauvegardes/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$SAUV"
ecrire_etat true "" "Installation : ${NOUVELLES[*]}"
note "Installation : $(printf '%s ; ' "${NOUVELLES[@]}")"
/usr/local/bin/arrmada-appli stop tout
i=0; SAUV_KO=()
for ref in "${A_INSTALLER[@]}"; do
  for c in ${REF_CTS[$ref]}; do
    while read -r src; do
      [[ -d "$src" && "$src" == "$BASE"/* ]] || continue
      case "${src##*/}" in cache|Cache|transcodes|logs) continue ;; esac   # se reconstruit tout seul
      i=$((i+1))
      # Images, caches et journaux exclus (ils se refont) : quelques dizaines de Mo par appli
      podman unshare tar --exclude=MediaCover --exclude=metadata --exclude=cache --exclude=Cache --exclude=transcodes \
        --exclude=logs --exclude='*.log' --exclude=Backups --exclude=backups -C "$src" -czf "$SAUV/$i.tgz" . 2>/dev/null \
        && printf '%s|%s|%s\n' "$c" "$src" "$i.tgz" >> "$SAUV/liste" || SAUV_KO+=("$ref")
    done < <(podman container inspect "$c" --format '{{range .Mounts}}{{.Source}}{{"\n"}}{{end}}' 2>/dev/null)
  done
done
# Réglages impossibles à mettre de côté (disque plein…) : sans eux, pas de retour en arrière possible si la nouvelle
# version migre sa base puis ne repart pas. Ces applis restent à leur version d'avant ; les autres sont installées.
if (( ${#SAUV_KO[@]} )); then
  _garde=()
  for ref in "${A_INSTALLER[@]}"; do
    if [[ " ${SAUV_KO[*]} " == *" $ref "* ]]; then podman tag "${REF_ANCIEN[$ref]}" "$ref"; else _garde+=("$ref"); fi
  done
  note "⚠ Réglages impossibles à mettre de côté (disque plein ?) : $(printf '%s\n' "${SAUV_KO[@]}" | sort -u | tr '\n' ' ')— gardées à leur version d'avant."
  A_INSTALLER=("${_garde[@]}")
fi
ls -1dt "${DIR:?}"/sauvegardes/*/ 2>/dev/null | tail -n +4 | xargs -r rm -rf   # on garde les 3 dernières
/usr/local/bin/arrmada-appli start tout

# 4. Contrôle : chaque appli mise à jour doit tourner (et être « en bonne santé » si elle sait le dire) après 90 s
attendre() {   # $@ = conteneurs ; jusqu'à 7 min
  local fin=$((SECONDS + 420)) c attente
  while (( SECONDS < fin )); do
    attente=0; for c in "$@"; do [[ "$(sante "$c")" == demarre ]] && attente=1; done
    (( attente )) || break; sleep 15
  done
  sleep 30   # un plantage en boucle se voit après quelques secondes de marche
}
cts=(); for ref in "${A_INSTALLER[@]}"; do read -ra _l <<<"${REF_CTS[$ref]}"; cts+=("${_l[@]}"); done
attendre "${cts[@]}"
KO=()
for ref in "${A_INSTALLER[@]}"; do
  for c in ${REF_CTS[$ref]}; do
    [[ "${AVANT[$c]}" == ko ]] && continue   # déjà en panne avant : la mise à jour n'y est pour rien
    [[ "$(sante "$c")" == ok ]] || { KO+=("$ref"); break; }
  done
done

for ref in "${A_INSTALLER[@]}"; do [[ " ${KO[*]} " == *" $ref "* ]] || fig_del "$ref"; done   # installée : plus en attente

# 5. Retour en arrière des applis qui ne repartent pas : ancienne version ET réglages d'avant (bases migrées)
if (( ${#KO[@]} )); then
  note "✗ Ne redémarrent pas : ${KO[*]} — retour à la version d'avant."
  /usr/local/bin/arrmada-appli stop tout
  for ref in "${KO[@]}"; do
    podman tag "${REF_ANCIEN[$ref]}" "$ref"
    for c in ${REF_CTS[$ref]}; do
      while IFS='|' read -r cc src f; do
        [[ "$cc" == "$c" ]] || continue
        podman unshare find "$src" \( -name '*-wal' -o -name '*-shm' -o -name '*-journal' \) -delete 2>/dev/null
        podman unshare tar -xzf "$SAUV/$f" -C "$src" 2>/dev/null || note "⚠ ${c} : réglages non restaurés depuis ${SAUV}/${f}"
      done < "$SAUV/liste"
    done
    va=$(version "${REF_ANCIEN[$ref]}")
    fig_set "$ref" "$(jq -n --arg c "${REF_CTS[$ref]}" --arg a "${va:-?}" --arg n "${VERS[$ref]:-?}" \
      --arg g "${REF_ANCIEN[$ref]}" --arg i "${NOUV[$ref]}" \
      '{conteneurs:$c, de:$a, vers:$n, id_garde:$g, id_nouveau:$i, raisons:["la nouvelle version ne redémarrait pas : revenue à la version d'"'"'avant, avec ses réglages d'"'"'avant"], depuis:(now|floor), echec:true}')"
  done
  /usr/local/bin/arrmada-appli start tout
  cts=(); for ref in "${KO[@]}"; do read -ra _l <<<"${REF_CTS[$ref]}"; cts+=("${_l[@]}"); done
  attendre "${cts[@]}"
  encore=(); for c in "${cts[@]}"; do [[ "$(sante "$c")" == ok ]] || encore+=("$c"); done
  if (( ${#encore[@]} )); then
    m="Mise à jour ratée et retour en arrière insuffisant : ${encore[*]} ne redémarre(nt) pas. Sauvegarde des réglages : ${SAUV}. Lancer arrmada-doctor-doctor (root)."
    note "✗ $m"; alerte "mise à jour ratée" "$m" 5; ecrire_etat false echec "$m"
  else
    m="Revenu(s) à la version d'avant, en mode dégradé (ne redémarraient pas avec la nouvelle) : ${KO[*]}. Le reste est à jour."
    note "↩ $m"; alerte "mise à jour annulée" "$m Rien n'est perdu ; la version suivante sera essayée toute seule." 4; ecrire_etat false retour "$m"
  fi
else
  m="Installées : $(printf '%s ; ' "${NOUVELLES[@]}")"; m=${m%' ; '}
  ((${#DEGRADES[@]})) && m+=". En mode dégradé (nouvelle version en attente de votre accord) : ${DEGRADES[*]}."
  note "✓ $m"; ecrire_etat false "$( ((${#DEGRADES[@]})) && echo degrade || echo ok )" "$m"
fi
# Anciennes versions effacées (celles des applis en mode dégradé restent : elles sont en service). Sous Quadlet, une
# appli arrêtée à ce moment (plantée, coupée par la protection du VPN) n'a plus de conteneur : « prune -a » effacerait
# son image, version gardée en mode dégradé comprise, et Quadlet téléchargerait au démarrage suivant la dernière, sans
# vérification. On n'efface donc que les images qu'aucune appli ne nomme.
if compgen -G "${HOME}/.config/containers/systemd/arrmada/*.container" >/dev/null; then
  declare -A GARDER=()
  while read -r ref; do
    id=$(podman image inspect --format '{{.Id}}' "$ref" 2>/dev/null) && GARDER[$id]=1
  done < <(sed -n 's/^Image=//p' "${HOME}"/.config/containers/systemd/arrmada/*.container | sort -u)
  podman image prune -f >/dev/null 2>&1
  while read -r id; do
    [[ -n "$id" && -z "${GARDER[$id]:-}" ]] && podman rmi "$id" >/dev/null 2>&1   # en service : refusé, gardé
  done < <(podman images -q --no-trunc | sed 's/^sha256://' | sort -u)
else
  podman image prune -a -f >/dev/null 2>&1
fi
# Volumes anonymes laissés par chaque conteneur recréé (images qui déclarent un VOLUME) : jamais un volume nommé
podman volume ls -q --filter dangling=true 2>/dev/null | grep -E '^[0-9a-f]{64}$' | xargs -r podman volume rm >/dev/null 2>&1
exit 0

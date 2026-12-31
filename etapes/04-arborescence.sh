# shellcheck shell=bash
# ArrMada — 3. Arborescence et secrets.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 3. ARBORESCENCE & SECRETS
###############################################################################
step "Création de l'arborescence ${BASE_DIR}..."
mkdir -p "$BASE_DIR"/{pont/app,pont/data,pont/envois,plex,airsonic,whisper,bazarr,portainer,pihole/etc-pihole,pihole/etc-dnsmasq,homer,jellyfin/config,jellyfin/cache,navidrome,cwa,gluetun,qbittorrent/qBittorrent,sonarr,radarr,bindery/config,bindery/books,crossseed,autobrr,lidarr,prowlarr,uptimekuma,seerr,scripts,authentik/postgresql,authentik/redis,authentik/media,authentik/certs,invidious/db,audiomuse/db,appareils/app,appareils/demandes,reglages/demandes}
# Le Pont (service pont-web) : interface unifiée par-dessus les applis. Ses fichiers (pont/app.py et pont/web/) sont posés
# à côté du script, comme les manuels : copiés ici, montés en lecture seule dans un conteneur Python sans rien d'autre.
if [[ "$PONT_ACTIF" == true ]]; then
  # On vide le dossier sans le supprimer : pont-web le monte tel quel (bind mount). Un dossier supprimé puis recréé
  # laisserait au conteneur, s'il n'est pas redémarré (rien de changé), l'ancien dossier vide -> Le Pont en 404.
  mkdir -p "${BASE_DIR}/pont/app" "${BASE_DIR}/pont/data"; find "${BASE_DIR}/pont/app" -mindepth 1 -delete
  cp -R "${SCRIPT_DIR}/pont/app.py" "${SCRIPT_DIR}/pont/web" "${BASE_DIR}/pont/app/"
  [[ -d "${SCRIPT_DIR}/avatars" ]] && cp -R "${SCRIPT_DIR}/avatars" "${BASE_DIR}/pont/app/web/"   # galerie des avatars (Mes préférences)
  # Nom de l'appli installée (écran d'accueil) dans la langue de l'équipage : le « pont » d'un navire (deck)
  case "$LANGUE" in
    fr) _pn="Le Pont" _pd="L'interface unifiée d'ArrMada" ;; de) _pn="Das Deck" _pd="Die vereinte Oberfläche von ArrMada" ;;
    es) _pn="La Cubierta" _pd="La interfaz unificada de ArrMada" ;; it) _pn="Il Ponte" _pd="L'interfaccia unificata di ArrMada" ;;
    pt-BR) _pn="O Convés" _pd="A interface unificada do ArrMada" ;; *) _pn="The Deck" _pd="ArrMada's unified interface" ;;
  esac
  jq -c --arg n "$_pn" --arg d "$_pd" '.name = $n | .short_name = $n | .description = $d' "${BASE_DIR}/pont/app/web/manifest.webmanifest" \
    | ecrire_fichier "${BASE_DIR}/pont/app/web/manifest.webmanifest"
  chmod -R u=rwX,go=rX "${BASE_DIR}/pont/app"
  chown -R "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/pont"
fi
# Interface web du pare-feu des appareils (service appareils-web, voir la commande « appareils » en section 1).
cat "${SCRIPT_DIR}/outils/appareils/app.py" > "${BASE_DIR}/appareils/app/app.py"
cat "${SCRIPT_DIR}/outils/appareils/index.html" > "${BASE_DIR}/appareils/app/index.html"
sed -i -e '/^\/\*@PAGES_TR@\*\/$/{r '"${SCRIPT_DIR}/outils/appareils/traductions-appareils.js" -e 'd}' "${BASE_DIR}/appareils/app/index.html"   # textes de, es, it, pt-BR
sed -i "s|http://__NODE__.local/|http://${NODE_NAME}.local/|" "${BASE_DIR}/appareils/app/index.html"

# Page « Réglages » (http://reglages.${SSO_DOMAIN}) : servie par le même conteneur, sans plus de droits. Elle lit
# reglages/reglages.json (schéma + valeurs en vigueur, écrit ci-dessous) et etat.json (dernier passage), et dépose ses
# demandes dans reglages/demandes/ ; arrmada-reglages (root) les revérifie contre sa propre copie du schéma
# (/etc/arrmada, hors de portée du conteneur), écrit /etc/arrmada/reglages.conf puis relance ce script.
cat "${SCRIPT_DIR}/outils/appareils/reglages.html" > "${BASE_DIR}/appareils/app/reglages.html"
sed -i -e '/^\/\*@PAGES_TR@\*\/$/{r '"${SCRIPT_DIR}/outils/appareils/traductions-reglages.js" -e 'd}' "${BASE_DIR}/appareils/app/reglages.html"   # textes de, es, it, pt-BR
inserer_qr_js "${BASE_DIR}/appareils/app/reglages.html"
inserer_icones_js "${BASE_DIR}/appareils/app/reglages.html"
# Noms de la flotte (réglage « Nom du navire ») et nom actuel de la machine
jq -n --argjson fr "$(printf '%s\n' "${NAVIRES_FR[@]}" | jq -R 'split("|")' | jq -s .)" \
      --argjson autres "$(printf '%s\n' "${NAVIRES_EN[@]}" | jq -R 'split("|")' | jq -s .)" --arg m "$NODE_NAME" \
      '"const FLOTTE = " + ({fr: $fr, autres: $autres, machine: $m} | tojson) + ";"' -r \
  | sed -i -e '/^\/\*@FLOTTE_JS@\*\/$/{r /dev/stdin' -e 'd}' "${BASE_DIR}/appareils/app/reglages.html"
sed -i "s|http://__NODE__.local/|http://${NODE_NAME}.local/|" "${BASE_DIR}/appareils/app/reglages.html"
# Vignettes des thèmes de connexion (dossier du dépôt à côté du script ; absent : la page s'en passe)
install -d -m 755 "${BASE_DIR}/appareils/app/themes"
if compgen -G "${SCRIPT_DIR}/ArrMada_Documentation_images/themes/*.webp" >/dev/null; then
  cp -f "${SCRIPT_DIR}/ArrMada_Documentation_images/themes/"*.webp "${BASE_DIR}/appareils/app/themes/" && chmod 644 "${BASE_DIR}/appareils/app/themes/"*.webp
fi
# Galerie des avatars (assistant Équipage ; arrmada-equipage y tire aussi l'avatar d'un nouveau membre)
if [[ -f "${SCRIPT_DIR}/avatars/catalogue.json" ]]; then
  install -d -m 755 "${BASE_DIR}/appareils/app/avatars"
  find "${BASE_DIR}/appareils/app/avatars" -mindepth 1 -maxdepth 1 -type f -delete
  cp -f "${SCRIPT_DIR}/avatars/"*.svg "${SCRIPT_DIR}/avatars/catalogue.json" "${SCRIPT_DIR}/avatars/galerie.js" "${BASE_DIR}/appareils/app/avatars/" \
    && chmod 644 "${BASE_DIR}/appareils/app/avatars/"*
fi
install -d -m 755 /etc/arrmada
printf '%s\n' "$REGLAGES_SCHEMA" > /etc/arrmada/reglages-schema.json; chmod 644 /etc/arrmada/reglages-schema.json
[[ -f "$REGLAGES_CONF" ]] && chmod 600 "$REGLAGES_CONF"
_secrets=" $(jq -r '[.. | objects | select(.type? == "secret") | .cle] | join(" ")' <<<"$REGLAGES_SCHEMA") "   # « lie » ou « si » avant « type » : comptés aussi
{ for _k in $REGLAGES_CLES; do
    _v=${REGLAGES_VALEUR[$_k]-}; _d=false
    if [[ "$_secrets" == *" ${_k} "* ]]; then [[ -n "$_v" ]] && _d=true; _v=""; fi   # jamais réaffiché
    printf '%s\t%s\t%s\t%s\n' "$_k" "$_v" "${REGLAGES_SOURCE[$_k]:-script}" "$_d"
  done; } | jq -R -s --argjson s "$REGLAGES_SCHEMA" --argjson en "$REGLAGES_EN" --arg tz "${HOTE_TZ:-}" '{maj: (now | floor), fuseau: $tz, schema: $s, en: $en, valeurs: (split("\n") | map(select(length > 0)
      | split("\t") | {key: .[0], value: {v: .[1], source: .[2], defini: (.[3] == "true")}}) | from_entries)}' \
  | ecrire_fichier "${BASE_DIR}/reglages/reglages.json" || warn "Page Réglages : valeurs non exportées."
# Règles des trackers renseignés (tableau de la rubrique Partage et ratio)
_trackers_json=$(while IFS='|' read -r _n _ _j _r _c _b; do
    [[ -n "$_n" ]] && tracker_renseigne "$_n" || continue
    _perm=false; [[ ( "$_b" == zen && "$C411_ZEN_ACTIF" == true ) || ( "$_b" == oui && "$PARTAGE_BONUS_ACTIF" == true ) ]] && _perm=true   # sans réglage à la main
    jq -nc --arg n "${_n% (API)}" --argjson s "${_j:-0}" --argjson a "$(tracker_jours "$_n")" --arg r "$_r" --arg c "$_c" --arg b "$_b" --argjson p "$_perm" \
      '{nom:$n, jours_site:$s, jours:$a, ratio_min:$r, cross_seed:($c != "non"), bonus:$b, permanent:$p}'
  done <<<"$TRACKERS_REGLES" | jq -s -c '.') || _trackers_json='[]'
# Rubrique Partage et ratio : taille des disques, palier conseillé, valeurs en vigueur et de chaque palier
_grat=$(for _pal in mini econome normal genereux archive intensif maximum turbo; do printf '%s ' "$_pal"; echo "$(freeleech_palier "$_pal") $(qbit_palier "$_pal")"; done \
  | jq -R -s -c --arg c "$FREELEECH_CONSEILLE" --arg p "$FREELEECH_PALIER" '{conseille:$c, choisi:$p, paliers:(split("\n") | map(select(length > 0) | split(" ")
      | {key:.[0], value:{fl_go:(.[1]|tonumber), fl_jour:(.[2]|tonumber), fl_taille:(.[3]|tonumber), dl:(.[4]|tonumber), envois:(.[5]|tonumber), servis:(.[9]|tonumber)}}) | from_entries)}') || _grat='{}'
{ for _pal in mini econome normal genereux archive; do printf '%s ' "$_pal"; partage_palier "$_pal"; done; } \
  | jq -R -s --argjson tf "${TURBO_FIN:-0}" --argjson gratuits "$_grat" --argjson go "$PARTAGE_DISQUES_GO" --arg c "$PARTAGE_PALIER_CONSEILLE" --arg pr "$PARTAGE_PROFIL" --arg pal "$PARTAGE_PALIER" \
      --arg prio "$PARTAGE_PRIORITAIRES" --arg zen "$C411_ZEN_ACTIF" --argjson trackers "${_trackers_json:-[]}" \
      --argjson v "$(jq -nc --argjson j "$PARTAGE_PRIVE_JOURS" --arg r "$PARTAGE_PRIVE_RATIO" --argjson x "$PARTAGE_PRIVE_JOURS_MAX" --argjson a "$PARTAGE_ARCHIVE_GO" \
        --argjson f "$FREELEECH_GO" --argjson n "$FREELEECH_PAR_JOUR" --argjson t "$FREELEECH_TAILLE_MAX" '{jours:$j, ratio:$r, jours_max:$x, archive_go:$a, fl_go:$f, fl_jour:$n, fl_taille:$t}')" \
      '{disques_go:$go, conseille:$c, profil:$pr, palier:$pal, prioritaires:$prio, zen:($zen == "true"), trackers:$trackers, valeurs:$v, gratuits:$gratuits, turbo_fin:$tf, maj:(now|floor),
        paliers:(split("\n") | map(select(length > 0) | split(" ") | {key:.[0], value:{jours:(.[1]|tonumber), ratio:.[2], jours_max:(.[3]|tonumber),
          archive_go:(.[4]|tonumber)}}) | from_entries)}' \
  | ecrire_fichier "${BASE_DIR}/reglages/partage.json" || warn "Page Réglages : politique de partage non exportée."
# Rubrique Quotas : politique de stockage (taille des disques, palier conseillé, valeurs de chaque palier, intensités du ménage)
{ for _pal in mini econome normal genereux archive; do
    read -r _a _b _c _d _e _f _g <<<"$(stockage_palier "$_pal")"
    printf 'p %s %s %s %s %s %s %s %s %s\n' "$_pal" "$_a" "$_b" "$_c" "$_d" "$_e" "$_f" "$_g" "$(quotas_conseilles "$_a")"
  done
  for _i in doux normal ferme; do printf 'i %s %s\n' "$_i" "$(menage_intensite "$_i")"; done; } \
  | jq -R -s --argjson go "$DISQUES_GO" --arg c "$STOCKAGE_PALIER_CONSEILLE" --arg pr "$STOCKAGE_PROFIL" --arg pal "$STOCKAGE_PALIER" \
      --arg q "$STOCKAGE_QUALITE" --arg ci "$CLEANUP_INTENSITE" --arg mi "$MENAGE_INTENSITE" \
      '(split("\n") | map(select(length > 0) | split(" "))) as $l
       | {disques_go:$go, conseille:$c, profil:$pr, palier:$pal, qualite:$q, intensite_reglee:$ci, intensite:$mi, maj:(now|floor),
          paliers:($l | map(select(.[0] == "p") | {key:.[1], value:{seuil:(.[2]|tonumber), cible:(.[3]|tonumber), qualite:.[4], bb_votes:(.[5]|tonumber),
            bb_note:.[6], bb_imdb:(.[7] == "true"), intensite:.[8], quotas:{films:(.[9]|tonumber), series:(.[10]|tonumber), musique:(.[11]|tonumber), livres:(.[12]|tonumber)}}}) | from_entries),
          intensites:($l | map(select(.[0] == "i") | {key:.[1], value:{jamais_vu:(.[2]|tonumber), note:.[3], age_nanar:(.[4]|tonumber), max:(.[5]|tonumber), age_min:(.[6]|tonumber)}}) | from_entries)}' \
  | ecrire_fichier "${BASE_DIR}/reglages/politique.json" || warn "Page Réglages : politique de stockage non exportée."
# Rubrique Réseau : adresse actuelle, adresse fixe conseillée (lue par la page, rafraîchie à chaque passage)
etat_adresse_json | ecrire_fichier "${BASE_DIR}/reglages/reseau.json"
# Réglages en vigueur, secrets compris (root seul) : ceux de la page ET ceux écrits dans le script. Servent à l'export
# (« Exporter les réglages ») et à la reprise depuis une sauvegarde : un nouveau navire repart des mêmes valeurs.
( umask 077; { echo "# Réglages en vigueur au dernier passage du script ($(date '+%F %H:%M')), secrets compris. Root seul."
  for _k in $REGLAGES_CLES; do printf '%s=%s\n' "$_k" "${REGLAGES_VALEUR[$_k]-}"; done; } > /etc/arrmada/reglages-en-vigueur.conf )
_sans_en=$(jq -rn --argjson s "$REGLAGES_SCHEMA" --argjson en "$REGLAGES_EN" \
  '[$s[].options[] | select(($en.options[.cle] // {}).label == null) | .cle] | join(" ")' 2>/dev/null) || _sans_en=""
[[ -z "$_sans_en" ]] || warn "Page Réglages : réglages sans traduction anglaise (affichés en français) : ${_sans_en}."
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/reglages" "${BASE_DIR}/reglages/demandes"
cat "${SCRIPT_DIR}/outils/sbin/arrmada-reglages" > /usr/local/sbin/arrmada-reglages
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@BASE_DIR@|${BASE_DIR}|; s|@CONF@|${REGLAGES_CONF}|g; s|@SCHEMA@|/etc/arrmada/reglages-schema.json|g;
  s|@SCRIPT@|${SCRIPT_DIR}/${SCRIPT_NAME}|" /usr/local/sbin/arrmada-reglages
chmod 755 /usr/local/sbin/arrmada-reglages
cat > /etc/systemd/system/arrmada-reglages.path <<EOF
[Unit]
Description=Demandes de la page web « Réglages »
[Path]
PathExistsGlob=${BASE_DIR}/reglages/demandes/*.json
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/arrmada-reglages.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : applique les réglages de la page web (relance du script)
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-reglages
TimeoutStartSec=3h
EOF
systemctl daemon-reload; systemctl enable --now arrmada-reglages.path >/dev/null 2>&1 || warn "Page Réglages : surveillance des demandes non activée."
# Gestes à la demande de la carte « Santé du navire » : sauvegarder, changer de serveur VPN, ménage (aperçu ou pour de
# vrai). La page dépose une demande dans reglages/entretien/ ; arrmada-entretien (root) l'exécute et note où il en est
# dans reglages/entretien.json. (Les tests complets passent par arrmada-reglages : c'est une relance du script.)
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/reglages/entretien"
cat "${SCRIPT_DIR}/outils/sbin/arrmada-entretien" > /usr/local/sbin/arrmada-entretien
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@BASE_DIR@|${BASE_DIR}|g; s|@USER@|${TARGET_USER}|; s|@CONF@|${REGLAGES_CONF}|" /usr/local/sbin/arrmada-entretien
chmod 755 /usr/local/sbin/arrmada-entretien
cat > /etc/systemd/system/arrmada-entretien.path <<EOF
[Unit]
Description=Gestes à la demande de la page Réglages (carte Santé du navire)
[Path]
PathExistsGlob=${BASE_DIR}/reglages/entretien/*.req
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/arrmada-entretien.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : gestes à la demande (sauvegarde, VPN, ménage)
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-entretien
TimeoutStartSec=3h
EOF
systemctl daemon-reload; systemctl enable --now arrmada-entretien.path >/dev/null 2>&1 || warn "Page Réglages : gestes à la demande inactifs."
# Boutons « Éteindre » et « Redémarrer » de la page Réglages (serveur sans écran : le bouton marche du PC le rallume).
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${BASE_DIR}/reglages/alimentation"
cat > /usr/local/sbin/arrmada-alimentation <<'ALIM_EOF'
#!/usr/bin/env bash
# arrmada-alimentation — boutons « Éteindre » / « Redémarrer » de la page Réglages (généré par @SCRIPT_NAME@, lancé en
# root par arrmada-alimentation.path). La page dépose une demande, revérifiée ici ; refusée pendant une installation.
# Extinction propre : systemd arrête les conteneurs, démonte les disques d'appoint et le NAS, puis coupe le courant.
{
set -uo pipefail
DIR="@BASE_DIR@/reglages" VERROU=/run/arrmada-deploy.pid
etat() { local t; t=$(mktemp "$DIR/.alimentation.XXXXXX") || return 1; jq -n --arg m "$1" '{message:$m, maj:(now|floor)}' > "$t" && chmod 644 "$t" && mv -f "$t" "$DIR/alimentation.json" || rm -f "$t"; }
shopt -s nullglob
action=""
for f in "$DIR"/alimentation/*.req; do a=$(head -c 20 "$f" | tr -cd 'a-z'); rm -f "$f"; [[ "$a" == eteindre || "$a" == redemarrer ]] && action=$a; done
[[ -n "$action" ]] || exit 0
p=$(cat "$VERROU" 2>/dev/null)
if { [[ -n "$p" ]] && grep -qaF "@SCRIPT_NAME@" "/proc/${p}/cmdline" 2>/dev/null; } || [[ "$(systemctl is-active arrmada-reglages.service)" == activating ]]; then
  etat "⚠️ Refusé : une installation est en cours (relance du script). Réessayer une fois qu'elle sera finie."; exit 0
fi
if [[ "$action" == eteindre ]]; then
  etat "🔌 Extinction en cours… Pour rallumer le serveur : un appui sur le bouton marche du PC (tout redémarre seul en 3 min environ)."
  logger -t arrmada-alimentation "extinction demandée depuis la page Réglages"; sleep 3; systemctl poweroff --no-block
else
  etat "🔄 Redémarrage en cours… Le serveur revient seul dans 3 minutes environ (recharger la page ensuite)."
  logger -t arrmada-alimentation "redémarrage demandé depuis la page Réglages"; sleep 3; systemctl reboot --no-block
fi
exit 0
}
ALIM_EOF
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|g; s|@BASE_DIR@|${BASE_DIR}|" /usr/local/sbin/arrmada-alimentation
chmod 755 /usr/local/sbin/arrmada-alimentation
cat > /etc/systemd/system/arrmada-alimentation.path <<EOF
[Unit]
Description=Demandes « Éteindre » / « Redémarrer » de la page Réglages
[Path]
PathExistsGlob=${BASE_DIR}/reglages/alimentation/*.req
[Install]
WantedBy=paths.target
EOF
cat > /etc/systemd/system/arrmada-alimentation.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : extinction ou redémarrage demandé par la page Réglages
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-alimentation
EOF
# Bouton marche du PC : appui bref = extinction propre (comme « Éteindre »), quel que soit le réglage d'origine de logind
mkdir -p /etc/systemd/logind.conf.d
printf '# Généré par %s : serveur sans écran, le bouton marche éteint proprement\n[Login]\nHandlePowerKey=poweroff\nHandlePowerKeyLongPress=ignore\n' \
  "$SCRIPT_NAME" > /etc/systemd/logind.conf.d/arrmada.conf
systemctl daemon-reload; systemctl enable --now arrmada-alimentation.path >/dev/null 2>&1 || warn "Page Réglages : boutons Éteindre / Redémarrer inactifs."

# VPN Unlimited : OpenVPN exige un certificat + une clé client, à poser UNE fois dans $BASE_DIR/gluetun/
# (Gluetun les lit tout seul sous /gluetun/client.crt et /gluetun/client.key).
VPN_CUSTOM_OVPN=""
[[ "$VPN_PROVIDER" == "vpn unlimited" || "$VPN_PROVIDER" == "custom" ]] && [[ -s "$BASE_DIR/gluetun/custom.ovpn" ]] && VPN_CUSTOM_OVPN="yes"
if [[ "$DL" == true && "$VPN_PROVIDER" == "vpn unlimited" && -z "$VPN_CUSTOM_OVPN" ]]; then
  if [[ ! -s "$BASE_DIR/gluetun/client.crt" || ! -s "$BASE_DIR/gluetun/client.key" ]]; then
    die "VPN Unlimited : il manque $BASE_DIR/gluetun/client.crt et/ou client.key. Dans votre espace KeepSolid (User Office > Manual configuration > OpenVPN), générez une config pour un appareil et téléchargez le .ovpn : copiez le bloc <cert>...</cert> dans client.crt et le bloc <key>...</key> dans client.key (lignes BEGIN/END incluses, sans les balises <cert>/<key>), puis relancez le script."
  fi
  chmod 600 "$BASE_DIR/gluetun/client.crt" "$BASE_DIR/gluetun/client.key"
fi
if [[ -n "$VPN_CUSTOM_OVPN" ]]; then
  # Fichier .ovpn complet fourni (ex. serveur dédié P2P choisi dans KeepSolid) : Gluetun s'y connecte tel quel,
  # sans passer par sa liste de serveurs. Certificat/clé sont déjà DANS le .ovpn.
  chmod 600 "$BASE_DIR/gluetun/custom.ovpn"
  # KeepSolid écrit "remote hôte" + "port N" + "proto udp" sur des lignes séparées : on complète la ligne remote
  # (hôte port proto) dans une copie, pour que Gluetun la lise sans ambiguïté. L'original n'est pas modifié.
  _ov_port=$(awk '$1=="port"{print $2; exit}' "$BASE_DIR/gluetun/custom.ovpn")
  _ov_proto=$(awk '$1=="proto"{print $2; exit}' "$BASE_DIR/gluetun/custom.ovpn")
  _ov_port=${_ov_port//[^0-9]/}; _ov_proto=${_ov_proto//[^a-z0-9-]/}   # repris tels quels dans sed : chiffres / lettres seulement
  ( umask 077; sed -E "s/^remote[[:space:]]+([^[:space:]]+)[[:space:]]*\r?$/remote \1 ${_ov_port:-1194} ${_ov_proto:-udp}/" \
    "$BASE_DIR/gluetun/custom.ovpn" > "$BASE_DIR/gluetun/active.ovpn" )   # clés en clair : jamais lisible par tous, même un instant
  chmod 600 "$BASE_DIR/gluetun/active.ovpn"
  VPN_PROVIDER="custom"
  [[ "$_vpn_needs_login" == 0 ]] && { VPN_USER=""; VPN_PASSWORD=""; }
  log "VPN : fichier ${BASE_DIR}/gluetun/custom.ovpn détecté — utilisé tel quel (VPN_COUNTRIES ignoré)."
fi
mkdir -p "$MEDIA_ROOT"/{films,series,musique,livres,import-livres,downloads,youtube} "$MEDIA_ROOT/musique/YouTube"
own_root_items "$BASE_DIR" "$MEDIA_ROOT"
chmod 750 "$BASE_DIR"
# Médias : propriété de l'UID interne 1000 (= "abc" des images linuxserver, Bindery : Sonarr/Radarr/Lidarr/Bindery/qBittorrent/CWA
# écrivent dedans) et lisibles par tous (Jellyfin, Navidrome).
# Disques réunis (mergerfs) : un chmod sur la racine s'appliquerait à celle de CHAQUE disque, dont le dossier prêté par le
# NAS (il pourrait s'y refermer aux applis). La racine du pool suit celle du disque du serveur, réglée par arrmada-stockage.
[[ "$(findmnt -n -o FSTYPE --mountpoint "$MEDIA_ROOT" 2>/dev/null | tail -n1)" == fuse.mergerfs ]] || chmod 775 "$MEDIA_ROOT"
chmod 775 "$MEDIA_ROOT"/{films,series,musique,livres,import-livres,downloads,youtube} "$MEDIA_ROOT/musique/YouTube"
user_unshare_chown 1000:1000 "$MEDIA_ROOT"/{films,series,musique,livres,import-livres,downloads,youtube} "$MEDIA_ROOT/musique/YouTube"
# « Arrivages » (dossier réseau) : une collection de films et de séries à faire entrer dans la soute, depuis la page Réglages
# (rubrique Films et séries, arrmada-arrivages). Même disque que films/ et series/ : Radarr et Sonarr y déplacent d'un bloc.
if [[ "$DL" == true ]]; then
  mkdir -p "$MEDIA_ROOT/arrivages"/{Films,Series}; chmod 775 "$MEDIA_ROOT/arrivages" "$MEDIA_ROOT/arrivages"/{Films,Series}
  user_unshare_chown 1000:1000 "$MEDIA_ROOT/arrivages" "$MEDIA_ROOT/arrivages"/{Films,Series}
fi

step "Génération des clés API (32 caractères hex) pour la suite Arr..."
ENV_FILE="${BASE_DIR}/.env.generated"
gen_key() { openssl rand -hex 16; }

# Réutilise les valeurs d'un .env.generated existant : relancer le script ne doit JAMAIS
# régénérer les clés API / mots de passe (sinon les configs déjà écrites par les apps
# ne correspondent plus, et la base Postgres d'Authentik refuse le nouveau mot de passe).
load_or_gen() {
  local name="$1" gen="$2" cur=""
  if [[ -f "$ENV_FILE" ]]; then
    cur=$(awk -F= -v n="$name" '$1==n{sub(/^[^=]*=/,""); print; exit}' "$ENV_FILE") || cur=""
  fi
  if [[ -n "$cur" ]]; then printf '%s' "$cur"; else eval "$gen"; fi
}
SONARR_API_KEY=$(load_or_gen SONARR_API_KEY gen_key)
RADARR_API_KEY=$(load_or_gen RADARR_API_KEY gen_key)
BINDERY_API_KEY=$(load_or_gen BINDERY_API_KEY gen_key)
LIDARR_API_KEY=$(load_or_gen LIDARR_API_KEY gen_key)
PROWLARR_API_KEY=$(load_or_gen PROWLARR_API_KEY gen_key)

# SSO
AUTHENTIK_SECRET_KEY=$(load_or_gen AUTHENTIK_SECRET_KEY 'openssl rand -hex 32')
# Mot de passe d'administration « jeu de mots » : Mot + chiffre + Mot + spécial + Mot + spécial + Mot, avec deux
# lettres en leetspeak (a -> @, s -> $), ex. Zebre2B@nane!Ca$que#Cerf (« zèbre de banane ! casque # cerf »).
# Mots français courants, sans accents ni lettres ambiguës (o O i I l L), chiffres 2 à 9 (pas de 0 ni de 1) : rien
# à confondre en le recopiant. ~270 mots x 4, chiffre, 2 spéciaux et 2 lettres leet : ~44 bits d'entropie, solide pour
# un serveur joignable seulement du LAN et de Tailscale, derrière Authentik (qui ralentit les essais répétés).
# PW_GEN_VERSION : format courant ; un mot de passe généré par un format plus ancien est remplacé à la relance.
PW_GEN_VERSION=4
PW_WORDS="zebre cerf chat chameau renard puma panda vache canard cygne crabe guepe zebu fennec hamster jaguar carpe
  perche autruche guepard hyene panthere jument taureau veau agneau chevre renne phasme scarabee baudet banane
  peche prune ananas mangue datte mure amande muscade safran menthe sucre beurre creme crepe gaufre tarte gateau
  baguette pasteque papaye navet herbe cacahuete tapas vague tempete nuage dune steppe cascade desert savane
  brume averse etang arbre hetre chene cypres rameau cactus mauve aube cratere pente terre vent grenade marecage
  zephyr tasse sabre casque cape hache harpe maracas trappe nappe carte bague cadenas ancre barque kayak radeau
  navette fusee tracteur vespa tramway tandem pneu chapeau bateau rame caravane tente hamac dague armure chateau
  rempart arcade terrasse veranda cabane grange ferme hangar garage verger patate trapeze cascadeur danseur
  chanteur acteur facteur berger chasseur pecheur trappeur marchand geant mage centaure pegase fanfare fresque
  gravure caresse samba rumba menuet java mystere chance tresse rythme ambre magenta azur ebene emeraude grenat
  jade nacre argent mars venus saturne neptune uranus mercure astre quasar sphere vapeur jeep kermesse parade
  manege fete crevette truffe champagne cafe muscat cadre marteau hachette sauce ruban cuve carafe theatre scene
  masque barbe perruque casquette basket veste jupe echarpe gant manteau bermuda pyjama paquet sachet panache
  empereur sergent escabeau sextant tuba rugby karate sauna kebab burger nectar sureau yuzu agrume zeste curry
  ramen tempura frene charme genet bruyere pervenche pensee sauge muguet kraken sphynx macaque gerbe murene
  hareng serpent perruche chapka parka beret tutu cravate gamme taverne auberge cabaret bunker hammam rampe
  canape bahut trebuchet katana massue gemme quartz agate marbre radar camera barnum parapente tapenade bagage
  chaussure ketchup turban casbah bazar"
gen_admin_pw() {
  local -a w r idx=()
  read -ra w <<<"$PW_WORDS"
  read -ra r <<<"$(od -An -tu2 -N24 /dev/urandom | tr '\n' ' ')"
  local n=${#w[@]} sp='!#%?$+' out i k pos ch
  out="${w[r[0]%n]^}$(( r[4]%8 + 2 ))${w[r[1]%n]^}${sp:r[5]%6:1}${w[r[2]%n]^}${sp:r[6]%6:1}${w[r[3]%n]^}"
  # leetspeak : 2 lettres a/s (minuscules) tirées au hasard dans tout le mot de passe, sauf le 1er mot (reste lisible)
  for (( k=0; k<2; k++ )); do
    idx=()
    for (( i=${#w[r[0]%n]}+1; i<${#out}; i++ )); do [[ "${out:i:1}" == [as] ]] && idx+=("$i"); done
    (( ${#idx[@]} )) || break
    pos=${idx[r[7+k]%${#idx[@]}]}; ch=${out:pos:1}; [[ $ch == a ]] && ch=@ || ch=\$
    out="${out:0:pos}${ch}${out:pos+1}"
  done
  printf '%s' "$out"
}
# Changement de mot de passe : l'ancien (et celui d'une rotation précédente inachevée) sert à se connecter une dernière
# fois à chaque appli pour y poser le nouveau. Anciens formats générés (24 caractères hexadécimaux, ou syllabes
# Kabume-Tasevu-Ranyke-472, ou jeu de mots en 3 mots) = remplacés d'office par le format courant.
_pw_stored=$(load_or_gen AUTHENTIK_BOOTSTRAP_PASSWORD 'true')
_pw_prev=$(load_or_gen ADMIN_PASSWORD_PREVIOUS 'true')
# ADMIN_PASSWORD_AUTO = version du format qui a généré le mot de passe (vide = choisi par l'utilisateur)
_pw_auto=$(load_or_gen ADMIN_PASSWORD_AUTO 'true')
_pw_auto_known=0; [[ -f "$ENV_FILE" ]] && grep -q '^ADMIN_PASSWORD_AUTO=' "$ENV_FILE" && _pw_auto_known=1
if [[ -n "$ADMIN_PASSWORD" ]]; then
  _pw_bad='[[:space:]'\''"`\\&<>{}]'   # espaces, guillemets, ` \ & < > { } : cassent le HTML de l'accueil ou la config
  [[ ${#ADMIN_PASSWORD} -ge 12 && ! "$ADMIN_PASSWORD" =~ $_pw_bad ]] \
    || die "Mot de passe d'administration refusé (ADMIN_PASSWORD) : 12 caractères minimum, sans espace ni ' \" \` \\ & < > { }"
  AUTHENTIK_BOOTSTRAP_PASSWORD="$ADMIN_PASSWORD"
  ADMIN_PASSWORD_AUTO=""   # choisi par l'utilisateur : jamais remplacé automatiquement
elif [[ -z "$_pw_stored" || "$_pw_stored" =~ ^[0-9a-f]{24}$ || "$_pw_stored" =~ ^([A-Z][a-z]{5}-){3}[2-9]{3}$ \
        || ( -n "$_pw_auto" && "$_pw_auto" != "$PW_GEN_VERSION" ) \
        || ( "$_pw_auto_known" == 0 && "$_pw_stored" =~ ^[A-Z][a-z@$]+[2-9][A-Z][a-z@$]+[!#%?$+][A-Z][a-z@$]+$ ) ]]; then
  AUTHENTIK_BOOTSTRAP_PASSWORD=$(gen_admin_pw)   # 1re installation, ou mot de passe généré par un format plus ancien
  ADMIN_PASSWORD_AUTO="$PW_GEN_VERSION"
else
  AUTHENTIK_BOOTSTRAP_PASSWORD="$_pw_stored"
  ADMIN_PASSWORD_AUTO="$_pw_auto"
fi
ADMIN_PW_OLDS=()
[[ -n "$_pw_stored" && "$_pw_stored" != "$AUTHENTIK_BOOTSTRAP_PASSWORD" ]] && ADMIN_PW_OLDS+=("$_pw_stored")
[[ -n "$_pw_prev" && "$_pw_prev" != "$AUTHENTIK_BOOTSTRAP_PASSWORD" && "$_pw_prev" != "$_pw_stored" ]] && ADMIN_PW_OLDS+=("$_pw_prev")
ADMIN_PASSWORD_PREVIOUS="${ADMIN_PW_OLDS[0]:-}"
PW_ROTATE_FAIL=0   # passe à 1 si une appli n'a pas pu recevoir le nouveau mot de passe (l'ancien est alors gardé pour la relance)
pw_rotate_fail() { PW_ROTATE_FAIL=1; warn "$1 : nouveau mot de passe non appliqué (ancien toujours valable) — relancer le script."; }
(( ${#ADMIN_PW_OLDS[@]} )) && log "Mot de passe d'administration : changement en cours (nouveau mot de passe posé dans chaque appli)."
# Plage de maintenance « déploiement en cours » d'Uptime Kuma : ouverte au début du script, refermée à sa sortie
# (trap EXIT), pour que les redémarrages du déploiement n'envoient pas d'alertes « Down/Up » sur les téléphones.
# Elle expire seule au bout d'une heure si le script est tué. Un service encore en panne à la fermeture alerte
# normalement. La plage elle-même (et celle du dimanche) est créée par kuma_provision.
kuma_fenetre() {   # $1 = on | off
  [[ "$(user_podman container inspect -f '{{.State.Running}}' uptimekuma 2>/dev/null)" == true ]] || return 0
  local out essai
  for essai in 1 2; do   # second essai si Kuma, occupé, n'a pas répondu à temps
  # mot de passe transmis par l'environnement : jamais sur la ligne de commande (visible dans la liste des processus)
  out=$(KUMA_PW="$AUTHENTIK_BOOTSTRAP_PASSWORD" KUMA_OLDS="$(printf '%s\n' "${ADMIN_PW_OLDS[@]}" | jq -Rnc '[inputs | select(length > 0)]')" user_podman exec -i -e KUMA_PW -e KUMA_ACTION="$1" \
      -e KUMA_OLDS uptimekuma node - <<'JS' 2>&1
const { io } = require("/app/node_modules/socket.io-client");
const s = io("http://localhost:3001", { transports: ["websocket"], reconnection: false });
const emit = (ev, ...a) => new Promise(r => s.emit(ev, ...a, r));
const done = (m, c = 0) => { console.log(m); s.close(); process.exit(c); };
setTimeout(() => done("TIMEOUT", 1), 60000);   // à la connexion, Kuma envoie d'abord tout son historique : parfois lent
let maints = null;
s.on("maintenanceList", l => { maints = l; });
s.on("connect", async () => {
  let l = { ok: false };
  for (const pw of [process.env.KUMA_PW, ...JSON.parse(process.env.KUMA_OLDS || "[]")]) {
    l = await emit("login", { username: "admin", password: pw, token: "" }); if (l.ok) break;
  }
  if (!l.ok) return done("LOGIN", 2);
  for (let i = 0; i < 25 && maints === null; i++) await new Promise(r => setTimeout(r, 200));
  const m = Object.values(maints || {}).find(x => x.title === "ArrMada : déploiement en cours");
  if (!m) return done("ABSENTE");
  const r = process.env.KUMA_ACTION === "on"
    ? await emit("editMaintenance", { ...m, active: true, timezoneOption: "UTC",
        dateRange: [new Date(Date.now() - 60e3), new Date(Date.now() + 3600e3)].map(d => d.toISOString().slice(0, 19).replace("T", " ")) })
    : await emit("pauseMaintenance", m.id);
  done(r.ok ? "OK" : "KO " + r.msg, r.ok ? 0 : 3);
});
s.on("connect_error", e => done("CONNECT " + e.message, 1));
JS
) || true
  [[ "$out" == *TIMEOUT* || "$out" == *CONNECT* ]] || break
  (( essai == 1 )) && sleep 10
  done
  case "$out" in
    OK*) [[ "$1" == on ]] && log "Uptime Kuma : alertes suspendues pendant le déploiement (1 h maximum)." \
                          || log "Uptime Kuma : alertes rétablies (fin du déploiement)." ;;
    ABSENTE*) ;;
    *) warn "Uptime Kuma : plage « déploiement en cours » non $( [[ "$1" == on ]] && echo ouverte || echo refermée ) ($(tail -n1 <<<"$out" | cut -c1-120)) — non bloquant." ;;
  esac
  return 0
}
kuma_fenetre on
trap 'kuma_fenetre off' EXIT
AUTHENTIK_BOOTSTRAP_TOKEN=$(load_or_gen AUTHENTIK_BOOTSTRAP_TOKEN 'openssl rand -hex 32')
AUTHENTIK_PG_PASSWORD=$(load_or_gen AUTHENTIK_PG_PASSWORD 'openssl rand -hex 16')
INVIDIOUS_PG_PASSWORD=$(load_or_gen INVIDIOUS_PG_PASSWORD 'openssl rand -hex 16')
INVIDIOUS_HMAC_KEY=$(load_or_gen INVIDIOUS_HMAC_KEY 'openssl rand -hex 16')
APPAREILS_TOKEN=$(load_or_gen APPAREILS_TOKEN 'openssl rand -hex 24')   # jeton Traefik -> appareils-web
AUDIOMUSE_PG_PASSWORD=$(load_or_gen AUDIOMUSE_PG_PASSWORD 'openssl rand -hex 16')
AUDIOMUSE_API_TOKEN=$(load_or_gen AUDIOMUSE_API_TOKEN 'openssl rand -hex 24')   # plugin Navidrome et script -> AudioMuse-AI
# Comptes personnels de la famille (FAMILLE_MEMBRES) : liste des prénoms et de leur type (adulte, grand_ado, ado, enfant, petit).
declare -A MEMBRE_TYPE=() MEMBRE_AVATAR=() _vus_m=(); MEMBRES=()
for _m in $FAMILLE_MEMBRES; do
  # « Nom:type:dessin » : le dessin (avatar de la galerie) est facultatif, comme le type
  _n=${_m%%:*}; _t=adulte _a=""
  if [[ "$_m" == *:* ]]; then _t=${_m#*:}; [[ "$_t" == *:* ]] && { _a=${_t#*:}; _t=${_t%%:*}; }; fi
  [[ -z "$_a" || "$_a" =~ ^[a-z0-9-]{1,40}$ ]] || { warn "FAMILLE_MEMBRES : avatar « ${_a} » invalide pour ${_n} — un dessin sera tiré au sort."; _a=""; }
  [[ "$_n" =~ ^[[:alnum:]_.-]+$ ]] || { warn "FAMILLE_MEMBRES : « ${_n} » ignoré (lettres, chiffres, - _ . seulement)."; continue; }
  case "$_t" in adulte|grand_ado|ado|enfant|petit) ;; *) warn "FAMILLE_MEMBRES : type « ${_t} » inconnu pour ${_n} (adulte, grand_ado, ado, enfant ou petit) — traité en enfant, le plus prudent."; _t=enfant ;; esac
  # Doublon, majuscules comprises (Jellyfin et Authentik ne distinguent pas « Léa » de « léa ») : le premier compte
  if [[ -n "${_vus_m[${_n,,}]:-}" ]]; then warn "FAMILLE_MEMBRES : « ${_n} » en double (déjà « ${_vus_m[${_n,,}]} ») — un seul compte, de type ${MEMBRE_TYPE[${_vus_m[${_n,,}]}]}."; continue; fi
  _vus_m[${_n,,}]=$_n
  MEMBRES+=("$_n"); MEMBRE_TYPE[$_n]=$_t; [[ -n "$_a" ]] && MEMBRE_AVATAR[${_n,,}]=$_a
done
INVIDIOUS_COMPANION_KEY=$(load_or_gen INVIDIOUS_COMPANION_KEY 'openssl rand -hex 8')   # exactement 16 caractères, différente de la clé HMAC
# Valeurs éditables à la main par l'utilisateur : conservées si déjà renseignées
JELLYFIN_API_KEY=$(load_or_gen JELLYFIN_API_KEY 'true')   # créée automatiquement au provisioning Jellyfin
# CLEANUP_DRY_RUN n'est plus relu dans .env.generated : la CONFIG et la page Réglages (Ménage, « mode essai ») décident,
# comme pour les autres options (avant, la valeur de la 1re installation l'emportait et l'interrupteur restait sans effet).

# IP LAN de la machine, pour le DNS wildcard Pi-hole (*.${SSO_DOMAIN} -> cette IP)
NODE_IP=$(ip route get 1.1.1.1 2>/dev/null | awk '/src/{for(i=1;i<=NF;i++) if ($i=="src") print $(i+1)}' || true)
[[ -z "$NODE_IP" ]] && die "Adresse du serveur dans la maison introuvable : vérifier que le câble réseau (ou le Wi-Fi) est branché, puis relancer le script."
# Adresse fixe posée par ArrMada : c'est elle qui compte, même si l'ancienne (prêtée par la box) sert encore de source
# jusqu'au prochain redémarrage
[[ -n "${ADRESSE_FIXE:-}" ]] && NODE_IP=$ADRESSE_FIXE

# Tailscale : installé tôt (avant la stack) pour que l'accès de secours marche même si la suite échoue.
# --advertise-routes=${NODE_IP}/32 : seule l'IP du serveur est joignable à distance (pas le reste du LAN), donc les
# adresses *.${SSO_DOMAIN} (Pi-hole -> ${NODE_IP}) marchent telles quelles, derrière Authentik comme à la maison.
# --accept-dns=false : le serveur garde son propre DNS. Ces réglages sont réappliqués à chaque relance (tailscale set).
TS_STATE=""; TS_TAG="tag:arrmada"
if [[ "$TAILSCALE_ENABLED" == "true" ]]; then
  step "Tailscale : accès distant de secours (SSH + pages web)..."
  if ! command -v tailscale >/dev/null; then
    # Dépôt propre à la distribution : pkgs.tailscale.com/stable/debian/… ou …/ubuntu/… (le nom de version
    # d'Ubuntu, « noble », n'existe pas dans le dépôt Debian : l'installation échouait sous Ubuntu).
    _codename=$(. /etc/os-release && echo "${VERSION_CODENAME:-}")
    _distrib=$(. /etc/os-release && echo "$ID"); [[ "$_distrib" == ubuntu ]] || _distrib=debian
    if [[ "$OS_FAMILLE" == rhel ]]; then   # dépôt .repo de Tailscale : fedora, ou rhel/<version majeure>
      _ts_repo=fedora; [[ "$(. /etc/os-release && echo "$ID")" == fedora ]] || _ts_repo="rhel/$(. /etc/os-release && echo "${VERSION_ID%%.*}")"
      curl -fsSL -m 30 "https://pkgs.tailscale.com/stable/${_ts_repo}/tailscale.repo" -o /etc/yum.repos.d/tailscale.repo \
        && dnf install -y -q tailscale >/dev/null \
        || warn "Tailscale : installation impossible (dépôt pkgs.tailscale.com injoignable ?) — accès distant non configuré."
    else
    curl -fsSL "https://pkgs.tailscale.com/stable/${_distrib}/${_codename}.noarmor.gpg" -o /usr/share/keyrings/tailscale-archive-keyring.gpg \
      && curl -fsSL "https://pkgs.tailscale.com/stable/${_distrib}/${_codename}.tailscale-keyring.list" -o /etc/apt/sources.list.d/tailscale.list \
      && apt-get update -qq && apt-get install -y -qq tailscale >/dev/null \
      || warn "Tailscale : installation impossible (dépôt pkgs.tailscale.com injoignable ?) — accès distant non configuré."
    fi
  fi
  if command -v tailscale >/dev/null; then
    systemctl enable --now tailscaled >/dev/null 2>&1 || true
    # --netfilter-mode=off : Tailscale ne pose pas ses propres règles iptables (le pare-feu nftables du script, qui les
    # effacerait, accepte déjà tailscale0) ; sinon « add addr failures » dans tailscale status.
    # Routes annoncées : ce serveur, et les NAS prêtés (TAILSCALE_PASSERELLE_NAS). Routes acceptées seulement si un
    # dossier du NAS est à une adresse privée hors du réseau local (NAS d'une autre maison, vu d'un serveur loué) :
    # jamais sinon, pour qu'une adresse d'une autre maison ne masque pas un appareil d'ici.
    _ts_routes="${NODE_IP}/32"; for _a in "${PASSERELLE_NAS[@]}"; do _ts_routes+=",${_a}/32"; done
    _ts_accepte=false
    for _v in "$NAS_FILMS" "$NAS_SERIES" "$NAS_MUSIQUE" "$NAS_LIVRES" "$STOCKAGE_NAS"; do
      _h=${_v#sftp://}; _h=${_h#//}; _h=${_h%%[:/]*}
      if [[ "$_h" =~ ^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)[0-9.]+$ ]] && ! ip_dans_reseau "$_h" "$LAN_SUBNET"; then _ts_accepte=true; fi
    done
    _ts_opts=(--ssh --hostname="$NODE_NAME" --advertise-routes="$_ts_routes" --accept-routes="$_ts_accepte" --accept-dns=false --netfilter-mode=off)
    [[ "$_ts_accepte" == true ]] && log "Tailscale : NAS d'une autre maison (adresse hors du réseau local) : routes acceptées."
    # Clé permanente (tskey-client-…, client OAuth) : le serveur est enregistré sous l'étiquette tag:arrmada, ce qui
    # supprime l'expiration ; une clé d'enrôlement simple (tskey-auth-…) le rattache au compte (expire, 180 jours).
    _ts_cle=$TAILSCALE_AUTHKEY; _ts_tags=()
    if [[ "$TAILSCALE_AUTHKEY" == tskey-client-* ]]; then
      _ts_cle="${TAILSCALE_AUTHKEY%%\?*}?ephemeral=false&preauthorized=true"; _ts_tags=(--advertise-tags="$TS_TAG")
    fi
    # La clé passe par un fichier 600 (file:), pas par la ligne de commande, lisible de tous (ps) le temps de l'enrôlement
    _ts_f=$(mktemp); printf '%s' "$_ts_cle" > "$_ts_f"
    if [[ "$(tailscale status --json 2>/dev/null | jq -r '.BackendState // empty')" == "Running" ]]; then
      if (( ${#_ts_tags[@]} )) && ! tailscale status --json 2>/dev/null | jq -e --arg t "$TS_TAG" '(.Self.Tags // []) | index($t)' >/dev/null; then
        # Clé permanente fournie, serveur encore rattaché au compte (expire au bout de 180 jours) : on le passe sous
        # l'étiquette tag:arrmada (n'expire plus). Pas depuis une session SSH passant par Tailscale : elle serait coupée.
        _ts_ssh=${SSH_CONNECTION:-}
        if [[ "${_ts_ssh%% *}" =~ ^100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\. || "${_ts_ssh%% *}" == fd7a:115c:a1e0:* ]]; then
          warn "Tailscale : passage sur la clé permanente remis à plus tard (script lancé via Tailscale, la connexion serait coupée) — relancer depuis la maison ou la page Réglages."
          tailscale set "${_ts_opts[@]}" || warn "Tailscale : options (passerelle, routes) non appliquées — voir tailscale status, puis relancer."
        elif tailscale up --force-reauth --auth-key="file:${_ts_f}" "${_ts_tags[@]}" "${_ts_opts[@]}" --timeout=60s; then
          log "Tailscale : serveur passé sur la clé permanente (${TS_TAG}) : plus d'expiration à surveiller."
        else
          warn "Tailscale : clé permanente refusée (étiquette ${TS_TAG} absente de la clé, ou clé révoquée ?) — voir doc 3.7, puis relancer."
        fi
      else
        tailscale set "${_ts_opts[@]}" || warn "Tailscale : réglages non réappliqués."
      fi
    elif [[ -n "$TAILSCALE_AUTHKEY" ]]; then
      tailscale up --auth-key="file:${_ts_f}" "${_ts_tags[@]}" "${_ts_opts[@]}" --timeout=60s \
        || warn "Tailscale : clé refusée (expirée, déjà utilisée, ou étiquette ${TS_TAG} manquante ?) — voir doc 3.7, corriger la clé (page Réglages) et relancer."
    elif [[ -t 1 ]]; then
      log "Tailscale : ouvrir le lien ci-dessous et se connecter à son compte (5 min max, sinon relancer le script) :"
      tailscale up "${_ts_opts[@]}" --timeout=300s || warn "Tailscale : connexion non faite — relancer le script pour réessayer."
    else
      # Sans terminal (page Réglages, installation sans surveillance) : personne pour ouvrir le lien, on n'attend pas 5 min.
      log "Tailscale : pas encore relié à un compte — clé dans Réglages (rubrique « Accès à distance »), ou en SSH : sudo tailscale up --ssh"
    fi
    rm -f "$_ts_f"
    tailscale set --auto-update >/dev/null 2>&1 || true   # mises à jour de Tailscale lui-même (hors correctifs Debian)
    TS_STATE=$(tailscale status --json 2>/dev/null | jq -r '.BackendState // empty') || TS_STATE=""
    TS_TAGUE=false
    tailscale status --json 2>/dev/null | jq -e --arg t "$TS_TAG" '(.Self.Tags // []) | index($t)' >/dev/null && TS_TAGUE=true
    if [[ "$TS_STATE" == "Running" && "$TS_TAGUE" == true ]]; then
      log "Tailscale : connecté ($(tailscale ip -4 2>/dev/null | head -1)), clé permanente (${TS_TAG}), sans expiration."
      tailscale status --json 2>/dev/null | jq -e --arg r "${NODE_IP}/32" '(.Self.PrimaryRoutes // []) | index($r)' >/dev/null \
        || warn "Tailscale : pages web à distance pas encore autorisées (${NODE_IP}/32) — ajouter « autoApprovers » à la stratégie Tailscale (doc 3.7)."
    elif [[ "$TS_STATE" == "Running" ]]; then
      log "Tailscale : connecté ($(tailscale ip -4 2>/dev/null | head -1)). Réglages à faire UNE fois dans la console : voir le résumé final."
    fi
  fi
fi

# Filtres serveur : PIA se filtre par RÉGION (VPN_REGIONS), Windscribe aussi (Gluetun refuse le pays : VPN_COUNTRIES y
# sert de régions). Redirection de port automatique (Gluetun) : PIA, Proton, PrivateVPN ; PORT_FORWARD_ONLY ne garde
# alors que les serveurs qui la proposent.
VPN_SRV_COUNTRIES="$VPN_COUNTRIES"; VPN_SRV_REGIONS=""; VPN_PF="off"; VPN_PF_ONLY="false"
[[ "$VPN_PROVIDER" == "private internet access" ]] && { VPN_SRV_COUNTRIES=""; VPN_SRV_REGIONS="$VPN_REGIONS"; }
[[ "$VPN_PROVIDER" == windscribe ]] && { VPN_SRV_COUNTRIES=""; VPN_SRV_REGIONS="$VPN_COUNTRIES"; }
if [[ "$VPN_PORT_FORWARDING" == "true" ]]; then
  case $VPN_PROVIDER in
    "private internet access"|protonvpn|privatevpn)
      VPN_PF="on"
      [[ "$VPN_PROVIDER" == "private internet access" || "$VPN_PROVIDER" == protonvpn ]] && VPN_PF_ONLY="true"
      # Proton : la redirection se demande par le suffixe « +pmp » de l'identifiant OpenVPN (ajouté une seule fois)
      [[ "$VPN_PROVIDER" == protonvpn && "$VPN_USER" != *+pmp* ]] && VPN_USER="${VPN_USER}+pmp" ;;
    *) log "VPN : ${VPN_PROVIDER} n'offre pas de redirection de port automatique — torrents sans port entrant (partage moins efficace)." ;;
  esac
fi

# Renommage de la machine depuis la dernière installation (hostnamectl set-hostname…) : tout ce qui est généré suit
# tout seul ; ANCIEN_NOM sert aux réglages gardés dans les bases des applis (Authentik, Seerr, Kuma, Jellyfin).
ANCIEN_NOM=$(awk -F= '$1=="NODE_NAME"{print $2; exit}' "$ENV_FILE" 2>/dev/null) || ANCIEN_NOM=""
[[ "$ANCIEN_NOM" == "$NODE_NAME" ]] && ANCIEN_NOM=""
[[ -n "$ANCIEN_NOM" ]] && log "Changement de pavillon : ${ANCIEN_NOM} devient ${NODE_NAME} (adresses *.${SSO_DOMAIN}, ${NODE_NAME}.local) : tout est mis à jour."
# Écrit à côté puis mis en place d'un coup (mv) : disque plein ou coupure = l'ancien fichier reste entier, jamais un
# fichier tronqué ni lisible par tous (créé en 600 avant d'y écrire les mots de passe).
rm -f "${ENV_FILE}.tmp"; ( umask 077; set -C; : > "${ENV_FILE}.tmp" ) || die "Fichier des secrets : ${ENV_FILE}.tmp impossible à créer."   # set -C : jamais à travers un lien posé là
# Identifiants VPN entre guillemets dans le .env : sans eux, podman-compose prenait « espace + # » pour un commentaire
# (mot de passe coupé) et retirait les espaces au bord. \ et " échappés.
_vpn_user_q=${VPN_USER//\\/\\\\}; _vpn_user_q=${_vpn_user_q//\"/\\\"}
_vpn_pass_q=${VPN_PASSWORD//\\/\\\\}; _vpn_pass_q=${_vpn_pass_q//\"/\\\"}
cat > "${ENV_FILE}.tmp" <<EOF
NODE_NAME=${NODE_NAME}
TZ=${HOTE_TZ}
PUID=${TARGET_UID}
PGID=${TARGET_UID}
MEDIA_ROOT=${MEDIA_ROOT}
LAN_SUBNET=${LAN_SUBNET}

VPN_SERVICE_PROVIDER=${VPN_PROVIDER}
OPENVPN_USER="${_vpn_user_q}"
OPENVPN_PASSWORD="${_vpn_pass_q}"
SERVER_COUNTRIES=${VPN_SRV_COUNTRIES}
SERVER_REGIONS=${VPN_SRV_REGIONS}
VPN_PORT_FORWARDING=${VPN_PF}
PF_ONLY=${VPN_PF_ONLY}
OPENVPN_CUSTOM_CONFIG=${VPN_CUSTOM_OVPN:+/gluetun/active.ovpn}

SONARR_API_KEY=${SONARR_API_KEY}
RADARR_API_KEY=${RADARR_API_KEY}
BINDERY_API_KEY=${BINDERY_API_KEY}
LIDARR_API_KEY=${LIDARR_API_KEY}
PROWLARR_API_KEY=${PROWLARR_API_KEY}

# Clé API Jellyfin (créée automatiquement par le script, utilisée par le ménage)
JELLYFIN_API_KEY=${JELLYFIN_API_KEY}

CLEANUP_ENABLED=${CLEANUP_ENABLED}
CLEANUP_DRY_RUN=${CLEANUP_DRY_RUN}
CLEANUP_THRESHOLD_PERCENT=${CLEANUP_THRESHOLD_PERCENT}
CLEANUP_TARGET_PERCENT=${CLEANUP_TARGET_PERCENT}
CLEANUP_MAX_DELETIONS=${CLEANUP_MAX_DELETIONS}
CLEANUP_MIN_AGE_DAYS=${CLEANUP_MIN_AGE_DAYS}
CLEANUP_BAD_ENABLED=${CLEANUP_BAD_ENABLED}
CLEANUP_BAD_RATING_THRESHOLD=${CLEANUP_BAD_RATING_THRESHOLD}
CLEANUP_BAD_MAX_AGE_DAYS=${CLEANUP_BAD_MAX_AGE_DAYS}
CLEANUP_UNWATCHED_ENABLED=${CLEANUP_UNWATCHED_ENABLED}
CLEANUP_UNWATCHED_DAYS=${CLEANUP_UNWATCHED_DAYS}
CLEANUP_CLASSIC_RATING_THRESHOLD=${CLEANUP_CLASSIC_RATING_THRESHOLD}
CLEANUP_CLASSIC_VOTES_THRESHOLD=${CLEANUP_CLASSIC_VOTES_THRESHOLD}
CLEANUP_CRITICAL_PERCENT=${CLEANUP_CRITICAL_PERCENT}
QUOTAS_ACTIFS=${QUOTAS_ACTIFS}
ORPHELINS_MENAGE=${ORPHELINS_MENAGE}
FICHIERS_VERIF=${FICHIERS_VERIF}
TELECHARGEMENTS=${TELECHARGEMENTS}
QUOTAS_UNITE=${QUOTAS_UNITE}
QUOTA_FILMS=${QUOTA_FILMS}
QUOTA_SERIES=${QUOTA_SERIES}
QUOTA_MUSIQUE=${QUOTA_MUSIQUE}
QUOTA_LIVRES=${QUOTA_LIVRES}
QUOTA_ECONOME=${QUOTA_ECONOME}
QUOTA_MENAGE_FILMS=${QUOTA_MENAGE_FILMS}
QUOTA_MENAGE_SERIES=${QUOTA_MENAGE_SERIES}
QUOTA_MENAGE_MUSIQUE=${QUOTA_MENAGE_MUSIQUE}

SSO_DOMAIN=${SSO_DOMAIN}
SSO_ADMIN_EMAIL=${SSO_ADMIN_EMAIL}
NODE_IP=${NODE_IP}
AUTHENTIK_SECRET_KEY=${AUTHENTIK_SECRET_KEY}
AUTHENTIK_BOOTSTRAP_PASSWORD=${AUTHENTIK_BOOTSTRAP_PASSWORD}
ADMIN_PASSWORD_PREVIOUS=${ADMIN_PASSWORD_PREVIOUS}
ADMIN_PASSWORD_AUTO=${ADMIN_PASSWORD_AUTO}
AUTHENTIK_BOOTSTRAP_TOKEN=${AUTHENTIK_BOOTSTRAP_TOKEN}
AUTHENTIK_PG_PASSWORD=${AUTHENTIK_PG_PASSWORD}
INVIDIOUS_PG_PASSWORD=${INVIDIOUS_PG_PASSWORD}
INVIDIOUS_HMAC_KEY=${INVIDIOUS_HMAC_KEY}
INVIDIOUS_COMPANION_KEY=${INVIDIOUS_COMPANION_KEY}
INVIDIOUS_INSCRIPTIONS=${INVIDIOUS_INSCRIPTIONS}
APPAREILS_TOKEN=${APPAREILS_TOKEN}
AUDIOMUSE_PG_PASSWORD=${AUDIOMUSE_PG_PASSWORD}
AUDIOMUSE_API_TOKEN=${AUDIOMUSE_API_TOKEN}
AUDIOMUSE_IMAGE=${AUDIOMUSE_IMAGE}
ND_AGENTS=${ND_AGENTS}
WHISPER_MODELE=${WHISPER_MODELE}
WHISPER_CPUS=${WHISPER_CPUS}
EOF
chmod 600 "${ENV_FILE}.tmp"
chown "${TARGET_USER}:${TARGET_USER}" "${ENV_FILE}.tmp"
grep -q '^WHISPER_CPUS=' "${ENV_FILE}.tmp" || die "Fichier des secrets (${ENV_FILE}.tmp) incomplet : disque plein ?"
mv -f "${ENV_FILE}.tmp" "$ENV_FILE"

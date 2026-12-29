# shellcheck shell=bash
# ArrMada — 8z. Jeu de démonstration.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 8z. JEU DE DÉMONSTRATION (DEMO_MODE, voir CONFIG) — œuvres libres de droit, conservées
###############################################################################
# Lancé AVANT les tests de bout en bout : ceux-ci réutilisent alors « Elephants Dream » et Jules Verne sans les
# retélécharger ni les supprimer. Chaque élément de démo est marqué (fichier .arrmada-demo dans son dossier, ou
# identifiant Calibre noté dans DEMO_STATE) : DEMO_MODE=false ne retire que ça.
# Films : "Titre|Année|URL|Genre" (Blender Foundation, Creative Commons BY ; tous référencés sur TMDb → fiche, affiche,
# résumé). Genre = dossier de genre (FILMS_PAR_GENRE), comme pour les films de Radarr.
DEMO_FILMS=(
  "Elephants Dream|2006|https://download.blender.org/ED/elephantsdream-480-h264-st-aac.mov|Animation"         # 99 Mo, CC-BY 2.5
  "Tears of Steel|2012|https://download.blender.org/demo/movies/ToS/tears_of_steel_720p.mov|Science-fiction" # 372 Mo, CC-BY 3.0
  "Sintel|2010|https://download.blender.org/durian/movies/Sintel.2010.720p.mkv.zip|Animation"               # 650 Mo zippé, CC-BY 3.0 (archive.org : trop lent)
)
# Musique : titres de Kevin MacLeod (incompetech.com, CC-BY 4.0), fichiers déjà tagués (artiste, album, genre).
DEMO_MUSIQUE_URL="https://incompetech.com/music/royalty-free/mp3-royaltyfree"
DEMO_MUSIQUES=("Monkeys Spinning Monkeys" "Sneaky Snitch" "Fluffing a Duck" "Carefree")
# Livres : numéros du Projet Gutenberg (EPUB en français, domaine public).
DEMO_LIVRES=(
  800     # Jules Verne — Le tour du monde en quatre-vingts jours
  4791    # Jules Verne — Voyage au centre de la Terre
  5097    # Jules Verne — Vingt mille lieues sous les mers
  4650    # Voltaire — Candide, ou l'optimisme
  17489   # Victor Hugo — Les Misérables, tome I : Fantine
)
[[ "$LANGUE" != fr ]] && DEMO_LIVRES=(   # LANGUE=en : éditions anglaises du Projet Gutenberg
  103     # Jules Verne — Around the World in Eighty Days
  1342    # Jane Austen — Pride and Prejudice
  84      # Mary Shelley — Frankenstein
  11      # Lewis Carroll — Alice's Adventures in Wonderland
  120     # Robert Louis Stevenson — Treasure Island
)
DEMO_MARK=".arrmada-demo"
DEMO_STATE="${BASE_DIR}/.demo-livres"   # identifiants Calibre des livres de démo importés

demo_cwa_ids() {   # tous les identifiants de livres Calibre, triés
  user_podman exec -u abc calibreweb /lsiopy/bin/python3 -c 'import sqlite3
c=sqlite3.connect("file:/calibre-library/metadata.db?mode=ro",uri=True)
print("\n".join(str(r[0]) for r in c.execute("select id from books order by id")))' 2>/dev/null || true   # bibliothèque absente ou CWA arrêté : liste vide
}
demo_rescan() {   # Jellyfin et Navidrome relisent leurs bibliothèques tout de suite (sinon : à leur prochain passage)
  local salt; salt=$(printf '%04x%04x' $RANDOM $RANDOM)
  [[ -n "${JELLYFIN_API_KEY:-}" ]] && curl -s -m 15 -o /dev/null -X POST \
    -H "Authorization: MediaBrowser Token=\"${JELLYFIN_API_KEY}\"" "http://127.0.0.1:8096/Library/Refresh" || true
  # Un service lent à répondre (machine chargée) ne doit pas arrêter le script : sans « || true », set -e le tue ici
  curl -s -m 15 -o /dev/null -H "Host: navidrome.${SSO_DOMAIN}" "http://127.0.0.1/rest/startScan.view?u=admin&t=$(printf '%s' \
    "${AUTHENTIK_BOOTSTRAP_PASSWORD}${salt}" | md5sum | cut -d' ' -f1)&s=${salt}&v=1.16.1&c=ArrMada&f=json" || true
  return 0
}

demo_remove() {
  local m d n=0 id
  while IFS= read -r m; do d=$(dirname "$m"); rm -rf "${d:?}"; n=$((n+1)); done \
    < <(find "${MEDIA_ROOT}/films" "${MEDIA_ROOT}/musique" -mindepth 2 -maxdepth 3 -name "$DEMO_MARK" 2>/dev/null)
  if [[ -s "$DEMO_STATE" ]]; then
    for id in $(<"$DEMO_STATE"); do
      user_podman exec -u abc calibreweb calibredb remove "$id" --permanent --with-library /calibre-library >/dev/null 2>&1 && n=$((n+1))
    done
  fi
  rm -f "$DEMO_STATE" "${DEMO_STATE}.gutenberg"
  (( n )) && { demo_rescan; log "Démo : ${n} élément(s) de démonstration retiré(s) (DEMO_MODE=false)."; }
  return 0
}

demo_dataset() {
  [[ "$DEMO_MODE" == true ]] || { demo_remove; return 0; }
  log "Démo : pose du jeu d'œuvres libres de droit (films, musique, livres) — conservé ensuite."
  local e title year url genre dir avant tmp ext ok=0 ko=0 n before after new
  local UA="ArrMada-demo (jeu de démonstration, ${SCRIPT_NAME})"
  # 1. Films → Jellyfin (déposés par le conteneur : bons droits)
  for e in "${DEMO_FILMS[@]}"; do
    IFS='|' read -r title year url genre <<<"$e"; dir=$(film_hors_radarr "$title" "$year" "$genre")
    # Déjà posé ailleurs (avant le rangement par genre, ou FILMS_PAR_GENRE changé) : déplacé à sa place
    avant=$(find "${MEDIA_ROOT}/films" -mindepth 2 -maxdepth 3 -path "*/${title} (${year})/${DEMO_MARK}" 2>/dev/null | head -1)
    avant=${avant%/*}
    if [[ -n "$avant" && "$avant" != "${MEDIA_ROOT}/${dir}" && ! -e "${MEDIA_ROOT}/${dir}" ]]; then
      en_appli sh -c 'mkdir -p "${2%/*}" && mv "$1" "$2"' _ "$avant" "${MEDIA_ROOT}/${dir}" \
        && { rmdir "${avant%/*}" 2>/dev/null || true; log "  Démo : film « ${title} » rangé dans ${dir%/*}/."; }
    fi
    [[ -d "${MEDIA_ROOT}/${dir}" ]] && continue   # déjà là (démo précédente ou film à toi) : rien à faire
    tmp=$(mktemp)
    # Déposé sous l'identité des applis (en_appli). Un dossier de genre créé autrefois par le root d'un conteneur
    # (= ${TARGET_USER} sur l'hôte, 755) leur serait fermé : rendu aux applis, comme ceux que crée Radarr.
    [[ -d "${MEDIA_ROOT}/${dir%/*}" && "$(stat -c %u "${MEDIA_ROOT}/${dir%/*}")" == "$(id -u "$TARGET_USER")" ]] \
      && chown "${CT_UID}:${CT_GID}" "${MEDIA_ROOT}/${dir%/*}" 2>/dev/null
    # Serveur trop lent (moins de 200 ko/s pendant 1 min) : abandon plutôt que de bloquer l'installation une demi-heure
    ext=${url##*.}
    if curl -sfL -m 1800 --speed-limit 200000 --speed-time 60 -A "$UA" -o "$tmp" "$url" && (( $(stat -c %s "$tmp") > 10000000 )) \
        && { [[ "$ext" != zip ]] || { ext=$(python3 -c 'import sys, zipfile, shutil
z = zipfile.ZipFile(sys.argv[1]); m = next(i for i in z.infolist() if i.filename.lower().endswith((".mkv", ".mp4", ".mov")))
shutil.copyfileobj(z.open(m), open(sys.argv[2], "wb"), 1 << 20); print(m.filename.rsplit(".", 1)[1].lower())' "$tmp" "${tmp}.v") && mv -f "${tmp}.v" "$tmp"; }; } \
        && en_appli sh -c 'mkdir -p "$1" && cat > "$1/$2" && touch "$1/$3"' _ "${MEDIA_ROOT}/${dir}" "${title} (${year}).${ext}" "$DEMO_MARK" <"$tmp"; then
      ok=$((ok+1)); log "  Démo : film « ${title} » (${year}) ajouté."
    else
      ko=$((ko+1)); rm -rf "${MEDIA_ROOT:?}/${dir}"; warn "  Démo : film « ${title} » non téléchargeable (${url%/*}) — ignoré."
    fi
    rm -f "$tmp" "${tmp}.v"
  done
  # 2. Musique → Navidrome
  dir="musique/Kevin MacLeod - Démo ArrMada"
  # Créé autrefois par le root du conteneur (= ${TARGET_USER} sur l'hôte) : rendu aux applis.
  [[ -d "${MEDIA_ROOT}/${dir}" ]] && chown -R "${CT_UID}:${CT_GID}" "${MEDIA_ROOT}/${dir}" 2>/dev/null || true
  user_podman exec --user 1000:1000 jellyfin sh -c 'mkdir -p "$1" && touch "$1/$2"' _ "/media/${dir}" "$DEMO_MARK" \
    || warn "  Démo : dossier ${MEDIA_ROOT}/${dir} impossible à créer (droits ?) — musique de démo ignorée."
  for title in "${DEMO_MUSIQUES[@]}"; do
    [[ -s "${MEDIA_ROOT}/${dir}/${title}.mp3" ]] && continue
    tmp=$(mktemp)
    if curl -sfL -m 300 -A "$UA" -o "$tmp" "${DEMO_MUSIQUE_URL}/$(jq -rn --arg t "$title" '$t|@uri').mp3" && (( $(stat -c %s "$tmp") > 100000 )) \
        && user_podman exec -i --user 1000:1000 jellyfin sh -c 'cat > "$1"' _ "/media/${dir}/${title}.mp3" <"$tmp"; then
      ok=$((ok+1))
    else
      ko=$((ko+1)); warn "  Démo : morceau « ${title} » non téléchargeable — ignoré."
    fi
    rm -f "$tmp"
  done
  # 3. Livres → Calibre-Web (dossier d'import automatique ; seuls ceux absents de la bibliothèque sont importés)
  before=$(demo_cwa_ids); n=0
  for e in "${DEMO_LIVRES[@]}"; do
    grep -qx "$e" "${DEMO_STATE}.gutenberg" 2>/dev/null && continue   # déjà posé lors d'une démo précédente
    tmp=$(mktemp)
    if curl -sfL -m 120 -A "$UA" -o "$tmp" "https://www.gutenberg.org/ebooks/${e}.epub3.images" && (( $(stat -c %s "$tmp") > 50000 )) \
        && user_podman exec -i -u abc calibreweb sh -c 'cat > "$1"' _ "/cwa-book-ingest/arrmada-demo-${e}.epub" <"$tmp"; then
      n=$((n+1)); echo "$e" >> "${DEMO_STATE}.gutenberg"
    else
      ko=$((ko+1)); warn "  Démo : livre Gutenberg n° ${e} non téléchargeable — ignoré."
    fi
    rm -f "$tmp"
  done
  if (( n )); then
    # Attend l'import par CWA, puis note les identifiants des nouveaux livres (ce sont eux que DEMO_MODE=false retirera)
    demo_books_done() { [[ -z "$(find "${MEDIA_ROOT}/import-livres" -maxdepth 1 -name 'arrmada-demo-*.epub' 2>/dev/null)" ]]; }
    e2e_wait 300 demo_books_done || warn "  Démo : import des livres pas terminé après 5 min (il continue en arrière-plan) → podman logs calibreweb"
    after=$(demo_cwa_ids)
    new=$(comm -13 <(sort <<<"$before") <(sort <<<"$after") | grep . || true)
    [[ -n "$new" ]] && { echo "$new" >> "$DEMO_STATE"; ok=$((ok+$(wc -l <<<"$new"))); }
  fi
  demo_rescan
  log "Démo : ${ok} élément(s) ajouté(s)$( (( ko )) && echo ", ${ko} ignoré(s) (source injoignable)")."
  return 0
}
demo_dataset
e2e_tests

# Relecture shellcheck des scripts générés. Zéro avertissement attendu : tout nouveau signalement mérite un coup d'œil
# (souvent du style, parfois un vrai piège).
if command -v shellcheck >/dev/null; then
  ( umask 077; : > /var/log/arrmada-shellcheck.log )
  mapfile -t _sc_gen < <(grep -lsE "${SCRIPT_NAME}|ArrMada" /usr/local/sbin/* "${BASE_DIR}"/scripts/*.sh 2>/dev/null | xargs -r grep -lsE '^#!.*bash' 2>/dev/null)
  (( ${#_sc_gen[@]} )) && timeout 300 shellcheck -S warning -f gcc "${_sc_gen[@]}" >> /var/log/arrmada-shellcheck.log 2>&1 || true
  _sc_n=$(grep -c ': \(warning\|error\):' /var/log/arrmada-shellcheck.log 2>/dev/null || true)
  if (( ${_sc_n:-0} > 0 )); then
    warn "Relecture du code (shellcheck) : ${_sc_n} point(s) à regarder, rien de bloquant — détail : /var/log/arrmada-shellcheck.log"
  else
    log "Relecture du code (shellcheck) : aucun avertissement (${#_sc_gen[@]} scripts générés)."
  fi
fi

# Le Pont : adresses (dans le réseau des conteneurs) et clés des applis, relues par lui à chaque changement du fichier.
# Écrit tard, une fois les clés créées (Jellyfin, Seerr). Lisible par TARGET_USER seul : il contient des clés d'API.
if [[ "$PONT_ACTIF" == true ]]; then
  _seerr_cle=$(jq -r '.main.apiKey // empty' "${BASE_DIR}/seerr/settings.json" 2>/dev/null) || _seerr_cle=""
  _pont_ndp=$(cat "${BASE_DIR}/navidrome/.pont-mdp" 2>/dev/null) || _pont_ndp=""
  [[ -n "$_pont_ndp" ]] || warn "Le Pont : compte Navidrome « pont » absent, la musique n'apparaîtra pas (relancer le script)."
  _pont_tor_url="${PONT_TORRENT_URL:-http://gluetun:8080}"; [[ "$PONT_TORRENT_KIND" == qbittorrent ]] && _pont_tor_url="http://gluetun:8080"
  _pont_classique="${SCHEMA}://${SSO_DOMAIN}/"; [[ "$INTERFACE" == unifie ]] && _pont_classique="${SCHEMA}://${NODE_IP}/"   # Homer garde l'IP du serveur
  _pont_mode=$INTERFACE; _pont_lang=$LANGUE   # fr, en, de, es, it ou pt-BR : le Pont parle les six langues
  _pont_ville=""; [[ -n "$WEATHER_LAT" ]] && _pont_ville=$WEATHER_NAME   # météo de l'accueil, comme Homer (vide : masquée)
  # Logo et icônes : ceux de l'accueil classique (Homer), copiés dans pont/data/marque, lus par le Pont sous /marque/.
  _pont_marque="${BASE_DIR}/pont/data/marque"; mkdir -p "$_pont_marque"; rm -f "${_pont_marque}"/logo*
  case "$HOMER_LOGO" in anime) _pont_logo="logo-anime.webp" ;; anime-svg) _pont_logo="logo-anime.svg" ;; *) _pont_logo="logo.svg" ;; esac
  # + logo fixe, icônes d'appli et du bandeau d'état de Homer : mêmes icônes que l'accueil classique
  for _ic in "$_pont_logo" logo.svg apple-touch-icon.png pwa-192x192.png pwa-512x512.png st-vpn.svg st-vpn-off.svg st-disque.svg st-cpu.svg st-ram.svg jellyfin.svg navidrome.svg calibre-web.svg invidious.svg metube.svg jellyseerr.svg bindery.svg lidarr.svg; do
    cp -f "${BASE_DIR}/homer/icons/${_ic}" "${_pont_marque}/" 2>/dev/null || true
  done
  chown -R "${TARGET_USER}:${TARGET_USER}" "$_pont_marque"
  _pont_svc=$(jq -n --arg sch "$SCHEMA" --arg dom "$SSO_DOMAIN" --arg jk "$JELLYFIN_API_KEY" --arg sk "$_seerr_cle" \
    --arg rk "$RADARR_API_KEY" --arg sok "$SONARR_API_KEY" --arg lk "$LIDARR_API_KEY" --arg pk "$PROWLARR_API_KEY" \
    --arg ndp "$_pont_ndp" --arg tk "$PONT_TORRENT_KIND" --arg tu "$_pont_tor_url" \
    --argjson dl "$([[ "$DL" == true ]] && echo true || echo false)" --argjson plex "$([[ "$PLEX_ACTIF" == true ]] && echo true || echo false)" \
    --argjson airs "$([[ "$AIRSONIC_ACTIF" == true ]] && echo true || echo false)" \
    --argjson inv "$([[ "$LIGHT" == true ]] && echo false || echo true)" '
    def pub($n): "\($sch)://\($n).\($dom)";
    {jellyfin: {url: "http://jellyfin:8096", key: $jk, public: pub("jellyfin")},
     calibreweb: {url: "http://calibreweb:8083", public: pub("calibreweb")},
     metube: {public: pub("metube")}}
    + (if $inv then {invidious: {public: pub("invidious")}} else {} end)
    + (if $ndp != "" then {navidrome: {url: "http://navidrome:4533", user: "pont", pass: $ndp, public: pub("navidrome")}} else {} end)
    + (if $sk != "" and $dl then {seerr: {url: "http://seerr:5055", key: $sk, public: pub("seerr")}} else {} end)
    + (if $dl then {radarr: {url: "http://radarr:7878", key: $rk, public: pub("radarr")},
                    sonarr: {url: "http://sonarr:8989", key: $sok, public: pub("sonarr")},
                    lidarr: {url: "http://lidarr:8686", key: $lk, public: pub("lidarr")},
                    prowlarr: {url: "http://gluetun:9696", key: $pk, public: pub("prowlarr")},
                    bindery: {public: pub("bindery")},
                    torrent: {kind: $tk, url: $tu, public: pub("qbittorrent")}} else {} end)
    + (if $plex then {plex: {public: (pub("plex") + "/web")}} else {} end)
    + (if $airs then {airsonic: {public: pub("airsonic")}} else {} end)') || _pont_svc=""
  # Page Administration du Pont : les cartes « Admin:… » de Homer (mêmes filtres : version légère, sans téléchargements…),
  # plus Radarr et Sonarr (sur l'accueil de Homer, mais en coulisses pour le Pont). Icônes : celles de Homer, si présentes.
  _pont_admin="[]"
  while IFS='|' read -r _g _ _n _s _ _u _ _; do
    case "$_g" in
      Admin:Pilotage) _g=pilotage ;; Admin:Surveillance) _g=surveillance ;; Admin:*) _g=coulisses ;;
      *) [[ "$_s" == radarr || "$_s" == sonarr ]] || continue; _g=coulisses ;;
    esac
    [[ "$_s" == bilan ]] && _u+="?v=bilan#sante"; [[ "$_s" == disques ]] && _u+="?v=disques#disques"; [[ "$_s" == ratio ]] && _u+="?v=ratio#ratio"
    [[ -s "${BASE_DIR}/homer/icons/${_s}.svg" ]] && cp -f "${BASE_DIR}/homer/icons/${_s}.svg" "${_pont_marque}/"
    _pont_admin=$(jq -c --arg g "$_g" --arg id "$_s" --arg n "$_n" --arg u "$_u" '. + [{g: $g, id: $id, nom: $n, url: $u}]' <<<"$_pont_admin")
  done <<<"$HOMER_ITEMS"
  # Manuels : ceux de l'accueil classique (assets/doc), dans toutes les langues posées à côté du script.
  _pont_manuels="{}"
  if [[ -d "${BASE_DIR}/homer/doc" ]]; then
    for _m in Equipage Capitaine; do
      for _l in fr en de es it pt-BR; do
        for _x in html pdf; do
          _f="ArrMada_Manuel_${_m}$([[ $_l == fr ]] || echo "-${_l}").${_x}"
          [[ -f "${SCRIPT_DIR}/${_f}" ]] || continue
          cp -f "${SCRIPT_DIR}/${_f}" "${BASE_DIR}/homer/doc/"
          _pont_manuels=$(jq -c --arg m "${_m,,}" --arg l "$_l" --arg x "$_x" \
            --arg u "${_pont_classique}assets/doc/${_f}?v=$(md5sum "${SCRIPT_DIR}/${_f}" | cut -c1-8)" '.[$m][$l][$x] = $u' <<<"$_pont_manuels")
        done
      done
    done
  fi
  chown -R "${TARGET_USER}:${TARGET_USER}" "$_pont_marque"
  # Soutenir le projet : la page de dons de l'accueil classique (FR ou EN selon la langue), seulement si des liens existent.
  _pont_soutien=""; [[ "$SOUTIEN_ACTIF" == true && -n "$SOUTIEN_LIENS" ]] && _pont_soutien="${_pont_classique}assets/soutien.html"
  # « Signaler un problème » : en dernier recours, un message part sur les téléphones abonnés aux alertes (ALERTES_NTFY)
  # Invité (INVITE) : la porte est ouverte et le compte Jellyfin par lequel il voit la bibliothèque (préparé plus haut)
  _pont_inv=""; [[ "$INVITE_ACTIF" == true ]] && _pont_inv=$(cut -d'|' -f2 "${BASE_DIR}/jellyfin/.compte-invite" 2>/dev/null | tr -d '-') || _pont_inv=""   # absent si Jellyfin n'a pas été configuré
  [[ "$INVITE_ACTIF" == true && -z "$_pont_inv" ]] && warn "Le Pont : compte Jellyfin de l'Invité introuvable — l'Invité ne verra ni films ni séries (relancer le script)."
  if [[ -n "$_pont_svc" ]]; then
    jq -n --argjson services "$_pont_svc" --arg mode "$_pont_mode" --arg lang "$_pont_lang" --arg sch "$SCHEMA" --arg dom "$SSO_DOMAIN" \
      --arg navire "$DISPLAY_NAME" --arg classique "$_pont_classique" --arg ville "$_pont_ville" --arg soutien "$_pont_soutien" \
      --argjson admin "$_pont_admin" --argjson manuels "$_pont_manuels" --argjson inv "$([[ "$INVITE_ACTIF" == true ]] && echo true || echo false)" --arg invjf "$_pont_inv" --argjson livres "$PONT_LIVRES" --argjson musique "$PONT_MUSIQUE" \
      --arg nserv "$NTFY_SERVEUR" --arg nsuj "$NTFY_SUJET" \
      '{mode: $mode, langue: $lang, groupe_admin: "authentik Admins", navire: $navire, ville: $ville,
        url_classique: $classique, url_reglages: "\($sch)://reglages.\($dom)/", url_compte: "\($sch)://auth.\($dom)/if/user/#/settings", soutien: $soutien, services: $services, admin: $admin, manuels: $manuels,
        invite: {actif: $inv, jellyfin: $invjf}, livres: $livres, musique: $musique}
       + (if $nsuj != "" then {ntfy: {serveur: $nserv, sujet: $nsuj}} else {} end)' \
      > "${BASE_DIR}/pont/data/services.json.tmp" \
      && chmod 600 "${BASE_DIR}/pont/data/services.json.tmp" && chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/pont/data/services.json.tmp" \
      && mv -f "${BASE_DIR}/pont/data/services.json.tmp" "${BASE_DIR}/pont/data/services.json" \
      && log "Le Pont : configuration écrite (${SCHEMA}://pont.${SSO_DOMAIN}, mode ${_pont_mode})." \
      || warn "Le Pont : configuration non écrite."
  else
    warn "Le Pont : configuration non écrite (jq a échoué)."
  fi
  unset _seerr_cle _pont_classique _pont_ndp _pont_svc _pont_tor_url _pont_mode _pont_lang _pont_soutien _pont_admin _pont_manuels _pont_inv _g _n _s _u _m _l _x _f
fi

# Commandes du capitaine en bash : PATH complet en tête. Tapées après un « su » sans tiret (Debian : PATH sans
# /usr/sbin), elles ne trouvaient pas runuser : le bilan annonçait alors toutes les applis à l'arrêt et le VPN coupé.
for _f in /usr/local/sbin/*; do
  [[ -f "$_f" && ! -L "$_f" ]] && head -1 "$_f" | grep -q '^#!.*bash' && ! grep -q '^PATH=/usr/local/sbin:' "$_f" \
    && sed -i '1a PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin' "$_f"
done
# Premier bilan de santé avec la stack en marche (carte « Santé du navire » de la page Réglages)
systemctl start --no-block arrmada-bilan.service 2>/dev/null || true

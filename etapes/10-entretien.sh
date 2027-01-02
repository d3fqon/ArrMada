# shellcheck shell=bash
# ArrMada — 6b-bis. Entretien des indexeurs, rangement des livres et des films, tâches de nuit.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 6b-bis. ENTRETIEN HEBDOMADAIRE DES INDEXEURS PROWLARR
###############################################################################
# Prowlarr met à jour seul (chaque jour) les définitions de ses sites, mais pas la LISTE des sites activés. Chaque
# semaine : ajout des nouveaux sites publics du catalogue qui passent le filtre (Prowlarr teste chacun avant l'ajout),
# retrait des sites en échec continu depuis plus de PROWLARR_MAX_JOURS_ECHEC jours, puis envoi de la liste aux *Arr.
step "Entretien hebdomadaire des indexeurs Prowlarr (nouveaux sites ajoutés, sites morts retirés)..."
# Filtre des sites retenus, partagé avec l'installation (prowlarr_add_public_indexers) : publics, langue FR/EN, au moins
# une catégorie films/séries/musique/livres, sans sites adultes/anime/étrangers (qui noient les résultats).
cat > "${BASE_DIR}/scripts/prowlarr-filtre.jq" <<'JQ'
.[] | select(.privacy == "public")
    | select((.language // "") | test("^(__LANGUES__)"))
    | select(any(.capabilities.categories[]?.id; (. >= 2000 and . < 4000) or (. >= 5000 and . < 6000) or (. >= 7000 and . < 8000)))
    | select(((.name // "") + " " + (.description // "")) | test("porn|xxx|adult|hentai|jav|sex|erotic|anime|manga|chinese|russian|japan|horriblesubs|nyaa"; "i") | not)
    | select(any(.capabilities.categories[]?.name; test("anime"; "i")) | not)
JQ
# Langue des sites retenus : la langue des préréglages et l'anglais (beaucoup de versions doublées sur les sites
# anglais aussi, en MULTi), ou anglais seul (LANGUE=en) ; les six langues d'ArrMada avec SITES_AUTRES_LANGUES=true
SITES_LANGUES=$(if [[ "$SITES_AUTRES_LANGUES" == true ]]; then echo "en|fr|de|es|it|pt"; elif [[ "$LANGUE" == en ]]; then echo en; else echo "en|${L_ISO2}"; fi)
sed -i "s/__LANGUES__/${SITES_LANGUES}/" "${BASE_DIR}/scripts/prowlarr-filtre.jq"
cat "${SCRIPT_DIR}/outils/scripts/prowlarr-entretien.sh" > "${BASE_DIR}/scripts/prowlarr-entretien.sh"
_proteges="${PROWLARR_SITES_VOULUS}"
[[ -n "$C411_API_KEY" ]] && _proteges+=",C411"
[[ -n "$RUTRACKER_USER" ]] && _proteges+=",RuTracker.org"
while IFS='|' read -r _n _v _; do [[ -n "$_n" && -n "${!_v-}" ]] && _proteges+=",${_n}"; done <<<"$TRACKERS_PRIVES"
_proteges=$(tr -cd 'A-Za-z0-9 ._(),-' <<<"$_proteges")   # mêmes caractères que le réglage : sans risque pour sed
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__MAXJ__|${PROWLARR_MAX_JOURS_ECHEC}|; s|__BASE__|${BASE_DIR}|g; s|__ENV__|${ENV_FILE}|g; s|__VOULUS__|${_proteges}|; s/__LANGUES__/${SITES_LANGUES}/" "${BASE_DIR}/scripts/prowlarr-entretien.sh"
echo '{date: (now | floor), sites: [.[]? | {nom: .name, langue: ((.language // "") | if startswith("pt") then "pt-BR" else .[0:2] end), prive: (.privacy != "public"), actif: .enable}]}' > "${BASE_DIR}/scripts/prowlarr-sites.jq"
chmod +x "${BASE_DIR}/scripts/prowlarr-entretien.sh"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/prowlarr-entretien.sh" "${BASE_DIR}/scripts/prowlarr-filtre.jq" "${BASE_DIR}/scripts/prowlarr-sites.jq"
cat > "${USER_SYSTEMD_DIR}/prowlarr-entretien.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : entretien hebdomadaire des indexeurs Prowlarr
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/prowlarr-entretien.sh
EOF
cat > "${USER_SYSTEMD_DIR}/prowlarr-entretien.timer" <<'EOF'
[Unit]
Description=Entretien hebdomadaire des indexeurs Prowlarr (lundi matin)
[Timer]
OnCalendar=Mon *-*-* 05:30
RandomizedDelaySec=30min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl prowlarr-entretien.timer

# Veille (RSS) retirée aux sites protégés par Cloudflare. Radarr, Sonarr et Lidarr relisent les nouveautés de chaque
# site tous les quarts d'heure ; pour un site derrière Cloudflare, chaque lecture fait passer à FlareSolverr un contrôle
# d'environ 90 s, navigateur complet à pleine charge (mesuré : ~45 contrôles en 2 h, un cœur occupé en permanence).
# Ces sites passent sur un profil Prowlarr « recherches seulement » : toujours interrogés pour chaque recherche
# (automatique ou à la main), plus pour la veille. Les sites voulus (PROWLARR_SITES_VOULUS…) et showRSS gardent tout.
cat "${SCRIPT_DIR}/outils/scripts/prowlarr-rss.sh" > "${BASE_DIR}/scripts/prowlarr-rss.sh"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__BASE__|${BASE_DIR}|g; s|__ENV__|${ENV_FILE}|g; s|__VOULUS__|${_proteges}|" "${BASE_DIR}/scripts/prowlarr-rss.sh"
chmod +x "${BASE_DIR}/scripts/prowlarr-rss.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/prowlarr-rss.sh"
cat > "${USER_SYSTEMD_DIR}/prowlarr-rss.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : veille retirée aux sites protégés par Cloudflare (moins de FlareSolverr)
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/prowlarr-rss.sh
EOF
cat > "${USER_SYSTEMD_DIR}/prowlarr-rss.timer" <<'EOF'
[Unit]
Description=Sites protégés par Cloudflare : veille retirée (toutes les heures)
[Timer]
OnCalendar=hourly
OnBootSec=20min
[Install]
WantedBy=timers.target
EOF
chown "${TARGET_USER}:${TARGET_USER}" "${USER_SYSTEMD_DIR}/prowlarr-rss.service" "${USER_SYSTEMD_DIR}/prowlarr-rss.timer"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl prowlarr-rss.timer

step "Rangement des films par genre, sous leur titre français (FILMS_PAR_GENRE=${FILMS_PAR_GENRE})..."
# Chaque film de Radarr rangé dans films/<Genre>/<Titre français (année)>/ (ou films/<Titre (année)>/ sans les genres).
# Déplacé par Radarr lui-même (chemin du film changé, fichiers suivis) : la copie de downloads/ continue d'être partagée,
# Jellyfin retrouve le film (vu, reprise) par ses identifiants TMDb/IMDb. Toutes les 15 min : un film ajouté par Seerr
# ou par les listes automatiques est rangé avant même d'être téléchargé, et arrive directement dans son genre.
# Noms des genres dans la langue des préréglages (LANGUE) : genres des livres (Calibre-Web, dossier « Bibliothèque »)
# et dossiers de genre des films. Écrits en français dans les scripts générés, remplacés ici mot pour mot (entre
# guillemets : les motifs de recherche, en minuscules, ne sont jamais touchés).
genres_langue() {   # <fichier> [films : seules les valeurs « "Clé":"Valeur" » changent, les clés sont celles de TMDb]
  [[ "$LANGUE" == fr ]] && return 0
  local i ligne fr cible
  local -a T=(
    # fr | en | de | es | it | pt-BR
    "Jeunesse|Kids & teens|Kinder & Jugend|Infantil y juvenil|Ragazzi|Infantojuvenil"
    "BD et mangas|Comics & manga|Comics & Manga|Cómics y manga|Fumetti e manga|Quadrinhos e mangá"
    "Science-fiction|Science fiction|Science-Fiction|Ciencia ficción|Fantascienza|Ficção científica"
    "Fantasy|Fantasy|Fantasy|Fantasía|Fantasy|Fantasia"
    "Horreur|Horror|Horror|Terror|Horror|Terror"
    "Policier|Crime|Krimi|Policíaca|Gialli|Policial"
    "Roman historique|Historical fiction|Historischer Roman|Novela histórica|Romanzo storico|Romance histórico"
    "Aventure|Adventure|Abenteuer|Aventura|Avventura|Aventura"
    "Romance|Romance|Liebesroman|Romántica|Rosa|Romântico"
    "Poésie|Poetry|Lyrik|Poesía|Poesia|Poesia"
    "Théâtre|Plays|Theater|Teatro|Teatro|Teatro"
    "Biographies|Biographies|Biografien|Biografías|Biografie|Biografias"
    "Histoire|History|Geschichte|Historia|Storia|História"
    "Philosophie|Philosophy|Philosophie|Filosofía|Filosofia|Filosofia"
    "Sciences|Science|Wissenschaft|Ciencias|Scienze|Ciências"
    "Cuisine|Cooking|Kochen|Cocina|Cucina|Culinária"
    "Romans|Fiction|Romane|Novela|Narrativa|Ficção"
    "Divers|Miscellaneous|Verschiedenes|Varios|Varie|Diversos"
    "Documentaires|Documentaries|Dokumentationen|Documentales|Documentari|Documentários"
    "Comédie|Comedy|Komödie|Comedia|Commedia|Comédia"
    "Guerre|War|Krieg|Bélica|Guerra|Guerra"
    "Drame|Drama|Drama|Drama|Drammatico|Drama"
    "Fantastique|Fantasy|Fantasy|Fantasía|Fantasy|Fantasia"
    "Famille|Family|Familie|Familia|Famiglia|Família"
    "Musique|Music|Musik|Música|Musica|Música"
    "Téléfilms|TV movies|Fernsehfilme|Telefilmes|Film TV|Telefilmes"
    "Autres|Other|Andere|Otros|Altri|Outros"
    "Animation|Animation|Animation|Animación|Animazione|Animação"
    "Action|Action|Action|Acción|Azione|Ação"
  )
  case "$LANGUE" in en) i=2 ;; de) i=3 ;; es) i=4 ;; it) i=5 ;; pt-BR) i=6 ;; *) return 0 ;; esac
  for ligne in "${T[@]}"; do
    fr=$(cut -d'|' -f1 <<<"$ligne"); cible=$(cut -d'|' -f"$i" <<<"$ligne")
    [[ "$fr" == "$cible" ]] && continue
    cible=${cible//&/\\&}
    if [[ "${2:-}" == films && "$fr" != Autres ]]; then sed -i "s|:\"${fr}\"|:\"${cible}\"|g" "$1"
    else sed -i "s|\"${fr}\"|\"${cible}\"|g" "$1"; fi
  done
}
cat "${SCRIPT_DIR}/outils/scripts/films-rangement.sh" > "${BASE_DIR}/scripts/films-rangement.sh"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__GENRE__|$( [[ "$FILMS_PAR_GENRE" == true ]] && echo true || echo false )|; s|__MEDIA_ROOT__|${MEDIA_ROOT}|; s|__ENV__|${ENV_FILE}|g" "${BASE_DIR}/scripts/films-rangement.sh"
genres_langue "${BASE_DIR}/scripts/films-rangement.sh" films
chmod +x "${BASE_DIR}/scripts/films-rangement.sh"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/films-rangement.sh"
# « Faire entrer sa collection » : films et séries du dossier réseau « Arrivages » reconnus puis confiés à Radarr et Sonarr
# (page Réglages, rubrique Films et séries ; analyse et import lancés par arrmada-entretien, en root : il lit les clés).
if [[ "$DL" == true ]]; then
cat "${SCRIPT_DIR}/outils/sbin/arrmada-arrivages" > /usr/local/sbin/arrmada-arrivages
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|__MEDIA__|${MEDIA_ROOT}|; s|__PROFIL__|${ARR_PROFILE_NAME}|; s|__REGL__|${BASE_DIR}/reglages|" /usr/local/sbin/arrmada-arrivages
chmod 700 /usr/local/sbin/arrmada-arrivages
else
  rm -f /usr/local/sbin/arrmada-arrivages "${BASE_DIR}/reglages/arrivages.json"
fi
# « Reprendre une installation existante » : listes suivies de l'ancien Radarr, Sonarr, Lidarr, et ce que chacun a vu dans
# l'ancien Jellyfin (page Réglages, rubrique Films et séries ; arrmada-entretien en root). « Vu » reposé chaque heure sur ce qui
# arrive ensuite (dossier « Arrivages », téléchargements), tant qu'il en reste en attente.
cat "${SCRIPT_DIR}/outils/sbin/arrmada-reprise" > /usr/local/sbin/arrmada-reprise
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|__PROFIL__|${ARR_PROFILE_NAME}|; s|__REGL__|${BASE_DIR}/reglages|" /usr/local/sbin/arrmada-reprise
chmod 700 /usr/local/sbin/arrmada-reprise
cat > /etc/systemd/system/arrmada-reprise-vus.service <<EOF
[Unit]
Description=${DISPLAY_NAME} : « vu » repris de l'ancien Jellyfin, posé sur ce qui est arrivé depuis
ConditionPathExists=/var/lib/arrmada/reprise-vus.json
[Service]
Type=oneshot
Nice=10
ExecStart=/usr/local/sbin/arrmada-reprise vus
EOF
cat > /etc/systemd/system/arrmada-reprise-vus.timer <<EOF
[Unit]
Description=${DISPLAY_NAME} : « vu » repris de l'ancien Jellyfin (chaque heure, tant qu'il en reste)
[Timer]
OnBootSec=15min
OnUnitActiveSec=1h
[Install]
WantedBy=timers.target
EOF
systemctl daemon-reload; systemctl enable --now arrmada-reprise-vus.timer >/dev/null 2>&1 || warn "Reprise : pose des « vu » en attente inactive (arrmada-reprise-vus.timer)."
cat > "${USER_SYSTEMD_DIR}/films-rangement.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : rangement des films par genre (Radarr)
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/films-rangement.sh
EOF
cat > "${USER_SYSTEMD_DIR}/films-rangement.timer" <<'EOF'
[Unit]
Description=Rangement des films par genre (toutes les 15 min)
[Timer]
OnBootSec=10min
OnUnitActiveSec=15min
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl films-rangement.timer

step "Livres : genres en français et rangement par genre puis auteur (livres-par-genre)..."
# Calibre range lui-même sa bibliothèque (livres/Auteur/Titre (n°)/, chemins notés dans metadata.db : on n'y touche
# pas). Deux choses en plus, toutes les 30 min :
#   1. Étiquettes : les sujets anglais des éditeurs (« Adventure stories », « Submarines (Ships) -- Fiction »…)
#      remplacés par des genres français simples (Aventure, Science-fiction…), une seule fois par livre : une étiquette
#      changée ensuite dans Calibre-Web est gardée. Un livre qui va aussi en BD ou Jeunesse garde ses deux genres.
#   2. livres-par-genre/<Genre>/<Auteur>/<Titre>.epub : liens vers les fichiers de Calibre (aucune place en plus),
#      genre = première étiquette qui est un genre. Changer le genre d'un livre dans Calibre-Web le déplace ici.
#      Visible sur le réseau en lecture seule (dossier « Bibliothèque », avec PARTAGE_LIVRES).
cat "${SCRIPT_DIR}/outils/scripts/livres-rangement.sh" > "${BASE_DIR}/scripts/livres-rangement.sh"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__MEDIA_ROOT__|${MEDIA_ROOT}|g; s|__BASE__|${BASE_DIR}|" "${BASE_DIR}/scripts/livres-rangement.sh"
genres_langue "${BASE_DIR}/scripts/livres-rangement.sh"
# Langue des genres changée (LANGUE) : les livres sont repris une fois, depuis leurs genres d'avant (reconnus par les
# mêmes motifs), pour prendre les nouveaux noms.
if [[ "$(cat "${BASE_DIR}/scripts/livres-rangement.langue" 2>/dev/null || echo fr)" != "$LANGUE" ]]; then
  : > "${BASE_DIR}/scripts/livres-rangement.etat" 2>/dev/null || true
  echo "$LANGUE" > "${BASE_DIR}/scripts/livres-rangement.langue"
  chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/livres-rangement.langue" "${BASE_DIR}/scripts/livres-rangement.etat" 2>/dev/null || true
fi
chmod +x "${BASE_DIR}/scripts/livres-rangement.sh"
install -d -o "$TARGET_USER" -g "$TARGET_USER" -m 755 "${MEDIA_ROOT}/livres-par-genre"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/livres-rangement.sh"
cat > "${USER_SYSTEMD_DIR}/livres-rangement.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : genres des livres en français et rangement par genre puis auteur
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/livres-rangement.sh
EOF
cat > "${USER_SYSTEMD_DIR}/livres-rangement.timer" <<'EOF'
[Unit]
Description=Genres et rangement des livres (toutes les 30 min)
[Timer]
OnBootSec=12min
OnUnitActiveSec=30min
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
user_systemctl enable --now livres-rangement.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."

# Découvertes musicales (voir DECOUVERTES_PAR_SEMAINE) : chaque jour, playlists « Découvertes » mises à jour ; une fois
# par semaine et par personne, nouveaux artistes proches de ses goûts ajoutés à Lidarr.
if [[ "$DECOUVERTES" != true ]]; then
  step "Découvertes musicales : désactivées (DECOUVERTES=false)."
  user_systemctl disable --now decouvertes-musique.timer >/dev/null 2>&1 || true
else
step "Découvertes musicales (${DECOUVERTES_PAR_SEMAINE} artiste(s) par personne et par semaine)..."
cat "${SCRIPT_DIR}/outils/scripts/decouvertes-musique.py" > "${BASE_DIR}/scripts/decouvertes-musique.py"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__BASE__|${BASE_DIR}|; s|__DOMAINE__|${SSO_DOMAIN}|; s|__N__|${DECOUVERTES_PAR_SEMAINE}|" "${BASE_DIR}/scripts/decouvertes-musique.py"
chmod +x "${BASE_DIR}/scripts/decouvertes-musique.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/decouvertes-musique.py"
cat > "${USER_SYSTEMD_DIR}/decouvertes-musique.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : découvertes musicales (suggestions selon les goûts, playlists « Découvertes »)
[Service]
Type=oneshot
Nice=10
Environment=DECOUVERTES_PAR_SEMAINE=${DECOUVERTES_PAR_SEMAINE}
ExecStart=/usr/bin/python3 -I ${BASE_DIR}/scripts/decouvertes-musique.py
EOF
cat > "${USER_SYSTEMD_DIR}/decouvertes-musique.timer" <<'EOF'
[Unit]
Description=Découvertes musicales (chaque matin)
[Timer]
OnCalendar=*-*-* 06:40
RandomizedDelaySec=20min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
user_systemctl enable --now decouvertes-musique.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
fi

# Catalogue libre (CATALOGUE_LIBRE) : chaque nuit, quelques œuvres libres de droit de plus (films du domaine public,
# albums Creative Commons, classiques français), jusqu'à CATALOGUE_LIBRE_GO Go et sous le seuil du ménage.
step "Œuvres libres de droit$( [[ "$CATALOGUE_LIBRE" == true ]] && echo " (chaque nuit, jusqu'à ${CATALOGUE_LIBRE_GO} Go)" || echo " : désactivées" )..."
install -d -o "$TARGET_USER" -g "$TARGET_USER" "${BASE_DIR}/catalogue-libre"
cat "${SCRIPT_DIR}/outils/scripts/catalogue-libre.py" > "${BASE_DIR}/scripts/catalogue-libre.py"
_cl_seuil=$(( CLEANUP_THRESHOLD_PERCENT - 10 )); (( _cl_seuil < 50 )) && _cl_seuil=50
_cl_types=$( [[ "$CATALOGUE_FILMS" == true ]] && echo -n "films "; [[ "$CATALOGUE_MUSIQUE" == true ]] && echo -n "musique "; [[ "$CATALOGUE_LIVRES" == true ]] && echo -n "livres" )
_cl_off=$( [[ "$CATALOGUE_LIBRE" == true && "$CATALOGUE_FILMS" == true ]] || echo -n "films "; [[ "$CATALOGUE_LIBRE" == true && "$CATALOGUE_MUSIQUE" == true ]] || echo -n "musique "
           [[ "$CATALOGUE_LIBRE" == true && "$CATALOGUE_LIVRES" == true ]] || echo -n "livres" )
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__MEDIA__|${MEDIA_ROOT}|; s|__BASE__|${BASE_DIR}|; s|__GO__|${CATALOGUE_LIBRE_GO}|; s|__SEUIL__|${_cl_seuil}|; s|__L__|${L_ISO2}|g" "${BASE_DIR}/scripts/catalogue-libre.py"
chmod +x "${BASE_DIR}/scripts/catalogue-libre.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/catalogue-libre.py"
cat > "${USER_SYSTEMD_DIR}/catalogue-libre.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : œuvres libres de droit (films du domaine public, musique Creative Commons, classiques)
[Service]
Type=oneshot
Nice=15
IOSchedulingClass=idle
TimeoutStartSec=6h
Environment=CATALOGUE_LIBRE_GO=${CATALOGUE_LIBRE_GO} CATALOGUE_LIBRE_SEUIL=${_cl_seuil} "CATALOGUE_TYPES=${_cl_types}"
ExecStart=/usr/bin/python3 -I ${BASE_DIR}/scripts/catalogue-libre.py
EOF
cat > "${USER_SYSTEMD_DIR}/catalogue-libre.timer" <<'EOF'
[Unit]
Description=Œuvres libres de droit (chaque nuit)
[Timer]
OnCalendar=*-*-* 02:40
RandomizedDelaySec=30min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
if [[ "$CATALOGUE_LIBRE" == true ]]; then
  install -d -o "$TARGET_USER" -g "$TARGET_USER" "${MEDIA_ROOT}/libres" "${MEDIA_ROOT}/libres/films"
  user_systemctl enable --now catalogue-libre.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
else
  user_systemctl disable --now catalogue-libre.timer >/dev/null 2>&1 || true
fi
# Catalogue ou sorte désactivés : ce qui en reste est retiré tout de suite (le script ne touche qu'à ce qu'il a ajouté :
# dossiers marqués, livres reconnus à leur adresse Gutenberg ; un passage sans rien à retirer ne fait rien)
if [[ -n "${_cl_off// /}" && -s "${BASE_DIR}/catalogue-libre/etat.json" ]]; then
  _cl_reste=$(runuser -u "$TARGET_USER" -- env -C / "HOME=/home/${TARGET_USER}" "XDG_RUNTIME_DIR=/run/user/$(id -u "$TARGET_USER")" \
    python3 -I "${BASE_DIR}/scripts/catalogue-libre.py" retirer ${_cl_off} 2>&1 | tail -1) || _cl_reste=""
  [[ "$_cl_reste" == *"retiré(s) :"* ]] && log "${_cl_reste#\[catalogue-libre\] }"
fi

# Séries en VO sous-titrée (SERIES_VO_SECOURS) : chaque matin, une série sans aucun épisode en VF au bout de
# SERIES_VO_JOURS jours passe sur le profil VO et une recherche est relancée. Une série déjà passée n'est plus touchée
# (le capitaine peut la remettre à la main sur le profil VF : elle ne repassera pas tant qu'elle a un épisode).
step "Séries en VO sous-titrée si la VF tarde$( [[ "$SERIES_VO_SECOURS" == true ]] && echo " (après ${SERIES_VO_JOURS} jours)" || echo " : désactivé" )..."
cat > "${BASE_DIR}/scripts/series-vo.sh" <<'SERIESVO'
#!/usr/bin/env bash
# Généré par __SCRIPT__ : séries sans aucun épisode en VF au bout de __JOURS__ jours -> profil « __VO__ » (VO
# sous-titrée français, la VF reste préférée et remplacera la VO à sa sortie). Journal : journalctl --user -u series-vo
set -u
K=$(awk -F= '$1=="SONARR_API_KEY"{print $2}' "__ENV__" 2>/dev/null); S="http://127.0.0.1:8989/api/v3"
api() { curl -sf -m 30 -H "X-Api-Key: ${K}" -H "Content-Type: application/json" "$@"; }
[[ -n "$K" ]] || { echo "[series-vo] clé Sonarr introuvable"; exit 0; }
profils=$(api "${S}/qualityprofile") || { echo "[series-vo] Sonarr injoignable"; exit 0; }
vf=$(jq -r --arg n "__VF__" '[.[] | select(.name == $n)][0].id // empty' <<<"$profils")
vo=$(jq -r --arg n "__VO__" '[.[] | select(.name == $n)][0].id // empty' <<<"$profils")
[[ -n "$vf" && -n "$vo" ]] || { echo "[series-vo] profils « __VF__ » ou « __VO__ » absents"; exit 0; }
limite=$(date -d "-__JOURS__ days" +%s); n=0
while IFS=$'\t' read -r id ajout titre; do
  [[ -n "$id" ]] || continue
  (( $(date -d "$ajout" +%s 2>/dev/null || echo 9999999999) < limite )) || continue
  serie=$(api "${S}/series/${id}") || continue
  api -X PUT -d "$(jq -c --argjson p "$vo" '.qualityProfileId = $p' <<<"$serie")" "${S}/series/${id}" >/dev/null || continue
  api -X POST -d "{\"name\":\"SeriesSearch\",\"seriesId\":${id}}" "${S}/command" >/dev/null || true
  echo "[series-vo] « ${titre} » : aucun épisode en VF après __JOURS__ jours -> VO sous-titrée français"; n=$((n+1))
done < <(api "${S}/series" | jq -r --argjson vf "$vf" '.[] | select(.qualityProfileId == $vf and .monitored
  and (.statistics.episodeFileCount // 0) == 0 and (.statistics.episodeCount // 0) > 0) | [.id, .added, .title] | @tsv')
echo "[series-vo] ${n} série(s) passée(s) en VO sous-titrée."
SERIESVO
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|__JOURS__|${SERIES_VO_JOURS}|g; s|__VF__|${ARR_PROFILE_NAME}|g; s|__VO__|${ARR_PROFILE_VO}|g" "${BASE_DIR}/scripts/series-vo.sh"
chmod +x "${BASE_DIR}/scripts/series-vo.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/series-vo.sh"
cat > "${USER_SYSTEMD_DIR}/series-vo.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : séries sans VF passées en VO sous-titrée
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/series-vo.sh
EOF
cat > "${USER_SYSTEMD_DIR}/series-vo.timer" <<'EOF'
[Unit]
Description=Séries sans VF passées en VO sous-titrée (chaque matin)
[Timer]
OnCalendar=*-*-* 06:20
RandomizedDelaySec=20min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
if [[ "$SERIES_VO_SECOURS" == true ]]; then
  user_systemctl enable --now series-vo.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
else
  user_systemctl disable --now series-vo.timer >/dev/null 2>&1 || true
fi

# Séries à succès du moment (SERIES_POPULAIRES) : chaque matin, la liste des nouvelles séries très regardées et bien
# notées (TVmaze) est écrite dans homer/series-populaires.json, que la liste Sonarr « Séries à succès » lit par le
# réseau des conteneurs (http://homer:8080/assets/...). Le script ne garde que la liste : Sonarr ajoute et cherche.
step "Séries à succès du moment (Sonarr)$( [[ "$SERIES_POPULAIRES" == true ]] && echo " : note ≥ ${SERIES_POPULAIRES_NOTE}, popularité ≥ ${SERIES_POPULAIRES_POPULARITE}, ${SERIES_POPULAIRES_PAR_SEMAINE} par semaine" || echo " : désactivé" )..."
cat "${SCRIPT_DIR}/outils/scripts/series-populaires.py" > "${BASE_DIR}/scripts/series-populaires.py"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__NOTE__|${SERIES_POPULAIRES_NOTE}|; s|__POP__|${SERIES_POPULAIRES_POPULARITE}|; s|__SEMAINE__|${SERIES_POPULAIRES_PAR_SEMAINE}|; s|__ANS__|${SERIES_POPULAIRES_ANS}|; s|__SORTIE__|${BASE_DIR}/homer/series-populaires.json|; s|__ETAT__|${BASE_DIR}/scripts/series-populaires.etat|; s|__ENV__|${ENV_FILE}|; s|__TAG__|${SERIES_TAG}|; s|__PLACE__|${SERIES_POPULAIRES_PLACE}|; s|__UNITE__|${SERIES_POPULAIRES_PLACE_UNITE}|; s|__MEDIA__|${MEDIA_ROOT}|; s|__NAS_SEUL__|${STOCKAGE_NAS_SEUL}|; s|__NAS_PLACE__|${STOCKAGE_NAS_PLACE:-0}|" "${BASE_DIR}/scripts/series-populaires.py"
chmod +x "${BASE_DIR}/scripts/series-populaires.py"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/series-populaires.py"
# Liste vide tant que la tâche n'a pas tourné : Sonarr refuse une liste dont l'adresse ne répond pas
[[ -s "${BASE_DIR}/homer/series-populaires.json" ]] || { echo "[]" > "${BASE_DIR}/homer/series-populaires.json"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/homer/series-populaires.json"; }
cat > "${USER_SYSTEMD_DIR}/series-populaires.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : séries à succès du moment (liste Sonarr)
[Service]
Type=oneshot
ExecStart=/usr/bin/python3 -I ${BASE_DIR}/scripts/series-populaires.py
EOF
cat > "${USER_SYSTEMD_DIR}/series-populaires.timer" <<'EOF'
[Unit]
Description=Séries à succès du moment (chaque matin)
[Timer]
OnCalendar=*-*-* 05:40
RandomizedDelaySec=30min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
if [[ "$SERIES_POPULAIRES" == true ]]; then
  user_systemctl enable series-populaires.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
else
  user_systemctl disable --now series-populaires.timer >/dev/null 2>&1 || true
fi

# Ménage des séries automatiques (étiquette SERIES_TAG) : jamais commencées au bout de SERIES_POPULAIRES_JOURS jours,
# et les moins regardées quand leur place dépasse le plafond (SERIES_POPULAIRES_PLACE). Minuterie active dès que les
# téléchargements le sont et que SERIES_POPULAIRES_MENAGE=true : des séries ajoutées avant de couper les séries à succès
# sont encore nettoyées. Rien n'est fait tant qu'aucune série ne porte l'étiquette.
step "Ménage des séries automatiques$( [[ "$SERIES_POPULAIRES_MENAGE" == true ]] && echo " : plafond ${SERIES_POPULAIRES_PLACE} $( [[ "$SERIES_POPULAIRES_PLACE_UNITE" == Go ]] && echo Go || echo '% du disque'), jamais commencées après ${SERIES_POPULAIRES_JOURS} j" || echo " : désactivé" )..."
cat "${SCRIPT_DIR}/outils/scripts/series-menage.py" > "${BASE_DIR}/scripts/series-menage.py"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__TAG__|${SERIES_TAG}|g; s|__USER__|${TARGET_USER}|; s|__JOURS__|${SERIES_POPULAIRES_JOURS}|; s|__PLACE__|${SERIES_POPULAIRES_PLACE}|; s|__UNITE__|${SERIES_POPULAIRES_PLACE_UNITE}|; s|__MENAGE__|${SERIES_POPULAIRES_MENAGE}|; s|__ESSAI__|${CLEANUP_DRY_RUN}|; s|__MEDIA__|${MEDIA_ROOT}|; s|__NAS_SEUL__|${STOCKAGE_NAS_SEUL}|; s|__NAS_PLACE__|${STOCKAGE_NAS_PLACE:-0}|; s|__ENV__|${ENV_FILE}|; s|__ALERTE__|${BASE_DIR}/scripts/alerte.sh|" "${BASE_DIR}/scripts/series-menage.py"
chmod +x "${BASE_DIR}/scripts/series-menage.py"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/series-menage.py"
cat > "${USER_SYSTEMD_DIR}/series-menage.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : ménage des séries automatiques (jamais commencées, plafond de place)
[Service]
Type=oneshot
Nice=10
ExecStart=/usr/bin/python3 -I ${BASE_DIR}/scripts/series-menage.py
EOF
cat > "${USER_SYSTEMD_DIR}/series-menage.timer" <<'EOF'
[Unit]
Description=Ménage des séries automatiques (toutes les 2 h)
[Timer]
OnBootSec=20min
OnUnitActiveSec=2h
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
if [[ "$SERIES_POPULAIRES_MENAGE" == true ]]; then
  minuteries_dl series-menage.timer
else
  user_systemctl disable --now series-menage.timer >/dev/null 2>&1 || true
fi

# Ménage quotidien des torrents : Radarr, Sonarr et Lidarr retirent eux-mêmes leurs torrents finis de partager ; Bindery
# n'a pas cette option (la sienne retirerait le torrent sans aucun partage). Ce ménage retire donc les torrents de livres
# finis de partager (déjà importés dans Calibre-Web), et signale sans y toucher les autres torrents oubliés.
step "Ménage quotidien des torrents (livres finis de partager retirés, torrents oubliés signalés)..."
cat > "${BASE_DIR}/scripts/torrents-menage.sh" <<'TORRENTSSCRIPT'
#!/usr/bin/env bash
# Généré par __SCRIPT__ : ménage quotidien de qBittorrent (lancé par torrents-menage.timer, en __USER__).
# Journal (en root) : journalctl _SYSTEMD_USER_UNIT=torrents-menage.service
set -uo pipefail
log() { echo "[torrents-menage] $*"; }
ip=$(podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' gluetun 2>/dev/null)
[[ -n "$ip" ]] || { log "Gluetun introuvable : ménage reporté."; exit 0; }
QB="http://${ip}:8080/api/v2"
qb() { podman unshare --rootless-netns curl -sf -m 30 "$@"; }
list=$(qb "${QB}/torrents/info") || { log "qBittorrent injoignable : ménage reporté."; exit 0; }
fini='(.state == "pausedUP" or .state == "stoppedUP")'   # fini de partager (ratio 1 ou 7 jours atteint)
# 1. Livres finis de partager : retirés avec leur copie dans downloads/ (le livre est déjà dans la bibliothèque Calibre).
# Seulement s'ils ont vraiment atteint la règle (ratio 1 ou 7 jours) : un torrent mis en pause à la main juste après le
# téléchargement, peut-être pas encore importé, est gardé.
livre="(.category == \"books\" and ${fini} and ((.ratio // 0) >= 1 or ((.completion_on // 0) > 0 and .completion_on < $(( $(date +%s) - 7 * 86400 )))))"
hashes=$(jq -r "[.[] | select(${livre}) | .hash] | join(\"|\")" <<<"$list")
if [[ -n "$hashes" ]]; then
  jq -r ".[] | select(${livre}) | \"retiré (livre) : \(.name), ratio \(.ratio * 100 | floor / 100)\"" <<<"$list" | while IFS= read -r l; do log "$l"; done
  qb -o /dev/null --data "hashes=${hashes}&deleteFiles=true" "${QB}/torrents/delete" || log "retrait des livres refusé par qBittorrent."
fi
# 2. Signalement : torrents finis de partager depuis plus de 14 jours et toujours là (import raté, ajout à la main) — non touchés
lim=$(( $(date +%s) - 14 * 86400 ))
old=$(jq -r --argjson lim "$lim" ".[] | select((.category | IN(\"books\", \"cross-seed\", \"freeleech\") | not) and ${fini} and (.completion_on // 0) > 0 and .completion_on < \$lim)
  | \"\(.name) [\(if (.category // \"\") == \"\" then \"sans catégorie\" else .category end)], ratio \(.ratio * 100 | floor / 100)\"" <<<"$list")
if [[ -n "$old" ]]; then
  log "À vérifier à la main dans qBittorrent (finis de partager depuis plus de 14 jours, non retirés) :"
  while IFS= read -r l; do log "  - $l"; done <<<"$old"
fi
log "Terminé : $(jq 'length' <<<"$list") torrent(s) avant ménage, $(jq "[.[] | select(${fini})] | length" <<<"$list") fini(s) de partager, $(du -sh __DL__ 2>/dev/null | cut -f1) dans downloads."
TORRENTSSCRIPT
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|g; s|__DL__|${MEDIA_ROOT}/downloads|" "${BASE_DIR}/scripts/torrents-menage.sh"
chmod +x "${BASE_DIR}/scripts/torrents-menage.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/torrents-menage.sh"
cat > "${USER_SYSTEMD_DIR}/torrents-menage.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : ménage quotidien des torrents (livres finis de partager, torrents oubliés)
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/torrents-menage.sh
EOF
cat > "${USER_SYSTEMD_DIR}/torrents-menage.timer" <<'EOF'
[Unit]
Description=Ménage quotidien des torrents
[Timer]
OnCalendar=*-*-* 06:15
RandomizedDelaySec=15min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl torrents-menage.timer

# Partage et ratio (trackers privés, voir CONFIG) : toutes les 15 min, chaque torrent privé fini reste en partage sans
# limite et démarré de force (pas de file d'attente) pendant PARTAGE_PRIVE_JOURS, puis jusqu'au ratio visé ou
# PARTAGE_PRIVE_JOURS_MAX (Radarr/Sonarr/Lidarr le retirent quand il s'arrête). Torrents du partage croisé et torrents
# gratuits (catégories cross-seed et freeleech) : retirés avec leurs fichiers une fois arrêtés. autobrr mis en pause
# quand les torrents gratuits atteignent leur place (FREELEECH_GO) ou que le disque approche du seuil du ménage.
step "Partage et ratio des trackers privés (${PARTAGE_PRIVE_JOURS} jours minimum, puis $( (( PARTAGE_PRIVE_JOURS_MAX == 0 )) && echo "sans fin tant que le fichier est dans la bibliothèque" || echo "ratio ${PARTAGE_PRIVE_RATIO} ou ${PARTAGE_PRIVE_JOURS_MAX} jours")$( (( PARTAGE_ARCHIVE_GO > 0 )) && echo ", réserve d'archive ${PARTAGE_ARCHIVE_GO} Go") ; politique « ${PARTAGE_PROFIL} »$([[ "$PARTAGE_PROFIL" == auto ]] && echo " → ${PARTAGE_PALIER}"), disques ${PARTAGE_DISQUES_GO} Go)..."
cat "${SCRIPT_DIR}/outils/scripts/partage-ratio.sh" > "${BASE_DIR}/scripts/partage-ratio.sh"
cat "${SCRIPT_DIR}/outils/scripts/c411-varie.py" > "${BASE_DIR}/scripts/c411-varie.py"   # lancé par partage-ratio (point 4 bis)
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|__BASE__|${BASE_DIR}|g" "${BASE_DIR}/scripts/c411-varie.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/c411-varie.py"
cat "${SCRIPT_DIR}/outils/scripts/telechargements-rangement.py" > "${BASE_DIR}/scripts/telechargements-rangement.py"   # lancé par partage-ratio
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|\"__DL__\"|\"${MEDIA_ROOT}/downloads\"|; s|\"__L__\" == |\"${LANGUE}\" == |" "${BASE_DIR}/scripts/telechargements-rangement.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/telechargements-rangement.py"
cat "${SCRIPT_DIR}/outils/scripts/freeleech-priorite.py" > "${BASE_DIR}/scripts/freeleech-priorite.py"   # lancé par partage-ratio (point 9)
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__ENV__|${ENV_FILE}|; s|\"__BASE__\"|\"${BASE_DIR}\"|; s|__MODE__|${FREELEECH_PRIORITE}|; s|__TURBO__|${TURBO_ACTIF}|" "${BASE_DIR}/scripts/freeleech-priorite.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/freeleech-priorite.py"
# Clé API de C411 pour la lecture du compte (point 0 de partage-ratio) : fichier à part, lisible du seul compte des
# applis (jamais dans les arguments d'une commande) ; retirée avec le réglage.
if [[ -n "$C411_API_KEY" ]]; then
  mkdir -p "${BASE_DIR}/debit"; ( umask 077; printf '%s' "$C411_API_KEY" > "${BASE_DIR}/debit/c411.cle.tmp" ) && chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/debit/c411.cle.tmp" \
    && mv -f "${BASE_DIR}/debit/c411.cle.tmp" "${BASE_DIR}/debit/c411.cle"
else
  rm -f "${BASE_DIR}/debit/c411.cle"
fi
# Compte TorrentLeech (le site n'a pas d'API : page du profil lue 4 fois par jour) : même rangement, lancé par partage-ratio
cat "${SCRIPT_DIR}/outils/scripts/torrentleech-profil.py" > "${BASE_DIR}/scripts/torrentleech-profil.py"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__BASE__|${BASE_DIR}|g" "${BASE_DIR}/scripts/torrentleech-profil.py"
chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/torrentleech-profil.py"
if [[ -n "$TRACKER_TORRENTLEECH" && -n "$TRACKER_TORRENTLEECH_MDP" ]]; then
  mkdir -p "${BASE_DIR}/debit"; ( umask 077; TL_I="$TRACKER_TORRENTLEECH" TL_M="$TRACKER_TORRENTLEECH_MDP" TL_J="$TRACKER_TORRENTLEECH_2FA" TL_C="$TORRENTLEECH_CADEAUX" \
      jq -nc '{identifiant: env.TL_I, mdp: env.TL_M, jeton: env.TL_J, cadeaux: (env.TL_C == "true")}' > "${BASE_DIR}/debit/torrentleech.cle.tmp" ) \
    && chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/debit/torrentleech.cle.tmp" && mv -f "${BASE_DIR}/debit/torrentleech.cle.tmp" "${BASE_DIR}/debit/torrentleech.cle"
else
  rm -f "${BASE_DIR}/debit/torrentleech.cle" "${BASE_DIR}/debit/torrentleech.session" "${BASE_DIR}/reglages/torrentleech-profil.json"
fi
_fl=false; [[ "$FREELEECH_ACTIF" == true ]] && _fl=true
# Trackers au partage sans fin en bibliothèque (regex de morceaux d'adresse) et partage minimum de chaque tracker renseigné
_zen_re=""
while IFS='|' read -r _n _m _j _ _ _b; do
  [[ -n "$_n" ]] && tracker_renseigne "$_n" || continue
  if tracker_permanent "$_n" "$_b"; then
    _zen_re+="${_zen_re:+|}$(sed 's/\./\\\\./g; s/,/|/g' <<<"$_m")"
  fi
done <<<"$TRACKERS_REGLES"
_zen_on=false; [[ -n "$_zen_re" ]] && _zen_on=true
while IFS='|' read -r _n _m _; do
  [[ -n "$_n" ]] || continue   # (un « && » ici ferait échouer toute la chaîne sur une dernière ligne vide)
  printf '%s\t%s\t%s\t%s\n' "$_n" "$_m" "$(( $(tracker_jours "$_n") * 86400 ))" "$(tracker_ratio "$_n")"
done <<<"$TRACKERS_REGLES" \
  | jq -R -s -c 'split("\n") | map(select(length > 0) | split("\t") | {n: (.[0] | sub(" \\(API\\)$"; "")), m: (.[1] | split(",")), s: (.[2] | tonumber), r: (.[3] | tonumber)})' \
  | ecrire_fichier "${BASE_DIR}/scripts/trackers-regles.json"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|g; s|__DL__|${MEDIA_ROOT}/downloads|; s|__ENV__|${ENV_FILE}|; s|__BASE__|${BASE_DIR}|g;
  s|^MIN_J=__MIN__ RATIO=__RATIO__ MAX_J=__MAX__ FL=__FL__ FL_GO=__FLGO__ SEUIL=__SEUIL__$|MIN_J=${PARTAGE_PRIVE_JOURS} RATIO=${PARTAGE_PRIVE_RATIO} MAX_J=${PARTAGE_PRIVE_JOURS_MAX} FL=${_fl} FL_GO=${FREELEECH_GO} SEUIL=${CLEANUP_THRESHOLD_PERCENT}|;
  s|^GARDE=__GARDE__ ABANDON_H=__ABANDON__ REPRISE_H=__REPRISE__ ZEN=__ZEN__$|GARDE=${RATIO_GARDE_ACTIF} ABANDON_H=${RATIO_GARDE_ABANDON_H} REPRISE_H=${RATIO_GARDE_REPRISE_H} ZEN=${_zen_on}|;
  s#^ZEN_RE=\"__ZENRE__\"#ZEN_RE=\"${_zen_re}\"#;
  s|^ARCH_GO=__ARCH__ PRIO=\"__PRIO__\"$|ARCH_GO=${PARTAGE_ARCHIVE_GO} PRIO=\"${PARTAGE_PRIORITAIRES}\"|;
  s|^FL_GARDE=__FLGARDE__|FL_GARDE=${FREELEECH_GARDE}|;
  s|^TURBO=__TURBO__$|TURBO=${TURBO_GRATUITS}|;
  s|^CHASSE=__CHASSE__ CHASSE_FIN=__CHASSE_FIN__$|CHASSE=${CHASSE_DEMANDE_GO} CHASSE_FIN=${CHASSE_FIN}|;
  s|^VARIE=__VARIE__ FL_JOUR=__FLJOUR__ FL_TAILLE=__FLTAILLE__ ADULTE=__ADULTE__|VARIE=${C411_GRATUITS_VARIES} FL_JOUR=${FREELEECH_PAR_JOUR} FL_TAILLE=${FREELEECH_TAILLE_MAX} ADULTE=$([[ "$CONTENU_ADULTE" == partout ]] && echo false || echo true)|" \
  "${BASE_DIR}/scripts/partage-ratio.sh"
chmod +x "${BASE_DIR}/scripts/partage-ratio.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/partage-ratio.sh"
cat > "${USER_SYSTEMD_DIR}/partage-ratio.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : partage et ratio des trackers privés
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/partage-ratio.sh
EOF
cat > "${USER_SYSTEMD_DIR}/partage-ratio.timer" <<'EOF'
[Unit]
Description=Partage et ratio des trackers privés (toutes les 15 min)
[Timer]
OnBootSec=10min
OnUnitActiveSec=15min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl partage-ratio.timer

# Inscriptions des trackers privés (TRACKERS_INSCRIPTIONS) : toutes les 6 heures, lecture de la page d'inscription
# publique de chaque tracker connu. « Ouvert » seulement si le formulaire est là (deux champs de mot de passe) et
# qu'aucune phrase ne dit « fermé » ou « sur invitation » ; sinon fermé, ou inconnu (site injoignable, page illisible).
# Adresses résolues par DNS chiffré (Cloudflare) : les box françaises bloquent certains trackers (C411 → ::1).
# Écrit reglages/inscriptions.json (page Réglages, Le Pont, Homer) ; alerte quand s'ouvre un site sans compte ici.
cat "${SCRIPT_DIR}/outils/scripts/trackers-inscriptions.py" > "${BASE_DIR}/scripts/trackers-inscriptions.py"
_comptes=""; [[ -n "$C411_API_KEY" ]] && _comptes="C411"
while IFS='|' read -r _ _v _; do [[ -n "$_v" && -n "${!_v:-}" ]] && _comptes+=" ${_v#TRACKER_}"; done <<<"$TRACKERS_PRIVES"
_langues="$LANGUE"; [[ "$TRACKERS_AUTRES_LANGUES" == true ]] && _langues="fr en de es it pt-BR"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__BASE__|${BASE_DIR}|g; s|__COMPTES__|${_comptes# }|; s|__LANGUES__|${_langues}|" "${BASE_DIR}/scripts/trackers-inscriptions.py"
chmod 755 "${BASE_DIR}/scripts/trackers-inscriptions.py"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/trackers-inscriptions.py"
cat > "${USER_SYSTEMD_DIR}/trackers-inscriptions.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : inscriptions ouvertes sur les trackers privés
[Service]
Type=oneshot
Nice=10
ExecStart=${BASE_DIR}/scripts/trackers-inscriptions.py
EOF
cat > "${USER_SYSTEMD_DIR}/trackers-inscriptions.timer" <<'EOF'
[Unit]
Description=Inscriptions ouvertes sur les trackers privés (toutes les 6 h)
[Timer]
# (heures fixes : avec OnUnitActiveSec, la minuterie s'arrêtait si le navire redémarrait avant le premier passage)
OnCalendar=*-*-* 00/6:10:00
RandomizedDelaySec=30min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || true
# Clé ajoutée ou retirée : la dernière lecture suit tout de suite, sans attendre le prochain passage
_insc="${BASE_DIR}/reglages/inscriptions.json"
if [[ -s "$_insc" ]] && _insc_t=$(mktemp "${_insc}.XXXXXX") && jq --arg c " ${_comptes# } " '.sites |= map(.id as $i | (($c | contains(" " + $i + " ")) as $a | .compte = $a | if $a then .signaler = false else . end))' "$_insc" > "$_insc_t" 2>/dev/null; then
  chmod 644 "$_insc_t"; chown "${TARGET_USER}:${TARGET_USER}" "$_insc_t"; mv -f "$_insc_t" "$_insc"
elif [[ -n "${_insc_t:-}" ]]; then rm -f "$_insc_t"; fi
if [[ "$TRACKERS_INSCRIPTIONS" == true && "$DL" == true ]]; then
  minuteries_dl trackers-inscriptions.timer
  user_systemctl restart trackers-inscriptions.timer || true   # nouvel horaire pris en compte sur un navire déjà installé
  [[ -s "${BASE_DIR}/reglages/inscriptions.json" ]] || user_systemctl start --no-block trackers-inscriptions.service || true
else
  user_systemctl disable --now trackers-inscriptions.timer >/dev/null 2>&1 || true
  rm -f "${BASE_DIR}/reglages/inscriptions.json"
fi

# Priorité à la maison sur les petites connexions (DEBIT_PRIORITE, voir CONFIG) : mesure du débit Internet (hors VPN,
# c'est la ligne de la box qui compte), puis limites de qBittorrent selon l'heure. Tout passe par l'API de qBittorrent
# (limites globales, 0 = illimité) : rien à régler dans son interface, et une limite posée à la main y est remplacée
# au prochain passage (désactiver avec DEBIT_PRIORITE=false pour régler soi-même).
step "Priorité à la maison sur les petites connexions (débit mesuré, torrents limités aux heures chargées)..."
mkdir -p "${BASE_DIR}/debit"
cat "${SCRIPT_DIR}/outils/scripts/debit-auto.sh" > "${BASE_DIR}/scripts/debit-auto.sh"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__BASE__|${BASE_DIR}|g; s|__MODE__|${DEBIT_PRIORITE,,}|;
  s|__SEUIL_DOWN__|${DEBIT_SEUIL_DESCENTE}|; s|__SEUIL_UP__|${DEBIT_SEUIL_MONTEE}|; s|__CREUSES__|${DEBIT_HEURES_CREUSES}|;
  s|__CH_SEM__|${DEBIT_HEURES_CHARGEES_SEMAINE}|; s|__CH_WE__|${DEBIT_HEURES_CHARGEES_WEEKEND}|;
  s|__PART_CH__|${DEBIT_PART_CHARGEES}|; s|__PART_NO__|${DEBIT_PART_NORMALES}|;
  s|__PALIER__|${QBIT_EFFECTIF}|; s|__QBIT__|${QBIT_VALEURS}|; s|__NUIT__|${QBIT_NUIT_EFFECTIF}|; s|__QBIT_TURBO__|$(qbit_palier turbo)|; s|__TURBO_FIN__|${TURBO_FIN}|" "${BASE_DIR}/scripts/debit-auto.sh"
chmod +x "${BASE_DIR}/scripts/debit-auto.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/debit-auto.sh" "${BASE_DIR}/debit"
cat > "${USER_SYSTEMD_DIR}/debit-auto.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : priorité à la maison sur les petites connexions (limites des torrents selon l'heure)
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/debit-auto.sh
EOF
cat > "${USER_SYSTEMD_DIR}/debit-auto.timer" <<'EOF'
[Unit]
Description=Limites des torrents selon l'heure (toutes les 10 min)
[Timer]
OnCalendar=*:0/10
OnBootSec=3min
Persistent=true
[Install]
WantedBy=timers.target
EOF
cat > "${USER_SYSTEMD_DIR}/debit-auto-mesure.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : mesure hebdomadaire du débit Internet
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/debit-auto.sh mesure
EOF
cat > "${USER_SYSTEMD_DIR}/debit-auto-mesure.timer" <<'EOF'
[Unit]
Description=Mesure hebdomadaire du débit Internet (lundi, heures creuses)
[Timer]
OnCalendar=Mon 03:40
RandomizedDelaySec=10min
Persistent=true
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl debit-auto.timer debit-auto-mesure.timer

# Voisins du VPN : qBittorrent, Prowlarr, FlareSolverr et Bindery n'ont pas de réseau à eux, ils empruntent celui de
# Gluetun (network_mode: container:gluetun). Si Gluetun redémarre seul (plantage, contrôle de santé raté), il repart
# avec un réseau neuf et eux restent accrochés à l'ancien, vide : « Bad Gateway » sur qbittorrent.<domaine>, plus
# aucune recherche ni téléchargement, sans que rien n'apparaisse arrêté. Ce garde-fou compare chaque minute leur
# réseau à celui de Gluetun et redémarre ceux qui sont restés sur le quai.
step "Garde-fou des services branchés sur le VPN (rebranchés si Gluetun redémarre seul)..."
cat "${SCRIPT_DIR}/outils/scripts/vpn-voisins.sh" > "${BASE_DIR}/scripts/vpn-voisins.sh"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__ENV__|${ENV_FILE}|g" "${BASE_DIR}/scripts/vpn-voisins.sh"
chmod +x "${BASE_DIR}/scripts/vpn-voisins.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/vpn-voisins.sh"
cat > "${USER_SYSTEMD_DIR}/vpn-voisins.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : rebranche qBittorrent/Prowlarr/FlareSolverr/Bindery sur le réseau de Gluetun
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/vpn-voisins.sh
EOF
cat > "${USER_SYSTEMD_DIR}/vpn-voisins.timer" <<'EOF'
[Unit]
Description=Services du VPN toujours branchés sur Gluetun (chaque minute)
[Timer]
OnCalendar=*:*:30
OnBootSec=2min
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
minuteries_dl vpn-voisins.timer

# Débit du VPN (VPN_DEBIT_MINI) : un serveur VPN peut être saturé des heures durant (vu un matin à Amsterdam : des
# téléchargements interminables, alors que la ligne et un autre serveur allaient très bien). Toutes les 30 min, ~25 Mo
# sont téléchargés DANS le tunnel ; on y ajoute ce que qBittorrent reçoit au même moment (sinon des torrents qui
# tournent à plein feraient croire à un VPN lent). Trop lent deux fois de suite (à 90 s d'écart) : Gluetun est
# redémarré et tire au sort un autre serveur des régions choisies (coupure d'environ une minute, qBittorrent et les
# autres voisins rebranchés aussitôt). Garde-fous : 2 changements par passage, 2 h de répit ensuite, 6 par jour au plus,
# puis une alerte sur les téléphones (ALERTES_NTFY) si rien n'y fait.
step "Contrôle du débit du VPN (changement de serveur si anormalement lent)..."
cat "${SCRIPT_DIR}/outils/scripts/vpn-debit.sh" > "${BASE_DIR}/scripts/vpn-debit.sh"
sed -i "s|__SCRIPT__|${SCRIPT_NAME}|; s|__USER__|${TARGET_USER}|; s|__BASE__|${BASE_DIR}|g; s|__MINI__|${VPN_DEBIT_MINI}|; s|__PF__|${VPN_PF}|" \
  "${BASE_DIR}/scripts/vpn-debit.sh"
chmod +x "${BASE_DIR}/scripts/vpn-debit.sh"; chown "${TARGET_USER}:${TARGET_USER}" "${BASE_DIR}/scripts/vpn-debit.sh"
cat > "${USER_SYSTEMD_DIR}/vpn-debit.service" <<EOF
[Unit]
Description=${DISPLAY_NAME} : change de serveur VPN si le débit est bas ou la redirection de port en panne
[Service]
Type=oneshot
ExecStart=${BASE_DIR}/scripts/vpn-debit.sh
EOF
cat > "${USER_SYSTEMD_DIR}/vpn-debit.timer" <<'EOF'
[Unit]
Description=Débit du VPN contrôlé (toutes les 30 min)
[Timer]
OnCalendar=*:05/30
OnBootSec=10min
[Install]
WantedBy=timers.target
EOF
chown -R "${TARGET_USER}:${TARGET_USER}" "$USER_SYSTEMD_DIR"
user_systemctl daemon-reload || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
if [[ "$DL" == true ]] && (( VPN_DEBIT_MINI > 0 )); then
  user_systemctl enable --now vpn-debit.timer || warn "commande systemd --user non appliquée (voir message ci-dessus) — non bloquant."
else
  user_systemctl disable --now vpn-debit.timer 2>/dev/null || true
  log "Contrôle du débit du VPN désactivé (VPN_DEBIT_MINI=0)."
fi

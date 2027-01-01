# shellcheck shell=bash
# ArrMada — CONFIG : valeurs par défaut de tous les réglages.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 0. CONFIG — à vérifier/adapter avant exécution
###############################################################################
# ── Langue des préréglages (page Réglages, Modes ; assistant de premier lancement). ArrMada vise d'abord les foyers
# francophones : fr par défaut. en = foyer anglophone : films et séries en audio anglais ou en VO (plus de profil
# « VF »), sous-titres anglais, fiches en anglais (Jellyfin, Seerr, Radarr), applis en anglais, radios, chaînes
# YouTube, auteurs suivis, livres libres (Projet Gutenberg) et sites de recherche anglophones. Les pages d'ArrMada
# (accueil, Réglages, assistant) suivent la langue du navigateur dans les deux cas ; le journal du script reste en
# français. Pays (Seerr, Invidious, fiches Jellyfin) : déduit du fuseau horaire de la machine.
LANGUE="${LANGUE:-fr}"; [[ "$LANGUE" =~ ^(fr|en|de|es|it|pt-BR)$ ]] || LANGUE=fr
# Fuseau horaire : celui de la machine (réglé à l'installation de Debian), Europe/Paris à défaut.
HOTE_TZ=$(timedatectl show -p Timezone --value 2>/dev/null) || HOTE_TZ=""
[[ "$HOTE_TZ" =~ ^[A-Za-z_]+(/[A-Za-z0-9_+-]+){0,2}$ ]] || HOTE_TZ=$(cat /etc/timezone 2>/dev/null) || HOTE_TZ=""
[[ "$HOTE_TZ" =~ ^[A-Za-z_]+(/[A-Za-z0-9_+-]+){0,2}$ && ! "$HOTE_TZ" =~ ^(Etc/)?(UTC|UCT|Universal|Zulu|GMT)$ ]] || HOTE_TZ_UTC=1 HOTE_TZ=$(case "$LANGUE" in en) echo Europe/London ;; de) echo Europe/Berlin ;; es) echo Europe/Madrid ;; it) echo Europe/Rome ;; pt-BR) echo America/Sao_Paulo ;; *) echo Europe/Paris ;; esac)
# Codes de langue : ISO 639-1 (L_ISO2), 639-2/B (L_ISO3 : Jellyfin, Bindery), ids des *Arr (L_ARR : Radarr, L_ARR_S :
# Sonarr ; ils ne diffèrent que pour le portugais du Brésil), nom dans Radarr, code Bazarr. Pays : celui du fuseau horaire.
# L_VL / L_VOST : étiquettes des sorties doublées / sous-titrées dans la langue (formats personnalisés des *Arr ; le
# français a les siens : VF, VFF, VFQ, VOSTFR…). L_ABR : abréviation du nom du profil (« ArrMada DE »).
case "$LANGUE" in
  en) L_ISO2=en L_ISO3=eng L_ARR=1 L_ARR_S=1 L_RADARR_NOM=English L_BAZARR=en
      case "$HOTE_TZ" in
        Europe/London|Europe/Belfast) L_PAYS=GB ;; Europe/Dublin) L_PAYS=IE ;; Australia/*) L_PAYS=AU ;;
        Pacific/Auckland) L_PAYS=NZ ;; America/Toronto|America/Vancouver|America/Edmonton|America/Winnipeg|America/Halifax|America/St_Johns|America/Regina) L_PAYS=CA ;;
        *) L_PAYS=US ;;
      esac ;;
  de) L_ISO2=de L_ISO3=ger L_ARR=4 L_ARR_S=4 L_RADARR_NOM=German L_BAZARR=de L_ABR=DE
      L_VL='\bGERMAN\b|\bDEUTSCH\b|\bGER\b' L_VOST='\b(GERMAN[ ._-]?SUBBED|GER[ ._-]?SUB|SUBBED)\b'
      case "$HOTE_TZ" in Europe/Vienna) L_PAYS=AT ;; Europe/Zurich) L_PAYS=CH ;; Europe/Luxembourg) L_PAYS=LU ;; *) L_PAYS=DE ;; esac ;;
  es) L_ISO2=es L_ISO3=spa L_ARR=3 L_ARR_S=3 L_RADARR_NOM=Spanish L_BAZARR=es L_ABR=ES
      L_VL='\bSPANISH\b|\bCASTELLANO\b|\bESPA(N|Ñ)OL\b|\bLATINO\b|\bSPA\b|\bESP\b' L_VOST='\b(VOSE|SUBTITULAD[OA]|SUBESP)\b'
      case "$HOTE_TZ" in America/Mexico_City|America/Monterrey|America/Cancun|America/Tijuana) L_PAYS=MX ;; America/Argentina/*) L_PAYS=AR ;;
        America/Bogota) L_PAYS=CO ;; America/Santiago) L_PAYS=CL ;; America/Lima) L_PAYS=PE ;; *) L_PAYS=ES ;; esac ;;
  it) L_ISO2=it L_ISO3=ita L_ARR=5 L_ARR_S=5 L_RADARR_NOM=Italian L_BAZARR=it L_ABR=IT
      L_VL='\bITA\b|\bITALIAN[O]?\b' L_VOST='\b(SUB[ ._-]?ITA|SUBITA)\b'
      case "$HOTE_TZ" in Europe/Zurich) L_PAYS=CH ;; *) L_PAYS=IT ;; esac ;;
  pt-BR) L_ISO2=pt L_ISO3=por L_ARR=30 L_ARR_S=33 L_RADARR_NOM="Portuguese (Brazil)" L_BAZARR=pb L_ABR=BR
      L_VL='\bPT[ ._-]?BR\b|\bDUBLADO\b|\bDUAL\b|\bNACIONAL\b|\bPORTUGUESE\b' L_VOST='\b(LEGENDADO|LEG)\b'
      case "$HOTE_TZ" in Europe/Lisbon|Atlantic/Madeira|Atlantic/Azores) L_PAYS=PT ;; *) L_PAYS=BR ;; esac ;;
  *)  L_ISO2=fr L_ISO3=fre L_ARR=2 L_ARR_S=2 L_RADARR_NOM=French L_BAZARR=fr
      case "$HOTE_TZ" in
        Europe/Brussels) L_PAYS=BE ;; Europe/Zurich) L_PAYS=CH ;; Europe/Luxembourg) L_PAYS=LU ;;
        America/Montreal|America/Toronto) L_PAYS=CA ;; *) L_PAYS=FR ;;
      esac ;;
esac
L_LOCALE="${L_ISO2}-${L_PAYS}"
case "$L_LOCALE" in fr-CA) J_CULTURE="fr-CA" ;; fr-*) J_CULTURE="fr" ;; en-US|en-CA) J_CULTURE="en-US" ;; en-*) J_CULTURE="en-GB" ;;
  pt-BR) J_CULTURE="pt-BR" ;; pt-*) J_CULTURE="pt" ;; *) J_CULTURE="$L_ISO2" ;; esac   # langues de Jellyfin
# Variantes de code selon les applis : pt-BR, pt_BR (qBittorrent, Calibre-Web), pt (Navidrome)
L_TIRET=$([[ "$LANGUE" == pt-BR ]] && echo pt-BR || echo "$L_ISO2"); L_SOULIGNE=${L_TIRET/-/_}
# Noms des bibliothèques (Jellyfin, Plex), donnés à leur création ; reconnues ensuite par leur dossier : une
# installation existante garde les siens.
case "$LANGUE" in
  en) BIB_FILMS=Movies BIB_SERIES=Shows BIB_LIBRES="Free movies" BIB_MUSIQUE=Music ;;
  de) BIB_FILMS=Filme BIB_SERIES=Serien BIB_LIBRES="Freie Filme" BIB_MUSIQUE=Musik ;;
  es) BIB_FILMS=Películas BIB_SERIES=Series BIB_LIBRES="Películas libres" BIB_MUSIQUE=Música ;;
  it) BIB_FILMS=Film BIB_SERIES="Serie TV" BIB_LIBRES="Film liberi" BIB_MUSIQUE=Musica ;;
  pt-BR) BIB_FILMS=Filmes BIB_SERIES=Séries BIB_LIBRES="Filmes livres" BIB_MUSIQUE=Música ;;
  *) BIB_FILMS=Films BIB_SERIES=Series BIB_LIBRES="Films libres" BIB_MUSIQUE=Musique ;;
esac
# ── Interrupteurs principaux (surchargeables au lancement, ex. AUTO_DOWNLOAD=false DEMO_MODE=true ./Projet_ArrMada_deploy-stack.sh)
# AUTO_DOWNLOAD : téléchargements automatiques, sans rien demander.
#   true  = blockbusters du moment ajoutés seuls dans Radarr (réglages BLOCKBUSTERS_*) + discographies des artistes
#           suivis par Lidarr (LIDARR_ARTISTS) + livres des auteurs suivis par Bindery (BINDERY_AUTEURS).
#   false = rien n'arrive tout seul : seuls les films/séries demandés dans Seerr (ou ajoutés à la main) sont téléchargés.
#           La liste automatique de Radarr est retirée ; les artistes déjà suivis dans Lidarr restent suivis.
AUTO_DOWNLOAD="${AUTO_DOWNLOAD:-true}"
# DEMO_MODE : jeu de démonstration d'œuvres libres de droit, posé dans les bibliothèques et CONSERVÉ (pour montrer la
#   stack sans rien télécharger d'autre) : films de la Blender Foundation (CC-BY) dans Jellyfin, musique de Kevin MacLeod
#   (CC-BY 4.0) dans Navidrome, classiques français du domaine public (Projet Gutenberg) dans Calibre-Web. ~1,7 Go.
#   Liste modifiable : DEMO_FILMS / DEMO_MUSIQUES / DEMO_LIVRES (section 8z). Relancer avec DEMO_MODE=false les retire
#   (seulement eux : un film ou livre identique ajouté par toi n'est jamais touché).
DEMO_MODE="${DEMO_MODE:-true}"
# CATALOGUE_LIBRE : médiathèque d'œuvres libres de droit, enrichie chaque nuit (catalogue-libre.timer) : films et courts
#   métrages du domaine public (catalogue WikiFlix : Wikidata, vidéos de Wikimedia Commons et Internet Archive) dans la
#   bibliothèque Jellyfin « Films libres », albums Creative Commons (Internet Archive, labels en ligne) dans Navidrome,
#   classiques français du Projet Gutenberg dans Calibre-Web. Les plus connus d'abord, quelques œuvres par nuit, jusqu'à
#   CATALOGUE_LIBRE_GO Go, et jamais au-delà de (CLEANUP_THRESHOLD_PERCENT - 10) % du disque : le catalogue ne pousse
#   jamais le ménage à supprimer les films de la famille. false = plus rien n'est ajouté (déjà là : gardé ; tout retirer :
#   catalogue-libre.py retirer, en user).
CATALOGUE_LIBRE="${CATALOGUE_LIBRE:-true}"
# Par sorte (page Réglages) : une sorte décochée est retirée (films, albums, livres du catalogue), et plus rien n'en vient.
CATALOGUE_FILMS="${CATALOGUE_FILMS:-true}"; CATALOGUE_MUSIQUE="${CATALOGUE_MUSIQUE:-true}"; CATALOGUE_LIVRES="${CATALOGUE_LIVRES:-true}"
# LIGHT_MODE : version légère pour vieux PC (peu de processeur, 4 Go de RAM). Retire les 3 blocs les plus gourmands,
#   ~940 Mo de RAM et ~60 % du processeur consommé en continu (mesuré sur la stack complète) :
#     - Authentik (SSO : authentik-server, authentik-worker, postgresql, authentik-redis), remplacé par l'identification
#       intégrée à Traefik (fenêtre « identifiant / mot de passe » du navigateur : admin + le même mot de passe, une fois
#       par adresse, à enregistrer dans le navigateur). Toutes les pages d'administration restent protégées ;
#     - Invidious (YouTube sans pub : invidious, invidious-companion, invidious-db) ; MeTube reste disponible ;
#     - Uptime Kuma (l'accueil Homer affiche déjà l'état de chaque service, rafraîchi chaque minute).
#   Seerr, Calibre-Web, Bindery et tout le reste sont gardés.
#   auto (défaut) = léger si la machine a moins de ~5,5 Go de RAM (une machine « 4 Go »), complet sinon (6 Go et plus).
#   true / false = forcé. Passer de l'un à l'autre est possible à tout moment (relancer le script) : les données des
#   services retirés sont gardées sur le disque et retrouvées si on revient à la version complète.
# TELECHARGEMENTS : téléchargements d'œuvres protégées par le droit d'auteur (torrents). Cumulable avec CATALOGUE_LIBRE
#   (les deux à la fois = la stack complète). true = VPN (Gluetun), qBittorrent, Prowlarr, FlareSolverr, Radarr,
#   Sonarr, Lidarr, Bindery, Seerr et Bazarr ; le VPN est alors OBLIGATOIRE. false = rien de tout cela, ni VPN : Jellyfin,
#   Navidrome, Calibre-Web, YouTube et le reste gardés, nourris par vos propres fichiers et le catalogue libre (qui ne
#   passe pas par le VPN : sites légaux). Données des services retirés gardées sur le disque. ⚖️ Voir l'avertissement.
#   Défaut : false (œuvres libres seules) sur une machine neuve ; un navire déjà installé garde sa valeur en vigueur
#   (true avant ce changement de défaut, quand la clé n'était écrite nulle part).
if [[ -z "${TELECHARGEMENTS:-}" ]]; then
  TELECHARGEMENTS=$(sed -n 's/^TELECHARGEMENTS=//p' /etc/arrmada/reglages-en-vigueur.conf 2>/dev/null | tail -n1 || true)   # fichier absent (machine neuve) : sed rend 2, pipefail l'arrêterait
  [[ -z "$TELECHARGEMENTS" && -e /etc/arrmada/reglages-en-vigueur.conf ]] && TELECHARGEMENTS=true
fi
TELECHARGEMENTS="${TELECHARGEMENTS:-false}"
[[ "$TELECHARGEMENTS" == true ]] && DL=true || DL=false
# Passe-Cloudflare de Prowlarr : auto (défaut : byparr en version légère, flaresolverr sinon), flaresolverr ou byparr. Mesuré le 30/11/2026 sur 9 sites, 2 tours :
# FlareSolverr 18/18 en ~47 s ; Byparr 16/18 (TorrentByte refusé à chaque fois), ~25 s, ~120 Mo au repos au lieu de
# ~530. Même interface, même conteneur « flaresolverr » (port 8191) : seule l'image change.
PASSE_CLOUDFLARE="${PASSE_CLOUDFLARE:-auto}"
[[ "$PASSE_CLOUDFLARE" =~ ^(auto|byparr|flaresolverr)$ ]] || PASSE_CLOUDFLARE=auto
DL_SANS="gluetun qbittorrent prowlarr flaresolverr radarr sonarr lidarr bindery bazarr seerr crossseed autobrr"   # retirés sans téléchargements
LIGHT_MODE="${LIGHT_MODE:-auto}"
case "${LIGHT_MODE,,}" in
  true)  LIGHT=true ;;
  false) LIGHT=false ;;
  *)     _mem_kb=$(awk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null) || _mem_kb=0
         if (( ${_mem_kb:-0} > 0 && _mem_kb < 5500000 )); then LIGHT=true; else LIGHT=false; fi ;;
esac
# Outil réellement installé (PASSE_CLOUDFLARE garde « auto » pour la page Réglages) : en version légère, Byparr
# épargne ~400 Mo de mémoire, au prix de quelques sites qui lui résistent.
PASSE_CF=$PASSE_CLOUDFLARE
[[ "$PASSE_CF" == auto ]] && { [[ "$LIGHT" == true ]] && PASSE_CF=byparr || PASSE_CF=flaresolverr; }
# Transcodage de Jellyfin en mémoire vive (JELLYFIN_TRANSCODE_RAM) : auto (défaut, taille selon la mémoire), false
# (sur le disque). Les morceaux de vidéo convertis à la volée sont jetables : en RAM, le disque ne les écrit plus.
JELLYFIN_TRANSCODE_RAM="${JELLYFIN_TRANSCODE_RAM:-auto}"
[[ "$JELLYFIN_TRANSCODE_RAM" =~ ^(auto|false)$ ]] || JELLYFIN_TRANSCODE_RAM=auto
LIGHT_SANS="authentik-server authentik-worker postgresql authentik-redis invidious invidious-companion invidious-db uptimekuma"   # conteneurs retirés en version légère
# AUDIOMUSE : analyse sonore de la musique (AudioMuse-AI). Chaque nuit, chaque nouveau morceau est « écouté » pour en
#   tirer son empreinte sonore : dans Navidrome, « Mix instantané » de morceaux qui sonnent pareil (plugin audiomuseai),
#   playlists par ambiance chaque semaine, recherche en texte libre (« piano calme ») sur http://audiomuse.<domaine>.
#   Gourmand : auto (défaut) = installé seulement si la machine en a les moyens : processeur avec AVX2, 4 cœurs ou plus,
#   12 Go de mémoire ou plus (8 pour l'analyse, le reste pour la stack), version complète. true = forcé (image
#   « noavx2 », expérimentale, sur un processeur sans AVX2) ; false = jamais. Données gardées si on le retire.
AUDIOMUSE="${AUDIOMUSE:-auto}"
_am_avx2=false; grep -qw avx2 /proc/cpuinfo 2>/dev/null && _am_avx2=true
_am_mem_kb=$(awk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null) || _am_mem_kb=0
_am_coeurs=$(nproc 2>/dev/null || echo 1)
case "${AUDIOMUSE,,}" in
  true)  AUDIOMUSE_ACTIF=true;  AUDIOMUSE_RAISON="forcé (AUDIOMUSE=true)" ;;
  false) AUDIOMUSE_ACTIF=false; AUDIOMUSE_RAISON="désactivé (AUDIOMUSE=false)" ;;
  *)     _am_manque=()
         [[ "$_am_avx2" == true ]] || _am_manque+=("processeur sans AVX2")
         (( ${_am_mem_kb:-0} >= 11500000 )) || _am_manque+=("$(( ${_am_mem_kb:-0} / 1000000 )) Go de mémoire sur 12")
         (( _am_coeurs >= 4 )) || _am_manque+=("${_am_coeurs} cœurs sur 4")
         [[ "$LIGHT" != true ]] || _am_manque+=("version légère")
         if (( ${#_am_manque[@]} == 0 )); then AUDIOMUSE_ACTIF=true; AUDIOMUSE_RAISON="machine assez puissante"
         else AUDIOMUSE_ACTIF=false; AUDIOMUSE_RAISON="machine trop juste : $(IFS=,; echo "${_am_manque[*]}" | sed 's/,/, /g')"; fi ;;
esac
AUDIOMUSE_IMAGE="ghcr.io/neptunehub/audiomuse-ai:$( [[ "$_am_avx2" == true ]] && echo latest || echo latest-noavx2 )"
# Agents de Navidrome (biographies, images, artistes proches), dans l'ordre : AudioMuse-AI en tête quand il est là
# (premier agent qui sait trouver des morceaux qui sonnent pareil), puis Apple Music (biographies en français).
ND_AGENTS="$( [[ "$AUDIOMUSE_ACTIF" == true ]] && echo "audiomuseai," || true )apple-music,deezer,lastfm,listenbrainz"
# DEBIT_PRIORITE : priorité à la navigation de la maison sur les petites connexions Internet. Le débit de la connexion est
#   mesuré tout seul (chaque lundi vers 3 h 40, téléchargements bridés pendant les ~20 s de la mesure) ; si elle est
#   « petite » (moins de DEBIT_SEUIL_DESCENTE ou DEBIT_SEUIL_MONTEE), les torrents ne prennent qu'une part de la ligne
#   aux heures où la maison s'en sert, et ont tout aux heures creuses (vérifié toutes les 10 min) :
#     heures creuses (DEBIT_HEURES_CREUSES)       : vannes ouvertes (descente illimitée, montée à 90 % pour que la ligne
#                                                   reste réactive : une montée saturée ralentit aussi la descente) ;
#     heures chargées (soirées, journée le week-end) : DEBIT_PART_CHARGEES % de la ligne ;
#     le reste du temps                          : DEBIT_PART_NORMALES % de la ligne.
#   auto (défaut) = seulement si la connexion est petite (ADSL, 4G, petite fibre) ; true = toujours ; false = jamais.
#   Plages d'heures « début-fin », fin exclue, passage de minuit possible (ex. 23-7).
DEBIT_PRIORITE="${DEBIT_PRIORITE:-auto}"; [[ "$DEBIT_PRIORITE" =~ ^(auto|true|false)$ ]] || DEBIT_PRIORITE=auto
DEBIT_SEUIL_DESCENTE="${DEBIT_SEUIL_DESCENTE:-50}" # Mb/s : en dessous, connexion « petite »
DEBIT_SEUIL_MONTEE="${DEBIT_SEUIL_MONTEE:-10}" # Mb/s : idem pour la montée (souvent le vrai goulot : ADSL, 4G)
DEBIT_HEURES_CREUSES="${DEBIT_HEURES_CREUSES:-1-8}"
DEBIT_HEURES_CHARGEES_SEMAINE="${DEBIT_HEURES_CHARGEES_SEMAINE:-18-24}"
DEBIT_HEURES_CHARGEES_WEEKEND="${DEBIT_HEURES_CHARGEES_WEEKEND:-9-24}"
DEBIT_PART_CHARGEES="${DEBIT_PART_CHARGEES:-25}" # % de la ligne laissé aux torrents aux heures chargées
DEBIT_PART_NORMALES="${DEBIT_PART_NORMALES:-50}" # % le reste de la journée
# SERIES_VO_SECOURS : une série demandée (Seerr, Sonarr) qui n'a encore AUCUN épisode en VF au bout de SERIES_VO_JOURS
#   jours passe sur le profil « ${ARR_PROFILE_NAME/ VF/} VO » : VO acceptée (VOSTFR préférée), sous-titres français
#   cherchés par Bazarr, et la VF toujours préférée : quand elle sort, elle remplace la VO d'elle-même. Certaines séries
#   mettent des années à être doublées : plutôt qu'une demande en attente indéfinie. Tâche series-vo (chaque matin).
#   Ajoute Bazarr (~200 Mo de RAM), réglé sur le français « normal » (SDH seulement en mode sourds et malentendants).
SERIES_VO_SECOURS="${SERIES_VO_SECOURS:-true}"
SERIES_VO_JOURS="${SERIES_VO_JOURS:-21}"
# SOURDS_MALENTENDANTS : mode sourds et malentendants. Ajoute Bazarr (~200 Mo de RAM), qui cherche tout seul un
#   sous-titre FRANÇAIS pour chaque film et épisode : de préférence un sous-titre SDH (« pour sourds et malentendants » :
#   dialogues + bruits, musique, qui parle), sinon un sous-titre français normal, en continuant quelques jours à
#   chercher le SDH. Sources sans compte : sous-titres.eu, YIFY (films), Gestdown/Addic7ed et TVsubtitles (séries),
#   plus les pistes déjà présentes dans le fichier (fréquent dans les versions MULTi). Les SDH français se trouvent
#   surtout sur OpenSubtitles : renseigner un compte gratuit (opensubtitles.com) ci-dessous en élargit beaucoup le choix.
#   Dans Jellyfin, les profils de SOURDS_PROFILS_JELLYFIN affichent les sous-titres français tout le temps (même en VF).
#   Gardé en version légère (LIGHT_MODE) : c'est un besoin, pas un confort.
SOURDS_MALENTENDANTS="${SOURDS_MALENTENDANTS:-false}"
SOURDS_PROFILS_JELLYFIN="${SOURDS_PROFILS_JELLYFIN-}" # profils Jellyfin concernés, séparés par des espaces ; vide = tous (JELLYFIN_PROFILES et admin)
# Compte gratuit opensubtitles.COM (pas .org : Bazarr ne gère plus l'ancien site) ; meilleure source de SDH français,
# 20 sous-titres par jour. Vide = sans compte. Une clé d'API ne remplace pas le mot de passe : elle identifie le
# logiciel (Bazarr a la sienne), pas le compte. Mot de passe entre guillemets simples : $ ; # ) pris tels quels.
OPENSUBTITLES_USER="${OPENSUBTITLES_USER-}"
OPENSUBTITLES_PASSWORD="${OPENSUBTITLES_PASSWORD-}"
# WHISPER : sous-titres écrits par le serveur lui-même (Whisper, reconnaissance de la parole), en DERNIER recours du
#   mode sourds et malentendants : quand aucun site n'a de sous-titre pour un film ou un épisode, Bazarr fait « écouter »
#   ses dialogues à Whisper, qui en écrit le texte dans leur langue (un film en VF : sous-titre français ; Whisper ne
#   traduit que vers l'anglais). Calcul long sur processeur : de l'ordre de la durée du film avec « small » sur 4 cœurs
#   récents, plusieurs fois plus sur une vieille machine. Bridé (cœurs limités, priorité basse) : Jellyfin passe avant.
#   auto (défaut) = seulement en mode sourds et malentendants, et si la machine en a les moyens : AVX2, 4 cœurs ou
#   plus, 12 Go de mémoire (16 avec l'analyse sonore AudioMuse), version complète. true = toujours (avec Bazarr) ;
#   false = jamais. Modèle (WHISPER_MODELE) : auto = medium avec 8 cœurs et 16 Go, sinon small ; téléchargé une fois
#   (0,5 à 1,5 Go, huggingface.co), puis tout se fait sur la machine : aucun son ne sort de la maison.
WHISPER="${WHISPER:-auto}"
WHISPER_MODELE="${WHISPER_MODELE:-auto}"

# Nom de la machine = hostname de Debian : un navire de la flotte ci-dessous (blackpearl, executor, jollyroger01…),
# numéro facultatif, ou n'importe quel autre nom. Sert de base à tout ce qui est propre à cette machine : domaine
# *.blackpearl.home, blackpearl.local, Tailscale… Pour renommer une machine déjà installée :
#   hostnamectl set-hostname blackpearl02   puis relancer ce script : il suit le nouveau nom partout (doc 4.9).
# Noms de la flotte : nom technique|nom affiché|à qui il appartient|thème (icône de l'assistant et de la page Réglages :
# pirate, peterpan, starwars, albator, reel = navire qui a vraiment existé). Le français a ses propres noms (Albator pilote
# l'Atlantis en France, l'Arcadia ailleurs) ; les autres langues prennent la liste internationale. Numéro facultatif
# (blackpearl, blackpearl02 → « Black Pearl 02 »). Mêmes listes : clé USB (usb/fabriquer-cle.sh), Proxmox
# (proxmox/arrmada-vm.sh) et assistant de premier lancement.
NAVIRES_FR=(
  "jollyroger|Jolly Roger|Peter Pan : le navire du capitaine Crochet|peterpan"
  "blackpearl|Black Pearl|Pirates des Caraïbes : Jack Sparrow|pirate"
  "hollandaisvolant|Hollandais volant|Pirates des Caraïbes : Davy Jones|pirate"
  "queenannesrevenge|Queen Anne's Revenge|le vrai navire de Barbe Noire (1717), repris dans Pirates des Caraïbes|pirate"
  "executor|Executor|Star Wars : Dark Vador, Super Destroyer stellaire|starwars"
  "devastator|Devastator|Star Wars : Dark Vador, Destroyer stellaire|starwars"
  "atlantis|Atlantis|Albator|albator"
  "belem|Belem|trois-mâts français de 1896, il navigue toujours|reel"
  "hermione|Hermione|la frégate de La Fayette, réplique qui navigue|reel"
)
NAVIRES_EN=(
  "jollyroger|Jolly Roger|Peter Pan: Captain Hook's ship|peterpan"
  "blackpearl|Black Pearl|Pirates of the Caribbean: Jack Sparrow|pirate"
  "flyingdutchman|Flying Dutchman|Pirates of the Caribbean: Davy Jones|pirate"
  "queenannesrevenge|Queen Anne's Revenge|Blackbeard's real ship (1717), also in Pirates of the Caribbean|pirate"
  "executor|Executor|Star Wars: Darth Vader, Super Star Destroyer|starwars"
  "devastator|Devastator|Star Wars: Darth Vader, Star Destroyer|starwars"
  "arcadia|Arcadia|Captain Harlock|albator"
  "belem|Belem|French three-master from 1896, still sailing|reel"
  "hermione|Hermione|Lafayette's frigate, a sailing replica|reel"
)
# Nom choisi sur la page Réglages (NAVIRE) : la machine est renommée ici, avant tout le reste (qui suit le nouveau nom
# partout, comme après un « hostnamectl set-hostname »), puis la demande est retirée des réglages : un renommage fait
# plus tard au terminal n'est jamais défait par un vieux NAVIRE.
NAVIRE_RENOMME=""
if [[ -n "${NAVIRE:-}" && $EUID -eq 0 ]]; then
  _avant=$(hostname -s 2>/dev/null)
  if [[ "$NAVIRE" =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ && ! "$NAVIRE" =~ ^(localhost|debian|arrmada|ubuntu)$ && "$NAVIRE" != "$_avant" ]] \
     && command -v hostnamectl >/dev/null 2>&1 && hostnamectl set-hostname "$NAVIRE" 2>/dev/null; then
    rm -f /etc/arrmada/navire-tire; NAVIRE_RENOMME="${_avant} → ${NAVIRE}"
    systemctl try-restart avahi-daemon 2>/dev/null || true
    /sbin/agetty --reload 2>/dev/null || true
  fi
  sed -i '/^NAVIRE=/d' "$REGLAGES_CONF" 2>/dev/null || true
fi
NAVIRE=""
# Nom générique (Debian installé sans nom, image de VM ou de Proxmox « arrmada ») : un navire de la flotte, tiré au
# sort dans la langue choisie ; l'assistant de premier lancement le montre, modifiable (/etc/arrmada/navire-tire).
case "$(hostname -s 2>/dev/null)" in
  ""|localhost|debian|arrmada|ubuntu)
    if [[ $EUID -eq 0 ]] && command -v hostnamectl >/dev/null 2>&1; then
      if [[ "$LANGUE" == fr ]]; then _l=("${NAVIRES_FR[@]}"); else _l=("${NAVIRES_EN[@]}"); fi
      _n="${_l[RANDOM % ${#_l[@]}]%%|*}"
      if hostnamectl set-hostname "$_n" 2>/dev/null; then
        mkdir -p /etc/arrmada; printf '%s\n' "$_n" > /etc/arrmada/navire-tire
        systemctl try-restart avahi-daemon 2>/dev/null || true
        /sbin/agetty --reload 2>/dev/null || true   # écran du serveur : http://<nouveau nom>.local
      fi
    fi ;;
esac
NODE_NAME="$(hostname -s)"
PROJECT_NAME="ArrMada"                  # nom du projet, affiché avec le nom du navire (Homer, Jellyfin, Authentik, services systemd)
# Nom affiché : celui de la flotte (+ numéro s'il y en a un), sinon le nom de la machine tel quel.
_node_base="${NODE_NAME%"${NODE_NAME##*[!0-9]}"}"; _node_num="${NODE_NAME#"$_node_base"}"; _node_base="${_node_base%-}"
NAVIRE_NOM="${NODE_NAME^}"; NAVIRE_REF=""   # hors flotte : majuscule en tête (monserveur → Monserveur) ; ex. « Black Pearl 02 » et « Pirates des Caraïbes : Jack Sparrow »
if [[ "$LANGUE" == fr ]]; then _l=("${NAVIRES_FR[@]}" "${NAVIRES_EN[@]}"); else _l=("${NAVIRES_EN[@]}" "${NAVIRES_FR[@]}"); fi
for _x in "${_l[@]}"; do
  [[ "${_x%%|*}" == "$_node_base" ]] || continue
  _y="${_x#*|}"; NAVIRE_NOM="${_y%%|*}${_node_num:+ $_node_num}"; NAVIRE_REF="${_y#*|}"; NAVIRE_REF="${NAVIRE_REF%%|*}"; break
done
unset _l _x _y _n
DISPLAY_NAME="${PROJECT_NAME} - ${NAVIRE_NOM}"          # ex. "ArrMada - Jolly Roger 01" (« ArrMada project - … » jusqu'au 2026-12-14)
# Compte qui fait tourner les services : par défaut le premier compte créé à l'installation de Debian (n° 1000).
TARGET_USER="${TARGET_USER:-$(getent passwd 1000 | cut -d: -f1)}"; TARGET_USER="${TARGET_USER:-user}"
TARGET_UID="$(id -u "$TARGET_USER" 2>/dev/null || echo 1000)"
BASE_DIR="/srv/containers"
MEDIA_ROOT="/srv/media"                 # films/séries/musique/livres/downloads
# Dossier réseau « Livres » (Samba) : \\<machine>.local\Livres depuis Windows, smb://<machine>.local/Livres depuis
#   un Mac ou Linux, identifiant admin + mot de passe d'administration. C'est le dossier import-livres : tout livre
#   glissé dedans est importé seul dans Calibre-Web (CWA), même un dossier entier. Réservé au réseau local et à
#   Tailscale. À la même adresse, « Bibliothèque » (lecture seule) : tous les livres rangés par genre puis par auteur
#   (dossier livres-par-genre). false = partages arrêtés (Samba reste installé, éteint).
PARTAGE_LIVRES="${PARTAGE_LIVRES:-true}"
# Dossier réseau « Musique » (Samba, lecture seule) : \\<machine>.local\Musique, identifiant famille, mot de passe famille
#   (simple, comme les comptes Navidrome : réservé au réseau local et à Tailscale, rien ne peut y être effacé). Pour lire
#   toute la musique dans VLC sans passer par Navidrome (page « Installer sur cet appareil » de l'Aide).
PARTAGE_MUSIQUE="${PARTAGE_MUSIQUE:-true}"
# Bibliothèque déjà rangée sur un NAS (Synology, TrueNAS, Freebox, partage Windows…) : chaque dossier renseigné est
#   monté en LECTURE SEULE (le script ne peut rien y écrire ni supprimer, le ménage automatique non plus) et ajouté :
#     NAS_FILMS   -> bibliothèque Films de Jellyfin      (monté sur ${MEDIA_ROOT}/nas/films)
#     NAS_SERIES  -> bibliothèque Séries de Jellyfin     (${MEDIA_ROOT}/nas/series ; un dossier par série)
#     NAS_MUSIQUE -> Navidrome (et Jellyfin si JELLYFIN_MUSIC) : ${MEDIA_ROOT}/musique/NAS
#     NAS_LIVRES  -> livres COPIÉS dans Calibre-Web (sa base ne supporte pas d'être sur le réseau) : tout le dossier une
#                    fois, puis les nouveautés toutes les 10 min ; les originaux restent sur le NAS.
#   Format : //nas.local/partage/dossier (SMB, le plus courant), nas.local:/volume1/dossier (NFS) ou
#   sftp://nas.local/volume1/dossier (SFTP par SSH, chiffré ; port facultatif : sftp://nas.local:2222/…). Vide = rien.
#   SFTP : NAS_UTILISATEUR obligatoire ; NAS_MOT_DE_PASSE, ou à défaut la clé SSH du serveur (/etc/arrmada/nas_ssh_ed25519.pub,
#   affichée par « arrmada-nas etat ») à ajouter aux clés autorisées de ce compte sur le NAS.
#   NAS_UTILISATEUR / NAS_MOT_DE_PASSE : compte SMB du NAS qui peut LIRE ces dossiers (vide = invité ; inutile en NFS).
#   NAS éteint ou absent : les médias du NAS disparaissent simplement des applis (rien n'est effacé, ni les « déjà vu »),
#   puis reviennent seuls dans les 10 min qui suivent son retour (arrmada-nas.timer). Les téléchargements, eux,
#   continuent d'arriver sur le disque de la machine (MEDIA_ROOT).
NAS_FILMS="${NAS_FILMS-}"
NAS_SERIES="${NAS_SERIES-}"
NAS_MUSIQUE="${NAS_MUSIQUE-}"
NAS_LIVRES="${NAS_LIVRES-}"
NAS_UTILISATEUR="${NAS_UTILISATEUR-}"
NAS_MOT_DE_PASSE="${NAS_MOT_DE_PASSE-}"
# Plus de place sans changer le disque du serveur : disques USB et dossier d'appoint d'un NAS, réunis au disque du
#   serveur par mergerfs sur ${MEDIA_ROOT}. Les applis ne voient qu'un seul dossier (mêmes chemins qu'avant), de la
#   taille de tous les disques ; films/, series/, musique/ de chaque disque sont fusionnés. Outil : arrmada-stockage.
#   STOCKAGE_USB=true : tout disque dur ou SSD USB (jamais une clé USB) qui porte un dossier ArrMada à sa racine (ext4 conseillé ; exFAT et NTFS
#     acceptés, FAT32 non : 4 Go max par fichier) est adopté dès son branchement, à chaud. Un disque sans ce dossier
#     n'est jamais touché. Débrancher : « Éjecter » sur la page Réglages, ou arrmada-stockage ejecter NOM (torrents
#     du disque mis à l'arrêt, puis repris à son retour ; refusé tant qu'un film y est en lecture).
#   STOCKAGE_NAS : dossier DÉDIÉ d'un NAS, en lecture ET écriture (//nas/partage/ArrMada ou nas:/volume1/arrmada),
#     avec le compte STOCKAGE_NAS_UTILISATEUR / STOCKAGE_NAS_MOT_DE_PASSE (partage réservé à un compte qui a le droit
#     d'y écrire), ou à défaut NAS_UTILISATEUR / NAS_MOT_DE_PASSE, ou l'accès invité. Injoignable : retiré du pool en
#     2 min au plus, revient tout seul. Compte changé : remonté avec le nouveau compte au passage suivant (2 min).
#   STOCKAGE_PRIORITE : où vont les nouveaux fichiers. interne = disque du serveur d'abord, puis disques ajoutés (autres disques internes, USB), puis NAS ;
#     usb = disques ajoutés d'abord, puis NAS, puis serveur ; nas = NAS, disques ajoutés, serveur ; equilibre = le plus de place libre.
#   STOCKAGE_MARGE : Go gardés libres sur chaque disque avant de passer au suivant.
#   Rien de branché ni de réglé : rien ne change (pas de pool, disque du serveur seul).
STOCKAGE_USB="${STOCKAGE_USB:-true}"
#   STOCKAGE_DISQUES_INTERNES=true : les autres disques internes de la machine, autant qu'il y en a (2e disque d'un
#     serveur loué, disque ajouté dans le PC), rejoignent la bibliothèque à chaque passage du script. Un disque VIDE
#     (aucune partition, aucune trace de système de fichiers ni de RAID) est préparé tout seul (ext4) ; une partition
#     vide, ou qui porte un dossier ArrMada à sa racine, est ajoutée sans être effacée. Un disque qui contient autre
#     chose n'est JAMAIS touché : signalé au bilan, il s'efface puis s'ajoute par « arrmada-stockage initialiser /dev/sdX »
#     (confirmation à taper). false = les disques internes ne sont jamais regardés.
STOCKAGE_DISQUES_INTERNES="${STOCKAGE_DISQUES_INTERNES:-true}"
STOCKAGE_NAS="${STOCKAGE_NAS-}"
STOCKAGE_NAS_UTILISATEUR="${STOCKAGE_NAS_UTILISATEUR-}"
STOCKAGE_NAS_MOT_DE_PASSE="${STOCKAGE_NAS_MOT_DE_PASSE-}"
STOCKAGE_PRIORITE="${STOCKAGE_PRIORITE:-interne}"; [[ "$STOCKAGE_PRIORITE" =~ ^(interne|usb|nas|equilibre)$ ]] || STOCKAGE_PRIORITE=interne
STOCKAGE_MARGE="${STOCKAGE_MARGE:-30}"
# Tout sur le NAS (avec STOCKAGE_NAS) : films, séries, musique et vidéos YouTube vont sur le dossier d'appoint du NAS.
#   Le disque du serveur ne garde que la configuration, les livres (base Calibre : jamais sur un partage réseau) et les
#   téléchargements en cours (qBittorrent écrit vite et sans dépendre du NAS ; le film fini est copié sur le NAS, la
#   copie locale part à la fin du partage). Ce qui est déjà sur le serveur est déplacé sur le NAS en arrière-plan
#   (arrmada-stockage-migration), sans changement de chemin pour les applis. NAS éteint : médias indisponibles,
#   rien n'est effacé ; ils reviennent avec lui.
STOCKAGE_NAS_SEUL="${STOCKAGE_NAS_SEUL:-false}"
# Place accordée à ArrMada sur le NAS, en Go (avec STOCKAGE_NAS_SEUL) : le ménage par espace (CLEANUP_*) mesure ce que
#   les médias d'ArrMada occupent dans son dossier du NAS, jamais le reste du NAS (photos, documents de la famille).
#   0 = pas de ménage par manque de place (ni alerte « disque critique »). Les ménages « jamais regardés » et « mal
#   notés » suivent leurs propres réglages (CLEANUP_UNWATCHED_ENABLED, CLEANUP_BAD_ENABLED).
STOCKAGE_NAS_PLACE="${STOCKAGE_NAS_PLACE:-0}"
LAN_SUBNET="auto"                       # "auto" = détecté depuis la carte réseau (ex. 192.168.1.0/24). Sinon un CIDR VALIDE (192.168.1.0/24 ; jamais 192.168.1.0/16)
COMPOSE_SUBNET="10.89.0.0/24"           # réseau interne dédié à la stack

# VPN des téléchargements (Gluetun), réglable aussi sur la page Réglages (rubrique VPN) :
#   VPN_PROVIDER : "private internet access" (défaut, conseillé), "protonvpn", "privatevpn" (ces 3 : redirection de
#     port automatique, la plus utile aux torrents), "surfshark", "nordvpn", "expressvpn", "windscribe",
#     "fastestvpn", "vpn unlimited" (KeepSolid : exige en plus client.crt et client.key, voir plus bas). Comparatif : doc 4.12.
#   VPN_USER / VPN_PASSWORD : identifiants OpenVPN du fournisseur, PAS forcément l'email du compte :
#     PIA = p1234567 ; Proton = identifiant « OpenVPN / IKEv2 » de account.proton.me ; NordVPN et Surfshark = « service
#     credentials » / « manual setup » de leur espace client.
#   VPN_REGIONS : PIA seulement (noms de régions PIA : Netherlands, Switzerland, "DE Frankfurt"…) ;
#   VPN_COUNTRIES : les autres (noms anglais : Netherlands, Germany, Switzerland… ; Windscribe : passés en régions).
#   VPN_PORT_FORWARDING : port entrant redirigé, appliqué tout seul à qBittorrent (meilleur partage) ; PIA, Proton
#     (offre payante ; « +pmp » ajouté tout seul à l'identifiant) et PrivateVPN.
#   Vérifié avec Gluetun (novembre 2026) : Perfect Privacy n'y est plus accepté en OpenVPN, Windscribe se filtre par régions.
VPN_PROVIDER="${VPN_PROVIDER:-private internet access}"
VPN_USER="${VPN_USER-}"
VPN_PASSWORD="${VPN_PASSWORD-}"
VPN_COUNTRIES="${VPN_COUNTRIES:-Netherlands,Germany}"
VPN_REGIONS="${VPN_REGIONS:-Netherlands,Switzerland}"
VPN_PORT_FORWARDING="${VPN_PORT_FORWARDING:-true}"
# Débit minimal attendu du VPN, en Mb/s : contrôlé toutes les 30 min (vpn-debit.sh) ; en dessous, deux fois de suite,
# Gluetun change de serveur. Plafonné à 30 % de la ligne mesurée (petites connexions). 0 = pas de contrôle.
VPN_DEBIT_MINI="${VPN_DEBIT_MINI:-25}"
[[ "$VPN_DEBIT_MINI" =~ ^[0-9]{1,4}$ ]] || VPN_DEBIT_MINI=25


# SSO (Traefik + Authentik) — domaine interne dédié, PAS .local : le
# résolveur mDNS des clients intercepte .local avant même d'interroger
# Pi-hole, donc un sous-domaine comme sonarr.${NODE_NAME}.local ne
# marcherait jamais. ${NODE_NAME}.local (sans sous-domaine) continue de
# marcher comme avant pour Homer, via Avahi. Les sous-domaines SSO passent
# par le DNS wildcard de Pi-hole (voir section 5c) — tes appareils doivent
# utiliser Pi-hole comme DNS (déjà le cas si configuré pour le blocage de
# pub).
# HTTP simple, pas de TLS/certificat : LAN uniquement, pas d'exposition
# internet, risque jugé acceptable pour éviter la gestion d'une autorité
# de certification côté client.
# Dérivé de NODE_NAME (jamais en dur) : réutilisable tel quel sur plusieurs
# machines sans qu'elles se marchent dessus.
SSO_DOMAIN="${NODE_NAME}.home"
# Schéma des adresses affichées et données aux applis (http://<service>.${SSO_DOMAIN}) : http pour ArrMada (réseau
# local). Une seule variable pour que la version exposée sur Internet (ArrMageddOn) puisse passer tout en https.
SCHEMA=http
SSO_ADMIN_EMAIL="admin@${SSO_DOMAIN}"
# Mot de passe d'administration commun (compte « admin » d'Authentik, Jellyfin, Navidrome, Calibre-Web, Kuma, Portainer,
# Bindery, Invidious). Vide = généré une fois puis conservé : un jeu de mots facile à retenir, ex. Zebre2B@nane!Ca$que#Cerf (mots
# français, majuscules, minuscules, chiffre, caractères spéciaux, sans les caractères ambigus o O 0 i I l L 1).
# Le renseigner (ou relancer avec ADMIN_PASSWORD='...' ./Projet_ArrMada_deploy-stack.sh) change le mot de passe partout.
# 12 caractères minimum ; tout est permis (ex. $ ! # % € @ ?) sauf espace, guillemets, ` \ & < > { }
ADMIN_PASSWORD="${ADMIN_PASSWORD:-}"

# Politique de stockage (STOCKAGE_PROFIL, page Réglages, rubrique « Quotas du disque ») : selon la taille des disques des
# médias (auto) ou un palier choisi — mini (< 450 Go), econome (450 Go-2 To), normal (2-4 To), genereux (4-8 To), archive (8 To+) —,
# elle donne leurs valeurs PAR DÉFAUT aux seuils du ménage, à son intensité (CLEANUP_INTENSITE), aux quotas, à la
# qualité (QUALITY_ALLOW_1080P=auto) et aux films à succès (votes, note, IMDb Popular). Une valeur réglée à la main
# l'emporte toujours. Petit disque : qualité légère et films à succès moins nombreux mais mieux notés (plus de titres
# dans la même place), ménage ferme ; grand disque : 1080p, beaucoup plus de films, ménage doux.
STOCKAGE_PROFIL="${STOCKAGE_PROFIL:-auto}"; [[ "$STOCKAGE_PROFIL" =~ ^(auto|mini|econome|normal|genereux|archive)$ ]] || STOCKAGE_PROFIL=auto
# Taille des disques des médias (Go de 10^9 octets, comme sur l'étiquette ; groupement de disques compris) : un « 4 To »
# du commerce affiche ~3,9 To une fois formaté, d'où les seuils 440 / 1750 / 3500 / 7000 Go (un « 500 Go » reste Économe).
_p=$MEDIA_ROOT; while [[ ! -e "$_p" && "$_p" == */* ]]; do _p=${_p%/*}; done
DISQUES_GO=$(df -B1000000000 --output=size "${_p:-/}" 2>/dev/null | tail -1 | tr -dc '0-9' || true); DISQUES_GO=${DISQUES_GO:-0}
if   (( DISQUES_GO >= 7000 )); then STOCKAGE_PALIER_CONSEILLE=archive
elif (( DISQUES_GO >= 3500 )); then STOCKAGE_PALIER_CONSEILLE=genereux
elif (( DISQUES_GO >= 1750 )); then STOCKAGE_PALIER_CONSEILLE=normal
elif (( DISQUES_GO >= 440 || DISQUES_GO == 0 )); then STOCKAGE_PALIER_CONSEILLE=econome
else STOCKAGE_PALIER_CONSEILLE=mini; fi   # vieux portable, petit SSD : chaque Go compte
CATALOGUE_LIBRE_GO="${CATALOGUE_LIBRE_GO:-$(( DISQUES_GO > 0 && DISQUES_GO < 1000 ? (DISQUES_GO / 10 < 5 ? 5 : DISQUES_GO / 10) : 100 ))}"   # 100 Go ; 10 % d'un disque de moins de 1 To
STOCKAGE_PALIER=$STOCKAGE_PROFIL; [[ "$STOCKAGE_PROFIL" == auto ]] && STOCKAGE_PALIER=$STOCKAGE_PALIER_CONSEILLE
# palier -> seuil du ménage, cible, qualité (leger = 720p plafonné, DVD à défaut | sd = DVD | false = 720p | true = 1080p), films à succès
#           (votes minimum, note minimum, liste IMDb Popular), intensité du ménage
stockage_palier() {
  case "$1" in
    mini)     echo "80 70 leger 8000 7.3 false ferme" ;;   # marge plus large : un seul film pèse vite 2 % d'un petit disque
    econome)  echo "85 75 false 5000 7.0 false ferme" ;;
    normal)   echo "85 75 true 3000 6.5 false normal" ;;
    genereux) echo "88 80 true 2000 6.0 true doux" ;;
    archive)  echo "90 85 true 1000 5.5 true doux" ;;
  esac
}
# intensité -> jamais vu depuis (j), note des nanars, âge des nanars (j), suppressions par passage, âge minimum (j)
menage_intensite() {
  case "$1" in
    ferme)  echo "60 6.0 14 10 21" ;;
    normal) echo "90 5.5 21 5 30" ;;
    doux)   echo "240 5.0 45 3 60" ;;
  esac
}
# quotas conseillés (% du disque) pour un seuil de ménage : livres 2 % (10 à 150 Go), musique 13 % (60 à 1500 Go),
# planchers ramenés à 4 % (livres) et 20 % (musique) d'un petit disque,
# le reste du seuil moitié films, moitié séries (une série complète pèse vite 40-60 Go)
quotas_conseilles() {
  local seuil=$1 c=$DISQUES_GO l m f
  (( c > 0 )) || { echo "$(( (seuil - 15 + 1) / 2 )) $(( (seuil - 15) / 2 )) 13 2"; return; }
  local pl=$(( c * 4 / 100 )) pm=$(( c * 20 / 100 ))   # planchers : 10 et 60 Go, au plus 4 % et 20 % du disque
  (( pl > 10 )) && pl=10; (( pm > 60 )) && pm=60
  l=$(( c * 2 / 100 )); (( l < pl )) && l=$pl; (( l > 150 )) && l=150
  m=$(( c * 13 / 100 )); (( m < pm )) && m=$pm; (( m > 1500 )) && m=1500
  l=$(( (l * 100 + c / 2) / c )); (( l < 1 )) && l=1
  m=$(( (m * 100 + c / 2) / c )); (( m < 1 )) && m=1
  f=$(( seuil - l - m )); (( f < 2 )) && f=2
  echo "$(( (f + 1) / 2 )) $(( f / 2 )) $m $l"
}
read -r _st_seuil _st_cible STOCKAGE_QUALITE _st_bbv _st_bbn _st_bbi _st_int <<<"$(stockage_palier "$STOCKAGE_PALIER")"
CLEANUP_INTENSITE="${CLEANUP_INTENSITE:-auto}"; [[ "$CLEANUP_INTENSITE" =~ ^(auto|doux|normal|ferme)$ ]] || CLEANUP_INTENSITE=auto
MENAGE_INTENSITE=$CLEANUP_INTENSITE; [[ "$CLEANUP_INTENSITE" == auto ]] && MENAGE_INTENSITE=$_st_int
read -r _mi_jamais _mi_note _mi_age _mi_max _mi_min <<<"$(menage_intensite "$MENAGE_INTENSITE")"

# Ménage auto (actif d'emblée, suppressions réelles). CLEANUP_DRY_RUN=true (ou page Réglages, Ménage, « mode essai »)
# pour simuler : le timer ne fait alors que noter dans son journal ce qu'il supprimerait.
CLEANUP_ENABLED="${CLEANUP_ENABLED:-true}"
ORPHELINS_MENAGE="${ORPHELINS_MENAGE:-true}"   # copies hors bibliothèque : remises dans la bibliothèque, sinon retirées (orphelins.py)
FICHIERS_VERIF="${FICHIERS_VERIF:-true}"       # fichiers illisibles de la bibliothèque : retirés et recherchés de nouveau
CLEANUP_DRY_RUN="${CLEANUP_DRY_RUN:-false}"
CLEANUP_THRESHOLD_PERCENT="${CLEANUP_THRESHOLD_PERCENT:-$_st_seuil}" # déclenche le ménage si le disque dépasse ce % (85 à 90 selon la politique)
CLEANUP_TARGET_PERCENT="${CLEANUP_TARGET_PERCENT:-$_st_cible}" # arrête de supprimer une fois repassé sous ce %
CLEANUP_MAX_DELETIONS="${CLEANUP_MAX_DELETIONS:-$_mi_max}"        # jamais plus de N films supprimés par passage (intensité : 10 / 5 / 3)
CLEANUP_MIN_AGE_DAYS="${CLEANUP_MIN_AGE_DAYS:-$_mi_min}"        # ne touche jamais à un film ajouté depuis moins de N jours (21 / 30 / 60)

# Tests de bout en bout en fin de script (~5 min), avec de vraies œuvres libres (rien de simulé) : VPN et torrent
# (Big Buck Bunny), film « Elephants Dream » dans Jellyfin, morceau de Kevin MacLeod dans Navidrome, Jules Verne dans
# Calibre-Web (métadonnées vérifiées à chaque fois), lecture HD dans Invidious.
# Tout est supprimé ensuite. E2E_TESTS=false pour les sauter. YouTube (Invidious, MeTube) : un essai par jour au plus.
E2E_TESTS="${E2E_TESTS:-true}"
# Façon de lancer les applis : quadlet = un service systemd par appli (machinerie/quadlet.py), compose = podman-compose
# comme avant. Sans Quadlet (Debian 12), compose dans tous les cas. ARRMADA_ORCHESTRATION (dépannage) passe devant.
ORCHESTRATION="${ARRMADA_ORCHESTRATION:-${ORCHESTRATION:-quadlet}}"; [[ "$ORCHESTRATION" =~ ^(quadlet|compose)$ ]] || ORCHESTRATION=quadlet

# Accès distant de secours (Tailscale) : SSH + toutes les pages *.${SSO_DOMAIN} depuis tes appareils, où qu'ils soient,
# sans ouvrir de port sur la box. Seuls les appareils de TON compte Tailscale y ont accès.
# TAILSCALE_AUTHKEY (aussi sur la page Réglages, « Accès à distance ») :
#   - conseillé : clé PERMANENTE tskey-client-… (client OAuth, n'expire jamais, sert pour toute la flotte et les
#     réinstallations). Le serveur est enregistré sous l'étiquette tag:arrmada, sans expiration. Mise en place une
#     fois pour toutes : doc 3.7 ;
#   - ou clé d'enrôlement simple tskey-auth-… (https://login.tailscale.com/admin/settings/keys, 90 jours au plus) ;
#   - ou vide : un lien de connexion est affiché pendant le script (5 min pour cliquer).
# TAILSCALE_ENABLED=false pour ne pas l'installer.
TAILSCALE_ENABLED="${TAILSCALE_ENABLED:-true}"
TAILSCALE_AUTHKEY="${TAILSCALE_AUTHKEY-}"
# Partager le stockage réseau de la maison (NAS) avec un second ArrMada installé ailleurs (ArrMageddOn sur un serveur loué, ArrMada d'une autre maison) : du
# disque pas cher, celui du NAS, plutôt que du stockage en ligne. Adresses des NAS (séparées par des espaces), joignables
# par Tailscale à travers ce serveur : ports de partage seulement (SMB, NFS v4, SFTP), rien d'autre du réseau. Routes à
# approuver une fois dans la console Tailscale (doc 3.7). L'autre navire n'a rien à régler de plus : il met l'adresse
# du NAS dans son dossier d'appoint (ex. //192.168.1.20/arrmageddon) et accepte la route tout seul.
TAILSCALE_PASSERELLE_NAS="${TAILSCALE_PASSERELLE_NAS-}"

# ── Adresse du serveur sur le réseau de la maison (page Réglages, rubrique Réseau ; assistant de premier lancement).
# dhcp (défaut) : celle que prête la box. fixe : arrmada-adresse la pose sur la carte réseau (NetworkManager, netplan,
# ifupdown ou systemd-networkd), sans coupure : l'ancienne reste active jusqu'au prochain redémarrage. Le navire servant
# d'annuaire (Pi-hole), une adresse qui change casse les adresses *.domaine : fixe conseillée, ou réservation dans la box
# (doc 3.5). IP_FIXE vide = adresse conseillée (même réseau que la box, en haut de la plage, libre) ; IP_PASSERELLE et
# IP_DNS vides = ceux d'aujourd'hui. AVERT_IP_VU=true : l'avertissement sur le DHCP n'est plus affiché.
ADRESSAGE_IP="${ADRESSAGE_IP:-dhcp}"; [[ "$ADRESSAGE_IP" =~ ^(dhcp|fixe)$ ]] || ADRESSAGE_IP=dhcp
# APPAREILS_OUBLI_JOURS : page Appareils, appareil absent depuis N jours effacé de la liste (0 = jamais ; bloqués à la main et protégé : gardés)
APPAREILS_OUBLI_JOURS="${APPAREILS_OUBLI_JOURS:-30}"; [[ "$APPAREILS_OUBLI_JOURS" =~ ^(0|7|30|90)$ ]] || APPAREILS_OUBLI_JOURS=30
IP_FIXE="${IP_FIXE-}"
IP_PASSERELLE="${IP_PASSERELLE-}"
IP_DNS="${IP_DNS-}"
AVERT_IP_VU="${AVERT_IP_VU:-false}"
# false : ni avertissement ni réglage de l'adresse (ArrMageddOn sur un serveur loué : l'adresse est celle de l'hébergeur)
ADRESSE_PERMISE=true

# Auto-protection générale des "classiques/blockbusters" — au-delà des
# exemples explicitement tagués au provisioning (Matrix, Jurassic Park,
# Terminator), tout film avec une note ET un nombre de votes élevés est
# considéré comme un classique et tagué "classique" automatiquement, à
# chaque passage du timer (couvre aussi les nouveaux films ajoutés après
# coup — pas besoin de retagger à la main). Heuristique imparfaite par
# nature ("classique" est subjectif) : le tag manuel reste le moyen fiable
# pour tout ce que ce filtre raterait.
CLEANUP_CLASSIC_RATING_THRESHOLD="${CLEANUP_CLASSIC_RATING_THRESHOLD:-7.0}"
CLEANUP_CLASSIC_VOTES_THRESHOLD="${CLEANUP_CLASSIC_VOTES_THRESHOLD:-2000}"

# Alerte si le disque reste critique même après le ménage complet (nanars + espace disque) : signale un vrai
# problème (protection trop large, arrivées plus rapides que le ménage...). Envoyée aux téléphones (ALERTES_NTFY,
# ci-dessous) et notée [CRITIQUE] dans le journal du service.
CLEANUP_CRITICAL_PERCENT="${CLEANUP_CRITICAL_PERCENT:-95}"
# Alertes sur les téléphones avec l'appli gratuite ntfy (Android, iPhone) : nom du sujet auquel s'abonner dans l'appli
# (serveur public ntfy.sh, sans compte), ou adresse complète https://mon-serveur-ntfy/sujet. Vide = aucune alerte.
# Le nom du sujet sert de clé : le choisir difficile à deviner (ex. arrmada-k7f2q9xw). Envoyées : service en panne ou
# rétabli (Uptime Kuma), disque plein malgré le ménage, disque fatigué, en panne ou qui s'aggrave (SMART, tests du dimanche).
ALERTES_NTFY="${ALERTES_NTFY-}"
# Autres canaux d'alerte, en plus de ntfy ou à sa place (mêmes alertes) : une ou plusieurs adresses Apprise séparées
# par des espaces. Exemples : mailto://moi:mot-de-passe-d-application@gmail.com · tgram://JETON_DU_BOT/ID_DU_CHAT ·
# discord://ID_WEBHOOK/JETON_WEBHOOK · gotify://serveur/JETON · pover://CLE_UTILISATEUR@JETON (Pushover) ·
# json://serveur/chemin (webhook). Liste complète : https://github.com/caronc/apprise/wiki. Vide = ntfy seul.
ALERTES_AUTRES="${ALERTES_AUTRES-}"
# Mot de passe d'administration oublié : le lien « Mot de passe oublié ? » de la page de connexion envoie un lien à usage
# unique (15 min, réseau de la maison) aux téléphones abonnés aux alertes ci-dessus et, si tout est rempli ci-dessous,
# par e-mail au capitaine. Serveur d'envoi (SMTP) : celui de sa boîte, ex. smtp.gmail.com:587 avec un « mot de passe
# d'application » (Gmail, Outlook…), port 465 = SSL, sinon STARTTLS. Vide = pas d'e-mail.
CAPITAINE_EMAIL="${CAPITAINE_EMAIL-}"
SMTP_SERVEUR="${SMTP_SERVEUR-}"
SMTP_COMPTE="${SMTP_COMPTE-}"
SMTP_MOT_DE_PASSE="${SMTP_MOT_DE_PASSE-}"
# Mises à jour du dimanche SURVEILLÉES. Mode normal : « dernière version automatique ». Avant d'installer la nouvelle
# version d'une appli, le serveur la compare à celle en service (version majeure, ports, dossiers de données, compte
# utilisateur de l'image, « breaking change » dans les notes de version). Au moindre doute, l'appli passe en MODE
# DÉGRADÉ : elle garde sa version, une alerte part, et on installe la nouvelle d'un clic (page Réglages, « Santé du
# navire ») ou avec « arrmada-maj accepter NOM », ce qui la remet en dernière version automatique. Dans tous les cas, une appli qui ne
# redémarre pas après sa mise à jour est remise à sa version d'avant, avec ses réglages d'avant (sauvegardés juste
# avant). false = tout installer sans vérifier (le retour en arrière reste actif).
MAJ_SURVEILLEES="${MAJ_SURVEILLEES:-true}"
# Redémarrage de nuit : les correctifs de Debian s'installent seuls chaque matin, mais ceux du noyau (et de quelques
# bibliothèques de base) ne servent qu'après un redémarrage. true = le serveur redémarre seul, la nuit suivante à
# REDEMARRAGE_HEURE, et SEULEMENT si un correctif l'exige. Reporté à la nuit d'après pendant une installation, une
# mise à jour des applis, un déplacement vers le NAS, ou si quelqu'un regarde un film (au plus 7 nuits pour le film).
# 3 h 15 : la maison dort, avant la mise à jour du dimanche (4 h) et la mesure du débit du lundi (3 h 40).
REDEMARRAGE_AUTO="${REDEMARRAGE_AUTO:-true}"
ARRMADA_MAJ_AUTO="${ARRMADA_MAJ_AUTO:-7}"; [[ "$ARRMADA_MAJ_AUTO" =~ ^(7|30|non)$ ]] || ARRMADA_MAJ_AUTO=7
REDEMARRAGE_HEURE="${REDEMARRAGE_HEURE:-3:15}"
[[ "$REDEMARRAGE_HEURE" =~ ^([01]?[0-9]|2[0-3]):[0-5][0-9]$ ]] || REDEMARRAGE_HEURE="3:15"
# Sauvegarde automatique de la configuration (arrmada-sauvegarde, restic, non chiffrée) chaque nuit à 2 h 30 : comptes,
# historique de visionnage, réglages des applis, livres, script. SAUVEGARDE_OU : auto (disque USB d'appoint, sinon NAS
# d'appoint, sinon disque du serveur), usb, nas ou serveur. SAUVEGARDE_DISTANTE : seconde copie hors de la maison,
# dépôt restic sftp:… / sftp://hôte:port/… / rest:https://… (vide = aucune), chiffrée.
SAUVEGARDE_AUTO="${SAUVEGARDE_AUTO:-true}"
SAUVEGARDE_OU="${SAUVEGARDE_OU:-auto}"
[[ "$SAUVEGARDE_OU" =~ ^(auto|usb|nas|serveur)$ ]] || SAUVEGARDE_OU=auto
SAUVEGARDE_DISTANTE="${SAUVEGARDE_DISTANTE-}"

# Purge des films mal notés jamais vus ("nanars") — indépendante de l'espace
# disque, tourne à chaque passage du timer.
CLEANUP_BAD_ENABLED="${CLEANUP_BAD_ENABLED:-true}"
CLEANUP_BAD_RATING_THRESHOLD="${CLEANUP_BAD_RATING_THRESHOLD:-$_mi_note}"   # note TMDB/IMDb en dessous de laquelle un film jamais vu est candidat
CLEANUP_BAD_MAX_AGE_DAYS="${CLEANUP_BAD_MAX_AGE_DAYS:-$_mi_age}"        # "quelques semaines" avant suppression

# Purge des films jamais regardés depuis longtemps (par aucun profil Jellyfin).
CLEANUP_UNWATCHED_ENABLED="${CLEANUP_UNWATCHED_ENABLED:-true}"
CLEANUP_UNWATCHED_DAYS="${CLEANUP_UNWATCHED_DAYS:-$_mi_jamais}"   # intensité : 60 / 90 / 240 jours
# Quotas du disque (QUOTAS_ACTIFS) : chaque sorte de média a son quota sur le disque des médias (tout sur le NAS : de la
# place accordée), en % (s'adapte seul à la taille du disque) ou en Go (QUOTAS_UNITE). Quotas souples, jamais bloquants :
#   - à 90 % de son quota, une sorte passe en qualité plus légère pour ce qui n'est pas encore téléchargé (QUOTA_ECONOME :
#     films et séries en qualité DVD, profil « ArrMada Économe » ; musique en MP3) ; retour à la normale sous 75 % ;
#   - quand le disque dépasse CLEANUP_THRESHOLD_PERCENT, le ménage retire d'abord dans les sortes qui dépassent leur
#     part (QUOTA_MENAGE_*) : séries jamais commencées puis saisons entièrement vues, albums jamais écoutés d'artistes non
#     suivis, films selon les règles du ménage. Une sorte sous son quota n'est jamais touchée (sauf disque critique).
#   Les livres pèsent trop peu pour être supprimés : leur quota ne sert qu'à l'affichage (onglet Stockage).
# Défauts : films 35 %, séries 35 % (une série complète pèse vite 40-60 Go), musique 13 % (~300-400 Mo par album FLAC),
# livres 2 % = 85 %, le seuil du ménage. Le reste : téléchargements en
# cours, œuvres libres, marge. Script : scripts/quotas.py (lancé par le ménage, toutes les 2 h ; « quotas.py etat »).
QUOTAS_ACTIFS="${QUOTAS_ACTIFS:-true}"
QUOTAS_UNITE="${QUOTAS_UNITE:-%}"; [[ "$QUOTAS_UNITE" == Go ]] || QUOTAS_UNITE="%"
# Sans valeur réglée (en %), quotas conseillés d'après la taille des disques et le seuil du ménage (quotas_conseilles).
read -r _qf _qs _qm _ql <<<"$(quotas_conseilles "$CLEANUP_THRESHOLD_PERCENT")"
if [[ "$QUOTAS_UNITE" == Go ]]; then _qf=35 _qs=35 _qm=13 _ql=2; fi
QUOTA_FILMS="${QUOTA_FILMS:-$_qf}"
QUOTA_SERIES="${QUOTA_SERIES:-$_qs}"
QUOTA_MUSIQUE="${QUOTA_MUSIQUE:-$_qm}"
QUOTA_LIVRES="${QUOTA_LIVRES:-$_ql}"
for _q in QUOTA_FILMS:$_qf QUOTA_SERIES:$_qs QUOTA_MUSIQUE:$_qm QUOTA_LIVRES:$_ql; do
  _qn=${_q%%:*}; [[ "${!_qn}" =~ ^[0-9]{1,6}$ ]] || printf -v "$_qn" '%s' "${_q#*:}"
done
QUOTA_ECONOME="${QUOTA_ECONOME:-true}"
QUOTA_MENAGE_FILMS="${QUOTA_MENAGE_FILMS:-true}"
QUOTA_MENAGE_SERIES="${QUOTA_MENAGE_SERIES:-true}"
QUOTA_MENAGE_MUSIQUE="${QUOTA_MENAGE_MUSIQUE:-true}"
ARR_PROFILE_ECONOME="ArrMada Économe"   # profil Radarr/Sonarr de QUOTA_ECONOME (qualité DVD, 720p à défaut)

# Profils Jellyfin SANS mot de passe (cartes cliquables sur l'écran d'accueil,
# zéro login). Plusieurs profils : séparés par des espaces. Le compte admin
# (mot de passe = celui d'Authentik) est masqué de cet écran.
JELLYFIN_PROFILES="${JELLYFIN_PROFILES-$(case "$LANGUE" in en) echo family ;; de) echo Familie ;; es) echo familia ;; it) echo famiglia ;; pt-BR) echo familia ;; *) echo famille ;; esac)}"
# Comptes PERSONNELS de la famille (en plus du profil partagé ci-dessus) : chacun retrouve dans Jellyfin SON « Reprendre »,
# ses favoris et ce qu'il a déjà vu, et dans Navidrome SA musique, ses playlists et ses favoris (sinon tout le monde
# écoute sous le même compte). « Nom:type », séparés par des espaces ; type = adulte, grand_ado (-16 ans), ado (-12), enfant (-10) ou petit (tous publics). Défaut : la famille
# de 4 de la documentation, sous des noms génériques (Profil1 à Profil4) : rien à préparer avant l'installation. Les
# parents les renomment ensuite à leur guise dans Jellyfin et Navidrome : le script mémorise les comptes qu'il a créés
# et ne les recrée jamais, même renommés. Lettres, chiffres, - _ . seulement. Vide = aucun.
#   Jellyfin : comptes PRÉPARÉS mais DÉSACTIVÉS (absents de l'écran de connexion, connexion refusée) : seul le profil
#   partagé ci-dessus est utilisable d'office. Ce sont les parents qui activent chaque compte, quand ils le veulent,
#   en réglant au passage mot de passe et contrôle parental (pas à pas : doc 4.8) ; le script n'y retouche plus jamais.
#   Le type devient la limite d'âge à l'activation (fenêtre Équipage, où l'on peut aussi donner l'année de naissance).
#   Navidrome : identifiant = mot de passe = nom en minuscules (profil1…) ; simple, c'est de la musique ; chacun peut le changer.
#   Ces comptes n'apparaissent pas sur l'accueil Homer (seul le profil partagé y est rappelé) : voir la documentation.
_p=$(case "$LANGUE" in en) echo Profile ;; es|pt-BR) echo Perfil ;; it) echo Profilo ;; *) echo Profil ;; esac)   # Profil1… dans la langue
FAMILLE_MEMBRES="${FAMILLE_MEMBRES-${_p}1:adulte ${_p}2:adulte ${_p}3:ado ${_p}4:enfant}"; unset _p
# Bibliothèque « Musique » dans Jellyfin : désactivée par défaut, la musique a son appli dédiée (Navidrome, plus
# pratique et compatible avec les applis Subsonic). true = Jellyfin montre aussi la musique (et Lidarr le prévient).
JELLYFIN_MUSIC="${JELLYFIN_MUSIC:-false}"
# Autres lecteurs, au choix (Réglages > Famille). Jellyfin et Navidrome restent CONSEILLÉS et installés dans tous les cas :
# le reste du navire s'appuie sur eux (Seerr, ménage du disque, TV de la Freebox, découvertes, paroles, AudioMuse, tests).
#   non (défaut) | complement = une carte de plus sur l'accueil | remplace = sa carte prend la place de Jellyfin (ou
#   Navidrome) sur l'accueil, celui-ci passant dans l'Administration (« moteur » en coulisses). Mêmes fichiers, en
#   lecture seule. Pas en version légère (mémoire). Revenir à « non » retire le conteneur ; ses données restent.
# PLEX : Plex Media Server (logiciel propriétaire, gratuit). Un compte plex.tv est obligatoire ; l'accélération
#   matérielle, le téléchargement hors ligne dans les applis et la lecture hors de la maison demandent un abonnement
#   (Plex Pass ou « Remote Watch Pass »). Accès hors de la maison coupé (comme tout ArrMada : jamais exposé). Premier
#   passage : ouvrir http://plex.<domaine> depuis la maison, se connecter à son compte plex.tv et « revendiquer » le
#   serveur (ou : arrmada-plex lier CODE, code de https://plex.tv/claim) ; arrmada-plex crée ensuite seul les
#   bibliothèques Films, Séries (et Films libres) en français et referme l'accès sans compte.
PLEX="${PLEX:-non}"
# AIRSONIC : Airsonic-Advanced, lecteur de musique libre (interface classique, podcasts, compatible avec les applis
#   Subsonic). Plus lourd (Java, ~400 Mo) et développé plus lentement que Navidrome. Compte « admin » (mot de passe
#   commun) et un compte par membre de la famille (identifiant = mot de passe = nom en minuscules, comme Navidrome).
AIRSONIC="${AIRSONIC:-non}"
[[ "$PLEX" =~ ^(non|complement|remplace)$ ]] || PLEX=non
[[ "$AIRSONIC" =~ ^(non|complement|remplace)$ ]] || AIRSONIC=non
PLEX_ACTIF=false; [[ "$PLEX" != non && "$LIGHT" != true ]] && PLEX_ACTIF=true
AIRSONIC_ACTIF=false; [[ "$AIRSONIC" != non && "$LIGHT" != true ]] && AIRSONIC_ACTIF=true
# INTERFACE : Le Pont, interface unifiée par-dessus les applis (dossier pont/, posé à côté du script). unifie (défaut :
#   Le Pont prend aussi l'adresse nue du domaine, Homer reste sur l'IP du serveur) | classique (l'accueil Homer ne change
#   pas, Le Pont est installé à part sur pont.<domaine>) | sans.
#   Chaque appareil peut ensuite choisir (cookie), et l'accueil classique reste joignable en un clic. Pas en version
#   légère : l'identité des membres vient d'Authentik. Aucune appli n'est modifiée : Le Pont ne fait que les interroger.
# PONT_TORRENT_KIND / PONT_TORRENT_URL : client torrent lu par Le Pont (qbittorrent, transmission, deluge). ArrMada
#   n'installe que qBittorrent ; les deux autres sont seulement LUS, s'ils tournent ailleurs (adresse à donner).
INTERFACE="${INTERFACE:-unifie}"; [[ "$INTERFACE" =~ ^(unifie|classique|sans)$ ]] || INTERFACE=unifie
PONT_TORRENT_KIND="${PONT_TORRENT_KIND:-qbittorrent}"; [[ "$PONT_TORRENT_KIND" =~ ^(qbittorrent|transmission|deluge)$ ]] || PONT_TORRENT_KIND=qbittorrent
PONT_TORRENT_URL="${PONT_TORRENT_URL:-}"
# THEME_CONNEXION : aspect de la page de connexion d'Authentik : navire (défaut, l'aspect d'ArrMada) | brume et epure (clairs) |
#   lanterne, minuit, braise, foret, oled (sombres) | aurore (sombre, animé) | matrix (pluie de lettres vertes, animé) |
#   neige (nuit d'hiver, animé) | citrouille (crépuscule d'automne, animé).
#   Posé comme feuille de style de la marque d'Authentik (sa « Custom CSS »), seulement si tu n'y as pas mis la tienne.
THEME_CONNEXION="${THEME_CONNEXION:-navire}"; [[ "$THEME_CONNEXION" =~ ^(navire|brume|lanterne|minuit|braise|foret|oled|epure|aurore|matrix|neige|citrouille)$ ]] || THEME_CONNEXION=navire
# THEME_SAISONS : true (défaut) = neige du 1er décembre au 6 janvier, citrouilles du 24 octobre au 2 novembre, poisson le 1er avril, puis retour
#   au thème choisi ; une minuterie (arrmada-theme-saison, chaque nuit à 0 h 05) change la page sans relancer le script.
THEME_SAISONS="${THEME_SAISONS:-true}"; [[ "$THEME_SAISONS" == false ]] || THEME_SAISONS=true
PONT_ACTIF=false; [[ "$INTERFACE" != sans && "$LIGHT" != true && -f "${SCRIPT_DIR}/pont/app.py" ]] && PONT_ACTIF=true
# INVITE : compte Invité du Pont. Bouton « Entrer comme invité » sur la page de connexion (Authentik), qui ouvre Le Pont
#   SANS mot de passe, en lecture seule : films, séries, musique et livres déjà là ; ni demande, ni réglage, ni appli,
#   ni historique (rien n'est noté dans Jellyfin). Passe par une route de Traefik à part, sans Authentik, propre au Pont :
#   les autres applis restent fermées à l'Invité. Pour la maison seulement (ArrMageddOn le coupe s'il est exposé).
INVITE="${INVITE:-true}"; [[ "$INVITE" =~ ^(true|false)$ ]] || INVITE=true
INVITE_ACTIF=false; [[ "$INVITE" == true && "$PONT_ACTIF" == true ]] && INVITE_ACTIF=true
# PONT_LIVRES : onglet Livres du Pont (et tuiles Calibre-Web, Bindery). Demandé par l'assistant ; false = Le Pont sans livres.
PONT_LIVRES="${PONT_LIVRES:-true}"; [[ "$PONT_LIVRES" =~ ^(true|false)$ ]] || PONT_LIVRES=true
# PONT_MUSIQUE : pareil pour l'onglet Musique (et tuiles Navidrome, Airsonic, Lidarr).
PONT_MUSIQUE="${PONT_MUSIQUE:-true}"; [[ "$PONT_MUSIQUE" =~ ^(true|false)$ ]] || PONT_MUSIQUE=true

# Page Homer : ville de la météo (Open-Meteo, sans compte ; vide = pas de météo).
# Le logo (cassette et os croisés, blanc sur noir façon Jolly Roger) est dessiné dans le script (SVG, section 4) :
# aucun téléchargement. Il sert aussi de favicon et d'icône d'appli (téléphone, appli installée).
WEATHER_CITY="${WEATHER_CITY-$([[ "$LANGUE" == fr ]] && echo Paris)}"   # hors fr : vide (météo masquée) tant qu'aucune ville n'est choisie

# Qualité des téléchargements Radarr/Sonarr (profil "${ARR_PROFILE_NAME}", utilisé aussi par Seerr et les listes auto).
# Jamais de 4K, Remux, image disque (DVD-R, BR-DISK) ni copie cinéma (CAM/TS).
#   leger          : 720p plafonné (voir TAILLE_FICHIERS) : versions HDLight ou x265, la HD dans la place d'un DVD
#                    (~1-2,5 Go par film) ; qualité DVD acceptée à défaut, remplacée dès qu'un 720p sort. Petit disque.
#   sd             : qualité DVD (DVDRip, WEB 480p, Bluray 480p/576p, ~0,7-1,5 Go par film), préférée ; le 720p reste
#                    accepté quand aucune version DVD n'existe (fréquent pour les films récents en VF) et est remplacé
#                    par une version DVD si elle sort ensuite.
#   false          : 720p uniquement (~1,5-4 Go par film) — adapté à un disque de moins de 2 To.
#   true           : 720p à 1080p, 1080p préféré (~4-10 Go par film).
#   auto (défaut)  : selon la politique de stockage (STOCKAGE_PROFIL) : 720p léger sous 450 Go, 720p sous 2 To,
#                    720p à 1080p au-delà.
QUALITY_ALLOW_1080P="${QUALITY_ALLOW_1080P:-auto}"; [[ "$QUALITY_ALLOW_1080P" =~ ^(sd|leger|false|true|auto)$ ]] || QUALITY_ALLOW_1080P=auto
# Qualité supérieure à défaut (sd et false) : un film ou une série introuvable dans la qualité choisie est pris en 1080p
# (dernier recours, ~4-10 Go), puis remplacé une fois par la qualité choisie si elle sort ensuite (place gagnée sur
# le disque). false = attendre la qualité choisie, quitte à ne jamais rien télécharger.
QUALITE_SECOURS_1080P="${QUALITE_SECOURS_1080P:-true}"
# Langue : VF_ONLY="${VF_ONLY:-true}" = uniquement des versions françaises (FRENCH, TRUEFRENCH, VFF, VFQ, VF2, MULTi...) ; VOSTFR
# refusé. VFF/TRUEFRENCH préférées à la VFQ (doublage québécois), qui reste acceptée faute de mieux.
VF_ONLY="${VF_ONLY:-true}"
# DEUX_LANGUES : à qualité égale, préférer les versions à deux bandes son (doublée + originale : « MULTi », « DUAL »…).
#   auto (défaut) = dès qu'un membre de l'équipage écoute la VO ou une autre langue (fenêtre Équipage, étape Langues ; suivi
#   aussitôt par arrmada-equipage, avec un bonus de plus pour sa langue) ; true = toujours ; false = jamais. Jamais devant la qualité ni
#   la langue du navire ; ce qui est déjà là n'est pas retéléchargé. Sans effet quand la langue du navire est l'anglais.
DEUX_LANGUES="${DEUX_LANGUES:-auto}"; [[ "$DEUX_LANGUES" =~ ^(auto|true|false)$ ]] || DEUX_LANGUES=auto
ARR_PROFILE_NAME="ArrMada VF"
# LANGUE=en : pas de VF à chercher. Profil « ArrMada » (qualité seule, toute langue), ni VF obligatoire, ni séries
# repassées en VO (elles y sont déjà).
[[ "$LANGUE" == en ]] && { VF_ONLY=false; SERIES_VO_SECOURS=false; ARR_PROFILE_NAME="ArrMada"; }
# de, es, it, pt-BR : même logique que la VF (version doublée de préférence ou seule, VO sous-titrée en secours)
[[ "$LANGUE" =~ ^(de|es|it|pt-BR)$ ]] && ARR_PROFILE_NAME="ArrMada ${L_ABR}"
# HEVC (x265) préféré quand une version existe : ~40 % de place (et de temps de téléchargement) en moins qu'en H.264 à
# qualité égale. Tous les téléphones, TV, applis Jellyfin et navigateurs (Chrome/Edge sous Windows, macOS, Android ;
# Safari) de moins de ~8 ans le lisent directement. Exception : Chrome/Firefox sous Linux, où Jellyfin convertit (version
# complète) ou refuse la lecture (version légère, sans transcodage vidéo). Les films déjà téléchargés ne sont PAS
# retéléchargés pour autant (une version VF en H.264 atteint déjà le seuil de qualité du profil). false = indifférent.
PREFER_HEVC="${PREFER_HEVC:-true}"

# Rangement des films : un dossier par genre, sous leur titre français (films/Animation/Le Voyage de Chihiro (2001)/),
# vérifié toutes les 15 min (films-rangement.timer). Genre principal : Animation, Documentaires, Horreur,
# Science-fiction, Western ou Guerre l'emportent ; sinon le premier genre donné par TMDb. Jellyfin les montre toujours
# dans une seule bibliothèque « Films ». false = tous les films directement dans films/ (remis en place tout seuls).
FILMS_PAR_GENRE="${FILMS_PAR_GENRE:-true}"

# Blockbusters automatiques (Radarr) : films à la fois populaires en ce moment ET très votés sur TMDb (60 max par
# synchro, toutes les ~12 h), ajoutés puis cherchés seuls, avec le profil ci-dessus. Seuls les films déjà sortis en
# VOD/Blu-ray sont téléchargés (pas de version cinéma filmée). Un film supprimé par le ménage n'est jamais ré-ajouté.
# Activé/désactivé par AUTO_DOWNLOAD (en haut de la CONFIG) ; BLOCKBUSTERS_ENABLED=false au lancement le coupe seul.
BLOCKBUSTERS_ENABLED="${BLOCKBUSTERS_ENABLED:-$AUTO_DOWNLOAD}"
# Par défaut selon la politique de stockage : 5000 votes et 7/10 sur un petit disque (moins de films, les meilleurs),
# 3000 et 6,5 (2-4 To), 2000 et 6 (4-8 To), 1000 et 5,5 (8 To et plus) ; IMDb Popular à partir de 4 To.
BLOCKBUSTERS_MIN_VOTES="${BLOCKBUSTERS_MIN_VOTES:-$_st_bbv}" # plus haut = moins de films, uniquement les très gros succès
BLOCKBUSTERS_MIN_RATING="${BLOCKBUSTERS_MIN_RATING:-$_st_bbn}" # note TMDb minimale (sur 10)
# + liste "IMDb Popular" (les 100 films les plus consultés sur IMDb, SANS filtre de note ni de votes) : beaucoup de
# volume, à réserver à un disque d'au moins 1 To.
BLOCKBUSTERS_IMDB_POPULAR="${BLOCKBUSTERS_IMDB_POPULAR:-$_st_bbi}"
# Séries à succès du moment (Sonarr) : nouvelles séries très regardées ET bien notées, d'après TVmaze (site public,
# sans compte). Chaque matin, les épisodes diffusés ces 14 derniers jours (États-Unis, Royaume-Uni, France, plateformes
# de streaming) donnent les séries en cours ; ne restent que les fictions, animations et documentaires lancés depuis
# moins de SERIES_POPULAIRES_ANS ans (jamais les 37 saisons des Simpson), notés au moins SERIES_POPULAIRES_NOTE sur 10
# et d'une popularité TVmaze (0-100) d'au moins SERIES_POPULAIRES_POPULARITE. Seule la PREMIÈRE saison est cherchée
# (la suite se demande dans Seerr), et au plus SERIES_POPULAIRES_PAR_SEMAINE nouvelles séries par semaine.
# DÉSACTIVÉ par défaut : une série pèse vite 10 à 40 Go, bien plus qu'un film, et le ménage ne supprime que des films.
# Chaque série n'est proposée à Sonarr que 14 jours : supprimée ensuite, elle ne revient pas (avant : cocher « Ajouter
# une exclusion de liste » en la supprimant). Tâche series-populaires (chaque matin), liste Sonarr « Séries à succès ».
SERIES_POPULAIRES="${SERIES_POPULAIRES:-false}"
SERIES_POPULAIRES_NOTE="${SERIES_POPULAIRES_NOTE:-7.5}"           # note TVmaze minimale (sur 10)
SERIES_POPULAIRES_POPULARITE="${SERIES_POPULAIRES_POPULARITE:-90}" # popularité TVmaze minimale (sur 100)
SERIES_POPULAIRES_PAR_SEMAINE="${SERIES_POPULAIRES_PAR_SEMAINE:-2}"; [[ "$SERIES_POPULAIRES_PAR_SEMAINE" =~ ^([1-9]|10)$ ]] || SERIES_POPULAIRES_PAR_SEMAINE=2
SERIES_POPULAIRES_ANS="${SERIES_POPULAIRES_ANS:-3}"               # séries lancées il y a moins de N ans seulement
# Place des séries automatiques : plafond en % du disque des médias (tout sur le NAS : de la place accordée) ou en Go.
# Atteint (à 20 Go près) : plus de nouvelle série ; dépassé : le ménage (series-menage, toutes les 2 h) retire les moins
# regardées. SERIES_POPULAIRES_MENAGE : ménage des seules séries étiquetées SERIES_TAG (jamais les séries demandées) ;
# une série jamais commencée part au bout de SERIES_POPULAIRES_JOURS jours. Mode essai : CLEANUP_DRY_RUN.
SERIES_POPULAIRES_PLACE="${SERIES_POPULAIRES_PLACE:-20}"
SERIES_POPULAIRES_PLACE_UNITE="${SERIES_POPULAIRES_PLACE_UNITE:-%}"; [[ "$SERIES_POPULAIRES_PLACE_UNITE" == Go ]] || SERIES_POPULAIRES_PLACE_UNITE="%"
[[ "$SERIES_POPULAIRES_PLACE" =~ ^[1-9][0-9]{0,5}$ ]] || SERIES_POPULAIRES_PLACE=20
[[ "$SERIES_POPULAIRES_PLACE_UNITE" == "%" ]] && (( SERIES_POPULAIRES_PLACE > 90 )) && SERIES_POPULAIRES_PLACE=90
SERIES_POPULAIRES_MENAGE="${SERIES_POPULAIRES_MENAGE:-true}"
SERIES_POPULAIRES_JOURS="${SERIES_POPULAIRES_JOURS:-30}"; { [[ "$SERIES_POPULAIRES_JOURS" =~ ^[0-9]{1,3}$ ]] && (( SERIES_POPULAIRES_JOURS >= 7 )); } || SERIES_POPULAIRES_JOURS=30
# Artistes suivis par Lidarr (discographie complète cherchée), séparés par | ; vide = aucun.
LIDARR_ARTISTS="${LIDARR_ARTISTS-}"
# Auteurs suivis par Bindery, séparés par | ; vide = aucun. Les plus lus en France, d'hier et d'aujourd'hui. Chacun est
# ajouté UNE fois (liste dans /etc/arrmada/bindery-auteurs.faits) : un auteur retiré dans Bindery n'est pas remis.
#   contemporains : toute l'œuvre cherchée, puis chaque nouveau livre à sa sortie ;
#   grands classiques (plus de 300 œuvres chez OpenLibrary, rééditions et recueils compris : Hugo, Verne, Zola, Camus) :
#   seulement les œuvres connues (profil Bindery « Classiques », beaucoup d'éditions), sinon des milliers de recherches.
# LANGUE=en : les plus lus en anglais (contemporains, puis grands classiques).
[[ "$LANGUE" != fr ]] && BINDERY_AUTEURS="${BINDERY_AUTEURS-Stephen King|Agatha Christie|Colleen Hoover|Brandon Sanderson|Lee Child|John Grisham|James Patterson|Freida McFadden|Sally Rooney|Kazuo Ishiguro|Jane Austen|Charles Dickens|Mark Twain|Arthur Conan Doyle}"
BINDERY_AUTEURS="${BINDERY_AUTEURS-Guillaume Musso|Mélissa Da Costa|Michel Bussi|Virginie Grimaldi|Franck Thilliez|Joël Dicker|Marc Levy|Morgane Moncomble|Pierre Lemaitre|Victor Hugo|Jules Verne|Émile Zola|Albert Camus|Annie Ernaux}"
# Qualité de la musique (Lidarr, profils « ArrMada FLAC » et « ArrMada MP3 ») :
#   flac : sans perte, qualité CD (FLAC/ALAC 16 bits, ~300-400 Mo par album) ; un MP3 320 est pris en attendant, puis
#          remplacé dès qu'une version sans perte sort. Le 24 bits (hi-res) est écarté : 2 à 3 fois plus lourd, inaudible.
#   mp3  : bonne qualité sans gaspiller le disque : MP3/AAC/OGG 256-320 kb/s ou VBR V0/V2 (~80-150 Mo par album).
MUSIQUE_QUALITE_SUIVIS="${MUSIQUE_QUALITE_SUIVIS:-$( [[ "$STOCKAGE_PALIER" == mini ]] && echo mp3 || echo flac )}"   # artistes suivis (LIDARR_ARTISTS) ; MP3 sur un disque Mini
MUSIQUE_QUALITE_AUTRES="${MUSIQUE_QUALITE_AUTRES:-mp3}"    # les autres (ajoutés à la main dans Lidarr)
# Découvertes musicales : chaque semaine, pour chaque compte Navidrome (admin et famille), N artistes proches de ses
# goûts (écoutes, favoris) sont ajoutés à Lidarr (dernier album seulement), et sa playlist « Découvertes » est tenue à
# jour avec leurs meilleurs titres. 0 = arrêt des suggestions (les playlists restent). Coupé par AUTO_DOWNLOAD=false.
DECOUVERTES="${DECOUVERTES:-true}"   # false = découvertes musicales arrêtées (tâche du matin désactivée)
DECOUVERTES_PAR_SEMAINE="${DECOUVERTES_PAR_SEMAINE:-2}"; [[ "$DECOUVERTES_PAR_SEMAINE" =~ ^[0-5]$ ]] || DECOUVERTES_PAR_SEMAINE=2
# TV en direct dans Jellyfin (chaînes gratuites de la TNT + guide des programmes) : « auto » = activée si la machine
# est derrière une Freebox (multiposte : la box diffuse ses chaînes sur le réseau de la maison) ; « false » = jamais.
# Ailleurs (Orange, SFR, Bouygues... : rien d'équivalent), rien n'est installé. Doc : « La TV en direct ».
TV_FREEBOX="${TV_FREEBOX:-auto}"
# TV en direct par Internet (sans Freebox, ou en plus avec TV_INTERNET=true) : les grandes chaînes gratuites du pays
# (L_LOCALE : langue des préréglages + pays du fuseau horaire), flux recensés par iptv-org, logos, guide des programmes.
# Liste et essais chaque matin (tv-internet). TV_INTERNET_TIERS : garder aussi, en secours, les rediffusions par des tiers.
TV_INTERNET="${TV_INTERNET:-auto}"; [[ "$TV_INTERNET" =~ ^(auto|true|false)$ ]] || TV_INTERNET=auto
TV_INTERNET_TIERS="${TV_INTERNET_TIERS:-true}"
# Valeurs montrées par la page Réglages : relevées ici, avant que les interrupteurs ne se coupent entre eux (ci-dessous) ;
# les réglages définis plus bas (BOUTON_ACCUEIL, HOMER_LOGO, sites Prowlarr…) sont relevés après leur définition.
# Trackers à deux champs (identifiant et mot de passe…) : jusqu'à la v1.23.0, un seul réglage « a:b ». Une ancienne valeur est
# partagée ici, avant d'être montrée sur la page (l'identifiant s'y lit en clair, pas le mot de passe).
trackers_deux_champs() {
  local a b
  for a in TRACKER_TORRENTLEECH:TRACKER_TORRENTLEECH_MDP TRACKER_FILELIST:TRACKER_FILELIST_PASSKEY TRACKER_BEYONDHD:TRACKER_BEYONDHD_RSS; do
    b=${a#*:}; a=${a%%:*}
    [[ "${!a-}" == *:* ]] || continue
    if [[ -z "${!b-}" ]]; then printf -v "$b" '%s' "${!a#*:}"; REGLAGES_SOURCE[$b]="${REGLAGES_SOURCE[$a]:-}"; fi
    printf -v "$a" '%s' "${!a%%:*}"
  done
}
trackers_deux_champs
declare -A REGLAGES_VALEUR=(); for _k in $REGLAGES_CLES; do [[ -v $_k ]] && REGLAGES_VALEUR[$_k]=${!_k}; done
[[ "$AUTO_DOWNLOAD" == true ]] || { BLOCKBUSTERS_ENABLED=false; SERIES_POPULAIRES=false; LIDARR_ARTISTS=""; BINDERY_AUTEURS=""; DECOUVERTES_PAR_SEMAINE=0; }   # AUTO_DOWNLOAD=false coupe tout
[[ "$MUSIQUE_QUALITE_SUIVIS" == mp3 ]] || MUSIQUE_QUALITE_SUIVIS=flac
[[ "$MUSIQUE_QUALITE_AUTRES" == flac ]] || MUSIQUE_QUALITE_AUTRES=mp3
TV_PORT=8199                            # relais local box -> Jellyfin (refusé depuis le réseau par le pare-feu)
# Webradios ajoutées dans Navidrome (menu Radios, aussi dans les applis Subsonic compatibles) : "Nom|flux|site|logo".
# Logo (facultatif) : image PNG, JPEG ou SVG, mise au carré sur fond blanc si besoin ; posé seulement sur une radio sans image
# (une image choisie à la main dans Navidrome est gardée).
# Flux officiels des stations (diffusion nationale), vérifiés : audio MP3. Les 10 radios les plus écoutées de France
# (Médiamétrie, janvier-mars 2026 ; « ici », ex-France Bleu, est locale : remplacée par Chérie FM), plus NRJ et
# Rire et Chansons. Vide = aucune ; celles ajoutées à la main dans Navidrome sont conservées.
NAVIDROME_RADIOS=(
  "France Inter|https://icecast.radiofrance.fr/franceinter-midfi.mp3|https://www.radiofrance.fr/franceinter|https://commons.wikimedia.org/wiki/Special:FilePath/France_Inter_logo_2021.svg"
  "RTL|https://icecast.rtl.fr/rtl-1-44-128|https://www.rtl.fr/|https://www.rtl.fr/apple-touch-icon.png"
  "franceinfo|https://icecast.radiofrance.fr/franceinfo-midfi.mp3|https://www.franceinfo.fr/|https://commons.wikimedia.org/wiki/Special:FilePath/Franceinfo.svg"
  "Skyrock|https://icecast.skyrock.net/s/natio_mp3_128k|https://www.skyrock.com/|https://upload.wikimedia.org/wikipedia/fr/a/a4/Logo_Skyrock_FM_%281997%29.svg"
  "Nostalgie|https://streaming.nrjaudio.fm/oug7girb92oc|https://www.nostalgie.fr/|https://www.nostalgie.fr/uploads/assets/nostalgie/icons/android-icon-192x192.png"
  "RMC|https://audio.bfmtv.com/rmcradio_128.mp3|https://rmc.bfmtv.com/|https://rmc.bfmtv.com/apple-icon-228x228.png"
  "Europe 1|https://stream.europe1.fr/europe1.mp3|https://www.europe1.fr/|https://commons.wikimedia.org/wiki/Special:FilePath/Europe1_FLAT.png"
  "France Culture|https://icecast.radiofrance.fr/franceculture-midfi.mp3|https://www.radiofrance.fr/franceculture|https://commons.wikimedia.org/wiki/Special:FilePath/France_Culture_logo_2021.svg"
  "RTL2|https://icecast.rtl2.fr/rtl2-1-44-128|https://www.rtl2.fr/|https://www.rtl2.fr/apple-touch-icon.png"
  "Chérie FM|https://streaming.nrjaudio.fm/ouuku85n3nje|https://www.cheriefm.fr/|https://www.cheriefm.fr/uploads/assets/cherie/icons/android-icon-192x192.png"
  "NRJ|https://streaming.nrjaudio.fm/oumvmk8fnozc|https://www.nrj.fr/|https://www.nrj.fr/uploads/assets/nrj/icons/android-icon-192x192.png"
  "Rire et Chansons|https://streaming.nrjaudio.fm/ou8o8xgk7oiu|https://www.rireetchansons.fr/|https://www.rireetchansons.fr/uploads/assets/rire/icons/android-icon-192x192-20240319.png"
  "Rire et Chansons – Sketches|https://streaming.nrjaudio.fm/ou8oqegk7oiu|https://www.rireetchansons.fr/webradios/mur-des-radios/rire-et-chansons-sketches|https://players.nrjaudio.fm/live-metadata/player/img/player-files/rire/logos/173x173/RIRE-WR-Sketches.jpg"
)
# LANGUE=en : radios anglophones (Royaume-Uni et États-Unis), flux MP3 officiels vérifiés.
[[ "$LANGUE" != fr ]] && NAVIDROME_RADIOS=(
  "BBC World Service|https://stream.live.vc.bbcmedia.co.uk/bbc_world_service|https://www.bbc.co.uk/worldserviceradio"
  "NPR News|https://npr-ice.streamguys1.com/live.mp3|https://www.npr.org/"
  "WNYC 93.9 FM|https://fm939.wnyc.org/wnycfm|https://www.wnyc.org/"
  "KEXP 90.3 Seattle|https://kexp.streamguys1.com/kexp160.aac|https://www.kexp.org/"
  "Radio Paradise|https://stream.radioparadise.com/mp3-192|https://radioparadise.com/"
  "Classic FM|https://media-ice.musicradio.com/ClassicFMMP3|https://www.classicfm.com/"
  "Capital|https://media-ice.musicradio.com/CapitalMP3|https://www.capitalfm.com/"
  "Heart London|https://media-ice.musicradio.com/HeartLondonMP3|https://www.heart.co.uk/"
  "Smooth Radio|https://media-ice.musicradio.com/SmoothUKMP3|https://www.smoothradio.com/"
  "Radio X|https://media-ice.musicradio.com/RadioXUKMP3|https://www.radiox.co.uk/"
  "LBC|https://media-ice.musicradio.com/LBCUKMP3|https://www.lbc.co.uk/"
)
# LANGUE=de, es, it, pt-BR : radios du pays de la langue (flux officiels vérifiés le 8 décembre 2026 : réponse 200, audio).
case "$LANGUE" in
  de) NAVIDROME_RADIOS=(
    "Deutschlandfunk|https://st01.sslstream.dlf.de/dlf/01/128/mp3/stream.mp3|https://www.deutschlandfunk.de/"
    "Deutschlandfunk Kultur|https://st02.sslstream.dlf.de/dlf/02/128/mp3/stream.mp3|https://www.deutschlandfunkkultur.de/"
    "Deutschlandfunk Nova|https://st03.sslstream.dlf.de/dlf/03/128/mp3/stream.mp3|https://www.deutschlandfunknova.de/"
    "Bayern 3|https://dispatcher.rndfnk.com/br/br3/live/mp3/mid|https://www.bayern3.de/"
    "SWR3|https://liveradio.swr.de/sw282p3/swr3/play.mp3|https://www.swr3.de/"
    "1LIVE|https://wdr-1live-live.icecastssl.wdr.de/wdr/1live/live/mp3/128/stream.mp3|https://www1.wdr.de/radio/1live/"
    "WDR 2|https://wdr-wdr2-rheinland.icecastssl.wdr.de/wdr/wdr2/rheinland/mp3/128/stream.mp3|https://www1.wdr.de/radio/wdr2/"
    "radioeins|https://dispatcher.rndfnk.com/rbb/radioeins/live/mp3/mid|https://www.radioeins.de/"
    "BR-Klassik|https://dispatcher.rndfnk.com/br/brklassik/live/mp3/mid|https://www.br-klassik.de/"
  ) ;;
  es) NAVIDROME_RADIOS=(
    "Cadena SER|https://playerservices.streamtheworld.com/api/livestream-redirect/CADENASER.mp3|https://cadenaser.com/"
    "LOS40|https://playerservices.streamtheworld.com/api/livestream-redirect/LOS40.mp3|https://los40.com/"
    "LOS40 Classic|https://playerservices.streamtheworld.com/api/livestream-redirect/LOS40_CLASSIC.mp3|https://los40.com/"
    "Cadena Dial|https://playerservices.streamtheworld.com/api/livestream-redirect/CADENADIAL.mp3|https://www.cadenadial.com/"
    "Cadena 100|https://cadena100-cope-rrcast.flumotion.com/cope/cadena100.mp3|https://www.cadena100.es/"
    "Rock FM|https://rockfm-cope-rrcast.flumotion.com/cope/rockfm.mp3|https://www.rockfm.fm/"
  ) ;;
  it) NAVIDROME_RADIOS=(
    "Rai Radio 1|https://icestreaming.rai.it/1.mp3|https://www.raiplaysound.it/radio1"
    "Rai Radio 2|https://icestreaming.rai.it/2.mp3|https://www.raiplaysound.it/radio2"
    "Rai Radio 3|https://icestreaming.rai.it/3.mp3|https://www.raiplaysound.it/radio3"
    "RTL 102.5|https://streamingv2.shoutcast.com/rtl-1025|https://www.rtl.it/"
    "Radio 105|https://icy.unitedradio.it/Radio105.mp3|https://www.105.net/"
    "Virgin Radio|https://icy.unitedradio.it/Virgin.mp3|https://www.virginradio.it/"
    "Radio Monte Carlo|https://icy.unitedradio.it/RMC.mp3|https://www.radiomontecarlo.net/"
  ) ;;
  pt-BR) NAVIDROME_RADIOS=(
    "Antena 1|https://antenaone.crossradio.com.br/stream/1|https://www.antena1.com.br/"
    "Nova Brasil FM|https://playerservices.streamtheworld.com/api/livestream-redirect/NOVABRASIL_SPAAC.aac|https://novabrasilfm.com.br/"
    "CBN São Paulo|https://playerservices.streamtheworld.com/api/livestream-redirect/CBN_SPAAC.aac|https://cbn.globo.com/"
    "Rádio Globo|https://playerservices.streamtheworld.com/api/livestream-redirect/RADIO_GLOBO_RJAAC.aac|https://radioglobo.globo.com/"
  ) ;;
esac
# Chaînes YouTube suivies par le compte « admin » d'Invidious (créé par le script, même mot de passe qu'Authentik) :
# leur dernière vidéo s'affiche sur la page d'accueil d'Invidious (« Populaire ») pour tout le monde, connecté ou non.
# Identifiant de chaîne (UC…, visible dans l'adresse de la chaîne sur Invidious) ; vide = aucune. Les abonnements
# ajoutés à la main dans Invidious sont conservés.
INVIDIOUS_CHANNELS=(
  UCaisXKBdNOYqGr2qOXCLchQ   # Iron Maiden
  UCT-_mRYXh-Kubtu_3WTXYhQ   # Ultra Vomit
  UCL25rDdQtKGs2r7a9rbuNYg   # Powerwolf
  UCT9amsV69EwvjpTDLVqyewg   # Alestorm
  UC5X4e8ScZI2AFd_vkjSoyoQ   # AstronoGeek
  UCcziTK2NKeWtWQ6kB5tmQ8Q   # e-penser 2.0
  UCv88958LRDfndKV_Y7XmAnA   # Les Kassos - CANAL+
  UC1-myiFo9wGsPCcuEjNds_A   # Les Guignols - CANAL+
)
# LANGUE=en : chaînes anglophones (sciences, découvertes), et les mêmes groupes de metal, qui chantent en anglais.
[[ "$LANGUE" != fr ]] && INVIDIOUS_CHANNELS=(
  UCaisXKBdNOYqGr2qOXCLchQ   # Iron Maiden
  UCL25rDdQtKGs2r7a9rbuNYg   # Powerwolf
  UCT9amsV69EwvjpTDLVqyewg   # Alestorm
  UCsXVk37bltHxD1rDPwtNM8Q   # Kurzgesagt – In a Nutshell
  UCHnyfMqiRRG1u-2MsSQLbXA   # Veritasium
  UCY1kMZp36IQSyNx_9h4mpCg   # Mark Rober
  UCBa659QWEk1AI4Tg--mrJ2A   # Tom Scott
  UCsooa4yRKGN_zEE8iknghZA   # TED-Ed
)
# Inscriptions sur Invidious : ouvertes pour que chacun crée son compte (abonnements), à fermer ensuite (page Réglages,
# Famille). Le compte « admin » existe toujours.
INVIDIOUS_INSCRIPTIONS="${INVIDIOUS_INSCRIPTIONS:-true}"
# Bouton « retour à l'accueil » : languette au bord gauche des pages web des applis (ajoutée par Traefik, module local
# « pavillon », simple lien sans JavaScript) et lien « Accueil ArrMada » dans le menu de Jellyfin. Page Réglages, Famille.
BOUTON_ACCUEIL="${BOUTON_ACCUEIL:-true}"
# Logo du bandeau de l'accueil (Homer) : anime = le pavillon flotte au vent (image animée WebP calculée d'avance : léger) ;
# fixe = la cassette et les tibias, immobiles ; anime-svg = le même drapeau en SVG animé (net à toute taille, mais le
# navigateur recalcule chaque image : à éviter sur un vieux PC ou une télé). L'icône d'onglet, l'icône d'appli et la
# page de connexion gardent toujours le logo fixe. Page Réglages, Famille ; assistant de premier lancement.
HOMER_LOGO="${HOMER_LOGO:-anime}"
case "$HOMER_LOGO" in anime|fixe|anime-svg) ;; *) HOMER_LOGO=anime ;; esac
# Soutenir le projet : liens de dons de l'AUTEUR d'ArrMada (pas des réglages de l'utilisateur). Vides = rien d'affiché.
# Page assets/soutien.html de l'accueil (lien dans le menu Administration et en bas de l'accueil, même sans lien de don :
# elle propose alors les autres façons d'aider) ; fin du résumé si un lien existe. Toujours affiché (pas de réglage pour le
# masquer : c'est la contrepartie de la gratuité). ARRMADA_DEPOT : adresse du dépôt public.
ARRMADA_DEPOT="${ARRMADA_DEPOT:-https://github.com/d3fqon/ArrMada}"            # ex. https://github.com/pseudo/arrmada
ARRMADA_DON_PAYPAL="${ARRMADA_DON_PAYPAL:-https://www.paypal.com/donate/?hosted_button_id=C5ERRN9JH3QXN}"  # ex. https://paypal.me/pseudo
ARRMADA_DON_CAFE="${ARRMADA_DON_CAFE:-https://buymeacoffee.com/defqon}"      # ex. https://buymeacoffee.com/pseudo
ARRMADA_DON_CRYPTO="${ARRMADA_DON_CRYPTO:-Bitcoin:bc1qx6p8rsvcfa3hp4z0y6qw6vfalyfz0lladenwvw|Ethereum:0x557c946aD0995565939f95C7087Ef885205F30a3|Litecoin:ltc1qgrkteme9v48c9fsgcrpqnhpcss94pfz4nr34te}"  # ex. "Bitcoin:bc1q…|Ethereum:0x…|Monero:4…" (nom:adresse, séparés par |)
# Image en tête de la page Soutenir : lien vers une image hébergée ailleurs (ex. un GIF Giphy), jamais copiée sur le
# serveur ; le navigateur du visiteur la demande directement à ce site. Vide, ou lien cassé = coffre au trésor animé.
SOUTIEN_IMAGE_URL="${SOUTIEN_IMAGE_URL-https://media.giphy.com/media/sDcfxFDozb3bO/giphy.gif}"
SOUTIEN_LEGENDE="${SOUTIEN_LEGENDE-Tais-toi et prends mon argent !}"
SOUTIEN_ACTIF=true
SOUTIEN_LIENS="${ARRMADA_DON_PAYPAL}${ARRMADA_DON_CAFE}${ARRMADA_DON_CRYPTO}"
html_esc() { local t=${1//&/&amp;}; t=${t//</&lt;}; t=${t//>/&gt;}; t=${t//\"/&quot;}; printf '%s' "$t"; }   # texte sûr dans une page HTML
BLOCKBUSTERS_TAG="blockbuster-auto"   # tag Radarr posé sur ces films (ménage : jamais auto-protégés comme "classique")
SERIES_TAG="serie-auto"               # tag Sonarr des séries à succès ajoutées seules (client qBittorrent « automatique »)
# Indexeurs Prowlarr : un site public en échec continu depuis plus de N jours est retiré par l'entretien hebdomadaire
# (lundi matin) ; les nouveaux sites du catalogue sont ajoutés au même moment.
PROWLARR_MAX_JOURS_ECHEC=14
# Sites toujours gardés (noms exacts du catalogue Prowlarr, séparés par des virgules) : ajoutés même si le tri
# automatique (prowlarr-filtre.jq) les écarte ou s'ils échouent au test d'ajout, et jamais retirés par l'entretien.
# Les sites derrière Cloudflare (EZTV…) passent par FlareSolverr (conteneur flaresolverr, réseau du VPN). 1337x n'y
# est pas : il refuse les adresses des VPN (403), même avec FlareSolverr. ext.to et OxTorrent n'ont plus de définition dans Prowlarr (ni dans Jackett) : impossible de les ajouter.
PROWLARR_SITES_VOULUS="${PROWLARR_SITES_VOULUS-EZTV,LimeTorrents,YTS,$([[ "$LANGUE" == fr ]] && echo Torrent9 || echo "The Pirate Bay")}"
# Trackers à compte, ajoutés seulement si remplis : C411 (privé, français, sur invitation : clé API sur
# c411.org > Intégrations API) et RuTracker.org (compte gratuit, site russe).
C411_API_KEY="${C411_API_KEY-}"
RUTRACKER_USER="${RUTRACKER_USER-}"
RUTRACKER_PASSWORD="${RUTRACKER_PASSWORD-}"
# Autres trackers privés (page Réglages, rubrique « Trackers privés » : modalités d'accès de chacun). Vides = non utilisés.
# Une clé API seule, deux champs (TorrentLeech, FileList : identifiant et secret ; BeyondHD : clé API et clé RSS), cookie (IPTorrents),
# mam_id (MyAnonamouse). Ajoutés à Prowlarr avec PARTAGE_PRIVE_JOURS de partage minimum (règles anti « hit and run »).
TRACKER_TOS="${TRACKER_TOS-}"
TRACKER_GENFREE="${TRACKER_GENFREE-}"
TRACKER_ABN="${TRACKER_ABN-}"
TRACKER_HDF="${TRACKER_HDF-}"
TRACKER_YGG="${TRACKER_YGG-}"
TRACKER_SYNDIKAT="${TRACKER_SYNDIKAT-}"
TRACKER_DASUNERWARTETE="${TRACKER_DASUNERWARTETE-}"
TRACKER_HDOLIMPO="${TRACKER_HDOLIMPO-}"
TRACKER_TORRENTEROS="${TRACKER_TORRENTEROS-}"
TRACKER_SHAREISLAND="${TRACKER_SHAREISLAND-}"
TRACKER_ITATORRENTS="${TRACKER_ITATORRENTS-}"
TRACKER_ASC="${TRACKER_ASC-}"
TRACKER_CAPYBARA="${TRACKER_CAPYBARA-}"
TRACKER_TORRENTLEECH="${TRACKER_TORRENTLEECH-}"
TRACKER_TORRENTLEECH_MDP="${TRACKER_TORRENTLEECH_MDP-}"
TRACKER_TORRENTLEECH_2FA="${TRACKER_TORRENTLEECH_2FA-}"   # jeton fixe « Alt 2FA Token » du profil, si la double authentification est activée
TRACKER_FILELIST="${TRACKER_FILELIST-}"
TRACKER_FILELIST_PASSKEY="${TRACKER_FILELIST_PASSKEY-}"
TRACKER_IPTORRENTS="${TRACKER_IPTORRENTS-}"
TRACKER_BLUTOPIA="${TRACKER_BLUTOPIA-}"
TRACKER_AITHER="${TRACKER_AITHER-}"
TRACKER_BEYONDHD="${TRACKER_BEYONDHD-}"
TRACKER_BEYONDHD_RSS="${TRACKER_BEYONDHD_RSS-}"
TRACKER_ONLYENCODES="${TRACKER_ONLYENCODES-}"
TRACKER_MAM="${TRACKER_MAM-}"
TRACKER_ORPHEUS="${TRACKER_ORPHEUS-}"
TRACKER_REDACTED="${TRACKER_REDACTED-}"
# Nom Prowlarr | réglage | champs remplis (le 2e reçoit ce qui suit le premier « : » de la valeur)
TORRENTLEECH_CADEAUX="${TORRENTLEECH_CADEAUX:-false}"; [[ "$TORRENTLEECH_CADEAUX" == true ]] || TORRENTLEECH_CADEAUX=false   # calendrier de Noël : cadeau du jour ouvert tout seul
trackers_deux_champs   # valeur « a:b » écrite dans le script
TRACKERS_PRIVES='The Old School (API)|TRACKER_TOS|apikey
Generation-Free (API)|TRACKER_GENFREE|apikey
Abnormal (API)|TRACKER_ABN|apikey
HD-Forever (API)|TRACKER_HDF|apikey
YggReborn (API)|TRACKER_YGG|passkey
TorrentSyndikat|TRACKER_SYNDIKAT|apiKey
Das Unerwartete (API)|TRACKER_DASUNERWARTETE|apikey
HD-Olimpo (API)|TRACKER_HDOLIMPO|apikey
Torrenteros (API)|TRACKER_TORRENTEROS|apikey
Shareisland (API)|TRACKER_SHAREISLAND|apikey
ItaTorrents|TRACKER_ITATORRENTS|apikey
Amigos Share Club|TRACKER_ASC|apikey
CapybaraBR (API)|TRACKER_CAPYBARA|apikey
TorrentLeech|TRACKER_TORRENTLEECH|username,password|TRACKER_TORRENTLEECH_MDP
FileList.io|TRACKER_FILELIST|username,passkey|TRACKER_FILELIST_PASSKEY
IPTorrents|TRACKER_IPTORRENTS|cookie
Blutopia (API)|TRACKER_BLUTOPIA|apikey
Aither (API)|TRACKER_AITHER|apikey
BeyondHD|TRACKER_BEYONDHD|apiKey,rssKey|TRACKER_BEYONDHD_RSS
OnlyEncodes+ (API)|TRACKER_ONLYENCODES|apikey
MyAnonamouse|TRACKER_MAM|mamId
Orpheus|TRACKER_ORPHEUS|apikey
Redacted|TRACKER_REDACTED|apikey
'
# Règles de chaque tracker privé : nom Prowlarr | morceaux d'adresse de ses annonces (pour reconnaître ses torrents dans
# qBittorrent) | partage minimum exigé (jours, règle « hit and run », arrondie au-dessus avec une marge ; prudent quand
# le site ne publie rien : 7) | ratio minimum du compte (vide = inconnu) | partage croisé permis | points de bonus au
# temps de partage (zen = Zen de C411, réglage C411_ZEN). Le partage minimum appliqué à un tracker est le plus long de
# PARTAGE_PRIVE_JOURS et du sien. Relevé le 20/12/2026 (règlements et revues de la communauté) : les sites changent leurs
# règles, à vérifier sur chacun.
TRACKERS_REGLES='C411|c411|14|0.8|oui|zen
YggReborn (API)|yggreborn|4|0.75|oui|non
The Old School (API)|theoldschool|7||oui|oui
Generation-Free (API)|generation-free|3||oui|oui
Abnormal (API)|abn.lol|5||oui|non
HD-Forever (API)|hdf.world|7||oui|non
TorrentSyndikat|torrent-syndikat|7||oui|non
Das Unerwartete (API)|dasunerwartete|7||oui|oui
HD-Olimpo (API)|hd-olimpo|5||oui|oui
Torrenteros (API)|torrenteros|7||oui|oui
Shareisland (API)|shareisland|7|0.4|non|oui
ItaTorrents|itatorrents|7||oui|oui
Amigos Share Club|amigos-share|7||oui|oui
CapybaraBR (API)|capybarabr|7||oui|oui
TorrentLeech|torrentleech,tleechreload,tlgetin|10|1|oui|non
FileList.io|filelist,thefl.org|3||oui|non
IPTorrents|iptorrents,bgp.technology,empirehost.me,stackoverflow.tech|3||oui|non
Blutopia (API)|blutopia|8||oui|oui
Aither (API)|aither|7||oui|oui
BeyondHD|beyond-hd|6|0.1|oui|oui
OnlyEncodes+ (API)|onlyencodes|7||oui|oui
MyAnonamouse|myanonamouse|4|1|oui|oui
Orpheus|opsfet,orpheus|3||oui|oui
Redacted|flacsfor.me,redacted|3||oui|non
'
# Partage et ratio (trackers privés ; page Réglages, rubrique « Partage et ratio ») :
#   PARTAGE_PRIVE_JOURS : chaque torrent d'un tracker privé reste en partage au moins ce nombre de jours, quoi qu'il
#     arrive (règles anti « hit and run ») ; il est même démarré de force pendant ce temps (pas de file d'attente).
#   PARTAGE_PRIVE_RATIO / PARTAGE_PRIVE_JOURS_MAX : passé ce délai, il continue jusqu'à ce ratio, au plus ce nombre de
#     jours, puis s'arrête (Radarr/Sonarr/Lidarr le retirent alors). PARTAGE_PRIVE_JOURS_MAX=0 : partage sans fin tant
#     que le fichier est encore dans la bibliothèque (lien physique : aucune place en plus), le mieux pour le ratio et
#     les points de partage (bonus au temps de partage) ; une copie sortie de la bibliothèque reprend la règle des 30
#     jours. Les trackers privés passent aussi après les sites publics à qualité égale (priorité 40 dans Prowlarr, au
#     lieu de 25) : un film trouvable ailleurs n'entame pas la marge. Les torrents publics gardent ratio 1 ou 7 jours.
#   RATIO_GARDE : protection du ratio (auto = s'il y a un tracker privé). Tracker qui bloque le téléchargement (marge
#     épuisée) : recherches automatiques coupées sur ce site (profil Prowlarr « ArrMada ratio en pause »), téléchargements
#     bloqués vides rendus au bout de RATIO_GARDE_ABANDON_H heures (cherchés ailleurs), tout ce qui vient de ce tracker
#     en partage sans limite ; recherches reprises RATIO_GARDE_REPRISE_H heures après le déblocage.
#   C411_ZEN : partage permanent des torrents C411 encore dans la bibliothèque (auto = si C411_API_KEY), pour les Zen
#     de C411 (versés chaque nuit selon les torrents seedés, la part de la journée, leur taille ; 1 Zen = 1 Go de crédit).
#   CROSS_SEED : partage croisé (cross-seed). Cherche sur les trackers privés les mêmes fichiers que ceux déjà
#     téléchargés et les y partage aussi, sans rien retélécharger (liens physiques dans downloads/cross-seed : aucune
#     place en plus). auto = s'il y a au moins un tracker privé.
#   FREELEECH : autobrr prend à leur sortie les torrents gratuits (« freeleech » : le téléchargement ne compte pas dans
#     le ratio, l'envoi si) des trackers privés, pour faire monter le ratio. Rangés à part (downloads/freeleech), hors
#     bibliothèque, retirés après leur partage. Au plus FREELEECH_PAR_JOUR par jour, FREELEECH_TAILLE_MAX Go chacun,
#     FREELEECH_GO Go en tout ; mis en pause aussi quand le disque approche du seuil du ménage. auto = s'il y a au
#     moins un tracker privé.
#   FREELEECH_PALIER : quantité de torrents gratuits (par jour, taille, place). auto (défaut) = palier de PARTAGE_PROFIL s'il
#     est imposé, sinon selon la taille des disques : les mêmes que lui, plus intensif (16 To et plus, 20 par jour) et
#     maximum (32 To et plus, 40 par jour) ; un palier = imposé, quelle que soit la taille ; sur_mesure = FREELEECH_GO,
#     FREELEECH_PAR_JOUR et FREELEECH_TAILLE_MAX à la main (vide = valeur du palier automatique).
#     Sans FREELEECH_PALIER, l'une des trois déjà réglée à la main vaut sur_mesure.
#   FREELEECH_GARDE : combien de temps garder les torrents gratuits. auto (défaut) = règle commune (partage minimum, puis
#     ratio visé ou durée du palier) ; 90 | 180 | 365 = au moins ce nombre de jours ; place = tant que FREELEECH_GO n'est
#     pas plein, puis ceux qui n'échangent plus rien cèdent la place ; toujours = jamais retirés tout seuls (place pleine :
#     plus d'ajout ; nettoyage, tout ou par catégorie, sur la page Réglages). Jamais retirés avant leur partage minimum.
#   C411_GRATUITS_VARIES : true = quand tout C411 est gratuit (freeleech du site, lu avec C411_API_KEY), les torrents du
#     jour sont pris dans les catégories que la bibliothèque ne prend pas (jeux, applications, sport, presse...), une de
#     chaque avant d'en reprendre une ; false (défaut) = les premiers sortis, toutes catégories.
#   CONTENU_ADULTE : bibliotheque = jamais dans la bibliothèque (catégories Prowlarr des applis : films, séries, musique,
#     livres), mais les torrents gratuits prennent tout ; partout = écarté aussi des torrents gratuits (flux autobrr
#     limités aux catégories hors adulte, noms en XXX refusés).
#   PARTAGE_PROFIL : politique de partage, selon la taille des disques (auto) ou un palier choisi : mini (< 450 Go), econome
#     (450 Go-2 To), normal (2-4 To), genereux (4-8 To), archive (8 To et plus). Le palier fixe les valeurs ci-dessus et ci-dessous
#     (partage minimum, ratio, durée) et PARTAGE_ARCHIVE_GO, et FREELEECH_PALIER le suit. sur_mesure = chaque valeur à la main
#     (vide = celle du palier conseillé). Sans PARTAGE_PROFIL, des valeurs déjà réglées à la main valent sur_mesure.
#   PARTAGE_ARCHIVE_GO : réserve (Go) pour continuer à partager les copies sorties de la bibliothèque (film remplacé ou
#     supprimé : elles seules prennent de la place), au lieu de la règle des 30 jours. Gardées d'abord celles des
#     PARTAGE_PRIORITAIRES (morceaux de nom de tracker, virgules), puis les moins partagées par les autres (le moins
#     de seeders). La réserve cède dès que le disque approche du seuil du ménage (CLEANUP_THRESHOLD_PERCENT - 5).
_partage_perso=false
for _k in PARTAGE_PRIVE_JOURS PARTAGE_PRIVE_RATIO PARTAGE_PRIVE_JOURS_MAX PARTAGE_ARCHIVE_GO; do
  [[ -n "${!_k-}" ]] && _partage_perso=true
done
PARTAGE_PROFIL="${PARTAGE_PROFIL:-$([[ "$_partage_perso" == true ]] && echo sur_mesure || echo auto)}"
[[ "$PARTAGE_PROFIL" =~ ^(auto|mini|econome|normal|genereux|archive|sur_mesure)$ ]] || PARTAGE_PROFIL=auto
if [[ ! "${FREELEECH_PALIER:-}" =~ ^(auto|mini|econome|normal|genereux|archive|intensif|maximum|turbo|sur_mesure)$ ]]; then
  # Un PARTAGE_PROFIL imposé l'a toujours emporté sur ces trois valeurs
  FREELEECH_PALIER=auto
  [[ "$PARTAGE_PROFIL" =~ ^(auto|sur_mesure)$ && -n "${FREELEECH_GO:-}${FREELEECH_PAR_JOUR:-}${FREELEECH_TAILLE_MAX:-}" ]] && FREELEECH_PALIER=sur_mesure
fi
PARTAGE_PRIORITAIRES="${PARTAGE_PRIORITAIRES-c411}"
# Taille des disques des médias (Go, 1 Go = 10^9 octets comme sur l'étiquette d'un disque ; groupement de disques
# compris) : un « 4 To » du commerce affiche ~3,9 To une fois formaté, d'où les seuils 440 / 1750 / 3500 / 7000 Go.
PARTAGE_DISQUES_GO=$DISQUES_GO
if   (( PARTAGE_DISQUES_GO >= 7000 )); then PARTAGE_PALIER_CONSEILLE=archive
elif (( PARTAGE_DISQUES_GO >= 3500 )); then PARTAGE_PALIER_CONSEILLE=genereux
elif (( PARTAGE_DISQUES_GO >= 1750 )); then PARTAGE_PALIER_CONSEILLE=normal
elif (( PARTAGE_DISQUES_GO >= 440 || PARTAGE_DISQUES_GO == 0 )); then PARTAGE_PALIER_CONSEILLE=econome
else PARTAGE_PALIER_CONSEILLE=mini; fi
# palier -> partage minimum (j), ratio, au plus (j, 0 = sans fin en bibliothèque), archive (% des disques)
partage_palier() {
  local j r x a
  case "$1" in
    mini)     j=14 r=1   x=21 a=0  ;;
    econome)  j=14 r=2   x=30 a=0  ;;
    normal)   j=14 r=2   x=0  a=5  ;;
    genereux) j=21 r=3   x=0  a=10 ;;
    archive)  j=30 r=5   x=0  a=15 ;;
  esac
  echo "$j $r $x $(( PARTAGE_DISQUES_GO * a / 100 / 50 * 50 ))"
}
# palier -> torrents gratuits : place (pour mille des disques, au moins 20 Go ; 5 Go en mini), par jour, taille max (Go)
freeleech_palier() {
  local f n t
  case "$1" in
    mini)     f=50 n=2  t=4  ;;
    econome)  f=20 n=3  t=10 ;;
    normal)   f=30 n=4  t=15 ;;
    genereux) f=40 n=6  t=30 ;;
    archive)  f=50 n=10 t=60 ;;
    intensif) f=60 n=20 t=60 ;;   # C411 a une vingtaine de catégories hors bibliothèque : une de chaque par jour
    maximum)  f=75 n=40 t=60 ;;
    turbo)    f=300 n=100 t=200 ;;  # tout débridé, pour un freeleech : les maxima de la page Réglages
  esac
  f=$(( PARTAGE_DISQUES_GO * f / 1000 ))
  (( f > 20000 )) && f=20000
  if [[ "$1" == mini ]]; then (( f < 5 )) && f=5; else f=$(( f / 10 * 10 )); (( f < 20 )) && f=20; fi
  (( t > f * 4 / 5 )) && t=$(( f * 4 / 5 ))   # gros palier imposé sur un petit disque : jamais un torrent plus gros que la place
  echo "$f $n $t"
}
# palier -> limites de qBittorrent : téléchargements, envois et torrents actifs à la fois, connexions (en tout, par
# torrent), personnes servies à la fois (en tout, par torrent). Mêmes noms que les paliers ci-dessus : celui des torrents
# gratuits les fixe aussi (debit-auto.sh les applique et les rabaisse sur une petite ligne, sauf en turbo).
turbo_echeance() {   # $1 = durée en heures (ou non), $2 = fichier d'état → échéance du Turbo temporaire, 0 = aucun
  local d="" f=""
  [[ "$1" == non ]] && { rm -f "$2"; echo 0; return 0; }
  read -r d f 2>/dev/null < "$2" || true
  if [[ "$d" != "$1" || ! "$f" =~ ^[0-9]+$ ]]; then   # autre durée choisie : elle compte à partir de maintenant
    f=$(( $(date +%s) + $1 * 3600 )); mkdir -p "${2%/*}"; echo "$1 $f" > "$2"
  fi
  if (( f > $(date +%s) )); then echo "$f"; else echo 0; fi
}
turbo_fin() {   # $1 = date de fin « AAAA-MM-JJTHH:MM » (ou vide), $2 = durée, $3 = état → échéance (0 = aucun)
  local f
  [[ -n "$1" ]] && f=$(date -d "${1/T/ }" +%s 2>/dev/null) && (( f > $(date +%s) )) && { rm -f "$3"; echo "$f"; return 0; }
  turbo_echeance "$2" "$3"   # pas de date, ou date passée : la durée
}
qbit_palier() {
  case "$1" in
    mini)     echo "2 4 10 150 40 15 4" ;;
    econome)  echo "3 6 15 200 50 20 4" ;;
    normal)   echo "5 10 25 300 60 40 5" ;;
    genereux) echo "8 15 40 400 80 60 6" ;;
    archive)  echo "8 30 80 500 100 80 8" ;;
    intensif) echo "12 60 150 600 100 100 8" ;;
    maximum)  echo "15 100 250 800 100 150 10" ;;
    turbo)    echo "40 200 1000 2000 200 500 20" ;;
  esac
}
PARTAGE_PALIER=$PARTAGE_PROFIL; [[ "$PARTAGE_PROFIL" == auto || "$PARTAGE_PROFIL" == sur_mesure ]] && PARTAGE_PALIER=$PARTAGE_PALIER_CONSEILLE
read -r _pj _pr _px _pa <<<"$(partage_palier "$PARTAGE_PALIER")"
if [[ "$PARTAGE_PROFIL" != sur_mesure ]]; then
  PARTAGE_PRIVE_JOURS=$_pj PARTAGE_PRIVE_RATIO=$_pr PARTAGE_PRIVE_JOURS_MAX=$_px PARTAGE_ARCHIVE_GO=$_pa
fi
FREELEECH_CONSEILLE=$PARTAGE_PALIER   # palier imposé : suivi ; sinon la taille des disques, avec deux paliers de plus
if [[ "$PARTAGE_PROFIL" == auto || "$PARTAGE_PROFIL" == sur_mesure ]]; then
  if (( PARTAGE_DISQUES_GO >= 28000 )); then FREELEECH_CONSEILLE=maximum
  elif (( PARTAGE_DISQUES_GO >= 14000 )); then FREELEECH_CONSEILLE=intensif; fi
fi
_pal=$FREELEECH_PALIER; [[ "$_pal" == auto || "$_pal" == sur_mesure ]] && _pal=$FREELEECH_CONSEILLE
read -r _pf _pn _pt <<<"$(freeleech_palier "$_pal")"
[[ "$FREELEECH_PALIER" == sur_mesure ]] || FREELEECH_GO=$_pf FREELEECH_PAR_JOUR=$_pn FREELEECH_TAILLE_MAX=$_pt
# QBIT_PALIER : limites de qBittorrent. auto = le palier des torrents gratuits (sans eux : celui du partage), pas au-delà
# de « normal » sur une petite machine (moins de 8 Go de mémoire) ; un palier choisi ; ou sur_mesure (QBIT_TELECHARGEMENTS,
# QBIT_ENVOIS, QBIT_CONNEXIONS, QBIT_SERVIS ; vide = valeur du palier automatique). turbo fait aussi sauter le bridage
# qui préserve la bande passante aux heures de pointe (debit-auto.sh).
QBIT_PALIER="${QBIT_PALIER:-auto}"
QBIT_TELECHARGEMENTS="${QBIT_TELECHARGEMENTS-}" QBIT_ENVOIS="${QBIT_ENVOIS-}" QBIT_CONNEXIONS="${QBIT_CONNEXIONS-}" QBIT_SERVIS="${QBIT_SERVIS-}"
[[ "$QBIT_PALIER" =~ ^(auto|mini|econome|normal|genereux|archive|intensif|maximum|turbo|sur_mesure)$ ]] || QBIT_PALIER=auto
_qb=$_pal; [[ "${FREELEECH:-auto}" == false ]] && _qb=$PARTAGE_PALIER
_qb_kb=$(awk '/^MemTotal:/{print $2}' /proc/meminfo 2>/dev/null) || _qb_kb=0
[[ "$_qb" =~ ^(genereux|archive|intensif|maximum)$ ]] && (( ${_qb_kb:-0} > 0 && _qb_kb < 7500000 )) && _qb=normal
[[ "$QBIT_PALIER" =~ ^(auto|sur_mesure)$ ]] || _qb=$QBIT_PALIER
# Palier appliqué et ses sept valeurs (dans l'ordre de qbit_palier)
read -r _qd _qu _qa _qc _qct _qs _qst <<<"$(qbit_palier "$_qb")"
if [[ "$QBIT_PALIER" == sur_mesure ]]; then
  _qb=sur_mesure
  [[ "${QBIT_TELECHARGEMENTS:-}" =~ ^[1-9][0-9]{0,2}$ ]] && _qd=$QBIT_TELECHARGEMENTS
  [[ "${QBIT_ENVOIS:-}" =~ ^[1-9][0-9]{0,3}$ ]] && _qu=$QBIT_ENVOIS
  [[ "${QBIT_CONNEXIONS:-}" =~ ^[1-9][0-9]{1,3}$ ]] && _qc=$QBIT_CONNEXIONS
  [[ "${QBIT_SERVIS:-}" =~ ^[1-9][0-9]{0,3}$ ]] && _qs=$QBIT_SERVIS
  (( _qa < _qd + _qu )) && _qa=$(( _qd + _qu ))
fi
QBIT_EFFECTIF=$_qb QBIT_VALEURS="$_qd $_qu $_qa $_qc $_qct $_qs $_qst"
# QBIT_NUIT : limites Turbo de qBittorrent pendant les heures creuses (DEBIT_HEURES_CREUSES), celles du jour remises au
# matin. auto = limites automatiques, au moins 8 Go de mémoire et connexion rapide (vérifiée par debit-auto.sh) ; true ; false.
QBIT_NUIT="${QBIT_NUIT:-auto}"; [[ "$QBIT_NUIT" =~ ^(auto|true|false)$ ]] || QBIT_NUIT=auto
QBIT_NUIT_EFFECTIF=$QBIT_NUIT
[[ "$QBIT_NUIT" == auto ]] && { [[ "$QBIT_PALIER" != auto ]] || (( ${_qb_kb:-0} < 7500000 )); } && QBIT_NUIT_EFFECTIF=false
# CHASSE_DEMANDE_GO : petits torrents C411 très demandés, ce nombre de Go par jour au plus (0 : jamais).
CHASSE_DEMANDE_GO="${CHASSE_DEMANDE_GO:-0}"; [[ "$CHASSE_DEMANDE_GO" =~ ^(0|5|10|20|50)$ ]] || CHASSE_DEMANDE_GO=0
# CHASSE_DUREE (heures, ou « toujours ») et CHASSE_JUSQUA (date, prioritaire) : comme le Turbo temporaire. À l'échéance,
# partage-ratio.sh dépose la demande qui retire les trois réglages : la chasse est coupée.
CHASSE_DUREE="${CHASSE_DUREE:-toujours}"; [[ "$CHASSE_DUREE" =~ ^(toujours|3|12|24|48|72|168)$ ]] || CHASSE_DUREE=toujours
CHASSE_JUSQUA="${CHASSE_JUSQUA-}"; [[ "$CHASSE_JUSQUA" =~ ^20[0-9]{2}-[01][0-9]-[0-3][0-9]T[0-2][0-9]:[0-5][0-9]$ ]] || CHASSE_JUSQUA=""
chasse_fin() {   # $1 = date de fin (ou vide), $2 = durée, $3 = état → échéance, même passée (0 = sans limite)
  local f d h
  [[ -n "$1" ]] && f=$(date -d "${1/T/ }" +%s 2>/dev/null) && { rm -f "$3"; echo "$f"; return 0; }
  [[ "$2" == toujours ]] && { rm -f "$3"; echo 0; return 0; }
  read -r d h 2>/dev/null < "$3" && [[ "$d" == "$2" && "$h" =~ ^[0-9]+$ ]] && { echo "$h"; return 0; }
  h=$(( $(date +%s) + $2 * 3600 )); mkdir -p "${3%/*}"; echo "$2 $h" > "$3"; echo "$h"
}
CHASSE_FIN=0
if (( CHASSE_DEMANDE_GO > 0 )); then CHASSE_FIN=$(chasse_fin "$CHASSE_JUSQUA" "$CHASSE_DUREE" /var/lib/arrmada/chasse-temporaire)
else rm -f /var/lib/arrmada/chasse-temporaire 2>/dev/null || true; fi
# Turbo quelque part (torrents gratuits ou qBittorrent) : les avis des accueils en tiennent compte
TURBO_ACTIF=false; [[ "$FREELEECH_PALIER" == turbo || "$QBIT_EFFECTIF" == turbo ]] && TURBO_ACTIF=true
TURBO_GRATUITS=false; [[ "$FREELEECH_PALIER" == turbo ]] && TURBO_GRATUITS=true
# TURBO_DUREE : Turbo temporaire (page Réglages), en heures. Tout est débridé jusqu'à l'échéance sans toucher aux réglages
# enregistrés ; ensuite debit-auto.sh dépose la demande qui retire TURBO_DUREE et relance le script.
# FREELEECH_PRIORITE : trackers privés en freeleech devant les autres (freeleech-priorite.py) ; auto = prioritaires, et les
# autres trackers privés mis de côté si le Turbo est actif ; prioritaire ; exclusif = tous les autres mis de côté ; false.
FREELEECH_PRIORITE="${FREELEECH_PRIORITE:-auto}"; [[ "$FREELEECH_PRIORITE" =~ ^(auto|prioritaire|exclusif|false)$ ]] || FREELEECH_PRIORITE=auto
TURBO_DUREE="${TURBO_DUREE:-non}"; [[ "$TURBO_DUREE" =~ ^(non|3|12|24|48|72|168)$ ]] || TURBO_DUREE=non
# TURBO_JUSQUA : la même chose jusqu'à une date et une heure (celle du navire), prioritaire sur la durée
TURBO_JUSQUA="${TURBO_JUSQUA-}"; [[ "$TURBO_JUSQUA" =~ ^20[0-9]{2}-[01][0-9]-[0-3][0-9]T[0-2][0-9]:[0-5][0-9]$ ]] || TURBO_JUSQUA=""
TURBO_FIN=$(turbo_fin "$TURBO_JUSQUA" "$TURBO_DUREE" /var/lib/arrmada/turbo-temporaire)
if (( TURBO_FIN > 0 )); then
  read -r FREELEECH_GO FREELEECH_PAR_JOUR FREELEECH_TAILLE_MAX <<<"$(freeleech_palier turbo)"
  TURBO_ACTIF=true TURBO_GRATUITS=true
fi
PARTAGE_PRIVE_JOURS="${PARTAGE_PRIVE_JOURS:-$_pj}"
PARTAGE_PRIVE_RATIO="${PARTAGE_PRIVE_RATIO:-$_pr}"
PARTAGE_PRIVE_JOURS_MAX="${PARTAGE_PRIVE_JOURS_MAX:-$_px}"
PARTAGE_ARCHIVE_GO="${PARTAGE_ARCHIVE_GO:-$_pa}"
RATIO_GARDE="${RATIO_GARDE:-auto}"
C411_ZEN="${C411_ZEN:-auto}"; [[ "$C411_ZEN" =~ ^(auto|true|false)$ ]] || C411_ZEN=auto
# TRACKERS_PERSO : réglages d'un tracker à part (page Réglages, onglet Peer-to-Peer, tableau en mode Expert) :
# « Nom=jours/ratio/sans fin » séparés par des virgules (nom de TRACKERS_REGLES sans « (API) », espaces en « _ » :
# une valeur sans espace se relit telle quelle dans reglages.conf ; champ vide = valeur
# commune ; sans fin = auto|oui|non). Le partage minimum ne descend jamais sous la règle du site.
TRACKERS_PERSO="${TRACKERS_PERSO-}"
[[ "$TRACKERS_PERSO" =~ ^([A-Za-z0-9+_.-]{1,40}=[0-9]{0,3}/[0-9]{0,2}(\.[0-9])?/(auto|oui|non)?(,|$))*$ ]] || { echo "[ArrMada][WARN] TRACKERS_PERSO illisible : ignoré." >&2; TRACKERS_PERSO=""; }
SITES_AUTRES_LANGUES="${SITES_AUTRES_LANGUES:-false}"
TRACKERS_AUTRES_LANGUES="${TRACKERS_AUTRES_LANGUES:-false}"   # page Réglages seulement : affiche les trackers privés des autres langues
TRACKERS_INSCRIPTIONS="${TRACKERS_INSCRIPTIONS:-true}"; [[ "$TRACKERS_INSCRIPTIONS" == false ]] || TRACKERS_INSCRIPTIONS=true   # inscriptions ouvertes des trackers privés (toutes les 6 h)
PARTAGE_BONUS="${PARTAGE_BONUS:-auto}"; [[ "$PARTAGE_BONUS" =~ ^(auto|true|false)$ ]] || PARTAGE_BONUS=auto
RATIO_GARDE_ABANDON_H="${RATIO_GARDE_ABANDON_H:-12}"
RATIO_GARDE_REPRISE_H="${RATIO_GARDE_REPRISE_H:-24}"
CROSS_SEED="${CROSS_SEED:-auto}"
FREELEECH="${FREELEECH:-auto}"
FREELEECH_GO="${FREELEECH_GO:-$_pf}"
FREELEECH_PAR_JOUR="${FREELEECH_PAR_JOUR:-$_pn}"
FREELEECH_TAILLE_MAX="${FREELEECH_TAILLE_MAX:-$_pt}"
FREELEECH_GARDE="${FREELEECH_GARDE:-auto}"; [[ "$FREELEECH_GARDE" =~ ^(auto|90|180|365|place|toujours)$ ]] || FREELEECH_GARDE=auto
C411_GRATUITS_VARIES="${C411_GRATUITS_VARIES:-false}"; [[ "$C411_GRATUITS_VARIES" == true ]] || C411_GRATUITS_VARIES=false
CONTENU_ADULTE="${CONTENU_ADULTE:-bibliotheque}"; [[ "$CONTENU_ADULTE" == partout ]] || CONTENU_ADULTE=bibliotheque
for _k in $REGLAGES_CLES; do [[ -v "REGLAGES_VALEUR[$_k]" ]] || REGLAGES_VALEUR[$_k]=${!_k-}; done   # page Réglages : le reste

# Tout film Radarr portant le tag "classique" est protégé, quels que soient
# la note, le nombre de vues ou l'espace disque. Géré via l'UI Radarr
# (Movies > sélection > Edit > Tags) ou pré-taggé au 1er lancement pour
# Matrix / Jurassic Park / Terminator (voir radarr_tag_classics()).

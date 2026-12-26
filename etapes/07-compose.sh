# shellcheck shell=bash
# ArrMada — 5. docker-compose.yml.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 5. DOCKER-COMPOSE.YML
###############################################################################
step "Génération de docker-compose.yml..."
# Authentik : son blueprint de démarrage crée le compte « akadmin ». On le remplace (monté à la même place, même
# contenu) pour que l'administrateur s'appelle « admin », comme sur tous les autres services. Sur une installation
# existante, l'ancien « akadmin » est renommé en « admin » par authentik_admin_account (même compte, même historique).
cat "${SCRIPT_DIR}/outils/authentik/bootstrap.yaml" > "${BASE_DIR}/authentik/bootstrap.yaml"
chmod 644 "${BASE_DIR}/authentik/bootstrap.yaml"

# Bouton « retour à l'accueil » (BOUTON_ACCUEIL) : module local de Traefik « pavillon », interprété par Traefik lui-même
# (rien à compiler ni à télécharger). Il glisse une languette (un lien et un peu de CSS, sans JavaScript) avant la fin
# des pages HTML des applis ; vidéos, musique, API et cadres passent sans y toucher. Toujours écrit (un module présent
# mais inutilisé ne coûte rien) ; activé par le middleware de l'entrée « web » et des adresses de secours (plus bas).
PAVILLON_DIR="${BASE_DIR}/traefik/plugins-local/src/github.com/arrmada/pavillon"
mkdir -p "$PAVILLON_DIR"
printf 'module github.com/arrmada/pavillon\n\ngo 1.22\n' > "${PAVILLON_DIR}/go.mod"
cat > "${PAVILLON_DIR}/.traefik.yml" <<'PAVILLONYML'
displayName: Pavillon ArrMada
type: middleware
import: github.com/arrmada/pavillon
summary: Ajoute aux pages web des applis un petit bouton de retour à l'accueil ArrMada.
testData:
  accueil: http://accueil.example.home/
PAVILLONYML
cat "${SCRIPT_DIR}/outils/pavillon/pavillon.go" > "${PAVILLON_DIR}/pavillon.go"
chmod -R a+rX "${BASE_DIR}/traefik"
# Lien « Accueil ArrMada » dans le menu de Jellyfin (aussi dans ses applis Android et TV, qui affichent l'interface
# web du serveur) : réglage « menuLinks » du config.json de l'interface. Le conteneur est recréé à chaque démarrage :
# ce petit lanceur l'écrit donc à chaque fois dans le fichier d'origine de l'image (toujours à jour après une mise à
# jour), puis démarre Jellyfin normalement. LIEN_ACCUEIL vide (bouton désactivé) = fichier d'origine intact.
mkdir -p "${BASE_DIR}/jellyfin"
cat > "${BASE_DIR}/jellyfin/lien-accueil.sh" <<'LIENJF'
#!/bin/sh
# lien-accueil.sh — généré par le script ArrMada : lanceur de Jellyfin (ajoute le lien « Accueil ArrMada » au menu).
f=/jellyfin/jellyfin-web/config.json
if [ -n "$LIEN_ACCUEIL" ] && [ -w "$f" ]; then
  sed -i "s|\"menuLinks\": *\[\]|\"menuLinks\": [$LIEN_ACCUEIL]|" "$f" || true
fi
exec /jellyfin/jellyfin "$@"
LIENJF
chmod 644 "${BASE_DIR}/jellyfin/lien-accueil.sh"

# Mémoire : plafond (mem_limit) sur les conteneurs qui peuvent s'emballer (Chromium de FlareSolverr : 3,9 Go vus, un
# transcodage Jellyfin, Invidious, MeTube, le cache de qBittorrent…). Au-delà, le noyau n'arrête que ce conteneur (il
# redémarre seul), au lieu de tuer au hasard Traefik, Authentik ou Pi-hole, sans qui plus rien ne répond. Plafonds
# larges : au-dessus des pics mesurés ; le cache disque compté dedans est rendu avant d'en arriver là.
cat > "${BASE_DIR}/docker-compose.yml" <<'COMPOSE'
version: "3.8"

networks:
  media_net:
    driver: bridge
    ipam:
      config:
        - subnet: __COMPOSE_SUBNET__

services:
  portainer:
    image: docker.io/portainer/portainer-ce:latest
    container_name: portainer
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.portainer.rule: Host(`portainer.${SSO_DOMAIN}`)
      traefik.http.routers.portainer.entrypoints: web
      traefik.http.routers.portainer.middlewares: authentik@docker
      traefik.http.services.portainer.loadbalancer.server.port: "9000"
    ports:
      - "127.0.0.1:9000:9000"   # nécessaire au bootstrap admin depuis l'hôte
    volumes:
      - ./portainer:/data
      - /run/user/__TARGET_UID__/podman/podman.sock:/var/run/docker.sock:ro
    networks: [media_net]

  pihole:
    image: docker.io/pihole/pihole:latest
    container_name: pihole
    hostname: pihole-${NODE_NAME}   # affiché dans l'interface Pi-hole (sinon l'ID du conteneur, ex. 8e0c12ecd302)
    restart: unless-stopped
    labels:
      traefik.enable: "true"
      traefik.http.routers.pihole.rule: Host(`pihole.${SSO_DOMAIN}`)
      traefik.http.routers.pihole.entrypoints: web
      traefik.http.routers.pihole.middlewares: authentik@docker
      traefik.http.services.pihole.loadbalancer.server.port: "80"
    environment:
      TZ: ${TZ}
      WEBPASSWORD: ""
      FTLCONF_webserver_api_password: ""   # Pi-hole v6 : pas de mot de passe propre (le SSO protège déjà l'accès)
      FTLCONF_webserver_domain: "pihole.${SSO_DOMAIN}"   # Pi-hole v6 renvoie 403 si l'en-tête Host ne correspond pas à son domaine web
      # Pi-hole v6 ignore /etc/dnsmasq.d/ par défaut (changement FTL) — sans
      # ça, le wildcard SSO ne charge jamais, silencieusement.
      FTLCONF_misc_etc_dnsmasq_d: "true"
      FTLCONF_dns_listeningMode: "all"   # sinon Pi-hole v6 ignore les requêtes arrivant via le port publié (réseau bridge)
    ports:
      # Lié à l'IP du LAN uniquement : publié sur 0.0.0.0:53, le DNAT de Podman intercepte aussi
      # les requêtes des conteneurs vers aardvark-dns (10.89.0.1:53) et casse la résolution interne.
      - "${NODE_IP}:53:53/tcp"
      - "${NODE_IP}:53:53/udp"
    volumes:
      - ./pihole/etc-pihole:/etc/pihole
      - ./pihole/etc-dnsmasq:/etc/dnsmasq.d
    networks: [media_net]

  homer:
    image: docker.io/b4bz/homer:latest
    container_name: homer
    restart: unless-stopped
    labels:
      # Volontairement PAS derrière Authentik : Homer n'est qu'un dashboard de liens (rien de
      # sensible en soi). Route par défaut de Traefik (priorité minimale) : tout ce qui n'est pas
      # un sous-domaine connu (jollyroger01.local, IP du LAN...) tombe sur Homer, port 80.
      traefik.enable: "true"
      traefik.http.routers.homer.rule: PathPrefix(`/`)
      traefik.http.routers.homer.priority: "1"
      traefik.http.routers.homer.entrypoints: web
      traefik.http.services.homer.loadbalancer.server.port: "8080"
      # Services du VPN (routes déclarées sur gluetun) : quand Gluetun (re)démarre, Traefik retire leurs adresses ; cette
      # route de secours (priorité 2, juste au-dessus de l'accueil) affiche alors « VPN en cours de reconnexion » au lieu
      # de l'accueil. vpn-erreur fait de même quand le service répond 502-504 (Bad Gateway). Définis ici : Homer, lui,
      # est toujours là.
      traefik.http.routers.vpn-indispo.rule: Host(`qbittorrent.${SSO_DOMAIN}`) || Host(`prowlarr.${SSO_DOMAIN}`) || Host(`bindery.${SSO_DOMAIN}`)
      traefik.http.routers.vpn-indispo.priority: "2"
      traefik.http.routers.vpn-indispo.entrypoints: web
      traefik.http.routers.vpn-indispo.service: homer
      traefik.http.routers.vpn-indispo.middlewares: vpn-indispo-page@docker
      traefik.http.middlewares.vpn-indispo-page.replacepath.path: /assets/indisponible.html
      traefik.http.middlewares.vpn-erreur.errors.status: "502-504"
      traefik.http.middlewares.vpn-erreur.errors.service: homer
      traefik.http.middlewares.vpn-erreur.errors.query: /assets/indisponible.html
      # Accueil en anglais : mêmes adresses, fichiers -en servis quand le cookie arrmada_lang vaut en (ou de, es, it, pt-BR : pas d'accueil dans ces langues), ou, sans choix fait,
      # quand le navigateur ne préfère pas le français (en-tête Accept-Language : de, es… ont l'anglais). Les deux versions ne sont jamais gardées en cache.
      traefik.http.routers.homer-en.rule: (PathRegexp(`^/assets/(config|admin|aide)\.yml$$`) || Path(`/assets/status.json`) || Path(`/assets/soutien.html`) || Path(`/assets/langue.txt`)) && (HeaderRegexp(`Cookie`, `arrmada_lang=(en|de|es|it|pt)`) || (!HeaderRegexp(`Accept-Language`, `^fr`) && !HeaderRegexp(`Cookie`, `arrmada_lang=fr`)))
      traefik.http.routers.homer-en.priority: "4"
      traefik.http.routers.homer-en.entrypoints: web
      traefik.http.routers.homer-en.service: homer
      traefik.http.routers.homer-en.middlewares: homer-en-fichier@docker,homer-frais@docker
      traefik.http.middlewares.homer-en-fichier.replacepathregex.regex: ^/assets/([a-z]+)\.([a-z]+)$$
      traefik.http.middlewares.homer-en-fichier.replacepathregex.replacement: /assets/$${1}-en.$${2}
      traefik.http.routers.homer-fr.rule: PathRegexp(`^/assets/(config|admin|aide)\.yml$$`) || Path(`/assets/status.json`) || Path(`/assets/soutien.html`) || Path(`/assets/langue.txt`) || Path(`/assets/langue.js`)
      traefik.http.routers.homer-fr.priority: "3"
      traefik.http.routers.homer-fr.entrypoints: web
      traefik.http.routers.homer-fr.service: homer
      traefik.http.routers.homer-fr.middlewares: homer-frais@docker
      traefik.http.middlewares.homer-frais.headers.customresponseheaders.Cache-Control: no-cache
      traefik.http.middlewares.homer-frais.headers.customresponseheaders.Vary: Cookie, Accept-Language
    volumes:
      - ./homer:/www/assets
    networks: [media_net]

  uptimekuma:
    image: docker.io/louislam/uptime-kuma:2
    container_name: uptimekuma
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.uptimekuma.rule: Host(`kuma.${SSO_DOMAIN}`)
      traefik.http.routers.uptimekuma.entrypoints: web
      traefik.http.routers.uptimekuma.middlewares: authentik@docker
      traefik.http.services.uptimekuma.loadbalancer.server.port: "3001"
    environment:
      UPTIME_KUMA_DB_TYPE: sqlite   # saute l'écran "choix de la base" de Kuma 2 (configuré ensuite par le script)
    volumes:
      - ./uptimekuma:/app/data
    networks: [media_net]

  seerr:
    image: ghcr.io/seerr-team/seerr:latest
    container_name: seerr
    restart: unless-stopped
    init: true
    labels:
      traefik.enable: "true"
      traefik.http.routers.seerr.rule: Host(`seerr.${SSO_DOMAIN}`)
      traefik.http.routers.seerr.entrypoints: web
      traefik.http.routers.seerr.middlewares: authentik@docker
      traefik.http.services.seerr.loadbalancer.server.port: "5055"
    environment:
      TZ: ${TZ}
      PORT: 5055
    volumes:
      - ./seerr:/app/config
    # Contrôles de santé espacés (60 s, Gluetun 30 s) : chacun écrit dans la base de Podman ; 34 par minute
    # occupaient le disque pour rien. Essais réduits d'autant : une panne se voit toujours en quelques minutes.
    healthcheck:
      test: ["CMD", "wget", "--no-verbose", "--tries=1", "--spider", "http://localhost:5055/api/v1/status"]
      interval: 60s
      timeout: 5s
      retries: 2
      start_period: 20s
    networks: [media_net]

  jellyfin:
    image: docker.io/jellyfin/jellyfin:latest
    container_name: jellyfin
    mem_limit: __JELLYFIN_MEM__   # 3 Go + le transcodage en mémoire vive (compté dans le plafond)
    restart: unless-stopped
    # Pas de "user:" : en rootless, le root du conteneur = ton utilisateur hôte (droits corrects sur /srv/media et la config).
    # Volontairement PAS derrière Authentik : les applis TV/mobile ne savent pas passer une
    # page de login web. Jellyfin a ses propres profils (cartes cliquables, sans mot de passe).
    labels:
      traefik.enable: "true"
      traefik.http.routers.jellyfin.rule: Host(`jellyfin.${SSO_DOMAIN}`)
      traefik.http.routers.jellyfin.entrypoints: web
      traefik.http.services.jellyfin.loadbalancer.server.port: "8096"
    # Lanceur : ajoute le lien « Accueil ArrMada » au menu (voir lien-accueil.sh), puis démarre Jellyfin.
    entrypoint: ["/bin/sh", "/arrmada/lien-accueil.sh"]
    environment:
      TZ: ${TZ}
      # Adresse annoncée aux applis qui cherchent un serveur sur le réseau (découverte, port 7359) : l'adresse IP, seule
      # comprise partout (les télés Android ne connaissent ni les noms .local ni, sans Pi-hole comme DNS, les .home).
      JELLYFIN_PublishedServerUrl: http://${NODE_IP}:8096
      LIEN_ACCUEIL: '__LIEN_ACCUEIL__'
    ports:
      - "8096:8096"
      - "7359:7359/udp"   # découverte : l'appli Jellyfin (télé, téléphone) trouve le serveur seule, rien à taper
__JELLYFIN_DRI__
    volumes:
      - ./jellyfin/config:/config
      - ./jellyfin/cache:/cache
      - ${MEDIA_ROOT}:/media
      - ./jellyfin/lien-accueil.sh:/arrmada/lien-accueil.sh:ro
__JELLYFIN_TMPFS__
    networks: [media_net]

  navidrome:
    image: docker.io/deluan/navidrome:latest
    container_name: navidrome
    restart: unless-stopped
    labels:
      traefik.enable: "true"
      traefik.http.routers.navidrome.rule: Host(`navidrome.${SSO_DOMAIN}`)
      traefik.http.routers.navidrome.entrypoints: web
      traefik.http.routers.navidrome.middlewares: authentik@docker
      # API Subsonic (/rest) hors SSO : les applis mobiles ne savent pas passer Authentik ;
      # elle exige de toute façon le login Navidrome.
      traefik.http.routers.navidrome-api.rule: Host(`navidrome.${SSO_DOMAIN}`) && PathPrefix(`/rest`)
      traefik.http.routers.navidrome-api.entrypoints: web
      traefik.http.routers.navidrome-api.priority: "100"
      traefik.http.routers.navidrome-api.service: navidrome
      traefik.http.services.navidrome.loadbalancer.server.port: "4533"
    environment:
      ND_MUSICFOLDER: /music
      # Analyse de la bibliothèque toutes les 3 h en plus de la surveillance en direct, qui ne voit pas ce qui arrive
      # sur un partage réseau (musique d'un NAS : NAS_MUSIQUE). Rapide : seuls les fichiers changés sont relus.
      ND_SCANNER_SCHEDULE: "@every 3h"
      ND_DEFAULTLANGUAGE: ${L_ISO2}   # langue de l'interface (LANGUE), pour les navigateurs qui n'en ont pas déjà choisi une
      # Thème par défaut : « AMusic », façon Apple Music (sombre, pochettes en grand, touches roses). Seulement pour les
      # navigateurs qui n'ont encore choisi aucun thème : un choix fait dans Navidrome (profil > Personnel) est gardé.
      ND_DEFAULTTHEME: "AMusic"
      ND_UIWELCOMEMESSAGE: "🏴‍☠️ Bienvenue à bord ! Toute la musique de la maison, et une douzaine de radios en direct (menu Radios)."
      # Plugins (posés et activés par le script) : biographies en français et images d'Apple Music, paroles synchronisées
      # cherchées en ligne (LRCLIB…) quand le fichier n'en a pas ; mix sonores d'AudioMuse-AI sur une machine puissante.
      ND_PLUGINS_ENABLED: "true"
      ND_AGENTS: ${ND_AGENTS}   # + audiomuseai en tête si AudioMuse-AI est installé (AUDIOMUSE)
      ND_LYRICSPRIORITY: ".lrc,.txt,embedded,nd-lyrics"
    volumes:
      - ./navidrome:/data
      - ${MEDIA_ROOT}/musique:/music:ro
    networks: [media_net]

  # [Plex] Lecteur Plex (PLEX, voir CONFIG) : retiré du compose s'il n'est pas choisi. Image officielle ; tourne comme
  # [Plex] Jellyfin en root du conteneur (= ton utilisateur), mêmes dossiers en lecture seule. PAS derrière Authentik :
  # [Plex] Plex a ses propres comptes (plex.tv) et ses applis TV/mobile ne savent pas passer une page de connexion web.
  plex:
    image: docker.io/plexinc/pms-docker:latest
    container_name: plex
    restart: unless-stopped
    mem_limit: __JELLYFIN_MEM__   # comme Jellyfin : 3 Go + le transcodage en mémoire vive (voir « Mémoire » plus haut)
    labels:
      traefik.enable: "true"
      traefik.http.routers.plex.rule: Host(`plex.${SSO_DOMAIN}`)
      traefik.http.routers.plex.entrypoints: web
      traefik.http.services.plex.loadbalancer.server.port: "32400"
    environment:
      TZ: ${TZ}
      PLEX_UID: "0"
      PLEX_GID: "0"
      # Adresse donnée aux applis Plex (télé, téléphone) pour joindre le serveur à la maison, sans passer par Internet
      ADVERTISE_IP: http://${NODE_IP}:32400/
    ports:
      - "32400:32400"   # applis Plex du réseau local
__PLEX_DRI__
    volumes:
      - ./plex:/config
      - ./plex/transcode:/transcode
      - ${MEDIA_ROOT}:/media:ro
    networks: [media_net]

  # [Airsonic] Lecteur de musique Airsonic-Advanced (AIRSONIC, voir CONFIG) : retiré du compose s'il n'est pas choisi.
  airsonic:
    image: lscr.io/linuxserver/airsonic-advanced:latest
    container_name: airsonic
    restart: unless-stopped
    cpu_shares: 512
    labels:
      traefik.enable: "true"
      traefik.http.routers.airsonic.rule: Host(`airsonic.${SSO_DOMAIN}`)
      traefik.http.routers.airsonic.entrypoints: web
      traefik.http.routers.airsonic.middlewares: authentik@docker
      # API Subsonic (/rest) hors SSO, comme Navidrome : les applis mobiles ne savent pas passer Authentik.
      traefik.http.routers.airsonic-api.rule: Host(`airsonic.${SSO_DOMAIN}`) && PathPrefix(`/rest`)
      traefik.http.routers.airsonic-api.entrypoints: web
      traefik.http.routers.airsonic-api.priority: "100"
      traefik.http.routers.airsonic-api.service: airsonic
      traefik.http.services.airsonic.loadbalancer.server.port: "4040"
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
      # Dossier de musique créé d'office au 1er démarrage ; podcasts et playlists dans sa configuration
      JAVA_OPTS: "-Dairsonic.defaultMusicFolder=/music -Dairsonic.defaultPodcastFolder=/config/podcasts -Dairsonic.defaultPlaylistFolder=/config/playlists -Dserver.forward-headers-strategy=native"
    volumes:
      - ./airsonic:/config
      - ${MEDIA_ROOT}/musique:/music:ro
    networks: [media_net]

  calibreweb:
    # Calibre-Web Automated : Calibre-Web + import automatique. Tout fichier posé dans import-livres (par Bindery ou à
    # la main) est converti si besoin, ajouté à la bibliothèque Calibre puis supprimé du dossier d'import.
    # La bibliothèque (metadata.db) est créée au 1er démarrage, qui prend ~2 min.
    image: docker.io/crocodilestick/calibre-web-automated:latest
    container_name: calibreweb
    mem_limit: 1g
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.calibreweb.rule: Host(`calibreweb.${SSO_DOMAIN}`)
      traefik.http.routers.calibreweb.entrypoints: web
      traefik.http.routers.calibreweb.middlewares: authentik@docker
      # OPDS (liseuses : login Calibre-Web) et synchro Kobo (jeton par utilisateur) hors SSO, pour la même raison.
      traefik.http.routers.calibreweb-apps.rule: Host(`calibreweb.${SSO_DOMAIN}`) && (PathPrefix(`/opds`) || PathPrefix(`/kobo`))
      traefik.http.routers.calibreweb-apps.entrypoints: web
      traefik.http.routers.calibreweb-apps.priority: "100"
      traefik.http.routers.calibreweb-apps.service: calibreweb
      traefik.http.services.calibreweb.loadbalancer.server.port: "8083"
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
    volumes:
      - ./cwa:/config
      - ${MEDIA_ROOT}/livres:/calibre-library
      - ${MEDIA_ROOT}/import-livres:/cwa-book-ingest
    networks: [media_net]

  # Invidious : YouTube sans pub ni pistage. invidious-companion récupère les vidéos auprès de YouTube (jetons PoToken,
  # déchiffrement des URL) : sans lui, YouTube bride le débit à ~20 Ko/s. Le lecteur web télécharge la vidéo directement
  # depuis le companion (chemin /companion de la même adresse, routé par Traefik) : 1080p/4K à pleine vitesse.
  # Les vidéos sortent par l'IP de la box, PAS par le VPN : YouTube bloque bien plus les IP de VPN que les IP résidentielles.
  invidious:
    image: quay.io/invidious/invidious:latest
    container_name: invidious
    mem_limit: 768m
    restart: unless-stopped
    labels:
      traefik.enable: "true"
      traefik.http.routers.invidious.rule: Host(`invidious.${SSO_DOMAIN}`)
      traefik.http.routers.invidious.entrypoints: web
      # Hors SSO : instance privée (LAN autorisé + Tailscale seulement) ; permet applis mobiles, API et flux RSS.
      traefik.http.services.invidious.loadbalancer.server.port: "3000"
    environment:
      INVIDIOUS_CONFIG: |
        db:
          dbname: invidious
          user: invidious
          password: ${INVIDIOUS_PG_PASSWORD}
          host: invidious-db
          port: 5432
        check_tables: true
        invidious_companion:
          - private_url: "http://invidious-companion:8282/companion"
            public_url: "${SCHEMA}://invidious.${SSO_DOMAIN}/companion"
        invidious_companion_key: "${INVIDIOUS_COMPANION_KEY}"
        hmac_key: "${INVIDIOUS_HMAC_KEY}"
        domain: invidious.${SSO_DOMAIN}
        external_port: 80
        https_only: false
        statistics_enabled: false
        registration_enabled: ${INVIDIOUS_INSCRIPTIONS}
        default_user_preferences:
          locale: ${L_TIRET}
          region: ${L_PAYS}
          quality: dash
          quality_dash: auto
          dark_mode: auto
          local: true
        disable_proxy: ["downloads"]   # bouton « Télécharger » masqué : MeTube fait mieux (vidéo HD avec le son, MP3 rapide)
    healthcheck:
      test: wget -nv --tries=1 --spider http://127.0.0.1:3000/api/v1/stats || exit 1
      interval: 60s
      timeout: 5s
      retries: 2
    depends_on: [invidious-db, invidious-companion]   # base pas encore prête au 1er démarrage : Invidious redémarre tout seul
    networks: [media_net]

  invidious-companion:
    image: quay.io/invidious/invidious-companion:latest
    container_name: invidious-companion
    mem_limit: 1g
    restart: unless-stopped
    labels:
      traefik.enable: "true"
      traefik.http.routers.invidious-companion.rule: Host(`invidious.${SSO_DOMAIN}`) && PathPrefix(`/companion`)
      traefik.http.routers.invidious-companion.entrypoints: web
      traefik.http.routers.invidious-companion.priority: "100"
      traefik.http.services.invidious-companion.loadbalancer.server.port: "8282"
    environment:
      SERVER_SECRET_KEY: ${INVIDIOUS_COMPANION_KEY}
    # Durcissement repris de la doc officielle ; le cache (scripts du lecteur YouTube) est en RAM, recréé au démarrage
    read_only: true
    cap_drop: [ALL]
    security_opt: ["no-new-privileges:true"]
    tmpfs: ["/var/tmp/youtubei.js"]
    networks: [media_net]

  metube:
    # MeTube : interface web de yt-dlp. On colle un lien (YouTube et ~1 800 autres sites), on choisit vidéo ou audio,
    # le fichier est téléchargé sur le serveur puis récupérable d'un clic. Vidéos dans youtube/, audio (MP3 avec titre,
    # artiste et pochette) dans musique/YouTube : Navidrome l'ajoute tout seul. Derrière Authentik (écrit sur le disque).
    # Ne passe pas par le VPN : rien à voir avec les torrents, et YouTube bloque souvent les adresses de VPN.
    image: ghcr.io/alexta69/metube:latest
    container_name: metube
    mem_limit: 1g
    restart: unless-stopped
    cpu_shares: 512   # conversions ffmpeg : cède la place à Jellyfin et Traefik
    labels:
      traefik.enable: "true"
      traefik.http.routers.metube.rule: Host(`metube.${SSO_DOMAIN}`)
      traefik.http.routers.metube.entrypoints: web
      traefik.http.routers.metube.middlewares: authentik@docker
      traefik.http.services.metube.loadbalancer.server.port: "8081"
    environment:
      TZ: ${TZ}
      UID: 1000                     # même UID interne que les autres services qui écrivent dans les médias
      GID: 1000
      UMASK: "022"
      DOWNLOAD_DIR: /downloads
      AUDIO_DOWNLOAD_DIR: /audio
      STATE_DIR: /state
      TEMP_DIR: /state/tmp
      DEFAULT_THEME: auto
      OUTPUT_TEMPLATE: "%(title)s.%(ext)s"
      DOWNLOAD_DIRS_INDEXABLE: "true"
      # VP9 préféré : ~30-40 % plus léger que le H.264 de YouTube à qualité égale, et lu partout depuis ~2020 (navigateurs,
      # Android, iPhone, TV, applis Jellyfin). « vcodec:vp9 » écarte aussi l'AV1 (pas de décodage matériel sur beaucoup
      # de TV et sur les iPhone d'avant le 15 Pro). Titre, artiste, date écrits dans le fichier.
      YTDL_OPTIONS: '{"updatetime": false, "format_sort": ["vcodec:vp9"], "postprocessors": [{"key": "FFmpegMetadata", "add_metadata": true}]}'
    volumes:
      - ./metube:/state
      - ${MEDIA_ROOT}/youtube:/downloads
      - ${MEDIA_ROOT}/musique/YouTube:/audio
    networks: [media_net]

  invidious-db:
    image: docker.io/library/postgres:16-alpine
    container_name: invidious-db
    restart: unless-stopped
    stop_signal: SIGINT          # arrêt rapide : PostgreSQL déconnecte ses clients (SIGTERM attendait qu'ils partent)
    stop_grace_period: 60s
    # Moins d'écritures forcées sur le disque : au pire, une coupure de courant perd la dernière fraction de seconde
    # (jamais la base) ; points de reprise toutes les 15 min au lieu de 5
    command: ["postgres", "-c", "synchronous_commit=off", "-c", "checkpoint_timeout=15min"]
    environment:
      POSTGRES_DB: invidious
      POSTGRES_USER: invidious
      POSTGRES_PASSWORD: ${INVIDIOUS_PG_PASSWORD}
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -d invidious -U invidious"]
      interval: 60s
      timeout: 5s
      retries: 2
      start_period: 20s
    volumes:
      - ./invidious/db:/var/lib/postgresql/data
    networks: [media_net]

  # [AudioMuse] Analyse sonore de la musique (AUDIOMUSE, voir CONFIG) : AudioMuse-AI écoute chaque nouveau morceau la
  # [AudioMuse] nuit : mix de morceaux qui sonnent pareil dans Navidrome, playlists par ambiance, recherche en texte libre.
  # [AudioMuse] Ces trois services sont retirés du compose si la machine n'en a pas les moyens.
  audiomuse-db:
    image: docker.io/library/postgres:15-alpine   # version prévue par AudioMuse-AI
    container_name: audiomuse-db
    restart: unless-stopped
    stop_signal: SIGINT          # arrêt rapide : PostgreSQL déconnecte ses clients (SIGTERM attendait qu'ils partent)
    stop_grace_period: 60s
    # Moins d'écritures forcées sur le disque : au pire, une coupure de courant perd la dernière fraction de seconde
    # (jamais la base) ; points de reprise toutes les 15 min au lieu de 5
    command: ["postgres", "-c", "synchronous_commit=off", "-c", "checkpoint_timeout=15min"]
    environment:
      POSTGRES_DB: audiomusedb
      POSTGRES_USER: audiomuse
      POSTGRES_PASSWORD: ${AUDIOMUSE_PG_PASSWORD}
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -d audiomusedb -U audiomuse"]
      interval: 60s
      timeout: 5s
      retries: 2
      start_period: 20s
    volumes:
      - ./audiomuse/db:/var/lib/postgresql/data
    networks: [media_net]

  audiomuse:
    image: ${AUDIOMUSE_IMAGE}
    container_name: audiomuse
    restart: unless-stopped
    depends_on: [audiomuse-db]
    labels:
      traefik.enable: "true"
      traefik.http.routers.audiomuse.rule: Host(`audiomuse.${SSO_DOMAIN}`)
      traefik.http.routers.audiomuse.entrypoints: web
      traefik.http.routers.audiomuse.middlewares: authentik@docker
      traefik.http.services.audiomuse.loadbalancer.server.port: "8000"
    environment:
      SERVICE_TYPE: flask
      TZ: ${TZ}
      POSTGRES_HOST: audiomuse-db
      POSTGRES_PORT: "5432"
      POSTGRES_DB: audiomusedb
      POSTGRES_USER: audiomuse
      POSTGRES_PASSWORD: ${AUDIOMUSE_PG_PASSWORD}
      # Lus au 1er démarrage seulement (gardés ensuite dans sa base) : pas d'assistant de configuration à remplir
      MEDIASERVER_TYPE: navidrome
      NAVIDROME_URL: http://navidrome:4533
      NAVIDROME_USER: admin
      NAVIDROME_PASSWORD: ${AUTHENTIK_BOOTSTRAP_PASSWORD}
      AUDIOMUSE_USER: admin
      AUDIOMUSE_PASSWORD: ${AUTHENTIK_BOOTSTRAP_PASSWORD}
      API_TOKEN: ${AUDIOMUSE_API_TOKEN}
      TEMP_DIR: /app/temp_audio
    networks: [media_net]

  audiomuse-worker:
    image: ${AUDIOMUSE_IMAGE}
    container_name: audiomuse-worker
    restart: unless-stopped
    depends_on: [audiomuse-db]
    cpu_shares: 256   # analyse en tâche de fond : cède le processeur à Jellyfin et Navidrome
    environment:
      SERVICE_TYPE: worker
      TZ: ${TZ}
      POSTGRES_HOST: audiomuse-db
      POSTGRES_PORT: "5432"
      POSTGRES_DB: audiomusedb
      POSTGRES_USER: audiomuse
      POSTGRES_PASSWORD: ${AUDIOMUSE_PG_PASSWORD}
      # Lus au 1er démarrage seulement (gardés ensuite dans sa base) : pas d'assistant de configuration à remplir
      MEDIASERVER_TYPE: navidrome
      NAVIDROME_URL: http://navidrome:4533
      NAVIDROME_USER: admin
      NAVIDROME_PASSWORD: ${AUTHENTIK_BOOTSTRAP_PASSWORD}
      AUDIOMUSE_USER: admin
      AUDIOMUSE_PASSWORD: ${AUTHENTIK_BOOTSTRAP_PASSWORD}
      API_TOKEN: ${AUDIOMUSE_API_TOKEN}
      TEMP_DIR: /app/temp_audio
    networks: [media_net]

  gluetun:
    image: docker.io/qmcgaw/gluetun:latest
    container_name: gluetun
    restart: unless-stopped
    # Prioritaire quand le processeur sature (démarrage de toutes les applis) : sa vérification d'OpenVPN au démarrage
    # a 5 s pour répondre, sinon Gluetun s'arrête (vu une fois sur deux sur un mini-PC à 4 cœurs).
    cpu_shares: 2048
    labels:
      # qBittorrent/Prowlarr/Bindery partagent le network namespace de ce
      # conteneur (network_mode: container:gluetun) : ils n'ont pas leur
      # propre IP conteneur, donc leurs routes Traefik sont déclarées ICI.
      traefik.enable: "true"
      traefik.http.routers.qbittorrent.rule: Host(`qbittorrent.${SSO_DOMAIN}`)
      traefik.http.routers.qbittorrent.entrypoints: web
      traefik.http.routers.qbittorrent.middlewares: authentik@docker,vpn-erreur@docker
      traefik.http.routers.qbittorrent.service: qbittorrent
      traefik.http.services.qbittorrent.loadbalancer.server.port: "8080"
      traefik.http.routers.prowlarr.rule: Host(`prowlarr.${SSO_DOMAIN}`)
      traefik.http.routers.prowlarr.entrypoints: web
      traefik.http.routers.prowlarr.middlewares: authentik@docker,vpn-erreur@docker
      traefik.http.routers.prowlarr.service: prowlarr
      traefik.http.services.prowlarr.loadbalancer.server.port: "9696"
      traefik.http.routers.bindery.rule: Host(`bindery.${SSO_DOMAIN}`)
      traefik.http.routers.bindery.entrypoints: web
      traefik.http.routers.bindery.middlewares: authentik@docker,vpn-erreur@docker
      traefik.http.routers.bindery.service: bindery
      traefik.http.services.bindery.loadbalancer.server.port: "8787"
    cap_add: [NET_ADMIN]
    devices: ["/dev/net/tun:/dev/net/tun"]
    healthcheck:
      test: ["CMD", "/gluetun-entrypoint", "healthcheck"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 30s
    environment:
      VPN_SERVICE_PROVIDER: ${VPN_SERVICE_PROVIDER}
      VPN_TYPE: openvpn
      OPENVPN_USER: ${OPENVPN_USER}
      OPENVPN_PASSWORD: ${OPENVPN_PASSWORD}
      SERVER_COUNTRIES: ${SERVER_COUNTRIES}
      SERVER_REGIONS: ${SERVER_REGIONS:-}
      VPN_PORT_FORWARDING: ${VPN_PORT_FORWARDING:-off}
      PORT_FORWARD_ONLY: ${PF_ONLY:-false}
      # Port redirigé par PIA -> appliqué automatiquement à qBittorrent (WebUI en loopback, partage le réseau de Gluetun)
      VPN_PORT_FORWARDING_UP_COMMAND: /bin/sh -c 'wget -q -O /dev/null --tries=30 --waitretry=5 --retry-connrefused --post-data "json={\"listen_port\":{{PORTS}}}" http://127.0.0.1:8080/api/v2/app/setPreferences'
      OPENVPN_CUSTOM_CONFIG: ${OPENVPN_CUSTOM_CONFIG:-}
      FIREWALL_OUTBOUND_SUBNETS: __COMPOSE_SUBNET__,${LAN_SUBNET}
    ports:
      # Pas de binding loopback pour qBittorrent (8080) : aucun provisioning
      # hôte ne le contacte directement (accès web via Traefik uniquement).
      - "127.0.0.1:9696:9696"   # Prowlarr, nécessaire au provisioning hôte
      - "127.0.0.1:8787:8787"   # Bindery (idem)
      # Pas de port torrent publié sur l'hôte : les pairs entrent par le port redirigé du VPN (PIA), dans le tunnel.
      # Publier 6881 ici exposerait qBittorrent sur l'IP réelle de la box (en IPv6 notamment).
    volumes:
      - ./gluetun:/gluetun
    networks: [media_net]

  qbittorrent:
    image: lscr.io/linuxserver/qbittorrent:latest
    container_name: qbittorrent
    mem_limit: 2g
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    network_mode: "container:gluetun"
    depends_on: [gluetun]
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
      WEBUI_PORT: 8080
    volumes:
      - ./qbittorrent:/config
      - ${MEDIA_ROOT}/downloads:/data/downloads

  prowlarr:
    image: lscr.io/linuxserver/prowlarr:latest
    container_name: prowlarr
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    network_mode: "container:gluetun"
    depends_on: [gluetun]
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
    volumes:
      - ./prowlarr:/config

  flaresolverr:
    # Passe-Cloudflare de Prowlarr : ouvre dans un vrai navigateur sans écran (Chromium) les sites cachés derrière le
    # contrôle « Vérifions que vous êtes humain » de Cloudflare (EZTV…). Prowlarr ne le sollicite que pour les
    # sites qui affichent ce contrôle. Réseau de Gluetun : joint en localhost:8191, ses requêtes sortent par le VPN.
    image: ghcr.io/flaresolverr/flaresolverr:latest
    container_name: flaresolverr
    mem_limit: 1536m   # plafond : au-delà, seul ce conteneur est arrêté (voir « Mémoire » plus haut)
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    network_mode: "container:gluetun"
    depends_on: [gluetun]
    environment:
      TZ: ${TZ}
      LOG_LEVEL: info
      PORT: "8191"   # Byparr (PASSE_CLOUDFLARE=byparr) comme FlareSolverr : même port, même interface

  bindery:
    # Remplaçant de Readarr (abandonné en 2025, sa base de métadonnées ne répond plus) : suit des auteurs, cherche
    # via Prowlarr, télécharge via qBittorrent. Mode "External" : chaque livre est déposé dans import-livres et c'est
    # CWA qui le range dans la bibliothèque Calibre (une seule bibliothèque, lisible dans Calibre-Web).
    # Réseau de Gluetun (comme qBittorrent/Prowlarr) : joint les deux en localhost, métadonnées via le VPN.
    image: ghcr.io/vavallee/bindery:latest
    container_name: bindery
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    network_mode: "container:gluetun"
    depends_on: [gluetun]
    user: "1000:1000"   # même UID interne que qBittorrent/CWA : lit les téléchargements, écrit dans import-livres
    environment:
      TZ: ${TZ}
      BINDERY_API_KEY: ${BINDERY_API_KEY}           # graine de la clé API (1er démarrage seulement)
      BINDERY_DOWNLOAD_DIR: /data/downloads         # même chemin que dans qBittorrent : pas de correspondance à régler
      BINDERY_ALLOWED_HOSTS: bindery.${SSO_DOMAIN}
      BINDERY_TRUSTED_PROXY: __COMPOSE_SUBNET__     # Traefik : déjà authentifié par Authentik
    volumes:
      - ./bindery/config:/config
      # La bibliothèque de CWA, en LECTURE SEULE : Bindery n'y écrit rien (mode External, CWA range les livres) mais
      # la scanne pour voir arriver chaque livre et le marquer « obtenu » (sinon il reste « recherché » indéfiniment).
      - ${MEDIA_ROOT}/livres:/books:ro
      - ${MEDIA_ROOT}/downloads:/data/downloads
      - ${MEDIA_ROOT}/import-livres:/cwa-book-ingest

  crossseed:
    # Partage croisé (CROSS_SEED) : retrouve sur les trackers privés (via Prowlarr) les fichiers déjà téléchargés et
    # les ajoute à qBittorrent comme nouveaux torrents, par liens physiques dans downloads/cross-seed (aucune place en
    # plus, rien de retéléchargé). Sa configuration (config.js) est écrite par ce script. Joint Prowlarr et
    # qBittorrent par le nom « gluetun » (leurs pages n'acceptent que leurs noms connus).
    image: ghcr.io/cross-seed/cross-seed:6
    container_name: crossseed
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    user: "1000:1000"   # même UID interne que qBittorrent : lit ses fichiers et crée les liens
    command: daemon
    depends_on: [gluetun]
    environment:
      TZ: ${TZ}
    volumes:
      - ./crossseed:/config
      - ${MEDIA_ROOT}/downloads:/data/downloads   # même chemin que dans qBittorrent
    networks: [media_net]

  autobrr:
    # Torrents gratuits pour le ratio (FREELEECH) : lit les nouveautés des trackers privés (flux Torznab de Prowlarr)
    # et envoie à qBittorrent celles qui sont « freeleech », catégorie freeleech (hors bibliothèque). Compte admin, flux,
    # filtre : posés par ce script ; arrêt/reprise selon la place par partage-ratio.timer.
    image: ghcr.io/autobrr/autobrr:latest
    container_name: autobrr
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    user: "1000:1000"
    depends_on: [gluetun]
    labels:
      traefik.enable: "true"
      traefik.http.routers.autobrr.rule: Host(`autobrr.${SSO_DOMAIN}`)
      traefik.http.routers.autobrr.entrypoints: web
      traefik.http.routers.autobrr.middlewares: authentik@docker
      traefik.http.services.autobrr.loadbalancer.server.port: "7474"
    environment:
      TZ: ${TZ}
      AUTOBRR__HOST: 0.0.0.0
      AUTOBRR__CHECK_FOR_UPDATES: "false"
    ports:
      - "127.0.0.1:7474:7474"   # provisioning hôte (compte, flux, filtre) et partage-ratio.timer
    volumes:
      - ./autobrr:/config
    networks: [media_net]

  sonarr:
    image: lscr.io/linuxserver/sonarr:latest
    container_name: sonarr
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.sonarr.rule: Host(`sonarr.${SSO_DOMAIN}`)
      traefik.http.routers.sonarr.entrypoints: web
      traefik.http.routers.sonarr.middlewares: authentik@docker
      traefik.http.services.sonarr.loadbalancer.server.port: "8989"
    ports:
      - "127.0.0.1:8989:8989"   # loopback only : LAN passe par Traefik/Authentik, l'hôte garde l'accès direct pour le provisioning
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
    volumes:
      - ./sonarr:/config
      # Tout ${MEDIA_ROOT} d'un seul montage (chemins inchangés : /data/series, /data/downloads) : deux montages
      # séparés = deux "disques" pour le conteneur, les liens physiques échouent et chaque fichier est COPIÉ (place x2).
      - ${MEDIA_ROOT}:/data
    networks: [media_net]

  radarr:
    image: lscr.io/linuxserver/radarr:latest
    container_name: radarr
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.radarr.rule: Host(`radarr.${SSO_DOMAIN}`)
      traefik.http.routers.radarr.entrypoints: web
      traefik.http.routers.radarr.middlewares: authentik@docker
      traefik.http.services.radarr.loadbalancer.server.port: "7878"
    ports:
      - "127.0.0.1:7878:7878"
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
    volumes:
      - ./radarr:/config
      # Tout ${MEDIA_ROOT} d'un seul montage (chemins inchangés : /data/films, /data/downloads) : deux montages
      # séparés = deux "disques" pour le conteneur, les liens physiques échouent et chaque fichier est COPIÉ (place x2).
      - ${MEDIA_ROOT}:/data
    networks: [media_net]

  # Mode sourds et malentendants (SOURDS_MALENTENDANTS) : retiré du compose quand le mode est désactivé.
  bazarr:
    image: lscr.io/linuxserver/bazarr:latest
    container_name: bazarr
    mem_limit: 768m
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.bazarr.rule: Host(`bazarr.${SSO_DOMAIN}`)
      traefik.http.routers.bazarr.entrypoints: web
      traefik.http.routers.bazarr.middlewares: authentik@docker
      traefik.http.services.bazarr.loadbalancer.server.port: "6767"
    ports:
      - "127.0.0.1:6767:6767"   # loopback : configuration par ce script
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
    volumes:
      - ./bazarr:/config
      - ${MEDIA_ROOT}:/data   # mêmes chemins que Radarr/Sonarr (/data/films, /data/series) : rien à faire correspondre
    networks: [media_net]

  # [Whisper] Sous-titres écrits par le serveur (WHISPER) : retiré du compose quand il n'est pas installé.
  whisper:
    image: docker.io/onerahmet/openai-whisper-asr-webservice:latest
    container_name: whisper
    restart: unless-stopped
    cpu_shares: 64      # dernier servi : la lecture des films passe toujours avant
    cpus: ${WHISPER_CPUS}
    environment:
      ASR_ENGINE: faster_whisper
      ASR_MODEL: ${WHISPER_MODELE}
      ASR_MODEL_PATH: /cache/modeles
      ASR_QUANTIZATION: int8
      MODEL_IDLE_TIMEOUT: "600"   # modèle retiré de la mémoire après 10 min sans travail
      TZ: ${TZ}
    volumes:
      - ./whisper:/cache
    networks: [media_net]

  lidarr:
    image: lscr.io/linuxserver/lidarr:latest
    container_name: lidarr
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    labels:
      traefik.enable: "true"
      traefik.http.routers.lidarr.rule: Host(`lidarr.${SSO_DOMAIN}`)
      traefik.http.routers.lidarr.entrypoints: web
      traefik.http.routers.lidarr.middlewares: authentik@docker
      traefik.http.services.lidarr.loadbalancer.server.port: "8686"
    ports:
      - "127.0.0.1:8686:8686"
    environment:
      PUID: ${PUID}
      PGID: ${PGID}
      TZ: ${TZ}
    volumes:
      - ./lidarr:/config
      # Tout ${MEDIA_ROOT} d'un seul montage (chemins inchangés : /data/musique, /data/downloads) : deux montages
      # séparés = deux "disques" pour le conteneur, les liens physiques échouent et chaque fichier est COPIÉ (place x2).
      - ${MEDIA_ROOT}:/data
    networks: [media_net]

  postgresql:
    image: docker.io/library/postgres:16-alpine
    container_name: postgresql
    restart: unless-stopped
    stop_signal: SIGINT          # arrêt rapide : PostgreSQL déconnecte ses clients (SIGTERM attendait qu'ils partent)
    stop_grace_period: 60s
    # Moins d'écritures forcées sur le disque : au pire, une coupure de courant perd la dernière fraction de seconde
    # (jamais la base) ; points de reprise toutes les 15 min au lieu de 5
    command: ["postgres", "-c", "synchronous_commit=off", "-c", "checkpoint_timeout=15min"]
    environment:
      POSTGRES_DB: authentik
      POSTGRES_USER: authentik
      POSTGRES_PASSWORD: ${AUTHENTIK_PG_PASSWORD}
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -d authentik -U authentik"]
      interval: 60s
      timeout: 5s
      retries: 2
      start_period: 20s
    volumes:
      - ./authentik/postgresql:/var/lib/postgresql/data
    networks: [media_net]

  authentik-redis:
    image: docker.io/library/redis:alpine
    container_name: authentik-redis
    restart: unless-stopped
    healthcheck:
      test: ["CMD-SHELL", "redis-cli ping | grep -q PONG"]
      interval: 60s
      timeout: 5s
      retries: 2
      start_period: 10s
    volumes:
      - ./authentik/redis:/data
    networks: [media_net]

  # Interface web de la commande « appareils » (pare-feu : qui peut utiliser le serveur). Sans aucun droit : elle lit
  # appareils/etat.json et dépose des demandes que l'hôte revérifie (appareils-web.path). Réservée au groupe
  # « authentik Admins » ; le jeton ajouté par Traefik prouve que la requête est passée par Authentik.
  appareils-web:
    image: docker.io/library/python:3.13-alpine
    container_name: appareils-web
    restart: unless-stopped
    command: ["python", "-I", "/app/app.py"]
    labels:
      traefik.enable: "true"
      traefik.http.routers.appareils.rule: Host(`appareils.${SSO_DOMAIN}`)
      traefik.http.routers.appareils.entrypoints: web
      traefik.http.routers.appareils.middlewares: authentik@docker,appareils-jeton@docker
      traefik.http.routers.appareils.service: appareils
      traefik.http.routers.reglages.rule: Host(`reglages.${SSO_DOMAIN}`)
      traefik.http.routers.reglages.entrypoints: web
      traefik.http.routers.reglages.middlewares: authentik@docker,appareils-jeton@docker
      traefik.http.routers.reglages.service: appareils
      # Mot de passe oublié (lien de la page de connexion) : /oubli seulement, SANS Authentik (on ne peut plus s'y connecter)
      traefik.http.routers.oubli.rule: Host(`reglages.${SSO_DOMAIN}`) && PathPrefix(`/oubli`)
      traefik.http.routers.oubli.entrypoints: web
      traefik.http.routers.oubli.service: appareils
      traefik.http.middlewares.appareils-jeton.headers.customrequestheaders.X-Appareils-Token: ${APPAREILS_TOKEN}
__LIGHT_APPAREILS__
      traefik.http.services.appareils.loadbalancer.server.port: "8080"
    environment:
      APPAREILS_TOKEN: ${APPAREILS_TOKEN}
    volumes:
      - ./appareils/app:/app:ro
      - ./appareils:/data
      - ./reglages:/reglages
    read_only: true
    cpu_shares: 256
    networks: [media_net]

  # [Pont-web] Le Pont (INTERFACE, voir CONFIG) : interface unifiée, retirée du compose si elle n'est pas choisie. Derrière
  # [Pont-web] Authentik ; le jeton ajouté par Traefik prouve que le nom et le groupe viennent bien d'Authentik. Les clés
  # [Pont-web] des applis restent dans pont/data/services.json (lu ici), jamais envoyées au navigateur.
  pont-web:
    image: docker.io/library/python:3.13-alpine
    container_name: pont-web
    restart: unless-stopped
    command: ["python", "-I", "/app/app.py"]
    labels:
      traefik.enable: "true"
      traefik.http.routers.pont.rule: Host(`pont.${SSO_DOMAIN}`)
      traefik.http.routers.pont.entrypoints: web
      traefik.http.routers.pont.middlewares: authentik@docker,appareils-jeton@docker
      traefik.http.routers.pont.service: pont
      traefik.http.services.pont.loadbalancer.server.port: "8080"
__PONT_RACINE__
__PONT_INVITE__
    environment:
      APPAREILS_TOKEN: ${APPAREILS_TOKEN}
    volumes:
      - ./pont/app:/app:ro
      - ./pont/data:/data:ro
      - ${MEDIA_ROOT}/livres:/livres:ro   # bibliothèque Calibre : onglet « Livres » (lecture seule)
      - ./pont/envois:/envois   # seul dossier écrit : demandes d'envoi sur les liseuses (lues par arrmada-liseuse)
    read_only: true
    cpu_shares: 128
    networks: [media_net]

  traefik:
    image: docker.io/library/traefik:v3   # tag majeur : reste en v3.x (la syntaxe des règles/labels cassera en v4)
    container_name: traefik
    restart: unless-stopped
    command:
      # Routes lues dans un fichier généré par le script depuis les étiquettes ci-dessous (traefik-routes.py), et non
      # plus par la socket de Podman : ni sondage permanent, ni accès de Traefik à tous les conteneurs.
      - "--providers.file.directory=/etc/traefik/dynamique"
      - "--providers.file.watch=true"
      - "--entrypoints.web.address=:8080"
      # Compression de toutes les pages (middleware « compression » ci-dessous) : zstd/brotli (navigateurs actuels), gzip sinon
      - "--entrypoints.web.http.middlewares=compression@file__PAVILLON_WEB__"
      # Module local « pavillon » (bouton « retour à l'accueil », BOUTON_ACCUEIL), lu dans ./traefik/plugins-local
      - "--experimental.localPlugins.pavillon.moduleName=github.com/arrmada/pavillon"
      # Port 443 : uniquement pour renvoyer https:// vers http:// (voir labels ci-dessous). Certificat auto-signé de
      # Traefik : le navigateur affiche un avertissement si on tape https:// à la main ; les navigateurs en mode
      # « HTTPS d'abord » (Chrome, Firefox, Edge) retombent eux tout seuls sur http://.
      - "--entrypoints.websecure.address=:8443"
      - "--entrypoints.websecure.http.tls=true"
__SECOURS_CMD__
    labels:
      traefik.enable: "true"
      traefik.http.routers.https-vers-http.rule: PathPrefix(`/`)
      traefik.http.routers.https-vers-http.entrypoints: websecure
      traefik.http.routers.https-vers-http.tls: "true"
      traefik.http.routers.https-vers-http.middlewares: vers-http@docker
      traefik.http.routers.https-vers-http.service: noop@internal
      # Temporaire (302) et non permanent : si un jour un vrai certificat est ajouté, aucun navigateur n'aura gardé
      # en cache le renvoi vers http://.
      traefik.http.middlewares.vers-http.redirectscheme.scheme: http
      traefik.http.middlewares.vers-http.redirectscheme.permanent: "false"
      # Compression : Homer et MeTube envoient leurs fichiers sans compression (~750 Ko de CSS/JS chacun). Texte seulement
      # (jamais la vidéo, la musique ni les flux en direct) ; une réponse déjà compressée par l'appli est laissée telle quelle.
      traefik.http.middlewares.compression.compress.encodings: "zstd,br,gzip"
      # Bouton « retour à l'accueil » : sur les applis (liste des sous-domaines) à leur adresse habituelle, et sur toutes les
      # adresses de secours (http://IP:81xx), qui ramènent à l'accueil par l'adresse IP.
      traefik.http.middlewares.pavillon.plugin.pavillon.accueil: ${SCHEMA}://__PAVILLON_HOTE__${SSO_DOMAIN}/
      traefik.http.middlewares.pavillon.plugin.pavillon.domaine: ${SSO_DOMAIN}
      traefik.http.middlewares.pavillon.plugin.pavillon.sites: "__PAVILLON_SITES__"
      traefik.http.middlewares.pavillon-secours.plugin.pavillon.accueil: http://${NODE_IP}/
      traefik.http.middlewares.compression.compress.includedcontenttypes: "text/html,text/css,text/plain,text/javascript,application/javascript,application/json,application/manifest+json,image/svg+xml,application/xml,text/xml"
__LIGHT_AUTH__
__SECOURS_LABELS__
    ports:
      # Port 80 obligatoire : avec ":8080" dans l'URL, l'en-tête Host contient le port et Authentik
      # (mode forward_domain) ne reconnaît plus le domaine -> page "Not Found" sans CSS.
      - "80:8080"
      - "443:8443"   # https:// -> http:// (Homer et tous les *.${SSO_DOMAIN})
__SECOURS_PORTS__
    volumes:
      - ./traefik/dynamique:/etc/traefik/dynamique:ro
      - ./traefik/plugins-local:/plugins-local:ro
    networks: [media_net]

  authentik-server:
    image: ghcr.io/goauthentik/server:${AUTHENTIK_TAG:-2026.8.5}
    container_name: authentik-server
    restart: unless-stopped
    command: server
    labels:
      traefik.enable: "true"
      traefik.http.routers.authentik.rule: Host(`auth.${SSO_DOMAIN}`)
      traefik.http.routers.authentik.entrypoints: web
      traefik.http.services.authentik.loadbalancer.server.port: "9000"
      traefik.http.routers.authentik-outpost.rule: HostRegexp(`^[a-z0-9-]+\.${SSO_DOMAIN}$`) && PathPrefix(`/outpost.goauthentik.io/`)
      traefik.http.routers.authentik-outpost.entrypoints: web
      traefik.http.routers.authentik-outpost.service: authentik
      # Middleware forward-auth, référencée par tous les autres services via "authentik@docker"
      traefik.http.middlewares.authentik.forwardauth.address: http://authentik-server:9000/outpost.goauthentik.io/auth/traefik
      traefik.http.middlewares.authentik.forwardauth.trustForwardHeader: "true"
      traefik.http.middlewares.authentik.forwardauth.authResponseHeaders: X-authentik-username,X-authentik-groups,X-authentik-email,X-authentik-name,X-authentik-uid
    environment:
      AUTHENTIK_SECRET_KEY: ${AUTHENTIK_SECRET_KEY}
      AUTHENTIK_REDIS__HOST: authentik-redis
      AUTHENTIK_POSTGRESQL__HOST: postgresql
      AUTHENTIK_POSTGRESQL__USER: authentik
      AUTHENTIK_POSTGRESQL__NAME: authentik
      AUTHENTIK_POSTGRESQL__PASSWORD: ${AUTHENTIK_PG_PASSWORD}
      AUTHENTIK_WEB__WORKERS: 1   # 2 par défaut : ~250 Mo de RAM en moins, largement assez pour une famille
      AUTHENTIK_BOOTSTRAP_PASSWORD: ${AUTHENTIK_BOOTSTRAP_PASSWORD}
      AUTHENTIK_BOOTSTRAP_TOKEN: ${AUTHENTIK_BOOTSTRAP_TOKEN}
      AUTHENTIK_BOOTSTRAP_EMAIL: ${SSO_ADMIN_EMAIL}
      AUTHENTIK_DISABLE_UPDATE_CHECK: "true"
      AUTHENTIK_DISABLE_STARTUP_ANALYTICS: "true"
      AUTHENTIK_ERROR_REPORTING__ENABLED: "false"
    depends_on: [postgresql, authentik-redis]
    healthcheck:
      test: ["CMD", "ak", "healthcheck"]
      interval: 60s
      timeout: 10s
      retries: 4
      start_period: 60s
    ports:
      - "127.0.0.1:9100:9000"   # 9100 côté hôte : 9000 est déjà pris par Portainer (conflit sinon)
    volumes:
      - ./authentik/media:/media
      - ./authentik/bootstrap.yaml:/blueprints/system/bootstrap.yaml:ro   # compte « admin » (voir plus haut)
    networks: [media_net]

  authentik-worker:
    image: ghcr.io/goauthentik/server:${AUTHENTIK_TAG:-2026.8.5}
    container_name: authentik-worker
    restart: unless-stopped
    cpu_shares: 256   # tâche de fond : cède le processeur à Jellyfin/Traefik/Navidrome quand ils en ont besoin
    command: worker
    environment:
      AUTHENTIK_SECRET_KEY: ${AUTHENTIK_SECRET_KEY}
      AUTHENTIK_REDIS__HOST: authentik-redis
      AUTHENTIK_POSTGRESQL__HOST: postgresql
      AUTHENTIK_POSTGRESQL__USER: authentik
      AUTHENTIK_POSTGRESQL__NAME: authentik
      AUTHENTIK_POSTGRESQL__PASSWORD: ${AUTHENTIK_PG_PASSWORD}
      AUTHENTIK_WEB__WORKERS: 1   # 2 par défaut : ~250 Mo de RAM en moins, largement assez pour une famille
      AUTHENTIK_BOOTSTRAP_PASSWORD: ${AUTHENTIK_BOOTSTRAP_PASSWORD}
      AUTHENTIK_BOOTSTRAP_TOKEN: ${AUTHENTIK_BOOTSTRAP_TOKEN}
      AUTHENTIK_BOOTSTRAP_EMAIL: ${SSO_ADMIN_EMAIL}
      AUTHENTIK_DISABLE_UPDATE_CHECK: "true"
      AUTHENTIK_DISABLE_STARTUP_ANALYTICS: "true"
      AUTHENTIK_ERROR_REPORTING__ENABLED: "false"
    depends_on: [postgresql, authentik-redis]
    volumes:
      - ./authentik/media:/media
      - ./authentik/certs:/certs
      - ./authentik/bootstrap.yaml:/blueprints/system/bootstrap.yaml:ro
    networks: [media_net]
COMPOSE

# Substitution des variables non-interpolées par docker/podman-compose (subnet, uid)
sed -i "s|__COMPOSE_SUBNET__|${COMPOSE_SUBNET}|g" "${BASE_DIR}/docker-compose.yml"
sed -i "s|__TARGET_UID__|${TARGET_UID}|g" "${BASE_DIR}/docker-compose.yml"
# Bouton « retour à l'accueil » : middleware de l'entrée « web » (après la compression), sous-domaines décorés (toutes
# les applis qui ont une adresse de secours, sauf les pages Réglages et Appareils, qui ont déjà le leur ; plus
# AudioMuse) et lien du menu Jellyfin (.local : marche dans les deux modes, et dans les applis Jellyfin).
if [[ "$BOUTON_ACCUEIL" == true ]]; then
  PAVILLON_SITES=$( { printf '%s\n' "${!SECOURS_PORT[@]}" audiomuse; } | grep -vxE 'reglages|appareils|plex|pont' | sort -u | paste -sd, -)
  # Accueil de la languette : Le Pont (adresse nue du domaine) en interface unifiée, sinon l'accueil Homer
  _pav_hote="accueil."; [[ "$PONT_ACTIF" == true && "$INTERFACE" == unifie ]] && _pav_hote=""
  sed -i -e "s|__PAVILLON_WEB__|,pavillon@file|" -e "s|__PAVILLON_SITES__|${PAVILLON_SITES}|" -e "s|__PAVILLON_HOTE__|${_pav_hote}|" \
    -e "s|__LIEN_ACCUEIL__|{\"name\": \"Accueil ArrMada\", \"icon\": \"sailing\", \"url\": \"http://${NODE_NAME}.local/\"}|" \
    "${BASE_DIR}/docker-compose.yml"
else
  sed -i -e "s|__PAVILLON_WEB__||" -e "s|__PAVILLON_SITES__||" -e "s|__PAVILLON_HOTE__|accueil.|" -e "s|__LIEN_ACCUEIL__||" "${BASE_DIR}/docker-compose.yml"
fi
# ${SCHEMA} n'est pas dans .env.generated : podman-compose le laissait vide (languette vers « ://… », public_url du
# compagnon d'Invidious). Écrit en clair ici, comme les autres valeurs calculées par le script.
sed -i "s|\${SCHEMA}|${SCHEMA}|g" "${BASE_DIR}/docker-compose.yml"
# Même cas pour la langue et le pays des préréglages (LANGUE) : interface de Navidrome, langue et région d'Invidious
sed -i -e "s|\${L_ISO2}|${L_ISO2}|g" -e "s|\${L_TIRET}|${L_TIRET}|g" -e "s|\${L_PAYS}|${L_PAYS}|g" "${BASE_DIR}/docker-compose.yml"
# Accélération matérielle Intel/AMD : seulement si le GPU est présent (sinon le conteneur refuserait de démarrer)
# Passe-Cloudflare choisi (Réglages > Sites de recherche) : Byparr prend la place de FlareSolverr, sous le même nom
[[ "$PASSE_CF" == byparr ]] && sed -i 's|image: ghcr.io/flaresolverr/flaresolverr:latest|image: ghcr.io/thephaseless/byparr:latest|' "${BASE_DIR}/docker-compose.yml"
# Transcodage de Jellyfin en mémoire vive : palier selon la mémoire totale (moins de 6 Go : disque ; 6-12 Go : 1 Go ;
# 12-24 : 2 Go ; 24-48 : 4 Go ; au-delà : 8 Go), divisé par deux tant qu'il dépasse la moitié de la mémoire disponible
# (512 Mo au moins, sinon disque). Avec 2 min de morceaux déjà vus gardés et 3 min d'avance, un film converti à
# ~10 Mbit/s tient dans ~400 Mo. Cette mémoire compte dans le plafond de Jellyfin : il est relevé d'autant.
TRANSCODE_RAM_MO=0
if [[ "$JELLYFIN_TRANSCODE_RAM" == auto && "$LIGHT" != true ]]; then
  read -r _tot _dispo < <(awk '/^MemTotal:/{t=int($2/1024)} /^MemAvailable:/{a=int($2/1024)} END{print t+0, a+0}' /proc/meminfo)
  if   (( _tot < 6144 ));  then TRANSCODE_RAM_MO=0
  elif (( _tot < 12288 )); then TRANSCODE_RAM_MO=1024
  elif (( _tot < 24576 )); then TRANSCODE_RAM_MO=2048
  elif (( _tot < 49152 )); then TRANSCODE_RAM_MO=4096
  else TRANSCODE_RAM_MO=8192; fi
  while (( TRANSCODE_RAM_MO >= 512 && TRANSCODE_RAM_MO > _dispo / 2 )); do TRANSCODE_RAM_MO=$(( TRANSCODE_RAM_MO / 2 )); done
  (( TRANSCODE_RAM_MO >= 512 )) || TRANSCODE_RAM_MO=0
fi
if (( TRANSCODE_RAM_MO > 0 )); then
  sed -i "s|^__JELLYFIN_TMPFS__\$|    tmpfs: [\"/cache/transcodes:size=${TRANSCODE_RAM_MO}m\"]|" "${BASE_DIR}/docker-compose.yml"
  log "Jellyfin : transcodage en mémoire vive (${TRANSCODE_RAM_MO} Mo, ${_tot} Mo de mémoire dont ${_dispo} disponibles)."
else
  sed -i '/^__JELLYFIN_TMPFS__$/d' "${BASE_DIR}/docker-compose.yml"
fi
sed -i "s|__JELLYFIN_MEM__|$(( 3072 + TRANSCODE_RAM_MO ))m|g" "${BASE_DIR}/docker-compose.yml"
if [[ -d /dev/dri ]]; then
  sed -i '/^__JELLYFIN_DRI__$/c\    devices:\n      - /dev/dri:/dev/dri\n    group_add:\n      - keep-groups' "${BASE_DIR}/docker-compose.yml"
  sed -i '/^__PLEX_DRI__$/c\    devices:\n      - /dev/dri:/dev/dri\n    group_add:\n      - keep-groups' "${BASE_DIR}/docker-compose.yml"
else
  sed -i '/^__JELLYFIN_DRI__$/d; /^__PLEX_DRI__$/d' "${BASE_DIR}/docker-compose.yml"
fi
# Autres lecteurs (PLEX, AIRSONIC) et Le Pont (INTERFACE) : blocs retirés du compose s'ils ne sont pas choisis (données gardées sur le disque)
for _lecteur in plex:PLEX_ACTIF airsonic:AIRSONIC_ACTIF pont-web:PONT_ACTIF; do
  _n=${_lecteur%%:*}; _v=${_lecteur#*:}
  [[ "${!_v}" == true ]] && continue
  awk -v svc="$_n" -v tag="[${_n^}]" '/^[a-z]/{skip=0} /^  [a-z0-9-]+:[ ]*$/{n=$1; sub(/:$/,"",n); skip=(n==svc)} index($0, "  # " tag)==1{next} !skip' \
    "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp" && mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
done
# Le Pont à la place d'Homer sur l'adresse nue (http://<domaine>/), seulement en mode « unifie ». Homer reste la route par
# défaut de Traefik (priorité 1) : il garde http://<IP du serveur>/ et http://<nom>.local/, qui ne sont pas ce domaine.
if [[ "$PONT_ACTIF" == true && "$INTERFACE" == unifie ]]; then
  PONT_RACINE_LABELS="      traefik.http.routers.pont-racine.rule: Host(\`${SSO_DOMAIN}\`)
      traefik.http.routers.pont-racine.priority: \"10\"
      traefik.http.routers.pont-racine.entrypoints: web
      traefik.http.routers.pont-racine.middlewares: authentik@docker,appareils-jeton@docker
      traefik.http.routers.pont-racine.service: pont" awk '$0 == "__PONT_RACINE__" { print ENVIRON["PONT_RACINE_LABELS"]; next } { print }' \
    "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp" && mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
else
  sed -i '/^__PONT_RACINE__$/d' "${BASE_DIR}/docker-compose.yml"
fi
# Invité (INVITE) : deux routes du Pont SANS Authentik. /invite pose le cookie (bouton de la page de connexion) ; avec ce
# cookie, le Pont passe par la seconde route, sans le jeton d'Authentik : il n'y donne que la lecture (voir pont/app.py).
# Les autres applis, elles, n'ont pas de telle route : l'Invité n'y entre pas.
if [[ "$INVITE_ACTIF" == true ]]; then
  PONT_INVITE_LABELS="      traefik.http.routers.pont-invite-porte.rule: Host(\`pont.${SSO_DOMAIN}\`) && PathPrefix(\`/invite\`)
      traefik.http.routers.pont-invite-porte.priority: \"100\"
      traefik.http.routers.pont-invite-porte.entrypoints: web
      traefik.http.routers.pont-invite-porte.service: pont
      traefik.http.routers.pont-invite.rule: Host(\`pont.${SSO_DOMAIN}\`) && HeaderRegexp(\`Cookie\`, \`arrmada_invite=1\`)
      traefik.http.routers.pont-invite.priority: \"90\"
      traefik.http.routers.pont-invite.entrypoints: web
      traefik.http.routers.pont-invite.service: pont"
  # Même porte sur l'adresse de secours (http://IP:8120/invite, pour un appareil qui ne connaît pas le domaine) : sans
  # mot de passe, mais sans jeton non plus, donc en lecture seule comme ci-dessus. Le mot de passe commun, lui, reste
  # exigé pour tout le reste du port 8120 (et vaut alors connexion admin).
  [[ -n "${SECOURS_URL[pont]:-}" ]] && PONT_INVITE_LABELS+="
      traefik.http.routers.s-pont-invite-porte.rule: PathPrefix(\`/invite\`)
      traefik.http.routers.s-pont-invite-porte.priority: \"100\"
      traefik.http.routers.s-pont-invite-porte.entrypoints: s-pont
      traefik.http.routers.s-pont-invite-porte.middlewares: secours-propre@docker
      traefik.http.routers.s-pont-invite-porte.service: pont
      traefik.http.routers.s-pont-invite.rule: HeaderRegexp(\`Cookie\`, \`arrmada_invite=1\`)
      traefik.http.routers.s-pont-invite.priority: \"90\"
      traefik.http.routers.s-pont-invite.entrypoints: s-pont
      traefik.http.routers.s-pont-invite.middlewares: secours-propre@docker
      traefik.http.routers.s-pont-invite.service: pont"
  PONT_INVITE_LABELS="$PONT_INVITE_LABELS" awk '$0 == "__PONT_INVITE__" { print ENVIRON["PONT_INVITE_LABELS"]; next } { print }' \
    "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp" && mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
else
  sed -i '/^__PONT_INVITE__$/d' "${BASE_DIR}/docker-compose.yml"
fi
# Plex : réglages de départ, posés une seule fois (ensuite, ceux de Plex font foi ; il complète lui-même le fichier).
#   - accès sans compte depuis la maison et le réseau des conteneurs, le temps de « revendiquer » le serveur à la
#     première visite : arrmada-plex le referme dès que le serveur est relié à un compte plex.tv ;
#   - accès hors de la maison coupé (ArrMada n'est jamais exposé sur Internet) ; nom du navire ;
#   - analyse des dossiers en direct et toutes les heures (rien ne prévient Plex quand un film arrive).
if [[ "$PLEX_ACTIF" == true ]]; then
  _pp="${BASE_DIR}/plex/Library/Application Support/Plex Media Server"
  mkdir -p "$_pp" "${BASE_DIR}/plex/transcode"
  if [[ ! -s "${_pp}/Preferences.xml" ]]; then
    _nets=$(for _c in "$LAN_SUBNET" "$COMPOSE_SUBNET"; do
      python3 -I -c 'import ipaddress, sys; n = ipaddress.ip_network(sys.argv[1], strict=False); print(f"{n.network_address}/{n.netmask}")' "$_c"
    done | paste -sd, -)
    printf '<?xml version="1.0" encoding="utf-8"?>\n<Preferences allowedNetworks="%s" PublishServerOnPlexOnlineKey="0" FriendlyName="%s" ScheduledLibraryUpdatesEnabled="1" ScheduledLibraryUpdateInterval="3600" FSEventLibraryUpdatesEnabled="1" FSEventLibraryPartialScanEnabled="1" TranscoderTempDirectory="/transcode"/>\n' \
      "$_nets" "$(html_esc "$DISPLAY_NAME")" > "${_pp}/Preferences.xml"
    log "Plex : réglages de départ posés (à la première visite de ${SCHEMA}://plex.${SSO_DOMAIN} : se connecter à son compte plex.tv et revendiquer le serveur)."
  fi
fi
# arrmada-plex : finit de régler Plex une fois le serveur relié à un compte plex.tv (voir l'en-tête du fichier généré).
if [[ "$PLEX_ACTIF" == true ]]; then
cat "${SCRIPT_DIR}/outils/sbin/arrmada-plex" > /usr/local/sbin/arrmada-plex
_bib_series_plex=$BIB_SERIES; [[ "$LANGUE" == fr ]] && _bib_series_plex="Séries"   # Plex : avec l'accent, comme avant
sed -i "s|@SCRIPT_NAME@|${SCRIPT_NAME}|; s|@BASE@|${BASE_DIR}|; s|@USER@|${TARGET_USER}|; s|@MEDIA@|${MEDIA_ROOT}|; s|@LIBRES@|${CATALOGUE_LIBRE}|; s|@LANGPLEX@|${L_LOCALE}|; s|@BIB_FILMS@|${BIB_FILMS}|; s|@BIB_SERIES@|${_bib_series_plex}|; s|@BIB_LIBRES@|${BIB_LIBRES}|" /usr/local/sbin/arrmada-plex
chmod 755 /usr/local/sbin/arrmada-plex
cat > /etc/systemd/system/arrmada-plex.service <<PLEXSVC_EOF
[Unit]
Description=${DISPLAY_NAME} : fin des réglages de Plex
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-plex
Nice=10
PLEXSVC_EOF
cat > /etc/systemd/system/arrmada-plex.timer <<'PLEXTIMER_EOF'
[Unit]
Description=Plex : fin des réglages une fois le serveur relié à un compte plex.tv (toutes les 10 min)
[Timer]
OnBootSec=5min
OnUnitActiveSec=10min
[Install]
WantedBy=timers.target
PLEXTIMER_EOF
systemctl daemon-reload
systemctl enable --now arrmada-plex.timer >/dev/null 2>&1 || warn "Plex : fin des réglages toutes les 10 min non activée (arrmada-plex.timer)."
else
  systemctl disable --now arrmada-plex.timer >/dev/null 2>&1 || true
fi
# Ni mode sourds et malentendants, ni séries en VO sous-titrée : pas de Bazarr (bloc de service retiré du compose)
if [[ "$BAZARR_ACTIF" != true ]]; then
  awk '/^[a-z]/{skip=0} /^  [a-z0-9-]+:[ ]*$/{n=$1; sub(/:$/,"",n); skip=(n=="bazarr")} /^  # Mode sourds et malentendants/{next} !skip' \
    "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp" && mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
fi
# Whisper : retiré du compose s'il n'est pas installé
if [[ "$WHISPER_ACTIF" != true ]]; then
  awk '/^[a-z]/{skip=0} /^  [a-z0-9-]+:[ ]*$/{n=$1; sub(/:$/,"",n); skip=(n=="whisper")} /^  # \[Whisper\]/{next} !skip' \
    "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp" && mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
fi
[[ "$BAZARR_ACTIF" == true ]] && log "Sous-titres écrits par le serveur (Whisper) : $( [[ "$WHISPER_ACTIF" == true ]] && echo "installés, modèle ${WHISPER_MODELE}, ${WHISPER_CPUS} cœur(s) au plus" || echo "non installés" ) — ${WHISPER_RAISON}."
# Analyse sonore (AUDIOMUSE) : services retirés du compose si la machine n'en a pas les moyens
if [[ "$AUDIOMUSE_ACTIF" != true ]]; then
  awk '/^[a-z]/{skip=0} /^  [a-z0-9-]+:[ ]*$/{n=$1; sub(/:$/,"",n); skip=(n ~ /^audiomuse(-db|-worker)?$/)} /^  # \[AudioMuse\]/{next} !skip' \
    "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp" && mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
fi
log "Analyse sonore de la musique (AudioMuse-AI) : $( [[ "$AUDIOMUSE_ACTIF" == true ]] && echo "installée" || echo "non installée" ) — ${AUDIOMUSE_RAISON}."
# Empreinte apr1 du mot de passe d'administration ; « $ » doublé dans le compose, sinon podman-compose y voit une
# variable. Sert à la version légère et aux liens de secours. Celle du passage précédent est reprise tant qu'elle
# correspond au mot de passe : un nouveau sel à chaque passage changerait le compose et redémarrerait toute la stack.
_htpw_f="${BASE_DIR}/.empreinte-admin"; _htpw=""
if [[ -s "$_htpw_f" ]]; then
  _htpw=$(cat "$_htpw_f"); _sel=$(cut -d'$' -f3 <<<"$_htpw")
  [[ -n "$_sel" && "$(printf '%s' "$AUTHENTIK_BOOTSTRAP_PASSWORD" | openssl passwd -apr1 -salt "$_sel" -stdin 2>/dev/null)" == "$_htpw" ]] || _htpw=""
fi
if [[ -z "$_htpw" ]]; then
  _htpw=$(printf '%s' "$AUTHENTIK_BOOTSTRAP_PASSWORD" | openssl passwd -apr1 -stdin) || die "openssl passwd : empreinte du mot de passe impossible."
  ( umask 077; printf '%s\n' "$_htpw" > "$_htpw_f" )
fi
# Liens de secours (voir SECOURS_PORT) : un point d'entrée Traefik par service, sur son propre port.
SECOURS_LABELS="      # Liens de secours (sans DNS) : http://${NODE_IP}:81xx, voir SECOURS_PORT dans le script
      traefik.http.middlewares.secours-auth.basicauth.users: admin:${_htpw//\$/\$\$}
      traefik.http.middlewares.secours-auth.basicauth.realm: \"${DISPLAY_NAME} (secours)\"
      traefik.http.middlewares.secours-auth.basicauth.removeheader: \"true\"
      traefik.http.middlewares.secours-propre.headers.customrequestheaders.X-authentik-username: \"\"
      traefik.http.middlewares.secours-propre.headers.customrequestheaders.X-authentik-groups: \"\"
      traefik.http.middlewares.secours-propre.headers.customrequestheaders.X-authentik-email: \"\"
      traefik.http.middlewares.secours-propre.headers.customrequestheaders.X-authentik-name: \"\"
      traefik.http.middlewares.secours-propre.headers.customrequestheaders.X-authentik-uid: \"\"
      traefik.http.middlewares.secours-admin.headers.customrequestheaders.X-authentik-groups: authentik Admins
      traefik.http.middlewares.secours-nom-admin.headers.customrequestheaders.X-authentik-username: admin
${SECOURS_LABELS%$'\n'}"
SECOURS_CMD="${SECOURS_CMD%$'\n'}" SECOURS_PORTS="${SECOURS_PORTS%$'\n'}" SECOURS_LABELS="$SECOURS_LABELS" awk '
  $0 == "__SECOURS_CMD__"    { if (ENVIRON["SECOURS_CMD"] != "") print ENVIRON["SECOURS_CMD"]; next }
  $0 == "__SECOURS_PORTS__"  { if (ENVIRON["SECOURS_PORTS"] != "") print ENVIRON["SECOURS_PORTS"]; next }
  $0 == "__SECOURS_LABELS__" { print ENVIRON["SECOURS_LABELS"]; next }
  { print }' "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp"
mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
chmod 600 "${BASE_DIR}/docker-compose.yml"   # contient l'empreinte du mot de passe : lisible par TARGET_USER seul
# Version légère (LIGHT_MODE) : Authentik, Invidious et Uptime Kuma retirés du compose ; les routes protégées passent par
# l'identification intégrée à Traefik (middleware « connexion », basicauth) au lieu d'Authentik (« authentik »).
if [[ "$LIGHT" == true ]]; then
  LIGHT_AUTH_LABELS="      # Version légère : identification intégrée à Traefik (fenêtre du navigateur), à la place d'Authentik
      traefik.http.middlewares.connexion.basicauth.users: admin:${_htpw//\$/\$\$}
      traefik.http.middlewares.connexion.basicauth.realm: \"${DISPLAY_NAME}\"
      traefik.http.middlewares.connexion.basicauth.removeheader: \"true\"   # les applis ne voient pas le mot de passe"
  # Appareils : réservé au groupe d'administration, que seul Authentik fournissait. Ici, seul « admin » peut passer
  # l'identification : Traefik pose donc lui-même l'en-tête (il écrase toute valeur envoyée par le navigateur).
  LIGHT_APPAREILS_LABEL="      traefik.http.middlewares.appareils-jeton.headers.customrequestheaders.X-authentik-groups: authentik Admins"
  LIGHT_AUTH_LABELS="$LIGHT_AUTH_LABELS" LIGHT_APPAREILS_LABEL="$LIGHT_APPAREILS_LABEL" LIGHT_SANS="$LIGHT_SANS" awk '
    BEGIN { n = split(ENVIRON["LIGHT_SANS"], t, " "); for (i = 1; i <= n; i++) sans[t[i]] = 1 }
    $0 == "__LIGHT_AUTH__"      { print ENVIRON["LIGHT_AUTH_LABELS"]; next }
    $0 == "__LIGHT_APPAREILS__" { print ENVIRON["LIGHT_APPAREILS_LABEL"]; next }
    /^[a-z]/                    { skip = 0 }                                   # section de 1er niveau (networks, services...)
    /^  [a-z0-9-]+:[ ]*$/       { name = $1; sub(/:$/, "", name); skip = (name in sans) }   # début d un service
    !skip' "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp"
  mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
  chmod 600 "${BASE_DIR}/docker-compose.yml"   # contient l'empreinte du mot de passe : lisible par TARGET_USER seul
  sed -i 's/middlewares: authentik@docker/middlewares: connexion@docker/' "${BASE_DIR}/docker-compose.yml"
  # Sauf Portainer : son interface envoie son propre en-tête « Authorization: Bearer » à chaque requête, qui remplace
  # celui de l'identification du navigateur (Basic) → Traefik refuserait tout. Il garde donc son propre écran de
  # connexion (compte admin, même mot de passe, créé par ce script), robuste (essais limités).
  sed -i '/routers\.portainer\.middlewares: connexion@docker/d' "${BASE_DIR}/docker-compose.yml"
  log "Version légère (LIGHT_MODE=${LIGHT_MODE}) : sans Authentik, Invidious ni Uptime Kuma ; pages protégées par l'identification de Traefik."
else
  sed -i '/^__LIGHT_AUTH__$/d; /^__LIGHT_APPAREILS__$/d' "${BASE_DIR}/docker-compose.yml"
fi
# Sans téléchargements (TELECHARGEMENTS=false) : ni VPN ni chaîne torrent dans le compose (DL_SANS). Leurs routes Traefik
# partent avec eux (posées sur Gluetun ou sur leur propre service) ; leurs données restent dans ${BASE_DIR}.
if [[ "$DL" != true ]]; then
  DL_SANS="$DL_SANS" awk '
    BEGIN { n = split(ENVIRON["DL_SANS"], t, " "); for (i = 1; i <= n; i++) sans[t[i]] = 1 }
    /^[a-z]/                    { skip = 0 }
    /^  [a-z0-9-]+:[ ]*$/       { name = $1; sub(/:$/, "", name); skip = (name in sans) }
    !skip' "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp"
  mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
  chmod 600 "${BASE_DIR}/docker-compose.yml"
  log "Sans téléchargements (TELECHARGEMENTS=false) : ni VPN, ni qBittorrent, Prowlarr, Radarr, Sonarr, Lidarr, Bindery, Seerr, Bazarr."
fi

# Partage croisé (cross-seed) : config.js écrite depuis les trackers privés de Prowlarr (flux Torznab), réécrite à chaque
# passage et cross-seed relancé si elle change. Prowlarr injoignable : la configuration en place est gardée (ou, à la
# toute première installation, écrite sans tracker : complétée au provisioning, une fois Prowlarr prêt).
partage_croise_config() {
  [[ "$CROSS_SEED_ACTIF" == true ]] || return 0
  local f="${BASE_DIR}/crossseed/config.js" liste ancien nouveau
  if liste=$(curl -sf -m 30 -H "X-Api-Key: ${PROWLARR_API_KEY}" "http://127.0.0.1:9696/api/v1/indexer" 2>/dev/null \
      | jq -r --arg k "$PROWLARR_API_KEY" --arg non "$(awk -F'|' '$5 == "non" {print $1}' <<<"$TRACKERS_REGLES" | paste -sd'|')" '($non | split("|")) as $interdits
          | [.[]? | select(.enable and .protocol == "torrent" and .privacy != "public" and (.name as $n | $interdits | index($n) | not))
          | "http://gluetun:9696/\(.id)/api?apikey=\($k)" | @json] | join(", ")'); then :
  elif [[ -s "$f" ]]; then return 0
  else liste=""; fi
  nouveau=$(cat <<EOF
// Généré par ${SCRIPT_NAME} (Réglages > Partage et ratio) : réécrit à chaque passage, ne pas modifier ici.
module.exports = {
  torznab: [${liste}],
  sonarr: ["http://sonarr:8989/?apikey=${SONARR_API_KEY}"],
  radarr: ["http://radarr:7878/?apikey=${RADARR_API_KEY}"],
  useClientTorrents: true,
  torrentClients: ["qbittorrent:http://gluetun:8080"],
  action: "inject",
  linkDirs: ["/data/downloads/cross-seed"],
  linkType: "hardlink",
  linkCategory: "cross-seed",
  duplicateCategories: false,
  matchMode: "flexible",
  includeNonVideos: true,
  includeSingleEpisodes: false,
  seasonFromEpisodes: 1,
  outputDir: null,
  torrentDir: null,
  dataDirs: [],
  skipRecheck: true,
  delay: 60,
  searchCadence: "1 day",
  rssCadence: "30 minutes",
  excludeOlder: "450 days",
  excludeRecentSearch: "90 days",
  port: 2468,
  host: "0.0.0.0",
};
EOF
)
  ancien=$(cat "$f" 2>/dev/null) || ancien=""
  [[ "$ancien" == "$nouveau" ]] && return 0
  printf '%s\n' "$nouveau" > "$f"; chmod 600 "$f"
  mkdir -p "${MEDIA_ROOT}/downloads/cross-seed"
  user_unshare_chown 1000:1000 "${BASE_DIR}/crossseed" "$f" "${MEDIA_ROOT}/downloads/cross-seed"
  if user_podman container exists crossseed 2>/dev/null; then
    arrmada_appli restart crossseed >/dev/null 2>&1 && log "Partage croisé : configuration mise à jour, cross-seed relancé." || true
  fi
  return 0
}
partage_croise_config

# Partage et ratio : cross-seed et autobrr seulement s'ils sont actifs (CROSS_SEED / FREELEECH, voir CONFIG)
RATIO_SANS=""
[[ "$CROSS_SEED_ACTIF" == true ]] || RATIO_SANS+=" crossseed"
[[ "$FREELEECH_ACTIF" == true ]] || RATIO_SANS+=" autobrr"
if [[ "$DL" == true && -n "$RATIO_SANS" ]]; then
  RATIO_SANS="$RATIO_SANS" awk '
    BEGIN { n = split(ENVIRON["RATIO_SANS"], t, " "); for (i = 1; i <= n; i++) sans[t[i]] = 1 }
    /^[a-z]/                    { skip = 0 }
    /^  [a-z0-9-]+:[ ]*$/       { name = $1; sub(/:$/, "", name); skip = (name in sans) }
    !skip' "${BASE_DIR}/docker-compose.yml" > "${BASE_DIR}/docker-compose.yml.tmp"
  mv -f "${BASE_DIR}/docker-compose.yml.tmp" "${BASE_DIR}/docker-compose.yml"
  chmod 600 "${BASE_DIR}/docker-compose.yml"
fi

# Routes de Traefik : fichier généré depuis les étiquettes du compose tel qu'il vient d'être fini (Traefik le relit seul
# quand il change). Sans lui, plus aucune adresse ne répond : un échec arrête le script.
mkdir -p "${BASE_DIR}/scripts" "${BASE_DIR}/traefik/dynamique"
cat "${SCRIPT_DIR}/outils/scripts/traefik-routes.py" > "${BASE_DIR}/scripts/traefik-routes.py"
_routes=$(python3 "${BASE_DIR}/scripts/traefik-routes.py" "${BASE_DIR}/docker-compose.yml" "$ENV_FILE" "${BASE_DIR}/traefik/dynamique/routes.yml") \
  || die "Traefik : routes impossibles à tirer du docker-compose.yml (voir le message ci-dessus)."
log "Traefik : routes écrites (${_routes})."
chown -R "${TARGET_USER}:" "${BASE_DIR}/traefik/dynamique"; chmod 700 "${BASE_DIR}/traefik/dynamique"

own_root_items "$BASE_DIR"
# Dossiers de conteneurs qui tournent en UID interne 1000 non-root :
user_unshare_chown 1000:1000 "${BASE_DIR}/seerr" "${BASE_DIR}/authentik/media" "${BASE_DIR}/authentik/certs" "${BASE_DIR}/bindery" "${BASE_DIR}/bindery/config" "${BASE_DIR}/bindery/books" "${BASE_DIR}/crossseed" "${BASE_DIR}/autobrr"

# shellcheck shell=bash
# ArrMada — 9. Résumé final.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

###############################################################################
# 9. RÉSUMÉ FINAL
###############################################################################
# Lignes préfixées ${XL} : version complète seulement ; ${OL} : version légère seulement (retirées par le sed final).
if [[ "$LIGHT" == true ]]; then XL="@@-@@" OL=""; CX="l'identifiant"; else XL="" OL="@@-@@"; CX="le SSO"; fi
if [[ "$DL" == true ]]; then DX="" DO="@@-@@"; else DX="@@-@@" DO=""; fi
[[ -n "$NAVIRE_REF" ]] && NRL="" || NRL="@@-@@"   # référence du navire (ex. « Pirates des Caraïbes ») : seulement pour un nom de la flotte
cat <<EOF | sed '/^@@-@@/d'

================================================================
  Déploiement terminé — ${DISPLAY_NAME} (ArrMada ${ARRMADA_VERSION})
================================================================
${NRL}  Navire : ${NAVIRE_NOM} (${NAVIRE_REF})
  Accueil (sans mot de passe) : http://${NODE_NAME}.local
    (outils d'administration et page Réglages : menu « Administration » de l'accueil)

${XL}  SSO Authentik : ${SCHEMA}://auth.${SSO_DOMAIN}
${OL}  Version légère (LIGHT_MODE=${LIGHT_MODE}) : sans Authentik, Invidious ni Uptime Kuma (environ 1 Go de mémoire en moins).
${DO}  Sans téléchargements (TELECHARGEMENTS=false) : ni VPN ni torrents ; films, musique et livres = vos fichiers, le NAS et les œuvres libres.
${OL}  Connexion : fenêtre « identifiant / mot de passe » du navigateur sur chaque page d'administration
    Identifiant : admin   (le même sur tous les services)
    Mot de passe : ${AUTHENTIK_BOOTSTRAP_PASSWORD}
    (aussi dans ${ENV_FILE}, variable AUTHENTIK_BOOTSTRAP_PASSWORD ;
     oublié ? en root sur le serveur : arrmada-password ; pour le changer partout : arrmada-password change)

${XL}  Tous les services ci-dessous (sauf Jellyfin et Invidious, en accès libre
${XL}  depuis le LAN autorisé et Tailscale) passent par ce login, UNE fois par session
${XL}  (cookie partagé sur tout ${SSO_DOMAIN}). Ne fonctionne que si vos
${OL}  Tous les services ci-dessous (sauf Jellyfin, en accès libre depuis le LAN
${OL}  autorisé et Tailscale) demandent cet identifiant, une fois par adresse :
${OL}  laisse le navigateur l'enregistrer. Ne fonctionne que si vos
  appareils utilisent Pi-hole comme DNS (déjà le cas si configuré pour le
  blocage de pub — sinon, réglage à faire dans votre routeur, hors de portée
  de ce script).

  Portainer     : ${SCHEMA}://portainer.${SSO_DOMAIN}
  Pi-hole       : ${SCHEMA}://pihole.${SSO_DOMAIN}/admin/
  Appareils     : ${SCHEMA}://appareils.${SSO_DOMAIN}   (qui peut utiliser le serveur ; objets connectés bloqués)
$( [[ "$PONT_ACTIF" == true ]] && echo "  Le Pont       : ${SCHEMA}://pont.${SSO_DOMAIN}$( [[ "$INTERFACE" == unifie ]] && echo " et ${SCHEMA}://${SSO_DOMAIN}/ (à la place d'Homer, resté sur ${SCHEMA}://${NODE_IP}/)")   (interface unifiée ; mode ${INTERFACE}, à changer dans Réglages)" || echo "@@-@@" )
  Réglages      : ${SCHEMA}://reglages.${SSO_DOMAIN}   (modes et options en ligne, sans toucher au script)
${XL}  Uptime Kuma   : ${SCHEMA}://kuma.${SSO_DOMAIN}
  Jellyfin      : ${SCHEMA}://jellyfin.${SSO_DOMAIN}   (hors SSO ; votre profil puis « Se connecter », mot de passe vide)
                  secours sans Pi-hole : http://${NODE_NAME}.local:8096 (plus lent : résolution mDNS sur Windows/Android)
$( (( ${#MEMBRES[@]} )) && echo "                  comptes de la famille (préparés, DÉSACTIVÉS : à activer par les parents, doc 4.8) : ${MEMBRES[*]}" || echo "@@-@@" )
${DX}  Seerr         : ${SCHEMA}://seerr.${SSO_DOMAIN}
  Navidrome     : ${SCHEMA}://navidrome.${SSO_DOMAIN}
$( (( ${#MEMBRES[@]} )) && echo "                  comptes de la famille (identifiant = mot de passe, à changer dans Navidrome) : $(for m in "${MEMBRES[@]}"; do printf '%s  ' "${m,,}"; done)" || echo "@@-@@" )
$( [[ "$PLEX_ACTIF" == true ]] && echo "  Plex          : ${SCHEMA}://plex.${SSO_DOMAIN}/web   (hors SSO ; 1re visite depuis la maison : compte plex.tv, puis revendiquer le serveur)
                  ou http://${NODE_IP}:32400/web ; état : arrmada-plex etat ; code de https://plex.tv/claim : arrmada-plex lier CODE" || echo "@@-@@" )
$( [[ "$AIRSONIC_ACTIF" == true ]] && echo "  Airsonic      : ${SCHEMA}://airsonic.${SSO_DOMAIN}   (compte admin + mot de passe commun ; famille : identifiant = mot de passe)" || echo "@@-@@" )
  Calibre-Web   : ${SCHEMA}://calibreweb.${SSO_DOMAIN}
$( [[ "$PARTAGE_LIVRES" == true ]] && echo "                  livres à déposer : \\\\${NODE_NAME}.local\\Livres (Windows) ou smb://${NODE_NAME}.local/Livres, login admin" || echo "@@-@@" )
$( [[ -n "$NAS_FILMS$NAS_SERIES$NAS_MUSIQUE$NAS_LIVRES" ]] && echo "  NAS           : dossiers en lecture seule, état : arrmada-nas etat" || echo "@@-@@" )
$( [[ "$(findmnt -n -o FSTYPE --mountpoint "$MEDIA_ROOT" 2>/dev/null | tail -n1)" == fuse.mergerfs ]] && echo "  Stockage      : disques réunis ($(df -h --output=size,avail "$MEDIA_ROOT" | tail -n1 | awk '{print $1" dont "$2" libres"}')), état et éjection : arrmada-stockage (ou page Réglages)" || echo "@@-@@" )
${XL}  Invidious     : ${SCHEMA}://invidious.${SSO_DOMAIN}   (hors SSO ; YouTube sans pub)
  MeTube        : ${SCHEMA}://metube.${SSO_DOMAIN}      (télécharger une vidéo ou sa musique en MP3)
${DX}  qBittorrent   : ${SCHEMA}://qbittorrent.${SSO_DOMAIN}  (zéro friction après ${CX})
${DX}  Sonarr        : ${SCHEMA}://sonarr.${SSO_DOMAIN}       (zéro friction après ${CX})
${DX}  Radarr        : ${SCHEMA}://radarr.${SSO_DOMAIN}       (zéro friction après ${CX})
${DX}  Lidarr        : ${SCHEMA}://lidarr.${SSO_DOMAIN}       (zéro friction après ${CX})
${DX}  Bindery       : ${SCHEMA}://bindery.${SSO_DOMAIN}      (livres ; zéro friction après ${CX})
${DX}  Prowlarr      : ${SCHEMA}://prowlarr.${SSO_DOMAIN}     (zéro friction après ${CX})

  https:// tapé par erreur : renvoyé vers http:// (Homer et *.${SSO_DOMAIN}) ;
  avertissement de certificat possible si vous tapez https:// à la main.

${DX}  Téléchargements auto : profil « ${ARR_PROFILE_NAME} » (Radarr, Sonarr, Seerr) =
${DX}    ${ARR_QUALITE_TXT} (page Réglages, Films et séries)$( [[ "$VF_ONLY" == true ]] && echo ", VF uniquement" )
${DX}  Blockbusters : $( [[ "$BLOCKBUSTERS_ENABLED" == true ]] && echo "TMDb populaires (≥ ${BLOCKBUSTERS_MIN_VOTES} votes, note ≥ ${BLOCKBUSTERS_MIN_RATING})$( [[ "$BLOCKBUSTERS_IMDB_POPULAR" == true ]] && echo " + IMDb Popular"), tag « ${BLOCKBUSTERS_TAG} »" || echo "désactivés" )
${DX}  Séries à succès : $( [[ "$SERIES_POPULAIRES" == true ]] && echo "TVmaze (note ≥ ${SERIES_POPULAIRES_NOTE}, popularité ≥ ${SERIES_POPULAIRES_POPULARITE}, ${SERIES_POPULAIRES_PAR_SEMAINE}/semaine, 1re saison), tag « ${SERIES_TAG} », plafond ${SERIES_POPULAIRES_PLACE} $( [[ "$SERIES_POPULAIRES_PLACE_UNITE" == Go ]] && echo Go || echo '% du disque'), ménage $( [[ "$SERIES_POPULAIRES_MENAGE" == true ]] && echo "actif (jamais commencées : ${SERIES_POPULAIRES_JOURS} j)" || echo coupé )" || echo "désactivées (SERIES_POPULAIRES=false)" )
${DX}  Téléchargement auto : $( [[ "$AUTO_DOWNLOAD" == true ]] && echo "activé (AUTO_DOWNLOAD=true)" || echo "désactivé (AUTO_DOWNLOAD=false) : seuls les films/séries demandés dans Seerr arrivent" )
  Démo : $( [[ "$DEMO_MODE" == true ]] && echo "jeu d'œuvres libres posé (Blender, Kevin MacLeod, Gutenberg) ; DEMO_MODE=false pour le retirer" || echo "aucune (DEMO_MODE=true pour un jeu d'œuvres libres de droit)" )
${DX}  Débit Internet : $( case "${DEBIT_PRIORITE,,}" in false) echo "aucune limite automatique (DEBIT_PRIORITE=false)" ;; true) echo "torrents limités aux heures chargées (${DEBIT_PART_CHARGEES} %), vannes ouvertes ${DEBIT_HEURES_CREUSES} h (DEBIT_PRIORITE=true)" ;; *) echo "mesuré chaque lundi ; si moins de ${DEBIT_SEUIL_DESCENTE}/${DEBIT_SEUIL_MONTEE} Mb/s, torrents à ${DEBIT_PART_CHARGEES} % aux heures chargées, illimités ${DEBIT_HEURES_CREUSES} h" ;; esac )
${DX}    (état : ${BASE_DIR}/debit/etat.json ; journal : journalctl _SYSTEMD_USER_UNIT=debit-auto.service)
${OL}  Jellyfin (version légère) : transcodage vidéo coupé, les vidéos sont lues telles quelles (réseau local).
${DX}  Sous-titres : $( [[ "$SOURDS_MALENTENDANTS" == true ]] && echo "mode sourds et malentendants actif (Bazarr : ${SCHEMA}://bazarr.${SSO_DOMAIN}, français SDH en priorité$( [[ -z "$OPENSUBTITLES_USER" ]] && echo " ; OPENSUBTITLES_USER pour plus de SDH" )$( [[ "$WHISPER_ACTIF" == true ]] && echo " ; Whisper ${WHISPER_MODELE} en dernier recours" ))" || echo "ceux des fichiers seulement (SOURDS_MALENTENDANTS=true pour des sous-titres français automatiques)" )
  Lenteurs : lancer « stack-diag » (root) AU MOMENT où c'est lent : il dit si
    c'est le disque, le processeur, la RAM, le DNS, la connexion ou une appli.
  Bilan de santé : « arrmada-doctor-doctor » (root) — chaque point OK / ATTENTION / PANNE et quoi faire ;
    aussi sur la page Réglages (Santé du navire), refait chaque matin. Contacts extérieurs : arrmada-doctor-doctor contacts
  Mises à jour : dimanche 4 h$( [[ "$MAJ_SURVEILLEES" == true ]] && echo ", chaque nouvelle version vérifiée avant installation" ) ; une appli qui ne repart pas
    revient seule à sa version d'avant. Au moindre doute : mode dégradé, à valider. « arrmada-maj » : état, vérifier, accepter NOM, journal.
  ArrMada lui-même : nouvelle version vérifiée chaque jour, installée seulement sur demande (Santé du navire, ou
    « arrmada-navire mettre-a-jour ») : sauvegarde d'abord, retour tout seul à l'ancienne si la nouvelle échoue.
  Correctifs du système : chaque matin ; $( [[ "$REDEMARRAGE_AUTO" == true ]] && echo "redémarrage automatique la nuit suivante à ${REDEMARRAGE_HEURE} s'ils l'exigent" || echo "redémarrage à faire soi-même (REDEMARRAGE_AUTO=false)" ).

${XL}  IMPORTANT — à savoir sur le SSO, pas un bug, une vraie limite technique :
${XL}  qBittorrent et les apps *Arr n'ont RIEN à demander après le login
${XL}  Authentik (leur propre authentification est désactivée). En revanche,
${XL}  Portainer, Uptime Kuma, Navidrome, Calibre-Web et Seerr
${XL}  n'ont aucun moyen de déléguer leur propre compte à Authentik — vous passerez
${XL}  par Authentik UNE fois, PUIS par leur propre écran de connexion. Leur
${XL}  compte "admin" est déjà créé avec le même mot de passe qu'Authentik.
${OL}  IMPORTANT — à savoir sur la connexion (version légère) :
${OL}  qBittorrent et les apps *Arr n'ont RIEN à demander après l'identifiant
${OL}  du navigateur. Navidrome, Calibre-Web et Seerr ont en plus leur propre
${OL}  écran de connexion : compte "admin", même mot de passe. Portainer n'a QUE
${OL}  le sien (son interface est incompatible avec l'identifiant du navigateur).

${DX}  Clés API (aussi dans ${ENV_FILE}) :
${DX}    Sonarr   : ${SONARR_API_KEY}
${DX}    Radarr   : ${RADARR_API_KEY}
${DX}    Lidarr   : ${LIDARR_API_KEY}
${DX}    Bindery  : ${BINDERY_API_KEY}
${DX}    Prowlarr : ${PROWLARR_API_KEY}

  À faire manuellement (strict minimum) :
$( if [[ -n "${ADRESSE_FIXE:-}" ]]; then echo "    0. Adresse fixe du serveur : ${NODE_IP} (posée par ArrMada ; l'ancienne répond jusqu'au prochain redémarrage)."
     else printf '%s\n' "    0. Réserver l'adresse IP ${NODE_IP} du serveur dans la box (DHCP → réservation / bail statique), puis taper" \
       "       « ip-reservee », ou passer en adresse fixe (page Réglages, rubrique Réseau) : sinon, après une coupure," \
       "       Pi-hole et les adresses *.${SSO_DOMAIN} peuvent tomber."; fi )
    1. Vérifier que vos appareils utilisent Pi-hole comme DNS (sinon les
       sous-domaines ${SSO_DOMAIN} ne résoudront pas).
${XL}    2. Se connecter une fois à ${SCHEMA}://auth.${SSO_DOMAIN} (admin /
${XL}       mot de passe ci-dessus) pour vérifier que le SSO répond. Si la
${XL}       config automatique a échoué (log [WARN] plus haut), Applications >
${XL}       Providers/Outposts dans Authentik pour finir à la main.
${OL}    2. Ouvrir une page d'administration (ex. http://$( [[ "$DL" == true ]] && echo sonarr || echo pihole ).${SSO_DOMAIN}) :
${OL}       le navigateur demande admin / mot de passe ci-dessus ; l'enregistrer.
    3. $( [[ "$LIGHT" == true ]] || echo "Kuma/" )Navidrome/Calibre-Web : compte "admin" + mot de passe
       ci-dessus, déjà créé. Livres : suivre un auteur ou chercher un
       titre dans Bindery ; il arrive tout seul dans Calibre-Web. Un
       fichier posé dans ${MEDIA_ROOT}/import-livres$( [[ "$PARTAGE_LIVRES" == true ]] && echo " (dossier réseau Livres)" ) y est aussi ajouté.
${DX}    4. Seerr est déjà configuré (Jellyfin, Radarr, Sonarr, demandes
${DX}       auto-approuvées) : se connecter avec "admin" + mot de passe
${DX}       ci-dessus ; la famille : $( [[ -n "${JELLYFIN_PROFILES// /}" ]] && echo "profil \"${JELLYFIN_PROFILES%% *}\", mot de passe vide" || echo "son compte Jellyfin personnel" ). Si l'assistant
${DX}       apparaît quand même : serveur Jellyfin "jellyfin", port 8096.
$( if [[ -n "${JELLYFIN_PROFILES// /}" ]]; then printf '%s\n' \
"    5. Profils Jellyfin : \"${JELLYFIN_PROFILES}\" (mot de passe vide) créés. Jellyfin" \
"       récent affiche toujours le champ mot de passe : le laisser vide et" \
"       cliquer « Se connecter » (« Se souvenir de moi » : une seule fois) ;" \
"       autres profils : Jellyfin > Tableau de bord > Utilisateurs."
else printf '%s\n' \
"    5. Pas de profil partagé : chacun regarde avec son compte personnel," \
"       à allumer par les parents dans Jellyfin > Tableau de bord >" \
"       Utilisateurs (mot de passe et contrôle parental : doc 4.8)."
fi )
${XL}    6. Uptime Kuma surveille déjà chaque service : il ne reste qu'à
${XL}       choisir où recevoir les alertes (Paramètres > Notifications).
${OL}    6. L'état de chaque service est sur l'accueil (voyants, rafraîchis chaque minute).
${DX}    7. Ménage automatique $( [[ "$CLEANUP_ENABLED" == true ]] && echo ACTIF || echo "ÉTEINT ; allumé, il retire" ) (toutes les 2h) : nanars, films jamais vus
${DX}       depuis ${CLEANUP_UNWATCHED_DAYS} jours, puis les moins regardés si le disque dépasse ${CLEANUP_THRESHOLD_PERCENT} %.
${DX}       Les films tagués "classique" sont protégés (pas les blockbusters
${DX}       ajoutés automatiquement, sauf tag manuel) ; un film supprimé n'est
${DX}       jamais ré-ajouté par les listes. Voir ce qu'il fait :
${DX}       (en root) "journalctl _SYSTEMD_USER_UNIT=cleanup-by-space.service". Pour simuler sans
${DX}       rien supprimer : page Réglages, Ménage, « mode essai ».
${DX}    8. Vérifier la connexion VPN : page Réglages, Santé du navire (ou « arrmada-doctor »), ligne VPN
${XL}    9. Invidious : compte "admin" (mot de passe Authentik) créé et abonné aux
${XL}       chaînes INVIDIOUS_CHANNELS (haut du script) : leur dernière vidéo fait la
${XL}       page d'accueil « Populaire ». Chacun peut créer son compte (en haut à
${XL}       droite) et importer ses abonnements YouTube (Préférences > Importer,
${XL}       Google Takeout). Une fois les comptes de la famille créés,
${XL}       fermer les inscriptions : page Réglages, Famille.
$( [[ "$TV_FREEBOX" != false && "$TV_BOX" != freebox ]] && printf '%s\n' "" \
"  PAS DE FREEBOX DÉTECTÉE : ArrMada a été pensé, développé et testé derrière" \
"  une Freebox. L'essentiel fonctionne, mais rien n'est garanti pour :" \
"    - la TV en direct : $([[ "$TV_NET" == true ]] && echo "par Internet (moins de chaînes, flux moins stables)" || echo "indisponible ici (TV_INTERNET=false)") ;" \
"    - le blocage de la pub et les adresses *.${SSO_DOMAIN} sur tous les" \
"      appareils : régler le DNS de la box sur ${NODE_IP} (doc 3.6)." \
"  Box trop bridée ? Un routeur du commerce branché derrière elle devrait" \
"  contourner ses limites." \
" " )
  Déjà fait pour vous, rien à vérifier sauf curiosité :
${DX}    - Indexeurs publics FR/EN activés dans Prowlarr et poussés vers
${DX}      Sonarr/Radarr/Lidarr et Bindery (trackers privés : un champ chacun dans
${DX}      Réglages > Trackers privés, ce sont eux les meilleurs).
${DX}    - qBittorrent branché dans les 4 apps *Arr ; Sonarr/Radarr/Lidarr
${DX}      préviennent Jellyfin à chaque import (apparition immédiate).
    - Interfaces *Arr en français (dates JJ/MM/AAAA, semaine du lundi).
${DX}    - Blockbusters : liste(s) Radarr activée(s), ajout + recherche auto
${DX}      (réglages BLOCKBUSTERS_* en haut du script ; tag « ${BLOCKBUSTERS_TAG} »).
${DX}    - Profil « ${ARR_PROFILE_NAME} » (Radarr, Sonarr, Seerr) : qualité
${DX}      QUALITY_ALLOW_1080P, VF seulement si VF_ONLY=true (haut du script).
    - Tests de fin avec de vraies œuvres libres (aucun contenu simulé) :
      film « Elephants Dream » (Jellyfin), morceau de Kevin MacLeod (Navidrome),
      Jules Verne (Calibre-Web), Big Buck Bunny (torrent$( [[ "$LIGHT" == true ]] || echo ", Invidious" )).
${DX}    - Prowlarr : chaque lundi matin, nouveaux sites publics ajoutés, sites en panne depuis plus de
${DX}      ${PROWLARR_MAX_JOURS_ECHEC} jours retirés (prowlarr-entretien.timer).
${DX}    - Bindery : livres des auteurs suivis : ${BINDERY_AUTEURS:-aucun (BINDERY_AUTEURS vide)}.
${DX}    - Lidarr : discographie complète recherchée pour ${LIDARR_ARTISTS:-aucun artiste (LIDARR_ARTISTS vide)} ;
${DX}      qualité : artistes suivis en ${MUSIQUE_QUALITE_SUIVIS^^}, autres en ${MUSIQUE_QUALITE_AUTRES^^} (profils « ArrMada FLAC » / « ArrMada MP3 »).
    - Rangement : films par genre sous leur titre français (FILMS_PAR_GENRE, films-rangement.timer), séries
      « Série (année)/Saison 01/ », musique un dossier par album avec sa pochette, livres avec des genres en
      français et rangés par genre puis auteur dans ${MEDIA_ROOT}/livres-par-genre (livres-rangement.timer).
    - Navidrome : webradios du menu Radios (NAVIDROME_RADIOS : les 10 plus écoutées de France, NRJ, Rire et Chansons, Sketches).
    - TV en direct : $( [[ "$TV_BOX" == freebox ]] && echo "chaînes de la TNT de la Freebox dans Jellyfin (relais tv-freebox, guide xmltvfr.fr)." || echo "non (pas de Freebox détectée ; TV_FREEBOX=${TV_FREEBOX})." )$([[ "$TV_NET" == true ]] && echo " Par Internet : chaînes gratuites du pays (${L_LOCALE}), liste refaite chaque matin (tv-internet).")
    - MeTube : vidéos dans ${MEDIA_ROOT}/youtube, musique dans ${MEDIA_ROOT}/musique/YouTube (vue par Navidrome)$( [[ "$LIGHT" == true ]] && echo "." || echo " ;" )
${XL}      bouton « Télécharger » d'Invidious masqué (MeTube le remplace).
    - Terminal : message d'accueil (adresses, état, vérification de l'IP), commandes ll et ip-reservee, invite colorée.
${DX}    - Films "classiques" (Matrix/Jurassic Park/Terminator + note/votes
${DX}      élevés) protégés du ménage automatique. Marvel et le reste : tag
${DX}      "classique" à ajouter à la main dans Radarr si besoin.
    - Toutes les images en "latest", mises à jour automatiquement chaque
      dimanche à 04h (stack-update.timer : pull + redémarrage de la stack).
================================================================
EOF
if [[ "$TAILSCALE_ENABLED" == "true" ]]; then
cat <<EOF

$( if [[ "${TS_TAGUE:-false}" == true ]]; then cat <<EOT
  ACCÈS DISTANT DE SECOURS (Tailscale) — clé permanente (${TS_TAG}) : pas
  d'expiration, routes approuvées d'office (doc 3.7). Reste à faire UNE fois
  sur https://login.tailscale.com/admin :
EOT
else cat <<EOT
  ACCÈS DISTANT DE SECOURS (Tailscale) — 3 réglages à faire UNE fois sur
  https://login.tailscale.com/admin (sinon l'accès est limité ou s'arrête).
  Plus simple et définitif : la clé permanente (doc 3.7), qui fait 1 et 2.
    1. Machines > ${NODE_NAME} > ⋯ > "Disable key expiry" : sans ça, le
       serveur se déconnecte de Tailscale au bout de 180 jours.
    2. Machines > ${NODE_NAME} > ⋯ > "Edit route settings" : cocher
       ${NODE_IP}/32 (pages web à distance).
EOT
fi )
    3. DNS > Nameservers > Add nameserver > Custom : ${NODE_IP}, cocher
       "Restrict to domain" : ${SSO_DOMAIN}. Les adresses *.${SSO_DOMAIN}
       marchent alors partout, avec le même $( [[ "$LIGHT" == true ]] && echo "identifiant (admin)" || echo "login Authentik" ).
  Ensuite, de n'importe où (appli Tailscale allumée sur votre téléphone/PC) :
    - Terminal sans rien installer : console Tailscale > ${NODE_NAME} > "SSH"
    - Ou : ssh root@${NODE_NAME}   (connexion validée par votre compte Tailscale)
    - Pages web : accueil Homer sur ${SCHEMA}://accueil.${SSO_DOMAIN}, puis
      ${SCHEMA}://portainer.${SSO_DOMAIN}, ${SCHEMA}://jellyfin.${SSO_DOMAIN}, etc.
      (${NODE_NAME}.local ne marche qu'à la maison).
================================================================
EOF
fi
if [[ "$SOUTIEN_ACTIF" == true && -n "$SOUTIEN_LIENS" ]]; then
  printf '\n  ☕ ArrMada vous rend service ? Le soutenir : %s://accueil.%s/assets/soutien.html (menu Administration).\n' "$SCHEMA" "$SSO_DOMAIN"
fi

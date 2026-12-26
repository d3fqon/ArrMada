# shellcheck shell=bash
# ArrMada — Réglages de la page web : schéma, lecture de /etc/arrmada/reglages.conf.
# Lu par Projet_ArrMada_deploy-stack.sh (source) : mêmes variables et fonctions que le reste du script ;
# ne se lance pas seul.

# Réglages modifiables depuis la page web « Réglages » (http://reglages.<domaine>, administrateurs) : la liste ci-dessous
# (un réglage par ligne : nom de variable, type, bornes, texte affiché) décrit ce que la page montre et ce que
# arrmada-reglages accepte. Les valeurs choisies sur la page sont rangées dans /etc/arrmada/reglages.conf et lues ici.
# Priorité : variable passée au lancement (ex. DEMO_MODE=false ./script) > page web > valeur écrite dans la CONFIG.
# « expert »: true = réglage avancé, masqué en mode « Automatique » de la page (sa valeur du script s'applique).
# Ajouter un réglage : une ligne ici, et sa variable écrite VAR="${VAR:-défaut}" dans la CONFIG. Chaque rubrique
# est repliée sur la page (« resume » = ce qu'elle contient). « si » masque une option (ou une rubrique) sans objet :
# liste de conditions dont une suffit, ex. [{"CLE": ["true"]}, {"AUTRE": "*"}] ("*" = non vide). Les identifiants
# chemins de la machine, noms de machine, réseau et mot de passe admin n'y sont volontairement pas (une erreur y couperait
# l'accès à la page elle-même) : à changer dans le script
# (seules la clé Tailscale et les adresses d'un NAS y sont, pour les régler sans ouvrir le script).
REGLAGES_SCHEMA=$(<"${SCRIPT_DIR}/outils/reglages/schema.json")
# Traductions anglaises de la page Réglages : par rubrique (nom français) et par réglage (cle). Un réglage ajouté au
# schéma sans traduction s'affiche en français dans la page anglaise ; le déploiement le signale (« sans traduction »).
REGLAGES_EN=$(<"${SCRIPT_DIR}/outils/reglages/en.json")
REGLAGES_CONF=/etc/arrmada/reglages.conf
REGLAGES_CLES=$(grep -oE '"cle": "[A-Z0-9_]+"' <<<"$REGLAGES_SCHEMA" | cut -d'"' -f4 | tr '\n' ' ')
declare -A REGLAGES_SOURCE=()
REGLAGES_BOOLS=$(grep -E '"type": "bool"' <<<"$REGLAGES_SCHEMA" | grep -oE '"cle": "[A-Z0-9_]+"' | cut -d'"' -f4 | tr '\n' ' ')
REGLAGES_IGNORES=()
for _k in $REGLAGES_CLES; do [[ -v "$_k" ]] && REGLAGES_SOURCE[$_k]=lancement; done
if [[ -r "$REGLAGES_CONF" ]]; then
  while IFS= read -r _l || [[ -n "$_l" ]]; do
    [[ "$_l" == [A-Z]*=* ]] || continue
    _k=${_l%%=*}
    [[ " $REGLAGES_CLES " == *" $_k "* && -z "${REGLAGES_SOURCE[$_k]:-}" ]] || continue
    _v=${_l#*=}
    # Oui/non écrit à la main (True, yes, oui, 1…) : ramené à true/false ; autre chose : ignoré et dit (sinon
    # « TELECHARGEMENTS=True » coupait tous les téléchargements sans un mot)
    if [[ " $REGLAGES_BOOLS " == *" $_k "* && ! "$_v" =~ ^(true|false)$ ]]; then
      case "${_v,,}" in
        true|yes|y|oui|o|1|on|vrai) _v=true ;;
        false|no|n|non|0|off|faux) _v=false ;;
        *) REGLAGES_IGNORES+=("${_k}=${_v}"); continue ;;
      esac
    fi
    printf -v "$_k" '%s' "$_v"; REGLAGES_SOURCE[$_k]=page
  done < "$REGLAGES_CONF"
fi

#!/usr/bin/env bash
###############################################################################
# Projet_ArrMada_deploy-stack.sh — projet ArrMada (Arr + armada : la flotte *Arr)
# Déploiement one-click d'une stack multimédia + SSO sous
# Podman rootless, pour Debian 13 (Trixie). Générique et réutilisable tel
# quel sur plusieurs machines : le hostname (défini à l'install de Debian,
# ex. blackpearl, executor, jollyroger01… : chaque navire de la flotte bat son
# propre pavillon pirate) est lu dynamiquement et sert à dériver tout ce qui
# doit être propre à chaque machine (domaine SSO, noms des appareils, etc.) —
# rien n'est codé en dur pour une machine en particulier.
#
# À exécuter en root : bash Projet_ArrMada_deploy-stack.sh (installation en une ligne : voir README.md)
#
# Copyright (C) 2026 d3fqon, créateur d'ArrMada (https://github.com/d3fqon/ArrMada), et les contributeurs d'ArrMada
# LICENCE : GNU GPL version 3 (fichier LICENSE), avec conditions additionnelles (article 7, fichier NOTICE) : garder la
# mention de l'auteur, citer « Basé sur ArrMada, créé par d3fqon » dans un fork, garder « ArrMada » et le lien du
# projet là où ils s'affichent, signaler une version modifiée, et ne pas réutiliser
# le nom ArrMada pour un fork. Manuels et schémas : CC BY-SA 4.0 (fichier LICENSE-DOCS). Voir le manuel du capitaine,
# « Le code des pirates ».
# This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public
# License as published by the Free Software Foundation, version 3, with the additional terms in the NOTICE file.
# This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied
# warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.
#
# AVERTISSEMENT : ArrMada est un outil d'installation et d'organisation. Il ne fournit, n'héberge ni ne référence
# aucune œuvre. Télécharger ou partager une œuvre protégée sans l'accord de ses ayants droit est illégal en France et
# dans la plupart des pays, VPN ou non. L'utilisateur choisit seul ce qu'il demande au serveur et en porte l'entière
# responsabilité. Le logiciel est fourni « tel quel », sans garantie d'aucune sorte.
#
# HYPOTHÈSES (faute de précision dans la demande initiale, à adapter) :
#   - Le stockage média est local à la machine, sous MEDIA_ROOT (voir
#     CONFIG) : les téléchargements y arrivent. Une bibliothèque déjà rangée
#     sur un NAS (films, séries, musique, livres) s'y ajoute en lecture seule
#     par NAS_FILMS / NAS_SERIES / NAS_MUSIQUE / NAS_LIVRES (CONFIG ou page
#     Réglages, rubriques « Plus de place » et « Collection d'un NAS »), sans rien toucher sur le NAS.
#     Plus de place sans changer de disque : disques USB (marqués d'un dossier
#     ArrMada) et dossier d'appoint d'un NAS réunis au disque du serveur par
#     mergerfs (STOCKAGE_USB / STOCKAGE_NAS, voir CONFIG ; outil arrmada-stockage).
#   - La langue fr-FR des apps *Arr n'est PAS forcée via API : les IDs de
#     langue changent selon les versions et casser ça silencieusement est
#     pire qu'un réglage manuel de 10 secondes dans Settings > UI.
#   - Choix du VPN : Private Internet Access par défaut (VPN_PROVIDER dans la CONFIG, ou page Réglages,
#     rubrique VPN) ; Proton VPN, PrivateVPN, Surfshark, NordVPN, ExpressVPN, Windscribe, FastestVPN et
#     VPN Unlimited sont aussi possibles (Gluetun). Comparatif : doc 4.12.
###############################################################################
set -Eeuo pipefail
# Filet de sécurité global, posé dès la première ligne (y compris pour la CONFIG) : sous `set -e`, un échec inattendu arrête le
# script EN SILENCE si on ne l'intercepte pas explicitement. Ce trap
# affiche systématiquement la ligne, la commande qui a échoué, et son code
# de sortie — plus besoin de relancer en `bash -x` pour savoir où ça a
# coincé à chaque nouvelle panne.
on_error() {
  local exit_code=$? line_no="$1" cmd="$2" fichier="${3:-}"
  [[ "${BASHPID}" != "$$" ]] && return 0   # sous-shell ($(...)) : l'échec est géré par l'appelant
  echo -e "\e[1;31m[ArrMada][ERREUR FATALE]\e[0m Le script s'est arrêté à la ligne ${line_no}${fichier:+ de ${fichier}} (code de sortie ${exit_code})." >&2
  echo -e "\e[1;31m[ArrMada][ERREUR FATALE]\e[0m Commande en cause : ${cmd}" >&2
  echo -e "\e[1;33m[ArrMada]\e[0m Pour voir le détail complet de l'exécution jusqu'à ce point :" >&2
  echo -e "\e[1;33m[ArrMada]\e[0m   bash -x $0 2>&1 | tail -80" >&2
  echo -e "\e[1;33m[ArrMada]\e[0m Le script est idempotent : une fois corrigé, tu peux le relancer tel quel sans tout refaire." >&2
}
trap 'on_error ${LINENO} "${BASH_COMMAND}" "${BASH_SOURCE[0]#"${SCRIPT_DIR:-}/"}"' ERR
# Ne dépend pas de la façon dont le script est lancé (su, su -, sudo...) : "su" sans tiret
# garde le PATH de l'utilisateur d'origine, qui peut ne pas contenir /usr/sbin (sysctl, modprobe...).
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${PATH:-}"
export DEBIAN_FRONTEND=noninteractive   # apt sans questions ni bruit « debconf : impossible d'initialiser l'interface »
# Nom réel du fichier (cité dans les messages, la page Aide et les scripts générés : reste juste si on le renomme)
# et dossier où il se trouve (les manuels ArrMada_Manuel_Equipage* et ArrMada_Manuel_Capitaine*, français, -en et l'équipage en -de, -es, -it, -pt-BR, posés à côté sont publiés dans Homer).
SCRIPT_NAME="$(basename -- "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# Les étapes de l'installation (etapes/, lib/) et les outils posés sur le navire (outils/ : scripts, pages web, logos)
# sont à côté du script : l'archive d'installation les contient. Sans eux, rien ne peut être installé.
for _d in outils etapes lib; do [[ -d "${SCRIPT_DIR}/${_d}" ]] || { echo "ArrMada : dossier ${_d}/ introuvable à côté du script (${SCRIPT_DIR}). Installer avec la ligne d'installation du README (archive complète)." >&2; exit 1; }; done
# Version publiée (étiquette vX.Y.Z des versions GitHub) : arrmada-navire la compare chaque jour à la dernière sortie.
ARRMADA_VERSION="1.21.0"

# Les étapes de l'installation, dans l'ordre, lues dans ce même shell (variables et fonctions partagées). Chacune
# est un fichier du dossier etapes/ (les fonctions communes dans lib/) : on peut lire ou modifier une étape sans
# parcourir tout le reste. Applis lancées par Quadlet : machinerie/quadlet.py traduit le compose (etapes/08-services.sh).
# shellcheck source-path=SCRIPTDIR
# shellcheck source=etapes/00-reglages.sh
source "${SCRIPT_DIR}/etapes/00-reglages.sh"
# shellcheck source=etapes/01-config.sh
source "${SCRIPT_DIR}/etapes/01-config.sh"
# shellcheck source=lib/utilitaires.sh
source "${SCRIPT_DIR}/lib/utilitaires.sh"
# shellcheck source=etapes/02-systeme.sh
source "${SCRIPT_DIR}/etapes/02-systeme.sh"
# shellcheck source=etapes/03-podman.sh
source "${SCRIPT_DIR}/etapes/03-podman.sh"
# shellcheck source=etapes/04-arborescence.sh
source "${SCRIPT_DIR}/etapes/04-arborescence.sh"
# shellcheck source=etapes/05-stockage.sh
source "${SCRIPT_DIR}/etapes/05-stockage.sh"
# shellcheck source=etapes/06-preconfiguration.sh
source "${SCRIPT_DIR}/etapes/06-preconfiguration.sh"
# shellcheck source=etapes/07-compose.sh
source "${SCRIPT_DIR}/etapes/07-compose.sh"
# shellcheck source=etapes/08-services.sh
source "${SCRIPT_DIR}/etapes/08-services.sh"
# shellcheck source=etapes/09-menage.sh
source "${SCRIPT_DIR}/etapes/09-menage.sh"
# shellcheck source=etapes/10-entretien.sh
source "${SCRIPT_DIR}/etapes/10-entretien.sh"
# shellcheck source=etapes/11-surveillance.sh
source "${SCRIPT_DIR}/etapes/11-surveillance.sh"
# shellcheck source=etapes/12-lancement.sh
source "${SCRIPT_DIR}/etapes/12-lancement.sh"
# shellcheck source=etapes/13-provisioning.sh
source "${SCRIPT_DIR}/etapes/13-provisioning.sh"
# shellcheck source=etapes/14-authentik.sh
source "${SCRIPT_DIR}/etapes/14-authentik.sh"
# shellcheck source=etapes/15-tv-pages.sh
source "${SCRIPT_DIR}/etapes/15-tv-pages.sh"
# shellcheck source=etapes/16-tests.sh
source "${SCRIPT_DIR}/etapes/16-tests.sh"
# shellcheck source=etapes/17-demo.sh
source "${SCRIPT_DIR}/etapes/17-demo.sh"
# shellcheck source=etapes/18-resume.sh
source "${SCRIPT_DIR}/etapes/18-resume.sh"

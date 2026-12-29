#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
# ArrMada : machine virtuelle Proxmox VE en une commande / Proxmox VE virtual machine in one command
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
# Dans l'esprit des « Proxmox VE Helper Scripts » (community-scripts) : à lancer dans le shell de l'hôte Proxmox.
# In the spirit of the "Proxmox VE Helper Scripts" (community-scripts): run it in the Proxmox host shell.
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/d3fqon/ArrMada/main/proxmox/arrmada-vm.sh)"
#
# Ce qu'il fait / What it does:
#   1. télécharge l'image « cloud » de Debian 13 et vérifie son empreinte (SHA-512) ;
#   2. crée la VM : q35, UEFI avec Secure Boot, disque virtio, agent QEMU, démarrage avec l'hôte ;
#   3. lui donne un fichier cloud-init (snippet Proxmox) qui installe ArrMada au premier démarrage ;
#   4. la démarre, attend son adresse et affiche celle de l'assistant (une page web : langue, VPN, famille…).
#
# Une VM plutôt qu'un conteneur LXC : ArrMada fait tourner Podman sans root, nftables, Tailscale, zram et des
# réglages du noyau. Dans un LXC, tout cela demande des privilèges qui annulent l'isolation (nesting, keyctl,
# /dev/net/tun, plages d'identifiants), et plusieurs réglages du noyau y sont refusés.
# A VM rather than an LXC container: ArrMada runs rootless Podman, nftables, Tailscale, zram and kernel settings,
# which inside an LXC need privileges that defeat its isolation, and several kernel settings are refused there.
#
# Sans question (tout par variables) / Unattended (everything through variables):
#   ARRMADA_VM_AUTO=1 VM_ID=120 VM_NOM=blackpearl VM_COEURS=4 VM_RAM=8192 VM_DISQUE=128 VM_STOCKAGE=local-lvm \
#   VM_PONT=vmbr0 VM_VLAN= VM_CLE_SSH="ssh-ed25519 AAAA…" VM_CLOUDINIT=/root/arrmada.yaml VM_SNIPPETS=local bash arrmada-vm.sh
# VM_CLOUDINIT : un fichier cloud-init/arrmada.yaml rempli (installation sans assistant). Vide = assistant web.
# VM_CLOUDINIT: a filled cloud-init/arrmada.yaml (install without the wizard). Empty = web wizard.
#
# Licence GPL-3.0, comme ArrMada.
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
set -Eeuo pipefail

DEPOT_BRUT="${ARRMADA_DEPOT_BRUT:-https://raw.githubusercontent.com/d3fqon/ArrMada/main}"
PROFIL="${ARRMADA_PROFIL:-ArrMada}"            # le script d'ArrMageddOn passe « ArrMageddOn »
ETIQUETTE="${ARRMADA_ETIQUETTE:-arrmada}"
IMAGE_DOSSIER="https://cloud.debian.org/images/cloud/trixie/latest"
CACHE=/var/tmp/arrmada-pve
AUTO="${ARRMADA_VM_AUTO:-0}"

# ── Langue des messages : celle de l'hôte (français si LANG commence par fr) ──────────────────────────────────────
case "${LANG:-}${LC_ALL:-}" in fr*|*fr_*) FR=1 ;; *) FR=0 ;; esac
t() { if ((FR)); then printf '%s' "$1"; else printf '%s' "$2"; fi; }
VERT=$'\e[32m'; ROUGE=$'\e[31m'; JAUNE=$'\e[33m'; GRAS=$'\e[1m'; FIN=$'\e[0m'
[[ -t 1 ]] || { VERT=; ROUGE=; JAUNE=; GRAS=; FIN=; }
ok()   { echo " ${VERT}✔${FIN} $*"; }
info() { echo " ${GRAS}…${FIN} $*"; }
avert(){ echo " ${JAUNE}⚠${FIN} $*"; }
meurt(){ echo " ${ROUGE}✘${FIN} $*" >&2; exit 1; }

VM_CREEE=""
nettoyage() {
  local rc=$?
  if ((rc != 0)) && [[ -n "$VM_CREEE" ]]; then
    avert "$(t "Échec : la VM ${VM_CREEE} à moitié créée est supprimée." "Failed: the half-created VM ${VM_CREEE} is removed.")"
    qm destroy "$VM_CREEE" --purge >/dev/null 2>&1 || true
    [[ -n "${SNIPPET_CHEMIN:-}" ]] && rm -f "$SNIPPET_CHEMIN"
  fi
}
trap nettoyage EXIT
trap 'echo; meurt "$(t "Interrompu." "Interrupted.")"' INT TERM

entete() {
  ((AUTO)) || clear 2>/dev/null || true
  cat <<'LOGO'
     _              __  __           _
    / \   _ __ _ __|  \/  | __ _  __| | __ _
   / _ \ | '__| '__| |\/| |/ _` |/ _` |/ _` |
  / ___ \| |  | |  | |  | | (_| | (_| | (_| |
 /_/   \_\_|  |_|  |_|  |_|\__,_|\__,_|\__,_|   🏴‍☠️  Proxmox VE
LOGO
  echo
}

# ── Boîtes de dialogue (whiptail, comme les helper scripts) ; en mode AUTO, valeurs par défaut ────────────────────
TITRE="${PROFIL} · Proxmox VE"
demande() {  # demande VAR "question" "défaut"
  local __v="$1" __q="$2" __d="$3" __r
  if ((AUTO)); then printf -v "$__v" '%s' "$__d"; return 0; fi
  __r=$(whiptail --backtitle "$TITRE" --title "$TITRE" --inputbox "$__q" 10 70 "$__d" 3>&1 1>&2 2>&3) || meurt "$(t "Abandon." "Cancelled.")"
  printf -v "$__v" '%s' "$__r"
}
ouinon() { ((AUTO)) && return "${2:-0}"; whiptail --backtitle "$TITRE" --title "$TITRE" --yesno "$1" 12 70; }
choix() {    # choix VAR "question" défaut élément... (paires clé/description)
  local __v="$1" __q="$2" __d="$3" __r __l=(); shift 3
  if ((AUTO)); then printf -v "$__v" '%s' "$__d"; return 0; fi
  while (($#)); do __l+=("$1" "$2" "$([[ $1 == "$__d" ]] && echo ON || echo OFF)"); shift 2; done
  __r=$(whiptail --backtitle "$TITRE" --title "$TITRE" --radiolist "$__q" 18 74 8 "${__l[@]}" 3>&1 1>&2 2>&3) || meurt "$(t "Abandon." "Cancelled.")"
  printf -v "$__v" '%s' "$__r"
}

# ── Vérifications de l'hôte ──────────────────────────────────────────────────────────────────────────────────────
entete
((EUID == 0)) || meurt "$(t "À lancer en root, dans le shell de l'hôte Proxmox." "Run it as root, in the Proxmox host shell.")"
for c in qm pvesm pvesh curl sha512sum python3; do command -v "$c" >/dev/null || meurt "$(t "Commande « $c » absente : ce n'est pas un hôte Proxmox VE ?" "Command \"$c\" missing: is this a Proxmox VE host?")"; done
((AUTO)) || command -v whiptail >/dev/null || meurt "whiptail ?"
pve=$(pveversion 2>/dev/null | sed -n 's#^pve-manager/\([0-9]*\).*#\1#p')
[[ -z "$pve" || "$pve" -ge 8 ]] || meurt "$(t "Proxmox VE 8 ou plus est nécessaire (ici : $pve)." "Proxmox VE 8 or later is needed (here: $pve).")"
[[ "$(uname -m)" == x86_64 ]] || meurt "$(t "Hôte x86-64 seulement." "x86-64 hosts only.")"

# ── Valeurs par défaut, adaptées à l'hôte ────────────────────────────────────────────────────────────────────────
ram_hote=$(awk '/MemTotal/{print int($2/1024)}' /proc/meminfo)
coeurs_hote=$(nproc)
d_id="${VM_ID:-$(pvesh get /cluster/nextid)}"
# Nom : un navire de la flotte tiré au sort (mêmes listes que etapes/01-config.sh, NAVIRES_FR / NAVIRES_EN ;
# Albator pilote l'Atlantis en français, l'Arcadia ailleurs), modifiable en réglages avancés ou par VM_NOM.
if ((FR)); then navires=(jollyroger blackpearl hollandaisvolant queenannesrevenge executor devastator atlantis belem hermione)
else navires=(jollyroger blackpearl flyingdutchman queenannesrevenge executor devastator arcadia belem hermione); fi
d_nom="${VM_NOM:-${navires[RANDOM % ${#navires[@]}]}}"
d_coeurs="${VM_COEURS:-$(( coeurs_hote < 4 ? coeurs_hote : 4 ))}"
d_ram="${VM_RAM:-$(( ram_hote >= 16000 ? 8192 : 4096 ))}"
d_disque="${VM_DISQUE:-128}"
d_pont="${VM_PONT:-vmbr0}"
mapfile -t stock_images < <(pvesm status -content images 2>/dev/null | awk 'NR>1 && $3=="active"{print $1" "$2}')
((${#stock_images[@]})) || meurt "$(t "Aucun stockage actif n'accepte les disques de VM (contenu « images »)." "No active storage accepts VM disks (\"images\" content).")"
d_stockage="${VM_STOCKAGE:-}"
if [[ -z "$d_stockage" ]]; then
  d_stockage=$(printf '%s\n' "${stock_images[@]}" | awk '$1=="local-lvm"{print $1; exit}')
  [[ -n "$d_stockage" ]] || d_stockage=$(printf '%s\n' "${stock_images[0]}" | cut -d' ' -f1)
fi

if ouinon "$(t "Créer la VM ${PROFIL} avec les réglages par défaut ?

  • ${d_coeurs} cœurs, $((d_ram / 1024)) Go de mémoire, disque de ${d_disque} Go (alloué au fil de l'eau)
  • stockage ${d_stockage}, pont réseau ${d_pont}, VM n° ${d_id}
  • nom : ${d_nom} (adresse http://${d_nom}.local)

« Non » = réglages avancés." "Create the ${PROFIL} VM with the default settings?

  • ${d_coeurs} cores, $((d_ram / 1024)) GB of memory, ${d_disque} GB disk (thin-provisioned)
  • storage ${d_stockage}, network bridge ${d_pont}, VM #${d_id}
  • name: ${d_nom} (address http://${d_nom}.local)

\"No\" = advanced settings.")"; then
  VMID=$d_id NOM=$d_nom COEURS=$d_coeurs RAM=$d_ram DISQUE=$d_disque STOCKAGE=$d_stockage PONT=$d_pont VLAN="${VM_VLAN:-}" CPU=host
else
  demande VMID "$(t "Numéro de la VM" "VM ID")" "$d_id"
  demande NOM "$(t "Nom de la machine, tiré au sort parmi les navires de la flotte, ou tout autre (minuscules, chiffres, tirets ; numéro facultatif : blackpearl02) : il donne l'adresse http://<nom>.local" "Machine name, drawn from the fleet's ships, or any other (lowercase, digits, dashes; number optional: blackpearl02): it gives the address http://<name>.local")" "$d_nom"
  demande COEURS "$(t "Cœurs (4 conseillés)" "Cores (4 recommended)")" "$d_coeurs"
  demande RAM "$(t "Mémoire en Mo (4096 minimum, 8192 conseillés)" "Memory in MB (4096 minimum, 8192 recommended)")" "$d_ram"
  demande DISQUE "$(t "Disque en Go : système, applis, et films si pas de NAS (alloué au fil de l'eau)" "Disk in GB: system, apps, and movies if there is no NAS (thin-provisioned)")" "$d_disque"
  l=(); for s in "${stock_images[@]}"; do l+=("${s%% *}" "${s#* }"); done
  choix STOCKAGE "$(t "Stockage du disque" "Disk storage")" "$d_stockage" "${l[@]}"
  demande PONT "$(t "Pont réseau" "Network bridge")" "$d_pont"
  demande VLAN "$(t "VLAN (vide = aucun)" "VLAN (empty = none)")" "${VM_VLAN:-}"
  choix CPU "$(t "Type de processeur" "CPU type")" host \
    host "$(t "celui de l'hôte (conseillé : AVX pour l'analyse musicale)" "the host's (recommended: AVX for music analysis)")" \
    x86-64-v2-AES "$(t "générique (migration entre hôtes différents)" "generic (migration between different hosts)")"
fi
[[ "$VMID" =~ ^[0-9]+$ ]] || meurt "VM ID ?"
qm status "$VMID" >/dev/null 2>&1 && meurt "$(t "La VM ${VMID} existe déjà." "VM ${VMID} already exists.")"
[[ "$NOM" =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]] || meurt "$(t "Nom invalide : minuscules, chiffres et tirets." "Invalid name: lowercase letters, digits and dashes.")"
[[ "$COEURS" =~ ^[0-9]+$ && "$RAM" =~ ^[0-9]+$ && "$DISQUE" =~ ^[0-9]+$ ]] || meurt "$(t "Cœurs, mémoire et disque : des nombres." "Cores, memory and disk: numbers.")"
((RAM >= 4096)) || avert "$(t "Moins de 4 Go : ArrMada passera en version légère." "Less than 4 GB: ArrMada will switch to its light version.")"
((DISQUE >= 32)) || meurt "$(t "32 Go de disque au minimum." "32 GB of disk at least.")"
[[ -z "$VLAN" || "$VLAN" =~ ^[0-9]+$ ]] || meurt "VLAN ?"
ip link show "$PONT" >/dev/null 2>&1 || meurt "$(t "Pont réseau « $PONT » introuvable." "Network bridge \"$PONT\" not found.")"

# ── Clé SSH (facultative) ────────────────────────────────────────────────────────────────────────────────────────
CLE_SSH="${VM_CLE_SSH:-}"
((AUTO)) || demande CLE_SSH "$(t "Clé SSH publique pour entrer sur la VM (facultatif ; une ligne « ssh-ed25519 AAAA… »)" "Public SSH key to log into the VM (optional; one line \"ssh-ed25519 AAAA…\")")" "$CLE_SSH"
motif_cle='^(ssh-(ed25519|rsa)|ecdsa-sha2-nistp(256|384|521)|sk-(ssh-ed25519|ecdsa-sha2-nistp256)@openssh\.com) [A-Za-z0-9+/=]+( [A-Za-z0-9@._+-]*)?$'
[[ -z "$CLE_SSH" || "$CLE_SSH" =~ $motif_cle ]] \
  || meurt "$(t "Clé SSH illisible." "Unreadable SSH key.")"

# ── Fichier cloud-init : assistant web (par défaut) ou fichier rempli ───────────────────────────────────────────
SOURCE_CI="${VM_CLOUDINIT:-}"
if [[ -z "$SOURCE_CI" && "$AUTO" != 1 && "$PROFIL" == ArrMada ]]; then
  if ! ouinon "$(t "Installer avec l'assistant web ? (conseillé)

La VM démarre, puis une page web pose les questions : langue, VPN, famille…

« Non » = donner un fichier cloud-init/arrmada.yaml déjà rempli (installation sans aucune question)." "Install with the web wizard? (recommended)

The VM boots, then a web page asks the questions: language, VPN, family…

\"No\" = give an already filled cloud-init/arrmada.yaml (install without any question).")"; then
    demande SOURCE_CI "$(t "Chemin du fichier sur l'hôte Proxmox" "Path of the file on the Proxmox host")" "/root/arrmada.yaml"
  fi
fi
if [[ -z "$SOURCE_CI" && "$AUTO" != 1 && "$PROFIL" != ArrMada ]]; then
  demande SOURCE_CI "$(t "${PROFIL} s'installe sans assistant : chemin du fichier cloud-init rempli, sur l'hôte Proxmox" "${PROFIL} installs without the wizard: path of the filled cloud-init file, on the Proxmox host")" "/root/${ETIQUETTE}.yaml"
fi
[[ "$PROFIL" == ArrMada || -n "$SOURCE_CI" ]] || meurt "$(t "${PROFIL} : un fichier cloud-init rempli est obligatoire (VM_CLOUDINIT)." "${PROFIL}: a filled cloud-init file is required (VM_CLOUDINIT).")"
if [[ -n "$SOURCE_CI" ]]; then
  [[ -r "$SOURCE_CI" ]] || meurt "$(t "Fichier introuvable : $SOURCE_CI" "File not found: $SOURCE_CI")"
  head -n1 "$SOURCE_CI" | grep -q '^#cloud-config' || meurt "$(t "$SOURCE_CI ne commence pas par #cloud-config." "$SOURCE_CI does not start with #cloud-config.")"
  if [[ -n "${ARRMADA_CONTROLE_CI:-}" ]] && grep -qE "$ARRMADA_CONTROLE_CI" "$SOURCE_CI"; then
    meurt "$(t "$SOURCE_CI n'est pas rempli : il reste « $(grep -oE -m1 "$ARRMADA_CONTROLE_CI" "$SOURCE_CI") »." "$SOURCE_CI is not filled in: \"$(grep -oE -m1 "$ARRMADA_CONTROLE_CI" "$SOURCE_CI")\" is still there.")"
  fi
  ASSISTANT=0
else
  ASSISTANT=1
fi

# ── Stockage des snippets (fichiers cloud-init de Proxmox) ───────────────────────────────────────────────────────
SNIPPETS="${VM_SNIPPETS:-$(pvesm status -content snippets 2>/dev/null | awk 'NR>1 && $3=="active"{print $1; exit}' || true)}"
if [[ -z "$SNIPPETS" ]]; then
  contenu=$(pvesh get /storage/local --output-format json 2>/dev/null | sed -n 's/.*"content":"\([^"]*\)".*/\1/p')
  [[ -n "$contenu" ]] || meurt "$(t "Aucun stockage n'accepte les snippets, et le stockage « local » est introuvable. Ajouter « Snippets » au contenu d'un stockage (Centre de données → Stockage)." "No storage accepts snippets and storage \"local\" was not found. Add \"Snippets\" to a storage's content (Datacenter → Storage).")"
  if ((AUTO)) && [[ "${VM_ACTIVER_SNIPPETS:-0}" != 1 ]]; then
    meurt "$(t "Aucun stockage n'accepte les snippets : VM_ACTIVER_SNIPPETS=1 pour l'ajouter au stockage « local »." "No storage accepts snippets: VM_ACTIVER_SNIPPETS=1 to add it to storage \"local\".")"
  fi
  ouinon "$(t "Proxmox range les fichiers cloud-init dans un stockage qui accepte les « snippets ». Aucun ne le fait.

Ajouter « snippets » au stockage « local » (contenu actuel : ${contenu}) ?" "Proxmox keeps cloud-init files in a storage that accepts \"snippets\". None does.

Add \"snippets\" to storage \"local\" (current content: ${contenu})?")" || meurt "$(t "Abandon." "Cancelled.")"
  pvesm set local --content "${contenu},snippets"
  SNIPPETS=local
  ok "$(t "Snippets acceptés par le stockage « local »." "Storage \"local\" now accepts snippets.")"
fi
SNIPPET_NOM="${ETIQUETTE}-${VMID}.yaml"
SNIPPET_CHEMIN=$(pvesm path "${SNIPPETS}:snippets/${SNIPPET_NOM}")
mkdir -p "$(dirname "$SNIPPET_CHEMIN")"

# ── Fichier cloud-init de la VM ──────────────────────────────────────────────────────────────────────────────────
# Fichier d'ArrMada (assistant) ou fichier rempli, puis trois retouches :
#   - nom de la machine et fuseau horaire (celui de l'hôte, qui donne aussi le pays des préréglages) ;
#   - agent QEMU (Proxmox lit l'adresse de la VM et l'arrête proprement) ;
#   - clé SSH, si donnée ; avec l'assistant, ARRMADA_ASSISTANT=oui (la page web au lieu d'une installation muette).
info "$(t "Préparation du fichier cloud-init…" "Preparing the cloud-init file…")"
ci=$(mktemp); chmod 600 "$ci"
if ((ASSISTANT)); then
  modele=arrmada.yaml; ((FR)) || modele=arrmada-en.yaml
  curl -fsSL --retry 3 -o "$ci" "${DEPOT_BRUT}/cloud-init/${modele}" || meurt "$(t "Téléchargement de ${modele} impossible." "Could not download ${modele}.")"
  grep -q 'ARRMADA_ASSISTANT=non bash' "$ci" || meurt "$(t "${modele} inattendu (version ?)." "Unexpected ${modele} (version?).")"
  sed -i 's/ARRMADA_ASSISTANT=non bash/ARRMADA_ASSISTANT=oui bash/' "$ci"
else
  cp "$SOURCE_CI" "$ci"
fi
fuseau=$(timedatectl show -p Timezone --value 2>/dev/null || cat /etc/timezone 2>/dev/null || echo Etc/UTC)
if ((ASSISTANT)); then
  sed -i -E "s|^(# )?hostname: .*|hostname: ${NOM}|; s|^timezone: .*|timezone: ${fuseau}|" "$ci"
else
  nom_fichier=$(sed -n 's/^hostname: *//p' "$ci" | head -1)
  [[ -n "$nom_fichier" && "$nom_fichier" != "$NOM" ]] && { avert "$(t "Le fichier donne le nom « ${nom_fichier} » : il est gardé." "The file sets the name \"${nom_fichier}\": it is kept.")"; NOM=$nom_fichier; }
fi
grep -q '^runcmd:' "$ci" || meurt "$(t "Pas de section runcmd: dans le fichier cloud-init." "No runcmd: section in the cloud-init file.")"
if ! grep -q 'qemu-guest-agent' "$ci"; then
  if grep -q '^packages:' "$ci"; then sed -i 's/^packages:.*/&\n  - qemu-guest-agent/' "$ci"
  else printf '\n# Ajouté par arrmada-vm.sh : agent QEMU (adresse de la VM et arrêt propre depuis Proxmox).\npackages:\n  - qemu-guest-agent\n' >> "$ci"; fi
  sed -i 's/^runcmd:.*/&\n  - [systemctl, start, qemu-guest-agent]/' "$ci"
fi
if [[ -n "$CLE_SSH" ]]; then
  if grep -q '^ssh_authorized_keys:' "$ci"; then CLE="$CLE_SSH" awk '{print} /^ssh_authorized_keys:/{print "  - " ENVIRON["CLE"]}' "$ci" > "$ci.n" && mv "$ci.n" "$ci"
  else printf '\nssh_authorized_keys:\n  - %s\n' "$CLE_SSH" >> "$ci"; fi
fi
install -m 600 "$ci" "$SNIPPET_CHEMIN"; rm -f "$ci"
ok "$(t "Fichier cloud-init : ${SNIPPETS}:snippets/${SNIPPET_NOM}" "cloud-init file: ${SNIPPETS}:snippets/${SNIPPET_NOM}")"

# ── Image Debian 13, vérifiée ────────────────────────────────────────────────────────────────────────────────────
install -d -m 700 -o root -g root "$CACHE"
IMG_NOM=debian-13-genericcloud-amd64.qcow2
info "$(t "Image Debian 13 (cloud)…" "Debian 13 cloud image…")"
curl -fsSL --retry 3 -o "$CACHE/SHA512SUMS" "$IMAGE_DOSSIER/SHA512SUMS" || meurt "$(t "Empreintes de Debian injoignables." "Debian checksums unreachable.")"
attendu=$(awk -v f="$IMG_NOM" '$2==f{print $1}' "$CACHE/SHA512SUMS")
[[ -n "$attendu" ]] || meurt "$(t "Image absente de la liste de Debian." "Image missing from Debian's list.")"
if [[ ! -f "$CACHE/$IMG_NOM" ]] || [[ "$(sha512sum "$CACHE/$IMG_NOM" | cut -d' ' -f1)" != "$attendu" ]]; then
  curl -fL --retry 3 --progress-bar -o "$CACHE/$IMG_NOM.part" "$IMAGE_DOSSIER/$IMG_NOM" || meurt "$(t "Téléchargement de l'image impossible." "Image download failed.")"
  [[ "$(sha512sum "$CACHE/$IMG_NOM.part" | cut -d' ' -f1)" == "$attendu" ]] || { rm -f "$CACHE/$IMG_NOM.part"; meurt "$(t "Empreinte de l'image fausse : rejetée." "Wrong image checksum: rejected.")"; }
  mv "$CACHE/$IMG_NOM.part" "$CACHE/$IMG_NOM"
fi
ok "$(t "Image vérifiée (SHA-512)." "Image verified (SHA-512).")"

# ── Création de la VM ────────────────────────────────────────────────────────────────────────────────────────────
info "$(t "Création de la VM ${VMID} (${NOM})…" "Creating VM ${VMID} (${NOM})…")"
reseau="virtio,bridge=${PONT}${VLAN:+,tag=${VLAN}}"
desc="${PROFIL} 🏴‍☠️ https://github.com/d3fqon/ArrMada — $(t "accueil" "home page") : http://${NOM}.local"
qm create "$VMID" --name "$NOM" --ostype l26 --machine q35 --bios ovmf --cpu "${CPU:-host}" --cores "$COEURS" \
  --memory "$RAM" --agent enabled=1,fstrim_cloned_disks=1 --scsihw virtio-scsi-single --net0 "$reseau" \
  --serial0 socket --onboot 1 --tags "$ETIQUETTE" --description "$desc" >/dev/null
VM_CREEE=$VMID
qm set "$VMID" --efidisk0 "${STOCKAGE}:1,efitype=4m,pre-enrolled-keys=1" >/dev/null
qm set "$VMID" --scsi0 "${STOCKAGE}:0,import-from=${CACHE}/${IMG_NOM},discard=on,iothread=1,ssd=1" >/dev/null
qm resize "$VMID" scsi0 "${DISQUE}G" >/dev/null
qm set "$VMID" --ide2 "${STOCKAGE}:cloudinit" --boot order=scsi0 --ipconfig0 ip=dhcp \
  --cicustom "user=${SNIPPETS}:snippets/${SNIPPET_NOM}" >/dev/null
ok "$(t "VM créée : UEFI + Secure Boot, disque ${DISQUE} Go, ${COEURS} cœurs, $((RAM / 1024)) Go." "VM created: UEFI + Secure Boot, ${DISQUE} GB disk, ${COEURS} cores, $((RAM / 1024)) GB.")"

qm start "$VMID"
VM_CREEE=""   # démarrée : plus de retour en arrière automatique
ok "$(t "VM démarrée." "VM started.")"

# ── Adresse de la VM (agent QEMU), puis assistant ────────────────────────────────────────────────────────────────
info "$(t "Attente de l'adresse de la VM (installation des paquets, 2 à 5 minutes)…" "Waiting for the VM address (package install, 2 to 5 minutes)…")"
ip=""
for _ in $(seq 1 "${ARRMADA_VM_ATTENTE:-90}"); do
  if qm guest cmd "$VMID" ping >/dev/null 2>&1; then
    ip=$(qm guest cmd "$VMID" network-get-interfaces 2>/dev/null | python3 -c '
import json, sys
for i in json.load(sys.stdin):
    if i.get("name", "").startswith(("lo", "tailscale", "podman", "veth", "cni", "docker")): continue
    for a in i.get("ip-addresses", []):
        if a.get("ip-address-type") == "ipv4": print(a["ip-address"]); sys.exit()' 2>/dev/null || true)
    [[ -n "$ip" ]] && break
  fi
  sleep 10
done
echo
if [[ -z "$ip" ]]; then
  avert "$(t "Adresse non lue (agent QEMU pas encore prêt). Elle apparaîtra dans Proxmox, onglet « Résumé » de la VM." "Address not read (QEMU agent not ready yet). It will show in Proxmox, the VM's \"Summary\" tab.")"
  ip="<IP>"
fi
if ((ASSISTANT)); then
  info "$(t "Attente de l'assistant (http://${ip}/)…" "Waiting for the wizard (http://${ip}/)…")"
  pret=0
  if [[ "$ip" != "<IP>" ]]; then
    for _ in $(seq 1 "${ARRMADA_VM_ATTENTE:-90}"); do curl -fs -o /dev/null --max-time 5 "http://${ip}/" && { pret=1; break; }; sleep 10; done
  fi
  echo
  if ((pret)); then ok "${GRAS}$(t "Assistant prêt : ouvrir" "Wizard ready: open") http://${ip}/ $(t "depuis un ordinateur de la maison." "from a computer at home.")${FIN}"
  else avert "$(t "L'assistant n'a pas encore répondu. Il sera sur" "The wizard has not answered yet. It will be at") http://${ip}/ $(t "dans quelques minutes." "in a few minutes.")"; fi
  echo "   $(t "Après l'assistant, l'installation dure 15 à 30 minutes. Page d'accueil :" "After the wizard, the install takes 15 to 30 minutes. Home page:") http://${NOM}.local"
else
  ok "$(t "Installation automatique en cours (20 minutes à 1 heure). Page d'accueil à la fin :" "Automatic install running (20 minutes to 1 hour). Home page at the end:") http://${NOM}.local"
fi
echo "   $(t "Suivre l'installation :" "Follow the install:") qm guest exec ${VMID} -- tail -n 25 /var/log/${ETIQUETTE}-premier-demarrage.log"
((ASSISTANT)) || echo "   $(t "Le fichier cloud-init garde vos réglages et mots de passe, lisible par root seul :" "The cloud-init file keeps your settings and passwords, readable by root only:") ${SNIPPET_CHEMIN}"
echo "   $(t "Le laisser en place : le changer ou le retirer relancerait l'installation au démarrage suivant." "Leave it in place: changing or removing it would restart the install at the next boot.")"

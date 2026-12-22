#!/usr/bin/env bash
# Copyright (c) 2021-2026 community-scripts ORG
# Author: d3fqon
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/d3fqon/ArrMada

COMMUNITY_SCRIPTS_URL="${COMMUNITY_SCRIPTS_URL:-https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main}"
source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/pve/vm-core.func")
load_functions

GEN_MAC=02:$(openssl rand -hex 5 | awk '{print toupper($0)}' | sed 's/\(..\)/\1:/g; s/.$//')
RANDOM_UUID="$(cat /proc/sys/kernel/random/uuid)"
METHOD=""
APP="ArrMada"
APP_TYPE="vm"
NSAPP="arrmada-vm"
var_os="debian"
var_version="13"
THIN="discard=on,ssd=1,"

header_info
echo -e "\n Loading..."
set -Eeo pipefail
shopt -s inherit_errexit
trap 'error_handler $LINENO "$BASH_COMMAND"' ERR
trap cleanup EXIT
trap 'post_update_to_api "failed" "130"' SIGINT
trap 'post_update_to_api "failed" "143"' SIGTERM
trap 'post_update_to_api "failed" "129"; exit 129' SIGHUP

vm_require_arch amd64
vm_preflight

TEMP_DIR=$(mktemp -d)
pushd "$TEMP_DIR" >/dev/null

function default_settings() {
  VMID=$(get_valid_nextid)
  vm_apply_machine_type "q35"
  DISK_SIZE="128G"
  DISK_CACHE=""
  HN="arrmada"
  CPU_TYPE=" -cpu host"
  CORE_COUNT="4"
  RAM_SIZE="8192"
  BRG="vmbr0"
  MAC="$GEN_MAC"
  VLAN=""
  MTU=""
  START_VM="yes"
  METHOD="default"
  vm_echo_default_settings
}

function advanced_settings() {
  METHOD="advanced"
  vm_prompt_vmid "${VMID:-$(get_valid_nextid)}"
  vm_prompt_machine_type "q35"
  vm_prompt_disk_size "128G"
  vm_prompt_disk_cache "none"
  vm_prompt_hostname "arrmada"
  vm_prompt_cpu_model "host"
  vm_prompt_cpu_cores "4"
  vm_prompt_ram "8192"
  vm_prompt_bridge "vmbr0"
  vm_prompt_mac "$GEN_MAC"
  vm_prompt_vlan
  vm_prompt_mtu
  vm_prompt_verbose "no"
  vm_prompt_start_vm "yes"
  if vm_confirm_advanced_settings "Ready to create an ${APP} VM?"; then
    echo -e "${CREATING}${BOLD}${DGN}Creating an ${APP} VM using the above advanced settings${CL}"
  else
    header_info
    echo -e "${ADVANCED}${BOLD}${RD}Using Advanced Settings${CL}"
    advanced_settings
  fi
}

vm_start_script "Use Default Settings?\n\nDefaults:\n• 4 CPU Cores\n• 8 GB RAM\n• 128 GB Disk" 13 58
post_to_api_vm
vm_select_storage "$HN"

msg_info "Retrieving the Debian ${var_version} cloud image"
URL="https://cloud.debian.org/images/cloud/trixie/latest/debian-${var_version}-nocloud-amd64.qcow2"
CACHE_FILE="$(vm_image_cache_path "$URL")"
vm_fetch_image "$URL" "$CACHE_FILE" --cache --min-bytes $((100 * 1024 * 1024)) || exit 115
FILE="$(basename "$CACHE_FILE")"
cp -f "$CACHE_FILE" "$FILE"
msg_ok "${CL}${BL}${URL}${CL}"

msg_info "Expanding the root filesystem to ${DISK_SIZE}"
vm_expand_image "$FILE" "$DISK_SIZE" || true
vm_prepare_cloud_image "$FILE" "$HN" || true

# First boot: download the latest ArrMada release (SHA-256 checked), then run it with its web setup wizard
# (language, VPN, family accounts) on port 80. The VM console shows the address to open.
cat >arrmada-firstboot.sh <<'FIRSTBOOT'
#!/usr/bin/env bash
set -euo pipefail
exec > >(tee -a /var/log/arrmada-firstboot.log) 2>&1
export DEBIAN_FRONTEND=noninteractive TERM=dumb
REL=https://github.com/d3fqon/ArrMada/releases/latest/download
getent passwd 1000 >/dev/null || useradd -m -u 1000 -s /bin/bash capitaine
apt-get update -qq && apt-get install -y -qq wget ca-certificates avahi-daemon libnss-mdns qemu-guest-agent
systemctl enable --now qemu-guest-agent || true
t=$(mktemp -d)
for i in 1 2 3 4 5 6; do
  wget -q -O "$t/ArrMada.tar.gz" "$REL/ArrMada.tar.gz" && wget -q -O "$t/ArrMada.tar.gz.sha256" "$REL/ArrMada.tar.gz.sha256" && break
  sleep 30
done
(cd "$t" && sha256sum -c --quiet ArrMada.tar.gz.sha256)
tar xzf "$t/ArrMada.tar.gz" -C /opt && rm -rf "$t"
printf '\n  ArrMada: open http://%s.local (http://\\4) from a phone or computer at home.\n\n' "$(hostname)" >/etc/issue.d/arrmada.issue
ARRMADA_ASSISTANT=oui bash /opt/ArrMada/Projet_ArrMada_deploy-stack.sh
FIRSTBOOT
vm_firstboot_unit "$FILE" arrmada-firstboot arrmada-firstboot.sh --description "ArrMada first-boot install" \
  --after network-online.target --cloud-init no || exit 1

STORAGE_TYPE=$(pvesm status -storage "$STORAGE" | awk 'NR>1 {print $2}')
case $STORAGE_TYPE in
nfs | dir) DISK_EXT=".qcow2" DISK_REF="$VMID/" DISK_IMPORT="-format qcow2" THIN="" ;;
btrfs) DISK_EXT=".raw" DISK_REF="$VMID/" DISK_IMPORT="-format raw" FORMAT=",efitype=4m" THIN="" ;;
*) DISK_EXT="" DISK_REF="" DISK_IMPORT="-format raw" ;;
esac
for i in {0,1}; do
  disk="DISK$i"
  eval DISK${i}=vm-${VMID}-disk-${i}${DISK_EXT:-}
  eval DISK${i}_REF=${STORAGE}:${DISK_REF:-}${!disk}
done

vm_claim_vmid
msg_info "Creating an ${APP} VM"
qm create "$VMID" -agent 1${MACHINE} -tablet 0 -localtime 1 -bios ovmf${CPU_TYPE} -cores "$CORE_COUNT" -memory "$RAM_SIZE" \
  -name "$HN" -tags community-script,media -net0 "virtio,bridge=$BRG,macaddr=$MAC$VLAN$MTU" -onboot 1 -ostype l26 -scsihw virtio-scsi-pci
vm_alloc_efi_disk "$DISK0"
vm_import_disk "$VMID" "$FILE" "$STORAGE" >/dev/null
qm set "$VMID" -efidisk0 "${DISK0_REF}${FORMAT:-}" -scsi0 "${DISK1_REF},${DISK_CACHE}${THIN}size=${DISK_SIZE}" \
  -boot order=scsi0 -serial0 socket >/dev/null
vm_mark_created
set_description
vm_resize_disk
msg_ok "Created an ${APP} VM ${CL}${BL}(${HN})"

vm_start_vm "$APP"
vm_wait_for_ip 300 || true
vm_print_summary "Setup wizard=http://${VM_IP:-<VM-IP>}/" "Install log=/var/log/arrmada-firstboot.log"
vm_next_steps \
  "Wait 2-5 minutes, then open http://${VM_IP:-<VM-IP>}/ (or http://${HN}.local) from a browser at home." \
  "Choose the language, the VPN (optional) and the family accounts in the wizard." \
  "The install then runs on its own (20-60 min). The captain's manual: https://github.com/d3fqon/ArrMada"
vm_finish "VM created; finish the setup in the ArrMada web wizard."

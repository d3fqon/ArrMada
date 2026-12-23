#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
# ArrMada : machines virtuelles prêtes à importer / ready-to-import virtual machines
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
# Fabrique, à partir de l'image officielle de Debian 13 (« nocloud », noyau complet : pilotes de tous les hyperviseurs) :
#   ArrMada-VM.qcow2 : TrueNAS SCALE, Unraid, Proxmox VE, virt-manager / KVM
#   ArrMada-VM.ova   : VMware ESXi, VMware Workstation / Fusion, VirtualBox
# Au premier démarrage, la VM installe ses outils d'invité, agrandit son disque, télécharge ArrMada (empreinte vérifiée) et ouvre l'assistant web
# (langue, VPN, famille…) sur http://<navire>.local (un nom de navire tiré au sort au premier démarrage : blackpearl,
# executor…, modifiable dans l'assistant), adresse affichée sur sa console.
# Builds, from the official Debian 13 image, a qcow2 (TrueNAS, Unraid, Proxmox, KVM) and an OVA (ESXi, Workstation,
# VirtualBox). On first boot the VM grows its disk, downloads ArrMada (checksum verified) and opens the web wizard.
#
#   bash vm/fabriquer-images.sh [DOSSIER_DE_SORTIE]      (Debian/Ubuntu : apt install libguestfs-tools qemu-utils)
# Variables : ARRMADA_CACHE (image Debian gardée), VM_TAILLE (disque virtuel, défaut 64G : sur disque, il n'occupe
# que ce qui est écrit), VM_COEURS / VM_RAM_MO (OVA : 4 cœurs, 8192 Mo).
set -euo pipefail
ICI=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SORTIE=$(realpath -m "${1:-$PWD}")
BASE=${DEBIAN_CLOUD:-https://cloud.debian.org/images/cloud/trixie/latest}
IMG=debian-13-nocloud-amd64.qcow2
CACHE=${ARRMADA_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/arrmada}
TAILLE=${VM_TAILLE:-64G}
COEURS=${VM_COEURS:-4}
RAM=${VM_RAM_MO:-8192}
NOM=arrmada   # générique : remplacé au premier démarrage par un navire de la flotte (arrmada-nom)
SCRIPT_ARRMADA="$ICI/../Projet_ArrMada_deploy-stack.sh"

meurt() { printf '✗ %s\n' "$*" >&2; exit 1; }
for c in virt-customize qemu-img wget sha512sum sha256sum tar awk; do
  command -v "$c" >/dev/null || meurt "Il manque « $c » / missing: $c (apt install libguestfs-tools qemu-utils wget)"
done
CI_FR="$ICI/../cloud-init/arrmada.yaml"; [[ -r "$CI_FR" ]] || meurt "Introuvable / not found: $CI_FR"
[[ -r "$SCRIPT_ARRMADA" ]] || meurt "Introuvable / not found: $SCRIPT_ARRMADA"
# Noms de la flotte (liste française : l'assistant passe au nom international si la langue choisie n'est pas le français)
NAVIRES=$(awk '$0 == "NAVIRES_FR=(" {f=1; next} f && /^\)/ {exit} f {sub(/^ *"/, ""); sub(/\|.*/, ""); printf "%s ", $0}' "$SCRIPT_ARRMADA")
[[ "$NAVIRES" == *blackpearl* ]] || meurt "Noms de navires introuvables / ship names not found: $SCRIPT_ARRMADA"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$CACHE" "$SORTIE"

# ── 1. Image officielle de Debian, empreinte vérifiée ─────────────────────────────────────────────────────────────
wget -q -O "$T/SHA512SUMS" "$BASE/SHA512SUMS" || meurt "Miroir Debian injoignable / unreachable: $BASE"
verifier() { ( cd "$CACHE" && grep "  ${IMG}\$" "$T/SHA512SUMS" | sha512sum -c --quiet - >/dev/null 2>&1 ); }
if ! { [[ -s "$CACHE/$IMG" ]] && verifier; }; then
  echo "→ Téléchargement / downloading $IMG…"
  wget -q --show-progress -O "$CACHE/$IMG.part" "$BASE/$IMG" && mv "$CACHE/$IMG.part" "$CACHE/$IMG"
  verifier || { rm -f "$CACHE/$IMG"; meurt "Empreinte SHA-512 fausse / bad SHA-512"; }
fi
echo "✓ $IMG (SHA-512 OK)"

# ── 2. Fichiers du premier démarrage ─────────────────────────────────────────────────────────────────────────────
# Script d'installation : celui du cloud-init d'ArrMada (une seule source), avec l'assistant web.
awk '/path: \/usr\/local\/sbin\/arrmada-premier-demarrage/{p=1; next}
     p && /content: \|/{c=1; next}
     c && (/^[^ ]/ || /^  - path:/) {exit}
     c {sub(/^      /, ""); print}' "$CI_FR" > "$T/premier"
grep -q 'ARRMADA_ASSISTANT=non bash' "$T/premier" || meurt "$CI_FR : script de premier démarrage inattendu / unexpected"
head -1 "$T/premier" | grep -q '^#!' || sed -i '1i #!/bin/bash' "$T/premier"
sed -i 's/ARRMADA_ASSISTANT=non bash/ARRMADA_ASSISTANT=oui bash/' "$T/premier"
bash -n "$T/premier"

# Avant tout : paquets utiles (selon l'hyperviseur), puis le système de fichiers prend tout le disque virtuel
# (agrandi ou non à l'import). Installés au premier démarrage : l'image se fabrique sans réseau.
cat > "$T/preparer" <<'EOF'
#!/bin/sh
export DEBIAN_FRONTEND=noninteractive
p="avahi-daemon libnss-mdns cloud-guest-utils wget ca-certificates"
case "$(systemd-detect-virt 2>/dev/null)" in
  kvm|qemu) p="$p qemu-guest-agent" ;;
  vmware) p="$p open-vm-tools" ;;
  oracle) p="$p virtualbox-guest-utils" ;;
esac
for i in 1 2 3 4 5 6 7 8 9 10; do apt-get update -qq && break; sleep 15; done
apt-get install -y -qq $p || apt-get install -y -qq avahi-daemon libnss-mdns cloud-guest-utils wget ca-certificates || true
systemctl start qemu-guest-agent open-vm-tools 2>/dev/null || true   # l'hyperviseur voit l'adresse de la VM tout de suite
racine=$(findmnt -n -o SOURCE /)
disque=/dev/$(lsblk -n -o PKNAME "$racine" | head -n1)
part=$(cat "/sys/class/block/$(basename "$racine")/partition")
growpart "$disque" "$part" && resize2fs "$racine" || true
EOF

cat > "$T/arrmada-installation.service" <<'EOF'
[Unit]
Description=ArrMada : installation au premier démarrage
Wants=network-online.target
After=network-online.target
ConditionPathExists=!/var/lib/arrmada-installation.fait

[Service]
Type=oneshot
ExecStartPre=-/usr/local/sbin/arrmada-preparer
ExecStart=/usr/bin/systemd-run --unit=arrmada-premier-demarrage --description=ArrMada /bin/sh -c '/usr/local/sbin/arrmada-premier-demarrage && touch /var/lib/arrmada-installation.fait'

[Install]
WantedBy=multi-user.target
EOF

printf '\n  ArrMada : depuis un téléphone ou un ordinateur de la maison, ouvrir / from a phone or computer at home, open\n     http://\\n.local   (http://\\4)\n\n' > "$T/arrmada.issue"   # \n : nom de la machine (agetty)

# Premier démarrage, avant le réseau et la console : un navire de la flotte au lieu de « arrmada » (une seule fois)
cat > "$T/arrmada-nom" <<EOF
#!/bin/sh
[ "\$(cat /etc/hostname 2>/dev/null)" = arrmada ] || exit 0
g=\$(tr -dc 0-9 < /proc/sys/kernel/random/uuid | cut -c1-8)
n=\$(echo "${NAVIRES}" | awk -v g="\${g:-1}" 'BEGIN { srand(g) } { print \$(int(rand() * NF) + 1) }')
[ -n "\$n" ] || exit 0
echo "\$n" > /etc/hostname; hostname "\$n"
sed -i "s/^127\\.0\\.1\\.1[[:space:]].*/127.0.1.1\\t\$n/" /etc/hosts
grep -q '^127\\.0\\.1\\.1' /etc/hosts || printf '127.0.1.1\\t%s\\n' "\$n" >> /etc/hosts
mkdir -p /etc/arrmada; echo "\$n" > /etc/arrmada/navire-tire
EOF
cat > "$T/arrmada-nom.service" <<'EOF'
[Unit]
Description=ArrMada : nom du navire tiré au sort (premier démarrage)
DefaultDependencies=no
After=local-fs.target
Before=network-pre.target systemd-networkd.service networking.service avahi-daemon.service getty.target systemd-hostnamed.service
Wants=network-pre.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/arrmada-nom

[Install]
WantedBy=sysinit.target
EOF

# ── 3. Image personnalisée ──────────────────────────────────────────────────────────────────────────────────────
cp "$CACHE/$IMG" "$T/vm.qcow2"
qemu-img resize -q "$T/vm.qcow2" "$TAILLE"
echo "→ Personnalisation / customising (quelques minutes)…"
LIBGUESTFS_BACKEND=${LIBGUESTFS_BACKEND:-direct} virt-customize -q -a "$T/vm.qcow2" \
  --hostname "$NOM" \
  --no-network \
  --run-command 'getent passwd 1000 >/dev/null || useradd -m -u 1000 -s /bin/bash capitaine' \
  --root-password disabled \
  --mkdir /etc/issue.d --mkdir /etc/arrmada \
  --upload "$T/premier:/usr/local/sbin/arrmada-premier-demarrage" --chmod 0700:/usr/local/sbin/arrmada-premier-demarrage \
  --upload "$T/preparer:/usr/local/sbin/arrmada-preparer" --chmod 0755:/usr/local/sbin/arrmada-preparer \
  --upload "$T/arrmada-installation.service:/etc/systemd/system/arrmada-installation.service" \
  --upload "$T/arrmada.issue:/etc/issue.d/arrmada.issue" \
  --upload "$T/arrmada-nom:/usr/local/sbin/arrmada-nom" --chmod 0755:/usr/local/sbin/arrmada-nom \
  --upload "$T/arrmada-nom.service:/etc/systemd/system/arrmada-nom.service" \
  --write '/etc/apt/apt.conf.d/90arrmada-attente:DPkg::Lock::Timeout "1200";' \
  --run-command 'systemctl enable arrmada-installation.service arrmada-nom.service' \
  --truncate /etc/machine-id \
  || meurt "virt-customize a échoué / failed"

# ── 4. Formats ───────────────────────────────────────────────────────────────────────────────────────────────────
echo "→ ArrMada-VM.qcow2…"
qemu-img convert -q -c -O qcow2 "$T/vm.qcow2" "$SORTIE/ArrMada-VM.qcow2"

echo "→ ArrMada-VM.ova…"
D="$T/ova"; mkdir -p "$D"
qemu-img convert -q -O vmdk -o subformat=streamOptimized,adapter_type=lsilogic "$T/vm.qcow2" "$D/ArrMada-VM-disk1.vmdk"
octets=$(stat -c %s "$D/ArrMada-VM-disk1.vmdk")
capacite=$(qemu-img info --output=json "$T/vm.qcow2" | sed -n 's/.*"virtual-size": *\([0-9]*\).*/\1/p' | head -1)
cat > "$D/ArrMada-VM.ovf" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<Envelope xmlns="http://schemas.dmtf.org/ovf/envelope/1" xmlns:ovf="http://schemas.dmtf.org/ovf/envelope/1"
  xmlns:rasd="http://schemas.dmtf.org/wbem/wscim/1/cim-schema/2/CIM_ResourceAllocationSettingData"
  xmlns:vssd="http://schemas.dmtf.org/wbem/wscim/1/cim-schema/2/CIM_VirtualSystemSettingData"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
  <References>
    <File ovf:id="file1" ovf:href="ArrMada-VM-disk1.vmdk" ovf:size="${octets}"/>
  </References>
  <DiskSection>
    <Info>Disque virtuel / Virtual disk</Info>
    <Disk ovf:diskId="vmdisk1" ovf:fileRef="file1" ovf:capacity="${capacite}" ovf:capacityAllocationUnits="byte"
      ovf:format="http://www.vmware.com/interfaces/specifications/vmdk.html#streamOptimized"/>
  </DiskSection>
  <NetworkSection>
    <Info>Réseau / Network</Info>
    <Network ovf:name="bridged"><Description>Réseau de la maison (pont) / Home network (bridged)</Description></Network>
  </NetworkSection>
  <VirtualSystem ovf:id="ArrMada">
    <Info>ArrMada, serveur multimédia de la famille / family media server</Info>
    <Name>ArrMada</Name>
    <OperatingSystemSection ovf:id="96">
      <Info>Système invité / Guest OS</Info>
      <Description>Debian GNU/Linux 13 (64-bit)</Description>
    </OperatingSystemSection>
    <VirtualHardwareSection>
      <Info>Matériel virtuel / Virtual hardware</Info>
      <System>
        <vssd:ElementName>Virtual Hardware Family</vssd:ElementName>
        <vssd:InstanceID>0</vssd:InstanceID>
        <vssd:VirtualSystemIdentifier>ArrMada</vssd:VirtualSystemIdentifier>
        <vssd:VirtualSystemType>vmx-14</vssd:VirtualSystemType>
      </System>
      <Item>
        <rasd:AllocationUnits>hertz * 10^6</rasd:AllocationUnits>
        <rasd:ElementName>${COEURS} processeurs virtuels / virtual CPUs</rasd:ElementName>
        <rasd:InstanceID>1</rasd:InstanceID>
        <rasd:ResourceType>3</rasd:ResourceType>
        <rasd:VirtualQuantity>${COEURS}</rasd:VirtualQuantity>
      </Item>
      <Item>
        <rasd:AllocationUnits>byte * 2^20</rasd:AllocationUnits>
        <rasd:ElementName>${RAM} Mo de mémoire / MB of memory</rasd:ElementName>
        <rasd:InstanceID>2</rasd:InstanceID>
        <rasd:ResourceType>4</rasd:ResourceType>
        <rasd:VirtualQuantity>${RAM}</rasd:VirtualQuantity>
      </Item>
      <Item>
        <rasd:Address>0</rasd:Address>
        <rasd:ElementName>Contrôleur SCSI / SCSI controller</rasd:ElementName>
        <rasd:InstanceID>3</rasd:InstanceID>
        <rasd:ResourceSubType>lsilogic</rasd:ResourceSubType>
        <rasd:ResourceType>6</rasd:ResourceType>
      </Item>
      <Item>
        <rasd:AddressOnParent>0</rasd:AddressOnParent>
        <rasd:ElementName>Disque / Disk</rasd:ElementName>
        <rasd:HostResource>ovf:/disk/vmdisk1</rasd:HostResource>
        <rasd:InstanceID>4</rasd:InstanceID>
        <rasd:Parent>3</rasd:Parent>
        <rasd:ResourceType>17</rasd:ResourceType>
      </Item>
      <Item>
        <rasd:AutomaticAllocation>true</rasd:AutomaticAllocation>
        <rasd:Connection>bridged</rasd:Connection>
        <rasd:ElementName>Carte réseau / Network adapter</rasd:ElementName>
        <rasd:InstanceID>5</rasd:InstanceID>
        <rasd:ResourceSubType>E1000</rasd:ResourceSubType>
        <rasd:ResourceType>10</rasd:ResourceType>
      </Item>
    </VirtualHardwareSection>
  </VirtualSystem>
</Envelope>
EOF
( cd "$D" && for f in ArrMada-VM.ovf ArrMada-VM-disk1.vmdk; do printf 'SHA256(%s)= %s\n' "$f" "$(sha256sum "$f" | cut -d' ' -f1)"; done > ArrMada-VM.mf )
# OVA = tar, descripteur en premier (exigé par la norme et par ESXi)
tar -C "$D" --format=ustar -cf "$SORTIE/ArrMada-VM.ova" ArrMada-VM.ovf ArrMada-VM.mf ArrMada-VM-disk1.vmdk

( cd "$SORTIE" && sha256sum ArrMada-VM.qcow2 > ArrMada-VM.qcow2.sha256 && sha256sum ArrMada-VM.ova > ArrMada-VM.ova.sha256 )
echo "✓ $SORTIE/ArrMada-VM.qcow2 ($(du -h "$SORTIE/ArrMada-VM.qcow2" | cut -f1)) + .sha256"
echo "✓ $SORTIE/ArrMada-VM.ova ($(du -h "$SORTIE/ArrMada-VM.ova" | cut -f1)) + .sha256"

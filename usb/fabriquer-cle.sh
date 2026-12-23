#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
# ArrMada : image de clé USB d'installation / USB install stick image
# ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
# Fabrique ArrMada-USB.iso : l'installateur officiel de Debian 13 (netinst), qui ne pose plus aucune question, puis
# installe ArrMada au premier démarrage et ouvre l'assistant web (langue, VPN, famille…) sur http://<navire>.local
# Builds ArrMada-USB.iso: the official Debian 13 installer (netinst), asking no question, then installing ArrMada on
# first boot and opening the web wizard on http://<ship>.local
#
#   bash usb/fabriquer-cle.sh [SORTIE.iso]        (Debian/Ubuntu : apt install xorriso cpio wget)
#
# Puis copier l'image sur une clé (balenaEtcher, Rufus en mode « DD », ou dd) / Then write it to a stick.
# Ce que fait l'image / What the image does:
#   - menu de démarrage par langue, SANS démarrage automatique : rien n'est effacé tant qu'on n'a pas choisi ;
#   - un seul disque (hors clé) : il est pris ; plusieurs : l'installateur demande lequel EFFACER ;
#   - réseau par câble (DHCP), compte « capitaine » sans mot de passe (tout se fait par le web) ;
#   - un nom de navire tiré au sort dans la langue du menu (blackpearl, executor, atlantis…), affiché à l'écran à la
#     fin et modifiable dans l'assistant ;
#   - au premier démarrage : téléchargement d'ArrMada (empreinte vérifiée), puis l'assistant sur le port 80.
# Variables : DEBIAN_MIROIR (miroir cdimage), ARRMADA_CACHE (ISO Debian gardée entre deux fabrications).
set -euo pipefail
ICI=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SORTIE=$(realpath -m "${1:-$PWD/ArrMada-USB.iso}")
MIROIR=${DEBIAN_MIROIR:-https://cdimage.debian.org/debian-cd/current/amd64/iso-cd}
CACHE=${ARRMADA_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/arrmada}
# Noms de la flotte : ceux du script d'ArrMada (une seule liste), nom technique seulement
SCRIPT_ARRMADA="$ICI/../Projet_ArrMada_deploy-stack.sh"
navires() { awk -v l="$1" '$0 == "NAVIRES_" l "=(" {f=1; next} f && /^\)/ {exit} f {sub(/^ *"/, ""); sub(/\|.*/, ""); printf "%s ", $0}' "$SCRIPT_ARRMADA"; }

meurt() { printf '✗ %s\n' "$*" >&2; exit 1; }
for c in xorriso cpio gzip wget sha512sum awk iconv; do command -v "$c" >/dev/null || meurt "Il manque « $c » / missing: $c (apt install xorriso cpio wget)"; done
for f in "$ICI/../cloud-init/arrmada.yaml" "$ICI/../cloud-init/arrmada-en.yaml" "$SCRIPT_ARRMADA"; do [[ -r "$f" ]] || meurt "Introuvable / not found: $f"; done
NAVIRES_FR=$(navires FR); NAVIRES_EN=$(navires EN)
[[ "$NAVIRES_FR" == *blackpearl* && "$NAVIRES_EN" == *arcadia* ]] || meurt "Noms de navires introuvables / ship names not found: $SCRIPT_ARRMADA"

T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$CACHE"

# ── 1. ISO officielle de Debian, empreinte vérifiée ────────────────────────────────────────────────────────────────
wget -q -O "$T/SHA512SUMS" "$MIROIR/SHA512SUMS" || meurt "Miroir Debian injoignable / Debian mirror unreachable: $MIROIR"
ISO_NOM=$(grep -oE 'debian-[0-9.]+-amd64-netinst\.iso' "$T/SHA512SUMS" | head -1)
[[ -n "$ISO_NOM" ]] || meurt "Pas d'ISO netinst dans SHA512SUMS / no netinst ISO listed"
ISO="$CACHE/$ISO_NOM"
verifier() { ( cd "$CACHE" && grep " ${ISO_NOM}\$" "$T/SHA512SUMS" | sha512sum -c --quiet - >/dev/null 2>&1 ); }
if ! { [[ -s "$ISO" ]] && verifier; }; then
  echo "→ Téléchargement / downloading $ISO_NOM…"
  wget -q --show-progress -O "$ISO.part" "$MIROIR/$ISO_NOM" && mv "$ISO.part" "$ISO"
  verifier || { rm -f "$ISO"; meurt "Empreinte SHA-512 fausse : ISO rejetée / bad SHA-512, ISO rejected"; }
fi
echo "✓ $ISO_NOM (SHA-512 OK)"

# ── 2. Fichiers ajoutés à l'installateur (initrd) ──────────────────────────────────────────────────────────────────
A="$T/ajout"; mkdir -p "$A/arrmada"
# Script du premier démarrage : celui du cloud-init d'ArrMada (une seule source), avec l'assistant web.
extraire() {
  awk '/path: \/usr\/local\/sbin\/arrmada-premier-demarrage/{p=1; next}
       p && /content: \|/{c=1; next}
       c && /^[^ ]/ {exit}
       c && /^  - path:/ {exit}
       c {sub(/^      /, ""); print}' "$1"
}
for l in fr en; do
  y="$ICI/../cloud-init/arrmada.yaml"; [[ $l == en ]] && y="$ICI/../cloud-init/arrmada-en.yaml"
  extraire "$y" > "$A/arrmada/premier-demarrage.$l"
  grep -q 'ARRMADA_ASSISTANT=non bash' "$A/arrmada/premier-demarrage.$l" || meurt "$y : script de premier démarrage inattendu / unexpected first-boot script"
  head -1 "$A/arrmada/premier-demarrage.$l" | grep -q '^#!' || sed -i '1i #!/bin/bash' "$A/arrmada/premier-demarrage.$l"
  sed -i 's/ARRMADA_ASSISTANT=non bash/ARRMADA_ASSISTANT=oui bash/' "$A/arrmada/premier-demarrage.$l"
  bash -n "$A/arrmada/premier-demarrage.$l"
done

# Choix du disque : un seul (hors clé) → pris sans question ; plusieurs → l'installateur demande lequel effacer.
cat > "$A/arrmada/disque.sh" <<'EOF'
#!/bin/sh
cle=$(sed -n 's#^\(/dev/[a-z]*\)[0-9]* /cdrom .*#\1#p' /proc/mounts | head -1)
cle=${cle%p}
n=0; d=
for x in $(list-devices disk); do
  case "$x" in "$cle"|/dev/sr*|/dev/fd*|/dev/zram*|/dev/loop*) continue ;; esac
  n=$((n + 1)); d=$x
done
if [ "$n" -eq 1 ]; then
  debconf-set partman-auto/disk "$d"
  debconf-set grub-installer/bootdev "$d"   # jamais « default » : ce serait souvent la clé elle-même
else
  debconf-set debconf/priority high    # plusieurs disques : on demande lequel effacer (et où mettre GRUB), jamais au hasard
fi
EOF

# Nom du navire : tiré au sort dans la langue du menu (Atlantis en français, Arcadia ailleurs), avant la question du
# nom de machine ; modifiable ensuite dans l'assistant web (qui le fait suivre si la langue change).
cat > "$A/arrmada/nom.sh" <<EOF
#!/bin/sh
langue=fr
for m in \$(cat /proc/cmdline); do case "\$m" in arrmada_langue=*) langue=\${m#arrmada_langue=} ;; esac; done
l="${NAVIRES_EN}"; [ "\$langue" = fr ] && l="${NAVIRES_FR}"
g=\$(tr -dc 0-9 < /proc/sys/kernel/random/uuid | cut -c1-8)
n=\$(echo "\$l" | awk -v g="\${g:-1}" 'BEGIN { srand(g) } { print \$(int(rand() * NF) + 1) }')
[ -n "\$n" ] || n=jollyroger
debconf-set netcfg/get_hostname "\$n"
debconf-set netcfg/hostname "\$n"
EOF

# Fin de l'installation : premier démarrage, message à l'écran, langue d'ArrMada.
cat > "$A/arrmada/fin.sh" <<'EOF'
#!/bin/sh
set -e
langue=fr
for m in $(cat /proc/cmdline); do case "$m" in arrmada_langue=*) langue=${m#arrmada_langue=} ;; esac; done
case "$langue" in fr|en|de|es|it|pt-BR) ;; *) langue=fr ;; esac
src=/arrmada/premier-demarrage.en; [ "$langue" = fr ] && src=/arrmada/premier-demarrage.fr
install -m 700 "$src" /target/usr/local/sbin/arrmada-premier-demarrage
mkdir -p /target/etc/arrmada /target/etc/apt/apt.conf.d /target/etc/issue.d
printf 'LANGUE=%s\n' "$langue" > /target/etc/arrmada/reglages.conf; chmod 600 /target/etc/arrmada/reglages.conf
cp /target/etc/hostname /target/etc/arrmada/navire-tire   # nom tiré au sort : l'assistant le fait suivre la langue
printf 'DPkg::Lock::Timeout "1200";\n' > /target/etc/apt/apt.conf.d/90arrmada-attente
cat > /target/etc/systemd/system/arrmada-cle-usb.service <<'U'
[Unit]
Description=ArrMada : installation au premier démarrage (clé USB)
Wants=network-online.target
After=network-online.target
ConditionPathExists=!/var/lib/arrmada-cle-usb.fait

[Service]
Type=oneshot
ExecStart=/usr/bin/systemd-run --unit=arrmada-premier-demarrage --description=ArrMada /bin/sh -c '/usr/local/sbin/arrmada-premier-demarrage && touch /var/lib/arrmada-cle-usb.fait'

[Install]
WantedBy=multi-user.target
U
case "$langue" in
  fr) msg="ArrMada : depuis un téléphone ou un ordinateur de la maison, ouvrir" ;;
  de) msg="ArrMada: auf einem Handy oder Computer im Heimnetz öffnen" ;;
  es) msg="ArrMada: desde un móvil u ordenador de casa, abrir" ;;
  it) msg="ArrMada: da un telefono o un computer di casa, aprire" ;;
  pt-BR) msg="ArrMada: num celular ou computador da casa, abrir" ;;
  *) msg="ArrMada: from a phone or computer at home, open" ;;
esac
printf '\n  %s\n     http://%s.local   (http://\\4)\n\n' "$msg" "$(cat /target/etc/hostname)" > /target/etc/issue.d/arrmada.issue
in-target systemctl enable arrmada-cle-usb.service
EOF
chmod 755 "$A/arrmada/"*.sh

cat > "$A/preseed.cfg" <<EOF
# ArrMada : installation sans question (langue, clavier et fuseau : menu de démarrage)
d-i debian-installer/allow_unauthenticated boolean false
d-i netcfg/choose_interface select auto
d-i preseed/early_command string sh /arrmada/nom.sh
d-i netcfg/get_hostname string jollyroger
d-i netcfg/get_domain string
d-i netcfg/hostname string jollyroger
d-i hw-detect/load_firmware boolean true
d-i mirror/country string manual
d-i mirror/http/hostname string deb.debian.org
d-i mirror/http/directory string /debian
d-i mirror/http/proxy string
d-i apt-setup/cdrom/set-first boolean false
d-i apt-setup/disable-cdrom-entries boolean true
d-i apt-setup/non-free-firmware boolean true
d-i passwd/root-login boolean false
d-i passwd/user-fullname string Capitaine
d-i passwd/username string capitaine
d-i passwd/user-uid string 1000
d-i passwd/user-password-crypted password !
d-i clock-setup/utc boolean true
d-i clock-setup/ntp boolean true
d-i partman/early_command string sh /arrmada/disque.sh
d-i partman-auto/method string regular
d-i partman-auto/choose_recipe select atomic
d-i partman-lvm/device_remove_lvm boolean true
d-i partman-md/device_remove_md boolean true
d-i partman-lvm/confirm boolean true
d-i partman-lvm/confirm_nooverwrite boolean true
d-i partman-efi/non_efi_system boolean true
d-i partman-partitioning/confirm_write_new_label boolean true
d-i partman/choose_partition select finish
d-i partman/confirm boolean true
d-i partman/confirm_nooverwrite boolean true
tasksel tasksel/first multiselect
d-i pkgsel/include string avahi-daemon libnss-mdns wget curl ca-certificates python3 jq sudo qemu-guest-agent
d-i pkgsel/upgrade select full-upgrade
popularity-contest popularity-contest/participate boolean false
d-i grub-installer/only_debian boolean true
d-i preseed/late_command string sh /arrmada/fin.sh
d-i finish-install/reboot_in_progress note
EOF

# ── 3. Installateur extrait, initrd complété, menus de démarrage ─────────────────────────────────────────────────
xorriso -osirrox on -indev "$ISO" -extract /install.amd/initrd.gz "$T/initrd.gz" \
  -extract /boot/grub/grub.cfg "$T/grub-origine.cfg" -extract /isolinux/isolinux.cfg "$T/isolinux-origine.cfg" \
  -extract /md5sum.txt "$T/md5sum.txt" >/dev/null 2>&1 || meurt "ISO illisible / unreadable ISO"
chmod u+w "$T/"*
( cd "$A" && find . | cpio -o -H newc --quiet ) | gzip -9 >> "$T/initrd.gz"   # initramfs : archives cpio à la suite

# Entrées : étiquette, langue ArrMada, locale, clavier, fuseau
ENTREES=$(cat <<'EOF'
Installer ArrMada (français) - EFFACE le disque|fr|fr_FR.UTF-8|fr|Europe/Paris
Install ArrMada (English, UK) - ERASES the disk|en|en_GB.UTF-8|gb|Europe/London
Install ArrMada (English, US) - ERASES the disk|en|en_US.UTF-8|us|America/New_York
ArrMada installieren (Deutsch) - LÖSCHT die Festplatte|de|de_DE.UTF-8|de|Europe/Berlin
Instalar ArrMada (español) - BORRA el disco|es|es_ES.UTF-8|es|Europe/Madrid
Installa ArrMada (italiano) - CANCELLA il disco|it|it_IT.UTF-8|it|Europe/Rome
Instalar ArrMada (português do Brasil) - APAGA o disco|pt-BR|pt_BR.UTF-8|br|America/Sao_Paulo
EOF
)
param() { echo "auto=true priority=critical preseed/file=/preseed.cfg locale=$2 keyboard-configuration/xkb-keymap=$3 time/zone=$4 arrmada_langue=$1 vga=788 --- quiet"; }

{ echo "# ArrMada : pas de démarrage automatique (rien n'est effacé sans un choix) / no automatic boot"
  echo "set timeout=-1"
  echo "set default=0"
  awk '/^menuentry|^submenu/{exit} !/^(insmod play|play |set theme)/' "$T/grub-origine.cfg"   # police (accents) et écran de Debian ; sans son thème, qui coupe les libellés
  while IFS='|' read -r e l loc k tz; do
    printf 'menuentry "%s" {\n  set background_color=black\n  linux /install.amd/vmlinuz %s\n  initrd /install.amd/initrd.gz\n}\n' "$e" "$(param "$l" "$loc" "$k" "$tz")"
  done <<<"$ENTREES"
  echo 'menuentry "Debian (installateur normal / standard installer)" {'
  echo '  linux /install.amd/vmlinuz vga=788 --- quiet'; echo '  initrd /install.amd/initrd.gz'; echo '}'
  echo 'menuentry "Démarrer le système déjà installé / Boot the installed system" {'; echo '  exit'; echo '}'   # clé restée branchée
} > "$T/grub.cfg"

{ echo "# ArrMada : pas de démarrage automatique / no automatic boot"
  echo "path"; echo "default vesamenu.c32"; echo "prompt 0"; echo "timeout 0"
  echo "menu title ArrMada"; echo "include stdmenu.cfg"; echo "menu hshift 0"; echo "menu width 80"   # couleurs et fond de Debian
  i=0
  while IFS='|' read -r e l loc k tz; do
    i=$((i + 1))
    printf 'label a%s\n  menu label %s\n  kernel /install.amd/vmlinuz\n  append initrd=/install.amd/initrd.gz %s\n' "$i" "$(iconv -f UTF-8 -t ASCII//TRANSLIT <<<"$e")" "$(param "$l" "$loc" "$k" "$tz")"
  done <<<"$ENTREES"
  printf 'label debian\n  menu label Debian (installateur normal / standard installer)\n  kernel /install.amd/vmlinuz\n  append initrd=/install.amd/initrd.gz vga=788 --- quiet\n'
  printf 'label disque\n  menu label Demarrer le systeme installe / Boot installed system\n  localboot 0x80\n'
} > "$T/isolinux.cfg"

# Empreintes du support (contrôle « Vérifier l'intégrité » de l'installateur)
for f in install.amd/initrd.gz boot/grub/grub.cfg isolinux/isolinux.cfg; do
  s=$(md5sum "$T/$(basename "$f")" | cut -d' ' -f1)
  sed -i "s#^[0-9a-f]\{32\}  \./${f//./\\.}\$#${s}  ./${f}#" "$T/md5sum.txt"
done

# ── 4. Nouvelle image : mêmes secteurs de démarrage (BIOS et UEFI, Secure Boot compris), fichiers remplacés ──────
rm -f "$SORTIE"
xorriso -indev "$ISO" -outdev "$SORTIE" -boot_image any replay \
  -map "$T/initrd.gz" /install.amd/initrd.gz -map "$T/grub.cfg" /boot/grub/grub.cfg \
  -map "$T/isolinux.cfg" /isolinux/isolinux.cfg -map "$T/md5sum.txt" /md5sum.txt >/dev/null 2>&1 \
  || meurt "xorriso : fabrication impossible / build failed"
( cd "$(dirname "$SORTIE")" && sha256sum "$(basename "$SORTIE")" > "$(basename "$SORTIE").sha256" )
echo "✓ $SORTIE ($(du -h "$SORTIE" | cut -f1)) + .sha256"
echo "  Copier sur une clé USB (tout ce qu'elle contient sera effacé) / write to a USB stick (erases it):"
echo "  balenaEtcher, Rufus (mode DD), ou / or: sudo dd if=$(basename "$SORTIE") of=/dev/sdX bs=4M status=progress oflag=sync"

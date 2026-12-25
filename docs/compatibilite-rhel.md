# Fedora, RHEL, Rocky, Alma : compatibilité

ArrMada est né sous **Debian 13**. Depuis la v1.20.0, il s'installe aussi, testé de bout en bout (installation sans assistant, 12 tests de bout en bout sur 12, redémarrage), sur :

| Système | Particularités rencontrées |
|---|---|
| **Fedora 45** (Cloud, Server) | SELinux actif, Btrfs, dnf5, Podman 6, mergerfs absent des dépôts |
| **AlmaLinux 10** | SELinux actif, XFS, dnf 4, paquets dans EPEL et CRB |

**RHEL 10** et **Rocky Linux 10** utilisent les mêmes paquets qu'AlmaLinux 10 : ils devraient se comporter pareil (non testés). Les versions 9 de ces systèmes ne sont pas testées.

**Règle d'or : ne rien casser sous Debian.** Chaque adaptation passe par un aiguillage (`OS_FAMILLE`) : sous Debian et Ubuntu, le script lance exactement les mêmes commandes qu'avant.

## Ce que le script fait autrement

| Sujet | Debian, Ubuntu | Fedora, RHEL, Alma, Rocky |
|---|---|---|
| Détection | `apt-get` présent | `OS_FAMILLE=rhel` si `apt-get` est absent, `dnf` présent et `/etc/os-release` dit fedora, rhel ou centos |
| Paquets | `apt-get`, `dpkg` | `dnf`, `rpm`, noms traduits par la table `PAQUET_RHEL` (ex. `dnsutils` → `bind-utils`). Un paquet introuvable n'empêche plus d'installer les autres, et il est signalé par son nom |
| Dépôts en plus | — | EPEL et CRB (RHEL, Alma, Rocky) ; **mergerfs** : RPM publié par le projet, pour la version du système ou la plus proche en dessous |
| SELinux | absent | laissé **actif**. Les conteneurs tournent sans étiquette SELinux (`label = false` dans `/etc/containers/containers.conf`) : bibliothèque, NAS et disques réunis ne peuvent pas tous être ré-étiquetés. Ils restent isolés par Podman rootless (espaces de noms, capacités). Samba : booléen `samba_export_all_rw` |
| Pare-feu | `/etc/nftables.conf` | même fichier ; **firewalld est arrêté** (ses règles entreraient en conflit) et `/etc/sysconfig/nftables.conf` renvoie vers `/etc/nftables.conf` pour le redémarrage |
| Correctifs de sécurité | unattended-upgrades | dnf-automatic (`upgrade_type = security`, `apply_updates = yes`) |
| Redémarrage de nuit | `/run/reboot-required` | `needs-restarting -r` (dnf-utils, ou `dnf needs-restarting` sous dnf5) |
| zram | zram-tools | zram-generator (`/etc/systemd/zram-generator.conf`) |
| Message d'accueil | `/etc/update-motd.d` (pam_motd) | même script, lancé par `/etc/profile.d/zz-arrmada-motd.sh` |
| Noms de services | ssh, smbd, nmbd, wsdd2 | sshd, smb, nmb, wsdd |
| Tailscale | dépôt apt | dépôt `.repo` officiel (`fedora`, ou `rhel/<version>`) |

## Limites connues

- **Transcodage** : Fedora ne fournit que `ffmpeg-free` (sans certains codecs) ; Jellyfin a son propre ffmpeg, rien ne change pour lui.
- **Bruit dans le journal d'audit** : `ip`, `nft` et `ping` héritent du verrou `/run/appareils.lock`, ce que SELinux note comme refusé. Sans effet sur le tri des appareils.
- Le bilan de santé cite parfois des commandes Debian (`apt-mark hold`) dans ses conseils.

## Pour tester

Une machine virtuelle neuve (image cloud Fedora ou AlmaLinux), SELinux laissé en mode Enforcing, puis la même commande que sous Ubuntu (`sudo bash -c '…'`) : `wget` est installé s'il manque. Lire chaque avertissement : un paquet introuvable s'y annonce par son nom.

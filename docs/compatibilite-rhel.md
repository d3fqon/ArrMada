# Fedora, RHEL, Rocky, Alma : où en est la compatibilité

ArrMada vise **Debian 13** : c'est le seul système testé de bout en bout. Ce document dit ce qui est déjà prêt pour la famille Red Hat (Fedora, RHEL et ses cousins Rocky et Alma) et ce qui manque encore, pour qui voudrait s'y atteler.

**Règle d'or : ne rien casser sous Debian.** Chaque adaptation passe par un aiguillage (`OS_FAMILLE`) : sous Debian, le script lance exactement les mêmes commandes qu'avant.

## Déjà prêt

| Sujet | Comment |
|---|---|
| Détection | `OS_FAMILLE=rhel` seulement si `apt-get` est absent, `dnf` présent et `/etc/os-release` dit fedora, rhel ou centos. Sinon : `debian`. |
| Installation des paquets | `paquets_index`, `paquets_installer`, `paquet_present` (dnf et rpm au lieu d'apt-get et dpkg). Les noms Debian sont traduits par la table `PAQUET_RHEL` (ex. `dnsutils` → `bind-utils`). Tous les noms traduits existent dans Fedora 43 (vérifié avec `dnf`), sauf `mergerfs`. |
| Noms de services | `service_nom` : `ssh` → `sshd`, `smbd` → `smb`, `nmbd` → `nmb`, `wsdd2` → `wsdd`. |
| Tailscale | Dépôt `.repo` officiel (`fedora`, ou `rhel/<version>`) au lieu du dépôt apt. |
| Redémarrage de nuit | `needs-restarting -r` (dnf-utils) remplace `/run/reboot-required` ; un `dnf` en cours le reporte, comme `apt`. |
| Garde-fou | Avertissement au lancement ; **arrêt net, sans rien modifier**, si SELinux est en mode Enforcing (voir plus bas). |

## Ce qui manque (du plus bloquant au plus anodin)

1. **SELinux** : les quelque 32 dossiers montés dans les conteneurs n'ont pas d'étiquette `:Z` (ou `:z` pour les dossiers partagés entre applis). En mode Enforcing, les applis ne liraient rien. À faire : ajouter le suffixe dans la compose sous rhel seulement (sous Debian, Podman l'ignore, mais autant ne rien changer), puis lever le garde-fou.
2. **Pare-feu** : Fedora active firewalld, qui pose ses propres règles nftables. Le pare-feu du script (`/etc/nftables.conf`) entrerait en conflit. À décider : désactiver firewalld au profit du nôtre, ou traduire nos règles en zones firewalld.
3. **Paquets hors des dépôts officiels** : `ffmpeg` complet (RPM Fusion ; `ffmpeg-free` suffit pour ffprobe), `mergerfs` (COPR ou RPM du projet), `arp-scan` (EPEL sous RHEL), `wsdd`. Sous RHEL, il faut aussi EPEL pour `podman-compose`.
4. **Mises à jour automatiques** : `/etc/apt/apt.conf.d/20auto-upgrades` → `dnf-automatic` (`/etc/dnf/automatic.conf`, `apply_updates = yes`, minuterie `dnf-automatic.timer`).
5. **zram** : `zram-tools` (`/etc/default/zramswap`) → `zram-generator` (`/etc/systemd/zram-generator.conf`), déjà actif d'office sous Fedora.
6. **Écran d'accueil** : `/etc/update-motd.d` n'existe pas ; passer par `/etc/motd.d/` ou un script dans `/etc/profile.d/`. `/etc/issue` affiche « Debian » en dur.
7. **Réseau (adresse fixe)** : les branches NetworkManager et systemd-networkd existent déjà ; ifupdown et resolvconf sont propres à Debian, sans effet sous Fedora (NetworkManager y est la règle). À tester.
8. **Bilan de santé** : il cite `deb.debian.org` et `apt-mark hold` dans ses conseils ; le test DNS vise `debian.org` (sans gravité).

## Pour tester sans risque

Une machine virtuelle Fedora Server neuve (Proxmox : voir `proxmox/`), SELinux en mode Permissive le temps des essais (`setenforce 0`), puis le script comme sous Debian. Lire chaque avertissement : un paquet introuvable s'y annonce par son nom.

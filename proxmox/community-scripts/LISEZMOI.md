# Brouillon pour les « Proxmox VE Community Scripts » — NE PAS SOUMETTRE TOUT DE SUITE

Préparé le 2026-12-22. Le projet n'accepte un nouveau script (dépôt **community-scripts/DevScripts**, pas ProxmoxVE) que si :
- le projet a **au moins 6 mois** (ArrMada : créé le 2026-12-13, donc pas avant **mi-juin 2027**) ;
- il a **au moins 1 000 étoiles** sur GitHub ;
- il publie des archives de version officielles (fait : `ArrMada.tar.gz` + `.sha256`) ;
- il est activement maintenu ; pas d'installation par Docker ni par `git pull` (respecté).

Au moment de soumettre :
1. Relire leurs règles (AGENTS.md, modèle de PR, docs/vm) : le moteur `vm-core.func` évolue vite, ce brouillon suit
   `vm/debian-vm.sh` de décembre 2026 et devra sans doute être adapté.
2. Forker DevScripts, copier `arrmada-vm.sh` dans `vm/` et `arrmada.json` dans `json/` (vérifier les champs, la
   catégorie 13 et `date_created`).
3. Tester sur un vrai Proxmox (commandes de leur doc « fork setup »).
4. Ouvrir la PR à la main, en remplissant la section « AI Assistance » (obligatoire, sinon PR fermée).

Notre propre script `../arrmada-vm.sh` reste la voie conseillée en attendant (assistant, langue, clé SSH, cloud-init rempli).

# Matrice de Conformité ANSSI pour NixOS

Ce document recense l'implémentation des recommandations de sécurité de l'**ANSSI (BP-028 v2.0 - Configuration d'un système GNU/Linux)** et des **Principes de sécurisation d'un poste de travail multi-environnements** appliqués à l'architecture déclarative NixOS de l'OS Factory.

Pour le détail des modules et options disponibles, voir le [Répertoire des Modules NixOS](file:///home/qsw/dev/os-factories/docs/nixos/modules.md).

---

## 🛡️ 1. ANSSI BP-028 : Durcissement du Système d'Exploitation

| Réf | Recommandation | Niveau | État | Implémentation NixOS (`nixos/modules/system/common-security/`) |
|:---|:---|:---:|:---:|:---|
| **R1** | Choisir et configurer son matériel | R | ✅ | Microcode CPU (`hardware.cpu.intel.updateMicrocode` / `amd`), IOMMU |
| **R2** | Configurer le BIOS/UEFI | I | ⏳ | Manuel (Mot de passe superviseur, désactivation boot externe) |
| **R3** | Activer le démarrage sécurisé UEFI | I | ⏳ | Lanzaboote / Secure Boot UKI |
| **R4** | Remplacer les clés préchargées | E | ⏳ | Manuel via PKI interne |
| **R5** | Configurer mot de passe bootloader | I | ✅ | `boot.loader.systemd-boot.enable = true` / mot de passe GRUB si activé |
| **R6** | Protéger paramètres ligne de commande | E | ✅ | `boot.kernelParams` scellés dans l'Unified Kernel Image (UKI) |
| **R7** | Activer l'IOMMU | R | ✅ | `intel_iommu=on` ou `amd_iommu=on`, `iommu=force` |
| **R8** | Options de configuration mémoire | I | ✅ | `page_poison=on`, `slub_debug=FZP`, `pti=on`, `slab_nomerge=yes` |
| **R9** | Options de configuration noyau (sysctl) | I | ✅ | `kernel.dmesg_restrict=1`, `kernel.kptr_restrict=2`, `kernel.sysrq=0` |
| **R10** | Bloquer chargement modules noyau | R | ✅ | `security.lockKernelModules = true` ou `boot.blacklistedKernelModules` |
| **R11** | Activer LSM Yama | I | ✅ | `kernel.yama.ptrace_scope = 2` |
| **R12** | Configuration réseau IPv4 | I | ✅ | `rp_filter=1`, `tcp_syncookies=1`, `accept_redirects=0` |
| **R13** | Désactiver le plan IPv6 (si inutilisé) | I | ✅ | `ipv6.disable=1` ou `net.ipv6.conf.all.disable_ipv6=1` |
| **R14** | Configuration des systèmes de fichiers | I | ✅ | `fs.protected_symlinks=1`, `fs.protected_hardlinks=1`, USBGuard |
| **R15-R27** | Options compilation noyau durci | E | ✅ | `boot.kernelPackages = pkgs.linuxPackages` avec mitigations matérielles et Lockdown |
| **R28** | Partitionnement type | I | ✅ | Partitionnement Disko avec LUKS2, LVM et partitions dédiées |
| **R29** | Restreindre accès `/boot` | R | ✅ | Montage en mode restreint (`0700`, propriétaire root) |
| **R30** | Désactiver comptes inutilisés | M | ✅ | Déclaration stricte `users.mutableUsers = false` |
| **R31** | Mots de passe robustes | M | ✅ | PAM `libpam-pwquality`, dérivation Argon2id pour LUKS2 |
| **R32** | Expirer sessions locales | I | ✅ | `services.logind.settings.Login.IdleAction = "lock"` |
| **R33** | Imputabilité actions administration | I | ✅ | Journalisation des commandes sudo dans `journald` et `auditd` |
| **R34-R35** | Comptes de service dédiés | I | ✅ | Isolation native des daemons systemd sous NixOS |
| **R36** | Modifier valeur UMASK | R | ✅ | `umask 0077` pour les utilisateurs et services sensibles |
| **R37** | Contrôle d'accès obligatoire (MAC) | R | ✅ | `security.apparmor.enable = true` |
| **R38** | Groupe dédié à l'usage de sudo | R | ✅ | Retrait du groupe `wheel` par défaut, usage d'un groupe dédié |
| **R39** | Directives configuration sudo | I | ✅ | `Defaults noexec,requiretty,use_pty,umask=0027,env_reset` |
| **R40-R44** | Restrictions sudo (arguments, éditeur) | I | ✅ | Usage strict de `sudoedit` et interdiction de shells interactifs |
| **R45** | Activer profils AppArmor | R | ✅ | Mode enforce avec `security.apparmor.killUnconfinedConfinables = false` |
| **R46-R49** | SELinux | E | ❌ | AppArmor retenu pour sa simplicité et robustesse sur NixOS |
| **R50** | Restreindre droits fichiers sensibles | I | ✅ | `/nix/store` en lecture seule native |
| **R51** | Remplacement des secrets initiaux | R | ✅ | Gestion des secrets à froid via `sops-nix` et clés `age` |
| **R52** | Accès sockets et pipes | I | ✅ | `fs.protected_fifos=2`, `fs.protected_regular=2` |
| **R53-R57** | Fichiers orphelins, sticky bit, setuid | M/R | ✅ | Contrôle déclaratif de l'arborescence par NixOS |
| **R58** | Minimisation des paquets | M | ✅ | Seuls les paquets déclarés dans `environment.systemPackages` sont installés |
| **R59-R60** | Dépôts de confiance verrouillés | M/R | ✅ | Reproductibilité absolue via `flake.lock` |
| **R61** | Mises à jour régulières | M | ✅ | Mises à jour atomiques A/B via Flakes et `systemd-sysupdate` |
| **R62-R63** | Désactiver services non requis | M/I | ✅ | SSHD, CUPS, Avahi désactivés par défaut sur les postes clients |
| **R64-R65** | Cloisonnement des services | R | ✅ | Sandboxing natif systemd (`ProtectSystem=strict`, `PrivateTmp=true`) |
| **R67-R70** | PAM et Annuaires | I | ✅ | Durcissement déclaratif de PAM (`faillock`, `pwquality`, `yescrypt`) |
| **R71-R73** | Journalisation et Auditd | R | ✅ | Règles `auditd` actives enregistrant les appels système sensibles |
| **R74-R75** | Messagerie locale | I | ❌ | N/A sur poste de travail client (pas de démon SMTP exposé) |
| **R76-R77** | Vérification d'intégrité (HIDS) | E | ✅ | Intégrité cryptographique du store `/nix/store` + AIDE si requis |
| **R78-R80** | Réseau et Pare-feu | M/R | ✅ | `networking.firewall.enable = true` avec journalisation des rejets |

---

## 💻 2. Principes Sécurisation du Poste Multi-Environnements

| Domaine | Exigence de Sécurité | État | Implémentation Technique NixOS |
|:---|:---|:---:|:---|
| **Démarrage & Intégrité** | Chaîne de boot de confiance et immuabilité | ✅ | Bootloader UEFI scellé, UKI, racine éphémère (impermanence) |
| **Chiffrement** | Confidentialité des données au repos | ✅ | Chiffrement intégral LUKS2 avec argon2id via `disko` |
| **Isolation Mémoire** | Protection contre l'exploitation mémoire | ✅ | Kernel hardening, Page poisoning, PTI, Lockdown |
| **Cloisonnement Clients** | Isolation stricte des contextes applicatifs | ✅ | MicroVMs légères dédiées (`microvm.nix`) par projet/client |
| **Périphériques Externes** | Blocage des attaques physiques USB/DMA | ✅ | USBGuard configuré (blocage par défaut), IOMMU forcé |
| **Réseau Étanche** | Filtrage bidirectionnel et tunnels privés | ✅ | Pare-feu strict, VPN WireGuard par MicroVM, DNS sécurisé |
| **Horodatage de Sécurité** | Synchronisation temps sécurisée | ✅ | Chrony / systemd-timesyncd |
| **Gestion des Secrets** | Stockage et déchiffrement sécurisé | ✅ | `sops-nix` avec chiffrement asymétrique Age / SSH host key |
| **Espace Utilisateur** | Personnalisation sans impacter le système | ✅ | Découplage complet via **Home Manager** |

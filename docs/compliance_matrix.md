# Matrice de Conformité ANSSI & Sécurité Multi-Environnements

Ce document constitue la **matrice de référence unique** de l'OS Factory. Elle consigne la traçabilité et l'état d'implémentation des exigences du guide de l'ANSSI **BP-028 (v2.0 du 03/10/2022 - Recommandations de configuration d'un système GNU/Linux)** et des **Principes de sécurisation d'un poste de travail multi-environnements**, appliqués de façon transverse aux deux moteurs de l'usine logicielle :
1. **Moteur `mkosi/`** : Images immuables Debian 12 et Ubuntu (profils `anssi-intermediaire`, `anssi-renforce`, `anssi-eleve`).
2. **Moteur `nixos/`** : Postes de travail SRE et MicroVMs déclaratives isolées.

---

## 📋 Grille de lecture des niveaux ANSSI

L'ANSSI définit quatre niveaux cumulatifs de sécurisation :

| Niveau | Symbole | Description |
| :--- | :---: | :--- |
| **Minimal** | 🟢 **M** | Socle élémentaire de sécurité à appliquer à tout système sans exception. |
| **Intermédiaire** | 🟡 **I** | Durcissement standard de la configuration de base (recommandé pour tout serveur/poste). |
| **Renforcé** | 🟠 **R** | Niveau requis pour les systèmes critiques, exposés ou manipulant des données sensibles. |
| **Élevé** | 🔴 **E** | Résilience maximale pour les environnements de confiance vitale (OIV, OSE, secrets critiques). |

---

## 🛡️ 1. Matrice ANSSI BP-028 : Durcissement du Système d'Exploitation

| Réf | Intitulé Recommandation ANSSI | Niveau | Implémentation `mkosi` (Debian / Ubuntu) | Implémentation `nixos` (Workstation / MicroVM) | État |
|:---|:---|:---:|:---|:---|:---:|
| **R1** | Choisir et configurer son matériel | R | Paquets `intel-microcode` / `amd64-microcode`, options IOMMU | `hardware.cpu.intel.updateMicrocode = true`, `iommu=force` | ✅ |
| **R2** | Configurer le BIOS/UEFI | I | Procédure matérielle (mot de passe superviseur, désactivation boot externe) | Procédure matérielle (mot de passe superviseur, boot USB verrouillé) | ⏳ |
| **R3** | Activer le démarrage sécurisé UEFI | I | Signature Secure Boot via `sbsigntool` avec clés locales / PKI | Intégration Lanzaboote / UKI signés | ⏳ |
| **R4** | Remplacer les clés préchargées | E | Script `generate-keys.sh` (clés PK, KEK, db personnalisées) | Clés de signature personnalisées via PKI interne | ⏳ |
| **R5** | Configurer mot de passe bootloader | I | Protection de GRUB 2 (`grub-mkpasswd-pbkdf2`) | `boot.loader.systemd-boot.editor = false` | ✅ |
| **R6** | Protéger ligne de commande et initramfs | E | Unified Kernel Image (UKI) scellée avec `systemd-stub` | UKI déclaratif avec ligne de commande scellée dans l'image `.efi` | ✅ |
| **R7** | Activer l'IOMMU | R | Paramètres noyau `intel_iommu=on` ou `amd_iommu=on`, `iommu=force` | Paramètres noyau `iommu=force` dans `common-security/kernel.nix` | ✅ |
| **R8** | Paramètres de configuration mémoire | I | `page_poison=on`, `slub_debug=FZP`, `pti=on`, `slab_nomerge=yes` | `init_on_alloc=1`, `init_on_free=1`, `page_alloc.shuffle=1`, `pti=on` | ✅ |
| **R9** | Paramètres de configuration noyau (sysctl) | I | `/etc/sysctl.d/10-kernel.conf` (`dmesg_restrict=1`, `kptr_restrict=2`) | `boot.kernel.sysctl` dans `common-security/sysctl.nix` | ✅ |
| **R10** | Bloquer chargement modules noyau | R | Blacklist `/etc/modprobe.d/` et `kernel.modules_disabled=1` | `boot.blacklistedKernelModules` dans `common-security/boot.nix` | ✅ |
| **R11** | Activer le LSM Yama | I | Module noyau `security=yama` et `kernel.yama.ptrace_scope = 2` | `kernel.yama.ptrace_scope = 2` dans `common-security/sysctl.nix` | ✅ |
| **R12** | Paramètres réseau IPv4 | I | `/etc/sysctl.d/20-network.conf` (`rp_filter=1`, `tcp_syncookies=1`) | `net.ipv4.conf.all.rp_filter = 1`, `tcp_syncookies = 1` | ✅ |
| **R13** | Désactiver le plan IPv6 (si inutilisé) | I | Paramètre noyau `ipv6.disable=1` ou `net.ipv6.conf.all.disable_ipv6=1` | Configurable ou désactivable via `boot.kernelParams` | ✅ |
| **R14** | Options de configuration systèmes fichiers | I | `/etc/sysctl.d/30-fs.conf` (`protected_symlinks=1`, `protected_fifos=2`) | `fs.protected_symlinks = 1`, `fs.protected_fifos = 2` | ✅ |
| **R15-R27** | Durcissement statique noyau | E | Noyau Linux durci avec options de compilation de sécurité | Paquet noyau LTS durci avec Lockdown (`lockdown=confidentiality`) | ✅ |
| **R28** | Partitionnement type | I | Découpage LVM durci (`/`, `/boot`, `/tmp`, `/var`, `/var/log`, `/home`) | Découpage LVM sur LUKS2 via `system/disko/` conforme ANSSI | ✅ |
| **R29** | Restreindre accès `/boot` | R | Options de montage restrictives (`umask=0077`, `noauto` si applicable) | Montage ESP en `umask=0077` propriétaire root | ✅ |
| **R30** | Désactiver comptes utilisateur inutilisés | M | Nettoyage des comptes par défaut via scripts post-install | Immuabilité totale : `users.mutableUsers = false` | ✅ |
| **R31** | Mots de passe robustes | M | Module PAM `pam_pwquality` configuré avec entropie minimale | Hachage Argon2id pour LUKS2 et mots de passe forts | ✅ |
| **R32** | Expirer sessions utilisateur locales | I | `services.logind.extraConfig` (`IdleAction=lock`, `IdleActionSec=15min`) | `services.logind.settings.Login.IdleAction = "lock"` | ✅ |
| **R33** | Imputabilité actions administration | I | Journalisation des commandes `sudo` vers journald et auditd | `security.sudo.extraConfig` (`iolog_dir=/var/log/sudo-io`) | ✅ |
| **R34-R35** | Comptes de service dédiés et exclusifs | I | Comptes de service configurés avec `/usr/sbin/nologin` | Isolation native et isolation déclarative des daemons NixOS | ✅ |
| **R36** | Modifier valeur par défaut de UMASK | R | `UMask 0077` dans `/etc/login.defs` et `/etc/profile` | Umask restrictif configuré dans le profil système | ✅ |
| **R37** | Contrôle d'accès obligatoire (MAC) | R | AppArmor activé par défaut en mode `enforce` | `security.apparmor.enable = true` dans `common-security/apparmor.nix` | ✅ |
| **R38** | Groupe dédié à l'usage de sudo | R | Groupe dédié `wheel`/`sudogrp` avec restrictions sur le binaire sudo | `security.sudo.execWheelOnly = true` | ✅ |
| **R39** | Directives de configuration sudo | I | `/etc/sudoers.d/` (`Defaults use_pty,logfile,timestamp_timeout=15`) | `security.sudo.extraConfig` durci dans `common-security/sudo.nix` | ✅ |
| **R40-R44** | Restrictions sudo et sudoedit | I | Utilisation obligatoire de `sudoedit` et interdiction des jokers | Commandes NOPASSWD strictement restreintes aux binaires signés | ✅ |
| **R45** | Activer profils de sécurité AppArmor | R | Paquet `apparmor-profiles` en mode enforce par défaut | Paquet `pkgs.apparmor-profiles` chargé au boot | ✅ |
| **R46-R49** | SELinux | E | Optionnel (AppArmor privilégié sur Debian/Ubuntu) | AppArmor retenu pour sa stabilité et simplicité sous NixOS | ❌ |
| **R50** | Restreindre accès aux fichiers sensibles | I | Permissions strictes `0600`/`0640` sur `/etc/shadow`, clés privées | `/nix/store` monté en lecture seule native | ✅ |
| **R51** | Remplacer secrets dès l'installation | R | Procédure de premier boot `sre-init` et rotation des clés | Scripts `sre-init-workstation` et `sre-personalize-luks` | ✅ |
| **R52** | Restreindre accès sockets et pipes | I | `fs.protected_fifos = 2` et `fs.protected_regular = 2` | Configuré dans `common-security/sysctl.nix` | ✅ |
| **R53-R57** | Nettoyage orphelins, sticky bit, setuid | M/R | Scripts de vérification automatique post-install | Contrôle cryptographique strict du store NixOS | ✅ |
| **R58** | Minimisation des paquets | M | Construction mkosi minimale (uniquement paquets indispensables) | Aucun paquet installé hors de `environment.systemPackages` | ✅ |
| **R59-R60** | Dépôts de paquets de confiance et signés | M/R | Clés GPG officielles Debian/Ubuntu verrouillées | Reproductibilité absolue verrouillée par `flake.lock` | ✅ |
| **R61** | Effectuer des mises à jour régulières | M | Mises à jour A/B atomiques déclaratives via `systemd-sysupdate` (UKI/sysext) | Mises à jour A/B atomiques déclaratives via `systemd-sysupdate` (UKI/sysext) | ✅ |
| **R62-R63** | Désactiver services et fonctions non requis | M/I | Profils `workload` sans serveur X11 ni services d'écoute réseau | Désactivation de tout démon non explicitement activé | ✅ |
| **R64-R65** | Cloisonnement des services | R | Sandboxing systemd (`ProtectSystem=strict`, `PrivateTmp=true`) | Sandboxing systemd natif et MicroVMs d'isolation | ✅ |
| **R67-R70** | PAM et Annuaires | I | Hachage `yescrypt` et module `pam_faillock` | Module PAM sécurisé avec verrouillage de compte | ✅ |
| **R71-R73** | Journalisation et Auditd | R | Démon `auditd` actif avec règles de surveillance CIS/ANSSI | Règles `auditd` complètes dans `common-security/auditd.nix` | ✅ |
| **R74-R75** | Messagerie locale | I | Aucun démon SMTP exposé sur le réseau | Aucun démon MTA actif sur les postes clients | ❌ |
| **R76-R77** | Vérification d'intégrité (HIDS) | E | Intégrité assurée par UKI signé + DM-Verity | Intégrité cryptographique SHA-256 du `/nix/store` | ✅ |
| **R78-R80** | Réseau et Pare-feu | M/R | Pare-feu `nftables` actif avec politique DROP par défaut | `networking.firewall.enable = true` avec logs des rejets | ✅ |

---

## 💻 2. Principes de Sécurisation du Poste SRE Multi-Environnements

| Domaine | Exigence de Sécurité | Implémentation `mkosi` (Debian/Ubuntu) | Implémentation `nixos` (Poste / MicroVM) | État |
|:---|:---|:---|:---|:---:|
| **Démarrage & Intégrité** | Chaîne de boot de confiance et immuabilité | Image disque en lecture seule avec UKI signé Secure Boot | Racine éphémère en RAM (`tmpfs`), UKI et bootloader scellé | ✅ |
| **Chiffrement au Repos** | Confidentialité totale des disques | Chiffrement LUKS2 avec Argon2id géré par `systemd-cryptsetup` | Chiffrement LVM sur LUKS2 configuré via `system/disko/` | ✅ |
| **Isolation Mémoire** | Protection contre l'exploitation mémoire | Mitigations CPU complètes, Page poisoning, ASLR | Kernel hardening, PTI, randomisation de pile, Lockdown | ✅ |
| **Cloisonnement Projets** | Ségrégation étanche des contextes clients | Conteneurs nspawn isolés ou machines virtuelles QEMU | MicroVMs légères dédiées (`microvm.nix`) par environnement | ✅ |
| **Périphériques Externes** | Protection contre les attaques physiques USB/DMA | Daemon USBGuard avec politique de blocage par défaut | Module `common-security/usbguard.nix` et IOMMU forcé | ✅ |
| **Réseau Étanche** | Filtrage bidirectionnel et tunnels dédiés | Règles NFTables étanches et profils WireGuard isolés | Pare-feu strict, résolveur local `dnsmasq`, `common-wireguard` | ✅ |
| **Horodatage de Sécurité** | Synchronisation temps sécurisée et certifiée | Client NTP sécurisé (Chrony / `systemd-timesyncd`) | Synchronisation NTS déclarative sans dérive | ✅ |
| **Gestion des Secrets** | Stockage et déchiffrement sécurisé à la volée | Clés chiffrées montées à la volée via `tmpfs` | Déchiffrement automatique avec `sops-nix` et clé SSH d'hôte | ✅ |
| **Espace Utilisateur** | Personnalisation isolée du socle OS | Profils bash/zsh restreints par utilisateur | Découplage complet via **Home Manager** (`modules/home/`) | ✅ |

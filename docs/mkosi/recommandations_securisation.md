# Recommandations de sécurisation d'un système GNU/Linux (ANSSI-BP-028 v2.0)

Ce document synthétise les exigences et recommandations du guide de l'ANSSI **"Recommandations de configuration d'un système GNU/Linux" (BP-028 v2.0 du 03/10/2022)**, classées par niveau de sécurisation.

---

## 📋 Grille de lecture des niveaux de durcissement

L'ANSSI définit quatre niveaux cumulatifs de durcissement :

| Niveau | Symbole | Description |
| :--- | :---: | :--- |
| **Minimal** | 🟢 **M** | À mettre en œuvre systématiquement sur tout système. |
| **Intermédiaire** | 🟡 **I** | À mettre en œuvre dès que possible sur la plupart des systèmes (socle standard). |
| **Renforcé** | 🟠 **R** | À mettre en œuvre sur des systèmes ayant un fort besoin de sécurité ou isolant plusieurs applications. |
| **Élevé** | 🔴 **E** | À mettre en œuvre si les ressources internes ont les compétences et le temps nécessaire pour assurer le maintien en condition de sécurité. |

---

## 🟢 1. Niveau de sécurisation : Minimal (M)

Ces recommandations constituent le socle de sécurité de base devant être appliqué à l'ensemble des systèmes GNU/Linux de l'organisation.

### Comptes et Accès
* **R30 - Désactiver les comptes utilisateur inutilisés**
  * Les comptes utilisateur inutilisés doivent être désactivés au niveau du système pour réduire la surface d'attaque.
* **R31 - Utiliser des mots de passe robustes**
  * Appliquer les recommandations de la note technique de l'ANSSI sur l'authentification multifacteur et les mots de passe. Le mot de passe doit être unique et propre à chaque machine.

### Droits et Système de fichiers
* **R53 - Éviter les fichiers ou répertoires sans utilisateur ou sans groupe connu**
  * Identifier et corriger les fichiers orphelins (sans propriétaire ou groupe valide existant dans `/etc/passwd` ou `/etc/group`).
  * Commandes de détection : `find / -type f \( -nouser -o -nogroup \) -ls`
* **R54 - Activer le sticky bit sur les répertoires inscriptibles**
  * Tous les répertoires accessibles en écriture par tous (`world-writable`) doivent avoir le *sticky bit* positionné (ex: `/tmp`, `/var/tmp`) pour empêcher la suppression de fichiers par des utilisateurs non-propriétaires. De plus, s'assurer que le propriétaire de ces dossiers est `root`.
  * Commande de détection : `find / -type d \( -perm -0002 -a \! -perm -1000 \) -ls`
* **R56 - Éviter l'usage d'exécutables avec les droits spéciaux setuid et setgid**
  * Seuls les logiciels de confiance issus de la distribution et conçus pour cela doivent posséder ces bits. Les exécutables non nécessaires doivent être nettoyés ou leurs permissions restreintes.

### Gestion des paquets et services
* **R58 - N'installer que les paquets strictement nécessaires**
  * Le choix des paquets installés doit être aussi minimal que possible pour limiter la surface d'attaque et simplifier la maintenance.
* **R59 - Utiliser des dépôts de paquets de confiance**
  * Seuls les dépôts internes à l'organisation ou officiels de la distribution/éditeur doivent être configurés et utilisés.
* **R61 - Effectuer des mises à jour régulières**
  * Mettre en œuvre une procédure de mise à jour de sécurité régulière, réactive et automatisée pour corriger rapidement les vulnérabilités connues.
* **R62 - Désactiver les services non nécessaires**
  * Tout service non requis par le rôle de la machine (notamment ceux en écoute réseau) doit être désinstallé ou désactivé (ex: services d'auto-configuration DHCP/Zeroconf inutiles, serveurs X11 sur des serveurs, etc.).
* **R68 - Protéger les mots de passe stockés**
  * Utiliser des fonctions de hachage cryptographiques robustes pour le stockage (ex: `yescrypt` ou `SHA-512` avec un nombre de tours élevé dans PAM `/etc/pam.d/common-password`).
* **R80 - Réduire la surface d'attaque des services réseau**
  * Les services réseau ne doivent écouter que sur les interfaces réseau nécessaires (ex: lier un service local uniquement à `127.0.0.1` ou `::1`).

---

## 🟡 2. Niveau de sécurisation : Intermédiaire (I)

Ces recommandations s'ajoutent aux exigences minimales et visent à durcir la configuration par défaut du système d'exploitation et des principaux composants.

### Matériel et Chargeur de démarrage (Boot)
* **R2 - Configurer le BIOS/UEFI**
  * Appliquer des mots de passe d'accès et configurer le BIOS/UEFI de manière sécurisée (désactivation des périphériques non utilisés, ordre de démarrage figé, etc.).
* **R3 - Activer le démarrage sécurisé UEFI**
  * Activer le *Secure Boot* UEFI associé à la signature de la distribution (usage du chargeur signé `shim` et signature du noyau).
* **R5 - Configurer un mot de passe pour le chargeur de démarrage**
  * Protéger le chargeur de démarrage (ex: GRUB 2) par mot de passe afin d'empêcher la modification des options de configuration du noyau lors du boot (ex: l'accès direct à un shell via `init=/bin/sh`).

### Mémoire et Noyau (Kernel)
* **R8 - Paramétrer les options de configuration de la mémoire**
  * Configurer les paramètres mémoire du noyau lors du boot dans le chargeur de démarrage :
    * `page_poison=on` : Remplit les pages libérées avec des motifs pour limiter les fuites d'informations.
    * `pti=on` : Force l'utilisation de *Page Table Isolation* contre Meltdown.
    * `slab_nomerge=yes` : Désactive la fusion des caches slab pour compliquer les *heap overflows*.
    * `slub_debug=FZP` : Active les tests de cohérence et le poisoning sur l'allocateur SLUB.
    * `spec_store_bypass_disable=seccomp` : Active la contre-mesure pour Spectre v4 via `seccomp`.
    * `spectre_v2=on` : Active la contre-mesure pour Spectre v2.
    * `mds=full,nosmt` : Atténue les vulnérabilités MDS (Intel) et désactive le SMT si requis.
    * `mce=0` : Force un kernel panic sur les erreurs non corrigées signalées par *Machine Check Exception*.
    * `page_alloc.shuffle=1` : Active la randomisation de l'allocateur de pages.
    * `rng_core.default_quality=500` : Augmente la confiance dans le HWRNG du TPM.
* **R9 - Paramétrer les options de configuration du noyau (sysctl)**
  * Configurer le fichier `/etc/sysctl.conf` avec les valeurs suivantes :
    * `kernel.dmesg_restrict = 1` (Restreint l'accès au buffer dmesg)
    * `kernel.kptr_restrict = 2` (Masque les adresses noyau dans `/proc`)
    * `kernel.pid_max = 65536` (Limite l'espace des PIDs)
    * `kernel.perf_cpu_time_max_percent = 1` et `kernel.perf_event_max_sample_rate = 1` (Restreint perf)
    * `kernel.perf_event_paranoid = 2` (Interdit l'accès non privilégié à `perf_event_open()`)
    * `kernel.randomize_va_space = 2` (Active l'ASLR)
    * `kernel.sysrq = 0` (Désactive les touches magiques SysRq)
    * `kernel.unprivileged_bpf_disabled = 1` (Restreint eBPF aux privilégiés)
    * `kernel.panic_on_oops = 1` (Force un panic lors d'un Oops noyau)
* **R11 - Activer et configurer le LSM Yama**
  * Charger le module Yama lors du boot (`security=yama`) et configurer `kernel.yama.ptrace_scope = 1` (ou plus) dans `/etc/sysctl.conf` pour restreindre l'usage de `ptrace` aux processus descendants.

### Réseau
* **R12 - Paramétrer les options de configuration du réseau IPv4**
  * Configurer les paramètres réseau dans `/etc/sysctl.conf` (pour un hôte serveur type non-routeur) :
    * `net.core.bpf_jit_harden = 2` (Durcit le JIT eBPF)
    * `net.ipv4.ip_forward = 0` (Désactive le routage)
    * `net.ipv4.conf.all.accept_local = 0`
    * `net.ipv4.conf.all.accept_redirects = 0` et `net.ipv4.conf.default.accept_redirects = 0`
    * `net.ipv4.conf.all.secure_redirects = 0` et `net.ipv4.conf.default.secure_redirects = 0`
    * `net.ipv4.conf.all.shared_media = 0` et `net.ipv4.conf.default.shared_media = 0`
    * `net.ipv4.conf.all.accept_source_route = 0` et `net.ipv4.conf.default.accept_source_route = 0`
    * `net.ipv4.conf.all.arp_filter = 1`
    * `net.ipv4.conf.all.arp_ignore = 2`
    * `net.ipv4.conf.all.route_localnet = 0`
    * `net.ipv4.conf.all.drop_gratuitous_arp = 1`
    * `net.ipv4.conf.default.rp_filter = 1` et `net.ipv4.conf.all.rp_filter = 1` (Filtre anti-spoofing)
    * `net.ipv4.conf.default.send_redirects = 0` et `net.ipv4.conf.all.send_redirects = 0`
    * `net.ipv4.icmp_ignore_bogus_error_responses = 1`
    * `net.ipv4.ip_local_port_range = 32768 65535`
    * `net.ipv4.tcp_rfc1337 = 1`
    * `net.ipv4.tcp_syncookies = 1` (Protection SYN Flood)
* **R13 - Désactiver le plan IPv6**
  * Si IPv6 n'est pas utilisé, le désactiver complètement en passant `ipv6.disable=1` en argument au noyau (ou via `sysctl` : `net.ipv6.conf.all.disable_ipv6=1` et `net.ipv6.conf.default.disable_ipv6=1`).

### Système de fichiers et cloisonnement
* **R14 - Paramétrer les options de configuration des systèmes de fichiers**
  * Configurer dans `/etc/sysctl.conf` :
    * `fs.suid_dumpable = 0` (Empêche la création de coredump pour les exécutables setuid)
    * `fs.protected_fifos = 2` et `fs.protected_regular = 2` (Empêche l'ouverture de FIFOs et fichiers réguliers hors du propriétaire dans les répertoires sticky)
    * `fs.protected_symlinks = 1` et `fs.protected_hardlinks = 1` (Restreint la création de liens symboliques et physiques)
* **R28 - Partitionnement type**
  * Séparer les répertoires sensibles et variables sur des partitions dédiées avec des options de montage restrictives (`nosuid`, `nodev`, `noexec`, `ro` le cas échéant) :
    * `/boot` : `nosuid,nodev,noexec`
    * `/opt` : `nosuid,nodev`
    * `/tmp` : `nosuid,nodev,noexec` (ou de type `tmpfs`)
    * `/srv` : `nosuid,nodev`
    * `/home` : `nosuid,nodev,noexec`
    * `/proc` : `hidepid=2` (Masque les processus des autres utilisateurs)
    * `/usr` : `nodev`
    * `/var` : `nosuid,nodev,noexec`
    * `/var/log` : `nosuid,nodev,noexec`
    * `/var/tmp` : `nosuid,nodev,noexec`

### Sessions et Comptes d'administration
* **R32 - Expirer les sessions utilisateur locales**
  * Verrouiller ou fermer automatiquement les sessions utilisateur locales (TTY, sessions graphiques) après un certain délai d'inactivité.
* **R33 - Assurer l'imputabilité des actions d'administration**
  * Utiliser des comptes nominatifs pour chaque administrateur et tracer toutes les commandes exécutées avec privilèges (via `sudo` ou journalisation de processus avec `auditd`).
* **R34 - Désactiver les comptes de service**
  * Les comptes système dédiés aux services (ex: `www-data`, `nobody`, `daemon`) ne doivent pas posséder de shell de connexion valide (les configurer avec `/sbin/nologin` ou `/bin/false` et désactiver leur mot de passe).
* **R35 - Utiliser des comptes de service uniques et exclusifs**
  * Chaque service (ex: Nginx, PHP-FPM, MySQL) doit fonctionner sous son propre compte système dédié pour éviter le croisement de privilèges (bannir l'utilisation générique du compte `nobody`).

### Configuration de Sudo
* **R39 - Modifier les directives de configuration sudo**
  * Configurer `/etc/sudoers` avec des options strictes par défaut :
    * `Defaults noexec,requiretty,use_pty,umask=0027`
    * `Defaults ignore_dot,env_reset`
* **R40 - Utiliser des utilisateurs cibles non-privilégiés pour les commandes sudo**
  * Restreindre les privilèges accordés par `sudo` à un utilisateur cible non root (ex: permettre uniquement d'exécuter une commande en tant qu'utilisateur `nginx` et non `root` si le besoin d'administration est limité à ce service).
* **R42 - Bannir les négations dans les spécifications sudo**
  * Ne pas utiliser de négation (`!`) pour restreindre des commandes (ex: `ALL, !/bin/sh` est facilement contournable en copiant ou renommant le binaire). Préférer une liste d'autorisation stricte.
* **R43 - Préciser les arguments dans les spécifications sudo**
  * Éviter l'usage de jokers (`*`) dans `/etc/sudoers`. Toujours spécifier explicitement les arguments autorisés pour chaque commande. Si aucun argument n'est permis, spécifier une chaîne vide `""`.
* **R44 - Éditer les fichiers de manière sécurisée avec sudo**
  * Ne pas permettre l'exécution directe d'éditeurs de texte (comme `vi` ou `nano`) via `sudo` (risque d'échappement vers un shell). Utiliser exclusivement la commande `sudoedit` pour l'édition de fichiers.

### Fichiers et Répertoires
* **R50 - Restreindre les droits d'accès aux fichiers et aux répertoires sensibles**
  * Les fichiers sensibles (`/etc/shadow`, `/etc/gshadow`, clés SSH privées) ne doivent être lisibles que par root ou le groupe système dédié, et le reste des utilisateurs ne doit disposer d'aucun accès (droits `0600` ou `0640`).
* **R52 - Restreindre les accès aux sockets et aux pipes nommées**
  * Protéger les sockets UNIX et pipes nommées en les plaçant dans des répertoires aux permissions d'accès restreintes.
* **R55 - Séparer les répertoires temporaires des utilisateurs**
  * Garantir à chaque utilisateur un espace temporaire privé sous `/tmp` en utilisant des modules PAM comme `pam_mktemp` ou `pam_namespace` pour éviter les conflits et espionnages.

### Services Système et Réseau
* **R63 - Désactiver les fonctionnalités des services non essentielles**
  * Restreindre la configuration des services démarrés au strict minimum nécessaire (désactiver les modules inutiles d'un serveur web, les redirections d'agents SSH, etc.).
* **R67 - Sécuriser les authentifications distantes par PAM**
  * Chiffrer et sécuriser les canaux d'authentification distants (LDAP, Kerberos) utilisés par PAM.
* **R69 - Sécuriser les accès aux bases utilisateur distantes**
  * Configurer une liaison sécurisée (TLS/SSL) lorsque NSS interroge un annuaire distant (ex: LDAP) pour récupérer les comptes système.
* **R70 - Séparer les comptes système et d'administrateur de l'annuaire**
  * Éviter tout recouvrement entre les comptes locaux du système (notamment `root`) et les comptes gérés dans l'annuaire centralisé.
* **R74 - Durcir le service de messagerie locale**
  * Configurer le serveur de messagerie local (ex: MTA) pour n'écouter que sur l'interface de boucle locale `127.0.0.1` et rejeter les connexions réseau externes.
* **R75 - Configurer un alias de messagerie des comptes de service**
  * Rediriger les courriels des comptes système (notamment `root`) vers une boîte mail d'administration active pour s'assurer que les rapports de tâches chronométrées (cron) ou les alertes système soient lus.
* **R79 - Durcir et surveiller les services exposés**
  * Appliquer des mesures de durcissement spécifiques à chaque service directement exposé sur un réseau non maîtrisé (WAF, rate limiting, etc.).

---

## 🟠 3. Niveau de sécurisation : Renforcé (R)

Ce niveau est requis pour les architectures exposées ou les systèmes manipulant des données sensibles. Il fait intervenir des notions de contrôle d'accès obligatoire (MAC), de journalisation fine et d'isolation logique.

### Matériel et Noyau
* **R1 - Choisir et configurer son matériel**
  * Appliquer les recommandations de configuration matérielle de l'ANSSI pour les postes clients et serveurs x86 (durcissement du processeur, clés de confiance matérielles TPM, etc.).
* **R7 - Activer l'IOMMU**
  * Activer l'IOMMU pour isoler l'accès mémoire des périphériques d'E/S (ajouter `iommu=force` dans les paramètres de boot du noyau).
* **R10 - Désactiver le chargement des modules noyau**
  * Bloquer le chargement à chaud de tout nouveau module noyau après le démarrage du système en positionnant `kernel.modules_disabled = 1` dans `/etc/sysctl.conf` (nécessite le chargement préalable de tous les modules requis).

### Séparation des privilèges et Sudo
* **R29 - Restreindre les accès au dossier /boot**
  * Ne pas monter automatiquement la partition `/boot` au démarrage (`noauto` dans `/etc/fstab`). Restreindre son accès en lecture/écriture uniquement à l'utilisateur `root`.
* **R36 - Modifier la valeur par défaut de UMASK**
  * Positionner l'UMASK par défaut à `0077` pour les shells utilisateurs (dans `/etc/profile`) et à `0027` (ou plus restrictif) pour les services systemd (via `UMask=0027` dans les définitions de services).
* **R38 - Créer un groupe dédié à l'usage de sudo**
  * Restreindre le droit d'exécuter `sudo` à un groupe dédié d'utilisateurs (ex: `sudogrp` ou `wheel`) et interdire son accès aux autres en modifiant les permissions du binaire `/usr/bin/sudo`.
* **R41 - Limiter l'utilisation de commandes nécessitant la directive EXEC**
  * Réduire au strict minimum les privilèges de type `EXEC` dans `/etc/sudoers` pour limiter les risques de création de sous-processus.

### Contrôle d'Accès Obligatoire (MAC)
* **R37 - Utiliser des fonctionnalités de contrôle d'accès obligatoire MAC**
  * Activer et mettre en œuvre une politique MAC (comme AppArmor ou SELinux) en complément du modèle DAC traditionnel (Unix) pour limiter les capacités d'une application compromise.
* **R45 - Activer les profils de sécurité AppArmor**
  * Si AppArmor est utilisé, s'assurer que tous les profils de sécurité fournis par la distribution pour les services sensibles (ex: syslog, ntp) soient activés en mode `enforce` par défaut.

### Cycle de vie et paquets
* **R51 - Changer les secrets et droits d'accès dès l'installation**
  * Remplacer systématiquement tous les secrets par défaut (mots de passe, clés de chiffrement, certificats SSH) immédiatement après l'installation ou le déploiement du système.
* **R57 - Éviter l'usage d'exécutables avec les droits spéciaux setuid root et setgid root**
  * Retirer ces bits spéciaux sur tous les exécutables système non strictement requis par les administrateurs et privilégier des mécanismes de délégation de privilèges plus fins (ex: `capabilities` Linux).
* **R60 - Utiliser des dépôts de paquets durcis**
  * Choisir de préférence des dépôts fournissant des binaires ayant subi des optimisations de sécurité lors de leur compilation (ex: PIE, Stack Protector, Fortify Source).

### Cloisonnement et Services
* **R64 - Configurer les privilèges des services**
  * Analyser et restreindre les privilèges système (capabilities Linux, namespace d'utilisateur) alloués à chaque démon au strict nécessaire.
* **R65 - Cloisonner les services**
  * Isoler logiquement les processus en exploitant les mécanismes intégrés au noyau Linux (`namespaces`, `cgroups`, filtres `seccomp`).
* **R78 - Cloisonner les services réseau**
  * Héberger les services réseau sur des environnements d'exécution distincts (conteneurs isolés, machines virtuelles, ou serveurs dédiés) pour éviter la compromission en chaîne.

### Journalisation avancée (Auditd)
* **R71 - Mettre en place un système de journalisation**
  * Appliquer les recommandations de l'ANSSI pour l'architecture d'un système de journalisation (centralisation et sécurisation des logs).
* **R72 - Mettre en place des journaux d'activité de service dédiés**
  * Chaque service doit posséder son propre journal, accessible uniquement par le système de journalisation (syslog) et non modifiable ou supprimable par le service lui-même.
* **R73 - Journaliser l'activité système avec auditd**
  * Mettre en œuvre le démon `auditd` avec des règles strictes pour enregistrer les appels système sensibles (ex: montage, exécution de binaire, chargement de module, modification de `/etc/`, etc.).

---

## 🔴 4. Niveau de sécurisation : Élevé (E)

Ces recommandations s'adressent aux systèmes critiques (type OIV / OSE) nécessitant une résilience extrême face à des attaquants étatiques ou très déterminés. Elles requièrent un effort opérationnel lourd.

### Protection matérielle et Démarrage de confiance
* **R4 - Remplacer les clés préchargées**
  * Remplacer l'ensemble des clés cryptographiques fournies par défaut par les constructeurs (clés PK/KEK de Microsoft/OEM) par des clés propres à l'organisation pour la signature de l'UEFI, du chargeur et du noyau (nécessite une PKI interne).
* **R6 - Protéger les paramètres de ligne de commande du noyau et l'initramfs**
  * Générer une image de démarrage unifiée (*Unified Kernel Image* - UKI) regroupant le noyau, l'initramfs et la ligne de commande du noyau au sein d'un seul binaire UEFI signé, afin de garantir l'intégrité de la chaîne de boot lors du démarrage sécurisé.

### Compilation du Noyau (Hardening Statique)
Ces options nécessitent de recompiler le noyau Linux en activant des options de durcissement spécifiques à la compilation :

* **R15 - Paramétrer les options de compilation pour la gestion de la mémoire**
  * `CONFIG_STRICT_KERNEL_RWX=y` (Interdit les pages mémoire noyau à la fois en écriture et en exécution)
  * `CONFIG_DEBUG_WX=y` (Rapporte les permissions de mapping mémoire dangereuses)
  * `CONFIG_DEBUG_FS=n` (Désactive debugfs)
  * `CONFIG_STACKPROTECTOR=y` et `CONFIG_STACKPROTECTOR_STRONG=y` (Active le stack canary)
  * `#CONFIG_DEVMEM is not set` (Désactive `/dev/mem` pour interdire l'accès direct à la mémoire physique)
  * `CONFIG_SCHED_STACK_END_CHECK=y` (Détecte la corruption de pile)
  * `CONFIG_HARDENED_USERCOPY=y` (Vérifie les limites mémoire lors des copies vers/depuis l'espace utilisateur)
  * `#CONFIG_HARDENED_USERCOPY_FALLBACK is not set`
  * `CONFIG_VMAP_STACK=y` (Ajoute des pages de garde aux piles d'exécution du noyau)
  * `CONFIG_REFCOUNT_FULL=y` (Vérifie les compteurs de référence noyau)
  * `CONFIG_FORTIFY_SOURCE=y` (Détecte les dépassements de tampons sur les fonctions de chaînes)
  * `#CONFIG_ACPI_CUSTOM_METHOD is not set`
  * `#CONFIG_DEVKMEM is not set` (Désactive `/dev/kmem`)
  * `#CONFIG_PROC_KCORE is not set`
  * `#CONFIG_COMPAT_VDSO is not set` (Désactive la rétrocompatibilité VDSO)
  * `CONFIG_RETPOLINE=y` (Atténuation Spectre v2)
  * `CONFIG_LEGACY_VSYSCALL_NONE=y` (Désactive vsyscall)
* **R16 - Paramétrer les options de compilation pour les structures de données du noyau**
  * Activer les options de contrôle d'intégrité des structures internes :
    * `CONFIG_DEBUG_CREDENTIALS=y`
    * `CONFIG_DEBUG_NOTIFIERS=y`
    * `CONFIG_DEBUG_LIST=y` (Vérifie les listes doublement chaînées)
    * `CONFIG_DEBUG_SG=y`
    * `CONFIG_BUG_ON_DATA_CORRUPTION=y` (Panic en cas de corruption de données)
* **R17 - Paramétrer les options de compilation pour l'allocateur mémoire**
  * `CONFIG_SLAB_FREELIST_RANDOM=y` (Aléatorise le chaînage des blocs libres)
  * `CONFIG_SLUB=y`
  * `CONFIG_SLAB_FREELIST_HARDENED=y` (Durcit les métadonnées de l'allocateur)
  * `CONFIG_SLAB_MERGE_DEFAULT=n` (Évite la fusion des caches SLAB)
  * `CONFIG_SLUB_DEBUG=y`
* **R18 - Paramétrer les options de compilation pour la gestion des modules noyau**
  * Si l'usage de modules est inévitable, forcer leur signature :
    * `CONFIG_MODULES=y`
    * `CONFIG_STRICT_MODULE_RWX=y`
    * `CONFIG_MODULE_SIG=y`
    * `CONFIG_MODULE_SIG_FORCE=y` (Rejette les modules non signés)
    * `CONFIG_MODULE_SIG_ALL=y` (Signe automatiquement les modules lors de la compilation)
    * `CONFIG_MODULE_SIG_SHA512=y` et `CONFIG_MODULE_SIG_HASH="sha512"`
    * `CONFIG_MODULE_SIG_KEY="certs/signing_key.pem"`
* **R19 - Paramétrer les options de compilation pour les évènements anormaux**
  * `CONFIG_BUG=y` (Rapports d'appels à BUG())
  * `CONFIG_PANIC_ON_OOPS=y` (Arrêt complet du système lors d'un comportement inattendu du noyau)
  * `CONFIG_PANIC_TIMEOUT=-1` (Empêche le redémarrage automatique après un panic)
* **R20 - Paramétrer les options de compilation pour les primitives de sécurité du noyau**
  * `CONFIG_SECCOMP=y` (Filtrage des appels système)
  * `CONFIG_SECCOMP_FILTER=y`
  * `CONFIG_SECURITY=y` (Prise en charge des LSM)
  * `CONFIG_SECURITY_YAMA=y` (Yama LSM)
  * `#CONFIG_SECURITY_WRITABLE_HOOKS is not set` (Maintient les hooks LSM en lecture seule)
* **R21 - Paramétrer les options de compilation pour les plugins du compilateur**
  * `CONFIG_GCC_PLUGINS=y`
  * `CONFIG_GCC_PLUGIN_LATENT_ENTROPY=y` (Améliore la génération d'entropie au boot)
  * `CONFIG_GCC_PLUGIN_STACKLEAK=y` (Efface le contenu de la pile noyau à la fin de chaque syscall)
  * `CONFIG_GCC_PLUGIN_STRUCTLEAK=y` et `CONFIG_GCC_PLUGIN_STRUCTLEAK_BYREF_ALL=y` (Initialise les structures locales pour éviter les fuites de données)
  * `CONFIG_GCC_PLUGIN_RANDSTRUCT=y` (Randomise la disposition des structures sensibles du noyau)
* **R22 - Paramétrer les options de compilation pour la pile réseau**
  * `#CONFIG_IPV6 is not set` (Désactive complètement IPv6 dès la compilation s'il n'est pas utilisé)
  * `CONFIG_SYN_COOKIES=y` (Active le support natif des SYN cookies)
* **R23 - Paramétrer les options de compilation pour divers comportements du noyau**
  * `#CONFIG_KEXEC is not set` (Interdit le kexec/chargement à chaud d'un nouveau noyau)
  * `#CONFIG_HIBERNATION is not set` (Interdit l'hibernation)
  * `#CONFIG_BINFMT_MISC is not set` (Désactive le support des formats binaires arbitraires)
  * `#CONFIG_LEGACY_PTYS is not set` (Désactive les anciens pseudo-terminaux)
  * `#CONFIG_MODULES is not set` (Désactive complètement le support des modules noyau si tout est compilé en dur)

### compilation du Noyau par Architecture (Hardening Statique spécifique)
* **R24 - Paramétrer les options de compilation spécifiques aux architectures 32 bits**
  * `CONFIG_HIGHMEM64G=y` et `CONFIG_X86_PAE=y` (Active le bit NX sur architecture 32 bits).
  * `CONFIG_DEFAULT_MMAP_MIN_ADDR=65536`
  * `CONFIG_RANDOMIZE_BASE=y` (KASLR)
* **R25 - Paramétrer les options de compilation spécifiques aux architectures x86_64 bits**
  * `CONFIG_X86_64=y`
  * `CONFIG_DEFAULT_MMAP_MIN_ADDR=65536`
  * `CONFIG_RANDOMIZE_BASE=y`
  * `CONFIG_RANDOMIZE_MEMORY=y`
  * `CONFIG_PAGE_TABLE_ISOLATION=y`
  * `#CONFIG_IA32_EMULATION is not set` (Désactive la compatibilité 32 bits pour réduire la surface d'attaque)
  * `#CONFIG_MODIFY_LDT_SYSCALL is not set`
* **R26 - Paramétrer les options de compilation spécifiques aux architectures ARM**
  * `CONFIG_DEFAULT_MMAP_MIN_ADDR=32768`
  * `CONFIG_VMSPLIT_3G=y`
  * `CONFIG_STRICT_MEMORY_RWX=y`
  * `CONFIG_CPU_SW_DOMAIN_PAN=y` (Équivalent de SMAP sur ARM)
  * `#CONFIG_OABI_COMPAT is unset` (Désactive l'ancienne ABI ARM)
* **R27 - Paramétrer les options de compilation spécifiques aux architectures ARM 64 bits**
  * `CONFIG_DEFAULT_MMAP_MIN_ADDR=32768`
  * `CONFIG_RANDOMIZE_BASE=y` (KASLR)
  * `CONFIG_ARM64_SW_TTBR0_PAN=y` (Protection PAN logicielle/matérielle)
  * `CONFIG_UNMAP_KERNEL_AT_EL0=y` (KAISER / atténuation Meltdown)

### Contrôle d'accès et confinement élevés
* **R46 - Activer SELinux avec la politique targeted**
  * Si SELinux est employé, l'activer en mode `enforce` avec la politique `targeted` pour confiner chaque service système dans son propre domaine.
* **R47 - Confiner les utilisateurs interactifs non privilégiés**
  * Associer les utilisateurs interactifs non privilégiés à un profil ou utilisateur SELinux restreint (`user_u` plutôt que `unconfined_t`) pour limiter leurs actions en cas de compromission de session.
* **R48 - Paramétrer les variables SELinux**
  * Appliquer des politiques restrictives via les variables booléennes de SELinux (ex: `allow_execheap=off`, `allow_execmem=off`, `allow_execstack=off`, `secure_mode_insmod=on`, `ssh_sysadm_login=off`).
* **R49 - Désinstaller les outils de débogage de politique SELinux**
  * Ne pas installer les outils d'administration et de débogage (comme `setroubleshoot`) sur les serveurs de production.

### Cloisonnement avancé et intégrité
* **R66 - Durcir les composants de cloisonnement**
  * Durcir spécifiquement les hyperviseurs, daemons de conteneurs (ex: Docker, Podman) et outils de virtualisation en production.
* **R76 - Sceller et vérifier l'intégrité des fichiers (HIDS)**
  * Déployer un logiciel de vérification d'intégrité (ex: Tripwire, AIDE, Samhain) pour sceller les répertoires et fichiers critiques (exécutables, bibliothèques, configurations `/etc/`) et détecter toute modification.
* **R77 - Protéger la base de données des scellés**
  * Signer cryptographiquement la base de données des empreintes du HIDS, et de préférence la stocker ou l'analyser sur une machine distante et isolée.

---

> [!NOTE]
> *Ce document a été généré automatiquement à partir du guide officiel de l'ANSSI [fr_np_linux_configuration-v2.0.pdf](file:///home/qsw/dev/os-factory/docs/ref/fr_np_linux_configuration-v2.0.pdf).*

# Guide de Fonctionnement de mkosi

Ce document regroupe les concepts essentiels, les mécanismes internes de **mkosi**, la chronologie d'exécution d'un build, la comparaison détaillée des répertoires de surcharge et les détails opérationnels issus des expérimentations (comptes utilisateurs, artefacts, options de performance et émulation QEMU).

---

## 1. Principes Fondamentaux de mkosi

`mkosi` (*Make Operating System Image*) est l'outil officiel du projet **systemd** conçu pour générer des images de systèmes d'exploitation entières (disques GPT, conteneurs, images UKI) de manière déclarative et reproductible.

Contrairement aux outils de conteneurisation traditionnels (Docker) ou aux constructeurs de machines virtuelles impératifs (Packer) :
- **Déclaratif :** L'intégralité du système est décrite dans des fichiers INI (`mkosi.conf`, `mkosi.conf.d/` et `mkosi.profiles/`).
- **Standard DPS (*Discoverable Partitions Specification*) :** Les disques générés s'appuient sur les types de partitionnement GPT standardisés par systemd (`root-x86-64`, `usr-x86-64`, `esp`, `home`, `srv`), permettant un montage sans `/etc/fstab` statique.
- **Construction hors-ligne (*Offline Build*) :** Les systèmes de fichiers et les tables de partition sont créés directement sur l'image disque à froid via `systemd-repart` (`RepartOffline=yes`), sans nécessiter de droits root sur la machine cible en production.
- **Scellement cryptographique :** Intégration native des *Unified Kernel Images* (UKI) combinant noyau, initramfs, ligne de commande et signature UEFI Secure Boot.

---

## 2. Sous le Capot : Les 4 Étapes d'un Build sans Image de Base

Dans le monde de la construction d'OS purs avec `mkosi`, **l'image de base n'existe pas**. Le système est littéralement assemblé de zéro, paquet par paquet, sans télécharger de fichier `.iso` ou `.tar.gz` pré-fait.

### 🧱 Étape 1 : Le "Bootstrap" (L'origine de la distribution)
1. **Résolution des dépendances :** `mkosi` lit la configuration (`Distribution=` et `Packages=`) et interroge les dépôts officiels de la distribution (APT pour Debian/Ubuntu, DNF pour Fedora/CentOS, Pacman pour Arch).
2. **Téléchargement :** Il télécharge les paquets de base essentiels (`libc`, `bash`, `coreutils`, `apt`) ainsi que les paquets additionnels demandés sous forme d'archives binaires brutes (`.deb` ou `.rpm`).
3. **Extraction brute :** Les paquets sont décompressés dans un répertoire temporaire sur l'hôte (le `rootfs`). À ce stade, il s'agit d'une arborescence de fichiers inertes sans scripts de post-installation exécutés.

### 🛡️ Étape 2 : L'Exécution Isolée (La Sandbox systemd-nspawn)
Les paquets disposent de scripts de pré/post-installation (`.preinst`, `.postinst`) pour configurer les utilisateurs, les répertoires, les certificats et les modules. Pour éviter toute altération du système hôte :
1. **Chroot sécurisé :** `mkosi` lance `systemd-nspawn` pour isoler le `rootfs`.
2. **Systèmes de fichiers virtuels :** Des systèmes `/dev`, `/proc` et `/sys` éphémères sont montés à l'intérieur du conteneur de build.
3. **Configuration interne :** Le gestionnaire de paquets (`apt-get`) s'exécute à l'intérieur de cet environnement clos pour finaliser l'installation.

### 💿 Étape 3 : Création de l'Artefact Disque (Loop Device & systemd-repart)
1. **Fichier creux (*Sparse File*) :** Création du fichier disque cible aux dimensions requises.
2. **Périphérique Loop :** L'image disque est attachée à un périphérique virtuel (ex: `/dev/loop0`).
3. **Partitionnement GPT :** `systemd-repart` lit les définitions de `mkosi.repart/` (ou les configurations par défaut) et grave la table de partitions GPT (ESP, root, var, log, tmp, home).
4. **Formatage et Copie :** Les partitions sont formatées (`vfat`, `ext4`, `btrfs`), et l'arborescence du `rootfs` y est transférée bloc par bloc.

### 🚀 Étape 4 : Amorçage et Bootloader (systemd-boot & UKI)
1. **Bootloader :** `bootctl` installe `systemd-boot` dans la partition EFI (ESP).
2. **Noyau & Initramfs :** Le noyau Linux (`vmlinuz`) et l'initramfs généré (`initrd`) sont copiés dans l'ESP, ou combinés avec la ligne de commande du noyau en une **Unified Kernel Image** (`.efi`) signée.
3. **Démontage :** Les périphériques loops sont détachés et l'image `.raw` finale est scellée et prête à être démarrée.

---

## 3. Arborescences Spécifiques et Chronologie de Build

`mkosi` propose des dossiers natifs spécifiques pour injecter des fichiers et des scripts à des étapes précises du cycle de vie du build :

```
mkosi/
├── mkosi.sandbox/     # Fichiers injectés UNIQUEMENT dans l'environnement de build (éphémère)
├── mkosi.skeleton/    # Fichiers injectés dans le rootfs AVANT l'exécution du gestionnaire de paquets
├── mkosi.extra/       # Fichiers injectés dans le rootfs APRÈS l'exécution du gestionnaire de paquets
├── mkosi.repart/      # Déclarations systemd-repart pour le découpage des partitions du disque
├── mkosi.conf.d/      # Fragments de configuration INI fusionnés par ordre alphabétique
├── mkosi.profiles/    # Variantes de build sélectionnables via --profile
├── mkosi.postinst     # Script bash exécuté DANS l'image chrootée après l'installation des paquets
└── mkosi.finalize     # Script bash exécuté SUR L'HÔTE une fois l'image .raw finalisée
```

### 📊 Tableau de Synthèse Complet

| Répertoire / Script | Moment d'Exécution | Cible / Portée | Persistance | Priorité sur APT | Cas d'Usage Typiques |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **`mkosi.sandbox/`** | **Pendant** le run APT | Environnement isolé de build hôte | ❌ Éphémère (détruit après le build) | N/A | Dépôts tiers (Mozilla, Docker), clés GPG de build, certificats proxy d'entreprise. |
| **`mkosi.skeleton/`** | **Avant** le run APT | Image finale (`rootfs`) | ✅ Permanente | Faible (peut être écrasé par APT) | Clés GPG pour les futures mises à jour en production, configuration réseau minimale initiale. |
| **`mkosi.extra/`** | **Après** le run APT | Image finale (`rootfs`) | ✅ Permanente | **Forte** (écrase les fichiers posés par APT) | Surcharges de sécurité (`/etc/sysctl.d`, `/etc/pam.d`, `/etc/sudoers.d`, `/etc/audit`). |
| **`mkosi.postinst`** (ou `.postinst.chroot`) | Après la copie de `mkosi.extra/` | Dans le chroot (`systemd-nspawn`) | ✅ Permanente | N/A | `systemctl enable`, verrouillage de comptes, calcul de hashes, `aideinit`. |
| **`mkosi.finalize`** | Après fermeture et détachement du disque `.raw` | Sur la machine hôte | ❌ Exécuté hors de l'image | N/A | Génération des empreintes SHA256, conversion QCOW2, signature d'artefacts, export cloud. |

---

## 4. Options Clés de Configuration de mkosi

### Performance et Caches (`[Build]`)
* **`CacheDirectory=mkosi.cache` :** Stocke les métadonnées de distribution téléchargées (ex: listes de paquets APT).
* **`PackageCacheDirectory=mkosi.pkgcache` :** Cache local des paquets téléchargés (`.deb`). Évite de retélécharger les paquets entre deux builds identiques.
* **`Incremental=yes` :** Réutilise l'image chroot générée lors de l'étape précédente pour n'appliquer que les modifications incrémentales.
* **`SaveHistory=yes` :** Conserve l'historique et les journaux des opérations du gestionnaire de paquets à des fins d'audit et de débogage.

### Nettoyage et Optimisation (`[Content]`)
* **`CleanPackageMetadata=yes` :** Supprime les listes d'index (`/var/lib/apt/lists/*`) pour minimiser la taille de l'image finale.
* **`RemovePackages=systemd-repart` :** Désinstalle `systemd-repart` de l'image finale après l'étape de partitionnement initial à froid.
* **`WithDocs=no` / `WithTests=no` :** Exclut les paquets de documentation et les tests pour alléger le système.

---

## 5. Comptes Utilisateurs et Accès par Variante

Selon le profil d'usage et le niveau de durcissement sélectionné lors du build, les identifiants et mécanismes d'accès configurés par défaut sont les suivants :

| Variante / Profil | Utilisateur | Mot de passe par défaut | Droits / Groupes | Particularités de sécurité |
| :--- | :--- | :--- | :--- | :--- |
| **Serveur Standard** (`workload`) | `root` | `test` | Super-utilisateur | Accès direct console uniquement |
| **Desktop GNOME** (`gnome`) | `ubuntu` | `ubuntu` | `sudo`, `adm` | Autologin GDM3 configuré pour tests rapides |
| **ANSSI Intermédiaire** (`anssi-intermediaire`) | `localadm` | `AnssiIntermediaire2026!` | `sudo` | Root verrouillé, PAM `yescrypt`, sysctl durci, auditd actif |
| **ANSSI Renforcé** (`anssi-renforce`) | `localadm` | `AnssiIntermediaire2026!` | `sudogrp` | Binaire `sudo` restreint au groupe `sudogrp`, modules noyau bloqués (`modules_disabled=1`), umask `0077` |

> [!WARNING]
> Ces mots de passe sont configurés pour les environnements de **développement et de test**. En production, la clé SSH ou l'enrôlement TPM doivent remplacer tout mot de passe en clair.

---

## 6. Anatomie des Artefacts de Sortie (`mkosi.output/`)

Après l'exécution d'un build, plusieurs artefacts complémentaires sont générés dans le dossier de sortie :

```plaintext
mkosi/mkosi.output/
├── Ubuntu-anssi-r_1.0.0_x86-64.raw      # Image disque complète GPT multi-partitions
├── Ubuntu-anssi-r_1.0.0_x86-64.vmlinuz  # Binaire du noyau extrait
├── Ubuntu-anssi-r_1.0.0_x86-64.initrd   # Image initramfs extraite
└── Ubuntu-anssi-r_1.0.0_x86-64.efi      # Unified Kernel Image (UKI signée Secure Boot)
```

La séparation de ces composants (`SplitArtifacts=uki,kernel,initrd`) permet de :
1. **Démarrer en mode direct noyau** via QEMU (`-kernel` + `-initrd`).
2. **Démarrer en mode UEFI natif** directement sur le fichier disque `.raw` ou via l'entrée UKI `.efi`.
3. **Inspecter à froid** les partitions via `systemd-dissect`.

---

## 7. Démarrage et Émulation sous QEMU

### Méthode 1 : Lancement Automatique avec mkosi
La méthode recommandée est d'utiliser la cible intégrée dans le Makefile ou directement mkosi :
```bash
make run-workload-r
# ou
mkosi -C mkosi --profile workload,anssi-intermediaire,anssi-renforce qemu
```

### Méthode 2 : Ligne de Commande Manuelle QEMU Avancée
Pour reproduire ou déboguer finement l'émulation avec accélération KVM et périphériques virtio :
```bash
qemu-system-x86_64 \
    -cpu host \
    -m 8G \
    -smp 2 \
    -enable-kvm \
    -drive file=mkosi/mkosi.output/Ubuntu-workload-anssi-r_1.0.0_x86-64.raw,format=raw,if=virtio \
    -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
    -vga virtio \
    -serial mon:stdio
```

*Arguments clés :*
- `-enable-kvm` / `-cpu host` : Accélération matérielle indispensable pour de bonnes performances.
- `if=virtio` / `virtio-net-pci` : Pilotes paravirtualisés ultra-performants.
- `-serial mon:stdio` : Redirige la console série directement sur votre terminal.

---

## 8. Ressources et Documentation de Référence

- **Site officiel de mkosi :** [https://mkosi.systemd.io/](https://mkosi.systemd.io/)
- **Dépôt GitHub de mkosi :** [https://github.com/systemd/mkosi](https://github.com/systemd/mkosi)
- **Manuel officiel (man page) :** [mkosi(1) reference](https://github.com/systemd/mkosi/blob/main/mkosi/resources/man/mkosi.1.md)
- **Article fondateur de Lennart Poettering :** [mkosi — A Tool for Generating OS Images](https://0pointer.net/blog/mkosi-a-tool-for-generating-os-images.html)
- **Projet de référence (ParticleOS) :** [https://github.com/systemd/particleos](https://github.com/systemd/particleos)

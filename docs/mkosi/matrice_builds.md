# Matrice des Cibles de Build et Guide des Profils Cumulatifs

Ce document détaille la matrice de génération des images système de l'OS Factory, le fonctionnement du mécanisme cumulatif de **mkosi** et les méthodes de vérification permettant de valider l'application stricte des durcissements de sécurité.

---

## 1. Matrice des Cibles de Build

Le système repose sur deux axes orthogonaux combinables à la demande :
1. **L'Usage Cible :**
   - `workload` : Image serveur / VM minimale, headless (sans interface graphique), optimisée pour les conteneurs et les microservices.
   - `gnome` : Poste de travail SRE / ingénierie, avec environnement de bureau GNOME, serveur graphique Wayland/X11 et navigateur sécurisé.
2. **Le Niveau de Durcissement ANSSI BP-028 v2.0 (Cumulatif) :**
   - **Base** : Socle Ubuntu 26.04 standard minimal.
   - **Intermédiaire (`anssi-intermediaire`)** : Partitionnement GPT strict (`systemd-repart`), hachage de mot de passe PAM `yescrypt`, journalisation `auditd`, durcissement sysctl réseau et système de fichiers, restrictions `sudo`.
   - **Renforcé (`anssi-renforce`)** : Verrouillage à chaud du chargement des modules noyau (`kernel.modules_disabled = 1`), interdiction des coredumps (`DumpCore=no`), isolation IOMMU matérielle (`iommu=force`).
   - **Élevé (`anssi-eleve`)** : Unified Kernel Images (UKI) scellées intégrant noyau + initramfs + ligne de commande, signature cryptographique UEFI Secure Boot, et `lockdown=confidentiality`.

### Tableau Matriciel

| Profils d'Usage | Niveau ANSSI | Profils `--profile` | Cible Makefile (`make`) | Artefact de sortie (`mkosi.output/`) | Cas d'usage type |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Workload** (Serveur) | Standard | `workload` | `build-workload-std` | `Ubuntu-workload_1.0.0_x86-64.raw` | VM de test / dev rapide |
| **Workload** (Serveur) | Intermédiaire | `workload,anssi-intermediaire` | `build-workload-i` | `Ubuntu-workload-anssi-i_1.0.0_x86-64.raw` | Nœud Kubernetes / VM calcul prod |
| **Workload** (Serveur) | Renforcé | `workload,anssi-intermediaire,anssi-renforce` | `build-workload-r` | `Ubuntu-workload-anssi-r_1.0.0_x86-64.raw` | Serveur sensible / DMZ |
| **Workload** (Serveur) | Élevé | `workload,anssi-intermediaire,anssi-renforce,anssi-eleve` | `build-workload-e` | `Ubuntu-workload-anssi-e_1.0.0_x86-64.raw` | Bastion / Infrastructure critique |
| **GNOME** (Poste) | Standard | `gnome` | `build-gnome-std` | `Ubuntu-gnome_1.0.0_x86-64.raw` | Poste bureautique standard |
| **GNOME** (Poste) | Intermédiaire | `gnome,anssi-intermediaire` | `build-gnome-i` | `Ubuntu-gnome-anssi-i_1.0.0_x86-64.raw` | Poste dev / SRE standard |
| **GNOME** (Poste) | Renforcé | `gnome,anssi-intermediaire,anssi-renforce` | `build-gnome-r` | `Ubuntu-gnome-anssi-r_1.0.0_x86-64.raw` | Poste d'administration sécurisé |
| **GNOME** (Poste) | Élevé | `gnome,anssi-intermediaire,anssi-renforce,anssi-eleve` | `build-gnome-e` | `Ubuntu-gnome-anssi-e_1.0.0_x86-64.raw` | Poste PAO / Accès sensibles |


---

## 2. Fonctionnement du Mécanisme Cumulatif de mkosi

Dans `mkosi`, lorsqu'une liste ordonnée de profils est transmise via `--profile P1,P2,P3`, ils sont évalués de **gauche à droite** par dessus le socle `mkosi.conf` :

```mermaid
flowchart LR
    Base["mkosi.conf"] --> P1["workload"]
    P1 --> P2["anssi-intermediaire"]
    P2 --> P3["anssi-renforce"]
    P3 --> P4["anssi-eleve"]
    P4 --> Output["Image Finale (.raw / UKI)"]
```

### Règles de fusion par section

- **Paquets (`Packages=`) :** Union cumulative. Tous les paquets déclarés dans la base et dans chaque profil actif sont installés.
- **Arborescences additionnelles (`mkosi.extra/`) :** Les répertoires sont empilés. Si deux profils modifient le même fichier, le dernier profil déclaré à droite est prioritaire.
- **Scripts de post-installation (`mkosi.postinst.chroot`) :** Ils sont exécutés successivement dans l'ordre de déclaration des profils au sein de l'environnement chrooté.
- **Ligne de commande noyau (`KernelCommandLine=`) :** Les paramètres sont concaténés dans l'ordre d'apparition pour former la ligne de commande bootloader/UKI.
- **Partitionnement (`mkosi.repart/`) :** Toutes les définitions de partitions `.conf` découvertes dans les profils actifs sont agrégées pour la génération de la table GPT.
- **Validation & Secure Boot (`[Validation]`) :** Les options de validation du profil le plus à droite écrasent les précédentes (ex: `SecureBoot=yes` dans `anssi-eleve`).

---

## 3. Guide de Vérification des Builds Cumulatifs

Pour s'assurer que chaque couche de sécurité et de configuration est bien prise en compte, 4 niveaux de vérification sont disponibles.

### Niveau 1 : Introspection statique avant build (`mkosi summary`)

La commande `mkosi summary` permet de valider instantanément la résolution de l'ensemble de la pile sans compiler l'image.

```bash
# Vérifier la chaîne complète
nix shell nixpkgs#mkosi --command mkosi -C mkosi \
  --profile workload,anssi-intermediaire,anssi-renforce,anssi-eleve summary
```

**Points de contrôle dans la sortie :**
1. **`Extra Trees:`** Doit lister les dossiers `mkosi.extra` de tous les profils spécifiés :
   ```plaintext
   Extra Trees: .../mkosi.profiles/workload/mkosi.extra
                .../mkosi.profiles/anssi-intermediaire/mkosi.extra
                .../mkosi.profiles/anssi-renforce/mkosi.extra
   ```
2. **`Postinstall Scripts:`** Doit afficher la séquence d'exécution des scripts chrootés :
   ```plaintext
   Postinstall Scripts: .../anssi-intermediaire/mkosi.postinst.chroot
                        .../anssi-renforce/mkosi.postinst.chroot
   ```
3. **`Kernel Command Line:`** Doit contenir l'agrégation de tous les drapeaux de sécurité :
   ```plaintext
   l1tf=full,force page_poison=on pti=on slab_nomerge=yes slub_debug=FZP
   spec_store_bypass_disable=seccomp spectre_v2=on mds=full,nosmt mce=0
   page_alloc.shuffle=1 rng_core.default_quality=500 kernel.dmesg_restrict=1
   kernel.kptr_restrict=2 iommu=force lockdown=confidentiality init_on_alloc=1
   init_on_free=1
   ```
4. **`VALIDATION:`** Doit confirmer le scellement Secure Boot et UKI :
   ```plaintext
   Unified Kernel Images: signed
   UEFI SecureBoot: yes
   SecureBoot Signing Key: resources/keys/db.key
   SecureBoot Certificate: resources/keys/db.pem
   ```

---

### Niveau 2 : Vérification du partitionnement GPT (`systemd-repart`)

Lorsque le profil `anssi-intermediaire` est actif, le disque doit comporter les partitions strictes dédiées conformes à l'ANSSI R28.

Une fois l'image construite :
```bash
# Inspecter la table des partitions de l'image générée
systemd-dissect --partitions mkosi/mkosi.output/Ubuntu-anssi-r_1.0.0_x86-64.raw
# ou via fdisk :
fdisk -l mkosi/mkosi.output/Ubuntu-anssi-r_1.0.0_x86-64.raw
```

**Attendu :** Présence des partitions distinctes étiquetées :
- `esp` (`/efi` ou `/boot/efi`)
- `boot` (XBOOTLDR)
- `root-x86-64` (`/`)
- `usr-x86-64` (`/usr`)
- `var` (`/var`)
- `var-log` (`/var/log`)
- `var-tmp` (`/var/tmp`)
- `home` (`/home`)
- `srv` (`/srv`)
- `opt` (`/opt`)

---

### Niveau 3 : Inspection de l'arborescence injectée (`systemd-dissect`)

Pour valider que les fichiers de durcissement sont correctement intégrés dans le système de fichiers cible :

```bash
# Monter temporairement l'image pour audit interactif
systemd-dissect --mount mkosi/mkosi.output/Ubuntu-anssi-r_1.0.0_x86-64.raw /mnt/image

# 1. Vérifier les sysctls durcis
cat /mnt/image/etc/sysctl.d/20-kernel-hardening.conf
cat /mnt/image/etc/sysctl.d/70-modules-hardening.conf

# 2. Vérifier la configuration PAM yescrypt
cat /mnt/image/etc/pam.d/common-password | grep yescrypt

# 3. Vérifier les règles d'audit
cat /mnt/image/etc/audit/rules.d/audit.rules

# 4. Vérifier les règles sudo durcies
cat /mnt/image/etc/sudoers.d/anssi-hardened

# Démonter
umount /mnt/image
```

---

### Niveau 4 : Test d'amorçage dynamique en machine virtuelle (`mkosi qemu`)

Le test ultime consiste à booter l'image sous QEMU et vérifier l'état du noyau au démarrage :

```bash
# Lancer l'image avec son profil sous QEMU
nix shell nixpkgs#mkosi --command mkosi -C mkosi \
  --profile workload,anssi-intermediaire,anssi-renforce qemu
```

**Contrôles une fois dans le système :**
```bash
# 1. Vérifier la ligne de commande active du noyau
cat /proc/cmdline

# 2. Vérifier l'état d'AppArmor
aa-status

# 3. Vérifier le verrouillage des modules (Renforcé)
cat /proc/sys/kernel/modules_disabled
# Doit retourner 1

# 4. Vérifier le statut Secure Boot (Élevé)
bootctl status
```

# Guide de Fonctionnement de mkosi

Ce document regroupe les concepts essentiels, les mécanismes internes de **mkosi** et les détails opérationnels issus des expérimentations (comptes utilisateurs, artefacts, options de performance et options QEMU).

---

## 1. Principes Fondamentaux de mkosi

`mkosi` (*Make Operating System Image*) est l'outil officiel du projet **systemd** conçu pour générer des images de systèmes d'exploitation entières (disques GPT, conteneurs, images UKI) de manière déclarative et reproductible.

Contrairement aux outils de conteneurisation traditionnels (Docker) ou aux constructeurs de machines virtuelles impératifs (Packer) :
- **Déclaratif :** L'intégralité du système est décrite dans des fichiers INI (`mkosi.conf` et `mkosi.conf.d/`).
- **Standard DPS (*Discoverable Partitions Specification*) :** Les disques générés s'appuient sur les types de partitionnement GPT standardisés par systemd (`root-x86-64`, `usr-x86-64`, `esp`, `home`, `srv`), permettant un montage sans `/etc/fstab` statique.
- **Construction hors-ligne (*Offline Build*) :** Les systèmes de fichiers et les tables de partition sont créés directement sur l'image disque à froid via `systemd-repart` (`RepartOffline=yes`), sans nécessiter de droits root sur la machine cible en production.
- **Scellement cryptographique :** Intégration native des *Unified Kernel Images* (UKI) combinant noyau, initramfs, ligne de commande et signature UEFI Secure Boot.

---

## 2. Options Clés de Configuration de mkosi

### Performance et Caches (`[Build]`)
* **`CacheDirectory=mkosi.cache` :** Répertoire stockant les métadonnées de distribution téléchargées (ex: listes de paquets APT).
* **`PackageCacheDirectory=mkosi.pkgcache` :** Cache local des paquets téléchargés (`.deb`). Évite de retélécharger les paquets entre deux builds identiques.
* **`Incremental=yes` :** Réutilise l'image chroot générée lors de l'étape précédente pour n'appliquer que les modifications incrémentales. Particulièrement efficace lors des phases itératives de développement.
* **`SaveHistory=yes` :** Conserve l'historique et les journaux des opérations du gestionnaire de paquets à des fins d'audit et de débogage.

### Nettoyage et Optimisation (`[Content]`)
* **`CleanPackageMetadata=yes` :** Supprime les caches locaux et listes d'index (`/var/lib/apt/lists/*`) une fois l'installation terminée afin de minimiser la taille de l'image finale.
* **`RemovePackages=systemd-repart` :** Permet de désinstaller `systemd-repart` de l'image finale après l'étape de partitionnement initial à froid, évitant toute reconfiguration inattendue au boot.
* **`WithDocs=no` / `WithTests=no` :** Exclut les paquets de documentation et les tests pour alléger le système.

### Arborescences Spécifiques (`mkosi.extra/`, `mkosi.sandbox/`, `mkosi.skeleton/`)
* **`mkosi.sandbox/` :** Répertoire de configuration injecté dans l'environnement de construction (la *sandbox*) **avant** l'exécution des outils et du gestionnaire de paquets (ex: configuration de dépôts APT tiers dans `/etc/apt/sources.list.d/`, trousseaux de clés GPG `/etc/apt/keyrings/`, préférences APT). Ces fichiers sont indispensables pour le build mais **ne polluent pas l'image finale**.
* **`mkosi.extra/` :** Fichiers injectés dans l'image finale **après** l'installation des paquets du système d'exploitation (pour surcharger des configurations système telles que PAM, sysctl, auditd, etc.).
* **`mkosi.skeleton/` :** Fichiers injectés dans l'image **avant** le déploiement des paquets de base.


---

## 3. Comptes Utilisateurs et Accès par Variante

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

## 4. Anatomie des Artefacts de Sortie (`mkosi.output/`)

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

## 5. Démarrage et Émulation sous QEMU

### Méthode 1 : Lancement Automatique avec mkosi
La méthode recommandée est d'utiliser la cible intégrée dans le Makefile ou directement mkosi :
```bash
make run-workload-r
# ou
nix shell nixpkgs#mkosi --command mkosi -C mkosi --profile workload,anssi-intermediaire,anssi-renforce qemu
```

### Méthode 2 : Ligne de Commande Manuelle QEMU Avancée
Pour reproduire ou déboguer finement l'émulation avec accélération KVM et périphériques virtio :
```bash
qemu-system-x86_64 \
    -cpu host \
    -m 8G \
    -smp 2 \
    -enable-kvm \
    -drive file=mkosi/mkosi.output/Ubuntu-anssi-r_1.0.0_x86-64.raw,format=raw,if=virtio \
    -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
    -vga virtio \
    -serial mon:stdio
```

*Arguments clés :*
- `-enable-kvm` / `-cpu host` : Accélération matérielle indispensable pour de bonnes performances.
- `if=virtio` / `virtio-net-pci` : Pilotes paravirtualisés ultra-performants.
- `-serial mon:stdio` : Redirige la console série directement sur votre terminal (utile pour inspecter les logs de boot de systemd).

---

## 6. Ressources et Documentation de Référence

- **Site officiel de mkosi :** [https://mkosi.systemd.io/](https://mkosi.systemd.io/)
- **Dépôt GitHub de mkosi :** [https://github.com/systemd/mkosi](https://github.com/systemd/mkosi)
- **Manuel officiel (man page) :** [mkosi(1) reference](https://github.com/systemd/mkosi/blob/main/mkosi/resources/man/mkosi.1.md)
- **Article fondateur de Lennart Poettering :** [mkosi — A Tool for Generating OS Images](https://0pointer.net/blog/mkosi-a-tool-for-generating-os-images.html)
- **Projet de référence (ParticleOS) :** [https://github.com/systemd/particleos](https://github.com/systemd/particleos)

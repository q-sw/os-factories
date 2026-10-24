# Spécifications de l'OS Factory (Ubuntu / Debian)

Ce document définit les spécifications d'architecture, de build et de sécurité pour le projet **OS Factory**. Il décrit comment générer des images système immuables, reproductibles et sécurisées pour des environnements de serveurs (**Workload**) et des postes d'administration (**SRE-Workstation**), en s'appuyant sur **mkosi**, **systemd** et les recommandations de durcissement de l'**ANSSI (BP-028 v2.0)**.

---

## 1. Objectifs et Principes Directeurs

L'OS Factory a pour but de fournir une usine logicielle capable de produire des images système durcies basées sur **Ubuntu** et **Debian**.

Trois piliers guident sa conception :
1. **Reproductibilité :** Un même code de configuration et des sources identiques doivent produire des images bit-à-bit identiques. L'environnement de build est standardisé et reproductible via une image de conteneur OCI dédiée.
2. **Immuabilité :** Les images générées utilisent un système de fichiers racine en lecture seule (`read-only rootfs`). Les configurations dynamiques post-boot sont proscrites au profit d'une configuration figée au build.
3. **Sécurité par Défaut (*Secure by Design*) :** Intégration modulaire et progressive des règles de durcissement de l'ANSSI, du Secure Boot et de la séparation des privilèges, adaptée à l'usage (Serveur vs Poste SRE).

---

## 2. Structure et Modularité du Projet

Pour concilier deux distributions (Ubuntu, Debian), quatre niveaux de durcissement cumulatifs et deux variantes d'usage (Workload, SRE-Workstation), l'OS Factory utilise la modularité native de **mkosi** via ses répertoires de configuration et le mécanisme de profils.

### 2.1 Structure du Répertoire
```text
os-factories/
├── .woodpecker.yml            # Pipeline CI/CD Woodpecker
├── bootstrap.sh               # Script d'amorçage pour le dev local (Docker/Apt)
├── docs/                      # Documentation et spécifications
│   ├── compliance_matrix.md   # Matrice de conformité ANSSI unique (mkosi + nixos)
│   └── spec.md
├── resources/                 # Clés de signature, certificats (Secure Boot)
└── mkosi.images/              # Définitions des images cibles
    └── base/                  # Image de base partagée
        ├── mkosi.conf         # Configuration commune de base
        ├── mkosi.conf.d/      # Configurations modulaires par niveau de durcissement
        │   ├── 10-minimal.conf
        │   ├── 20-intermediate.conf
        │   ├── 30-reinforced.conf
        │   └── 40-high.conf
        ├── mkosi.profiles/    # Profils de variantes d'usage
        │   ├── workload.conf
        │   └── sre-workstation.conf
        ├── mkosi.extra/       # Fichiers injectés dans l'image (/etc/sysctl.d, limits.d, etc.)
        ├── mkosi.build        # Script d'amorçage
        └── mkosi.postinst     # Script de post-installation et de durcissement
```

### 2.2 Choix de la Distribution
La sélection de l'OS cible se fait via l'argument de ligne de commande `mkosi --distribution` ou via des configurations spécifiques.
- **Ubuntu :** Cible principale pour les serveurs et les postes SRE.
- **Debian :** Cible pour les charges applicatives ultra-minimales.

---

## 3. Environnement de Build et CI/CD

### 3.1 Reproductibilité du Build (Conteneur OCI)
Afin de garantir que le build se déroule de manière identique en local et sur la CI/CD Woodpecker, le processus est exécuté au sein d'une image de conteneur de build pré-packagée contenant :
- `systemd` (pour `systemd-nspawn`, `systemd-repart`)
- `mkosi` (version figée)
- Les outils de signature et de cryptographie (`openssl`, `cryptsetup`, `sbsigntool`)

Le script `bootstrap.sh` simplifie le lancement en local :
```bash
#!/usr/bin/env bash
# bootstrap.sh
set -euo pipefail

IMAGE_BUILDER="custom-registry.internal/os-factory-builder:v1.0"

# Lance mkosi au travers du conteneur de build pour préserver l'hôte
docker run --rm --privileged \
  -v "$(pwd):/workspace" \
  -w /workspace \
  "$IMAGE_BUILDER" \
  mkosi "$@"
```

### 3.2 Pipeline Woodpecker CI
Le pipeline Woodpecker valide automatiquement chaque build d'image.
```yaml
# .woodpecker.yml
pipeline:
  build_workload:
    image: custom-registry.internal/os-factory-builder:v1.0
    privileged: true
    commands:
      - mkosi -C mkosi.images/base/ --profile workload build
  
  audit_workload:
    image: custom-registry.internal/os-factory-builder:v1.0
    commands:
      # Exécution de l'audit de conformité OpenSCAP sur l'image générée
      - oscap-chroot mkosi.output/image.raw xccdf eval --profile xccdf_org.ssi.gouv.fr_profile_anssi_bp028_minimal /usr/share/xml/scap/ssg/content/ssg-ubuntu2204-ds.xml
```

---

## 4. Variantes d'Usage

### 4.1 Variante Serveur / VM (Workload)
- **Objectif :** Faire tourner des services métier (containers, démons).
- **Caractéristiques :**
  - Pas d'interface graphique (CLI uniquement).
  - Minimalisme de paquets absolu.
  - Configuration réseau statique ou DHCP simplifiée via `systemd-networkd`.
  - Pas de chiffrement LUKS activé par défaut (pour permettre le redémarrage automatique à distance sans saisie de passphrase).

### 4.2 Variante Poste de travail SRE (SRE-Workstation)
- **Objectif :** Outil de travail quotidien des administrateurs et SRE.
- **Caractéristiques :**
  - Interface graphique minimale (ex: i3/sway ou GNOME minimal).
  - Outillage SRE pré-installé (`kubectl`, `gcloud`, `terraform`, `vault`, `docker`).
  - Configuration réseau dynamique (`systemd-resolved`, support VPN et Wi-Fi).
  - **Chiffrement de disque LUKS obligatoire (R28) :** La partition `/home` et/ou la racine sont chiffrées à l'aide de LUKS, avec un déverrouillage automatique lié au TPM 2.0 de la machine hôte si disponible.

---

## 5. Niveaux de Durcissement Cumulatifs (ANSSI BP-028)

L'OS Factory applique les exigences de sécurité de manière cumulative.

```mermaid
graph TD
    M[Niveau Minimal] --> I[Niveau Intermédiaire]
    I --> R[Niveau Renforcé]
    R --> E[Niveau Élevé]
```

### 5.1 Niveau Minimal (M)
*Applicable à toutes les images (Workload & SRE).*
- **Minimisation (R58, R62) :** Suppression de tous les paquets réseau/outils non strictement nécessaires au boot.
- **Comptes (R30, R34) :** Compte `root` verrouillé, shells de connexion désactivés pour les comptes système (`/sbin/nologin`).
- **Fichiers (R53, R54, R56) :** S'assurer de l'absence de fichiers orphelins, validation du *sticky bit* sur les dossiers temporaires.

### 5.2 Niveau Intermédiaire (I)
*Profil standard de production.*
- **Montages (R28) :** Séparation des partitions `/var`, `/var/log`, `/tmp` et `/home` avec les options `nosuid`, `nodev`, `noexec`. Option `hidepid=2` sur `/proc`.
- **Paramètres Noyau & Réseau (R9, R12, R13, R14) :**
  Injection d'une configuration sysctl durcie (`/etc/sysctl.d/99-anssi-hardening.conf`) :
  - Désactivation complète d'IPv6 si inutilisé (`net.ipv6.conf.all.disable_ipv6 = 1`).
  - Blocage des attaques réseaux (SYN Cookies, désactivation des redirections ICMP, vérification anti-spoofing `rp_filter`).
  - Randomisation de l'espace d'adressage (ASLR).
- **Configuration Sudo (R39, R44) :** Utilisation obligatoire de `sudoedit` à la place d'éditeurs en mode root. Paramétrage des directives `noexec,requiretty,use_pty` par défaut.

### 5.3 Niveau Renforcé (R)
*Profil pour environnements exposés.*
- **LSM (R37, R45, R46) :** Profils AppArmor (sous Ubuntu) ou SELinux (sous Debian) configurés et activés en mode strict (`enforce`).
- **Noyau (R10) :** Désactivation du chargement dynamique des modules noyau à chaud (`kernel.modules_disabled = 1`) une fois le boot terminé.
- **UMASK (R36) :** UMASK global des utilisateurs à `0077` et des services systemd à `0027`.

### 5.4 Niveau Élevé (E)
*Profil pour systèmes ultra-critiques.*
- **Signature & Clés (R4, R6) :** Remplacement des clés UEFI par défaut par les clés privées de l'organisation. Build obligatoire sous format **Unified Kernel Image (UKI)** signé pour interdire toute falsification de la ligne de commande ou de l'initramfs au boot.
- **Noyau Durci (R15 à R23) :** Recompilation du noyau Linux avec les options de sécurité statiques recommandées par l'ANSSI. La conformité de la configuration de compilation est auditée via `kconfig-hardened-check`.

---

## 6. Audit et Validation en CI/CD

Chaque commit déclenche :
1. Le build de l'image via le conteneur OCI.
2. Une analyse de vulnérabilité statique de l'image (scan des paquets).
3. Un audit de conformité de configuration via **OpenSCAP** en chrootant l'image brute générée.
4. Si un noyau customisé est compilé pour le niveau Élevé, validation des options via `kconfig-hardened-check`.

Toute violation d'une règle définie comme bloquante par la politique de sécurité de l'organisation entraîne l'échec immédiat du pipeline Woodpecker et empêche la publication de l'image sur les registres internes.

---

> [!NOTE]
> *La matrice exhaustive des 80 recommandations ANSSI et de leur implémentation technique est consultable dans [compliance_matrix.md](file:///home/qsw/dev/os-factories/docs/compliance_matrix.md).*

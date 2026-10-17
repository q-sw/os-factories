# Plan d'implémentation : OS Factory (ANSSI-BP-028 v2.0)

Ce plan décrit les étapes nécessaires pour implémenter l'OS Factory modulaire de génération d'images système durcies (Debian/Ubuntu) pour les variantes **Workload** (serveur) et **SRE-Workstation** (poste de travail), sans dépendance Nix.

---

## 📅 Synthèse des étapes d'implémentation

```mermaid
gantt
    title Plan d'implémentation - OS Factory
    dateFormat  YYYY-MM-DD
    section Phase 1
    Structure et config de base          :active, 2026-06-15, 2d
    section Phase 2
    Profils de durcissement (Minimal/Inter) : 2d
    Profils renforcés & élevés (MAC, UKI)   : 2d
    section Phase 3
    Profils de variantes (Workload/SRE)  : 2d
    section Phase 4
    Pipeline CI/CD & Audits (OpenSCAP)   : 2d
```

---

## 🛠️ Phase 1 : Initialisation de la structure et configuration de base
*Objectif : Mettre en place le squelette du projet et les outils de build locaux.*

1. **Création de l'arborescence des dossiers :**
   - `mkosi.images/base/mkosi.conf.d/`
   - `mkosi.images/base/mkosi.profiles/`
   - `mkosi.images/base/mkosi.extra/etc/`
   - `resources/keys/`
2. **Création du script d'amorçage `bootstrap.sh` :**
   - Script Bash exécutant `mkosi` via l'image de conteneur de build Docker.
3. **Fichier `mkosi.images/base/mkosi.conf` :**
   - Configuration de base commune (distribution par défaut, locales, timezone, etc.).

---

## 🔒 Phase 2 : Configuration modulaire du durcissement (ANSSI BP-028 v2.0)
*Objectif : Implémenter les règles de sécurité ANSSI de manière cumulative sous forme de drop-ins mkosi.*

1. **Niveau 1 : 🟢 Minimal (`mkosi.conf.d/10-minimal.conf`) :**
   - Désactivation des paquets inutiles (`Minimize=yes`).
   - Verrouillage du compte `root`.
   - Script de post-installation (`mkosi.postinst`) pour désactiver les shells de connexion des comptes système.
2. **Niveau 2 : 🟡 Intermédiaire (`mkosi.conf.d/20-intermediate.conf`) :**
   - Partitionnement via `systemd-repart` et configuration de montage (`nosuid`, `nodev`, `noexec`).
   - Configuration globale de `sysctl` (`etc/sysctl.d/99-anssi-hardening.conf`) : protection réseau IPv4/IPv6, protection mémoire.
   - Durcissement de la configuration `sudo` (`sudoedit` par défaut, `noexec`).
3. **Niveau 3 : 🟠 Renforcé (`mkosi.conf.d/30-reinforced.conf`) :**
   - Configuration d'AppArmor (Ubuntu) et SELinux (Debian) en mode `enforce`.
   - Désactivation définitive des modules noyau à chaud (`kernel.modules_disabled = 1`).
   - UMASK global renforcé à `0077` (utilisateurs) et `0027` (services systemd).
4. **Niveau 4 : 🔴 Élevé (`mkosi.conf.d/40-high.conf`) :**
   - Signature des UKIs (Unified Kernel Image) à l'aide de clés de test/production internes.
   - Validation de la configuration du noyau compilé via `kconfig-hardened-check`.

---

## 🖥️ Phase 3 : Implémentation des Profils de variantes
*Objectif : Spécifier les configurations propres à chaque type d'environnement.*

1. **Variante Serveur/VM (`mkosi.profiles/workload.conf`) :**
   - Installation minimale (uniquement `systemd` et le runtime cible).
   - Configuration réseau statique / DHCP de base via `systemd-networkd`.
   - Pas de chiffrement LUKS sur les disques.
2. **Variante Poste de travail SRE (`mkosi.profiles/sre-workstation.conf`) :**
   - Ajout des outils système d'administration (`kubectl`, `terraform`, `docker`, `vault`).
   - Chiffrement LUKS des partitions de données et intégration de la liaison de clé via le TPM 2.0.
   - Interface graphique légère optionnelle (i3/sway).

---

## 🧪 Phase 4 : CI/CD, Audits et Tests de conformité
*Objectif : Automatiser le test, le scan de vulnérabilités et l'évaluation OpenSCAP.*

1. **Pipeline de build (.woodpecker.yml) :**
   - Automatisation du build à chaque commit sur la branche principale.
2. **Intégration d'OpenSCAP :**
   - Écriture d'un script d'audit post-build évaluant le niveau de conformité par rapport au profil ANSSI minimal/intermédiaire.
3. **Tests de boot automatisés :**
   - Lancement de tests automatiques sous QEMU en utilisant la cible `make run-workload-ubuntu` pour valider l'intégrité du démarrage (pas de Kernel Panic, démarrage des services critiques).

---

## 📈 Phase 5 : Recette et documentation
- Écriture d'un rapport de conformité généré automatiquement.
- Déploiement des premières VMs workloads de test en production.

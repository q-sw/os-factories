# Documentation NixOS — OS Factory

Bienvenue dans la documentation de la fabrique de systèmes d'exploitation basée sur **NixOS**.

Ce sous-système fournit une chaîne déclarative, reproductible et hautement sécurisée (conforme aux recommandations **ANSSI BP-028**) pour la génération :
1. **D'un système d'exploitation hôte durci (Bare-Metal)** : servant d'hyperviseur minimaliste, chiffré de bout en bout avec LUKS2 et partitionné via Disko.
2. **De MicroVMs éphémères et spécialisées** : exécutées via `microvm.nix` / Cloud-Hypervisor / QEMU, avec racine volatile en RAM (`tmpfs`), persistance explicite (`/persistent`) et isolation réseau étanche (WireGuard dédié par VM).
3. **D'environnements développeur SRE modulaires** : configurés de manière unifiée avec Home Manager.

---

## 🧭 Plan de la Documentation

La documentation NixOS est organisée en 5 guides spécialisés :

| Guide | Description | Cible |
| :--- | :--- | :--- |
| 🏗️ [**Architecture & Isolation**](file:///home/qsw/dev/os-factories/docs/nixos/architecture.md) | Document d'Architecture Technique (DAT) : topologie réseau (`br0`), partage VirtIO-FS/9p, chiffrement Disko, modèle d'isolation MicroVM. | Architectes & Administrateurs |
| 💿 [**Installation Physique (Bare-Metal)**](file:///home/qsw/dev/os-factories/docs/nixos/installation_physique.md) | Déploiement hors-ligne via clé USB ISO autonome, formatage automatique Disko, installation hermétique et renouvellement des clés LUKS. | Déploiement & Support |
| ⚡ [**Guide des MicroVMs**](file:///home/qsw/dev/os-factories/docs/nixos/guide_microvms.md) | Définition déclarative de nouveaux profils VM, cycle de vie (systemd / CLI `vm-run`), partage d'espace de travail `/workspace` et VPN WireGuard dédié. | Développeurs & SRE |
| 🧪 [**Émulation QEMU & Validation**](file:///home/qsw/dev/os-factories/docs/nixos/emulation_qemu.md) | Guide d'exécution et de validation rapide en local : test d'ISO, VM de test, inspection de disques `dissect` et évaluation syntaxique instantanée. | Tous contributeurs |
| 🧩 [**Répertoire des Modules**](file:///home/qsw/dev/os-factories/docs/nixos/modules.md) | Référence exhaustive de l'ensemble des modules système (`system/common-*`) et utilisateur Home Manager (`home/tools/`, `home/desktop/`). | Référence technique |

---

## 🚀 Commandes Essentielles (Makefile)

Toutes les opérations d'évaluation, de génération et d'exécution locale sont pilotables via le `Makefile` à la racine :

```bash
# 1. Entrer dans le devShell NixOS isolé (rapide, sans les dépendances mkosi)
nix develop .#nixos
# ou via make :
make dev-nixos

# 2. Vérification syntaxique et évaluation de toutes les cibles NixOS (Fast Check)
make eval-nixos-all

# 3. Construction de l'image ISO d'installation autonome
make build-nixos-iso

# 4. Exécution locale d'une station de travail complète dans QEMU
make run-nixos-vm

# 5. Inspection du système de fichiers généré (sysext / disko)
make dissect-nixos-workstation
```

---

## 🛡️ Conformité et Sécurité

Toutes les configurations et modules NixOS sont alignés sur la [**Matrice de Conformité ANSSI BP-028**](file:///home/qsw/dev/os-factories/docs/compliance_matrix.md) du projet :
- Chiffrement LVM-sur-LUKS2 avec chiffrement total du swap.
- Noyau Linux durci avec Lockdown (`integrity`), ASLR complet, randomisation de pile kernel et mitigations CPU spéculatives.
- Filtrage réseau strict (pas de ports entrants ouverts sur l'hôte, pont interne `br0` restreint).
- Authentification par clé matérielle (YubiKey / Smartcard PKCS#11) et désactivation du mot de passe root.
- Gestion des secrets via `sops-nix` adossée aux clés ED25519 de la machine.

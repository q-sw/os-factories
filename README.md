# OS FACTORIES

> Ce projet regroupe mes recherches, travaux sur la construction OS hardene, immuable.
> Ces recherches sont conduites a experimenter different ouitls (mkosi, nix, packer).

Le projet implémente une **architecture à double moteur** :
1. **Moteur `mkosi`** : Production d'images disques GPT immuables pour **Ubuntu 24.04** et **Debian 12** (profils Serveur *Workload* et Poste graphique *GNOME*).
2. **Moteur `nixos`** : Postes de travail SRE physiques déclaratifs (LVM sur LUKS2 chiffré via Disko, racine éphémère en RAM avec Impermanence) et MicroVMs isolées légères pour le développement multi-environnements.

---

## 🚀 Prise en main et Environnements de Travail (devShells)

Le projet s'appuie sur **Nix Flakes** pour fournir des environnements de développement isolés et reproductibles.

### Choix de l'environnement de développement

Pour éviter de charger l'intégralité des outils lourds lors d'un travail ciblé, trois profils modulaires sont disponibles :

```bash
# 1. Travailler sur NixOS (Ultra-rapide : linters, nixfmt, nix-tree, nom, cryptsetup)
nix develop .#nixos
# ou
make dev-nixos

# 2. Travailler sur les images mkosi Debian/Ubuntu (mkosi, openscap, QEMU, OVMF UEFI)
nix develop .#mkosi
# ou
make dev-mkosi

# 3. Environnement complet (fusionne l'ensemble des outils)
nix develop
```

### Intégration automatique avec `direnv`

Ajoutez simplement le profil de votre choix dans `.envrc` :

```bash
echo "use flake .#nixos" > .envrc && direnv allow   # Profil léger NixOS
# ou
echo "use flake" > .envrc && direnv allow           # Profil complet
```

---

## ⚡ Commandes Principales (`make`)

Le [`Makefile`](file:///home/qsw/dev/os-factories/Makefile) central orchestre l'ensemble des cibles modulaires définies sous [`mk/`](file:///home/qsw/dev/os-factories/mk) :

```bash
# Afficher l'aide interactive détaillée de toutes les cibles
make help

# --- Moteur mkosi (Ubuntu & Debian) ---
make build-ubuntu-workload-i       # Construit le serveur Ubuntu durci (Intermédiaire)
make build-debian-workload-r       # Construit le serveur Debian durci (Renforcé)
make run-ubuntu-workload-i         # Démarre l'image Ubuntu sous QEMU KVM
make audit-debian-workload-r       # Exécute l'audit OpenSCAP (ANSSI BP-028)
make convert-qcow2 TARGET=Ubuntu-workload-anssi-i  # Convertit RAW en QCOW2

# --- Moteur NixOS ---
make eval-nixos-all                # Valide syntaxiquement toutes les configurations et devShells
make build-nixos-workstation       # Compile le système complet de la Workstation SRE
make build-nixos-microvm           # Compile la MicroVM de développement isolée
make build-nixos-iso               # Génère l'ISO d'installation autonome hors-ligne
make run-nixos-vm                  # Démarre la Workstation sous QEMU avec disque LUKS virtuel
```

---

## 📚 Documentation

L'ensemble de la documentation technique est centralisé sous [`docs/`](file:///home/qsw/dev/os-factories/docs) :

* **Conformité & Sécurité Transverse :**
  * [Matrice de Conformité ANSSI BP-028 & Sécurité Multi-Environnements](file:///home/qsw/dev/os-factories/docs/compliance_matrix.md)
* **Architecture & Principes d'Ingénierie :**
  * [Stratégie Unifiée de Mise à Jour (systemd-sysupdate)](file:///home/qsw/dev/os-factories/docs/architecture/strategie_mises_a_jour.md)
  * [Guide Pratique d'Architecture](file:///home/qsw/dev/os-factories/docs/architecture/guide.md)
  * [Le Zen de Nix](file:///home/qsw/dev/os-factories/docs/architecture/zen.md)
* **Moteur NixOS :**
  * [Vue d'ensemble & Index NixOS](file:///home/qsw/dev/os-factories/docs/nixos/README.md)
  * [Architecture & Modèle d'Isolation](file:///home/qsw/dev/os-factories/docs/nixos/architecture.md)
  * [Guide d'Installation Physique Bare-Metal](file:///home/qsw/dev/os-factories/docs/nixos/installation_physique.md)
  * [Guide d'Exploitation des MicroVMs](file:///home/qsw/dev/os-factories/docs/nixos/guide_microvms.md)
  * [Validation & Émulation Locale QEMU](file:///home/qsw/dev/os-factories/docs/nixos/emulation_qemu.md)
  * [Répertoire des Modules NixOS & Home Manager](file:///home/qsw/dev/os-factories/docs/nixos/modules.md)
* **Moteur mkosi (Ubuntu / Debian) :**
  * [Guide de fonctionnement de mkosi](file:///home/qsw/dev/os-factories/docs/mkosi/fonctionnement_mkosi.md)
  * [Matrice des builds et profils cumulatifs](file:///home/qsw/dev/os-factories/docs/mkosi/matrice_builds.md)
  * [Spécifications techniques mkosi](file:///home/qsw/dev/os-factories/docs/mkosi/spec.md)
  * [Plan d'implémentation](file:///home/qsw/dev/os-factories/docs/mkosi/plan_implementation.md)
  * [Rapport de recette et conformité](file:///home/qsw/dev/os-factories/docs/mkosi/recette_conformite.md)
  * [Guide officiel ANSSI BP-028 v2.0 (PDF)](file:///home/qsw/dev/os-factories/docs/mkosi/ref/fr_np_linux_configuration-v2.0.pdf)

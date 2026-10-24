# Guide d'Émulation et de Validation sous QEMU

Ce guide explique comment tester, inspecter et valider la **Workstation SRE NixOS** localement sur votre poste de développement via **QEMU et KVM**, sans disposer de machine physique dédiée.

---

## 🎯 1. Principes de l'Émulation Workstation

La Workstation SRE NixOS utilise un schéma de partitionnement complexe géré par **Disko** (table GPT, partition EFI, conteneur chiffré LUKS2 et volumes LVM multiples).

Pour permettre aux développeurs et à la CI de tester l'intégralité du système sans altérer les disques de l'hôte, le Flake fournit le paquet [`run-workstation-vm`](file:///home/qsw/dev/os-factories/nixos/pkgs/run-workstation-vm) :
* Il génère une image de disque virtuel brute (`workstation-sre.raw`).
* Il applique le partitionnement et le formatage Disko directement sur l'image disque.
* Il démarre une machine virtuelle QEMU complète avec accélération KVM, interface graphique GTK, 4 vCPUs et 4 Go de mémoire RAM.

---

## 🚀 2. Démarrer la Workstation sous QEMU

Pour compiler et démarrer instantanément la Workstation émulée :

```bash
make run-nixos-vm
```
*(ou directement via Nix Flakes : `nix run .#workstation-vm`)*

### Que se passe-t-il au démarrage ?

1. **Création du disque** : Une image disque locale `workstation-sre.raw` est initialisée si elle n'existe pas déjà.
2. **Boot UEFI & Déverrouillage LUKS** :
   * L'initramfs s'exécute sous QEMU et invite à saisir la clé de déchiffrement du disque virtuel.
   * Entrez le mot de passe initial de développement : **`sre`**.
3. **Session Graphique GNOME** :
   * L'environnement de bureau GNOME démarre dans la fenêtre QEMU.
   * Connectez-vous sous la session utilisateur `sre` avec le mot de passe initial : **`sre`**.

---

## 🔍 3. Inspecter les Partitions avec `systemd-dissect`

Une fois l'image de test `workstation-sre.raw` générée par `make run-nixos-vm`, vous pouvez inspecter son partitionnement sans avoir besoin de la monter manuellement :

```bash
make dissect-nixos-workstation
```

Cette commande exécute `systemd-dissect --partitions ./workstation-sre.raw` et affiche la structure des volumes reconnus par systemd :
* Partition EFI ESP (`/boot`)
* Conteneur LUKS chiffré
* Volumes logiques LVM (`root`, `home`, `tmp`, `var`, `var_log`, `var_log_audit`)

---

## ⚡ 4. Évaluation Rapide sans Compilation (`Fast Check`)

Avant de lancer une émulation complète, vous pouvez vérifier en quelques secondes qu'aucune erreur de syntaxe ou d'option n'est présente :

```bash
# Évaluer toutes les configurations et devShells
make eval-nixos-all

# Ou évaluer une configuration spécifique :
make eval-nixos-workstation   # Poste physique
make eval-nixos-microvm       # MicroVM template-dev
make eval-nixos-iso           # Image ISO
make eval-devshells           # Environnements de dev
```

---

## 🛠️ 5. Environnement Développeur Dédié (`dev-nixos`)

Pour travailler de façon interactive avec les outils de développement NixOS sans la lenteur de la suite mkosi :

```bash
make dev-nixos
# ou
nix develop .#nixos
```

Ce shell met à votre disposition :
* `nixfmt` : Formateur de code Nix standard.
* `statix check` : Linter d'anti-patterns et de sécurité pour expressions Nix.
* `nom` (*Nix Output Monitor*) : Visualisation graphique des arbres de dépendances en cours de compilation.
* `nvd diff` : Analyse comparative entre deux générations de système.
* `cryptsetup` : Outils de manipulation de conteneurs LUKS.

# Guide d'Installation sur Poste Physique (Offline ISO)

Ce guide décrit pas à pas la procédure de déploiement de la **Workstation SRE NixOS** sur une machine physique.

L'installation est conçue pour être **100 % autonome et hors-ligne** : l'image ISO générée intègre l'ensemble de la closure des paquets de la machine cible (`system.extraDependencies`), garantissant un déploiement déterministe même en environnement déconnecté d'Internet.

---

## 🛠️ Étape 1 : Génération et Gravure du Média d'Installation

La compilation de l'image ISO s'effectue depuis votre machine de développement ou via la CI :

1. **Compiler l'ISO d'installation autonome** :
   ```bash
   make build-nixos-iso
   ```
   *Cette commande compile une image ISO minimaliste avec compression Zstd embarquant le code source de l'OS Factory et l'intégralité du cache des paquets (`/nix/store`) requis pour la configuration de la Workstation SRE.*

2. **Repérer l'ISO générée** :
   Le binaire ISO produit se trouve dans le lien `result/` :
   ```bash
   ls -lah result/iso/*.iso
   ```

3. **Flasher l'ISO sur une clé USB** :
   * **Sous Linux** : Identifiez le périphérique de votre clé via `lsblk` (ex: `/dev/sdX`), puis flashez l'image :
     ```bash
     sudo dd if=result/iso/nixos-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
     ```
   * **Sous macOS / Windows** : Utiliser un outil d'écriture directe (ex: balenaEtcher, Rufus en mode DD, ou Ventoy).

---

## 💾 Étape 2 : Démarrage sur la Clé USB

1. Insérez la clé USB dans le PC cible et démarrez la machine.
2. Accédez au menu de démarrage de la carte mère (F12, F11 ou Suppr selon le constructeur) et sélectionnez le démarrage en mode **UEFI**.
3. L'ISO charge l'environnement d'installation minimal et ouvre automatiquement une session sous le compte `root`.
4. *Remarque de sécurité* : **Aucune connexion réseau (Ethernet ou Wi-Fi) n'est requise**. L'installation se déroule exclusivement à partir des paquets locaux pré-packagés dans l'image.

---

## 📐 Étape 3 : Partitionnement et Chiffrement Automatique via Disko

Le partitionnement respecte l'architecture ANSSI BP-028 (LVM sur conteneur LUKS2 chiffré) et s'exécute automatiquement via **Disko** :

1. **Identifier le disque cible** :
   ```bash
   lsblk
   ```
   *(Repérez le disque physique sur lequel installer le système, par exemple `/dev/sda` ou `/dev/nvme0n1`).*

2. **Ajuster le périphérique cible (si différent de `/dev/sda`)** :
   Si le disque cible n'est pas `/dev/sda`, clonez ou copiez le dossier de configuration et modifiez `nixos/deployments/workstation/laptop/configuration.nix` :
   ```bash
   # Modifier le device cible (ex: /dev/nvme0n1)
   platform.system.disko.device = "/dev/nvme0n1";
   ```

3. **Lancer le partitionnement automatique avec Disko** :
   ```bash
   disko --mode disko --flake .#workstation
   ```
   *Disko crée la table GPT, alloue la partition ESP `/boot`, chiffre le reste du disque avec LUKS2 et la clé temporaire d'installation (`sre`), configure les volumes logiques LVM (`root`, `home`, `tmp`, `var`, `var/log`, `var/log/audit`) et monte le tout sous `/mnt`.*

---

## ⚙️ Étape 4 : Déploiement du Système d'Exploitation

1. **Générer la configuration matérielle spécifique de l'hôte** :
   ```bash
   nixos-generate-config --no-filesystems --root /mnt
   ```
   Cette commande écrit les modules du noyau et les contrôleurs matériels détectés dans `/mnt/etc/nixos/hardware-configuration.nix`.
   Intégrez ce fichier dans votre configuration sous `nixos/deployments/workstation/laptop/hardware.nix`.

2. **Exécuter l'installation hors-ligne** :
   ```bash
   nixos-install --flake .#workstation --no-substitute
   ```
   *L'argument `--no-substitute` force Nix à utiliser exclusivement les dépendances pré-chargées dans l'ISO et interdit toute tentative de téléchargement distant.*

3. **Redémarrer la machine** :
   ```bash
   reboot
   ```
   *Retirez la clé USB lorsque l'écran s'éteint.*

---

## 🚀 Étape 5 : Premier Démarrage et Personnalisation

1. **Déverrouiller le disque au boot (LUKS)** :
   Au démarrage, l'initramfs vous invite à saisir la passphrase de déchiffrement. Entrez la clé temporaire initiale :
   ```text
   sre
   ```

2. **Connexion graphique (GDM)** :
   Sélectionnez l'utilisateur **SRE Engineer** (`sre`) et connectez-vous avec le mot de passe initial :
   ```text
   sre
   ```

3. **Changement obligatoire du mot de passe utilisateur** :
   Le mot de passe initial ayant été marqué comme expiré dès le premier démarrage, GNOME/GDM vous oblige immédiatement à définir votre mot de passe utilisateur définitif.

4. **Personnaliser la clé de chiffrement LUKS définitive** :
   Ouvrez un terminal et lancez l'assistant dédié :
   ```bash
   sudo sre-personalize-luks
   ```
   *L'outil interactif vous demandera la clé temporaire actuelle (`sre`), puis votre nouvelle passphrase définitive et complexe. Il finalisera l'initialisation du poste et supprimera le tag d'avertissement de premier boot.*

Votre poste de travail physique SRE est à présent pleinement opérationnel, durci et chiffré !

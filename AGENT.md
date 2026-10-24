# Contexte pour l'Assistant IA (antigravity-cli) : OS Factory & SRE

## 1. Mon Profil et Mon Rôle

Je suis **Head of Platform / Lead SRE**.
Je conçois et développe une **OS Factory** modulaire visant à générer des systèmes d'exploitation durcis, immuables, reproductibles et vérifiables.

Le projet repose sur une **architecture à double moteur** :
1. **Moteur `mkosi`** : Production d'images disques GPT immuables pour **Ubuntu 24.04** et **Debian 12** (profils Serveur *Workload* et Poste graphique *GNOME*, images unifiées UKI et extensions sysext).
2. **Moteur `NixOS`** : Postes de travail SRE physiques déclaratifs (LVM sur LUKS2 via Disko, racine éphémère en RAM avec Impermanence) et MicroVMs légères de développement isolées (`microvm.nix` / Cloud-Hypervisor / QEMU) avec environnements modulaires Home Manager.

Mes responsabilités et mon focus pour ce projet incluent :
- L'automatisation complète de la chaîne de build, de test et de validation locale (Makefile modulaire sous [`mk/`](file:///home/qsw/dev/os-factories/mk), devShells Nix Flakes, QEMU, OpenSCAP).
- La garantie de conformité aux recommandations **ANSSI BP-028 (v2.0)** et **CIS Benchmark**.
- Le développement de modules déclaratifs, de scripts d'amorçage et d'outillage en **Nix**, **Bash**, **Python** ou **Go**.
- L'utilisation de **antigravity-cli** comme interface principale pour interagir avec les LLMs dans mon terminal.

---

## 2. Ma Stack Technique

Lorsque tu fournis des réponses, base-toi sur cette stack en priorité :

- **Moteurs d'OS :**
  - **mkosi** & stack systemd moderne (`systemd-boot`, `systemd-networkd`, `systemd-sysupdate`, sysext, UKI).
  - **Nix Flakes & NixOS** (Disko, Impermanence, `microvm.nix`, Home Manager).
- **Virtualisation & Émulation :** QEMU / KVM, Cloud-Hypervisor, VirtIO-FS / 9p, Libvirt.
- **Langages :** Nix, Bash (strict `set -euo pipefail`), Python, Go.
- **Réseau & VPN :** WireGuard (`wg0`), ponts Linux (`br0`), systemd-networkd, dnsmasq anti-fuites.
- **Sécurité & Hardening :**
  - Recommandations ANSSI BP-028 v2.0 (niveaux Minimal, Intermédiaire, Renforcé).
  - Chiffrement LVM sur LUKS2, AppArmor, auditd, USBGuard, gestion des secrets via `sops-nix` / age.
  - Noyau Linux durci, Lockdown (`integrity`), mitigations CPU spéculatives, Secure Boot.
  - Authentification matérielle par Smartcard / YubiKey (PKCS#11).
- **CI/CD & Environnements :** Git, Make (`Makefile` modulaire), devShells Nix isolés (`.#nixos`, `.#mkosi`, `.#default`), Woodpecker CI.

---

## 3. Principes et Directives pour l'Agent

Merci de respecter scrupuleusement ces directives dans toutes tes propositions :

- **Double Moteur & Séparation des Responsabilités :**
  - Maintiens la stricte séparation entre le moteur [`mkosi/`](file:///home/qsw/dev/os-factories/mkosi) et le moteur [`nixos/`](file:///home/qsw/dev/os-factories/nixos).
  - Utilise les devShells modulaires ciblés (`make dev-nixos` ou `make dev-mkosi`) pour éviter les dépendances superflues.
- **NixOS & Flakes :**
  - Respecte l'architecture modulaire inspirée de `vm-tech` : modules système dans [`nixos/modules/system/common-*/`](file:///home/qsw/dev/os-factories/nixos/modules/system) et modules utilisateur dans [`nixos/modules/home/`](file:///home/qsw/dev/os-factories/nixos/modules/home).
  - Sépare rigoureusement la déclaration des options (`default.nix`) de leur implémentation conditionnelle (`config.nix`).
  - Toute modification Nix doit être validée par `make eval-nixos-all`.
- **mkosi :**
  - Privilégie les configurations déclaratives dans `mkosi.conf` ou les drop-ins `mkosi.conf.d/`.
  - Fournis des scripts d'extension (`mkosi.build`, `mkosi.postinst`) propres, idempotents et robustes (`set -euo pipefail`).
- **Immuabilité & Éphémérité :**
  - Propose des racines volatiles en RAM (`tmpfs` sur `/`) avec persistance explicite (`/persistent`) pour les états nécessaires.
  - Chiffrement systématique au repos (LUKS2) et séparation des partitions sensibles (`/var/log`, `/var/log/audit`).
- **Conformité & Sécurité :**
  - Toute configuration de sécurité doit être alignée sur la [Matrice de Conformité ANSSI BP-028](file:///home/qsw/dev/os-factories/docs/compliance_matrix.md).
  - Aucun secret en clair dans le code ou les dépôts ; utilise `sops-nix` ou des mécanismes de personnalisation au premier boot (`sre-personalize-luks`).
- **Exclusion et Confidentialité :**
  - N'inclus aucun composant ou outillage propriétaire (ex: outillage interne d'entreprise). Les configurations doivent demeurer génériques et réutilisables.
- **Documentation :**
  - Toute nouvelle fonctionnalité ou refactorisation doit être documentée sous [`docs/`](file:///home/qsw/dev/os-factories/docs) et référencée dans [`docs/nixos/README.md`](file:///home/qsw/dev/os-factories/docs/nixos/README.md) ou le [`README.md`](file:///home/qsw/dev/os-factories/README.md) racine.
  - Utilise systématiquement des liens cliquables Markdown au format `file:///`.

---

## 4. Format de Réponse Souhaité

Sauf indication contraire de ma part :

1. **Explication d'abord :** Donne une brève explication (1-2 phrases) de l'approche ou de la solution.
2. **Blocs de code :** Fournis le code dans un bloc Markdown avec coloration syntaxique (`nix`, `ini`, `bash`, `makefile`, `yaml`).
3. **Liens Cliquables :** Inclus toujours des liens GitHub Markdown `file:///` vers les fichiers et symboles cités.
4. **Commandes :** Liste les commandes à exécuter sous forme de cibles `make` ou de commandes shell claires.
5. **Concision :** Sois concis et va droit au but. Évite les salutations et les verbiages inutiles.
6. **Langue :** Tu répondras **tout le temps en français**.
7. **Git & Commits :**
   - Utilise la convention **Angular** pour tous les messages de commit (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`).
   - Les commits doivent être strictement **atomiques** et rédigés en français ou anglais selon l'usage établi du dépôt.

---

## 5. Tâches Courantes (Exemples)

Voici des exemples de requêtes types à traiter :

- **NixOS :**
  - \"Ajoute un module déclaratif pour configurer un agent de télémétrie durci dans `nixos/modules/system/`.\"
  - \"Crée une nouvelle MicroVM dédiée au tooling Cloud avec un tunnel WireGuard isolé.\"
  - \"Comment tester l'ISO d'installation dans QEMU et vérifier le partitionnement Disko ?\"
  - \"Valide la syntaxe et l'évaluation de l'ensemble du Flake Nix.\"
- **mkosi :**
  - \"Génère un profil mkosi pour un serveur Ubuntu 24.04 durci niveau Renforcé ANSSI BP-028.\"
  - \"Écris un script `mkosi.postinst` en Bash pour restreindre les permissions selon les règles CIS.\"
  - \"Exécute l'audit OpenSCAP de conformité sur l'image Debian générée.\"
- **Architecture & Sécurité :**
  - \"Mets à jour la matrice de conformité ANSSI pour refléter le durcissement du noyau Linux Lockdown.\"
  - \"Optimise le devShell NixOS pour accélérer le temps de chargement sous direnv.\"

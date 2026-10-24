# ==============================================================================
# OS Factory - Cibles de Build, Test & Émulation NixOS
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Évaluation Système (Vérification syntaxique et sémantique sans compilation)
# ------------------------------------------------------------------------------

.PHONY: eval-nixos-workstation
eval-nixos-workstation: ## Évalue la configuration NixOS Workstation
	@echo "=> Évaluation de la configuration NixOS Workstation..."
	nix eval .#nixosConfigurations.workstation.config.system.build.toplevel.outPath

.PHONY: eval-nixos-microvm
eval-nixos-microvm: ## Évalue la configuration de la MicroVM template-dev
	@echo "=> Évaluation de la configuration MicroVM template-dev..."
	nix eval .#nixosConfigurations.template-dev.config.system.build.toplevel.outPath

.PHONY: eval-nixos-iso
eval-nixos-iso: ## Évalue la configuration de l'image ISO d'installation
	@echo "=> Évaluation de la configuration de l'ISO d'installation..."
	nix eval .#nixosConfigurations.installer.config.system.build.toplevel.outPath

.PHONY: eval-nixos-vm-package
eval-nixos-vm-package: ## Évalue le paquet du script de lancement de VM QEMU (workstation-vm)
	@echo "=> Évaluation du paquet workstation-vm..."
	nix eval .#packages.x86_64-linux.workstation-vm.outPath

.PHONY: eval-devshells
eval-devshells: ## Évalue les environnements de développement (nixos, mkosi, default)
	@echo "=> Évaluation des devShells..."
	nix eval .#devShells.x86_64-linux.nixos.drvPath
	nix eval .#devShells.x86_64-linux.mkosi.drvPath
	nix eval .#devShells.x86_64-linux.default.drvPath

.PHONY: eval-nixos-all
eval-nixos-all: eval-nixos-workstation eval-nixos-microvm eval-nixos-iso eval-nixos-vm-package eval-devshells ## Évalue toutes les configurations, paquets et devShells
	@echo "=> Toutes les configurations, paquets et devShells ont été évalués avec succès !"

# ------------------------------------------------------------------------------
# 2. Environnements de Développement Interactifs (devShells)
# ------------------------------------------------------------------------------

.PHONY: dev-nixos
dev-nixos: ## Ouvre le shell interactif léger dédié NixOS
	nix develop .#nixos

.PHONY: dev-mkosi
dev-mkosi: ## Ouvre le shell interactif dédié au build d'images mkosi (Debian/Ubuntu)
	nix develop .#mkosi

# ------------------------------------------------------------------------------
# 3. Compilation Système
# ------------------------------------------------------------------------------

.PHONY: build-nixos-workstation
build-nixos-workstation: ## Compile le système complet de la Workstation SRE
	@echo "=> Compilation du système NixOS Workstation..."
	nix build .#nixosConfigurations.workstation.config.system.build.toplevel

.PHONY: build-nixos-iso
build-nixos-iso: ## Génère l'image ISO d'installation autonome hors-ligne (Offline Installer)
	@echo "=> Génération de l'ISO d'installation NixOS..."
	nix build .#nixosConfigurations.installer.config.system.build.isoImage

.PHONY: build-nixos-microvm
build-nixos-microvm: ## Compile la MicroVM de développement isolée
	@echo "=> Compilation de la MicroVM template-dev..."
	nix build .#nixosConfigurations.template-dev.config.system.build.toplevel

# ------------------------------------------------------------------------------
# 4. Émulation et Test sous QEMU
# ------------------------------------------------------------------------------

.PHONY: run-nixos-vm
run-nixos-vm: ## Compile et démarre la Workstation SRE dans QEMU avec layout Disko chiffré
	@echo "=> Démarrage de la Workstation SRE sous QEMU..."
	nix run .#workstation-vm

.PHONY: dissect-nixos-workstation
dissect-nixos-workstation: ## Inspecte les partitions de l'image de travail Workstation QEMU
	@if [ -f "./workstation-sre.raw" ]; then \
		systemd-dissect --partitions ./workstation-sre.raw; \
	else \
		echo "Erreur : ./workstation-sre.raw introuvable. Lancez 'make run-nixos-vm' d'abord." >&2; \
	fi

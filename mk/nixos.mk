# ==============================================================================
# OS Factory - Cibles de Build, Test & Émulation NixOS
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Évaluation et Compilation Système
# ------------------------------------------------------------------------------

.PHONY: eval-nixos-workstation
eval-nixos-workstation: ## Évalue la configuration NixOS Workstation sans compiler les paquets
	@echo "=> Évaluation de la configuration NixOS Workstation..."
	nix eval .#nixosConfigurations.workstation.config.system.build.toplevel.outPath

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
# 2. Émulation et Test sous QEMU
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

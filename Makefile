# ==============================================================================
# Makefile de l'OS Factory (Ubuntu Hardened & Immuable)
# ==============================================================================
# Automatise la génération, la validation, le test sous QEMU et l'audit
# de conformité OpenSCAP via l'environnement reproductible Nix.
# ==============================================================================

.SHELLFLAGS = -ec
.DEFAULT_GOAL := help

# Détection de l'outillage : utilise les binaires du devShell ou invoque Nix shell
MKOSI ?= $(shell command -v mkosi 2>/dev/null || echo "nix shell nixpkgs#mkosi -c mkosi")
OPENSSL ?= $(shell command -v openssl 2>/dev/null || echo "nix shell nixpkgs#openssl -c openssl")

MKOSI_DIR := mkosi
OUTPUT_DIR := $(MKOSI_DIR)/mkosi.output
KEYS_DIR := resources/keys

IMAGE_VERSION ?= 1.0.0
ARCH ?= x86-64
PROFILES ?= workload,anssi-intermediaire

.PHONY: help
help: ## Affiche cette aide interactive
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z0-9_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ------------------------------------------------------------------------------
# 1. Gestion des Clés et Sécurité
# ------------------------------------------------------------------------------

.PHONY: generate-keys
generate-keys: ## Génère les clés de signature UEFI Secure Boot de test
	@echo "Génération des clés Secure Boot de développement dans $(KEYS_DIR)/..."
	@mkdir -p $(KEYS_DIR) $(MKOSI_DIR)/$(KEYS_DIR)
	@if [ ! -f $(KEYS_DIR)/db.key ]; then \
		$(OPENSSL) req -new -x509 -newkey rsa:2048 \
			-subj "/CN=OS Factory Test Key/" \
			-keyout $(KEYS_DIR)/db.key \
			-out $(KEYS_DIR)/db.pem \
			-nodes -days 365; \
		cp $(KEYS_DIR)/db.* $(MKOSI_DIR)/$(KEYS_DIR)/; \
		echo "🟢 Clés Secure Boot créées avec succès."; \
	else \
		echo "ℹ️  Les clés Secure Boot existent déjà dans $(KEYS_DIR)/."; \
	fi

# ------------------------------------------------------------------------------
# 2. Builds Images Serveur (Workload - Headless)
# ------------------------------------------------------------------------------

.PHONY: build-workload-std
build-workload-std: ## Construit l'image Serveur standard (base sans durcissement)
	@echo "=> Build Workload Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload --output Ubuntu-workload_%v_%a build --force

.PHONY: build-workload-i
build-workload-i: ## Construit l'image Serveur au niveau ANSSI Intermédiaire
	@echo "=> Build Workload ANSSI Intermédiaire (Repart GPT, PAM yescrypt, auditd)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire --output Ubuntu-workload-anssi-i_%v_%a build --force

.PHONY: build-workload-r
build-workload-r: ## Construit l'image Serveur au niveau ANSSI Renforcé
	@echo "=> Build Workload ANSSI Renforcé (Modules noyau bloqués, DumpCore=no)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce --output Ubuntu-workload-anssi-r_%v_%a build --force

.PHONY: build-workload-e
build-workload-e: generate-keys ## Construit l'image Serveur au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Workload ANSSI Élevé (Unified Kernel Image signée Secure Boot)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce,anssi-eleve --output Ubuntu-workload-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 3. Builds Images Desktop (GNOME - Poste SRE)
# ------------------------------------------------------------------------------

.PHONY: build-gnome-std
build-gnome-std: ## Construit l'image Poste GNOME standard
	@echo "=> Build GNOME Desktop Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome --output Ubuntu-gnome_%v_%a build --force

.PHONY: build-gnome-i
build-gnome-i: ## Construit l'image Poste GNOME au niveau ANSSI Intermédiaire
	@echo "=> Build GNOME Desktop ANSSI Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire --output Ubuntu-gnome-anssi-i_%v_%a build --force

.PHONY: build-gnome-r
build-gnome-r: ## Construit l'image Poste GNOME au niveau ANSSI Renforcé
	@echo "=> Build GNOME Desktop ANSSI Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce --output Ubuntu-gnome-anssi-r_%v_%a build --force

.PHONY: build-gnome-e
build-gnome-e: generate-keys ## Construit l'image Poste GNOME au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build GNOME Desktop ANSSI Élevé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce,anssi-eleve --output Ubuntu-gnome-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 4. Introspection et Vérification
# ------------------------------------------------------------------------------

.PHONY: summary
summary: ## Affiche le résumé de la configuration mkosi résolue (ex: make summary PROFILES=workload,anssi-intermediaire)
	$(MKOSI) -C $(MKOSI_DIR) --profile $(PROFILES) summary

.PHONY: dissect-workload-i
dissect-workload-i: ## Inspecte les partitions de l'image Workload Intermédiaire
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-workload-r
dissect-workload-r: ## Inspecte les partitions de l'image Workload Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-gnome-r
dissect-gnome-r: ## Inspecte les partitions de l'image GNOME Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

# ------------------------------------------------------------------------------
# 5. Émulation Locale sous QEMU
# ------------------------------------------------------------------------------

.PHONY: run-workload-i
run-workload-i: ## Démarre l'image Serveur Intermédiaire sous QEMU
	@echo "=> Démarrage QEMU de l'image Workload Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire --output Ubuntu-workload-anssi-i_%v_%a qemu

.PHONY: run-workload-r
run-workload-r: ## Démarre l'image Serveur Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Workload Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce --output Ubuntu-workload-anssi-r_%v_%a qemu

.PHONY: run-gnome-r
run-gnome-r: ## Démarre l'image Poste GNOME Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image GNOME Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce --output Ubuntu-gnome-anssi-r_%v_%a qemu

# ------------------------------------------------------------------------------
# 6. Audits de Conformité OpenSCAP
# ------------------------------------------------------------------------------

.PHONY: audit-workload-i
audit-workload-i: ## Exécute l'audit OpenSCAP sur l'image Serveur Intermédiaire
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw ubuntu intermediary

.PHONY: audit-workload-r
audit-workload-r: ## Exécute l'audit OpenSCAP sur l'image Serveur Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw ubuntu reinforced

.PHONY: audit-gnome-r
audit-gnome-r: ## Exécute l'audit OpenSCAP sur l'image Poste GNOME Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw ubuntu reinforced


# ------------------------------------------------------------------------------
# 7. Conteneur OCI Builder Nix
# ------------------------------------------------------------------------------

.PHONY: nix-build-builder
nix-build-builder: ## Compile l'image conteneur de build avec Nix
	nix build .#mkosi-images

.PHONY: docker-load-builder
docker-load-builder: nix-build-builder ## Charge l'image conteneur compilée par Nix dans Docker local
	docker load < result

# ------------------------------------------------------------------------------
# 8. Nettoyage
# ------------------------------------------------------------------------------

.PHONY: clean
clean: ## Nettoie le cache mkosi et supprime les artefacts générés
	@echo "Nettoyage des artefacts et caches..."
	$(MKOSI) -C $(MKOSI_DIR) clean || true
	rm -rf $(OUTPUT_DIR)

# ==============================================================================
# Makefile de l'OS Factory (Ubuntu, Debian & NixOS Hardened)
# ==============================================================================
# Point d'entrée principal orchestrant la génération, la validation,
# l'émulation et l'audit de conformité OpenSCAP via Nix et mkosi.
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

# ------------------------------------------------------------------------------
# 1. Aide et Documentation Interactive
# ------------------------------------------------------------------------------

.PHONY: help
help: ## Affiche cette aide interactive
	@printf "\033[1;34m=== OS Factory - Commandes Globales ===\033[0m\n"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z0-9_-]+:.*?## / {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# ------------------------------------------------------------------------------
# 2. Gestion des Clés et Sécurité Globale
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
# 3. Introspection et Validation Générique
# ------------------------------------------------------------------------------

.PHONY: summary
summary: ## Affiche le résumé de la configuration mkosi résolue (ex: make summary PROFILES=workload,anssi-intermediaire)
	$(MKOSI) -C $(MKOSI_DIR) --profile $(PROFILES) summary

# ------------------------------------------------------------------------------
# 4. Conversion de Formats (QCOW2 / Cloud)
# ------------------------------------------------------------------------------

.PHONY: convert-qcow2
convert-qcow2: ## Convertit une image RAW en QCOW2 (usage: make convert-qcow2 TARGET=Ubuntu-workload-anssi-i)
	@TARGET_IMG="$(or $(TARGET),Ubuntu-workload-anssi-i)"; \
	SRC="$(OUTPUT_DIR)/$${TARGET_IMG}_$(IMAGE_VERSION)_$(ARCH).raw"; \
	DST="$(OUTPUT_DIR)/$${TARGET_IMG}_$(IMAGE_VERSION)_$(ARCH).qcow2"; \
	echo "=> Conversion de $$SRC vers $$DST..."; \
	qemu-img convert -f raw -O qcow2 "$$SRC" "$$DST"; \
	echo "🟢 Image QCOW2 générée avec succès : $$DST"

# ------------------------------------------------------------------------------
# 5. Conteneur OCI Builder Nix
# ------------------------------------------------------------------------------

.PHONY: nix-build-builder
nix-build-builder: ## Compile l'image conteneur de build avec Nix
	nix build .#mkosi-images

.PHONY: docker-load-builder
docker-load-builder: nix-build-builder ## Charge l'image conteneur compilée par Nix dans Docker local
	docker load < result

# ------------------------------------------------------------------------------
# 6. Nettoyage Global
# ------------------------------------------------------------------------------

.PHONY: clean
clean: ## Nettoie le cache mkosi et supprime les artefacts générés
	@echo "Nettoyage des artefacts et caches..."
	$(MKOSI) -C $(MKOSI_DIR) clean || true
	rm -rf $(OUTPUT_DIR)

# ------------------------------------------------------------------------------
# 7. Inclusion des Modules par Distribution & Moteur d'OS
# ------------------------------------------------------------------------------

include mk/ubuntu.mk
include mk/debian.mk
include mk/nixos.mk

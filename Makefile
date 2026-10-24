# ==============================================================================
# Makefile de l'OS Factory (Ubuntu & Debian Hardened & Immuable)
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
# 2. Builds Images Serveur Ubuntu (Workload - Headless)
# ------------------------------------------------------------------------------

.PHONY: build-workload-std
build-workload-std: ## Construit l'image Serveur Ubuntu standard (base sans durcissement)
	@echo "=> Build Ubuntu Workload Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload --output Ubuntu-workload_%v_%a build --force

.PHONY: build-workload-i
build-workload-i: ## Construit l'image Serveur Ubuntu au niveau ANSSI Intermédiaire
	@echo "=> Build Ubuntu Workload ANSSI Intermédiaire (Repart GPT, PAM yescrypt, auditd)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire --output Ubuntu-workload-anssi-i_%v_%a build --force

.PHONY: build-workload-r
build-workload-r: ## Construit l'image Serveur Ubuntu au niveau ANSSI Renforcé
	@echo "=> Build Ubuntu Workload ANSSI Renforcé (Modules noyau bloqués, DumpCore=no)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce --output Ubuntu-workload-anssi-r_%v_%a build --force

.PHONY: build-workload-e
build-workload-e: generate-keys ## Construit l'image Serveur Ubuntu au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Ubuntu Workload ANSSI Élevé (Unified Kernel Image signée Secure Boot)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce,anssi-eleve --output Ubuntu-workload-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 3. Builds Images Desktop Ubuntu (GNOME - Poste SRE)
# ------------------------------------------------------------------------------

.PHONY: build-gnome-std
build-gnome-std: ## Construit l'image Poste GNOME Ubuntu standard
	@echo "=> Build Ubuntu GNOME Desktop Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome --output Ubuntu-gnome_%v_%a build --force

.PHONY: build-gnome-i
build-gnome-i: ## Construit l'image Poste GNOME Ubuntu au niveau ANSSI Intermédiaire
	@echo "=> Build Ubuntu GNOME Desktop ANSSI Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire --output Ubuntu-gnome-anssi-i_%v_%a build --force

.PHONY: build-gnome-r
build-gnome-r: ## Construit l'image Poste GNOME Ubuntu au niveau ANSSI Renforcé
	@echo "=> Build Ubuntu GNOME Desktop ANSSI Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce --output Ubuntu-gnome-anssi-r_%v_%a build --force

.PHONY: build-gnome-e
build-gnome-e: generate-keys ## Construit l'image Poste GNOME Ubuntu au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Ubuntu GNOME Desktop ANSSI Élevé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce,anssi-eleve --output Ubuntu-gnome-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 4. Builds Images Serveur Debian 12 (Workload - Headless)
# ------------------------------------------------------------------------------

.PHONY: build-debian-workload-std
build-debian-workload-std: ## Construit l'image Serveur Debian 12 standard
	@echo "=> Build Debian Workload Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,workload --output Debian-workload_%v_%a build --force

.PHONY: build-debian-workload-i
build-debian-workload-i: ## Construit l'image Serveur Debian 12 au niveau ANSSI Intermédiaire
	@echo "=> Build Debian Workload ANSSI Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,workload,anssi-intermediaire --output Debian-workload-anssi-i_%v_%a build --force

.PHONY: build-debian-workload-r
build-debian-workload-r: ## Construit l'image Serveur Debian 12 au niveau ANSSI Renforcé
	@echo "=> Build Debian Workload ANSSI Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,workload,anssi-intermediaire,anssi-renforce --output Debian-workload-anssi-r_%v_%a build --force

.PHONY: build-debian-workload-e
build-debian-workload-e: generate-keys ## Construit l'image Serveur Debian 12 au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Debian Workload ANSSI Élevé (Unified Kernel Image signée Secure Boot)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,workload,anssi-intermediaire,anssi-renforce,anssi-eleve --output Debian-workload-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 5. Builds Images Desktop Debian 12 (GNOME - Poste SRE)
# ------------------------------------------------------------------------------

.PHONY: build-debian-gnome-std
build-debian-gnome-std: ## Construit l'image Poste GNOME Debian 12 standard
	@echo "=> Build Debian GNOME Desktop Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,gnome --output Debian-gnome_%v_%a build --force

.PHONY: build-debian-gnome-i
build-debian-gnome-i: ## Construit l'image Poste GNOME Debian 12 au niveau ANSSI Intermédiaire
	@echo "=> Build Debian GNOME Desktop ANSSI Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,gnome,anssi-intermediaire --output Debian-gnome-anssi-i_%v_%a build --force

.PHONY: build-debian-gnome-r
build-debian-gnome-r: ## Construit l'image Poste GNOME Debian 12 au niveau ANSSI Renforcé
	@echo "=> Build Debian GNOME Desktop ANSSI Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,gnome,anssi-intermediaire,anssi-renforce --output Debian-gnome-anssi-r_%v_%a build --force

.PHONY: build-debian-gnome-e
build-debian-gnome-e: generate-keys ## Construit l'image Poste GNOME Debian 12 au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Debian GNOME Desktop ANSSI Élevé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,gnome,anssi-intermediaire,anssi-renforce,anssi-eleve --output Debian-gnome-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 6. Introspection et Vérification
# ------------------------------------------------------------------------------

.PHONY: summary
summary: ## Affiche le résumé de la configuration mkosi résolue (ex: make summary PROFILES=workload,anssi-intermediaire)
	$(MKOSI) -C $(MKOSI_DIR) --profile $(PROFILES) summary

.PHONY: dissect-workload-i
dissect-workload-i: ## Inspecte les partitions de l'image Ubuntu Workload Intermédiaire
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-workload-r
dissect-workload-r: ## Inspecte les partitions de l'image Ubuntu Workload Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-gnome-r
dissect-gnome-r: ## Inspecte les partitions de l'image Ubuntu GNOME Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-debian-workload-i
dissect-debian-workload-i: ## Inspecte les partitions de l'image Debian Workload Intermédiaire
	systemd-dissect --partitions $(OUTPUT_DIR)/Debian-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-debian-gnome-r
dissect-debian-gnome-r: ## Inspecte les partitions de l'image Debian GNOME Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Debian-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

# ------------------------------------------------------------------------------
# 7. Émulation Locale sous QEMU
# ------------------------------------------------------------------------------

.PHONY: run-workload-i
run-workload-i: ## Démarre l'image Serveur Ubuntu Intermédiaire sous QEMU
	@echo "=> Démarrage QEMU de l'image Ubuntu Workload Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire --output Ubuntu-workload-anssi-i_%v_%a qemu

.PHONY: run-workload-r
run-workload-r: ## Démarre l'image Serveur Ubuntu Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Ubuntu Workload Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce --output Ubuntu-workload-anssi-r_%v_%a qemu

.PHONY: run-gnome-r
run-gnome-r: ## Démarre l'image Poste GNOME Ubuntu Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Ubuntu GNOME Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce --output Ubuntu-gnome-anssi-r_%v_%a qemu

.PHONY: run-debian-workload-i
run-debian-workload-i: ## Démarre l'image Serveur Debian Intermédiaire sous QEMU
	@echo "=> Démarrage QEMU de l'image Debian Workload Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,workload,anssi-intermediaire --output Debian-workload-anssi-i_%v_%a qemu

.PHONY: run-debian-workload-r
run-debian-workload-r: ## Démarre l'image Serveur Debian Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Debian Workload Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,workload,anssi-intermediaire,anssi-renforce --output Debian-workload-anssi-r_%v_%a qemu

.PHONY: run-debian-gnome-r
run-debian-gnome-r: ## Démarre l'image Poste GNOME Debian Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Debian GNOME Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile debian,gnome,anssi-intermediaire,anssi-renforce --output Debian-gnome-anssi-r_%v_%a qemu

# ------------------------------------------------------------------------------
# 8. Conversion de Formats (QCOW2 / Cloud)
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
# 9. Audits de Conformité OpenSCAP et Sécurité
# ------------------------------------------------------------------------------

.PHONY: audit-workload-i
audit-workload-i: ## Exécute l'audit OpenSCAP (CIS) sur l'image Serveur Ubuntu Intermédiaire
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw ubuntu intermediary

.PHONY: audit-workload-r
audit-workload-r: ## Exécute l'audit OpenSCAP (CIS) sur l'image Serveur Ubuntu Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw ubuntu reinforced

.PHONY: audit-gnome-r
audit-gnome-r: ## Exécute l'audit OpenSCAP (CIS) sur l'image Poste GNOME Ubuntu Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw ubuntu reinforced

.PHONY: audit-debian-workload-i
audit-debian-workload-i: ## Exécute l'audit OpenSCAP (ANSSI BP-028) sur l'image Serveur Debian Intermédiaire
	./scripts/audit.sh $(OUTPUT_DIR)/Debian-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw debian intermediary

.PHONY: audit-debian-workload-r
audit-debian-workload-r: ## Exécute l'audit OpenSCAP (ANSSI BP-028) sur l'image Serveur Debian Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Debian-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw debian reinforced

.PHONY: audit-debian-gnome-r
audit-debian-gnome-r: ## Exécute l'audit OpenSCAP (ANSSI BP-028) sur l'image Poste GNOME Debian Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Debian-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw debian reinforced

.PHONY: audit-lynis-workload-i
audit-lynis-workload-i: ## Exécute un audit de sécurité Lynis rapide sur l'image Serveur Ubuntu Intermédiaire via nspawn
	sudo systemd-nspawn -q -i $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw -- lynis audit system --quick

.PHONY: audit-lynis-debian-workload-i
audit-lynis-debian-workload-i: ## Exécute un audit de sécurité Lynis rapide sur l'image Serveur Debian Intermédiaire via nspawn
	sudo systemd-nspawn -q -i $(OUTPUT_DIR)/Debian-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw -- lynis audit system --quick

# ------------------------------------------------------------------------------
# 10. Conteneur OCI Builder Nix
# ------------------------------------------------------------------------------

.PHONY: nix-build-builder
nix-build-builder: ## Compile l'image conteneur de build avec Nix
	nix build .#mkosi-images

.PHONY: docker-load-builder
docker-load-builder: nix-build-builder ## Charge l'image conteneur compilée par Nix dans Docker local
	docker load < result

# ------------------------------------------------------------------------------
# 11. Nettoyage
# ------------------------------------------------------------------------------

.PHONY: clean
clean: ## Nettoie le cache mkosi et supprime les artefacts générés
	@echo "Nettoyage des artefacts et caches..."
	$(MKOSI) -C $(MKOSI_DIR) clean || true
	rm -rf $(OUTPUT_DIR)

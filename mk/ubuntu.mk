# ==============================================================================
# OS Factory - Cibles de Build, Test & Audit Ubuntu
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Builds Images Serveur Ubuntu (Workload - Headless)
# ------------------------------------------------------------------------------

.PHONY: build-workload-std build-ubuntu-workload-std
build-workload-std: build-ubuntu-workload-std
build-ubuntu-workload-std: ## Construit l'image Serveur Ubuntu standard (base sans durcissement)
	@echo "=> Build Ubuntu Workload Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload --output Ubuntu-workload_%v_%a build --force

.PHONY: build-workload-i build-ubuntu-workload-i
build-workload-i: build-ubuntu-workload-i
build-ubuntu-workload-i: ## Construit l'image Serveur Ubuntu au niveau ANSSI Intermédiaire
	@echo "=> Build Ubuntu Workload ANSSI Intermédiaire (Repart GPT, PAM yescrypt, auditd)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire --output Ubuntu-workload-anssi-i_%v_%a build --force

.PHONY: build-workload-r build-ubuntu-workload-r
build-workload-r: build-ubuntu-workload-r
build-ubuntu-workload-r: ## Construit l'image Serveur Ubuntu au niveau ANSSI Renforcé
	@echo "=> Build Ubuntu Workload ANSSI Renforcé (Modules noyau bloqués, DumpCore=no)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce --output Ubuntu-workload-anssi-r_%v_%a build --force

.PHONY: build-workload-e build-ubuntu-workload-e
build-workload-e: build-ubuntu-workload-e
build-ubuntu-workload-e: generate-keys ## Construit l'image Serveur Ubuntu au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Ubuntu Workload ANSSI Élevé (Unified Kernel Image signée Secure Boot)..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce,anssi-eleve --output Ubuntu-workload-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 2. Builds Images Desktop Ubuntu (GNOME - Poste SRE)
# ------------------------------------------------------------------------------

.PHONY: build-gnome-std build-ubuntu-gnome-std
build-gnome-std: build-ubuntu-gnome-std
build-ubuntu-gnome-std: ## Construit l'image Poste GNOME Ubuntu standard
	@echo "=> Build Ubuntu GNOME Desktop Standard..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome --output Ubuntu-gnome_%v_%a build --force

.PHONY: build-gnome-i build-ubuntu-gnome-i
build-gnome-i: build-ubuntu-gnome-i
build-ubuntu-gnome-i: ## Construit l'image Poste GNOME Ubuntu au niveau ANSSI Intermédiaire
	@echo "=> Build Ubuntu GNOME Desktop ANSSI Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire --output Ubuntu-gnome-anssi-i_%v_%a build --force

.PHONY: build-gnome-r build-ubuntu-gnome-r
build-gnome-r: build-ubuntu-gnome-r
build-ubuntu-gnome-r: ## Construit l'image Poste GNOME Ubuntu au niveau ANSSI Renforcé
	@echo "=> Build Ubuntu GNOME Desktop ANSSI Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce --output Ubuntu-gnome-anssi-r_%v_%a build --force

.PHONY: build-gnome-e build-ubuntu-gnome-e
build-gnome-e: build-ubuntu-gnome-e
build-ubuntu-gnome-e: generate-keys ## Construit l'image Poste GNOME Ubuntu au niveau ANSSI Élevé (UKI, Secure Boot)
	@echo "=> Build Ubuntu GNOME Desktop ANSSI Élevé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce,anssi-eleve --output Ubuntu-gnome-anssi-e_%v_%a build --force

# ------------------------------------------------------------------------------
# 3. Émulation Locale sous QEMU (Ubuntu)
# ------------------------------------------------------------------------------

.PHONY: run-workload-i run-ubuntu-workload-i
run-workload-i: run-ubuntu-workload-i
run-ubuntu-workload-i: ## Démarre l'image Serveur Ubuntu Intermédiaire sous QEMU
	@echo "=> Démarrage QEMU de l'image Ubuntu Workload Intermédiaire..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire --output Ubuntu-workload-anssi-i_%v_%a qemu

.PHONY: run-workload-r run-ubuntu-workload-r
run-workload-r: run-ubuntu-workload-r
run-ubuntu-workload-r: ## Démarre l'image Serveur Ubuntu Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Ubuntu Workload Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile workload,anssi-intermediaire,anssi-renforce --output Ubuntu-workload-anssi-r_%v_%a qemu

.PHONY: run-gnome-r run-ubuntu-gnome-r
run-gnome-r: run-ubuntu-gnome-r
run-ubuntu-gnome-r: ## Démarre l'image Poste GNOME Ubuntu Renforcé sous QEMU
	@echo "=> Démarrage QEMU de l'image Ubuntu GNOME Renforcé..."
	$(MKOSI) -C $(MKOSI_DIR) --profile gnome,anssi-intermediaire,anssi-renforce --output Ubuntu-gnome-anssi-r_%v_%a qemu

# ------------------------------------------------------------------------------
# 4. Introspection et Partitions (Ubuntu)
# ------------------------------------------------------------------------------

.PHONY: dissect-workload-i dissect-ubuntu-workload-i
dissect-workload-i: dissect-ubuntu-workload-i
dissect-ubuntu-workload-i: ## Inspecte les partitions de l'image Ubuntu Workload Intermédiaire
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-workload-r dissect-ubuntu-workload-r
dissect-workload-r: dissect-ubuntu-workload-r
dissect-ubuntu-workload-r: ## Inspecte les partitions de l'image Ubuntu Workload Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-gnome-r dissect-ubuntu-gnome-r
dissect-gnome-r: dissect-ubuntu-gnome-r
dissect-ubuntu-gnome-r: ## Inspecte les partitions de l'image Ubuntu GNOME Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Ubuntu-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

# ------------------------------------------------------------------------------
# 5. Audits OpenSCAP & Lynis (Ubuntu)
# ------------------------------------------------------------------------------

.PHONY: audit-workload-i audit-ubuntu-workload-i
audit-workload-i: audit-ubuntu-workload-i
audit-ubuntu-workload-i: ## Exécute l'audit OpenSCAP (CIS) sur l'image Serveur Ubuntu Intermédiaire
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw ubuntu intermediary

.PHONY: audit-workload-r audit-ubuntu-workload-r
audit-workload-r: audit-ubuntu-workload-r
audit-ubuntu-workload-r: ## Exécute l'audit OpenSCAP (CIS) sur l'image Serveur Ubuntu Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw ubuntu reinforced

.PHONY: audit-gnome-r audit-ubuntu-gnome-r
audit-gnome-r: audit-ubuntu-gnome-r
audit-ubuntu-gnome-r: ## Exécute l'audit OpenSCAP (CIS) sur l'image Poste GNOME Ubuntu Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Ubuntu-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw ubuntu reinforced

.PHONY: audit-lynis-workload-i audit-lynis-ubuntu-workload-i
audit-lynis-workload-i: audit-lynis-ubuntu-workload-i
audit-lynis-ubuntu-workload-i: ## Exécute un audit de sécurité Lynis rapide sur l'image Serveur Ubuntu Intermédiaire via nspawn
	sudo systemd-nspawn -q -i $(OUTPUT_DIR)/Ubuntu-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw -- lynis audit system --quick

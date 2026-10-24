# ==============================================================================
# OS Factory - Cibles de Build, Test & Audit Debian 12 (Bookworm)
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. Builds Images Serveur Debian 12 (Workload - Headless)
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
# 2. Builds Images Desktop Debian 12 (GNOME - Poste SRE)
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
# 3. Émulation Locale sous QEMU (Debian)
# ------------------------------------------------------------------------------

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
# 4. Introspection et Partitions (Debian)
# ------------------------------------------------------------------------------

.PHONY: dissect-debian-workload-i
dissect-debian-workload-i: ## Inspecte les partitions de l'image Debian Workload Intermédiaire
	systemd-dissect --partitions $(OUTPUT_DIR)/Debian-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw

.PHONY: dissect-debian-gnome-r
dissect-debian-gnome-r: ## Inspecte les partitions de l'image Debian GNOME Renforcé
	systemd-dissect --partitions $(OUTPUT_DIR)/Debian-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw

# ------------------------------------------------------------------------------
# 5. Audits OpenSCAP & Lynis (Debian)
# ------------------------------------------------------------------------------

.PHONY: audit-debian-workload-i
audit-debian-workload-i: ## Exécute l'audit OpenSCAP (ANSSI BP-028) sur l'image Serveur Debian Intermédiaire
	./scripts/audit.sh $(OUTPUT_DIR)/Debian-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw debian intermediary

.PHONY: audit-debian-workload-r
audit-debian-workload-r: ## Exécute l'audit OpenSCAP (ANSSI BP-028) sur l'image Serveur Debian Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Debian-workload-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw debian reinforced

.PHONY: audit-debian-gnome-r
audit-debian-gnome-r: ## Exécute l'audit OpenSCAP (ANSSI BP-028) sur l'image Poste GNOME Debian Renforcé
	./scripts/audit.sh $(OUTPUT_DIR)/Debian-gnome-anssi-r_$(IMAGE_VERSION)_$(ARCH).raw debian reinforced

.PHONY: audit-lynis-debian-workload-i
audit-lynis-debian-workload-i: ## Exécute un audit de sécurité Lynis rapide sur l'image Serveur Debian Intermédiaire via nspawn
	sudo systemd-nspawn -q -i $(OUTPUT_DIR)/Debian-workload-anssi-i_$(IMAGE_VERSION)_$(ARCH).raw -- lynis audit system --quick

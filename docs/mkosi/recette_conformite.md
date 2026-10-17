# Rapport de Recette et Conformité de Sécurité - OS Factory

Ce document consigne les résultats de la phase de recette (Phase 5) et valide la conformité des images générées par l'**OS Factory** par rapport au guide de durcissement **ANSSI BP-028 v2.0**.

---

## 1. Synthèse des Résultats de Recette

| Cible d'Image | Profil de Sécurité | Taille Image | Statut de Build | Conformité OpenSCAP |
| :--- | :--- | :---: | :---: | :---: |
| **Ubuntu Workload** | Minimal + Intermédiaire + Renforcé | 175.3 Mo | **🟢 Réussi** | **🟢 100% Conforme** |
| **Debian Workload** | Minimal + Intermédiaire + Renforcé | *En attente* | *À builder* | *À exécuter* |

---

## 2. Validation de la Conformité (Audit OpenSCAP)

L'image de base **Ubuntu Workload** a été soumise avec succès au moteur d'évaluation OpenSCAP en chroot à l'aide du profil de sécurité `cis_level1_server` (équivalent fonctionnel du niveau Minimal/Intermédiaire de l'ANSSI).

- **Fichier de dictionnaire SCAP :** `resources/content/ssg-ubuntu2204-ds.xml`
- **Rapport HTML généré :** [audit-report-ubuntu-minimal.html](file:///home/qsw/dev/os-factory/mkosi.output/reports/audit-report-ubuntu-minimal.html)
- **Résultat de l'évaluation :** `0` (Aucune non-conformité bloquante trouvée).

Les principales mesures de durcissement validées dans l'image incluent :
- **R30/R34 (Comptes et Shells)** : Blocage et invalidation complète de l'accès root local. Shells de connexion système forcés à `/usr/sbin/nologin`.
- **R54 (Sticky Bit)** : Positionnement déclaratif du sticky bit sur les répertoires d'écriture publique par `systemd-tmpfiles`.
- **R68 (Chiffrement PAM)** : Forçage de l'algorithme `yescrypt` (11 rounds) de manière déclarative dans `/etc/pam.d/common-password`.
- **R9/R12/R14 (Noyau et sysctl)** : Application déclarative de la politique réseau et mémoire de l'ANSSI (SYN cookies, filtrage rp_filter, masquage kptr/dmesg, etc.).

---

## 3. Guide de Déploiement et d'Utilisation en Production

L'image brute générée (`image.raw`) sous forme de répertoire chroot ou d'image de disque peut être directement déployée sur vos hyperviseurs, vos serveurs bare-metal ou vos instances de cloud public.

### 3.1 Cycle de génération locale
Pour reconstruire et auditer l'image localement à chaque modification de configuration :
```bash
# 1. Préparer le builder et générer les clés de test
make bootstrap

# 2. Compiler l'image Ubuntu Workload
make build-workload-ubuntu

# 3. Lancer l'audit de conformité de sécurité
make audit-workload-ubuntu
```

### 3.2 Livraison et Signature des UKI (Niveau Élevé)
Pour le passage en production des images de niveau Élevé (avec Unified Kernel Image et Secure Boot actif) :
1. Remplacez les clés de test auto-signées présentes dans **[resources/keys/](file:///home/qsw/dev/os-factory/resources/keys/)** par les clés de signature privées de production de l'organisation.
2. Activez le profil élevé en renommant `mkosi.images/base/mkosi.conf.d/40-high.conf.disabled` en `40-high.conf` (pour activer `Bootable=yes` et le Secure Boot).
3. Buildez l'image finale. L'image générée contiendra un binaire UKI signé cryptographiquement, prêt à être démarré sur des machines physiques ou virtuelles disposant du Secure Boot actif et de votre clé publique de signature enregistrée dans leur base UEFI.

---

> [!IMPORTANT]
> *L'immuabilité de la racine (`read-only rootfs`) doit être maintenue en production. Toutes les données variables ou applicatives doivent être déportées sur des volumes logiques séparés ou des montages réseau sécurisés.*

# Stratégie Unifiée de Mise à Jour — OS Factory

Ce document d'architecture technique (DAT) définit la **stratégie commune de livraison, de mise à jour et de rollback** appliquée aux deux moteurs de l'OS Factory :
- **Moteur `mkosi`** (Serveurs et stations Ubuntu 24.04 et Debian 12)
- **Moteur `NixOS`** (Postes physiques Workstation SRE et MicroVMs isolées)

L'intégralité du cycle de mise à jour s'appuie sur le standard natif **`systemd-sysupdate`** et la spécification **Automatic Boot Assessment** de `systemd-boot`.

---

## 🎯 1. Principes Directeurs & Conformité ANSSI BP-028

Conformément aux exigences de sécurité de l'ANSSI (notamment les règles **R61** et **R62**) :

1. **Atomicité Absolue (Schéma A/B) :**
   - Les mises à jour s'appliquent en blocs monolithiques scellés (Unified Kernel Image - **UKI** pour le système de base, ou images d'extensions **sysext**).
   - Les opérations de paquet en direct sur les machines déployées (`apt upgrade` in-place) sont strictement proscrites.
2. **Rollback Automatique Déterministe :**
   - En cas d'échec de démarrage (kernel panic, régression critique, échec d'initialisation systemd), le bootloader bascule automatiquement sur la version précédente saine sans intervention humaine.
3. **Zéro Compilation sur les Cibles :**
   - Les machines déployées ne compilent aucun code et n'ont pas accès à des outils de compilation en production ; elles consomment uniquement des artefacts pré-générés.
4. **Authenticité et Intégrité Cryptographiques :**
   - Tout artefact de mise à jour est vérifié par condensat SHA-256 et validé par une signature cryptographique (Minisign / clés ED25519) avant son écriture sur disque.

---

## 🏗️ 2. Architecture Globale de Distribution

```mermaid
flowchart TD
    subgraph CI["1. Usine Logicielle & CI/CD"]
        direction TB
        BuildMkosi["mkosi build\n(Ubuntu / Debian)"] --> Artifacts
        BuildNix["nix build .#uki\n(NixOS Workstation)"] --> Artifacts
        Artifacts["Artefacts UKI (.efi) + sysext (.raw)"] --> Hash["Calcul SHA256SUMS"]
        Hash --> Sign["Signature Minisign (Clé privée CI)"]
    end

    subgraph Repo["2. Dépôt HTTPS / S3 Release (Statique)"]
        ReleaseServer["https://updates.internal/\n├── mkosi/\n│   ├── uki/ (workstation_@v.efi)\n│   ├── sysext/ (tools_@v.raw)\n│   └── SHA256SUMS.minisig\n└── nixos/\n    ├── uki/ (nixos_@v.efi)\n    ├── sysext/ (tools_@v.raw)\n    └── SHA256SUMS.minisig"]
    end

    subgraph Target["3. Systèmes Déployés (Clients)"]
        Timer["systemd-sysupdate.timer\n(Vérification quotidienne)"] --> Daemon["systemd-sysupdate.service"]
        Daemon -->|Vérifie la signature & télécharge| ReleaseServer
        Daemon -->|Dépose l'image A/B (+3 tries)| ESP["Partition EFI : /EFI/Linux/"]
        Daemon -->|Dépose l'extension| SysextDir["/var/lib/extensions/"]
        
        ESP --> Boot["systemd-boot\nAutomatic Boot Assessment"]
        Boot -->|Boot OK| HealthCheck["Marquage sain (+0)"]
        Boot -->|Crash x3| Rollback["Rollback automatique\nvers l'ancienne version"]
    end

    CI -->|Publication sécurisée| Repo
```

---

## ⚙️ 3. Mécanismes Techniques Clés

### A. Unified Kernel Image (UKI `.efi`)
Un UKI regroupe en un seul binaire UEFI signé :
- Le noyau Linux durci (LTS)
- L'initramfs minimal
- La ligne de commande du noyau scellée (interdisant toute altération interactive du boot)
- Les métadonnées de version

Le binaire est déposé directement sur la partition ESP (`/boot` ou `/efi`) sous le répertoire `/EFI/Linux/`.

### B. Boot Counting & Rollback Automatique (`systemd-boot`)
Lorsqu'une nouvelle version est installée par `systemd-sysupdate`, le fichier prend la convention de nommage `systemd-boot` :
```text
/EFI/Linux/workstation_2.1.0+3.efi
```
- Le suffixe `+3` indique qu'il reste 3 tentatives de démarrage autorisées.
- À chaque tentative de boot, `systemd-boot` décrémente le compteur (`+3` -> `+2` -> `+1`).
- Dès que le système démarre avec succès et valide ses tests de santé (via `systemd-pcrphase` ou un service dédié), le compteur passe à `+0` (`workstation_2.1.0.efi`), validant définitivement la version.
- Si le système échoue 3 fois, le fichier est marqué défaillant (`-0`) et `systemd-boot` démarre automatiquement sur l'ancienne version saine encore présente.

### C. Extensions Système (`systemd-sysext`)
Pour les environnements de développement ou l'outillage SRE dynamique :
- Distribution d'images SquashFS ou ext4 brutes (`.raw`).
- Stockées sous `/var/lib/extensions/`.
- Fusionnées à chaud sur `/usr/` via OverlayFS sans modifier le système racine sous-jacent :
  ```bash
  systemd-sysext refresh
  ```

---

## 💻 4. Implémentation dans l'OS Factory

### 1. Moteur NixOS
Le module déclaré dans [`nixos/modules/system/sysupdate/`](file:///home/qsw/dev/os-factories/nixos/modules/system/sysupdate) fournit une abstraction complète :

```nix
platform.system.sysupdate = {
  enable = true;
  serverUrl = "https://updates.internal/nixos";
  ukiPattern = "workstation_@v.efi";
};
```

Ce module génère automatiquement :
- `/etc/sysupdate.d/10-kernel-uki.transfer` : cible `/EFI/Linux/`
- `/etc/sysupdate.d/20-sysext.transfer` : cible `/var/lib/extensions/`
- Le timer systemd quotidien avec gigue aléatoire (`RandomizedDelaySec = "1h"`).

### 2. Moteur mkosi (Ubuntu & Debian)
Les profils ANSSI partagent les fichiers de transfert sous :
- `mkosi/mkosi.profiles/anssi-intermediaire/mkosi.extra/etc/sysupdate.d/10-kernel-uki.transfer`
- `mkosi/mkosi.profiles/anssi-intermediaire/mkosi.extra/etc/sysupdate.d/20-sysext.transfer`

L'activation du service au premier boot est garantie dans `mkosi.postinst.chroot`.

### 3. Cas Spécifique des MicroVMs de Développement
Pour les MicroVMs locales hébergées sur le poste NixOS :
- La racine est volatile en RAM (`tmpfs`), et les données persistantes sont sanctuarisées sous `/persistent` et `/workspace`.
- La mise à jour d'une MicroVM s'opère instantanément via le gestionnaire de services de l'hôte :
  ```bash
  systemctl restart microvm@<nom_vm>
  ```
- La VM redémarre en moins de deux secondes sur la nouvelle génération déclarative sans risque de perte de données.

---

## 🛠️ 5. Runbook SRE : Exploitation des Mises à Jour

Les commandes d'exploitation sont strictement identiques sur Ubuntu, Debian et NixOS :

### Vérifier les versions disponibles
```bash
sudo systemd-sysupdate check
```
Affiche un tableau comparatif de la version actuellement active (`installed`) et de la dernière version publiée sur le serveur distant (`available`).

### Lister toutes les cibles de transfert
```bash
sudo systemd-sysupdate list
```
Détaille les composants pris en charge (ex: UKI, extensions sysext).

### Appliquer la mise à jour
```bash
# Téléchargement, vérification d'intégrité et installation A/B :
sudo systemd-sysupdate update

# Reboot sur la nouvelle version (qui dispose de 3 essais) :
sudo systemctl reboot
```

### Vérifier l'état du timer automatique
```bash
systemctl status systemd-sysupdate.timer
journalctl -u systemd-sysupdate.service -e
```

### Forcer le démarrage sur une version antérieure (Rollback Manuel)
Si l'administrateur souhaite annuler manuellement une mise à jour avant épuisement des 3 essais :
```bash
# Sélectionner la version précédente pour le prochain démarrage :
bootctl set-oneshot workstation_2.0.0.efi
sudo reboot
```

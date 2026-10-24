# Document d'Architecture Technique (DAT) : Poste SRE & MicroVMs NixOS

Ce document décrit l'architecture technique, les principes d'isolation et les flux de communication du moteur NixOS de l'OS Factory.

Il détaille l'articulation entre l'**Hôte Physique** durci et les **MicroVMs isolées** dédiées aux environnements de travail et de production.

---

## 🏛️ 1. Schéma d'Architecture Globale

```mermaid
graph TD
    subgraph Host ["💻 Hôte Physique (NixOS Hardened)"]
        User(["Ingénieur SRE"])
        GUI["Bureau GNOME (Wayland)"]
        IDE["IDE Local (VSCode / Neovim)"]
        Workspaces["Répertoire Projets (~/workspaces/projet-a)"]
        Bridge["Pont Réseau Virtuel br0 (172.16.100.1/24)"]
        HostDisko[("Disque Physique LVM sur LUKS2")]
    end

    subgraph VM ["🔒 MicroVM Isolée (template-dev / client.local)"]
        Sshd["Démon OpenSSH"]
        MountCode["Point de Montage /workspace (VirtIO-FS / 9p)"]
        LSP["Language Servers (Go, Python, Nix)"]
        DevTools["Outils & Runtimes (Podman, K8s, Terraform)"]
        TmpfsRoot["Racine Éphémère en RAM (tmpfs /)"]
        PersistentStorage[("Stockage Persistant /persistent (.img)")]
        LocalVPN["Client VPN Dédié (WireGuard wg0)"]
    end

    subgraph RemoteNetwork ["🌐 Réseau Distant Sécurisé"]
        CloudK8s["Clusters K8s / Cloud APIs / DBs"]
    end

    %% Interactions utilisateur et IDE
    User -->|Interaction graphique| GUI
    GUI --> IDE
    IDE -->|Édition directe| Workspaces
    IDE -->|Connexion Remote SSH| Sshd
    Sshd <--> LSP
    LSP <--> DevTools
    Workspaces -.->|Partage VirtIO-FS| MountCode

    %% Réseau local
    Bridge <-->|Interface Virtuelle tap-*| VM

    %% Stockage VM
    VM -->|Stateless à l'extinction| TmpfsRoot
    VM -->|Données durables| PersistentStorage

    %% Réseau externe isolé
    LocalVPN -->|Tunnel VPN chiffré| CloudK8s
```

---

## 🔒 2. Principes Directeurs d'Ingénierie

### 2.1 Cloisonnement Hôte vs Invités
L'hôte physique a pour vocation unique d'être une **interface de présentation et de virtualisation** :
- **Hôte propre et immuable** : Aucun environnement d'exécution applicatif (runtimes de langages disparates, clients VPN multiples, certificats hétérogènes) n'est installé globalement sur l'hôte physique.
- **MicroVMs spécialisées** : Chaque projet, client ou domaine d'administration tourne dans une MicroVM dédiée et étanche pilotée par le framework déclaratif `microvm.nix`.

### 2.2 Amnésie par Défaut (*Statelessness*) & Impermanence
Pour éliminer les dérives de configuration (*configuration drift*) et le syndrome "ça marche sur ma machine" :
- **Racine en RAM (`tmpfs` sur `/`)** : La racine de la MicroVM est allouée dynamiquement en mémoire vive et détruite lors de l'arrêt du service.
- **Partage en lecture seule du Store Nix** : Le `/nix/store` de l'hôte physique est partagé en lecture seule avec les MicroVMs, ce qui évite la duplication d'espace disque et accélère le démarrage des machines en quelques secondes.
- **Persistance ciblée (`/persistent`)** : Seuls les répertoires explicitement déclarés (bases de données locales, répertoires de conteneurs, historiques de commande) sont conservés sur un volume persistant dédié (`persistent.img`).

---

## 🌐 3. Architecture Réseau et Tunnels VPN

### 3.1 Pont Virtuel Local (`br0`)
L'hôte physique administre un pont virtuel configuré de manière statique :
- **Adresse de passerelle hôte** : `172.16.100.1/24` sur l'interface `br0`.
- **Interfaces virtuelles MicroVMs** : Chaque MicroVM active une interface `tap-*` attachée au pont `br0`.
- **Gestion des conflits** : `NetworkManager` est configuré sur l'hôte pour ignorer (`unmanaged = [ "br0" "tap-*" ]`) le trafic interne des machines virtuelles.

### 3.2 Confinement des Tunnels VPN (WireGuard)
Dans les environnements multi-projets, faire cohabiter plusieurs VPN d'entreprise sur un même poste physique entraîne des collisions de tables de routage et des risques d'exfiltration de données :
- **VPN encapsulé dans la MicroVM** : Le tunnel WireGuard (`wg0`) est initié et maintenu exclusivement **à l'intérieur** de la MicroVM via le module déclaratif [`system/common-wireguard`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-wireguard).
- **Zéro pollution pour l'hôte** : L'hôte physique n'a aucune route vers les réseaux privés des clients.
- **Accès aux interfaces graphiques web distantes** : Pour consulter un tableau de bord hébergé sur le réseau distant (ex: Grafana, ArgoCD), le navigateur de l'hôte utilise un proxy SOCKS ou un port forwarding SSH établi à travers la MicroVM.

---

## 💾 4. Topologie de Stockage et Chiffrement

### 4.1 Partitionnement de l'Hôte Physique (Disko LVM sur LUKS2)
L'installation physique applique la recommandation ANSSI BP-028 R28 avec chiffrement intégral géré par [`system/disko`](file:///home/qsw/dev/os-factories/nixos/modules/system/disko) :
- **`ESP` (`/boot`)** : Partition FAT32 EFI montée avec `umask=0077`.
- **`crypted` (LUKS2)** : Conteneur chiffré par Argon2id occupant 100% de l'espace restant.
- **Groupe de Volumes LVM `pool`** :
  - `root` (`/`) : Système d'exploitation NixOS.
  - `tmp` (`/tmp`) : Monté avec `nodev,nosuid,noexec`.
  - `home` (`/home`) : Données utilisateur et répertoires de code source.
  - `var` (`/var`) : Données variables du système.
  - `var_log` (`/var/log`) : Journaux système.
  - `var_log_audit` (`/var/log/audit`) : Journaux `auditd` isolés.

### 4.2 Partage de Code Source (`/workspace`)
- Les fichiers sources du projet résident sur la partition chiffrée `/home/sre/workspaces/<projet>` de l'hôte.
- Ce répertoire est monté dans la MicroVM sur `/workspace` via VirtIO-FS (ou 9p).
- L'ingénieur utilise son IDE sur l'hôte tout en exécutant les linters, compilateurs et tests dans la MicroVM.

---

## 🔑 5. Gestion Sécurisée des Secrets (`sops-nix`)

1. **Chiffrement au repos (GitOps)** : Les secrets (clés privées WireGuard, tokens d'API) sont chiffrés avec `sops` en utilisant l'algorithme Age et commités sous forme chiffrée.
2. **Identité cryptographique de machine** : Chaque machine (hôte ou MicroVM) possède sa propre paire de clés SSH ED25519 d'hôte (`/etc/ssh/ssh_host_ed25519_key`).
3. **Déchiffrement en mémoire vive** : Au démarrage du système, `sops-nix` utilise la clé d'hôte SSH pour déchiffrer les secrets directement dans un système de fichiers en RAM (`/run/secrets/`), interdisant toute fuite sur disque.

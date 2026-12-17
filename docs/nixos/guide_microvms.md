# Guide d'Exploitation des MicroVMs de Développement

Ce guide détaille le fonctionnement, l'instanciation, le cycle de vie et l'isolation des **MicroVMs légères** au sein du poste de travail SRE.

---

## 🎯 1. Pourquoi utiliser des MicroVMs ?

Pour développer et administrer des infrastructures cloud distinctes, installer l'ensemble des runtimes, agents et connexions VPN directement sur le système hôte génère des conflits logiciels et des risques de compromission croisée.

L'approche de l'OS Factory repose sur le framework **`microvm.nix`** combiné avec KVM :
* **Démarrage en 2 secondes** : Pas d'émulation de carte mère PC lourde, démarrage direct du noyau Linux.
* **Empreinte disque quasi nulle** : Le `/nix/store` de l'hôte physique est partagé en lecture seule.
* **Amnésie par défaut** : La racine `/` tourne sur un `tmpfs` en RAM. Tout fichier non persistant est détruit à l'arrêt.
* **Confinement réseau** : Les tunnels VPN (WireGuard) et règles pare-feu sont cloisonnés à l'intérieur de la MicroVM.

---

## 🏗️ 2. Structure d'une MicroVM Déclarative

Toutes les définitions de MicroVMs se situent sous [`nixos/deployments/microvms/`](file:///home/qsw/dev/os-factories/nixos/deployments/microvms).

L'arborescence type d'une MicroVM (`template-dev`) :
```text
nixos/deployments/microvms/template-dev/
├── default.nix          # Déclaration du système invité et injection des modules
└── configuration.nix    # Configuration spécifique (CPU, RAM, partages, services)
```

Exemple de [`configuration.nix`](file:///home/qsw/dev/os-factories/nixos/deployments/microvms/template-dev/configuration.nix) :
```nix
{ config, lib, pkgs, ... }:

{
  system.stateVersion = "26.05";

  # 1. Hyperviseur et ressources
  platform.system.microvm = {
    enable = true;
    vcpu = 2;
    ram = 2048; # Mo
    hypervisor = "qemu";
    hostWorkspacePath = "/home/sre/workspaces/projet-a";
  };

  # 2. Persistance sélective des données
  platform.system.impermanence = {
    enable = true;
    persistentPath = "/persistent";
    volumeImageName = "projet-a-persistent.img";
    volumeSize = 10240; # 10 Go
    directories = [
      "/var/log"
      "/var/lib/containers"
    ];
  };

  # 3. Durcissement ANSSI BP-028 et SSH via system-hardening (profil server)
  hardening = {
    kernel.lockdown = false;
    auditd.profile = "full";
    ssh = {
      enable = true;
      permitRootLogin = "prohibit-password";
    };
  };

  # 5. Utilisateur de développement
  users.users.dev = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };
}
```

---

## 🚀 3. Cycle de Vie et Commandes Usuelles

Les MicroVMs peuvent s'exécuter sous forme de service d'arrière-plan géré par `systemd` ou de manière interactive.

### Commandes rapides dans le shell SRE

Le shell bash de l'utilisateur SRE intègre des fonctions de confort pour piloter les MicroVMs :

```bash
# Vérifier l'état d'exécution des MicroVMs locales
vm-status

# Démarrer une MicroVM en arrière-plan
vm-run template-dev

# Se connecter en SSH à la MicroVM
vm-ssh template-dev
```

### Pilotage natif via `systemd`

Pour une intégration propre au démarrage de session :
```bash
# Démarrer une MicroVM
sudo systemctl start microvm@template-dev

# Consulter les journaux d'exécution
sudo journalctl -u microvm@template-dev -f

# Arrêter gracieusement la MicroVM
sudo systemctl stop microvm@template-dev
```

---

## 📁 4. Organisation du Stockage et du Code

Chaque MicroVM dispose d'un espace de travail découplé en trois plans :

| Emplacement | Type | Description |
|:---|:---|:---|
| **`/`** | RAM (`tmpfs`) | Système d'exploitation invité éphémère. Réinitialisé à chaque démarrage. |
| **`/workspace`** | Partage hôte (VirtIO-FS / 9p) | Répertoire de travail résidant sur l'hôte physique dans `~/workspaces/<nom>`. Permet d'éditer le code avec l'IDE de l'hôte tout en compilant dans la MicroVM. |
| **`/persistent`** | Image disque (`.img`) | Fichier image alloué sur l'hôte physique (ex: `/var/lib/microvms/projet-a-persistent.img`) conservant les caches de build et les bases locales. |

---

## 🔒 5. Confinement des Tunnels VPN

Si un projet requiert un accès à un réseau d'entreprise via WireGuard :

1. Déclarez le module dans la configuration de la MicroVM :
   ```nix
   platform.system.wireguard = {
     enable = true;
     ips = [ "10.0.0.42/24" ];
     privateKeyFile = "/persistent/secrets/wireguard.key";
     peers = [
       {
         publicKey = "ServeurPublicKey...";
         allowedIPs = [ "10.0.0.0/8" ];
         endpoint = "vpn.client.com:51820";
       }
     ];
   };
   ```
2. **Résultat** : La MicroVM achemine tout le trafic vers `10.0.0.0/8` à travers le VPN. L'hôte physique, quant à lui, conserve sa connexion Internet standard sans aucune route injectée.

---

## ➕ 6. Créer une Nouvelle MicroVM (Exemple : `client-b`)

1. Créez un dossier dans [`nixos/deployments/microvms/`](file:///home/qsw/dev/os-factories/nixos/deployments/microvms) :
   ```bash
   cp -r nixos/deployments/microvms/template-dev nixos/deployments/microvms/client-b
   ```
2. Ajustez les paramètres dans `nixos/deployments/microvms/client-b/configuration.nix` (nom du volume persistant, chemin du workspace, adresses IP).
3. Déclarez l'attribut dans [`flake.nix`](file:///home/qsw/dev/os-factories/flake.nix) sous `nixosConfigurations` :
   ```nix
   client-b = import ./nixos/deployments/microvms/client-b { inherit inputs system; };
   ```
4. Testez la configuration :
   ```bash
   nix eval .#nixosConfigurations.client-b.config.system.build.toplevel.outPath
   ```

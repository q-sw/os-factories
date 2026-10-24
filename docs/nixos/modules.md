# Répertoire des Modules NixOS de l'OS Factory

Ce document détaille l'ensemble des modules déclaratifs NixOS et Home Manager disponibles dans [`nixos/modules/`](file:///home/qsw/dev/os-factories/nixos/modules).

L'architecture est structurée selon le modèle d'encapsulation `vm-tech`, composé de deux couches principales :
- **Modules Système** ([`nixos/modules/system/`](file:///home/qsw/dev/os-factories/nixos/modules/system)) : Configuration bas niveau, sécurité ANSSI BP-028, virtualisation, stockage et infrastructure.
- **Modules Utilisateur (Home Manager)** ([`nixos/modules/home/`](file:///home/qsw/dev/os-factories/nixos/modules/home)) : Environnement graphique, terminaux et chaîne d'outillage de développement SRE.

---

## 🛠️ 1. Modules Système (`nixos/modules/system/`)

Chaque module système réside dans son propre sous-répertoire et comporte :
- `default.nix` : Déclaration des options (`options.platform.system.<module>` ou `options.platform.<domaine>`) et alias de compatibilité.
- `config.nix` : Implémentation conditionnelle (`lib.mkIf cfg.enable`).

| Module | Sous-répertoire | Description | Principales options |
|:---|:---|:---|:---|
| **`common-base`** | [`system/common-base/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-base) | Socle commun invité/hôte. Active les modules VirtIO d'accélération et d'entropie (`virtio_rng`, `virtio_balloon`, `virtio_blk`), l'optimisation Udev du scheduler I/O (`none` pour disques NVMe/SSD virtuels), la stack audio Pipewire, les agents SPICE/QEMU et le garbage collector automatique de Nix. | `platform.system.common-base.enable` |
| **`common-security`** | [`system/common-security/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security) | Durcissement global conforme aux recommandations **ANSSI BP-028 (v2.0)** et **CIS Benchmark**. Découpé en sous-fichiers spécialisés. | `platform.security.enable`, `platform.security.audit`, `platform.security.apparmor`, `platform.security.usbguard`, `platform.security.sops`, `platform.security.kernelLockdown` |
| **`common-virtualisation`** | [`system/common-virtualisation/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-virtualisation) | Gestion de l'hyperviseur local KVM / Libvirt / QEMU pour postes physiques hôtes, et fourniture du mécanisme de partage de dossiers sécurisé **`shared-exchange`** hôte-invité via VirtIO-FS (`noexec`, `nosuid`, `nodev`, `x-systemd.automount`). | `platform.system.virtualisation.enable`, `platform.system.shared-exchange.enable`, `platform.system.shared-exchange.mountPoint`, `platform.system.shared-exchange.tag` |
| **`common-networks`** | [`system/common-networks/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-networks) | Gestion réseau durcie avec journalisation des rejets pare-feu (`logRefusedPackets`, `logRefusedConnections`) et résolveur DNS local anti-fuites `dnsmasq` optionnel. | `platform.system.network.enable`, `platform.system.network.dnsmasq` |
| **`common-wireguard`** | [`system/common-wireguard/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-wireguard) | Configuration déclarative d'interfaces VPN WireGuard (`wg0`) multi-pairs avec adresses IP dédiées, fichiers de clés privées et keepalives de traversée NAT. | `platform.system.wireguard.enable`, `platform.system.wireguard.ips`, `platform.system.wireguard.privateKeyFile`, `platform.system.wireguard.peers` |
| **`common-podman`** | [`system/common-podman/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-podman) | Moteur d'exécution de conteneurs Podman sans privilèges (rootless) avec émulation du socket Docker (`dockerCompat`) et utilitaire `podman-compose`. | `platform.system.podman.enable` |
| **`common-ssh`** | [`system/common-ssh/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-ssh) | Démon OpenSSH durci (interdiction du mot de passe root, pas de forwarding X11) et prise en charge native des Smartcards / clés d'authentification matérielles YubiKey via whitelist de l'agent PKCS#11 (`opensc-pkcs11.so`). | `platform.system.ssh.enable`, `platform.system.ssh.permitRootLogin`, `platform.system.ssh.passwordAuthentication` |
| **`common-gui`** | [`system/common-gui/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-gui) | Stack graphique Wayland avec gestionnaire de session GDM (liste d'utilisateurs masquée), environnement de bureau GNOME épuré, agent SPICE pour redimensionnement automatique en VM et utilitaires de presse-papier `wl-clipboard` / `xclip`. | `platform.system.gui.enable` |
| **`disko`** | [`system/disko/`](file:///home/qsw/dev/os-factories/nixos/modules/system/disko) | Définition déclarative de la table de partitionnement GPT et chiffrement intégral LVM sur LUKS2 conforme ANSSI (séparation `/`, `/boot`, `/tmp`, `/var`, `/var/log`, `/var/log/audit` et `/home`). Embarque les outils de gestion de clé LUKS `sre-personalize-luks` et d'init `sre-init-workstation`. | `platform.system.disko.enable`, `platform.system.disko.device`, `platform.system.disko.imageSize` |
| **`impermanence`** | [`system/impermanence/`](file:///home/qsw/dev/os-factories/nixos/modules/system/impermanence) | Système de fichiers racine éphémère monté en RAM (`tmpfs` sur `/`) avec persistance explicite sur disque persistant (`/persistent`) pour les logs, l'état NixOS, les conteneurs et les clés d'hôte SSH. Compatible hôte physique et MicroVMs (attachement de volume `microvm.volumes`). | `platform.system.impermanence.enable`, `platform.system.impermanence.persistentPath`, `platform.system.impermanence.volumeSize`, `platform.system.impermanence.directories`, `platform.system.impermanence.files` |
| **`microvm`** | [`system/microvm/`](file:///home/qsw/dev/os-factories/nixos/modules/system/microvm) | Exécution déclarative en MicroVM légère invité via le framework `microvm.nix`. Alloue les vCPUs, la RAM, l'hyperviseur (`qemu`, `cloud-hypervisor`) et monte les répertoires partagés hôte via VirtIO-FS/9p. | `platform.system.microvm.enable`, `platform.system.microvm.vcpu`, `platform.system.microvm.ram`, `platform.system.microvm.hypervisor`, `platform.system.microvm.shareWorkspace`, `platform.system.microvm.hostWorkspacePath` |
| **`sysupdate`** | [`system/sysupdate/`](file:///home/qsw/dev/os-factories/nixos/modules/system/sysupdate) | Mises à jour atomiques A/B gérées par le daemon natif `systemd-sysupdate` avec vérification de signature et téléchargement d'images UKI (`.efi`) et sysext (`.raw`). | `platform.system.sysupdate.enable`, `platform.system.sysupdate.serverUrl`, `platform.system.sysupdate.ukiPattern` |

---

### Sous-composants spécialisés de `common-security`

Le module [`common-security/`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security) décompose le durcissement en fichiers unitaires :
- [`apparmor.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/apparmor.nix) : Profils AppArmor et enforcement du contrôle d'accès obligatoire (MAC).
- [`auditd.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/auditd.nix) : Règles `auditd` enregistrant les modifications d'horloge, comptes, groupes, réseau, sudoers, permissions et accès non autorisés (EACCES/EPERM).
- [`banner.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/banner.nix) : Bannières légales d'avertissement affichées sur `/etc/issue`, `/etc/issue.net`, MOTD et session SSH.
- [`boot.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/boot.nix) : Blacklist des protocoles réseau vulnérables (`dccp`, `sctp`, `rds`, `tipc`) et systèmes de fichiers obsolètes (`cramfs`, `jffs2`, `hfs`). Désactivation de l'édition du bootloader.
- [`kernel.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/kernel.nix) : Noyau durci avec mitigations spéculatives (`pti=on`, `mitigations=auto,nosmt`), validation IOMMU, randomisation de la pile kernel (`randomize_kstack_offset=on`) et mode Lockdown.
- [`privileges.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/privileges.nix) : Montage durci de `/dev/shm` en `tmpfs` avec options `nosuid,nodev,noexec`, interdiction des core dumps (fuite de mémoire) et verrouillage de session automatique.
- [`sops.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/sops.nix) : Intégration de `sops-nix` avec déchiffrement transparent via la clé SSH ED25519 du système (`/etc/ssh/ssh_host_ed25519_key`) et outils `sops`/`age`.
- [`sudo.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/sudo.nix) : Paramétrage `use_pty`, journalisation des entrées/sorties de commandes sous `/var/log/sudo-io` et timeout de timestamp à 15 minutes.
- [`sysctl.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/sysctl.nix) : 30+ paramètres `sysctl` durcis (ASLR, restrictions ptrace Yama, désactivation kexec, filtrage reverse path `rp_filter`, protection SYN flood).
- [`systemd.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/systemd.nix) : Désactivation des coredumps systemd et exigence de mot de passe en mode secours (`enableEmergencyMode = false`).
- [`usbguard.nix`](file:///home/qsw/dev/os-factories/nixos/modules/system/common-security/usbguard.nix) : Filtrage et blocage systématique de tout périphérique USB non préalablement autorisé.

---

## 💻 2. Modules Utilisateur Home Manager (`nixos/modules/home/`)

Ces modules définissent l'espace de travail utilisateur sans altérer la configuration du système global.

### A. Environnements de Bureau ([`nixos/modules/home/desktop/`](file:///home/qsw/dev/os-factories/nixos/modules/home/desktop))

* **GNOME** ([`gnome.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/desktop/gnome.nix)) : Configuration dconf, thème sombre Dimmed, disposition des boutons de fenêtre minimiser/maximiser, raccourcis et applications favorites.
* **Sway** ([`sway.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/desktop/sway.nix)) : Compositeur Wayland tiling léger avec barre Waybar, launcher Wofi, notifications Mako et verrouilleur Swaylock.
* **Firefox** ([`firefox.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/desktop/firefox.nix)) : Navigateur durci avec télémétrie et géolocalisation désactivées, HTTPS-only forcé et blocage des formulaires non sécurisés.

### B. Outils de Développement SRE ([`nixos/modules/home/tools/`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools))

* **Bash & Starship** ([`bash.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/bash.nix)) : Shell interactif avec historique persistant de 100k lignes, prompt moderne Starship, alias SRE (`k`, `kns`, `tf`, `g`) et fonctions d'orchestration de MicroVMs (`vm-run`, `vm-ssh`, `vm-status`).
* **Git** ([`git.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/git.nix)) : Profil Git avec branche `main` par défaut, rebase automatique au pull, et gestion des clés GPG/SSH de signature.
* **Tmux** ([`tmux.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/tmux.nix)) : Multiplexeur de terminal avec raccourcis style Vim, support 256 couleurs et barre d'état informative.
* **Ghostty** ([`ghostty.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/ghostty.nix)) : Terminal moderne accéléré GPU avec intégration native du presse-papier Wayland et polices Fira Code.
* **Neovim** ([`neovim.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/neovim.nix)) : Éditeur complet préconfiguré en Lua ([`nvim/`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/nvim)) avec lazy.nvim, Treesitter, Telescope et serveurs LSP (Go, Python, Nix, Bash).
* **VSCode** ([`vscode.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/vscode.nix)) : Environnement IDE complet avec pack d'extensions intégrées (Go, Python, Nix, Terraform, Ansible, Docker, GitLens, Neovim) et `settings.json` déclaratif.
* **Direnv** ([`direnv.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/direnv.nix)) : Chargement automatique et instantané des environnements de dev Nix via `nix-direnv`.
* **Gemini CLI** ([`gemini.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/gemini.nix)) : Assistant IA avec instructions de contexte professionnelles SRE/DevOps ([`gemini/GEMINI.md`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/gemini/GEMINI.md)) adaptées à GCP et aux architectures immuables.
* **Antigravity** ([`antigravity.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/antigravity.nix)) : Wrapper d'environnement standard FHS pour exécuter l'agent CLI `agy`.
* **Paquets SRE** ([`packages.nix`](file:///home/qsw/dev/os-factories/nixos/modules/home/tools/packages.nix)) : Collection complète d'outils CLI indispensables (Kubernetes, Terraform, Ansible, GCP SDK, Go, Python, Outils réseau).

---

## 🚀 3. Exemple d'Activation dans un Déploiement

Dans un déploiement machine (ex: [`nixos/deployments/workstation/laptop/configuration.nix`](file:///home/qsw/dev/os-factories/nixos/deployments/workstation/laptop/configuration.nix)) :

```nix
{ config, pkgs, ... }:

{
  # 1. Activation des modules système et de sécurité
  platform.system.common-base.enable = true;
  platform.security = {
    enable = true;
    apparmor = true;
    audit = true;
    usbguard = false;
  };

  platform.system.disko = {
    enable = true;
    device = "/dev/sda";
  };

  platform.system.virtualisation.enable = true;
  platform.system.podman.enable = true;

  # 2. Activation des outils Home Manager pour l'utilisateur SRE
  home-manager.users.sre = {
    platform.home.desktop = {
      enable = true;
      flavor = "gnome";
      firefox = true;
    };
    platform.home.tools = {
      enable = true;
      bash = true;
      git = true;
      tmux = true;
      neovim = true;
      vscode = true;
      direnv = true;
      gemini = true;
      antigravity = true;
      srePackages = true;
    };
  };
}
```

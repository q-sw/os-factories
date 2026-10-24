{ config, pkgs, lib, ... }:

let
  cfg = config.platform.system.common-base;
in
{
  config = lib.mkIf cfg.enable {
    # 1. Support audio moderne via Pipewire
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # 2. Modules noyau d'accélération et d'entropie VirtIO pour VM / MicroVM
    boot.initrd.availableKernelModules = [
      "virtio_net"
      "virtio_pci"
      "virtio_mmio"
      "virtio_blk"
      "virtio_scsi"
      "virtio_rng"       # Accélérateur d'entropie matériel KVM (accélère le boot SSL/SSH/SOPS)
      "virtio_balloon"   # Gestion dynamique de la mémoire RAM avec l'hôte
      "virtio_console"
    ];

    # 3. Optimisation ordonnanceur I/O pour disques virtuels NVMe/SSD
    services.udev.extraRules = ''
      ACTION=="add|change", KERNEL=="vd[a-z]*|sd[a-z]*", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="none"
    '';

    # 4. Optimisation de la réactivité du kernel pour la virtualisation et l'I/O
    boot.kernel.sysctl = {
      "vm.swappiness" = 10;
      "vm.vfs_cache_pressure" = 50;
      "vm.dirty_background_ratio" = 5;
      "vm.dirty_ratio" = 10;
    };

    # 5. Agents invité pour intégration SPICE / QEMU
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;

    # 6. Maintenance automatique du store Nix
    nix.settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    # 7. Paquets de base essentiels
    environment.systemPackages = with pkgs; [
      vim
      wget
      curl
      git
      htop
      jq
      file
      tree
    ];
  };
}

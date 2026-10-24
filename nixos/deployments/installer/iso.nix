{ nixpkgs, system, targetSystem ? null, ... }:

nixpkgs.lib.nixosSystem {
  inherit system;
  modules = [
    "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
    ({ pkgs, lib, ... }: {
      # Compression zstd sur l'image squashfs
      isoImage.squashfsCompression = "zstd";

      # Si une configuration cible est fournie, intégrer sa closure dans l'ISO pour installation offline
      system.extraDependencies = lib.optionals (targetSystem != null) [
        targetSystem.config.system.build.toplevel
      ];

      networking.wireless.enable = lib.mkForce false;
      networking.networkmanager.enable = true;

      environment.systemPackages = with pkgs; [
        git
        rsync
        cryptsetup
        parted
        btrfs-progs
      ];
    })
  ];
}

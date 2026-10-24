{ config, pkgs, lib, ... }:

let
  hostCfg = config.platform.system.virtualisation;
  exchangeCfg = config.platform.system.shared-exchange;
in
{
  config = lib.mkMerge [
    (lib.mkIf (hostCfg.enable || hostCfg.enabled) {
      virtualisation = {
        libvirtd = {
          enable = true;
          onShutdown = "shutdown";
        };
        spiceUSBRedirection.enable = true;
      };

      environment.systemPackages = with pkgs; [
        libvirt
        virt-manager
        virt-viewer
        qemu_kvm
        virtiofsd
        spice
        spice-gtk
        spice-protocol
      ];

      services.spice-vdagentd.enable = true;
    })

    (lib.mkIf (exchangeCfg.enable || exchangeCfg.enabled) {
      systemd.tmpfiles.rules = [
        "d ${exchangeCfg.mountPoint} 0770 root users - -"
      ];

      fileSystems."${exchangeCfg.mountPoint}" = {
        device = exchangeCfg.tag;
        fsType = "virtiofs";
        options = [
          "rw"
          "noexec"               # Interdiction stricte d'exécuter des binaires ou scripts
          "nosuid"               # Ignorer les bits SUID/SGID pour prévenir l'escalade de privilèges
          "nodev"                # Interdire les fichiers de périphériques
          "relatime"
          "nofail"               # Évite de bloquer le boot si non configuré
          "noauto"               # Ne pas monter au boot si absent
          "x-systemd.automount"  # Montage à la demande lors du premier accès
        ];
        neededForBoot = false;
      };
    })
  ];
}

{ config, lib, pkgs, ... }:

let
  cfg = config.platform.system.sysupdate;
in
{
  options.platform.system.sysupdate = {
    enable = lib.mkEnableOption "Activation des mises à jour atomiques A/B par systemd-sysupdate et UKI";

    sourceUrl = lib.mkOption {
      type = lib.types.str;
      default = "https://releases.local/uki/";
      description = "URL HTTP(S) hébergeant les images de noyau unifiées (UKI).";
    };

    imagePattern = lib.mkOption {
      type = lib.types.str;
      default = "workstation_@v.efi";
      description = "Motif de nommage des fichiers UKI.";
    };
  };

  config = lib.mkIf cfg.enable {
    # 1. Chargeur de démarrage systemd-boot
    boot.loader.systemd-boot = {
      enable = true;
      configurationLimit = 5;
    };
    boot.loader.efi.canTouchEfiVariables = true;

    # 2. Définition déclarative du transfert sysupdate
    environment.etc."sysupdate.d/10-nixos.conf".text = ''
      [Transfer]
      ProtectSystem=yes

      [Source]
      Type=url-file
      Path=${cfg.sourceUrl}
      TypeMatch=${cfg.imagePattern}

      [Target]
      Type=regular-file
      Path=/boot/EFI/Linux
      PathMode=0444
      Name=${cfg.imagePattern}
      RegisterType=efi
    '';

    # 3. Service et Timer de mise à jour automatique
    systemd.services.systemd-sysupdate = {
      description = "Mises à jour atomiques du système via systemd-sysupdate";
      documentation = [ "man:systemd-sysupdate(8)" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemd-sysupdate update";
        DynamicUser = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        ReadWritePaths = [ "/boot/EFI/Linux" ];
        CapabilityBoundingSet = [ "CAP_SYS_ADMIN" ];
      };
    };

    systemd.timers.systemd-sysupdate = {
      description = "Timer pour les mises à jour automatiques du système";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "15m";
        OnCalendar = "00/6:00:00";
        Persistent = true;
        RandomizedDelaySec = "30m";
      };
    };
  };
}

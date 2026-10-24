{ config, lib, ... }:

let
  hostCfg = config.platform.system.virtualisation;
  exchangeCfg = config.platform.system.shared-exchange;
in
{
  options.platform.system.virtualisation = {
    enable = lib.mkEnableOption "Activation de la virtualisation hôte KVM / Libvirt";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = hostCfg.enable;
      description = "Alias de compatibilité pour enable.";
    };
  };

  options.platform.system.shared-exchange = {
    enable = lib.mkEnableOption "Activation du partage d'échange sécurisé hôte-invité via VirtIO-FS";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = exchangeCfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    mountPoint = lib.mkOption {
      type = lib.types.str;
      default = "/exchange";
      description = "Point de montage dans la machine invitée.";
    };

    tag = lib.mkOption {
      type = lib.types.str;
      default = "exchange";
      description = "Identifiant (tag de partage VirtIO-FS) configuré sur l'hyperviseur.";
    };
  };

  # Alias de compatibilité services.*
  options.services.virtualisation-host = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = hostCfg.enable;
      description = "Alias de compatibilité.";
    };
    enabled = lib.mkOption {
      type = lib.types.bool;
      default = hostCfg.enable;
      description = "Alias de compatibilité.";
    };
  };

  options.services.shared-exchange = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = exchangeCfg.enable;
      description = "Alias de compatibilité.";
    };
    enabled = lib.mkOption {
      type = lib.types.bool;
      default = exchangeCfg.enable;
      description = "Alias de compatibilité.";
    };
    mountPoint = lib.mkOption {
      type = lib.types.str;
      default = "/exchange";
      description = "Alias de compatibilité.";
    };
    tag = lib.mkOption {
      type = lib.types.str;
      default = "exchange";
      description = "Alias de compatibilité.";
    };
  };

  imports = [
    ./config.nix
  ];
}

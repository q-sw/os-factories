{ config, lib, ... }:

let
  cfg = config.platform.system.network;
in
{
  options.platform.system.network = {
    enable = lib.mkEnableOption "Activation de la configuration réseau durcie et journalisation pare-feu";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    dnsmasq = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Activation d'un résolveur DNS local dnsmasq anti-fuites.";
    };
  };

  # Alias de compatibilité services.network
  options.services.network = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité.";
    };
    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité.";
    };
  };

  imports = [
    ./config.nix
  ];
}

{ config, lib, ... }:

let
  cfg = config.platform.system.podman;
in
{
  options.platform.system.podman = {
    enable = lib.mkEnableOption "Activation de Podman avec compatibilité Docker";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };
  };

  # Alias de compatibilité services.podman
  options.services.podman = {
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

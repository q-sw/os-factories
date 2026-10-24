{ config, lib, ... }:

let
  cfg = config.platform.system.common-base;
in
{
  options.platform.system.common-base = {
    enable = lib.mkEnableOption "Activation du socle système commun (optimisations VirtIO, Pipewire, GC Nix, Udev)";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };
  };

  # Alias de compatibilité services.common-base
  options.services.common-base = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité vers platform.system.common-base.enable.";
    };
    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité vers platform.system.common-base.enable.";
    };
  };

  imports = [
    ./config.nix
  ];
}

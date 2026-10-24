{ config, lib, ... }:

let
  cfg = config.platform.system.gui;
in
{
  options.platform.system.gui = {
    enable = lib.mkEnableOption "Activation de l'environnement graphique GNOME / Wayland durci";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };
  };

  # Alias de compatibilité services.gui
  options.services.gui = {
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

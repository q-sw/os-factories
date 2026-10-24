{ config, lib, ... }:

let
  cfg = config.platform.system.sysupdate;
in
{
  options.platform.system.sysupdate = {
    enable = lib.mkEnableOption "Activation des mises à jour atomiques A/B via systemd-sysupdate et UKI signés";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    serverUrl = lib.mkOption {
      type = lib.types.str;
      default = "https://update.internal.local";
      description = "URL du dépôt hébergeant les composants de mise à jour UKI et sysext.";
    };

    ukiPattern = lib.mkOption {
      type = lib.types.str;
      default = "workstation_@v.efi";
      description = "Motif de nommage pour la détection et le téléchargement des images UKI.";
    };
  };

  imports = [
    ./config.nix
  ];
}

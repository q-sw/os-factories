{ config, lib, ... }:

let
  cfg = config.platform.system.disko;
in
{
  options.platform.system.disko = {
    enable = lib.mkEnableOption "Activation du partitionnement déclaratif LVM sur LUKS via Disko";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    device = lib.mkOption {
      type = lib.types.str;
      default = "/dev/sda";
      description = "Périphérique disque cible pour le partitionnement.";
    };

    imageSize = lib.mkOption {
      type = lib.types.str;
      default = "100G";
      description = "Taille de l'image de disque virtuel pour les tests sous QEMU.";
    };
  };

  imports = [
    ./config.nix
  ];
}

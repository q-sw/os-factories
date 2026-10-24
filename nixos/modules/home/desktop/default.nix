{ lib, ... }:

{
  options.platform.home.desktop = {
    enable = lib.mkEnableOption "Activation de l'environnement de bureau graphique";

    flavor = lib.mkOption {
      type = lib.types.enum [ "gnome" "sway" "none" ];
      default = "gnome";
      description = "Gestionnaire de fenêtres / environnement de bureau.";
    };

    firefox = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configurer un profil Firefox durci avec uBlock Origin.";
    };
  };

  imports = [
    ./gnome.nix
    ./sway.nix
    ./firefox.nix
  ];
}

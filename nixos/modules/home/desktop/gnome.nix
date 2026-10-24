{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.desktop;
in
{
  config = lib.mkIf (cfg.enable && cfg.flavor == "gnome") {
    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        enable-hot-corners = false;
      };

      "org/gnome/shell" = {
        favorite-apps = [
          "ghostty.desktop"
          "firefox.desktop"
          "org.gnome.Nautilus.desktop"
        ];
      };

      "org/gnome/desktop/wm/keybindings" = {
        close = [ "<Super>q" ];
        minimize = [ ];
      };
    };

    home.packages = with pkgs; [
      gnome-tweaks
    ];
  };
}

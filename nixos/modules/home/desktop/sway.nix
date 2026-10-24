{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.desktop;
in
{
  config = lib.mkIf (cfg.enable && cfg.flavor == "sway") {
    wayland.windowManager.sway = {
      enable = true;
      config = {
        modifier = "Mod1"; # Alt
        terminal = "ghostty";
        menu = "${pkgs.wofi}/bin/wofi --show drun";

        bars = [
          { command = "${pkgs.waybar}/bin/waybar"; }
        ];

        keybindings = {
          "Alt+Return" = "exec ghostty";
          "Alt+q" = "kill";
          "Alt+d" = "exec ${pkgs.wofi}/bin/wofi --show drun";
          "Alt+Shift+s" = "exec ${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" - | ${pkgs.wl-clipboard}/bin/wl-copy";
        };
      };
    };

    programs.waybar = {
      enable = true;
      settings = {
        mainBar = {
          layer = "top";
          position = "top";
          height = 30;
          modules-left = [ "sway/workspaces" "sway/mode" ];
          modules-center = [ "clock" ];
          modules-right = [ "network" "cpu" "memory" "pulseaudio" ];
          clock = { format = "{:%H:%M - %d/%m/%Y}"; };
          cpu = { format = "CPU: {usage}%"; };
          memory = { format = "RAM: {}%"; };
        };
      };
    };

    home.packages = with pkgs; [
      wofi
      grim
      slurp
      wl-clipboard
      mako
    ];
  };
}

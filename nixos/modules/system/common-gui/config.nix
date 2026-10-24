{ config, lib, pkgs, ... }:

let
  cfg = config.platform.system.gui;
in
{
  config = lib.mkIf cfg.enable {
    services = {
      xserver = {
        enable = true;
        videoDrivers = [ "modesetting" ];
        xkb = {
          layout = "us";
          variant = "";
        };
      };

      displayManager = {
        defaultSession = "gnome";
        gdm = {
          enable = true;
          settings = {
            "org/gnome/login-screen" = {
              disable-user-list = true;
            };
          };
        };
      };

      desktopManager.gnome.enable = true;

      gnome = {
        core-apps.enable = true;
        core-developer-tools.enable = false;
        games.enable = false;
      };

      spice-vdagentd.enable = true;
      qemuGuest.enable = true;
    };

    environment.systemPackages = with pkgs; [
      spice-vdagent
      wl-clipboard
      xclip
    ];

    security.polkit.enable = true;
    security.rtkit.enable = true;
  };
}

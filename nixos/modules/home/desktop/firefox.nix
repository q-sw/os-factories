{ config, lib, ... }:

let
  cfg = config.platform.home.desktop;
in
{
  config = lib.mkIf (cfg.enable && cfg.firefox) {
    # Socle durci (télémétrie, studies, Pocket, HTTPS-Only, uBlock Origin) via system-hardening
    hardening.home.firefox.enable = true;

    programs.firefox.profiles.default = {
      id = 0;
      name = "default";
      isDefault = true;
      settings = {
        "browser.aboutwelcome.enabled" = false;
        "browser.shell.checkDefaultBrowser" = false;
        "signon.rememberSignons" = false;
      };
    };
  };
}

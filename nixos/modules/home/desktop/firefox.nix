{ config, lib, ... }:

let
  cfg = config.platform.home.desktop;
in
{
  config = lib.mkIf (cfg.enable && cfg.firefox) {
    programs.firefox = {
      enable = true;
      policies = {
        DisableTelemetry = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        ExtensionSettings = {
          # uBlock Origin
          "uBlock0@raymondhill.net" = {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
            installation_mode = "force_installed";
          };
        };
      };
      profiles.default = {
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
  };
}

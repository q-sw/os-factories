{ config, lib, pkgs, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.apparmor) {
    security.apparmor = {
      enable = true;
      packages = [ pkgs.apparmor-profiles ];
      killUnconfinedConfinables = false;
    };
  };
}

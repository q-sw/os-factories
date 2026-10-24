{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.apparmor) {
    # Activation du Mandatory Access Control (BP-028 R37, R45)
    security.apparmor = {
      enable = true;
      killUnconfinedConfinables = true;
    };
  };
}

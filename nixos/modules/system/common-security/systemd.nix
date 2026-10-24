{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    # Durcissements Systemd (CIS 1.5.1 / ANSSI BP-028)
    systemd.enableEmergencyMode = false; # sulogin requis pour le mode secours
    systemd.coredump.enable = false;
  };
}

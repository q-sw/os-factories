{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.usbguard) {
    services.usbguard = {
      enable = true;
      IPCAllowedUsers = [ "root" "sre" ];
      presentDevicePolicy = "apply-policy";
      implicitPolicyTarget = "block";
    };
  };
}

{ config, lib, pkgs, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.usbguard) {
    # Protection contre les attaques physiques BadUSB (BP-028 R14, R80)
    services.usbguard = {
      enable = true;
      dbus.enable = true;
      implicitPolicyTarget = "block";
      presentDevicePolicy = "keep";
    };

    environment.systemPackages = with pkgs; [
      usbguard
    ];
  };
}

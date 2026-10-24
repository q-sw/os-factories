{ config, pkgs, lib, ... }:

let
  cfg = config.platform.system.ssh;
in
{
  config = lib.mkIf cfg.enable {
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = cfg.permitRootLogin;
        PasswordAuthentication = cfg.passwordAuthentication;
        X11Forwarding = false;
        KbdInteractiveAuthentication = false;
      };
    };

    # Whitelist PKCS11 pour agent SSH avec cartes à puce / YubiKeys physiques
    programs.ssh = {
      agentPKCS11Whitelist = "${pkgs.opensc}/lib/opensc-pkcs11.so";
    };
  };
}

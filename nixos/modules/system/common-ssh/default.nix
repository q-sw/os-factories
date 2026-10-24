{ config, lib, ... }:

let
  cfg = config.platform.system.ssh;
in
{
  options.platform.system.ssh = {
    enable = lib.mkEnableOption "Activation du service SSH durci avec support Smartcard / YubiKey (PKCS11)";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    permitRootLogin = lib.mkOption {
      type = lib.types.enum [ "yes" "prohibit-password" "no" ];
      default = "prohibit-password";
      description = "Autorisation de connexion root par SSH.";
    };

    passwordAuthentication = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Authentification par mot de passe SSH.";
    };
  };

  # Alias de compatibilité services.ssh
  options.services.ssh = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité.";
    };
    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité.";
    };
  };

  imports = [
    ./config.nix
  ];
}

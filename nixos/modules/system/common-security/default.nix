{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  options.platform.security = {
    enable = lib.mkEnableOption "Activation du profil global de durcissement de sécurité ANSSI BP-028";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    audit = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activation de l'audit système via auditd avec règles ANSSI / CIS.";
    };

    apparmor = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activation du contrôle d'accès obligatoire (MAC) AppArmor.";
    };

    usbguard = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Filtrage et blocage des périphériques USB non autorisés.";
    };

    sops = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Gestion déclarative des secrets via sops-nix et la clé d'hôte SSH.";
    };

    kernelLockdown = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activation du mode kernel lockdown (intégrité du noyau).";
    };

    hidePid = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Restriction de la visibilité des processus dans /proc (hidepid=2).";
    };
  };

  # Alias de compatibilité services.security
  options.services.security = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité vers platform.security.enable.";
    };
    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité vers platform.security.enable.";
    };
  };

  imports = [
    ./config.nix
  ];
}

{ lib, ... }:

{
  options.platform.security = {
    enable = lib.mkEnableOption "Activation du socle de durcissement ANSSI BP-028 & CIS";

    hardenedKernel = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Activer la compilation avec linuxPackages_hardened au lieu du noyau standard.";
    };

    apparmor = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activer le contrôle d'accès obligatoire (MAC) via AppArmor en mode enforce.";
    };

    audit = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activer le démon auditd et les règles d'audit d'appels système sensibles.";
    };

    usbguard = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Activer USBGuard pour bloquer les périphériques USB inconnus par défaut.";
    };

    lockdown = lib.mkOption {
      type = lib.types.enum [ "none" "integrity" "confidentiality" ];
      default = "confidentiality";
      description = "Niveau de confinement du noyau Linux (Kernel Lockdown).";
    };
  };
}

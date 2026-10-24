{ config, lib, pkgs, ... }:

{
  system.stateVersion = "26.05";

  # 1. Activation de la virtualisation légère MicroVM
  platform.system.microvm = {
    enable = true;
    vcpu = 2;
    ram = 2048;
    hypervisor = "qemu";
    hostWorkspacePath = "/home/sre/workspaces/template-dev";
  };

  # 2. Racine éphémère et persistance
  platform.system.impermanence = {
    enable = true;
    persistentPath = "/persistent";
    directories = [
      "/var/log"
      "/var/lib/systemd"
      "/var/lib/nixos"
      "/var/lib/containers"
    ];
  };

  # 3. Sécurité ANSSI
  platform.security = {
    enable = true;
    apparmor = true;
    audit = true;
    usbguard = false;
  };

  # 4. Accès SSH pour le dev local
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "yes";
      PasswordAuthentication = false;
    };
  };

  # 5. Utilisateur de développement
  users.users.dev = {
    isNormalUser = true;
    description = "Developer";
    extraGroups = [ "wheel" ];
  };

  systemd.tmpfiles.rules = [
    "d /persistent/secrets 0700 root root - -"
    "d /root/.ssh 0700 root root - -"
    "L+ /root/.ssh/authorized_keys - - - - /workspace/authorized_keys"
  ];
}

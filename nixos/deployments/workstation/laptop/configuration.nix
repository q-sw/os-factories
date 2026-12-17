{ config, lib, pkgs, ... }:

{
  system.stateVersion = "26.05";

  # 1. Activation du durcissement central (github:q-sw/system-hardening) et des modules OS Factory
  hardening = {
    kernel.lockdown = true;
    auditd.profile = "full";
    usbguard.enable = false; # Désactivé par défaut, activable selon besoin matériel
  };

  platform.system.disko = {
    enable = true;
    device = "/dev/sda";
  };

  platform.system.sysupdate = {
    enable = false; # Activable en production avec un serveur UKI
  };

  # 2. Paramètres de boot et noyau
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  # 3. Paramètres de localisation
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # 4. Configuration réseau et pont virtuel pour MicroVMs
  networking = {
    hostName = "workstation-sre";
    networkmanager.enable = true;
    networkmanager.unmanaged = [ "br0" "tap-*" ];
    firewall.trustedInterfaces = [ "br0" ];
    bridges.br0.interfaces = [ ];
    interfaces.br0.ipv4.addresses = [
      {
        address = "172.16.100.1";
        prefixLength = 24;
      }
    ];
  };

  # 5. Environnement graphique (GNOME Wayland)
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # 6. Virtualisation locale KVM / Libvirt pour MicroVMs
  virtualisation = {
    libvirtd.enable = true;
    podman.enable = true;
  };

  # 7. Utilisateur SRE
  users.users.sre = {
    isNormalUser = true;
    description = "SRE Engineer";
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "kvm" ];
    initialPassword = "sre";
    linger = true;
  };

  # 8. Paquets système essentiels
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    git
    virt-manager
  ];
}

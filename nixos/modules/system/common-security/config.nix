{ ... }:

{
  imports = [
    ./apparmor.nix
    ./auditd.nix
    ./banner.nix
    ./boot.nix
    ./kernel.nix
    ./privileges.nix
    ./sops.nix
    ./sudo.nix
    ./sysctl.nix
    ./systemd.nix
    ./usbguard.nix
  ];
}

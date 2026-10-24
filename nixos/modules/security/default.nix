{ ... }:

{
  imports = [
    ./options.nix
    ./kernel.nix
    ./sysctl.nix
    ./audit.nix
    ./apparmor.nix
    ./usbguard.nix
    ./privileges.nix
  ];
}

{ pkgs, ... }:

{
  sre-personalize-luks = pkgs.callPackage ./sre-personalize-luks { };
  sre-init-workstation = pkgs.callPackage ./sre-init-workstation { };
}

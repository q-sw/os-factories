{ pkgs, ... }:

let
  commonPackages = with pkgs; [
    git
    gnumake
    pre-commit
    jq
    coreutils
  ];
in
{
  inherit commonPackages;
}

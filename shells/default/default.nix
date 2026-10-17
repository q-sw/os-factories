{ pkgs, ... }:
pkgs.mkShell {
  name = "default-os-factories";
  packages = with pkgs; [
    git
    gnumake
    nixfmt
    nix-tree
    pre-commit
    statix
    openssl
    openscap
  ];
}

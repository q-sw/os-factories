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
    mkosi
    qemu
    OVMF.fd
    mtools
    kmod
    cpio
    python3
  ];

  shellHook = ''
    export OVMF_PATH="${pkgs.OVMF.fd}/FV/OVMF.fd"
  '';
}

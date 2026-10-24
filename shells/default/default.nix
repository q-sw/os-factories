{ pkgs, ... }:

let
  common = import ../common { inherit pkgs; };
in
pkgs.mkShell {
  name = "os-factories-full";

  packages = common.commonPackages ++ (with pkgs; [
    # Outils NixOS
    nixfmt
    statix
    deadnix
    nix-tree
    nvd
    nix-output-monitor
    cryptsetup

    # Outils mkosi & émulation
    mkosi
    mtools
    kmod
    cpio
    python3
    openssl
    sbsigntool
    openscap
    qemu
    OVMF.fd
  ]);

  shellHook = ''
    export OVMF_PATH="${pkgs.OVMF.fd}/FV/OVMF.fd"
    echo "========================================================================"
    echo "🚀 Environnement Complet OS Factory (mkosi + nixos)"
    echo "   - Pour un chargement plus rapide :"
    echo "       * nix develop .#nixos (développement & modules NixOS)"
    echo "       * nix develop .#mkosi (construction d'images Debian/Ubuntu)"
    echo "========================================================================"
  '';
}

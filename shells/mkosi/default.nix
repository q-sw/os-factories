{ pkgs, ... }:

let
  common = import ../common { inherit pkgs; };
in
pkgs.mkShell {
  name = "os-factories-mkosi";

  packages = common.commonPackages ++ (with pkgs; [
    # Moteur de génération d'images immuables
    mkosi
    mtools
    kmod
    cpio
    python3

    # Cryptographie et signature Secure Boot
    openssl
    sbsigntool
    openscap

    # Émulation QEMU et firmware UEFI
    qemu
    OVMF.fd
  ]);

  shellHook = ''
    export OVMF_PATH="${pkgs.OVMF.fd}/FV/OVMF.fd"
    echo "========================================================================"
    echo "📦 Environnement de Build d'Images mkosi (Debian / Ubuntu)"
    echo "   - Cibles utiles : make build-ubuntu-workload-i, make run-ubuntu-workload-i"
    echo "   - Firmware UEFI : $OVMF_PATH"
    echo "========================================================================"
  '';
}

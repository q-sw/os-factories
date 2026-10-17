{ pkgs, ... }:
pkgs.dockerTools.buildLayeredImage {
  name = "mkosi-builder";
  tag = "latest";
  contents = with pkgs; [
    bashInteractive
    coreutils
    mkosi
    gnumake
    debootstrap
    qemu
    systemdUkify
    systemd
    mtools
    kmod
    cpio
    OVMF.fd
    openssl
    openscap
  ];
  extraCommands = ''
    mkdir -p opt
    mkdir -p -m 1777 tmp
  '';
  config = {
    WorkingDir = "/opt";
    Env = [
      "PATH=/bin"
    ];
    Cmd = [ "${pkgs.bashInteractive}/bin/bash" ];
  };
}

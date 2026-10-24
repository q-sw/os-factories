{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.srePackages) {
    home.packages = with pkgs; [
      ansible
      cilium-cli
      dnsutils
      fzf
      gh
      gnumake
      go
      htop
      jq
      kind
      kubectl
      kubectx
      kubernetes-helm
      lazygit
      nixd
      nixpkgs-fmt
      podman
      python3
      ripgrep
      terraform
      tree
      unzip
      wl-clipboard
      xclip
    ];
  };
}

{ config, pkgs, lib, ... }:

let
  cfg = config.platform.system.podman;
in
{
  config = lib.mkIf cfg.enable {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;
    };

    environment.systemPackages = with pkgs; [
      podman-compose
    ];
  };
}

{ config, lib, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.direnv or false) {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}

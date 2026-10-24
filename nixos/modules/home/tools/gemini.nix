{ config, pkgs, lib, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.gemini or false) {
    home.file.".gemini/GEMINI.md".source = ./gemini/GEMINI.md;
  };
}

{ config, lib, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.git) {
    programs.git = {
      enable = true;
      settings = {
        core = {
          autocrlf = "input";
          compression = 9;
          whitespace = "error";
        };
        init.defaultBranch = "main";
        diff = {
          renames = "copies";
          interHunkContext = 10;
        };
        push = {
          autoSetupRemote = true;
          default = "current";
          followTags = true;
        };
        pull.rebase = true;
        color.ui = "auto";
      };
    };
  };
}

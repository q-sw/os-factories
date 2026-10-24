{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.tmux) {
    programs.tmux = {
      enable = true;
      baseIndex = 1;
      clock24 = true;
      shortcut = "a";
      resizeAmount = 5;
      extraConfig = ''
        unbind %
        bind _ split-window -h
        unbind '"'
        bind - split-window -v
        set -g mouse on
        set -ga terminal-overrides ",xterm-256color:Tc"
        set-option -g status-position top
        set-window-option -g mode-keys vi
        set -sg escape-time 10
      '';
      plugins = with pkgs.tmuxPlugins; [ vim-tmux-navigator ];
    };
  };
}

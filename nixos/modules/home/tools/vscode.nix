{ config, pkgs, lib, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.vscode or false) {
    programs.vscode = {
      enable = true;
      package = pkgs.vscode.override {
        commandLineArgs = [ "--password-store=basic" ];
      };
      extensions = with pkgs.vscode-extensions; [
        yzhang.markdown-all-in-one
        bierner.markdown-mermaid
        redhat.vscode-yaml
        asvetliakov.vscode-neovim
        ms-vscode.makefile-tools
        ms-vscode.cmake-tools
        mads-hartmann.bash-ide-vscode
        foxundermoon.shell-format
        alefragnani.project-manager
        github.github-vscode-theme
        eamodio.gitlens
        christian-kohler.path-intellisense
        ms-kubernetes-tools.vscode-kubernetes-tools
        hashicorp.terraform
        ms-azuretools.vscode-docker
        redhat.ansible
        ms-python.python
        ms-python.vscode-pylance
        ms-python.black-formatter
        golang.go
        jnoortheen.nix-ide
        ms-vscode-remote.remote-ssh
      ];

      userSettings = {
        "editor.rulers" = [ 80 ];
        "editor.fontSize" = 12;
        "editor.fontFamily" = "'Fira Code', 'Droid Sans Mono', 'monospace', monospace";
        "editor.fontLigatures" = true;
        "editor.minimap.enabled" = false;
        "editor.tabSize" = 2;
        "editor.insertSpaces" = true;
        "files.trimTrailingWhitespace" = true;
        "files.insertFinalNewline" = true;
        "window.autoDetectColorScheme" = true;
        "workbench.colorTheme" = "GitHub Dark Dimmed";
        "editor.formatOnSave" = true;
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nixd";
      };
    };
  };
}

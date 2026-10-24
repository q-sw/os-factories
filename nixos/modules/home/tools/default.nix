{ lib, ... }:

{
  options.platform.home.tools = {
    enable = lib.mkEnableOption "Activation de la suite d'outils de développement SRE";

    bash = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configurer Bash avec Starship prompt et alias SRE.";
    };

    git = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configurer Git avec paramètres recommandés.";
    };

    tmux = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configurer Tmux avec navigation vim et barre de statut.";
    };

    ghostty = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configurer le terminal Ghostty.";
    };

    neovim = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Configurer Neovim avec LSP et complétion Lua.";
    };

    vscode = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Installer et configurer VSCode avec extensions SRE.";
    };

    direnv = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Activer direnv et nix-direnv.";
    };

    gemini = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Déployer la configuration de contexte SRE Gemini (GEMINI.md).";
    };

    antigravity = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Installer l'outil CLI Antigravity (agy).";
    };

    srePackages = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Installer la panoplie d'outils CLI SRE (kubectl, terraform, go, python, etc.).";
    };
  };

  imports = [
    ./bash.nix
    ./git.nix
    ./tmux.nix
    ./ghostty.nix
    ./neovim.nix
    ./vscode.nix
    ./direnv.nix
    ./gemini.nix
    ./antigravity.nix
    ./packages.nix
  ];
}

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
    ./antigravity.nix
    ./packages.nix
  ];
}

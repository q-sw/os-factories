{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.tools;
in
{
  config = lib.mkIf (cfg.enable && cfg.bash) {
    programs.starship = {
      enable = true;
      enableBashIntegration = true;
      settings = {
        format = ''
          $kubernetes$nix_shell$directory$git_branch$git_status
          $character
        '';
        kubernetes = {
          disabled = false;
          format = "on [󱄄 $context>($namespace)]($style) ";
          style = "cyan bold";
        };
        nix_shell = {
          symbol = "❄️ ";
          format = "via [$symbol$state( \\($name\\))]($style) ";
        };
        git_branch = {
          symbol = " ";
          style = "purple bold";
        };
        directory = {
          style = "blue bold";
          truncate_to_repo = true;
        };
      };
    };

    programs.fzf = {
      enable = true;
      enableBashIntegration = true;
    };

    programs.bash = {
      enable = true;
      enableCompletion = true;
      shellAliases = {
        c = "clear";
        v = "nvim";
        ll = "ls -lathr";
        ls = "ls --color=auto";
        grep = "grep --color=auto";
        gs = "git status";
        gc = "git commit -m";
        k = "kubectl";
        kc = "kubectx";
        kn = "kubens";
        tfi = "terraform init";
        tfp = "terraform plan";
        tfa = "terraform apply";
      };

      initExtra = ''
        # Fonctions de gestion des MicroVMs
        vm-start() {
          local name="''${1:-template-dev}"
          echo "🟢 Démarrage de la MicroVM '$name'..."
          systemctl --user start "microvm@$name.service"
        }

        vm-stop() {
          local name="''${1:-template-dev}"
          echo "🔴 Arrêt de la MicroVM '$name'..."
          systemctl --user stop "microvm@$name.service"
        }

        vm-logs() {
          local name="''${1:-template-dev}"
          journalctl --user -u "microvm@$name.service" -f
        }
      '';
    };
  };
}

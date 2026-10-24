{ config, lib, ... }:

let
  cfg = config.platform.system.wireguard;
in
{
  options.platform.system.wireguard = {
    enable = lib.mkEnableOption "Activation du tunnel VPN WireGuard déclaratif";

    enabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité pour enable.";
    };

    ips = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Adresses IP de la machine au sein du VPN WireGuard.";
    };

    privateKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Chemin absolu vers le fichier contenant la clé privée WireGuard.";
    };

    peers = lib.mkOption {
      type = lib.types.listOf (lib.types.submodule {
        options = {
          publicKey = lib.mkOption {
            type = lib.types.str;
            description = "Clé publique du serveur VPN distant.";
          };
          allowedIPs = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ "0.0.0.0/0" ];
            description = "Sous-réseaux IP routés à travers ce VPN.";
          };
          endpoint = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "Adresse IP/domaine et port du serveur VPN distant.";
          };
          persistentKeepalive = lib.mkOption {
            type = lib.types.int;
            default = 25;
            description = "Intervalle de keepalive en secondes pour maintenir les connexions NAT.";
          };
        };
      });
      default = [ ];
      description = "Liste des pairs VPN distants.";
    };
  };

  # Alias de compatibilité platform.wireguard
  options.platform.wireguard = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable;
      description = "Alias de compatibilité.";
    };
    ips = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = cfg.ips;
      description = "Alias de compatibilité.";
    };
    privateKeyFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = cfg.privateKeyFile;
      description = "Alias de compatibilité.";
    };
  };

  imports = [
    ./config.nix
  ];
}

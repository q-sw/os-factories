{ config, lib, options, ... }:

let
  cfg = config.platform.system.impermanence;
  hasPersistence = options ? environment && options.environment ? persistence;
in
{
  options.platform.system.impermanence = {
    enable = lib.mkEnableOption "Activation de la racine volatile en RAM avec persistance explicite (Impermanence)";

    persistentPath = lib.mkOption {
      type = lib.types.str;
      default = "/persistent";
      description = "Point de montage où résident les données persistantes.";
    };

    volumeSize = lib.mkOption {
      type = lib.types.int;
      default = 10240; # 10 Go
      description = "Taille en Mo du volume persistant (utilisé pour les MicroVMs).";
    };

    volumeImageName = lib.mkOption {
      type = lib.types.str;
      default = "persistent.img";
      description = "Nom de l'image disque stockant les données sur l'hôte (MicroVM).";
    };

    directories = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "/var/log"
        "/var/lib/systemd"
        "/var/lib/nixos"
        "/var/lib/containers"
      ];
      description = "Dossiers système à persister.";
    };

    files = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "/etc/machine-id"
        "/etc/ssh/ssh_host_rsa_key"
        "/etc/ssh/ssh_host_rsa_key.pub"
        "/etc/ssh/ssh_host_ed25519_key"
        "/etc/ssh/ssh_host_ed25519_key.pub"
      ];
      description = "Fichiers individuels à persister.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      # Racine éphémère en RAM
      fileSystems."/" = {
        device = "tmpfs";
        fsType = "tmpfs";
        options = [ "relatime" "mode=755" ];
      };

      fileSystems."${cfg.persistentPath}".neededForBoot = true;
    }
    (lib.optionalAttrs (options ? microvm) {
      microvm.volumes = [
        {
          image = cfg.volumeImageName;
          mountPoint = cfg.persistentPath;
          size = cfg.volumeSize;
        }
      ];
    })
    (lib.optionalAttrs hasPersistence {
      environment.persistence."${cfg.persistentPath}" = {
        hideMounts = true;
        directories = cfg.directories;
        files = cfg.files;
      };
    })
  ]);
}

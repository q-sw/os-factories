{ config, lib, options, ... }:

let
  cfg = config.platform.system.impermanence;
  hasPersistence = options ? environment && options.environment ? persistence;
in
{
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

{ config, lib, pkgs, options, ... }:

let
  cfg = config.platform.system.disko;

  sre-personalize-luks = pkgs.callPackage ../../pkgs/sre-personalize-luks { };
  sre-init-workstation = pkgs.callPackage ../../pkgs/sre-init-workstation { };

  # Tailles des volumes logiques conformes aux recommandations CIS / ANSSI
  lvmSizes = {
    root = "70G";
    tmp = "2G";
    home = "10G";
    var = "5G";
    var_tmp = "1G";
    var_log = "5G";
    var_log_audit = "100%FREE";
  };
in
{
  options.platform.system.disko = {
    enable = lib.mkEnableOption "Activation du partitionnement déclaratif LVM sur LUKS via Disko";

    device = lib.mkOption {
      type = lib.types.str;
      default = "/dev/sda";
      description = "Périphérique disque cible pour le partitionnement.";
    };

    imageSize = lib.mkOption {
      type = lib.types.str;
      default = "100G";
      description = "Taille de l'image de disque virtuel pour les tests sous QEMU.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (options ? disko) (lib.mkIf cfg.enable {
      disko.devices = {
        disk.main = {
          type = "disk";
          device = cfg.device;
          imageSize = cfg.imageSize;
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                type = "EF00";
                size = "512M";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              luks = {
                size = "100%";
                content = {
                  type = "luks";
                  name = "crypted";
                  extraFormatArgs = [ "--pbkdf" "pbkdf2" ];
                  passwordFile = "${pkgs.writeText "luks-temp-key" "sre"}";
                  content = {
                    type = "lvm_pv";
                    vg = "pool";
                  };
                };
              };
            };
          };
        };
        lvm_vg.pool = {
          type = "lvm_vg";
          lvs = {
            root = {
              size = lvmSizes.root;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
            tmp = {
              size = lvmSizes.tmp;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/tmp";
                mountOptions = [ "nodev" "nosuid" "noexec" ];
              };
            };
            home = {
              size = lvmSizes.home;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/home";
                mountOptions = [ "nodev" "nosuid" ];
              };
            };
            var = {
              size = lvmSizes.var;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var";
                mountOptions = [ "nodev" "nosuid" ];
              };
            };
            var_tmp = {
              size = lvmSizes.var_tmp;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var/tmp";
                mountOptions = [ "nodev" "nosuid" "noexec" ];
              };
            };
            var_log = {
              size = lvmSizes.var_log;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var/log";
                mountOptions = [ "nodev" "nosuid" "noexec" ];
              };
            };
            var_log_audit = {
              size = lvmSizes.var_log_audit;
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/var/log/audit";
                mountOptions = [ "nodev" "nosuid" "noexec" ];
              };
            };
          };
        };
      };
    }))
    (lib.mkIf cfg.enable {
      environment.systemPackages = [
        sre-personalize-luks
        sre-init-workstation
        pkgs.cryptsetup
      ];

      security.sudo.extraRules = [
        {
          users = [ "sre" ];
          commands = [
            {
              command = "/run/current-system/sw/bin/sre-personalize-luks";
              options = [ "NOPASSWD" ];
            }
            {
              command = "${sre-personalize-luks}/bin/sre-personalize-luks";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];

      systemd.services.sre-luks-init = {
        description = "Initialiser le tag de premier boot pour la clé LUKS";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          if [ ! -f /var/lib/sre-luks-setup-completed ]; then
            touch /var/lib/sre-luks-setup-pending
            ${pkgs.shadow}/bin/passwd -e sre || true
          fi
        '';
      };

      # Demander le mot de passe LUKS interactivement à l'initrd sur machine physique
      boot.initrd.luks.devices."crypted".keyFile = lib.mkForce null;
    })
  ];
}

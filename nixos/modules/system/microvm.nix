{ config, lib, options, ... }:

let
  cfg = config.platform.system.microvm;
in
{
  options.platform.system.microvm = {
    enable = lib.mkEnableOption "Activation de l'exécution en MicroVM (microvm.nix)";

    vcpu = lib.mkOption {
      type = lib.types.int;
      default = 2;
      description = "Nombre de vCPUs alloués à la MicroVM.";
    };

    ram = lib.mkOption {
      type = lib.types.int;
      default = 2048;
      description = "Quantité de RAM en Mo allouée à la MicroVM.";
    };

    hypervisor = lib.mkOption {
      type = lib.types.enum [ "qemu" "cloud-hypervisor" "firecracker" "crosvm" ];
      default = "qemu";
      description = "Hyperviseur d'exécution de la MicroVM.";
    };

    shareWorkspace = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Partager ou non le répertoire workspace de l'hôte via VirtioFS/9p.";
    };

    hostWorkspacePath = lib.mkOption {
      type = lib.types.str;
      default = "/workspace";
      description = "Chemin absolu du dossier workspace sur l'hôte physique.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (options ? microvm) (lib.mkIf cfg.enable {
      microvm = {
        vcpu = cfg.vcpu;
        mem = cfg.ram;
        hypervisor = cfg.hypervisor;

        shares = lib.optionals cfg.shareWorkspace [
          {
            tag = "workspace";
            proto = "9p";
            source = cfg.hostWorkspacePath;
            mountPoint = "/workspace";
          }
        ];
      };
    }))
  ];
}

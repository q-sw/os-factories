{ config, lib, options, ... }:

let
  cfg = config.platform.system.microvm;
in
{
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

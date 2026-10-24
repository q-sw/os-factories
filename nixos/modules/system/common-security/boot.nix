{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    boot.blacklistedKernelModules = [
      "cramfs"
      "freevxfs"
      "jffs2"
      "hfs"
      "hfsplus"
      "udf"
      # Protocoles réseau non sécurisés (CIS 3.2 & 3.4 / ANSSI BP-028)
      "dccp"
      "sctp"
      "rds"
      "tipc"
      "atm"
      "can"
      # Périphériques non indispensables
      "firewire-core"
      "thunderbolt"
    ];

    # Empêche l'édition interactive au boot (CIS 1.4 / ANSSI BP-028)
    boot.loader.systemd-boot.editor = lib.mkDefault false;
  };
}

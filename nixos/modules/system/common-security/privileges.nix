{ config, lib, pkgs, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    # 1. Durcissement PAM et restrictions des core dumps (BP-028 R13)
    security.pam.loginLimits = [
      {
        domain = "*";
        item = "core";
        type = "hard";
        value = "0";
      }
    ];

    # 2. Expiration de session et verrouillage (BP-028 R32)
    services.logind.settings.Login = {
      IdleAction = "lock";
      IdleActionSec = "15min";
    };

    # 3. Nettoyage du répertoire temporaire et durcissement de /dev/shm
    boot.tmp.cleanOnBoot = true;
    boot.tmp.useTmpfs = true;
    fileSystems."/dev/shm" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [ "nosuid" "nodev" "noexec" ];
    };
  };
}

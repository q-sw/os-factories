{ config, lib, pkgs, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    # 1. Durcissement de Sudo (BP-028 R33, R39)
    security.sudo = {
      enable = true;
      execWheelOnly = true;
      extraConfig = ''
        Defaults use_pty
        Defaults log_host, log_year, log_output
        Defaults iolog_dir=/var/log/sudo-io
        Defaults timestamp_timeout=15
      '';
    };

    # 2. Expiration de session et verrouillage (BP-028 R32)
    services.logind.settings.Login = {
      IdleAction = "lock";
      IdleActionSec = "15min";
    };

    # 3. Désactivation des core dumps pour éviter les fuites de secrets (BP-028 R13)
    security.pam.loginLimits = [
      {
        domain = "*";
        item = "core";
        type = "hard";
        value = "0";
      }
    ];
    systemd.coredump.enable = false;
    systemd.enableEmergencyMode = false;

    # 4. Nettoyage du répertoire temporaire et protections shm
    boot.tmp.cleanOnBoot = true;
    boot.tmp.useTmpfs = true;
    fileSystems."/dev/shm" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [ "nosuid" "nodev" "noexec" ];
    };

    # 5. Bannières de sécurité légales
    environment.etc = {
      "issue".text = ''
        ========================================================================
        *                          ATTENTION !                                 *
        *  Ce systeme est reserve a un usage professionnel et aux personnes     *
        *  autorisees. Tout acces non autorise est strictement interdit.       *
        ========================================================================
      '';
      "issue.net".text = ''
        ========================================================================
        *  Systeme securise d'administration et de developpement (SRE/Platform) *
        ========================================================================
      '';
    };
  };
}

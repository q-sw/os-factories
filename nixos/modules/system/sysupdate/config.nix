{ config, lib, pkgs, ... }:

let
  cfg = config.platform.system.sysupdate;
in
{
  config = lib.mkIf cfg.enable {
    # 1. Activation du service natif systemd-sysupdate
    systemd.sysupdate = {
      enable = true;
    };

    # 2. Définition des cibles de mise à jour (Transfer Definition Files)
    environment.etc = {
      "sysupdate.d/10-kernel-uki.transfer".text = ''
        [Transfer]
        ProtectVersion=%v

        [Source]
        Type=url-file
        Path=${cfg.serverUrl}/uki/
        MatchPattern=${cfg.ukiPattern}

        [Target]
        Type=regular-file
        Path=/EFI/Linux
        MatchPattern=workstation_@v.efi
        Mode=0400
        Tries=3
      '';

      "sysupdate.d/20-sysext.transfer".text = ''
        [Transfer]
        ProtectVersion=%v

        [Source]
        Type=url-file
        Path=${cfg.serverUrl}/sysext/
        MatchPattern=system_@v.raw

        [Target]
        Type=regular-file
        Path=/var/lib/extensions
        MatchPattern=system_@v.raw
        Mode=0400
        Tries=3
      '';
    };

    # 3. Timer de vérification et mise à jour automatique
    systemd.timers.systemd-sysupdate = {
      description = "Vérification quotidienne des mises à jour UKI de l'OS Factory";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
        RandomizedDelaySec = "1h";
      };
    };
  };
}

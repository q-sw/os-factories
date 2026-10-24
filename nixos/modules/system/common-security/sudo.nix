{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    # Durcissement de Sudo (BP-028 R33, R39 / CIS 5.4.1.1)
    security.sudo = {
      enable = true;
      execWheelOnly = true;
      extraConfig = ''
        Defaults use_pty
        Defaults log_host, log_year, log_output
        Defaults iolog_dir=/var/log/sudo-io
        Defaults logfile="/var/log/sudo.log"
        Defaults timestamp_timeout=15
      '';
    };
  };
}

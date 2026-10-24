{ config, lib, pkgs, ... }:

let
  cfg = config.platform.system.network;
in
{
  config = lib.mkIf cfg.enable {
    # 1. Pare-feu système et journalisation des rejets (CIS 3.5 / ANSSI BP-028)
    networking.firewall = {
      enable = true;
      logRefusedPackets = true;
      logRefusedConnections = true;
      logRefusedUnicastsOnly = true;
    };

    # 2. Résolveur local dnsmasq (optionnel)
    services.dnsmasq = lib.mkIf cfg.dnsmasq {
      enable = true;
      resolveLocalQueries = false;
      settings = {
        listen-address = [
          "127.0.0.1"
          "::1"
        ];
        bind-interfaces = true;
        no-resolv = true;
        server = [
          "1.1.1.1"
          "8.8.8.8"
          "2606:4700:4700::1111"
          "2001:4860:4860::8888"
        ];
        cache-size = 0;
        log-queries = true;
        dnssec-check-unsigned = false;
      };
    };
  };
}

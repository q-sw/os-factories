{ config, lib, ... }:

let
  cfg = config.platform.system.wireguard;
in
{
  config = lib.mkIf cfg.enable {
    networking.wireguard.interfaces.wg0 = {
      ips = cfg.ips;
      privateKeyFile = cfg.privateKeyFile;

      peers = map
        (peer: {
          publicKey = peer.publicKey;
          allowedIPs = peer.allowedIPs;
          endpoint = peer.endpoint;
          persistentKeepalive = peer.persistentKeepalive;
        })
        cfg.peers;
    };
  };
}

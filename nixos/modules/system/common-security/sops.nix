{ config, pkgs, lib, options, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.sops) (lib.mkMerge [
    {
      # Outils CLI de gestion des secrets
      environment.systemPackages = with pkgs; [
        sops
        age
      ];
    }
    (lib.optionalAttrs (options ? sops) {
      sops = {
        # Déchiffrement automatique avec la clé SSH host ED25519 du système
        age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
        age.keyFile = "/var/lib/sops-nix/key.txt";
        age.generateKey = true;
      };
    })
  ]);
}

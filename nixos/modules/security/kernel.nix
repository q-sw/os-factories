{ config, lib, pkgs, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    # Noyau durci optionnel
    boot.kernelPackages = lib.mkIf cfg.hardenedKernel pkgs.linuxPackages_hardened;

    # Paramètres noyau de sécurité (ANSSI BP-028 & CIS)
    boot.kernelParams = [
      # Protection mémoire (BP-028 R8)
      "page_poison=1"
      "slub_debug=FZP"
      "slab_nomerge"
      "page_alloc.shuffle=1"

      # Atténuations CPU (BP-028 R8, R10)
      "pti=on"
      "spectre_v2=on"
      "spec_store_bypass_disable=on"
      "l1tf=full,force"
      "mds=full,nosmt"

      # Confinement et intégrité
      "vsyscall=none"
      "lockdown=${cfg.lockdown}"
      "random.trust_cpu=off"
    ];

    # Désactivation de l'éditeur interactif au boot pour empêcher l'accès console non authentifié (R5)
    boot.loader.systemd-boot.editor = false;

    # Liste noire des modules noyau obsolètes ou vecteurs d'attaque (BP-028 R10, R14)
    boot.blacklistedKernelModules = [
      # Protocoles exotiques / non sécurisés
      "dccp" "sctp" "rds" "tipc" "atm" "can" "ax25" "netrom" "rose"

      # Systèmes de fichiers obsolètes ou non requis
      "cramfs" "freevxfs" "jffs2" "hfs" "hfsplus" "udf" "adfs" "affs"
      "bfs" "befs" "erofs" "exofs" "f2fs" "minix" "nilfs2" "omfs" "qnx4" "qnx6"

      # Vecteurs d'accès mémoire DMA externes
      "firewire-core" "thunderbolt"
    ];
  };
}

{ config, lib, pkgs, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf cfg.enable {
    # 1. Sélection du noyau Linux LTS par défaut (durci via kernelParams et sysctl)
    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages;

    # 2. Paramètres de ligne de commande du noyau (BP-028 R08, R09, R11, R15)
    boot.kernelParams = [
      # Initialisation des pages et de la mémoire tas du kernel à zéro (mitigation use-after-free)
      "init_on_alloc=1"
      "init_on_free=1"

      # Protection contre les failles d'exécution spéculative (Spectre, Meltdown, MDS)
      "page_alloc.shuffle=1"
      "pti=on"
      "mitigations=auto,nosmt"

      # Validation stricte IOMMU
      "iommu=force"

      # Randomisation de la pile du noyau à chaque appel système
      "randomize_kstack_offset=on"

      # Désactivation de la ligne de commande et des interfaces de débogage kernel
      "slab_nomerge"
      "debugfs=off"
      "oops=panic"
    ] ++ lib.optionals cfg.kernelLockdown [
      # Mode Lockdown du kernel : empêche même root de modifier la mémoire du noyau
      "lockdown=confidentiality"
    ];
  };
}

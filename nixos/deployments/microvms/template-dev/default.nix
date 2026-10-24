{ inputs, system, ... }:

inputs.nixpkgs.lib.nixosSystem {
  inherit system;
  modules = [
    # Modules tiers
    inputs.microvm.nixosModules.microvm
    inputs.impermanence.nixosModules.impermanence

    # Modules de la plateforme OS Factory
    ../../../modules

    # Configuration de la MicroVM
    ./configuration.nix
  ];
  specialArgs = { inherit inputs; };
}

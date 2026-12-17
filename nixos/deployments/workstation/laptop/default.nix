{ inputs, system, ... }:

inputs.nixpkgs.lib.nixosSystem {
  inherit system;
  modules = [
    # Modules tiers
    inputs.disko.nixosModules.disko
    inputs.home-manager.nixosModules.home-manager
    inputs.impermanence.nixosModules.impermanence
    inputs.hardening.nixosModules.workstation

    # Modules de la plateforme OS Factory
    ../../../modules

    # Configuration de la machine
    ./hardware.nix
    ./configuration.nix

    # Configuration Home Manager pour l'utilisateur sre
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = { inherit inputs; };
        sharedModules = [ inputs.hardening.homeManagerModules.firefox ];
        users.sre = {
          imports = [
            ../../../modules/home
          ];
          platform.home.desktop = {
            enable = true;
            flavor = "gnome";
            firefox = true;
          };
          platform.home.tools = {
            enable = true;
            bash = true;
            git = true;
            tmux = true;
            ghostty = true;
            neovim = true;
            antigravity = true;
            srePackages = true;
          };
          home.stateVersion = "26.05";
        };
      };
      nixpkgs.config.allowUnfree = true;
    }
  ];
  specialArgs = { inherit inputs; };
}

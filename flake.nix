{
  description = "OS Factory (Ubuntu, Debian & NixOS Hardened)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    microvm = {
      url = "github:astro/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence.url = "github:nix-community/impermanence";

    hardening = {
      url = "github:q-sw/system-hardening/v0.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, disko, microvm, impermanence, hardening }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # Environnements de développement modulaires
      devShells.${system} = {
        default = import ./shells/default { inherit pkgs; };
        nixos = import ./shells/nixos { inherit pkgs; };
        mkosi = import ./shells/mkosi { inherit pkgs; };
      };

      # Modules de la plateforme NixOS réutilisables
      nixosModules = {
        platform = import ./nixos/modules;
      };

      # Bibliothèque de fonctions pures
      lib = import ./nixos/lib { inherit pkgs; };

      # Configurations NixOS
      nixosConfigurations = {
        # Poste physique SRE (Disko LUKS, ANSSI BP-028, GNOME)
        workstation = import ./nixos/deployments/workstation/laptop { inherit inputs system; };

        # Modèle de MicroVM de développement isolée
        template-dev = import ./nixos/deployments/microvms/template-dev { inherit inputs system; };

        # Image ISO d'installation autonome hors-ligne
        installer = import ./nixos/deployments/installer/iso.nix {
          inherit nixpkgs system;
          targetSystem = self.nixosConfigurations.workstation;
        };
      };

      # Packages exportés par le Flake
      packages.${system} = {
        # Image de build OCI pour mkosi
        mkosi-images = import ./images/mkosi { inherit pkgs; };

        # Lanceur QEMU interactif pour la Workstation avec Disko et LUKS
        workstation-vm = pkgs.callPackage ./nixos/pkgs/run-workstation-vm {
          inherit (pkgs) qemu OVMF;
          diskoImages = self.nixosConfigurations.workstation.config.system.build.diskoImages;
        };
      };
    };
}

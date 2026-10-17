{
  description = "Os Factories";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      #formatter.${system} = pkgs.nixfmt-rfc-style;
      devShells.${system}.default = import ./shells/default { inherit pkgs; };
      packages.${system} = {
        mkosi-images = import ./images/mkosi { inherit pkgs; };
      };
    };
}

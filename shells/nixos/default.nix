{ pkgs, ... }:

let
  common = import ../common { inherit pkgs; };
in
pkgs.mkShell {
  name = "os-factories-nixos";

  packages = common.commonPackages ++ (with pkgs; [
    # Analyse statique et formateurs
    nixfmt
    statix
    deadnix

    # Inspection du store et des closures
    nix-tree
    nvd
    nix-output-monitor

    # Outils d'inspection Disko et stockage chiffré
    cryptsetup
  ]);

  shellHook = ''
    echo "========================================================================"
    echo "❄️  Environnement de Développement NixOS (OS Factory)"
    echo "   - Cibles utiles : make eval-nixos-all, make build-nixos-workstation"
    echo "   - Formateur    : nixfmt"
    echo "   - Linter       : statix check"
    echo "========================================================================"
  '';
}

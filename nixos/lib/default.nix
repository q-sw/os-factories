{ pkgs, ... }:

let
  lib = pkgs.lib;
in
{
  # Fonctions utilitaires réseau pour MicroVMs et environnements cloisonnés
  network = import ./network { inherit lib; };
}

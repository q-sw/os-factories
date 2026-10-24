{ config, lib, pkgs, ... }:

let
  cfg = config.platform.home.tools;
  agyManifest = builtins.fromJSON (builtins.readFile ./agy-manifest.json);

  agy-binary = pkgs.stdenv.mkDerivation {
    pname = "antigravity-cli-raw";
    version = agyManifest.version;
    src = pkgs.fetchurl {
      url = agyManifest.url;
      hash = agyManifest.sriHash;
    };
    sourceRoot = ".";
    installPhase = ''
      mkdir -p $out/bin
      cp antigravity $out/bin/agy-raw
      chmod +x $out/bin/agy-raw
    '';
  };

  agy-fhs = pkgs.buildFHSEnv {
    name = "agy";
    targetPkgs = pkgs: with pkgs; [
      agy-binary
      glibc
      zlib
      gnugrep
      gnused
      gawk
      git
    ];
    runScript = "agy-raw";
  };
in
{
  config = lib.mkIf (cfg.enable && cfg.antigravity) {
    home.packages = [ agy-fhs ];
  };
}

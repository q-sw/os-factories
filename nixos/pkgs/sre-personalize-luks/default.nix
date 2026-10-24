{ pkgs }:

pkgs.writeShellApplication {
  name = "sre-personalize-luks";
  runtimeInputs = with pkgs; [
    cryptsetup
    gnugrep
    gawk
    coreutils
  ];
  text = builtins.readFile ./sre-personalize-luks.sh;
}

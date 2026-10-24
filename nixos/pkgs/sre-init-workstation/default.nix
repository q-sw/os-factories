{ pkgs }:

pkgs.writeShellApplication {
  name = "sre-init-workstation";
  runtimeInputs = with pkgs; [
    coreutils
    openssh
    wireguard-tools
  ];
  text = builtins.readFile ./sre-init-workstation.sh;
}

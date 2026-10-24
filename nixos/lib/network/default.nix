{ lib, ... }:

rec {
  # Calcule l'adresse IP d'une VM à partir de son index dans un sous-réseau /24
  # Exemple : mkVmIp "172.16.100" 5 -> "172.16.100.5"
  mkVmIp = subnet24: index: "${subnet24}.${toString index}";

  # Génère la règle dnsmasq pour un domaine de développement wildcard local
  # Exemple : mkDnsmasqRule "dev-env" "172.16.100.5" -> "address=/.dev-env.local/172.16.100.5"
  mkDnsmasqRule = name: ip: "address=/.${name}.local/${ip}";
}

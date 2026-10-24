{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.audit) {
    security.auditd.enable = true;
    security.audit.enable = true;

    security.audit.rules = [
      # 1. Modifications de l'horloge système (BP-028 R73)
      "-a always,exit -F arch=b64 -S adjtimex -S settimeofday -k time-change"
      "-a always,exit -F arch=b64 -S clock_settime -k time-change"
      "-w /etc/localtime -p wa -k time-change"

      # 2. Gestion des identités et groupes (BP-028 R30, R33)
      "-w /etc/group -p wa -k identity"
      "-w /etc/passwd -p wa -k identity"
      "-w /etc/gshadow -p wa -k identity"
      "-w /etc/shadow -p wa -k identity"
      "-w /etc/security/opasswd -p wa -k identity"

      # 3. Paramètres réseau et hôte
      "-a always,exit -F arch=b64 -S sethostname -S setdomainname -k system-locale"
      "-w /etc/issue -p wa -k system-locale"
      "-w /etc/issue.net -p wa -k system-locale"
      "-w /etc/hosts -p wa -k system-locale"

      # 4. Privilèges et Sudoers
      "-w /etc/sudoers -p wa -k privilege-actions"
      "-w /etc/sudoers.d/ -p wa -k privilege-actions"

      # 5. Exécution privilégiée (execve)
      "-a always,exit -F arch=b64 -S execve -C uid!=euid -F euid=0 -k privileged-exec"
      "-a always,exit -F arch=b64 -S execve -C gid!=egid -F egid=0 -k privileged-exec"
    ];
  };
}

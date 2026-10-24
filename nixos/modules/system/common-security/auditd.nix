{ config, lib, ... }:

let
  cfg = config.platform.security;
in
{
  config = lib.mkIf (cfg.enable && cfg.audit) {
    security = {
      auditd.enable = true;
      audit = {
        enable = true;
        rules = [
          # 1. Modifications de la date et de l'heure système (CIS 4.1.3 / BP-028)
          "-a always,exit -F arch=b64 -S adjtimex -S settimeofday -k time-change"
          "-a always,exit -F arch=b64 -S clock_settime -k time-change"
          "-w /etc/localtime -p wa -k time-change"

          # 2. Surveillance des comptes, mots de passe et groupes (CIS 4.1.4)
          "-w /etc/group -p wa -k identity"
          "-w /etc/passwd -p wa -k identity"
          "-w /etc/shadow -p wa -k identity"

          # 3. Surveillance de la configuration réseau et du hostname (CIS 4.1.5)
          "-a always,exit -F arch=b64 -S sethostname -S setdomainname -k system-locale"
          "-w /etc/hosts -p wa -k system-locale"

          # 4. Surveillance des privilèges Sudoers, PAM et SSH (CIS 4.1.6)
          "-w /etc/sudoers -p wa -k privilege-actions"
          "-w /etc/sudoers.d/ -p wa -k privilege-actions"
          "-w /etc/pam.d/ -p wa -k pam-auth"
          "-w /etc/ssh/sshd_config -p wa -k sshd-config"

          # 5. Surveillance des modifications de permissions et propriétés de fichiers (CIS 4.1.10)
          "-a always,exit -F arch=b64 -S chmod -S fchmod -S fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod"
          "-a always,exit -F arch=b64 -S chown -S fchown -S fchownat -S lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod"
          "-a always,exit -F arch=b64 -S setxattr -S lsetxattr -S fsetxattr -S removexattr -S lremovexattr -S fremovexattr -F auid>=1000 -F auid!=4294967295 -k perm_mod"

          # 6. Détection des accès refusés aux fichiers (EACCES / EPERM) (CIS 4.1.11)
          "-a always,exit -F arch=b64 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k access"
          "-a always,exit -F arch=b64 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k access"

          # 7. Chargement et déchargement de modules noyau (CIS 4.1.15)
          "-a always,exit -F arch=b64 -S init_module -S finit_module -S delete_module -k modules"
        ];
      };
    };
  };
}

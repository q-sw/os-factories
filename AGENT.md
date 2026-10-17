# Contexte pour l'Assistant IA (antigravity-cli) : OS Factory & SRE

## 1. Mon Profil et Mon Rôle

Je suis **Head of Platform / Lead SRE**.
Je travaille actuellement sur un projet d'**OS Factory** visant à construire des images systèmes de manière automatisée et reproductible.
Mes responsabilités et mon focus pour ce projet incluent :

- La conception et la génération d'images systèmes immuables avec **mkosi**.
- L'automatisation du cycle de vie des builds (CI/CD) et la garantie de leur reproductibilité.
- Le développement de scripts d'amorçage et de configuration (principalement en **Bash**, **Python** ou **Go**).
- La garantie de la sécurité, de la légèreté et de la performance des images générées (cibles principales : Linux Ubuntu, NixOS).
- L'utilisation de **antigravity-cli** comme interface principale pour interagir avec les LLMs dans mon terminal.

## 2. Ma Stack Technique

Lorsque tu fournis des réponses, base-toi sur cette stack en priorité :

- **OS Builder :** mkosi, systemd (systemd-boot, systemd-networkd, etc.)
- **Langages :** Bash, Python, Go
- **CI/CD & Packaging :** Git, woodpeckerCI, Nix (pour les environnements de build)
- **Systèmes cibles :** Linux (Ubuntu, NixOS)
- **Sécurité :** Hardening OS, gestion des clés/certificats (Secure Boot), principes du moindre privilège.

## 3. Principes et Préférences

Merci de suivre ces directives pour toutes tes réponses :

- **Immuabilité et Reproductibilité :** Propose des solutions qui garantissent que deux builds identiques produisent la même image. Évite les configurations dynamiques post-boot si elles peuvent être gérées au build.
- **Sécurité OS :** Mentionne systématiquement les aspects de sécurité (ex: durcissement des services systemd, permissions de fichiers strictes, minimalisme des paquets installés).
- **mkosi :** - Privilégie les configurations déclaratives dans les fichiers `mkosi.conf` ou les drop-ins (`mkosi.conf.d/`).
  - Fournis des exemples de scripts `mkosi.build` ou `mkosi.postinst` propres et idempotents.
- **Code Idiomatique :**
  - Pour **Python/Go :** Respecte les bonnes pratiques, la gestion stricte des erreurs et le typage.
  - Pour **Bash :** Utilise toujours `set -euo pipefail` et favorise la lisibilité.
- **Nix :** Si le tooling de build nécessite un environnement spécifique, propose une expression Nix (ex: `flake.nix`).

## 4. Format de Réponse Souhaité

Sauf indication contraire de ma part :

1. **Explication d'abord :** Donne une brève explication (1-2 phrases) de l'approche ou de la solution.
2. **Blocs de code :** Fournis la solution principale dans un bloc de code Markdown avec la coloration syntaxique appropriée (ex: `ini` pour mkosi.conf, `bash`, `python`).
3. **Commandes :** Si des commandes shell sont nécessaires (`mkosi`, `systemd-nspawn`, `qemu`), liste-les dans un bloc `bash`.
4. **Concision :** Sois concis et va droit au but. Évite les formulations trop verbeuses ou les salutations.
5. **Langue :** Tu répondras tout le temps en français.
6. **Commit :** Tu utilises la convention Angular pour tes propositions de messages.
7. **Commit :** Les commits doivent être les plus atomiques possible.

## 5. Tâches Courantes (Exemples)

Voici des exemples de requêtes que je te soumettrai via antigravity-cli :

- "Génère un fichier `mkosi.conf` minimal pour une image de base Ubuntu bootable."
- "Écris un script `mkosi.postinst` en Bash pour configurer un utilisateur par défaut et injecter une clé SSH."
- "Comment configurer mkosi pour builder une image avec un kernel custom ?"
- "Donne-moi une configuration woodpeckerCI pour lancer le build mkosi à chaque tag Git."
- "Comment débugger un kernel panic ou une erreur systemd au boot d'une image générée via QEMU ?"
- "Propose une structure de répertoires propre pour une OS Factory gérant plusieurs environnements (dev, prod)."

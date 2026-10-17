# Le Zen de Nix

Une boussole pour l'ingénierie d'infrastructure, l'approche SRE et GitOps.

L'écosystème Nix requiert un changement de paradigme par rapport aux outils de configuration traditionnels. Ces principes définissent notre culture d'ingénierie et doivent guider nos choix d'architecture, nos revues de code et nos déploiements.

## Le déclaratif est préférable à l'impératif.
Décrivez toujours l'état final désiré de l'infrastructure ou de l'environnement, jamais la suite de commandes pour y parvenir. Laissez le moteur calculer le chemin.

## Le pur vaut mieux que l'impur.
Une dérivation ne doit dépendre que de ses entrées explicites. Pas d'accès réseau aléatoire pendant un build, pas de variables d'environnement cachées, pas de dépendance à l'OS hôte.

## L'explicite est meilleur que l'implicite.
Ne présumez jamais qu'un outil de base est déjà présent sur la machine. Si le code en a besoin, déclarez-le en dépendance.

## L'immuabilité garantit la prédictibilité.
Une fois construite, une dépendance ne change jamais. Si la configuration évolue, c'est un nouveau composant. Acceptez de ne plus jamais modifier un système "en direct".

## La reproductibilité n'est pas une option, c'est la fondation.
Le "ça marche sur ma machine" n'existe plus. Si le build est pur, il doit produire exactement le même résultat en local, dans le pipeline de CI et en production.

## Fuyez l'état global comme la peste.
Les installations globales (nix-env, profils locaux) sont des anti-patterns pour une équipe. Privilégiez l'isolation totale via des environnements éphémères (nix develop, direnv).

## Les Flakes structurent le chaos.
Utilisez systématiquement les Flakes. Ils standardisent les points d'entrée et garantissent que les dépendances externes sont strictement verrouillées dans le temps via le flake.lock.

## La lisibilité compte, même en Nix.
Le langage peut devenir dense. Formatez automatiquement votre code (via alejandra ou nixfmt), nommez vos variables explicitement et pensez à la personne qui devra lire ce code lors de sa prochaine astreinte.

## La composabilité prime sur le monolithe.
Écrivez de petits modules et de petites fonctions réutilisables plutôt que de gigantesques expressions monolithiques.

## Des valeurs par défaut saines valent mieux qu'une configuration exhaustive.
Permettez la surcharge pour les cas complexes, mais offrez un "chemin pavé" immédiatement utilisable en définissant des attributs par défaut judicieux dans vos modules.

## Pensez en graphes d'attributs, pas en suites de dossiers.
L'architecture du dépôt n'est que la projection physique de vos attribute sets. La structure des fichiers doit refléter intuitivement le chemin logique pour accéder à une valeur ou une dérivation.

## La véritable paresse s'exerce aux feuilles de l'arbre.
Le moteur de Nix est paresseux (lazy). Utilisez la racine et les branches pour le routage logique, et repoussez les calculs lourds, les résolutions et les définitions de builds tout au bout, dans les feuilles de l'arbre. N'évaluez que ce qui est strictement nécessaire.

## Si la dérivation est difficile à expliquer, c'est une mauvaise idée.
S'il faut empiler des hacks complexes ou des scripts shell tentaculaires pour forcer un outil à compiler, il existe probablement une approche plus "Nix-native", ou l'outil n'est pas adapté.

## GitOps est le prolongement naturel de Nix.
Puisque tout est déclaratif et versionnable, la source de vérité absolue est dans Git. Si ce n'est pas commité et taggé, cela n'existe pas.

# OS FACTORIES

> Ce projet regroupe mes recherches, travaux sur la construction OS hardene, immuable.
> Ces recherches sont conduites a experimenter different ouitls (mkosi, nix, packer).

## Mise en place de l'environnement de travail

Pour travailler sur ce projet il est necessaire d'installer Nix au prealable.
Le projet utilise les Flakes pour construire l'environnement de Dev et realiser l'ensemble des builds.

### Creation de l'environnement de travail 

```shell
echo "use flake" >> .envrc && direnv allow
```

ou simplement

```shell
nix develop
```

## Documentation

- **Architecture globale & Principes :**
  - [Guide Pratique Nix](docs/architecture/guide.md)
  - [Le Zen de Nix](docs/architecture/zen.md)
- **OS Factory & mkosi :**
  - [Matrice des builds et profils cumulatifs](docs/mkosi/matrice_builds.md)
  - [Spécifications techniques](docs/mkosi/spec.md)
  - [Recommandations de durcissement (ANSSI BP-028 v2.0)](docs/mkosi/recommandations_securisation.md)
  - [Rapport de recette et conformité](docs/mkosi/recette_conformite.md)
  - [Guide ANSSI officiel v2.0](docs/mkosi/ref/fr_np_linux_configuration-v2.0.pdf)


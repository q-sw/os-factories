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

## Commandes Principales (`make`)

Le `Makefile` pilote l'ensemble des tâches de build, de test QEMU et d'audit :

```bash
# Afficher l'aide de toutes les commandes disponibles
make help

# Générer les clés de test Secure Boot
make generate-keys

# Compiler une image Workload durcie (ex: niveau Renforcé)
make build-workload-r

# Démarrer l'image sous QEMU avec KVM
make run-workload-r

# Lancer l'audit de conformité OpenSCAP (génère un rapport HTML)
make audit-workload-r
```


## Documentation

- **Architecture globale & Principes :**
  - [Guide Pratique Nix](docs/architecture/guide.md)
  - [Le Zen de Nix](docs/architecture/zen.md)
- **OS Factory & mkosi :**
  - [Guide de fonctionnement de mkosi](docs/mkosi/fonctionnement_mkosi.md)
  - [Matrice des builds et profils cumulatifs](docs/mkosi/matrice_builds.md)
  - [Spécifications techniques](docs/mkosi/spec.md)
  - [Plan d'implémentation](docs/mkosi/plan_implementation.md)
  - [Recommandations de durcissement (ANSSI BP-028 v2.0)](docs/mkosi/recommandations_securisation.md)
  - [Rapport de recette et conformité](docs/mkosi/recette_conformite.md)
  - [Guide ANSSI officiel v2.0](docs/mkosi/ref/fr_np_linux_configuration-v2.0.pdf)


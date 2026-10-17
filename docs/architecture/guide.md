# Guide Pratique Nix : Architecture et Implémentation

Ce document détaille l'implémentation pragmatique du "Zen de Nix" au sein de notre dépôt d'infrastructure. Il standardise la manière dont nous structurons nos dossiers, écrivons nos modules et instancions nos environnements.

## 1. Architecture du Dépôt : Le Graphe Topologique

Notre dépôt n'est pas un simple espace de stockage de fichiers. C'est la projection physique de notre attribute set Nix, conçu pour maximiser l'évaluation paresseuse (lazy evaluation) et limiter le rayon d'impact (blast radius).

### La Structure Standard

Nous adoptons une architecture orientée `Environnement / Zone de Disponibilité (AZ) / Composant`, enrichie par les dossiers dédiés à l'intégration, au déploiement continus et à la documentation.

```plaintext
.
├── .woodpecker/          # Pipelines d'orchestration CI/CD
├── ci/                   # Outillage de déploiement et import du projet global "deploy"
├── docs/                 # Documentation (Architecture, ADRs, Runbooks d'exploitation)
├── flake.nix             # Point d'entrée unique et déclarations des inputs (le routeur)
├── flake.lock            # Verrouillage immuable de toutes les dépendances
├── modules/              # Les "branches" : Abstractions et briques d'infrastructure
├── pkgs/                 # L'usine à logiciels : Dérivations et patchs internes
├── lib/                  # La boîte à outils : Fonctions Nix pures
├── shells/               # Environnements de dev unifiés de l'équipe (nix develop)
├── tests/                # Tests unitaires et d'intégration de l'infrastructure
└── deployments/          # Les "feuilles" : La topologie réelle
    ├── prod/             # 1. L'Environnement
    │   ├── global/       #    Ressources partagées inter-AZ
    │   ├── az-1/         # 2. La Zone de Disponibilité (AZ)
    │   │   ├── compute/  # 3. Le Composant (ex: Noeuds NixOS purs)
    │   │   └── network/  # 3. Le Composant (ex: Manifestes Cilium K8s)
    │   └── az-2/
    └── staging/
```

### Rôles et Contenus des Dossiers Stratégiques

Chaque dossier a une responsabilité unique et stricte. Voici les règles régissant leur usage :

#### .woodpecker/ (L'Orchestration Continue)

C'est ici que vivent les définitions YAML de nos pipelines d'intégration et de déploiement pour Woodpecker CI.

**Pourquoi ?**
Bien que Nix gère la reproductibilité du build, il nous faut un orchestrateur pour définir quand (sur un push, un tag) et où ces builds sont exécutés. Garder cette configuration à la racine garantit que la logique d'orchestration évolue en même temps que le code d'infrastructure.

#### ci/ (L'Outillage de Déploiement)

Ce dossier sert de point d'entrée pour importer et configurer notre outillage de déploiement, notamment le projet deploy.

**Pourquoi ?**
Séparer le code d'infrastructure (les modules Nix) des scripts et outils qui l'appliquent. Le dépôt contient l'état désiré, mais le dossier ci/ contient le "moteur de rendu" externe (wrappers autour de Nix, appels d'API Cloud, scripts de validation pré-déploiement) qui connecte notre dépôt à la réalité du système d'information.

#### docs/ (La Connaissance Partagée)

Contient l'ensemble de la documentation du dépôt, structurée par usage de manière claire (ex: `docs/architecture/` pour les schémas et ADRs - Architecture Decision Records, `docs/runbooks/` pour les guides d'exploitation et résolutions d'incidents).

**Pourquoi ?**
La documentation doit vivre et être versionnée au même rythme que l'infrastructure qu'elle décrit.

La règle anti-fourre-tout : L'utilisation d'un dossier misc/ (miscellaneous/divers) est strictement interdite. Il viole le principe "L'explicite est meilleur que l'implicite". Tout fichier a une raison d'être et doit être classé précisément (dans docs/, lib/, etc.).

#### deployments/ (La Topologie et les Instanciations)

C'est la représentation physique de l'infrastructure existante (les "feuilles" de l'arbre). Ce dossier contient uniquement des données statiques et des appels aux modules pour chaque environnement, zone et composant.

**Pourquoi ?**
Agir comme la source de vérité absolue pour GitOps. Sa structure hiérarchique stricte limite le rayon d'impact (blast radius) et permet au moteur Nix de n'évaluer paresseusement qu'une infime partie du code lors du déploiement d'un composant spécifique.

#### lib/ (La Boîte à Outils)

Contient des fonctions Nix pures, indépendantes de toute configuration système (ex: calculs de sous-réseaux IP, manipulation de chaînes de caractères, générateurs de manifestes).

**Pourquoi ?**
Éviter la duplication de logique complexe et maintenir les modules lisibles en extrayant les algorithmes dans des fonctions testables de manière isolée.

#### modules/ (L'Intelligence et les Abstractions)

C'est le cœur du réacteur. Il contient les briques logiques réutilisables de la plateforme (les "branches" de l'arbre). Un module encapsule l'installation, la configuration et la sécurisation d'un service (ex: un profil Kubernetes, une base de données durcie).

**Pourquoi ?**
Découpler le "Comment" (l'implémentation technique d'un service) du "Quoi" (le fait de l'activer sur une machine). Cela garantit l'uniformité du parc et permet de composer des systèmes complexes de manière déclarative.

#### pkgs/ (L'Usine à Logiciels)

Si un outil, un script interne ou une version spécifique d'un logiciel n'existe pas dans nixpkgs, sa recette de construction (mkDerivation) est placée ici.

**Pourquoi ?**
Garantir que tout binaire exécuté sur l'infrastructure ou dans nos pipelines est purement reproductible et versionné avec la même rigueur que le reste de la configuration.

#### shells/ (L'Expérience Développeur)

Définit les environnements de développement éphémères consommables via nix develop ou direnv. Ils exposent les bons outils (CLI cloud, linters, kubectl) aux ingénieurs.

**Pourquoi ?**
Éradiquer le problème du "ça marche sur ma machine". N'importe quel membre de l'équipe (ou un pipeline CI) qui entre dans ce dépôt dispose instantanément des mêmes outils, dans les mêmes versions, sans rien polluer au niveau de son système d'exploitation global.

#### tests/ (La Garantie de Qualité)

Contient l'ensemble des tests automatisés de nos configurations et modules. Cela peut inclure des tests unitaires sur des fonctions pures de `lib/`, l'évaluation à blanc des manifestes, ou des tests d'intégration basés sur les machines virtuelles éphémères de NixOS (nixosTests).

**Pourquoi ?**
L'infrastructure est du code ("Infrastructure as Code") et doit être testée avec la même rigueur qu'un logiciel métier. Valider qu'un module de sécurité bloque bien un accès dans une VM de test avant d'appliquer la configuration en production est le filet de sécurité indispensable pour l'équipe SRE.

### Règle de non-partage vertical

Un composant dans `prod/az-1/` ne doit jamais faire un import relatif (ex: ../az-2/) vers une autre AZ. Tout code partagé doit être extrait sous forme de module dans `modules/` ou dans `global/`.

## 2. Le Cœur du Réacteur : flake.nix

Le flake.nix est minimaliste. Il ne contient pas de logique métier complexe. Il déclare ce qui entre (inputs) et route ce qui sort (outputs).

Verrouillage des inputs : Pointez vers des branches de release spécifiques. Utilisez systématiquement `inputs.nixpkgs.follows = "nixpkgs"` pour les modules tiers (comme sops-nix ou home-manager) afin d'éviter la duplication des dépendances et l'explosion des temps d'évaluation.

Miroir de l'architecture : Les outputs doivent refléter exactement l'arborescence du dossier deployments/.

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.05";
  };

  outputs = { self, nixpkgs, ... }@inputs:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    # Nos modules réutilisables (agnostiques de l'architecture)
    nixosModules.default = import ./modules;

    # La topologie calquée sur l'arborescence (évaluation lazy)
    infra = {
      prod = {
        az-1 = {
          compute = import ./deployments/prod/az-1/compute { inherit inputs system; };
          network = import ./deployments/prod/az-1/network { inherit pkgs; };
        };
      };
    };
  };
}
```

## 3. L'Anatomie d'un Module Nix (L'Intelligence)

Les modules dans modules/ encapsulent notre expertise SRE. Ils obéissent au principe de séparation entre l'Interface (ce que l'on configure) et l'Implémentation (comment la configuration est appliquée).

Règles de conception d'un module :

Le Namespace : Ne créez jamais d'options à la racine. Utilisez un domaine réservé (ex: options.platform.*).

L'isolation par `mkIf` : L'implémentation (`config = ...`) *DOIT* toujours être conditionnée par un `lib.mkIf cfg.enable`.

Les valeurs par défaut saines : Utilisez `default = ...` dans `lib.mkOption` pour paver un chemin standard prêt à l'emploi.

Typage strict : Utilisez lib.types (enum, str, int, bool) pour faire échouer l'évaluation au plus tôt en cas de mauvaise saisie.

## 4. L'Instanciation : Les Feuilles de l'Arbre

Les feuilles de l'arbre (fichiers dans deployments/) sont "stupides" par design. Elles représentent la source de vérité pour GitOps et ne font qu'attribuer des valeurs statiques aux modules.

Si vous devez écrire un let, un lib.mkIf ou une boucle dans une feuille, c'est que cette logique doit être déplacée dans un module (modules/) ou dans une fonction (lib/).

## 5. Gestion des Manifestes Kubernetes et FluxCD

Dans notre architecture, Nix est le moteur de rendu universel. FluxCD ne doit pas cloner directement notre dépôt Git pour résoudre des dépendances Helm ou Kustomize complexes à la volée.

Nous utilisons Nix pour pré-calculer les manifestes (templating) de manière pure, puis nous les empaquetons dans des images OCI minimalistes que FluxCD consommera via des objets OCIRepository.

**Règle d'or** : Séparation de l'intelligence et des données

Pour respecter le principe de la feuille "stupide" énoncé plus haut, la logique complexe de génération des images OCI n'est jamais écrite dans les dossiers deployments/.

La mécanique de build ("Comment on génère") est définie dans une fonction pure dans lib/.

L'instanciation ("Quelles valeurs on injecte") se fait dans la feuille dans deployments/.

### Étape 1 : Le "Builder" OCI (L'Intelligence dans lib/)

Nous créons une fonction utilitaire globale. Elle masque toute la complexité technique (appels à helm template, création d'image Docker vide "scratch", injection des manifestes).

```nix
# Fichier: lib/kubernetes/buildHelmOCI.nix
{ pkgs, ... }:

# L'interface de notre fonction (les paramètres attendus)
{ name, chart, namespace, valuesFile, tag ? "latest" }:

let
  # 1. Templating Helm de manière pure et isolée
  manifests = pkgs.runCommand "${name}-manifests" {
    nativeBuildInputs = [ pkgs.kubernetes-helm ];
  } ''
    mkdir -p $out/manifests
    helm template ${name} ${chart} \
      --namespace ${namespace} \
      -f ${valuesFile} \
      > $out/manifests/templated.yaml
  '';
in
# 2. Création de l'image OCI contenant uniquement le YAML
pkgs.dockerTools.buildImage {
  name = "registry.interne/flux-manifests/${name}";
  inherit tag;
  copyToRoot = [ manifests ];
  config = {
    Cmd = [ "" ]; # Image scratch, aucun exécutable
  };
}
```

### Étape 2 : La Feuille (L'Instanciation dans deployments/)

Dans le dossier correspondant à la zone de disponibilité, l'ingénieur se contente d'appeler ce builder avec des valeurs statiques. L'intention est limpide.

```nix
# Fichier: deployments/prod/az-1/network/cilium/default.nix
{ pkgs, ... }:

let
  # On importe notre fonction intelligente
  buildHelmOCI = pkgs.callPackage ../../../../../lib/kubernetes/buildHelmOCI.nix {};
in
# On instancie la feuille (stupide et déclarative)
buildHelmOCI {
  name = "prod-az1-cilium";
  namespace = "kube-system";

  # Définition déterministe de la source Helm
  chart = pkgs.fetchurl {
    url = "[https://helm.cilium.io/cilium-1.15.4.tgz](https://helm.cilium.io/cilium-1.15.4.tgz)";
    sha256 = "sha256-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX=";
  };

  # Le fichier local contenant les valeurs YAML spécifiques à l'AZ-1
  valuesFile = ./values-az1.yaml;
}
```

#### Cas Kustomize ou Manifestes standards

La logique est exactement la même. Nous ajoutons une fonction buildKustomizeOCI.nix dans lib/kubernetes/ qui utilise pkgs.kustomize à la place de helm. La feuille, elle, reste immuable dans son approche : appeler une fonction et fournir le chemin des sources locales.

## Pourquoi cette approche ? (Avantages SRE)

**Déterminisme absolu**: Si le hash Nix du composant ne change pas, l'image OCI ne change pas. Il n'y a aucun risque que FluxCD télécharge une dépendance Helm flottante qui casserait le cluster.

**Revue de code simplifiée** : L'ingénieur en PR modifie un simple fichier values-az1.yaml ou met à jour le hash d'une version de chart. Il ne s'emmêle jamais avec des commandes de build complexes.

**Auditabilité** : Il est possible d'exécuter nix build .#prod-az-1-cilium localement, puis d'inspecter l'archive .tar générée pour voir exactement le YAML qui sera lu par FluxCD, ligne par ligne.

**Sécurité accrue** : Les controllers FluxCD n'ont plus besoin d'avoir accès aux registres Helm externes ou à l'internet public pour templater. Ils se contentent de récupérer une archive statique sur notre registre interne de confiance.

**Déploiement via Woodpecker CI** : Le pipeline CI se contente de faire un nix build sur ces attributs et un docker push de l'archive tar générée vers le registre, ce qui triggera automatiquement la réconciliation FluxCD.

---
layout: guide
lang: fr
ref: home
order: 1
section: users
nav: "Accueil"
title: "Guide de Green Claude, l'écoconception avec Claude Code"
description: "Installer Green Claude, auditer son code, situer un projet face au RGESN 2024 et participer aux règles : le guide du plugin pour Claude Code."
---

Green Claude est un plugin pour [Claude Code](https://claude.com/claude-code). Il lui apprend à écrire du code plus économe : moins de requêtes, des pages plus légères, des traitements qui ne tournent pas pour rien.

Un assistant IA produit du code qui marche, mais il pense rarement à ce que ce code coûtera une fois en production. Il charge toute une table alors que l'écran affiche vingt lignes, ou ajoute une bibliothèque pour formater une date. Green Claude lui donne des règles pour éviter ce genre de choix, puis relit le code avec un script qui tourne sur votre machine.

[![Vidéo : démonstration de Green Claude en 2 minutes, sans son, sous-titrée](https://institut-du-numerique-responsable.github.io/green-claude/assets/video/green-claude-demo-poster.webp)](https://institut-du-numerique-responsable.github.io/green-claude/#demo)

## Par où commencer

Si vous découvrez le projet, commencez par [l'installer](bien-demarrer.md) : cela tient en deux commandes. La page [Comment ça marche](comment-ca-marche.md) explique ensuite ce que le plugin fait, et ce qu'il ne fait pas.

Après votre premier audit, [Lire un audit](lire-un-audit.md) vous aide à distinguer les vrais problèmes de ceux qui peuvent attendre. Les [recettes](recettes.md) rassemblent les commandes pour les besoins courants, comme auditer un dépôt entier ou contrôler chaque commit. Et si quelque chose coince, la réponse se trouve peut-être dans les [questions fréquentes](questions-frequentes.md).

D'autres pages traitent de besoins plus précis :

- [situer un projet face au RGESN 2024](evaluer-un-projet-rgesn.md), par exemple pour préparer une déclaration ;
- [suivre un score à chaque pull request](integration-continue.md) ;
- [réduire les tokens que Claude Code consomme](sobriete-des-tokens.md) ;
- [comprendre les référentiels](referentiels.md) auxquels les règles renvoient.

## Participer

Green Claude est un projet libre, et vous n'avez pas besoin de savoir coder pour aider. Signaler une règle qui se trompe ou corriger une traduction nous rend service. La page [Contribuer](contribuer.md) explique comment faire. Pour ajouter une règle, lisez [Écrire une règle](ecrire-une-regle.md) ; pour comprendre le code, [Architecture](architecture.md).

## Pour aller plus loin

Ce guide va à l'essentiel. Le [README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md) décrit toutes les options, et les [fiches par langage](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/docs/languages/README.md) détaillent les règles des 24 langages et frameworks couverts. Les nouveautés de chaque version sont dans le [journal des modifications](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CHANGELOG.md).

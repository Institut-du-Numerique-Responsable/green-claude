---
layout: guide
lang: fr
ref: how
order: 3
section: users
nav: "Comment ça marche"
title: "Comment Green Claude réduit l'impact du code écrit par l'IA"
description: "Skill, règles d'écoconception, audit local et hooks : ce que contient Green Claude et ce qu'il ne fait pas."
---

Green Claude agit à deux moments : il donne à Claude des règles d'écoconception avant l'écriture du code, puis un script cherche sur votre machine les défauts connus.

## Deux moments

| Moment | Qui agit | Ce qui se passe |
| ------ | -------- | --------------- |
| Avant et pendant l'écriture | Claude, avec le skill | Claude lit les règles utiles à la tâche et les applique |
| Après l'écriture | L'audit, sur votre machine | Un script cherche dans le code des motifs connus, sans appeler de modèle |

Claude peut oublier une règle. L'audit lit le code sans dépendre de Claude, mais il ne trouve que les motifs qu'il connaît.

## Les règles

| Famille de règles | Nombre | Exemple |
| ----------------- | ------ | ------- |
| Générales | 131 | Paginer une liste, compresser les images, justifier le recours à l'IA |
| Par langage ou framework | 137 | En Python, éviter les requêtes N+1 de Django |
| Usage de Claude Code | 13 | Ouvrir une session neuve pour une nouvelle tâche |
| Sobriété des tokens | 30 | Chercher avant de lire un fichier entier |

Les règles générales suivent les 9 familles du [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), plus une famille sur l'hébergement de l'IA. Chacune cite un critère RGESN et une famille du [GR491](https://gr491.isit-europe.org/).

L'audit charge les règles d'un langage pour les seuls fichiers de ce langage. Certaines règles portent sur l'organisation ou l'hébergement, que le code ne montre pas : elles servent de checklist. Tapez `/green-claude` pour la parcourir.

## Les outils

| Outil | Rôle |
| ----- | ---- |
| `eco-audit.sh` | Liste les défauts d'un fichier |
| `eco-score.sh` | Calcule une densité de défauts, à suivre dans le temps |
| `eco-conformite.sh` | Situe la maturité du dépôt sur les 78 critères du RGESN (en test) |

## Les hooks

Claude Code ou Git lance ces scripts sans attendre une décision du modèle. Vous choisissez ceux que vous activez.

| Hook | Quand | Effet |
| ---- | ----- | ----- |
| Audit | Après chaque écriture de code par Claude | Renvoie les défauts à Claude |
| Cadrage | Avant une demande de code | Rappelle trois questions de conception |
| Cache | Sur une question qui commence par `[cache] ` | Réutilise une réponse pendant une heure |
| Pre-commit | À chaque `git commit` | Audite aussi le code que vous écrivez |

`install.sh` propose les trois premiers. La page [Recettes](recettes.md#auditer-avant-chaque-commit) explique le dernier.

## Ce que Green Claude ne fait pas

- Il ne mesure ni énergie ni carbone.
- Il ne certifie pas la conformité au RGESN.
- Il ne garantit pas que Claude applique une règle à chaque réponse.

## Aller plus loin

- [Référentiels](referentiels.md) : les textes que citent les règles
- [Architecture](architecture.md) : le fonctionnement interne, pour les contributeurs

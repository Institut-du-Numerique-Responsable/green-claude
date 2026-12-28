---
layout: guide
lang: fr
ref: frameworks
order: 7
section: users
nav: "Référentiels"
title: "RGESN, GR491, RGAA, RIA31, Opquast : les référentiels de Green Claude"
description: "Ce que Green Claude vérifie dans le code, ce que Claude applique à la lecture et ce qui demande un humain, référentiel par référentiel."
---

Green Claude s'appuie sur le RGESN 2024 et le GR491 pour ses règles d'audit. Claude ouvre aussi le RGAA, le RIA31, Opquast et les chartes de l'INR quand la tâche le demande.

## Ce que l'audit vérifie

Les règles générales et les règles par langage renvoient à deux référentiels :

| Référentiel | Éditeur | Usage dans Green Claude |
| ----------- | ------- | ----------------------- |
| [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/) | Arcep, Arcom, ADEME, DINUM, CNIL, Inria | Au moins une règle pour chacun des 78 critères |
| [GR491](https://gr491.isit-europe.org/) | Institut du Numérique Responsable (ISIT) | Une famille associée à chaque règle |

Des règles s'appuient aussi sur la [Green Software Foundation](https://greensoftware.foundation/) et les [W3C Web Sustainability Guidelines](https://w3c.github.io/sustainableweb-wsg/).

Une règle liée à un critère ne suffit pas à le vérifier. Beaucoup de critères portent sur l'organisation ou l'hébergement : pour eux, la règle sert de checklist.

## Ce que Claude lit selon la tâche

Aucun script ne vérifie les textes suivants. Claude ouvre le bon fichier quand votre demande entre dans son périmètre, l'applique et cite le numéro de l'entrée.

| Votre tâche | Référentiel | Exemple de citation |
| ----------- | ----------- | ------------------- |
| Créer ou modifier une interface | [RGAA 5](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgaa-5.md), accessibilité, en bêta | `RGAA 5 11.1` |
| Ajouter une fonction d'IA | [RIA31](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/ria31.md), IA éthique et responsable | `RIA31 25` |
| Construire une page publique | [Opquast](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-ecoconception.md), 35 règles d'écoconception | `Opquast 124` |
| Travailler sur l'e-mail, l'impression ou le matériel | [Checklists Opquast](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-checklists.md) | `Opquast Green IT 53` |
| Suivre un engagement de l'INR | [Chartes NR et IA](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/chartes-inr.md) | |

Pour une déclaration d'accessibilité, le RGAA 4.1.2 reste la version en vigueur.

## Ce qui demande un humain

Un contraste se mesure, un lecteur d'écran se teste, une preuve d'hébergement se demande au fournisseur. Claude vous liste ces points, à vous de les vérifier.

## Retrouver la règle d'un critère

La [table du RGESN 2024](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2024.md) donne les règles Green Claude de chaque critère. Dans l'autre sens, `--rules` affiche le critère à la fin de chaque ligne :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules backend
```

---
layout: guide
lang: fr
ref: frameworks
order: 7
section: users
nav: "Référentiels"
title: "RGESN, GR491, RGAA, Opquast : à quoi sert chacun"
description: "Quels référentiels Green Claude vérifie dans le code, lesquels Claude consulte selon votre demande et ce qui reste à contrôler par une personne."
---

Les règles d'audit de Green Claude s'appuient sur deux référentiels d'écoconception, le RGESN 2024 et le GR491. Pour l'accessibilité, l'IA responsable ou la qualité web, Claude dispose d'autres textes, le RGAA, le RIA31 et Opquast, qu'il consulte quand votre demande s'y prête. La différence compte : seuls les deux premiers alimentent un contrôle automatique.

## Les référentiels derrière l'audit

Le [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/) est le référentiel public français d'écoconception, porté par l'Arcep, l'Arcom, l'ADEME, la DINUM, la CNIL et Inria. Green Claude propose au moins une règle pour chacun de ses 78 critères. Le [GR491](https://gr491.isit-europe.org/), publié par l'Institut du Numérique Responsable (ISIT), couvre un champ plus large ; chaque règle est rattachée à l'une de ses familles. Certaines règles s'inspirent aussi de la [Green Software Foundation](https://greensoftware.foundation/) et des [Web Sustainability Guidelines du W3C](https://w3c.github.io/sustainableweb-wsg/).

Avoir une règle pour chaque critère ne veut pas dire que tout est vérifié automatiquement. Beaucoup de critères concernent l'organisation du projet ou l'hébergement, et le code n'en dit rien. Pour ceux-là, la règle vous rappelle simplement le point à examiner.

## Ceux que Claude consulte selon la tâche

Les textes suivants ne sont vérifiés par aucun script. Claude ouvre le fichier correspondant quand votre demande entre dans son périmètre, en tient compte et cite le numéro de l'entrée pour que vous puissiez la retrouver.

| Votre tâche | Référentiel | Exemple de citation |
| ----------- | ----------- | ------------------- |
| Créer ou modifier une interface | [RGAA 5](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgaa-5.md), accessibilité, en bêta | `RGAA 5 11.1` |
| Ajouter une fonction d'IA | [RIA31](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/ria31.md), IA éthique et responsable | `RIA31 25` |
| Construire une page publique | [Opquast](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-ecoconception.md), 35 règles d'écoconception | `Opquast 124` |
| Travailler sur l'e-mail, l'impression ou le matériel | [Checklists Opquast](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-checklists.md) | `Opquast Green IT 53` |
| Suivre un engagement de l'INR | [Chartes NR et IA](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/chartes-inr.md) | |

Attention si vous préparez une déclaration d'accessibilité : le RGAA 5 est encore en bêta, et c'est le RGAA 4.1.2 qui reste en vigueur.

## Ce qui reste à vérifier vous-même

Ni le script ni Claude ne peuvent tout contrôler. Un contraste se mesure sur la page affichée, un parcours au lecteur d'écran s'essaie, et une information sur l'hébergement se demande au fournisseur. Claude vous signale ces points, mais la vérification vous revient.

## Passer d'un critère à une règle, et inversement

Si vous partez d'un critère du RGESN, [cette table](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2024.md) donne les règles Green Claude correspondantes. Dans l'autre sens, l'option `--rules` affiche le critère à la fin de chaque ligne. Par exemple, pour les règles du backend :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules backend
```

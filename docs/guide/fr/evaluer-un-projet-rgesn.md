---
layout: guide
lang: fr
ref: rgesn
order: 6
section: users
nav: "Évaluer un projet"
title: "Évaluer un projet face au RGESN 2024"
description: "Comment situer un dépôt sur les 78 critères du RGESN 2024 avec Green Claude : ce que le code montre, ce que vous déclarez et le calcul du taux."
---

Le [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), référentiel français d'écoconception des services numériques, compte 78 critères. Le script `eco-conformite.sh` de Green Claude vous aide à voir où en est un dépôt : il vérifie ce qui se lit dans le code, puis complète avec ce que vous déclarez.

Prenez le résultat comme un point d'étape. Il ne vaut ni audit ni certificat RGESN, même si le fichier produit s'appelle « certificat ». La fonction est d'ailleurs encore en test, et ses règles, ses statuts ou son seuil peuvent changer.

## 1. Déclarer ce que le code ne montre pas

Aucun script ne devinera qui héberge votre service, ni si vous avez vérifié le besoin auprès des utilisateurs. Depuis la racine de votre projet, créez le fichier qui recueille ces informations :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

Ouvrez ensuite `.green-claude/conformite.json` et remplissez les critères que vous connaissez, par exemple :

```json
{
  "seuil": 60,
  "criteres": {
    "1.1": {
      "statut": "conforme",
      "justification": "Besoin validé avec les utilisateurs avant le développement.",
      "preuve": "docs/cadrage.md"
    },
    "8.2": { "statut": "non_applicable", "justification": "Aucun hébergement propre." }
  }
}
```

Pour chaque critère, `statut` peut valoir `conforme`, `non_conforme` ou `non_applicable`. Déclarer un critère `conforme` demande une preuve : un document, une page, quelque chose qu'une autre personne pourra consulter.

## 2. Lancer l'évaluation

Committez d'abord vos changements. Le document produit cite le commit évalué, et signale tout écart entre ce commit et vos fichiers.

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

Le script écrit `CERTIFICAT-ECOCONCEPTION.md`, avec la date, le périmètre et le détail de chaque critère.

## 3. Comprendre les statuts

| Statut | Ce qu'il veut dire |
| ------ | ---- |
| Conforme (audit) | L'audit n'a trouvé aucun motif de défaut connu |
| Conforme (audit partiel) | Aucun défaut trouvé, mais le code ne permet pas de vérifier toutes les règles du critère |
| Conforme (déclaré) | Vous l'avez déclaré, preuve à l'appui |
| Non conforme | L'audit a trouvé un défaut, ou vous avez déclaré le critère non conforme |
| Non évalué | Personne ne s'est prononcé. Le critère compte comme non conforme |
| Non applicable | Le critère ne vous concerne pas et sort du calcul |

Votre déclaration ne peut pas effacer un défaut trouvé dans le code. Si vous déclarez conforme un critère où l'audit relève un problème, il reste non conforme et le document signale la contradiction.

## Comment le taux est calculé

```
conformes / (conformes + non conformes + non évalués) × 100
```

Tous les critères ont le même poids. Le verdict passe à « conforme » à partir de 60 %. Vous pouvez choisir un autre seuil avec l'option `--seuil 70`, ou en modifiant `seuil` dans le fichier de déclarations.

## Que faire d'un taux bas

Un premier résultat décevant vient souvent des critères « non évalué », pas du code. Commencez donc par là : déclarez ceux que vous pouvez prouver, et marquez « non applicable » ceux qui ne concernent pas votre service, en expliquant pourquoi. Il restera les défauts que l'audit cite avec leur fichier et leur ligne, et ceux-là demandent une vraie correction.

## Si vous avez déjà un diagnostic NumEcoDiag

NumEcoDiag suit le RGESN 2022, dont les critères ne portent pas les mêmes numéros. Green Claude fournit une [table de passage de 2022 à 2024](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2022.md) pour réutiliser votre travail. Cette table a été établie par le projet et n'a rien d'officiel.

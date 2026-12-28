---
layout: guide
lang: fr
ref: rgesn
order: 6
section: users
nav: "Évaluer un projet"
title: "Évaluer un projet face au RGESN 2024"
description: "Situez la maturité en écoconception d'un dépôt sur les 78 critères du RGESN 2024 : commandes, statuts, calcul du taux et limites."
---

`eco-conformite.sh` situe un dépôt sur les 78 critères du [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), le référentiel français d'écoconception des services numériques.

Le résultat ne vaut ni audit ni certificat RGESN. Il peut nourrir votre démarche. La fonction est en test : ses règles, ses statuts et son seuil peuvent changer.

## 1. Préparer les déclarations

Le code ne montre ni votre hébergeur ni vos choix d'organisation. Depuis la racine de votre projet, créez le fichier où vous les déclarez :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

Ouvrez `.green-claude/conformite.json` et remplissez les critères que vous connaissez :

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

`statut` accepte `conforme`, `non_conforme` ou `non_applicable`. Un critère `conforme` demande une preuve.

## 2. Lancer l'évaluation

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

Le script écrit `CERTIFICAT-ECOCONCEPTION.md`, avec le commit évalué, la date, le périmètre et le détail de chaque critère. Committez vos changements avant : le document signale tout écart avec le commit cité.

## 3. Lire les statuts

| Statut | Sens |
| ------ | ---- |
| Conforme (audit) | L'audit n'a trouvé aucun motif de défaut connu |
| Conforme (audit partiel) | Aucun défaut trouvé, mais le code ne permet pas de vérifier toutes les règles du critère |
| Conforme (déclaré) | Vous l'avez déclaré, avec une preuve |
| Non conforme | L'audit a trouvé un défaut, ou vous avez déclaré le critère non conforme |
| Non évalué | Personne ne l'a évalué. Il compte comme non conforme |
| Non applicable | Le critère sort du calcul |

Si vous déclarez conforme un critère où l'audit trouve un défaut, le critère reste non conforme et le document signale le conflit.

## Le calcul du taux

```
conformes / (conformes + non conformes + non évalués) × 100
```

Chaque critère compte pour un. Le verdict est « conforme » à partir de 60 %. Pour changer ce seuil, ajoutez `--seuil 70` ou modifiez `seuil` dans le fichier de déclarations.

## Faire monter le taux

1. Déclarez les critères « non évalué » que vous pouvez prouver.
2. Marquez « non applicable » ceux qui ne vous concernent pas, avec une justification.
3. Corrigez les défauts que l'audit cite avec leur fichier et leur ligne.

## Vous avez un diagnostic NumEcoDiag ?

NumEcoDiag suit le RGESN 2022, dont la numérotation diffère. Utilisez la [table de passage de 2022 à 2024](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2022.md), établie par Green Claude.

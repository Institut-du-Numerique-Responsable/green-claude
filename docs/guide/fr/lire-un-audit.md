---
layout: guide
lang: fr
ref: read
order: 4
section: users
nav: "Lire un audit"
title: "Lire un audit d'écoconception de code"
description: "Comprenez chaque champ d'un résultat Green Claude, choisissez quoi corriger et connaissez les limites de l'audit."
---

Un audit Green Claude liste des défauts d'écoconception probables, avec leur impact, leur fichier, leur ligne et une correction type. Chaque résultat reste à vérifier dans son contexte.

## Un résultat, ligne par ligne

L'audit écrit ses résultats en anglais :

```
[High] ECO-BACK-01 — Optimise SQL queries
  File           : api.js:4
  Category       : 7. Backend
  RGESN          : 2.6, 7.x
  Recommendation : Select only the columns you need, index the filtered columns, and avoid functions in WHERE clauses and N+1 queries.
  Instead of     : SELECT * FROM users WHERE UPPER(email) = 'A@B.C'
  Write          : SELECT id, email FROM users WHERE email = 'a@b.c'   -- index utilisable
  Note           : The patterns work line by line: a SELECT * spread over several lines (SELECT\n  *\nFROM ...) is not detected, only the single-line form is.
```

| Champ | Sens |
| ----- | ---- |
| `[High]` | Impact estimé : `High`, `Medium` ou `Low` |
| `ECO-BACK-01` | Identifiant de la règle |
| `File` | Fichier et ligne |
| `RGESN` | Critères du RGESN 2024. `7.x` désigne toute la famille 7 |
| `Recommendation` | Ce qu'il faut faire |
| `Instead of` et `Write` | Un exemple type, avant et après. Ce n'est pas votre code |
| `Note` | Les limites de la règle. Lisez-la avant de corriger |

## Choisir quoi corriger

1. Commencez par les résultats `High`.
2. Ouvrez la ligne citée. L'audit signale un motif, à vous de confirmer le défaut.
3. Corrigez d'abord le code que vos utilisateurs sollicitent le plus : une page d'accueil avant un script annuel.
4. Si vous gardez le code tel quel, [notez votre décision](recettes.md#accepter-un-défaut). L'audit ne vous le signalera plus.

## Quel chiffre utiliser

| Votre besoin | Commande |
| ------------ | -------- |
| Corriger un fichier | `eco-audit.sh` |
| Suivre un dépôt dans le temps | `eco-score.sh` |
| Situer un projet face au RGESN | `eco-conformite.sh` |

`eco-score.sh` donne trois points à un défaut `High`, deux à un `Medium`, un à un `Low`. Il rapporte le total à 1 000 lignes de code. Comparez cette densité à celle du mois dernier : sur un petit fichier, un seul défaut suffit à la faire bondir.

`eco-conformite.sh` compte comme non conforme chaque critère que rien n'a évalué. Un premier taux bas indique souvent des critères à déclarer, comme l'hébergement ou l'organisation.

## Limites

- Un audit sans résultat veut dire qu'aucun motif connu n'apparaît. D'autres défauts peuvent rester.
- Une densité en baisse ne prouve pas une baisse de consommation. Mesurez aussi l'exécution : nombre de requêtes, octets transférés, temps CPU, EcoIndex.
- L'évaluation de maturité ne vaut ni audit ni certificat RGESN.

La page [Évaluer un projet](evaluer-un-projet-rgesn.md) détaille les statuts et le calcul du taux.

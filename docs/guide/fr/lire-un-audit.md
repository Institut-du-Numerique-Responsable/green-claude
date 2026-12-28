---
layout: guide
lang: fr
ref: read
order: 4
section: users
nav: "Lire un audit"
title: "Comment lire un audit d'écoconception de code"
description: "Que signifie chaque ligne d'un résultat Green Claude, quels défauts corriger en premier et pourquoi un audit vide ne prouve pas que tout va bien."
---

Quand Green Claude audite un fichier, il renvoie une liste de défauts probables : pour chacun, la règle concernée, la ligne, l'impact estimé et une piste de correction. « Probables », parce que le script reconnaît des motifs dans le code sans savoir à quoi sert votre application. C'est à vous de confirmer.

## À quoi ressemble un résultat

Voici ce que donne l'audit sur un fichier qui contient une requête SQL trop large. Les résultats sont rédigés en anglais :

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

La première ligne indique l'impact (`High`, `Medium` ou `Low`), l'identifiant de la règle et son titre. Le reste se lit ainsi :

| Champ | Ce qu'il contient |
| ----- | ---- |
| `File` | Le fichier et la ligne où le motif a été trouvé |
| `Category` | La famille de règles |
| `RGESN` | Les critères du RGESN 2024 concernés. `7.x` désigne toute la famille 7 |
| `Recommendation` | Ce que la règle conseille de faire |
| `Instead of` et `Write` | Un exemple avant et après. Il illustre la règle et ne provient pas de votre code |
| `Note` | Les limites connues de la règle |

Prenez le temps de lire la `Note` avant de corriger. Elle explique souvent dans quels cas le signalement n'a pas lieu d'être, ou ce que la règle ne sait pas détecter.

## Par quoi commencer

Les résultats `High` méritent votre attention en premier, mais l'impact affiché ne dit pas tout. Une requête un peu lourde sur la page d'accueil, appelée des milliers de fois par jour, coûte plus cher qu'un gros défaut dans un script lancé une fois par an. Pensez à l'usage réel du code avant de suivre l'ordre de la liste.

Ouvrez ensuite la ligne citée et vérifiez que le problème existe bien. Il arrive que le code soit justifié : une petite table de configuration peut très bien être lue en entier. Dans ce cas, [notez votre décision](recettes.md#accepter-un-défaut) dans le projet. L'audit cessera de vous signaler ce point, et vos collègues sauront que le choix est volontaire.

## Suivre un score ou situer un projet

L'audit d'un fichier, avec `eco-audit.sh`, répond à la question « que dois-je corriger ici ? ». Pour regarder un projet dans son ensemble, deux autres scripts prennent le relais.

`eco-score.sh` calcule une densité de défauts : trois points pour un `High`, deux pour un `Medium`, un pour un `Low`, le total étant ramené à 1 000 lignes de code. Ce chiffre sert surtout à comparer un projet avec lui-même, d'un mois sur l'autre. Sur un petit fichier, un seul défaut suffit à le faire bondir.

`eco-conformite.sh` situe un dépôt face aux critères du RGESN. Attendez-vous à un premier taux assez bas, car il compte comme non conformes tous les critères que personne n'a encore évalués. L'hébergement et l'organisation en font souvent partie, et c'est à vous de les renseigner. La page [Évaluer un projet](evaluer-un-projet-rgesn.md) détaille les statuts et le calcul.

## Ce que l'audit ne prouve pas

Un audit sans résultat signifie qu'aucun motif connu n'apparaît dans le fichier. Il peut rester des défauts que le script ne sait pas voir.

De la même façon, une densité qui baisse ne prouve pas que l'application consomme moins. Pour le savoir, il faut mesurer le code pendant qu'il tourne : nombre de requêtes, octets transférés, temps CPU, EcoIndex. Quant à l'évaluation de maturité, elle ne remplace ni un audit RGESN ni un certificat.

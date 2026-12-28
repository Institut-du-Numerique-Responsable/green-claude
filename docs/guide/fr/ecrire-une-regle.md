---
layout: guide
lang: fr
ref: rule
order: 12
section: contributors
nav: "Écrire une règle"
title: "Écrire une règle d'écoconception pour Green Claude"
description: "Ajouter une règle d'audit à Green Claude pas à pas : trouver une source, écrire le motif, éviter les faux positifs, puis tester et ouvrir une PR."
---

Une règle Green Claude est une entrée dans un fichier JSON. Elle décrit un défaut, le motif qui permet de le repérer, ce qu'on conseille à la place et la source publique qui le justifie. Cette page suit l'ajout d'une règle du début à la fin, avec un exemple tiré du dépôt.

## 1. Partir d'une source

Avant d'écrire quoi que ce soit, trouvez une référence publique reconnue. Les mainteneurs refusent les règles sans source, parce qu'un utilisateur doit pouvoir comprendre d'où vient un conseil et le contester.

L'emplacement dépend ensuite de la portée. Une règle valable partout va dans `skills/green-claude/rules/ecoconception.json`. Une règle propre à un langage ou à un framework va dans `skills/green-claude/rules/langages/<langage>.json`.

## 2. Écrire la règle

Les textes sont en anglais, comme la sortie de l'audit. Voici une règle existante pour Go, un peu raccourcie :

```json
{
  "id": "ECO-GO-01",
  "title": "Goroutine with no way to stop",
  "description": "A goroutine started inside a loop or a handler, with no cancellation and no bound, keeps running after the work that needed it is gone.",
  "impact": "High",
  "patterns": ["go[[:space:]]+func\\("],
  "exclude_file_patterns": ["context\\.", "errgroup", "sync\\.WaitGroup"],
  "recommendation": "Give every goroutine a termination path: a context you propagate, a bounded worker pool, or an errgroup you wait on.",
  "example": {
    "bad": "go func() { work() }()",
    "good": "g, ctx := errgroup.WithContext(ctx)\ng.Go(func() error { return work(ctx) })"
  },
  "note": "Starting a goroutine is normal Go; the pattern flags the place to check that this one can end.",
  "rgesn_ref": "2.6",
  "gr491_famille": "Backend",
  "tags": ["go", "goroutines", "concurrency"]
}
```

| Champ | Rôle |
| ----- | ---- |
| `patterns` | Expressions ERE POSIX, cherchées ligne par ligne. Écrivez `[[:space:]]`, pas `\s` |
| `exclude_patterns` | Annule un résultat sur la même ligne |
| `exclude_file_patterns` | Fait taire la règle si le fichier contient déjà la bonne pratique |
| `detector` | Nom d'un script awk, pour un défaut réparti sur plusieurs lignes |
| `note` | Les limites du motif, affichées avec le résultat |
| `rgesn_ref` | Le critère RGESN précis, par exemple `4.8` |
| `gr491_famille` | La famille du GR491 |

Une règle peut se passer de `patterns` et de `detector` quand le défaut ne se voit pas dans le code. Elle devient alors une ligne de checklist, que l'audit ignore.

Pensez à augmenter `metadata.count` dans le même fichier.

## 3. Éviter les faux positifs

C'est la partie la plus délicate. Chercher `vue` ferait ressortir un mot français ordinaire, alors que `from "vue"` ne trouve que les imports du framework. Accrochez votre motif à la syntaxe du langage chaque fois que c'est possible.

L'audit retire les commentaires, ainsi que le texte des pages HTML, avant de chercher. Un motif qui les vise ne trouvera donc rien. Faites aussi attention à `exclude_file_patterns` : s'il est trop large, il fait taire la règle sans que rien ne vous le signale.

## 4. Essayer

```bash
bash skills/green-claude/scripts/eco-audit.sh exemple.go
```

Essayez au moins un fichier fautif et un fichier correct. Ajoutez ensuite ces deux cas à `skills/green-claude/scripts/test-eco-audit.sh`, en vous inspirant des tests voisins.

## 5. Régénérer les fichiers dérivés

Plusieurs documents sont produits à partir des règles, et ces commandes les mettent à jour. Ne les corrigez pas à la main : vos changements disparaîtraient au prochain lancement.

```bash
python3 scripts/generate-language-docs.py
python3 scripts/rgesn-crosswalk.py
python3 scripts/sync-discovery.py
python3 scripts/build-directory-edition.py
```

## 6. Lancer les tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
```

Le nombre de règles est écrit dans plusieurs documents. Si vous en avez oublié un, le test s'arrête et nomme le fichier en retard. Corrigez-le et relancez, autant de fois qu'il le faut. Terminez par les [autres tests](contribuer.md#lancer-les-tests), puis ouvrez votre pull request.

## Ajouter un langage

Pour un langage que Green Claude ne connaît pas encore, créez `rules/langages/<langage>.json` avec son bloc `metadata`, puis associez son extension de fichier dans la fonction `lang_file_for_ext` de `eco-audit.sh`. Le [guide de contribution](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md#ajouter-une-règle-propre-à-un-langage) montre ce bloc et décrit les champs que cette page ne couvre pas.

---
layout: guide
lang: fr
ref: rule
order: 12
section: contributors
nav: "Écrire une règle"
title: "Écrire une règle d'écoconception pour Green Claude"
description: "Du choix de la source aux tests : ajoutez une règle d'audit à Green Claude, avec un exemple commenté et les commandes à lancer."
---

Une règle Green Claude est une entrée JSON : un identifiant, un motif à chercher, une recommandation, un exemple et une source publique. Cette page la construit, du choix du fichier au test.

## 1. Choisir le fichier

| Votre règle vaut pour | Fichier |
| --------------------- | ------- |
| Tous les langages | `skills/green-claude/rules/ecoconception.json` |
| Un langage ou un framework | `skills/green-claude/rules/langages/<langage>.json` |

Trouvez d'abord une source publique reconnue. Les mainteneurs refusent une règle sans source.

## 2. Écrire la règle

Rédigez le texte en anglais, comme la sortie de l'audit. Voici une règle Go existante, raccourcie :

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

Sans `patterns` ni `detector`, la règle devient une ligne de checklist et l'audit l'ignore.

Augmentez ensuite `metadata.count` dans le même fichier.

## 3. Éviter les faux positifs

- Ancrez le motif dans la syntaxe : `from "vue"` plutôt que `vue`.
- L'audit retire les commentaires et le texte des pages HTML avant de chercher. N'écrivez pas de motif pour eux.
- Un motif trop large dans `exclude_file_patterns` rend la règle muette.

## 4. Essayer

```bash
bash skills/green-claude/scripts/eco-audit.sh exemple.go
```

Essayez un fichier fautif et un fichier correct. Ajoutez ces deux cas à `skills/green-claude/scripts/test-eco-audit.sh`, sur le modèle des tests voisins.

## 5. Régénérer les fichiers dérivés

```bash
python3 scripts/generate-language-docs.py
python3 scripts/rgesn-crosswalk.py
python3 scripts/sync-discovery.py
python3 scripts/build-directory-edition.py
```

Ne modifiez pas ces fichiers à la main : le prochain lancement écraserait vos changements.

## 6. Lancer les tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
```

Le nombre de règles figure dans plusieurs documents. Le test s'arrête au premier compteur périmé et nomme le fichier : corrigez-le, puis relancez.

Lancez enfin les [autres tests](contribuer.md#lancer-les-tests) et ouvrez votre PR.

## Un nouveau langage

Créez `rules/langages/<langage>.json` avec son bloc `metadata`, puis associez son extension dans la fonction `lang_file_for_ext` de `eco-audit.sh`. Le [guide de contribution](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md#ajouter-une-règle-propre-à-un-langage) montre ce bloc et décrit les autres champs.

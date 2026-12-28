---
layout: guide
lang: fr
ref: ci
order: 9
section: users
nav: "Intégration continue"
title: "Suivre l'écoconception dans GitHub Actions"
description: "Un workflow GitHub Actions à copier pour afficher le score d'écoconception Green Claude à chaque pull request, sans clé d'API ni appel à Claude."
---

Vous pouvez faire tourner l'audit Green Claude dans votre intégration continue pour voir le score d'écoconception d'un dépôt à chaque pull request. L'audit n'appelle pas Claude : il lui faut seulement `bash` et `jq`, et vous n'avez donc aucune clé d'API à confier à votre CI.

## Un workflow GitHub Actions

Celui-ci calcule le score à chaque pull request et l'affiche dans le résumé du job. Copiez-le dans `.github/workflows/` :

```yaml
name: Score écoconception
on:
  pull_request:
  workflow_dispatch:
permissions:
  contents: read
jobs:
  score:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v4
      - name: Récupérer Green Claude
        run: git clone --depth 1 --branch v1.11.0 https://github.com/Institut-du-Numerique-Responsable/green-claude.git "$RUNNER_TEMP/green-claude"
      - name: Calculer le score
        run: |
          set -o pipefail
          {
            echo '```'
            bash "$RUNNER_TEMP/green-claude/skills/green-claude/scripts/eco-score.sh"
            echo '```'
          } | tee -a "$GITHUB_STEP_SUMMARY"
```

La version de Green Claude est fixée par `--branch v1.11.0`, et c'est volontaire. Sans cela, l'arrivée de nouvelles règles ferait bouger votre score alors que votre code n'a pas changé. Quand vous passerez à une version plus récente, attendez-vous à un petit décalage.

Si votre dépôt contient `.green-claude/decisions.md` ou `.green-claude/ignore`, committez-les : la CI en tiendra compte, comme sur votre machine.

## Peut-on faire échouer le job ?

Pas directement. `eco-audit.sh` rend le code `0` même quand il trouve des défauts, et aucune option ne change ce comportement. Gardez en tête qu'un motif trouvé n'est pas toujours une erreur.

Si vous voulez tout de même un seuil, `eco-audit.sh --findings` écrit une ligne tabulée par défaut, facile à compter dans votre propre script. Pour bloquer plus tôt, sur la machine de chaque développeur, utilisez le [hook pre-commit](recettes.md#auditer-avant-chaque-commit) en mode strict.

## Et l'évaluation RGESN ?

Gardez `eco-conformite.sh` pour la fin d'un développement et lancez-le à la main. La maturité d'un projet ne change pas à chaque commit, et le relancer sans cesse consommerait des ressources pour très peu d'information.

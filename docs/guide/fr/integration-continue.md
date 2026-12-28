---
layout: guide
lang: fr
ref: ci
order: 9
section: users
nav: "Intégration continue"
title: "Suivre l'écoconception dans GitHub Actions"
description: "Un workflow GitHub Actions qui calcule le score d'écoconception d'un dépôt à chaque pull request, sans clé d'API."
---

L'audit a besoin de `bash` et de `jq`. Il n'appelle pas Claude : votre CI n'a besoin d'aucune clé d'API.

## GitHub Actions

Ce workflow calcule le score du dépôt à chaque pull request et l'affiche dans le résumé du job.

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
        run: git clone --depth 1 --branch v1.10.0 https://github.com/Institut-du-Numerique-Responsable/green-claude.git "$RUNNER_TEMP/green-claude"
      - name: Calculer le score
        run: |
          set -o pipefail
          {
            echo '```'
            bash "$RUNNER_TEMP/green-claude/skills/green-claude/scripts/eco-score.sh"
            echo '```'
          } | tee -a "$GITHUB_STEP_SUMMARY"
```

## À savoir

- `--branch v1.10.0` fixe la version. De nouvelles règles changeraient votre score sans que le code bouge.
- `eco-audit.sh` rend le code `0` même quand il trouve des défauts. Il n'a pas d'option pour faire échouer un job. `eco-audit.sh --findings` donne une ligne tabulée par défaut, si vous voulez écrire votre propre seuil.
- Pour bloquer un défaut, utilisez le [hook pre-commit](recettes.md#auditer-avant-chaque-commit) en mode strict.
- Les fichiers `.green-claude/decisions.md` et `.green-claude/ignore` de votre dépôt s'appliquent aussi en CI. Versionnez-les.
- Lancez `eco-conformite.sh` à la main, à la fin d'un développement. Un lancement à chaque commit consomme des ressources pour peu d'information.

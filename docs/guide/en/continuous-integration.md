---
layout: guide
lang: en
ref: ci
order: 9
section: users
nav: "Continuous integration"
title: "Track eco-design in GitHub Actions"
description: "A GitHub Actions workflow that computes a repository's eco-design score on each pull request, with no API key."
---

The audit needs `bash` and `jq`. It does not call Claude, so your CI needs no API key.

## GitHub Actions

This workflow computes the repository score on each pull request and shows it in the job summary.

```yaml
name: Eco-design score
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
      - name: Fetch Green Claude
        run: git clone --depth 1 --branch v1.10.0 https://github.com/Institut-du-Numerique-Responsable/green-claude.git "$RUNNER_TEMP/green-claude"
      - name: Compute the score
        run: |
          set -o pipefail
          {
            echo '```'
            bash "$RUNNER_TEMP/green-claude/skills/green-claude/scripts/eco-score.sh"
            echo '```'
          } | tee -a "$GITHUB_STEP_SUMMARY"
```

## Good to know

- `--branch v1.10.0` pins the version. New rules would change your score while the code stays the same.
- `eco-audit.sh` returns `0` even when it finds defects. It has no option to fail a job. `eco-audit.sh --findings` prints one tab-separated line per defect if you want to write your own threshold.
- To block a defect, use the [pre-commit hook](recipes.md#audit-before-each-commit) in strict mode.
- The `.green-claude/decisions.md` and `.green-claude/ignore` files of your repository apply in CI too. Commit them.
- Run `eco-conformite.sh` by hand, at the end of a development. Running it on each commit uses resources for little information.

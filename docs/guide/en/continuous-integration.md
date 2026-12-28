---
layout: guide
lang: en
ref: ci
order: 9
section: users
nav: "Continuous integration"
title: "Track eco-design in GitHub Actions"
description: "A GitHub Actions workflow to copy: it shows the Green Claude eco-design score on every pull request, with no API key and no call to Claude."
---

You can run the Green Claude audit in continuous integration to see a repository's eco-design score on every pull request. The audit doesn't call Claude. It needs only `bash` and `jq`, so there is no API key to hand over to your CI.

## A GitHub Actions workflow

This one computes the score on each pull request and shows it in the job summary. Copy it into `.github/workflows/`:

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
        run: git clone --depth 1 --branch v1.11.0 https://github.com/Institut-du-Numerique-Responsable/green-claude.git "$RUNNER_TEMP/green-claude"
      - name: Compute the score
        run: |
          set -o pipefail
          {
            echo '```'
            bash "$RUNNER_TEMP/green-claude/skills/green-claude/scripts/eco-score.sh"
            echo '```'
          } | tee -a "$GITHUB_STEP_SUMMARY"
```

`--branch v1.11.0` pins the version of Green Claude on purpose. Otherwise, new rules would move your score even though your code hadn't changed. Expect a small shift when you upgrade.

If your repository has a `.green-claude/decisions.md` or `.green-claude/ignore` file, commit it. CI will take it into account, just as your own machine does.

## Can it fail the job?

Not directly. `eco-audit.sh` returns `0` even when it finds defects, and no option changes that. Remember that a pattern it finds isn't always a mistake.

If you do want a threshold, `eco-audit.sh --findings` prints one tab-separated line per defect, which is easy to count in a script of your own. To block defects earlier, on each developer's machine, use the [pre-commit hook](recipes.md#audit-before-each-commit) in strict mode.

## What about the RGESN evaluation?

Keep `eco-conformite.sh` for the end of a development, and run it by hand. A project's maturity doesn't change with every commit, and running it each time would use resources for very little information.

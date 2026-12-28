---
layout: guide
lang: en
ref: contributing
order: 11
section: contributors
nav: "Contributing"
title: "Contribute to Green Claude"
description: "Report a false positive, propose an eco-design rule, fix a guide page or translate: where to start and how to open a PR."
---

You can help Green Claude by reporting a false positive, proposing a rule with its source or fixing this guide. This page goes from choosing a contribution to the pull request.

## Choose a contribution

| You have | Do this |
| -------- | ------- |
| A wrong audit finding | [Report a false positive](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose), with a minimal example |
| A rule idea and a public source | Read [Write a rule](write-a-rule.md) |
| A mistake in this guide | Fix the page in `docs/guide/` and open a PR |
| A question | [Open a discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions) |
| A security flaw | Follow the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md), without a public issue |

## Set up your machine

You need `bash`, `jq`, `python3` and `ruby`. Fork the repository, then:

```bash
git clone https://github.com/YOUR-ACCOUNT/green-claude.git
cd green-claude
git checkout -b feature/my-rule
```

The scripts run on Bash 3.2, the version shipped with macOS. Avoid associative arrays and GNU-only options.

## Run the tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
bash skills/green-claude/scripts/test-eco-conformite.sh
bash hooks/test-audit-entrypoints.sh
bash hooks/test-cache.sh
python3 scripts/test-discovery.py
```

CI runs these tests on each PR, with other consistency checks.

## Open the pull request

1. Cover one topic per PR.
2. Cite the source of your rule: RGESN, GR491 or another recognised public reference.
3. Show code that triggers the rule and correct code that does not.
4. Wait for CI and a maintainer's review.

## Edit or translate this guide

The pages live in `docs/guide/fr/` and `docs/guide/en/`. The site publishes them, and a maintainer copies them to the GitHub wiki. Edit the files in the repository: the next copy overwrites any edit made in the wiki.

- Each page exists in both languages, with the same `ref` in its header. A test rejects a missing translation.
- After you add a page, run `python3 scripts/sync-discovery.py` to update the sitemap.
- After the merge, a maintainer runs `python3 scripts/publish-wiki.py --push`.

## Licence and conduct

Code is under Apache-2.0, rules and documentation under CC BY 4.0. By taking part, you accept the [code of conduct](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CODE_OF_CONDUCT.md) and the [governance](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/GOVERNANCE.md) (both in French).

The [contribution guide](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md) (in French) also covers releases.

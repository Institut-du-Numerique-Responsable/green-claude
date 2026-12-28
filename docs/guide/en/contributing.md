---
layout: guide
lang: en
ref: contributing
order: 11
section: contributors
nav: "Contributing"
title: "Contribute to Green Claude, with or without code"
description: "Report a false positive, propose a sourced rule, fix this guide or translate it: how to take part in Green Claude and open a pull request."
---

There are several ways to help Green Claude, and not all of them involve code. A clear description of a false positive is very useful to us, and so is rewriting a confusing sentence in this guide. If you want to go further, you can propose a rule, as long as it rests on a public source.

## Report or suggest something

If an audit finding looks wrong, [open an issue](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose) with the shortest code example you can. For a question, or an idea that is still vague, a [discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions) is a better place. Security flaws are reported privately, as described in the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md).

Mistakes in this guide can be fixed directly in `docs/guide/` with a pull request. And if you have a rule in mind, [Write a rule](write-a-rule.md) takes you from the choice of a source to the tests.

## Set up your machine

You will need `bash`, `jq`, `python3` and `ruby`. Fork the repository, then clone your copy and create a branch:

```bash
git clone https://github.com/YOUR-ACCOUNT/green-claude.git
cd green-claude
git checkout -b feature/my-rule
```

The scripts have to run on Bash 3.2, the version that ships with macOS. That rules out associative arrays and options found only in GNU tools.

## Run the tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
bash skills/green-claude/scripts/test-eco-conformite.sh
bash hooks/test-audit-entrypoints.sh
bash hooks/test-cache.sh
python3 scripts/test-discovery.py
```

Continuous integration runs these again on every pull request, along with other consistency checks. Running them locally first saves you from waiting to discover an error.

## Open the pull request

Keep to one topic per pull request. It is quicker to review, and one debated point doesn't hold up the others. If you are proposing a rule, cite its source (RGESN, GR491 or another recognised public reference) and show two examples: code that triggers it, and correct code that doesn't. A maintainer will review your work once CI has passed.

## Edit or translate this guide

The pages are in `docs/guide/fr/` and `docs/guide/en/`. The site publishes them, and a maintainer then copies them to the GitHub wiki. Always work on the files in the repository, because the next copy overwrites anything changed in the wiki itself.

Each page exists in French and in English, with the same `ref` in both headers, and a test reports a missing translation. If you add a page, run `python3 scripts/sync-discovery.py` to update the sitemap. After the merge, a maintainer publishes the wiki with `python3 scripts/publish-wiki.py --push`.

## Licence and project life

The code is under Apache-2.0, the rules and documentation under CC BY 4.0. By taking part, you accept the project's [code of conduct](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CODE_OF_CONDUCT.md) and [governance](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/GOVERNANCE.md). The [contribution guide](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md) goes into more detail, including how releases are made. All three are in French.

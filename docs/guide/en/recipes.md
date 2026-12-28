---
layout: guide
lang: en
ref: recipes
order: 5
section: users
nav: "Recipes"
title: "Green Claude audit commands, ready to copy"
description: "Audit a file, score a whole repository, accept a defect or check every commit: Green Claude commands with a short explanation of when to use each."
---

Here are the Green Claude commands you will need day to day, from auditing one file to checking every commit. You can ask Claude for any of this in your own words. The commands come in handy when you are working without it, or writing a script.

They assume that the repository is cloned in `~/green-claude` and that you are at the root of your own project. If you haven't cloned it yet:

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
```

## Audit files

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh src/api.js src/app.py
```

The command takes files, not folders. If you find the output too long, add `--compact` before the file names to get one line per finding.

## Read the rules of a language

Before writing some Python, you may want to know what the audit looks for in it:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules python
```

## Measure a whole repository

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-score.sh
```

This gives you a defect density for the repository. With `--json`, the result fits on one line that you can store to follow progress over time.

## Place a project against RGESN

Some of the criteria can't be seen in the code. This first command creates `.green-claude/conformite.json`, where you fill them in with a justification. If you declare a criterion `conforme` (compliant), you also need to provide proof.

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

Once the file is filled in, run the evaluation:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

The result is written, in French, to `CERTIFICAT-ECOCONCEPTION.md`. [RGESN evaluation](rgesn-evaluation.md) explains what the statuses mean.

## Accept a defect

Sometimes the audit is right in principle and you still have a good reason to leave the code alone. Write it down in `.green-claude/decisions.md`, at the root of your project, with the rule, the file and the reason:

```
ECO-CONT-01  docs/index.html  ACCEPTED  logo.jpg kept as the og:image fallback
ECO-SH-05    install.sh       TODO      two mktemp with no trap
```

`ACCEPTED` hides the rule for that file only. `TODO` keeps it visible, as a reminder of something you intend to fix later.

## Exclude files

Some files have no reason to be audited, such as test data or third-party code. List them in `.green-claude/ignore`, one pattern per line:

```
tests/fixtures/
```

## Audit before each commit

This Git hook checks what you are about to commit, whether Claude wrote it or you did:

```bash
cp -i ~/green-claude/hooks/green-claude-pre-commit.sh .git/hooks/pre-commit
```

With `-i`, `cp` asks before overwriting a hook you already have. The hook uses the audit from the installed plugin or skill; if it can't find one, it does nothing.

By default it warns you and lets the commit through. If you would rather have defects block the commit, use strict mode:

```bash
GREEN_CLAUDE_STRICT=1 git commit -m "Add pagination"
```

## Shorten the messages

Once you know the rules well, Green Claude's explanations get repetitive. You can cut them down in `~/.claude/settings.json`, then restart Claude Code:

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "all" }
}
```

The audit still detects the same defects and simply says less about them. [Token sobriety](token-sobriety.md#lean-mode) lists the other values.

## Load the rules more often

If Claude keeps forgetting about Green Claude, a line in your `CLAUDE.md` will remind it when to use it. The README has [one you can copy](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.md#loading-the-skill-at-the-right-time-a-line-in-claudemd).

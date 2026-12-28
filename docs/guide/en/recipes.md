---
layout: guide
lang: en
ref: recipes
order: 5
section: users
nav: "Recipes"
title: "Eco-design audit commands to copy"
description: "Audit files, score a repository, accept a defect, set up a pre-commit hook: Green Claude commands ready to copy."
---

The commands expect a clone of Green Claude in `~/green-claude`:

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
```

Run them from the root of your project. You can also ask Claude for the same thing in your own words.

## Audit files

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh src/api.js src/app.py
```

Add `--compact` before the files to get one line per finding. The command expects files, not a folder.

## Read the rules of a language

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules python
```

## Measure a whole repository

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-score.sh
```

Add `--json` to get one line you can keep in a history.

## Place a project against RGESN

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

The command creates `.green-claude/conformite.json`. Fill in the criteria that code does not show, with a justification. A `conforme` (compliant) criterion also needs a proof. Then:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

The script writes the result, in French, to `CERTIFICAT-ECOCONCEPTION.md`. [RGESN evaluation](rgesn-evaluation.md) explains the statuses and the calculation.

## Accept a defect

Create `.green-claude/decisions.md` at the root of your project:

```
ECO-CONT-01  docs/index.html  ACCEPTED  logo.jpg kept as the og:image fallback
ECO-SH-05    install.sh       TODO      two mktemp with no trap
```

`ACCEPTED` hides this rule for this file. `TODO` keeps it visible.

## Exclude files

Create `.green-claude/ignore`, with one pattern per line:

```
tests/fixtures/
```

## Audit before each commit

```bash
cp -i ~/green-claude/hooks/green-claude-pre-commit.sh .git/hooks/pre-commit
```

`cp -i` warns you if a hook already exists. The Green Claude hook looks for the audit in the installed plugin or skill; without them, it does nothing.

It warns and lets the commit through. To block on a defect:

```bash
GREEN_CLAUDE_STRICT=1 git commit -m "Add pagination"
```

## Shorten the messages

Do you know the rules and find Green Claude too talkative? Add this to `~/.claude/settings.json`, then restart Claude Code:

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "all" }
}
```

Detection does not change. [Token sobriety](token-sobriety.md#lean-mode) lists the other values.

## Load the rules more often

Add a line to your `CLAUDE.md` to tell Claude when to use Green Claude. Copy [the one in the README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.md#loading-the-skill-at-the-right-time-a-line-in-claudemd).

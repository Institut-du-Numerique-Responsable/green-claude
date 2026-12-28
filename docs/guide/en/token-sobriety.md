---
layout: guide
lang: en
ref: tokens
order: 8
section: users
nav: "Token sobriety"
title: "How to use fewer tokens in Claude Code"
description: "Why a Claude Code session grows, which habits keep it light, and how Green Claude's 30 NR-TOK rules and lean mode help you use fewer tokens."
---

A coding assistant has a cost too. On every exchange, Claude processes your request, the files it has read, the output of commands and its own reply, so fewer tokens mean less computation. Green Claude devotes 30 rules to this, named NR-TOK, along with 13 tips on using Claude Code.

## What you can do

Much of it comes down to how you work. A conversation keeps everything that was said in it, so if you move to another subject without starting afresh, Claude carries the old one along. Type `/clear` when you change tasks. If a task is long and you need the context, `/compact`, followed by what to keep, holds on to the essentials.

When Claude heads in the wrong direction, correcting it message after message makes the session heavier. Going back with `/rewind` and rephrasing usually works better. And if you find yourself making the same correction in every session, write it down once in `CLAUDE.md`.

Being specific helps as well. If you know which file is involved, name it, and Claude won't have to search. If you expect a particular result, give the command that checks it.

## What the rules ask of Claude

| Family | Rules | Example |
| ------ | ----- | ------- |
| Answers | NR-TOK-001 to 006 | Answer first, with no closing recap |
| Context | NR-TOK-007 to 014 | Search before reading a whole file |
| Operations | NR-TOK-015 to 022 | Find the cause before editing |
| Models | NR-TOK-023 to 026 | Size the model to the task |
| Quality and measurement | NR-TOK-027 to 030 | Never trade security for tokens |

The last family sets a limit: saving tokens is no excuse for poor work. To read all 30 rules:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules tokens
```

## Lean mode

Green Claude adds text to your sessions too, through its reminders and explanations. That is useful at first and less so once you know the rules. You can make it quieter in `~/.claude/settings.json`, then restart Claude Code:

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "report,audit" }
}
```

| Value | What you turn off |
| ----- | ----------------- |
| `report` | The report at the end of each task |
| `brief` | The reminder of three questions before a code request |
| `audit` | The detail of the audit hook's findings, which keeps one line per defect |
| `all` | All three |

The defects it detects stay the same.

## Why we don't show a CO₂ figure

Turning tokens into grams of CO₂ would be tempting, but the result depends on caching, model size, hardware and the electricity used, none of which we know. So Green Claude gives no figure. If another tool offers you one, ask how it was calculated.

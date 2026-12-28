---
layout: guide
lang: en
ref: tokens
order: 8
section: users
nav: "Token sobriety"
title: "Reduce the tokens Claude Code uses"
description: "The 30 NR-TOK rules, useful habits in Claude Code and Green Claude's lean mode for shorter sessions."
---

Claude processes tokens on each exchange: your request, the files it reads, command output, its answer. Fewer tokens mean less computation. Green Claude holds 30 rules on this topic, named NR-TOK, and 13 usage practices.

## Your habits

| Situation | Do this |
| --------- | ------- |
| You switch to another task | Type `/clear` |
| You continue a long, related task | Type `/compact` followed by what to keep |
| Claude goes in the wrong direction | Go back with `/rewind`, then rephrase |
| You repeat the same correction | Write the rule in `CLAUDE.md` |
| You know which file matters | Name it in the request |
| You expect a precise result | Give the command that checks it |

## The rules Claude follows

| Family | Rules | Example |
| ------ | ----- | ------- |
| Answers | NR-TOK-001 to 006 | Answer first, with no closing recap |
| Context | NR-TOK-007 to 014 | Search before reading a whole file |
| Operations | NR-TOK-015 to 022 | Find the cause before editing |
| Models | NR-TOK-023 to 026 | Size the model to the task |
| Quality and measurement | NR-TOK-027 to 030 | Never trade security for tokens |

To read them all:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules tokens
```

## Lean mode

Green Claude adds text to your sessions too. That text helps at first. Once you know the rules, turn it off in `~/.claude/settings.json`, then restart Claude Code:

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "report,audit" }
}
```

| Value | What you turn off |
| ----- | ----------------- |
| `report` | The report at the end of each task |
| `brief` | The reminder of three questions before a code request |
| `audit` | The detail of the audit hook's findings. It keeps one line per defect |
| `all` | All three |

Detection does not change.

## Tokens and carbon

Green Claude does not convert tokens into grams of CO₂. Caching, model size, hardware and the electricity mix weigh too much on the result. Be wary of a figure given without a method.

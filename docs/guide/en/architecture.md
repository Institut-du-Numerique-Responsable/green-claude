---
layout: guide
lang: en
ref: architecture
order: 13
section: contributors
nav: "Engine architecture"
title: "Green Claude architecture for contributors"
description: "How Green Claude is built: the skill Claude reads, the steps of the Bash audit engine, the optional hooks and the files generated from the rules."
---

Green Claude is made of a skill that Claude reads, an audit engine written in Bash and a few optional hooks. Nothing is compiled: Bash, awk and jq are enough to run it, and Python only generates documents. This page helps contributors find where to make a change and explains some of the choices behind the code.

## Where things are

| Folder | Content |
| ------ | ------- |
| `skills/green-claude/SKILL.md` | The instructions Claude reads |
| `skills/green-claude/rules/` | The rules, in JSON. The audit reads them, the language pages derive from them |
| `skills/green-claude/scripts/` | The audit, the score, the RGESN evaluation and their tests |
| `skills/green-claude/references/` | The frameworks Claude opens for the task |
| `hooks/` | The scripts Claude Code or Git runs |
| `docs/` | The site, including this guide |
| `annuaire/` | The Markdown edition for Anthropic's plugin directory, generated |
| `scripts/` | Generators and consistency checks |

## What happens during an audit

For each file, `eco-audit.sh` goes through five steps:

1. It picks the rules from the file extension. A `.tsx` file, for example, loads those for JavaScript, React, Solid and Angular.
2. It removes comments and, in HTML, the text between tags, while keeping the original line numbers.
3. It searches for the `patterns` with `grep -E`. When a defect spans several lines, a `detect-*.awk` detector reads the original file.
4. For images and fonts, an `inspect-*.sh` script reads the real weight of the file, if it can find it.
5. It drops the files listed in `.green-claude/ignore` and the defects marked `ACCEPTED` in `.green-claude/decisions.md`.

The engine never calls an AI model, so the same file always gives the same result and costs no tokens. The price is that a pattern knows nothing about context. The audit offers candidates, and the `note` field of each rule says where it can go wrong.

## What the audit prints

With no option, you get the detail of each defect. `--compact` reduces it to one line, which is handy for sorting. `--findings` is meant for programs and separates state, rule, file, line and detail with tabs. `eco-conformite.sh` reads that output, then maps the defects to criteria through `rgesn_ref`.

| Exit code | Meaning |
| --------- | ------- |
| `0` | The audit ran, even if it found defects |
| `1` | Usage error, or `jq` missing |
| `2` | Unreadable file or unknown option |

## The hooks

Installing the plugin turns none of them on; users pick the ones they want.

| Script | Event | Detail |
| ------ | ----- | ------ |
| `green-claude-audit.sh` | `PostToolUse` on `Write`, `Edit`, `MultiEdit` | Audits the added text. Exits with code 2 to send the defects back to Claude |
| `green-claude-brief.sh` | `UserPromptSubmit` | Reacts to code requests, stays silent on questions |
| `green-claude-cache.sh`, `green-claude-cache-save.sh` | `UserPromptSubmit`, `Stop` | Handle requests that start with `[cache] ` |
| `green-claude-pre-commit.sh` | Git `pre-commit` | Audits the staged content, even if your working copy differs |

The audit hook looks only at the text that was added. If it read the whole file, Claude would also receive defects that were there before its edit.

## The generated files

| Command | Produces |
| ------- | -------- |
| `generate-language-docs.py` | `docs/languages/` |
| `sync-discovery.py` | `sitemap.xml`, `ai.json`, the metadata of the home page |
| `rgesn-crosswalk.py` | The criterion-to-rule table in `references/rgesn-2024.md` |
| `build-directory-edition.py` | `annuaire/` |
| `publish-wiki.py` | The GitHub wiki, from `docs/guide/` |

Claude itself doesn't open the JSON rule files. It asks for a compact view of one language at a time, with an option such as `--rules python`, which keeps its context from filling up for nothing.

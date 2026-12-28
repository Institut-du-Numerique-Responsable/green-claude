---
layout: guide
lang: en
ref: architecture
order: 13
section: contributors
nav: "Engine architecture"
title: "Green Claude architecture: skill, audit engine and hooks"
description: "Repository layout, steps of the eco-audit.sh engine, hooks and generated files: the internals for contributors."
---

Green Claude combines three parts: a skill that Claude reads, an audit engine in Bash and optional hooks. This page describes their folders, the path of an audit and the design choices.

## The repository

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

The project has no build step. It uses Bash, awk and jq at runtime, and Python for the generators.

## The path of an audit

`eco-audit.sh` handles a file in five steps:

1. **Rule selection.** The extension gives the languages. A `.tsx` loads JavaScript, React, Solid and Angular.
2. **Cleaning.** The script strips comments and, in HTML, the text between tags. It keeps the original line numbers.
3. **Detection.** `grep -E` searches for the `patterns`. A `detect-*.awk` detector reads the original file when a defect spans several lines.
4. **Measurement.** For images and fonts, an `inspect-*.sh` script reads the real file weight when it finds the file.
5. **Filtering.** The script drops the files in `.green-claude/ignore` and the `ACCEPTED` defects in `.green-claude/decisions.md`.

## The outputs

| Option | For |
| ------ | --- |
| none | Reading the detail of each defect |
| `--compact` | Sorting: one line per defect |
| `--findings` | A program: state, rule, file, line and detail, separated by tabs |

`eco-conformite.sh` reads `--findings`, then maps defects to criteria through `rgesn_ref`.

Audit exit codes: `0` when it ran, even with defects; `1` for a usage error or missing `jq`; `2` for an unreadable file or an unknown option.

## The hooks

| Script | Event | Detail |
| ------ | ----- | ------ |
| `green-claude-audit.sh` | `PostToolUse` on `Write`, `Edit`, `MultiEdit` | Audits the added text. Exits with code 2 to send the defects back to Claude |
| `green-claude-brief.sh` | `UserPromptSubmit` | Reacts to code requests, stays silent on questions |
| `green-claude-cache.sh`, `green-claude-cache-save.sh` | `UserPromptSubmit`, `Stop` | Handle requests that start with `[cache] ` |
| `green-claude-pre-commit.sh` | Git `pre-commit` | Audits the staged content, even if your working copy differs |

The audit hook reads the added text rather than the whole file. Claude therefore does not receive defects that predate its edit.

## The generated files

| Command | Produces |
| ------- | -------- |
| `generate-language-docs.py` | `docs/languages/` |
| `sync-discovery.py` | `sitemap.xml`, `ai.json`, the metadata of the home page |
| `rgesn-crosswalk.py` | The criterion-to-rule table in `references/rgesn-2024.md` |
| `build-directory-edition.py` | `annuaire/` |
| `publish-wiki.py` | The GitHub wiki, from `docs/guide/` |

## Choices to know

- **No model in detection.** The same file gives the same result, at no token cost.
- **Candidates, not verdicts.** A pattern does not know the context. The `note` field gives its limits.
- **Rules loaded on demand.** Claude reads a compact view (`--rules python`), not the JSON files.
- **Optional hooks.** Installing the plugin enables none of them.

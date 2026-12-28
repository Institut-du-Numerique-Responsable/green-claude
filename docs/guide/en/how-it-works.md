---
layout: guide
lang: en
ref: how
order: 3
section: users
nav: "How it works"
title: "How Green Claude reduces the impact of AI-written code"
description: "Skill, eco-design rules, local audit and hooks: what Green Claude contains and what it does not do."
---

Green Claude acts at two moments: it gives Claude eco-design rules before the code is written, then a script on your machine searches for known defects.

## Two moments

| Moment | Who acts | What happens |
| ------ | -------- | ------------ |
| Before and during writing | Claude, with the skill | Claude reads the rules the task needs and applies them |
| After writing | The audit, on your machine | A script searches the code for known patterns, without calling a model |

Claude can forget a rule. The audit reads the code without relying on Claude, but it finds only the patterns it knows.

## The rules

| Rule set | Count | Example |
| -------- | ----- | ------- |
| General | 131 | Paginate a list, compress images, justify the use of AI |
| Per language or framework | 137 | In Python, avoid Django N+1 queries |
| Claude Code usage | 13 | Start a fresh session for a new task |
| Token sobriety | 30 | Search before reading a whole file |

The general rules follow the 9 families of [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), the French eco-design framework for digital services, plus one family on hosting for AI. Each rule cites an RGESN criterion and a [GR491](https://gr491.isit-europe.org/) family.

The audit loads the rules of a language for the files of that language only. Some rules cover organisation or hosting, which code does not show: they serve as a checklist. Type `/green-claude` to browse it.

## The tools

| Tool | Role |
| ---- | ---- |
| `eco-audit.sh` | Lists the defects of a file |
| `eco-score.sh` | Computes a defect density to track over time |
| `eco-conformite.sh` | Places the repository on the 78 RGESN criteria (in testing) |

## The hooks

Claude Code or Git runs these scripts without waiting for the model to decide. You choose which ones to enable.

| Hook | When | Effect |
| ---- | ---- | ------ |
| Audit | After Claude writes code | Sends the defects back to Claude |
| Brief | Before a code request | Recalls three design questions |
| Cache | On a question that starts with `[cache] ` | Reuses an answer for one hour |
| Pre-commit | On `git commit` | Also audits the code you write |

`install.sh` offers the first three. [Recipes](recipes.md#audit-before-each-commit) covers the last one.

## What Green Claude does not do

- It measures neither energy nor carbon.
- It does not certify RGESN compliance.
- It does not guarantee that Claude applies a rule in each answer.

## Go further

- [Frameworks](frameworks.md): the texts the rules cite
- [Engine architecture](architecture.md): the internals, for contributors

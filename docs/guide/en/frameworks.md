---
layout: guide
lang: en
ref: frameworks
order: 7
section: users
nav: "Frameworks"
title: "RGESN, GR491, RGAA, Opquast: what each is for"
description: "Which frameworks Green Claude checks in your code, which ones Claude consults depending on your request, and what a person still has to verify."
---

Green Claude's audit rules are based on two eco-design frameworks, RGESN 2024 and GR491. For accessibility, responsible AI or web quality, Claude has other texts at hand, namely RGAA, RIA31 and Opquast, which it consults when your request calls for them. Only the first two feed an automatic check.

## The frameworks behind the audit

[RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/) is the French public framework for eco-design, backed by Arcep, Arcom, ADEME, DINUM, CNIL and Inria. Green Claude has at least one rule for each of its 78 criteria. [GR491](https://gr491.isit-europe.org/), published by the Institut du Numérique Responsable (ISIT), covers more ground, and every rule is attached to one of its families. Some rules also draw on the [Green Software Foundation](https://greensoftware.foundation/) and the [W3C Web Sustainability Guidelines](https://w3c.github.io/sustainableweb-wsg/).

Having a rule for each criterion doesn't mean everything is checked automatically. Many criteria are about how a project is run or where it is hosted, and the code is silent on that. For those, the rule serves as a reminder of what to look at.

## The ones Claude consults for a given task

No script checks the texts below. Claude opens the relevant file when your request falls within its scope, takes it into account and cites the entry number so you can find it. The files are in French.

| Your task | Framework | Example citation |
| --------- | --------- | ---------------- |
| Create or change an interface | [RGAA 5](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgaa-5.md), French accessibility framework, in beta | `RGAA 5 11.1` |
| Add an AI feature | [RIA31](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/ria31.md), ethical and responsible AI | `RIA31 25` |
| Build a public page | [Opquast](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-ecoconception.md), 35 eco-design rules | `Opquast 124` |
| Work on e-mail, printing or hardware | [Opquast checklists](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-checklists.md) | `Opquast Green IT 53` |
| Follow an INR commitment | [Digital responsibility and AI charters](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/chartes-inr.md) | |

If you are preparing a French accessibility statement, note that RGAA 5 is still in beta and RGAA 4.1.2 remains the version in force.

## What you still have to check yourself

Neither the script nor Claude can verify everything. Contrast has to be measured on the rendered page, a screen reader journey has to be tried, and hosting information has to come from your provider. Claude will point these out to you, and checking them is up to you.

## From a criterion to a rule, and back

Starting from an RGESN criterion, [this table](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2024.md) (in French) gives the matching Green Claude rules. In the other direction, `--rules` prints the criterion at the end of each line. For the backend rules, for instance:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules backend
```

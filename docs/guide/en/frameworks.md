---
layout: guide
lang: en
ref: frameworks
order: 7
section: users
nav: "Frameworks"
title: "RGESN, GR491, RGAA, RIA31, Opquast: the frameworks behind Green Claude"
description: "What Green Claude checks in code, what Claude applies by reading and what needs a human, framework by framework."
---

Green Claude bases its audit rules on RGESN 2024 and GR491. Claude also opens RGAA, RIA31, Opquast and the INR charters when the task calls for them.

## What the audit checks

The general rules and the language rules point to two frameworks:

| Framework | Publisher | Use in Green Claude |
| --------- | --------- | ------------------- |
| [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/) | Arcep, Arcom, ADEME, DINUM, CNIL, Inria (France) | At least one rule for each of the 78 criteria |
| [GR491](https://gr491.isit-europe.org/) | Institut du Numérique Responsable (ISIT) | One family attached to each rule |

Some rules also draw on the [Green Software Foundation](https://greensoftware.foundation/) and the [W3C Web Sustainability Guidelines](https://w3c.github.io/sustainableweb-wsg/).

A rule linked to a criterion is not enough to verify it. Many criteria cover organisation or hosting: for those, the rule serves as a checklist.

## What Claude reads for the task

No script checks the texts below. Claude opens the right file when your request falls in its scope, applies it and cites the entry number. The files are in French.

| Your task | Framework | Example citation |
| --------- | --------- | ---------------- |
| Create or change an interface | [RGAA 5](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgaa-5.md), French accessibility framework, in beta | `RGAA 5 11.1` |
| Add an AI feature | [RIA31](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/ria31.md), ethical and responsible AI | `RIA31 25` |
| Build a public page | [Opquast](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-ecoconception.md), 35 eco-design rules | `Opquast 124` |
| Work on e-mail, printing or hardware | [Opquast checklists](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/opquast-checklists.md) | `Opquast Green IT 53` |
| Follow an INR commitment | [Digital responsibility and AI charters](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/chartes-inr.md) | |

For a French accessibility statement, RGAA 4.1.2 remains the version in force.

## What needs a human

You measure a contrast, test with a screen reader, ask your provider for a hosting proof. Claude lists these points; you check them.

## Find the rule behind a criterion

The [RGESN 2024 table](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2024.md) (in French) gives the Green Claude rules for each criterion. The other way round, `--rules` prints the criterion at the end of each line:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules backend
```

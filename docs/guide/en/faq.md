---
layout: guide
lang: en
ref: faq
order: 10
section: users
nav: "FAQ"
title: "Green Claude FAQ: rules, audit, privacy, RGESN"
description: "False positives, tokens, privacy, licence, RGESN compliance: answers to common questions about Green Claude."
---

This page answers common questions about Green Claude: rules not applied, an audit that fails, false positives, privacy, tokens and RGESN compliance.

## Why does Claude not apply the rules?

Claude chooses whether to load the skill. Tell it "apply Green Claude", or [add a line to your `CLAUDE.md`](recipes.md#load-the-rules-more-often). The [audit hook](getting-started.md#4-audit-each-write-optional) checks the code without waiting for that choice.

## Why does the audit not start?

Check that `jq` answers: `jq --version`. If not, install it with `brew install jq` or `sudo apt install jq`.

## What if the audit prints `File not found or unreadable`?

You gave a folder or a wrong path. `eco-audit.sh` expects files. For a whole repository, use `eco-score.sh`.

## What if the audit reports correct code?

The audit searches for patterns and can be wrong. [Record your decision](recipes.md#accept-a-defect) to hide this finding, then [report the false positive](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose).

## Why does the skill appear twice?

You installed the plugin and a copy in `~/.claude/skills/green-claude`. Keep the plugin and delete the copy.

## Why does my hook ignore new features?

`install.sh` copies the hooks to `~/.claude/hooks/`. After you update the repository, run `./install.sh` again.

## Does Green Claude send my code anywhere?

No. The audit scripts run on your machine, with no network call and no telemetry. Claude Code sends your code to Anthropic, as in any session. See the [privacy page](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/PRIVACY.md).

## Does Green Claude use tokens?

Yes: `SKILL.md` adds about 22 KB to the context, and Claude reads the audit findings. Detection uses none. [Token sobriety](token-sobriety.md) explains how to reduce the rest.

## Is my project RGESN compliant if the audit finds nothing?

You cannot conclude that. Many criteria cover organisation, hosting or design, which the audit does not see.

## Can I use Green Claude for clients?

Yes. The Apache-2.0 (code) and CC BY 4.0 (rules and documentation) licences allow commercial use. If you redistribute the project, keep the notices and the attribution. See the [licence](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/LICENSE).

## Is there a version for other assistants?

INR develops [regles-ecoconception-ia](https://github.com/Institut-du-Numerique-Responsable/regles-ecoconception-ia), a portable version of the rules.

## Where can I ask another question?

- Usage question: [open a discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions)
- Bug or new rule: [open an issue](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose)
- Security flaw: follow the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md), without a public issue

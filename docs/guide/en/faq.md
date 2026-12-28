---
layout: guide
lang: en
ref: faq
order: 10
section: users
nav: "FAQ"
title: "Green Claude FAQ: rules, privacy, tokens, RGESN"
description: "Ignored rules, false positives, where your code goes, token use, commercial use and RGESN compliance: common questions about Green Claude answered."
---

These are the questions people often ask about Green Claude: why Claude sometimes ignores the rules, what to do about a false positive, where your code goes, what the tool uses and what it lets you say about RGESN. If yours is missing, the links at the bottom of the page will reach us.

## Why does Claude not apply the rules?

Because Claude decides when to load them, and it doesn't always think of it. The simplest fix is to tell it "apply Green Claude". To avoid repeating yourself, [add a line to your `CLAUDE.md`](recipes.md#load-the-rules-more-often). You can also turn on the [audit hook](getting-started.md#audit-what-claude-writes-automatically), which checks the code whatever Claude decided.

## Why does the audit not start?

Most of the time, `jq` is missing. Type `jq --version`, and if the command is unknown, install it with `brew install jq` or `sudo apt install jq`.

## What if the audit prints `File not found or unreadable`?

Check the path. Either it is wrong, or it points to a folder when `eco-audit.sh` expects files. To look at a whole repository, use `eco-score.sh` instead.

## What if the audit reports correct code?

[Record your decision](recipes.md#accept-a-defect) in the project and the finding will go away. The audit looks for patterns, and it does get things wrong. If you think the rule itself is badly designed, [report the false positive](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose), because that is how we improve it.

## Why does the skill appear twice?

You probably installed the plugin when a copy already existed in `~/.claude/skills/green-claude`. Keep the plugin and delete the copy.

## Why does my hook ignore new features?

Because it is a copy. `install.sh` puts the hooks in `~/.claude/hooks/`, and updating the repository doesn't touch them. Run `./install.sh` again after each update.

## Does Green Claude send my code anywhere?

No. The audit scripts run on your machine, with no network call and no telemetry. Claude Code does send your code to Anthropic, as it does in any session, with or without Green Claude. The [privacy page](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/PRIVACY.md) has the details.

## Does Green Claude use tokens?

Yes. The `SKILL.md` file adds about 22 KB to the context, and Claude reads the audit findings. Detection itself uses none, since it calls no model. [Token sobriety](token-sobriety.md) explains how to reduce the rest.

## Is my project RGESN compliant if the audit finds nothing?

You can't conclude that. Many criteria are about organisation, hosting or the design of the service, and the audit reads only code. [RGESN evaluation](rgesn-evaluation.md) shows how to take the rest into account.

## Can I use Green Claude for clients?

Yes, commercial use is allowed. The code is under Apache-2.0, the rules and documentation under CC BY 4.0. If you redistribute the project, keep the notices and the attribution. The full text is in the [licence](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/LICENSE).

## Is there a version for other assistants?

Yes. INR maintains [Green Skill](https://github.com/Institut-du-Numerique-Responsable/green-skill), a portable version of the rules for several assistants.

## Where can I ask another question?

For a question about using the tool, [open a discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions). For a bug or a rule idea, [open an issue](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose). If you think you have found a security flaw, please keep it out of public issues and follow the [security policy](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md).

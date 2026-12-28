---
layout: guide
lang: en
ref: start
order: 2
section: users
nav: "Getting started"
title: "Install Green Claude in Claude Code"
description: "Install the Green Claude eco-design plugin, make a first request to Claude Code and audit a file."
---

You install Green Claude in Claude Code with two `/plugin` commands. Claude then applies the eco-design rules while it writes, and you can ask it to audit a file.

## 1. Install

You need [Claude Code](https://claude.com/claude-code), and `jq` for the audit (`brew install jq` or `sudo apt install jq`).

In Claude Code, type these two commands:

```
/plugin marketplace add Institut-du-Numerique-Responsable/green-claude
/plugin install green-claude@green-claude
```

Do you use Claude.ai or the API? Follow [this README section](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.md#claudeai-and-claude-api).

## 2. Work as usual

Ask Claude for your feature. Claude decides whether to load the rules. To make sure it applies them, say so:

> Add a page that lists the orders. Apply Green Claude.

## 3. Audit a file

> Eco-design audit of `src/api.js`

Claude runs the audit and comments on the findings. [Read an audit](read-an-audit.md) helps you sort them.

## 4. Audit each write (optional)

The plugin enables no hook. To audit each code file Claude writes, clone the repository and run the installer:

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
cd ~/green-claude
./install.sh
```

The installer asks its questions in French. Answer `o` (yes) to the one about the audit hook (`hook d'audit`), then restart Claude Code. The installer detects the plugin and does not copy the skill a second time.

## Next

- [How it works](how-it-works.md)
- [Recipes](recipes.md): repository score, pre-commit, team decisions
- [RGESN evaluation](rgesn-evaluation.md) of a project

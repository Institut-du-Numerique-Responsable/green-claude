---
layout: guide
lang: en
ref: start
order: 2
section: users
nav: "Getting started"
title: "Install Green Claude in Claude Code"
description: "Add the Green Claude eco-design plugin to Claude Code with two commands, try it on a first request, then audit a file you have already written."
---

You install Green Claude from inside Claude Code, with two commands. After that you keep working the way you do now: Claude takes the eco-design rules into account as it writes, and you can ask it to audit a file whenever you like.

## Install the plugin

You need [Claude Code](https://claude.com/claude-code). The audit also relies on `jq`, a small tool that reads JSON. If you don't have it, run `brew install jq` on macOS or `sudo apt install jq` on Debian and Ubuntu.

Open Claude Code and type:

```
/plugin marketplace add Institut-du-Numerique-Responsable/green-claude
/plugin install green-claude@green-claude
```

The steps are different for Claude.ai and the API; you will find them [in the README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.md#claudeai-and-claude-api).

## Make a first request

Ask Claude for whatever you need, as usual. Claude decides for itself when to load the rules, and sometimes it doesn't think of it. While you are getting used to the plugin, it helps to say so:

> Add a page that lists the orders. Apply Green Claude.

Look at what changes in the code. The list should be paginated, and the query should ask only for the columns on screen.

## Audit a file

You can also start from code that already exists:

> Eco-design audit of `src/api.js`

Claude runs the audit script and comments on what it found. Not everything will need fixing, and [Read an audit](read-an-audit.md) helps you decide.

## Audit what Claude writes automatically

By default, the audit runs only when you ask for it. If you would rather have it run after each code file Claude writes, you need to turn on a hook. The plugin leaves that choice to you, and the install script takes care of it:

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
cd ~/green-claude
./install.sh
```

The script asks its questions in French. Answer `o` (yes) when it offers the audit hook (`hook d'audit`), then restart Claude Code. It notices that the plugin is already there and doesn't install the rules a second time.

## Where to go from here

[How it works](how-it-works.md) describes what happens behind the scenes. If you mostly want commands to copy, go to the [recipes](recipes.md), which also cover repository scores and team decisions.

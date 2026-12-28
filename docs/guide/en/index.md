---
layout: guide
lang: en
ref: home
order: 1
section: users
nav: "Home"
title: "Green Claude guide: eco-design with Claude Code"
description: "Install Green Claude, audit code for eco-design, assess a project against RGESN 2024 and help improve the rules: the guide to the Claude Code plugin."
---

Green Claude is a plugin for [Claude Code](https://claude.com/claude-code) that helps it write leaner code: fewer queries, lighter pages, and no processing that runs for nothing.

AI assistants are good at producing code that works. They rarely stop to ask what that code will cost once it is in production, so you end up with a whole table loaded to show twenty rows, or a library added to format one date. Green Claude gives Claude rules that steer it away from those choices, then checks the result with a script that runs on your machine.

[![Video: Green Claude demo in 2 minutes, silent, with French captions](https://institut-du-numerique-responsable.github.io/green-claude/assets/video/green-claude-demo-poster.webp)](https://institut-du-numerique-responsable.github.io/green-claude/#demo)

## Where to start

If you are new here, [install the plugin](getting-started.md) first; it takes two commands. [How it works](how-it-works.md) then explains what it does for you, and where it stops.

Once you have run an audit, [Read an audit](read-an-audit.md) helps you tell the real problems from the ones that can wait. The [recipes](recipes.md) cover everyday needs such as auditing a whole repository or checking every commit, and the [FAQ](faq.md) is the place to look when something misbehaves.

Other pages deal with more specific needs:

- [assessing a project against RGESN 2024](rgesn-evaluation.md), the French eco-design framework;
- [tracking a score on every pull request](continuous-integration.md);
- [reducing the tokens Claude Code uses](token-sobriety.md);
- [understanding the frameworks](frameworks.md) the rules refer to.

## Taking part

Green Claude is open source, and you can help without writing code. Telling us about a rule that gets it wrong, or fixing a translation, is a real contribution. [Contributing](contributing.md) explains how. To add a rule, read [Write a rule](write-a-rule.md); to find your way around the code, read [Engine architecture](architecture.md).

## Further reading

This guide sticks to the essentials. The [README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.md) describes every option, and the [language pages](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/docs/languages/README.md) list the rules for the 24 languages and frameworks covered. Each release is described in the [changelog](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CHANGELOG.md), which is in French.

---
layout: guide
lang: en
ref: how
order: 3
section: users
nav: "How it works"
title: "How Green Claude makes AI-written code leaner"
description: "Rules that Claude reads before writing, a local audit that checks the result, optional hooks: how Green Claude works and what it cannot promise."
---

Green Claude steps in twice. Before writing, Claude reads eco-design rules and takes them into account. Once the code exists, a script on your machine goes through it and reports the defects it recognises.

You need both. Claude understands what you are asking for and can adapt a rule to the situation, but it can also forget one. The script never forgets what it knows, although all it does is look for specific patterns in the text of the code. It has no idea what your application is for.

## The rules

There are 131 general rules, which apply to any project: paginate a list, compress images, ask whether a feature really needs AI. Another 137 belong to a particular language or framework, such as the one that helps you avoid N+1 queries in Django. Claude loads only those for the language it is working on.

The general rules follow the nine themes of [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), the French public framework for eco-designed digital services, plus one more on AI hosting. Each rule cites the RGESN criterion and the [GR491](https://gr491.isit-europe.org/) family it comes from, so you can go back to the source.

The project also includes 13 rules on using Claude Code and 30 on [token use](token-sobriety.md), since the assistant has a cost of its own.

Some rules concern hosting or the way a project is run. Code says nothing about those, so no script can check them. Type `/green-claude` to go through them with Claude as a list of points to consider.

## The audit

Three scripts read your code without calling an AI model:

- `eco-audit.sh` lists the defects in a file. This is the one you will use most.
- `eco-score.sh` relates the number of defects to the amount of code. The figure means little by itself, but it shows whether a project is improving from month to month.
- `eco-conformite.sh` places a repository on the 78 RGESN criteria. It is still being tested.

## The hooks

A hook is a script that Claude Code or Git runs by itself at a given moment, so that nobody has to remember to do it. None is active until you choose it.

The audit hook is the most useful: as soon as Claude writes a code file, it sends back the defects it found. The brief hook comes earlier and raises three design questions before a request for code. The cache hook keeps an answer for one hour and reuses it if you ask the same question again, starting with `[cache] `. The `install.sh` script offers you these three.

A fourth hook plugs into Git and checks each commit, including code you wrote yourself. The [recipes](recipes.md#audit-before-each-commit) explain how to set it up.

## What not to expect from it

Green Claude measures neither energy nor carbon. It spots practices known to waste resources; to put a figure on what you saved, you have to measure your own application.

It doesn't issue RGESN compliance certificates either, and it can't guarantee that Claude will follow a rule every time. Review what it produces as you would any other code.

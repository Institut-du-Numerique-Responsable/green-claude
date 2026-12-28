---
layout: guide
lang: en
ref: rule
order: 12
section: contributors
nav: "Write a rule"
title: "Write an eco-design rule for Green Claude"
description: "Add an audit rule to Green Claude step by step: find a source, write the pattern, avoid false positives, then test it and open a pull request."
---

A Green Claude rule is an entry in a JSON file. It describes a defect, the pattern that spots it, what to do instead and the public source that justifies it. This page follows the addition of a rule from beginning to end, using an example from the repository.

## 1. Start from a source

Before you write anything, find a recognised public reference. Maintainers turn down rules without one, because users need to be able to see where a piece of advice comes from and to challenge it.

Where the rule goes depends on its reach. One that applies everywhere belongs in `skills/green-claude/rules/ecoconception.json`. One that is specific to a language or framework goes in `skills/green-claude/rules/langages/<language>.json`.

## 2. Write the rule

The text is in English, like the audit output. Here is an existing Go rule, slightly shortened:

```json
{
  "id": "ECO-GO-01",
  "title": "Goroutine with no way to stop",
  "description": "A goroutine started inside a loop or a handler, with no cancellation and no bound, keeps running after the work that needed it is gone.",
  "impact": "High",
  "patterns": ["go[[:space:]]+func\\("],
  "exclude_file_patterns": ["context\\.", "errgroup", "sync\\.WaitGroup"],
  "recommendation": "Give every goroutine a termination path: a context you propagate, a bounded worker pool, or an errgroup you wait on.",
  "example": {
    "bad": "go func() { work() }()",
    "good": "g, ctx := errgroup.WithContext(ctx)\ng.Go(func() error { return work(ctx) })"
  },
  "note": "Starting a goroutine is normal Go; the pattern flags the place to check that this one can end.",
  "rgesn_ref": "2.6",
  "gr491_famille": "Backend",
  "tags": ["go", "goroutines", "concurrency"]
}
```

| Field | Role |
| ----- | ---- |
| `patterns` | POSIX ERE expressions, searched line by line. Write `[[:space:]]`, not `\s` |
| `exclude_patterns` | Cancels a finding on the same line |
| `exclude_file_patterns` | Silences the rule if the file already contains the good practice |
| `detector` | Name of an awk script, for a defect spread over several lines |
| `note` | The limits of the pattern, printed with the finding |
| `rgesn_ref` | The exact RGESN criterion, for example `4.8` |
| `gr491_famille` | The GR491 family, under its official French name |

A rule can do without `patterns` and `detector` when the defect can't be seen in code. It then becomes a checklist item, which the audit skips.

Remember to increase `metadata.count` in the same file.

## 3. Avoid false positives

This is the delicate part. Searching for `vue` would also match an ordinary French word, whereas `from "vue"` finds only imports of the framework. Tie your pattern to the syntax of the language whenever you can.

The audit removes comments, and the text of HTML pages, before it searches, so a pattern aimed at them will find nothing. Watch `exclude_file_patterns` too. If it is too broad, it silences the rule and nothing tells you so.

## 4. Try it

```bash
bash skills/green-claude/scripts/eco-audit.sh example.go
```

Try at least one faulty file and one correct file. Then add both cases to `skills/green-claude/scripts/test-eco-audit.sh`, taking the neighbouring tests as a model.

## 5. Regenerate the derived files

Several documents are built from the rules, and these commands bring them up to date. Don't edit them by hand, since the next run would wipe out your changes.

```bash
python3 scripts/generate-language-docs.py
python3 scripts/rgesn-crosswalk.py
python3 scripts/sync-discovery.py
python3 scripts/build-directory-edition.py
```

## 6. Run the tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
```

The number of rules is written in several documents. If you missed one, the test stops and names the file that is out of date. Fix it and run the test again, as many times as it takes. Finish with the [other tests](contributing.md#run-the-tests), then open your pull request.

## Add a language

For a language Green Claude doesn't know yet, create `rules/langages/<language>.json` with its `metadata` block, then map its file extension in the `lang_file_for_ext` function of `eco-audit.sh`. The [contribution guide](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md#ajouter-une-règle-propre-à-un-langage) (in French) shows that block and describes the fields this page leaves out.

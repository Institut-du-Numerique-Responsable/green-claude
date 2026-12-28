---
layout: guide
lang: en
ref: rule
order: 12
section: contributors
nav: "Write a rule"
title: "Write an eco-design rule for Green Claude"
description: "From the source to the tests: add an audit rule to Green Claude, with a commented example and the commands to run."
---

A Green Claude rule is a JSON entry: an identifier, a pattern to search for, a recommendation, an example and a public source. This page builds one, from choosing the file to the test.

## 1. Choose the file

| Your rule applies to | File |
| -------------------- | ---- |
| All languages | `skills/green-claude/rules/ecoconception.json` |
| One language or framework | `skills/green-claude/rules/langages/<language>.json` |

Find a recognised public source first. Maintainers reject a rule without a source.

## 2. Write the rule

Write the text in English, like the audit output. Here is an existing Go rule, shortened:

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

Without `patterns` or `detector`, the rule becomes a checklist item and the audit skips it.

Then increase `metadata.count` in the same file.

## 3. Avoid false positives

- Anchor the pattern in the syntax: `from "vue"` rather than `vue`.
- The audit strips comments and the text of HTML pages before it searches. Do not write patterns for them.
- A pattern that is too broad in `exclude_file_patterns` silences the rule.

## 4. Try it

```bash
bash skills/green-claude/scripts/eco-audit.sh example.go
```

Try a faulty file and a correct one. Add both cases to `skills/green-claude/scripts/test-eco-audit.sh`, following the tests around them.

## 5. Regenerate the derived files

```bash
python3 scripts/generate-language-docs.py
python3 scripts/rgesn-crosswalk.py
python3 scripts/sync-discovery.py
python3 scripts/build-directory-edition.py
```

Do not edit these files by hand: the next run would overwrite your changes.

## 6. Run the tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
```

Several documents state the number of rules. The test stops at the first outdated count and names the file: fix it, then run again.

Last, run the [other tests](contributing.md#run-the-tests) and open your PR.

## A new language

Create `rules/langages/<language>.json` with its `metadata` block, then map its extension in the `lang_file_for_ext` function of `eco-audit.sh`. The [contribution guide](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md#ajouter-une-règle-propre-à-un-langage) (in French) shows this block and describes the other fields.

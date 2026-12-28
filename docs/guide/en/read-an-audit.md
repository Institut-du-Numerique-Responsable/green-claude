---
layout: guide
lang: en
ref: read
order: 4
section: users
nav: "Read an audit"
title: "Read a code eco-design audit"
description: "Understand each field of a Green Claude finding, choose what to fix first and know the limits of the audit."
---

A Green Claude audit lists likely eco-design defects, each with its impact, file, line and a sample fix. You still need to check each result in its context.

## A finding, line by line

```
[High] ECO-BACK-01 — Optimise SQL queries
  File           : api.js:4
  Category       : 7. Backend
  RGESN          : 2.6, 7.x
  Recommendation : Select only the columns you need, index the filtered columns, and avoid functions in WHERE clauses and N+1 queries.
  Instead of     : SELECT * FROM users WHERE UPPER(email) = 'A@B.C'
  Write          : SELECT id, email FROM users WHERE email = 'a@b.c'   -- index utilisable
  Note           : The patterns work line by line: a SELECT * spread over several lines (SELECT\n  *\nFROM ...) is not detected, only the single-line form is.
```

| Field | Meaning |
| ----- | ------- |
| `[High]` | Estimated impact: `High`, `Medium` or `Low` |
| `ECO-BACK-01` | Rule identifier |
| `File` | File and line |
| `RGESN` | RGESN 2024 criteria. `7.x` means the whole family 7 |
| `Recommendation` | What to do |
| `Instead of` and `Write` | A generic example, before and after. It is not your code |
| `Note` | The limits of the rule. Read it before you fix anything |

## Choose what to fix

1. Start with the `High` findings.
2. Open the cited line. The audit reports a pattern; you confirm the defect.
3. Fix the code your users hit most: a home page before a yearly script.
4. If you keep the code as it is, [record your decision](recipes.md#accept-a-defect). The audit will stop reporting it.

## Which number to use

| Your need | Command |
| --------- | ------- |
| Fix a file | `eco-audit.sh` |
| Track a repository over time | `eco-score.sh` |
| Place a project against RGESN | `eco-conformite.sh` |

`eco-score.sh` gives three points to a `High` defect, two to a `Medium`, one to a `Low`. It divides the total by 1,000 lines of code. Compare this density with last month's: on a small file, a single defect makes it jump.

`eco-conformite.sh` counts a criterion nobody evaluated as non-compliant. A low first rate often points to criteria you still have to declare, such as hosting or organisation.

## Limits

- An audit with no finding means no known pattern appears. Other defects may remain.
- A lower density does not prove lower consumption. Measure the running code too: number of queries, bytes transferred, CPU time, EcoIndex.
- The maturity evaluation is neither an RGESN audit nor a certificate.

[RGESN evaluation](rgesn-evaluation.md) explains the statuses and the rate.

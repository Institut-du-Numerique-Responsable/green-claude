---
layout: guide
lang: en
ref: read
order: 4
section: users
nav: "Read an audit"
title: "How to read a code eco-design audit"
description: "What each line of a Green Claude finding means, which defects to fix first, and why an audit with no findings does not prove your code is fine."
---

When Green Claude audits a file, it returns a list of likely defects, each with the rule involved, the line, an estimated impact and a suggested fix. They are only likely because the script recognises patterns in the code without knowing what your application does. The final call is yours.

## What a finding looks like

Here is the audit of a file that contains an overly broad SQL query:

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

The first line gives the impact (`High`, `Medium` or `Low`), the rule identifier and its title. The other fields are:

| Field | What it holds |
| ----- | ------- |
| `File` | The file and line where the pattern was found |
| `Category` | The family of rules |
| `RGESN` | The RGESN 2024 criteria involved. `7.x` means the whole of family 7 |
| `Recommendation` | What the rule advises |
| `Instead of` and `Write` | A before and after example. It illustrates the rule and is not taken from your code |
| `Note` | The known limits of the rule |

It is worth reading the `Note` before you change anything. It often tells you when a finding doesn't apply, or what the rule is unable to detect.

## Where to start

`High` findings deserve attention first, but impact isn't the whole story. A slightly heavy query on a home page that is called thousands of times a day costs more than a serious defect in a script you run once a year. Think about how the code is used before you work down the list.

Then open the line and check that the problem is real. Sometimes the code is justified: reading a small settings table in full is perfectly reasonable. When that happens, [record your decision](recipes.md#accept-a-defect) in the project. The audit will stop raising it, and your colleagues will know the choice was deliberate.

## Tracking a score or placing a project

Auditing a file with `eco-audit.sh` tells you what to fix in it. Two other scripts look at the project as a whole.

`eco-score.sh` computes a defect density. A `High` counts for three points, a `Medium` for two and a `Low` for one, and the total is scaled to 1,000 lines of code. Its main use is comparing a project with itself from one month to the next. In a small file, one defect is enough to send it soaring.

`eco-conformite.sh` places a repository against the RGESN criteria. Expect a fairly low rate the first time, because any criterion nobody has assessed yet counts as non-compliant. Hosting and organisation are often among them, and only you can fill those in. [RGESN evaluation](rgesn-evaluation.md) covers the statuses and the calculation.

## What an audit does not prove

If an audit finds nothing, no known pattern appears in the file. There may still be defects the script cannot see.

In the same way, a falling density doesn't prove that the application uses less. To find out, measure the code while it runs: number of queries, bytes transferred, CPU time, EcoIndex. And the maturity evaluation replaces neither an RGESN audit nor a certificate.

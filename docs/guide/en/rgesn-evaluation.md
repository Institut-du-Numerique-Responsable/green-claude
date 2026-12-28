---
layout: guide
lang: en
ref: rgesn
order: 6
section: users
nav: "RGESN evaluation"
title: "Assess a project against RGESN 2024"
description: "Place a repository on the 78 criteria of RGESN 2024 with Green Claude: what the code shows, what you declare yourself and how the rate is worked out."
---

[RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), the French framework for eco-designed digital services, has 78 criteria. Green Claude's `eco-conformite.sh` script helps you see where a repository stands. It checks what can be read in the code, then adds what you declare. The script and its report are in French.

Treat the result as a progress check. It is neither an RGESN audit nor a certificate, even though the file it produces has "certificat" in its name. The feature is still being tested, so its rules, statuses and threshold may change.

## 1. Declare what the code can't show

No script can guess who hosts your service, or whether you checked the need with your users. From the root of your project, create the file that holds this information:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

Then open `.green-claude/conformite.json` and fill in the criteria you know about, for example:

```json
{
  "seuil": 60,
  "criteres": {
    "1.1": {
      "statut": "conforme",
      "justification": "Need validated with users before development.",
      "preuve": "docs/scoping.md"
    },
    "8.2": { "statut": "non_applicable", "justification": "No hosting of our own." }
  }
}
```

The keys are in French:

| Key | Meaning |
| --- | ------- |
| `seuil` | Threshold, in percent |
| `statut` | `conforme` (compliant), `non_conforme` (non-compliant) or `non_applicable` |
| `preuve` | Proof, required for `conforme`: a document or page that someone else can look at |

## 2. Run the evaluation

Commit your changes first. The report cites the commit it assessed and points out any difference between that commit and your files.

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

The script writes `CERTIFICAT-ECOCONCEPTION.md`, with the date, the scope and the detail of each criterion.

## 3. Understand the statuses

| Status in the report | Meaning |
| -------------------- | ------- |
| Conforme (audit) | The audit found no known defect pattern |
| Conforme (audit partiel) | No defect found, but the code can't show every rule of the criterion |
| Conforme (déclaré) | You declared it, with proof |
| Non conforme | The audit found a defect, or you declared the criterion non-compliant |
| Non évalué | Nobody has assessed it. It counts as non-compliant |
| Non applicable | The criterion doesn't concern you and is left out of the calculation |

A declaration can't cancel a defect found in the code. If you declare a criterion compliant and the audit finds a problem there, it stays non-compliant and the report mentions the contradiction.

## How the rate is calculated

```
compliant / (compliant + non-compliant + not evaluated) × 100
```

All criteria carry the same weight. The verdict becomes "conforme" at 60%. You can set another threshold with the `--seuil 70` option, or by changing `seuil` in the declaration file.

## What to do about a low rate

A disappointing first result often comes from the "Non évalué" criteria and says little about the code. Start there: declare the ones you can prove, and mark as `non_applicable` those that don't concern your service, explaining why. What remains are the defects the audit cites with a file and a line, and those call for actual fixes.

## If you already have a NumEcoDiag diagnostic

NumEcoDiag follows RGESN 2022, which numbers its criteria differently. Green Claude provides a [table from 2022 to 2024](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2022.md) (in French) so you can reuse your work. The project drew it up itself; it is not an official document.

---
layout: guide
lang: en
ref: rgesn
order: 6
section: users
nav: "RGESN evaluation"
title: "Evaluate a project against RGESN 2024"
description: "Place a repository on the 78 criteria of RGESN 2024, the French eco-design framework: commands, statuses, rate and limits."
---

`eco-conformite.sh` places a repository on the 78 criteria of [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), the French eco-design framework for digital services.

The result is neither an RGESN audit nor a certificate. It can feed your own process. The feature is in testing: its rules, statuses and threshold may change. The script and its report are in French.

## 1. Prepare the declarations

Code shows neither your hosting provider nor your organisation. From the root of your project, create the file where you declare them:

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

Open `.green-claude/conformite.json` and fill in the criteria you know:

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

| Key | Meaning |
| --- | ------- |
| `seuil` | Threshold, in percent |
| `statut` | `conforme` (compliant), `non_conforme` (non-compliant) or `non_applicable` |
| `preuve` | Proof, required for `conforme` |

## 2. Run the evaluation

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

The script writes `CERTIFICAT-ECOCONCEPTION.md`, with the evaluated commit, the date, the scope and the detail of each criterion. Commit your changes first: the document reports any difference from the cited commit.

## 3. Read the statuses

| Status in the report | Meaning |
| -------------------- | ------- |
| Conforme (audit) | The audit found no known defect pattern |
| Conforme (audit partiel) | No defect found, but code cannot show all the rules of the criterion |
| Conforme (déclaré) | You declared it, with a proof |
| Non conforme | The audit found a defect, or you declared the criterion non-compliant |
| Non évalué | Nobody evaluated it. It counts as non-compliant |
| Non applicable | The criterion leaves the calculation |

If you declare a criterion compliant and the audit finds a defect there, the criterion stays non-compliant and the document reports the conflict.

## How the rate works

```
compliant / (compliant + non-compliant + not evaluated) × 100
```

Each criterion counts for one. The verdict turns to "conforme" at 60%. To change this threshold, add `--seuil 70` or edit `seuil` in the declaration file.

## Raise the rate

1. Declare the "Non évalué" criteria you can prove.
2. Mark as `non_applicable` those that do not concern you, with a justification.
3. Fix the defects the audit cites with their file and line.

## Do you have a NumEcoDiag diagnostic?

NumEcoDiag follows RGESN 2022, which numbers its criteria differently. Use the [2022 to 2024 table](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/skills/green-claude/references/rgesn-2022.md) (in French), drawn up by Green Claude.

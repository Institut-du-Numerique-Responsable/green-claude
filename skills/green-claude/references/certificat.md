# Eco-design maturity evaluation (`eco-conformite.sh`)

Read this before you run the command. Run it only on an explicit request from the user, at the end of a development. Do not repeat it while you code.

`bash "$SKILL_DIR/scripts/eco-conformite.sh"` writes `CERTIFICAT-ECOCONCEPTION.md`, an eco-design maturity evaluation read on the grid of the 78 RGESN 2024 criteria. It is neither an audit nor an RGESN certificate; it can support an RGESN approach.

## Options

- `--seuil N`: threshold in %.
- `--sortie FILE|-`: output file, or standard output.
- `--init`: writes `.green-claude/conformite.json` with an empty entry for each unassessed criterion.
- Paths limit the scope.

## Rate

The rate is conformes / (conformes + non conformes + non évalués), unweighted, against a 60 % threshold by default (`--seuil`, or `seuil` in `.green-claude/conformite.json`). A criterion nobody assessed counts as non conforme.

When the rate is low because most criteria have no declaration, run `eco-conformite.sh --init`. Ask the user for the status, justification and proof of each criterion, then rerun. A declaration never overrides a defect the audit found.

## Handing over the result

The feature is in testing: its rules, statuts and threshold may change. Hand the user the certificate path and the verdict exactly as printed. Do not round up the rate, soften a non-conformity or call the document an audit or an RGESN certificate: it is a tooled evaluation of eco-design maturity, reproducible on the cited commit.

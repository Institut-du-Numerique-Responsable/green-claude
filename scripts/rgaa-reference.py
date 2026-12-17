#!/usr/bin/env python3
"""Génère skills/green-claude/references/rgaa-5.md depuis les données de la DINUM.

  gh api repos/DISIC/teleservice-conformite/contents/rgaa/data/5/criteres.json \\
    -H 'Accept: application/vnd.github.raw' > criteres.json
  python3 scripts/rgaa-reference.py criteres.json COMMIT DATE

COMMIT et DATE (AAAA-MM-JJ) identifient la version lue dans le dépôt source.
"""
import json
import re
import sys
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "skills/green-claude/references/rgaa-5.md"
SUPPORTS = ("web", "mobile", "bureautique")


def main() -> int:
    if len(sys.argv) != 4:
        print(__doc__, file=sys.stderr)
        return 2
    data = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    commit, date = sys.argv[2:]
    criteres = [c for t in data["topics"] for c in t["criteria"]]
    compte = {s: sum(s in c["referentiels"] for c in criteres) for s in SUPPORTS}
    out = [
        "# RGAA 5 (version bêta), critères d'accessibilité",
        "",
        f"Les {len(criteres)} critères du RGAA 5, que Green Claude consulte thématique par thématique.",
        "",
        "- **Statut : version bêta, pas encore applicable.** Le RGAA 4.1.2 reste la version en vigueur pour une déclaration d'accessibilité. Suivre le RGAA 5 prend de l'avance ; seul un audit humain établit la conformité.",
        f"- Source : DINUM, <https://rgaa5.accessibilite.numerique.gouv.fr/>, données du dépôt <https://github.com/DISIC/teleservice-conformite> au commit `{commit}`, lues le {date}.",
        "- Licence de la source : Licence Ouverte 2.0 (etalab-2.0), <https://github.com/etalab/licence-ouverte/blob/master/LO.md>.",
        "- Modifications : intitulés seuls, sans les tests ni le glossaire. `scripts/rgaa-reference.py` régénère ce fichier.",
        f"- Supports : W = web ({compte['web']} critères), M = application mobile ({compte['mobile']}), B = document bureautique ({compte['bureautique']}).",
        "",
        "`eco-audit.sh` repère quatre défauts d'accessibilité (`ECO-UX-08`). Il ne vérifie pas les critères ci-dessous.",
    ]
    for t in data["topics"]:
        out += ["", f"## {t['number']}. {t['title']}", ""]
        for c in t["criteria"]:
            titre = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", c["title"]).strip()
            sup = "".join(s[0].upper() for s in SUPPORTS if s in c["referentiels"])
            out.append(f"- {c['number']} ({sup}) {titre}")
    OUT.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"{OUT.name} : {len(criteres)} critères")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Régénère la table de correspondance RGESN 2024 → règles en tête de
skills/green-claude/references/rgesn-2024.md, et échoue si un critère
n'est couvert par aucune règle. Usage : python3 scripts/rgesn-crosswalk.py [--check]"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RULES = ROOT / "skills/green-claude/rules/ecoconception.json"
DOC = ROOT / "skills/green-claude/references/rgesn-2024.md"
START, END = "<!-- crosswalk:start -->", "<!-- crosswalk:end -->"


def criteria(text):
    return re.findall(r"^### (\d\.\d+) (.+)$", text, re.M)


def table(text):
    rules = json.loads(RULES.read_text(encoding="utf-8"))
    cover = {}
    for cat in rules["categories"].values():
        for rule in cat["rules"]:
            for ref in re.findall(r"\d\.\d+", rule["rgesn_ref"]):
                cover.setdefault(ref, []).append(rule["id"])
    rows, missing = [], []
    for cid, question in criteria(text):
        ids = cover.get(cid, [])
        if not ids:
            missing.append(cid)
        rows.append(f"| [{cid}](#{cid.replace('.', '')}) | {question} | {', '.join(f'`{i}`' for i in ids) or '—'} |")
    head = "| Critère | Question | Règles Green Claude |\n|---|---|---|"
    return head + "\n" + "\n".join(rows), missing


def main():
    text = DOC.read_text(encoding="utf-8")
    body, missing = table(text)
    new = re.sub(re.escape(START) + r".*?" + re.escape(END), START + "\n" + body + "\n" + END, text, flags=re.S)
    if missing:
        sys.exit("Critères RGESN sans règle : " + ", ".join(missing))
    if "--check" in sys.argv:
        if new != text:
            sys.exit("Table de correspondance périmée : lancer python3 scripts/rgesn-crosswalk.py")
        print(f"OK - {len(criteria(text))} critères RGESN couverts")
        return
    DOC.write_text(new, encoding="utf-8")
    print(f"OK - table régénérée, {len(criteria(text))} critères")


if __name__ == "__main__":
    main()

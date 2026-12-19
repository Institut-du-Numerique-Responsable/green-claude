#!/usr/bin/env python3
"""Build the text-only "directory edition" of Green Claude in annuaire/.

Anthropic's plugin directory accepts, from an organization that is not
Verified, only Markdown, text, JSON, YAML and images, at most 500 KiB of
text. This script derives that edition from skills/green-claude/: the
rules rendered as Markdown (through eco-audit.sh --rules), SKILL.md with
its script-dependent sections swapped for <!-- full:KEY --> replacements,
and no script, hook, HTML or video.

  python3 scripts/build-directory-edition.py          # rebuild annuaire/
  python3 scripts/build-directory-edition.py --check  # fail if out of date
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "skills" / "green-claude"
OUT = ROOT / "annuaire"
REPO = "https://github.com/Institut-du-Numerique-Responsable/green-claude"
# The directory reads "green-claude" as 'Claude' plus a generic word and asks a
# publisher that is not Verified to keep the live name and set displayName
# instead (refusal of 9d6534c, 2026-12-14). The author keeps no url, as in the
# live v1.4.0. Headings use the name shown on the listing.
DISPLAY_NAME = "Ecodesign · INR"
# A submission from an organization that does not own the live listing is
# refused under "green-claude", and under "green-skill" as NAME_CONFUSABLE
# (validations of a4df748 and 0c0c987, 2026-12-19): this edition carries a
# plugin name that does not reduce to "green". The skill keeps its name.
PLUGIN_NAME = "ecodesign"
FAMILIES = ["strategy", "specifications", "architecture", "ux", "content",
            "frontend", "backend", "hosting", "algorithms", "hosting for ai"]
ALLOWED = {".md", ".txt", ".json", ".yaml", ".yml", ".png"}
TEXT_LIMIT = 500 * 1024
FILE_LIMIT = 256 * 1024
# Text the directory validator treats as a script call or a credential read.
FORBIDDEN = re.compile(r"eco-audit|SKILL_DIR|\$HOME|curl|wget |API_KEY")


def rules(name: str) -> str:
    out = subprocess.run(["bash", str(SRC / "scripts" / "eco-audit.sh"), "--rules", name],
                         check=True, capture_output=True, text=True,
                         env={k: v for k, v in os.environ.items() if not k.startswith("GREEN_CLAUDE")}).stdout
    return out.rstrip() + "\n"


def count(path: Path) -> int:
    data = json.loads(path.read_text(encoding="utf-8"))
    return sum(len(c["rules"]) for c in data["categories"].values())


def languages():
    for path in sorted((SRC / "rules" / "langages").glob("*.json")):
        meta = json.loads(path.read_text(encoding="utf-8"))["metadata"]
        yield path.stem, meta["name"].replace("Ecodesign for ", ""), meta["globs"]


def replacements(n_eco: int, n_lang: int, n_langs: int, n_usage: int, n_tok: int) -> dict:
    lang_rows = "\n".join(f"| {name} | `{globs}` | `rules/langages/{stem}.md` |"
                          for stem, name, globs in languages())
    return {
        "rulesets": f"""Four rule sets, each a Markdown file of one line per rule: `rules/<family>.md`
({n_eco} rules, RGESN 2024 / GR491 / Green Software Foundation / W3C WSG) while
you write or modify code, `rules/langages/<language>.md` ({n_lang} rules across
{n_langs} languages and frameworks) for the language you're working in, and,
during the conversation itself, `rules/usage.md` ({n_usage} responsible-use
practices) and `rules/tokens.md` ({n_tok} token sobriety rules).

Read only the file you need. This is the directory edition: it ships the rules
as text, without the deterministic audit script and the hooks of the full
edition ({REPO}).""",
        "quickref": """| Mode | Trigger | Action |
|---|---|---|
| Proactive (default) | Always, as soon as you write or modify code, or produce another deliverable | Apply the relevant families, unprompted; read `rules/<family>.md` |
| Audit | "eco-design audit", "check the sobriety", `--eco-check` | Review the files against the family and language rules (see *Audit mode*) |
| Browse | `/green-claude` (`/green-claude:green-claude` when installed as a plugin) | Full checklist: every file in `rules/` |""",
        "scripts": f"""## Audit mode

This edition carries no audit script. Review the files yourself against
`rules/<family>.md` and the language file, High impact first, and report each
finding with its rule id and `file:line`. Say that the review is a reading, not
a deterministic scan: the full edition ({REPO}) adds a grep/awk audit with
thresholds, per-language scoping and known false positives.

Rules marked as process rules ("measure before optimizing", "environmental
criteria in user stories"...) have no code pattern: check them against the
project's practices, not its files.""",
        "langs": f"""**Load the rules for the language you are about to write, before writing it.**
Read the one file that matches the file you are working on:

| Language | Files | Rules |
|---|---|---|
{lang_rows}

Read it once per session, for the language actually in play. Some extensions
map to more than one file, because a `.tsx` is TypeScript and React at once.
A file with no language rules still falls under the cross-cutting rules. Read
a family file (`rules/backend.md`, `rules/hosting.md`) before a structural
decision.""",
        "tokens": """`rules/tokens.md` holds the 30 NR-TOK rules of the Institut du Numérique
Responsable. Read it when a session starts on real work.""",
        "browse": "Read the files in `rules/`, family by family.",
        "hooks": f"""Loading this skill remains the model's decision: it happens often, not every
time. The full edition ({REPO}) ships a `PostToolUse` hook that audits every
code file written. This directory edition ships no hook.""",
    }


def skill_md(repl: dict) -> str:
    text = (SRC / "SKILL.md").read_text(encoding="utf-8")

    def swap(m):
        return repl.get(m.group(1), m.group(2).strip("\n"))
    text, n = re.subn(r"<!-- full:(\w+) -->\n(.*?)\n<!-- /full:\1 -->", swap, text, flags=re.S)
    if n != 8:
        sys.exit(f"SKILL.md: expected 8 full: blocks, found {n}")
    text = text.replace("/green-claude:green-claude", f"/{PLUGIN_NAME}:green-claude")
    return text.replace("\n# Green Claude\n", f"\n# {DISPLAY_NAME}\n", 1)


def build(dest: Path) -> None:
    n_eco = count(SRC / "rules" / "ecoconception.json")
    lang_files = sorted((SRC / "rules" / "langages").glob("*.json"))
    n_lang = sum(count(p) for p in lang_files)
    n_usage, n_tok = count(SRC / "rules" / "usage.json"), count(SRC / "rules" / "tokens.json")
    skill = dest / "skills" / "green-claude"
    (skill / "rules" / "langages").mkdir(parents=True)
    (skill / "references").mkdir()
    (dest / ".claude-plugin").mkdir()

    for fam in FAMILIES:
        (skill / "rules" / f"{fam.replace(' ', '-')}.md").write_text(rules(fam), encoding="utf-8")
    for name in ("usage", "tokens"):
        (skill / "rules" / f"{name}.md").write_text(rules(name), encoding="utf-8")
    for path in lang_files:
        (skill / "rules" / "langages" / f"{path.stem}.md").write_text(rules(path.stem), encoding="utf-8")
    for ref in ("rgesn-2024.md", "style.md"):
        shutil.copy(SRC / "references" / ref, skill / "references" / ref)
    (skill / "SKILL.md").write_text(
        skill_md(replacements(n_eco, n_lang, len(lang_files), n_usage, n_tok)), encoding="utf-8")

    manifest = json.loads((ROOT / ".claude-plugin" / "plugin.json").read_text(encoding="utf-8"))
    manifest["name"] = PLUGIN_NAME
    manifest["displayName"] = DISPLAY_NAME
    manifest["author"] = {"name": manifest["author"]["name"]}
    manifest["license"] = "CC-BY-4.0"  # no Apache-2.0 code in this edition
    manifest["description"] = (
        "Green IT et éco-conception par l'Institut du Numérique Responsable (INR) : "
        f"{n_eco + n_lang + n_usage + n_tok} règles RGESN 2024 / GR491 appliquées pendant que Claude "
        "écrit ou revoit du code. Anciennement Green Claude. Édition annuaire, règles en texte ; "
        f"édition complète avec audit et hooks : {REPO}")
    (dest / ".claude-plugin" / "plugin.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    shutil.copy(ROOT / ".claude-plugin" / "icon.png", dest / ".claude-plugin" / "icon.png")
    shutil.copy(ROOT / "LICENSE", dest / "LICENSE")
    (dest / "README.md").write_text(f"""# {DISPLAY_NAME}, édition annuaire

Version générée par `scripts/build-directory-edition.py` à partir de
`skills/green-claude/` pour l'annuaire de plugins d'Anthropic. Ne modifiez pas
ce dossier à la main : modifiez la source puis relancez le script.

Cette édition contient le skill et ses {n_eco + n_lang + n_usage + n_tok} règles en
Markdown. Elle ne contient ni script d'audit ni hook.

Données : ce plugin n'envoie aucune donnée et n'appelle aucun serveur. Il ne
contient que du texte, que Claude lit pendant la session.

Installation depuis l'annuaire :

    /plugin install {PLUGIN_NAME}@anthropic-plugin-directory

Pour l'édition complète, avec audit et hooks :

    /plugin install green-claude --marketplace Institut-du-Numerique-Responsable/green-claude

Licences : contenu sous CC BY 4.0, voir `LICENSE`.
""", encoding="utf-8")
    validate(dest)


def validate(dest: Path) -> None:
    files = [p for p in dest.rglob("*") if p.is_file()]
    text_total = 0
    for p in files:
        rel = p.relative_to(dest)
        if p.suffix not in ALLOWED and p.name != "LICENSE":
            sys.exit(f"{rel}: type refused by the directory")
        if p.suffix == ".png":
            continue
        size = p.stat().st_size
        text_total += size
        if size > FILE_LIMIT:
            sys.exit(f"{rel}: {size} bytes, over 256 KiB")
        hit = FORBIDDEN.search(p.read_text(encoding="utf-8"))
        if hit and p.name != "README.md":
            sys.exit(f"{rel}: contains {hit.group(0)!r}")
    if text_total > TEXT_LIMIT:
        sys.exit(f"text total {text_total} bytes, over 500 KiB")
    print(f"annuaire: {len(files)} files, {text_total // 1024} KiB of text")


def main() -> None:
    check = "--check" in sys.argv
    with tempfile.TemporaryDirectory() as tmp:
        fresh = Path(tmp) / "annuaire"
        fresh.mkdir()
        build(fresh)
        if check:
            diff = subprocess.run(["diff", "-r", str(OUT), str(fresh)], capture_output=True, text=True)
            if diff.returncode:
                sys.exit("annuaire/ is out of date: run python3 scripts/build-directory-edition.py\n"
                         + diff.stdout[:2000])
            return
        shutil.rmtree(OUT, ignore_errors=True)
        shutil.copytree(fresh, OUT)


if __name__ == "__main__":
    main()

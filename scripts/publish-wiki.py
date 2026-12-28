#!/usr/bin/env python3
"""Copy docs/guide/ to the GitHub wiki. docs/guide/ stays the source.

Usage: publish-wiki.py [--push]   (without --push: print the pages it would write)
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GUIDE = ROOT / "docs/guide"
REPO = "https://github.com/Institut-du-Numerique-Responsable/green-claude"
SITE = "https://institut-du-numerique-responsable.github.io/green-claude/"
SECTIONS = {"fr": {"users": "Utiliser", "contributors": "Contribuer"},
            "en": {"users": "Use", "contributors": "Contribute"}}
LANGS = {"fr": "Français", "en": "English"}


def load():
    pages = []
    for path in sorted(GUIDE.glob("*/*.md")):
        _, head, body = path.read_text(encoding="utf-8").split("---\n", 2)
        page = {k: v.strip().strip('"') for k, v in (line.split(":", 1) for line in head.splitlines())}
        page.update(path=path, body=body.lstrip())
        # The wiki has one flat namespace: its page names come from `nav`.
        page["wiki"] = page["nav"].replace(" ", "-")
        if page["ref"] == "home":
            page["wiki"] = "Home" if page["lang"] == "fr" else "English"
        pages.append(page)
    return sorted(pages, key=lambda p: (p["lang"] != "fr", int(p["order"])))


def build():
    pages = load()
    names = {(p["lang"], p["path"].name): p["wiki"] for p in pages}
    # `nav` becomes a file name: refuse path separators and the reserved `_` prefix.
    if bad := [name for name in names.values() if not re.fullmatch(r"[^\W_][\w'’-]*", name)]:
        raise ValueError(f"Invalid wiki names: {bad}")
    if len({name.lower() for name in names.values()}) != len(pages):
        raise ValueError("Two guide pages share the same wiki name")
    files = {}
    for page in pages:
        body = re.sub(r"\]\(([\w-]+\.md)(#[^)]*)?\)",
                      lambda m: f"]({names[page['lang'], m[1]]}{m[2] or ''})", page["body"])
        others = [p for p in pages if p["ref"] == page["ref"] and p is not page]
        switch = " · ".join(f"[{LANGS[p['lang']]}]({p['wiki']})" for p in others)
        files[page["wiki"] + ".md"] = f"*{switch}*\n\n{body}"
    menu = []
    for lang, sections in SECTIONS.items():
        menu.append(f"### {LANGS[lang]}")
        for key, label in sections.items():
            links = [f"- [{p['nav']}]({p['wiki']})" for p in pages if p["lang"] == lang and p["section"] == key]
            menu.append(f"**{label}**\n\n" + "\n".join(links))
    files["_Sidebar.md"] = "\n\n".join(menu) + "\n"
    files["_Footer.md"] = (f"[Institut du Numérique Responsable](https://institutnr.org/) · [GitHub]({REPO}) · "
                           f"[Site]({SITE}) · [Source]({REPO}/tree/main/docs/guide) · CC BY 4.0\n")
    return files


def main():
    files = build()
    if "--push" not in sys.argv:
        print("\n".join(files))
        return
    with tempfile.TemporaryDirectory() as tmp:
        def git(*args):
            return subprocess.run(["git", "-C", tmp, *args], check=True, capture_output=True, text=True).stdout
        subprocess.run(["git", "clone", "-q", REPO + ".wiki.git", tmp], check=True)
        for old in Path(tmp).glob("*.md"):
            old.unlink()
        for name, text in files.items():
            (Path(tmp) / name).write_text(text, encoding="utf-8")
        git("add", "-A")
        if not git("status", "--porcelain"):
            print("OK - wiki already up to date")
            return
        for key in ("user.name", "user.email"):
            git("config", key, subprocess.run(["git", "-C", str(ROOT), "config", key], check=True,
                                              capture_output=True, text=True).stdout.strip())
        git("commit", "-q", "-m", "Update from docs/guide")
        git("push", "-q")
        print(f"OK - {len(files)} files pushed to the wiki")


if __name__ == "__main__":
    main()

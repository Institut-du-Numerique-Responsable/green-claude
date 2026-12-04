#!/usr/bin/env bash
# Publie annuaire/ à la racine de la branche `annuaire`, celle que suit
# l'annuaire de plugins d'Anthropic. Chaque commit de la branche reprend
# l'arbre annuaire/ d'un commit de main, signé avec la clé Git configurée.
#
#   bash scripts/publish-directory-branch.sh          # depuis main à jour
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

python3 scripts/build-directory-edition.py --check
[ -z "$(git status --porcelain annuaire)" ] || { echo "annuaire/ a des modifications non commitées"; exit 1; }

git fetch -q origin annuaire 2>/dev/null || true
tree=$(git rev-parse HEAD:annuaire)
parent=$(git rev-parse -q --verify origin/annuaire || true)
if [ -n "$parent" ] && [ "$(git rev-parse "$parent^{tree}")" = "$tree" ]; then
    echo "branche annuaire déjà à jour ($parent)"; exit 0
fi
version=$(python3 -c "import json;print(json.load(open('annuaire/.claude-plugin/plugin.json'))['version'])")
msg="annuaire: green-claude $version depuis $(git rev-parse --short HEAD)"
commit=$(git commit-tree -S ${parent:+-p "$parent"} -m "$msg" "$tree")
git push -q origin "$commit:refs/heads/annuaire"
echo "branche annuaire = $commit ($msg)"

#!/bin/bash
# Vérifie la chaîne de conformité RGESN : sortie machine --findings d'eco-audit.sh,
# puis les outils qui s'appuient dessus.
# Lancer : bash scripts/test-eco-conformite.sh
set -euo pipefail
unset GREEN_CLAUDE_LEAN
cd "$(dirname "$0")"
HERE="$PWD"

if ! command -v jq >/dev/null 2>&1; then
    echo "jq est requis pour ce test." >&2
    exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail() { echo "ECHEC: $1"; exit 1; }
TAB="$(printf '\t')"

test_findings_defaut() {
    local d="$TMP/defaut"; mkdir -p "$d"
    echo 'SELECT * FROM t;' > "$d/query.sql"
    local out
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings query.sql)"
    printf '%s\n' "$out" | grep -q "^defaut${TAB}ECO-BACK-01${TAB}.*${TAB}1${TAB}\$" \
        || fail "ligne defaut ECO-BACK-01 absente : $out"
}

test_findings_decision() {
    local d="$TMP/decision"; mkdir -p "$d/.green-claude"
    echo 'SELECT * FROM t;' > "$d/query.sql"
    echo 'ECO-BACK-01  query.sql  ACCEPTED  export brut voulu' > "$d/.green-claude/decisions.md"
    local out
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings query.sql)"
    printf '%s\n' "$out" | grep -qxF "decision${TAB}ECO-BACK-01${TAB}query.sql${TAB}1${TAB}export brut voulu" \
        || fail "ligne decision absente : $out"
    ! printf '%s\n' "$out" | grep -q "^defaut${TAB}ECO-BACK-01${TAB}" \
        || fail "ECO-BACK-01 encore en defaut malgré la décision"
}

test_findings_ignore() {
    local d="$TMP/ignore"; mkdir -p "$d/.green-claude"
    echo 'SELECT * FROM t;' > "$d/query.sql"
    echo 'query\.sql' > "$d/.green-claude/ignore"
    local out
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings query.sql)"
    printf '%s\n' "$out" | grep -qE "^ignore${TAB}ECO-BACK-01${TAB}.*${TAB}query\\\\.sql\$" \
        || fail "ligne ignore absente : $out"
    ! printf '%s\n' "$out" | grep -q "^defaut${TAB}ECO-BACK-01${TAB}" \
        || fail "defaut restant pour un fichier ignoré"
}

test_chemin_espace() {
    local d="$TMP/espace"; mkdir -p "$d/mon dossier"
    echo 'SELECT * FROM t;' > "$d/mon dossier/q.sql"
    local out f3
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings "mon dossier/q.sql")"
    f3="$(printf '%s\n' "$out" | grep "^defaut${TAB}ECO-BACK-01${TAB}" | head -1 | cut -f3)"
    [ "$f3" = "mon dossier/q.sql" ] || fail "chemin tronqué : '$f3'"
}

test_chemin_tabulation() {
    local d="$TMP/tab"; mkdir -p "$d"
    local name="mon${TAB}dossier"
    mkdir -p "$d/$name"
    echo 'SELECT * FROM t;' > "$d/$name/q.sql"
    local out line
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings "$name/q.sql")"
    line="$(printf '%s\n' "$out" | grep "^defaut${TAB}ECO-BACK-01${TAB}")"
    [ "$(printf '%s\n' "$line" | wc -l | tr -d ' ')" = 1 ] || fail "ligne multiple : $out"
    [ "$(printf '%s' "$line" | awk -F'\t' '{print NF}')" = 5 ] || fail "champs != 5 : $line"
}

test_findings_sans_resume() {
    local d="$TMP/resume"; mkdir -p "$d"
    echo 'SELECT * FROM t;' > "$d/query.sql"
    echo 'SELECT id FROM t;' > "$d/clean.sql"
    local out
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings query.sql clean.sql)"
    ! printf '%s\n' "$out" | grep -qE 'issue\(s\) found|No ecodesign issue' \
        || fail "résumé présent en mode --findings"
    out="$(cd "$d" && bash "$HERE/eco-audit.sh" --findings clean.sql)"
    [ -z "$out" ] || fail "sortie non vide pour un fichier propre : $out"
}

test_rgesn_ref_precis() {
    local rules="$HERE/../rules" f fautifs=""
    for f in "$rules"/*.json "$rules"/langages/*.json; do
        [ "$(basename "$f")" = usage.json ] && continue
        [ "$(basename "$f")" = tokens.json ] && continue
        fautifs="$fautifs$(jq -r '.. | objects | select(has("rgesn_ref"))
               | select((.rgesn_ref | tostring | test("[0-9]\\.[0-9]+")) | not)
               | .id' "$f")"$'\n'
    done
    fautifs="$(printf '%s' "$fautifs" | grep -v '^$' || true)"
    [ -z "$fautifs" ] || fail "rgesn_ref sans critère exact : $(printf '%s' "$fautifs" | tr '\n' ' ')"
}

test_findings_defaut
test_findings_decision
test_findings_ignore
test_chemin_espace
test_chemin_tabulation
test_findings_sans_resume
test_rgesn_ref_precis
echo "OK: test-eco-conformite.sh"

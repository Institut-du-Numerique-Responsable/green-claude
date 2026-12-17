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

test_criteres() {
    . "$HERE/conformite-lib.sh"
    local j; j="$(criteres_json "$HERE/../references/rgesn-2024.md")"
    [ "$(printf '%s' "$j" | jq length)" = 78 ] || fail "criteres != 78"
    [ "$(printf '%s' "$j" | jq -r '.[0].num')" = "1.1" ] || fail "premier critère != 1.1"
    printf '%s' "$j" | jq -e 'map(.num) as $n | ($n|index("1.10")) != null and ($n|index("1.10")) > ($n|index("1.9"))' >/dev/null \
        || fail "tri non numérique"
}

test_contexte_extensions() {
    . "$HERE/conformite-lib.sh"
    local j; j="$(contexte_json a.py b.py c.ts)"
    printf '%s' "$j" | jq -e '.extensions == {"py":2,"ts":1} and .nb_fichiers == 3' >/dev/null \
        || fail "extensions : $j"
}

test_contexte_sans_framework() {
    . "$HERE/conformite-lib.sh"
    local d="$TMP/nofw"; mkdir -p "$d"; echo 'let a = 1' > "$d/x.ts"
    (cd "$d" && contexte_json x.ts) | jq -e '.frameworks == []' >/dev/null || fail "frameworks non vide"
}

test_contexte_react() {
    . "$HERE/conformite-lib.sh"
    local d="$TMP/fw"; mkdir -p "$d"
    echo '{"dependencies":{"react":"^19"}}' > "$d/package.json"
    echo "import { x } from 'solid-js'" > "$d/App.tsx"
    (cd "$d" && contexte_json App.tsx) | jq -e '.frameworks == ["react","solid"]' >/dev/null \
        || fail "react/solid non détectés"
    local e="$TMP/fw2"; mkdir -p "$e"
    echo '{"devDependencies":{"@angular/core":"1"}}' > "$e/package.json"
    contexte_json "$e/package.json" | jq -e '.frameworks == ["angular"]' >/dev/null \
        || fail "angular non détecté via package.json en argument"
}

test_contexte_chemin_espace() {
    . "$HERE/conformite-lib.sh"
    local d="$TMP/espace2"; mkdir -p "$d/mon dossier"
    echo "import x from 'react'" > "$d/mon dossier/a.tsx"
    (cd "$d" && contexte_json "mon dossier/a.tsx") \
        | jq -e '.nb_fichiers == 1 and .extensions == {"tsx":1} and .frameworks == ["react"]' >/dev/null \
        || fail "chemin avec espace mal géré"
}

test_regles_json() {
    . "$HERE/conformite-lib.sh"
    local j; j="$(regles_json "$HERE/../rules")"
    printf '%s' "$j" | jq -e 'map(.id | test("^(NR-TOK|USAGE)")) | any | not' >/dev/null || fail "usage/tokens inclus"
    printf '%s' "$j" | jq -e '.[] | select(.id=="ECO-PY-01")
        | .langage=="python" and .extensions==["py"] and .detectable==true' >/dev/null || fail "ECO-PY-01"
    printf '%s' "$j" | jq -e '.[] | select(.id=="ECO-STRAT-04")
        | .detectable==false and .langage==null' >/dev/null || fail "ECO-STRAT-04"
}


# --- Évaluation conformite.jq : fixtures fabriquées à la main ---------------

# Trois critères, quatre règles. 1.10 sert à vérifier que 1.1 ne le capte pas.
CONF_C='[{"num":"1.1","famille":"1","question":"Q 1.1"},
         {"num":"1.10","famille":"1","question":"Q 1.10"},
         {"num":"2.1","famille":"2","question":"Q 2.1"}]'
CONF_R='[{"id":"R-PY","title":"Règle Python","gr491_famille":"G1","rgesn_ref":"1.1","extensions":["py"],"detectable":true,"langage":"python","sources":["https://a"]},
         {"id":"R-GEN","title":"Règle générique","gr491_famille":"G2","rgesn_ref":"1.10","extensions":null,"detectable":true,"langage":null,"sources":["https://b"]},
         {"id":"R-NG","title":"Règle Angular","gr491_famille":"G3","rgesn_ref":"2.1","extensions":["ts"],"detectable":true,"langage":"angular","sources":["https://c"]},
         {"id":"R-DOC","title":"Règle de conception","gr491_famille":"G4","rgesn_ref":"2.1, 1.x","extensions":null,"detectable":false,"langage":null,"sources":["https://b"]}]'
CONF_X='{"nb_fichiers":3,"extensions":{"py":2,"ts":1},"frameworks":[]}'

# conf_eval <regles> <criteres> <contexte> <findings> <decl> [seuil] : JSON résultat.
conf_eval() {
    . "$HERE/conformite-lib.sh"
    local d="$TMP/eval"; mkdir -p "$d"
    printf '%s' "$1" > "$d/R.json"; printf '%s' "$2" > "$d/C.json"
    printf '%s' "$3" > "$d/X.json"; printf '%s' "$4" > "$d/F.json"
    printf '%s' "$5" > "$d/D.json"
    jq -n -f "$HERE/conformite.jq" \
        --slurpfile regles "$d/R.json" --slurpfile criteres "$d/C.json" \
        --slurpfile contexte "$d/X.json" --slurpfile findings "$d/F.json" \
        --slurpfile decl "$d/D.json" --argjson seuil "${6:-60}" \
        --argjson frameworks_regles "$(printf '%s\n' $FRAMEWORK_RULES | jq -R . | jq -s -c .)"
}

# crit <json> <num> : objet du critère.
crit() { printf '%s' "$1" | jq -c --arg n "$2" '.criteres[] | select(.num == $n)'; }

DEFAUT_PY='[{"etat":"defaut","id":"R-PY","fichier":"a.py","ligne":"3","detail":"d"}]'

test_regle_defaut_rend_critere_non_conforme() {
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" "$DEFAUT_PY" '{}')"
    crit "$j" 1.1 | jq -e '.statut == "non_conforme" and .conflit == false
        and .regles == [{"id":"R-PY","titre":"Règle Python","gr491":"G1","statut":"non_conforme",
                         "preuves":[{"fichier":"a.py","ligne":"3"}],"nb_fichiers":2}]' >/dev/null \
        || fail "1.1 non conforme : $(crit "$j" 1.1)"
    crit "$j" 1.10 | jq -e '.statut == "conforme_audit" and (.regles | map(.id)) == ["R-GEN"]
        and .regles[0].nb_fichiers == 3' >/dev/null \
        || fail "1.10 touché par 1.1 : $(crit "$j" 1.10)"
}

test_declaration_conforme_contredite() {
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" "$DEFAUT_PY" \
        '{"criteres":{"1.1":{"statut":"conforme","justification":"j","preuve":"p"}}}')"
    crit "$j" 1.1 | jq -e '.statut == "non_conforme" and .conflit == true
        and .declaration.statut == "conforme"' >/dev/null \
        || fail "déclaration conforme contredite : $(crit "$j" 1.1)"
}

test_non_applicable_contredit() {
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" "$DEFAUT_PY" \
        '{"criteres":{"1.1":{"statut":"non_applicable","justification":"j"}}}')"
    crit "$j" 1.1 | jq -e '.statut == "non_conforme" and .conflit == true' >/dev/null \
        || fail "non applicable contredit : $(crit "$j" 1.1)"
}

test_exemption_ecartee() {
    local f='[{"etat":"decision","id":"R-PY","fichier":"a.py","ligne":"3","detail":"export voulu"}]'
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" "$f" '{}')"
    crit "$j" 1.1 | jq -e '.statut == "non_applicable_audit" and .regles[0].statut == "exemptee"' >/dev/null \
        || fail "exemption non écartée : $(crit "$j" 1.1)"
    printf '%s' "$j" | jq -e '.exemptions == [{"id":"R-PY","fichier":"a.py","ligne":"3",
        "origine":"decision","detail":"export voulu","criteres":["1.1"]}]' >/dev/null \
        || fail "exemption mal listée : $(printf '%s' "$j" | jq -c .exemptions)"
    printf '%s' "$j" | jq -e '.compte.non_applicable == 1' >/dev/null || fail "exemption comptée"
}

test_exemption_plus_regle_conforme() {
    local r; r="$(printf '%s' "$CONF_R" | jq -c 'map(if .id == "R-GEN" then .rgesn_ref = "1.1, 1.10" else . end)')"
    local f='[{"etat":"ignore","id":"R-PY","fichier":"a.py","ligne":"","detail":"a\\.py"}]'
    local j; j="$(conf_eval "$r" "$CONF_C" "$CONF_X" "$f" '{}')"
    crit "$j" 1.1 | jq -e '.statut == "conforme_audit"' >/dev/null \
        || fail "exemption + règle conforme : $(crit "$j" 1.1)"
    printf '%s' "$j" | jq -e '.exemptions[0] | .origine == "ignore" and .ligne == ""' >/dev/null \
        || fail "exemption ignore : $(printf '%s' "$j" | jq -c .exemptions)"
}

test_sans_preuve_non_evalue() {
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" '[]' '{}')"
    crit "$j" 2.1 | jq -e '.statut == "non_evalue"
        and ([.regles[] | .statut] == ["non_applicable","sans_preuve"])' >/dev/null \
        || fail "sans preuve : $(crit "$j" 2.1)"
    j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" '[]' \
        '{"criteres":{"2.1":{"statut":"conforme","justification":"j","preuve":"p","question":"Q"}}}')"
    crit "$j" 2.1 | jq -e '.statut == "conforme_declare" and .conflit == false
        and .declaration == {"statut":"conforme","justification":"j","preuve":"p"}' >/dev/null \
        || fail "déclaration conforme : $(crit "$j" 2.1)"
    j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" '[]' \
        '{"criteres":{"2.1":{"statut":"","justification":"","preuve":""}}}')"
    crit "$j" 2.1 | jq -e '.statut == "non_evalue" and .declaration == null' >/dev/null \
        || fail "statut vide non ignoré : $(crit "$j" 2.1)"
    j="$(conf_eval '[]' "$CONF_C" "$CONF_X" '[]' '{}')"
    crit "$j" 1.1 | jq -e '.statut == "non_evalue" and .regles == []' >/dev/null \
        || fail "critère sans règle : $(crit "$j" 1.1)"
}

test_framework_absent() {
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" '[]' '{}')"
    crit "$j" 2.1 | jq -e '.regles[] | select(.id == "R-NG") | .statut == "non_applicable"' >/dev/null \
        || fail "R-NG applicable sans angular"
    printf '%s' "$j" | jq -e '.sources == ["https://a","https://b"]' >/dev/null \
        || fail "sources d'une règle non applicable : $(printf '%s' "$j" | jq -c .sources)"
    j="$(conf_eval "$CONF_R" "$CONF_C" '{"nb_fichiers":3,"extensions":{"py":2,"ts":1},"frameworks":["angular"]}' '[]' '{}')"
    crit "$j" 2.1 | jq -e '.regles[] | select(.id == "R-NG") | .statut == "conforme_audit"' >/dev/null \
        || fail "R-NG non applicable avec angular"
    j="$(conf_eval "$CONF_R" "$CONF_C" '{"nb_fichiers":1,"extensions":{"ts":1},"frameworks":[]}' '[]' '{}')"
    crit "$j" 1.1 | jq -e '.statut == "non_applicable_audit" and .regles[0].nb_fichiers == 0' >/dev/null \
        || fail "R-PY applicable sans .py : $(crit "$j" 1.1)"
}

# 1.1 non conforme, 1.10 conforme (audit), 2.1 conforme (déclaré), 2.2 non applicable.
conf_taux() {
    local c; c="$(printf '%s' "$CONF_C" | jq -c '. + [{"num":"2.2","famille":"2","question":"Q 2.2"}]')"
    conf_eval "$CONF_R" "$c" "$CONF_X" "$DEFAUT_PY" \
        '{"criteres":{"2.1":{"statut":"conforme","justification":"j","preuve":"p"},
                      "2.2":{"statut":"non_applicable","justification":"j"}}}' "$1"
}

test_taux() {
    local j; j="$(conf_taux 60)"
    printf '%s' "$j" | jq -e '.taux == 66.7 and .verdict == "conforme" and .seuil == 60
        and .compte == {"conforme_audit":1,"conforme_declare":1,"non_conforme":1,"non_evalue":0,"non_applicable":1}' >/dev/null \
        || fail "taux seuil 60 : $(printf '%s' "$j" | jq -c '{taux,verdict,compte}')"
    j="$(conf_taux 70)"
    printf '%s' "$j" | jq -e '.taux == 66.7 and .verdict == "non_conforme"' >/dev/null \
        || fail "taux seuil 70 : $(printf '%s' "$j" | jq -c '{taux,verdict}')"
}

test_denominateur_nul() {
    local j; j="$(conf_eval "$CONF_R" "$CONF_C" "$CONF_X" '[]' \
        '{"criteres":{"1.1":{"statut":"non_applicable","justification":"j"},
                      "1.10":{"statut":"non_applicable","justification":"j"},
                      "2.1":{"statut":"non_applicable","justification":"j"}}}')"
    printf '%s' "$j" | jq -e '.taux == null and .verdict == "non_conforme"
        and .compte.non_applicable == 3 and (.familles | all(.taux == null and .evalues == 0))' >/dev/null \
        || fail "dénominateur nul : $(printf '%s' "$j" | jq -c '{taux,verdict,compte,familles}')"
}

test_familles() {
    local j; j="$(conf_taux 60)"
    printf '%s' "$j" | jq -e '.familles == [{"famille":"1","taux":50,"conformes":1,"evalues":2},
                                            {"famille":"2","taux":100,"conformes":1,"evalues":1}]
        and ([.familles[].conformes] | add) == (.compte.conforme_audit + .compte.conforme_declare)
        and ([.familles[].evalues] | add) == (.compte.conforme_audit + .compte.conforme_declare
                                              + .compte.non_conforme + .compte.non_evalue)' >/dev/null \
        || fail "familles : $(printf '%s' "$j" | jq -c .familles)"
}

test_findings_defaut
test_findings_decision
test_findings_ignore
test_chemin_espace
test_chemin_tabulation
test_findings_sans_resume
test_rgesn_ref_precis
test_criteres
test_contexte_extensions
test_contexte_sans_framework
test_contexte_react
test_contexte_chemin_espace
test_regles_json
test_regle_defaut_rend_critere_non_conforme
test_declaration_conforme_contredite
test_non_applicable_contredit
test_exemption_ecartee
test_exemption_plus_regle_conforme
test_sans_preuve_non_evalue
test_framework_absent
test_taux
test_denominateur_nul
test_familles
echo "OK: test-eco-conformite.sh"

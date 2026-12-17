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
                         "preuves":[{"fichier":"a.py","ligne":"3"}],"nb_fichiers":2,"cible":true}]' >/dev/null \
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
        and .compte == {"conforme_audit":1,"conforme_audit_partiel":0,"conforme_declare":1,"non_conforme":1,"non_evalue":0,"non_applicable":1}' >/dev/null \
        || fail "taux seuil 60 : $(printf '%s' "$j" | jq -c '{taux,verdict,compte}')"
    j="$(conf_taux 70)"
    printf '%s' "$j" | jq -e '.taux == 66.7 and .verdict == "non_conforme"' >/dev/null \
        || fail "taux seuil 70 : $(printf '%s' "$j" | jq -c '{taux,verdict}')"
}

# Critère 3.1 seul : R-A détectable (générique), R-B non détectable.
PART_C='[{"num":"3.1","famille":"3","question":"Q 3.1"}]'
PART_A='{"id":"R-A","title":"A","gr491_famille":"G","rgesn_ref":"3.1","extensions":null,"detectable":true,"langage":null,"sources":[]}'
PART_B='{"id":"R-B","title":"B","gr491_famille":"G","rgesn_ref":"3.1","extensions":null,"detectable":false,"langage":null,"sources":[]}'

test_audit_partiel() {
    local j; j="$(conf_eval "[$PART_A,$PART_B]" "$PART_C" "$CONF_X" '[]' '{}')"
    printf '%s' "$j" | jq -e '.criteres[0].statut == "conforme_audit_partiel" and .taux == 100
        and .verdict == "conforme" and .compte.conforme_audit_partiel == 1
        and .familles == [{"famille":"3","taux":100,"conformes":1,"evalues":1}]' >/dev/null \
        || fail "audit partiel : $(printf '%s' "$j" | jq -c '{taux,compte,s:.criteres[0].statut}')"
}

test_audit_partiel_defaut() {
    local j; j="$(conf_eval "[$PART_A,$PART_B]" "$PART_C" "$CONF_X" \
        '[{"etat":"defaut","id":"R-A","fichier":"a.py","ligne":"1","detail":""}]' '{}')"
    printf '%s' "$j" | jq -e '.criteres[0].statut == "non_conforme" and .taux == 0' >/dev/null \
        || fail "audit partiel avec défaut : $(printf '%s' "$j" | jq -c '{taux,s:.criteres[0].statut}')"
}

test_non_evalue_tout_sans_preuve() {
    local j; j="$(conf_eval "[$PART_B]" "$PART_C" "$CONF_X" '[]' '{}')"
    printf '%s' "$j" | jq -e '.criteres[0].statut == "non_evalue" and .compte.non_evalue == 1 and .taux == 0' >/dev/null \
        || fail "tout sans preuve : $(printf '%s' "$j" | jq -c '{taux,s:.criteres[0].statut}')"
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

test_contexte_sans_extension() {
    . "$HERE/conformite-lib.sh"
    local j; j="$(contexte_json Dockerfile a.py)"
    printf '%s' "$j" | jq -e '.extensions == {"dockerfile":1,"py":1} and .nb_fichiers == 2' >/dev/null \
        || fail "fichier sans extension non compté : $j"
}

# 2/3 = 66.666... s'affiche 66.7 mais reste sous un seuil de 66.7.
test_verdict_taux_non_arrondi() {
    local j; j="$(conf_taux 66.7)"
    printf '%s' "$j" | jq -e '.taux == 66.7 and .verdict == "non_conforme"' >/dev/null \
        || fail "verdict sur le taux arrondi : $(printf '%s' "$j" | jq -c '{taux,verdict}')"
}


# --- Commande eco-conformite.sh : dépôts git de test -----------------------

CONF="$HERE/eco-conformite.sh"
CERT=CERTIFICAT-ECOCONCEPTION.md

# mk_depot <dossier> : initialise un dépôt git et commite tout son contenu.
mk_depot() {
    (cd "$1" && git init -q && git add -A \
        && git -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false \
               -c core.hooksPath=/dev/null commit -qm init)
}

# declarer_conformes <dossier> : conformite.json qui déclare les 78 critères conformes.
declarer_conformes() {
    . "$HERE/conformite-lib.sh"
    mkdir -p "$1/.green-claude"
    criteres_json "$HERE/../references/rgesn-2024.md" | jq '{seuil: 60, criteres: (map({key: .num,
        value: {statut: "conforme", justification: "revue faite", preuve: "docs/revue.md"}}) | from_entries)}' \
        > "$1/.green-claude/conformite.json"
}

# section <fichier> <titre> : lignes de la section ### <titre>, jusqu'au titre suivant.
section() {
    awk -v t="### $2" '$0 == t { on = 1; next } on && /^#/ { exit } on' "$1"
}

test_e2e_au_dessus() {
    local d="$TMP/e2e ok"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"
    declarer_conformes "$d"; mk_depot "$d"
    (cd "$d" && bash "$CONF") 2>"$TMP/e2e.err" || fail "sortie non nulle : $(cat "$TMP/e2e.err")"
    local c="$d/$CERT" sha; sha="$(git -C "$d" rev-parse --short HEAD)"
    grep -qF "Certificat de conformité à l'écoconception, délivré par Green Claude" "$c" || fail "titre absent"
    grep -qF '**Verdict : conforme** au seuil de 60 %, au regard de Green Claude' "$c" || fail "verdict conforme absent"
    grep -qF '| Taux de conformité au regard de Green Claude | 100 % |' "$c" || fail "libellé du taux"
    grep -qF 'RGESN 2024' "$c" || fail "RGESN 2024 absent"
    grep -qF "$sha" "$c" || fail "SHA court absent"
    grep -qF "Ce document ne vaut ni audit ni certificat RGESN" "$c" || fail "rappel absent en tête"
    grep -qF 'Elle ne vaut ni audit, ni certificat RGESN, ni label' "$c" || fail "nature absente"
    ! grep -qF 'modifications non commitées' "$c" || fail "dépôt propre signalé sale"
    grep -qxF 'Taux de conformité au regard de Green Claude (évaluation de maturité, ni audit ni certificat RGESN) : 100 % (seuil 60 %) : conforme. Certificat : CERTIFICAT-ECOCONCEPTION.md' \
        "$TMP/e2e.err" || fail "ligne stderr : $(cat "$TMP/e2e.err")"
    # Sections 1 à 7 dans l'ordre de la spec.
    local ordre; ordre="$(grep -E '^## ' "$c" | tr '\n' '|')"
    [ "$ordre" = "## Référentiels cités|## Nature du certificat|## Méthode d'évaluation|## Synthèse|## Détail par critère|## Conflits, exemptions et exclusions|" ] \
        || fail "ordre des sections : $ordre"
}

test_e2e_sans_declaration() {
    local d="$TMP/e2e nodecl"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "sortie non nulle sans déclaration"
    grep -qF 'Verdict : non conforme' "$d/$CERT" || fail "verdict non conforme absent"
    grep -qF -- '--init' "$d/$CERT" || fail "--init non suggéré"
}

test_declarations_invalides() {
    local cas d err n=0
    for cas in 'conformite.json|{"criteres": ' \
               '99.9|{"criteres":{"99.9":{"statut":"conforme","justification":"j","preuve":"p"}}}' \
               '1.3|{"criteres":{"1.3":{"statut":"non_conforme","justification":""}}}' \
               '5.3|{"criteres":{"5.3":{"statut":"conforme","justification":"j"}}}' \
               '4.1|{"criteres":{"4.1":{"statut":"oui","justification":"j"}}}'; do
        n=$((n + 1)); d="$TMP/invalide$n"; mkdir -p "$d/.green-claude"
        printf 'x = 1\n' > "$d/app.py"
        printf '%s' "${cas#*|}" > "$d/.green-claude/conformite.json"
        mk_depot "$d"
        local rc=0
        err="$(cd "$d" && bash "$CONF" 2>&1 >/dev/null)" || rc=$?
        [ "$rc" = 2 ] || fail "cas ${cas%%|*} : sortie $rc au lieu de 2"
        printf '%s' "$err" | grep -qF "${cas%%|*}" || fail "cas ${cas%%|*} non nommé : $err"
        [ ! -e "$d/$CERT" ] || fail "cas ${cas%%|*} : certificat écrit"
    done
}

test_worktree_sale() {
    local d="$TMP/sale"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    printf 'y = 2\n' >> "$d/app.py"
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "sortie non nulle"
    grep -qF 'modifications non commitées' "$d/$CERT" || fail "worktree sale non signalé"
}

test_exemption_dans_certificat() {
    local d="$TMP/exemption"; mkdir -p "$d/.green-claude"
    echo 'SELECT * FROM t;' > "$d/query.sql"
    echo 'ECO-BACK-01  query.sql  ACCEPTED  export brut voulu' > "$d/.green-claude/decisions.md"
    mk_depot "$d"
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "sortie non nulle"
    local s; s="$(section "$d/$CERT" Exemptions)"
    printf '%s' "$s" | grep -F 'ECO-BACK-01' | grep -F 'query.sql' | grep -qF 'export brut voulu' \
        || fail "exemption absente : $s"
    ! grep -F '`ECO-BACK-01`' "$d/$CERT" | grep -qF 'Non conforme (audit)' || fail "défaut exempté compté comme défaut"
}

test_xargs_lots() {
    local d="$TMP/lots" i; mkdir -p "$d"
    for i in 1 2 3 4; do echo 'SELECT id FROM t;' > "$d/a$i.sql"; done
    echo 'SELECT * FROM t;' > "$d/a5.sql"
    mk_depot "$d"
    (cd "$d" && GREEN_CLAUDE_XARGS_N=2 bash "$CONF" 2>/dev/null) || fail "sortie non nulle"
    grep -qF 'a5.sql:1' "$d/$CERT" || fail "défaut du dernier lot perdu"
    rm -f "$d/$CERT"
    cat > "$TMP/faux-audit.sh" <<'EOF'
n="$(cat "$COMPTEUR" 2>/dev/null || echo 0)"; n=$((n + 1)); echo "$n" > "$COMPTEUR"
[ "$n" -lt 2 ] || exit 1
EOF
    local rc=0
    (cd "$d" && GREEN_CLAUDE_XARGS_N=2 GREEN_CLAUDE_AUDIT_BIN="$TMP/faux-audit.sh" \
        COMPTEUR="$TMP/compteur" bash "$CONF" 2>/dev/null) || rc=$?
    [ "$rc" = 2 ] || fail "échec du 2e lot : sortie $rc au lieu de 2"
    [ ! -e "$d/$CERT" ] || fail "certificat écrit malgré l'échec d'un lot"
}

test_init() {
    local d="$TMP/init"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    (cd "$d" && bash "$CONF" --init 2>/dev/null) || fail "--init en échec"
    local f="$d/.green-claude/conformite.json"
    jq -e '.seuil == 60 and (.criteres | length) > 0 and (.criteres | all(
        .statut == "" and .justification == "" and .preuve == "" and (.question | length) > 0))' "$f" >/dev/null \
        || fail "fichier --init : $(head -c 300 "$f")"
    [ ! -e "$d/$CERT" ] || fail "--init a écrit un certificat"
    local n; n="$(jq '.criteres | length' "$f")"
    (cd "$d" && bash "$CONF" --sortie - 2>/dev/null) | grep -qxF "| Non évalués | $n |" \
        || fail "--init : $n entrées, différent du nombre de critères non évalués"
    local rc=0 avant; avant="$(cat "$f")"
    (cd "$d" && bash "$CONF" --init 2>/dev/null) || rc=$?
    [ "$rc" = 2 ] || fail "second --init : sortie $rc au lieu de 2"
    [ "$(cat "$f")" = "$avant" ] || fail "second --init a écrasé le fichier"
    # --init reprend le seuil donné en ligne de commande.
    local d2="$TMP/init-seuil"; mkdir -p "$d2"
    printf 'x = 1\n' > "$d2/app.py"; mk_depot "$d2"
    (cd "$d2" && bash "$CONF" --init --seuil 75 2>/dev/null) || fail "--init --seuil en échec"
    jq -e '.seuil == 75' "$d2/.green-claude/conformite.json" >/dev/null || fail "--init ignore --seuil"
}

test_seuil_cli() {
    local d="$TMP/seuil"; mkdir -p "$d/.green-claude"
    printf 'x = 1\n' > "$d/app.py"
    echo '{"seuil": 75, "criteres": {}}' > "$d/.green-claude/conformite.json"
    mk_depot "$d"
    local err
    err="$(cd "$d" && bash "$CONF" --sortie "$d/mon certificat.md" 2>&1 >/dev/null)" || fail "sortie non nulle"
    printf '%s' "$err" | grep -qF '(seuil 75 %)' || fail "seuil du fichier ignoré : $err"
    [ -s "$d/mon certificat.md" ] || fail "--sortie FICHIER non écrit"
    err="$(cd "$d" && bash "$CONF" --seuil 90 --sortie - 2>&1 >"$TMP/seuil.md")" || fail "sortie non nulle"
    printf '%s' "$err" | grep -qF '(seuil 90 %)' || fail "--seuil ne l'emporte pas : $err"
    printf '%s' "$err" | grep -qF 'Certificat : sortie standard' || fail "stderr --sortie - : $err"
    grep -qF 'Seuil | 90 %' "$TMP/seuil.md" || fail "seuil 90 absent du certificat"
    [ ! -e "$d/$CERT" ] || fail "--sortie - a écrit un fichier"
    local rc=0
    (cd "$d" && bash "$CONF" --seuil abc 2>/dev/null) || rc=$?
    [ "$rc" = 2 ] || fail "--seuil abc : sortie $rc au lieu de 2"
}

test_depot_sans_identifiants() {
    local d="$TMP/url"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    git -C "$d" remote add origin 'https://user:p@ss@example.org/r.git?token=x'
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "sortie non nulle"
    grep -qF '(https://example.org/r.git)' "$d/$CERT" || fail "URL du dépôt : $(grep Dépôt "$d/$CERT")"
    ! grep -qE 'p@ss|token=' "$d/$CERT" || fail "identifiants ou jeton dans le certificat"
}

test_perimetre_sous_dossier() {
    local d="$TMP/perimetre"; mkdir -p "$d/sub/.green-claude" "$d/.green-claude"
    echo 'SELECT * FROM t;' > "$d/q.sql"; echo 'SELECT id FROM t;' > "$d/sub/x.sql"
    echo '{"seuil": 75, "criteres": {}}' > "$d/.green-claude/conformite.json"
    echo '{"seuil": "cassé"' > "$d/sub/.green-claude/conformite.json"
    mk_depot "$d"
    local err
    err="$(cd "$d/sub" && bash "$CONF" 2>&1 >/dev/null)" || fail "depuis un sous-dossier : $err"
    printf '%s' "$err" | grep -qF '(seuil 75 %)' || fail ".green-claude lu hors de la racine : $err"
    grep -qF '| Périmètre évalué | tout le dépôt (fichiers suivis par Git) |' "$d/$CERT" || fail "périmètre complet absent"
    grep -qF '`q.sql:1`' "$d/$CERT" || fail "défaut à la racine manqué depuis sub/"
    rm -f "$d/$CERT"
    (cd "$d/sub" && bash "$CONF" x.sql 2>/dev/null) || fail "chemin depuis sub/"
    grep -qF '| Périmètre évalué | partiel : `sub/x.sql` |' "$d/$CERT" || fail "périmètre partiel : $(grep Périmètre "$d/$CERT")"
    ! grep -qF 'q.sql:1' "$d/$CERT" || fail "fichier hors périmètre audité"
    local rc=0
    (cd "$d" && bash "$CONF" absent.sql 2>/dev/null) || rc=$?
    [ "$rc" = 2 ] || fail "chemin introuvable : sortie $rc au lieu de 2"
}

test_green_claude_non_suivi() {
    local d="$TMP/gc-non-suivi"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    mkdir -p "$d/.green-claude"; echo '{"criteres": {}}' > "$d/.green-claude/conformite.json"
    local err; err="$(cd "$d" && bash "$CONF" 2>&1 >/dev/null)" || fail "sortie non nulle"
    grep -qF 'modifications non commitées' "$d/$CERT" || fail "conformite.json non suivi non signalé"
    printf '%s' "$err" | grep -qF 'modifications non commitées' || fail "stderr sans avertissement : $err"
}

test_origine_locale_omise() {
    local d="$TMP/origine-locale"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    git -C "$d" remote add origin "$TMP/ailleurs/depot.git"
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "sortie non nulle"
    grep -qxF '| Dépôt | origine-locale |' "$d/$CERT" || fail "chemin local publié : $(grep Dépôt "$d/$CERT")"
    git -C "$d" remote set-url origin 'git@example.org:equipe/depot.git'
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "sortie non nulle (scp)"
    grep -qxF '| Dépôt | origine-locale (git@example.org:equipe/depot.git) |' "$d/$CERT" \
        || fail "URL scp absente : $(grep Dépôt "$d/$CERT")"
}

test_ancien_certificat_garde() {
    local d="$TMP/ancien"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    (cd "$d" && bash "$CONF" 2>/dev/null) || fail "premier certificat"
    local avant rc=0 err; avant="$(cat "$d/$CERT")"
    printf '#!/bin/bash\nexit 1\n' > "$TMP/audit-ko.sh"
    err="$(cd "$d" && GREEN_CLAUDE_AUDIT_BIN="$TMP/audit-ko.sh" bash "$CONF" 2>&1 >/dev/null)" || rc=$?
    [ "$rc" = 2 ] || fail "audit en échec : sortie $rc au lieu de 2"
    printf '%s' "$err" | grep -qF "l'ancien certificat n'a pas été mis à jour" || fail "ancien certificat non signalé : $err"
    [ "$(cat "$d/$CERT")" = "$avant" ] || fail "ancien certificat modifié"
    [ -z "$(find "$d" -maxdepth 1 -name "$CERT.*")" ] || fail "fichier temporaire laissé"
}

test_synthese_pris_en_compte() {
    local d="$TMP/synthese"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    (cd "$d" && bash "$CONF" --sortie - 2>/dev/null) > "$TMP/synthese.md" || fail "sortie non nulle"
    grep -qE 'sur [0-9]+ pris en compte dans le taux \(dont [0-9]+ non évalué\(s\), comptés non conformes\)' "$TMP/synthese.md" \
        || fail "phrase de synthèse"
    grep -qF '| Famille RGESN | Taux | Conformes / pris en compte |' "$TMP/synthese.md" || fail "colonne familles"
    ! grep -qF 'évalué(s).' "$TMP/synthese.md" || fail "ancien libellé « évalués »"
}

test_aucun_fichier() {
    local d="$TMP/vide"; mkdir -p "$d"; echo '# doc' > "$d/README.md"; mk_depot "$d"
    local rc=0
    (cd "$d" && bash "$CONF" 2>/dev/null) || rc=$?
    [ "$rc" = 2 ] || fail "aucun fichier auditable : sortie $rc au lieu de 2"
}

test_green_claude_ignore_par_git() {
    local d="$TMP/gc-ignore-git"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; echo '.green-claude/' > "$d/.gitignore"; mk_depot "$d"
    mkdir -p "$d/.green-claude"; echo '{"seuil": 0, "criteres": {}}' > "$d/.green-claude/conformite.json"
    local err; err="$(cd "$d" && bash "$CONF" 2>&1 >/dev/null)" || fail "sortie non nulle"
    grep -qF 'modifications non commitées' "$d/$CERT" || fail "conformite.json ignoré par Git non signalé"
    printf '%s' "$err" | grep -qF 'modifications non commitées' || fail "stderr sans avertissement : $err"
}

test_exemptions_env_ignorees() {
    local d="$TMP/gc-env"; mkdir -p "$d"
    echo 'SELECT * FROM t;' > "$d/query.sql"; mk_depot "$d"
    echo 'ECO-BACK-01  query.sql  ACCEPTED  ailleurs' > "$TMP/decisions-env.md"
    echo 'query\.sql' > "$TMP/ignore-env"
    (cd "$d" && GREEN_CLAUDE_DECISIONS="$TMP/decisions-env.md" GREEN_CLAUDE_IGNORE="$TMP/ignore-env" \
        bash "$CONF" 2>/dev/null) || fail "sortie non nulle"
    grep -qF '`query.sql:1`' "$d/$CERT" || fail "exemption lue dans l'environnement"
    ! grep -qF 'ailleurs' "$d/$CERT" || fail "décision de l'environnement dans le certificat"
}

test_aide() {
    local h; h="$(bash "$CONF" --help)" || fail "--help en échec"
    [ "$(printf '%s\n' "$h" | head -1)" = "Usage : eco-conformite.sh [--seuil N] [--sortie FICHIER|-] [--init] [chemin...]" ] \
        || fail "--help : première ligne $(printf '%s\n' "$h" | head -1)"
    printf '%s\n' "$h" | tail -1 | grep -qF 'le certificat cite ce périmètre' || fail "--help tronqué"
}

test_green_codex_hors_referentiels() {
    local d="$TMP/referentiels"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    (cd "$d" && bash "$CONF" --sortie - 2>/dev/null) > "$TMP/referentiels.md" || fail "sortie non nulle"
    ! grep -qi 'codex' "$TMP/referentiels.md" || fail "Green Codex cité comme référentiel"
    grep -qF 'RGESN, Référentiel général' "$TMP/referentiels.md" || fail "RGESN absent des référentiels"
    grep -qF "Green Claude n'en vérifie pas les exigences" "$TMP/referentiels.md" || fail "portée des démarches voisines absente"
    local r
    for r in '- RGAA, ' '- RIA31, ' '- Charte Numérique Responsable' '- Charte IA Responsable' '- Opquast, '; do
        grep -qF -- "$r" "$TMP/referentiels.md" || fail "démarche voisine absente : $r"
    done
}

test_preuve_sans_langage_cible() {
    local d="$TMP/cible"; mkdir -p "$d"
    printf 'x = 1\n' > "$d/app.py"; mk_depot "$d"
    (cd "$d" && bash "$CONF" --sortie - 2>/dev/null) > "$TMP/cible.md" || fail "sortie non nulle"
    grep -qF 'règle sans langage cible, appliquée au seul fichier analysé' "$TMP/cible.md" \
        || fail "preuve des règles sans langage cible"
    printf 'y = 2\n' > "$d/b.py"; (cd "$d" && git add b.py && git -c user.name=t -c user.email=t@example.invalid -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -qm b)
    (cd "$d" && bash "$CONF" --sortie - 2>/dev/null) > "$TMP/cible2.md" || fail "sortie non nulle (2 fichiers)"
    grep -qF 'règle sans langage cible, appliquée aux 2 fichiers analysés' "$TMP/cible2.md" \
        || fail "preuve des règles sans langage cible (pluriel)"
    grep -qF "l'audit n'a trouvé aucun défaut dans les règles liées qu'il vérifie" "$TMP/cible.md" \
        || fail "puce audit partiel"
    grep -qF '(`conformite.json`, `decisions.md`, `ignore`)' "$TMP/cible.md" || fail "phrase de reproductibilité"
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
test_contexte_sans_extension
test_verdict_taux_non_arrondi
test_e2e_au_dessus
test_e2e_sans_declaration
test_declarations_invalides
test_worktree_sale
test_exemption_dans_certificat
test_xargs_lots
test_init
test_seuil_cli
test_aucun_fichier
test_depot_sans_identifiants
test_audit_partiel
test_audit_partiel_defaut
test_non_evalue_tout_sans_preuve
test_perimetre_sous_dossier
test_green_claude_non_suivi
test_origine_locale_omise
test_ancien_certificat_garde
test_synthese_pris_en_compte
test_green_claude_ignore_par_git
test_exemptions_env_ignorees
test_preuve_sans_langage_cible
test_green_codex_hors_referentiels
test_aide
echo "OK: test-eco-conformite.sh"

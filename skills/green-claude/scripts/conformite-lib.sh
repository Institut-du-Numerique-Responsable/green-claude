#!/bin/bash
# Bibliothèque du certificat de conformité RGESN : critères, contexte du dépôt,
# règles aplaties. À sourcer ; aucun effet de bord au chargement.
# Bash 3.2 + jq.

_CONF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=audit-common.sh
. "$_CONF_DIR/audit-common.sh"

# Fichiers de langage soumis à la détection de framework.
# shellcheck disable=SC2034  # lue par eco-conformite.sh, qui source ce fichier
FRAMEWORK_RULES="angular react solid"

# criteres_json <rgesn-2024.md> : [{"num","famille","question"}] trié numériquement.
criteres_json() {
    awk '
        /<!-- crosswalk:start -->/ { on = 1; next }
        /<!-- crosswalk:end -->/   { on = 0 }
        on && /^\| *\[[0-9]+\.[0-9]+\]/ {
            n = split($0, c, "|")
            num = c[2]; sub(/^ *\[/, "", num); sub(/\].*$/, "", num)
            q = c[3]; sub(/^ +/, "", q); sub(/ +$/, "", q)
            printf "%s\t%s\n", num, q
        }
    ' "$1" | jq -R -s '
        split("\n") | map(select(length > 0) | split("\t")
            | {num: .[0], famille: (.[0] | split(".")[0]), question: .[1]})
        | sort_by(.num | split(".") | map(tonumber))'
}

# _framework_de_package <package.json> : imprime angular/react/solid trouvés.
_framework_de_package() {
    jq -r '[(.dependencies // {}), (.devDependencies // {})] | add // {} | keys[]
        | if . == "@angular/core" then "angular"
          elif . == "react" then "react"
          elif . == "solid-js" then "solid" else empty end' "$1" 2>/dev/null || true
}

# contexte_json <fichier>... : {"nb_fichiers","extensions":{ext:n},"frameworks":[]}
contexte_json() {
    local f ext fw found="" exts=""
    for f in "$@"; do
        # ext_of comme is_auditable_file : Dockerfile compte en « dockerfile ».
        ext="$(ext_of "$f")"; exts="$exts$ext"$'\n'
        case "${f##*/}" in
            package.json) [ -f "$f" ] && found="$found$(_framework_de_package "$f")"$'\n' ;;
        esac
        case "$ext" in
            js|jsx|ts|tsx|mjs|cjs)
                if [ -f "$f" ]; then
                    for fw in "react:react" "solid:solid-js" "angular:@angular/core"; do
                        grep -qE "(from|require\\()[[:space:]]*['\"]${fw#*:}['\"]" "$f" 2>/dev/null \
                            && found="$found${fw%%:*}"$'\n'
                    done
                fi ;;
        esac
    done
    [ -f package.json ] && found="$found$(_framework_de_package package.json)"$'\n'
    jq -n --argjson n "$#" --arg exts "$exts" --arg fws "$found" '
        {nb_fichiers: $n,
         extensions: ($exts | split("\n") | map(select(length > 0))
                      | group_by(.) | map({key: .[0], value: length}) | from_entries),
         frameworks: ($fws | split("\n") | map(select(length > 0)) | unique)}'
}

# regles_json <rules_dir> : tableau R des règles aplaties (hors usage et tokens).
regles_json() {
    local dir="$1" f
    for f in "$dir/ecoconception.json" "$dir"/langages/*.json; do
        jq --arg lang "$( [ "$(basename "$f")" = ecoconception.json ] || basename "$f" .json )" '
            (.metadata.extensions // null) as $mext
            | (.metadata.sources // []) as $src
            | [ .categories[].rules[]
                | {id, title, gr491_famille, rgesn_ref,
                   extensions: (.extensions // $mext),
                   detectable: ( ((.patterns | type) == "array" and (.patterns | length) > 0)
                                 or ((.detector | type) == "string" and (.detector | length) > 0) ),
                   langage: (if $lang == "" then null else $lang end),
                   sources: $src} ]' "$f" || return 1
    done | jq -s 'add'
}

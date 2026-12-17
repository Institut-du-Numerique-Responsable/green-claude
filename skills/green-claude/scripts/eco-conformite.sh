#!/bin/bash
# Certificat de conformité à l'écoconception (RGESN 2024), délivré par Green
# Claude. À lancer à la demande, en fin de développement, depuis la racine du
# dépôt audité : aucun hook ni job CI ne l'appelle.
#
# Usage : eco-conformite.sh [--seuil N] [--sortie FICHIER|-] [--init] [chemin...]
#   --seuil N      seuil du verdict, en % (défaut : seuil de
#                  .green-claude/conformite.json, sinon 60)
#   --sortie F     fichier du certificat (défaut : CERTIFICAT-ECOCONCEPTION.md ;
#                  « - » : sortie standard)
#   --init         écrit .green-claude/conformite.json avec un statut vide pour
#                  chaque critère non évalué, sans écrire de certificat
#   chemin...      fichiers ou dossiers à auditer (défaut : fichiers suivis par Git)
#
# Sortie 0 dès que le certificat est écrit, quel que soit le verdict ;
# sortie 2 en cas d'erreur, sans certificat.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# GREEN_CLAUDE_AUDIT_BIN sert aux tests seulement.
AUDIT_BIN="${GREEN_CLAUDE_AUDIT_BIN:-$SCRIPT_DIR/eco-audit.sh}"
LOT="${GREEN_CLAUDE_XARGS_N:-500}"
RULES_DIR="$SCRIPT_DIR/../rules"
DECL_FILE=".green-claude/conformite.json"

erreur() { echo "eco-conformite : $*" >&2; exit 2; }

usage() { sed -n '6,13s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; }

command -v jq >/dev/null 2>&1 || erreur "jq est requis."
# shellcheck source=conformite-lib.sh
. "$SCRIPT_DIR/conformite-lib.sh"
load_audit_extensions || erreur "règles illisibles dans $RULES_DIR."

SEUIL=""; SORTIE="CERTIFICAT-ECOCONCEPTION.md"; INIT=0; CHEMINS=()
while [ $# -gt 0 ]; do
    case "$1" in
        --seuil)  [ $# -ge 2 ] || erreur "--seuil attend une valeur."; SEUIL="$2"; shift 2 ;;
        --sortie) [ $# -ge 2 ] && [ -n "$2" ] || erreur "--sortie attend un fichier ou « - »."
                  SORTIE="$2"; shift 2 ;;
        --init)   INIT=1; shift ;;
        -h|--help) usage; exit 0 ;;
        --)       shift; while [ $# -gt 0 ]; do CHEMINS[${#CHEMINS[@]}]="$1"; shift; done ;;
        -?*)      erreur "option inconnue : $1 (voir --help)." ;;
        *)        CHEMINS[${#CHEMINS[@]}]="$1"; shift ;;
    esac
done

seuil_valide() {
    printf '%s' "$1" | grep -Eq '^[0-9]+([.][0-9]+)?$' \
        && awk -v s="$1" 'BEGIN { exit !(s <= 100) }'
}
[ -z "$SEUIL" ] || seuil_valide "$SEUIL" || erreur "--seuil : nombre entre 0 et 100 attendu, reçu « $SEUIL »."
# JSON refuse « 060 » : on normalise avant --argjson.
[ -z "$SEUIL" ] || SEUIL="$(awk -v s="$SEUIL" 'BEGIN { print s + 0 }')"
printf '%s' "$LOT" | grep -Eq '^[1-9][0-9]*$' || erreur "GREEN_CLAUDE_XARGS_N : entier positif attendu."
if [ "$INIT" -eq 1 ] && [ -e "$DECL_FILE" ]; then
    erreur "$DECL_FILE existe déjà : --init ne l'écrase pas."
fi

TRAVAIL="$(mktemp -d)"
trap 'rm -rf "$TRAVAIL"' EXIT

criteres_json "$SCRIPT_DIR/../references/rgesn-2024.md" > "$TRAVAIL/C.json" \
    || erreur "critères RGESN illisibles."

# Déclarations : validées avant tout calcul.
if [ -f "$DECL_FILE" ]; then
    jq empty "$DECL_FILE" 2>/dev/null || erreur "$DECL_FILE : JSON invalide."
    probleme="$(jq -r --slurpfile c "$TRAVAIL/C.json" '
        # Premier problème seulement.
        first(($c[0] | map(.num)) as $nums
        | def texte: (. // "") | tostring | test("\\S");
          if type != "object" then "racine : un objet JSON est attendu."
          elif has("seuil") and ((.seuil | type) != "number" or .seuil < 0 or .seuil > 100)
            then "seuil : nombre entre 0 et 100 attendu."
          elif has("criteres") and (.criteres | type) != "object"
            then "criteres : un objet est attendu."
          else (.criteres // {}) | to_entries[] | .key as $k | .value as $v
            | if ($nums | any(. == $k) | not) then "critère \($k) : numéro inconnu du RGESN 2024."
              elif ($v | type) != "object" then "critère \($k) : un objet est attendu."
              elif ($v.statut // "") == "" then empty
              elif (["conforme", "non_conforme", "non_applicable"] | any(. == $v.statut) | not)
                then "critère \($k) : statut « \($v.statut) » invalide (attendu : conforme, non_conforme ou non_applicable)."
              elif ($v.justification | texte | not) then "critère \($k) : justification vide."
              elif $v.statut == "conforme" and ($v.preuve | texte | not)
                then "critère \($k) : statut conforme sans preuve."
              else empty end
          end)' "$DECL_FILE")" \
        || erreur "$DECL_FILE : validation impossible."
    [ -z "$probleme" ] || erreur "$DECL_FILE : $probleme"
    cp "$DECL_FILE" "$TRAVAIL/D.json"
    [ -n "$SEUIL" ] || SEUIL="$(jq -r '.seuil // empty' "$DECL_FILE")"
else
    echo '{}' > "$TRAVAIL/D.json"
fi
[ -n "$SEUIL" ] || SEUIL=60

# Fichiers audités : même collecte qu'eco-score.sh.
collect_files() {
    if [ $# -eq 0 ]; then
        if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
            git ls-files -z
        else
            find . -type f -print0
        fi
    else
        for path in "$@"; do
            if [ -d "$path" ]; then
                find "$path" -type f -print0
            elif [ -f "$path" ]; then
                printf '%s\0' "$path"
            fi
        done
    fi
}

FICHIERS=()
while IFS= read -r -d '' f; do
    # Un fichier suivi mais supprimé du worktree n'est pas lisible par l'audit.
    [ -f "$f" ] || continue
    is_auditable_file "$f" || continue
    FICHIERS[${#FICHIERS[@]}]="$f"
done < <(collect_files ${CHEMINS[@]+"${CHEMINS[@]}"})
[ "${#FICHIERS[@]}" -gt 0 ] || erreur "aucun fichier auditable trouvé."

# Audit par lots : l'échec d'un seul lot annule le certificat.
printf '%s\0' "${FICHIERS[@]}" \
    | xargs -0 -n "$LOT" bash "$AUDIT_BIN" --findings > "$TRAVAIL/findings.tsv" \
    || erreur "l'audit a échoué sur au moins un lot de fichiers ; aucun certificat écrit."

jq -R -s '
    split("\n") | map(select(length > 0) | split("\t")
        | if length != 5 or (.[0] as $e | ["defaut", "decision", "ignore"] | any(. == $e) | not)
          then error("ligne --findings inattendue : \(join(" "))")
          else {etat: .[0], id: .[1], fichier: .[2], ligne: .[3], detail: .[4]} end)' \
    "$TRAVAIL/findings.tsv" > "$TRAVAIL/F.json" || erreur "sortie de l'audit illisible."

contexte_json "${FICHIERS[@]}" > "$TRAVAIL/X.json" || erreur "contexte du dépôt illisible."
regles_json "$RULES_DIR" > "$TRAVAIL/R.json" || erreur "règles illisibles dans $RULES_DIR."

# shellcheck disable=SC2086
jq -n -f "$SCRIPT_DIR/conformite.jq" \
    --slurpfile regles "$TRAVAIL/R.json" --slurpfile criteres "$TRAVAIL/C.json" \
    --slurpfile contexte "$TRAVAIL/X.json" --slurpfile findings "$TRAVAIL/F.json" \
    --slurpfile decl "$TRAVAIL/D.json" --argjson seuil "$SEUIL" \
    --argjson frameworks_regles "$(printf '%s\n' $FRAMEWORK_RULES | jq -R . | jq -s -c .)" \
    > "$TRAVAIL/resultat.json" || erreur "calcul de conformité en échec."

if [ "$INIT" -eq 1 ]; then
    mkdir -p "$(dirname "$DECL_FILE")"
    jq '{seuil: 60, criteres: ([.criteres[] | select(.statut == "non_evalue")
          | {key: .num, value: {statut: "", justification: "", preuve: "", question}}] | from_entries)}' \
        "$TRAVAIL/resultat.json" > "$TRAVAIL/init.json"
    mv "$TRAVAIL/init.json" "$DECL_FILE"
    echo "$DECL_FILE écrit : $(jq '.criteres | length' "$DECL_FILE") critère(s) à déclarer (statut, justification, preuve)." >&2
    exit 0
fi

# Identité du dépôt et état du worktree.
DEPOT="$(basename "$PWD")"; COMMIT=""; SALE="non"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    DEPOT="$(basename "$(git rev-parse --show-toplevel)")"
    # Sans identifiants (jusqu'au dernier @ de l'autorité), ni requête, ni fragment.
    origine="$(git remote get-url origin 2>/dev/null | sed -E -e 's#^([a-zA-Z][a-zA-Z0-9+.-]*://)[^/]*@#\1#' -e 's#[?#].*$##' || true)"
    [ -z "$origine" ] || DEPOT="$DEPOT ($origine)"
    COMMIT="$(git rev-parse HEAD 2>/dev/null || true)"
    if [ -n "$(git status --porcelain --untracked-files=no 2>/dev/null)" ] \
       || [ -n "$(printf '%s\0' "${FICHIERS[@]}" | xargs -0 git ls-files --others -- 2>/dev/null)" ]; then
        SALE="oui"
    fi
fi

PLUGIN_JSON="$SCRIPT_DIR/../../../.claude-plugin/plugin.json"
if [ -f "$PLUGIN_JSON" ]; then
    VERSION_GC="$(jq -r '.version // "inconnue"' "$PLUGIN_JSON")"
else
    VERSION_GC="$(awk '/^version:/ { print $2; exit }' "$SCRIPT_DIR/../SKILL.md")"
fi
VERSION_REGLES="$(jq -r '.metadata.version // "inconnue"' "$RULES_DIR/ecoconception.json")"

jq -r -f "$SCRIPT_DIR/conformite-certificat.jq" \
    --arg depot "$DEPOT" --arg commit "$COMMIT" --arg sale "$SALE" \
    --arg date "$(date +%Y-%m-%d)" --arg version_gc "${VERSION_GC:-inconnue}" \
    --arg version_regles "$VERSION_REGLES" \
    "$TRAVAIL/resultat.json" > "$TRAVAIL/certificat.md" || erreur "rendu du certificat en échec."

if [ "$SORTIE" = "-" ]; then
    cat "$TRAVAIL/certificat.md"
    DEST="sortie standard"
else
    cat "$TRAVAIL/certificat.md" > "$SORTIE" || erreur "impossible d'écrire $SORTIE."
    DEST="$SORTIE"
fi

jq -r --arg dest "$DEST" '"Taux de conformité RGESN : "
    + (if .taux == null then "non calculable" else "\(.taux) %" end)
    + " (seuil \(.seuil) %) : "
    + (if .verdict == "conforme" then "conforme" else "non conforme" end)
    + ". Certificat : \($dest)"' "$TRAVAIL/resultat.json" >&2

#!/bin/bash
# Certificat de conformité à l'écoconception, délivré par Green Claude : une
# évaluation de maturité sur la grille du RGESN 2024, ni audit ni certificat
# RGESN. À lancer à la demande, en fin de développement : aucun hook ni job CI
# ne l'appelle. Le script travaille depuis la racine du dépôt Git : il y lit
# .green-claude/ et y écrit le certificat par défaut.
#
# Usage : eco-conformite.sh [--seuil N] [--sortie FICHIER|-] [--init] [chemin...]
#   --seuil N      seuil du verdict, en % (défaut : seuil de
#                  .green-claude/conformite.json, sinon 60)
#   --sortie F     fichier du certificat (défaut : CERTIFICAT-ECOCONCEPTION.md ;
#                  « - » : sortie standard)
#   --init         écrit .green-claude/conformite.json avec un statut vide pour
#                  chaque critère non évalué, sans écrire de certificat
#   chemin...      fichiers ou dossiers à évaluer, dans le dépôt (défaut : tous les
#                  fichiers suivis par Git) ; le certificat cite ce périmètre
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

# CIBLE : certificat existant à la destination. Une erreur ne le remplace pas.
CIBLE=""; TEMP_SORTIE=""
erreur() {
    echo "eco-conformite : $*" >&2
    if [ -n "$CIBLE" ] && [ -f "$CIBLE" ]; then
        echo "eco-conformite : l'ancien certificat n'a pas été mis à jour ($CIBLE)." >&2
    fi
    exit 2
}

usage() { sed -n '8,16s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"; }

command -v jq >/dev/null 2>&1 || erreur "jq est requis."
# shellcheck source=conformite-lib.sh
. "$SCRIPT_DIR/conformite-lib.sh"
load_audit_extensions || erreur "règles illisibles dans $RULES_DIR."

SEUIL=""; SORTIE=""; INIT=0; CHEMINS=()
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
    # case plutôt qu'un pipe vers grep -q : pas de course sous pipefail.
    case "$1" in ''|*[!0-9.]*|.*|*.|*.*.*) return 1 ;; esac
    awk -v s="$1" 'BEGIN { exit !(s <= 100) }'
}
[ -z "$SEUIL" ] || seuil_valide "$SEUIL" || erreur "--seuil : nombre entre 0 et 100 attendu, reçu « $SEUIL »."
# JSON refuse « 060 » : on normalise avant --argjson.
[ -z "$SEUIL" ] || SEUIL="$(awk -v s="$SEUIL" 'BEGIN { print s + 0 }')"
case "$LOT" in ''|0*|*[!0-9]*) erreur "GREEN_CLAUDE_XARGS_N : entier positif attendu." ;; esac

# Le certificat porte sur le dépôt : on travaille depuis sa racine, où se
# trouvent .green-claude/ et le certificat par défaut. Les chemins et --sortie
# donnés par l'utilisateur restent relatifs au dossier d'appel.
APPEL="$(pwd -P)"
RACINE="$APPEL"; EN_GIT=0
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    RACINE="$(cd "$(git rev-parse --show-toplevel)" && pwd -P)" || erreur "racine du dépôt introuvable."
    EN_GIT=1
fi
# chemin_depot <chemin> : chemin relatif à la racine du dépôt.
chemin_depot() {
    local abs
    if [ -d "$1" ]; then
        abs="$(cd "$1" && pwd -P)"
    elif [ -e "$1" ]; then
        abs="$(cd "$(dirname "$1")" && pwd -P)/$(basename "$1")"
    else
        erreur "chemin introuvable : $1"
    fi
    case "$abs" in
        "$RACINE")   printf '.' ;;
        "$RACINE"/*) printf '%s' "${abs#"$RACINE"/}" ;;
        *)           erreur "chemin hors du dépôt audité : $1" ;;
    esac
}
PERIMETRE=()
i=0
while [ "$i" -lt "${#CHEMINS[@]}" ]; do
    PERIMETRE[i]="$(chemin_depot "${CHEMINS[i]}")" || exit 2
    i=$((i + 1))
done
if [ -z "$SORTIE" ]; then
    SORTIE="$RACINE/CERTIFICAT-ECOCONCEPTION.md"
    SORTIE_AFFICHEE="CERTIFICAT-ECOCONCEPTION.md"
    [ "$APPEL" = "$RACINE" ] || SORTIE_AFFICHEE="$SORTIE"
else
    SORTIE_AFFICHEE="$SORTIE"
    case "$SORTIE" in -|/*) ;; *) SORTIE="$APPEL/$SORTIE" ;; esac
fi
cd "$RACINE"

if [ "$INIT" -eq 1 ] && [ -e "$DECL_FILE" ]; then
    erreur "$DECL_FILE existe déjà : --init ne l'écrase pas."
fi

TRAVAIL="$(mktemp -d)"
trap 'rm -rf "$TRAVAIL"; [ -z "$TEMP_SORTIE" ] || rm -f "$TEMP_SORTIE"' EXIT
[ "$INIT" -eq 1 ] || [ "$SORTIE" = "-" ] || CIBLE="$SORTIE"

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
        || erreur "$DECL_FILE : jq n'a pas pu valider le fichier."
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
done < <(collect_files ${PERIMETRE[@]+"${PERIMETRE[@]}"})
[ "${#FICHIERS[@]}" -gt 0 ] || erreur "aucun fichier auditable trouvé."

# Audit par lots : l'échec d'un seul lot annule le certificat. Les exemptions
# viennent des seuls fichiers .green-claude/ du dépôt, jamais de l'environnement.
unset GREEN_CLAUDE_IGNORE GREEN_CLAUDE_DECISIONS GREEN_CLAUDE_SOURCE_FILE GREEN_CLAUDE_BASE_DIR
printf '%s\0' "${FICHIERS[@]}" \
    | xargs -0 -n "$LOT" bash "$AUDIT_BIN" --findings > "$TRAVAIL/findings.tsv" \
    || erreur "un lot de l'audit a échoué ; Green Claude n'écrit aucun certificat."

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
    > "$TRAVAIL/resultat.json" || erreur "le calcul de conformité a échoué."

if [ "$INIT" -eq 1 ]; then
    mkdir -p "$(dirname "$DECL_FILE")" || erreur "impossible de créer $(dirname "$DECL_FILE")."
    jq --argjson seuil "$SEUIL" '{seuil: $seuil, criteres: ([.criteres[] | select(.statut == "non_evalue")
          | {key: .num, value: {statut: "", justification: "", preuve: "", question}}] | from_entries)}' \
        "$TRAVAIL/resultat.json" > "$TRAVAIL/init.json" || erreur "la préparation de $DECL_FILE a échoué."
    mv "$TRAVAIL/init.json" "$DECL_FILE" || erreur "impossible d'écrire $DECL_FILE."
    echo "$DECL_FILE écrit : $(jq '.criteres | length' "$DECL_FILE") critère(s) à déclarer (statut, justification, preuve)." >&2
    exit 0
fi

# Identité du dépôt, périmètre et état du worktree.
DEPOT="$(basename "$RACINE")"; COMMIT=""; SALE="non"
if [ "$EN_GIT" -eq 1 ]; then
    # Seulement une URL distante (schéma réseau ou syntaxe scp) : un chemin
    # local ne regarde pas le destinataire du certificat. Sans identifiants
    # (jusqu'au dernier @ de l'autorité), ni requête, ni fragment.
    origine="$(git remote get-url origin 2>/dev/null || true)"
    case "$origine" in
        [fF][iI][lL][eE]://*) origine="" ;;
        *://*) origine="$(printf '%s' "$origine" | sed -E -e 's#^([a-zA-Z][a-zA-Z0-9+.-]*://)[^/]*@#\1#' -e 's#[?#].*$##')" ;;
        *) grep -Eq '^[^/:@]+@[^/:]+:' <<<"$origine" || origine="" ;;
    esac
    [ -z "$origine" ] || DEPOT="$DEPOT ($origine)"
    COMMIT="$(git rev-parse HEAD 2>/dev/null || true)"
    # Sale : fichier suivi modifié, fichier audité non suivi, ou tout écart dans
    # .green-claude/, y compris un fichier que Git ignore (ignore, decisions.md,
    # conformite.json changent le résultat).
    if [ -n "$(git status --porcelain --untracked-files=no 2>/dev/null)" ] \
       || [ -n "$(git status --porcelain --ignored --untracked-files=all -- .green-claude 2>/dev/null)" ] \
       || [ -n "$(printf '%s\0' "${FICHIERS[@]}" | xargs -0 git ls-files --others -- 2>/dev/null)" ]; then
        SALE="oui"
    fi
fi
if [ "${#PERIMETRE[@]}" -eq 0 ]; then
    PERIMETRE_TXT="$([ "$EN_GIT" -eq 1 ] && echo "tout le dépôt (fichiers suivis par Git)" || echo "tout le dossier")"
else
    PERIMETRE_TXT="partiel : $(printf '%s\n' "${PERIMETRE[@]}" | awk '{ printf "%s`%s`", (NR > 1 ? ", " : ""), $0 }')"
fi

PLUGIN_JSON="$SCRIPT_DIR/../../../.claude-plugin/plugin.json"
if [ -f "$PLUGIN_JSON" ]; then
    VERSION_GC="$(jq -r '.version // "inconnue"' "$PLUGIN_JSON")" || erreur "$PLUGIN_JSON illisible."
else
    VERSION_GC="$(awk '/^version:/ { print $2; exit }' "$SCRIPT_DIR/../SKILL.md")"
fi
VERSION_REGLES="$(jq -r '.metadata.version // "inconnue"' "$RULES_DIR/ecoconception.json")" \
    || erreur "version des règles illisible."

jq -r -f "$SCRIPT_DIR/conformite-certificat.jq" \
    --arg depot "$DEPOT" --arg commit "$COMMIT" --arg sale "$SALE" \
    --arg date "$(date +%Y-%m-%d)" --arg version_gc "${VERSION_GC:-inconnue}" \
    --arg version_regles "$VERSION_REGLES" --arg perimetre "$PERIMETRE_TXT" \
    "$TRAVAIL/resultat.json" > "$TRAVAIL/certificat.md" || erreur "le rendu du certificat a échoué."

if [ "$SORTIE" = "-" ]; then
    cat "$TRAVAIL/certificat.md" || erreur "impossible d'écrire sur la sortie standard."
    DEST="sortie standard"
else
    # Fichier temporaire à côté de la cible, déplacé seulement si tout a réussi.
    TEMP_SORTIE="$(mktemp "$SORTIE.XXXXXX")" || erreur "impossible d'écrire à côté de $SORTIE_AFFICHEE."
    cat "$TRAVAIL/certificat.md" > "$TEMP_SORTIE" && mv -f "$TEMP_SORTIE" "$SORTIE" \
        || erreur "impossible d'écrire $SORTIE_AFFICHEE."
    TEMP_SORTIE=""
    DEST="$SORTIE_AFFICHEE"
fi

jq -r --arg dest "$DEST" --arg sale "$SALE" '"Taux de conformité au regard de Green Claude (évaluation de maturité, ni audit ni certificat RGESN) : "
    + (if .taux == null then "non calculable" else "\(.taux) %" end)
    + " (seuil \(.seuil) %) : "
    + (if .verdict == "conforme" then "conforme" else "non conforme" end)
    + ". Certificat : \($dest)"
    + (if $sale == "oui" then "\nAttention : le dépôt contient des modifications non commitées ; le certificat ne correspond pas exactement au commit cité." else "" end)' \
    "$TRAVAIL/resultat.json" >&2

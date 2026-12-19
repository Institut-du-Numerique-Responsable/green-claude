#!/bin/bash
# Audit éco-conception déterministe : grep les patterns de rules/ecoconception.json
# sur les fichiers passés en argument. Zéro appel modèle — sortie brute pour Claude.
#
# Usage : eco-audit.sh <fichier> [fichier...]
#         eco-audit.sh --list-rules          (checklist des règles sans pattern grep-able)
#         eco-audit.sh --rules               (familles et langages disponibles)
#         eco-audit.sh --rules <nom>...      (vue compacte : famille, langage, fichier, usage, tokens, all)
#         eco-audit.sh --findings <fichier>...  (sortie machine : etat, id, fichier, ligne, detail, séparés par une tabulation)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_FILE="$SCRIPT_DIR/../rules/ecoconception.json"
USAGE_FILE="$SCRIPT_DIR/../rules/usage.json"
TOKENS_FILE="$SCRIPT_DIR/../rules/tokens.json"
LANG_DIR="$SCRIPT_DIR/../rules/langages"

source "$SCRIPT_DIR/audit-common.sh"

# Le texte rédigé n'est pas du code. Un fichier qui *parle* d'autoplay ou de
# SELECT * n'en contient pas pour autant, et le signaler use la crédibilité de
# l'audit. On retire donc, avant de chercher les motifs :
#   - le texte des pages de balisage, en ne gardant que l'intérieur des balises
#     (donc les attributs) et les blocs <script>/<style>, qui sont bien du code ;
#   - les commentaires, prose ou code désactivé. Du code commenté ne s'exécute
#     pas, donc ne consomme rien.
# Les détecteurs awk, eux, travaillent sur le fichier d'origine : ils ont besoin
# des numéros de ligne réels et de la structure complète des blocs.
clean_source() {
    local file="$1" map="$2" ext line_comment="" block=0
    ext="$(ext_of "$1")"

    case "$ext" in
        py|rb|sh|bash|zsh|dockerfile|yml|yaml)  line_comment='^[[:space:]]*#' ;;
        sql|pks|pkb|prc|fnc|trg)                line_comment='^[[:space:]]*--' ;;
        js|jsx|ts|tsx|mjs|cjs|java|cs|php|rs|go|kt|swift|scala|c|h|cpp|cc|cxx|hpp|hh)
                                                line_comment='^[[:space:]]*//'; block=1 ;;
        css|scss|sass)                          block=1 ;;
    esac

    # Chaque ligne arrive préfixée de son numéro d'origine (« N<TAB>texte »).
    # Le nettoyage retire ou découpe des lignes, donc la version nettoyée ne
    # garde pas la numérotation du fichier : le numéro d'origine part dans
    # « $map », une ligne par ligne produite, et l'audit s'en sert pour citer
    # fichier:ligne.
    case "$ext" in
        html|htm|vue|svelte) strip_markup_text "$file" ;;
        *)                   awk '{ print NR "\t" $0 }' "$file" ;;
    esac | awk -v lc="$line_comment" -v block="$block" -v map="$map" '
        {
            tab = index($0, "\t")
            src = substr($0, 1, tab - 1)
            $0 = substr($0, tab + 1)
        }
        block && inblock {
            if ($0 ~ /\*\//) { sub(/^.*\*\//, ""); inblock = 0 } else { next }
        }
        block {
            while (match($0, /\/\*.*\*\//)) {
                $0 = substr($0, 1, RSTART - 1) " " substr($0, RSTART + RLENGTH)
            }
            if (match($0, /\/\*/)) { $0 = substr($0, 1, RSTART - 1); inblock = 1 }
        }
        lc != "" && $0 ~ lc { next }
        { print; print src > map }'
}

# Contenu textuel des pages de balisage : seuls l'intérieur des balises et les
# blocs <script>/<style> sont conservés. Les commentaires HTML disparaissent
# avec le reste du texte.
strip_markup_text() {
    awk '
    {
        line = $0
        low = tolower(line)
        if (!raw && low ~ /<(script|style)[ >]/) {
            print NR "\t" line
            if (low !~ /<\/(script|style)>/) raw = 1
            next
        }
        if (raw) {
            print NR "\t" line
            if (low ~ /<\/(script|style)>/) raw = 0
            next
        }
        if (incomment) {
            if (match(line, /-->/)) { line = substr(line, RSTART + 3); incomment = 0 }
            else next
        }
        while (match(line, /<!--.*-->/)) {
            line = substr(line, 1, RSTART - 1) " " substr(line, RSTART + RLENGTH)
        }
        if (match(line, /<!--/)) { line = substr(line, 1, RSTART - 1); incomment = 1 }
        # Une balise par ligne. Les exclusions de motif (exclude_patterns)
        # portent sur la ligne, donc deux balises voisines se couvraient
        # mutuellement : <img src="photo.jpg"><img src="ok.webp"> faisait taire
        # la regle sur le JPG parce que le WebP occupait la meme ligne, alors
        # que ce sont deux images distinctes dont une seule pose probleme.
        # (Sans apostrophe ni accent : ce bloc awk vit entre quotes simples.)
        out = ""
        n = length(line)
        for (i = 1; i <= n; i++) {
            c = substr(line, i, 1)
            if (c == "<") intag = 1
            if (intag) out = out c
            if (c == ">") { intag = 0; print NR "\t" out; out = "" }
        }
        if (out != "") print NR "\t" out
    }' "$1"
}

# Fichiers de règles correspondant à une extension, un par ligne, vide si non
# couverte. Plusieurs sont possibles : un .tsx est du TypeScript ET du React,
# et les deux jeux ont des choses distinctes à dire. Les motifs des frameworks
# nomment leurs propres API (useEffect, createSignal, @Component), donc charger
# react.json sur un .tsx qui n'est pas du React ne produit rien.
lang_file_for_ext() {
    local ext langs lang
    ext="$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')"
    case "$ext" in
        py)                      langs="python" ;;
        js|mjs|cjs)              langs="javascript" ;;
        jsx)                     langs="javascript react solid" ;;
        ts)                      langs="javascript angular" ;;
        tsx)                     langs="javascript react solid angular" ;;
        vue)                     langs="javascript vue" ;;
        svelte)                  langs="javascript svelte" ;;
        astro)                   langs="javascript astro" ;;
        sql|pks|pkb|prc|fnc|trg) langs="sql" ;;
        java)                    langs="java" ;;
        cs)                      langs="csharp" ;;
        php)                     langs="php" ;;
        rb)                      langs="ruby" ;;
        rs)                      langs="rust" ;;
        c|h)                     langs="c" ;;
        cpp|cc|cxx|hpp|hh)       langs="cpp" ;;
        go)                      langs="go" ;;
        kt|kts)                  langs="kotlin" ;;
        swift)                   langs="swift" ;;
        sh|bash|zsh)             langs="shell" ;;
        scala|sc)                langs="scala" ;;
        jl)                      langs="julia" ;;
        nim)                     langs="nim" ;;
        zig)                     langs="zig" ;;
        *)                       return 0 ;;
    esac
    for lang in $langs; do
        [ -f "$LANG_DIR/$lang.json" ] && printf '%s\n' "$LANG_DIR/$lang.json"
    done
    return 0
}

if ! command -v jq >/dev/null 2>&1; then
    echo "jq is required for the audit (brew install jq / apt install jq)." >&2
    exit 1
fi

if [ "${1:-}" = "--list-langs" ]; then
    echo "=== Languages covered by rules/langages/ ==="
    for lang_json in "$LANG_DIR"/*.json; do
        [ -f "$lang_json" ] || continue
        jq -r '"\(.metadata.name)\n  globs : \(.metadata.globs)\n  rules : \(.metadata.count)\n"' "$lang_json"
    done
    exit 0
fi

# Vue compacte : une ligne par règle (impact, identifiant, titre,
# recommandation). C'est ce dont le modèle a besoin pour écrire du code ; les
# motifs, exemples et notes servent à l'audit et restent dans les JSON. Lire un
# fichier de règles brut coûte environ cinq fois plus de contexte que sa vue
# compacte, pour la même information utile.
if [ "${1:-}" = "--rules" ]; then
    shift
    # Le critère RGESN ferme la ligne : le modèle cite l'entrée du référentiel
    # sans ouvrir les 1 959 lignes de references/rgesn-2024.md. Un renvoi « N.x »
    # (la famille seule) est omis, le titre de section le donne déjà.
    REF='def ref: ([(.rgesn_ref // "") | scan("[0-9]+\\.[0-9]+")] | if length > 0 then " [RGESN " + join(", ") + "]" else "" end);'
    COMPACT="$REF"' .categories[] | "## \(.name)", (.rules[] | "[\(.impact)] \(.id) \(.title) — \(.recommendation // .how)\(ref)")'
    # Les règles de sobriété des tokens portent une priorité, pas un impact,
    # et le format du bilan de session exigé par NR-TOK-030.
    TOKENS='(.categories[] | "## \(.name)", (.rules[] | "[\(.priority)] \(.id) \(.title) — \(.recommendation)")), "## Session report (NR-TOK-030)", .metadata.report_format'
    # Mode économe : le bilan de fin de tâche coûte plus de tokens qu'une
    # tâche courte n'en économise. Le dire ici, c'est le dire là où Claude lit
    # le format du bilan.
    if lean_on report; then
        TOKENS='(.categories[] | "## \(.name)", (.rules[] | "[\(.priority)] \(.id) \(.title) — \(.recommendation)")), "## Session report (NR-TOK-030)", "Off: GREEN_CLAUDE_LEAN disables it. Do not write the report."'
    fi
    if [ $# -eq 0 ]; then
        echo "Families : $(jq -r '[.categories[].name | sub("^[0-9]+\\. "; "") | ascii_downcase] | join(", ")' "$RULES_FILE")"
        echo "Languages: $(for lang_json in "$LANG_DIR"/*.json; do basename "$lang_json" .json; done | paste -sd' ' -)"
        echo "Also     : usage (responsible-use practices), tokens (token sobriety),"
        echo "           all (every family, usage and tokens),"
        echo "           or a file name (src/App.tsx) for the rules of its language."
        exit 0
    fi
    for name in "$@"; do
        key="$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')"
        base="${name##*/}"
        # Un nom vide est un préfixe de toutes les familles : le refuser, sinon
        # il chargerait tout le référentiel sans que rien ne l'ait demandé.
        [ -n "$key" ] || { echo "Empty family or language name (see eco-audit.sh --rules)." >&2; exit 1; }
        if [ "$key" = "usage" ]; then
            jq -r "$COMPACT" "$USAGE_FILE"
        elif [ "$key" = "tokens" ]; then
            jq -r "$TOKENS" "$TOKENS_FILE"
        elif [ "$key" = "all" ]; then
            jq -r "$COMPACT" "$RULES_FILE" "$USAGE_FILE"
            jq -r "$TOKENS" "$TOKENS_FILE"
        elif [ "$base" = "$name" ] && [ -f "$LANG_DIR/$key.json" ]; then
            jq -r "$COMPACT" "$LANG_DIR/$key.json"
        elif [ "$base" != "${base%.*}" ]; then
            # Un nom de fichier : son langage est résolu par l'extension, avec
            # la même table que l'audit.
            found=0
            while IFS= read -r lang_json; do
                [ -n "$lang_json" ] || continue
                jq -r "$COMPACT" "$lang_json"
                found=1
            done <<EOF
$(lang_file_for_ext "$(ext_of "$name")")
EOF
            [ "$found" -eq 1 ] || echo "No language rules for $name: the cross-cutting families still apply."
        else
            # Famille transverse, par préfixe : « ux » pour « 4. UX/UI ».
            out="$(jq -r --arg f "$key" "$REF"'
                .categories[]
                | select(.name | sub("^[0-9]+\\. "; "") | ascii_downcase | startswith($f))
                | "## \(.name)", (.rules[] | "[\(.impact)] \(.id) \(.title) — \(.recommendation)\(ref)")' "$RULES_FILE")"
            if [ -n "$out" ]; then
                printf '%s\n' "$out"
            elif [ "$base" != "$name" ] || { load_audit_extensions && is_auditable_file "$name"; }; then
                # Un chemin sans extension (build/Makefile), ou un fichier que
                # l'audit route par son nom (Dockerfile) : aucun jeu de langage.
                echo "No language rules for $name: the cross-cutting families still apply."
            else
                echo "Unknown family or language: $name (see eco-audit.sh --rules)." >&2
                exit 1
            fi
        fi
    done
    exit 0
fi

if [ "${1:-}" = "--list-rules" ] && [ -n "${2:-}" ]; then
    # Checklist d'un seul langage : toutes ses règles, pattern ou non.
    lang_json="$LANG_DIR/$2.json"
    [ -f "$lang_json" ] || { echo "Unknown language: $2 (see --list-langs)." >&2; exit 1; }
    jq -r '"=== \(.metadata.name) (\(.metadata.globs)) ==="' "$lang_json"
    jq -r '
        [.categories[] as $c | $c.rules[] | . + {category: $c.name}]
        | .[]
        | "[\(.impact)] \(.id) — \(.title)\n  \(.recommendation)\n"' "$lang_json"
    exit 0
fi

if [ "${1:-}" = "--list-rules" ]; then
    echo "=== Process rules (no detectable pattern - RGESN/GR491) ==="
    jq -r '
        [.categories[] as $c | $c.rules[] | . + {category: $c.name}]
        | .[]
        | select(((.patterns // []) | length == 0) and ((.detector // "") == ""))
        | "[\(.impact)] \(.id) — \(.title)\n  \(.recommendation)\n"' "$RULES_FILE"
    echo "=== Language rules with no detectable pattern (rules/langages/) ==="
    for lang_json in "$LANG_DIR"/*.json; do
        [ -f "$lang_json" ] || continue
        jq -r '
            .metadata.name as $lang
            | [.categories[] as $c | $c.rules[]]
            | .[]
            | select(((.patterns // []) | length == 0) and ((.detector // "") == ""))
            | "[\(.impact)] \(.id) — \(.title) (\($lang))\n  \(.recommendation)\n"' "$lang_json"
    done
    echo "=== Responsible use practices (context, brief, memory, verification, compute) ==="
    jq -r '
        [.categories[] as $c | $c.rules[] | . + {category: $c.name}]
        | .[]
        | "[\(.impact)] \(.id) — \(.title)\n  \(.how)\n"' "$USAGE_FILE"
    echo "=== Token sobriety for AI agents (NR-TOK) ==="
    jq -r '
        .categories[].rules[]
        | "[\(.priority)] \(.id) — \(.title)\n  \(.recommendation)\n"' "$TOKENS_FILE"
    echo "Checklist for one language: eco-audit.sh --list-rules <language> (see --list-langs)."
    exit 0
fi

usage() {
    echo "Usage: eco-audit.sh [--compact|--findings] <file> [file...]"
    echo "        eco-audit.sh --list-rules [language]"
    echo "        eco-audit.sh --list-langs"
    echo "        eco-audit.sh --rules [family|language|file|usage|tokens|all]..."
}

if [ $# -eq 0 ]; then
    usage >&2
    exit 1
fi

case "$1" in
    -h|--help) usage; exit 0 ;;
esac

# --compact : une ligne par résultat (impact, id, fichier:ligne, titre,
# recommandation). Pour trier les candidats sans payer le bloc complet de
# chacun ; l'audit sans option donne ensuite le détail des fichiers retenus.
COMPACT_OUT=0
if [ "$1" = "--compact" ]; then
    COMPACT_OUT=1
    shift
    [ $# -gt 0 ] || { usage >&2; exit 1; }
fi

# --findings : une ligne par résultat, champs séparés par une tabulation
# (etat, id, fichier, ligne, detail), sans total ni résumé. Pour les outils qui
# lisent la sortie. etat : defaut, decision (décision ACCEPTED) ou ignore
# (fichier listé dans .green-claude/ignore).
FINDINGS_OUT=0
if [ "$1" = "--findings" ]; then
    FINDINGS_OUT=1
    shift
    [ $# -gt 0 ] || { usage >&2; exit 1; }
fi

# Un argument qui n'est pas un fichier lisible arrête l'audit avant toute
# détection. Avant, l'audit ignorait cet argument et affichait « No ecodesign
# issue found » pour un fichier qu'il n'avait pas lu.
bad_args=0
for arg in "$@"; do
    if [ -f "$arg" ] && [ -r "$arg" ]; then
        continue
    fi
    case "$arg" in
        -*) echo "Unknown option: $arg (see eco-audit.sh --help)." >&2 ;;
        *)  echo "File not found or unreadable: $arg" >&2 ;;
    esac
    bad_args=1
done
if [ "$bad_args" -ne 0 ]; then
    echo "Audit not run: nothing was analysed." >&2
    exit 2
fi

# A caller auditing a temporary snapshot can preserve the source identity.
if [ -n "${GREEN_CLAUDE_SOURCE_FILE:-}" ] && [ "$#" -ne 1 ]; then
    echo "GREEN_CLAUDE_SOURCE_FILE requires exactly one input file." >&2
    exit 1
fi
issues_found=0
suppressed=0

# Registre de décisions : ce que l'équipe a déjà tranché ne doit pas être
# resignalé. Un candidat qu'on écarte six fois de suite finit par apprendre à
# tout le monde à ignorer l'audit ; le noter une fois clôt la question.
#
# Format, une décision par ligne, le reste du fichier étant de la prose libre :
#   ECO-CONT-01  docs/index.html  ACCEPTED  logo.jpg gardé en repli og:image
#   ECO-SH-05    install.sh       TODO      mktemp sans trap
# Seul ACCEPTED fait taire la règle, et seulement pour ce fichier. TODO reste
# visible : c'est une dette assumée, pas une exemption.
# Fichiers hors périmètre : fixtures de test, catalogues d'exemples, corpus de
# règles. Ils CONTIENNENT du code fautif sans jamais l'exécuter, et les signaler
# est un faux positif par construction — celui qui a coûté le plus de bruit
# pendant l'écriture de ce dépôt. Un motif par ligne, chemin ou fragment.
IGNORE_FILE="${GREEN_CLAUDE_IGNORE:-.green-claude/ignore}"
IGNORE_PATTERNS=""
if [ -f "$IGNORE_FILE" ]; then
    IGNORE_PATTERNS="$(grep -vE '^[[:space:]]*(#|$)' "$IGNORE_FILE" 2>/dev/null | paste -sd'|' - || true)"
fi
is_ignored() {
    [ -n "$IGNORE_PATTERNS" ] || return 1
    printf '%s' "$1" | grep -qE "$IGNORE_PATTERNS"
}

DECISIONS_FILE="${GREEN_CLAUDE_DECISIONS:-.green-claude/decisions.md}"
DECISIONS=""
if [ -f "$DECISIONS_FILE" ]; then
    DECISIONS="$(grep -E '^[[:space:]]*ECO-[A-Z]+-[0-9]+[[:space:]]+[^[:space:]]+[[:space:]]+ACCEPTED' \
                   "$DECISIONS_FILE" 2>/dev/null || true)"
fi

# Vrai quand la règle $1 a été acceptée pour le fichier $2. La comparaison porte
# sur le nom de base autant que sur le chemin : un audit lancé depuis un autre
# répertoire doit retrouver la même décision.
is_accepted() {
    [ -n "$DECISIONS" ] || return 1
    local rid="$1" f="$2" base="${2##*/}"
    printf '%s\n' "$DECISIONS" | awk -v r="$rid" -v f="$f" -v b="$base" '
        $1 == r && ($2 == f || $2 == b) { found = 1 }
        END { exit found ? 0 : 1 }'
}

# Motif de .green-claude/ignore qui fait écarter le fichier $1 (le premier qui
# matche), pour la sortie --findings.
ignored_by() {
    [ -f "$IGNORE_FILE" ] || return 0
    local pat
    while IFS= read -r pat; do
        if printf '%s' "$1" | grep -qE -- "$pat"; then printf '%s' "$pat"; return 0; fi
    done < <(grep -vE '^[[:space:]]*(#|$)' "$IGNORE_FILE" 2>/dev/null || true)
}

# Texte qui suit ACCEPTED dans la décision de la règle $1 pour le fichier $2.
accepted_reason() {
    local rid="$1" f="$2" base="${2##*/}"
    printf '%s\n' "$DECISIONS" | awk -v r="$rid" -v f="$f" -v b="$base" '
        $1 == r && ($2 == f || $2 == b) {
            out = ""
            for (i = 4; i <= NF; i++) out = out (i > 4 ? " " : "") $i
            print out; exit
        }'
}

# Tabulation, retour chariot et saut de ligne dans un champ casseraient le
# format --findings : chacun devient une espace.
findings_clean() {
    printf '%s' "$1" | tr '\t\r\n' '   '
}

# Première ligne trouvée, vide si inconnue. Même lecture que l'affichage :
# numéros de « match » ou premier « N: » d'un détecteur.
findings_first_line() {
    if [ "$matches" = "match" ]; then printf '%s' "${match_lines%% *}"
    else printf '%s\n' "$matches" | head -1 | grep -oE '^[0-9]+' || true; fi
}

# Version nettoyée de chaque fichier, calculée une fois pour toutes plutôt qu'à
# chaque règle. Pas de tableau associatif pour la retrouver : bash 3.2, livré
# avec macOS, ne les connaît pas.
CLEAN_DIR="$(mktemp -d)"
trap 'rm -rf "$CLEAN_DIR"' EXIT
select_sha256_tool() {
    local requested="${GREEN_CLAUDE_SHA256_TOOL:-}"
    if [ -n "$requested" ]; then
        case "$requested" in
            shasum|sha256sum) ;;
            *) echo "Outil SHA-256 inconnu : $requested (attendu : shasum ou sha256sum)." >&2; return 1 ;;
        esac
        command -v "$requested" >/dev/null 2>&1 \
            || { echo "Outil SHA-256 introuvable : $requested." >&2; return 1; }
        printf '%s' "$requested"
    elif command -v shasum >/dev/null 2>&1; then
        printf '%s' "shasum"
    elif command -v sha256sum >/dev/null 2>&1; then
        printf '%s' "sha256sum"
    else
        echo "Aucun outil SHA-256 disponible : installe shasum ou sha256sum." >&2
        return 1
    fi
}
SHA256_TOOL="$(select_sha256_tool)" || { rm -rf "$CLEAN_DIR"; exit 1; }
cleaned_name() {
    case "$SHA256_TOOL" in
        shasum)    printf '%s' "$1" | shasum -a 256 | cut -d' ' -f1 ;;
        sha256sum) printf '%s' "$1" | sha256sum | cut -d' ' -f1 ;;
    esac
}
CLEANED_NAMES=()
# Extension de chaque fichier, calculée ici une fois pour toutes. La recalculer
# dans la boucle des règles lançait un sous-shell, printf et tr par règle et par
# fichier : environ 120 processus sur 155 pour auditer un fichier d'une ligne,
# soit l'essentiel de la latence du hook PostToolUse.
FILE_EXTS=()
clean_index=0
for arg in "$@"; do
    CLEANED_NAMES[clean_index]=""
    FILE_EXTS[clean_index]="$(ext_of "$arg")"
    if [ -f "$arg" ]; then
        CLEANED_NAMES[clean_index]="$(cleaned_name "$arg")"
        : > "$CLEAN_DIR/${CLEANED_NAMES[clean_index]}.map"
        clean_source "$arg" "$CLEAN_DIR/${CLEANED_NAMES[clean_index]}.map" \
            > "$CLEAN_DIR/${CLEANED_NAMES[clean_index]}"
    fi
    clean_index=$((clean_index + 1))
done

# Règles propres aux langages réellement présents parmi les fichiers audités :
# inutile de charger les dix fichiers pour auditer un seul script Python. Chaque
# règle porte alors la liste des extensions auxquelles elle s'applique, et n'est
# testée que sur ces fichiers — un motif Python signalerait n'importe quoi sur un
# fichier Java (`.all()`, `save()`, `+=` existent partout).
lang_rules="$(mktemp)"
trap 'rm -rf "$lang_rules" "$lang_rules.seen" "$CLEAN_DIR"' EXIT
for arg in "$@"; do
    [ -f "$arg" ] || continue
    while IFS= read -r lang_json; do
        [ -n "$lang_json" ] || continue
        grep -q "^$lang_json\$" "$lang_rules.seen" 2>/dev/null && continue
        echo "$lang_json" >> "$lang_rules.seen"
        jq -c '
            .metadata.extensions as $exts
            | [.categories[] as $c | $c.rules[] | . + {category: $c.name, exts: $exts}]
            | .[]
            | select(((.patterns // []) | length > 0) or ((.detector // "") != ""))' "$lang_json" >> "$lang_rules"
    done <<EOF
$(lang_file_for_ext "$(ext_of "$arg")")
EOF
done

# Une ligne JSON compacte par règle (jq -c) : pas de délimiteur maison à
# échapper (l'ancien découpage TSV cassait les patterns contenant des
# backslashes, ex. \., \(, \b), chaque champ est relu depuis la ligne.
# Une seule passe jq pour toutes les règles, au lieu d'une douzaine d'appels par
# règle. Avec 210 règles, l'ancienne boucle lançait plus de 750 processus jq
# pour auditer un fichier : le coût dominait très largement la détection
# elle-même, et il augmentait à chaque règle ajoutée. Un outil de sobriété qui
# se met à coûter cher perd son argument.
#
# Les champs sont séparés par US (0x1f) et les enregistrements par RS (0x1e) :
# deux caractères de contrôle qui n'apparaissent dans aucun texte de règle, là
# où une tabulation ou un pipe se heurteraient aux motifs eux-mêmes. `read -d`
# lit un enregistrement, IFS découpe les champs, et rien n'est reparsé.
#
# Ordre des champs, à garder synchronisé avec le `read` ci-dessous :
#   id, category, title, impact, patterns, excludes, file_excludes, detector,
#   enrich, recommendation, rgesn_ref, note, example_bad, example_good, exts,
#   enrich_is_verdict
RULE_FIELDS='
  [ .id, .category, .title, .impact,
    (.patterns | join("|")),
    ((.exclude_patterns // []) | join("|")),
    ((.exclude_file_patterns // []) | join("|")),
    (.detector // ""), (.enrich // ""),
    .recommendation, .rgesn_ref,
    (.note // .detector_note // .enrich_note // ""),
    (.example.bad // ""), (.example.good // ""),
    (((.exts // []) + (.extensions // [])) | join(" ")),
    ((.enrich_is_verdict // false) | tostring)
  ] | join("\u001f")'

while IFS=$'\x1f' read -r -d $'\x1e' \
      id category title impact patterns excludes file_excludes detector enrich \
      recommendation rgesn_ref note example_bad example_good exts enrich_verdict; do

    file_index=0
    for file in "$@"; do
        cleaned="${CLEANED_NAMES[file_index]}"
        file_index=$((file_index + 1))
        [ -f "$file" ] || continue
        source_file="${GREEN_CLAUDE_SOURCE_FILE:-$file}"
        filter_file="${source_file#"$PWD"/}"
        filter_file="${filter_file#./}"
        # Règle propre à un langage : ne s'applique qu'aux fichiers de ce langage.
        if [ -n "$exts" ]; then
            file_ext="${FILE_EXTS[file_index - 1]}"
            case " $exts " in
                *" $file_ext "*) ;;
                *) continue ;;
            esac
        fi
        # Si l'un des motifs d'exclusion fichier apparaît quelque part dans le
        # fichier, la règle se tait : la bonne pratique y est déjà appliquée.
        if [ -n "$file_excludes" ]; then
            fscan="$CLEAN_DIR/$cleaned"
            [ -f "$fscan" ] || fscan="$file"
            grep -qiE -- "$file_excludes" "$fscan" 2>/dev/null && continue
        fi
        matches=""
        match_lines=""
        if [ -n "$detector" ]; then
            # Détecteur dédié multi-lignes (grep ligne-par-ligne ne sait pas
            # voir une imbrication répartie sur plusieurs lignes).
            detector_script="$SCRIPT_DIR/detect-$(echo "$detector" | tr '_' '-').awk"
            [ -f "$detector_script" ] || continue
            # basedir : répertoire à partir duquel résoudre les chemins
            # relatifs rencontrés dans le fichier. Identique à celui du fichier
            # dans le cas courant, différent quand l'appelant audite une copie
            # (hook PostToolUse). Les détecteurs qui ne résolvent aucun chemin
            # ignorent simplement la variable.
            matches=$(awk -v basedir="${GREEN_CLAUDE_BASE_DIR:-}" -f "$detector_script" "$file" 2>/dev/null || true)
        elif [ -n "$patterns" ]; then
            # `--` avant le motif : une regle peut commencer par un tiret
            # (--prefer-offline, -Xmx...), que grep prendrait pour une option.
            # Sans lui, la regle echouait en silence, ce qui ressemble a un
            # fichier propre.
            # Motifs cherchés sur la version nettoyée (sans prose ni commentaires).
            scanned="$CLEAN_DIR/$cleaned"
            map="$scanned.map"
            if [ ! -f "$scanned" ]; then scanned="$file"; map=""; fi
            # `head` en aval ferme le tube dès qu'il a ses lignes, ce qui envoie
            # un SIGPIPE au grep amont. Avec `set -o pipefail`, le pipeline
            # renverrait 141 et la règle se tairait, un faux négatif limité aux
            # fichiers assez gros pour remplir le tube, donc là où il y a le
            # plus à trouver. pipefail est neutralisé le temps du pipeline.
            # Les exclusions s'appliquent à la ligne préfixée « N: » de grep -n :
            # aucune n'est ancrée en début de ligne, le préfixe ne les gêne pas.
            # La plupart des couples règle × fichier ne correspondent pas. Le
            # `grep -q` de tête les écarte, et le pipeline qui relève les
            # numéros ne tourne que sur un candidat.
            hits=""
            if grep -qiE -- "$patterns" "$scanned" 2>/dev/null; then
                hits=$(set +o pipefail
                       grep -niE -- "$patterns" "$scanned" 2>/dev/null \
                       | if [ -n "$excludes" ]; then grep -vE -- "$excludes"; else cat; fi \
                       | cut -d: -f1 | head -5)
            fi
            # Numéros de la version nettoyée ramenés à ceux du fichier réel, pour
            # que le rapport cite fichier:ligne sans nouvelle recherche.
            if [ -n "$hits" ]; then
                if [ -n "$map" ]; then
                    hits=$(printf '%s\n' "$hits" | awk 'NR == FNR { m[FNR] = $0; next } { print m[$1] }' "$map" -)
                fi
                match_lines=$(printf '%s' "$hits" | paste -sd' ' -)
                matches="match"
            fi
        fi
        # Enrichissement calculé avant l'affichage : certaines règles n'ont de
        # verdict que par la mesure.
        enrich_out=""
        if [ -n "$matches" ] && [ -n "$enrich" ]; then
            # Best-effort : inspecte les fichiers réels référencés (image,
            # police...) quand c'est possible. Un pattern seul ne peut pas dire
            # si une image est déjà compressée ou correctement dimensionnée — on
            # ajoute l'info réelle quand le fichier est résolvable sur disque,
            # sans rien affirmer quand il ne l'est pas (URL distante, chemin
            # construit dynamiquement...).
            enrich_script="$SCRIPT_DIR/inspect-$(echo "$enrich" | tr '_' '-').sh"
            [ -f "$enrich_script" ] && enrich_out=$(bash "$enrich_script" "$file" 2>/dev/null || true)
        fi
        # enrich_is_verdict : pour certaines règles, seule la mesure tranche.
        # Détecter un @font-face ne dit rien en soi — c'est le décompte des
        # familles et le poids réel qui décident. Sans mesure à rapporter, il
        # n'y a rien à signaler, sinon la règle ne peut jamais être satisfaite.
        if [ -n "$matches" ] && [ "$enrich_verdict" = "true" ] && [ -z "$enrich_out" ]; then
            matches=""
        fi
        if [ -n "$matches" ] && is_ignored "$filter_file"; then
            [ "$FINDINGS_OUT" -eq 1 ] && printf 'ignore\t%s\t%s\t%s\t%s\n' "$id" "$(findings_clean "$source_file")" "$(findings_first_line)" "$(findings_clean "$(ignored_by "$filter_file")")"
            matches=""
        fi
        if [ -n "$matches" ] && is_accepted "$id" "$filter_file"; then
            [ "$FINDINGS_OUT" -eq 1 ] && printf 'decision\t%s\t%s\t%s\t%s\n' "$id" "$(findings_clean "$source_file")" "$(findings_first_line)" "$(findings_clean "$(accepted_reason "$id" "$filter_file")")"
            suppressed=$((suppressed + 1))
            matches=""
        fi
        if [ -n "$matches" ]; then
            if [ "$FINDINGS_OUT" -eq 1 ]; then
                printf 'defaut\t%s\t%s\t%s\t\n' "$id" "$(findings_clean "$source_file")" "$(findings_first_line)"
                issues_found=$((issues_found + 1))
                continue
            fi
            if [ "$COMPACT_OUT" -eq 1 ]; then printf '[%s] %s %s — ' "$impact" "$id" "$title"
            else echo "[$impact] $id — $title"; fi
            # fichier:ligne (première occurrence), puis les suivantes, cinq au
            # plus. Les détecteurs awk impriment déjà « N:texte » sur leurs
            # lignes Line : leur premier numéro sert de la même façon.
            if [ "$matches" = "match" ]; then
                first_line="${match_lines%% *}"
                other_lines="${match_lines#"$first_line"}"
                other_lines="${other_lines# }"
            else
                first_line="${matches%%$'\n'*}"
                first_line="${first_line%%[!0-9]*}"
                other_lines=""
            fi
            if [ "$COMPACT_OUT" -eq 1 ]; then
                echo "$source_file${first_line:+:$first_line}${other_lines:+ (+${other_lines// /,})} — $recommendation"
                issues_found=$((issues_found + 1))
                continue
            fi
            echo "  File           : $source_file${first_line:+:$first_line}"
            [ -n "$other_lines" ] && echo "  Also at lines  : $other_lines"
            if [ "$matches" != "match" ]; then
                # sed lit toute l'entrée : pas de SIGPIPE sous pipefail (#83).
                printf '%s\n' "$matches" | sed -n '1,5s/^/  Line           : /p'
            fi
            [ -n "$enrich_out" ] && echo "$enrich_out" | sed 's/^/  Detail         : /'
            echo "  Category       : $category"
            echo "  RGESN          : $rgesn_ref"
            echo "  Recommendation : $recommendation"
            # Un exemple corrigé vaut mieux qu'une phrase qui le décrit : il
            # évite de reconstruire la forme attendue à chaque signalement.
            # Les exemples tiennent parfois sur deux lignes : les suivantes
            # sont réindentées sous le libellé, sinon le bloc se disloque.
            if [ -n "$example_good" ]; then
                printf '%s\n' "$example_bad"  | sed '1s/^/  Instead of     : /; 2,$s/^/                   /'
                printf '%s\n' "$example_good" | sed '1s/^/  Write          : /; 2,$s/^/                   /'
            fi
            # Candidat, pas preuve : un hit ici est ce que le pattern/détecteur
            # peut voir, pas un verdict. Cette mise en garde vit dans la règle
            # elle-même (note/detector_note/enrich_note du JSON) plutôt que
            # dans une liste séparée que Claude devrait se rappeler par cœur.
            [ -n "$note" ] && echo "  Note           : $note"
            echo ""
            issues_found=$((issues_found + 1))
        fi
    done
done < <(jq -j --arg rs $'\x1e' "
    [.categories[] as \$c | \$c.rules[] | . + {category: \$c.name}]
    | .[]
    | select(((.patterns // []) | length > 0) or ((.detector // \"\") != \"\"))
    | $RULE_FIELDS + \$rs" "$RULES_FILE"
    [ -s "$lang_rules" ] && jq -j --arg rs $'\x1e' "$RULE_FIELDS + \$rs" "$lang_rules"
    true)

[ "$FINDINGS_OUT" -eq 1 ] && exit 0
if [ "$issues_found" -eq 0 ]; then
    echo "No ecodesign issue found in the files analysed."
else
    echo "$issues_found ecodesign issue(s) found."
fi
# Dire ce qui a été tu : une suppression silencieuse est un trou dans le
# rapport, et le lecteur doit pouvoir remonter au registre.
if [ "$suppressed" -gt 0 ]; then
    echo "$suppressed finding(s) hidden by decisions recorded in $DECISIONS_FILE."
fi

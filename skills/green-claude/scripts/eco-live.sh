#!/bin/bash
# Mesure une page en ligne : compression, cache, polices d'icônes et cadres
# tiers réellement servis. eco-audit.sh lit le code et ne voit pas la réponse du serveur ; une
# compression annoncée dans la configuration peut ne rien compresser.
#
# Usage : eco-live.sh [--user-agent <texte>] <url>
#
# Seul script du projet qui appelle le réseau : la page demandée, ses CSS et JS
# du même domaine (30 au plus), puis les en-têtes de ses images du même domaine
# (10 au plus). Rien n'est envoyé ailleurs.
# Sortie : 0 rien à signaler, 1 au moins un défaut, 2 page non lue.

set -euo pipefail

MAX_ASSETS=30
MAX_IMAGES=10
MIN_BYTES=1024   # sous 1 Ko, compresser ne fait rien gagner
UA=""
if [ "${1:-}" = "--user-agent" ]; then UA="${2:-}"; shift 2 || true; fi
URL="${1:-}"
case "$URL" in
    http://*|https://*) ;;
    *) echo "Usage: eco-live.sh [--user-agent <text>] <http(s) URL>" >&2; exit 2 ;;
esac
command -v curl >/dev/null 2>&1 || { echo "curl is required." >&2; exit 2; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
issues=0
wire_total=0
best_total=0
gzip_seen=0

# Écrit le corps décodé dans $TMP/body et les en-têtes dans $TMP/head ; imprime
# « code octets_transférés url_finale ».
fetch() {
    curl -sSL --compressed --globoff --proto '=http,https' --proto-redir '=http,https' \
        --max-redirs 5 --max-time 20 --max-filesize 20000000 ${UA:+-A "$UA"} \
        -D "$TMP/head" -o "$TMP/body" \
        -w '%{http_code} %{size_download} %{url_effective}' -- "$1"
}

# Dernière valeur d'un en-tête : après une redirection, $TMP/head en contient
# plusieurs séries, et seule la dernière décrit la réponse finale.
header() {
    awk -v h="$1" '
        { sub(/\r$/, "") }
        /^HTTP\// { v = "" }
        tolower(substr($0, 1, length(h) + 1)) == h ":" { v = substr($0, length(h) + 2); sub(/^[ \t]+/, "", v) }
        END { print v }' "$TMP/head"
}

report() { echo "[$1] $2 $3 — $4"; issues=$((issues + 1)); }

# Compare ce qui a transité à ce que gzip donnerait.
check_compression() {
    local name="$1" wire="$2" raw gz enc
    raw=$(wc -c < "$TMP/body" | tr -d ' ')
    enc="$(header content-encoding)"
    case "$enc" in *gzip*) gzip_seen=$((gzip_seen + 1)) ;; esac
    wire_total=$((wire_total + wire))
    if [ -z "$enc" ] && [ "$raw" -ge "$MIN_BYTES" ]; then
        gz=$(gzip -6 -c "$TMP/body" | wc -c | tr -d ' ')
        if [ "$gz" -lt "$raw" ]; then
            best_total=$((best_total + gz))
            report Medium ECO-HEB-02 "Response served uncompressed" "$name: $raw bytes, $gz with gzip"
            return 0
        fi
    fi
    best_total=$((best_total + wire))
}

# Lit les en-têtes dans $TMP/head : imprime « none » sans durée de cache,
# « short » sous 7 jours, rien sinon.
cache_state() {
    local cache age
    cache="$(header cache-control | tr '[:upper:]' '[:lower:]')"
    age="$(printf '%s' "$cache" | sed -nE 's/.*max-age=([0-9]+).*/\1/p')"
    if [ -z "$cache" ] && [ -z "$(header expires)" ]; then echo none
    elif [ -n "$age" ] && [ "$age" -lt 604800 ]; then echo short; fi
}

if ! out="$(fetch "$URL")"; then echo "Page not read: $URL" >&2; exit 2; fi
read -r code wire final <<EOF
$out
EOF
if [ "$code" != "200" ]; then
    echo "Page not read: HTTP $code for $final" >&2
    [ "$code" = "403" ] && echo "A firewall may refuse curl. On a site you run, retry with --user-agent." >&2
    exit 2
fi
echo "Page: $final"
case "$(header content-type | tr '[:upper:]' '[:lower:]')" in
    text/html*|application/xhtml*) ;;
    *) echo "Page not read: not an HTML page." >&2; exit 2 ;;
esac
check_compression "HTML page" "$wire"

origin="$(printf '%s' "$final" | sed -E 's#^(https?://[^/?\#]+).*#\1#')"
scheme="${origin%%:*}"
path="${final%%[?#]*}"
[ "$path" = "$origin" ] && path="$origin/"
base="${path%/*}/"

# Une balise par ligne, puis « balise adresse » pour les feuilles de style, les
# scripts, les cadres et les images.
tr '\n\r\t' '   ' < "$TMP/body" \
    | awk '{ while ((i = index($0, "<!--")) > 0) { r = substr($0, i); j = index(r, "-->"); $0 = substr($0, 1, i - 1) (j ? substr(r, j + 3) : "") } print }' \
    | { grep -oiE '<(link|script|iframe|img)[[:space:]][^>]*>' || true; } \
    | awk '
        {
            low = tolower($0)
            if (low ~ /^<link/ && low !~ /rel[ ]*=[ ]*["\047]?[^"\047>]*stylesheet/) next
            name = (low ~ /^<link/) ? "href" : "src"
            if (!match(low, "[ ]" name "[ ]*=[ ]*")) next
            v = substr($0, RSTART + RLENGTH)
            q = substr(v, 1, 1)
            if (q == "\"" || q == "\047") { v = substr(v, 2); e = index(v, q); if (e) v = substr(v, 1, e - 1) }
            else sub(/[ >].*/, "", v)
            gsub(/&#0?38;|&amp;/, "\\&", v)
            match(low, /^<[a-z]+/)
            print substr(low, 2, RLENGTH - 1) "\t" v
        }' > "$TMP/refs"

: > "$TMP/assets"
: > "$TMP/images"
third=0
while IFS="$(printf '\t')" read -r kind ref; do
    case "$ref" in
        ""|data:*|blob:*|javascript:*) continue ;;
        http://*|https://*) u="$ref" ;;
        //*) u="$scheme:$ref" ;;
        /*)  u="$origin$ref" ;;
        *)   u="$base$ref" ;;
    esac
    case "$kind:$u" in
        iframe:"$origin"/*) ;;
        iframe:*) host="${u#*://}"
            report High ECO-UX-04 "Third-party frame in the page" "${host%%[/?#]*}: show it on a click; a visitor who reaches it downloads it whole, and its weight is not measured here" ;;
        img:"$origin"/*) printf '%s\n' "$u" >> "$TMP/images" ;;
        img:*) ;;
        *:"$origin"/*) printf '%s\n' "$u" >> "$TMP/assets" ;;
        *) third=$((third + 1)) ;;
    esac
done < "$TMP/refs"
awk '!seen[$0]++' "$TMP/assets" > "$TMP/unique"
total=$(wc -l < "$TMP/unique" | tr -d ' ')

unread=""
while IFS= read -r u; do
    name="${u#"$origin"}"
    if ! out="$(fetch "$u" 2>/dev/null)"; then unread="$unread $name"; continue; fi
    read -r code wire _ <<EOF
$out
EOF
    if [ "$code" != "200" ]; then unread="$unread $name (HTTP $code)"; continue; fi
    check_compression "$name" "$wire"

    case "$(cache_state)" in
        none)  report Medium ECO-HEB-03 "Static file without cache policy" "$name" ;;
        short) report Medium ECO-HEB-03 "Static file cached less than 7 days" "$name: $(header cache-control)" ;;
    esac
    case "$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]')" in
        *dashicons*|*font-awesome*|*fontawesome*|*material-icons*|*bootstrap-icons*)
            report Low ECO-CONT-03 "Full icon font" "$name: keep only the icons in use, as SVG or a subset" ;;
    esac
done <<EOF
$(head -n "$MAX_ASSETS" "$TMP/unique")
EOF

# Images : les en-têtes suffisent pour lire la durée de cache. Un défaut par
# cas, pas par image : une même règle du serveur les sert toutes.
img_none=0; img_short=0; first_none=""; first_short=""
while IFS= read -r u; do
    [ -n "$u" ] || continue
    code="$(curl -sSIL --globoff --proto '=http,https' --proto-redir '=http,https' --max-redirs 5 --max-time 20 \
        ${UA:+-A "$UA"} -D "$TMP/head" -o /dev/null -w '%{http_code}' -- "$u" 2>/dev/null)" || continue
    [ "$code" = "200" ] || continue
    case "$(cache_state)" in
        none)  img_none=$((img_none + 1)); first_none="${first_none:-${u#"$origin"}}" ;;
        short) img_short=$((img_short + 1)); first_short="${first_short:-${u#"$origin"} ($(header cache-control))}" ;;
    esac
done <<EOF
$(awk '!seen[$0]++' "$TMP/images" | head -n "$MAX_IMAGES")
EOF
[ "$img_none" -gt 0 ] && report Medium ECO-HEB-03 "Images without cache policy" "$img_none file(s), such as $first_none"
[ "$img_short" -gt 0 ] && report Medium ECO-HEB-03 "Images cached less than 7 days" "$img_short file(s), such as $first_short"

echo
echo "HTML, CSS and JS transferred: $wire_total bytes; $best_total if every text response used gzip."
[ "$third" -gt 0 ] && echo "Not measured: $third third-party file(s)."
[ "$total" -gt "$MAX_ASSETS" ] && echo "Not measured: $((total - MAX_ASSETS)) file(s) beyond the first $MAX_ASSETS."
[ -n "$unread" ] && echo "Not read:$unread"
if [ "$gzip_seen" -gt 0 ] && curl --version | grep -qi brotli; then
    echo "Advice (ECO-HEB-02): $gzip_seen response(s) use gzip. Brotli or Zstandard make text smaller still."
fi
echo "Not covered here: image weight, third-party content, contrast, fields rendered by JavaScript. Use a browser audit (nr-analysis-cli) for those."
if [ "$issues" -eq 0 ]; then echo "No issue found on this page."; exit 0; fi
echo "$issues issue(s) found."
exit 1

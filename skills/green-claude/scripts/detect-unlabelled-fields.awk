# Détecteur de champs de formulaire sans étiquette (ECO-UX-12) : un <select>,
# <textarea> ou <input> qu'aucun <label for>, <label> englobant, aria-label,
# aria-labelledby ou title ne nomme. Un <label> voisin sans attribut for se lit
# à l'écran mais ne nomme rien pour un lecteur d'écran.
#
# Heuristique, pas un parseur : le fichier est lu d'un bloc, le code PHP et les
# commentaires HTML sont neutralisés, puis les balises défilent dans l'ordre.
# Un identifiant calculé (PHP, {{ }}) ne se compare pas : le champ est ignoré.

{ text = text $0 "\n" }

# Remplace chaque zone ouvrante...fermante par une marque, sans perdre de ligne.
function neutralise(s, open, close_, mark,    out, i, j, chunk, n) {
    out = ""
    while ((i = index(s, open)) > 0) {
        out = out substr(s, 1, i - 1) mark
        s = substr(s, i)
        j = index(s, close_)
        chunk = (j > 0) ? substr(s, 1, j + length(close_) - 1) : s
        s = (j > 0) ? substr(s, j + length(close_)) : ""
        n = gsub(/\n/, "\n", chunk)
        while (n-- > 0) out = out "\n"
    }
    return out s
}

function attr(tag, name,    v, q, e) {
    if (!match(tag, "[ \t\n]" name "[ \t\n]*=[ \t\n]*[\"\047]")) return ""
    q = substr(tag, RSTART + RLENGTH - 1, 1)
    v = substr(tag, RSTART + RLENGTH)
    e = index(v, q)
    return e ? substr(v, 1, e - 1) : v
}

END {
    text = neutralise(text, "<!--", "-->", "")
    text = neutralise(text, "<?", "?>", "\001")
    line = 1
    while (match(text, /<\/?[a-zA-Z][^<>]*>/)) {
        before = substr(text, 1, RSTART - 1)
        tag = substr(text, RSTART, RLENGTH)
        text = substr(text, RSTART + RLENGTH)
        line += gsub(/\n/, "\n", before)
        start = line
        line += gsub(/\n/, "\n", tag)
        low = tolower(tag)

        if (low ~ /^<script/) { inscript = 1; continue }
        if (low ~ /^<\/script/) { inscript = 0; continue }
        if (inscript) continue

        if (low ~ /^<label[ \t\n>]/) {
            inlabel = 1
            target = attr(tag, "for")
            if (target != "") labelled[target] = 1
            continue
        }
        if (low ~ /^<\/label/) { inlabel = 0; continue }
        if (low !~ /^<(select|textarea|input)[ \t\n>\/]/) continue
        if (inlabel) continue
        type = tolower(attr(tag, "type"))
        if (low ~ /^<input/ && type ~ /^(hidden|submit|button|reset|image)$/) continue
        if (low ~ /aria-label|[ \t\n:]title[ \t\n]*=/) continue

        id = attr(tag, "id")
        # Identifiant calculé, ou attributs venus d'ailleurs : rien à affirmer.
        if (id ~ /\001|\{/ || tag ~ /v-bind=|\{\.\.\./) continue
        if (id == "" && tag ~ /\001/) continue
        n++
        ids[n] = id; at[n] = start
        name = low; sub(/^</, "", name); sub(/[^a-z].*/, "", name)
        kind[n] = name
    }
    for (i = 1; i <= n; i++)
        if (ids[i] == "" || !(ids[i] in labelled))
            printf "%d:<%s%s> has no label\n", at[i], kind[i], (ids[i] == "" ? "" : " id=\"" ids[i] "\"")
}

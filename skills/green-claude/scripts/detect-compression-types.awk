# Détecteur de compression HTTP incomplète (ECO-HEB-02) : une configuration qui
# active la compression mais oublie le HTML, le CSS ou le JavaScript. Le cas
# trompe à la relecture, puisque la directive est bien là : seuls les types
# absents partent en clair, et rien ne le signale.
#
# Apache : union des AddOutputFilterByType DEFLATE / BROTLI_COMPRESS du fichier.
# nginx  : gzip_types / brotli_types, où text/html est toujours compressé.
# Un fichier sans aucune directive reste muet : l'hébergeur compresse peut-être
# déjà, et seule une mesure (eco-live.sh) peut le dire.

{
    sub(/^[ \t]*#.*/, "")
    line = tolower($0)
    sub(/\r$/, "", line)

    if (line ~ /^[ \t]*setoutputfilter[ \t].*(deflate|brotli_compress)/) all = 1

    if (apache_open || line ~ /^[ \t]*addoutputfilterbytype[ \t].*(deflate|brotli_compress)/) {
        if (!apache) apache = NR
        apache_types = apache_types " " line
        apache_open = (line ~ /\\[ \t]*$/)
    }

    if (line ~ /^[ \t]*(gzip|brotli)[ \t]+on[ \t]*;/ && !nginx) nginx = NR
    if (nginx_open || line ~ /^[ \t]*(gzip|brotli)_types[ \t]/) {
        if (!nginx_line) nginx_line = NR
        nginx_types = nginx_types " " line
        nginx_open = (line !~ /;/)
    }
}

function missing(types, html,    out) {
    if (html && types !~ /text\/html/) out = out ", HTML"
    if (types !~ /text\/css/)          out = out ", CSS"
    if (types !~ /javascript/)         out = out ", JavaScript"
    return substr(out, 3)
}

END {
    if (apache && !all) {
        m = missing(apache_types, 1)
        if (m != "") printf "%d:compression enabled, but not for: %s\n", apache, m
    }
    if ((nginx || nginx_line) && nginx_types !~ /_types[ \t]+\*/) {
        m = missing(nginx_types, 0)
        if (m != "") printf "%d:compression enabled, but not for: %s\n", (nginx_line ? nginx_line : nginx), m
    }
}

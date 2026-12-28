#!/bin/bash
# Vérifie eco-live.sh contre un serveur local, sans accès à Internet.
# Lancer : bash scripts/test-eco-live.sh
set -euo pipefail
cd "$(dirname "$0")"
TMP="$(mktemp -d)"
SERVER=""
trap '[ -n "$SERVER" ] && kill "$SERVER" 2>/dev/null; rm -rf "$TMP"' EXIT
fail() { echo "ECHEC: $1"; echo "${OUT:-}"; exit 1; }

cat > "$TMP/server.py" <<'EOF'
import gzip, http.server, sys
PAGE = b"""<!DOCTYPE html><html><head>
<link rel="stylesheet" href="css/a.css?x=1&#038;y=2">
<link rel="icon" href="/absent.ico">
<script src='/dashicons.js'></script>
<!-- <script src="/commente.js"></script> -->
<script src="https://tiers.invalid/t.js"></script></head>
<iframe loading="lazy" src="https://tiers.invalid/carte"></iframe><iframe src="/interne"></iframe>
<img data-src="/differee.png" src="/img/a.png"></html>""" + b" " * 2000
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        p = self.path
        if p == "/redir": self.send_response(301); self.send_header("Location", "/bon/"); self.end_headers(); return
        if p == "/403": self.send_response(403); self.end_headers(); return
        good = p.startswith("/bon/")
        html = p in ("/bon/", "/mauvais/")
        sain = PAGE.replace(b"/dashicons.js", b"/bon/b.js").replace(b"/img/a.png", b"/bon/a.png").replace(b"https://tiers.invalid/carte", b"/interne")
        body = sain if good and html else PAGE if html else b"a{color:red}\n" * 500
        self.send_response(200)
        self.send_header("Content-Type", "text/html" if html else "text/css")
        if good:
            body = gzip.compress(body); self.send_header("Content-Encoding", "gzip")
            self.send_header("Cache-Control", "max-age=31536000")
        self.send_header("Content-Length", str(len(body))); self.end_headers()
        if self.command == "GET": self.wfile.write(body)
    do_HEAD = do_GET
s = http.server.HTTPServer(("127.0.0.1", 0), H)
open(sys.argv[1], "w").write(str(s.server_port)); s.serve_forever()
EOF
python3 "$TMP/server.py" "$TMP/port" & SERVER=$!
for _ in $(seq 1 50); do [ -s "$TMP/port" ] && break; sleep 0.1; done
B="http://127.0.0.1:$(cat "$TMP/port")"
run() { rc=0; OUT="$(bash eco-live.sh "$@" 2>&1)" || rc=$?; }

run "$B/mauvais/"
[ "$rc" -eq 1 ] || fail "code de sortie $rc au lieu de 1"
[ "$(echo "$OUT" | grep -c 'ECO-HEB-02')" -eq 3 ] || fail "HTML, CSS et JS non compressés : trois défauts attendus"
echo "$OUT" | grep -q 'css/a.css?x=1&y=2: 6500 bytes' || fail "adresse relative ou entité mal résolue"
[ "$(echo "$OUT" | grep -c 'without cache policy')" -eq 3 ] || fail "cache absent non signalé : CSS, JS et image attendus"
echo "$OUT" | grep -q 'Images without cache policy — 1 file(s), such as /img/a.png' || fail "cache de l'image non contrôlé"
echo "$OUT" | grep -q 'differee.png' && fail "image différée (data-src) demandée"
[ "$(echo "$OUT" | grep -c 'ECO-UX-04')" -eq 1 ] || fail "cadre tiers non signalé, ou cadre du site signalé"
echo "$OUT" | grep -q 'ECO-UX-04 Third-party frame in the page — tiers.invalid:' || fail "hôte du cadre tiers mal lu"
echo "$OUT" | grep -q 'ECO-CONT-03' || fail "police d'icônes non signalée"
echo "$OUT" | grep -q 'Not measured: 1 third-party' || fail "fichier tiers non annoncé"
echo "$OUT" | grep -q 'commente.js' && fail "script commenté mesuré"

run "$B/redir"
[ "$rc" -eq 0 ] || fail "page saine signalée, ou redirection non suivie"
if curl --version | grep -qi brotli; then echo "$OUT" | grep -q 'Advice (ECO-HEB-02): 3 response(s) use gzip' || fail "conseil Brotli absent"; fi
run "$B/403"
[ "$rc" -eq 2 ] || fail "une page refusée doit sortir en 2, jamais passer pour saine"
run "file:///etc/hosts"
[ "$rc" -eq 2 ] || fail "adresse non HTTP acceptée"
echo "OK - eco-live"

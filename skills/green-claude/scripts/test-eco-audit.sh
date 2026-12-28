#!/bin/bash
# Vérifie eco-audit.sh : détection par pattern (grep), détection par détecteur
# dédié (detect-nested-loops.awk), absence de faux positif sur du code propre,
# et cohérence de --list-rules avec les règles réellement détectables.
# Lancer : bash scripts/test-eco-audit.sh
set -euo pipefail
# Le mode économe de l'utilisateur ne doit pas changer ce que les tests vérifient.
unset GREEN_CLAUDE_LEAN
cd "$(dirname "$0")"

if ! command -v jq >/dev/null 2>&1; then
    echo "jq est requis pour ce test." >&2
    exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fail() { echo "ECHEC: $1"; exit 1; }

# 1. Détection par pattern (grep) : SELECT * doit être signalé.
cat > "$TMP/query.sql" <<'EOF'
SELECT * FROM members WHERE id = 1;
EOF
OUT="$(bash eco-audit.sh "$TMP/query.sql")"
echo "$OUT" | grep -q 'ECO-BACK-01' || fail "SELECT * non détecté (pattern grep)"

# 2. Pas de faux positif pattern sur du code qui ne matche aucune règle.
cat > "$TMP/clean.sql" <<'EOF'
SELECT id, name FROM members WHERE id = 1;
EOF
OUT="$(bash eco-audit.sh "$TMP/clean.sql")"
echo "$OUT" | grep -q 'ECO-BACK-01' && fail "faux positif : requête déjà propre signalée"
true

# 3. Détection par détecteur dédié : boucle imbriquée multi-lignes (le cas que
# grep ligne-par-ligne ne peut pas voir).
cat > "$TMP/nested.js" <<'EOF'
for (const user of users) {
  for (const order of user.orders) {
    total += order.amount;
  }
}
EOF
OUT="$(bash eco-audit.sh "$TMP/nested.js")"
echo "$OUT" | grep -q 'ECO-BACK-03' || fail "boucle imbriquée non détectée (détecteur awk)"
echo "$OUT" | grep -q 'Line ' || fail "numéro de ligne absent de la sortie du détecteur"

# 4. Pas de faux positif du détecteur sur des boucles séquentielles (pas
# imbriquées) ni sur une boucle simple contenant un if.
cat > "$TMP/sequential.js" <<'EOF'
for (const u of users) {
  names.push(u.name);
}
for (const o of orders) {
  totals.push(o.amount);
}
EOF
OUT="$(bash eco-audit.sh "$TMP/sequential.js")"
echo "$OUT" | grep -q 'ECO-BACK-03' && fail "faux positif : boucles séquentielles signalées comme imbriquées"
true

# 5. --list-rules : les règles détectables (pattern OU detector) ne doivent
# pas y figurer, seules les règles de démarche y sont.
OUT="$(bash eco-audit.sh --list-rules)"
echo "$OUT" | grep -q 'ECO-BACK-01' && fail "--list-rules liste une règle détectable par pattern (ECO-BACK-01)"
echo "$OUT" | grep -q 'ECO-BACK-03' && fail "--list-rules liste une règle détectable par détecteur (ECO-BACK-03)"
echo "$OUT" | grep -q 'ECO-STRAT-01' || fail "--list-rules omet une règle de démarche réelle (ECO-STRAT-01)"

# 6. Fichier inexistant ou option inconnue : l'audit refuse de conclure.
# Avant, l'audit ignorait l'argument et affichait « No ecodesign issue found ».
OUT="$(bash eco-audit.sh "$TMP/n-existe-pas.js" 2>&1)" \
    && fail "l'audit réussit sur un fichier inexistant"
echo "$OUT" | grep -q 'No ecodesign issue found' \
    && fail "l'audit déclare propre un fichier inexistant"
echo "$OUT" | grep -q 'File not found or unreadable' \
    || fail "l'audit ne nomme pas le fichier introuvable"
OUT="$(bash eco-audit.sh --nimporte 2>&1)" && fail "l'audit accepte une option inconnue"
echo "$OUT" | grep -q 'Unknown option: --nimporte' || fail "option inconnue non signalée"
OUT="$(bash eco-audit.sh --help)"
echo "$OUT" | grep -q '^Usage:' || fail "--help n'affiche pas l'usage"

# 6b. Numéros de ligne : le rapport cite fichier:ligne dans le fichier réel,
# commentaires compris dans le décompte.
printf '%s\n' '-- requête' '-- autre commentaire' 'SELECT id FROM a;' 'SELECT * FROM users;' > "$TMP/lignes.sql"
OUT="$(bash eco-audit.sh "$TMP/lignes.sql")"
echo "$OUT" | grep -q "File           : $TMP/lignes.sql:4\$" \
    || fail "le rapport ne cite pas la ligne réelle du SELECT * (attendu :4)"
printf '%s\n' '<p>texte</p>' '<!-- note -->' '<div><img src="a.jpg"><img src="b.webp"></div>' > "$TMP/lignes.html"
OUT="$(bash eco-audit.sh "$TMP/lignes.html")"
echo "$OUT" | grep -qE "File           : $TMP/lignes.html:3\$" \
    || fail "ligne fausse sur une page HTML découpée par balise (attendu :3)"

# 7. Enrichissement image (ECO-CONT-01) : dimensions/poids réels si le
# fichier est résolvable sur disque, silence sur une URL distante ou un
# chemin invalide (rien à affirmer sans pouvoir vérifier).
python3 -c "
import struct, zlib
def chunk(tag, data):
    return struct.pack('>I', len(data)) + tag + data + struct.pack('>I', zlib.crc32(tag+data))
sig = b'\x89PNG\r\n\x1a\n'
ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', 200, 100, 8, 2, 0, 0, 0))
raw = b''.join(b'\x00' + b'\xff\x00\x00' * 200 for _ in range(100))
idat = chunk(b'IDAT', zlib.compress(raw))
iend = chunk(b'IEND', b'')
open('$TMP/photo.png','wb').write(sig+ihdr+idat+iend)
" 2>/dev/null || fail "impossible de générer le PNG de test (python3 requis)"

cat > "$TMP/gallery.html" <<EOF
<img src="photo.png" alt="reel">
<img src="https://example.com/remote.png" alt="distant">
<img src="n-existe-pas.png" alt="invalide">
EOF
OUT="$(bash eco-audit.sh "$TMP/gallery.html")"
echo "$OUT" | grep -q '200x100px' || fail "enrichissement image : dimensions réelles non détectées"
# Le fichier contient aussi un lien mort (n-existe-pas.png) et une image
# distante, légitimement signalés par ECO-HEB-06 (liens cassés) : on vérifie
# ici que c'est bien ECO-CONT-01 (enrichissement image) qui ne dit rien sur
# ces deux-là, pas que la sortie entière les tait (une autre règle le fait).
CONT01_BLOCK="$(echo "$OUT" | awk '/ECO-CONT-01/{p=1} p&&/^$/{p=0} p')"
echo "$CONT01_BLOCK" | grep -q 'remote.png' && fail "enrichissement image : ne doit rien affirmer sur une URL distante"
echo "$CONT01_BLOCK" | grep -q 'n-existe-pas.png' && fail "enrichissement image : ne doit rien affirmer sur un fichier absent"
true

# 8. ECO-UX-05 (polices) : détection élargie aux CDN tiers, comptage des
# familles/variantes auto-hébergées et poids réel contre le seuil RGESN 4.8
# (40 Ko d'excès par police, 400 Ko au total), format non compressé signalé.
python3 -c "open('$TMP/small.woff2','wb').write(b'\x00' * 20000)"
python3 -c "open('$TMP/big.woff2','wb').write(b'\x00' * 60000)"
python3 -c "open('$TMP/legacy.ttf','wb').write(b'\x00' * 15000)"

cat > "$TMP/fonts.css" <<EOF
@font-face {
  font-family: "Inter";
  src: url("small.woff2") format("woff2");
}
@font-face {
  font-family: "Inter";
  src: url("big.woff2") format("woff2");
}
@font-face {
  font-family: "Legacy";
  src: url("legacy.ttf") format("truetype");
}
EOF
cat >> "$TMP/fonts.css" <<EOF
@font-face {
  font-family: "Extra";
  src: url("small.woff2") format("woff2");
}
EOF
OUT="$(bash eco-audit.sh "$TMP/fonts.css")"
echo "$OUT" | grep -q '3 self-hosted Latin family' || fail "polices : comptage des familles distinctes incorrect"
echo "$OUT" | grep -q '4 variant(s)' || fail "polices : comptage des variantes incorrect"
echo "$OUT" | grep -q 'big.woff2.*40 KB' || fail "polices : excès au-delà de 40 Ko non détecté"
echo "$OUT" | grep -q 'legacy.ttf.*uncompressed' || fail "polices : format TTF non signalé"
echo "$OUT" | grep -q 'small.woff2' && fail "polices : ne doit rien signaler sur une police déjà conforme (woff2, < 40 Ko)"
true

# Sous le seuil RGESN (2 familles, 2 variantes, woff2 légers) : rester conforme
# n'est pas une remarque à faire. Émettre le décompte dans tous les cas rendait
# la règle impossible à satisfaire.
cat > "$TMP/fonts-ok.css" <<EOF
@font-face {
  font-family: "Inter";
  src: url("small.woff2") format("woff2");
}
@font-face {
  font-family: "Serif";
  src: url("small.woff2") format("woff2");
}
EOF
OUT="$(bash eco-audit.sh "$TMP/fonts-ok.css")"
echo "$OUT" | grep -q 'ECO-UX-05' && fail "polices : ne doit rien signaler sous le seuil RGESN (2 familles / 2 variantes)"
true

# Une famille restreinte par unicode-range à une écriture non latine n'est
# téléchargée que si la page affiche cette écriture : elle ne pèse pas sur le
# budget latin, sinon tout site multilingue échoue en faisant ce qu'il faut.
cat > "$TMP/fonts-ar.css" <<EOF
@font-face {
  font-family: "Inter";
  src: url("small.woff2") format("woff2");
  unicode-range: U+0000-00FF;
}
@font-face {
  font-family: "Serif";
  src: url("small.woff2") format("woff2");
  unicode-range: U+0000-00FF;
}
@font-face {
  font-family: "Cairo";
  src: url("small.woff2") format("woff2");
  unicode-range: U+0600-06FF, U+FE70-FEFC;
}
EOF
OUT="$(bash eco-audit.sh "$TMP/fonts-ar.css")"
echo "$OUT" | grep -q 'over the RGESN 4.8 threshold' && fail "polices : une famille non latine scopée par unicode-range ne doit pas peser sur le budget latin"
true

cat > "$TMP/google-fonts.html" <<EOF
<link href="https://fonts.googleapis.com/css2?family=Roboto" rel="stylesheet">
EOF
OUT="$(bash eco-audit.sh "$TMP/google-fonts.html")"
echo "$OUT" | grep -q 'ECO-UX-05' || fail "polices : Google Fonts (CDN tiers) non détecté du tout"
echo "$OUT" | grep -q 'not measurable without a network request' || fail "polices : absence de la mise en garde sur le CDN tiers"

# 9. ECO-FRONT-05 (code mort) : détecte le vrai code inatteignable après un
# return/throw, sans se faire piéger par les cas très courants où le bloc
# surveillé se referme sur la même ligne que la suite du code (try/catch,
# if/else) ni par le fallthrough syntaxique d'un switch/case.
cat > "$TMP/dead.js" <<'EOF'
function foo() {
  return 42;
  console.log("mort");
}
function bar(x) {
  if (x) {
    return 1;
  }
  console.log("atteignable, hors du if");
}
function classify(x) {
  switch (x) {
    case 1:
      return "un";
    default:
      return "autre";
  }
}
function safe() {
  try {
    return risky();
  } catch (e) {
    console.log("gestion erreur, atteignable");
  }
}
EOF
OUT="$(bash eco-audit.sh "$TMP/dead.js")"
echo "$OUT" | grep -q 'mort");' || fail "code mort : vrai positif (après return) non détecté"
echo "$OUT" | grep -q 'hors du if' && fail "code mort : faux positif (code après un if contenant un return)"
echo "$OUT" | grep -q 'gestion erreur' && fail "code mort : faux positif (catch après un return dans le try)"
N=$(echo "$OUT" | grep -c 'ECO-FRONT-05')
[ "$N" -eq 1 ] || fail "code mort : attendu 1 seul hit sur ce fichier, trouvé $N"

# Le détecteur suit la profondeur des accolades : celles qui vivent dans une
# chaîne ou un commentaire n'en sont pas. Et une garde `if (x) return;` sur une
# seule ligne, ou un `return` dont le bloc se referme sur la même ligne, ne rend
# rien inatteignable. Ces trois formes sont omniprésentes en JS réel.
cat > "$TMP/dead-strings.js" <<'EOF'
const dict = { fr: "Formation continue du personnel technique" };
function guard(x) {
  if (!x) return;
  work(x);
}
function oneline() { return 2; }
const after = 3;
let nodes = null; // [{ node, original }]
const tpl = `un { accolade } dans un template`;
EOF
OUT="$(bash eco-audit.sh "$TMP/dead-strings.js")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "code mort : faux positif (mot-clé dans une chaîne, garde sur une ligne, ou bloc refermé sur la ligne du return)"
true

# 10. ECO-FRONT-06 (globales implicites) : détecte var/affectation nue au
# niveau racine d'un script, silencieux dans une IIFE/fonction, et ne
# confond pas une affectation de propriété ("window.foo =", "obj.bar =")
# avec une nouvelle globale.
cat > "$TMP/globals.js" <<'EOF'
var leaked = 1;
foo = 2;
window.bar = 3;
(function() {
  var scoped = 1;
})();
function helper() {
  var localVar = 1;
}
obj.prop = 5;
EOF
OUT="$(bash eco-audit.sh "$TMP/globals.js")"
echo "$OUT" | grep -q 'var leaked' || fail "globales : var au niveau racine non détecté"
echo "$OUT" | grep -q 'foo = 2' || fail "globales : affectation nue au niveau racine non détectée"
echo "$OUT" | grep -q 'window.bar' && fail "globales : faux positif sur une affectation de propriété (window.bar)"
echo "$OUT" | grep -q 'var scoped' && fail "globales : faux positif sur une var dans une IIFE"
echo "$OUT" | grep -q 'localVar' && fail "globales : faux positif sur une var dans une fonction"
echo "$OUT" | grep -q 'obj.prop' && fail "globales : faux positif sur une affectation de propriété (obj.prop)"

# 10 bis. Un module ES n'a pas de portée globale au premier niveau : ses
# déclarations restent dans le module. La règle vise le script classique, et la
# présence d'un import ou d'un export statique prouve qu'on n'en est pas un.
# Sans cette distinction, tout fichier JS/TS moderne produisait un candidat.
cat > "$TMP/module.ts" <<'EOF'
import { z } from 'zod';
const schema = z.object({ id: z.string() });
let cache;
cache = new Map();
export const MAX = 10;
export function parse(input: unknown) {
  return schema.parse(input);
}
EOF
OUT="$(bash eco-audit.sh "$TMP/module.ts")"
echo "$OUT" | grep -q 'ECO-FRONT-06' && fail "globales : faux positif sur un module ES (import/export)"
cat > "$TMP/export-seul.js" <<'EOF'
const TAUX = 0.2;
export { TAUX };
EOF
OUT="$(bash eco-audit.sh "$TMP/export-seul.js")"
echo "$OUT" | grep -q 'ECO-FRONT-06' && fail "globales : faux positif sur un module ES sans import (export seul)"
# Une balise citée dans une chaîne ne découpe pas un fichier de script en blocs.
cat > "$TMP/module-gabarit.js" <<'EOF'
import { rendu } from './rendu.js';
const gabarit = '<script src="a.js"></script>';
const suite = rendu(gabarit);
EOF
OUT="$(bash eco-audit.sh "$TMP/module-gabarit.js")"
echo "$OUT" | grep -q 'ECO-FRONT-06' && fail "globales : module ES redécoupé par une balise <script> citée dans une chaîne"

# Ce qui ne prouve PAS un module ne doit pas faire taire la règle : un import()
# dynamique est permis dans un script classique, un commentaire n'est pas du
# code, un texte cité dans une fonction n'est pas au premier niveau, et des noms
# commençant par « import » ou « export » sont des variables ordinaires.
cat > "$TMP/classique.js" <<'EOF'
// import foo from 'bar';
var leaked = 1;
import('./lazy.js').then(function (m) { m.run(); });
imports = [];
exported = 2;
function aide() {
  return `
import x from 'y';
`;
}
EOF
OUT="$(bash eco-audit.sh "$TMP/classique.js")"
echo "$OUT" | grep -q 'var leaked' || fail "globales : script classique tu à tort (commentaire ou import() dynamique)"
echo "$OUT" | grep -q 'imports = \[\]' || fail "globales : variable « imports » prise pour une instruction import"
echo "$OUT" | grep -q 'exported = 2' || fail "globales : variable « exported » prise pour une instruction export"

# Dans une page, chaque bloc <script> est jugé séparément : un bloc
# type="module" se tait, le script classique voisin reste signalé.
cat > "$TMP/mixte.html" <<'EOF'
<html><body>
<script>
var compteur = 0;
</script>
<script type="module">
import { init } from './app.js';
const etat = init();
</script>
<script>
var second = 1;
</script>
</body></html>
EOF
OUT="$(bash eco-audit.sh "$TMP/mixte.html")"
echo "$OUT" | grep -q 'var compteur' || fail "globales : script classique non signalé avant un bloc module"
echo "$OUT" | grep -q 'var second' || fail "globales : script classique non signalé après un bloc module"
echo "$OUT" | grep -q 'const etat' && fail "globales : faux positif dans un <script type=\"module\">"
cat > "$TMP/module-sans-import.html" <<'EOF'
<script type=module>
const seul = 1;
</script>
<script data-type="module">
var pasUnModule = 1;
</script>
EOF
OUT="$(bash eco-audit.sh "$TMP/module-sans-import.html")"
echo "$OUT" | grep -q 'const seul' && fail "globales : faux positif dans un <script type=module> sans import"
echo "$OUT" | grep -q 'var pasUnModule' || fail "globales : un attribut data-type pris pour type=\"module\""
true

# 11. ECO-FRONT-07 (XHR synchrone) : détecte le 3e argument false, pas true.
cat > "$TMP/sync.js" <<'EOF'
xhr.open('GET', '/api', false);
EOF
cat > "$TMP/async.js" <<'EOF'
xhr.open('GET', '/api', true);
EOF
OUT="$(bash eco-audit.sh "$TMP/sync.js")"
echo "$OUT" | grep -q 'ECO-FRONT-07' || fail "XHR synchrone non détecté"
OUT="$(bash eco-audit.sh "$TMP/async.js")"
echo "$OUT" | grep -q 'ECO-FRONT-07' && fail "faux positif : XHR asynchrone (true) signalé comme synchrone"
true

# 12. ECO-FRONT-08 (taille DOM) : seuils YellowLabTools (3000 éléments,
# 25 niveaux), silencieux sous les seuils, éléments vides (img) sans effet
# sur la profondeur.
python3 -c "
html = '<div>'
for i in range(30): html += '<div>'
html += 'x'
for i in range(30): html += '</div>'
html += '</div>'
open('$TMP/deep.html', 'w').write(html)
"
cat > "$TMP/shallow.html" <<'EOF'
<div><p>ok</p><img src="x.jpg"></div>
EOF
OUT="$(bash eco-audit.sh "$TMP/deep.html")"
echo "$OUT" | grep -q 'ECO-FRONT-08' || fail "profondeur DOM excessive non détectée"
OUT="$(bash eco-audit.sh "$TMP/shallow.html")"
echo "$OUT" | grep -q 'ECO-FRONT-08' && fail "faux positif sur un DOM simple"
true

# 13. ECO-FRONT-09 (IDs dupliqués) : détecte le doublon, pas de faux positif
# sur valid=/grid= qui contiennent "id" sans être des id.
cat > "$TMP/dupid.html" <<'EOF'
<div id="a">1</div>
<div id="a">2</div>
EOF
cat > "$TMP/novalidfp.html" <<'EOF'
<div valid="a">1</div>
<div grid="a">2</div>
EOF
OUT="$(bash eco-audit.sh "$TMP/dupid.html")"
echo "$OUT" | grep -q 'ECO-FRONT-09' || fail "id dupliqué non détecté"
OUT="$(bash eco-audit.sh "$TMP/novalidfp.html")"
echo "$OUT" | grep -q 'ECO-FRONT-09' && fail "faux positif : valid=/grid= pris pour un id"
true

# 14. ECO-FRONT-10 (!important) : seuil 200, silencieux en dessous.
python3 -c "
open('$TMP/manyimp.css', 'w').write('.a { color: red !important; }\n' * 250)
"
cat > "$TMP/fewimp.css" <<'EOF'
.a { color: red !important; }
EOF
OUT="$(bash eco-audit.sh "$TMP/manyimp.css")"
echo "$OUT" | grep -q 'ECO-FRONT-10' || fail "usage excessif de !important non détecté"
OUT="$(bash eco-audit.sh "$TMP/fewimp.css")"
echo "$OUT" | grep -q 'ECO-FRONT-10' && fail "faux positif sur un usage ponctuel de !important"
true

# 15. ECO-FRONT-11 (CSS dupliqué) : sélecteurs en un-liner ET propriétés en
# style étalé, seuil 100 pour chacun.
python3 -c "
open('$TMP/dupsel.css', 'w').write('.dup { color: red; }\n' * 105)
"
OUT="$(bash eco-audit.sh "$TMP/dupsel.css")"
echo "$OUT" | grep -q 'ECO-FRONT-11' || fail "sélecteurs CSS dupliqués non détectés"

# 16. ECO-FRONT-12 (hacks IE) : détecte, pas de faux positif sur du CSS propre.
cat > "$TMP/iehack.css" <<'EOF'
* html .foo { color: red; }
EOF
cat > "$TMP/cleanhack.css" <<'EOF'
.foo { color: red; }
EOF
OUT="$(bash eco-audit.sh "$TMP/iehack.css")"
echo "$OUT" | grep -q 'ECO-FRONT-12' || fail "hack IE (star html) non détecté"
OUT="$(bash eco-audit.sh "$TMP/cleanhack.css")"
echo "$OUT" | grep -q 'ECO-FRONT-12' && fail "faux positif hack IE sur CSS propre"
true

# 17. ECO-FRONT-13 (script bloquant) : détecte l'absence d'async/defer,
# silencieux avec async ou type="module".
cat > "$TMP/blocking.html" <<'EOF'
<script src="app.js"></script>
<script src="tracker.js" async></script>
<script src="mod.js" type="module"></script>
EOF
OUT="$(bash eco-audit.sh "$TMP/blocking.html")"
# Ces 3 fichiers .js n'existent pas non plus sur disque : ECO-HEB-06 (liens
# cassés) les signale aussi, légitimement, pour une autre raison. On scope
# la vérification au bloc ECO-FRONT-13 pour ne pas confondre les deux.
FRONT13_BLOCK="$(echo "$OUT" | awk '/ECO-FRONT-13/{p=1} p&&/^$/{p=0} p')"
echo "$FRONT13_BLOCK" | grep -q 'app.js' || fail "script bloquant non détecté"
echo "$FRONT13_BLOCK" | grep -q 'tracker.js' && fail "faux positif : script async signalé comme bloquant"
echo "$FRONT13_BLOCK" | grep -q 'mod.js' && fail "faux positif : script type=module signalé comme bloquant"

# 18. ECO-UX-07 (prefers-reduced-motion) : détecte une animation sans la
# media query, silencieux si elle est présente ou s'il n'y a pas d'animation.
cat > "$TMP/animnoquery.css" <<'EOF'
.spin { animation: spin 2s linear infinite; }
EOF
cat > "$TMP/animwithquery.css" <<'EOF'
.spin { animation: spin 2s linear infinite; }
@media (prefers-reduced-motion: reduce) { .spin { animation: none; } }
EOF
OUT="$(bash eco-audit.sh "$TMP/animnoquery.css")"
echo "$OUT" | grep -q 'ECO-UX-07' || fail "animation sans prefers-reduced-motion non détectée"
OUT="$(bash eco-audit.sh "$TMP/animwithquery.css")"
echo "$OUT" | grep -q 'ECO-UX-07' && fail "faux positif : prefers-reduced-motion déjà présent"
true

# 19. ECO-HEB-04 (HTTP non sécurisé) : détecte http://, silencieux sur
# https://, localhost et les espaces de noms XML (w3.org).
cat > "$TMP/insecure.js" <<'EOF'
fetch('http://api.example.com/data');
EOF
cat > "$TMP/secure.js" <<'EOF'
fetch('https://api.example.com/data');
fetch('http://localhost:3000/api');
EOF
cat > "$TMP/svgns.html" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg"></svg>
EOF
OUT="$(bash eco-audit.sh "$TMP/insecure.js")"
echo "$OUT" | grep -q 'ECO-HEB-04' || fail "lien http:// non détecté"
OUT="$(bash eco-audit.sh "$TMP/secure.js")"
echo "$OUT" | grep -q 'ECO-HEB-04' && fail "faux positif sur https:// ou localhost"
OUT="$(bash eco-audit.sh "$TMP/svgns.html")"
echo "$OUT" | grep -q 'ECO-HEB-04' && fail "faux positif sur l'espace de noms SVG w3.org"
true

# 20. ECO-HEB-05 (TLS/SSL obsolète) : détecte TLSv1/1.1 et les méthodes
# legacy, silencieux sur TLSv1.2/1.3 (le piège du \b qui matche un préfixe).
cat > "$TMP/oldtls.js" <<'EOF'
const o = { secureProtocol: 'TLSv1_method' };
EOF
cat > "$TMP/newtls.js" <<'EOF'
const o = { minVersion: 'TLSv1.2' };
EOF
OUT="$(bash eco-audit.sh "$TMP/oldtls.js")"
echo "$OUT" | grep -q 'ECO-HEB-05' || fail "protocole TLS obsolète non détecté"
OUT="$(bash eco-audit.sh "$TMP/newtls.js")"
echo "$OUT" | grep -q 'ECO-HEB-05' && fail "faux positif : TLSv1.2 pris pour TLSv1 obsolète"
true

# 21. ECO-HEB-06 (liens locaux cassés) : détecte un fichier référencé
# absent, silencieux sur un fichier présent, une URL externe ou une ancre.
# Test volontairement lancé alors que le cwd (scripts/) diffère du
# répertoire du fichier audité ($TMP) : c'est exactement le cas qui avait
# fait échouer la première version du détecteur (FILENAME non fiable dans
# BEGIN, "dir" retombait sur "." qui n'était correct que par coïncidence).
mkdir -p "$TMP/assets"
echo "ok" > "$TMP/assets/real.css"
cat > "$TMP/links.html" <<'EOF'
<link rel="stylesheet" href="assets/real.css">
<link rel="stylesheet" href="assets/ghost.css">
<a href="https://example.com/external">externe</a>
<a href="#section">ancre</a>
EOF
OUT="$(bash eco-audit.sh "$TMP/links.html")"
echo "$OUT" | grep -q 'ghost.css' || fail "lien local cassé non détecté"
echo "$OUT" | grep -q 'real.css' && fail "faux positif sur un fichier local qui existe bien"
echo "$OUT" | grep -q 'example.com' && fail "faux positif sur une URL externe (non vérifiable sans réseau)"
true

# 22. Règles propres à un langage : un motif Python se déclenche sur du Python.
cat > "$TMP/n_plus_un.py" <<'EOF'
for a in Article.objects.filter(actif=True):
    print(a.auteur.nom)
EOF
OUT="$(bash eco-audit.sh "$TMP/n_plus_un.py")"
echo "$OUT" | grep -q 'ECO-PY-01' || fail "règle Python non appliquée à un fichier .py"

# 23. Et sur lui seul : les motifs Python parlent d'ORM Django, ils n'ont aucun
# sens sur du Ruby ou du Java, où `.all()` et `save()` désignent autre chose.
cat > "$TMP/modele.rb" <<'EOF'
Article.all.each { |a| puts a.auteur.nom }
EOF
OUT="$(bash eco-audit.sh "$TMP/modele.rb")"
echo "$OUT" | grep -q 'ECO-RB-01' || fail "règle Ruby non appliquée à un fichier .rb"
echo "$OUT" | grep -q 'ECO-PY-' && fail "fuite : une règle Python signalée sur un fichier Ruby"
true

# 24. Code déjà sobre dans un langage couvert : aucune règle de ce langage.
cat > "$TMP/propre.py" <<'EOF'
def liste(session, url):
    return session.get(url).json()
EOF
OUT="$(bash eco-audit.sh "$TMP/propre.py")"
echo "$OUT" | grep -q 'ECO-PY-' && fail "faux positif : code Python déjà sobre signalé"
true

# 25. Les langages sont annonçables et consultables sans auditer de fichier.
OUT="$(bash eco-audit.sh --list-langs)"
echo "$OUT" | grep -q 'Ecodesign for Python' || fail "--list-langs ne liste pas les langages"
OUT="$(bash eco-audit.sh --list-rules python)"
echo "$OUT" | grep -q 'ECO-PY-01' || fail "--list-rules python ne sort pas la checklist du langage"

# 26. exclude_patterns : une ligne qui matche le motif mais applique déjà la
# bonne pratique n'est pas signalée (ECO-RB-06 : Rails.cache.fetch a besoin
# d'un expires_in, la version qui en a un est correcte).
cat > "$TMP/cache_ko.rb" <<'EOF'
Rails.cache.fetch("k") { calcul }
EOF
cat > "$TMP/cache_ok.rb" <<'EOF'
Rails.cache.fetch("k", expires_in: 5.minutes) { calcul }
EOF
OUT="$(bash eco-audit.sh "$TMP/cache_ko.rb")"
echo "$OUT" | grep -q 'ECO-RB-06' || fail "cache sans expiration non détecté"
OUT="$(bash eco-audit.sh "$TMP/cache_ok.rb")"
echo "$OUT" | grep -q 'ECO-RB-06' && fail "exclude_patterns ignoré : cache avec expires_in signalé à tort"
true

# 27. Prose et commentaires : un fichier qui *parle* d'un motif n'en contient
# pas pour autant. Vaut pour le texte des pages de balisage comme pour les
# commentaires de code, y compris quand ils citent du code désactivé.
cat > "$TMP/prose.html" <<'EOF'
<!-- On évite autoplay et SELECT * dans ce projet -->
<p>L'audit détecte SELECT *, les bibliothèques lourdes et l'autoplay.</p>
EOF
OUT="$(bash eco-audit.sh "$TMP/prose.html")"
echo "$OUT" | grep -q 'ECO-BACK-01' && fail "faux positif : SELECT * cité dans du texte HTML"
echo "$OUT" | grep -q 'ECO-UX-01' && fail "faux positif : autoplay cité dans du texte HTML"

cat > "$TMP/commente.py" <<'EOF'
# Ce module évite SELECT * et n'utilise plus Article.objects.all()
def liste(session, url):
    return session.get(url).json()
EOF
OUT="$(bash eco-audit.sh "$TMP/commente.py")"
echo "$OUT" | grep -q 'ECO-BACK-01' && fail "faux positif : SELECT * cité dans un commentaire Python"
echo "$OUT" | grep -q 'ECO-PY-02' && fail "faux positif : queryset cité dans un commentaire Python"
true

# 28. Le vrai code, lui, reste détecté : attribut autoplay et bloc <script>.
cat > "$TMP/media.html" <<'EOF'
<video autoplay src="promo.mp4"></video>
EOF
OUT="$(bash eco-audit.sh "$TMP/media.html")"
echo "$OUT" | grep -q 'ECO-UX-01' || fail "attribut autoplay réel non détecté"

# 29. Noms de frameworks : cherchés comme simples mots, « vue » signale tout
# texte français et « next » toute boucle. Il faut un import ou une dépendance.
cat > "$TMP/appli.jsx" <<'EOF'
import React from "react";
EOF
cat > "$TMP/vue-francaise.js" <<'EOF'
const total = items.length;
EOF
OUT="$(bash eco-audit.sh "$TMP/appli.jsx")"
echo "$OUT" | grep -q 'ECO-ARCH-01' || fail "import React réel non détecté"
OUT="$(bash eco-audit.sh "$TMP/vue-francaise.js")"
echo "$OUT" | grep -q 'ECO-ARCH-01' && fail "faux positif : framework signalé sans import ni dépendance"
true

# 30. Périmètre des détecteurs : les awk sont écrits pour un langage donné et
# ne doivent pas parler des autres. Sur un script shell, `esac` ressemble à du
# code mort et `VAR=` à une variable globale implicite.
cat > "$TMP/script.sh" <<'EOF'
#!/bin/bash
SCRIPT_DIR="$(dirname "$0")"
case "$1" in
    a) echo un ;;
esac
EOF
OUT="$(bash eco-audit.sh "$TMP/script.sh")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "faux positif : détecteur de code mort JS lancé sur du shell"
echo "$OUT" | grep -q 'ECO-FRONT-06' && fail "faux positif : détecteur de globales JS lancé sur du shell"
true

# Et le détecteur reste actif là où il a un sens.
cat > "$TMP/reel.js" <<'EOF'
var fuite = 1;
function f() {
  return 1;
  console.log("mort");
}
EOF
OUT="$(bash eco-audit.sh "$TMP/reel.js")"
echo "$OUT" | grep -q 'ECO-FRONT-05' || fail "code mort JS non détecté après ajout du périmètre"
echo "$OUT" | grep -q 'ECO-FRONT-06' || fail "globale implicite JS non détectée après ajout du périmètre"

# exclude_file_patterns : le remède vit ailleurs dans le fichier que la ligne
# détectée. Un timer suspendu quand l'onglet est caché, un handler de scroll
# étalé sur requestAnimationFrame, des listeners détachés via AbortController
# appliquent déjà la recommandation — une exclusion ligne à ligne ne le voit pas.
cat > "$TMP/sobre.js" <<'EOF'
let timer = null;
function start() { timer = setInterval(tick, 1000); }
document.addEventListener('visibilitychange', () => {
  if (document.hidden) { clearInterval(timer); timer = null; } else { start(); }
});
window.addEventListener('scroll', () => {
  if (queued) return;
  queued = true;
  requestAnimationFrame(paint);
}, { passive: true });
EOF
OUT="$(bash eco-audit.sh "$TMP/sobre.js")"
echo "$OUT" | grep -q 'ECO-JS-03' && fail "polling : timer suspendu sur visibilitychange ne doit pas être signalé"
echo "$OUT" | grep -q 'ECO-JS-04' && fail "handler haute fréquence : scroll calé sur requestAnimationFrame ne doit pas être signalé"
true

cat > "$TMP/pas-sobre.js" <<'EOF'
setInterval(() => fetch('/api/status'), 1000);
window.addEventListener('scroll', () => { paint(window.scrollY); });
EOF
OUT="$(bash eco-audit.sh "$TMP/pas-sobre.js")"
echo "$OUT" | grep -q 'ECO-JS-03' || fail "polling : setInterval sans garde de visibilité doit rester signalé"
echo "$OUT" | grep -q 'ECO-JS-04' || fail "handler haute fréquence : scroll non throttlé doit rester signalé"

# ECO-BACK-02 cherchait "new.*Connection", qui matche la prose : un fichier de
# traductions contenant "400 new connections" était signalé comme ouvrant une
# connexion base de données sans pool.
cat > "$TMP/i18n.js" <<'EOF'
window.I18N = { en: { "400 branchements neufs": "400 new connections" } };
EOF
OUT="$(bash eco-audit.sh "$TMP/i18n.js")"
echo "$OUT" | grep -q 'ECO-BACK-02' && fail "pool de connexions : faux positif sur une chaîne de traduction"
true

cat > "$TMP/db.js" <<'EOF'
const conn = createConnection({ host: process.env.DB_HOST });
EOF
OUT="$(bash eco-audit.sh "$TMP/db.js")"
echo "$OUT" | grep -q 'ECO-BACK-02' || fail "pool de connexions : createConnection doit rester détecté"

# ECO-CONT-01 : une balise servant déjà WebP/AVIF, un srcset ou du lazy-loading
# n'est pas le problème visé. Les métadonnées sociales et les favicons non plus :
# les scrapers et les favicons ne lisent pas WebP, le JPG/PNG y est obligatoire.
cat > "$TMP/images-ok.html" <<'EOF'
<meta property="og:image" content="https://exemple.org/apercu.jpg">
<link rel="icon" href="favicon.png" type="image/png">
<picture><source type="image/webp" srcset="photo.webp"><img src="photo.jpg" loading="lazy" width="600" height="450" alt=""></picture>
EOF
OUT="$(bash eco-audit.sh "$TMP/images-ok.html")"
echo "$OUT" | grep -q 'ECO-CONT-01' && fail "images : faux positif sur WebP + fallback, og:image et favicon"
true


# 31. Empaquetage : les deux canaux qui attendent un zip (API Skills, upload
# Claude.ai) exigent un dossier unique à la racine, nommé comme le skill, et
# une description sous leur limite respective — 1024 et 200 caractères. Ils
# refusent aussi un nom qui contient « claude » ou « anthropic » (issue #54).
if command -v zip >/dev/null 2>&1; then
    DIST="$TMP/dist"
    bash package-skill.sh "$DIST" >/dev/null 2>&1 || fail "package-skill.sh a échoué"
    [ -f "$DIST/green-claude-api.zip" ] || fail "archive API absente"
    [ -f "$DIST/green-claude-claude-ai.zip" ] || fail "archive Claude.ai absente"

    for ARCHIVE in green-claude-api.zip green-claude-claude-ai.zip; do
        RACINES=$(unzip -l "$DIST/$ARCHIVE" | awk 'NR>3 && $4 != "" {split($4,a,"/"); print a[1]}' | sort -u | grep -v '^-' || true)
        [ "$RACINES" = "green-coding" ] || fail "$ARCHIVE doit contenir un seul dossier racine nommé green-coding (trouvé : $RACINES)"
        NOM=$(unzip -p "$DIST/$ARCHIVE" green-coding/SKILL.md | awk -F': ' '/^name: /{print $2; exit}')
        [ "$NOM" = "green-coding" ] || fail "$ARCHIVE : name doit valoir green-coding, comme le dossier racine (trouvé : $NOM)"
        printf '%s' "$NOM" | grep -Eq 'claude|anthropic' && fail "$ARCHIVE : le nom contient un mot réservé"
        unzip -p "$DIST/$ARCHIVE" green-coding/SKILL.md | grep -q 'skills/green-claude' \
            && fail "$ARCHIVE : un chemin de repli pointe encore vers skills/green-claude"
    done

    DESC=$(unzip -p "$DIST/green-claude-claude-ai.zip" green-coding/SKILL.md | awk -F'description: ' '/^description: /{print $2}')
    N=$(printf '%s' "$DESC" | wc -c | tr -d ' ')
    [ "$N" -le 200 ] || fail "description de la variante Claude.ai : $N caractères, limite 200"
    [ "$N" -gt 0 ] || fail "description absente de la variante Claude.ai"

    unzip -p "$DIST/green-claude-api.zip" green-coding/rules/langages/python.json >/dev/null 2>&1 \
        || fail "les règles par langage manquent dans l'archive"
    unzip -p "$DIST/green-claude-api.zip" green-coding/rules/usage.json >/dev/null 2>&1 \
        || fail "les pratiques d'usage responsable manquent dans l'archive"
fi

# Retour d'objet littéral : l'accolade fermante de `return { a: 1 };` ne
# referme aucun bloc, la suite reste donc bien du code mort. Chercher une
# fermante quelconque après le mot-clé ratait ce cas, pourtant l'une des
# formes de retour les plus courantes en JS.
cat > "$TMP/retour-objet.js" <<'EOF'
function f() {
  return { a: 1 };
  console.log("vraiment mort");
}
function g() {
  return { a: { b: 1 } };
  console.log("mort aussi");
}
EOF
OUT="$(bash eco-audit.sh "$TMP/retour-objet.js")"
echo "$OUT" | grep -q 'ECO-FRONT-05' || fail "code mort après un return d'objet littéral non détecté"

# Et l'inverse : un bloc réellement refermé sur la ligne du return ne laisse
# aucune place à du code inatteignable.
cat > "$TMP/retour-inline.js" <<'EOF'
function g() { return 2; }
const x = g();
console.log(x);
EOF
OUT="$(bash eco-audit.sh "$TMP/retour-inline.js")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "faux positif : bloc refermé sur la ligne du return"
true

# Toute règle dotée d'exclude_file_patterns doit porter une note : l'exclusion
# vaut pour le fichier entier, donc un silence n'est pas une absence de
# problème. Sans note, Claude relaie ce silence comme un verdict.
MANQUANTES=$(jq -s -r '[.[].categories[].rules[] | select(.exclude_file_patterns) | select((.note // "") == "") | .id] | join(", ")' ../rules/langages/*.json)
[ -z "$MANQUANTES" ] || fail "règles avec exclude_file_patterns sans note : $MANQUANTES"

# Exclusions par balise : elles portent sur la ligne, or deux balises voisines
# partagent souvent la leur. Une image déjà optimisée ne doit pas couvrir celle
# qui ne l'est pas, même collée à elle dans le source.
cat > "$TMP/voisines.html" <<'EOF'
<img src="photo.jpg"><img src="ok.webp">
EOF
OUT="$(bash eco-audit.sh "$TMP/voisines.html")"
echo "$OUT" | grep -q 'ECO-CONT-01' || fail "image non optimisée masquée par une image WebP voisine sur la même ligne"

# L'inverse tient toujours : une balise réellement conforme reste silencieuse.
cat > "$TMP/conforme.html" <<'EOF'
<img src="ok.webp" srcset="ok.webp 1x" loading="lazy">
EOF
OUT="$(bash eco-audit.sh "$TMP/conforme.html")"
echo "$OUT" | grep -q 'ECO-CONT-01' && fail "faux positif : image déjà servie en WebP avec srcset"
true

# @font-face écrit d'un seul tenant, ce que produit tout minifieur CSS : le
# parcours ligne à ligne consommait le reste de la ligne en entrant dans le
# bloc, et le fichier entier passait inaperçu.
python3 -c "
import os
for n in 'abc': open(os.path.join('$TMP', n + '.woff2'), 'wb').write(b'\\0' * 20000)
"
cat > "$TMP/minifie.css" <<'EOF'
@font-face { font-family: "A"; src: url("a.woff2"); }
@font-face { font-family: "B"; src: url("b.woff2"); }
@font-face { font-family: "C"; src: url("c.woff2"); }
EOF
OUT="$(bash eco-audit.sh "$TMP/minifie.css")"
echo "$OUT" | grep -q 'ECO-UX-05' || fail "trois familles sur une seule ligne : dépassement de seuil non détecté"

# Et sous le seuil, toujours rien à dire, quel que soit le formatage.
cat > "$TMP/deux-familles.css" <<'EOF'
@font-face { font-family: "A"; src: url("a.woff2"); }
@font-face { font-family: "B"; src: url("b.woff2"); }
EOF
OUT="$(bash eco-audit.sh "$TMP/deux-familles.css")"
echo "$OUT" | grep -q 'ECO-UX-05' && fail "faux positif : deux familles restent sous le seuil RGESN 4.8"
true

# Deux chemins distincts peuvent devenir identiques si slash et underscore sont
# tous deux normalisés en underscore. Chaque fichier doit conserver sa propre
# copie nettoyée, indépendamment de l'ordre des arguments.
mkdir -p "$TMP/collision/src/a"
cat > "$TMP/collision/src/a_b.js" <<'EOF'
import _ from "lodash";
EOF
cat > "$TMP/collision/src/a/b.js" <<'EOF'
const answer = 42;
EOF
OUT="$(bash eco-audit.sh "$TMP/collision/src/a_b.js" "$TMP/collision/src/a/b.js")"
FRONT01="$(printf '%s\n' "$OUT" | grep -A1 'ECO-FRONT-01' || true)"
[ "$(printf '%s\n' "$OUT" | grep -c 'ECO-FRONT-01' || true)" -eq 1 ] \
    || fail "collision de chemins : le défaut doit être signalé une seule fois"
printf '%s\n' "$FRONT01" | grep -Fq "$TMP/collision/src/a_b.js" \
    || fail "collision de chemins : le défaut est attribué au mauvais fichier"

# Linux fournit souvent sha256sum plutôt que shasum. Le même chemin de code doit
# fonctionner avec ce repli, et une sélection invalide doit expliquer le manque.
if command -v sha256sum >/dev/null 2>&1; then
    OUT="$(GREEN_CLAUDE_SHA256_TOOL=sha256sum bash eco-audit.sh "$TMP/collision/src/a_b.js")"
    printf '%s\n' "$OUT" | grep -q 'ECO-FRONT-01' \
        || fail "repli sha256sum : le fichier n'est pas audité"
fi
if command -v shasum >/dev/null 2>&1; then
    OUT="$(GREEN_CLAUDE_SHA256_TOOL=shasum bash eco-audit.sh "$TMP/collision/src/a_b.js")"
    printf '%s\n' "$OUT" | grep -q 'ECO-FRONT-01' \
        || fail "backend shasum : le fichier n'est pas audité"
fi
if OUT="$(GREEN_CLAUDE_SHA256_TOOL=absent bash eco-audit.sh "$TMP/collision/src/a_b.js" 2>&1)"; then
    fail "outil SHA-256 invalide : l'audit aurait dû échouer"
fi
printf '%s\n' "$OUT" | grep -Fq 'Outil SHA-256 inconnu' \
    || fail "outil SHA-256 invalide : diagnostic absent"

# Les pratiques conversationnelles sont des recommandations du projet, pas des
# citations attribuées à une personne. Leur fichier et leurs identifiants
# doivent refléter cette responsabilité éditoriale.
[ -f ../rules/usage.json ] \
    || fail "référentiel neutre rules/usage.json absent"
[ ! -e ../rules/boris.json ] \
    || fail "ancien référentiel personnel rules/boris.json encore présent"
IDS_NON_NEUTRES=$(jq -r '[.categories[].rules[].id | select(startswith("USAGE-") | not)] | join(", ")' ../rules/usage.json)
[ -z "$IDS_NON_NEUTRES" ] \
    || fail "identifiants de pratiques non neutres : $IDS_NON_NEUTRES"
PRINCIPES_CITES=$(jq -r '[.categories[].rules[].principle | select(startswith("«"))] | join(" | ")' ../rules/usage.json)
[ -z "$PRINCIPES_CITES" ] \
    || fail "recommandations éditoriales encore présentées comme des citations : $PRINCIPES_CITES"
CATALOGUE=$(jq -r '[.metadata, .categories[]?, .categories[].rules[]?] | tostring' ../rules/usage.json)
printf '%s\n' "$CATALOGUE" | grep -Eqi 'majorité des tokens|optimum écologique|300-400k|10k tokens|20 lignes|10x plus|multipliée par 2 ou 3|howborisusesclaudecode' \
    && fail "affirmation quantitative ou source personnelle non vérifiée dans usage.json"
true
# Le pendant du garde-fou : refuser le chiffre ne doit pas revenir à taire la
# raison. Sans le lien qualitatif tokens -> calcul -> énergie, ces règles ne
# sont plus qu'un argument de performance dans un skill d'éco-conception, et un
# contributeur les retirerait à juste titre.
# L'objectif du skill doit rester énoncé : sans lui, les règles se lisent comme
# des conseils de performance et perdent ce qui les justifie.
jq -e '.metadata.objective | test("least energy") and test("fewest tokens")' \
    ../rules/ecoconception.json >/dev/null \
    || fail "ecoconception.json : l'objectif de réduction des ressources a disparu des métadonnées"
# Le motif tient sur une ligne : le texte du SKILL est enveloppé à 80 colonnes,
# et une chaîne à cheval sur deux lignes échapperait à grep.
grep -q 'fewest tokens during the session' ../SKILL.md \
    || fail "SKILL.md : l'objectif de réduction des ressources n'est plus énoncé en tête"
true
jq -e '.metadata.energy_claim_policy | test("less computation") and test("measurement")' \
    ../rules/usage.json >/dev/null \
    || fail "usage.json : la politique sur le lien tokens/énergie a disparu des métadonnées"
jq -e '.categories.contexte.description | test("energy follows computation")' ../rules/usage.json >/dev/null \
    || fail "usage.json : la raison environnementale du contexte minimal n'est plus énoncée"
jq -e '[.categories[].rules[] | select(.id == "USAGE-CTX-03") | .why_green | test("energy")] | any' \
    ../rules/usage.json >/dev/null \
    || fail "USAGE-CTX-03 : /compact et /clear sont justifiés sans mentionner l'énergie"
true
OUT="$(bash eco-audit.sh --list-rules)"
printf '%s\n' "$OUT" | grep -q "Responsible use practices" \
    || fail "intitulé neutre des pratiques absent de --list-rules"
printf '%s\n' "$OUT" | grep -qi 'Boris' \
    && fail "--list-rules attribue encore les pratiques à Boris Cherny"
true

# 32. Langages ajoutés (Go, Kotlin, Swift, Shell) : chaque règle se déclenche sur
# du code fautif et se tait sur l'équivalent corrigé. Le second volet compte
# autant que le premier : une règle qui signale les deux n'aide personne.
mkdir -p "$TMP/langs"
cat > "$TMP/langs/bad.go" <<'EOF'
package main
func handle() {
	go func() { work() }()
	resp, _ := http.Get("https://x")
	body, _ := io.ReadAll(resp.Body)
	c := &http.Client{}
	req, _ := http.NewRequest("GET", "https://y", nil)
	time.Sleep(2 * time.Second)
}
EOF
cat > "$TMP/langs/good.go" <<'EOF'
package main
var client = &http.Client{Timeout: 5 * time.Second}
func handle(ctx context.Context) {
	g, ctx := errgroup.WithContext(ctx)
	g.Go(func() error { return work(ctx) })
	req, _ := http.NewRequestWithContext(ctx, "GET", "https://y", nil)
	resp, _ := client.Do(req)
	defer resp.Body.Close()
	json.NewDecoder(resp.Body).Decode(&out)
	t := time.NewTicker(time.Minute)
	select { case <-t.C: case <-ctx.Done(): }
}
EOF
OUT="$(bash eco-audit.sh "$TMP/langs/bad.go")"
for r in ECO-GO-01 ECO-GO-02 ECO-GO-03 ECO-GO-04 ECO-GO-05 ECO-GO-06; do
    echo "$OUT" | grep -q "$r" || fail "Go : $r non détectée sur du code fautif"
done
OUT="$(bash eco-audit.sh "$TMP/langs/good.go")"
echo "$OUT" | grep -q 'ECO-GO-' && fail "Go : faux positif sur du code corrigé"
true

cat > "$TMP/langs/bad.kt" <<'EOF'
fun load() {
    GlobalScope.launch { fetch() }
    runBlocking { delay(10) }
    val ch = Channel<Int>(Channel.UNLIMITED)
    val out = items.map { it.id }.filter { it > 0 }
    fun check(ids: List<String>, all: List<String>) = ids.filter { all.contains(it) }
}
EOF
cat > "$TMP/langs/good.kt" <<'EOF'
fun load(scope: CoroutineScope) {
    scope.launch { withContext(Dispatchers.IO) { fetch() } }
    val ch = Channel<Int>(capacity = 64)
    val out = items.asSequence().map { it.id }.filter { it > 0 }.toList()
    fun check(ids: List<String>, all: Set<String>) = ids.filter { all.contains(it) }
}
EOF
OUT="$(bash eco-audit.sh "$TMP/langs/bad.kt")"
for r in ECO-KT-01 ECO-KT-02 ECO-KT-03 ECO-KT-04 ECO-KT-05; do
    echo "$OUT" | grep -q "$r" || fail "Kotlin : $r non détectée sur du code fautif"
done
OUT="$(bash eco-audit.sh "$TMP/langs/good.kt")"
echo "$OUT" | grep -q 'ECO-KT-' && fail "Kotlin : faux positif sur du code corrigé"
true

cat > "$TMP/langs/bad.swift" <<'EOF'
func start() {
    locationManager.startUpdatingLocation()
    Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { _ in refresh() }
    DispatchQueue.main.sync { render() }
    let d = Data(contentsOf: URL(string: "https://example.org/feed.json")!)
    let s = URLSession(configuration: .default)
}
EOF
cat > "$TMP/langs/good.swift" <<'EOF'
static let session = URLSession(configuration: .default)
func start() { locationManager.startUpdatingLocation() }
func stop() { locationManager.stopUpdatingLocation() }
EOF
OUT="$(bash eco-audit.sh "$TMP/langs/bad.swift")"
for r in ECO-SW-01 ECO-SW-02 ECO-SW-03 ECO-SW-04 ECO-SW-05; do
    echo "$OUT" | grep -q "$r" || fail "Swift : $r non détectée sur du code fautif"
done
OUT="$(bash eco-audit.sh "$TMP/langs/good.swift")"
echo "$OUT" | grep -q 'ECO-SW-' && fail "Swift : faux positif sur du code corrigé"
true

# Shell : la règle de scrutation ne doit PAS confondre une boucle de lecture de
# flux avec du polling. C'est le faux positif qui a coûté le plus cher à écrire.
cat > "$TMP/langs/bad.sh" <<'EOF'
#!/bin/bash
while true; do
  sleep 5
  check_status
done
T=$(mktemp)
EOF
cat > "$TMP/langs/good.sh" <<'EOF'
#!/bin/bash
T=$(mktemp)
trap 'rm -f "$T"' EXIT
while IFS= read -r line; do
  printf '%s\n' "$line"
done < "$T"
EOF
OUT="$(bash eco-audit.sh "$TMP/langs/bad.sh")"
echo "$OUT" | grep -q 'ECO-SH-04' || fail "Shell : boucle de scrutation non détectée"
echo "$OUT" | grep -q 'ECO-SH-05' || fail "Shell : mktemp sans trap non détecté"
OUT="$(bash eco-audit.sh "$TMP/langs/good.sh")"
echo "$OUT" | grep -q 'ECO-SH-04' && fail "Shell : faux positif, une boucle de lecture de flux n'est pas du polling"
echo "$OUT" | grep -q 'ECO-SH-05' && fail "Shell : faux positif, mktemp avec trap"
true

# 33. Règles transverses ajoutées : accessibilité, média, CI et images de
# conteneur. Le Dockerfile vérifie aussi la résolution d'extension d'un fichier
# qui n'en a pas : "Dockerfile" doit router vers les règles dockerfile.
cat > "$TMP/langs/bad.html" <<'EOF'
<img src="a.png">
<div onclick="go()">x</div>
<video src="v.mp4"></video>
EOF
cat > "$TMP/langs/good.html" <<'EOF'
<img src="a.png" alt="a">
<button onclick="go()">x</button>
<video src="v.mp4" preload="none" poster="p.webp"></video>
EOF
OUT="$(bash eco-audit.sh "$TMP/langs/bad.html")"
echo "$OUT" | grep -q 'ECO-UX-08' || fail "accessibilité : défauts mécaniques non détectés"
echo "$OUT" | grep -q 'ECO-CONT-02' || fail "média : vidéo sans preload ni poster non détectée"
OUT="$(bash eco-audit.sh "$TMP/langs/good.html")"
echo "$OUT" | grep -q 'ECO-UX-08' && fail "accessibilité : faux positif sur du balisage correct"
echo "$OUT" | grep -q 'ECO-CONT-02' && fail "média : faux positif sur une vidéo déjà sobre"
true

printf 'jobs:\n  build:\n    steps:\n      - run: sudo apt-get install -y jq\n' > "$TMP/langs/bad.yml"
printf 'jobs:\n  build:\n    steps:\n      - uses: actions/cache@v4\n      - run: npm install\n' > "$TMP/langs/good.yml"
OUT="$(bash eco-audit.sh "$TMP/langs/bad.yml")"
echo "$OUT" | grep -q 'ECO-ARCH-06' || fail "CI : installation sans cache non détectée"
OUT="$(bash eco-audit.sh "$TMP/langs/good.yml")"
echo "$OUT" | grep -q 'ECO-ARCH-06' && fail "CI : faux positif sur un workflow qui met en cache"
true

printf 'FROM ubuntu\nRUN apt-get install -y curl\n' > "$TMP/langs/Dockerfile"
printf 'FROM golang:1.23-alpine AS builder\nRUN go build -o /app\n\nFROM gcr.io/distroless/static:nonroot\nCOPY --from=builder /app /app\n' > "$TMP/langs/Dockerfile.good"
OUT="$(bash eco-audit.sh "$TMP/langs/Dockerfile")"
echo "$OUT" | grep -q 'ECO-HEB-07' || fail "conteneur : image de base non épinglée non détectée (routage d'un fichier sans extension)"
OUT="$(bash eco-audit.sh "$TMP/langs/Dockerfile.good")"
echo "$OUT" | grep -q 'ECO-HEB-07' && fail "conteneur : faux positif sur un build multi-étages distroless"
true

# 34. Un motif d'exclusion commençant par un tiret ne doit pas être pris pour une
# option par grep. Sans le `--`, la règle échouait en silence, ce qui ressemble
# à un fichier propre : le pire mode de défaillance pour un audit.
jq -e '[.categories[].rules[] | select((.exclude_patterns // []) | map(startswith("-")) | any)] | length > 0' \
    ../rules/ecoconception.json >/dev/null \
    || fail "plus aucune règle ne teste le cas d'un motif d'exclusion commençant par un tiret"
true

# 35. Le cadre 3U couvre bien les trois conditions, et chaque valeur est connue.
for u in useful usable used; do
    jq -e --arg u "$u" '[.categories[].rules[] | select((.three_u // []) | index($u))] | length >= 3' \
        ../rules/ecoconception.json >/dev/null || fail "3U : moins de trois règles pour « $u »"
done
jq -e '[.categories[].rules[] | (.three_u // [])[] | select(. != "useful" and . != "usable" and . != "used")] | length == 0' \
    ../rules/ecoconception.json >/dev/null || fail "3U : valeur inconnue dans un champ three_u"
true

# 36. Règles portées depuis green-codex : le volet « code correct » compte
# autant que le volet fautif. ECO-BACK-10 s'est déclenchée sur une requête
# paramétrée pendant l'écriture, parce que le motif cherchait « %s », qui est
# justement la forme correcte. Le test fige la correction.
cat > "$TMP/langs/port_bad.py" <<'PYEOF'
import requests
while True:
    r = requests.get("https://api.example.com/items?limit=50000")
    print_r(r)
    cur.execute("SELECT * FROM t WHERE id = " + str(uid))
    resp = client.messages.create(model="m", messages=msgs)
PYEOF
cat > "$TMP/langs/port_good.py" <<'PYEOF'
import logging, requests
logger = logging.getLogger(__name__)
session = requests.Session()
def fetch(uid, cursor=None, page_size=100):
    r = session.get("https://api.example.com/items", timeout=5, params={"limit": page_size, "after": cursor})
    logger.debug("fetched %s", r.status_code)
    cur.execute("SELECT id, name FROM t WHERE id = %s", (uid,))
    return client.messages.create(model="m", messages=msgs, max_tokens=512)
PYEOF
OUT="$(bash eco-audit.sh "$TMP/langs/port_bad.py")"
for r in ECO-BACK-05 ECO-BACK-06 ECO-BACK-08 ECO-BACK-09 ECO-BACK-10 ECO-ALGO-07; do
    echo "$OUT" | grep -q "$r" || fail "portage : $r non détectée sur du code fautif"
done
OUT="$(bash eco-audit.sh "$TMP/langs/port_good.py")"
for r in ECO-BACK-05 ECO-BACK-06 ECO-BACK-08 ECO-BACK-09 ECO-BACK-10 ECO-ALGO-07; do
    echo "$OUT" | grep -q "$r" && fail "portage : faux positif de $r sur du code correct"
done
true

printf '<img src="hero.jpg" loading="lazy">\n' > "$TMP/langs/lazy_bad.html"
printf '<img src="hero.jpg" fetchpriority="high" alt="hero">\n<img src="b.jpg" loading="lazy" alt="b">\n' > "$TMP/langs/lazy_good.html"
OUT="$(bash eco-audit.sh "$TMP/langs/lazy_bad.html")"
echo "$OUT" | grep -q 'ECO-FRONT-14' || fail "LCP : page qui diffère tout sans rien prioriser non détectée"
OUT="$(bash eco-audit.sh "$TMP/langs/lazy_good.html")"
echo "$OUT" | grep -q 'ECO-FRONT-14' && fail "LCP : faux positif sur une page qui priorise déjà une image"
true

# 37. Attribution CC BY : toute règle adaptée de green-codex doit citer sa
# source. C'est une obligation de licence, pas une politesse.
jq -e '[.categories[].rules[] | select((.source_note // "") | test("Green Codex"))] | length >= 14' \
    ../rules/ecoconception.json >/dev/null \
    || fail "attribution : moins de 14 règles citent Green Codex alors qu'on en a porté 14"
jq -e '.metadata.attribution_note | test("CC BY 4.0")' ../rules/ecoconception.json >/dev/null \
    || fail "attribution : la note de licence CC BY 4.0 a disparu des métadonnées"
true

# 38. Les règles en amont du code existent et restent des règles de démarche :
# leur valeur est d'être lues, pas grepées.
for r in ECO-ARCH-07 ECO-ALGO-08; do
    jq -e --arg r "$r" '[.categories[].rules[] | select(.id == $r and ((.patterns // []) | length == 0))] | length == 1' \
        ../rules/ecoconception.json >/dev/null || fail "$r absente ou dotée de motifs alors que c'est une règle de démarche"
done
jq -e '[.categories.brief.rules[] | select(.id == "USAGE-BRIEF-03")] | length == 1' \
    ../rules/usage.json >/dev/null || fail "USAGE-BRIEF-03 (poser la question avant de coder) absente"
true

# 39. Registre de décisions : ce que l'équipe a tranché ne doit pas revenir.
# Un candidat écarté six fois de suite apprend à tout le monde à ignorer
# l'audit, donc la suppression doit marcher et doit se dire.
mkdir -p "$TMP/dec/.green-claude"
cat > "$TMP/dec/bad.sql" <<'EOF'
SELECT * FROM commandes;
EOF
OUT="$(GREEN_CLAUDE_DECISIONS=/dev/null bash eco-audit.sh "$TMP/dec/bad.sql")"
echo "$OUT" | grep -q 'ECO-SQL-01' || fail "décisions : le cas de base ne se déclenche plus"
printf 'ECO-SQL-01  bad.sql  ACCEPTED  requête de migration ponctuelle\n' > "$TMP/dec/.green-claude/decisions.md"
OUT="$(GREEN_CLAUDE_DECISIONS="$TMP/dec/.green-claude/decisions.md" bash eco-audit.sh "$TMP/dec/bad.sql")"
echo "$OUT" | grep -q 'ECO-SQL-01' && fail "décisions : une règle acceptée est encore signalée"
echo "$OUT" | grep -q 'hidden by decisions' || fail "décisions : la suppression n'est pas annoncée dans le rapport"
printf 'ECO-SQL-01  bad.sql  TODO  à corriger avant la release\n' > "$TMP/dec/.green-claude/decisions.md"
OUT="$(GREEN_CLAUDE_DECISIONS="$TMP/dec/.green-claude/decisions.md" bash eco-audit.sh "$TMP/dec/bad.sql")"
echo "$OUT" | grep -q 'ECO-SQL-01' || fail "décisions : TODO ne doit pas faire taire la règle, c'est une dette assumée"
true

# 40. Exemples avant/après : présents sur les règles à impact élevé détectables,
# et effectivement rendus par l'audit. Une recommandation en prose oblige à
# reconstruire la forme attendue à chaque signalement ; l'exemple l'évite.
jq -e '[.categories[].rules[] | select(.impact == "High" and (((.patterns // []) | length > 0) or ((.detector // "") != "")) and (.example.good // "") == "")] | length == 0' \
    ../rules/ecoconception.json >/dev/null \
    || fail "exemples : une règle transverse High détectable n'a pas d'exemple corrigé"
OUT="$(GREEN_CLAUDE_DECISIONS=/dev/null bash eco-audit.sh "$TMP/dec/bad.sql")"
echo "$OUT" | grep -q 'Write          :' || fail "exemples : l'audit n'affiche pas la forme corrigée"
echo "$OUT" | grep -q 'Instead of     :' || fail "exemples : l'audit n'affiche pas la forme fautive"
true

# 41. Hook de cadrage : se déclenche sur une demande de production de code, se
# tait sur une question. Un rappel hors sujet à chaque tour est la meilleure
# façon de le faire ignorer.
BRIEF="../../../hooks/green-claude-brief.sh"
if [ -x "$BRIEF" ]; then
    OUT="$(printf '{"prompt":"écris-moi une fonction qui parse le CSV"}' | bash "$BRIEF")"
    printf '%s' "$OUT" | grep -q 'ECO-ARCH-07' || fail "cadrage : pas de rappel sur une demande de code"
    OUT="$(printf '{"prompt":"quelle est la différence entre gzip et brotli ?"}' | bash "$BRIEF")"
    [ -z "$OUT" ] || fail "cadrage : rappel déclenché sur une simple question"
fi
true

# 42. Coût de l'audit. La boucle lançait douze `jq` par règle, soit plus de 750
# processus pour un fichier, et le coût grimpait à chaque règle ajoutée : un
# outil de sobriété qui devient cher perd son argument. Le seuil est large
# exprès — il attrape une régression d'ordre de grandeur, pas une variation de
# machine.
cat > "$TMP/perf.js" <<'EOF'
const a = [1, 2, 3];
EOF
START=$(date +%s)
bash eco-audit.sh "$TMP/perf.js" >/dev/null 2>&1 || true
ELAPSED=$(( $(date +%s) - START ))
[ "$ELAPSED" -le 3 ] || fail "coût de l'audit : ${ELAPSED}s sur un fichier d'une ligne (seuil 3s, régression probable du batching jq)"
true

# 43. Frameworks partageant une extension : react.json et solid.json sont
# chargés tous deux sur un .jsx. Les règles qui portent sur du JSX générique
# doivent se borner au bon framework, sinon chaque projet React reçoit des
# conseils Solid.
cat > "$TMP/langs/r.jsx" <<'EOF'
import React from "react"
export const L = ({items}) => <ul>{items.map(i => <li key={i.id}>{i.n}</li>)}</ul>
EOF
cat > "$TMP/langs/s.jsx" <<'EOF'
import { createSignal } from "solid-js"
const V = () => <ul>{items.map(i => <li>{i.n}</li>)}</ul>
EOF
OUT="$(bash eco-audit.sh "$TMP/langs/r.jsx")"
echo "$OUT" | grep -q 'ECO-SOLID-' && fail "frameworks : une règle Solid se déclenche sur un fichier React"
OUT="$(bash eco-audit.sh "$TMP/langs/s.jsx")"
echo "$OUT" | grep -q 'ECO-SOLID-02' || fail "frameworks : la règle Solid ne se déclenche pas sur un fichier Solid"
echo "$OUT" | grep -q 'ECO-REACT-' && fail "frameworks : une règle React se déclenche sur un fichier Solid"
true

# 44. Fichiers hors périmètre : un catalogue d'exemples fautifs n'est pas du
# code fautif. C'est le faux positif qui a coûté le plus de bruit à ce dépôt.
mkdir -p "$TMP/ign/.green-claude"
cat > "$TMP/ign/fixtures.sql" <<'EOF'
SELECT * FROM t;
EOF
OUT="$(GREEN_CLAUDE_IGNORE=/dev/null bash eco-audit.sh "$TMP/ign/fixtures.sql")"
echo "$OUT" | grep -q 'ECO-SQL-01' || fail "exclusion : le cas de base ne se déclenche plus"
printf 'fixtures\n' > "$TMP/ign/.green-claude/ignore"
OUT="$(GREEN_CLAUDE_IGNORE="$TMP/ign/.green-claude/ignore" bash eco-audit.sh "$TMP/ign/fixtures.sql")"
echo "$OUT" | grep -q 'ECO-SQL-01' && fail "exclusion : un fichier listé est encore audité"
true

# 45. Comptes annoncés contre comptes réels. Ils ont dérivé trois fois : les
# README suivaient l'ajout de règles, SKILL.md non, et c'est SKILL.md que le
# modèle charge. Un skill qui annonce 83 règles quand il en porte 106 se
# trompe sur lui-même.
RULES_DIR="../rules"
COUNT_ECO=$(jq '[.categories[].rules[]] | length' "$RULES_DIR/ecoconception.json")
COUNT_LANG=$(cat "$RULES_DIR"/langages/*.json | jq -s '[.[].categories[].rules[]] | length')
COUNT_USAGE=$(jq '[.categories[].rules[]] | length' "$RULES_DIR/usage.json")
COUNT_TOKENS=$(jq '[.categories[].rules[]] | length' "$RULES_DIR/tokens.json")
COUNT_TOTAL=$(( COUNT_ECO + COUNT_LANG + COUNT_USAGE + COUNT_TOKENS ))

grep -q "($COUNT_ECO rules, RGESN 2024" ../SKILL.md \
    || fail "SKILL.md annonce un nombre de règles transverses qui n'est plus $COUNT_ECO"
grep -q "it carries $COUNT_TOTAL rules," ../SKILL.md \
    || fail "SKILL.md annonce un total qui n'est plus $COUNT_TOTAL"
[ "$COUNT_ECO" = "$(jq -r '.metadata.count' "$RULES_DIR/ecoconception.json")" ] \
    || fail "ecoconception.json : metadata.count ne correspond plus au nombre de règles"
[ "$COUNT_USAGE" = "$(jq -r '.metadata.count' "$RULES_DIR/usage.json")" ] \
    || fail "usage.json : metadata.count ne correspond plus au nombre de règles"
[ "$COUNT_TOKENS" = "$(jq -r '.metadata.count' "$RULES_DIR/tokens.json")" ] \
    || fail "tokens.json : metadata.count ne correspond plus au nombre de règles"
grep -q "($COUNT_TOKENS token sobriety rules)" ../SKILL.md \
    || fail "SKILL.md annonce un nombre de règles de sobriété des tokens qui n'est plus $COUNT_TOKENS"
for lang_json in "$RULES_DIR"/langages/*.json; do
    declared=$(jq -r '.metadata.count' "$lang_json")
    actual=$(jq '[.categories[].rules[]] | length' "$lang_json")
    [ "$declared" = "$actual" ] \
        || fail "$(basename "$lang_json") : metadata.count vaut $declared pour $actual règles"
done
true

# 46. Règles IA et hébergement : chacune de ces corrections vient d'un faux
# positif constaté, pas d'une relecture. Le volet « code raisonnable » compte
# donc autant que le volet fautif.
mkdir -p "$TMP/ia"
cat > "$TMP/ia/ok.py" <<'PYEOF'
import torch
from codecarbon import EmissionsTracker
tracker = EmissionsTracker()
loader = DataLoader(ds, batch_size=32)
PYEOF
OUT="$(bash eco-audit.sh "$TMP/ia/ok.py")"
echo "$OUT" | grep -q 'ECO-ALGO-11' && fail "IA : un script instrumenté (CodeCarbon) est signalé comme non mesuré"
echo "$OUT" | grep -q 'ECO-ALGO-13' && fail "IA : batch_size=32 pris pour batch_size=1"
true

# batch_size = 1 n'était pas ancré : il attrapait 16, 128, 1024.
printf 'batch_size = 16\n' > "$TMP/ia/b16.py"
printf 'batch_size = 1\n'  > "$TMP/ia/b1.py"
OUT="$(bash eco-audit.sh "$TMP/ia/b16.py")"
echo "$OUT" | grep -q 'ECO-ALGO-13' && fail "batch_size : 16 signalé comme 1"
OUT="$(bash eco-audit.sh "$TMP/ia/b1.py")"
echo "$OUT" | grep -q 'ECO-ALGO-13' || fail "batch_size : la vraie valeur 1 n'est plus détectée"
true

# Une fonction nommée train n'est pas un entraînement de modèle.
printf 'def train(model, data):\n    model.step(data)\n' > "$TMP/ia/train.py"
OUT="$(bash eco-audit.sh "$TMP/ia/train.py")"
echo "$OUT" | grep -q 'ECO-ALGO-25' && fail "fine-tuning : toute fonction nommée train est signalée"
printf 'trainer = Trainer(model=m)\n' > "$TMP/ia/ft.py"
OUT="$(bash eco-audit.sh "$TMP/ia/ft.py")"
echo "$OUT" | grep -q 'ECO-ALGO-25' || fail "fine-tuning : un Trainer n'est plus détecté"
true

# Quantifier un modèle servi par API n'a pas de sens : personne ne peut le faire.
printf 'model = "gpt-4"\nresp = client.chat.completions.create(model=model, max_tokens=256)\n' > "$TMP/ia/api.py"
OUT="$(bash eco-audit.sh "$TMP/ia/api.py")"
echo "$OUT" | grep -q 'ECO-ALGO-12' && fail "quantification : recommandée sur un modèle d'API"
true

# Un accélérateur nommé ne doit pas déclencher deux règles qui disent la même
# chose, ni une affirmation non sourcée sur le mix électrique d'une région.
printf 'accelerator: A100\nregion: us-east-1\n' > "$TMP/ia/gpu.yml"
OUT="$(bash eco-audit.sh "$TMP/ia/gpu.yml")"
COUNT="$(printf '%s\n' "$OUT" | grep -c 'ECO-HOST-' || true)"
[ "$COUNT" -le 1 ] || fail "hébergement IA : $COUNT règles se déclenchent sur un seul accélérateur nommé"
echo "$OUT" | grep -q 'us-east-1 est' && fail "hébergement IA : affirmation non sourcée sur une région"
true

# Un champ d'exclusion sur une règle sans motif n'est jamais lu : il donne à
# croire qu'elle détecte quelque chose.
jq -e '[.categories[].rules[] | select(((.patterns // []) | length == 0) and ((.detector // "") == "") and (((.exclude_patterns // []) | length > 0) or ((.extensions // []) | length > 0)))] | length == 0' \
    ../rules/ecoconception.json >/dev/null \
    || fail "des règles sans motif portent des exclusions ou des extensions, qui ne seront jamais lues"
true

# \s n'est pas du ERE POSIX. Il passe sur les grep GNU et BSD, pas partout.
jq -e '[.categories[].rules[] | (.patterns // []) + (.exclude_patterns // []) + (.exclude_file_patterns // []) | .[] | select(test("\\\\s"))] | length == 0' \
    ../rules/ecoconception.json >/dev/null \
    || fail "un motif utilise \\s au lieu de [[:space:]] : hors ERE POSIX"
true

# Deux préfixes pour l'hébergement donnaient deux règles numérotées 07.
jq -e '[.categories[].rules[].id | capture("^(?<p>[A-Z-]+)-(?<n>[0-9]+)$") | .p + "-" + .n] | (length == (unique | length))' \
    ../rules/ecoconception.json >/dev/null \
    || fail "identifiants de règles en doublon"
jq -e '[.categories[].rules[].id | select(startswith("ECO-HOST-"))] | length == 0 or (map(sub("ECO-HOST-";"") | tonumber) | min == 1)' \
    ../rules/ecoconception.json >/dev/null \
    || fail "ECO-HOST ne recommence pas à 01 : ses numéros chevauchent ceux d'ECO-HEB"
true

# Faux positifs PHP relevés en usage réel : un in_array sur un tableau littéral de
# deux valeurs, un json_decode(file_get_contents()) de configuration, un foreach
# sur le résultat d'un appel de méthode. Aucun ne relève de la règle visée.
cat > "$TMP/faux-positifs.php" <<'EOF'
<?php
$bloque = in_array((string) $org->statut, array('0', '1'), true);
$court = in_array($pays, ['France', 'Belgique']);
$config = json_decode(file_get_contents($chemin), true);
$corps = file_get_contents('php://input');
foreach ($wpdb->get_results($sql) as $ligne) { echo $ligne->id; }
EOF
OUT="$(bash eco-audit.sh "$TMP/faux-positifs.php")"
for id in ECO-PHP-02 ECO-PHP-04 ECO-PHP-05; do
    echo "$OUT" | grep -q "$id" && fail "faux positif $id sur du PHP sans le défaut visé"
done
true

# Les vrais cas restent signalés.
cat > "$TMP/vrais-cas.php" <<'EOF'
<?php
if (in_array($id, $tous_les_ids)) { $n++; }
$csv = file_get_contents($export);
foreach ($client->commandes as $commande) { echo $commande->produit->nom; }
EOF
OUT="$(bash eco-audit.sh "$TMP/vrais-cas.php")"
for id in ECO-PHP-02 ECO-PHP-04 ECO-PHP-05; do
    echo "$OUT" | grep -q "$id" || fail "$id n'est plus détecté sur un cas réel"
done

# --rules : vue compacte, une ligne par règle (impact, identifiant, titre,
# recommandation), par famille, par langage ou par nom de fichier. C'est ce que
# SKILL.md fait charger à la place des JSON bruts, qui portent en plus les
# motifs, les exemples et les notes destinés à l'audit : un fichier de langage
# pèse environ cinq fois sa vue compacte.
OUT="$(bash eco-audit.sh --rules backend)"
echo "$OUT" | grep -q '^\[High\] ECO-BACK-01 ' || fail "--rules backend omet ECO-BACK-01"
echo "$OUT" | grep -q 'ECO-FRONT-' && fail "--rules backend déborde sur une autre famille"
# Chaque ligne se termine par le critère RGESN de la règle, sans le renvoi de
# famille « N.x » : le modèle cite l'entrée sans ouvrir rgesn-2024.md.
echo "$OUT" | grep -q '^\[High\] ECO-BACK-01 .* \[RGESN 2\.6\]$' || fail "--rules backend n'affiche pas le critère RGESN de ECO-BACK-01"
echo "$OUT" | grep -q '[0-9]\.x' && fail "--rules affiche un renvoi de famille N.x"
N=$(echo "$OUT" | grep -c '^\[')
EXPECTED=$(jq '[.categories[] | select(.name == "7. Backend") | .rules[]] | length' ../rules/ecoconception.json)
[ "$N" -eq "$EXPECTED" ] || fail "--rules backend : $EXPECTED règles attendues, $N affichées"

# Le préfixe suffit, sans tenir compte de la casse : « ux » pour « 4. UX/UI ».
OUT="$(bash eco-audit.sh --rules UX)"
echo "$OUT" | grep -q 'ECO-UX-01' || fail "--rules UX ne trouve pas la famille UX/UI"

# Plusieurs noms à la fois, familles et langages mélangés.
OUT="$(bash eco-audit.sh --rules content python)"
echo "$OUT" | grep -q 'ECO-CONT-01' || fail "--rules content python omet la famille"
echo "$OUT" | grep -q 'ECO-PY-01' || fail "--rules content python omet le langage"

# Un nom de fichier est résolu par son extension, avec la même table que
# l'audit : un .tsx charge JavaScript et React.
OUT="$(bash eco-audit.sh --rules src/App.tsx)"
echo "$OUT" | grep -q 'ECO-JS-01' || fail "--rules <fichier.tsx> ne résout pas JavaScript"
echo "$OUT" | grep -q 'ECO-REACT-01' || fail "--rules <fichier.tsx> ne résout pas React"
echo "$OUT" | grep -q 'ECO-PY-' && fail "--rules <fichier.tsx> charge un langage sans rapport"
OUT="$(bash eco-audit.sh --rules notes.xyz)"
echo "$OUT" | grep -q 'No language rules for notes.xyz' || fail "--rules : extension sans langage non signalée"
# Un fichier sans extension n'est pas une famille mal orthographiée : Dockerfile
# est routé par son nom dans l'audit, build/Makefile est visiblement un chemin.
for f in Dockerfile build/Makefile; do
    OUT="$(bash eco-audit.sh --rules "$f")" || fail "--rules $f échoue au lieu de signaler l'absence de règles de langage"
    echo "$OUT" | grep -q "No language rules for $f" || fail "--rules $f : absence de règles de langage non signalée"
done
# « ux/ui » est le nom affiché de la famille, pas un chemin.
OUT="$(bash eco-audit.sh --rules ux/ui)"
echo "$OUT" | grep -q 'ECO-UX-01' || fail "--rules ux/ui pris pour un chemin de fichier"

OUT="$(bash eco-audit.sh --rules usage)"
echo "$OUT" | grep -q 'USAGE-BRIEF-03' || fail "--rules usage omet les pratiques d'usage"

# Sobriété des tokens : les 30 identifiants NR-TOK dans l'ordre, les priorités
# du référentiel INR, et le format du bilan que NR-TOK-030 rend obligatoire.
IDS=$(jq -r '[.categories[].rules[].id] | join(" ")' ../rules/tokens.json)
[ "$IDS" = "$(printf 'NR-TOK-%03d ' $(seq 1 30) | sed 's/ $//')" ] \
    || fail "tokens.json : identifiants NR-TOK-001 à 030 attendus dans l'ordre"
MANDATORY=$(jq -r '[.categories[].rules[] | select(.priority == "Mandatory") | .id[7:]] | join(" ")' ../rules/tokens.json)
[ "$MANDATORY" = "007 011 015 016 022 027 030" ] \
    || fail "tokens.json : règles obligatoires inattendues : $MANDATORY"
CONDITIONAL=$(jq -r '[.categories[].rules[] | select(.priority == "Conditional") | .id[7:]] | join(" ")' ../rules/tokens.json)
[ "$CONDITIONAL" = "023 024 025 026 028" ] \
    || fail "tokens.json : règles conditionnelles inattendues : $CONDITIONAL"
UNKNOWN=$(jq -r --slurpfile u ../rules/usage.json '([$u[0].categories[].rules[].id]) as $known
    | [.categories[].rules[].related[]? | select(. as $r | $known | index($r) | not)] | join(", ")' ../rules/tokens.json)
[ -z "$UNKNOWN" ] || fail "tokens.json : related cite des pratiques inexistantes : $UNKNOWN"
# Les pratiques fusionnées dans NR-TOK ne doivent pas revenir en doublon.
for id in USAGE-CTX-06 USAGE-CPU-01 USAGE-CPU-02; do
    jq -e --arg id "$id" '[.categories[].rules[].id] | index($id)' ../rules/usage.json >/dev/null \
        && fail "$id est revenue dans usage.json alors que NR-TOK la couvre"
done
true
OUT="$(bash eco-audit.sh --rules tokens)"
echo "$OUT" | grep -q '^\[Mandatory\] NR-TOK-030 ' || fail "--rules tokens omet NR-TOK-030 ou sa priorité"
echo "$OUT" | grep -q 'Never invent a metric' || fail "--rules tokens : l'interdiction d'inventer des métriques a disparu"
# NR-TOK-012 s'applique au référentiel lui-même : sa vue compacte reste sous
# 6 Ko, faute de quoi elle coûte plus qu'elle n'épargne.
[ "${#OUT}" -lt 6000 ] || fail "--rules tokens dépasse 6 Ko (${#OUT} caractères)"
echo "$OUT" | grep -q '^### Token sobriety' || fail "--rules tokens n'affiche pas le format du bilan de session"

# all : toutes les règles transverses et les pratiques d'usage et de sobriété des tokens, chacune une
# seule fois, sans champ vide ni motif d'audit.
OUT="$(bash eco-audit.sh --rules all)"
N=$(echo "$OUT" | grep -c '^\[')
EXPECTED=$(( $(jq '[.categories[].rules[]] | length' ../rules/ecoconception.json) + $(jq '[.categories[].rules[]] | length' ../rules/usage.json) + $(jq '[.categories[].rules[]] | length' ../rules/tokens.json) ))
[ "$N" -eq "$EXPECTED" ] || fail "--rules all : $EXPECTED règles attendues, $N affichées"
DUP=$(echo "$OUT" | grep '^\[' | awk '{print $2}' | sort | uniq -d | head -1)
[ -z "$DUP" ] || fail "--rules all affiche deux fois $DUP"
echo "$OUT" | grep -q 'null' && fail "--rules all affiche un champ vide (null)"
echo "$OUT" | grep -qF 'SELECT\s' && fail "--rules expose un motif d'audit"
RAW=$(cat ../rules/ecoconception.json ../rules/usage.json ../rules/tokens.json | wc -c)
[ $(( ${#OUT} * 4 )) -lt "$RAW" ] || fail "--rules all n'est plus au moins quatre fois plus léger que les JSON"

OUT="$(bash eco-audit.sh --rules)"
echo "$OUT" | grep -q 'frontend' || fail "--rules sans argument ne liste pas les familles"
echo "$OUT" | grep -q 'python' || fail "--rules sans argument ne liste pas les langages"
status=0
bash eco-audit.sh --rules inconnue >/dev/null 2>&1 || status=$?
[ "$status" -eq 1 ] || fail "--rules : nom inconnu, code 1 attendu, reçu $status"
# Un nom vide ne doit pas servir de préfixe universel.
status=0
OUT="$(bash eco-audit.sh --rules "" 2>/dev/null)" || status=$?
[ "$status" -eq 1 ] || fail "--rules \"\" : code 1 attendu, reçu $status"
[ -z "$OUT" ] || fail "--rules \"\" affiche des règles"

# SKILL.md doit renvoyer vers la vue compacte, pas vers les JSON bruts.
grep -q 'eco-audit.sh" --rules' ../SKILL.md || fail "SKILL.md ne renvoie pas vers --rules"
grep -qE 'cat "?\$SKILL_DIR/rules' ../SKILL.md && fail "SKILL.md demande de lire un JSON de règles en entier"
true

# Faux positifs relevés sur un thème WordPress.
# ECO-FRONT-05 : un return dont l'expression s'étend sur plusieurs lignes n'est
# pas suivi de code mort ; seul ce qui suit la fin de l'instruction peut l'être.
cat > "$TMP/return_multiligne.php" <<'EOF'
<?php
function liste($id)
{
    return $wpdb->get_results($wpdb->prepare(
        "SELECT id, nom FROM t WHERE id = %d",
        $id
    ));
}
function resultat()
{
    return array(
        'success' => true,
        'message' => 'ok',
    );
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_multiligne.php")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "faux positif : return multi-lignes pris pour du code mort"
cat > "$TMP/return_multiligne_mort.php" <<'EOF'
<?php
function f($id)
{
    return array(
        'id' => $id,
    );
    echo "jamais";
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_multiligne_mort.php")"
echo "$OUT" | grep -q 'ECO-FRONT-05' || fail "code mort après un return multi-lignes non détecté"

# ECO-BACK-10 : concaténer un nom de table (préfixe WordPress, constante) n'est
# pas concaténer une valeur ; la valeur, elle, reste signalée.
cat > "$TMP/table_concat.php" <<'EOF'
<?php
$rows = $wpdb->get_results($wpdb->prepare("SELECT id FROM " . $GLOBALS['table_organisation'] . " WHERE id = %d", $id));
$n = $wpdb->get_var("SELECT COUNT(id) FROM " . $wpdb->prefix . "organisation");
EOF
OUT="$(bash eco-audit.sh "$TMP/table_concat.php")"
echo "$OUT" | grep -q 'ECO-BACK-10' && fail "faux positif : nom de table concaténé signalé comme valeur"
cat > "$TMP/valeur_concat.php" <<'EOF'
<?php
$rows = $wpdb->get_results("SELECT id FROM t WHERE nom = " . $nom);
EOF
OUT="$(bash eco-audit.sh "$TMP/valeur_concat.php")"
echo "$OUT" | grep -q 'ECO-BACK-10' || fail "valeur concaténée dans une requête PHP non détectée"
true

# Générateurs de fichiers bureautiques (retour d'usage GPC-ONR) : un script qui
# lit des données, écrit une archive déjà compressée, embarque des PNG dans un
# classeur OOXML et publie aussi du CSV ne doit déclencher ni ECO-HEB-11, ni
# ECO-CONT-01, ni ECO-STRAT-03. Sans ces bonnes pratiques, les règles parlent.
cat > "$TMP/build_classeur.py" <<'EOF'
import csv, json, zipfile
ref = json.loads(open("data/referentiel.json").read())
lignes = list(csv.DictReader(open("data/liens.csv")))
with open("sortie.csv", "w") as f:
    csv.writer(f).writerows(lignes)
with zipfile.ZipFile("Template.xlsx", "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("xl/media/logo.png", open("logo.png", "rb").read())
EOF
OUT="$(bash eco-audit.sh "$TMP/build_classeur.py")"
echo "$OUT" | grep -q 'ECO-HEB-11' && fail "faux positif : lecture JSON/CSV ou archive ZIP_DEFLATED signalée sans compression"
echo "$OUT" | grep -q 'ECO-CONT-01' && fail "faux positif : PNG embarqué dans un classeur OOXML"
echo "$OUT" | grep -q 'ECO-STRAT-03' && fail "faux positif : xlsx produit à côté d'un CSV"
cat > "$TMP/export_brut.py" <<'EOF'
import json
Path("export.json").write_text(json.dumps(rows))
save("rapport.xlsx")
html = '<img src="photo.png">'
EOF
OUT="$(bash eco-audit.sh "$TMP/export_brut.py")"
echo "$OUT" | grep -q 'ECO-HEB-11' || fail "écriture JSON non compressée non détectée"
echo "$OUT" | grep -q 'ECO-CONT-01' || fail "image PNG hors classeur non détectée"
true

# Faux positifs relevés en administrant des serveurs (novembre 2026).
# ECO-FRONT-05 : un return qui se poursuit par une ligne commençant par un
# opérateur fait partie de la même expression.
cat > "$TMP/return_operateur.php" <<'EOF'
<?php
function accepte($m, $id)
{
    return $m->hasTo('a@example.org')
        && $m->id === $id;
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_operateur.php")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "faux positif : ligne de suite d'un return (&&) prise pour du code mort"
cat > "$TMP/return_operateur_mort.php" <<'EOF'
<?php
function f($a, $b)
{
    return $a
        && $b;
    echo "jamais";
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_operateur_mort.php")"
echo "$OUT" | grep -q 'ECO-FRONT-05' || fail "code mort après un return sur deux lignes non détecté"

# ECO-SH-04 : un sleep isolé n'est pas une boucle d'attente ; dans une boucle, si.
cat > "$TMP/sleep_isole.sh" <<'EOF'
#!/bin/bash
systemctl restart exim4
sleep 8
tail -n 20 /var/log/exim4/mainlog
EOF
OUT="$(bash eco-audit.sh "$TMP/sleep_isole.sh")"
echo "$OUT" | grep -q 'ECO-SH-04' && fail "faux positif : sleep isolé signalé comme boucle d'attente"
cat > "$TMP/sleep_boucle_ligne.sh" <<'EOF'
#!/bin/bash
until curl -sf http://localhost/ ; do sleep 5; done
EOF
OUT="$(bash eco-audit.sh "$TMP/sleep_boucle_ligne.sh")"
echo "$OUT" | grep -q 'ECO-SH-04' || fail "boucle d'attente sur une ligne non détectée"

# ECO-HEB-05 : une substitution sed qui remplace TLS 1.0/1.1 par 1.2/1.3 corrige
# la configuration ; la configuration obsolète, elle, reste signalée.
cat > "$TMP/tls_correction.sh" <<'EOF'
#!/bin/bash
sed -i -E 's/^(\s*)ssl_protocols TLSv1 TLSv1\.1 TLSv1\.2 TLSv1\.3;/\1ssl_protocols TLSv1.2 TLSv1.3;/' /etc/nginx/nginx.conf
EOF
OUT="$(bash eco-audit.sh "$TMP/tls_correction.sh")"
echo "$OUT" | grep -q 'ECO-HEB-05' && fail "faux positif : sed qui retire TLS 1.0/1.1 signalé comme protocole obsolète"
printf 'ssl_protocols TLSv1 TLSv1.1 TLSv1.2 TLSv1.3;\n' > "$TMP/tls_obsolete.conf"
OUT="$(bash eco-audit.sh "$TMP/tls_obsolete.conf")"
echo "$OUT" | grep -q 'ECO-HEB-05' || fail "configuration TLS 1.0/1.1 non détectée"
true

# Faux positifs relevés sur une app macOS en Swift (purge-app, novembre 2026).
# ECO-FRONT-05 : un return qui ouvre une closure (`return x.map { y in`), une
# chaîne d'appels qui en ouvre une (`.filter { ... in`) ou un `#else` ne
# laissent aucun code mort derrière eux. Le code après la fin de l'instruction,
# lui, reste signalé.
cat > "$TMP/return_closure.swift" <<'EOF'
func roots(_ groups: [Group], byID: [String: App]) -> [Root] {
    return groups.compactMap { group in
        guard let id = group.id, let app = byID[id] else { return nil }
        let root = Root(app: app)
        return root
    }
}
func shims(_ names: [String], bin: URL) -> [URL] {
    return names
        .filter { name in
            let lower = name.lowercased()
            return !lower.hasPrefix(".")
        }
        .map { bin.appendingPathComponent($0) }
}
func waitForHelper() async -> Status {
    return await withCheckedContinuation { (continuation: CheckedContinuation<Status, Never>) in
        let box = ResumeOnce(continuation)
        box.resume(.ready)
    }
}
func isRunning(_ id: String) -> Bool {
    #if os(macOS)
    return NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == id }
    #else
    return false
    #endif
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_closure.swift")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "faux positif : closure ouverte par un return, ou #else, pris pour du code mort"
cat > "$TMP/return_closure_mort.swift" <<'EOF'
func f(_ xs: [Int]) -> [Int] {
    return xs.map { x in
        x * 2
    }
    print("jamais")
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_closure_mort.swift")"
echo "$OUT" | grep -q 'ECO-FRONT-05' || fail "code mort après un return qui ouvre une closure non détecté"
true

# Même app : chaîne multiligne `"""`, closure refermée sur la ligne du return
# puis suite par `||`, `@unknown default:` et suite par `==`.
cat > "$TMP/return_swift_divers.swift" <<'EOF'
func message(_ n: Int) -> String {
    if n == 0 {
        return String(localized: """
        Nothing matched your safe settings right now.
        """)
    }
    return String(localized: "Moved \(n) items")
}
var visible: Bool {
    return devices.contains { filter.matches($0) }
        || !running.isEmpty
        || last.contains { filter.matches($0) }
}
func hasLoginItem(_ status: Status) -> Bool {
    switch status {
    case .enabled: return true
    case .notFound: return false
    @unknown default: return false
    }
}
func isLoginLaunch(_ event: Event) -> Bool {
    return event.code
        == launchedAsLoginItem
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_swift_divers.swift")"
echo "$OUT" | grep -q 'ECO-FRONT-05' && fail "faux positif : chaîne \"\"\", suite par ||/==, ou @unknown default pris pour du code mort"
cat > "$TMP/return_triple_mort.swift" <<'EOF'
func f() -> String {
    return """
    texte
    """
    print("jamais")
}
EOF
OUT="$(bash eco-audit.sh "$TMP/return_triple_mort.swift")"
echo "$OUT" | grep -q 'ECO-FRONT-05' || fail "code mort après un return de chaîne multiligne non détecté"
true

# Règles Swift (ECO-SW-04 à ECO-SW-15) : chaque règle parle sur la forme
# fautive et se tait sur la bonne pratique.
cat > "$TMP/swift_fautif.swift" <<'EOF'
let feed = try Data(contentsOf: URL(string: "https://api.example.org/feed")!)
manager.desiredAccuracy = kCLLocationAccuracyBest
manager.allowsBackgroundLocationUpdates = true
let t = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in check() }
UIApplication.shared.isIdleTimerDisabled = true
let request = BGProcessingTaskRequest(identifier: "org.example.index")
let config = URLSessionConfiguration.default
let photo = UIImage(data: bytes)
@ObservedObject var model = FeedModel()
let fetch = NSFetchRequest<Item>(entityName: "Item")
UserDefaults.standard.synchronize()
EOF
OUT="$(bash eco-audit.sh "$TMP/swift_fautif.swift")"
for id in 04 06 07 08 09 10 11 12 13 14 15; do
    echo "$OUT" | grep -q "ECO-SW-$id" || fail "Swift : ECO-SW-$id non détectée sur la forme fautive"
done
cat > "$TMP/swift_sobre.swift" <<'EOF'
let settings = try Data(contentsOf: settingsFileURL)
let (feed, _) = try await session.data(from: feedURL)
manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
manager.allowsBackgroundLocationUpdates = true
manager.pausesLocationUpdatesAutomatically = true
let t = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in check() }
t.tolerance = 2
t.invalidate()
UIApplication.shared.isIdleTimerDisabled = true
UIApplication.shared.isIdleTimerDisabled = false
let request = BGProcessingTaskRequest(identifier: "org.example.index")
request.requiresExternalPower = true
let config = URLSessionConfiguration.default
config.allowsConstrainedNetworkAccess = false
let photo = UIImage(data: bytes)
let thumb = photo?.preparingThumbnail(of: size)
@StateObject private var model = FeedModel()
@ObservedObject var shared: FeedModel
let fetch = NSFetchRequest<Item>(entityName: "Item")
fetch.fetchBatchSize = 50
EOF
OUT="$(bash eco-audit.sh "$TMP/swift_sobre.swift")"
for id in 02 04 06 07 08 09 10 11 12 13 14 15; do
    echo "$OUT" | grep -q "ECO-SW-$id" && fail "Swift : faux positif ECO-SW-$id sur la bonne pratique"
done
true

# ECO-CONT-01 : en Swift, `.png` est souvent un format passé à une API
# (representation(using: .png), UTType.png, pngData()), pas un fichier image.
cat > "$TMP/format_png.swift" <<'EOF'
let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
let type = UTType.png
let bytes = image.pngData()
let jpeg = image.jpegData(compressionQuality: 0.8)
EOF
OUT="$(bash eco-audit.sh "$TMP/format_png.swift")"
echo "$OUT" | grep -q 'ECO-CONT-01' && fail "faux positif : format d'image Swift pris pour un fichier image"
printf 'let hero = NSImage(named: "hero.png")\n' > "$TMP/fichier_png.swift"
OUT="$(bash eco-audit.sh "$TMP/fichier_png.swift")"
echo "$OUT" | grep -q 'ECO-CONT-01' || fail "fichier PNG référencé en Swift non détecté"
true

# ECO-HEB-11 : lire un CSV n'est pas en écrire un.
printf 'data = open("big.csv").read()\n' > "$TMP/lecture_csv.py"
OUT="$(bash eco-audit.sh "$TMP/lecture_csv.py")"
echo "$OUT" | grep -q 'ECO-HEB-11' && fail "faux positif : ECO-HEB-11 sur une lecture de CSV (open sans mode)"
printf 'df.to_csv("out.csv")\n' > "$TMP/ecriture_csv.py"
OUT="$(bash eco-audit.sh "$TMP/ecriture_csv.py")"
echo "$OUT" | grep -q 'ECO-HEB-11' || fail "écriture de CSV sans compression non détectée (ECO-HEB-11)"

# ECO-PY-07 : concaténation dans le corps d'une boucle, variable chaîne ou
# partie droite chaîne ; silence hors boucle et sur un compteur numérique.
cat > "$TMP/concat.py" <<'EOF'
out = ""
total = 0
msg = "a"
msg += " b"
for c in commandes[1:3]:
    out += c.client.nom
    total += c.montant
EOF
OUT="$(bash eco-audit.sh "$TMP/concat.py")"
echo "$OUT" | grep -q "concat.py:6\$" || fail "concaténation d'une variable chaîne en boucle non détectée (ECO-PY-07, ligne 6)"
echo "$OUT" | grep -qE '^  Line +: (4|7):' && fail "faux positif ECO-PY-07 hors boucle ou sur un compteur"

# ECO-PY-10 : silence quand le fichier crée une Session.
printf 'import requests\ns = requests.Session()\nfor u in urls:\n    requests.get(u, timeout=5)\n' > "$TMP/session.py"
OUT="$(bash eco-audit.sh "$TMP/session.py")"
echo "$OUT" | grep -q 'ECO-PY-10' && fail "faux positif ECO-PY-10 : le fichier crée une Session"
printf 'import requests\nrequests.get(u, timeout=5)\n' > "$TMP/sans_session.py"
OUT="$(bash eco-audit.sh "$TMP/sans_session.py")"
echo "$OUT" | grep -q 'ECO-PY-10' || fail "appel requests sans Session non détecté (ECO-PY-10)"
true

# --compact : une ligne par résultat, avec fichier:ligne et recommandation,
# sans les blocs détaillés.
printf '%s\n' '-- note' 'SELECT * FROM users;' > "$TMP/compact.sql"
OUT="$(bash eco-audit.sh --compact "$TMP/compact.sql")"
echo "$OUT" | grep -qE "^\[High\] ECO-BACK-01 .* — $TMP/compact.sql:2 — " \
    || fail "--compact n'affiche pas la ligne [impact] ID titre — fichier:ligne — recommandation"
echo "$OUT" | grep -q 'Recommendation :' && fail "--compact affiche encore le bloc détaillé"
OUT="$(bash eco-audit.sh --compact 2>&1)" && fail "--compact sans fichier réussit"
true

# Mode économe : --rules tokens annonce le bilan NR-TOK-030 coupé.
OUT="$(GREEN_CLAUDE_LEAN=report bash eco-audit.sh --rules tokens)"
echo "$OUT" | grep -q 'Off: GREEN_CLAUDE_LEAN disables it' || fail "--rules tokens n'annonce pas le bilan coupé"
echo "$OUT" | grep -q '^- Measures:' && fail "--rules tokens affiche encore le format du bilan en mode économe"
OUT="$(GREEN_CLAUDE_LEAN=brief bash eco-audit.sh --rules tokens)"
echo "$OUT" | grep -q '^- Measures:' || fail "le bilan disparaît alors que report n'est pas coupé"
true

# #83 : l'audit va jusqu'au bout quand une règle renvoie plus que le tampon
# d'un pipe. `head -5` fermait le pipe pendant qu'`echo` écrivait encore ;
# pipefail et set -e arrêtaient alors le script après cinq lignes.
for i in $(seq 1 6000); do
    printf 'for (const a of l%s) {\n  for (const b of a.items) {\n    t += b;\n  }\n}\n' "$i"
done > "$TMP/many-nested.js"
OUT="$(bash eco-audit.sh "$TMP/many-nested.js" 2>&1)" || fail "audit arrêté sur une règle à longue sortie (#83)"
echo "$OUT" | grep -q 'Broken pipe' && fail "écriture coupée sur une règle à longue sortie (#83)"
[ "$(echo "$OUT" | grep -c '^  Line  ')" -eq 5 ] || fail "le rapport n'affiche pas exactement cinq lignes Line (#83)"
echo "$OUT" | grep -q 'Recommendation :' || fail "le rapport s'arrête avant la recommandation (#83)"
true

# ECO-HEB-02 : compression activée, mais types essentiels oubliés.
printf 'AddOutputFilterByType DEFLATE image/svg+xml application/json\n' > "$TMP/.htaccess"
OUT="$(bash eco-audit.sh "$TMP/.htaccess")"
echo "$OUT" | grep -q 'not for: HTML, CSS, JavaScript' || fail "compression Apache incomplète non détectée (ECO-HEB-02)"
printf 'AddOutputFilterByType DEFLATE image/svg+xml\nAddOutputFilterByType DEFLATE text/html text/css \\\n  application/javascript\n' > "$TMP/.htaccess"
OUT="$(bash eco-audit.sh "$TMP/.htaccess")"
echo "$OUT" | grep -q 'ECO-HEB-02' && fail "faux positif ECO-HEB-02 : tous les types sont là"
printf '# AddOutputFilterByType DEFLATE image/svg+xml\nOptions -Indexes\n' > "$TMP/.htaccess"
OUT="$(bash eco-audit.sh "$TMP/.htaccess")"
echo "$OUT" | grep -q 'ECO-HEB-02' && fail "faux positif ECO-HEB-02 : aucune directive active"
printf 'gzip on;\n' > "$TMP/nginx.conf"
OUT="$(bash eco-audit.sh "$TMP/nginx.conf")"
echo "$OUT" | grep -q 'not for: CSS, JavaScript' || fail "gzip nginx sans gzip_types non détecté"
printf 'gzip on;\ngzip_types text/css\n  application/javascript;\n' > "$TMP/nginx.conf"
OUT="$(bash eco-audit.sh "$TMP/nginx.conf")"
echo "$OUT" | grep -q 'ECO-HEB-02' && fail "faux positif ECO-HEB-02 : gzip_types complet"
true

# ECO-UX-17 : champs sans étiquette, dans du PHP comme dans du HTML.
cat > "$TMP/form.php" <<'EOF'
<label><?php _e("Langue") ?></label>
<select name='l' id='langue'><option>fr</option></select>
<label for="ok"><?php if ($a > 1) echo "x" ?></label> <input type="text"
  id="ok">
<label>Nom <input name="nom"></label>
<input type="hidden" name="h"> <input type="submit">
<input id="q" aria-label="Recherche"> <input id="<?php echo $id ?>">
<!-- <input id="commente"> -->
<script>var s = '<input id="js">';</script>
EOF
OUT="$(bash eco-audit.sh "$TMP/form.php")"
echo "$OUT" | grep -q 'Line           : 2:<select id="langue"> has no label' || fail "champ sans étiquette non détecté (ECO-UX-17)"
[ "$(echo "$OUT" | grep -c 'has no label')" -eq 1 ] || fail "faux positif ECO-UX-17"

# ECO-UX-04 : cadre d'un autre site chargé avec la page, y compris dans un gabarit JS.
printf '%s\n' 'const html = `<iframe id="carte" loading="lazy" src="https://tiers.example/carte?v=${n}"></iframe>`;' > "$TMP/cadre.ts"
OUT="$(bash eco-audit.sh "$TMP/cadre.ts")"
echo "$OUT" | grep -q 'ECO-UX-04' || fail "cadre tiers non détecté (ECO-UX-04)"
echo "$OUT" | grep -q 'Only a click' || fail "note ECO-UX-04 absente"
printf '%s\n' '<iframe src="/carte" data-src="https://tiers.example/"></iframe>' > "$TMP/cadre.html"
OUT="$(bash eco-audit.sh "$TMP/cadre.html")"
echo "$OUT" | grep -q 'ECO-UX-04' && fail "faux positif ECO-UX-04 : cadre du site"

# ECO-CONT-03 : police d'icônes complète.
printf "<?php\nwp_enqueue_style('dashicons');\n" > "$TMP/icones.php"
OUT="$(bash eco-audit.sh "$TMP/icones.php")"
echo "$OUT" | grep -q 'ECO-CONT-03' || fail "police d'icônes complète non détectée"
printf "<?php\nwp_enqueue_style('charte-icones', \$u);\n" > "$TMP/icones.php"
OUT="$(bash eco-audit.sh "$TMP/icones.php")"
echo "$OUT" | grep -q 'ECO-CONT-03' && fail "faux positif ECO-CONT-03 : sous-ensemble du thème"
true

echo "OK - suite complete"

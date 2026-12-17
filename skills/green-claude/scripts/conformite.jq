# Évaluation de la conformité RGESN : statut de chaque règle et de chaque
# critère, taux de conformité et verdict.
#
# Invocation :
#   jq -n -f conformite.jq \
#      --slurpfile regles R --slurpfile criteres C --slurpfile contexte X \
#      --slurpfile findings F --slurpfile decl D \
#      --argjson seuil 60 --argjson frameworks_regles '["angular","react","solid"]'
#
#   R : sortie de regles_json (conformite-lib.sh)
#   C : sortie de criteres_json
#   X : sortie de contexte_json
#   F : [{etat:"defaut"|"decision"|"ignore", id, fichier, ligne, detail}]
#   D : contenu de .green-claude/conformite.json, ou {}
#   frameworks_regles : $FRAMEWORK_RULES de conformite-lib.sh, en tableau JSON
#
# Résultat : {seuil, fichiers, taux, verdict, compte, familles, criteres,
#   exemptions, sources}. taux est arrondi à une décimale ; verdict compare le
#   taux exact au seuil.
#
# Une déclaration dont le statut est "" compte comme absente.

def arrondi: (. * 10 | round) / 10;

def nums_rgesn: [(.rgesn_ref // "") | tostring | scan("[0-9]\\.[0-9]+")] | unique;

# Taux exact, non arrondi : le verdict le compare au seuil (59.95 reste sous 60).
def taux_brut($conformes; $evalues):
  if $evalues == 0 then null else $conformes / $evalues * 100 end;

($regles[0]) as $R
| ($criteres[0]) as $C
| ($contexte[0]) as $X
| ($findings[0]) as $F
| (($decl[0].criteres) // {}) as $D
| ($R | map(.id)) as $ids

# Statut et preuves de chaque règle.
| ($R | map(
    . as $r
    | ($F | map(select(.id == $r.id))) as $fr
    | ($fr | map(select(.etat == "defaut"))) as $defauts
    | (($r.extensions // []) | length > 0) as $a_ext
    | {id, titre: .title, gr491: .gr491_famille, sources,
       criteres: nums_rgesn,
       preuves: ($defauts | map({fichier, ligne})),
       cible: $a_ext,
       nb_fichiers: (if $a_ext
                     then ($r.extensions | map($X.extensions[.] // 0) | add)
                     else $X.nb_fichiers end),
       statut: (
         if ($defauts | length) > 0 then "non_conforme"
         elif ($a_ext and ($r.extensions | map($X.extensions[.] // 0) | add) == 0)
              or (($r.langage != null) and ($frameworks_regles | any(. == $r.langage))
                  and ($X.frameworks | any(. == $r.langage) | not))
           then "non_applicable"
         elif ($fr | length) > 0 then "exemptee"
         elif $r.detectable then "conforme_audit"
         else "sans_preuve" end)}
  )) as $regles_eval

# Statut de chaque critère.
| ($C | map(
    . as $c
    | ($regles_eval | map(select(.criteres | any(. == $c.num)))) as $liees
    | ($liees | map(.statut)) as $st
    | ($D[$c.num] // null
       | if . == null or (.statut // "") == "" then null else del(.question) end) as $dec
    | ($st | any(. == "non_conforme")) as $defaut
    | ($st | map(select(. != "non_applicable" and . != "exemptee"))) as $retenus
    | {num, famille, question,
       statut: (
         if ($dec.statut == "non_applicable") and ($defaut | not) then "non_applicable_declare"
         elif $defaut or $dec.statut == "non_conforme" then "non_conforme"
         elif $dec.statut == "conforme" then "conforme_declare"
         elif ($retenus | length) > 0 and ($retenus | all(. == "conforme_audit"))
           then "conforme_audit"
         # Aucune règle en défaut, une partie vérifiée par l'audit, le reste non
         # détectable : compte comme conforme.
         elif ($retenus | any(. == "conforme_audit")) and ($retenus | any(. == "sans_preuve"))
           then "conforme_audit_partiel"
         elif ($st | length) > 0 and ($st | all(. == "non_applicable" or . == "exemptee"))
           then "non_applicable_audit"
         else "non_evalue" end),
       declaration: $dec,
       conflit: ($defaut and ($dec.statut == "conforme" or $dec.statut == "non_applicable")),
       regles: ($liees | map({id, titre, gr491, statut, preuves, nb_fichiers, cible}))}
  )) as $crit

| def compter($statuts): [$crit[] | select(.statut as $s | $statuts | any(. == $s))] | length;
  def bilan($liste):
    ($liste | map(select(.statut == "conforme_audit" or .statut == "conforme_audit_partiel" or .statut == "conforme_declare")) | length) as $ok
    | ($liste | map(select(.statut == "non_conforme" or .statut == "non_evalue")) | length) as $ko
    | taux_brut($ok; $ok + $ko) as $brut
    | {conformes: $ok, evalues: ($ok + $ko), brut: $brut,
       taux: (if $brut == null then null else ($brut | arrondi) end)};

  bilan($crit) as $global
| {seuil: $seuil,
   fichiers: $X.nb_fichiers,
   taux: $global.taux,
   verdict: (if $global.brut != null and $global.brut >= $seuil then "conforme" else "non_conforme" end),
   compte: {conforme_audit: compter(["conforme_audit"]),
            conforme_audit_partiel: compter(["conforme_audit_partiel"]),
            conforme_declare: compter(["conforme_declare"]),
            non_conforme: compter(["non_conforme"]),
            non_evalue: compter(["non_evalue"]),
            non_applicable: compter(["non_applicable_declare", "non_applicable_audit"])},
   familles: ($crit | group_by(.famille | tonumber)
              | map({famille: .[0].famille} + (bilan(.) | {taux, conformes, evalues}))),
   criteres: $crit,
   exemptions: ($F | map(
       . as $f
       | select((.etat == "decision" or .etat == "ignore") and ($ids | any(. == $f.id)))
       | {id, fichier, ligne, origine: .etat, detail,
          criteres: ($regles_eval | map(select(.id == $f.id)) | .[0].criteres
                     | map(select(. as $n | $C | any(.num == $n))))})),
   sources: ($regles_eval | map(select(.statut != "non_applicable") | .sources[]?) | unique)}

# Certificat de conformité à l'écoconception (Markdown), à partir du résultat
# de conformite.jq.
#
# Invocation :
#   jq -r -f conformite-certificat.jq \
#      --arg depot NOM --arg commit SHA --arg sale oui|non --arg date AAAA-MM-JJ \
#      --arg version_gc V --arg version_regles V --arg perimetre TEXTE resultat.json
#
# Sections, dans l'ordre de la spec : en-tête, référentiels cités, nature du
# certificat, méthode d'évaluation, synthèse, détail par critère, conflits,
# exemptions et exclusions.

def cellule: tostring | gsub("[\r\n]+"; " ") | gsub("\\|"; "\\|");
def pct: if . == null then "non calculable" else "\(.) %" end;
def verdict_txt: if . == "conforme" then "conforme" else "non conforme" end;
def liste: if length == 0 then "aucun" else join(", ") end;

def nom_famille:
  {"1": "Stratégie", "2": "Spécifications", "3": "Architecture", "4": "UX/UI",
   "5": "Contenus", "6": "Frontend", "7": "Backend", "8": "Hébergement",
   "9": "Algorithmie"}[.] // "Famille \(.)";

def statut_critere:
  {conforme_audit: "Conforme (audit)", conforme_audit_partiel: "Conforme (audit partiel)",
   conforme_declare: "Conforme (déclaré)",
   non_conforme: "Non conforme", non_evalue: "Non évalué",
   non_applicable_declare: "Non applicable (déclaré)",
   non_applicable_audit: "Non applicable (audit)"}[.] // .;

def statut_regle:
  {non_conforme: "Non conforme (audit)", conforme_audit: "Conforme (audit)",
   exemptee: "Exemptée", non_applicable: "Non applicable", sans_preuve: "Sans preuve"}[.] // .;

def statut_declare:
  {conforme: "conforme", non_conforme: "non conforme", non_applicable: "non applicable"}[.] // .;

# Référentiels connus : nom, version et éditeur à partir de l'URL de metadata.sources.
# Green Codex, l'édition Codex de Green Claude, n'est pas un référentiel : son
# dépôt figure dans metadata.sources pour la provenance des règles, pas ici.
def GREEN_CODEX_URL: "https://github.com/Institut-du-Numerique-Responsable/green-codex";
def RGESN_URL: "https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/";
def referentiel:
  {(RGESN_URL): "RGESN, Référentiel général d'écoconception de services numériques (Arcep, Arcom, ADEME, DINUM, CNIL, Inria)",
   "https://gr491.isit-europe.org/": "GR491, Guide de référence de conception responsable de services numériques (ISIT)",
   "https://greensoftware.foundation/": "Green Software Foundation",
   "https://developer.apple.com/library/archive/documentation/Performance/Conceptual/EnergyGuide-iOS/": "Energy Efficiency Guide for iOS Apps (Apple), pour Swift"}[.]
  // "Source citée par les règles";
def version_ref: if . == RGESN_URL then "2024" else "non précisée par les règles" end;

def preuve_regle:
  if .statut == "non_conforme" then
    (.preuves | map("`\(.fichier):\(.ligne)`" | cellule)) as $p
    | ($p[:10] | join(", "))
      + (if ($p | length) > 10 then " et \(($p | length) - 10) autre(s)" else "" end)
  elif .statut == "conforme_audit" then
    if .cible then "aucun motif de défaut détecté sur \(.nb_fichiers) fichier(s)"
    else "aucun motif de défaut détecté ; règle sans langage cible, appliquée \(if .nb_fichiers == 1 then "au seul fichier analysé" else "aux \(.nb_fichiers) fichiers analysés" end)" end
  elif .statut == "exemptee" then "défauts exemptés, voir Exemptions"
  elif .statut == "sans_preuve" then "règle non détectable par l'audit"
  else "" end;

def critere_detail:
  (.regles | map(select(.statut != "non_applicable"))) as $app
  | (.regles | map(select(.statut == "non_applicable") | "`\(.id)`")) as $na
  | ["#### \(.num) : \(.statut | statut_critere)", "", "\(.question)", ""]
  + (if .declaration == null then [] else
      ["Déclaration de l'équipe : \(.declaration.statut | statut_declare). Justification : \(.declaration.justification | cellule)"
       + (if (.declaration.preuve // "") != "" then ". Preuve : \(.declaration.preuve | cellule)" else "" end)
       + (if .conflit then ". L'audit contredit cette déclaration : le critère reste non conforme." else "." end), ""] end)
  + (if (.regles | length) == 0 then ["Aucune règle Green Claude ne couvre ce critère.", ""] else [] end)
  + (if ($app | length) == 0 then [] else
      ["| Règle | Titre | Famille GR491 | Statut | Preuve |", "|---|---|---|---|---|"]
      + ($app | map("| `\(.id)` | \(.titre | cellule) | \(.gr491 // "" | cellule) | \(.statut | statut_regle) | \(preuve_regle) |"))
      + [""] end)
  + (if ($na | length) == 0 then [] else
      ["\($na | length) règle(s) non applicable(s) à ce dépôt (langage ou framework absent) : \($na | join(", ")).", ""] end)
  + (if .statut == "conforme_audit_partiel" then
      ["Règles non vérifiées par l'audit : \($app | map(select(.statut == "sans_preuve") | "`\(.id)`") | join(", ")).", ""] else [] end)
  + (if (.regles | any(.statut == "exemptee"))
        and (.statut == "conforme_audit" or .statut == "conforme_audit_partiel" or .statut == "non_applicable_audit")
     then ["Ce statut ignore des règles que l'équipe a exemptées (voir Exemptions).", ""] else [] end);

. as $r
| ($r.compte.conforme_audit + $r.compte.conforme_audit_partiel + $r.compte.conforme_declare) as $conformes
| ($conformes + $r.compte.non_conforme + $r.compte.non_evalue) as $evalues
| ($r.criteres | map({key: .num, value: .statut}) | from_entries) as $statut_de
| ([$r.criteres[].regles[] | {key: .id, value: .statut}] | from_entries) as $regle_statut
| ([RGESN_URL] + ($r.sources | map(select(. != RGESN_URL and . != GREEN_CODEX_URL)))) as $sources

| [
  "# Certificat de conformité à l'écoconception, délivré par Green Claude",
  "",
  "> **Rappel : Green Claude situe ici le niveau de maturité en écoconception du service, au regard de ses règles. Ce document ne vaut ni audit ni certificat RGESN ; il peut nourrir une démarche RGESN.**",
  "",
  "| Élément | Valeur |",
  "|---|---|",
  "| Dépôt | \($depot | cellule) |",
  "| Commit | \(if $commit == "" then "aucun : le dossier n'a pas de commit Git, le résultat ne se rattache à aucun commit" else "`\($commit[:7])` (\($commit))" end) |",
  "| Date | \($date) |",
  "| Version de Green Claude | \($version_gc | cellule) |",
  "| Version des règles | \($version_regles | cellule) |",
  "| Référentiel d'évaluation | RGESN 2024 (\($r.criteres | length) critères) |",
  "| Périmètre évalué | \($perimetre | cellule) |",
  "| Fichiers analysés | \($r.fichiers) |",
  "| Seuil | \($r.seuil) % |",
  "| Taux de conformité au regard de Green Claude | \($r.taux | pct) |",
  "",
  "**Verdict : \($r.verdict | verdict_txt)** au seuil de \($r.seuil) %, au regard de Green Claude (évaluation de maturité, voir Nature du certificat)."
  ]
+ (if $r.taux == null then
    ["", "Tous les critères sont non applicables. Green Claude n'a aucun critère à compter : il ne calcule pas de taux et rend un verdict non conforme."]
  else [] end)
+ (if $sale == "oui" then
    ["", "> **Avertissement.** Le dépôt contenait des modifications non commitées : ce certificat ne correspond pas exactement au commit cité."]
  else [] end)

+ ["", "## Référentiels cités", ""]
+ ($sources | map("- \(referentiel) ; version : \(version_ref) ; <\(.)>"))
+ ["",
   "Dans le détail, chaque règle cite son critère RGESN (`rgesn_ref`) et sa famille GR491 (`gr491_famille`). Green Claude fournit les règles (version \($version_regles | cellule)). Le texte des critères reprend le RGESN 2024.",
   "",
   "### Démarches voisines, non évaluées ici",
   "",
   "Cette évaluation peut nourrir les démarches suivantes. Green Claude n'en vérifie pas les exigences, et le taux n'en tient pas compte.",
   "",
   "- RGAA, accessibilité (DINUM) ; version 4.1.2 en vigueur, version 5 en bêta au 17 décembre 2026 ; <https://accessibilite.numerique.gouv.fr/>",
   "- RIA31, Référentiel IA éthique et responsable (INR) ; <https://ref-ia.isit-europe.org/>",
   "- Charte Numérique Responsable (INR) ; <https://charter.isit-europe.org/charte-numerique-responsable/>",
   "- Charte IA Responsable (INR) ; <https://charter.isit-europe.org/charte-ia/>",
   "- Opquast, Assurance qualité numérique ; <https://checklists.opquast.com/fr/qualite-numerique/>"]

+ ["", "## Nature du certificat", "",
   "Nature : évaluation outillée du niveau de maturité en écoconception, reproductible sur le commit cité. Elle ne vaut ni audit, ni certificat RGESN, ni label, et n'engage ni l'INR ni les auteurs des référentiels. Elle peut nourrir une démarche RGESN.",
   "",
   "Vous obtenez le même résultat en relançant `eco-conformite.sh` sur ce commit, avec la même version de Green Claude et les mêmes fichiers `.green-claude/` (`conformite.json`, `decisions.md`, `ignore`). L'équipe répond de ses déclarations."]

+ ["", "## Méthode d'évaluation", "",
   "- Green Claude rattache chacune de ses règles d'écoconception à un ou plusieurs critères du RGESN 2024, puis lance son audit statique (`eco-audit.sh`) sur les fichiers du dépôt.",
   "- « Conforme (audit) » : l'audit n'a trouvé aucun motif de défaut connu dans les règles liées au critère. Ce statut ne prouve pas que l'équipe applique la bonne pratique.",
   "- « Conforme (audit partiel) » : l'audit n'a trouvé aucun défaut dans les règles liées qu'il vérifie. Les autres règles liées ne sont pas vérifiables dans le code, et le certificat les liste. Le critère compte comme conforme. Ce statut ne prouve pas que l'équipe applique la bonne pratique.",
   "- « Non conforme » : au moins une règle liée présente un défaut (`fichier:ligne`), ou l'équipe déclare le critère non conforme.",
   "- Green Claude range les constats d'efficacité du code sous le critère 2.6 (revue de conception et de code incluant la réduction des impacts) : le RGESN 2024 n'a pas de critère dédié à ces constats. Un seul de ces défauts rend le critère 2.6 non conforme.",
   "- « Non évalué » : aucune règle liée n'est vérifiable dans le code, ou aucune règle ne couvre le critère, et l'équipe ne l'a pas déclaré. Un critère non évalué compte comme non conforme.",
   "- L'équipe déclare des critères dans `.green-claude/conformite.json`, avec une justification, et une preuve pour « conforme ». Ces déclarations engagent l'équipe ; Green Claude ne les vérifie pas. Un défaut trouvé par l'audit l'emporte sur toute déclaration : le critère reste non conforme et la section Conflits le signale.",
   "- Taux = critères conformes / (conformes + non conformes + non évalués) × 100, sur les critères RGESN, sans pondération. Green Claude retire du calcul les critères non applicables. Il arrondit le taux affiché à une décimale et compare le taux exact au seuil pour rendre le verdict.",
   "- L'équipe peut exempter un défaut (`.green-claude/decisions.md` en ACCEPTED, ou `.green-claude/ignore`). Green Claude retire ce défaut du calcul et le liste dans la section Exemptions.",
   "- Le taux ne mesure ni énergie ni carbone : il compte les critères sans défaut détecté ou déclarés conformes.",
   "- Green Claude exclut les règles d'usage de l'IA et de consommation de tokens (`usage.json`, `tokens.json`) : elles visent la session de travail, et ce certificat porte sur le code livré."]

+ ["", "## Synthèse", "",
   "Taux global : \($r.taux | pct), soit \($conformes) critère(s) conforme(s) sur \($evalues) pris en compte dans le taux (dont \($r.compte.non_evalue) non évalué(s), comptés non conformes).",
   "",
   "| Statut | Critères |", "|---|---|",
   "| Conformes (audit) | \($r.compte.conforme_audit) |",
   "| Conformes (audit partiel) | \($r.compte.conforme_audit_partiel) |",
   "| Conformes (déclarés) | \($r.compte.conforme_declare) |",
   "| Non conformes | \($r.compte.non_conforme) |",
   "| Non évalués | \($r.compte.non_evalue) |",
   "| Non applicables | \($r.compte.non_applicable) |",
   "| Total | \($r.criteres | length) |",
   "",
   "| Famille RGESN | Taux | Conformes / pris en compte |", "|---|---|---|"]
+ ($r.familles | map("| \(.famille). \(.famille | nom_famille) | \(.taux | pct) | \(.conformes) / \(.evalues) |"))
+ (if $r.compte.non_evalue > 0 then
    ["", "\($r.compte.non_evalue) critère(s) non évalué(s) comptent comme non conformes. Pour les déclarer, lancez `eco-conformite.sh --init` (si `.green-claude/conformite.json` n'existe pas encore), puis renseignez statut, justification et preuve de chaque critère."]
  else [] end)

+ ["", "## Détail par critère"]
+ ($r.criteres | group_by(.famille | tonumber)
   | map(["", "### Famille \(.[0].famille) : \(.[0].famille | nom_famille)", ""] + (map(critere_detail) | add)) | add
   | if .[-1] == "" then .[:-1] else . end)

+ ["", "## Conflits, exemptions et exclusions", "", "### Conflits", ""]
+ ($r.criteres | map(select(.conflit)) as $cf
   | if ($cf | length) == 0 then ["L'audit ne contredit aucune déclaration."]
     else $cf | map("- \(.num) : l'équipe déclare « \(.declaration.statut | statut_declare) », l'audit trouve un défaut ("
         + (.regles | map(select(.statut == "non_conforme") | "`\(.id)`") | join(", "))
         + "). Le critère reste non conforme.") end)

+ ["", "### Exemptions", ""]
+ ($r.exemptions
   | if length == 0 then ["Aucun défaut exempté."]
     else ["Green Claude retire ces défauts du calcul. L'équipe répond de chaque justification.", "",
           "| Règle | Fichier | Ligne(s) | Origine | Justification | Critères (statut final) | Effet sur le résultat |",
           "|---|---|---|---|---|---|---|"]
       + (group_by([.id, .fichier, .origine, .detail])
          | map(.[0] as $e
              | ($e.criteres | map("\(.) : \($statut_de[.] | statut_critere | ascii_downcase)")) as $crit
              | ($e.criteres | map(select($statut_de[.] != "non_conforme"))) as $change
              | ($regle_statut[$e.id] // "") as $rs
              | "| `\($e.id)` | \($e.fichier | cellule) | "
                + (map(.ligne) | map(select(. != "")) | unique | sort_by(tonumber? // 0) | if length == 0 then "fichier entier" else join(", ") end)
                + " | "
                + (if $e.origine == "decision" then "decisions.md (ACCEPTED)" else ".green-claude/ignore" end)
                + " | "
                + (if $e.origine == "decision" then ($e.detail | cellule)
                   else "motif d'exclusion `\($e.detail | cellule)`" end)
                + " | \(if ($crit | length) == 0 then "aucun" else $crit | join(" ; ") end) | "
                + (if $rs == "exemptee" then
                     "Green Claude retire la règle du calcul. Sans l'exemption, la règle serait non conforme"
                     + (if ($change | length) > 0 then (if ($change | length) == 1 then ", comme le critère \($change[0])" else ", comme les critères \($change | join(", "))" end)
                        elif ($e.criteres | length) > 0 then ". Les critères liés sont déjà non conformes pour d'autres raisons"
                        else "" end)
                     + (if ($change | any($statut_de[.] == "non_evalue"))
                        then " (sans effet sur le taux pour un critère non évalué, déjà compté non conforme)" else "" end)
                   elif $rs == "non_conforme" then "Aucun : d'autres défauts laissent la règle non conforme"
                   elif $rs == "non_applicable" then "Aucun : la règle ne s'applique pas à ce dépôt"
                   else "Aucun" end)
                + " |"))
     end)

+ ["", "### Exclusions", ""]
+ ($r.criteres | map(select(.statut == "non_applicable_declare")) as $nad
   | ($r.criteres | map(select(.statut == "non_applicable_audit") | .num)) as $naa
   | (if ($nad | length) == 0 then ["Critères déclarés non applicables par l'équipe : aucun."]
      else ["Critères déclarés non applicables par l'équipe :", ""]
        + ($nad | map("- \(.num) : \(.declaration.justification | cellule)")) end)
   + ["", "Critères non applicables selon l'audit (toutes les règles liées visent un langage ou un framework absent du dépôt, ou sont exemptées) : \($naa | liste)."]
   + ["", "Règles exclues du calcul : usage de l'IA et consommation de tokens (`usage.json`, `tokens.json`)."])

| join("\n")

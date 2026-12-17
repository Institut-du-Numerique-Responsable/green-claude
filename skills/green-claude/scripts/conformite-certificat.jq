# Certificat de conformité à l'écoconception (Markdown), à partir du résultat
# de conformite.jq.
#
# Invocation :
#   jq -r -f conformite-certificat.jq \
#      --arg depot NOM --arg commit SHA --arg sale oui|non --arg date AAAA-MM-JJ \
#      --arg version_gc V --arg version_regles V resultat.json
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
  {conforme_audit: "Conforme (audit)", conforme_declare: "Conforme (déclaré)",
   non_conforme: "Non conforme", non_evalue: "Non évalué",
   non_applicable_declare: "Non applicable (déclaré)",
   non_applicable_audit: "Non applicable (audit)"}[.] // .;

def statut_regle:
  {non_conforme: "Non conforme (audit)", conforme_audit: "Conforme (audit)",
   exemptee: "Exemptée", non_applicable: "Non applicable", sans_preuve: "Sans preuve"}[.] // .;

def statut_declare:
  {conforme: "conforme", non_conforme: "non conforme", non_applicable: "non applicable"}[.] // .;

# Référentiels connus : nom, version et éditeur à partir de l'URL de metadata.sources.
def RGESN_URL: "https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/";
def referentiel:
  {(RGESN_URL): "RGESN 2024, Référentiel général d'écoconception de services numériques (Arcep, Arcom, ADEME, DINUM, CNIL, Inria), version 2024",
   "https://gr491.isit-europe.org/": "GR491, Guide de référence de conception responsable de services numériques (ISIT)",
   "https://greensoftware.foundation/": "Green Software Foundation",
   "https://github.com/Institut-du-Numerique-Responsable/green-codex": "Green Codex (Institut du Numérique Responsable)",
   "https://developer.apple.com/library/archive/documentation/Performance/Conceptual/EnergyGuide-iOS/": "Energy Efficiency Guide for iOS Apps (Apple), pour Swift"}[.]
  // "Source citée par les règles";

def preuve_regle:
  if .statut == "non_conforme" then
    (.preuves | map("`\(.fichier):\(.ligne)`" | cellule)) as $p
    | ($p[:10] | join(", "))
      + (if ($p | length) > 10 then " et \(($p | length) - 10) autre(s)" else "" end)
  elif .statut == "conforme_audit" then "0 défaut sur \(.nb_fichiers) fichier(s)"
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
       + (if .conflit then ". Contredite par l'audit : le critère reste non conforme." else "." end), ""] end)
  + (if (.regles | length) == 0 then ["Aucune règle Green Claude ne couvre ce critère.", ""] else [] end)
  + (if ($app | length) == 0 then [] else
      ["| Règle | Titre | Famille GR491 | Statut | Preuve |", "|---|---|---|---|---|"]
      + ($app | map("| `\(.id)` | \(.titre | cellule) | \(.gr491 // "" | cellule) | \(.statut | statut_regle) | \(preuve_regle) |"))
      + [""] end)
  + (if ($na | length) == 0 then [] else
      ["\($na | length) règle(s) non applicable(s) à ce dépôt (langage ou framework absent) : \($na | join(", ")).", ""] end)
  + (if (.regles | any(.statut == "exemptee")) and (.statut == "conforme_audit" or .statut == "non_applicable_audit")
     then ["Ce statut écarte des règles exemptées par l'équipe (voir Exemptions).", ""] else [] end);

. as $r
| ($r.compte.conforme_audit + $r.compte.conforme_declare) as $conformes
| ($conformes + $r.compte.non_conforme + $r.compte.non_evalue) as $evalues
| ($r.criteres | map({key: .num, value: .statut}) | from_entries) as $statut_de
| ([$r.criteres[].regles[] | {key: .id, value: .statut}] | from_entries) as $regle_statut
| ([RGESN_URL] + ($r.sources | map(select(. != RGESN_URL)))) as $sources

| [
  "# Certificat de conformité à l'écoconception, délivré par Green Claude",
  "",
  "| Élément | Valeur |",
  "|---|---|",
  "| Dépôt | \($depot | cellule) |",
  "| Commit | \(if $commit == "" then "aucun (dossier hors Git ou sans commit) : résultat non rattaché à un commit" else "`\($commit[:7])` (\($commit))" end) |",
  "| Date | \($date) |",
  "| Version de Green Claude | \($version_gc | cellule) |",
  "| Version des règles | \($version_regles | cellule) |",
  "| Référentiel d'évaluation | RGESN 2024 (\($r.criteres | length) critères) |",
  "| Fichiers audités | \($r.fichiers) |",
  "| Seuil | \($r.seuil) % |",
  "| Taux de conformité | \($r.taux | pct) |",
  "",
  "**Verdict : \($r.verdict | verdict_txt)** au seuil de \($r.seuil) %."
  ]
+ (if $r.taux == null then
    ["", "Aucun critère n'est évaluable : tous sont non applicables. Sans critère évalué, le taux n'est pas calculable et le verdict est non conforme."]
  else [] end)
+ (if $sale == "oui" then
    ["", "> **Avertissement.** Le dépôt contenait des modifications non commitées : ce certificat ne correspond pas exactement au commit cité."]
  else [] end)

+ ["", "## Référentiels cités", ""]
+ ($sources | map("- \(referentiel) : <\(.)>"))
+ ["",
   "Chaque règle du détail renvoie à son critère RGESN (`rgesn_ref`) et à sa famille GR491 (`gr491_famille`). Les règles sont celles de Green Claude, version \($version_regles | cellule) ; le texte des critères est celui du RGESN 2024."]

+ ["", "## Nature du certificat", "",
   "Ce document rend compte d'une auto-évaluation outillée, reproductible sur le commit cité ; ni audit tiers, ni label, ni certification de l'INR ou des auteurs des référentiels.",
   "",
   "Relancer `eco-conformite.sh` sur ce commit, avec la même version de Green Claude et le même fichier `.green-claude/conformite.json`, redonne le même résultat. Les déclarations de l'équipe restent sous sa responsabilité."]

+ ["", "## Méthode d'évaluation", "",
   "- Green Claude rattache chacune de ses règles d'écoconception à un ou plusieurs critères du RGESN 2024, puis lance son audit statique (`eco-audit.sh`) sur les fichiers du dépôt.",
   "- « Conforme (audit) » : l'audit n'a trouvé aucun motif de défaut connu pour les règles liées au critère. Ce statut ne prouve pas que la bonne pratique est appliquée.",
   "- « Non conforme » : au moins une règle liée présente un défaut (`fichier:ligne`), ou l'équipe déclare le critère non conforme.",
   "- Le critère 2.6 (revue de conception et de code incluant la réduction des impacts) regroupe les constats d'efficacité du code, car le RGESN 2024 n'a pas de critère dédié à ces constats. Un seul de ces défauts rend le critère 2.6 non conforme.",
   "- « Non évalué » : l'audit ne peut pas trancher le critère (une règle liée n'est pas détectable dans le code, ou aucune règle ne le couvre) et l'équipe ne l'a pas déclaré. Un critère non évalué compte comme non conforme.",
   "- Les déclarations de l'équipe (`.green-claude/conformite.json`, avec justification, et preuve pour « conforme ») engagent l'équipe et non l'outil. Une déclaration ne l'emporte jamais sur un défaut trouvé par l'audit : le critère reste non conforme et la section Conflits le signale.",
   "- Taux = critères conformes / (conformes + non conformes + non évalués) × 100, sur les critères RGESN, sans pondération. Les critères non applicables sortent du calcul. Le taux affiché est arrondi à une décimale ; le verdict compare le taux exact au seuil.",
   "- Les défauts exemptés par l'équipe (`.green-claude/decisions.md` en ACCEPTED, ou `.green-claude/ignore`) sont écartés du calcul et listés à part, dans la section Exemptions.",
   "- Le taux ne mesure ni énergie ni carbone : il compte des critères satisfaits.",
   "- Les règles d'usage de l'IA et de consommation de tokens (`usage.json`, `tokens.json`) sont exclues : elles portent sur la session de travail, pas sur le code livré."]

+ ["", "## Synthèse", "",
   "Taux global : \($r.taux | pct), soit \($conformes) critère(s) conforme(s) sur \($evalues) évalué(s).",
   "",
   "| Statut | Critères |", "|---|---|",
   "| Conformes (audit) | \($r.compte.conforme_audit) |",
   "| Conformes (déclarés) | \($r.compte.conforme_declare) |",
   "| Non conformes | \($r.compte.non_conforme) |",
   "| Non évalués | \($r.compte.non_evalue) |",
   "| Non applicables | \($r.compte.non_applicable) |",
   "| Total | \($r.criteres | length) |",
   "",
   "| Famille RGESN | Taux | Conformes / évalués |", "|---|---|---|"]
+ ($r.familles | map("| \(.famille). \(.famille | nom_famille) | \(.taux | pct) | \(.conformes) / \(.evalues) |"))
+ (if $r.compte.non_evalue > 0 then
    ["", "\($r.compte.non_evalue) critère(s) non évalué(s) comptent comme non conformes. Pour les déclarer, lancer `eco-conformite.sh --init` (si `.green-claude/conformite.json` n'existe pas encore), puis renseigner statut, justification et preuve de chaque critère."]
  else [] end)

+ ["", "## Détail par critère"]
+ ($r.criteres | group_by(.famille | tonumber)
   | map(["", "### Famille \(.[0].famille) : \(.[0].famille | nom_famille)", ""] + (map(critere_detail) | add)) | add
   | if .[-1] == "" then .[:-1] else . end)

+ ["", "## Conflits, exemptions et exclusions", "", "### Conflits", ""]
+ ($r.criteres | map(select(.conflit)) as $cf
   | if ($cf | length) == 0 then ["Aucune déclaration n'est contredite par l'audit."]
     else $cf | map("- \(.num) : l'équipe déclare « \(.declaration.statut | statut_declare) », l'audit trouve un défaut ("
         + (.regles | map(select(.statut == "non_conforme") | "`\(.id)`") | join(", "))
         + "). Le critère reste non conforme.") end)

+ ["", "### Exemptions", ""]
+ ($r.exemptions
   | if length == 0 then ["Aucun défaut exempté."]
     else ["Ces défauts sont écartés du calcul. L'équipe en porte la justification.", "",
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
                   else "fichier exclu par le motif `\($e.detail | cellule)`" end)
                + " | \(if ($crit | length) == 0 then "aucun" else $crit | join(" ; ") end) | "
                + (if $rs == "exemptee" then
                     "Règle écartée du calcul ; sans exemption, elle serait non conforme"
                     + (if ($change | length) > 0 then (if ($change | length) == 1 then " et rendrait non conforme le critère \($change[0])" else " et rendrait non conformes les critères \($change | join(", "))" end)
                        elif ($e.criteres | length) > 0 then " ; les critères liés sont déjà non conformes par ailleurs"
                        else "" end)
                   elif $rs == "non_conforme" then "Aucun : la règle reste non conforme par d'autres défauts"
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

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Institut-du-Numerique-Responsable/.github/main/profile/assets/inr-logo-horizontal-blanc.svg">
    <img src="https://raw.githubusercontent.com/Institut-du-Numerique-Responsable/.github/main/profile/assets/inr-logo-horizontal-couleur.svg" alt="Institut du Numérique Responsable" width="300">
  </picture>
</p>

# Green Claude : sobriété numérique pour Claude Code

🇬🇧 [Read in English](README.md)

[![Licences](https://img.shields.io/badge/licences-Apache--2.0%20%2B%20CC%20BY%204.0-green.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/Institut-du-Numerique-Responsable/green-claude)](https://github.com/Institut-du-Numerique-Responsable/green-claude/releases)
[![Site](https://img.shields.io/badge/site-green--claude-blue)](https://institut-du-numerique-responsable.github.io/green-claude/)

**Green Claude** aide [Claude Code](https://claude.com/claude-code) à proposer du code moins gourmand en ressources, grâce à des règles d’éco-conception et à un audit local.

Le projet fait du numérique responsable, ou du Green IT, *by design* : Claude applique les règles au moment où il écrit le code, quand les choix se font et ne coûtent encore rien à changer. Un audit mené après la mise en ligne relève les mêmes défauts quand les corriger coûte bien plus cher. Beaucoup de ces règles relèvent du bon sens paysan, que le numérique a souvent perdu en route : on ne sort pas le tracteur pour planter trois radis (une bibliothèque entière pour une seule fonction), on ne retourne pas au puits pour chaque seau (une requête SQL par ligne affichée).

Un projet de l’[Institut du Numérique Responsable](https://institutnr.org) : **132 règles générales, 137 règles pour 24 langages et frameworks, 13 pratiques d’usage responsable et 30 règles de sobriété des tokens**. La démarche est présentée sur le site de l’INR : [Écoconcevoir avec un assistant de code](https://institutnr.org/ecoconcevoir-avec-un-assistant-de-code).

Le skill guide le modèle lorsqu’il est chargé ; son application n’est pas garantie à chaque réponse. L’audit détecte des problèmes potentiels à examiner, sans certifier la conformité RGESN ni mesurer une économie d’énergie. Les hooks optionnels permettent de lancer cet audit après les écritures de code prises en charge.

Les règles s’appuient sur le RGESN 2024, le GR491, la Green Software Foundation et les W3C Web Sustainability Guidelines. Une version portable vers d’autres assistants est développée dans [regles-ecoconception-ia](https://github.com/Institut-du-Numerique-Responsable/regles-ecoconception-ia).

[Guide](https://institut-du-numerique-responsable.github.io/green-claude/guide/fr/) · [Installation](#installation) · [Utilisation](#utilisation) · [Langages et frameworks](docs/languages/README.md) · [Limites et hooks](#limites-et-hooks) · [Contribuer](CONTRIBUTING.md) · [Licence](#licence)

## Installation

### Via le gestionnaire de plugins de Claude Code (recommandé)

```
/plugin marketplace add Institut-du-Numerique-Responsable/green-claude
/plugin install green-claude@green-claude
```

Claude Code gère alors les mises à jour (`/plugin update green-claude`) sans repasser par un `git pull` manuel.

Le même marketplace liste les autres plugins de l’INR pour Claude Code. Perf Sentinel écrit des tests d’intégration qui détectent les requêtes N+1 et les entrées-sorties redondantes ou lentes avant la production :

```
/plugin install perf-sentinel@green-claude
```

### Via install.sh

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git
cd green-claude
./install.sh
```

Le script installe le skill dans `~/.claude/skills/green-claude` et propose séparément les hooks d’audit, de cache et de cadrage. Le gestionnaire de plugins ne configure pas ces hooks.

Prérequis : `jq`, pour le script d'audit et les hooks (`brew install jq` / `sudo apt install jq`).

### Claude.ai et API Claude

Depuis un clone local, génère les archives :

```bash
bash skills/green-claude/scripts/package-skill.sh    # écrit dans dist/
```

| Canal | Archive | Installation |
|---|---|---|
| Claude.ai | `dist/green-claude-claude-ai.zip` | Réglages → Fonctionnalités → Skills → Téléverser (l'exécution de code doit être activée) |
| API Claude | `dist/green-claude-api.zip` | `client.beta.skills.create(files=files_from_dir("green-coding"))` |

Les archives contiennent le même skill, avec une description adaptée à chaque canal. Il s’y appelle `green-coding` : Claude.ai et l’API refusent un nom de skill qui contient « claude ». L’audit nécessite `bash` et `jq` dans l’environnement d’exécution.

## Utilisation

Trois façons de s’en servir :

| Tu veux... | Ce que tu fais |
|---|---|
| Que Claude code sobrement par défaut | Installer le skill ; demander explicitement son application si nécessaire |
| Auditer un fichier existant | Demande simplement : *« audit éco-conception de ce fichier »* |
| Préparer un document, un e-mail ou une présentation sobre | Demande-le comme d’habitude : Claude choisit le format le plus léger et cite la règle |
| Voir la checklist complète | Tape `/green-claude` |

L’audit utilise des motifs et des détecteurs locaux, sans appel à un modèle pour la détection. L’interprétation de ses résultats par Claude consomme des tokens.

## Exemple concret

Ce code, tout à fait banal :

```js
import _ from 'lodash';

app.get('/api/users', (req, res) => {
  db.query('SELECT * FROM users', (err, rows) => {
    res.json(rows);
  });
});
```

`bash skills/green-claude/scripts/eco-audit.sh api.js` (extrait de sortie ; les règles sont en anglais) :

```
[High] ECO-FRONT-01 — No heavy library for a minor need
  File           : api.js
  Category       : 6. Frontend
  RGESN          : 6.x
  Recommendation : Prefer the language's native functions or lighter alternatives (date-fns, Alpine.js).

[High] ECO-BACK-01 — Optimise SQL queries
  File           : api.js
  Category       : 7. Backend
  RGESN          : 7.x
  Recommendation : Select only the columns you need, index the filtered columns, and avoid functions in WHERE clauses and N+1 queries.

[High] ECO-JS-01 — Whole-library import
  File           : api.js
  Category       : JS/TS — dependencies and weight
  RGESN          : 6.1, 6.2
  Recommendation : Targeted imports (import { x } from 'lib/x'); native APIs first (fetch, Intl, URL, structuredClone, Date/Temporal) before adding a dependency.

3 ecodesign issue(s) found.
```

Le skill peut aider Claude à éviter ces problèmes lors de l’écriture ; l’audit permet ensuite de contrôler le résultat.

---

## Les règles : 132 règles alignées sur les 9 familles du RGESN 2024

[`skills/green-claude/rules/ecoconception.json`](skills/green-claude/rules/ecoconception.json) couvre les **9 familles** du [RGESN 2024](https://www.arcep.fr/mes-demarches-et-services/entreprises/fiches-pratiques/referentiel-general-ecoconception-services-numeriques.html) (78 critères officiels) **et une nouvelle catégorie "Hébergement pour l'IA"**. Chaque règle porte un renvoi RGESN (`rgesn_ref`) et une famille [GR491](https://gr491.isit-europe.org/) (`gr491_famille`).

Précision du renvoi RGESN : les **132 règles** citent au moins un critère précis (ex. `4.8`). Chacun des 78 critères du RGESN a au moins une règle : [`references/rgesn-2024.md`](skills/green-claude/references/rgesn-2024.md) transcrit le RGESN (CC BY-SA 4.0) avec la table critère par règle, et `scripts/rgesn-crosswalk.py --check` fait échouer la CI si un critère perd sa règle.

| Famille RGESN | Règles | Exemples |
|---|---|---|
| 1. Stratégie | 12 | Mesurer avant d'optimiser, données raisonnées, formats ouverts, référent sobriété, sensibilisation, transparence utilisateur, cibles et besoins, chiffrement dimensionné, API matérielles ouvertes |
| 2. Spécifications | 7 | Compatibilité anciens terminaux, bas débit, impact des services tiers, affichage adaptatif, exigences fournisseurs |
| 3. Architecture | 13 | Low-tech d'abord, ressources adaptées à la charge, environnements de test sobres, code testé et maintenable, évolution des protocoles |
| 4. UX/UI | 16 | Pas d'autoplay ni de scroll infini, composants natifs, polices limitées, média le plus sobre, prefers-reduced-motion, ni écran intermédiaire vide, ni lien redondant, ni interface trompeuse, saisie temporisée, formats de saisie et d'envoi annoncés, notifications choisies, suivi des usages |
| 5. Contenus | 6 | Images optimisées, SVG, polices, élagage des pages inutilisées, mode écoute seule, formats de document |
| 6. Frontend | 17 | Pas de bibliothèque lourde, lazy loading, minification, dépendances, pas de code mort, pas de globales implicites, pas de XHR synchrone, DOM sobre, pas d'IDs dupliqués, !important limité, pas de CSS dupliqué, pas de hacks IE legacy, scripts différés, budget de poids et de requêtes, capteurs à la demande, peu de domaines |
| 7. Backend | 15 | SQL optimisé, pools de connexions, complexité, pagination + cache, requêtes N+1, traitement en arrière-plan signalé, consensus sobre |
| 8. Hébergement | 13 | Hébergeur sobre, compression HTTP, cache HTTP, HTTPS/TLS, liens cassés, données chaudes et froides séparées |
| 9. **Algorithmie (dont IA)** | 28 | **Justifier l'IA, dimensionner le modèle, mesurer, alternatives sobres, quantification, batching, streaming**, **réentraînement sur dérive** |
| 10. **Hébergement pour l'IA** | 4 | **GPU optimisés inférence, datacenters verts, inférence CPU, dimensionnement modèle** |

Les règles sans motif détectable (démarche, gouvernance) sont ignorées par l'audit et servent de checklist dans `/green-claude`.

---

## Les règles par langage : 137 règles chargées à la demande

Les 132 règles ci-dessus valent quel que soit le langage. Elles fixent l'objectif sans dire comment l'atteindre en Python ou en Java : « éviter les requêtes N+1 » ne tranche pas entre `select_related`, `JOIN FETCH`, `Include` et `with()`.

[`skills/green-claude/rules/langages/`](skills/green-claude/rules/langages/) descend d'un cran, avec un fichier par langage appliqué **uniquement aux fichiers de ce langage** :

Exemples parmi les **24 langages et frameworks**. Voir la [liste complète et les règles détaillées](docs/languages/README.md).

| Fichier | Fichiers concernés | Règles | Ce qu'il attrape en propre |
|---|---|---|---|
| `python.json` | `**/*.py` | 11 | N+1 Django/SQLAlchemy, `iterrows()`, `lru_cache()` non borné, `requests.get` sans session |
| `sql.json` | `**/*.{sql,pks,pkb,prc,fnc,trg}` | 11 | `SELECT *`, pagination `OFFSET`, prédicats non sargables, curseurs PL/SQL, rétention |
| `javascript.json` | `**/*.{js,jsx,ts,tsx,mjs,cjs}` | 9 | `import * as`, `fs.*Sync`, `setInterval`, listeners jamais détachés |
| `java.json` | `**/*.java` | 8 | `findAll()`, N+1 JPA, `parallelStream()`, cache statique non borné |
| `csharp.json` | `**/*.cs` | 8 | `ToList()` prématuré, `.Result`, `new HttpClient()` par requête |
| `php.json` | `**/*.php` | 7 | `->get()` non borné, N+1 Eloquent/Doctrine, `file_get_contents`, cache sans purge |
| `ruby.json` | `**/*.rb` | 7 | `.all.each`, `map(&:col)`, `count > 0`, cache sans `expires_in` |
| `rust.json` | `**/*.rs` | 7 | `clone()` de confort, `collect()` intermédiaire, blocage d'exécuteur async |
| `c.json` | `**/*.{c,h}` | 6 | `strlen()` en condition de boucle, `strcat()` répété, I/O octet par octet, attente active |
| `cpp.json` | `**/*.{cpp,cc,cxx,hpp,hh}` | 6 | Passage par valeur, `std::find` linéaire, `shared_ptr` par défaut |

Sans ce filtrage par extension, les motifs d'un langage se déclenchent à tort sur les autres : `.all()`, `save()` et `+=` existent partout et n'y désignent pas le même problème. L'audit ne charge que le fichier des langages réellement présents parmi ses arguments.

```bash
bash skills/green-claude/scripts/eco-audit.sh --list-langs           # langages couverts et globs associés
bash skills/green-claude/scripts/eco-audit.sh --list-rules python    # checklist complète d'un langage
bash skills/green-claude/scripts/eco-audit.sh --rules src/App.tsx    # règles compactes pour un fichier, une famille ou un langage
```

---

## Mesurer, plutôt que supposer

`eco-score.sh` compte les motifs détectés dans un dépôt, les pondère par impact et les rapporte au volume de code :

```bash
skills/green-claude/scripts/eco-score.sh          # lisible
skills/green-claude/scripts/eco-score.sh --json   # une ligne par mesure, à historiser
```

Ce score compte des motifs connus, pas des joules. Une densité qui baisse dit que le code contient moins de motifs repérables, pas qu'il consomme moins. Comparez-la à celle du mois dernier plutôt qu'à zéro, et confrontez-la à une mesure d'exécution réelle (nombre de requêtes, octets transférés, temps CPU, EcoIndex sur une page) : c'est elle qui tranche.

Si l'audit échoue, la commande retourne une erreur et ne produit aucun score. Les hooks et le score déduisent les extensions prises en charge du catalogue de règles ; la sélection automatique exclut Markdown et JSON.

Deux autres points de contrôle, tous deux optionnels :

- `hooks/green-claude-pre-commit.sh` audite le contenu indexé, même si la copie de travail diffère. Là où le hook Claude Code ne voit que ce que Claude écrit, celui-ci voit aussi ce que vous écrivez. Il signale sans bloquer, sauf si vous passez `GREEN_CLAUDE_STRICT=1`.
- `.github/workflows/eco-audit.yml` fait tourner la suite de tests des règles sur chaque PR, et publie la densité du dépôt dans le résumé du job.

## Certificat de conformité

> **Fonctionnalité en test.** Green Claude situe le niveau de maturité en écoconception des outils et services numériques sur lesquels vous travaillez. Le résultat ne vaut ni audit ni certificat RGESN ; il peut nourrir votre démarche RGESN. Nous testons la fonctionnalité sur des projets réels. Ses règles, ses statuts et son seuil peuvent changer dans les prochaines versions. Faites-nous part de vos retours dans une issue.

`eco-conformite.sh` analyse le dépôt et écrit `CERTIFICAT-ECOCONCEPTION.md` : un taux de conformité aux règles de Green Claude, lu sur la grille des 78 critères du RGESN 2024. Il cite le dépôt, le commit, le périmètre et la date, signale les modifications non commitées et liste chaque critère avec son statut et ses preuves.

```bash
skills/green-claude/scripts/eco-conformite.sh                  # certificat dans CERTIFICAT-ECOCONCEPTION.md
skills/green-claude/scripts/eco-conformite.sh --seuil 70 src/  # seuil à 70 %, périmètre limité à src/
skills/green-claude/scripts/eco-conformite.sh --init           # prépare le fichier de déclarations
```

**Calcul.** Le taux vaut `conformes / (conformes + non conformes + non évalués)`, en pourcentage, sans pondération : chacun des 78 critères compte pour un. Le verdict est « conforme » quand le taux exact atteint le seuil, 60 % par défaut (`--seuil`, ou `seuil` dans `.green-claude/conformite.json`). Les fichiers de règles restent la source : le script lit `rules/ecoconception.json` et `rules/langages/*.json` et exclut les règles d’usage et de tokens. Le critère 2.6 regroupe les constats d’efficacité du code.

**Statuts.**

| Statut | Sens |
|---|---|
| Conforme (audit) | L’audit n’a trouvé aucun motif de défaut connu. Ce n’est pas une preuve. |
| Conforme (audit partiel) | Aucun défaut trouvé, mais certaines règles liées ne se vérifient pas dans le code. Elles comptent comme conformes et le certificat les liste. |
| Conforme (déclaré) | Vous avez déclaré le critère conforme et fourni une preuve. |
| Non conforme | L’audit a trouvé un défaut, ou vous avez déclaré le critère non conforme. |
| Non évalué | Rien ne l’a évalué. Il compte comme non conforme. |
| Non applicable | Le critère ne s’applique pas. Il sort du calcul. |

Une déclaration ne l’emporte jamais sur un défaut trouvé par l’audit : le critère reste non conforme et le certificat signale le conflit. Un défaut exempté (`ACCEPTED` dans `.green-claude/decisions.md`, ou une ligne de `.green-claude/ignore`) sort du calcul et figure dans le certificat.

**Déclarations.** La plupart des critères touchent l’organisation, l’hébergement ou la conception, que le code ne montre pas. Déclarez-les dans `.green-claude/conformite.json`. `eco-conformite.sh --init` crée le fichier avec une entrée vide par critère non évalué et refuse d’écraser un fichier existant :

```json
{
  "seuil": 60,
  "criteres": {
    "1.1": {
      "statut": "conforme",
      "justification": "Besoin validé avec les utilisateurs avant le développement.",
      "preuve": "docs/cadrage.md"
    },
    "8.2": { "statut": "non_applicable", "justification": "Aucun hébergement propre." }
  }
}
```

`statut` prend `conforme`, `non_conforme` ou `non_applicable`. Un `conforme` exige une `preuve`. Une entrée au `statut` vide compte comme absente. Un fichier invalide (JSON cassé, critère inconnu, justification absente, `conforme` sans preuve) arrête la commande avec le code de sortie 2 et n’écrit aucun certificat.

**Nature du certificat.** Une évaluation outillée du niveau de maturité en écoconception, reproductible sur le commit cité. Elle ne vaut ni audit, ni certificat RGESN, ni label, et n’engage ni l’INR ni les auteurs des référentiels.

**Référentiels voisins.** Claude ouvre un référentiel voisin dès que la tâche entre dans son périmètre : le [RGAA 5](skills/green-claude/references/rgaa-5.md) pour une interface (version bêta ; le RGAA 4.1.2 reste en vigueur), le [RIA31](skills/green-claude/references/ria31.md) pour une fonction qui appelle un modèle, les [35 règles Opquast](skills/green-claude/references/opquast-ecoconception.md) pour une page publique, les [checklists Opquast Green IT, Webperf et Web mobile](skills/green-claude/references/opquast-checklists.md) pour le matériel, l’impression et l’e-mail, et les [chartes NR et IA de l’INR](skills/green-claude/references/chartes-inr.md). Il cite le référentiel et le numéro de l’entrée (`RGAA 5 11.1`, `RIA31 25`, `Opquast 124`) et liste ce qui demande un test humain. Vous avez un diagnostic NumEcoDiag ? La [table RGESN 2022 vers 2024](skills/green-claude/references/rgesn-2022.md) vous aide à le reprendre. Green Claude ne vérifie pas ces référentiels : le certificat les cite sans les évaluer.

**Quand le lancer.** À la demande, à la fin d’un développement. Aucun hook, pre-commit ni job CI ne lance `eco-conformite.sh`. La CI du dépôt lance seulement `test-eco-conformite.sh`, les tests du script.

## Pratiques d’usage responsable de Claude Code

Coder avec l’IA mobilise des ressources pendant la session. Green Claude maintient donc ses propres recommandations pour limiter les contextes, sorties, reprises et calculs inutiles. Le nombre de tokens reste un indicateur d’activité, pas une mesure directe de l’énergie ou des émissions : toute affirmation environnementale doit être mesurée dans son contexte d’exécution.

[`skills/green-claude/rules/usage.json`](skills/green-claude/rules/usage.json) contient 13 recommandations éditoriales du projet. Le tableau y ajoute deux pratiques reprises par les règles de sobriété des tokens (NR-TOK, section suivante) :

| Pratique | Le geste |
|---|---|
| Minimalisme de contexte | Prompt minimal, laisser Claude aller chercher le contexte lui-même |
| Rembobiner plutôt que corriger | `/rewind` (double Échap) au lieu d'empiler des corrections dans le contexte |
| `/clear` vs `/compact` | Nouvelle tâche → `/clear`. Tâche liée → `/compact <consigne>` |
| Cartographier le code | Un index du dépôt (CODEMAP.md, ou un outil comme [graphify](https://github.com/Graphify-Labs/graphify)) évite de relire les mêmes fichiers en entier à chaque session |
| Réponses denses | Aller droit au résultat plutôt que reformuler (l'esprit derrière des outils comme [caveman](https://github.com/juliusbrussee/caveman)) ; style simple, sans tics d'écriture IA, vérifié avec [stop-slop](https://github.com/hardikpandya/stop-slop) quand il est installé (NR-TOK-001 à 005) |
| Écrire la règle, pas re-corriger | « Ajoute ça à CLAUDE.md » répare une fois pour toutes |
| Une skill pour ce qui se répète | Un workflow quotidien devient une slash command |
| Donner un moyen de vérifier | Tests, commande, navigateur : moins de cycles de correction |
| Adapter le niveau d'effort | Utiliser les réglages disponibles et vérifier leur effet par des évaluations (NR-TOK-023, NR-TOK-024 pour les sous-agents) |
| Mode minimal pour les scripts | Éviter les personnalisations inutiles lorsque le client le permet |

Détail complet : [`skills/green-claude/rules/usage.json`](skills/green-claude/rules/usage.json).

Le skill applique ces consignes à ses propres réponses : pas de tiret quadratin, pas de formule qui annonce une idée au lieu de la livrer, pas de phrase pseudo-clivée, de présentatif emphatique ni de fausse subordonnée détachée, pas d'épanorthose, d'anaphore verbale ni d'antithèse binaire, pas d'annonce dénombrée ni d'énumération annoncée. Elles valent dans toutes les langues ([`references/style.md`](skills/green-claude/references/style.md)).

> Les outils tiers cités sont open source et vérifiés : graphify et stop-slop sous licence MIT, caveman sous licence Apache 2.0 (voir [Attribution et licences tierces](#attribution-et-licences-tierces)). Le projet ne les audite pas et n'en dépend pas.

## Sobriété des tokens pour les agents IA

[`skills/green-claude/rules/tokens.json`](skills/green-claude/rules/tokens.json) porte les 30 règles NR-TOK de l’Institut du Numérique Responsable. Elles réduisent les tokens consommés, les appels aux modèles et les traitements inutiles sans dégrader la qualité, la sécurité, la maintenabilité ni la compréhension du code. Elles visent les agents de développement comme Claude Code, OpenAI Codex et Mistral Vibe.

| Famille | Règles | Exemples |
|---|---|---|
| A. Sobriété des réponses | NR-TOK-001 à 006 | répondre directement, pas de conclusion redondante, peu de messages entre les appels d’outils |
| B. Gestion du contexte | NR-TOK-007 à 014 | charger le nécessaire, recherche ciblée, compresser les logs en gardant erreurs, nombres et chemins |
| C. Sobriété des opérations | NR-TOK-015 à 022 | investiguer avant de modifier, modifications ciblées, s’arrêter aux critères d’acceptation |
| D. Optimisation des modèles | NR-TOK-023 à 026 | modèle proportionné, traitements déterministes en local, cache |
| E. Qualité et mesure | NR-TOK-027 à 030 | aucune économie au prix de la qualité, mesurer, bilan de session |

Sept règles sont obligatoires : NR-TOK-007, 011, 015, 016, 022, 027 et 030. NR-TOK-023 à 026 et NR-TOK-028 dépendent de ce que permet l’environnement. Les autres s’appliquent par défaut. Elles reprennent les anciennes pratiques USAGE-CTX-06, USAGE-CPU-01 et USAGE-CPU-02, et le champ `related` nomme les pratiques d’usage qu’elles recoupent encore.

`eco-audit.sh --rules tokens` les affiche en vue compacte, suivies du format du bilan de session exigé par NR-TOK-030. Ce bilan clôt toute tâche qui a lancé des outils ou modifié des fichiers, jamais une simple question. Il liste les règles appliquées, les optimisations, les mesures disponibles, les tests et les limites. Il n’invente aucune métrique et ne donne un pourcentage d’économie que face à une référence comparable. Réduire les tokens, les coûts et l’impact environnemental restent trois objectifs distincts.

### Mode économe

Green Claude ajoute du texte à la session : un bilan à la fin de chaque tâche (NR-TOK-030), un rappel de trois questions avant chaque demande de code, et le détail complet de chaque résultat après chaque fichier écrit par Claude. Vous avez besoin de ce texte tant que vous apprenez les règles. Une fois que vous les connaissez, vous le payez en tokens à chaque tâche. Le mode économe coupe chacun de ces textes, un par un ou tous ensemble, et laisse la détection telle quelle.

Ludovic NACHURY a demandé ce mode.

#### L’activer

Le mode économe lit une variable d’environnement, `GREEN_CLAUDE_LEAN`. Claude Code transmet le bloc `env` de ses réglages aux hooks et aux commandes que lance Claude. Réglez-la dans ce bloc.

Pour tous les projets, dans `~/.claude/settings.json` :

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "all" }
}
```

Pour un seul projet, dans `.claude/settings.json` à la racine du dépôt (à committer pour partager le choix avec l’équipe, ou dans `.claude/settings.local.json` pour le garder pour soi) :

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "report,audit" }
}
```

Relancez Claude Code après un changement : il lit les réglages au démarrage. Pour revenir au comportement par défaut, supprimez la ligne ou mettez une valeur vide (`""`).

#### Valeurs

Les valeurs se combinent avec des virgules. Majuscules et espaces ne comptent pas : `report, Audit` fonctionne.

| Valeur | Ce qui est coupé | Ce qui reste |
|---|---|---|
| `report` | Le bilan NR-TOK-030 de fin de tâche. | Les autres règles de sobriété des tokens. |
| `brief` | Le rappel des trois questions avant une demande de code (`green-claude-brief.sh`, environ 600 octets par demande concernée). | Les trois mêmes règles dans `SKILL.md`. |
| `audit` | Les blocs détaillés et la consigne du hook d’audit `PostToolUse`. | Une ligne par résultat, avec `fichier:ligne`. |
| `all` | Les trois. | La détection et les résultats. |

#### Ce qui change, avec des exemples

**`audit`.** Après que Claude a écrit ce fichier :

```python
import requests
def report():
    out = ""
    for c in Commande.objects.all():
        out += c.client.nom
        requests.get("https://api.example.com/x")
    data = open("big.csv").read()
    return out
```

le hook par défaut envoie un bloc par résultat, puis une consigne (4 470 octets pour ces 6 résultats) :

```
[Green Claude] Éco-conception — motifs détectés dans ce que tu viens d'écrire (views.py) :

[High] ECO-BACK-06 — Timeout and retry cap on every remote call
  File           : views.py:6
  Category       : 7. Backend
  RGESN          : 7.2
  Recommendation : Set a timeout on every outbound call, cap the number of retries, …
  Instead of     : requests.get(url)
  Write          : session.get(url, timeout=5)
  Note           : The rule goes quiet as soon as the file mentions a timeout, …
… (5 autres blocs)
Corrige ce qui est pertinent (impact Élevé en priorité). …
```

Avec `GREEN_CLAUDE_LEAN=audit`, le hook envoie une ligne par résultat (1 811 octets) :

```
[Green Claude] [High] ECO-BACK-06 Timeout and retry cap on every remote call — views.py:6 — Set a timeout on every outbound call, …
[Green Claude] [High] ECO-PY-01 N+1 query on a walked queryset — views.py:4 — Load the associations you walk with select_related/prefetch_related …
[Green Claude] [Medium] ECO-PY-05 File read entirely into memory — views.py:7 — Iterate the file line by line, …
[Green Claude] [Low] ECO-PY-07 String concatenation in a loop — views.py:5 — Accumulate in a list then ''.join(...), …
…
```

Claude obtient le détail d’un résultat avec `eco-audit.sh views.py`.

**`report`.** Par défaut, une tâche qui a lancé des outils ou modifié des fichiers se termine par ce bilan :

```
### Token sobriety
- Rules: NR-TOK-007, NR-TOK-015, NR-TOK-016.
- Optimizations: targeted search, edit of the changed lines only.
- Measures: unavailable.
- Quality: test-eco-audit.sh passes.
- Limits: none.
```

Avec `report`, Claude termine la tâche sans lui. Claude l’apprend par `eco-audit.sh --rules tokens`, que `SKILL.md` lui fait lancer au début d’un vrai travail, et qui affiche :

```
## Session report (NR-TOK-030)
Off: GREEN_CLAUDE_LEAN disables it. Do not write the report.
```

Si Claude n’a pas lancé cette commande dans la session, il ne sait pas que le bilan est coupé et peut encore l’écrire.

**`brief`.** Par défaut, une demande comme « écris une fonction qui pagine les commandes » ajoute ce rappel avant la réponse de Claude :

```
[Green Claude] Avant d'écrire, trois questions (ECO-ARCH-07, ECO-ALGO-08, USAGE-BRIEF-03) :
1. Une hypothèse changerait-elle la forme du travail si elle était fausse ? …
2. Quel est le moins de code qui résout ce problème ? …
3. Si la demande nomme un modèle ou une approche IA : …
```

Avec `brief`, le hook n’affiche rien.

#### Vérifier qu’il est actif

```bash
# Dans un shell, pour un essai ponctuel sans toucher aux réglages :
GREEN_CLAUDE_LEAN=report bash skills/green-claude/scripts/eco-audit.sh --rules tokens | tail -2
# → Off: GREEN_CLAUDE_LEAN disables it. Do not write the report.
```

Dans une session Claude Code, demandez à Claude de lancer `echo "$GREEN_CLAUDE_LEAN"` : la valeur vient des réglages.

#### Quelle valeur choisir

- Vous découvrez les règles : laissez le mode économe éteint.
- Vous connaissez les règles et voulez des sessions courtes : `all`.
- Vous gardez le rappel sur les questions de conception, sans le reste : `report,audit`.
- Vous relisez chaque résultat en détail : `report,brief`.

Les hooks installés par `install.sh` sont des copies : après une mise à jour du dépôt, recopiez `hooks/green-claude-audit.sh` et `hooks/green-claude-brief.sh` dans `~/.claude/hooks/`, sinon les anciennes copies ignorent le mode économe.

---

## Limites et hooks

Un skill s'exécute *pendant* une session déjà lancée, et c'est le modèle qui décide de l'appliquer. Il ne choisit donc pas le modèle de démarrage, n'intercepte pas un appel avant qu'il parte, et ne garantit pas qu'une règle soit vérifiée à tous les coups. Quatre leviers restent hors du skill, dans [`hooks/`](hooks/), optionnels et proposés à l'installation :

- **Audit systématique** (`hooks/green-claude-audit.sh`) : câblé en `PostToolUse` sur `Write|Edit|MultiEdit`. Claude Code l'exécute après chaque écriture de fichier de code, sans demander son avis au modèle. Le hook audite ce qui vient d'être ajouté et renvoie les motifs trouvés à Claude pour examen et correction éventuelle.
- **Cache local explicite** (`hooks/green-claude-cache.sh`) : préfixer une question factuelle autonome par `[cache] `, par exemple `[cache] Quelle est la capitale de la France ?`. Seules ces demandes peuvent réutiliser une réponse pendant une heure sans appeler le modèle. Les demandes ordinaires atteignent toujours Claude. Ne pas utiliser ce préfixe pour un audit de code, une action ou une question liée aux fichiers ou aux échanges précédents : le cache ne suit pas ces changements. Une réponse en cache est affichée comme message du hook et n'entre pas dans le contexte de conversation de Claude.
- **Avertissement heures creuses** (même hook) : signale les heures de pointe (hors 22h-6h UTC) sans bloquer.
- **Cadrage avant écriture** (`hooks/green-claude-brief.sh`) : câblé en `UserPromptSubmit`. Sur une demande de production de code, il rappelle les trois règles qui décident de ce qui sera écrit — le moins de code qui résout le problème, challenger la demande et le modèle, poser la question avant de coder. Sur une question, il se tait. Ces règles figurent aussi dans le skill ; le hook les rappelle au moment de la demande.

### Charger le skill au bon moment : une ligne dans `CLAUDE.md`

Claude décide d’après la description du skill s’il le charge, et il peut s’en passer sur une tâche qui en avait besoin. Vous augmentez ce taux avec une ligne dans `~/.claude/CLAUDE.md`, que Claude Code lit au début de chaque session, dans tous les projets. Mettez plutôt la ligne dans le `CLAUDE.md` d’un dépôt pour la limiter à ce projet et la partager avec l’équipe.

Nommez les tâches qui décident de ce que le code coûtera à l’exécution, et laissez de côté le reste. Charger `SKILL.md` ajoute environ 15 Ko de contexte : sur une faute de frappe ou un renommage, ce coût dépasse ce que la règle fait gagner. Le hook d’audit couvre ces petites modifications, puisqu’il vérifie chaque fichier écrit.

```markdown
- **Éco-conception (`green-claude:green-claude`)** : invoque-le quand la tâche décide de ce que le code coûtera à l’exécution : nouvelle fonctionnalité ou endpoint, accès aux données (requêtes, pagination, ORM), appels réseau, cache ou polling, images et assets, dépendances, formats de fichier, choix d’un framework ou d’un modèle d’IA, ou toute demande sur la vitesse, le poids ou un audit d’éco-conception. Ne l’invoque pas pour une faute de frappe, un renommage, un commentaire ou toute modification qui ne change pas le comportement. Le hook d’audit `PostToolUse` vérifie quand même chaque fichier écrit.
```

Avec `install.sh` à la place du plugin, le skill s’appelle `green-claude` : remplacez `green-claude:green-claude` dans la ligne. Les trois leviers se complètent. La description et la ligne de `CLAUDE.md` décident quand Claude lit les règles avant d’écrire, et le hook d’audit vérifie ce que Claude a écrit.

## Deux fichiers pour faire taire ce qui n'a pas à parler

Un candidat écarté une fois revient au tour suivant, et à celui d'après. Écarté six fois, il apprend à toute l'équipe à survoler l'audit, ce qui coûte plus cher que la règle ne rapporte. Deux fichiers versionnés règlent la question, à la racine du dépôt.

`.green-claude/decisions.md` porte ce que l'équipe a tranché :

```
ECO-CONT-01  docs/index.html  ACCEPTED  logo.jpg gardé comme repli og:image
ECO-SH-05    install.sh       TODO      deux mktemp sans trap
```

`ACCEPTED` fait taire cette règle pour ce fichier, et seulement pour lui. `TODO` reste visible : une dette assumée n'est pas une exemption. L'audit annonce combien de constats il a tus et où se trouve le fichier, donc rien ne disparaît sans trace. Le reste du fichier est de la prose libre, seules les lignes au bon format sont lues.

`.green-claude/ignore` sort des fichiers du périmètre, un motif par ligne :

```
skills/green-claude/scripts/test-eco-audit.sh
skills/green-claude/rules/
```

Une suite de tests et un corpus de règles **contiennent** du code fautif sans jamais l'exécuter. Les signaler est un faux positif par construction, et c'est celui qui a produit le plus de bruit pendant l'écriture de ce dépôt.

Les deux emplacements se surchargent par `GREEN_CLAUDE_DECISIONS` et `GREEN_CLAUDE_IGNORE`.

Ces hooks se câblent dans `~/.claude/settings.json`. Si on répond « o », `install.sh` les y ajoute (les autres réglages sont préservés et une sauvegarde du fichier d'origine est laissée en `settings.json.green-claude.bak`). Sans `jq` il affiche la config à coller à la main. Pour les retirer : supprimer les entrées `green-claude-*` du fichier.

---

## Options et configuration

### `eco-audit.sh`

| Commande | Effet |
|---|---|
| `eco-audit.sh <fichier>...` | Audit complet : un bloc par résultat avec `fichier:ligne`, recommandation, exemple corrigé et `Note` de la règle. |
| `eco-audit.sh --compact <fichier>...` | Une ligne par résultat : `[impact] ID titre — fichier:ligne — recommandation`. Le skill l’utilise d’abord, puis l’audit complet sur les fichiers retenus. |
| `eco-audit.sh --rules [nom...]` | Règles compactes d’une famille (`backend`, `ux`…), d’un langage (`python`), d’un fichier (`src/App.tsx`), `usage`, `tokens` ou `all`. Chaque ligne se termine par le critère RGESN de la règle (`[RGESN 4.1]`). Sans nom, liste ce qui existe. |
| `eco-audit.sh --list-rules [langage]` | Règles de démarche sans motif détectable, ou checklist complète d’un langage. |
| `eco-audit.sh --list-langs` | Langages couverts et leurs globs. |
| `eco-audit.sh -h`, `--help` | Usage. |

Codes de sortie : `0` quand l’audit a tourné, avec ou sans résultat ; `1` pour une erreur d’usage, une famille inconnue ou `jq` absent ; `2` quand un argument est un fichier illisible ou une option inconnue, et le script n’analyse rien.

Exemples, sur le fichier `views.py` montré dans *Mode économe* :

```console
$ bash skills/green-claude/scripts/eco-audit.sh --compact views.py
[High] ECO-BACK-06 Timeout and retry cap on every remote call — views.py:6 — Set a timeout on every outbound call, …
[High] ECO-PY-01 N+1 query on a walked queryset — views.py:4 — Load the associations you walk with select_related/prefetch_related …
[High] ECO-PY-02 Unbounded queryset materialised — views.py:4 — Paginate every exposed list; …
[Medium] ECO-PY-05 File read entirely into memory — views.py:7 — Iterate the file line by line, …
[Low] ECO-PY-07 String concatenation in a loop — views.py:5 — Accumulate in a list then ''.join(...), …
[Medium] ECO-PY-10 HTTP connections not reused — views.py:6 — Reuse a requests.Session (or a shared httpx client); …
6 ecodesign issue(s) found.

$ bash skills/green-claude/scripts/eco-audit.sh --rules python      # règles Python, une ligne chacune
$ bash skills/green-claude/scripts/eco-audit.sh --rules backend hosting
$ bash skills/green-claude/scripts/eco-audit.sh src/*.py templates/*.html   # audit complet de plusieurs fichiers

$ bash skills/green-claude/scripts/eco-audit.sh nope.py
File not found or unreadable: nope.py
Audit not run: nothing was analysed.
$ echo $?
2
```

### `eco-score.sh`

| Commande | Effet |
|---|---|
| `eco-score.sh [chemin...]` | Densité de résultats pondérée par l’impact, sur le dépôt courant par défaut. |
| `eco-score.sh --json [chemin...]` | Le même score sur une ligne JSON, pour l’historiser. |

### `eco-conformite.sh`

| Commande | Effet |
|---|---|
| `eco-conformite.sh [chemin...]` | Évaluation de maturité en écoconception (grille RGESN 2024) dans `CERTIFICAT-ECOCONCEPTION.md`, pour les fichiers suivis ou les chemins donnés. |
| `eco-conformite.sh --seuil N` | Seuil du verdict en % (60 par défaut). |
| `eco-conformite.sh --sortie FICHIER` | Fichier du certificat ; `-` l’écrit sur la sortie standard. |
| `eco-conformite.sh --init` | Écrit `.green-claude/conformite.json` avec une entrée vide par critère non évalué, sans certificat. |

### Variables d’environnement

Réglez-les dans le bloc `env` de `~/.claude/settings.json` pour les hooks et les commandes que lance Claude, ou dans le shell pour `git commit` et les audits manuels.

| Variable | Lue par | Effet | Défaut |
|---|---|---|---|
| `GREEN_CLAUDE_LEAN` | skill, hooks d’audit et brief | Mode économe : `report`, `brief`, `audit` ou `all` (voir *Mode économe*). | vide : tout actif |
| `GREEN_CLAUDE_STRICT` | hook pre-commit | `1` interrompt le commit quand l’audit trouve un résultat dans le contenu indexé ou ne peut pas le lire. | `0` : avertit sans bloquer |
| `GREEN_CLAUDE_DECISIONS` | `eco-audit.sh` | Chemin du registre de décisions. | `.green-claude/decisions.md` |
| `GREEN_CLAUDE_IGNORE` | `eco-audit.sh` | Chemin de la liste des fichiers exclus de l’audit. | `.green-claude/ignore` |
| `GREEN_CLAUDE_CACHE_DIR` | hooks de cache | Dossier des réponses `[cache]`. | `~/.cache/green-claude` |
| `GREEN_CLAUDE_SHA256_TOOL` | `eco-audit.sh` | Force `shasum` ou `sha256sum`. | le premier trouvé |
| `GREEN_CLAUDE_SOURCE_FILE`, `GREEN_CLAUDE_BASE_DIR` | hooks, usage interne | Chemin réel et dossier de base d’un fichier audité depuis une copie temporaire. Les hooks les renseignent. | renseignées par les hooks |

Exemples :

```bash
# Interrompre le commit quand le contenu indexé a des résultats (le hook avertit seulement par défaut) :
GREEN_CLAUDE_STRICT=1 git commit -m "feat: pagination"

# Ranger le registre de décisions et la liste d’exclusions dans un dossier partagé :
GREEN_CLAUDE_DECISIONS=docs/green/decisions.md GREEN_CLAUDE_IGNORE=docs/green/ignore \
    bash skills/green-claude/scripts/eco-audit.sh src/app.py
```

```json
{
  "env": {
    "GREEN_CLAUDE_LEAN": "report,audit",
    "GREEN_CLAUDE_CACHE_DIR": "/Users/me/.cache/green-claude"
  }
}
```

---

## Écrire ses propres règles

Le [guide de contribution](CONTRIBUTING.md) décrit le format JSON, les sources à citer, les détecteurs et les tests à lancer. Après une modification locale, relance `./install.sh` pour mettre à jour la copie installée.

---

## 🤝 Contribuer

1. **Fork** ce dépôt
2. Créez une branche (`git checkout -b feature/ma-regle`)
3. Ajoutez vos règles ou améliorations (`jq empty skills/green-claude/rules/*.json` pour valider le JSON)
4. Ouvrez une **Pull Request**

Les contributions les plus utiles : nouvelles règles d'audit sourcées (RGESN, GR491, GSF, WSG, ou une autre référence publique reconnue) avec leur `rgesn_ref`, corrections de patterns (faux positifs), traductions.

Détail complet du format des règles et du processus de PR : [CONTRIBUTING.md](CONTRIBUTING.md).

La participation suit le [code de conduite](CODE_OF_CONDUCT.md) et la
[gouvernance](GOVERNANCE.md) du projet. Consultez [SUPPORT.md](SUPPORT.md) pour
choisir le bon canal et [SECURITY.md](SECURITY.md) pour signaler une
vulnérabilité en privé.

---

## Releases

Les changements notables sont consignés dans le [changelog](CHANGELOG.md). Les
nouvelles releases utilisent des tags Semantic Versioning au format
`vMAJOR.MINOR.PATCH` ; les anciens tags conservent leur nom afin de ne casser
aucun lien. Une release taguée n'est publiée automatiquement qu'après
vérification de sa version, des tests et des archives produites.

---

## 🙏 Références

- [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/) : Référentiel Général d'Écoconception de Services Numériques (78 critères, 9 familles)
- [GR491](https://gr491.isit-europe.org/) : Guide de référence de conception responsable de services numériques (61 recommandations, 516 critères)
- [Green Software Foundation](https://greensoftware.foundation/) : patterns d'éco-conception logicielle
- [W3C Web Sustainability Guidelines](https://w3c.github.io/sustainableweb-wsg/) : recommandations de durabilité web (UX, développement, hébergement, stratégie)
- [YellowLabTools](https://github.com/YellowLabTools/YellowLabTools) : outil open source d'audit de qualité front-end, source de plusieurs seuils (DOM, CSS, polices)
- [Anthropic](https://www.anthropic.com/) : Claude et Claude Code

## Mainteneurs

- [Guillaume Gallon](https://github.com/gridboy) ([LinkedIn](https://www.linkedin.com/in/ggallon/)) — [Institut du Numérique Responsable](https://institutnr.org)

## Attribution et licences tierces

### Caveman

Quelques idées des règles NR-TOK ([`rules/tokens.json`](skills/green-claude/rules/tokens.json)) viennent du projet open source [Caveman](https://github.com/JuliusBrussee/caveman) (Copyright 2026 Julius Brussee, licence Apache 2.0). L’INR a remanié et réécrit ces règles pour les objectifs et les référentiels du Numérique Responsable.

Ce projet est indépendant de Caveman et de son auteur. La référence à Caveman n’implique aucune approbation, affiliation ou participation de sa part.

## Licence

Code : **Apache-2.0**. Règles et documentation : **CC BY 4.0**. Réutilisation, adaptation et usage commercial autorisés selon ces licences, avec conservation des mentions requises et attribution.

© 2026 Institut du Numérique Responsable. Auteur principal : Guillaume Gallon ; autres contributions : historique Git. Voir le [périmètre des licences](LICENSE) et les [crédits](skills/green-claude/NOTICE). Les sources tierces conservent leurs propres conditions.

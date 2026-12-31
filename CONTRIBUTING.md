# Contribuer à Green Claude

Merci de l'intérêt porté à ce projet. Les contributions les plus utiles sont les nouvelles règles d'audit sourcées, les corrections de faux positifs et les traductions.

En participant, vous acceptez le [code de conduite](CODE_OF_CONDUCT.md) et la
[gouvernance](GOVERNANCE.md). Les questions d'utilisation suivent
[SUPPORT.md](SUPPORT.md) et les vulnérabilités doivent être signalées en privé
selon [SECURITY.md](SECURITY.md).

> **Double authentification (2FA) obligatoire.** L'INR la demande à tous les membres et collaborateurs de ses dépôts, et la recommande à toute personne qui contribue. Activez-la sur votre compte GitHub : [mode d'emploi](https://docs.github.com/fr/authentication/securing-your-account-with-two-factor-authentication-2fa/configuring-two-factor-authentication).

## Avant de commencer

1. Forkez ce dépôt.
2. Créez une branche : `git checkout -b feature/ma-regle`.
3. Installez `jq` si ce n'est pas déjà fait (`brew install jq` / `sudo apt install jq`), utilisé pour valider le JSON des règles et pour le script d'audit.

## Ajouter une règle d'éco-conception

Les règles vivent dans `skills/green-claude/rules/ecoconception.json`, organisées par catégorie (une des 9 familles du RGESN 2024). Chaque règle suit ce format :

**Le texte des règles s'écrit en anglais** — `title`, `description`, `recommendation`, `note` et `tags` —, comme la sortie de l'audit. Deux exceptions gardent leur libellé français : `gr491_famille`, nom officiel d'une famille du GR491, et les citations littérales d'un référentiel français.

```json
{
  "id": "ECO-CATEGORY-01",
  "title": "Short rule title",
  "description": "What the rule checks and why it matters.",
  "impact": "High",
  "patterns": ["my_regex_pattern"],
  "exclude_patterns": ["already_applies_the_practice"],
  "recommendation": "What to do instead.",
  "example": {
    "bad":  "the faulty form, one or two lines",
    "good": "the corrected form, same shape"
  },
  "note": "What the pattern cannot see, and what a hit does not prove.",
  "rgesn_ref": "N.x",
  "gr491_famille": "Nom de la famille GR491",
  "three_u": ["useful"],
  "tags": ["keywords"]
}
```

- `example` (facultatif, vivement recommandé sur les règles à impact élevé) : `bad` et `good`, une ou deux lignes chacun. L'audit affiche `good` sous `Write`. Une recommandation en prose oblige à reconstruire la forme attendue à chaque signalement ; l'exemple l'évite. Un test échoue si une règle transverse à impact élevé et détectable n'en porte pas.
- `three_u` (facultatif) : à quel volet du cadre 3U de l'INR la règle répond, parmi `useful`, `usable` et `used`. Un service n'est sobre que s'il est utile, utilisable et utilisé, et les trois se tiennent : un service utile que personne ne peut utiliser n'est pas utilisé. C'est la grille de la revue de conception, avant qu'une ligne existe.
- `source_note` (obligatoire si la règle est adaptée d'un autre projet) : nommer le projet, la règle d'origine et sa licence. Green Codex est en CC BY 4.0, donc l'attribution est due, et un test vérifie qu'elle ne disparaît pas.

**Le texte des règles s'écrit en anglais**, motifs en ERE POSIX. Pas de `\s` ni de lookahead : `grep -E` ne les connaît pas partout, la négation vit dans `exclude_patterns`. Une règle sans `patterns` ni `detector` est une checklist : lui donner des `exclude_patterns` ou des `extensions` ne sert à rien, ils ne seront jamais lus, et un test le refuse.

- `patterns` : expressions régulières `grep -E` qui détectent le problème dans le code. Une liste vide fait de la règle une checklist de démarche/gouvernance, ignorée par l'audit automatique — sauf si un `detector` est défini (voir ci-dessous).
- `detector` (optionnel) : nom d'un détecteur dédié dans `scripts/detect-<nom>.awk`, pour les cas que grep ne peut pas voir car répartis sur plusieurs lignes (ex. `nested_loops` pour les boucles imbriquées). N'utilisez ce mécanisme que si `patterns` ne peut vraiment pas suffire.
- `enrich` (optionnel) : nom d'un script `scripts/inspect-<nom>.sh`, exécuté en plus de `patterns` (pas à la place) quand la règle a matché, pour ajouter une information réelle qu'un pattern texte ne peut pas donner (ex. `image` pour lire le poids/dimensions réels d'un fichier référencé). Doit rester best-effort : ne rien afficher plutôt que d'affirmer quelque chose de non vérifiable (fichier non résolvable, URL distante).
- `note` (optionnel) : mise en garde affichée dans le résultat de l'audit quand la règle matche (ex. faux positif connu, seuil, portée limitée). `eco-audit.sh` affiche `note`, ou à défaut `detector_note`/`enrich_note`, sur une ligne `Note`. Si votre règle a un piège d'interprétation connu, documentez-le ici plutôt que dans `SKILL.md` : l'info doit voyager avec le résultat de l'audit, pas vivre dans une liste séparée à tenir à jour à la main.
- `exclude_patterns` (facultatif) : motifs qui annulent une détection sur la même ligne. La règle ne se déclenche que s'il reste au moins une ligne détectée non exclue. Sert quand le motif cherché apparaît aussi dans du code correct : `Rails.cache.fetch` pose problème sans `expires_in`, pas avec.
- `exclude_file_patterns` (facultatif) : motifs qui annulent la règle pour tout le fichier. Sert quand le remède ne vit pas sur la ligne détectée mais ailleurs : un `setInterval` suspendu par un `visibilitychange` trente lignes plus bas applique déjà la recommandation, et une exclusion ligne à ligne ne peut pas le voir. À réserver aux motifs qui attestent vraiment de la bonne pratique — trop large, il rend la règle muette.
- `enrich_is_verdict` (facultatif, booléen) : à activer quand seule la mesure de `enrich` peut trancher. Détecter un `@font-face` ne dit rien en soi ; c'est le décompte des familles et le poids réel qui décident. Avec ce drapeau, une inspection sans résultat n'affiche rien au lieu de signaler la simple présence du motif — sans quoi la règle ne peut jamais être satisfaite.
- `impact` : `High`, `Medium` ou `Low`.
- `rgesn_ref` renvoie au critère officiel du [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/) ; utilisez le format `N.x` si la règle relève d'une famille sans correspondre à un critère unique.
- `gr491_famille` relie la règle au [GR491](https://gr491.isit-europe.org/).
- Sourcez toujours la règle : citez le RGESN, le GR491, le Green Software Foundation, ou une autre référence publique reconnue. Les règles maison sans source ne sont pas acceptées.

## Ajouter une règle propre à un langage

Les règles qui ne valent que pour un langage vivent dans `skills/green-claude/rules/langages/`, un fichier par langage (`python.json`, `sql.json`, `java.json`…). Même format de règle que ci-dessus, avec un bloc `metadata` qui déclare le périmètre :

```json
{
  "metadata": {
    "name": "Éco-conception Go",
    "description": "Ce que couvre le fichier.",
    "version": "1.0.0",
    "globs": "**/*.go",
    "extensions": ["go"],
    "count": 6,
    "type": "code_audit"
  },
  "categories": { }
}
```

Pour un nouveau langage, associez aussi l'extension dans `lang_file_for_ext()` (`skills/green-claude/scripts/eco-audit.sh`), sinon l'audit ne chargera jamais le fichier.

Ces règles ne sont testées que sur les fichiers de leur langage, ce qui autorise des motifs précis (`\\.iterrows\\(\\)`, `\\.parallelStream\\(\\)`) sans risque pour les autres. Écrivez-les pour ce langage seulement.

## Ajouter une pratique d’usage responsable

Les pratiques d’usage responsable de Claude Code vivent dans `skills/green-claude/rules/usage.json`. Une recommandation propre au projet doit être présentée comme telle. Toute citation ou attribution nominative exige une source primaire vérifiable et un lien précis. Si vous citez un outil tiers en exemple, vérifiez qu’il est open source et sous une licence permissive avant de l’ajouter.

## Ce que l'audit ne lit pas

Avant de chercher les motifs, `eco-audit.sh` retire les commentaires et, dans les fichiers de balisage, le texte rédigé : seuls l'intérieur des balises et les blocs `<script>`/`<style>` sont conservés. Un fichier qui *parle* d'autoplay ou de `SELECT *` n'en contient pas pour autant, et du code commenté ne s'exécute pas. Les détecteurs awk, eux, travaillent sur le fichier d'origine, dont ils ont besoin pour les numéros de ligne et la structure des blocs.

Écrivez donc vos motifs pour du code réel. Un motif qui repose sur un mot isolé (`vue`, `next`, `autoplay`) se déclenche sur de la prose française et sur des mots-clés de langage : ancrez-le dans sa syntaxe (`from "vue"`, `autoplay=`).

## Corriger un faux positif

Si un pattern regex déclenche l'audit à tort, ouvrez une PR qui resserre l'expression régulière et expliquez le cas limite rencontré dans la description de la PR.

## Vérifier son travail

Avant d'ouvrir une PR :

```bash
jq empty skills/green-claude/rules/*.json skills/green-claude/rules/langages/*.json
```

Ça valide que le JSON reste bien formé. Testez aussi le script d'audit sur un fichier contenant le motif que vous ciblez :

```bash
./skills/green-claude/scripts/eco-audit.sh chemin/vers/un/fichier
```

Si vous touchez à `eco-audit.sh`, `detect-nested-loops.awk` ou aux règles avec pattern/detector, faites aussi tourner la suite de tests dédiée — elle vérifie les cas positifs, les faux positifs à éviter, et la cohérence de `--list-rules` :

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
```

Pour les hooks, le routage des extensions ou le score, lancez aussi les tests d'intégration :

```bash
bash hooks/test-cache.sh
bash hooks/test-audit-entrypoints.sh
```

`audit-common.sh` partage la sélection des extensions à partir des métadonnées des règles. Lors de l'audit d'une copie temporaire, `GREEN_CLAUDE_SOURCE_FILE` conserve le chemin original pour le rapport, les exclusions et les décisions ; il exige un seul fichier en entrée. `GREEN_CLAUDE_BASE_DIR` sert à résoudre les ressources relatives.

## Maintenir la découverte du projet

Après une modification de version, des règles ou des pages publiques :

```bash
python3 scripts/sync-discovery.py
python3 scripts/sync-discovery.py --check
python3 scripts/test-discovery.py
```

Le générateur synchronise le sitemap, les métadonnées du dépôt (`.well-known/ai.json`), leur copie publique (`docs/ai.json`) et le JSON-LD de l'accueil. La CI refuse les fichiers générés périmés. `llms.txt` est un index documentaire destiné aux outils qui le lisent ; il ne garantit ni indexation ni classement.

GitHub Pages publie la branche `main`, dossier `/docs`, sous `/green-claude/`. Le chemin source `docs/languages/python.md` devient donc `/green-claude/languages/python.html`, et `docs/languages/README.md` devient `/green-claude/languages/`.

Après publication, vérifier les URL du sitemap puis soumettre `https://institut-du-numerique-responsable.github.io/green-claude/sitemap.xml` dans Google Search Console (et Bing Webmaster Tools si utilisé). La balise de vérification Google existante est conservée. L'accès à ces consoles dépend du compte propriétaire.

Le fichier `docs/robots.txt` est un modèle : sous `/green-claude/robots.txt`, il ne contrôle pas les robots. Pour qu'il soit pris en compte, l'organisation doit publier les directives à `https://institut-du-numerique-responsable.github.io/robots.txt`, depuis son site racine. L'absence de ce fichier n'interdit pas l'exploration.

`.github/search.yml` est un inventaire éditorial, pas une configuration reconnue par GitHub. La description, la page d'accueil et les topics du dépôt se règlent dans GitHub ou via son API.

Références : [sitemaps Google](https://developers.google.com/search/docs/crawling-indexing/sitemaps/build-sitemap), [emplacement de robots.txt](https://developers.google.com/crawling/docs/robots-txt/create-robots-txt), [qualité des données structurées](https://developers.google.com/search/docs/appearance/structured-data/sd-policies).

## Modifier le guide et le wiki

Les pages du guide vivent dans `docs/guide/fr/` et `docs/guide/en/`. GitHub Pages les publie. Après la fusion d'une PR qui les modifie, un mainteneur les recopie dans le wiki GitHub :

```bash
python3 scripts/publish-wiki.py          # liste les pages
python3 scripts/publish-wiki.py --push   # remplace le contenu du wiki
```

N'éditez pas le wiki en ligne : la copie suivante écrase ces changements.

## Ouvrir la Pull Request

Décrivez la source de la règle (lien vers le référentiel), l'impact attendu, et un exemple de code qui déclenche (ou corrige) le motif. Une PR par sujet plutôt qu'un gros lot de changements non liés.

## Usage de l'IA

Vous avez utilisé un outil d'IA pour préparer une issue, une pull request ou une analyse (audit, rapport, résultat de scan) ? Indiquez dans la description :

- l'outil et le modèle, avec sa version, par exemple « Claude Code, Claude Opus 5.6 » ou « Ollama, qwen3-coder 30B » ;
- son rôle : recherche, rédaction, code, traduction ou analyse ;
- ce que vous avez relu ou testé vous-même.

Sans IA, écrivez « aucune ». Vous restez responsable du contenu que vous proposez. Citez l'outil dans la description, sans l'ajouter comme auteur ou coauteur des commits.

## Publier une release

Les nouvelles releases suivent Semantic Versioning et utilisent exclusivement
des tags `vMAJOR.MINOR.PATCH`. Les anciens tags restent intacts afin de préserver
les liens existants.

Avant de fusionner une release :

1. mettez à jour `version` dans `.claude-plugin/plugin.json` ;
2. mettez à jour le frontmatter `version` de `skills/green-claude/SKILL.md` ;
3. ajoutez la section correspondante dans `CHANGELOG.md` ;
4. vérifiez leur cohérence et lancez les tests :

```bash
bash scripts/check-release-version.sh vX.Y.Z
bash scripts/test-release-version.sh
bash skills/green-claude/scripts/test-eco-audit.sh
bash hooks/test-cache.sh
bash hooks/test-audit-entrypoints.sh
```

Une fois le commit validé présent sur `main`, créez et poussez un tag annoté :

```bash
git tag -a vX.Y.Z -m "Green Claude vX.Y.Z"
git push origin vX.Y.Z
```

Le workflow `.github/workflows/release.yml` revalide le tag, exécute les suites
de tests, construit les archives Claude.ai/API et publie la release GitHub.

Publiez ensuite l'édition annuaire. L'annuaire de plugins d'Anthropic suit la
branche `annuaire`, dont la racine reprend le dossier `annuaire/` :

```bash
python3 scripts/build-directory-edition.py   # après toute modification de skills/green-claude/
bash scripts/publish-directory-branch.sh     # depuis main à jour
```

## Licences des contributions

Le code relève d’Apache-2.0 ; les règles et la documentation de CC BY 4.0, selon le [périmètre des licences](LICENSE). Ne proposez que des contributions pour lesquelles vous disposez des droits nécessaires et acceptez la licence applicable. Conservez les crédits et conditions des sources tierces ; signalez toute incompatibilité avant intégration. Les contributions ne transfèrent pas automatiquement leur copyright à l’INR.

Lors d’une redistribution, conservez les textes de licence et le [NOTICE](skills/green-claude/NOTICE). Pour les contenus CC BY, indiquez également les modifications apportées et conservez les attributions propres aux règles.

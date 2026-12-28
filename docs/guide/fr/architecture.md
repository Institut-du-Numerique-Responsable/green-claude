---
layout: guide
lang: fr
ref: architecture
order: 13
section: contributors
nav: "Architecture"
title: "L'architecture de Green Claude pour les contributeurs"
description: "Comment Green Claude est construit : le skill que lit Claude, les étapes du moteur d'audit en Bash, les hooks facultatifs et les fichiers générés."
---

Green Claude réunit un skill que Claude lit, un moteur d'audit écrit en Bash et quelques hooks facultatifs. Rien n'est compilé : Bash, awk et jq suffisent à l'exécution, et Python ne sert qu'à générer des documents. Cette page aide les contributeurs à trouver où intervenir et à comprendre certains choix.

## Où trouver quoi

| Dossier | Contenu |
| ------- | ------- |
| `skills/green-claude/SKILL.md` | Les instructions que Claude lit |
| `skills/green-claude/rules/` | Les règles, en JSON. L'audit les lit, les fiches par langage en dérivent |
| `skills/green-claude/scripts/` | L'audit, le score, l'évaluation RGESN et leurs tests |
| `skills/green-claude/references/` | Les référentiels que Claude ouvre selon la tâche |
| `hooks/` | Les scripts lancés par Claude Code ou Git |
| `docs/` | Le site, dont ce guide |
| `annuaire/` | L'édition Markdown pour l'annuaire de plugins d'Anthropic, générée |
| `scripts/` | Les générateurs et les contrôles de cohérence |

## Ce qui se passe pendant un audit

Pour chaque fichier, `eco-audit.sh` enchaîne cinq étapes :

1. Il choisit les règles d'après l'extension. Un `.tsx` charge ainsi celles de JavaScript, React, Solid et Angular.
2. Il retire les commentaires et, dans le HTML, le texte entre les balises, en gardant les numéros de ligne d'origine.
3. Il cherche les `patterns` avec `grep -E`. Quand un défaut s'étale sur plusieurs lignes, un détecteur `detect-*.awk` lit le fichier d'origine.
4. Pour les images et les polices, un script `inspect-*.sh` va lire le poids réel du fichier, s'il le trouve.
5. Il écarte les fichiers listés dans `.green-claude/ignore` et les défauts marqués `ACCEPTED` dans `.green-claude/decisions.md`.

Le moteur n'appelle jamais de modèle d'IA. Le même fichier donne donc toujours le même résultat, sans coûter de tokens. En contrepartie, un motif ne connaît pas le contexte : l'audit propose des candidats, et le champ `note` de chaque règle dit où elle peut se tromper.

## Les sorties de l'audit

Sans option, l'audit affiche le détail de chaque défaut. `--compact` le réduit à une ligne, pratique pour trier. `--findings` s'adresse à un programme et sépare par des tabulations l'état, la règle, le fichier, la ligne et le détail. C'est cette sortie que lit `eco-conformite.sh`, avant de rattacher les défauts aux critères grâce à `rgesn_ref`.

| Code de sortie | Sens |
| -------------- | ---- |
| `0` | L'audit a tourné, même s'il a trouvé des défauts |
| `1` | Erreur d'usage, ou `jq` absent |
| `2` | Fichier illisible ou option inconnue |

## Les hooks

Installer le plugin n'en active aucun. C'est à l'utilisateur de choisir ceux qu'il veut.

| Script | Événement | Particularité |
| ------ | --------- | ------------- |
| `green-claude-audit.sh` | `PostToolUse` sur `Write`, `Edit`, `MultiEdit` | Audite le texte ajouté. Sort avec le code 2 pour renvoyer les défauts à Claude |
| `green-claude-brief.sh` | `UserPromptSubmit` | Réagit aux demandes de code, se tait sur les questions |
| `green-claude-cache.sh`, `green-claude-cache-save.sh` | `UserPromptSubmit`, `Stop` | Concernent les demandes préfixées par `[cache] ` |
| `green-claude-pre-commit.sh` | Git `pre-commit` | Audite le contenu indexé, même si votre copie de travail diffère |

Le hook d'audit ne regarde que le texte ajouté. S'il relisait tout le fichier, Claude recevrait aussi les défauts qui existaient avant sa modification.

## Les fichiers générés

| Commande | Produit |
| -------- | ------- |
| `generate-language-docs.py` | `docs/languages/` |
| `sync-discovery.py` | `sitemap.xml`, `ai.json`, les métadonnées de la page d'accueil |
| `rgesn-crosswalk.py` | La table critère par règle de `references/rgesn-2024.md` |
| `build-directory-edition.py` | `annuaire/` |
| `publish-wiki.py` | Le wiki GitHub, à partir de `docs/guide/` |

Claude n'ouvre pas lui-même les fichiers JSON des règles : il en demande une vue compacte, langage par langage, avec une option comme `--rules python`, ce qui évite de remplir son contexte pour rien.

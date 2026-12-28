---
layout: guide
lang: fr
ref: architecture
order: 13
section: contributors
nav: "Architecture"
title: "Architecture de Green Claude : skill, moteur d'audit et hooks"
description: "Organisation du dépôt, étapes du moteur d'audit eco-audit.sh, hooks et fichiers générés : le fonctionnement interne pour les contributeurs."
---

Green Claude réunit trois éléments : un skill que Claude lit, un moteur d'audit en Bash et des hooks facultatifs. Cette page décrit leurs dossiers, le parcours d'un audit et les choix de conception.

## Le dépôt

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

Le projet n'a pas d'étape de compilation. Il utilise Bash, awk et jq à l'exécution, et Python pour les générateurs.

## Le parcours d'un audit

`eco-audit.sh` traite un fichier en cinq étapes :

1. **Choix des règles.** L'extension désigne les langages. Un `.tsx` charge JavaScript, React, Solid et Angular.
2. **Nettoyage.** Le script retire les commentaires et, dans le HTML, le texte entre les balises. Il garde les numéros de ligne d'origine.
3. **Détection.** `grep -E` cherche les `patterns`. Un détecteur `detect-*.awk` lit le fichier d'origine quand un défaut couvre plusieurs lignes.
4. **Mesure.** Pour les images et les polices, un script `inspect-*.sh` lit le poids réel du fichier quand il le trouve.
5. **Filtrage.** Le script retire les fichiers de `.green-claude/ignore` et les défauts `ACCEPTED` de `.green-claude/decisions.md`.

## Les sorties

| Option | Pour |
| ------ | ---- |
| aucune | Lire le détail de chaque défaut |
| `--compact` | Trier : une ligne par défaut |
| `--findings` | Un programme : état, règle, fichier, ligne et détail, séparés par des tabulations |

`eco-conformite.sh` lit `--findings`, puis rattache les défauts aux critères par `rgesn_ref`.

Codes de sortie de l'audit : `0` s'il a tourné, même avec des défauts ; `1` pour une erreur d'usage ou `jq` absent ; `2` pour un fichier illisible ou une option inconnue.

## Les hooks

| Script | Événement | Particularité |
| ------ | --------- | ------------- |
| `green-claude-audit.sh` | `PostToolUse` sur `Write`, `Edit`, `MultiEdit` | Audite le texte ajouté. Sort avec le code 2 pour renvoyer les défauts à Claude |
| `green-claude-brief.sh` | `UserPromptSubmit` | Réagit aux demandes de code, se tait sur les questions |
| `green-claude-cache.sh`, `green-claude-cache-save.sh` | `UserPromptSubmit`, `Stop` | Concernent les demandes préfixées par `[cache] ` |
| `green-claude-pre-commit.sh` | Git `pre-commit` | Audite le contenu indexé, même si votre copie de travail diffère |

Le hook d'audit lit le texte ajouté plutôt que le fichier entier. Claude ne reçoit donc pas les défauts qui existaient avant sa modification.

## Les fichiers générés

| Commande | Produit |
| -------- | ------- |
| `generate-language-docs.py` | `docs/languages/` |
| `sync-discovery.py` | `sitemap.xml`, `ai.json`, les métadonnées de la page d'accueil |
| `rgesn-crosswalk.py` | La table critère par règle de `references/rgesn-2024.md` |
| `build-directory-edition.py` | `annuaire/` |
| `publish-wiki.py` | Le wiki GitHub, à partir de `docs/guide/` |

## Des choix à connaître

- **Aucun modèle dans la détection.** Le même fichier donne le même résultat, sans coût en tokens.
- **Des candidats, pas des verdicts.** Un motif ne connaît pas le contexte. Le champ `note` donne ses limites.
- **Des règles chargées à la demande.** Claude lit une vue compacte (`--rules python`), pas les fichiers JSON.
- **Des hooks facultatifs.** L'installation du plugin n'en active aucun.

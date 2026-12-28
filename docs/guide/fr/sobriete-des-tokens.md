---
layout: guide
lang: fr
ref: tokens
order: 8
section: users
nav: "Sobriété des tokens"
title: "Réduire les tokens consommés par Claude Code"
description: "Pourquoi une session Claude Code grossit, quelles habitudes la gardent légère, et comment les 30 règles NR-TOK de Green Claude y contribuent."
---

Un assistant de code a lui aussi un coût. À chaque échange, Claude traite votre demande, les fichiers qu'il a lus, la sortie des commandes et sa propre réponse. Moins il y a de tokens à traiter, moins il y a de calcul. Green Claude y consacre 30 règles, nommées NR-TOK, et 13 conseils d'usage.

## Ce que vous pouvez faire

Une grande partie se joue dans votre façon de travailler. Une conversation garde tout ce qui s'y est dit : si vous passez à un autre sujet sans repartir de zéro, Claude continue de traîner l'historique du précédent. Tapez `/clear` quand vous changez de tâche. Si la tâche est longue et que vous avez besoin du contexte, `/compact`, suivi de ce qu'il faut garder, en conserve l'essentiel.

Quand Claude part dans une mauvaise direction, le corriger message après message alourdit la session. Il vaut souvent mieux revenir en arrière avec `/rewind` et reformuler. Et si vous répétez la même correction d'une session à l'autre, écrivez-la une bonne fois dans `CLAUDE.md`.

La précision aide aussi. Si vous savez quel fichier est concerné, nommez-le, et Claude n'aura pas à le chercher. Si vous attendez un résultat précis, donnez la commande qui permet de le vérifier.

## Ce que les règles demandent à Claude

| Famille | Règles | Exemple |
| ------- | ------ | ------- |
| Réponses | NR-TOK-001 à 006 | Répondre d'abord, sans conclusion redondante |
| Contexte | NR-TOK-007 à 014 | Chercher avant de lire un fichier entier |
| Opérations | NR-TOK-015 à 022 | Trouver la cause avant de modifier |
| Modèles | NR-TOK-023 à 026 | Choisir un modèle à la taille de la tâche |
| Qualité et mesure | NR-TOK-027 à 030 | Ne jamais échanger la sécurité contre des tokens |

La dernière famille pose une limite : économiser des tokens ne justifie pas de bâcler le travail. Pour lire les 30 règles :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules tokens
```

## Le mode économe

Green Claude ajoute lui-même du texte à vos sessions, avec ses rappels et ses explications. C'est utile au début, moins quand vous connaissez les règles. Vous pouvez alors le rendre plus discret dans `~/.claude/settings.json`, puis relancer Claude Code :

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "report,audit" }
}
```

| Valeur | Ce que vous coupez |
| ------ | ------------------ |
| `report` | Le bilan à la fin de chaque tâche |
| `brief` | Le rappel des trois questions avant une demande de code |
| `audit` | Le détail des résultats du hook d'audit, qui garde une ligne par défaut |
| `all` | Les trois |

Les défauts détectés restent les mêmes.

## Pourquoi nous n'affichons pas de CO₂

Convertir des tokens en grammes de CO₂ serait tentant, mais le résultat dépend du cache, de la taille du modèle, du matériel et de l'électricité utilisée, que nous ne connaissons pas. Green Claude ne donne donc aucun chiffre. Si un outil vous en propose un, demandez comment il a été calculé.

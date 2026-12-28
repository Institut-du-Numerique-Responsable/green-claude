---
layout: guide
lang: fr
ref: tokens
order: 8
section: users
nav: "Sobriété des tokens"
title: "Réduire les tokens consommés par Claude Code"
description: "Les 30 règles NR-TOK de l'INR, les bons gestes dans Claude Code et le mode économe de Green Claude pour des sessions plus courtes."
---

Claude traite des tokens à chaque échange : votre demande, les fichiers lus, les sorties de commandes, sa réponse. Moins de tokens, c'est moins de calcul. Green Claude contient 30 règles sur ce sujet, nommées NR-TOK, et 13 pratiques d'usage.

## Vos gestes

| Situation | Geste |
| --------- | ----- |
| Vous changez de tâche | Tapez `/clear` |
| Vous continuez une longue tâche liée | Tapez `/compact` suivi de ce qu'il faut garder |
| Claude part dans une mauvaise direction | Revenez en arrière avec `/rewind`, puis reformulez |
| Vous répétez la même correction | Écrivez la règle dans `CLAUDE.md` |
| Vous savez quel fichier est concerné | Nommez-le dans la demande |
| Vous attendez un résultat précis | Donnez la commande qui le vérifie |

## Les règles que Claude suit

| Famille | Règles | Exemple |
| ------- | ------ | ------- |
| Réponses | NR-TOK-001 à 006 | Répondre d'abord, sans conclusion redondante |
| Contexte | NR-TOK-007 à 014 | Chercher avant de lire un fichier entier |
| Opérations | NR-TOK-015 à 022 | Trouver la cause avant de modifier |
| Modèles | NR-TOK-023 à 026 | Choisir un modèle à la taille de la tâche |
| Qualité et mesure | NR-TOK-027 à 030 | Ne jamais échanger la sécurité contre des tokens |

Pour les lire toutes :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules tokens
```

## Le mode économe

Green Claude ajoute lui-même du texte à vos sessions. Ce texte aide au début. Quand vous connaissez les règles, coupez-le dans `~/.claude/settings.json`, puis relancez Claude Code :

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "report,audit" }
}
```

| Valeur | Ce que vous coupez |
| ------ | ------------------ |
| `report` | Le bilan à la fin de chaque tâche |
| `brief` | Le rappel des trois questions avant une demande de code |
| `audit` | Le détail des résultats du hook d'audit. Il garde une ligne par défaut |
| `all` | Les trois |

La détection ne change pas.

## Tokens et carbone

Green Claude ne convertit pas les tokens en grammes de CO₂. Le cache, la taille du modèle, le matériel et l'électricité utilisée pèsent trop sur le résultat. Méfiez-vous d'un chiffre donné sans méthode.

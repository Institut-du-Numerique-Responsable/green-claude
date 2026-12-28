---
layout: guide
lang: fr
ref: faq
order: 10
section: users
nav: "Questions fréquentes"
title: "Green Claude : vos questions fréquentes"
description: "Règles ignorées, faux positifs, confidentialité du code, tokens, usage commercial, conformité RGESN : les réponses aux questions sur Green Claude."
---

Vous trouverez ici les réponses aux questions qui reviennent souvent sur Green Claude : pourquoi Claude ignore parfois les règles, que faire d'un faux positif, où va votre code, ce que l'outil consomme et ce qu'il permet de dire sur le RGESN. Si la vôtre n'y est pas, les liens en bas de page vous permettent de nous écrire.

## Pourquoi Claude n'applique-t-il pas les règles ?

Parce que c'est lui qui décide de les charger, et qu'il n'y pense pas toujours. Le plus simple est de lui dire « applique Green Claude ». Pour ne pas avoir à le répéter, [ajoutez une ligne à votre `CLAUDE.md`](recettes.md#charger-les-règles-plus-souvent). Vous pouvez aussi activer le [hook d'audit](bien-demarrer.md#auditer-automatiquement-ce-que-claude-écrit), qui contrôle le code quoi que Claude ait décidé.

## Pourquoi l'audit ne démarre-t-il pas ?

Le plus souvent, il manque `jq`. Tapez `jq --version` : si la commande est inconnue, installez-le avec `brew install jq` ou `sudo apt install jq`.

## Que faire si l'audit affiche `File not found or unreadable` ?

Vérifiez le chemin : il est faux, ou il désigne un dossier alors que `eco-audit.sh` attend des fichiers. Pour examiner tout un dépôt, utilisez plutôt `eco-score.sh`.

## Que faire si l'audit signale du code correct ?

[Notez votre décision](recettes.md#accepter-un-défaut) dans le projet pour ne plus voir ce résultat. L'audit cherche des motifs et il lui arrive de se tromper. Si la règle vous paraît mal conçue, [signalez-nous le faux positif](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose) : c'est ainsi que nous l'améliorons.

## Pourquoi le skill apparaît-il deux fois ?

Vous avez sans doute installé le plugin alors qu'une copie existait déjà dans `~/.claude/skills/green-claude`. Gardez le plugin et supprimez la copie.

## Pourquoi mon hook ignore-t-il les nouveautés ?

Parce qu'il s'agit d'une copie. `install.sh` place les hooks dans `~/.claude/hooks/`, et mettre à jour le dépôt ne les modifie pas. Relancez `./install.sh` après chaque mise à jour.

## Green Claude envoie-t-il mon code quelque part ?

Non. Les scripts d'audit tournent sur votre machine, sans appel réseau ni télémétrie. Claude Code, en revanche, transmet votre code à Anthropic comme dans n'importe quelle session, avec ou sans Green Claude. La [page confidentialité](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/PRIVACY.md) donne le détail.

## Green Claude consomme-t-il des tokens ?

Oui. Le fichier `SKILL.md` ajoute environ 22 Ko au contexte, et Claude lit les résultats de l'audit. La détection elle-même n'en consomme pas, puisqu'elle ne fait appel à aucun modèle. Pour réduire le reste, voyez [Sobriété des tokens](sobriete-des-tokens.md).

## Mon projet est-il conforme au RGESN si l'audit ne trouve rien ?

On ne peut pas le conclure. Beaucoup de critères portent sur l'organisation, l'hébergement ou la conception du service, et l'audit ne lit que le code. La page [Évaluer un projet](evaluer-un-projet-rgesn.md) explique comment prendre en compte le reste.

## Puis-je utiliser Green Claude pour des clients ?

Oui, l'usage commercial est autorisé. Le code est sous licence Apache-2.0, les règles et la documentation sous CC BY 4.0. Si vous redistribuez le projet, conservez les mentions et l'attribution. Le texte complet est dans la [licence](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/LICENSE).

## Existe-t-il une version pour d'autres assistants ?

Oui. L'INR maintient [Green Skill](https://github.com/Institut-du-Numerique-Responsable/green-skill), une version portable des règles pour plusieurs assistants.

## Où poser une autre question ?

Pour une question d'utilisation, [ouvrez une discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions). Pour un bug ou une idée de règle, [ouvrez une issue](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose). Si vous pensez avoir trouvé une faille de sécurité, n'en parlez pas dans une issue publique et suivez la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md).

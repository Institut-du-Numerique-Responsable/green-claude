---
layout: guide
lang: fr
ref: faq
order: 10
section: users
nav: "Questions fréquentes"
title: "Questions fréquentes sur Green Claude"
description: "Faux positifs, tokens, confidentialité, licence, conformité RGESN : les réponses aux questions courantes sur Green Claude."
---

Cette page répond aux questions courantes sur Green Claude : règles non appliquées, audit en panne, faux positifs, confidentialité, tokens et conformité au RGESN.

## Pourquoi Claude n'applique-t-il pas les règles ?

Claude choisit de charger ou non le skill. Demandez-lui « applique Green Claude », ou [ajoutez une ligne à votre `CLAUDE.md`](recettes.md#charger-les-règles-plus-souvent). Le [hook d'audit](bien-demarrer.md#4-auditer-chaque-écriture-facultatif) vérifie le code sans attendre ce choix.

## Pourquoi l'audit ne démarre-t-il pas ?

Vérifiez que `jq` répond : `jq --version`. Sinon, installez-le avec `brew install jq` ou `sudo apt install jq`.

## Que faire si l'audit affiche `File not found or unreadable` ?

Vous avez donné un dossier ou un chemin faux. `eco-audit.sh` attend des fichiers. Pour un dépôt entier, utilisez `eco-score.sh`.

## Que faire si l'audit signale du code correct ?

L'audit cherche des motifs et peut se tromper. [Notez votre décision](recettes.md#accepter-un-défaut) pour ne plus voir ce résultat, puis [signalez le faux positif](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose).

## Pourquoi le skill apparaît-il deux fois ?

Vous avez installé le plugin et une copie dans `~/.claude/skills/green-claude`. Gardez le plugin et supprimez la copie.

## Pourquoi mon hook ignore-t-il les nouveautés ?

`install.sh` copie les hooks dans `~/.claude/hooks/`. Après une mise à jour du dépôt, relancez `./install.sh`.

## Green Claude envoie-t-il mon code quelque part ?

Non. Les scripts d'audit tournent sur votre machine, sans appel réseau ni télémétrie. Claude Code envoie votre code à Anthropic, comme dans toute session. Voir la [page confidentialité](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/PRIVACY.md).

## Green Claude consomme-t-il des tokens ?

Oui : `SKILL.md` ajoute environ 22 Ko au contexte, et Claude lit les résultats de l'audit. La détection n'en consomme pas. La page [Sobriété des tokens](sobriete-des-tokens.md) explique comment réduire le reste.

## Mon projet est-il conforme au RGESN si l'audit ne trouve rien ?

Vous ne pouvez pas le conclure. Beaucoup de critères portent sur l'organisation, l'hébergement ou la conception, que l'audit ne voit pas.

## Puis-je utiliser Green Claude pour des clients ?

Oui. Les licences Apache-2.0 (code) et CC BY 4.0 (règles et documentation) autorisent l'usage commercial. Si vous redistribuez le projet, conservez les mentions et l'attribution. Voir la [licence](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/LICENSE).

## Existe-t-il une version pour d'autres assistants ?

L'INR développe [regles-ecoconception-ia](https://github.com/Institut-du-Numerique-Responsable/regles-ecoconception-ia), une version portable des règles.

## Où poser une autre question ?

- Question d'utilisation : [ouvrir une discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions)
- Bug ou nouvelle règle : [ouvrir une issue](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose)
- Faille de sécurité : suivez la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md), sans issue publique

---
layout: guide
lang: fr
ref: contributing
order: 11
section: contributors
nav: "Contribuer"
title: "Contribuer à Green Claude, avec ou sans code"
description: "Signaler un faux positif, proposer une règle sourcée, corriger le guide ou le traduire : comment participer à Green Claude et ouvrir une pull request."
---

Il y a plusieurs façons d'aider Green Claude, et toutes ne demandent pas d'écrire du code. Un faux positif bien décrit nous est très utile, tout comme une phrase obscure corrigée dans ce guide. Si vous voulez aller plus loin, vous pouvez proposer une règle, à condition qu'elle s'appuie sur une source publique.

## Signaler ou proposer

Pour un résultat d'audit qui vous semble faux, [ouvrez une issue](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose) avec un exemple de code aussi court que possible. Pour une question ou une idée encore floue, préférez une [discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions). Une faille de sécurité se signale en privé, en suivant la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md).

Une erreur dans ce guide se corrige directement dans `docs/guide/`, avec une pull request. Et si vous avez une règle en tête, la page [Écrire une règle](ecrire-une-regle.md) vous accompagne du choix de la source jusqu'aux tests.

## Préparer votre poste

Vous aurez besoin de `bash`, `jq`, `python3` et `ruby`. Forkez le dépôt, puis clonez votre copie et créez une branche :

```bash
git clone https://github.com/VOTRE-COMPTE/green-claude.git
cd green-claude
git checkout -b feature/ma-regle
```

Les scripts doivent fonctionner avec Bash 3.2, la version livrée avec macOS. Cela exclut les tableaux associatifs et les options propres aux outils GNU.

## Lancer les tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
bash skills/green-claude/scripts/test-eco-conformite.sh
bash hooks/test-audit-entrypoints.sh
bash hooks/test-cache.sh
python3 scripts/test-discovery.py
```

L'intégration continue relance ces tests sur chaque pull request, avec d'autres contrôles de cohérence. Les lancer chez vous d'abord vous évite d'attendre pour découvrir une erreur.

## Ouvrir la pull request

Un seul sujet par pull request : la relecture est plus rapide, et un point qui fait débat ne bloque pas les autres. Si vous proposez une règle, citez sa source (RGESN, GR491 ou une autre référence publique reconnue) et montrez deux exemples, un code qui la déclenche et un code correct qui ne la déclenche pas. Un mainteneur relira votre proposition une fois la CI passée.

## Modifier ou traduire ce guide

Les pages se trouvent dans `docs/guide/fr/` et `docs/guide/en/`. Le site les publie, et un mainteneur les recopie ensuite dans le wiki GitHub. Travaillez toujours sur les fichiers du dépôt, car la copie suivante efface ce qui a été modifié directement dans le wiki.

Chaque page existe en français et en anglais, et les deux versions portent le même `ref` dans leur en-tête. Un test signale une traduction manquante. Si vous ajoutez une page, lancez `python3 scripts/sync-discovery.py` pour mettre à jour le sitemap. Après la fusion, un mainteneur publie le wiki avec `python3 scripts/publish-wiki.py --push`.

## Licence et vie du projet

Le code est publié sous licence Apache-2.0, les règles et la documentation sous CC BY 4.0. En participant, vous acceptez le [code de conduite](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CODE_OF_CONDUCT.md) et la [gouvernance](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/GOVERNANCE.md) du projet. Le [guide de contribution](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md) donne plus de détails, y compris sur la publication d'une version.

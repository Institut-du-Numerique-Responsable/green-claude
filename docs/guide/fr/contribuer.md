---
layout: guide
lang: fr
ref: contributing
order: 11
section: contributors
nav: "Contribuer"
title: "Contribuer à Green Claude"
description: "Signaler un faux positif, proposer une règle d'écoconception, corriger une page du guide ou traduire : par où commencer et comment ouvrir une PR."
---

Vous pouvez aider Green Claude en signalant un faux positif, en proposant une règle sourcée ou en corrigeant ce guide. Cette page va du choix d'une contribution à la pull request.

## Choisir une contribution

| Vous avez | Faites |
| --------- | ------ |
| Un résultat d'audit faux | [Signalez un faux positif](https://github.com/Institut-du-Numerique-Responsable/green-claude/issues/new/choose), avec un exemple minimal |
| Une idée de règle et une source publique | Lisez [Écrire une règle](ecrire-une-regle.md) |
| Une erreur dans ce guide | Corrigez la page dans `docs/guide/` et ouvrez une PR |
| Une question | [Ouvrez une discussion](https://github.com/Institut-du-Numerique-Responsable/green-claude/discussions) |
| Une faille de sécurité | Suivez la [politique de sécurité](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/SECURITY.md), sans issue publique |

## Préparer votre poste

Il vous faut `bash`, `jq`, `python3` et `ruby`. Forkez le dépôt, puis :

```bash
git clone https://github.com/VOTRE-COMPTE/green-claude.git
cd green-claude
git checkout -b feature/ma-regle
```

Les scripts tournent sous Bash 3.2, la version livrée avec macOS. Évitez les tableaux associatifs et les options propres à GNU.

## Lancer les tests

```bash
bash skills/green-claude/scripts/test-eco-audit.sh
bash skills/green-claude/scripts/test-eco-conformite.sh
bash hooks/test-audit-entrypoints.sh
bash hooks/test-cache.sh
python3 scripts/test-discovery.py
```

La CI lance ces tests sur chaque PR, avec d'autres contrôles de cohérence.

## Ouvrir la pull request

1. Traitez un seul sujet par PR.
2. Citez la source de votre règle : RGESN, GR491, ou une autre référence publique reconnue.
3. Montrez un code qui déclenche la règle et un code correct qui ne la déclenche pas.
4. Attendez la CI et la relecture d'un mainteneur.

## Modifier ou traduire ce guide

Les pages vivent dans `docs/guide/fr/` et `docs/guide/en/`. Le site les publie, et un mainteneur les recopie dans le wiki GitHub. Modifiez les fichiers du dépôt : la prochaine copie écrase toute édition faite dans le wiki.

- Chaque page existe dans les deux langues, avec le même `ref` dans l'en-tête. Un test refuse une traduction manquante.
- Après l'ajout d'une page, lancez `python3 scripts/sync-discovery.py` pour mettre à jour le sitemap.
- Après la fusion, un mainteneur lance `python3 scripts/publish-wiki.py --push`.

## Licence et règles de vie

Le code suit la licence Apache-2.0, les règles et la documentation CC BY 4.0. En participant, vous acceptez le [code de conduite](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CODE_OF_CONDUCT.md) et la [gouvernance](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/GOVERNANCE.md).

Le [guide de contribution](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/CONTRIBUTING.md) décrit aussi la publication d'une version.

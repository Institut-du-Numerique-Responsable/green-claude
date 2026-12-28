---
layout: guide
lang: fr
ref: start
order: 2
section: users
nav: "Bien démarrer"
title: "Installer Green Claude dans Claude Code"
description: "Installez le plugin d'écoconception Green Claude, faites une première demande à Claude Code et auditez un fichier."
---

Green Claude s'installe dans Claude Code avec deux commandes `/plugin`. Claude applique ensuite les règles d'écoconception pendant qu'il écrit, et vous pouvez lui demander l'audit d'un fichier.

## 1. Installer

Il vous faut [Claude Code](https://claude.com/claude-code), et `jq` pour l'audit (`brew install jq` ou `sudo apt install jq`).

Dans Claude Code, tapez ces deux commandes :

```
/plugin marketplace add Institut-du-Numerique-Responsable/green-claude
/plugin install green-claude@green-claude
```

Vous utilisez Claude.ai ou l'API ? Suivez [cette section du README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md#claudeai-et-api-claude).

## 2. Travailler comme d'habitude

Demandez votre fonctionnalité à Claude. Il décide lui-même de charger les règles. Pour être sûr qu'il les applique, dites-le :

> Ajoute une page qui liste les commandes. Applique Green Claude.

## 3. Auditer un fichier

> Audit éco-conception de `src/api.js`

Claude lance l'audit et commente les résultats. La page [Lire un audit](lire-un-audit.md) vous aide à les trier.

## 4. Auditer chaque écriture (facultatif)

Le plugin n'active aucun hook. Pour auditer chaque fichier de code que Claude écrit, clonez le dépôt et lancez l'installateur :

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
cd ~/green-claude
./install.sh
```

Répondez `o` à la question sur le hook d'audit, puis redémarrez Claude Code. L'installateur détecte le plugin et ne copie pas le skill une seconde fois.

## Ensuite

- [Comment ça marche](comment-ca-marche.md)
- [Recettes](recettes.md) : score d'un dépôt, pre-commit, décisions d'équipe
- [Évaluer un projet](evaluer-un-projet-rgesn.md) face au RGESN 2024
- [Tuto pour une première demande, sans écrire de code](https://institut-du-numerique-responsable.github.io/green-claude/)

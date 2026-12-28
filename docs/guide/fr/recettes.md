---
layout: guide
lang: fr
ref: recipes
order: 5
section: users
nav: "Recettes"
title: "Green Claude : les commandes d'audit à copier"
description: "Auditer un fichier, noter un dépôt entier, accepter un défaut, contrôler chaque commit : les commandes Green Claude expliquées et prêtes à copier."
---

Cette page rassemble les commandes Green Claude dont vous aurez besoin au quotidien, de l'audit d'un fichier au contrôle de chaque commit. Vous pouvez aussi demander la même chose à Claude avec vos propres mots ; les commandes sont pratiques quand vous travaillez sans lui, ou dans un script.

Elles supposent que le dépôt est cloné dans `~/green-claude` et que vous vous trouvez à la racine de votre projet. Si ce n'est pas encore fait :

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
```

## Auditer des fichiers

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh src/api.js src/app.py
```

La commande attend des fichiers et refuse les dossiers. Si le détail vous encombre, ajoutez `--compact` avant les noms de fichiers pour n'avoir qu'une ligne par résultat.

## Lire les règles d'un langage

Avant d'écrire du Python, vous voudrez peut-être savoir ce que l'audit y cherche :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules python
```

## Mesurer un dépôt entier

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-score.sh
```

Vous obtenez une densité de défauts pour tout le dépôt. Avec `--json`, le résultat tient sur une ligne, que vous pouvez conserver pour suivre l'évolution dans le temps.

## Situer un projet face au RGESN

Une partie des critères ne se voit pas dans le code. Cette première commande crée le fichier `.green-claude/conformite.json`, où vous les renseignez avec une justification. Un critère que vous déclarez `conforme` demande en plus une preuve.

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

Une fois le fichier rempli, lancez l'évaluation :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

Le résultat est écrit dans `CERTIFICAT-ECOCONCEPTION.md`. Pour comprendre ce que veulent dire les statuts, voyez [Évaluer un projet](evaluer-un-projet-rgesn.md).

## Accepter un défaut

Parfois, l'audit a raison sur le principe, mais vous avez une bonne raison de laisser le code tel quel. Notez-le dans `.green-claude/decisions.md`, à la racine de votre projet, avec la règle, le fichier et le motif :

```
ECO-CONT-01  docs/index.html  ACCEPTED  logo.jpg gardé comme repli og:image
ECO-SH-05    install.sh       TODO      deux mktemp sans trap
```

`ACCEPTED` masque la règle pour ce fichier seulement. `TODO` la laisse visible : c'est un pense-bête pour un défaut que vous comptez corriger plus tard.

## Exclure des fichiers

Certains fichiers n'ont pas à être audités, comme des données de test ou du code tiers. Listez-les dans `.green-claude/ignore`, avec un motif par ligne :

```
tests/fixtures/
```

## Auditer avant chaque commit

Ce hook Git contrôle ce que vous vous apprêtez à committer, que le code vienne de Claude ou de vous :

```bash
cp -i ~/green-claude/hooks/green-claude-pre-commit.sh .git/hooks/pre-commit
```

L'option `-i` vous demande confirmation si un hook existe déjà, pour ne pas l'écraser. Le hook s'appuie sur l'audit du plugin ou du skill installé ; s'il ne le trouve pas, il ne fait rien.

Par défaut, il se contente d'avertir et laisse passer le commit. Si vous préférez qu'il bloque en cas de défaut, passez en mode strict :

```bash
GREEN_CLAUDE_STRICT=1 git commit -m "Ajoute la pagination"
```

## Raccourcir les messages

Quand vous connaissez bien les règles, les explications de Green Claude deviennent répétitives. Vous pouvez les réduire dans `~/.claude/settings.json`, puis relancer Claude Code :

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "all" }
}
```

L'audit détecte toujours les mêmes défauts, il en parle simplement moins. Le README décrit [les autres valeurs possibles](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md#mode-économe).

## Charger les règles plus souvent

Si Claude oublie régulièrement Green Claude, une ligne dans votre `CLAUDE.md` lui rappelle quand l'utiliser. Le README en propose [une toute prête](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md#charger-le-skill-au-bon-moment--une-ligne-dans-claudemd).

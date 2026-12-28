---
layout: guide
lang: fr
ref: recipes
order: 5
section: users
nav: "Recettes"
title: "Commandes d'audit d'écoconception prêtes à copier"
description: "Auditer des fichiers, noter un dépôt, accepter un défaut, brancher un pre-commit : les commandes Green Claude à copier."
---

Les commandes supposent un clone de Green Claude dans `~/green-claude` :

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
```

Lancez-les depuis la racine de votre projet. Vous pouvez aussi demander la même chose à Claude avec vos mots.

## Auditer des fichiers

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh src/api.js src/app.py
```

Ajoutez `--compact` avant les fichiers pour obtenir une ligne par résultat. La commande attend des fichiers, pas un dossier.

## Lire les règles d'un langage

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-audit.sh --rules python
```

## Mesurer un dépôt entier

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-score.sh
```

Ajoutez `--json` pour obtenir une ligne à conserver dans un historique.

## Situer un projet face au RGESN

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh --init
```

La commande crée `.green-claude/conformite.json`. Remplissez les critères que le code ne montre pas, avec une justification. Un critère `conforme` demande aussi une preuve. Puis :

```bash
bash ~/green-claude/skills/green-claude/scripts/eco-conformite.sh
```

Le résultat arrive dans `CERTIFICAT-ECOCONCEPTION.md`. La page [Évaluer un projet](evaluer-un-projet-rgesn.md) explique les statuts et le calcul.

## Accepter un défaut

Créez `.green-claude/decisions.md` à la racine de votre projet :

```
ECO-CONT-01  docs/index.html  ACCEPTED  logo.jpg gardé comme repli og:image
ECO-SH-05    install.sh       TODO      deux mktemp sans trap
```

`ACCEPTED` masque cette règle pour ce fichier. `TODO` la laisse visible.

## Exclure des fichiers

Créez `.green-claude/ignore`, avec un motif par ligne :

```
tests/fixtures/
```

## Auditer avant chaque commit

```bash
cp -i ~/green-claude/hooks/green-claude-pre-commit.sh .git/hooks/pre-commit
```

`cp -i` vous prévient si un hook existe déjà. Celui de Green Claude cherche l'audit dans le plugin ou le skill installé ; sans eux, il ne fait rien.

Il avertit et laisse passer le commit. Pour bloquer en cas de défaut :

```bash
GREEN_CLAUDE_STRICT=1 git commit -m "Ajoute la pagination"
```

## Raccourcir les messages

Vous connaissez les règles et trouvez Green Claude bavard ? Ajoutez ceci à `~/.claude/settings.json`, puis relancez Claude Code :

```json
{
  "env": { "GREEN_CLAUDE_LEAN": "all" }
}
```

La détection ne change pas. Le README décrit [les autres valeurs](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md#mode-économe).

## Charger les règles plus souvent

Ajoutez une ligne à votre `CLAUDE.md` pour dire à Claude quand utiliser Green Claude. Copiez [celle du README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md#charger-le-skill-au-bon-moment--une-ligne-dans-claudemd).

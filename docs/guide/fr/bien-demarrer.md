---
layout: guide
lang: fr
ref: start
order: 2
section: users
nav: "Bien démarrer"
title: "Installer Green Claude dans Claude Code"
description: "Ajoutez le plugin d'écoconception Green Claude à Claude Code en deux commandes, essayez-le sur une première demande, puis auditez un fichier."
---

Green Claude s'installe depuis Claude Code, avec deux commandes. Vous continuez ensuite à travailler comme avant : Claude tient compte des règles pendant qu'il écrit, et vous pouvez lui demander d'auditer un fichier quand vous le souhaitez.

## Installer le plugin

Vous avez besoin de [Claude Code](https://claude.com/claude-code). L'audit utilise aussi `jq`, un petit outil qui lit le JSON. S'il n'est pas sur votre machine, installez-le avec `brew install jq` sur macOS ou `sudo apt install jq` sur Debian et Ubuntu.

Ouvrez Claude Code et tapez :

```
/plugin marketplace add Institut-du-Numerique-Responsable/green-claude
/plugin install green-claude@green-claude
```

Si vous passez par Claude.ai ou par l'API, l'installation est différente : elle est décrite [dans le README](https://github.com/Institut-du-Numerique-Responsable/green-claude/blob/main/README.fr.md#claudeai-et-api-claude).

## Faire une première demande

Demandez à Claude ce dont vous avez besoin, comme d'habitude. C'est lui qui décide de charger les règles, et il lui arrive de ne pas y penser. Au début, mieux vaut donc le lui préciser :

> Ajoute une page qui liste les commandes. Applique Green Claude.

Regardez ce qui change dans le code : la liste devrait être paginée, et la requête ne demander que les colonnes affichées.

## Auditer un fichier

Vous pouvez aussi partir d'un code qui existe déjà :

> Audit éco-conception de `src/api.js`

Claude lance le script d'audit, puis commente ce qu'il a trouvé. Tout n'est pas forcément à corriger. [Lire un audit](lire-un-audit.md) vous aide à faire le tri.

## Auditer automatiquement ce que Claude écrit

Par défaut, l'audit ne se lance que si vous le demandez. Si vous préférez qu'il passe après chaque fichier de code écrit par Claude, il faut activer un hook. Le plugin ne le fait pas à votre place ; c'est le rôle du script d'installation :

```bash
git clone https://github.com/Institut-du-Numerique-Responsable/green-claude.git ~/green-claude
cd ~/green-claude
./install.sh
```

Répondez `o` quand il vous propose le hook d'audit, puis redémarrez Claude Code. Le script voit que le plugin est déjà là et n'installe pas les règles une deuxième fois.

## Et ensuite ?

Pour comprendre ce qui se passe en coulisses, lisez [Comment ça marche](comment-ca-marche.md). Si vous voulez surtout des commandes prêtes à copier, passez aux [recettes](recettes.md). Et si vous n'écrivez pas de code vous-même, [ce tutoriel](https://institut-du-numerique-responsable.github.io/green-claude/) vous accompagne dans une première demande.

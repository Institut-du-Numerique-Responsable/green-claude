---
layout: guide
lang: fr
ref: how
order: 3
section: users
nav: "Comment ça marche"
title: "Comment Green Claude allège le code écrit par l'IA"
description: "Des règles que Claude lit avant d'écrire, un audit local qui relit le code, des hooks au choix : ce que fait Green Claude et ce qu'il ne promet pas."
---

Green Claude agit à deux moments. Avant d'écrire, Claude lit des règles d'écoconception et en tient compte. Une fois le code écrit, un script le relit sur votre machine et signale les défauts qu'il reconnaît.

Les deux se complètent. Claude comprend votre demande et peut adapter une règle à la situation, mais il peut aussi l'oublier. Le script n'oublie rien de ce qu'il connaît ; en revanche, il ne cherche que des motifs précis dans le texte du code et ne comprend pas ce que votre application est censée faire.

## Les règles

Green Claude contient 132 règles générales. Elles valent pour n'importe quel projet : paginer une liste, compresser les images, se demander si une fonction a vraiment besoin d'IA. S'y ajoutent 137 règles propres à un langage ou à un framework, par exemple pour éviter les requêtes N+1 de Django. Claude ne charge que celles du langage sur lequel il travaille.

Les règles générales suivent les neuf thématiques du [RGESN 2024](https://ecoresponsable.numerique.gouv.fr/publications/referentiel-general-ecoconception/), le référentiel public français, avec une famille en plus sur l'hébergement de l'IA. Chacune cite le critère du RGESN et la famille du [GR491](https://gr491.isit-europe.org/) dont elle s'inspire, pour que vous puissiez remonter à la source.

Le projet propose aussi 13 règles sur l'usage de Claude Code et 30 sur la [consommation de tokens](sobriete-des-tokens.md), car l'assistant a lui-même un coût.

Certaines règles portent sur l'hébergement ou l'organisation du projet, que le code ne montre pas. Aucun script ne peut les vérifier. Tapez `/green-claude` pour les parcourir avec Claude, comme une liste de points à examiner.

## L'audit

Trois scripts relisent votre code sans appeler de modèle d'IA :

- `eco-audit.sh` liste les défauts d'un fichier. C'est celui que vous utiliserez le plus souvent.
- `eco-score.sh` rapporte le nombre de défauts à la taille du code. Le chiffre a peu de sens isolément, mais il montre si un projet s'améliore d'un mois à l'autre.
- `eco-conformite.sh` situe un dépôt sur les 78 critères du RGESN. Il est encore en test.

## Les hooks

Un hook est un script que Claude Code ou Git lance tout seul à un moment donné. L'intérêt est de ne plus dépendre de la mémoire de Claude, ni de la vôtre. Aucun n'est actif tant que vous ne l'avez pas choisi.

Le plus utile est le hook d'audit : dès que Claude écrit un fichier de code, il lui renvoie les défauts trouvés. Le hook de cadrage intervient plus tôt et rappelle trois questions de conception avant une demande de code. Le hook de cache garde une réponse pendant une heure et la réutilise si vous reposez la même question en la commençant par `[cache] `. Le script `install.sh` vous propose ces trois-là.

Le quatrième se branche sur Git et contrôle chaque commit, y compris le code que vous écrivez à la main. Les [recettes](recettes.md#auditer-avant-chaque-commit) expliquent comment l'installer.

## Ce qu'il ne faut pas en attendre

Green Claude ne mesure ni l'énergie ni le carbone. Il repère des pratiques connues pour gaspiller des ressources, ce qui n'est pas la même chose : pour chiffrer un gain, il faut le mesurer sur votre application.

Il ne délivre pas non plus de certificat de conformité au RGESN, et il ne garantit pas que Claude suivra une règle à chaque fois. Relisez ce qu'il produit, comme vous le feriez avec n'importe quel code.

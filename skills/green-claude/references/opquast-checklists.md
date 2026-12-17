# Opquast, checklists Green IT, Webperf et Web mobile

139 bonnes pratiques d'Opquast : Green IT (72, version 1.0, 2012), Webperf (41, version 1.0, 2012) et qualité Web mobile (26, version 1.0, 2015).

- Source : © Opquast, <https://www.opquast.com/>, et les contributeurs nommés dans chaque checklist. Projet Green IT soutenu par la Région Aquitaine, avec le chapitre français de l'ISOC.
- Licence de ce fichier : CC BY-SA 2.0 France, <https://creativecommons.org/licenses/by-sa/2.0/fr/>.
- Modifications : mise en forme Markdown, sans la colonne « Objectifs » ; regroupement par thème ; remarques ci-dessous. Format : numéro, niveau de 1 (prioritaire) à 3, règle.
- `eco-audit.sh` ne vérifie pas ces checklists. Pour la version 5 d'Opquast (2025), lire `opquast-ecoconception.md`.

## Règles à relire avant de les appliquer

Ces checklists ont plus de dix ans. Le RGESN 2024 l'emporte en cas de désaccord.

- Webperf 34 (ressources statiques sur un autre domaine) et 32 (jusqu'à trois sous-domaines) : le RGESN 6.7 demande un même domaine.
- Webperf 2 et 6 (sprites CSS) : HTTP/2 et HTTP/3 transfèrent les petits fichiers en parallèle. Préférez le SVG ou le chargement à la demande, et mesurez.
- Green IT 13 à 15 (5 ans pour un ordinateur, 6 pour un téléviseur, 3 pour un mobile) : ce sont des minimums de 2012. Gardez le matériel tant qu'il rend le service.

## Green IT (2012)

### Consommation énergétique

- 1 (niveau 1) Les matériels qui ne demandent pas un fonctionnement permanent sont systématiquement éteints et non mis en veille.
- 2 (niveau 1) Les appareils fonctionnant sur batterie sont débranchés du chargeur dès que le temps de charge est écoulé.
- 3 (niveau 1) Les logiciels et applications sont choisis en fonction de leur faible consommation énergétique.
- 4 (niveau 2) Les matériels qui ne demandent pas un fonctionnement permanent sont débranchés lorsqu'ils ne sont pas utilisés.
- 5 (niveau 3) Les chargeurs de batterie des équipements numériques sont débranchés lorsque ces derniers n'y sont plus reliés.
- 6 (niveau 3) L'organisme recourt à des sources d'énergies attestées renouvelables.
- 7 (niveau 3) La chaleur dégagée par les salles informatiques des centres d'hébergement est récupérée.

### Déchets

- 8 (niveau 1) Aucun matériel ou composant électrique ou électronique n'est jeté à la poubelle.
- 9 (niveau 1) Les consommables d'impression sont recyclés.
- 10 (niveau 1) Les ordinateurs et matériels en fin de vie sont systématiquement recyclés.
- 11 (niveau 2) Les déchets électriques et électroniques sont recyclés séparément des déchets de pièces-détachées et consommables.
- 12 (niveau 3) Les déchets d'équipements électriques et électroniques sont apportés à un prestataire qualifié.

### Matériel

- 13 (niveau 1) Sauf panne, le matériel informatique n'est pas renouvelé avant 5 ans minimum d'utilisation.
- 14 (niveau 1) Sauf panne, le matériel télévisuel n'est pas renouvelé avant 6 ans minimum d'utilisation.
- 15 (niveau 1) Sauf panne, le matériel mobile n'est pas renouvelé avant 3 ans minimum d'utilisation.
- 16 (niveau 1) Les matériels électroniques font l'objet d'une maintenance régulière.
- 17 (niveau 2) Les alimentations d'ordinateur sont qualifiées à rendement élevé.
- 18 (niveau 2) Le matériel informatique choisi fait l'objet d'une certification via un éco-label.
- 19 (niveau 2) Les disques durs sont choisis en fonction de leur faible consommation énergétique.
- 20 (niveau 2) Les processeurs sont choisis en fonction de leur faible consommation énergétique.
- 21 (niveau 2) Les cartes graphiques sont choisies en fonction de leur faible consommation énergétique.
- 22 (niveau 3) Les ordinateurs destinés seulement à un usage bureautique ont une carte graphique intégrée à la carte mère.
- 23 (niveau 3) A chaque fois que cela est possible, l'organisme choisit du matériel d'occasion reconditionné.

### Usages du poste de travail

- 24 (niveau 1) Pour accéder à une page Web, la saisie directe de son url dans la barre d'adresse du navigateur et l'utilisation des favoris sont préférés à l'utilisation du moteur de recherche.
- 25 (niveau 2) Le réglage automatique de luminosité est activé sur tous les équipements qui en sont équipés.
- 26 (niveau 2) La consultation de contenus Web via des agrégateurs est privilégiée.

### Gouvernance

- 27 (niveau 1) L'organisme applique une charte Green IT auprès de son personnel et de ses responsables.
- 28 (niveau 1) L'organisme incite son personnel à utiliser les outils de réunion à distance.
- 29 (niveau 1) Les équipements qui peuvent l'être (scanners, imprimantes, postes spécialisés, ...) sont mutualisés.
- 30 (niveau 2) L'organisme mesure son PUE (Power Usage Effectivness).
- 31 (niveau 2) L'organisme est doté d'outils qui mesurent l'impact environnemental de ses outils et usages numériques.
- 32 (niveau 2) L'organisme privilégie les acteurs de l'économie solidaire pour le reconditionnement de ses déchets d'équipements électroniques et électriques.
- 33 (niveau 2) Le bilan carbone des outils et des usages numériques de l'organisme a été effectué.
- 34 (niveau 2) L'identité du responsable Green IT est clairement mentionnée par l'organisme.
- 35 (niveau 2) L'organisme est doté d'un système de notation de sa politique Green IT.
- 36 (niveau 2) Une politique de suppression des fichiers en fonction de leur ancienneté ou de leur utilité est définie.
- 37 (niveau 2) L'organisme compense son impact environnemental (émissions de gaz à effet de serre (GES).
- 38 (niveau 3) L'organisme publie les principaux résultats de son bilan carbone.
- 39 (niveau 3) L'organisme publie les principaux résultats de sa notation greenIT.
- 40 (niveau 3) L'organisme publie son PUE (Power Usage Effectivness).
- 41 (niveau 3) L'impact carbone engendré par le fonctionnement du site Internet de l'organisme fait l'objet d'une ou plusieurs compensations.

### Impression

- 42 (niveau 1) Le papier utilisé par défaut est du papier recyclé éco certifié.
- 43 (niveau 1) Les impressions sont effectuées en recto verso.
- 44 (niveau 1) Les documents qui n'ont plus d'utilité et dont seul le recto est imprimé sont conservés pour un autre usage.
- 45 (niveau 1) Le contenu de chaque page est disponible à l'impression sans blocs de navigation.
- 46 (niveau 1) Le site propose au moins une feuille de style dédiée à l'impression.
- 47 (niveau 1) Les impressions sont effectuées en noir et blanc (sauf éléments graphiques imposant l'usage de la couleur).
- 48 (niveau 1) Les impressions de supports de présentations comportent plusieurs diapositives par page.
- 49 (niveau 2) Les feuilles de style d'impression ne créent pas d'aplats de couleur.
- 50 (niveau 3) Les utilisateurs sont incités à utiliser l'aperçu avant impression.
- 51 (niveau 3) Les polices utilisées pour l'impression sont économes en consommation d'encre.
- 52 (niveau 3) Les copieurs et imprimantes couleurs ne sont pas utilisés pour des impressions en noir et blanc.

### E-mail

- 53 (niveau 1) Les fichiers attachés aux mails sont compressés.
- 54 (niveau 1) Les mails et SMS sont envoyés aux seuls destinataires concernés.
- 55 (niveau 1) Tous les spams sont supprimés.
- 56 (niveau 1) Le fil des conversations précédentes est effacé pour alléger le poids du mail à envoyer.
- 57 (niveau 2) Une politique de suppression des messages en fonction de leur ancienneté ou de leur utilité est définie.
- 58 (niveau 2) Les pièces-jointes jugées inutiles sont supprimées avant le transfert d'un email.
- 59 (niveau 3) Dans le cadre de travaux collectifs, l'usage d'outils collaboratifs en ligne est privilégié à l'échange de courriels.
- 60 (niveau 3) Le poids des images contenus dans les mails est optimisé.
- 61 (niveau 3) Se désabonner des newsletters non consultées.

### Conception Web

- 62 (niveau 1) Le serveur envoie les informations permettant la mise en cache des contenus.
- 63 (niveau 1) Le serveur transmet des informations compressés sur les postes clients qui les acceptent.
- 64 (niveau 2) Les scripts sont minifiés.
- 65 (niveau 2) Les feuilles de style sont minifiées.
- 66 (niveau 2) Sauf besoin spécifique (impression), les fichiers au format .pdf sont mis à disposition en basse résolution.
- 67 (niveau 3) Les fonctions de scripts sont placées dans des fichiers externes.
- 68 (niveau 3) L'organisme incite ses clients à utiliser un moyen de paiement en ligne.

### Hébergement

- 69 (niveau 1) L'hébergement des sites Internet est assuré par un prestataire qui affiche sa politique Green IT.
- 70 (niveau 1) Le mode de climatisation des data centers fait l'objet d'une démarche d'optimisation de la consommation d'énergie.
- 71 (niveau 2) Les calculs et les tâches sont répartis sur différents serveurs dédiés en fonction de la nature de leurs tâches (données, mails, vidéos etc.).
- 72 (niveau 2) Le centre de données (data center) est alimenté par des énergies renouvelables.

## Webperf (2012)

### CSS

- 1 (niveau 1) Les feuilles de style sont minifiées.
- 2 (niveau 1) Le changement d'images d'arrière-plan lors d'un rollover est géré à l'aide d'un sprite CSS.
- 3 (niveau 1) Les tableaux utilisent le mode de rendu CSS fixe.
- 4 (niveau 2) Les fontes chargées ne contiennent que le jeu de caractères utile à l'affichage du site.
- 5 (niveau 3) Les fontes chargées ne contiennent que les variantes utiles à l'affichage du site.
- 6 (niveau 3) Les arrières-plan sont combinés dans un sprite CSS.
- 7 (niveau 3) Un sélecteur ne se termine jamais par le sélecteur universel.

### HTML

- 8 (niveau 1) Toutes les balises HTML sont fermées.
- 9 (niveau 3) Le code HTML est minifié.

### Images

- 10 (niveau 1) Les dimensions des images sont déclarées dans le code source.
- 11 (niveau 2) Les dimensions déclarées d'une image sont ses dimensions réelles.
- 12 (niveau 3) Les images nécessaires à une interaction font l'objet d'un préchargement.

### Scripts

- 13 (niveau 1) Les scripts sont minifiés.
- 14 (niveau 1) Les scripts n'utilisent pas document.write.
- 15 (niveau 2) La saisie utilisateur est validée côté client pour réduire les requêtes comportant des données erronées.
- 16 (niveau 2) Les scripts manipulent des classes plutôt que les styles en ligne.
- 17 (niveau 2) Les fonctions de scripts sont placées dans des fichiers externes.
- 18 (niveau 3) Les formulaires comportent une aide à la saisie pour éviter des requêtes comportant des données erronées.

### Serveur

- 19 (niveau 1) Le serveur envoie les informations permettant la mise en cache des contenus.
- 20 (niveau 1) L'indication de mise en cache des ressources statiques est d'au moins un mois.
- 21 (niveau 1) Le serveur transmet des contenus compressés aux clients qui les acceptent.
- 22 (niveau 1) Les entêtes envoyés par le serveur contiennent les informations relatives au jeu de caractères employé.
- 23 (niveau 1) Tous les hyperliens internes du site sont valides.
- 24 (niveau 1) Les ressources statiques sont servies sans cookies.
- 25 (niveau 1) Le versionning de ressources statiques se fait via un paramètre ajouté après le nom du fichier ou directement dans le nom du fichier.
- 26 (niveau 1) Les paramètres d'URL de ressources statiques ne sont utilisés que pour le versioning.
- 27 (niveau 1) L'URL d'une ressource ne présente pas de variantes liées à la casse.
- 28 (niveau 1) Les fichiers proposés au téléchargement en haute qualité le sont également en basse qualité.
- 29 (niveau 2) L'URL d'une ressource statique est unique dans chaque page.
- 30 (niveau 2) La compression est réservée aux ressources qui ne le sont pas nativement.
- 31 (niveau 2) Le code HTML envoyé par le serveur n'appelle que des ressources accessibles sans redirection.
- 32 (niveau 2) Les ressources statiques ne sont pas hébergées sur plus de 3 sous-domaines différents.
- 33 (niveau 2) Le versionning de ressources statiques se fait directement dans le nom du fichier.
- 34 (niveau 2) Les ressources statiques sont hébergées sur un autre domaine.
- 35 (niveau 2) L'accès à une page interne se fait sans redirection préalable.
- 36 (niveau 3) L'URL d'une ressource statique est unique sur le site.
- 37 (niveau 3) Le serveur respecte l'ordre préférentiel de langues des outils de consultation.
- 38 (niveau 3) Le poids des pages d'erreur 404 des ressources non adressées directement à l'utilisateur est au maximum de 3Ko.
- 39 (niveau 3) Le poids des pages d'erreur 403 des ressources non adressées directement à l'utilisateur est au maximum de 3Ko.
- 40 (niveau 3) Si l'audience visée du site est géographiquement dispersée, le site utilise un CDN.
- 41 (niveau 3) Les requêtes JSON sont minifiées.

## Web mobile (2015)

### Interactions

- 1 (niveau 1) Les champs de saisie de type mail, URL, téléphone, nombre, recherche, mots de passe, heure et date sont dotés du type approprié.
- 2 (niveau 1) Les numéros de téléphone sont activables via le protocole approprié.
- 3 (niveau 2) Chaque champ de formulaire peut être activé via une action sur son étiquette.
- 4 (niveau 2) Chaque zone d'interaction tactile est de taille suffisante.
- 5 (niveau 2) Les espaces entre les zones d'interaction tactiles sont suffisants.
- 6 (niveau 3) Les espaces entre les zones d'interaction tactile et les bords de la zone d'affichage du navigateur sont suffisants.

### Multimédia

- 7 (niveau 1) Les contenus audiovisuels sont accompagnés d'une transcription textuelle équivalente.
- 8 (niveau 2) Les animations et contenus mutimédias utilisent les éléments HTML5 appropriés.
- 9 (niveau 1) Les contenus multimédia ne sont téléchargés qu'à la demande explicite de l'utilisateur.

### Navigation

- 10 (niveau 1) Le serveur ne force pas la redirection de la version desktop vers la version mobile.
- 11 (niveau 2) Il est possible de basculer depuis chaque page entre les versions dédiées (mobile, desktop).
- 12 (niveau 3) L'utilisateur est redirigé vers la page équivalente de la version desktop si la page n'existe pas dans la version mobile, et non vers l'accueil de celle-ci.
- 13 (niveau 1) Le site propose une version mobile générique si aucune version n'est prévue pour le client détecté.
- 14 (niveau 2) La cible et le rôle d'un lien, d'un bouton ou d'un élément de formulaire sont compréhensibles hors survol.
- 15 (niveau 3) Les pictogrammes utilisés pour la navigation sont accompagnés d'une légende explicite.

### Présentation

- 16 (niveau 2) Le site ne bloque pas les fonctionnalités de zoom du navigateur.
- 17 (niveau 1) Le site n'impose pas de rafraichissement automatique de la page entière.
- 18 (niveau 2) L'utilisation du zoom du navigateur ne provoque pas de superpositions de contenus.
- 19 (niveau 2) Les alertes javascript invitant à l'installation d'une application mobile ne se produisent qu'une seule fois par session.
- 20 (niveau 3) La promotion de l'application mobile ne recourt ni aux alertes javascript ni aux splash screens.
- 21 (niveau 3) Le contenu des pages s’adapter via les styles aux caractéristiques de l'appareil de l'utilisateur.

### Performances

- 22 (niveau 2) Les ressources CSS sont minifiées.
- 23 (niveau 2) Les ressources javascript sont minifiées.
- 24 (niveau 3) Les animations CSS ne modifient pas le positionnement ni les dimensions.
- 25 (niveau 2) Le serveur transmet des contenus compressés aux clients qui les acceptent.
- 26 (niveau 2) Le serveur envoie les informations permettant la mise en cache des contenus.

# RGAA 5 (version bêta), critères d'accessibilité

Les 126 critères du RGAA 5, que Green Claude consulte thématique par thématique.

- **Statut : version bêta, pas encore applicable.** Le RGAA 4.1.2 reste la version en vigueur pour une déclaration d'accessibilité. Suivre le RGAA 5 prend de l'avance ; seul un audit humain établit la conformité.
- Source : DINUM, <https://rgaa5.accessibilite.numerique.gouv.fr/>, données du dépôt <https://github.com/DISIC/teleservice-conformite> au commit `3ad23a85d2`, lues le 2026-12-17.
- Licence de la source : Licence Ouverte 2.0 (etalab-2.0), <https://github.com/etalab/licence-ouverte/blob/master/LO.md>.
- Modifications : intitulés seuls, sans les tests ni le glossaire. `scripts/rgaa-reference.py` régénère ce fichier.
- Supports : W = web (126 critères), M = application mobile (106), B = document bureautique (51).

`eco-audit.sh` repère quatre défauts d'accessibilité (`ECO-UX-08`). Il ne vérifie pas les critères ci-dessous.

## 1. Images

- 1.1 (WMB) Chaque image décorative est ignorée par les technologies d’assistance
- 1.2 (WMB) Chaque image informative possède un nom accessible
- 1.3 (WMB) Le nom accessible de chaque image informative est pertinent (hors cas particuliers)
- 1.4 (WMB) Chaque image informative complexe a une description détaillée
- 1.5 (WMB) La description détaillée de chaque image informative complexe est pertinente
- 1.6 (WMB) Chaque image texte informative est, en l'absence d'un mécanisme de remplacement, remplacée par du texte stylé (hors cas particuliers)
- 1.7 (WMB) Chaque légende d'image est correctement reliée à l'image correspondante

## 2. Cadres

- 2.1 (W) Chaque cadre a un titre
- 2.2 (W) Chaque titre de cadre est pertinent

## 3. Couleurs

- 3.1 (WMB) L’information ne doit pas être donnée uniquement par la couleur
- 3.2 (WMB) Le contraste entre la couleur du texte et celle de son arrière-plan est suffisamment élevé (hors cas particuliers)
- 3.3 (WMB) Les couleurs utilisées dans les composants d'interface et les éléments graphiques qui transmettent une information sont suffisamment contrastées (hors cas particuliers)

## 4. Multimédia

- 4.1 (WM) Pour chaque média temporel pré-enregistré, le contenu textuel adjacent permet de l’identifier clairement
- 4.2 (WM) Chaque son déclenché automatiquement est contrôlable par la personne utilisatrice
- 4.3 (WM) Chaque média temporel a, si nécessaire, les fonctionnalités de contrôle de sa consultation
- 4.4 (WM) Pour chaque média temporel synchronisé pré-enregistré qui dispose d’une piste de sous-titres synchronisés ou d’une audiodescription, les fonctionnalités de contrôle de ces alternatives sont présentées au même niveau que les fonctionnalités principales
- 4.5 (WM) Chaque média temporel pré-enregistré (seulement audio, seulement vidéo, ou synchronisé) a, si nécessaire, une transcription textuelle adjacente clairement identifiable (hors cas particuliers)
- 4.6 (WM) La transcription textuelle de chaque média temporel pré-enregistré (seulement audio, seulement vidéo, ou synchronisé) est pertinente (hors cas particuliers)
- 4.7 (WM) Chaque média temporel synchronisé a, si nécessaire, des sous-titres synchronisés (hors cas particuliers)
- 4.8 (WM) Les sous-titres synchronisés de chaque média temporel synchronisé sont pertinents
- 4.9 (WM) Pour chaque fonctionnalité qui transmet, convertit ou enregistre un média temporel synchronisé pré-enregistré qui possède une piste de sous-titres, à l’issue du processus, les sous-titres sont correctement conservés
- 4.10 (WM) Pour chaque média temporel synchronisé ayant des sous-titres et en présence d’une fonctionnalité permettant de modifier l'apparence des sous-titres, la personne utilisatrice peut contrôler la présentation de ceux-ci selon ses besoins individuels
- 4.11 (WM) Si le média temporel synchronisé pré-enregistré possède une piste audio dédiée à la traduction des sous-titres, la vocalisation est activable et contrôlable
- 4.12 (WM) Chaque média temporel pré-enregistré synchronisé a, si nécessaire, une audiodescription synchronisée (hors cas particuliers)
- 4.13 (WM) Chaque audiodescription synchronisée d’un média temporel pré-enregistré synchronisé est pertinente
- 4.14 (WM) Pour chaque fonctionnalité qui transmet, convertit ou enregistre un média temporel synchronisé pré-enregistré avec une audiodescription synchronisée, à l’issue du processus, l’audiodescription est correctement conservée
- 4.15 (WM) Chaque média non temporel a, si nécessaire, une alternative (hors cas particuliers)
- 4.16 (WM) Pour chaque média non temporel ayant une alternative, cette alternative est pertinente
- 4.17 (WM) La consultation de chaque média non temporel est contrôlable par le clavier et tout dispositif de pointage
- 4.18 (WM) Chaque média temporel ou non temporel purement décoratif est ignoré par les technologies d'assistance

## 5. Tableaux

- 5.1 (WMB) Chaque tableau de données complexe a un résumé
- 5.2 (WMB) Le résumé de chaque tableau de données complexe est pertinent
- 5.3 (WMB) Chaque titre de tableau de données est associé au tableau
- 5.4 (WMB) Chaque titre de tableau de données est pertinent
- 5.5 (W) Chaque en-tête de ligne ou de colonne d'un tableau de données est correctement déclaré
- 5.6 (WMB) Chaque cellule d'un tableau de données est correctement reliée à ses en-têtes de ligne ou de colonne (hors cas particuliers)
- 5.7 (WB) Le contenu linéarisé de chaque tableau de mise en forme reste compréhensible
- 5.8 (WB) Chaque tableau de mise en forme ne doit pas utiliser d’éléments propres aux tableaux de données

## 6. Liens

- 6.1 (WMB) Chaque lien a un nom accessible
- 6.2 (WMB) Chaque lien est explicite

## 7. Scripts et composants d’interfaces

- 7.1 (WM) Chaque composant d’interface est, si nécessaire, compatible avec les technologies d’assistance (hors cas particuliers)
- 7.2 (W) Pour chaque script ayant une alternative, cette alternative est pertinente
- 7.3 (WM) Chaque composant d’interface est atteignable et contrôlable par le clavier et tout dispositif de pointage (hors cas particuliers)
- 7.4 (WM) La personne utilisatrice est avertie ou a le contrôle de chaque changement de contexte
- 7.5 (WM) Les messages d'état sont correctement restitués par les technologies d’assistance

## 8. Éléments obligatoires

- 8.1 (WMB) La langue par défaut est définie
- 8.2 (WMB) La langue définie par défaut est pertinente
- 8.3 (WMB) Chaque changement de langue est indiqué (hors cas particuliers)
- 8.4 (W) Chaque changement de langue est pertinent
- 8.5 (WB) Le document a un titre
- 8.6 (WB) Le titre du document est pertinent
- 8.7 (W) Les changements du sens de lecture sont signalés

## 9. Structuration de l’information

- 9.1 (WMB) L’information est structurée par l’utilisation appropriée de titres
- 9.2 (WB) La structure du document est cohérente (hors cas particuliers)
- 9.3 (WMB) Chaque liste est correctement structurée
- 9.4 (WB) Chaque citation est correctement indiquée
- 9.5 (WMB) Les balises ne sont pas utilisées uniquement à des fins de présentation

## 10. Présentation de l’information

- 10.1 (WMB) Les feuilles de styles sont utilisées pour contrôler la présentation de l’information
- 10.2 (WMB) Le contenu visible porteur d’information est restitué aux technologies d’assistance
- 10.3 (WMB) Le contenu est restitué dans un ordre qui permet sa compréhension au travers de technologies d'assistance
- 10.4 (WM) Le texte peut être redimensionné jusqu’à 200% sans l’aide d’une technologie d’assistance et sans perte de contenu ou de fonctionnalité (hors cas particuliers)
- 10.5 (WM) La prise de focus est visible pour chaque élément recevant le focus
- 10.6 (WM) Chaque composant d'interface recevant le focus est au minimum partiellement visible (hors cas particuliers)
- 10.7 (WB) Les déclarations de couleurs de fond d’élément et de police sont correctement utilisées
- 10.8 (WMB) Les contenus cachés et les éléments décoratifs sont ignorés par les technologies d’assistance
- 10.9 (WMB) L'information véhiculée uniquement par la forme, la taille ou la position a une alternative
- 10.10 (WMB) L’alternative de l'information véhiculée uniquement par la forme, la taille ou la position est pertinente
- 10.11 (W) Les contenus peuvent être présentés sans perte d’information ou de fonctionnalité et sans avoir recours à un double défilement vertical et horizontal (hors cas particuliers)
- 10.12 (WB) Les propriétés d’espacement du texte peuvent être redéfinies par la personne utilisatrice sans perte de contenu ou de fonctionnalité (hors cas particuliers)
- 10.13 (WMB) La taille de la cible pour les éléments interactifs est d'au moins 24px par 24px (hors cas particuliers)

## 11. Formulaires

- 11.1 (WM) Chaque champ a une étiquette visible et un nom accessible
- 11.2 (WM) Chaque étiquette visible et nom accessible associés à un champ de formulaire sont pertinents (hors cas particuliers)
- 11.3 (WM) Chaque étiquette visible et son champ sont accolés (hors cas particuliers)
- 11.4 (WM) Les champs de même nature sont regroupés si nécessaire
- 11.5 (WM) Chaque regroupement de champs de même nature a une légende
- 11.6 (WM) La légende de chaque regroupement de champs de même nature est pertinente
- 11.7 (W) Les items de même nature d’une liste de choix sont regroupés de manière pertinente
- 11.8 (WM) Chaque bouton a un intitulé visible et un nom accessible.
- 11.9 (WM) L’intitulé visible et le nom accessible de chaque bouton sont pertinents (hors cas particuliers)
- 11.10 (WM) Le caractère obligatoire ou facultatif de chaque champ de saisie est identifiable (hors cas particuliers)
- 11.11 (WM) Le type de donnée et/ou le format attendu est disponible pour chaque champ de formulaire, si nécessaire
- 11.12 (WM) La saisie est facilitée pour chaque champ qui attend une donnée de la personne utilisatrice
- 11.13 (WM) Chaque information précédemment saisie par la personne utilisatrice est préremplie ou sélectionnable (hors cas particuliers)
- 11.14 (WM) Les erreurs de saisie sont explicites
- 11.15 (WM) Le contrôle de saisie est accompagné, si nécessaire, des types, formats de données ou suggestions des valeurs attendues
- 11.16 (WM) La personne utilisatrice peut modifier, mettre à jour ou récupérer les données saisies dans chaque formulaire qui modifie ou supprime des données, ou qui transmet des réponses à un test ou à un examen, ou dont la validation a des conséquences financières ou juridiques

## 12. Navigation

- 12.1 (W) Chaque ensemble de pages dispose d'au moins deux systèmes de navigation (hors cas particuliers)
- 12.2 (WM) Chaque système de navigation est toujours à la même place (hors cas particuliers)
- 12.3 (WM) Chaque mécanisme d'aide est toujours à la même place (hors cas particuliers)
- 12.4 (W) Le « plan du site » est pertinent
- 12.5 (W) Un lien d’évitement ou d’accès rapide à la zone de contenu principal est présent
- 12.6 (W) Les zones de regroupement de contenus présentes dans plusieurs documents (à l’exception des zones principales constituant la structure du document) peuvent être atteintes ou évitées, si nécessaire
- 12.7 (WM) L’ordre de tabulation au clavier est cohérent
- 12.8 (WM) La navigation ne contient pas de piège au clavier
- 12.9 (WM) Les raccourcis clavier n’utilisant qu’une seule touche (lettre minuscule ou majuscule, ponctuation, chiffre ou symbole) sont contrôlables par la personne utilisatrice
- 12.10 (WMB) Les composants (bouton, lien, étiquette, image) ayant la même fonction dans une même page ou dans un ensemble de pages sont cohérents

## 13. Consultation

- 13.1 (WM) La personne utilisatrice a le contrôle des limites de temps (hors cas particuliers)
- 13.2 (WMB) L’ouverture d’une nouvelle fenêtre ne doit pas être déclenchée sans action de la personne utilisatrice
- 13.3 (WMB) Chaque document bureautique en téléchargement possède, si nécessaire, une version conforme au RGAA (hors cas particuliers)
- 13.4 (WMB) Chaque document bureautique et sa version accessible offrent la même information (hors cas particuliers)
- 13.5 (WM) Pour chaque fonctionnalité de conversion d’un document, les informations relatives à l’accessibilité disponibles dans le document source sont conservées dans le document de destination
- 13.6 (WMB) Chaque contenu cryptique (art ASCII, émoticone, syntaxe cryptique) a une alternative
- 13.7 (WMB) Chaque alternative de contenu cryptique (art ASCII, émoticône, syntaxe cryptique) est pertinente
- 13.8 (WMB) Les changements brusques de luminosité ou les effets de flash sont correctement utilisés
- 13.9 (WMB) Chaque contenu en mouvement ou clignotant est contrôlable par la personne utilisatrice
- 13.10 (WM) Le contenu proposé est consultable quelle que soit l’orientation de l’écran (hors cas particuliers)
- 13.11 (WM) Les fonctionnalités disponibles ou utilisables au moyen d’un geste complexe sont disponibles ou utilisables au moyen d’un geste simple (hors cas particuliers)
- 13.12 (WM) Chaque fonctionnalité activable par la réalisation d’actions simultanées est-elle aussi activable sans action simultanée (hors cas particuliers) ?
- 13.13 (WM) Les fonctionnalités de mouvement de glissement peuvent être réalisées par une action simple (hors cas particuliers)
- 13.14 (WM) Les actions déclenchées au moyen d’un dispositif de pointage à contact unique peuvent faire l’objet d’une annulation (hors cas particuliers)
- 13.15 (WM) Les fonctionnalités qui impliquent un mouvement de l’appareil ou vers l’appareil peuvent être satisfaites de manière alternative (hors cas particuliers)
- 13.16 (WM) Pour chaque application qui intègre une fonctionnalité de répétition des touches, la répétition est ajustable (hors cas particuliers)
- 13.17 (WM) Pour chaque composant de verrouillage des touches d'un clavier virtuel ou d'un composant à bascule, son état est restitué d’une part de manière visuelle et d’autre part de manière haptique ou sonore
- 13.18 (WM) Un mode de l'interface conserve les préférences de la personne utilisatrice (hors cas particulier)

## 14. Documentation et fonctionnalités d’accessibilité

- 14.1 (WM) Les informations décrivant le service incluent les fonctionnalités d’accessibilité disponibles, leur exploitation, le service support et la compatibilité avec les technologies d'assistance
- 14.2 (WM) Le mécanisme d'activation de chaque fonctionnalité d'accessibilité nécessaire pour répondre à un besoin spécifique est adapté à ce besoin (hors cas particuliers)

## 15. Outils d’édition

- 15.1 (WMB) Chaque outil d’édition permet de définir les informations d’accessibilité nécessaires pour créer un contenu conforme aux règles d’accessibilité numérique
- 15.2 (WMB) Chaque outil d’édition permet et facilite la production de contenus conformes aux règles d’accessibilité numérique
- 15.3 (WMB) Chaque fonctionnalité de transformation (structure, encodage...) d'un outil d'édition doit préserver l'accessibilité (hors cas particuliers)
- 15.4 (WMB) L’outil d’édition fournit des suggestions de correction pour chaque erreur relevée par ses fonctionnalités de tests d'accessibilité
- 15.5 (WMB) Pour chaque ensemble de modèles au moins un modèle clairement identifiable comme tel permet de répondre aux règles d’accessibilité numérique

## 16. Authentification et captcha

- 16.1 (WM) Le nom accessible de chaque test CAPTCHA permet d’identifier sa nature et sa fonction et identifie ses alternatives
- 16.2 (WM) Chaque CAPTCHA propose une solution alternative pour différents types de perception sensorielle afin d’accommoder différents types de limitations fonctionnelles
- 16.3 (WM) Aucune étape d’un processus d’authentification ne requiert de test cognitif
- 16.4 (WM) Chaque fonctionnalité d’identification ou de contrôle qui repose sur l’utilisation de caractéristiques biologiques de la personne utilisatrice dispose d’une méthode alternative

## 17. Communication en temps réel

- 17.1 (WM) Chaque fonctionnalité permettant de communiquer oralement en direct est évaluée en utilisant le chapitre 6 de la norme EN301549 pour les communications bidirectionnelles en temps réel.

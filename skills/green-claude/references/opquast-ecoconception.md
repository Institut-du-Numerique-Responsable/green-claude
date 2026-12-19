# Opquast, règles d'écoconception

35 des 245 règles de la checklist « Assurance qualité numérique » d'Opquast : celles qui portent le tag `écoconception` aux phases conception, développement et éditorial.

- Source : © Opquast, <https://checklists.opquast.com/fr/qualite-numerique/>, extraction du 17 juillet 2026.
- Licence de ce fichier : CC BY-SA 4.0, <https://creativecommons.org/licenses/by-sa/4.0/>.
- Modifications : sélection de règles, regroupement par thème, table de correspondance avec les règles Green Claude (lecture de ce projet, non validée par Opquast). Format : numéro Opquast, règle, phases.
- `eco-audit.sh` ne vérifie pas cette checklist.

## Règles qu'une règle Green Claude couvre déjà

| Opquast | Règle Green Claude | Vérifiée par `eco-audit.sh` |
|---|---|---|
| 20, 175 | `ECO-UX-11` (résilier aussi vite que s'inscrire) | non, à lire dans le parcours |
| 119 | `ECO-CONT-01` (image à la taille d'affichage) | en partie |
| 124, 125 | `ECO-UX-01` (pas de lecture automatique) | oui |
| 147, 148 | `ECO-CONT-06` (format et poids affichés près du lien) | non |
| 226 | `ECO-HEB-02` (compression HTTP) | non, à lire dans la configuration du serveur |
| 227 | `ECO-HEB-03` (cache HTTP) | non, à lire dans la configuration du serveur |
| 229, 230 | `ECO-FRONT-03` (minification) | non, à lire dans la configuration du build |

Les 24 autres règles n'ont pas d'équivalent : appliquez-les à la main quand la page les concerne, et citez le numéro Opquast.

## Contenus et éditorial

- 1 : Il est possible de connaître les nouveaux contenus ou services. (conception, éditorial)
- 8 : Les contenus publicitaires ou sponsorisés sont identifiés comme tels. (conception, éditorial)
- 109 : Les horaires et tarifs de fonctionnement des services mis à disposition sont indiqués. (conception, éditorial)

## Données personnelles et comptes

- 20 : Les comptes ou abonnements ouverts en ligne peuvent être fermés par le même moyen. (conception, développement)
- 21 : Si un espace personnel est proposé, il est possible de télécharger les contenus personnels. (développement)
- 30 : L'achat d'un produit ou service est possible sans création de compte. (conception, développement)
- 175 : La désinscription depuis une newsletter ne demande pas de confirmation par courriel. (développement)

## E-commerce et parcours

- 34 : La disponibilité des produits est indiquée avant la validation définitive de la commande. (conception, éditorial)
- 55 : Les matériels et logiciels nécessaires au fonctionnement du service sont indiqués avant la commande. (conception, éditorial)
- 86 : L'utilisateur est averti au début d'un processus complexe de la nature des données et documents exigés. (conception)

## Images et médias

- 119 : Les vignettes et aperçus ne sont pas des images de taille supérieure redimensionnées côté client. (développement)
- 121 : Chaque contenu audio et vidéo est accompagné de sa transcription textuelle. (conception, éditorial)
- 123 : La durée des contenus vidéo ou audio est indiquée. (conception, développement)
- 124 : Les vidéos sont déclenchées par l'utilisateur. (développement)
- 125 : Les sons sont déclenchés par l'utilisateur. (développement)

## Liens et téléchargements

- 138 : Les liens de même nature ont des couleurs, formes et comportements identiques sur toutes les pages. (conception)
- 147 : Le format des fichiers proposés en téléchargement est indiqué. (développement)
- 148 : La taille des fichiers internes proposés en téléchargement est indiquée. (développement, éditorial)
- 149 : La langue des fichiers en téléchargement est précisée lorsqu'elle diffère de celle de la page. (éditorial)

## Navigation et recherche

- 154 : La navigation ne provoque pas l'ouverture de popups. (conception)
- 168 : Un moteur de recherche interne est proposé. (conception)
- 169 : Chaque page de résultats de recherche peut être atteinte via une adresse web. (développement)
- 170 : Il est possible de relancer une recherche depuis sa page de résultats. (conception, développement)

## Présentation et impression

- 187 : Les textes pouvant être mis en forme via des styles ne sont pas remplacés par des images. (développement, éditorial)
- 195 : Des styles dédiés à l'impression sont proposés. (conception, développement)
- 196 : Le contenu de chaque page est disponible à l'impression sans blocs de navigation. (développement)

## Serveur et performances

- 218 : L'adresse du site fonctionne avec et sans préfixe www. (développement)
- 219 : La racine du site contient des instructions pour les robots d'indexation. (développement)
- 220 : Le site propose un fichier sitemap indiquant les contenus à explorer. (développement, éditorial)
- 222 : Le serveur envoie un code HTTP 404 pour les ressources non trouvées. (développement)
- 226 : Le serveur transmet des contenus compressés aux clients qui les acceptent. (développement)
- 227 : Le serveur envoie les informations permettant la mise en cache des contenus. (développement)
- 229 : Les feuilles de style internes sont minifiées. (développement)
- 230 : Les scripts internes sont minifiés. (développement)

## Structure et code

- 245 : Les tableaux de données ne sont pas simulés. (développement, éditorial)

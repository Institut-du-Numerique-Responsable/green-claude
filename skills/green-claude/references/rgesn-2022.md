# Passer du RGESN 2022 au RGESN 2024

Correspondance des 79 critères de la première version du RGESN, ceux de la feuille NumEcoDiag v1.0.1 (DINUM, janvier 2023), avec les 78 critères de 2024. Elle sert à reprendre un diagnostic NumEcoDiag existant.

- Rapprochement fait par Green Claude à partir des deux textes ; ce n'est pas une table officielle. Les sujets sont résumés.
- Source de la feuille : <https://github.com/DISIC/NumEcoDiag>. Critères 2024 : `rgesn-2024.md`.
- Le taux d'`eco-conformite.sh` porte sur les 78 critères de 2024. Ajouter ceux de 2022 compterait deux fois les mêmes exigences.
- Un critère de même numéro change souvent de sujet d'une version à l'autre : reprenez un diagnostic par cette table, jamais par le numéro.

## Nouveaux critères de 2024, à évaluer

1.6, 1.7, 1.8, 1.10, 3.6, 3.7, 4.14, 5.5, 7.4, 8.10, 9.1, 9.2, 9.3, 9.4, 9.5, 9.6, 9.7.

## Table

| 2022 | Sujet | 2024 | Remarque |
|---|---|---|---|
| 1.1 | Utilité du service | 1.1 |  |
| 1.2 | Cibles utilisatrices | 1.2 |  |
| 1.3 | Besoins métiers et attentes | 1.2 |  |
| 1.4 | Profils de matériel | 2.1 |  |
| 1.5 | Terminaux de 5 ans ou plus | 2.2, 2.4 |  |
| 1.6 | Types de terminaux d'affichage | 2.5 |  |
| 1.7 | Technologies standard | 1.9 |  |
| 1.8 | Référent écoconception | 1.3 |  |
| 1.9 | Indicateurs d'impact | 1.5 |  |
| 1.10 | Objectifs de réduction | 1.5 |  |
| 1.11 | Revues régulières | 1.4 |  |
| 1.12 | Déclaration ou politique publiée | aucun | L'édition 2024 cite la déclaration dans les moyens de contrôle, sans critère dédié. |
| 2.1 | Revue de conception et de code | 2.6 |  |
| 2.2 | Décommissionnement | 2.7 |  |
| 2.3 | Engagement des fournisseurs | 2.8 |  |
| 2.4 | Composants d'interface prêts à l'emploi | 2.9 |  |
| 2.5 | Choix des services tiers | 2.10 |  |
| 3.1 | Architecture sobre | 3.1 |  |
| 3.2 | Ressources adaptées à la consommation | 3.2 |  |
| 3.3 | Évolution des protocoles | 3.3 |  |
| 3.4 | Protocole adapté aux contenus | 3.3 |  |
| 3.5 | Mises à jour correctives dans la durée | 3.4 |  |
| 3.6 | Correctives séparées des évolutives | 3.5 |  |
| 4.1 | Connexion bas débit | 2.3 |  |
| 4.2 | Lecture automatique désactivée | 4.1 |  |
| 4.3 | Pas de défilement infini | 4.2 |  |
| 4.4 | Parcours de navigation | 4.3 |  |
| 4.5 | Activation des services tiers | 4.4 |  |
| 4.6 | Composants natifs | 4.5 |  |
| 4.7 | Médias porteurs d'information | 4.6 |  |
| 4.8 | Texte ou image avant vidéo | 4.7 |  |
| 4.9 | Mise en pause des animations | aucun | À garder comme complément : un bouton de pause sert aussi l'accessibilité. |
| 4.10 | Polices du système | 4.8 |  |
| 4.11 | Requêtes pendant la saisie | 4.9 |  |
| 4.12 | Format de saisie annoncé | 4.10 |  |
| 4.13 | Contrôle de saisie sans requête | 4.10 |  |
| 4.14 | Poids et formats annoncés | 4.11 |  |
| 4.15 | Limites sur les fichiers envoyés | 4.11 |  |
| 4.16 | Fonctionnalités à fort impact signalées | 4.12 |  |
| 4.17 | Notifications nécessaires | 4.13 |  |
| 4.18 | Contrôle des notifications | 4.13 |  |
| 4.19 | Contrôle des usages | 4.15 |  |
| 5.1 | Format d'image | 5.1 |  |
| 5.2 | Compression d'image | 5.2 |  |
| 5.3 | Format vidéo | 5.3, 5.4 |  |
| 5.4 | Compression vidéo | 5.4 |  |
| 5.5 | Format audio | 5.6 |  |
| 5.6 | Compression audio | 5.6 |  |
| 5.7 | Format de document | 5.7 |  |
| 5.8 | Compression de document | 5.7 |  |
| 5.9 | Archivage des contenus | 5.8 |  |
| 6.1 | Poids maximum par écran | 6.1 |  |
| 6.2 | Requêtes par écran | 6.1 |  |
| 6.3 | Mise en cache | 6.2 |  |
| 6.4 | Compression des ressources | 6.3 |  |
| 6.5 | Dimensions des médias | 6.4 |  |
| 6.6 | Chargement progressif | 6.5 |  |
| 6.7 | Composants utiles des bibliothèques | 6.5 |  |
| 6.8 | Ressources inutilisées | 6.5 |  |
| 6.9 | Stockage côté client | 6.2 |  |
| 6.10 | Usage des capteurs | 6.6 |  |
| 6.11 | Ressources sur un même domaine | 6.7 |  |
| 7.1 | Cache serveur | 7.1 |  |
| 7.2 | Compression côté serveur | 6.3 |  |
| 7.3 | Durées de conservation | 7.2 |  |
| 7.4 | Archivage ou suppression | 7.2 |  |
| 7.5 | Traitement en arrière-plan | 7.3 |  |
| 8.1 | Code de conduite européen | 8.1 |  |
| 8.2 | Démarche de l'hébergeur | 8.1 |  |
| 8.3 | Gestion durable des équipements | 8.2 |  |
| 8.4 | Indicateurs de l'hébergeur | 8.1 |  |
| 8.5 | PUE | 8.3 |  |
| 8.6 | WUE | 8.4 |  |
| 8.7 | Électricité renouvelable | 8.5 |  |
| 8.8 | Localisation | 8.6 |  |
| 8.9 | Données chaudes et froides | 8.8 |  |
| 8.10 | Duplication des données | 8.9 |  |
| 8.11 | Redondance | 8.9 (en partie) | Le critère 8.9 traite la duplication des données, pas la redondance des serveurs. |
| 8.12 | Chaleur fatale | 8.7 |  |

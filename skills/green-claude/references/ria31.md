# RIA31, Référentiel IA éthique et responsable de l'INR

Les 41 questions du RIA31 reformulées en actions et en preuves, à consulter quand une équipe conçoit, achète ou évalue un service qui utilise l'IA.

- Source : *RIA31, Référentiel IA éthique et responsable*, Institut du Numérique Responsable / ISIT et groupe de travail IA, <https://ref-ia.isit-europe.org/> (5 familles, 13 recommandations, 41 critères, consulté le 17 octobre 2026). [Méthodologie v1.21, juin 2024](https://ref-ia.isit-europe.org/data/method_FR.pdf) : D. Didier, F. Abrikh, E. Benoits. Cette méthode annonce 31 critères.
- Licence de ce fichier : CC BY-SA 4.0, <https://creativecommons.org/licenses/by-sa/4.0/>. Le site affiche la Licence Ouverte 2.0, la méthode CC BY-SA 4.0.
- Modifications : l'INR a reformulé les questions et ajouté des preuves attendues ; Green Claude a condensé le tout. Les numéros 1 à 41 suivent l'ordre du site ; le code entre parenthèses est celui du RIA31.
- Le RIA31 n'est pas le règlement européen sur l'IA. `eco-audit.sh` ne vérifie aucun de ces points : l'équipe répond avec ses preuves.

## STR : Stratégie

- **1. Contribution utile** (`STR-1_01`). Relier le besoin aux effets sociaux ou environnementaux recherchés, et examiner les effets contraires. Preuve : cible pertinente, bénéficiaires et indicateur ; citer un ODD ne démontre pas un bénéfice.
- **2. Durée de vie** (`STR-1_02-1`). Prévoir maintenance, support, remplacement des dépendances et sortie du service. Preuve : plan de maintien et scénario de fin de vie.
- **3. Réutilisation** (`STR-1_02-2`). Isoler les composants réutilisables et documenter leurs interfaces et droits d’usage. Preuve : essai de réutilisation dans un second contexte, sans créer une abstraction sans besoin.
- **4. Besoin** (`STR-1_03-1, occurrence 1`). Vérifier le problème réel, les utilisateurs et la valeur attendue avant de retenir l’IA. Preuve : recherche utilisateur ou usage observé.
- **5. Alternative simple** (`STR-1_03-2`). Comparer avec une procédure humaine ou déterministe adaptée. Preuve : même tâche et seuil de qualité, coût total et risques comparés.
- **6. Alternative au génératif** (`STR-1_03-1, occurrence 2`). Si l’IA est utile, examiner un modèle spécialisé ou non génératif. Preuve : évaluation représentative face au génératif, incluant reprises et ressources.
- **7. Regards croisés** (`STR-1_04`). Associer les compétences nécessaires au contexte et les personnes exposées aux effets du système. Preuve : contributions effectives et décisions ; une liste de noms ne suffit pas.
- **8. Arbitrage éthique** (`STR-1_05-1`). Désigner une instance proportionnée capable de traiter les risques éthiques et environnementaux. Preuve : mandat, compétences, décisions et suivi ; pas de comité imposé pour une petite correction.
- **9. Suivi de la finalité** (`STR-1_05-2`). Réexaminer finalité, sources et usages lors des changements significatifs. Preuve : historique des arbitrages et alertes examinées.
- **10. Essais adverses** (`STR-1_06`). Tester les détournements et comportements inattendus pertinents dans un environnement autorisé. Preuve : scénarios adverses, résultats, corrections et risques résiduels.
- **11. Regard indépendant** (`STR-1_07`). Pour une évaluation formelle, demander une revue compétente indépendante de la réalisation. Preuve : mandat et rapport avec périmètre et conflits d’intérêts ; une auto-revue ne la remplace pas.
- **12. Gouvernance des données** (`STR-2_01`). Attribuer responsabilités, droits d’accès, usages et conservation sur tout le cycle de vie. Preuve : traçabilité, tests d’accès et d’expiration.

## CAD : Cadre

- **13. Compétences des acteurs** (`CAD-1_01`). Adapter formation et accompagnement aux concepteurs, opérateurs et utilisateurs. Preuve : exercice pratique et couverture.
- **14. Grille de confiance** (`CAD-2_01-1`). Documenter les exigences de confiance retenues et leur applicabilité, puis les relier à des contrôles. Preuve : matrice datée avec sources ; ne pas assimiler une grille de confiance à une preuve de conformité au règlement IA.
- **15. Risques transversaux** (`CAD-2_01-2`). Examiner équité, transparence, sécurité, explication et protection des données ensemble. Preuve : risques, responsables et tests ciblés.
- **16. Dossier technique** (`CAD-2_02`). Versionner les informations sur modèles, données, limites, essais et risques, y compris les composants achetés. Preuve : dossier correspondant à la version déployée, pièces fournisseur et lacunes explicites.
- **17. Contrôles proportionnés** (`CAD-2_03`). Adapter intensité et fréquence des contrôles à la gravité et à la probabilité des risques. Preuve : justification, seuils et réexamen ; conserver les protections nécessaires sans multiplier les validations inutiles.
- **18. Cycle de vie complet** (`CAD-3_01-1`). Inclure préparation des données, acquisition, entraînement, exploitation et retrait dans l’analyse. Preuve : étapes, acteurs, impacts et risques identifiés, y compris externalisés.
- **19. Amélioration par étape** (`CAD-3_01-2`). Choisir des améliorations mesurables pour les étapes les plus contributrices. Preuve : comparaison de ressources et effets sociaux, sans transfert de charge caché.
- **20. Références applicables** (`CAD-4_01`). Sélectionner les textes et référentiels pertinents pour le contexte, avec édition et périmètre. Preuve : registre de sources et examen compétent des obligations ; ne pas reprendre les dates juridiques du site sans vérification actuelle.
- **21. Catalogue des outils** (`CAD-4_02-1`). Documenter les outils autorisés, leur usage, limites et responsable. Preuve : inventaire consultable et configuration correspondant à la pratique.
- **22. Veille utile** (`CAD-4_02`). Réexaminer les outils après incident, évolution de risque ou changement significatif. Preuve : revue datée, décision et test de migration si nécessaire ; pas de mise à jour aveugle.

## UX : Expérience utilisateur

- **23. Engagement explicite** (`UX-1_01`). Préparer une présentation claire des engagements, limites et contacts du service. Preuve : texte cohérent avec les pratiques vérifiées ; publication par une personne autorisée.
- **24. Réglages compréhensibles** (`UX-1_02`). Proposer uniquement les réglages utiles que l’utilisateur peut comprendre et maîtriser. Preuve : essai de tâche et valeurs par défaut sûres ; ne pas exposer des paramètres techniques sans utilité.
- **25. Interaction annoncée** (`UX-1_03-1`). Rendre visible le rôle de l’IA avant que l’utilisateur ne s’y fie. Preuve : test du parcours réel, y compris erreurs et transfert humain.
- **26. Choix de la personne** (`UX-1_03-2`). Identifier le profilage et les mécanismes influençant le comportement ; prévoir les choix et alternatives applicables. Preuve : essai du refus et de l’alternative ; analyse des droits selon le contexte, sans déduire leur portée du seul référentiel.
- **27. Analyse des émotions** (`UX-1_03-3`). Repérer toute analyse émotionnelle et demander une revue de sa nécessité et de son admissibilité avant usage. Preuve : décision compétente et information vérifiée si usage autorisé ; informer ne suffit pas à rendre une pratique admissible.
- **28. Origine des contenus** (`UX-1_03-4`). Indiquer de manière appropriée quand le contenu fourni provient de l’IA. Preuve : vérification des sorties et exports ; information fidèle sans faux certificat d’origine.

## FRT : Frontend

- **29. Qualité et écarts** (`FRT-1_01`). Tester erreurs, variations et disparités sur les populations et contextes pertinents. Preuve : jeux d’essai, tailles d’échantillon et limites.
- **30. Explication vérifiable** (`FRT-1_02`). Expliquer les facteurs réellement connus et les limites du résultat dans une forme compréhensible. Preuve : cas d’explication correcte et de source manquante ; ne pas inventer le raisonnement interne.
- **31. Responsabilité humaine** (`FRT-1_03`). Attribuer les décisions et interventions nécessaires aux personnes habilitées. Preuve : test de rejet, correction, arrêt et absence de réviseur.
- **32. Marquage de provenance** (`FRT-1_04`). Examiner un marquage de provenance adapté au média et aux usages, quand il est pertinent. Preuve : test après export ou transformation, limites d’effacement et d’erreur ; ni filigrane invisible systématique ni promesse de détection parfaite.

## BCK : Backend

- **33. Outils de sécurité** (`BCK-1_01`). Mettre à disposition des tests adaptés aux menaces du système IA. Preuve : exécution sur entrées hostiles et contrôle des droits ; pas seulement une bibliothèque installée.
- **34. Choix techniques mesurés** (`BCK-1_02`). Comparer les solutions techniques à service et qualité équivalents. Preuve : profil ou mesure représentative ; indiquer les impacts inconnus. Aucun langage ou framework n’est intrinsèquement vert.
- **35. Modèle ajusté** (`BCK-2_01`). Comparer réemploi, compression ou spécialisation du modèle avec l’existant. Preuve : qualité, sécurité et ressources totales mesurées ; conserver le candidat répondant au besoin, sans gain présumé.
- **36. Corpus fiable** (`BCK-2_02`). Contrôler origine, qualité et contamination des données, notamment synthétiques. Preuve : échantillonnage documenté, séparation entraînement/test et erreurs suivies.
- **37. Langues et cultures** (`BCK-2_03`). Évaluer les langues et contextes culturels réellement visés. Preuve : résultats par langue et limites des données ; ne pas imposer une proportion uniforme sans besoin.
- **38. Partage maîtrisé** (`BCK-3_01-1`). Étudier le partage des composants et jeux d’essai réutilisables lorsque droits et confidentialité le permettent. Preuve : licence, contrôle des données et décision autorisée ; aucune publication automatique de corpus.
- **39. Conditions connues** (`BCK-3_01-2`). Documenter conditions d’usage, limites éthiques et données d’empreinte disponibles. Preuve : versions, périmètres, méthodes et inconnues ; prix et tokens ne valent pas mesure carbone.
- **40. Provenance des composants** (`BCK-4_01`). Tracer sources, versions et licences des composants, modèles et données intégrés. Preuve : inventaire et vérification des droits, intégrité et maintenance ; reformuler ne supprime pas les obligations de licence.
- **41. Données nécessaires** (`BCK-5_01`). Limiter copies, transferts et conservation aux usages justifiés. Preuve : cartographie, volumes et tests de rétention.

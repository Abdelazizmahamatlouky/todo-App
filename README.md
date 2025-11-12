Todo App - Gestionnaire de Tâches Avancé

Description du Projet

Todo App est une application de gestion de tâches sophistiquée développée avec Flutter. 
Elle offre une expérience utilisateur moderne et intuitive pour organiser, suivre et gérer vos tâches quotidiennes avec efficacité.
L'application combine des fonctionnalités avancées avec un design élégant pour répondre aux besoins des utilisateurs exigeants.

Fonctionnalités Principales

-Gestion Complète des Tâches

L'application permet une gestion complète du cycle de vie des tâches. 
Les utilisateurs peuvent créer de nouvelles tâches en spécifiant un titre, une description détaillée, une catégorie organisationnelle, un niveau de priorité et une date d'échéance précise. 
Le système de priorité visuelle utilise un code couleur intuitif : rouge pour les tâches urgentes, orange pour les priorités moyennes et vert pour les tâches moins pressantes.

Chaque tâche peut être marquée comme terminée avec une animation fluide, modifiée à tout moment pour refléter les changements, ou supprimée lorsque nécessaire.
L'interface offre un accès rapide à ces actions grâce à des boutons contextuels bien positionnés.

-Organisation et Catégorisation

Pour une organisation optimale, l'application propose un système de catégories prédéfinies incluant le travail, les activités personnelles, les courses, la santé et les loisirs. 
Chaque catégorie est identifiée par une icône distinctive et une couleur spécifique, permettant une reconnaissance visuelle immédiate. Les utilisateurs peuvent filtrer leurs tâches par catégorie pour se concentrer sur des domaines particuliers de leur vie.

-Système de Rappels Intelligents

Le système de notifications intelligentes constitue l'une des fonctionnalités les plus avancées de l'application. 
Les utilisateurs peuvent activer des rappels pour chaque tâche, programmés à des intervalles stratégiques : 1 minute, 5 minutes, 30 minutes, 1 heure et 1 jour avant l'échéance. 
Une notification supplémentaire se déclenche exactement à la date et l'heure d'échéance.

Ces notifications persistent même lorsque l'application est fermée et utilisent le fuseau horaire local de l'appareil pour une précision absolue.
Chaque notification inclut des vibrations et des sons distinctifs pour assurer qu'aucune échéance importante n'est oubliée.

-Interface Utilisateur Avancée

L'interface a été conçue avec un souci constant de l'expérience utilisateur. 
Elle présente un tableau de bord complet avec des statistiques en temps réel : nombre total de tâches, taux d'accomplissement, tâches en cours et urgentes. 
Un système de recherche en temps réel permet de trouver instantanément n'importe quelle tâche selon son titre, sa description ou sa catégorie.

Les filtres multiples permettent de trier les tâches par statut (toutes, terminées, en cours, en retard, urgentes), par priorité ou par date. 
Chaque état de tâche est représenté visuellement : les tâches terminées en vert, les tâches en cours en orange, les tâches en retard en rouge et les tâches urgentes dans une couleur distinctive.

-Personnalisation et Thèmes

L'application supporte entièrement les thèmes clair et sombre, avec une transition animée fluide entre les deux modes. 
Les utilisateurs peuvent basculer entre ces thèmes selon leurs préférences ou les conditions d'éclairage. 
La palette de couleurs principale utilise un bleu professionnel (#42A5F5) pour les éléments interactifs, créant une identité visuelle cohérente et agréable.

Architecture Technique

Structure du Projet

L'application suit une architecture Modèle-Vue-Contrôleur (MVC) avec une séparation claire des responsabilités.
Le dossier models contient les définitions de données pour les tâches, catégories et priorités.
Le dossier providers gère l'état de l'application avec ChangeNotifier pour une réactivité optimale. 
Les services encapsulent la logique métier pour la persistance des données et les notifications.

Persistance des Données

La persistance des données est assurée par Hive, une base de données légère et performante. 
Toutes les tâches et catégories sont sauvegardées localement sur l'appareil, garantissant un accès rapide aux données même sans connexion internet. 
Le système gère automatiquement la création, la lecture, la mise à jour et la suppression des entrées.

Gestion d'État

L'état de l'application est géré efficacement grâce au package Provider.
Le TaskProvider centralise la logique métier des tâches, le ThemeProvider gère les préférences d'apparence et le FilterProvider s'occupe des critères de filtrage. 
\Cette architecture permet une maintenance aisée et des performances optimales.

Notifications Locales

Le système de notifications utilise le package flutter_local_notifications pour programmer des rappels précis. 
Les notifications sont configurées pour fonctionner même lorsque l'application est en arrière-plan ou fermée. 
Le service gère intelligemment les identifiants de notification pour éviter les conflits et assurer une livraison fiable.

Installation et Configuration

Prérequis

Pour exécuter ce projet, Flutter SDK version 3.0 ou supérieure est requis.
Le projet est compatible avec Android et iOS, avec des configurations spécifiques pour chaque plateforme.

Étapes d'Installation

1. Clonez le repository du projet
2. Accédez au dossier du projet dans votre terminal
3. Exécutez la commande `flutter pub get` pour installer les dépendances
4. Exécutez la commande `flutter packages pub run build_runner build` pour générer les adaptateurs Hive
5. Connectez un appareil ou démarrez un émulateur
6. Lancez l'application avec `flutter run`

Configuration Android

Sur Android, les permissions appropriées sont configurées dans le fichier AndroidManifest.xml pour permettre les notifications et les vibrations.
Le canal de notification est créé automatiquement avec une importance élevée pour garantir la visibilité des rappels.

Configuration iOS

Sur iOS, les permissions de notification sont demandées dynamiquement à l'utilisateur lors du premier lancement. 
L'application respecte les guidelines d'Apple concernant les notifications et l'interface utilisateur.

Utilisation de l'Application

Création de Tâches

Pour créer une nouvelle tâche, appuyez sur le bouton flottant en bas de l'écran principal.
Remplissez le formulaire avec les détails de la tâche : titre obligatoire, description optionnelle, catégorie, priorité, date et heure d'échéance. 
Activez les rappels si nécessaire et sauvegardez la tâche.

Gestion des Tâches Existantes

Sur l'écran principal, les tâches sont affichées sous forme de cartes interactives.
Appuyez sur une tâche pour voir ses détails complets, utilisez le bouton de modification pour ajuster ses paramètres, ou faites un swipe pour la supprimer.
Le bouton de bascule permet de marquer rapidement une tâche comme terminée ou non.

Navigation et Organisation

Utilisez la barre de recherche en haut pour trouver des tâches spécifiques.
Les filtres de statut permettent de visualiser seulement les tâches qui vous intéressent à un moment donné. 
Le tableau de bord accessible via la navigation inférieure offre une vue d'ensemble de votre productivité avec des graphiques et statistiques détaillées.


Dépendances Principales

- flutter_local_notifications : Gestion des notifications locales
- provider : Gestion d'état
- hive : Base de données locale
- timezone : Gestion des fuseaux horaires
- collection : Utilitaires de collections


Accessibilité

L'interface a été conçue en respectant les principes d'accessibilité. 
Les contrastes de couleurs sont suffisants pour une bonne lisibilité, les tailles de texte sont adaptatives et les interactions sont prévues pour être utilisables par le plus grand nombre.

Performance

L'application est optimisée pour des performances fluides même avec un grand nombre de tâches.
Les animations sont calculées efficacement et les opérations de base de données sont exécutées de manière asynchrone pour ne pas bloquer l'interface utilisateur.

Développement Future

Le projet est structuré pour permettre des extensions futures.
Parmi les améliorations envisagées : la synchronisation cloud, le partage de tâches entre utilisateurs, les sous-tâches, les pièces jointes, l'intégration avec des calendriers externes et des rapports avancés de productivité.

Résolution des Problèmes Courants

Problèmes de Notifications

Si les notifications ne s'affichent pas, vérifiez que les permissions sont accordées dans les paramètres de l'application. 
Sur Android, assurez-vous que l'application n'est pas optimisée pour la batterie. 
Sur iOS, confirmez que les notifications sont autorisées dans les paramètres système.

Problèmes de Performance

En cas de ralentissements avec un grand nombre de tâches, l'application utilise le chargement paresseux et la virtualisation des listes pour maintenir des performances optimales. 
Les opérations de base de données sont exécutées en arrière-plan.

Problèmes de Données

Si des données semblent corrompues, l'application inclut des mécanismes de récupération automatique. 
En dernier recours, vous pouvez effacer les données de l'application dans les paramètres système.

Contribution au Projet

Les contributions sont les bienvenues. Pour contribuer :

1. Forkez le repository
2. Créez une branche pour votre fonctionnalité
3. Committez vos changements
4. Poussez vers la branche
5. Créez une Pull Request



Support

Pour toute question ou problème, veuillez ouvrir une issue sur le repository GitHub du projet. Nous nous efforçons de répondre dans les plus brefs délais.

Notes de Version

Version 1.0.0

- Version initiale avec toutes les fonctionnalités de base
- Gestion complète des tâches avec catégories et priorités
- Système de notifications avancé
- Interface utilisateur moderne et responsive
- Support des thèmes clair et sombre

Cette application représente une solution complète et professionnelle pour la gestion des tâches, alliant simplicité d'utilisation et fonctionnalités avancées pour répondre aux besoins des utilisateurs modernes exigeants.
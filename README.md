# SN_Medocs

SN_Medocs est une application Flutter de démonstration pour la gestion de pharmacies et d'un catalogue de médicaments. Ce dépôt regroupe :

- un flux visiteur (recherche par région, suggestions),
- un module pharmacie (profil, adresse, horaires, gestion),
- un catalogue central de médicaments pour l'administrateur,
- persistance locale via SharedPreferences pour pharmacies et catalogue,
- tests widget de base pour l'application.

## Aperçu rapide

- Langage : Dart / Flutter
- Gestion d'état : `provider`
- Persistance locale : `shared_preferences`

## Prérequis

- Flutter SDK (version stable compatible avec `sdk: '>=3.0.0 <4.0.0'` dans `pubspec.yaml`).
- Android Studio / Xcode ou un appareil/simulateur connecté.

## Installation

1. Installez les dépendances :

```bash
flutter pub get
```

2. (Optionnel) Formatez le code :

```bash
dart format .
```

## Lancer l'application

Sur un appareil ou émulateur connecté :

```bash
flutter run
```

Pour cibler un device précis :

```bash
flutter run -d <device-id>
```

## Analyse et tests

Exécuter l'analyse statique :

```bash
flutter analyze
```

Exécuter les tests unitaires / widget :

```bash
flutter test
```

Note : un test widget principal se trouve dans [test/widget_test.dart](test/widget_test.dart). Le test a été stabilisé pour gérer le splash screen et la sélection de rôle (défilement).

## Architecture et fichiers clés

Le projet suit une séparation simple `models` / `providers` / `screens` / `widgets` :

- **Entrée de l'app** : [lib/main.dart](lib/main.dart)
- **Thème** : [lib/core/themes/app_theme.dart](lib/core/themes/app_theme.dart)
- **Modèles** :
  - [lib/models/medicament_model.dart](lib/models/medicament_model.dart)
  - [lib/models/pharmacy_model.dart](lib/models/pharmacy_model.dart)
- **Providers (state)** :
  - [lib/providers/medicament_provider.dart](lib/providers/medicament_provider.dart)
  - [lib/providers/pharmacy_provider.dart](lib/providers/pharmacy_provider.dart)
  - [lib/providers/catalogue_provider.dart](lib/providers/catalogue_provider.dart)
- **Écrans importants** :
  - [lib/screens/visiteur_screen.dart](lib/screens/visiteur_screen.dart) — flux visiteur (région obligatoire, coordonnées optionnelles)
  - [lib/screens/pharmacy_management_screen.dart](lib/screens/pharmacy_management_screen.dart) — gestion d'une pharmacie et horaires
  - [lib/screens/itinerary_screen.dart](lib/screens/itinerary_screen.dart) — détails / itinéraire
  - [lib/screens/role_selection_screen.dart](lib/screens/role_selection_screen.dart) — choix du rôle (rendre la vue scrollable pour éviter overflow)

## Persistance

Les données locales (liste de pharmacies, catalogue et disponibilités) sont sérialisées en JSON et stockées via `SharedPreferences`. Voir l'implémentation dans :

- [lib/providers/pharmacy_provider.dart](lib/providers/pharmacy_provider.dart)
- [lib/providers/catalogue_provider.dart](lib/providers/catalogue_provider.dart)

## Comportements spécifiques

- Le visiteur doit renseigner sa région avant d'accéder aux recherches (persisté localement).
- Les recherches de pharmacies prennent en charge un tri par distance; si l'utilisateur renseigne ses coordonnées, elles sont utilisées pour le tri.
- La gestion des horaires de pharmacie (jours ouverts, créneaux) est disponible dans l'écran de gestion.

## Git / Branches

La branche de développement contenant les derniers travaux locaux s'appelle `diego`. Si vous souhaitez pousser ces changements vers le dépôt distant :

```bash
git checkout diego
git push origin diego
```

Remarque : le dépôt local a subi des opérations de basculement (création de `diego`, revert sur `main` et fusion). Vérifiez `git log --oneline --graph --all` pour l'historique si besoin.

## Points connus et pistes d'amélioration

- Quelques avertissements de dépréciation subsistent (ex. usages de `withOpacity`, et `FormField` `value` → `initialValue`). Ils sont non bloquants mais peuvent être nettoyés.
- Intégration carte/GPS en production : les composants cartographiques présents dans des archives ajoutées ont été simplifiés; pour une expérience complète, intégrer `flutter_map` ou `google_maps_flutter` et un backend de routage (OSRM, Mapbox, Google Directions).
- Synchronisation serveur : actuellement tout est local (SharedPreferences). Ajouter une API backend permettra de synchroniser catalogues et pharmacies entre appareils.

## Où poser des questions

Si vous voulez que je :

- commit et pousse le `README.md` pour vous, dites-le et je l'ajouterai au dépôt et créerai un commit,
- pousse la branche `diego` vers le remote, ou
- corrige automatiquement les dépréciations restantes,

indiquez quelle action vous préférez et je l'exécuterai.

---

Fait le: May 31, 2026
# MonApp — Application Flutter Pharmacie

Application Flutter moderne avec thème vert/blanc, architecture MVVM et gestion d'état via `provider`.

## Démarrage rapide

```bash
flutter pub get
flutter run
```

## Structure du projet

```
lib/
├── core/
│   ├── constants/    # AppColors, AppTexts
│   ├── themes/       # AppTheme (Material 3)
│   └── utils/        # Validators
├── models/           # MedicamentModel
├── providers/        # AuthProvider, MedicamentProvider
├── screens/          # SplashScreen, LoginScreen, HomeScreen
├── widgets/          # PrimaryButton, MedicamentCard
└── main.dart
```

## Écrans

| Écran | Route | Description |
|---|---|---|
| `SplashScreen` | `/` | Logo animé, navigation auto vers Login |
| `LoginScreen` | `/login` | Formulaire email/mot de passe validé |
| `HomeScreen` | `/home` | Liste médicaments + recherche + profil |

## Connexion de test

> Tout e-mail valide + mot de passe ≥ 6 caractères est accepté (simulation sans back-end).

## Dépendances

| Package | Version | Usage |
|---|---|---|
| `provider` | ^6.1.1 | Gestion d'état |
| `cupertino_icons` | ^1.0.6 | Icônes iOS |

## Thème

- Vert principal : `#2E7D32`
- Vert clair : `#4CAF50`
- Fond : `#F5F5F5`
- Surface : `#FFFFFF`

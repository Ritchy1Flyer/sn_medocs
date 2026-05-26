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

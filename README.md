# 💊 MonApp — Application Flutter Pharmacie

Application Flutter moderne avec thème vert/blanc, architecture **MVVM** et gestion d'état via **Provider**.

---

## 🚀 Démarrage rapide

```bash
flutter pub get
flutter run
```

---

## 📁 Structure du projet

```text
lib/
├── core/
│   ├── constants/    # AppColors, AppTexts
│   ├── themes/       # AppTheme (Material 3)
│   └── utils/        # Validators
├── models/           # MedicamentModel
├── providers/        # AuthProvider, MedicamentProvider
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── visiteur_screen.dart
│   ├── detail_medicament_screen.dart
│   └── ajouter_medicament_screen.dart
├── widgets/          # PrimaryButton, MedicamentCard
└── main.dart
```

---

## 📱 Écrans

| Écran | Route | Description |
|------|------|------|
| `SplashScreen` | `/` | Logo animé + choix Visiteur / Pharmacie |
| `LoginScreen` | `/login` | Connexion espace pharmacie |
| `HomeScreen` | `/home` | Gestion des médicaments (CRUD) |
| `VisiteurScreen` | `/visiteur` | Recherche + filtrage par catégorie |
| `DetailMedicamentScreen` | - | Détail, modification, suppression, historique |

---

## ✅ Fonctionnalités

- ✅ Ajout / modification / suppression de médicaments
- ✅ Toggle disponibilité (Disponible / Indisponible)
- ✅ Historique des modifications
- ✅ Filtre par catégorie côté visiteur
- ✅ `dateModification` automatique
- ✅ Stockage local avec `SharedPreferences`
- ✅ Architecture MVVM propre et maintenable

---

## 🔐 Connexion de test

> Tout e-mail valide + mot de passe ≥ 6 caractères est accepté  
> *(simulation sans back-end)*

---

## 📦 Dépendances

| Package | Version | Usage |
|------|------|------|
| `provider` | ^6.1.1 | Gestion d'état |
| `cupertino_icons` | ^1.0.6 | Icônes iOS |
| `shared_preferences` | ^2.5.5 | Stockage local |
| `uuid` | ^4.5.3 | Génération d'IDs uniques |

---

## 🎨 Thème

| Élément | Couleur |
|------|------|
| Vert principal | `#2E7D32` |
| Vert clair | `#4CAF50` |
| Fond | `#F5F5F5` |
| Surface | `#FFFFFF` |

---

## 🛠️ Technologies utilisées

- Flutter
- Dart
- Provider
- SharedPreferences
- Material 3

---

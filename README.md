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
├── widgets/          # PrimaryButton, app_card.dart
└── main.dart
```

---

## 📱 Écrans

| Écran | Route | Description |
|---|---|---|
| `SplashScreen` | `/` | Choix Visiteur / Pharmacie |
| `LoginScreen` | `/login` | Connexion espace pharmacie |
| `HomeScreen` | `/home` | Gestion médicaments — 3 onglets |
| `VisiteurScreen` | `/visiteur` | Recherche + filtre catégorie |
| `DetailMedicamentScreen` | — | Détail, toggle, modification, suppression, historique |
| `AjouterMedicamentScreen` | — | Formulaire ajout / modification |


---

## ✅ Fonctionnalités Dev 2

| Fonctionnalité | Statut |
|---|---|
| Liste des médicaments | ✅ |
| Ajout de médicament | ✅ |
| Modification de médicament | ✅ |
| Suppression avec confirmation | ✅ |
| Toggle Disponible / Indisponible | ✅ |
| Historique des modifications | ✅ |
| Recherche en temps réel | ✅ |
| Filtre par catégorie (visiteur) | ✅ |
| `dateModification` automatique | ✅ |
| Stockage local offline (SharedPreferences) | ✅ |
| Prêt pour migration Firestore | ✅ |

---

## 🔐 Connexion de test

> Tout e-mail valide + mot de passe ≥ 6 caractères est accepté  
> *(simulation sans back-end)*

---

## 📦 Dépendances

| Package | Version | Usage |
|---|---|---|
| `provider` | ^6.1.1 | Gestion d'état |
| `firebase_core` | ^3.6.0 | Firebase Core |
| `firebase_auth` | ^5.3.1 | Authentification |
| `cloud_firestore` | ^5.4.4 | Base de données |
| `shared_preferences` | ^2.5.5 | Stockage local (historique) |
| `uuid` | ^4.5.3 | Génération d'IDs uniques |
| `cupertino_icons` | ^1.0.6 | Icônes iOS |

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

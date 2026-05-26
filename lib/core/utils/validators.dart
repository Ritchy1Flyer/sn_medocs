// lib/core/utils/validators.dart
// Fonctions utilitaires de validation de formulaires.

class Validators {
  Validators._();

  /// Valide une adresse e-mail.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'L\'e-mail est requis.';
    }
    final regex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
    if (!regex.hasMatch(value.trim())) {
      return 'Adresse e-mail invalide.';
    }
    return null;
  }

  /// Valide un mot de passe (6 caractères minimum).
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis.';
    }
    if (value.length < 6) {
      return 'Minimum 6 caractères.';
    }
    return null;
  }
}

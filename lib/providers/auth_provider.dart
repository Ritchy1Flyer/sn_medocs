// lib/providers/auth_provider.dart
// Gestion de l'état d'authentification via ChangeNotifier.

import 'package:flutter/foundation.dart';

enum AuthStatus { idle, loading, authenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.idle;
  String? _errorMessage;
  String? _userEmail;

  AuthStatus get status       => _status;
  String?     get errorMessage => _errorMessage;
  String?     get userEmail    => _userEmail;
  bool        get isLoading    => _status == AuthStatus.loading;

  /// Simule une connexion (sans back-end réel).
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    // Simulation d'un délai réseau
    await Future.delayed(const Duration(seconds: 1));

    // Validation fictive : tout couple valide est accepté
    if (email.isNotEmpty && password.length >= 6) {
      _userEmail = email;
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }

    _errorMessage = 'Identifiants incorrects.';
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  /// Déconnexion.
  void logout() {
    _userEmail = null;
    _status = AuthStatus.idle;
    notifyListeners();
  }
}

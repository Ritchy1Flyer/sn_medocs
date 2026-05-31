import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus { idle, loading, authenticated, error }

enum UserRole { visitor, pharmacist, admin }

class _AppUser {
  final String  email;
  final String  password;
  final UserRole role;
  final String? pharmacyId;

  const _AppUser(this.email, this.password, this.role, this.pharmacyId);
}

class AuthProvider extends ChangeNotifier {
  // ── Comptes de démonstration ─────────────────────────────────────────────
  static const List<_AppUser> _users = [
    _AppUser(
      'pharmacien1@pharmasn.sn',
      'pass123',
      UserRole.pharmacist,
      'pharmacie_001',
    ),
    _AppUser(
      'pharmacien2@pharmasn.sn',
      'pass123',
      UserRole.pharmacist,
      'pharmacie_002',
    ),
    _AppUser(
      'admin@pharmasn.sn',
      'admin123',
      UserRole.admin,
      null,
    ),
  ];

  // ── Clés SharedPreferences ───────────────────────────────────────────────
  static const String _roleKey       = 'user_role_v1';
  static const String _emailKey      = 'user_email_v1';
  static const String _pharmacyIdKey = 'user_pharmacy_id_v1';

  // ── État ────────────────────────────────────────────────────────────────
  AuthStatus _status            = AuthStatus.idle;
  String?    _errorMessage;
  String?    _userEmail;
  UserRole   _role              = UserRole.visitor;
  String?    _currentPharmacyId;

  AuthStatus get status            => _status;
  String?    get errorMessage      => _errorMessage;
  String?    get userEmail         => _userEmail;
  UserRole   get role              => _role;
  String?    get currentPharmacyId => _currentPharmacyId;
  bool       get isLoading         => _status == AuthStatus.loading;
  bool       get isLoggedIn        => _status == AuthStatus.authenticated;

  AuthProvider() {
    _loadPersistedState();
  }

  // ── Persistance au démarrage ─────────────────────────────────────────────
  Future<void> _loadPersistedState() async {
    final prefs      = await SharedPreferences.getInstance();
    final savedRole  = prefs.getString(_roleKey);
    final savedEmail = prefs.getString(_emailKey);
    final savedPhId  = prefs.getString(_pharmacyIdKey);

    if (savedRole  != null) _role             = _roleFromString(savedRole);
    if (savedEmail != null && savedEmail.isNotEmpty) {
      _userEmail         = savedEmail;
      _currentPharmacyId = savedPhId;
      _status            = AuthStatus.authenticated;
    }
    notifyListeners();
  }

  // ── Sélection de rôle (écran d'accueil) ──────────────────────────────────
  void selectRole(UserRole role) {
    _role   = role;
    _status = AuthStatus.idle;
    notifyListeners();
    _saveRole();
  }

  // ── Connexion ─────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _status       = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 700));

    final match = _users.where(
      (u) =>
          u.email    == email.trim().toLowerCase() &&
          u.password == password,
    ).firstOrNull;

    if (match != null) {
      _userEmail         = match.email;
      _role              = match.role;
      _currentPharmacyId = match.pharmacyId;
      _status            = AuthStatus.authenticated;
      notifyListeners();
      await _saveAll();
      return true;
    }

    _errorMessage =
        'Identifiants incorrects.\nVérifiez votre e-mail et mot de passe.';
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  // ── Déconnexion ───────────────────────────────────────────────────────────
  void logout() {
    _userEmail         = null;
    _currentPharmacyId = null;
    _status            = AuthStatus.idle;
    notifyListeners();
    _clearSession();
  }

  // ── Helpers persistance ───────────────────────────────────────────────────
  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey,  _roleToString(_role));
    await prefs.setString(_emailKey, _userEmail ?? '');
    if (_currentPharmacyId != null) {
      await prefs.setString(_pharmacyIdKey, _currentPharmacyId!);
    } else {
      await prefs.remove(_pharmacyIdKey);
    }
  }

  Future<void> _saveRole() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, _roleToString(_role));
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_pharmacyIdKey);
  }

  static String   _roleToString(UserRole r) => r.name;
  static UserRole _roleFromString(String v) =>
      UserRole.values.firstWhere((r) => r.name == v,
          orElse: () => UserRole.visitor);

  // ── Accès aux comptes de démo (pour l'écran de login) ─────────────────────
  static List<Map<String, String>> get demoAccounts => _users
      .map((u) => {
            'email':    u.email,
            'role':     u.role == UserRole.admin ? 'Admin' : 'Pharmacien',
            'password': u.password,
          })
      .toList();

  /// Retourne l'email du pharmacien associé à une pharmacie donnée.
  static String? emailForPharmacy(String pharmacyId) => _users
      .where((u) => u.pharmacyId == pharmacyId)
      .map((u) => u.email)
      .firstOrNull;
}

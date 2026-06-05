import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api/api_client.dart';

enum AuthStatus { idle, loading, authenticated, error }

enum UserRole { visitor, pharmacist }

class AuthProvider extends ChangeNotifier {
  static const String _roleKey       = 'user_role_v1';
  static const String _emailKey      = 'user_email_v1';
  static const String _pharmacyIdKey = 'user_pharmacy_id_v1';
  static const String _tokenKey      = 'user_token_v1';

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

  Future<void> _loadPersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedRole  = prefs.getString(_roleKey);
    final savedEmail = prefs.getString(_emailKey);
    final savedPhId  = prefs.getString(_pharmacyIdKey);
    final savedToken = prefs.getString(_tokenKey);

    if (savedRole  != null) _role             = _roleFromString(savedRole);
    if (savedEmail != null && savedEmail.isNotEmpty && savedToken != null) {
      _userEmail         = savedEmail;
      _currentPharmacyId = savedPhId;
      _status            = AuthStatus.authenticated;
      apiClient.setToken(savedToken);
    }
    notifyListeners();
  }

  void selectRole(UserRole role) {
    _role   = role;
    _status = AuthStatus.idle;
    notifyListeners();
    _saveRole();
  }

  Future<bool> login(String email, String password) async {
    _status       = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await apiClient.post('/auth/login', body: {
        'email':    email.trim().toLowerCase(),
        'password': password,
      });

      final role = data['role'] as String;
      if (role == 'admin') {
        _errorMessage = 'L\'accès admin est disponible uniquement sur l\'interface web.';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }

      _userEmail         = email.trim().toLowerCase();
      _role              = role == 'pharmacist' ? UserRole.pharmacist : UserRole.visitor;
      _status            = AuthStatus.authenticated;
      notifyListeners();

      final token = data['access_token'] as String;
      apiClient.setToken(token);

      if (_role == UserRole.pharmacist) {
        await _loadPharmacyId(data['user_id'] as String);
      }

      await _saveAll(token);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.statusCode == 401
          ? 'Identifiants incorrects.\nVérifiez votre e-mail et mot de passe.'
          : 'Erreur serveur (${e.statusCode})';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Impossible de contacter le serveur.\nVérifiez votre connexion.';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> _loadPharmacyId(String userId) async {
    try {
      final pharmacies = await apiClient.get('/pharmacies') as List;
      final mine = pharmacies.firstWhere(
        (p) => p['owner_id'] == userId,
        orElse: () => null,
      );
      if (mine != null) {
        _currentPharmacyId = mine['id'] as String;
      }
    } catch (_) {
      // Non bloquant
    }
  }

  void logout() {
    _userEmail         = null;
    _currentPharmacyId = null;
    _status            = AuthStatus.idle;
    apiClient.clearToken();
    notifyListeners();
    _clearSession();
  }

  Future<void> _saveAll(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey,  _roleToString(_role));
    await prefs.setString(_emailKey, _userEmail ?? '');
    await prefs.setString(_tokenKey, token);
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
    await prefs.remove(_tokenKey);
  }

  static String   _roleToString(UserRole r) => r.name;
  static UserRole _roleFromString(String v) =>
      UserRole.values.firstWhere((r) => r.name == v, orElse: () => UserRole.visitor);
}

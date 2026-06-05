import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/pharmacy_model.dart';

class PharmacyProvider extends ChangeNotifier {
  final List<PharmacyModel> _pharmacies = [];
  String? _activePharmacyId;
  bool _isLoading = false;
  String? _error;
  int _version = 0;

  List<PharmacyModel> get all         => List.unmodifiable(_pharmacies);
  bool                get isLoading   => _isLoading;
  String?             get error       => _error;
  int                 get version     => _version;
  List<String>        get regions     => _pharmacies.map((p) => p.region).toSet().toList()..sort();

  PharmacyModel? get currentPharmacy => _activePharmacyId == null
      ? null
      : _pharmacies.firstWhere(
          (p) => p.id == _activePharmacyId,
          orElse: () => _pharmacies.first,
        );

  PharmacyProvider() {
    fetchPharmacies();
  }

  Future<void> fetchPharmacies({String? region}) async {
    _isLoading = true;
    _error     = null;
    notifyListeners();

    try {
      final params = <String, String>{};
      if (region != null) params['region'] = region;
      final data = await apiClient.get('/pharmacies', query: params) as List;
      _pharmacies
        ..clear()
        ..addAll(data.map((e) => PharmacyModel.fromApi(e as Map<String, dynamic>)));
      _version++;
    } on ApiException catch (e) {
      _error = 'Erreur API (${e.statusCode})';
    } catch (_) {
      _error = 'Impossible de charger les pharmacies.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setActivePharmacy(String pharmacyId) {
    _activePharmacyId = pharmacyId;
    _version++;
    notifyListeners();
  }

  Future<void> updateCurrentPharmacyProfile({
    required String nom,
    required String adresse,
    required String telephone,
    required String email,
    required String region,
    required double latitude,
    required double longitude,
  }) async {
    if (_activePharmacyId == null) return;
    try {
      await apiClient.put('/pharmacies/$_activePharmacyId', body: {
        'nom':       nom,
        'adresse':   adresse,
        'telephone': telephone,
        'email':     email,
        'region':    region,
        'latitude':  latitude,
        'longitude': longitude,
      });
      await fetchPharmacies();
    } on ApiException catch (e) {
      _error = 'Impossible de mettre à jour (${e.statusCode})';
      notifyListeners();
    }
  }

  Future<void> updateCurrentPharmacyHours(Map<String, String> horaires) async {
    if (_activePharmacyId == null) return;
    final jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    final body = jours.map((j) {
      final h = horaires[j] ?? 'Fermé';
      final parts = h.split('-');
      return {
        'jour': j,
        'heure_ouverture': parts.length == 2 ? parts[0].trim() : null,
        'heure_fermeture': parts.length == 2 ? parts[1].trim() : null,
        'est_ferme': h.trim().toLowerCase() == 'fermé' || h.trim().toLowerCase() == 'ferme',
      };
    }).toList();

    try {
      await apiClient.put('/pharmacies/$_activePharmacyId/horaires', body: body);
      await fetchPharmacies();
    } on ApiException catch (e) {
      _error = 'Erreur mise à jour horaires (${e.statusCode})';
      notifyListeners();
    }
  }

  static const Map<String, (double, double)> _regionCenters = {
    'dakar':      (14.7167, -17.4677),
    'thiès':      (14.7880, -16.9260),
    'thies':      (14.7880, -16.9260),
    'saint-louis':(16.0179, -16.4896),
    'kaolack':    (14.1667, -16.0667),
    'ziguinchor': (12.5680, -16.2735),
  };

  double? distanceFromRegion(String region, PharmacyModel pharmacy) {
    final center = _regionCenters[region.trim().toLowerCase()];
    if (center == null) return null;
    return pharmacy.distanceTo(center.$1, center.$2);
  }
}

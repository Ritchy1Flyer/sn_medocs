// lib/providers/pharmacy_provider.dart
// Gestion des pharmacies partenaires pour la recherche visiteur.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pharmacy_model.dart';

class _RegionPoint {
  final double latitude;
  final double longitude;

  const _RegionPoint(this.latitude, this.longitude);
}

class PharmacyProvider extends ChangeNotifier {
  static const String _storageKeyPharmacies = 'pharmacies_storage_v1';
  static const String _storageKeyActivePharmacy = 'active_pharmacy_id_v1';

  final List<PharmacyModel> _pharmacies = List<PharmacyModel>.from(
    PharmacyModel.sampleData,
  );
  String _activePharmacyId = PharmacyModel.sampleData.first.id;
  int _version = 0;

  int get version => _version;

  PharmacyProvider() {
    _loadPersistedState();
  }

  static const Map<String, _RegionPoint> _regionCenters = {
    'dakar': _RegionPoint(14.7167, -17.4677),
    'thiès': _RegionPoint(14.7880, -16.9260),
    'thies': _RegionPoint(14.7880, -16.9260),
    'saint-louis': _RegionPoint(16.0179, -16.4896),
    'saint louis': _RegionPoint(16.0179, -16.4896),
    'kaolack': _RegionPoint(14.1667, -16.0667),
    'ziguinchor': _RegionPoint(12.5680, -16.2735),
  };

  List<PharmacyModel> get all => List.unmodifiable(_pharmacies);

  PharmacyModel get currentPharmacy =>
      _pharmacies.firstWhere((pharmacy) => pharmacy.id == _activePharmacyId);

  void setActivePharmacy(String pharmacyId) {
    if (_pharmacies.any((pharmacy) => pharmacy.id == pharmacyId)) {
      _activePharmacyId = pharmacyId;
      _version++;
      notifyListeners();
      unawaited(_persistState());
    }
  }

  List<String> get regions {
    final values =
        _pharmacies.map((pharmacy) => pharmacy.region).toSet().toList();
    values.sort();
    return values;
  }

  List<PharmacyModel> pharmaciesForMedication(
    String medicationQuery, {
    required String region,
    double? userLatitude,
    double? userLongitude,
    bool sameRegionOnly = true,
  }) {
    final q = medicationQuery.trim().toLowerCase();
    final regionKey = region.trim().toLowerCase();

    final results = _pharmacies.where((pharmacy) {
      final matchesMedication = q.isEmpty || pharmacy.contientMedicaments(q);
      final matchesRegion = regionKey.isEmpty ||
          pharmacy.region.trim().toLowerCase() == regionKey;
      final isOtherRegion = regionKey.isEmpty ||
          pharmacy.region.trim().toLowerCase() != regionKey;

      return matchesMedication &&
          (sameRegionOnly ? matchesRegion : isOtherRegion);
    }).toList();

    results.sort((a, b) {
      final distanceA = distanceFromSearchPoint(
            region: region,
            pharmacy: a,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
          ) ??
          double.infinity;
      final distanceB = distanceFromSearchPoint(
            region: region,
            pharmacy: b,
            userLatitude: userLatitude,
            userLongitude: userLongitude,
          ) ??
          double.infinity;
      return distanceA.compareTo(distanceB);
    });

    return results;
  }

  double? distanceFromSearchPoint({
    required String region,
    required PharmacyModel pharmacy,
    double? userLatitude,
    double? userLongitude,
  }) {
    if (userLatitude != null && userLongitude != null) {
      return pharmacy.distanceTo(userLatitude, userLongitude);
    }
    return distanceFromRegion(region, pharmacy);
  }

  double? distanceFromRegion(String region, PharmacyModel pharmacy) {
    final center = _regionCenters[_normalize(region)];
    if (center == null) return null;
    return pharmacy.distanceTo(center.latitude, center.longitude);
  }

  void updateCurrentPharmacy(PharmacyModel updatedPharmacy) {
    final index = _pharmacies.indexWhere(
      (pharmacy) => pharmacy.id == updatedPharmacy.id,
    );
    if (index != -1) {
      _pharmacies[index] = updatedPharmacy;
      _version++;
      notifyListeners();
      unawaited(_persistState());
    }
  }

  void updateCurrentPharmacyProfile({
    required String nom,
    required String adresse,
    required String telephone,
    required String email,
    required String region,
    required double latitude,
    required double longitude,
  }) {
    updateCurrentPharmacy(
      currentPharmacy.copyWith(
        nom: nom,
        adresse: adresse,
        telephone: telephone,
        email: email,
        region: region,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }

  void updateCurrentPharmacyHours(Map<String, String> horaires) {
    updateCurrentPharmacy(
      currentPharmacy.copyWith(horaires: horaires),
    );
  }

  /// Bascule le statut vérifié/non-vérifié d'une pharmacie (admin uniquement).
  void toggleVerification(String pharmacyId) {
    final index =
        _pharmacies.indexWhere((p) => p.id == pharmacyId);
    if (index != -1) {
      _pharmacies[index] = _pharmacies[index].copyWith(
        isVerified: !_pharmacies[index].isVerified,
      );
      _version++;
      notifyListeners();
      unawaited(_persistState());
    }
  }

  /// Liste des pharmacies vérifiées.
  List<PharmacyModel> get verified =>
      _pharmacies.where((p) => p.isVerified).toList();

  /// Liste des pharmacies en attente de vérification.
  List<PharmacyModel> get pending =>
      _pharmacies.where((p) => !p.isVerified).toList();

  Future<void> _loadPersistedState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPharmacies = prefs.getString(_storageKeyPharmacies);
    final savedActiveId = prefs.getString(_storageKeyActivePharmacy);

    if (savedPharmacies != null && savedPharmacies.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedPharmacies) as List<dynamic>;
        final loaded = decoded
            .whereType<Map>()
            .map((item) =>
                PharmacyModel.fromMap(Map<String, dynamic>.from(item)))
            .where((pharmacy) => pharmacy.id.isNotEmpty)
            .toList();

        if (loaded.isNotEmpty) {
          _pharmacies
            ..clear()
            ..addAll(loaded);
        }
      } catch (_) {
        // Fallback sur les données intégrées si le stockage est invalide.
      }
    }

    if (savedActiveId != null &&
        _pharmacies.any((pharmacy) => pharmacy.id == savedActiveId)) {
      _activePharmacyId = savedActiveId;
    }

    _version++;
    notifyListeners();
  }

  Future<void> _persistState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKeyPharmacies,
      jsonEncode(_pharmacies.map((pharmacy) => pharmacy.toMap()).toList()),
    );
    await prefs.setString(_storageKeyActivePharmacy, _activePharmacyId);
  }

  static String _normalize(String value) {
    return value.trim().toLowerCase().replaceAll('é', 'e').replaceAll('è', 'e');
  }
}

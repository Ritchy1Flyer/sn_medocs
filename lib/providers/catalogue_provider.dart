import 'package:flutter/foundation.dart';

import '../core/api/api_client.dart';
import '../models/medicament_reference.dart';
import '../models/pharmacy_model.dart';

class ResultatRecherche {
  final PharmacyModel             pharmacie;
  final List<Map<String, dynamic>> medicamentsDispos;
  final double?                   distanceKm;

  const ResultatRecherche({
    required this.pharmacie,
    required this.medicamentsDispos,
    this.distanceKm,
  });
}

class CatalogueProvider extends ChangeNotifier {
  final List<MedicamentReference> _catalogue = [];
  bool    _isLoading = false;
  String? _error;

  List<MedicamentReference> get catalogue  => List.unmodifiable(_catalogue);
  bool                      get isLoading  => _isLoading;
  String?                   get error      => _error;

  List<String> get categories =>
      _catalogue.map((m) => m.categorie).toSet().toList()..sort();

  CatalogueProvider() {
    fetchCatalogue();
  }

  Future<void> fetchCatalogue() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await apiClient.get('/catalogue') as List;
      _catalogue
        ..clear()
        ..addAll(data.map((e) => MedicamentReference.fromApi(e as Map<String, dynamic>)));
    } on ApiException catch (e) {
      _error = 'Erreur catalogue (${e.statusCode})';
    } catch (_) {
      _error = 'Impossible de charger le catalogue.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<MedicamentReference> filtrer({String query = '', String categorie = ''}) {
    final q   = query.trim().toLowerCase();
    final cat = categorie.trim().toLowerCase();
    return _catalogue.where((m) {
      final matchQ = q.isEmpty ||
          m.nomCommercial.toLowerCase().contains(q) ||
          m.dci.toLowerCase().contains(q) ||
          m.categorie.toLowerCase().contains(q);
      final matchC = cat.isEmpty || m.categorie.toLowerCase() == cat;
      return matchQ && matchC;
    }).toList();
  }

  /// Recherche les pharmacies ayant un médicament disponible, via l'API.
  Future<List<ResultatRecherche>> rechercherPourVisiteur({
    required String              query,
    required List<PharmacyModel> toutesLesPharmacies,
    double?                      userLat,
    double?                      userLon,
  }) async {
    if (query.trim().length < 2) return [];
    try {
      final params = <String, String>{'q': query.trim()};
      final data = await apiClient.get('/search', query: params) as List;

      final resultats = data.map((item) {
        final pharmacieData = item as Map<String, dynamic>;
        final pharmacieId   = pharmacieData['pharmacie_id'] as String;

        // Retrouver l'objet PharmacyModel complet depuis la liste déjà chargée
        final pharmacie = toutesLesPharmacies.firstWhere(
          (p) => p.id == pharmacieId,
          orElse: () => PharmacyModel(
            id:          pharmacieId,
            nom:         pharmacieData['pharmacie_nom'] as String? ?? '',
            adresse:     pharmacieData['pharmacie_adresse'] as String? ?? '',
            telephone:   pharmacieData['pharmacie_telephone'] as String? ?? '',
            email:       '',
            region:      pharmacieData['pharmacie_region'] as String? ?? '',
            latitude:    (pharmacieData['latitude']  as num?)?.toDouble() ?? 0,
            longitude:   (pharmacieData['longitude'] as num?)?.toDouble() ?? 0,
            horaires:    const {},
            medicaments: const [],
            isVerified:  pharmacieData['is_verified'] as bool? ?? false,
          ),
        );

        final meds = List<Map<String, dynamic>>.from(
          (pharmacieData['medicaments'] as List?) ?? [],
        );

        final distanceKm = (userLat != null && userLon != null)
            ? pharmacie.distanceTo(userLat, userLon)
            : null;

        return ResultatRecherche(
          pharmacie:         pharmacie,
          medicamentsDispos: meds,
          distanceKm:        distanceKm,
        );
      }).toList();

      resultats.sort((a, b) {
        if (a.distanceKm != null && b.distanceKm != null) {
          return a.distanceKm!.compareTo(b.distanceKm!);
        }
        return a.pharmacie.nom.compareTo(b.pharmacie.nom);
      });
      return resultats;
    } catch (_) {
      return [];
    }
  }

  // ── Stock pharmacien ─────────────────────────────────────────────────────────
  // pharmacyId → { catalogueId → (stockId, disponible) }
  final Map<String, Map<String, _StockEntry>> _stockByPharmacy = {};

  Future<void> fetchPharmacyStock(String pharmacyId) async {
    try {
      final data = await apiClient.get('/pharmacies/$pharmacyId/medicaments') as List;
      final map = <String, _StockEntry>{};
      for (final item in data.cast<Map<String, dynamic>>()) {
        final catalogueId = item['medicament_id'] as String?;
        if (catalogueId != null) {
          map[catalogueId] = _StockEntry(
            stockId:    item['id'] as String,
            disponible: item['disponible'] as bool? ?? false,
          );
        }
      }
      _stockByPharmacy[pharmacyId] = map;
      notifyListeners();
    } catch (_) {
      // Non bloquant
    }
  }

  bool isInStock(String pharmacieId, String medicamentId) =>
      _stockByPharmacy[pharmacieId]?.containsKey(medicamentId) ?? false;

  bool estDisponible(String pharmacieId, String medicamentId) =>
      _stockByPharmacy[pharmacieId]?[medicamentId]?.disponible ?? false;

  int nbDisponibles(String pharmacieId) =>
      _stockByPharmacy[pharmacieId]?.values.where((e) => e.disponible).length ?? 0;

  List<MedicamentReference> disponiblesPourPharmacie(String pharmacieId) {
    final stockMap = _stockByPharmacy[pharmacieId];
    if (stockMap == null) return [];
    return _catalogue
        .where((m) => stockMap[m.id]?.disponible == true)
        .toList();
  }

  Future<void> setDisponible(
    String pharmacieId,
    String catalogueId,
    bool   value,
  ) async {
    final entry = _stockByPharmacy[pharmacieId]?[catalogueId];
    if (entry == null) return;

    entry.disponible = value;
    notifyListeners();

    try {
      await apiClient.put(
        '/pharmacies/$pharmacieId/medicaments/${entry.stockId}',
        body: {'disponible': value},
      );
    } catch (_) {
      entry.disponible = !value;
      notifyListeners();
    }
  }
}

class _StockEntry {
  final String stockId;
  bool disponible;
  _StockEntry({required this.stockId, required this.disponible});
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicament_model.dart';

class HistoriqueEntry {
  final String   action;
  final String   nomMedicament;
  final DateTime date;
  final String   detail;

  HistoriqueEntry({
    required this.action,
    required this.nomMedicament,
    required this.date,
    required this.detail,
  });

  Map<String, dynamic> toMap() => {
        'action':        action,
        'nomMedicament': nomMedicament,
        'date':          date.toIso8601String(),
        'detail':        detail,
      };

  factory HistoriqueEntry.fromMap(Map<String, dynamic> map) => HistoriqueEntry(
        action:        map['action']        ?? '',
        nomMedicament: map['nomMedicament'] ?? '',
        date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
        detail:        map['detail']        ?? '',
      );
}

class MedicamentProvider extends ChangeNotifier {
  static const String _storageKey = 'medicaments_v2';

  final List<MedicamentModel> _all        = [];
  final List<HistoriqueEntry> _historique = [];
  String _query      = '';
  String _pharmacieId = '';

  String get query       => _query;
  String get pharmacieId => _pharmacieId;

  List<MedicamentModel> get all => List.unmodifiable(_all);

  List<String> get regions {
    final values = _all.map((m) => m.region).toSet().toList()..sort();
    return values;
  }

  List<HistoriqueEntry> get historique {
    return (List<HistoriqueEntry>.from(_historique)
          ..sort((a, b) => b.date.compareTo(a.date)))
        .take(20)
        .toList();
  }

  List<MedicamentModel> get filtered {
    final meds = _pharmacieId.isEmpty
        ? _all
        : _all.where((m) => m.pharmacieId == _pharmacieId).toList();
    if (_query.trim().isEmpty) return meds;
    final q = _query.toLowerCase();
    return meds.where((m) =>
        m.nomCommercial.toLowerCase().contains(q) ||
        m.dci.toLowerCase().contains(q) ||
        m.categorie.toLowerCase().contains(q) ||
        m.codeCIP.toLowerCase().contains(q)).toList();
  }

  List<MedicamentModel> get disponibles =>
      _all.where((m) => m.disponible).toList();

  List<String> get categories {
    return (_all.map((m) => m.categorie).toSet().toList()..sort());
  }

  MedicamentProvider() {
    _loadPersistedData();
  }

  // ── Liaison pharmacien connecté ───────────────────────────────────────────
  void setPharmacieId(String id) {
    if (_pharmacieId == id) return;
    _pharmacieId = id;
    _query       = '';
    notifyListeners();
  }

  // ── Recherche ─────────────────────────────────────────────────────────────
  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void clearSearch() {
    _query = '';
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────
  Future<void> ajouterMedicament({
    required String nomCommercial,
    required String dci,
    required String codeCIP,
    required String categorie,
    required String dosage,
    required String formePharmaceutique,
    required double prix,
  }) async {
    final med = MedicamentModel(
      idMedicament:        DateTime.now().microsecondsSinceEpoch.toString(),
      nomCommercial:       nomCommercial,
      dci:                 dci,
      codeCIP:             codeCIP,
      categorie:           categorie,
      dosage:              dosage,
      formePharmaceutique: formePharmaceutique,
      prix:                prix,
      disponible:          false,
      pharmacieId:         _pharmacieId.isNotEmpty ? _pharmacieId : 'pharmacie_001',
      region:              _regionForPharmacy(_pharmacieId),
      dateModification:    DateTime.now(),
    );
    _all.add(med);
    _log('ajout', nomCommercial, '$categorie — $dosage');
    notifyListeners();
    await _persist();
  }

  Future<void> modifierMedicament(MedicamentModel medicament) async {
    final i = _all.indexWhere((m) => m.idMedicament == medicament.idMedicament);
    if (i != -1) {
      _all[i] = medicament.copyWith(dateModification: DateTime.now());
      _log('modification', medicament.nomCommercial,
          'Prix: ${medicament.prix.toStringAsFixed(2)} FCFA — ${medicament.categorie}');
      notifyListeners();
      await _persist();
    }
  }

  Future<void> toggleDisponibilite(String idMedicament) async {
    final i = _all.indexWhere((m) => m.idMedicament == idMedicament);
    if (i != -1) {
      final old = _all[i];
      _all[i] = old.copyWith(
        disponible:       !old.disponible,
        dateModification: DateTime.now(),
      );
      _log('toggle', old.nomCommercial,
          !old.disponible ? 'Marqué disponible' : 'Marqué indisponible');
      notifyListeners();
      await _persist();
    }
  }

  Future<void> supprimerMedicament(String idMedicament) async {
    final i = _all.indexWhere((m) => m.idMedicament == idMedicament);
    if (i != -1) {
      final nom = _all[i].nomCommercial;
      _all.removeAt(i);
      _log('suppression', nom, 'Médicament supprimé définitivement');
      notifyListeners();
      await _persist();
    }
  }

  List<MedicamentModel> medicamentsDisponiblesDansRegion(
    String region, {
    String query = '',
  }) {
    final regionKey = region.trim().toLowerCase();
    final queryKey  = query.trim().toLowerCase();
    return _all.where((m) {
      final matchRegion = regionKey.isEmpty ||
          m.region.trim().toLowerCase() == regionKey;
      final matchQuery = queryKey.isEmpty ||
          m.nomCommercial.toLowerCase().contains(queryKey) ||
          m.dci.toLowerCase().contains(queryKey) ||
          m.categorie.toLowerCase().contains(queryKey);
      return m.disponible && matchRegion && matchQuery;
    }).toList();
  }

  // ── Persistance SharedPreferences ────────────────────────────────────────
  Future<void> _loadPersistedData() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);

    if (saved != null && saved.isNotEmpty) {
      try {
        final decoded = jsonDecode(saved) as List<dynamic>;
        final loaded  = decoded
            .whereType<Map>()
            .map((m) => MedicamentModel.fromMap(Map<String, dynamic>.from(m)))
            .toList();
        if (loaded.isNotEmpty) {
          _all
            ..clear()
            ..addAll(loaded);
          notifyListeners();
          return;
        }
      } catch (_) {
        // Données corrompues → on retombe sur le sample data
      }
    }

    // Première installation : charger le sample data et le persister
    _all.addAll(MedicamentModel.sampleData);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_all.map((m) => m.toMap()).toList()),
    );
  }

  void _log(String action, String nom, String detail) {
    _historique.add(HistoriqueEntry(
      action:        action,
      nomMedicament: nom,
      date:          DateTime.now(),
      detail:        detail,
    ));
    if (_historique.length > 50) _historique.removeRange(0, _historique.length - 50);
  }

  // Région par défaut selon la pharmacie
  static String _regionForPharmacy(String pharmacyId) {
    const map = {
      'pharmacie_001': 'Dakar',
      'pharmacie_002': 'Thiès',
      'pharmacie_003': 'Saint-Louis',
      'pharmacie_004': 'Kaolack',
      'pharmacie_005': 'Ziguinchor',
    };
    return map[pharmacyId] ?? 'Dakar';
  }
}

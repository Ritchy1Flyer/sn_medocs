import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/medicament_model.dart';

// Modèle pour une entrée d'historique
class HistoriqueEntry {
  final String action;       // 'ajout', 'modification', 'suppression', 'toggle'
  final String nomMedicament;
  final DateTime date;
  final String detail;

  HistoriqueEntry({
    required this.action,
    required this.nomMedicament,
    required this.date,
    required this.detail,
  });

  Map<String, dynamic> toMap() => {
    'action': action,
    'nomMedicament': nomMedicament,
    'date': date.toIso8601String(),
    'detail': detail,
  };

  factory HistoriqueEntry.fromMap(Map<String, dynamic> map) => HistoriqueEntry(
    action: map['action'],
    nomMedicament: map['nomMedicament'],
    date: DateTime.parse(map['date']),
    detail: map['detail'],
  );
}

class MedicamentProvider extends ChangeNotifier {
  List<MedicamentModel> _all = [];
  List<HistoriqueEntry> _historique = [];
  String _query = '';
  final _uuid = const Uuid();
  static const String _key = 'medicaments';
  static const String _initializedKey = 'medicaments_initialized';
  static const String _historiqueKey = 'historique_modifications';
  String pharmacieId = 'pharmacie_test_001';

  MedicamentProvider() {
    _initialiser();
  }

  String get query => _query;
  List<MedicamentModel> get all => _all;

  // ✅ Retourne les 20 dernières entrées d'historique (les plus récentes en premier)
  List<HistoriqueEntry> get historique {
    final sorted = List<HistoriqueEntry>.from(_historique)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(20).toList();
  }

  List<MedicamentModel> get filtered {
    final medicaments = _all.where((m) => m.pharmacieId == pharmacieId).toList();
    if (_query.trim().isEmpty) return medicaments;
    final q = _query.toLowerCase();
    return medicaments.where((m) =>
        m.nomCommercial.toLowerCase().contains(q) ||
        m.dci.toLowerCase().contains(q) ||
        m.categorie.toLowerCase().contains(q)).toList();
  }

  List<MedicamentModel> get disponibles =>
      _all.where((m) => m.disponible).toList();

  // ✅ Liste des catégories uniques (pour le filtre visiteur)
  List<String> get categories {
    final cats = _all.map((m) => m.categorie).toSet().toList();
    cats.sort();
    return cats;
  }

  Future<void> _initialiser() async {
    final prefs = await SharedPreferences.getInstance();
    final initialized = prefs.getBool(_initializedKey) ?? false;
    if (!initialized) {
      _all = MedicamentModel.sampleData;
      await prefs.setString(_key, jsonEncode(_all.map((m) => m.toMap()).toList()));
      await prefs.setBool(_initializedKey, true);
    } else {
      final data = prefs.getString(_key);
      if (data != null) {
        final List list = jsonDecode(data);
        _all = list.map((e) => MedicamentModel.fromMap(e)).toList();
      }
    }
    // Charger l'historique
    final histData = prefs.getString(_historiqueKey);
    if (histData != null) {
      final List list = jsonDecode(histData);
      _historique = list.map((e) => HistoriqueEntry.fromMap(e)).toList();
    }
    notifyListeners();
  }

  Future<void> _sauvegarder() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_all.map((m) => m.toMap()).toList()));
  }

  Future<void> _ajouterHistorique(HistoriqueEntry entry) async {
    _historique.add(entry);
    // Garder max 50 entrées en mémoire
    if (_historique.length > 50) {
      _historique = _historique.sublist(_historique.length - 50);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _historiqueKey,
      jsonEncode(_historique.map((e) => e.toMap()).toList()),
    );
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  void clearSearch() {
    _query = '';
    notifyListeners();
  }

  Future<void> ajouterMedicament({
    required String nomCommercial,
    required String dci,
    required String codeCIP,
    required String categorie,
    required String dosage,
    required String formePharmaceutique,
    required double prix,
  }) async {
    final medicament = MedicamentModel(
      idMedicament: _uuid.v4(),
      nomCommercial: nomCommercial,
      dci: dci,
      codeCIP: codeCIP,
      categorie: categorie,
      dosage: dosage,
      formePharmaceutique: formePharmaceutique,
      prix: prix,
      disponible: false,
      pharmacieId: pharmacieId,
      dateModification: DateTime.now(),
    );
    _all.add(medicament);
    await _sauvegarder();
    // ✅ Historique ajout
    await _ajouterHistorique(HistoriqueEntry(
      action: 'ajout',
      nomMedicament: nomCommercial,
      date: DateTime.now(),
      detail: '$categorie — $dosage',
    ));
    notifyListeners();
  }

  Future<void> modifierMedicament(MedicamentModel medicament) async {
    final index = _all.indexWhere((m) => m.idMedicament == medicament.idMedicament);
    if (index != -1) {
      // ✅ dateModification mise à jour automatiquement
      _all[index] = medicament.copyWith(dateModification: DateTime.now());
      await _sauvegarder();
      // ✅ Historique modification
      await _ajouterHistorique(HistoriqueEntry(
        action: 'modification',
        nomMedicament: medicament.nomCommercial,
        date: DateTime.now(),
        detail: 'Prix: ${medicament.prix.toStringAsFixed(2)} € — ${medicament.categorie}',
      ));
      notifyListeners();
    }
  }

  Future<void> toggleDisponibilite(String idMedicament) async {
    final index = _all.indexWhere((m) => m.idMedicament == idMedicament);
    if (index != -1) {
      final ancien = _all[index];
      _all[index] = ancien.copyWith(
        disponible: !ancien.disponible,
        dateModification: DateTime.now(),
      );
      await _sauvegarder();
      // ✅ Historique toggle
      await _ajouterHistorique(HistoriqueEntry(
        action: 'toggle',
        nomMedicament: ancien.nomCommercial,
        date: DateTime.now(),
        detail: !ancien.disponible ? 'Marqué disponible' : 'Marqué indisponible',
      ));
      notifyListeners();
    }
  }

  // ✅ Suppression avec historique
  Future<void> supprimerMedicament(String idMedicament) async {
    final index = _all.indexWhere((m) => m.idMedicament == idMedicament);
    if (index != -1) {
      final nom = _all[index].nomCommercial;
      _all.removeAt(index);
      await _sauvegarder();
      await _ajouterHistorique(HistoriqueEntry(
        action: 'suppression',
        nomMedicament: nom,
        date: DateTime.now(),
        detail: 'Médicament supprimé définitivement',
      ));
      notifyListeners();
    }
  }
}
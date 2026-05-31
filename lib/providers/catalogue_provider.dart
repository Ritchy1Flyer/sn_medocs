import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicament_reference.dart';
import '../models/pharmacy_model.dart';

/// Résultat de recherche visiteur : une pharmacie + les médicaments dispo qui matchent.
class ResultatRecherche {
  final PharmacyModel           pharmacie;
  final List<MedicamentReference> medicamentsDispos;
  final double?                 distanceKm;

  const ResultatRecherche({
    required this.pharmacie,
    required this.medicamentsDispos,
    this.distanceKm,
  });
}

class CatalogueProvider extends ChangeNotifier {
  static const String _keyCatalogue     = 'catalogue_v1';
  static const String _keyDisponibilite = 'disponibilite_v1';

  // ── Catalogue global ──────────────────────────────────────────────────────
  final List<MedicamentReference> _catalogue = [];

  // ── Disponibilités : pharmacieId → Set<medicamentId> ─────────────────────
  // Un médicament présent dans le Set = disponible chez cette pharmacie.
  final Map<String, Set<String>> _disponibilites = {};

  CatalogueProvider() {
    _loadPersistedData();
  }

  // ── Getters catalogue ────────────────────────────────────────────────────

  List<MedicamentReference> get catalogue => List.unmodifiable(_catalogue);

  List<String> get categories {
    return (_catalogue.map((m) => m.categorie).toSet().toList()..sort());
  }

  List<MedicamentReference> filtrer({
    String query     = '',
    String categorie = '',
  }) {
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

  // ── Getters disponibilités ───────────────────────────────────────────────

  bool estDisponible(String pharmacieId, String medicamentId) =>
      _disponibilites[pharmacieId]?.contains(medicamentId) ?? false;

  /// Médicaments disponibles chez une pharmacie donnée.
  List<MedicamentReference> disponiblesPourPharmacie(String pharmacieId) {
    final ids = _disponibilites[pharmacieId] ?? {};
    return _catalogue.where((m) => ids.contains(m.id)).toList();
  }

  /// Nombre de médicaments disponibles chez une pharmacie.
  int nbDisponibles(String pharmacieId) =>
      _disponibilites[pharmacieId]?.length ?? 0;

  // ── Actions pharmacien ───────────────────────────────────────────────────

  Future<void> setDisponible(
    String pharmacieId,
    String medicamentId,
    bool   value,
  ) async {
    _disponibilites.putIfAbsent(pharmacieId, () => {});
    if (value) {
      _disponibilites[pharmacieId]!.add(medicamentId);
    } else {
      _disponibilites[pharmacieId]!.remove(medicamentId);
    }
    notifyListeners();
    await _persistDisponibilites();
  }

  // ── Stats globales (utilisées par le dashboard admin) ────────────────────

  /// Nombre de médicaments disponibles dans au moins une pharmacie.
  int get nbMedicamentsDisponiblesPartout {
    final ids = <String>{};
    for (final set in _disponibilites.values) {
      ids.addAll(set);
    }
    return ids.length;
  }

  /// Nombre total de paires (pharmacie, médicament) actives.
  int get nbTotalDisponibilites =>
      _disponibilites.values.fold(0, (sum, s) => sum + s.length);

  /// Nombre de médicaments du catalogue non disponibles dans aucune pharmacie.
  int get nbMedicamentsSansStock {
    final idsDispos = <String>{};
    for (final set in _disponibilites.values) {
      idsDispos.addAll(set);
    }
    return _catalogue.where((m) => !idsDispos.contains(m.id)).length;
  }

  Future<void> ajouterAuCatalogue(MedicamentReference ref) async {
    // Vérifier que l'id n'existe pas déjà
    if (_catalogue.any((m) => m.id == ref.id)) return;
    _catalogue.add(ref);
    notifyListeners();
    await _persistCatalogue();
  }

  // ── Recherche visiteur ───────────────────────────────────────────────────

  /// Retourne les pharmacies ayant des médicaments correspondant à [query],
  /// triées par distance si les coordonnées utilisateur sont fournies.
  List<ResultatRecherche> rechercherPourVisiteur({
    required String              query,
    required List<PharmacyModel> toutesLesPharmacies,
    double?                      userLat,
    double?                      userLon,
  }) {
    final q = query.trim().toLowerCase();

    // Médicaments du catalogue qui matchent la recherche
    final medsMatchants = q.isEmpty
        ? _catalogue
        : _catalogue.where((m) =>
            m.nomCommercial.toLowerCase().contains(q) ||
            m.dci.toLowerCase().contains(q) ||
            m.categorie.toLowerCase().contains(q)).toList();

    if (medsMatchants.isEmpty && q.isNotEmpty) return [];

    final resultats = <ResultatRecherche>[];

    for (final pharmacie in toutesLesPharmacies) {
      final ids     = _disponibilites[pharmacie.id] ?? {};
      final dispos  = medsMatchants
          .where((m) => ids.contains(m.id))
          .toList();

      // Si recherche vide → afficher toutes les pharmacies avec leurs dispos
      // Si recherche non vide → n'afficher que celles qui ont au moins 1 match
      if (q.isNotEmpty && dispos.isEmpty) continue;
      if (q.isEmpty    && ids.isEmpty)    continue;

      final distanceKm = (userLat != null && userLon != null)
          ? pharmacie.distanceTo(userLat, userLon)
          : null;

      resultats.add(ResultatRecherche(
        pharmacie:         pharmacie,
        medicamentsDispos: q.isEmpty ? disponiblesPourPharmacie(pharmacie.id) : dispos,
        distanceKm:        distanceKm,
      ));
    }

    // Tri par distance si disponible, sinon par nom de pharmacie
    resultats.sort((a, b) {
      if (a.distanceKm != null && b.distanceKm != null) {
        return a.distanceKm!.compareTo(b.distanceKm!);
      }
      return a.pharmacie.nom.compareTo(b.pharmacie.nom);
    });

    return resultats;
  }

  // ── Persistance ───────────────────────────────────────────────────────────

  Future<void> _loadPersistedData() async {
    final prefs = await SharedPreferences.getInstance();

    // Catalogue
    final savedCat = prefs.getString(_keyCatalogue);
    if (savedCat != null && savedCat.isNotEmpty) {
      try {
        final list = (jsonDecode(savedCat) as List)
            .whereType<Map>()
            .map((m) => MedicamentReference.fromMap(Map<String, dynamic>.from(m)))
            .where((m) => m.id.isNotEmpty)
            .toList();
        if (list.isNotEmpty) {
          _catalogue
            ..clear()
            ..addAll(list);
        } else {
          _loadDefaultCatalogue();
        }
      } catch (_) {
        _loadDefaultCatalogue();
      }
    } else {
      _loadDefaultCatalogue();
      await _persistCatalogue();
    }

    // Disponibilités
    final savedDispo = prefs.getString(_keyDisponibilite);
    if (savedDispo != null && savedDispo.isNotEmpty) {
      try {
        final map = jsonDecode(savedDispo) as Map<String, dynamic>;
        map.forEach((pharmacieId, ids) {
          _disponibilites[pharmacieId] =
              Set<String>.from((ids as List).map((e) => e.toString()));
        });
      } catch (_) {
        _loadDefaultDisponibilites();
      }
    } else {
      _loadDefaultDisponibilites();
      await _persistDisponibilites();
    }

    notifyListeners();
  }

  void _loadDefaultCatalogue() {
    _catalogue
      ..clear()
      ..addAll(MedicamentReference.catalogueInitial);
  }

  // Disponibilités initiales pour la démo
  void _loadDefaultDisponibilites() {
    _disponibilites['pharmacie_001'] = {'med_001', 'med_002', 'med_003', 'med_009'};
    _disponibilites['pharmacie_002'] = {'med_005', 'med_007', 'med_010', 'med_014'};
  }

  Future<void> _persistCatalogue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyCatalogue,
      jsonEncode(_catalogue.map((m) => m.toMap()).toList()),
    );
  }

  Future<void> _persistDisponibilites() async {
    final prefs = await SharedPreferences.getInstance();
    final map   = _disponibilites.map(
      (key, val) => MapEntry(key, val.toList()),
    );
    await prefs.setString(_keyDisponibilite, jsonEncode(map));
  }
}

// lib/providers/medicament_provider.dart
// Gestion de la liste des médicaments et de la recherche.

import 'package:flutter/foundation.dart';
import '../models/medicament_model.dart';

class MedicamentProvider extends ChangeNotifier {
  final List<MedicamentModel> _all = MedicamentModel.sampleData;
  String _query = '';

  String get query => _query;

  /// Liste filtrée selon la recherche en cours.
  List<MedicamentModel> get filtered {
    if (_query.trim().isEmpty) return _all;
    final q = _query.toLowerCase();
    return _all
        .where((m) =>
            m.nomCommercial.toLowerCase().contains(q) ||
            m.dci.toLowerCase().contains(q) ||
            m.categorie.toLowerCase().contains(q))
        .toList();
  }

  /// Met à jour la requête de recherche.
  void search(String value) {
    _query = value;
    notifyListeners();
  }

  /// Réinitialise la recherche.
  void clearSearch() {
    _query = '';
    notifyListeners();
  }
}

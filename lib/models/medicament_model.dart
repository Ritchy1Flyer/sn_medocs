// lib/models/medicament_model.dart
// Modèle de données représentant un médicament.

class MedicamentModel {
  final int id;
  final String nomCommercial;
  final String dci;
  final String categorie;
  final String dosage;
  final double prix;
  final bool disponible;

  const MedicamentModel({
    required this.id,
    required this.nomCommercial,
    required this.dci,
    required this.categorie,
    required this.dosage,
    required this.prix,
    required this.disponible,
  });

  /// Données fictives pour la démo.
  static List<MedicamentModel> get sampleData => [
        const MedicamentModel(
          id: 1,
          nomCommercial: 'Doliprane 1000mg',
          dci: 'Paracétamol',
          categorie: 'Antalgique',
          dosage: '1000 mg',
          prix: 2.50,
          disponible: true,
        ),
        const MedicamentModel(
          id: 2,
          nomCommercial: 'Amoxicilline 500mg',
          dci: 'Amoxicilline',
          categorie: 'Antibiotique',
          dosage: '500 mg',
          prix: 4.80,
          disponible: true,
        ),
        const MedicamentModel(
          id: 3,
          nomCommercial: 'Ibuprofène 400mg',
          dci: 'Ibuprofène',
          categorie: 'Anti-inflammatoire',
          dosage: '400 mg',
          prix: 3.20,
          disponible: false,
        ),
        const MedicamentModel(
          id: 4,
          nomCommercial: 'Metformine 850mg',
          dci: 'Metformine',
          categorie: 'Antidiabétique',
          dosage: '850 mg',
          prix: 5.10,
          disponible: true,
        ),
        const MedicamentModel(
          id: 5,
          nomCommercial: 'Ventoline 100µg',
          dci: 'Salbutamol',
          categorie: 'Bronchodilatateur',
          dosage: '100 µg',
          prix: 6.90,
          disponible: true,
        ),
      ];
}

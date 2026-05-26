class MedicamentModel {
  final String idMedicament;
  final String nomCommercial;
  final String dci;
  final String codeCIP;
  final String categorie;
  final String dosage;
  final String formePharmaceutique;
  final double prix;
  final bool disponible;
  final String pharmacieId;
  final DateTime dateModification;

  const MedicamentModel({
    required this.idMedicament,
    required this.nomCommercial,
    required this.dci,
    required this.codeCIP,
    required this.categorie,
    required this.dosage,
    required this.formePharmaceutique,
    required this.prix,
    required this.disponible,
    required this.pharmacieId,
    required this.dateModification,
  });

  Map<String, dynamic> toMap() {
    return {
      'idMedicament': idMedicament,
      'nomCommercial': nomCommercial,
      'dci': dci,
      'codeCIP': codeCIP,
      'categorie': categorie,
      'dosage': dosage,
      'formePharmaceutique': formePharmaceutique,
      'prix': prix,
      'disponible': disponible,
      'pharmacieId': pharmacieId,
      'dateModification': dateModification.toIso8601String(),
    };
  }

  factory MedicamentModel.fromMap(Map<String, dynamic> map) {
    return MedicamentModel(
      idMedicament: map['idMedicament'],
      nomCommercial: map['nomCommercial'],
      dci: map['dci'],
      codeCIP: map['codeCIP'],
      categorie: map['categorie'],
      dosage: map['dosage'],
      formePharmaceutique: map['formePharmaceutique'],
      prix: map['prix'].toDouble(),
      disponible: map['disponible'],
      pharmacieId: map['pharmacieId'],
      dateModification: DateTime.parse(map['dateModification']),
    );
  }

  // ✅ copyWith complet : pharmacieId + dateModification inclus
  MedicamentModel copyWith({
    String? nomCommercial,
    String? dci,
    String? codeCIP,
    String? categorie,
    String? dosage,
    String? formePharmaceutique,
    double? prix,
    bool? disponible,
    String? pharmacieId,
    DateTime? dateModification,
  }) {
    return MedicamentModel(
      idMedicament: idMedicament,
      nomCommercial: nomCommercial ?? this.nomCommercial,
      dci: dci ?? this.dci,
      codeCIP: codeCIP ?? this.codeCIP,
      categorie: categorie ?? this.categorie,
      dosage: dosage ?? this.dosage,
      formePharmaceutique: formePharmaceutique ?? this.formePharmaceutique,
      prix: prix ?? this.prix,
      disponible: disponible ?? this.disponible,
      pharmacieId: pharmacieId ?? this.pharmacieId,
      dateModification: dateModification ?? DateTime.now(),
    );
  }

  static List<MedicamentModel> get sampleData => [
    MedicamentModel(
      idMedicament: '1',
      nomCommercial: 'Doliprane 1000mg',
      dci: 'Paracetamol',
      codeCIP: '3400935686920',
      categorie: 'Antalgique',
      dosage: '1000mg',
      formePharmaceutique: 'Comprimes',
      prix: 2.50,
      disponible: true,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '2',
      nomCommercial: 'Amoxicilline 500mg',
      dci: 'Amoxicilline',
      codeCIP: '3400936789012',
      categorie: 'Antibiotique',
      dosage: '500mg',
      formePharmaceutique: 'Gelule',
      prix: 4.80,
      disponible: true,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '3',
      nomCommercial: 'Ibuprofene 400mg',
      dci: 'Ibuprofene',
      codeCIP: '3400937890123',
      categorie: 'Anti-inflammatoire',
      dosage: '400mg',
      formePharmaceutique: 'Comprimes',
      prix: 3.20,
      disponible: false,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '4',
      nomCommercial: 'Metformine 850mg',
      dci: 'Metformine',
      codeCIP: '3400938901234',
      categorie: 'Antidiabetique',
      dosage: '850mg',
      formePharmaceutique: 'Comprimes',
      prix: 5.10,
      disponible: true,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '5',
      nomCommercial: 'Ventoline 100µg',
      dci: 'Salbutamol',
      codeCIP: '3400939012345',
      categorie: 'Bronchodilatateur',
      dosage: '100µg',
      formePharmaceutique: 'Spray',
      prix: 6.90,
      disponible: true,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '6',
      nomCommercial: 'Artemether 80mg',
      dci: 'Artemether',
      codeCIP: '3400940123456',
      categorie: 'Antipaludique',
      dosage: '80mg',
      formePharmaceutique: 'Comprimes',
      prix: 8.50,
      disponible: false,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '7',
      nomCommercial: 'Omeprazole 20mg',
      dci: 'Omeprazole',
      codeCIP: '3400941234567',
      categorie: 'Gastro-enterologie',
      dosage: '20mg',
      formePharmaceutique: 'Gelule',
      prix: 4.20,
      disponible: true,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
    MedicamentModel(
      idMedicament: '8',
      nomCommercial: 'Cotrimoxazole 480mg',
      dci: 'Cotrimoxazole',
      codeCIP: '3400942345678',
      categorie: 'Antibiotique',
      dosage: '480mg',
      formePharmaceutique: 'Comprimes',
      prix: 3.80,
      disponible: true,
      pharmacieId: 'pharmacie_test_001',
      dateModification: DateTime.now(),
    ),
  ];
}
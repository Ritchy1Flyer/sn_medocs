// Catalogue global des médicaments — indépendant de toute pharmacie.
// La disponibilité par pharmacie est gérée dans CatalogueProvider.

class MedicamentReference {
  final String id;
  final String nomCommercial;
  final String dci;
  final String categorie;
  final String dosage;
  final String formePharmaceutique;
  final double prixIndicatif;
  final DateTime dateAjout;

  const MedicamentReference({
    required this.id,
    required this.nomCommercial,
    required this.dci,
    required this.categorie,
    required this.dosage,
    required this.formePharmaceutique,
    required this.prixIndicatif,
    required this.dateAjout,
  });

  Map<String, dynamic> toMap() => {
        'id':                  id,
        'nomCommercial':       nomCommercial,
        'dci':                 dci,
        'categorie':           categorie,
        'dosage':              dosage,
        'formePharmaceutique': formePharmaceutique,
        'prixIndicatif':       prixIndicatif,
        'dateAjout':           dateAjout.toIso8601String(),
      };

  /// Désérialise la réponse JSON de l'API backend (snake_case).
  factory MedicamentReference.fromApi(Map<String, dynamic> map) =>
      MedicamentReference(
        id:                  map['id']?.toString()              ?? '',
        nomCommercial:       map['nom_commercial']              ?? '',
        dci:                 map['dci']                         ?? '',
        categorie:           map['categorie']                   ?? '',
        dosage:              map['dosage']                      ?? '',
        formePharmaceutique: map['forme_pharmaceutique']        ?? '',
        prixIndicatif:       (map['prix_indicatif'] as num?)?.toDouble() ?? 0,
        dateAjout:
            DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      );

  factory MedicamentReference.fromMap(Map<String, dynamic> map) =>
      MedicamentReference(
        id:                  map['id']?.toString()          ?? '',
        nomCommercial:       map['nomCommercial']           ?? '',
        dci:                 map['dci']                     ?? '',
        categorie:           map['categorie']               ?? '',
        dosage:              map['dosage']                  ?? '',
        formePharmaceutique: map['formePharmaceutique']     ?? '',
        prixIndicatif:       (map['prixIndicatif'] as num?) ?.toDouble() ?? 0,
        dateAjout:
            DateTime.tryParse(map['dateAjout'] ?? '') ?? DateTime.now(),
      );

  MedicamentReference copyWith({
    String?   nomCommercial,
    String?   dci,
    String?   categorie,
    String?   dosage,
    String?   formePharmaceutique,
    double?   prixIndicatif,
  }) =>
      MedicamentReference(
        id:                  id,
        nomCommercial:       nomCommercial       ?? this.nomCommercial,
        dci:                 dci                 ?? this.dci,
        categorie:           categorie           ?? this.categorie,
        dosage:              dosage              ?? this.dosage,
        formePharmaceutique: formePharmaceutique ?? this.formePharmaceutique,
        prixIndicatif:       prixIndicatif       ?? this.prixIndicatif,
        dateAjout:           dateAjout,
      );

  // ── Catalogue initial — médicaments courants au Sénégal ──────────────────
  static List<MedicamentReference> get catalogueInitial => [
        _ref('med_001', 'Doliprane 1000mg',           'Paracétamol',         'Antalgique',          '1000 mg',   'Comprimes',  2.50),
        _ref('med_002', 'Paracétamol 500mg',           'Paracétamol',         'Antalgique',          '500 mg',    'Comprimes',  1.80),
        _ref('med_003', 'Amoxicilline 500mg',          'Amoxicilline',        'Antibiotique',        '500 mg',    'Gelule',     4.80),
        _ref('med_004', 'Amoxicilline 250mg/5ml',      'Amoxicilline',        'Antibiotique',        '250 mg/5ml','Sirop',      6.50),
        _ref('med_005', 'Ibuprofène 400mg',            'Ibuprofène',          'Anti-inflammatoire',  '400 mg',    'Comprimes',  3.20),
        _ref('med_006', 'Ibuprofène 200mg',            'Ibuprofène',          'Anti-inflammatoire',  '200 mg',    'Comprimes',  2.10),
        _ref('med_007', 'Métformine 850mg',            'Metformine',          'Antidiabétique',      '850 mg',    'Comprimes',  5.10),
        _ref('med_008', 'Métformine 500mg',            'Metformine',          'Antidiabétique',      '500 mg',    'Comprimes',  3.90),
        _ref('med_009', 'Ventoline 100µg',             'Salbutamol',          'Bronchodilatateur',   '100 µg',    'Spray',      6.90),
        _ref('med_010', 'Artémether 80mg',             'Artémether',          'Antipaludique',       '80 mg',     'Comprimes',  8.50),
        _ref('med_011', 'Artémether-Luméfantrine',     'Artémether+Luméfant.','Antipaludique',       '20/120 mg', 'Comprimes',  7.00),
        _ref('med_012', 'Quinine 300mg',               'Quinine',             'Antipaludique',       '300 mg',    'Comprimes',  4.50),
        _ref('med_013', 'Chloroquine 100mg',           'Chloroquine',         'Antipaludique',       '100 mg',    'Comprimes',  3.00),
        _ref('med_014', 'Cotrimoxazole 480mg',         'Cotrimoxazole',       'Antibiotique',        '480 mg',    'Comprimes',  3.80),
        _ref('med_015', 'Cotrimoxazole 960mg',         'Cotrimoxazole',       'Antibiotique',        '960 mg',    'Comprimes',  5.20),
        _ref('med_016', 'Ciprofloxacine 500mg',        'Ciprofloxacine',      'Antibiotique',        '500 mg',    'Comprimes',  6.00),
        _ref('med_017', 'Doxycycline 100mg',           'Doxycycline',         'Antibiotique',        '100 mg',    'Gelule',     4.20),
        _ref('med_018', 'Oméprazole 20mg',             'Oméprazole',          'Gastro-entérologie',  '20 mg',     'Gelule',     4.20),
        _ref('med_019', 'Amlodipine 5mg',              'Amlodipine',          'Antihypertenseur',    '5 mg',      'Comprimes',  5.50),
        _ref('med_020', 'Vitamine C 500mg',            'Acide ascorbique',    'Vitamines',           '500 mg',    'Comprimes',  2.00),
        _ref('med_021', 'Fer + Acide folique',         'Sulfate ferreux',     'Suppléments',         '200 mg',    'Comprimes',  1.50),
        _ref('med_022', 'Zinc 20mg',                   'Zinc',                'Suppléments',         '20 mg',     'Comprimes',  1.80),
        _ref('med_023', 'SRO (Sels réhydratation)',    'Chlorure de sodium',  'Réhydratation',       'Sachet',    'Sachet',     0.80),
        _ref('med_024', 'Albendazole 400mg',           'Albendazole',         'Antiparasitaire',     '400 mg',    'Comprimes',  2.50),
        _ref('med_025', 'Mébendazole 500mg',           'Mébendazole',         'Antiparasitaire',     '500 mg',    'Comprimes',  2.20),
      ];

  static MedicamentReference _ref(
    String id,
    String nom,
    String dci,
    String cat,
    String dosage,
    String forme,
    double prix,
  ) =>
      MedicamentReference(
        id:                  id,
        nomCommercial:       nom,
        dci:                 dci,
        categorie:           cat,
        dosage:              dosage,
        formePharmaceutique: forme,
        prixIndicatif:       prix,
        dateAjout:           DateTime(2024, 1, 1),
      );

  // Catégories disponibles dans le catalogue
  static const List<String> categories = [
    'Antalgique',
    'Antibiotique',
    'Anti-inflammatoire',
    'Antipaludique',
    'Antidiabétique',
    'Bronchodilatateur',
    'Gastro-entérologie',
    'Antihypertenseur',
    'Antiparasitaire',
    'Vitamines',
    'Suppléments',
    'Réhydratation',
    'Autre',
  ];

  static const List<String> formes = [
    'Comprimes',
    'Gelule',
    'Sirop',
    'Injectable',
    'Pommade',
    'Spray',
    'Sachet',
    'Gouttes',
  ];
}

class MedicamentModel {
  final String   idMedicament;
  final String   nomCommercial;
  final String   dci;
  final String   codeCIP;
  final String   categorie;
  final String   dosage;
  final String   formePharmaceutique;
  final double   prix;
  final bool     disponible;
  final String   pharmacieId;
  final String   region;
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
    required this.region,
    required this.dateModification,
  });

  int get id => int.tryParse(idMedicament) ?? 0;

  Map<String, dynamic> toMap() => {
        'idMedicament':       idMedicament,
        'nomCommercial':      nomCommercial,
        'dci':                dci,
        'codeCIP':            codeCIP,
        'categorie':          categorie,
        'dosage':             dosage,
        'formePharmaceutique': formePharmaceutique,
        'prix':               prix,
        'disponible':         disponible,
        'pharmacieId':        pharmacieId,
        'region':             region,
        'dateModification':   dateModification.toIso8601String(),
      };

  factory MedicamentModel.fromMap(Map<String, dynamic> map) => MedicamentModel(
        idMedicament:        map['idMedicament'].toString(),
        nomCommercial:       map['nomCommercial']       ?? '',
        dci:                 map['dci']                 ?? '',
        codeCIP:             map['codeCIP']             ?? '',
        categorie:           map['categorie']           ?? '',
        dosage:              map['dosage']              ?? '',
        formePharmaceutique: map['formePharmaceutique'] ?? '',
        prix:                (map['prix'] as num?)?.toDouble() ?? 0,
        disponible:          map['disponible']          ?? false,
        pharmacieId:         map['pharmacieId']         ?? '',
        region:              map['region']              ?? '',
        dateModification:    DateTime.tryParse(map['dateModification'] ?? '') ??
            DateTime.now(),
      );

  MedicamentModel copyWith({
    String?   nomCommercial,
    String?   dci,
    String?   codeCIP,
    String?   categorie,
    String?   dosage,
    String?   formePharmaceutique,
    double?   prix,
    bool?     disponible,
    String?   pharmacieId,
    String?   region,
    DateTime? dateModification,
  }) =>
      MedicamentModel(
        idMedicament:        idMedicament,
        nomCommercial:       nomCommercial       ?? this.nomCommercial,
        dci:                 dci                 ?? this.dci,
        codeCIP:             codeCIP             ?? this.codeCIP,
        categorie:           categorie           ?? this.categorie,
        dosage:              dosage              ?? this.dosage,
        formePharmaceutique: formePharmaceutique ?? this.formePharmaceutique,
        prix:                prix                ?? this.prix,
        disponible:          disponible          ?? this.disponible,
        pharmacieId:         pharmacieId         ?? this.pharmacieId,
        region:              region              ?? this.region,
        dateModification:    dateModification    ?? this.dateModification,
      );

  // ── Données initiales de démo ─────────────────────────────────────────────
  // pharmacie_001 = Pharmacie Point E (Dakar)
  // pharmacie_002 = Pharmacie de Thiès
  static List<MedicamentModel> get sampleData => [
        MedicamentModel(
          idMedicament:        '1',
          nomCommercial:       'Doliprane 1000mg',
          dci:                 'Paracetamol',
          codeCIP:             '3400935686920',
          categorie:           'Antalgique',
          dosage:              '1000 mg',
          formePharmaceutique: 'Comprimes',
          prix:                2.50,
          disponible:          true,
          pharmacieId:         'pharmacie_001',
          region:              'Dakar',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '2',
          nomCommercial:       'Amoxicilline 500mg',
          dci:                 'Amoxicilline',
          codeCIP:             '3400936789012',
          categorie:           'Antibiotique',
          dosage:              '500 mg',
          formePharmaceutique: 'Gelule',
          prix:                4.80,
          disponible:          true,
          pharmacieId:         'pharmacie_001',
          region:              'Dakar',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '3',
          nomCommercial:       'Ventoline 100µg',
          dci:                 'Salbutamol',
          codeCIP:             '3400939012345',
          categorie:           'Bronchodilatateur',
          dosage:              '100 µg',
          formePharmaceutique: 'Spray',
          prix:                6.90,
          disponible:          true,
          pharmacieId:         'pharmacie_001',
          region:              'Dakar',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '4',
          nomCommercial:       'Omeprazole 20mg',
          dci:                 'Omeprazole',
          codeCIP:             '3400941234567',
          categorie:           'Gastro-enterologie',
          dosage:              '20 mg',
          formePharmaceutique: 'Gelule',
          prix:                4.20,
          disponible:          false,
          pharmacieId:         'pharmacie_001',
          region:              'Dakar',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '5',
          nomCommercial:       'Ibuprofene 400mg',
          dci:                 'Ibuprofene',
          codeCIP:             '3400937890123',
          categorie:           'Anti-inflammatoire',
          dosage:              '400 mg',
          formePharmaceutique: 'Comprimes',
          prix:                3.20,
          disponible:          true,
          pharmacieId:         'pharmacie_002',
          region:              'Thiès',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '6',
          nomCommercial:       'Metformine 850mg',
          dci:                 'Metformine',
          codeCIP:             '3400938901234',
          categorie:           'Antidiabetique',
          dosage:              '850 mg',
          formePharmaceutique: 'Comprimes',
          prix:                5.10,
          disponible:          true,
          pharmacieId:         'pharmacie_002',
          region:              'Thiès',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '7',
          nomCommercial:       'Artemether 80mg',
          dci:                 'Artemether',
          codeCIP:             '3400940123456',
          categorie:           'Antipaludique',
          dosage:              '80 mg',
          formePharmaceutique: 'Comprimes',
          prix:                8.50,
          disponible:          false,
          pharmacieId:         'pharmacie_002',
          region:              'Thiès',
          dateModification:    DateTime.now(),
        ),
        MedicamentModel(
          idMedicament:        '8',
          nomCommercial:       'Cotrimoxazole 480mg',
          dci:                 'Cotrimoxazole',
          codeCIP:             '3400942345678',
          categorie:           'Antibiotique',
          dosage:              '480 mg',
          formePharmaceutique: 'Comprimes',
          prix:                3.80,
          disponible:          true,
          pharmacieId:         'pharmacie_002',
          region:              'Thiès',
          dateModification:    DateTime.now(),
        ),
      ];
}

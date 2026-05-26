class Pharmacie {
  Pharmacie({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.telephone,
    required this.email,
    required this.numeroLicence,
    required this.latitude,
    required this.longitude,
    required this.statutCompte,
    required this.dateCreation,
    required this.idPharmacien,
  });

  final String id;
  final String nom;
  final String adresse;
  final String telephone;
  final String email;
  final String numeroLicence;
  final double latitude;
  final double longitude;
  final String statutCompte;
  final DateTime dateCreation;
  final String idPharmacien;

  static const statuts = [
    'En_Attente',
    'Verifie',
    'Rejete',
    'Suspendu',
  ];

  bool get estVerifiee => statutCompte == 'Verifie';

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'adresse': adresse,
      'telephone': telephone,
      'email': email,
      'numeroLicence': numeroLicence,
      'latitude': latitude,
      'longitude': longitude,
      'statutCompte': statutCompte,
      'dateCreation': dateCreation.toUtc().toIso8601String(),
      'idPharmacien': idPharmacien,
    };
  }

  factory Pharmacie.fromMap(String id, Map<String, dynamic> map) {
    return Pharmacie(
      id: id,
      nom: map['nom'] as String? ?? '',
      adresse: map['adresse'] as String? ?? '',
      telephone: map['telephone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      numeroLicence: map['numeroLicence'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      statutCompte: map['statutCompte'] as String? ?? 'En_Attente',
      dateCreation: DateTime.tryParse(map['dateCreation'] as String? ?? '') ??
          DateTime.now(),
      idPharmacien: map['idPharmacien'] as String? ?? '',
    );
  }

  Pharmacie copyWith({
    String? nom,
    String? adresse,
    String? telephone,
    String? email,
    String? numeroLicence,
    double? latitude,
    double? longitude,
  }) {
    return Pharmacie(
      id: id,
      nom: nom ?? this.nom,
      adresse: adresse ?? this.adresse,
      telephone: telephone ?? this.telephone,
      email: email ?? this.email,
      numeroLicence: numeroLicence ?? this.numeroLicence,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      statutCompte: statutCompte,
      dateCreation: dateCreation,
      idPharmacien: idPharmacien,
    );
  }
}

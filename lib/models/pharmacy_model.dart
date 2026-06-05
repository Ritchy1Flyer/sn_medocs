// lib/models/pharmacy_model.dart
// Modèle de données représentant une pharmacie partenaire.

import 'dart:math' as math;

class PharmacyModel {
  final String id;
  final String nom;
  final String adresse;
  final String telephone;
  final String email;
  final String region;
  final double latitude;
  final double longitude;
  final Map<String, String> horaires;
  final List<String> medicaments;
  final bool isVerified;

  const PharmacyModel({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.telephone,
    required this.email,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.horaires,
    required this.medicaments,
    this.isVerified = false,
  });

  PharmacyModel copyWith({
    String? id,
    String? nom,
    String? adresse,
    String? telephone,
    String? email,
    String? region,
    double? latitude,
    double? longitude,
    Map<String, String>? horaires,
    List<String>? medicaments,
    bool? isVerified,
  }) {
    return PharmacyModel(
      id:          id          ?? this.id,
      nom:         nom         ?? this.nom,
      adresse:     adresse     ?? this.adresse,
      telephone:   telephone   ?? this.telephone,
      email:       email       ?? this.email,
      region:      region      ?? this.region,
      latitude:    latitude    ?? this.latitude,
      longitude:   longitude   ?? this.longitude,
      horaires:    horaires    ?? this.horaires,
      medicaments: medicaments ?? this.medicaments,
      isVerified:  isVerified  ?? this.isVerified,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':         id,
      'nom':        nom,
      'adresse':    adresse,
      'telephone':  telephone,
      'email':      email,
      'region':     region,
      'latitude':   latitude,
      'longitude':  longitude,
      'horaires':   horaires,
      'medicaments':medicaments,
      'isVerified': isVerified,
    };
  }

  factory PharmacyModel.fromMap(Map<String, dynamic> map) {
    return PharmacyModel(
      id:          map['id']         as String? ?? '',
      nom:         map['nom']        as String? ?? '',
      adresse:     map['adresse']    as String? ?? '',
      telephone:   map['telephone']  as String? ?? '',
      email:       map['email']      as String? ?? '',
      region:      map['region']     as String? ?? '',
      latitude:    (map['latitude']  as num?)?.toDouble() ?? 0,
      longitude:   (map['longitude'] as num?)?.toDouble() ?? 0,
      isVerified:  map['isVerified'] as bool?   ?? false,
      horaires: Map<String, String>.from(
        (map['horaires'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            ) ??
            const {},
      ),
      medicaments: List<String>.from(
        (map['medicaments'] as List?)?.map((v) => v.toString()) ??
            const [],
      ),
    );
  }

  /// Désérialise la réponse JSON de l'API backend.
  factory PharmacyModel.fromApi(Map<String, dynamic> map) {
    // Les horaires arrivent comme une liste d'objets {jour, heure_ouverture, heure_fermeture, est_ferme}
    final horairesList = (map['horaires'] as List?) ?? [];
    final horairesMap = <String, String>{};
    for (final h in horairesList) {
      final jour = h['jour'] as String? ?? '';
      if (h['est_ferme'] == true) {
        horairesMap[jour] = 'Fermé';
      } else {
        final ouv = h['heure_ouverture'] as String? ?? '';
        final ferm = h['heure_fermeture'] as String? ?? '';
        horairesMap[jour] = (ouv.isNotEmpty && ferm.isNotEmpty) ? '$ouv-$ferm' : 'Fermé';
      }
    }

    return PharmacyModel(
      id:         map['id']          as String? ?? '',
      nom:        map['nom']         as String? ?? '',
      adresse:    map['adresse']     as String? ?? '',
      telephone:  map['telephone']   as String? ?? '',
      email:      map['email']       as String? ?? '',
      region:     map['region']      as String? ?? '',
      latitude:   (map['latitude']   as num?)?.toDouble() ?? 0,
      longitude:  (map['longitude']  as num?)?.toDouble() ?? 0,
      isVerified: map['is_verified'] as bool?   ?? false,
      horaires:   horairesMap,
      medicaments: const [],
    );
  }

  List<String> medicamentsCorrespondants(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return medicaments;
    return medicaments
        .where((medicament) => medicament.toLowerCase().contains(q))
        .toList();
  }

  bool contientMedicaments(String query) =>
      medicamentsCorrespondants(query).isNotEmpty;

  String horaireDuJour([DateTime? date]) {
    final currentDate = date ?? DateTime.now();
    final days = <int, String>{
      DateTime.monday: 'Lundi',
      DateTime.tuesday: 'Mardi',
      DateTime.wednesday: 'Mercredi',
      DateTime.thursday: 'Jeudi',
      DateTime.friday: 'Vendredi',
      DateTime.saturday: 'Samedi',
      DateTime.sunday: 'Dimanche',
    };
    return horaires[days[currentDate.weekday]!] ?? 'Fermé';
  }

  bool estOuverte([DateTime? date]) {
    final horaire = horaireDuJour(date).trim().toLowerCase();
    if (horaire.isEmpty || horaire == 'fermé' || horaire == 'ferme') {
      return false;
    }

    final parts = horaire.split('-').map((part) => part.trim()).toList();
    if (parts.length != 2) return true;

    final currentDate = date ?? DateTime.now();
    final open = _parseMinutes(parts[0]);
    final close = _parseMinutes(parts[1]);
    if (open == null || close == null) return true;

    final now = currentDate.hour * 60 + currentDate.minute;
    return now >= open && now <= close;
  }

  double distanceTo(double latitude, double longitude) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(latitude - this.latitude);
    final dLon = _toRadians(longitude - this.longitude);
    final lat1 = _toRadians(this.latitude);
    final lat2 = _toRadians(latitude);

    final a = math.pow(math.sin(dLat / 2), 2) +
        (math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2));
    final aValue = a.toDouble();
    final c = 2 * math.atan2(math.sqrt(aValue), math.sqrt(1 - aValue));
    return earthRadiusKm * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  static int? _parseMinutes(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return hour * 60 + minute;
  }

  static List<PharmacyModel> get sampleData => [
        const PharmacyModel(
          id: 'pharmacie_001',
          nom: 'Pharmacie Point E',
          adresse: 'Avenue Cheikh Anta Diop, Dakar',
          telephone: '+221 33 000 00 01',
          email: 'point-e@pharmacie.sn',
          region: 'Dakar',
          latitude: 14.7167,
          longitude: -17.4677,
          horaires: {
            'Lundi': '08:00-20:00',
            'Mardi': '08:00-20:00',
            'Mercredi': '08:00-20:00',
            'Jeudi': '08:00-20:00',
            'Vendredi': '08:00-20:00',
            'Samedi': '08:00-20:00',
            'Dimanche': 'Fermé',
          },
          medicaments: [
            'Doliprane 1000mg',
            'Amoxicilline 500mg',
            'Ventoline 100µg',
          ],
        ),
        const PharmacyModel(
          id: 'pharmacie_002',
          nom: 'Pharmacie de Thiès',
          adresse: 'Rue de la Gare, Thiès',
          telephone: '+221 33 111 11 11',
          email: 'thies@pharmacie.sn',
          region: 'Thiès',
          latitude: 14.7880,
          longitude: -16.9260,
          horaires: {
            'Lundi': '08:30-19:30',
            'Mardi': '08:30-19:30',
            'Mercredi': '08:30-19:30',
            'Jeudi': '08:30-19:30',
            'Vendredi': '08:30-19:30',
            'Samedi': '09:00-18:00',
            'Dimanche': '09:00-12:00',
          },
          medicaments: [
            'Ibuprofene 400mg',
            'Omeprazole 20mg',
            'Cotrimoxazole 480mg',
          ],
        ),
        const PharmacyModel(
          id: 'pharmacie_003',
          nom: 'Pharmacie du Fleuve',
          adresse: 'Centre-ville, Saint-Louis',
          telephone: '+221 33 222 22 22',
          email: 'fleuve@pharmacie.sn',
          region: 'Saint-Louis',
          latitude: 16.0179,
          longitude: -16.4896,
          horaires: {
            'Lundi': '08:00-19:00',
            'Mardi': '08:00-19:00',
            'Mercredi': '08:00-19:00',
            'Jeudi': '08:00-19:00',
            'Vendredi': '08:00-19:00',
            'Samedi': '08:00-18:00',
            'Dimanche': 'Fermé',
          },
          medicaments: [
            'Metformine 850mg',
            'Artemether 80mg',
          ],
        ),
        const PharmacyModel(
          id: 'pharmacie_004',
          nom: 'Pharmacie Kaolack Centre',
          adresse: 'Boulevard El Hadj Ibrahima Niass, Kaolack',
          telephone: '+221 33 333 33 33',
          email: 'kaolack@pharmacie.sn',
          region: 'Kaolack',
          latitude: 14.1667,
          longitude: -16.0667,
          horaires: {
            'Lundi': '08:00-20:00',
            'Mardi': '08:00-20:00',
            'Mercredi': '08:00-20:00',
            'Jeudi': '08:00-20:00',
            'Vendredi': '08:00-20:00',
            'Samedi': '09:00-18:00',
            'Dimanche': 'Fermé',
          },
          medicaments: [
            'Ventoline 100µg',
            'Doliprane 1000mg',
          ],
        ),
        const PharmacyModel(
          id: 'pharmacie_005',
          nom: 'Pharmacie Casamance',
          adresse: 'Route de Boucotte, Ziguinchor',
          telephone: '+221 33 444 44 44',
          email: 'casamance@pharmacie.sn',
          region: 'Ziguinchor',
          latitude: 12.5680,
          longitude: -16.2735,
          horaires: {
            'Lundi': '08:00-19:00',
            'Mardi': '08:00-19:00',
            'Mercredi': '08:00-19:00',
            'Jeudi': '08:00-19:00',
            'Vendredi': '08:00-19:00',
            'Samedi': '09:00-18:00',
            'Dimanche': '09:00-12:00',
          },
          medicaments: [
            'Omeprazole 20mg',
            'Cotrimoxazole 480mg',
          ],
        ),
      ];
}

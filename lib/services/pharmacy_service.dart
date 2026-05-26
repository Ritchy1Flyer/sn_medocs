import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pharmacie.dart';

class PharmacyService {
  PharmacyService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _ref(String pharmacyId) {
    return _firestore.collection('pharmacies').doc(pharmacyId);
  }

  Stream<Pharmacie?> watchPharmacy(String pharmacyId) {
    return _ref(pharmacyId).snapshots().map((snap) {
      if (!snap.exists) return null;
      return Pharmacie.fromMap(snap.id, snap.data()!);
    });
  }

  Future<void> updateProfile({
    required String pharmacyId,
    required String nom,
    required String adresse,
    required String telephone,
    required String email,
    required String numeroLicence,
  }) async {
    await _ref(pharmacyId).update({
      'nom': nom,
      'adresse': adresse,
      'telephone': telephone,
      'email': email,
      'numeroLicence': numeroLicence,
    });
  }

  Future<void> updateLocation({
    required String pharmacyId,
    required double latitude,
    required double longitude,
  }) async {
    await _ref(pharmacyId).update({
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  Stream<List<Pharmacie>> watchPendingPharmacies() {
    return _firestore
        .collection('pharmacies')
        .where('statutCompte', isEqualTo: 'En_Attente')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Pharmacie.fromMap(doc.id, doc.data()))
            .toList());
  }

  Stream<List<Pharmacie>> watchAllPharmacies() {
    return _firestore
        .collection('pharmacies')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Pharmacie.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> updateStatus({
    required String pharmacyId,
    required String statutCompte,
  }) async {
    await _ref(pharmacyId).update({
      'statutCompte': statutCompte,
    });
  }
}

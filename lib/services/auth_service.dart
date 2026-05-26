import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pharmacien.dart';
import '../models/pharmacie.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<Pharmacien?> getCurrentPharmacien() async {
    final user = currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('pharmaciens').doc(user.uid).get();
    if (!doc.exists) return null;
    return Pharmacien.fromMap(doc.id, doc.data()!);
  }

  Future<Pharmacie?> getCurrentPharmacie() async {
    final user = currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('pharmacies').doc(user.uid).get();
    if (!doc.exists) return null;
    return Pharmacie.fromMap(doc.id, doc.data()!);
  }

  Future<bool> isAdmin() async {
    final user = currentUser;
    if (user == null) return false;
    try {
      final doc =
          await _firestore.collection('administrateurs').doc(user.uid).get();
      return doc.exists;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw Exception(
          'Permission refusée pour lire administrateurs/${user.uid}. '
          'Vérifiez : (1) règles Firestore publiées dans la console, '
          '(2) collection "administrateurs", (3) document ID = UID Auth.',
        );
      }
      rethrow;
    }
  }

  Future<void> updatePharmacienName({required String nom}) async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-signed-in',
        message: 'Utilisateur non connecté',
      );
    }
    await _firestore.collection('pharmaciens').doc(user.uid).update({
      'nom': nom,
    });
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordResetEmail({
    required String email,
  }) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  /// Supprime les données Firestore liées au pharmacien puis le compte Auth.
  Future<void> deleteCurrentPharmacyAccount() async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-signed-in',
        message: 'Utilisateur non connecté',
      );
    }

    final uid = user.uid;

    // On supprime d'abord les documents Firestore accessibles au client,
    // puis le compte d'authentification.
    final batch = _firestore.batch();
    final pharmacienRef = _firestore.collection('pharmaciens').doc(uid);
    final pharmacieRef = _firestore.collection('pharmacies').doc(uid);

    batch.delete(pharmacienRef);
    batch.delete(pharmacieRef);
    await batch.commit();

    await user.delete();
  }

  /// Inscription : Auth + documents Firestore (pharmacien + pharmacie).
  Future<UserCredential> registerPharmacy({
    required String nomPharmacien,
    required String email,
    required String password,
    required String nomPharmacie,
    required String adresse,
    required String telephone,
    required String numeroLicence,
    required double latitude,
    required double longitude,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final now = DateTime.now().toUtc();

    final pharmacien = Pharmacien(
      id: uid,
      nom: nomPharmacien,
      email: email,
      idPharmacie: uid,
    );

    final pharmacie = Pharmacie(
      id: uid,
      nom: nomPharmacie,
      adresse: adresse,
      telephone: telephone,
      email: email,
      numeroLicence: numeroLicence,
      latitude: latitude,
      longitude: longitude,
      statutCompte: 'En_Attente',
      dateCreation: now,
      idPharmacien: uid,
    );

    final batch = _firestore.batch();
    batch.set(
      _firestore.collection('pharmaciens').doc(uid),
      pharmacien.toMap(),
    );
    batch.set(
      _firestore.collection('pharmacies').doc(uid),
      pharmacie.toMap(),
    );
    await batch.commit();

    return credential;
  }
}

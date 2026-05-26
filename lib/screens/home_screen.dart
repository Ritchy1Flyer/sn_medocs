import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/pharmacie.dart';
import '../models/pharmacien.dart';
import '../services/auth_service.dart';
import '../services/pharmacy_service.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final pharmacyService = PharmacyService();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return LoginScreen(authService: authService);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace pharmacie'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => LoginScreen(authService: authService),
                ),
                (_) => false,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Object?>>(
        future: Future.wait([
          authService.getCurrentPharmacie(),
          authService.getCurrentPharmacien(),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }

          final data = snapshot.data;
          final pharmacie = data?[0] as Pharmacie?;
          final pharmacien = data?[1] as Pharmacien?;
          if (pharmacie == null) {
            return const Center(child: Text('Profil pharmacie introuvable.'));
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacie.nom,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text('Bonjour ${pharmacien?.nom ?? user.email ?? 'pharmacien'}'),
                const SizedBox(height: 4),
                Text('Email : ${pharmacien?.email ?? user.email ?? '-'}'),
                const SizedBox(height: 12),
                Text('Statut : ${pharmacie.statutCompte}'),
                if (!pharmacie.estVerifiee)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Votre compte est en attente de validation par un administrateur.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProfileScreen(
                          authService: authService,
                          pharmacyService: pharmacyService,
                          pharmacyId: user.uid,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Gérer le profil'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

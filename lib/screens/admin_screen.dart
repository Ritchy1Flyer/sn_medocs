import 'package:flutter/material.dart';

import '../models/pharmacie.dart';
import '../services/auth_service.dart';
import '../services/pharmacy_service.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final PharmacyService _pharmacyService = PharmacyService();
  bool _loading = false;
  bool _showPending = true;

  Future<void> _updateStatus(String pharmacyId, String statut) async {
    setState(() => _loading = true);
    try {
      await _pharmacyService.updateStatus(
        pharmacyId: pharmacyId,
        statutCompte: statut,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Statut mis à jour : $statut')),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = widget.authService.currentUser;
    final stream = _showPending
        ? _pharmacyService.watchPendingPharmacies()
        : _pharmacyService.watchAllPharmacies();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace administrateur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await widget.authService.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => LoginScreen(authService: widget.authService),
                ),
                (_) => false,
              );
            },
          )
        ],
      ),
      body: FutureBuilder<bool>(
        future: widget.authService.isAdmin(),
        builder: (context, adminSnapshot) {
          if (adminSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (adminSnapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Impossible de vérifier le statut administrateur : ${adminSnapshot.error}'),
                    const SizedBox(height: 12),
                    const Text(
                      'Vérifiez les règles Firestore et que le document administrateurs/{uid} existe.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            );
          }
          if (adminSnapshot.data != true) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Ce compte ne dispose pas des droits administrateur.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Créez un document Firestore dans administrateurs/{uid} avec les informations de l’admin.',
                      textAlign: TextAlign.center,
                    ),
                    if (currentUser != null) ...[
                      const SizedBox(height: 12),
                      SelectableText('UID à utiliser comme ID document :\n${currentUser.uid}'),
                      const SizedBox(height: 8),
                      const Text(
                        'Firestore → collection "administrateurs" → nouveau document → '
                        'coller cet UID comme ID du document.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Espace administrateur',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (currentUser != null) ...[
                            Text('Email : ${currentUser.email ?? 'inconnu'}'),
                            const SizedBox(height: 4),
                            Text('UID : ${currentUser.uid}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _showPending ? Theme.of(context).primaryColor : null,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () {
                                    setState(() => _showPending = true);
                                  },
                                  child: const Text('En attente'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () {
                                    setState(() => _showPending = false);
                                  },
                                  child: const Text('Toutes les pharmacies'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: StreamBuilder<List<Pharmacie>>(
                      stream: stream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          final errorText = snapshot.error.toString();
                          final hint = errorText.contains('permission-denied')
                              ? '1) Console Firebase → Firestore → Règles → copier firebase/firestore.rules → Publier.\n'
                                  '2) Collection "administrateurs" (pas Administrateur).\n'
                                  '3) ID document = UID affiché ci-dessus (pas "admin").'
                              : null;
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Erreur : $errorText'),
                                if (hint != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    hint,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }
                        final pharmacies = snapshot.data ?? [];
                        if (pharmacies.isEmpty) {
                          return Center(
                            child: Text(
                              _showPending
                                  ? 'Aucune pharmacie en attente de validation.'
                                  : 'Aucune pharmacie enregistrée.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: pharmacies.length,
                          itemBuilder: (context, index) {
                            final pharmacie = pharmacies[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            pharmacie.nom,
                                            style: Theme.of(context).textTheme.titleLarge,
                                          ),
                                        ),
                                        _statusChip(pharmacie.statutCompte),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    _detailText('Email', pharmacie.email),
                                    _detailText('Téléphone', pharmacie.telephone),
                                    _detailText('Licence', pharmacie.numeroLicence),
                                    _detailText('Adresse', pharmacie.adresse),
                                    const SizedBox(height: 16),
                                    if (_showPending) ...[
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: _loading
                                                  ? null
                                                  : () => _updateStatus(pharmacie.id, 'Verifie'),
                                              style: FilledButton.styleFrom(
                                                minimumSize: const Size.fromHeight(48),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              ),
                                              child: const Text('Valider'),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: _loading
                                                  ? null
                                                  : () => _updateStatus(pharmacie.id, 'Rejete'),
                                              style: OutlinedButton.styleFrom(
                                                minimumSize: const Size.fromHeight(48),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              ),
                                              child: const Text('Rejeter'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statusChip(String statut) {
    final color = statut == 'Verifie' ? Colors.green : statut == 'Rejete' ? Colors.red : Colors.orange;
    return Chip(
      label: Text(statut),
      backgroundColor: color.withOpacity(0.14),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
    );
  }

  Widget _detailText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '$label : $value',
        style: const TextStyle(fontSize: 14, color: Colors.black87)                                     style: FilledButton.styleFrom(
                                                minimumSize: const Size.fromHeight(48),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              ),
                                              child: const Text('Valider'),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: _loading
                                                  ? null
                                                  : () => _updateStatus(pharmacie.id, 'Rejete'),
                                              style: OutlinedButton.styleFrom(
                                                minimumSize: const Size.fromHeight(48),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              ),
                                              child: const Text('Rejeter'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _statusChip(String statut) {
    final color = statut == 'Verifie' ? Colors.green : statut == 'Rejete' ? Colors.red : Colors.orange;
    return Chip(
      label: Text(statut),
      backgroundColor: color.withOpacity(0.14),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
    );
  }

  Widget _detailText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '$label : $value',
        style: const TextStyle(fontSize: 14, color: Colors.black87),
      ),
    );
  }
}

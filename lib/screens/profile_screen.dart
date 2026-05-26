import 'package:flutter/material.dart';

import '../models/pharmacie.dart';
import '../services/auth_service.dart';
import '../services/pharmacy_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.authService,
    required this.pharmacyService,
    required this.pharmacyId,
  });

  final AuthService authService;
  final PharmacyService pharmacyService;
  final String pharmacyId;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _pharmacienNom;
  late final TextEditingController _adresse;
  late final TextEditingController _telephone;
  late final TextEditingController _email;
  late final TextEditingController _licence;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  bool _loading = false;
  bool _initialLoading = true;

  @override
  void initState() {
    super.initState();
    _nom = TextEditingController();
    _pharmacienNom = TextEditingController();
    _adresse = TextEditingController();
    _telephone = TextEditingController();
    _email = TextEditingController();
    _licence = TextEditingController();
    _latitude = TextEditingController();
    _longitude = TextEditingController();
    _load();
  }

  Future<void> _load() async {
    setState(() => _initialLoading = true);
    final p = await widget.authService.getCurrentPharmacie();
    if (p == null || !mounted) return;
    _nom.text = p.nom;
    _adresse.text = p.adresse;
    _telephone.text = p.telephone;
    _email.text = p.email;
    _licence.text = p.numeroLicence;
    _latitude.text = p.latitude.toString();
    _longitude.text = p.longitude.toString();

    final pharmacien = await widget.authService.getCurrentPharmacien();
    if (pharmacien != null) {
      _pharmacienNom.text = pharmacien.nom;
    }
    if (mounted) {
      setState(() => _initialLoading = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_nom, _pharmacienNom, _adresse, _telephone, _email, _licence, _latitude, _longitude]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.authService.updatePharmacienName(
        nom: _pharmacienNom.text.trim(),
      );
      await widget.pharmacyService.updateProfile(
        pharmacyId: widget.pharmacyId,
        nom: _nom.text.trim(),
        adresse: _adresse.text.trim(),
        telephone: _telephone.text.trim(),
        email: _email.text.trim(),
        numeroLicence: _licence.text.trim(),
      );
      await widget.pharmacyService.updateLocation(
        pharmacyId: widget.pharmacyId,
        latitude: double.parse(_latitude.text.trim()),
        longitude: double.parse(_longitude.text.trim()),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour')),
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

  Future<void> _confirmAndDeleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le compte'),
        content: const Text(
          'Cette action va supprimer définitivement le compte pharmacie, '
          'ses informations et l\'accès à l\'application. '
          'Confirmez-vous la suppression ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _loading = true);
    try {
      await widget.authService.deleteCurrentPharmacyAccount();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compte supprimé')),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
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
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil pharmacie')),
      body: _initialLoading
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<Pharmacie?>(
              stream: widget.pharmacyService.watchPharmacy(widget.pharmacyId),
              builder: (context, snapshot) {
                final statut = snapshot.data?.statutCompte ?? '...';
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                              leading: Icon(
                                statut == 'Verifie' ? Icons.check_circle : Icons.hourglass_empty,
                                color: statut == 'Verifie' ? Colors.green : Colors.orange,
                                size: 36,
                              ),
                              title: const Text('Statut du compte'),
                              subtitle: Text(
                                statut,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'Informations du pharmacien',
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 12),
                                    _profileField(
                                      _pharmacienNom,
                                      'Nom du pharmacien',
                                      icon: Icons.person,
                                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                                    ),
                                    Text(
                                      'Informations de la pharmacie',
                                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 12),
                                    _profileField(
                                      _nom,
                                      'Nom pharmacie',
                                      icon: Icons.store,
                                      validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                                    ),
                                    _profileField(
                                      _adresse,
                                      'Adresse',
                                      icon: Icons.location_on,
                                    ),
                                    _profileField(
                                      _telephone,
                                      'Téléphone',
                                      icon: Icons.phone,
                                      keyboard: TextInputType.phone,
                                    ),
                                    _profileField(
                                      _email,
                                      'Email',
                                      icon: Icons.email,
                                      keyboard: TextInputType.emailAddress,
                                      readOnly: true,
                                    ),
                                    _profileField(
                                      _licence,
                                      'N° licence',
                                      icon: Icons.badge,
                                      validator: (v) => v == null || v.isEmpty ? 'Champ requis' : null,
                                    ),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _profileField(
                                            _latitude,
                                            'Latitude',
                                            icon: Icons.map,
                                            keyboard: const TextInputType.numberWithOptions(decimal: true),
                                            validator: (v) => v == null || v.isEmpty
                                                ? 'Champ requis'
                                                : double.tryParse(v.trim()) == null
                                                    ? 'Doit être un nombre'
                                                    : null,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _profileField(
                                            _longitude,
                                            'Longitude',
                                            icon: Icons.map_outlined,
                                            keyboard: const TextInputType.numberWithOptions(decimal: true),
                                            validator: (v) => v == null || v.isEmpty
                                                ? 'Champ requis'
                                                : double.tryParse(v.trim()) == null
                                                    ? 'Doit être un nombre'
                                                    : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),
                                    FilledButton(
                                      onPressed: _loading ? null : _save,
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size.fromHeight(52),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: Text(_loading ? 'Enregistrement...' : 'Enregistrer'),
                                    ),
                                    const SizedBox(height: 12),
                                    OutlinedButton(
                                      onPressed: _loading ? null : _confirmAndDeleteAccount,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: theme.colorScheme.error,
                                        side: BorderSide(color: theme.colorScheme.error),
                                        minimumSize: const Size.fromHeight(52),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      ),
                                      child: const Text('Supprimer mon compte'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _profileField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
    IconData? icon,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        keyboardType: keyboard,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator,
      ),
    );
  }
}

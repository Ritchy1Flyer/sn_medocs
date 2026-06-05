import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api/api_client.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/location_service.dart';
import '../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/primary_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _pharmacieCtrl = TextEditingController();
  final _adresseCtrl   = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  final _emailCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _regionCtrl    = TextEditingController();

  bool _obscure    = true;
  bool _gpsLoading = false;
  bool _saving     = false;
  double? _latitude;
  double? _longitude;

  @override
  void dispose() {
    _pharmacieCtrl.dispose();
    _adresseCtrl.dispose();
    _telephoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _regionCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureGps() async {
    setState(() => _gpsLoading = true);
    final (:result, :error) = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _gpsLoading = false;
      if (result != null) {
        _latitude  = result.latitude;
        _longitude = result.longitude;
      }
    });
    if (result == null) {
      final msg = error != null
          ? LocationService.errorMessage(error)
          : 'Impossible de récupérer votre position.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final email    = _emailCtrl.text.trim().toLowerCase();
    final password = _passwordCtrl.text;

    try {
      // 1. Créer le compte pharmacien
      final regData = await apiClient.post('/auth/register', body: {
        'email':    email,
        'password': password,
        'role':     'pharmacist',
      });

      // 2. Token temporaire pour créer la pharmacie
      apiClient.setToken(regData['access_token'] as String);

      // 3. Créer la pharmacie liée au compte
      await apiClient.post('/pharmacies', body: {
        'nom':       _pharmacieCtrl.text.trim(),
        'adresse':   _adresseCtrl.text.trim(),
        'telephone': _telephoneCtrl.text.trim(),
        'email':     email,
        'region':    _regionCtrl.text.trim(),
        if (_latitude  != null) 'latitude':  _latitude,
        if (_longitude != null) 'longitude': _longitude,
      });

      // 4. Ouvrir la session complète (persiste le token + charge l'id de la pharmacie)
      if (!mounted) return;
      final success = await context.read<AuthProvider>().login(email, password);
      if (!mounted) return;
      if (success) Navigator.pushReplacementNamed(context, '/pharmacist');

    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          e.statusCode == 409 ? 'Cet email est déjà utilisé.' : 'Erreur : ${e.message}',
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Impossible de contacter le serveur.'),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Inscription Pharmacien'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionCard(
                  title: 'Votre identité',
                  children: [
                    _field(
                      controller: _emailCtrl,
                      label: 'Adresse e-mail',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: Validators.email,
                    ),
                    _field(
                      controller: _passwordCtrl,
                      label: 'Mot de passe',
                      icon: Icons.lock_outline,
                      obscure: _obscure,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                      validator: Validators.password,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _sectionCard(
                  title: 'Votre pharmacie',
                  children: [
                    _field(
                      controller: _pharmacieCtrl,
                      label: 'Nom de la pharmacie',
                      icon: Icons.storefront_rounded,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Champ requis' : null,
                    ),
                    _field(
                      controller: _adresseCtrl,
                      label: 'Adresse complète',
                      icon: Icons.location_on_outlined,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Champ requis' : null,
                    ),
                    _field(
                      controller: _regionCtrl,
                      label: 'Région (ex: Dakar)',
                      icon: Icons.map_outlined,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Champ requis' : null,
                    ),
                    _field(
                      controller: _telephoneCtrl,
                      label: 'Téléphone',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Champ requis' : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Bloc GPS
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _latitude != null
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Position GPS de la pharmacie',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Permet aux visiteurs de calculer la distance.',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      if (_latitude != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLighter
                                .withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  color: AppColors.success, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                'Lat: ${_latitude!.toStringAsFixed(5)}  |  Lon: ${_longitude!.toStringAsFixed(5)}',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _gpsLoading ? null : _captureGps,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _gpsLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary),
                                )
                              : const Icon(Icons.my_location_rounded),
                          label: Text(_gpsLoading
                              ? 'Localisation…'
                              : (_latitude != null
                                  ? 'Mettre à jour ma position'
                                  : 'Enregistrer ma position GPS')),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Créer mon compte',
                  onPressed: _submit,
                  isLoading: _saving,
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Déjà inscrit ? Se connecter',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 14),
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        suffixIcon: suffixIcon,
      ),
    );
  }
}

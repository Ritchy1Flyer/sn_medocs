import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.authService});

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomPharmacien = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nomPharmacie = TextEditingController();
  final _adresse = TextEditingController();
  final _telephone = TextEditingController();
  final _numeroLicence = TextEditingController();
  final _latitude = TextEditingController(text: '0');
  final _longitude = TextEditingController(text: '0');
  bool _loading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    for (final c in [
      _nomPharmacien,
      _email,
      _password,
      _nomPharmacie,
      _adresse,
      _telephone,
      _numeroLicence,
      _latitude,
      _longitude,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.authService.registerPharmacy(
        nomPharmacien: _nomPharmacien.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        nomPharmacie: _nomPharmacie.text.trim(),
        adresse: _adresse.text.trim(),
        telephone: _telephone.text.trim(),
        numeroLicence: _numeroLicence.text.trim(),
        latitude: double.parse(_latitude.text.trim()),
        longitude: double.parse(_longitude.text.trim()),
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Inscription impossible : $e')),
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
      resizeToAvoidBottomInset: true,
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(title: const Text('Inscription pharmacie')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Créer un espace pharmacie',
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Renseignez les informations de votre pharmacie et de votre compte pour démarrer le suivi.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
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
                                  _sectionTitle('Informations du pharmacien'),
                                  _field(
                                    _nomPharmacien,
                                    'Nom du pharmacien',
                                    icon: Icons.person,
                                    validator: _defaultValidator,
                                  ),
                                  _field(
                                    _email,
                                    'Email',
                                    icon: Icons.email,
                                    keyboard: TextInputType.emailAddress,
                                    validator: _emailValidator,
                                  ),
                                  _field(
                                    _password,
                                    'Mot de passe',
                                    icon: Icons.lock,
                                    obscure: _obscurePassword,
                                    suffix: IconButton(
                                      icon: Icon(
                                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                                      ),
                                      onPressed: () {
                                        setState(() => _obscurePassword = !_obscurePassword);
                                      },
                                    ),
                                    validator: (v) => v == null || v.length < 6 ? 'Min. 6 caractères' : null,
                                  ),
                                  const SizedBox(height: 16),
                                  _sectionTitle('Informations de la pharmacie'),
                                  _field(
                                    _nomPharmacie,
                                    'Nom de la pharmacie',
                                    icon: Icons.store,
                                    validator: _defaultValidator,
                                  ),
                                  _field(
                                    _adresse,
                                    'Adresse',
                                    icon: Icons.location_on,
                                    validator: _defaultValidator,
                                  ),
                                  _field(
                                    _telephone,
                                    'Téléphone',
                                    icon: Icons.phone,
                                    keyboard: TextInputType.phone,
                                    validator: _defaultValidator,
                                  ),
                                  _field(
                                    _numeroLicence,
                                    'Numéro de licence',
                                    icon: Icons.badge,
                                    validator: _defaultValidator,
                                  ),
                                  const SizedBox(height: 16),
                                  _sectionTitle('Localisation'),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _field(
                                          _latitude,
                                          'Latitude',
                                          icon: Icons.pin_drop,
                                          keyboard: const TextInputType.numberWithOptions(decimal: true),
                                          validator: _numberValidator,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _field(
                                          _longitude,
                                          'Longitude',
                                          icon: Icons.pin_drop,
                                          keyboard: const TextInputType.numberWithOptions(decimal: true),
                                          validator: _numberValidator,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 24),
                                  FilledButton(
                                    onPressed: _loading ? null : _register,
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(52),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: _loading
                                        ? const SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : const Text('Créer le compte'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String? _defaultValidator(String? value) {
    return value == null || value.isEmpty ? 'Champ requis' : null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.isEmpty) return 'Email requis';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(value.trim()) ? null : 'Email invalide';
  }

  String? _numberValidator(String? value) {
    if (value == null || value.isEmpty) return 'Champ requis';
    return double.tryParse(value.trim()) == null ? 'Doit être un nombre' : null;
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool obscure = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    IconData? icon,
    Widget? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          suffixIcon: suffix,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        obscureText: obscure,
        keyboardType: keyboard,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator ?? _defaultValidator,
      ),
    );
  }
}

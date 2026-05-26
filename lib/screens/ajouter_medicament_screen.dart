import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/medicament_model.dart';
import '../providers/medicament_provider.dart';

class AjouterMedicamentScreen extends StatefulWidget {
  final MedicamentModel? medicament;

  const AjouterMedicamentScreen({super.key, this.medicament});

  @override
  State<AjouterMedicamentScreen> createState() =>
      _AjouterMedicamentScreenState();
}

class _AjouterMedicamentScreenState extends State<AjouterMedicamentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _dciController;
  late TextEditingController _codeCIPController;
  late TextEditingController _dosageController;
  late TextEditingController _prixController;
  late String _categorie;
  late String _forme;
  bool _isLoading = false;

  final List<String> _categories = [
    'Antalgique', 'Antibiotique', 'Anti-inflammatoire',
    'Antipaludique', 'Antidiabetique', 'Gastro-enterologie',
    'Bronchodilatateur', 'Autre'
  ];

  final List<String> _formes = [
    'Comprimes', 'Gelule', 'Sirop', 'Injectable', 'Pommade', 'Spray'
  ];

  bool get _isEditing => widget.medicament != null;

  @override
  void initState() {
    super.initState();
    final med = widget.medicament;
    _nomController = TextEditingController(text: med?.nomCommercial ?? '');
    _dciController = TextEditingController(text: med?.dci ?? '');
    _codeCIPController = TextEditingController(text: med?.codeCIP ?? '');
    _dosageController = TextEditingController(text: med?.dosage ?? '');
    _prixController = TextEditingController(
        text: med != null ? med.prix.toStringAsFixed(2) : '');
    _categorie = _categories.contains(med?.categorie)
        ? med!.categorie
        : _categories[0];
    _forme = _formes.contains(med?.formePharmaceutique)
        ? med!.formePharmaceutique
        : _formes[0];
  }

  @override
  void dispose() {
    _nomController.dispose();
    _dciController.dispose();
    _codeCIPController.dispose();
    _dosageController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  Future<void> _sauvegarder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final provider = context.read<MedicamentProvider>();

    if (_isEditing) {
      final modifie = widget.medicament!.copyWith(
        nomCommercial: _nomController.text.trim(),
        dci: _dciController.text.trim(),
        codeCIP: _codeCIPController.text.trim(),
        categorie: _categorie,
        dosage: _dosageController.text.trim(),
        formePharmaceutique: _forme,
        prix: double.tryParse(_prixController.text.trim()) ?? 0,
      );
      await provider.modifierMedicament(modifie);
    } else {
      await provider.ajouterMedicament(
        nomCommercial: _nomController.text.trim(),
        dci: _dciController.text.trim(),
        codeCIP: _codeCIPController.text.trim(),
        categorie: _categorie,
        dosage: _dosageController.text.trim(),
        formePharmaceutique: _forme,
        prix: double.tryParse(_prixController.text.trim()) ?? 0,
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Medicament modifie avec succes !'
              : 'Medicament ajoute avec succes !'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier le medicament' : 'Ajouter un medicament'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCard(
                title: 'Informations principales',
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _nomController,
                      label: 'Nom commercial',
                      icon: Icons.medication,
                      validator: (v) => v!.isEmpty ? 'Obligatoire' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _dciController,
                      label: 'DCI (nom scientifique)',
                      icon: Icons.science,
                      validator: (v) => v!.isEmpty ? 'Obligatoire' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _codeCIPController,
                      label: 'Code CIP',
                      icon: Icons.qr_code,
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(
                      label: 'Categorie',
                      value: _categorie,
                      items: _categories,
                      onChanged: (v) => setState(() => _categorie = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                title: 'Details',
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _dosageController,
                      label: 'Dosage (ex: 500mg)',
                      icon: Icons.colorize,
                      validator: (v) => v!.isEmpty ? 'Obligatoire' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(
                      label: 'Forme pharmaceutique',
                      value: _forme,
                      items: _formes,
                      onChanged: (v) => setState(() => _forme = v!),
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _prixController,
                      label: 'Prix (ex: 2.50)',
                      icon: Icons.euro,
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? 'Obligatoire' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isLoading ? null : _sauvegarder,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isEditing ? 'Sauvegarder les modifications' : 'Ajouter le medicament',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }
}
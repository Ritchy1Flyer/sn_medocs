import 'package:flutter/material.dart';

import '../core/api/api_client.dart';
import '../core/constants/app_colors.dart';
import '../models/medicament_reference.dart';

/// Permet au pharmacien d'ajouter un médicament à son stock via l'API.
class AjouterMedicamentScreen extends StatefulWidget {
  final String pharmacieId;
  const AjouterMedicamentScreen({super.key, required this.pharmacieId});

  @override
  State<AjouterMedicamentScreen> createState() => _AjouterMedicamentScreenState();
}

class _AjouterMedicamentScreenState extends State<AjouterMedicamentScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nomCtrl     = TextEditingController();
  final _dciCtrl     = TextEditingController();
  final _dosageCtrl  = TextEditingController();
  final _prixCtrl    = TextEditingController();
  String _categorie  = '';
  String _forme      = '';
  bool   _disponible = true;
  bool   _saving     = false;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _dciCtrl.dispose();
    _dosageCtrl.dispose();
    _prixCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await apiClient.post(
        '/pharmacies/${widget.pharmacieId}/medicaments',
        body: {
          'nom_commercial':       _nomCtrl.text.trim(),
          'dci':                  _dciCtrl.text.trim(),
          'categorie':            _categorie.isNotEmpty ? _categorie : null,
          'dosage':               _dosageCtrl.text.trim().isNotEmpty ? _dosageCtrl.text.trim() : null,
          'forme_pharmaceutique': _forme.isNotEmpty ? _forme : null,
          'prix':                 _prixCtrl.text.trim().isNotEmpty
              ? double.tryParse(_prixCtrl.text.replaceAll(',', '.'))
              : null,
          'disponible': _disponible,
        },
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${e.message}'),
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un médicament'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nom commercial *',
                  prefixIcon: Icon(Icons.medication_rounded, color: AppColors.primary),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dciCtrl,
                decoration: const InputDecoration(
                  labelText: 'DCI (molécule)',
                  prefixIcon: Icon(Icons.science_outlined, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _categorie.isEmpty ? null : _categorie,
                decoration: const InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: Icon(Icons.category_outlined, color: AppColors.primary),
                ),
                items: MedicamentReference.categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _categorie = v ?? ''),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dosageCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dosage (ex: 500 mg)',
                  prefixIcon: Icon(Icons.numbers_rounded, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _forme.isEmpty ? null : _forme,
                decoration: const InputDecoration(
                  labelText: 'Forme pharmaceutique',
                  prefixIcon: Icon(Icons.medical_services_outlined, color: AppColors.primary),
                ),
                items: MedicamentReference.formes
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) => setState(() => _forme = v ?? ''),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _prixCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Prix (FCFA)',
                  prefixIcon: Icon(Icons.attach_money_rounded, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                value: _disponible,
                onChanged: (v) => setState(() => _disponible = v),
                title: const Text('Disponible en stock'),
                activeThumbColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: _saving
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.white),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Enregistrement…' : 'Ajouter au stock'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

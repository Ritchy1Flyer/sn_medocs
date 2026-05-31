import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../models/medicament_reference.dart';
import '../providers/catalogue_provider.dart';

/// Ecran d'ajout d'un medicament AU CATALOGUE GLOBAL.
/// Si [pharmacieId] est fourni, le medicament est automatiquement marque
/// disponible dans cette pharmacie apres ajout.
/// Si null (mode admin), il est juste ajoute au catalogue.
class AjouterMedicamentScreen extends StatefulWidget {
  final String? pharmacieId;

  const AjouterMedicamentScreen({super.key, this.pharmacieId});

  @override
  State<AjouterMedicamentScreen> createState() =>
      _AjouterMedicamentScreenState();
}

class _AjouterMedicamentScreenState extends State<AjouterMedicamentScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nomCtrl      = TextEditingController();
  final _dciCtrl      = TextEditingController();
  final _dosageCtrl   = TextEditingController();
  final _prixCtrl     = TextEditingController();

  String  _categorie  = MedicamentReference.categories.first;
  String  _forme      = MedicamentReference.formes.first;
  bool    _isLoading  = false;
  String  _searchQuery = '';

  @override
  void dispose() {
    _nomCtrl.dispose();
    _dciCtrl.dispose();
    _dosageCtrl.dispose();
    _prixCtrl.dispose();
    super.dispose();
  }

  Future<void> _sauvegarder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final provider = context.read<CatalogueProvider>();
    final id = 'med_${DateTime.now().millisecondsSinceEpoch}';

    final ref = MedicamentReference(
      id:                  id,
      nomCommercial:       _nomCtrl.text.trim(),
      dci:                 _dciCtrl.text.trim(),
      categorie:           _categorie,
      dosage:              _dosageCtrl.text.trim(),
      formePharmaceutique: _forme,
      prixIndicatif:       double.tryParse(_prixCtrl.text.trim()) ?? 0,
      dateAjout:           DateTime.now(),
    );

    await provider.ajouterAuCatalogue(ref);
    // Si un pharmacien est connecté, marquer le médicament disponible chez lui
    if (widget.pharmacieId != null) {
      await provider.setDisponible(widget.pharmacieId!, id, true);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '"${ref.nomCommercial}" ajoute au catalogue et marque disponible.'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();

    // Suggestions : medicaments existants dont le nom contient la saisie
    final suggestions = _searchQuery.trim().isEmpty
        ? <MedicamentReference>[]
        : catalogue
            .filtrer(query: _searchQuery)
            .where((m) => widget.pharmacieId == null ||
                !catalogue.estDisponible(widget.pharmacieId!, m.id))
            .take(4)
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Ajouter au catalogue')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Verifier si le medicament existe deja ─────────────────────
            _SectionCard(
              title: 'Verifier d\'abord dans le catalogue',
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Ex: Doliprane, Paracetamol...',
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.primary),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (suggestions.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Ce medicament existe peut-etre deja :',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...suggestions.map(
                      (m) => _ExistingMedTile(
                        medicament:  m,
                        pharmacieId: widget.pharmacieId,
                        onMarked:    () => Navigator.pop(context),
                      ),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Pas trouve ? Remplissez le formulaire ci-dessous.',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Formulaire d'ajout ────────────────────────────────────────
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _SectionCard(
                    title: 'Informations principales',
                    child: Column(
                      children: [
                        _field(
                          controller: _nomCtrl,
                          label: 'Nom commercial',
                          icon: Icons.medication_rounded,
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Obligatoire'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        _field(
                          controller: _dciCtrl,
                          label: 'DCI (nom scientifique)',
                          icon: Icons.science_outlined,
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Obligatoire'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        _dropdown(
                          label: 'Categorie',
                          value: _categorie,
                          items: MedicamentReference.categories,
                          onChanged: (v) =>
                              setState(() => _categorie = v!),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Details',
                    child: Column(
                      children: [
                        _field(
                          controller: _dosageCtrl,
                          label: 'Dosage (ex: 500 mg)',
                          icon: Icons.colorize_outlined,
                          validator: (v) => (v == null || v.isEmpty)
                              ? 'Obligatoire'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        _dropdown(
                          label: 'Forme pharmaceutique',
                          value: _forme,
                          items: MedicamentReference.formes,
                          onChanged: (v) => setState(() => _forme = v!),
                        ),
                        const SizedBox(height: 12),
                        _field(
                          controller: _prixCtrl,
                          label: 'Prix indicatif (FCFA)',
                          icon: Icons.payments_outlined,
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                  decimal: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Note informative
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLighter.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: AppColors.primary, size: 18),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Ce medicament sera ajoute au catalogue commun et '
                            'automatiquement disponible dans votre pharmacie.',
                            style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _sauvegarder,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.add_rounded),
                      label: const Text('Ajouter au catalogue'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: items
          .map((i) => DropdownMenuItem(value: i, child: Text(i)))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }
}

// ── Tuile suggestion : medicament deja dans le catalogue ─────────────────────

class _ExistingMedTile extends StatelessWidget {
  final MedicamentReference medicament;
  final String?             pharmacieId;
  final VoidCallback        onMarked;

  const _ExistingMedTile({
    required this.medicament,
    required this.pharmacieId,
    required this.onMarked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.medication_rounded,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicament.nomCommercial,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  '${medicament.dci}  -  ${medicament.dosage}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          if (pharmacieId != null)
            TextButton(
              onPressed: () async {
                await context
                    .read<CatalogueProvider>()
                    .setDisponible(pharmacieId!, medicament.id, true);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '"${medicament.nomCommercial}" marque disponible.'),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  onMarked();
                }
              },
              child: const Text('Marquer dispo'),
            ),
        ],
      ),
    );
  }
}

// ── Section card reutilisable ─────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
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
          child,
        ],
      ),
    );
  }
}

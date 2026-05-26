import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/medicament_model.dart';
import '../providers/medicament_provider.dart';
import 'ajouter_medicament_screen.dart';

class DetailMedicamentScreen extends StatelessWidget {
  final MedicamentModel medicament;

  const DetailMedicamentScreen({super.key, required this.medicament});

  // ✅ Dialogue de confirmation suppression
  Future<void> _confirmerSuppression(
      BuildContext context, MedicamentProvider provider, MedicamentModel med) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_rounded, color: AppColors.error),
            SizedBox(width: 8),
            Text('Supprimer'),
          ],
        ),
        content: Text(
          'Voulez-vous vraiment supprimer "${med.nomCommercial}" ?\nCette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await provider.supprimerMedicament(med.idMedicament);
      if (context.mounted) Navigator.pop(context); // Retour à la liste
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicamentProvider>(
      builder: (context, provider, _) {
        // Version fraîche depuis le provider
        final med = provider.all.firstWhere(
          (m) => m.idMedicament == medicament.idMedicament,
          orElse: () => medicament,
        );

        // Historique filtré pour ce médicament
        final historiqueLocal = provider.historique
            .where((h) => h.nomMedicament == med.nomCommercial)
            .take(5)
            .toList();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(med.nomCommercial),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded),
                tooltip: 'Modifier',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AjouterMedicamentScreen(medicament: med),
                  ),
                ),
              ),
              // ✅ Bouton supprimer dans l'appbar
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: AppColors.error),
                tooltip: 'Supprimer',
                onPressed: () => _confirmerSuppression(context, provider, med),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // En-tête
                Container(
                  padding: const EdgeInsets.all(20),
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
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: med.disponible
                              ? AppColors.primaryLighter.withValues(alpha: 0.35)
                              : AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.medication_rounded,
                          color: med.disponible ? AppColors.primary : AppColors.error,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              med.nomCommercial,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              med.dci,
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Toggle disponibilité
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                  child: Row(
                    children: [
                      Icon(
                        med.disponible
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: med.disponible ? AppColors.success : AppColors.error,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          med.disponible
                              ? 'Disponible en pharmacie'
                              : 'Non disponible',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: med.disponible ? AppColors.success : AppColors.error,
                          ),
                        ),
                      ),
                      Switch(
                        value: med.disponible,
                        activeTrackColor: AppColors.primary,
                        activeThumbColor: Colors.white,
                        onChanged: (_) =>
                            provider.toggleDisponibilite(med.idMedicament),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Informations
                _buildInfoCard(
                  title: 'Informations',
                  rows: [
                    _InfoRow(Icons.science, 'DCI', med.dci),
                    _InfoRow(Icons.colorize, 'Dosage', med.dosage),
                    _InfoRow(Icons.category_rounded, 'Catégorie', med.categorie),
                    _InfoRow(Icons.layers_rounded, 'Forme', med.formePharmaceutique),
                    _InfoRow(Icons.qr_code, 'Code CIP',
                        med.codeCIP.isEmpty ? '—' : med.codeCIP),
                    _InfoRow(Icons.euro, 'Prix',
                        '${med.prix.toStringAsFixed(2)} €'),
                    _InfoRow(
                      Icons.update_rounded,
                      'Dernière modif.',
                      med.dateModification.toLocal().toString().split(' ')[0],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ✅ Section historique des modifications
                if (historiqueLocal.isNotEmpty) ...[
                  Container(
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
                        const Row(
                          children: [
                            Icon(Icons.history_rounded,
                                size: 18, color: AppColors.primary),
                            SizedBox(width: 8),
                            Text(
                              'Historique des modifications',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...historiqueLocal.map((h) => _buildHistoriqueRow(h)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Bouton modifier
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AjouterMedicamentScreen(medicament: med),
                      ),
                    ),
                    icon: const Icon(Icons.edit_rounded, color: Colors.white),
                    label: const Text(
                      'Modifier ce médicament',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ✅ Bouton supprimer (rouge, en bas)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () =>
                        _confirmerSuppression(context, provider, med),
                    icon: const Icon(Icons.delete_rounded),
                    label: const Text(
                      'Supprimer ce médicament',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoriqueRow(HistoriqueEntry h) {
    final icons = {
      'ajout': Icons.add_circle_rounded,
      'modification': Icons.edit_rounded,
      'suppression': Icons.delete_rounded,
      'toggle': Icons.toggle_on_rounded,
    };
    final colors = {
      'ajout': AppColors.success,
      'modification': AppColors.primary,
      'suppression': AppColors.error,
      'toggle': Colors.orange,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icons[h.action] ?? Icons.circle,
              size: 18, color: colors[h.action] ?? AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  h.detail,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary),
                ),
                Text(
                  h.date.toLocal().toString().split('.')[0],
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
      {required String title, required List<_InfoRow> rows}) {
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
          Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...rows.map((r) => _buildRow(r)),
        ],
      ),
    );
  }

  Widget _buildRow(_InfoRow r) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(r.icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(r.label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontSize: 13)),
          const Spacer(),
          Text(r.value,
              style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  fontSize: 13)),
        ],
      ),
    );
  }
}

class _InfoRow {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);
}
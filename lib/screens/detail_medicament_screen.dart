import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../models/medicament_model.dart';
import '../providers/medicament_provider.dart';
import 'ajouter_medicament_screen.dart';

class DetailMedicamentScreen extends StatelessWidget {
  final MedicamentModel medicament;

  const DetailMedicamentScreen({super.key, required this.medicament});

  Future<void> _confirmerSuppression(
    BuildContext context,
    MedicamentProvider provider,
    MedicamentModel med,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_rounded, color: AppColors.primaryDark),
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
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryDark),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await provider.supprimerMedicament(med.idMedicament);
      if (context.mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MedicamentProvider>(
      builder: (context, provider, _) {
        final med = provider.all.firstWhere(
          (item) => item.idMedicament == medicament.idMedicament,
          orElse: () => medicament,
        );

        final historiqueLocal = provider.historique
            .where((item) => item.nomMedicament == med.nomCommercial)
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
                    builder: (_) => const AjouterMedicamentScreen(pharmacieId: 'pharmacie_001'),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_rounded, color: AppColors.primaryDark),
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
                _buildHeaderCard(med),
                const SizedBox(height: 16),
                _buildAvailabilityCard(context, provider, med),
                const SizedBox(height: 16),
                _buildInfoCard(
                  title: 'Informations',
                  rows: [
                    _InfoRow(Icons.science, 'DCI', med.dci),
                    _InfoRow(Icons.colorize, 'Dosage', med.dosage),
                    _InfoRow(
                        Icons.category_rounded, 'Catégorie', med.categorie),
                    _InfoRow(
                        Icons.layers_rounded, 'Forme', med.formePharmaceutique),
                    _InfoRow(Icons.qr_code, 'Code CIP',
                        med.codeCIP.isEmpty ? '—' : med.codeCIP),
                    _InfoRow(
                        Icons.euro, 'Prix', '${med.prix.toStringAsFixed(2)} €'),
                    _InfoRow(
                      Icons.update_rounded,
                      'Dernière modif.',
                      med.dateModification.toLocal().toString().split(' ')[0],
                    ),
                  ],
                ),
                if (historiqueLocal.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildHistoryCard(historiqueLocal),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderCard(MedicamentModel med) {
    return Container(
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
                  : AppColors.primaryDark.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.medication_rounded,
              color: med.disponible ? AppColors.primary : AppColors.primaryDark,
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
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityCard(
    BuildContext context,
    MedicamentProvider provider,
    MedicamentModel med,
  ) {
    return Container(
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
            med.disponible ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: med.disponible ? AppColors.success : AppColors.primaryDark,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              med.disponible ? 'Disponible en pharmacie' : 'Non disponible',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: med.disponible ? AppColors.success : AppColors.primaryDark,
              ),
            ),
          ),
          Switch(
            value: med.disponible,
            activeTrackColor: AppColors.primary,
            activeThumbColor: Colors.white,
            onChanged: (_) => provider.toggleDisponibilite(med.idMedicament),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required List<_InfoRow> rows,
  }) {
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
          Row(
            children: [
              const Icon(Icons.info_outline,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows
              .expand((row) => [
                    row,
                    const Divider(height: 20),
                  ])
              .toList()
            ..removeLast(),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(List<HistoriqueEntry> historiqueLocal) {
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
          const Row(
            children: [
              Icon(Icons.history_rounded, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Historique des modifications',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...historiqueLocal.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.fiber_manual_record,
                      size: 10, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '[${entry.date.toLocal().toString().split(' ')[0]}] ${entry.action} - ${entry.detail}',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

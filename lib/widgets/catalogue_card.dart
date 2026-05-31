import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../models/medicament_reference.dart';
import '../providers/catalogue_provider.dart';

/// Carte médicament du catalogue vue par le pharmacien.
/// Affiche un toggle Disponible/Indisponible pour SA pharmacie.
class CatalogueCard extends StatelessWidget {
  final MedicamentReference medicament;
  final String pharmacieId;

  const CatalogueCard({
    super.key,
    required this.medicament,
    required this.pharmacieId,
  });

  @override
  Widget build(BuildContext context) {
    final provider   = context.watch<CatalogueProvider>();
    final disponible = provider.estDisponible(pharmacieId, medicament.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: disponible ? 3 : 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Icone médicament colorée selon dispo
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: disponible
                    ? AppColors.primaryLighter.withValues(alpha: 0.35)
                    : AppColors.divider.withValues(alpha: 0.60),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.medication_rounded,
                color: disponible ? AppColors.primary : AppColors.textSecondary,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),

            // Infos médicament
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicament.nomCommercial,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: disponible
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${medicament.dci}  ·  ${medicament.dosage}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _CategoryChip(medicament.categorie),
                      const Spacer(),
                      Text(
                        '${medicament.prixIndicatif.toStringAsFixed(0)} FCFA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: disponible
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Toggle disponibilité — la pièce maîtresse
            _AvailabilityToggle(
              disponible:  disponible,
              onChanged:   (val) => context.read<CatalogueProvider>()
                  .setDisponible(pharmacieId, medicament.id, val),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  const _CategoryChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primaryLighter.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AvailabilityToggle extends StatelessWidget {
  final bool disponible;
  final ValueChanged<bool> onChanged;

  const _AvailabilityToggle({
    required this.disponible,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(
          value:            disponible,
          activeThumbColor: AppColors.white,
          activeTrackColor: AppColors.primary,
          inactiveThumbColor: AppColors.white,
          inactiveTrackColor: AppColors.divider,
          onChanged:        onChanged,
        ),
        Text(
          disponible ? 'Dispo' : 'Indispo',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: disponible ? AppColors.success : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

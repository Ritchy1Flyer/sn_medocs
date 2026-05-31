// lib/widgets/pharmacy_card.dart
// Carte réutilisable pour afficher une pharmacie partenaire.

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/pharmacy_model.dart';

class PharmacyCard extends StatelessWidget {
  final PharmacyModel pharmacy;
  final double? distanceKm;
  final String searchedMedication;
  final VoidCallback onItinerary;

  const PharmacyCard({
    super.key,
    required this.pharmacy,
    required this.distanceKm,
    required this.searchedMedication,
    required this.onItinerary,
  });

  @override
  Widget build(BuildContext context) {
    final matchedMedicaments =
        pharmacy.medicamentsCorrespondants(searchedMedication);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLighter.withValues(alpha: 0.30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_pharmacy_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pharmacy.nom,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pharmacy.adresse,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pharmacy.region,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _OpenBadge(isOpen: pharmacy.estOuverte()),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.phone_outlined,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  pharmacy.telephone,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const Spacer(),
                Icon(
                  Icons.place_outlined,
                  size: 16,
                  color: distanceKm == null
                      ? AppColors.textSecondary
                      : AppColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  distanceKm == null
                      ? 'Distance inconnue'
                      : '${distanceKm!.toStringAsFixed(1)} km',
                  style: TextStyle(
                    color: distanceKm == null
                        ? AppColors.textSecondary
                        : AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (matchedMedicaments.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Médicament disponible',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: matchedMedicaments
                    .take(3)
                    .map(
                      (medicament) => Chip(
                        label: Text(medicament),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onItinerary,
                    icon: const Icon(Icons.directions_outlined),
                    label: const Text('Itinéraire'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.call_outlined),
                    label: const Text('Appeler'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenBadge extends StatelessWidget {
  final bool isOpen;

  const _OpenBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? AppColors.success : AppColors.textSecondary;
    final label = isOpen ? 'Ouverte' : 'Fermée';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

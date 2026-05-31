import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_texts.dart';
import '../core/utils/location_service.dart';
import '../models/pharmacy_model.dart';

class ItineraryScreen extends StatelessWidget {
  final PharmacyModel pharmacy;
  final double?       distanceKm;
  final String        searchedMedication;

  const ItineraryScreen({
    super.key,
    required this.pharmacy,
    required this.distanceKm,
    required this.searchedMedication,
  });

  Future<void> _openMaps(BuildContext context) async {
    final url = LocationService.mapsUrl(
      pharmacy.latitude,
      pharmacy.longitude,
      pharmacy.nom,
    );
    await _launch(context, url, 'Google Maps');
  }

  Future<void> _openWaze(BuildContext context) async {
    final url = LocationService.wazeUrl(pharmacy.latitude, pharmacy.longitude);
    await _launch(context, url, 'Waze');
  }

  Future<void> _call(BuildContext context) async {
    final digits = pharmacy.telephone.replaceAll(RegExp(r'[^0-9+]'), '');
    await _launch(context, 'tel:$digits', 'Téléphone');
  }

  Future<void> _launch(
      BuildContext context, String url, String appName) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible d\'ouvrir $appName.'),
          backgroundColor: AppColors.primaryDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = pharmacy.estOuverte();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Itinéraire')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte pharmacie
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_pharmacy_rounded,
                          color: AppColors.white, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          pharmacy.nom,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isOpen
                              ? Colors.white.withValues(alpha: 0.25)
                              : Colors.black.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isOpen ? 'Ouverte' : 'Fermée',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          color: AppColors.white, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pharmacy.adresse,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.90),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (distanceKm != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.directions_walk_rounded,
                            color: AppColors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${distanceKm!.toStringAsFixed(1)} km de votre position',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.90),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Infos horaires
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      isOpen
                          ? Icons.access_time_filled_rounded
                          : Icons.access_time_rounded,
                      color: isOpen ? AppColors.success : AppColors.primaryDark,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOpen
                                ? 'Pharmacie actuellement ouverte'
                                : 'Pharmacie actuellement fermée',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isOpen
                                  ? AppColors.success
                                  : AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            'Horaires aujourd\'hui : ${pharmacy.horaireDuJour()}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (searchedMedication.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.medication_rounded,
                      color: AppColors.primary),
                  title: Text(searchedMedication),
                  subtitle: const Text('Médicament recherché'),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Titre section navigation
            const Text(
              'Ouvrir l\'itinéraire',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Bouton Google Maps
            _NavButton(
              icon: Icons.map_rounded,
              label: AppTexts.openInMaps,
              color: const Color(0xFF4285F4),
              onTap: () => _openMaps(context),
            ),
            const SizedBox(height: 10),

            // Bouton Waze
            _NavButton(
              icon: Icons.navigation_rounded,
              label: AppTexts.openInWaze,
              color: const Color(0xFF33CCFF),
              onTap: () => _openWaze(context),
            ),
            const SizedBox(height: 24),

            // Téléphone
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _call(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.call_outlined),
                label: Text('Appeler : ${pharmacy.telephone}'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String   label;
  final Color    color;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              const Icon(Icons.open_in_new_rounded,
                  color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

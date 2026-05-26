import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/medicament_model.dart';
import '../providers/medicament_provider.dart';
import '../screens/detail_medicament_screen.dart';

class MedicamentCard extends StatelessWidget {
  final MedicamentModel medicament;

  const MedicamentCard({super.key, required this.medicament});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        // ✅ InkWell au lieu de GestureDetector — donne le ripple effect
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailMedicamentScreen(medicament: medicament),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Icône
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: medicament.disponible
                      ? AppColors.primaryLighter.withValues(alpha: 0.35)
                      : AppColors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.medication_rounded,
                  color: medicament.disponible
                      ? AppColors.primary
                      : AppColors.error,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),

              // Infos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicament.nomCommercial,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${medicament.dci} — ${medicament.dosage}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          medicament.categorie,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primary.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${medicament.prix.toStringAsFixed(2)} €',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // ✅ Switch isolé dans GestureDetector qui bloque la propagation
              GestureDetector(
                onTap: () {}, // absorbe le tap pour ne pas ouvrir le détail
                child: Switch(
                  value: medicament.disponible,
                  activeTrackColor: AppColors.primary,
                  activeThumbColor: Colors.white,
                  onChanged: (_) => context
                      .read<MedicamentProvider>()
                      .toggleDisponibilite(medicament.idMedicament),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
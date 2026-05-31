import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_texts.dart';
import '../models/medicament_reference.dart';
import '../providers/auth_provider.dart';
import '../providers/catalogue_provider.dart';
import '../providers/pharmacy_provider.dart';
import '../widgets/floating_nav_bar.dart';
import 'ajouter_medicament_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false,
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _tab,
        children: [
          _DashboardTab(onOpenCatalogue: () => setState(() => _tab = 2)),
          const _PharmaciesTab(),
          const _MedicamentsAdminTab(), // ← sera défini plus bas
          const _AdminProfilTab(),
        ],
      ),
      floatingActionButton: _tab == 2
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjouterMedicamentScreen(),
                ),
              ),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter au catalogue'),
            )
          : null,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          FloatingNavItem(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            label: 'Dashboard',
          ),
          FloatingNavItem(
            icon: Icons.storefront_outlined,
            activeIcon: Icons.storefront_rounded,
            label: 'Pharmacies',
          ),
          FloatingNavItem(
            icon: Icons.medication_outlined,
            activeIcon: Icons.medication_rounded,
            label: 'Catalogue',
          ),
          FloatingNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ── Onglet 1 : Dashboard ──────────────────────────────────────────────────────

class _DashboardTab extends StatelessWidget {
  final VoidCallback onOpenCatalogue;

  const _DashboardTab({required this.onOpenCatalogue});

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final phProvider = context.watch<PharmacyProvider>();

    final totalPharm = phProvider.all.length;
    final verified = phProvider.verified.length;
    final pending = phProvider.pending.length;
    final totalMed = catalogue.catalogue.length;
    final dispoMed = catalogue.nbMedicamentsDisponiblesPartout;
    final sansStock = catalogue.nbMedicamentsSansStock;
    final regions = phProvider.regions;

    return Column(
      children: [
        // ── Header vert ──────────────────────────────────────────────
        Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.admin_panel_settings_rounded,
                        color: AppColors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Administration',
                        style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      Text(
                        AppTexts.appName,
                        style: TextStyle(color: AppColors.white, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // ── Corps ────────────────────────────────────────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),

                // Stats pharmacies
                const _SectionTitle('Pharmacies'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.storefront_rounded,
                        label: 'Total',
                        value: '$totalPharm',
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.verified_rounded,
                        label: 'Vérifiées',
                        value: '$verified',
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.pending_actions_rounded,
                        label: 'En attente',
                        value: '$pending',
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Stats médicaments
                const _SectionTitle('Médicaments'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.medication_rounded,
                        label: 'Catalogue',
                        value: '$totalMed',
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.check_circle_rounded,
                        label: 'Disponibles',
                        value: '$dispoMed',
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.remove_circle_outline_rounded,
                        label: 'Sans stock',
                        value: '$sansStock',
                        color: AppColors.primaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                _CatalogueShortcutCard(
                  totalMed: totalMed,
                  dispoMed: dispoMed,
                  sansStock: sansStock,
                  onOpenCatalogue: onOpenCatalogue,
                ),
                const SizedBox(height: 18),

                // Régions
                const _SectionTitle('Régions couvertes'),
                const SizedBox(height: 10),
                regions.isEmpty
                    ? const Text('Aucune région.',
                        style: TextStyle(color: AppColors.textSecondary))
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: regions.map(_RegionChip.new).toList(),
                      ),
                const SizedBox(height: 18),

                // Alertes
                const _SectionTitle('Alertes système'),
                const SizedBox(height: 10),
                if (pending > 0)
                  _AlertBanner(
                    icon: Icons.hourglass_top_rounded,
                    message:
                        '$pending pharmacie${pending > 1 ? 's' : ''} en attente de vérification.',
                    color: AppColors.primaryLight,
                  ),
                if (sansStock > 0)
                  _AlertBanner(
                    icon: Icons.info_outline_rounded,
                    message:
                        '$sansStock médicament${sansStock > 1 ? 's' : ''} sans stock dans aucune pharmacie.',
                    color: AppColors.primaryDark,
                  ),
                _AlertBanner(
                  icon: Icons.check_circle_outline_rounded,
                  message:
                      'Système opérationnel — $totalPharm pharmacie${totalPharm > 1 ? 's' : ''} enregistrée${totalPharm > 1 ? 's' : ''}.',
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CatalogueShortcutCard extends StatelessWidget {
  final int totalMed;
  final int dispoMed;
  final int sansStock;
  final VoidCallback onOpenCatalogue;

  const _CatalogueShortcutCard({
    required this.totalMed,
    required this.dispoMed,
    required this.sansStock,
    required this.onOpenCatalogue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Catalogue médicaments',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$totalMed médicaments, $dispoMed disponibles, $sansStock sans stock',
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenCatalogue,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white,
                  side: const BorderSide(color: AppColors.white),
                ),
                icon: const Icon(Icons.medication_rounded),
                label: const Text('Ouvrir le catalogue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary),
      );
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style:
                const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _RegionChip extends StatelessWidget {
  final String region;
  const _RegionChip(this.region);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryLighter.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on_rounded,
              size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(region,
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13)),
        ],
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final IconData icon;
  final String message;
  final Color color;

  const _AlertBanner({
    required this.icon,
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Onglet 2 : Gestion pharmacies ─────────────────────────────────────────────

class _PharmaciesTab extends StatefulWidget {
  const _PharmaciesTab();

  @override
  State<_PharmaciesTab> createState() => _PharmaciesTabState();
}

class _PharmaciesTabState extends State<_PharmaciesTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phProvider = context.watch<PharmacyProvider>();
    final catalogue = context.watch<CatalogueProvider>();
    final verified = phProvider.verified;
    final pending = phProvider.pending;

    return Column(
      children: [
        // ── Top bar vert ───────────────────────────────────────────
        Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.storefront_rounded,
                            color: AppColors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Pharmacies',
                        style: TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      if (pending.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${pending.length} en attente',
                            style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                // TabBar dans le header vert
                TabBar(
                  controller: _tabCtrl,
                  labelColor: AppColors.white,
                  unselectedLabelColor: AppColors.white.withValues(alpha: 0.60),
                  indicatorColor: AppColors.white,
                  indicatorWeight: 3,
                  tabs: [
                    Tab(text: 'Vérifiées (${verified.length})'),
                    Tab(text: 'En attente (${pending.length})'),
                  ],
                ),
              ],
            ),
          ),
        ),

        // ── Listes ────────────────────────────────────────────────
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _PharmacyList(
                pharmacies: verified,
                catalogue: catalogue,
                emptyLabel: 'Aucune pharmacie vérifiée.',
                emptyIcon: Icons.verified_outlined,
              ),
              _PharmacyList(
                pharmacies: pending,
                catalogue: catalogue,
                emptyLabel: 'Toutes les pharmacies sont vérifiées.',
                emptyIcon: Icons.check_circle_outline_rounded,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PharmacyList extends StatelessWidget {
  final List<dynamic> pharmacies;
  final CatalogueProvider catalogue;
  final String emptyLabel;
  final IconData emptyIcon;

  const _PharmacyList({
    required this.pharmacies,
    required this.catalogue,
    required this.emptyLabel,
    required this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    if (pharmacies.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(emptyIcon, size: 52, color: AppColors.primaryLighter),
              const SizedBox(height: 12),
              Text(emptyLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 15)),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: pharmacies.length,
      itemBuilder: (context, i) {
        final p = pharmacies[i];
        final nbDispo = catalogue.nbDisponibles(p.id as String);
        final isOpen = p.estOuverte() as bool;
        final email = AuthProvider.emailForPharmacy(p.id as String);

        return _PharmacyAdminCard(
          pharmacy: p,
          nbDispo: nbDispo,
          isOpen: isOpen,
          email: email,
          onToggleVerification: () => context
              .read<PharmacyProvider>()
              .toggleVerification(p.id as String),
        );
      },
    );
  }
}

class _PharmacyAdminCard extends StatelessWidget {
  final dynamic pharmacy;
  final int nbDispo;
  final bool isOpen;
  final String? email;
  final VoidCallback onToggleVerification;

  const _PharmacyAdminCard({
    required this.pharmacy,
    required this.nbDispo,
    required this.isOpen,
    required this.email,
    required this.onToggleVerification,
  });

  @override
  Widget build(BuildContext context) {
    final isVerified = pharmacy.isVerified as bool;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête pharmacie
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: isVerified
                        ? AppColors.primaryLighter.withValues(alpha: 0.30)
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.local_pharmacy_rounded,
                    color: isVerified
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              pharmacy.nom as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: AppColors.textPrimary),
                            ),
                          ),
                          if (isVerified)
                            const Icon(Icons.verified_rounded,
                                color: AppColors.primary, size: 16),
                        ],
                      ),
                      Text(
                        '${pharmacy.region}  ·  ${pharmacy.adresse}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Info chips
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _InfoChip(
                  icon: Icons.person_outline_rounded,
                  label: email ?? 'Non lié',
                  color: AppColors.primary,
                ),
                _InfoChip(
                  icon: Icons.medication_rounded,
                  label: '$nbDispo dispo',
                  color: AppColors.primaryDark,
                ),
                _InfoChip(
                  icon: Icons.access_time_rounded,
                  label: isOpen ? 'Ouverte' : 'Fermée',
                  color: isOpen ? AppColors.primary : AppColors.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Bouton vérification — uniquement vert et blanc
            SizedBox(
              width: double.infinity,
              child: isVerified
                  ? OutlinedButton.icon(
                      onPressed: onToggleVerification,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryDark,
                        side: const BorderSide(color: AppColors.primaryDark),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.remove_done_rounded, size: 18),
                      label: const Text('Retirer la vérification'),
                    )
                  : ElevatedButton.icon(
                      onPressed: onToggleVerification,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        minimumSize: const Size(double.infinity, 0),
                      ),
                      icon: const Icon(Icons.verified_rounded, size: 18),
                      label: const Text('Vérifier cette pharmacie'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

// ── Onglet 3 : Médicaments ────────────────────────────────────────────────────

class _MedicamentsAdminTab extends StatefulWidget {
  const _MedicamentsAdminTab();

  @override
  State<_MedicamentsAdminTab> createState() => _MedicamentsAdminTabState();
}

class _MedicamentsAdminTabState extends State<_MedicamentsAdminTab> {
  final _searchCtrl = TextEditingController();
  String _categorie = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final phProvider = context.watch<PharmacyProvider>();

    final categories = ['Toutes', ...catalogue.categories];
    final meds = catalogue.filtrer(
      query: _searchCtrl.text,
      categorie: _categorie,
    );

    return Column(
      children: [
        // ── Header vert ──────────────────────────────────────────────
        Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.medication_rounded,
                            color: AppColors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Catalogue médicaments (${meds.length})',
                          style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Barre de recherche
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Rechercher un médicament…',
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.textSecondary),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear,
                                  color: AppColors.textSecondary),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Filtres catégories
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = categories[i];
              final selected = _categorie == (cat == 'Toutes' ? '' : cat);
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                selectedColor: AppColors.primaryLighter.withValues(alpha: 0.4),
                onSelected: (_) =>
                    setState(() => _categorie = cat == 'Toutes' ? '' : cat),
              );
            },
          ),
        ),

        // Liste médicaments
        Expanded(
          child: meds.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 48, color: AppColors.textSecondary),
                        SizedBox(height: 12),
                        Text('Aucun médicament trouvé.',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
                  itemCount: meds.length,
                  itemBuilder: (_, i) => _MedAdminCard(
                    medicament: meds[i],
                    nbPharmacies: phProvider.all
                        .where((p) => catalogue.estDisponible(p.id, meds[i].id))
                        .length,
                    totalPharmacies: phProvider.all.length,
                  ),
                ),
        ),
      ],
    );
  }
}

class _MedAdminCard extends StatelessWidget {
  final MedicamentReference medicament;
  final int nbPharmacies;
  final int totalPharmacies;

  const _MedAdminCard({
    required this.medicament,
    required this.nbPharmacies,
    required this.totalPharmacies,
  });

  @override
  Widget build(BuildContext context) {
    final dispo = nbPharmacies > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Icône
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: dispo
                    ? AppColors.primaryLighter.withValues(alpha: 0.28)
                    : AppColors.divider,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.medication_rounded,
                color: dispo ? AppColors.primary : AppColors.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),

            // Infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicament.nomCommercial,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${medicament.dci}  ·  ${medicament.dosage}  ·  ${medicament.formePharmaceutique}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      // Catégorie
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color:
                              AppColors.primaryLighter.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          medicament.categorie,
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Prix
                      Text(
                        '${medicament.prixIndicatif.toStringAsFixed(0)} FCFA',
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Badge disponibilité
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: dispo
                    ? AppColors.primary.withValues(alpha: 0.10)
                    : AppColors.divider,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$nbPharmacies/$totalPharmacies',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color:
                          dispo ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    'pharma.',
                    style: TextStyle(
                      fontSize: 9,
                      color:
                          dispo ? AppColors.primary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Onglet 4 : Profil Admin ───────────────────────────────────────────────────

class _AdminProfilTab extends StatelessWidget {
  const _AdminProfilTab();

  @override
  Widget build(BuildContext context) {
    final email = context.watch<AuthProvider>().userEmail ?? '';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.primaryLighter.withValues(alpha: 0.25),
              child: const Icon(Icons.admin_panel_settings_rounded,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            const Text(
              AppTexts.roleAdmin,
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(email,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 28),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout_rounded,
                    color: AppColors.primaryDark),
                title: const Text('Se déconnecter',
                    style: TextStyle(color: AppColors.primaryDark)),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary, size: 20),
                onTap: () {
                  context.read<AuthProvider>().logout();
                  Navigator.pushReplacementNamed(context, '/role-selection');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

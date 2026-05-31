import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/location_service.dart';
import '../providers/auth_provider.dart';
import '../providers/catalogue_provider.dart';
import '../providers/pharmacy_provider.dart';
import '../widgets/catalogue_card.dart';
import '../widgets/floating_nav_bar.dart';
import 'ajouter_medicament_screen.dart';
import 'pharmacy_management_screen.dart';

class PharmacistHomeScreen extends StatefulWidget {
  const PharmacistHomeScreen({super.key});

  @override
  State<PharmacistHomeScreen> createState() => _PharmacistHomeScreenState();
}

class _PharmacistHomeScreenState extends State<PharmacistHomeScreen> {
  int     _tab       = 0;
  String? _pharmacieId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final pharmacyId = context.read<AuthProvider>().currentPharmacyId;
      if (pharmacyId != null) {
        context.read<PharmacyProvider>().setActivePharmacy(pharmacyId);
        setState(() => _pharmacieId = pharmacyId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pharmacieId = _pharmacieId ??
        context.read<AuthProvider>().currentPharmacyId ??
        'pharmacie_001';

    return Scaffold(
      extendBody: false,
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _tab,
        children: [
          _MedicamentsTab(pharmacieId: pharmacieId),
          const _PharmacieTab(),
          _ProfilTab(pharmacieId: pharmacieId),
        ],
      ),
      floatingActionButton: _tab == 0
          ? Padding(
              // Décale le FAB au-dessus de la floating nav bar
              padding: EdgeInsets.zero,
              child: FloatingActionButton.extended(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AjouterMedicamentScreen(
                      pharmacieId: pharmacieId,
                    ),
                  ),
                ),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Ajouter au catalogue'),
              ),
            )
          : null,
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          FloatingNavItem(
            icon:       Icons.medication_outlined,
            activeIcon: Icons.medication_rounded,
            label:      'Catalogue',
          ),
          FloatingNavItem(
            icon:       Icons.storefront_outlined,
            activeIcon: Icons.storefront_rounded,
            label:      'Pharmacie',
          ),
          FloatingNavItem(
            icon:       Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label:      'Profil',
          ),
        ],
      ),
    );
  }
}

// ── Onglet 1 : Catalogue avec toggles ────────────────────────────────────────

class _MedicamentsTab extends StatefulWidget {
  final String pharmacieId;
  const _MedicamentsTab({required this.pharmacieId});

  @override
  State<_MedicamentsTab> createState() => _MedicamentsTabState();
}

class _MedicamentsTabState extends State<_MedicamentsTab> {
  final _searchCtrl  = TextEditingController();
  String _categorie  = '';
  bool   _onlyDispos = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = context.watch<CatalogueProvider>();
    final nbDispo   = catalogue.nbDisponibles(widget.pharmacieId);
    final total     = catalogue.catalogue.length;

    var meds = catalogue.filtrer(
      query:     _searchCtrl.text,
      categorie: _categorie,
    );
    if (_onlyDispos) {
      meds = meds
          .where((m) => catalogue.estDisponible(widget.pharmacieId, m.id))
          .toList();
    }

    final categories = ['Toutes', ...catalogue.categories];

    return Column(
      children: [
        // Header vert
        Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Catalogue',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$nbDispo/$total dispo',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Filtre "mes dispo seulement"
                      GestureDetector(
                        onTap: () =>
                            setState(() => _onlyDispos = !_onlyDispos),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _onlyDispos
                                ? AppColors.success
                                : AppColors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _onlyDispos ? 'Mes dispos' : 'Tout voir',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Barre de recherche
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    style:
                        const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Rechercher dans le catalogue…',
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
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 0),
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

        // Filtres catégories (scroll horizontal)
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat      = categories[i];
              final selected = _categorie ==
                  (cat == 'Toutes' ? '' : cat);
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                selectedColor:
                    AppColors.primaryLighter.withValues(alpha: 0.4),
                onSelected: (_) => setState(
                  () => _categorie = cat == 'Toutes' ? '' : cat,
                ),
              );
            },
          ),
        ),

        // Explication du toggle (une seule fois)
        if (nbDispo == 0 && !_onlyDispos)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryLighter.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Activez le toggle sur chaque médicament que vous avez en stock.',
                    style: TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),

        // Liste catalogue
        Expanded(
          child: meds.isEmpty
              ? const _EmptyCatalogue()
              : ListView.builder(
                  padding:
                      const EdgeInsets.fromLTRB(16, 10, 16, 24),
                  itemCount: meds.length,
                  itemBuilder: (_, i) => CatalogueCard(
                    medicament:  meds[i],
                    pharmacieId: widget.pharmacieId,
                  ),
                ),
        ),
      ],
    );
  }
}

class _EmptyCatalogue extends StatelessWidget {
  const _EmptyCatalogue();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 52, color: AppColors.textSecondary),
            SizedBox(height: 16),
            Text(
              'Aucun médicament trouvé dans le catalogue.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Onglet 2 : Gestion pharmacie ─────────────────────────────────────────────

class _PharmacieTab extends StatelessWidget {
  const _PharmacieTab();

  @override
  Widget build(BuildContext context) =>
      const PharmacyManagementScreen(embedded: true);
}

// ── Onglet 3 : Profil ─────────────────────────────────────────────────────────

class _ProfilTab extends StatefulWidget {
  final String pharmacieId;
  const _ProfilTab({required this.pharmacieId});

  @override
  State<_ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<_ProfilTab> {
  bool _gpsLoading = false;

  Future<void> _updateGps() async {
    setState(() => _gpsLoading = true);
    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() => _gpsLoading = false);
    if (result != null) {
      final provider = context.read<PharmacyProvider>();
      provider.updateCurrentPharmacyProfile(
        nom:       provider.currentPharmacy.nom,
        adresse:   provider.currentPharmacy.adresse,
        telephone: provider.currentPharmacy.telephone,
        email:     provider.currentPharmacy.email,
        region:    provider.currentPharmacy.region,
        latitude:  result.latitude,
        longitude: result.longitude,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Position GPS mise a jour.'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GPS non disponible.'),
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final email    = context.watch<AuthProvider>().userEmail ?? '';
    final pharmacy = context.watch<PharmacyProvider>().currentPharmacy;
    final nbDispo  =
        context.watch<CatalogueProvider>().nbDisponibles(widget.pharmacieId);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            CircleAvatar(
              radius: 44,
              backgroundColor:
                  AppColors.primaryLighter.withValues(alpha: 0.3),
              child: const Icon(Icons.storefront_rounded,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(
              pharmacy.nom,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(email,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatPill(
                    label: pharmacy.region, icon: Icons.location_on_rounded),
                const SizedBox(width: 8),
                _StatPill(
                    label: '$nbDispo médicament${nbDispo > 1 ? 's' : ''} dispo',
                    icon: Icons.medication_rounded),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _gpsLoading ? null : _updateGps,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: _gpsLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.primary),
                      )
                    : const Icon(Icons.my_location_rounded),
                label: Text(_gpsLoading
                    ? 'Localisation...'
                    : 'Mettre a jour ma position GPS'),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  _tile(Icons.schedule_outlined, 'Horaires d\'ouverture',
                      () {}),
                  const Divider(height: 1),
                  _tile(Icons.edit_outlined, 'Modifier les informations',
                      () {}),
                  const Divider(height: 1),
                  _tile(
                    Icons.logout_rounded,
                    'Se deconnecter',
                    () {
                      context.read<AuthProvider>().logout();
                      Navigator.pushReplacementNamed(
                          context, '/role-selection');
                    },
                    color: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ListTile _tile(IconData icon, String label, VoidCallback? onTap,
      {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(label,
          style: TextStyle(color: color ?? AppColors.textPrimary)),
      trailing: const Icon(Icons.chevron_right,
          color: AppColors.textSecondary, size: 20),
      onTap: onTap,
    );
  }
}

class _StatPill extends StatelessWidget {
  final String  label;
  final IconData icon;
  const _StatPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryLighter.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12)),
        ],
      ),
    );
  }
}

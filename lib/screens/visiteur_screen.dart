import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_texts.dart';
import '../core/utils/location_service.dart';
import '../providers/catalogue_provider.dart';
import '../providers/pharmacy_provider.dart';
import '../widgets/floating_nav_bar.dart';
import 'itinerary_screen.dart';

class VisiteurScreen extends StatefulWidget {
  const VisiteurScreen({super.key});

  @override
  State<VisiteurScreen> createState() => _VisiteurScreenState();
}

class _VisiteurScreenState extends State<VisiteurScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false,
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _tab,
        children: const [
          _RechercheTab(),
          _PharmaciesTab(),
          _AlertesTab(),
        ],
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          FloatingNavItem(
            icon:       Icons.search_rounded,
            activeIcon: Icons.search_rounded,
            label:      'Recherche',
          ),
          FloatingNavItem(
            icon:       Icons.local_pharmacy_outlined,
            activeIcon: Icons.local_pharmacy_rounded,
            label:      'Pharmacies',
          ),
          FloatingNavItem(
            icon:       Icons.notifications_outlined,
            activeIcon: Icons.notifications_rounded,
            label:      'Alertes',
          ),
        ],
      ),
    );
  }
}

// ── Onglet 1 : Recherche médicaments ──────────────────────────────────────────

class _RechercheTab extends StatefulWidget {
  const _RechercheTab();

  @override
  State<_RechercheTab> createState() => _RechercheTabState();
}

class _RechercheTabState extends State<_RechercheTab> {
  final _searchCtrl = TextEditingController();
  double? _userLat;
  double? _userLon;
  bool    _gpsLoading = false;
  String  _gpsLabel   = AppTexts.gpsButtonLabel;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _getGpsLocation() async {
    setState(() {
      _gpsLoading = true;
      _gpsLabel   = AppTexts.gpsLocating;
    });
    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() {
      _gpsLoading = false;
      if (result != null) {
        _userLat  = result.latitude;
        _userLon  = result.longitude;
        _gpsLabel = 'Position detectee';
      } else {
        _gpsLabel = AppTexts.gpsButtonLabel;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('GPS non disponible.'),
            backgroundColor: AppColors.primaryDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.local_pharmacy_rounded,
                      color: AppColors.white, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    AppTexts.appName,
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => Navigator.pushReplacementNamed(
                        context, '/role-selection'),
                    icon: const Icon(Icons.swap_horiz_rounded,
                        color: AppColors.white, size: 18),
                    label: const Text('Changer',
                        style:
                            TextStyle(color: AppColors.white, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: AppTexts.searchMedHint,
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
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _gpsLoading ? null : _getGpsLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _userLat != null
                        ? AppColors.primaryDark
                        : AppColors.white,
                    foregroundColor: _userLat != null
                        ? AppColors.white
                        : AppColors.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: _gpsLoading
                      ? const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.primary),
                        )
                      : Icon(_userLat != null
                          ? Icons.gps_fixed_rounded
                          : Icons.my_location_rounded),
                  label: Text(_gpsLabel,
                      style:
                          const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    return Consumer2<CatalogueProvider, PharmacyProvider>(
      builder: (context, catalogue, pharmProvider, _) {
        final query = _searchCtrl.text.trim();
        if (query.isEmpty && _userLat == null) return _buildEmptyPrompt();

        final resultats = catalogue.rechercherPourVisiteur(
          query:               query,
          toutesLesPharmacies: pharmProvider.all,
          userLat:             _userLat,
          userLon:             _userLon,
        );

        if (resultats.isEmpty) return _buildNoResult();

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: resultats.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        query.isNotEmpty
                            ? 'Resultats pour "$query"'
                            : 'Pharmacies a proximite',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLighter
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${resultats.length} pharmacie${resultats.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              );
            }
            final r = resultats[index - 1];
            return _PharmacyResultCard(
              resultat: r,
              onItinerary: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ItineraryScreen(
                    pharmacy:           r.pharmacie,
                    distanceKm:         r.distanceKm,
                    searchedMedication: query,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyPrompt() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_rounded, size: 56, color: AppColors.primary),
            SizedBox(height: 20),
            Text(
              'Trouvez vos medicaments',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary),
            ),
            SizedBox(height: 10),
            Text(
              'Tapez le nom d\'un medicament ou activez votre GPS pour voir les pharmacies proches.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: AppColors.textSecondary, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResult() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(32, 32, 32, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 56, color: AppColors.textSecondary),
            SizedBox(height: 16),
            Text('Aucune pharmacie trouvee',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text(AppTexts.noPharmacyFound,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ── Onglet 2 : Toutes les pharmacies ─────────────────────────────────────────

class _PharmaciesTab extends StatelessWidget {
  const _PharmaciesTab();

  @override
  Widget build(BuildContext context) {
    final pharmacies = context.watch<PharmacyProvider>().all;
    final catalogue  = context.watch<CatalogueProvider>();

    return Column(
      children: [
        Container(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                children: [
                  const Icon(Icons.local_pharmacy_rounded,
                      color: AppColors.white, size: 22),
                  const SizedBox(width: 10),
                  const Text(
                    'Pharmacies',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${pharmacies.length} disponibles',
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: pharmacies.isEmpty
              ? const _EmptyState(
                  icon: Icons.storefront_outlined,
                  message: 'Aucune pharmacie enregistree.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                      16, 12, 16, 24),
                  itemCount: pharmacies.length,
                  itemBuilder: (context, i) {
                    final p       = pharmacies[i];
                    final nbDispo = catalogue.nbDisponibles(p.id);
                    final isOpen  = p.estOuverte();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primaryLighter
                                .withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.local_pharmacy_rounded,
                              color: AppColors.primary),
                        ),
                        title: Text(p.nom,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600)),
                        subtitle: Text(
                            '${p.region}  ·  $nbDispo méd. dispo',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOpen
                                ? AppColors.primary.withValues(alpha: 0.10)
                                : AppColors.divider,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isOpen ? 'Ouverte' : 'Fermee',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isOpen
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                        onTap: () {},
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ── Onglet 3 : Alertes ────────────────────────────────────────────────────────

class _AlertesTab extends StatelessWidget {
  const _AlertesTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ColoredBox(
          color: AppColors.primary,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Row(
                children: [
                  Icon(Icons.notifications_rounded,
                      color: AppColors.white, size: 22),
                  SizedBox(width: 10),
                  Text(
                    'Alertes',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  32, 32, 32, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLighter.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_outlined,
                        size: 52, color: AppColors.primary),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Alertes a venir',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Vous serez notifie quand un medicament devient disponible dans votre region.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Onglet 4 : Profil visiteur ────────────────────────────────────────────────

// ── Widgets réutilisables ─────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String   message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.primaryLighter),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ── Carte résultat pharmacie ──────────────────────────────────────────────────

class _PharmacyResultCard extends StatelessWidget {
  final ResultatRecherche resultat;
  final VoidCallback      onItinerary;

  const _PharmacyResultCard({
    required this.resultat,
    required this.onItinerary,
  });

  @override
  Widget build(BuildContext context) {
    final p      = resultat.pharmacie;
    final meds   = resultat.medicamentsDispos;
    final distKm = resultat.distanceKm;
    final isOpen = p.estOuverte();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLighter.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.local_pharmacy_rounded,
                      color: AppColors.primary, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.nom,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.textPrimary)),
                      const SizedBox(height: 2),
                      Text(p.adresse,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(p.region,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOpen
                        ? AppColors.primary.withValues(alpha: 0.10)
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isOpen ? 'Ouverte' : 'Fermee',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isOpen
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.phone_outlined,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(p.telephone,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                const Spacer(),
                if (distKm != null) ...[
                  const Icon(Icons.place_outlined,
                      size: 14, color: AppColors.primary),
                  const SizedBox(width: 3),
                  Text('${distKm.toStringAsFixed(1)} km',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ],
              ],
            ),
            if (meds.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: meds
                    .take(3)
                    .map((m) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLighter
                                .withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(m.nomCommercial,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onItinerary,
                    icon: const Icon(Icons.directions_outlined, size: 18),
                    label: const Text('Itineraire'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.call_outlined, size: 18),
                    label: const Text('Appeler'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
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

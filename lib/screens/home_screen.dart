// lib/screens/home_screen.dart
// Écran principal avec barre de recherche, liste de médicaments et navigation.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_texts.dart';
import '../providers/auth_provider.dart';
import '../providers/medicament_provider.dart';
import '../providers/pharmacy_provider.dart';
import '../widgets/app_card.dart';
import 'ajouter_medicament_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppTexts.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Recherche avancée',
            onPressed: () => Navigator.pushNamed(context, '/search'),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Ajouter un médicament',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjouterMedicamentScreen(pharmacieId: 'pharmacie_001'),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Déconnexion',
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildMedicamentsList() : _buildProfilePage(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.medication_rounded),
            label: 'Médicaments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildMedicamentsList() {
    return Consumer<MedicamentProvider>(
      builder: (context, provider, _) {
        final list = provider.filtered;

        return Column(
          children: [
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (value) {
                  setState(() {});
                  provider.search(value);
                },
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: AppTexts.searchHint,
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textSecondary),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear,
                              color: AppColors.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            provider.clearSearch();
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
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Text(
                    AppTexts.homeSubtitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLighter.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${list.length} résultat${list.length != 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off_rounded,
                              size: 56, color: AppColors.textSecondary),
                          SizedBox(height: 12),
                          Text(
                            'Aucun médicament trouvé.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      itemCount: list.length,
                      itemBuilder: (_, index) =>
                          MedicamentCard(medicament: list[index]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfilePage() {
    final email = context.read<AuthProvider>().userEmail ?? '—';
    final pharmacy = context.watch<PharmacyProvider>().currentPharmacy;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.primaryLighter.withValues(alpha: 0.35),
            child: const Icon(Icons.person_rounded,
                size: 52, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            email,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Utilisateur',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Text(
            pharmacy?.nom ?? '',
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 36),
          Card(
            child: Column(
              children: [
                _profileTile(Icons.person_outline, 'Mon profil'),
                const Divider(height: 1),
                _profileTile(
                    Icons.storefront_outlined, 'Gérer ma pharmacie'),
                const Divider(height: 1),
                _profileTile(Icons.schedule_outlined, 'Horaires et garde'),
                const Divider(height: 1),
                _profileTile(Icons.location_on_outlined, 'Localisation'),
                const Divider(height: 1),
                _profileTile(Icons.notifications_outlined, 'Notifications'),
                const Divider(height: 1),
                _profileTile(Icons.help_outline, 'Aide'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ListTile _profileTile(IconData icon, String label) => ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right,
            color: AppColors.textSecondary, size: 20),
        onTap: () {
          if (label == 'Gérer ma pharmacie' ||
              label == 'Horaires et garde' ||
              label == 'Localisation') {
            Navigator.pushNamed(context, '/pharmacy-management');
          }
        },
      );
}

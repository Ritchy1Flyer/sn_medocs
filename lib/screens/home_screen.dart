import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_texts.dart';
import '../providers/auth_provider.dart';
import '../providers/medicament_provider.dart';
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

  // ✅ initState supprimé (initialiserDemoSiVide n'existe pas encore)

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onNavTap(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppTexts.homeTitle),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Déconnexion',
            onPressed: _deconnecter,
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildMedicamentsList(),
          _buildHistoriqueTab(),
          _buildProfilePage(),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjouterMedicamentScreen(),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Ajouter',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: AppColors.primary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.medication_rounded),
            label: 'Médicaments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: 'Historique',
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
                onChanged: provider.search,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: AppTexts.searchHint,
                  prefixIcon: const Icon(Icons.search,
                      color: AppColors.textSecondary),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear,
                              color: AppColors.textSecondary),
                          onPressed: () {
                            _searchCtrl.clear();
                            provider.clearSearch();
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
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
                          Text('Aucun médicament trouvé.',
                              style: TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      itemCount: list.length,
                      // ✅ MedicamentCard vient de app_card.dart
                      itemBuilder: (_, i) =>
                          MedicamentCard(medicament: list[i]),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHistoriqueTab() {
    return Consumer<MedicamentProvider>(
      builder: (context, provider, _) {
        final historique = provider.historique;

        if (historique.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.history_rounded,
                    size: 56, color: AppColors.textSecondary),
                SizedBox(height: 12),
                Text(
                  'Aucune action enregistrée.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: historique.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final h = historique[i];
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
            final labels = {
              'ajout': 'Ajout',
              'modification': 'Modification',
              'suppression': 'Suppression',
              'toggle': 'Disponibilité',
            };

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: (colors[h.action] ?? AppColors.primary)
                    .withValues(alpha: 0.15),
                child: Icon(
                  icons[h.action] ?? Icons.circle,
                  color: colors[h.action] ?? AppColors.primary,
                  size: 20,
                ),
              ),
              title: Text(
                h.nomMedicament,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14),
              ),
              subtitle: Text(
                h.detail,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: (colors[h.action] ?? AppColors.primary)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      labels[h.action] ?? h.action,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: colors[h.action] ?? AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    h.date.toLocal().toString().split('.')[0],
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProfilePage() {
    final email = context.read<AuthProvider>().userEmail ?? '—';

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
          Text(email,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Pharmacien',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 36),
          Card(
            child: Column(
              children: [
                _profileTile(Icons.person_outline, 'Mon profil'),
                const Divider(height: 1),
                _profileTile(Icons.notifications_outlined, 'Notifications'),
                const Divider(height: 1),
                _profileTile(Icons.help_outline, 'Aide'),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded,
                      color: AppColors.error),
                  title: const Text('Déconnexion',
                      style: TextStyle(color: AppColors.error)),
                  trailing: const Icon(Icons.chevron_right,
                      color: AppColors.textSecondary, size: 20),
                  onTap: _deconnecter,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _deconnecter() {
    context.read<AuthProvider>().logout();
    Navigator.pushReplacementNamed(context, '/');
  }

  ListTile _profileTile(IconData icon, String label) => ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right,
            color: AppColors.textSecondary, size: 20),
        onTap: () {},
      );
}
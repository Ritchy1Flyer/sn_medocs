import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../providers/medicament_provider.dart';
import '../widgets/app_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _searchByName = true;
  String _selectedCategory = 'Toutes';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Recherche avancée'),
      ),
      body: Consumer<MedicamentProvider>(
        builder: (context, provider, _) {
          final categories = ['Toutes', ...provider.categories];
          final query = _searchController.text.toLowerCase();
          final medicaments = provider.filtered.where((medicament) {
            final matchCategory = _selectedCategory == 'Toutes' ||
                medicament.categorie == _selectedCategory;
            final matchQuery = query.isEmpty ||
                (_searchByName
                    ? medicament.nomCommercial.toLowerCase().contains(query)
                    : medicament.codeCIP.toLowerCase().contains(query));
            return matchCategory && matchQuery;
          }).toList();

          return Column(
            children: [
              Container(
                color: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: _searchByName
                        ? 'Rechercher par nom...'
                        : 'Rechercher par code CIP...',
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear,
                                color: AppColors.textSecondary),
                            onPressed: () => setState(() {
                              _searchController.clear();
                            }),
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
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Nom'),
                      selected: _searchByName,
                      onSelected: (selected) {
                        setState(() => _searchByName = true);
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Code CIP'),
                      selected: !_searchByName,
                      onSelected: (selected) {
                        setState(() => _searchByName = false);
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (_, index) {
                    final category = categories[index];
                    final selected = _selectedCategory == category;
                    return ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemCount: categories.length,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Text(
                      'Résultats',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Spacer(),
                    Text(
                      '${medicaments.length} médicament${medicaments.length > 1 ? 's' : ''}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: medicaments.isEmpty
                    ? const Center(
                        child: Text('Aucun médicament trouvé.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        itemCount: medicaments.length,
                        itemBuilder: (_, index) {
                          return MedicamentCard(medicament: medicaments[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

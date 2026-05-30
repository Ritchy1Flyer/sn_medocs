import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_colors.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'itinerary_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _searchController =
      TextEditingController();

  bool _searchByName = true;
  String _selectedCategory = "Toutes";

  bool _loading = false;
  List<Map<String, dynamic>> _results = [];

  final List<String> _categories = [
    "Toutes",
    "Antalgique",
    "Antibiotique",
    "Anti-inflammatoire",
    "Vitamine",
    "Antipaludique",
  ];

  @override
  void initState() {
    super.initState();
    _search();
  }

  // ========================= SEARCH =========================
  Future<void> _search() async {
    setState(() {
      _loading = true;
      _results.clear();
    });

    try {
      Query query = _firestore
          .collection("Medicaments")
          .where("statut", isEqualTo: true);

      if (_selectedCategory != "Toutes") {
        query = query.where(
          "categorie",
          isEqualTo: _selectedCategory,
        );
      }

      final text = _searchController.text.trim();

      QuerySnapshot snapshot;

      if (text.isEmpty) {
        snapshot = await query.get();
      } else {
        if (_searchByName) {
          snapshot = await query
              .where("nomCommercial",
                  isGreaterThanOrEqualTo: text)
              .where("nomCommercial",
                  isLessThanOrEqualTo: "$text\uf8ff")
              .get();
        } else {
          snapshot = await query
              .where("codeCIP", isEqualTo: text)
              .get();
        }
      }

      List<Map<String, dynamic>> temp = [];

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        final pharmacieId = data["pharmacieId"];

        final pharmaDoc = await _firestore
            .collection("Pharmacies")
            .doc(pharmacieId)
            .get();

        final pharma = pharmaDoc.data() ?? {};

        temp.add({
          ...data,
          "pharmacieNom": pharma["nom"] ?? "",
          "latitude": pharma["latitude"] ?? 0.0,
          "longitude": pharma["longitude"] ?? 0.0,
        });
      }

      setState(() {
        _results = temp;
      });
    } catch (e) {
      debugPrint("Erreur search: $e");
    }

    setState(() => _loading = false);
  }

  // ========================= UI =========================
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final bool isTablet = width >= 700;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 900 : double.infinity,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? 32 : 16,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // ================= HEADER =================
                  _buildHeader(context),

                  const SizedBox(height: 20),

                  // ================= AUTH BUTTONS =================
                  _buildAuthButtons(),

                  const SizedBox(height: 20),

                  // ================= SEARCH BAR =================
                  _buildSearchBar(),

                  const SizedBox(height: 16),

                  // ================= TOGGLE =================
                  _buildToggle(),

                  const SizedBox(height: 12),

                  // ================= CATEGORIES =================
                  _buildCategories(),

                  const SizedBox(height: 12),

                  // ================= SEARCH BUTTON =================
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _search,
                      icon: const Icon(Icons.search),
                      label: const Text("Rechercher"),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ================= RESULTS =================
                  Expanded(
                    child: _loading
                        ? const Center(
                            child: CircularProgressIndicator(),
                          )
                        : _results.isEmpty
                            ? const Center(
                                child: Text(
                                  "Aucun médicament trouvé",
                                ),
                              )
                            : _buildResults(isTablet),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "TERANGA PHARMA",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Trouver rapidement un médicament disponible",
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ================= AUTH =================
  Widget _buildAuthButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
            child: const Text("Se connecter"),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RegisterScreen(),
                ),
              );
            },
            child: const Text("S'inscrire"),
          ),
        ),
      ],
    );
  }

  // ================= SEARCH BAR =================
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 20,
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: "Nom ou Code CIP",
          prefixIcon: Icon(Icons.search),
          border: InputBorder.none,
        ),
        onSubmitted: (_) => _search(),
      ),
    );
  }

  // ================= TOGGLE =================
  Widget _buildToggle() {
    return ToggleButtons(
      borderRadius: BorderRadius.circular(12),
      isSelected: [_searchByName, !_searchByName],
      onPressed: (i) {
        setState(() {
          _searchByName = i == 0;
        });
      },
      children: const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("Nom"),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text("CIP"),
        ),
      ],
    );
  }

  // ================= CATEGORIES =================
  Widget _buildCategories() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: _categories.map((c) {
          final selected = c == _selectedCategory;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(c),
              selected: selected,
              selectedColor: AppColors.primary,
              onSelected: (_) {
                setState(() {
                  _selectedCategory = c;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // ================= RESULTS =================
  Widget _buildResults(bool isTablet) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 2 : 1,
        childAspectRatio: isTablet ? 3.2 : 2.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final med = _results[index];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLighter,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.medication,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        med["nomCommercial"] ?? "",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Pharmacie: ${med["pharmacieNom"]}",
                        style: const TextStyle(
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        "MAJ: ${med["dateMiseAJour"] ?? ""}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                IconButton(
  icon: const Icon(
    Icons.location_on,
    color: AppColors.primary,
  ),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItineraryScreen(
          pharmacyLat: (med["latitude"] ?? 0.0).toDouble(),
          pharmacyLng: (med["longitude"] ?? 0.0).toDouble(),
          pharmacyName: med["pharmacieNom"] ?? "",
        ),
      ),
    );
  },
),
              ],
            ),
          ),
        );
      },
    );
  }
}
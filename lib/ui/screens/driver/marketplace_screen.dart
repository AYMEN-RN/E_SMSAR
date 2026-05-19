import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/annonce_model.dart';
import '../../../data/services/database_service.dart';
import 'annonce_detail_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final DatabaseService dbService = DatabaseService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = ""; // Variable pour stocker le texte de recherche

  @override
  void initState() {
    super.initState();
    // On écoute les changements dans la barre de recherche
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Offres disponibles", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          const Icon(Icons.notifications_none),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 15,
            backgroundColor: AppTheme.secondaryOrange,
            child: FittedBox(child: Icon(Icons.person,color: Colors.white,),),),
          const SizedBox(width: 15),
        ],
      ),
      body: Column(
        children: [
          // 1. BARRE DE RECHERCHE DYNAMIQUE
          _buildSearchBar(),

          // 2. LISTE FILTRÉE
          Expanded(
            child: StreamBuilder<List<AnnonceModel>>(
              stream: dbService.getAnnonces(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final allAnnonces = snapshot.data ?? [];

                // --- LOGIQUE DE FILTRAGE ---
                // On garde seulement les annonces dont la ville de départ ou d'arrivée contient la recherche
                final filteredAnnonces = allAnnonces.where((annonce) {
                  return annonce.villeDepart.toLowerCase().contains(_searchQuery) || 
                         annonce.villeArrivee.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filteredAnnonces.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey.shade300),
                        const SizedBox(height: 10),
                        const Text("Aucun chargement trouvé", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: filteredAnnonces.length,
                  itemBuilder: (context, index) {
                    final annonce = filteredAnnonces[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AnnonceDetailScreen(annonce: annonce))),
                      child: _buildAnnonceCard(context, annonce),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // 3. BOUTON CHECK-IN
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCheckInSuccess(context),
        backgroundColor: AppTheme.primaryBlue,
        icon: const Icon(Icons.gps_fixed, color: Colors.white),
        label: const Text("CHECK-IN : JE SUIS DISPONIBLE ICI", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      color: AppTheme.primaryBlue,
      child: TextField(
        controller: _searchController, // On lie le contrôleur ici
        decoration: InputDecoration(
          hintText: "Rechercher une ville (Départ ou Arrivée)",
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          suffixIcon: _searchQuery.isNotEmpty 
            ? IconButton(icon: const Icon(Icons.clear, size: 18), onPressed: () => _searchController.clear()) 
            : null,
          fillColor: Colors.white,
          filled: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  void _showCheckInSuccess(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Check-in réussi ! Votre position est actualisée."), backgroundColor: Colors.green),
    );
  }

  Widget _buildAnnonceCard(BuildContext context, AnnonceModel annonce) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _locationRow(Icons.circle_outlined, annonce.villeDepart, AppTheme.primaryBlue),
                    const Icon(Icons.more_vert, size: 15, color: Colors.grey),
                    _locationRow(Icons.location_on, annonce.villeArrivee, AppTheme.secondaryOrange),
                  ],
                ),
                Text("${annonce.prix} MAD", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
            const Divider(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoIcon(Icons.monitor_weight_outlined, "${annonce.poids}T"),
                _infoIcon(Icons.local_shipping_outlined, annonce.typeCamion),
                _infoIcon(Icons.inventory_2_outlined, "Fret"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationRow(IconData icon, String text, Color col) {
    return Row(children: [Icon(icon, size: 16, color: col), const SizedBox(width: 10), Text(text, style: const TextStyle(fontWeight: FontWeight.bold))]);
  }

  Widget _infoIcon(IconData icon, String text) {
    return Row(children: [Icon(icon, size: 14, color: Colors.grey), const SizedBox(width: 5), Text(text, style: const TextStyle(color: Colors.grey, fontSize: 12))]);
  }
}
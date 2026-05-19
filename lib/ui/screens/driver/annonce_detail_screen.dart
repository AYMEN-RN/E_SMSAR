import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/annonce_model.dart';
import '../../../data/services/database_service.dart';

class AnnonceDetailScreen extends StatelessWidget {
  final AnnonceModel annonce;

  const AnnonceDetailScreen({super.key, required this.annonce});

  // Fonction pour lancer l'appel téléphonique
  Future<void> _faireAppel(String tel) async {
    final Uri launchUri = Uri(scheme: 'tel', path: tel);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DatabaseService dbService = DatabaseService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: Stack(
        children: [
          // 1. FOND : IMAGE DE LA CARTE
          Container(
            height: 320,
            width: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage("https://syal.fr/maroc/carte/images/carte-maroc-z2.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. CONTENU SCROLLABLE (Fiche blanche)
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 250), // Espace pour voir la carte
                
                // --- SECTION TRAJET & PRIX ---
                _buildTrajetCard(),

                const SizedBox(height: 15),

                // --- SECTION PROFIL EXPÉDITEUR DYNAMIQUE ---
                FutureBuilder<Map<String, dynamic>?>(
                  future: dbService.getUserById(annonce.publisherId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildShipperProfileCard("Chargement...");
                    }
                    final userData = snapshot.data;
                    final String nomExpediteur = userData?['nom'] ?? "Expéditeur Inconnu";
                    return _buildShipperProfileCard(nomExpediteur);
                  },
                ),

                const SizedBox(height: 15),

                // --- SECTION DÉTAILS COMPLETS ---
                _buildDetailsListCard(),
                
                const SizedBox(height: 120), // Espace pour le footer fixe
              ],
            ),
          ),

          // 3. BOUTONS DU HAUT (URGENT & PARTAGE)
          _buildTopActions(),

          // 4. BOUTON RETOUR UNIQUE (Dernier de la Stack = Toujours cliquable)
          Positioned(
            top: 50,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                ),
                child: const Icon(Icons.arrow_back, color: AppTheme.primaryBlue, size: 24),
              ),
            ),
          ),

          // 5. FOOTER FIXE (BOUTON APPEL)
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomBar(),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS DE COMPOSANTS ---

  Widget _buildTopActions() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (annonce.isUrgent)
              Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.orange, 
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5)],
                ),
                child: const Text("URGENT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            _circleButton(Icons.share_outlined, () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildTrajetCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("TRAJET", style: TextStyle(color: Colors.grey, fontSize: 10, letterSpacing: 1.2)),
              const SizedBox(height: 5),
              Row(
                children: [
                  Text(annonce.villeDepart, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward, size: 16, color: Colors.orange),
                  ),
                  Text(annonce.villeArrivee, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.green.shade100.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
            child: Text("${annonce.prix} DH", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
          )
        ],
      ),
    );
  }

  Widget _buildShipperProfileCard(String name) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25, 
            backgroundColor: AppTheme.primaryBlue, 
            child: Text(name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.orange),
                    Text(" 4.9 • Vérifié", style: TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.verified, color: Colors.blue, size: 24),
        ],
      ),
    );
  }

  Widget _buildDetailsListCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(35),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Détails du chargement", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 25),
          _detailItem(Icons.inventory_2_outlined, const Color(0xFFE8EAF6), AppTheme.primaryBlue, "Marchandise", annonce.marchandise),
          _detailItem(Icons.monitor_weight_outlined, const Color(0xFFFFF3E0), Colors.orange, "Poids", "${annonce.poids} Tonnes"),
          _detailItem(Icons.local_shipping_outlined, const Color(0xFFF5F5F5), Colors.grey, "Type véhicule", annonce.typeCamion),
          _detailItem(Icons.phone_android_outlined, const Color(0xFFE8F5E9), Colors.green, "Contact", annonce.telephone),
          _detailItem(Icons.access_time, const Color(0xFFF5F5F5), Colors.grey, "Publié", "Récemment"),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.chat_bubble_outline, color: AppTheme.primaryBlue),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: SizedBox(
              height: 60,
              child: ElevatedButton.icon(
                onPressed: () => _faireAppel(annonce.telephone),
                icon: const Icon(Icons.phone, color: Colors.white),
                label: const Text("Appeler l'Expéditeur", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryOrange, 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
      ),
    );
  }

  Widget _detailItem(IconData icon, Color bg, Color iconCol, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: iconCol, size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          )
        ],
      ),
    );
  }
}
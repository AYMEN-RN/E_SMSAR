import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/annonce_model.dart';
import '../../../data/services/database_service.dart';
import '../shipper/post_annonce_screen.dart';
import 'shipper_annonce_detail.dart';

class ShipperDashboard extends StatelessWidget {
  const ShipperDashboard({super.key});

  // Fonction pour récupérer le nom de l'utilisateur connecté
  Future<String> _getUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      return doc.data()?['nom'] ?? "Utilisateur";
    }
    return "Invité";
  }

  @override
  Widget build(BuildContext context) {
    final DatabaseService dbService = DatabaseService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: AppTheme.primaryBlue,
        elevation: 0,
        title: const Text("Tableau de bord", style: TextStyle(fontSize: 18, color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        actions: [
          const Icon(Icons.notifications_none, color: Colors.white),
          const SizedBox(width: 10),
          CircleAvatar(radius: 15,backgroundColor: AppTheme.secondaryOrange,child: FittedBox(child: Icon(Icons.person,color: Colors.white,),),),
          const SizedBox(width: 15),
        ],
      ),
      body: StreamBuilder<List<AnnonceModel>>(
        stream: dbService.getAnnonces(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          
          final allAnnonces = snapshot.data ?? [];
          int total = allAnnonces.length;
          int completees = allAnnonces.where((a) => a.status == 'Complété').length;
          int enCours = allAnnonces.where((a) => a.status == 'En cours' || a.status == 'Actif').length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER DYNAMIQUE AVEC NOM REEL
                FutureBuilder<String>(
                  future: _getUserName(),
                  builder: (context, nameSnapshot) {
                    return _buildWelcomeCard(nameSnapshot.data ?? "...", total);
                  }
                ),
                const SizedBox(height: 25),

                // 2. STATS DYNAMIQUES
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _statItem(total.toString(), "Total", const Color(0xFFE8EAF6), AppTheme.primaryBlue, Icons.local_shipping),
                    _statItem(completees.toString(), "Complétées", const Color(0xFFE8F5E9), Colors.green, Icons.check_circle),
                    _statItem(enCours.toString(), "En cours", const Color(0xFFFFF3E0), Colors.orange, Icons.hourglass_empty),
                    _statItem("96%", "Satisfaction", const Color(0xFFF3E5F5), Colors.purple, Icons.trending_up),
                  ],
                ),
                const SizedBox(height: 30),

                // 3. BOUTON PUBLIER (Design Figma)
                _buildPostButton(context),
                const SizedBox(height: 30),

                const Text("Mes annonces actives", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                
                // 4. LISTE D'ANNONCES
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: allAnnonces.length,
                  itemBuilder: (context, index) {
                    final annonce = allAnnonces[index];
                    return InkWell(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShipperAnnonceDetail(annonce: annonce))),
                      child: _buildAnnonceCardFigma(annonce),
                    );
                  },
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildWelcomeCard(String name, int count) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppTheme.primaryBlue, Color(0xFF283593)]),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: AppTheme.primaryBlue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Bonjour, $name 👋", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text("Vous avez de nouvelles réponses", style: TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(15)),
            child: const Text("4", style: TextStyle(color: AppTheme.secondaryOrange, fontWeight: FontWeight.bold, fontSize: 20)),
          )
        ],
      ),
    );
  }

  Widget _statItem(String val, String label, Color bg, Color textCol, IconData icon) {
    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Icon(icon, size: 18, color: textCol),
          const SizedBox(height: 8),
          Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textCol)),
          Text(label, style: const TextStyle(fontSize: 9, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildPostButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        boxShadow: [BoxShadow(color: AppTheme.secondaryOrange.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: ElevatedButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PostAnnonceScreen())),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Publier un Nouveau Chargement", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryOrange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      ),
    );
  }

  Widget _buildAnnonceCardFigma(AnnonceModel annonce) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 18, color: AppTheme.primaryBlue),
                const SizedBox(width: 10),
                Text("${annonce.villeDepart} → ${annonce.villeArrivee}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
                child: Text(annonce.status, style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text("${annonce.marchandise} • ${annonce.poids}T • ${annonce.prix} MAD", 
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          const Divider(height: 30),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey),
                SizedBox(width: 5),
                Text("Aujourd'hui 09:30", style: TextStyle(color: Colors.grey, fontSize: 11)),
              ]),
              Row(children: [
                Icon(Icons.group_outlined, size: 14, color: AppTheme.primaryBlue),
                SizedBox(width: 5),
                Text("0 réponses", style: TextStyle(color: AppTheme.primaryBlue, fontSize: 11, fontWeight: FontWeight.bold)),
              ]),
            ],
          )
        ],
      ),
    );
  }
}
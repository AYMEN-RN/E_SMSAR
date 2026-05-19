import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart'; 
import '../auth/login_screen.dart'; 

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            const SizedBox(height: 40),
            const Text(
              "Choisissez votre profil",
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold, 
                color: AppTheme.primaryBlue
              ),
            ),
            const SizedBox(height: 30),
            
            _buildRoleCard(
              context,
              title: "Je suis Expéditeur",
              subtitle: "Publiez vos offres et trouvez des chauffeurs",
              icon: Icons.business_center,
              color: AppTheme.primaryBlue,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(selectedRole: 'shipper'))),
            ),
            const SizedBox(height: 20),
            _buildRoleCard(
              context,
              title: "Je suis Chauffeur",
              subtitle: "Trouvez des chargements et optimisez vos trajets",
              icon: Icons.local_shipping,
              color: AppTheme.secondaryOrange,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen(selectedRole: 'driver'))),
            ),
          ],
        ),
      ),
    );
  }

  // ... le reste de tes fonctions _buildHeader et _buildRoleCard reste identique
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 80, bottom: 40),
      decoration: const BoxDecoration(
        color: AppTheme.primaryBlue,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: Column(
        children: [
          const Icon(Icons.local_shipping, color: AppTheme.secondaryOrange, size: 50),
          const SizedBox(height: 15),
          const Text(
            "E-Samsar", 
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)
          ),
          const Text(
            "La marketplace du transport au Maroc", 
            style: TextStyle(color: Colors.white70)
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(BuildContext context, {
    required String title, 
    required String subtitle, 
    required IconData icon, 
    required Color color, 
    required VoidCallback onTap
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
            border: Border.all(color: color.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ]
                )
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
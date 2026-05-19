import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/auth_service.dart';
import '../shipper/shipper_dashboard.dart';
import '../driver/marketplace_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final String selectedRole; // 'shipper' ou 'driver' passé depuis le HomeScreen
  const LoginScreen({super.key, required this.selectedRole});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar("Veuillez remplir tous les champs");
      return;
    }

    setState(() => _isLoading = true);

    // 1. Connexion Auth
    final user = await _authService.signIn(email, password);

    if (user != null) {
      // 2. Récupération du rôle réel stocké en base
      String? roleInDb = await _authService.getUserRole(user.uid);
      
      setState(() => _isLoading = false);

      if (mounted) {
        if (roleInDb == "shipper") {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ShipperDashboard()));
        } else if (roleInDb == "driver") {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MarketplaceScreen()));
        } else {
          _showSnackBar("Erreur : Rôle utilisateur inconnu");
        }
      }
    } else {
      setState(() => _isLoading = false);
      _showSnackBar("Email ou mot de passe incorrect");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Bienvenue !", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                  const Text("Connectez-vous pour accéder à votre compte", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 40),
                  _buildInputField("Adresse e-mail", "votre@email.com", Icons.email_outlined, _emailController),
                  _buildInputField("Mot de passe", "••••••••", Icons.lock_outline, _passwordController, isPassword: true),
                  
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text("Mot de passe oublié ?", style: TextStyle(color: AppTheme.secondaryOrange, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondaryOrange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: _isLoading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("SE CONNECTER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Row(children: [Expanded(child: Divider()), Padding(padding: EdgeInsets.symmetric(horizontal: 15), child: Text("ou", style: TextStyle(color: Colors.grey))), Expanded(child: Divider())]),
                  const SizedBox(height: 30),
                  _buildGoogleButton(),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Pas encore de compte ? ", style: TextStyle(color: Colors.grey)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SignupScreen(selectedRole: widget.selectedRole))),
                        child: const Text("S'inscrire", style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity, height: 260,
      decoration: const BoxDecoration(color: AppTheme.primaryBlue, borderRadius: BorderRadius.vertical(bottom: Radius.circular(45))),
      child: Stack(
        children: [
          Positioned(top: 40, left: 15, child: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context))),
          const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text("E-SAMSAR", style: TextStyle(color: Colors.white, letterSpacing: 4, fontSize: 12)),
            SizedBox(height: 15),
            Icon(Icons.local_shipping, color: AppTheme.secondaryOrange, size: 60),
          ])),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, String hint, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            obscureText: isPassword ? !_isPasswordVisible : false,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: Colors.grey.shade400, size: 20),
              suffixIcon: isPassword ? IconButton(icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, size: 20), onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible)) : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleButton() {
    return Container(
      width: double.infinity, height: 55,
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(20)),
      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.g_mobiledata, color: Colors.red, size: 35),
        SizedBox(width: 10),
        Text("Continuer avec Google", style: TextStyle(fontWeight: FontWeight.bold)),
      ]),
    );
  }
}
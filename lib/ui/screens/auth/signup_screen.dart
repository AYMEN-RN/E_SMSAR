import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/auth_service.dart';
import '../shipper/shipper_dashboard.dart';
import '../driver/marketplace_screen.dart';

class SignupScreen extends StatefulWidget {
  final String selectedRole; 
  const SignupScreen({super.key, required this.selectedRole});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isPasswordVisible = false;
  bool _isButtonEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_checkForm);
    _passwordController.addListener(_checkForm);
    _nameController.addListener(_checkForm);
    _phoneController.addListener(_checkForm);
  }

  void _checkForm() {
    setState(() {
      _isButtonEnabled = _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty && _nameController.text.isNotEmpty && _phoneController.text.isNotEmpty;
    });
  }

  void _handleSignUp() async {
    setState(() => _isLoading = true);

    // On passe le rôle choisi lors de l'inscription
    final result = await _authService.signUp(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      widget.selectedRole,
      _nameController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (result == "success") {
      if (mounted) {
        if (widget.selectedRole == "shipper") {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ShipperDashboard()));
        } else {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MarketplaceScreen()));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result ?? "Erreur d'inscription")));
    }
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
              padding: const EdgeInsets.all(25.0),
              child: Column(
                children: [
                  _buildInputField("Nom complet", "Aymen Riani", Icons.person_outline, _nameController),
                  _buildInputField("Numéro de téléphone", "+212 6 XX XX XX XX", Icons.phone_outlined, _phoneController),
                  _buildInputField("Adresse e-mail", "aymen@gmail.com", Icons.email_outlined, _emailController),
                  _buildInputField("Mot de passe", "••••••••", Icons.lock_outline, _passwordController, isPassword: true),
                  
                  const SizedBox(height: 20),
                  _buildLegalText(),
                  const SizedBox(height: 30),
                  
                  SizedBox(
                    width: double.infinity, height: 55,
                    child: ElevatedButton(
                      onPressed: _isButtonEnabled && !_isLoading ? _handleSignUp : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isButtonEnabled ? AppTheme.primaryBlue : const Color(0xFFC5CAE9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("CRÉER MON COMPTE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ... (Garde les widgets _buildHeader, _buildInputField et _buildLegalText du message précédent)
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity, padding: const EdgeInsets.only(top: 50, bottom: 40, left: 20, right: 20),
      decoration: const BoxDecoration(color: AppTheme.primaryBlue, borderRadius: BorderRadius.vertical(bottom: Radius.circular(45))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        const Center(child: CircleAvatar(radius: 35, backgroundColor: Colors.white10, child: Icon(Icons.person, color: AppTheme.secondaryOrange, size: 40))),
        const SizedBox(height: 20),
        const Text("Créer un compte", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        const Text("Rejoignez la communauté E-Samsar", style: TextStyle(color: Colors.white70, fontSize: 14)),
      ]),
    );
  }

  Widget _buildInputField(String label, String hint, IconData icon, TextEditingController controller, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword ? !_isPasswordVisible : false,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.grey.shade400, size: 20),
            suffixIcon: isPassword ? IconButton(icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey, size: 20), onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible)) : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey.shade200)),
          ),
        ),
      ]),
    );
  }

  Widget _buildLegalText() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
      child: const Row(children: [
        Icon(Icons.check_circle_outline, color: AppTheme.primaryBlue, size: 20),
        SizedBox(width: 10),
        Expanded(child: Text("En créant votre compte, vous acceptez nos Conditions d'utilisation", style: TextStyle(fontSize: 11, color: Colors.black54))),
      ]),
    );
  }
}
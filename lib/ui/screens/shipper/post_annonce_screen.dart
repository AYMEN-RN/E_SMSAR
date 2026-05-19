import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/annonce_model.dart';
import '../../../data/services/database_service.dart';

class PostAnnonceScreen extends StatefulWidget {
  const PostAnnonceScreen({super.key});

  @override
  State<PostAnnonceScreen> createState() => _PostAnnonceScreenState();
}

class _PostAnnonceScreenState extends State<PostAnnonceScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseService _dbService = DatabaseService();

  final TextEditingController _marchandiseController = TextEditingController();
  final TextEditingController _poidsController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  final TextEditingController _telController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _villeDepart;
  String? _villeArrivee;
  String _typeCamion = 'Plateau';
  bool _isUrgent = false;

  final List<String> _villesMaroc = [
    'Agadir', 'Casablanca', 'Fès', 'Kénitra', 'Marrakech', 'Meknès', 
    'Oujda', 'Rabat', 'Salé', 'Tanger', 'Tétouan'
  ];

  @override
  void dispose() {
    _marchandiseController.dispose();
    _poidsController.dispose();
    _prixController.dispose();
    _telController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      if (_villeDepart == null || _villeArrivee == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Choisissez les villes")));
        return;
      }

      final nouvelleAnnonce = AnnonceModel(
        id: '',
        publisherId: currentUser.uid, // Liaison avec l'expéditeur connecté
        marchandise: _marchandiseController.text,
        villeDepart: _villeDepart!,
        villeArrivee: _villeArrivee!,
        typeCamion: _typeCamion,
        poids: double.parse(_poidsController.text),
        prix: int.parse(_prixController.text),
        telephone: _telController.text,
        isUrgent: _isUrgent,
      );

      await _dbService.publierAnnonce(nouvelleAnnonce);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Annonce publiée !"), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text("Publier un chargement", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4.0),
          child: Container(color: AppTheme.secondaryOrange, height: 4.0),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildSectionCard("1", "Informations sur la marchandise", [
                      _buildInput(_marchandiseController, "Nom de la marchandise", Icons.inventory_2_outlined),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(child: _buildInput(_poidsController, "Poids (Tonnes)", Icons.monitor_weight_outlined, isNumber: true)),
                          const SizedBox(width: 20),
                          _buildUrgentToggle(),
                        ],
                      ),
                    ]),
                    _buildSectionCard("2", "Itinéraire", [
                      _buildCityDropdown("Ville de départ", Icons.flight_takeoff, _villeDepart, (val) => setState(() => _villeDepart = val)),
                      const SizedBox(height: 15),
                      _buildCityDropdown("Ville d'arrivée", Icons.flight_land, _villeArrivee, (val) => setState(() => _villeArrivee = val)),
                    ]),
                    _buildSectionCard("3", "Véhicule & Prix", [
                      _buildVehicleDropdown(),
                      const SizedBox(height: 15),
                      _buildInput(_prixController, "Prix proposé (MAD)", Icons.payments_outlined, isNumber: true),
                      const SizedBox(height: 15),
                      _buildInput(_telController, "N° de téléphone", Icons.phone_android_outlined, isNumber: true),
                    ]),
                  ],
                ),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String num, String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), border: Border.all(color: Colors.grey.shade100)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 12, backgroundColor: AppTheme.primaryBlue, child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 12))),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryBlue)),
        ]),
        const SizedBox(height: 20),
        ...children,
      ]),
    );
  }

  Widget _buildInput(TextEditingController controller, String hint, IconData icon, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppTheme.primaryBlue, size: 20),
        filled: true,
        fillColor: const Color(0xFFFBFBFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: Colors.grey.shade200)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
      validator: (val) => val!.isEmpty ? "Champs requis" : null,
    );
  }

  Widget _buildCityDropdown(String hint, IconData icon, String? current, Function(String?) fn) {
    return DropdownButtonFormField<String>(
      value: current,
      hint: Text(hint),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: AppTheme.primaryBlue),
        filled: true, fillColor: const Color(0xFFFBFBFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
      items: _villesMaroc.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
      onChanged: fn,
    );
  }

  Widget _buildVehicleDropdown() {
    return DropdownButtonFormField<String>(
      value: _typeCamion,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.local_shipping_outlined, color: AppTheme.primaryBlue),
        filled: true, fillColor: const Color(0xFFFBFBFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide(color: Colors.grey.shade200)),
      ),
      items: ['Plateau', 'Frigo', 'Bâché', 'Benne'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
      onChanged: (val) => setState(() => _typeCamion = val!),
    );
  }

  Widget _buildUrgentToggle() {
    return Row(children: [
      const Text("Urgent", style: TextStyle(fontWeight: FontWeight.bold)),
      Switch(value: _isUrgent, activeColor: AppTheme.secondaryOrange, onChanged: (v) => setState(() => _isUrgent = v)),
    ]);
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(20), color: Colors.white,
      child: SizedBox(
        width: double.infinity, height: 60,
        child: ElevatedButton(
          onPressed: _submitForm,
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondaryOrange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
          child: const Text("Publier l'annonce", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
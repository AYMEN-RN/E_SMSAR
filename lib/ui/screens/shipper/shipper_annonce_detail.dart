import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/annonce_model.dart';
import '../../../data/services/database_service.dart';

class ShipperAnnonceDetail extends StatelessWidget {
  final AnnonceModel annonce;
  const ShipperAnnonceDetail({super.key, required this.annonce});

  @override
  Widget build(BuildContext context) {
    final DatabaseService dbService = DatabaseService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gérer mon annonce"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: () => _confirmDelete(context, dbService),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte Info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text("${annonce.villeDepart} ➔ ${annonce.villeArrivee}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppTheme.secondaryOrange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(annonce.status, style: const TextStyle(color: AppTheme.secondaryOrange, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ]),
                const Divider(height: 30),
                _row("Marchandise", annonce.marchandise),
                _row("Poids", "${annonce.poids}T"),
                _row("Prix", "${annonce.prix} MAD"),
              ]),
            ),
            const SizedBox(height: 30),
            const Text("Modifier le statut", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 15),
            _statusBtn(context, dbService, "En cours", Colors.orange),
            _statusBtn(context, dbService, "Complété", Colors.green),
            _statusBtn(context, dbService, "Annulé", Colors.red),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String val) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Text("$label : ", style: const TextStyle(color: Colors.grey)), Text(val, style: const TextStyle(fontWeight: FontWeight.bold))]));

  Widget _statusBtn(BuildContext context, DatabaseService db, String status, Color col) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity, height: 50,
        child: OutlinedButton(
          onPressed: () async {
            await db.modifierStatut(annonce.id, status);
            Navigator.pop(context);
          },
          style: OutlinedButton.styleFrom(side: BorderSide(color: col), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          child: Text(status, style: TextStyle(color: col, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, DatabaseService db) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text("Supprimer ?"),
      content: const Text("Voulez-vous retirer cette annonce définitivement ?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Non")),
        TextButton(onPressed: () async { await db.supprimerAnnonce(annonce.id); Navigator.pop(context); Navigator.pop(context); }, child: const Text("Oui, supprimer", style: TextStyle(color: Colors.red))),
      ],
    ));
  }
}
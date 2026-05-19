import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/annonce_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Récupérer les données d'un utilisateur spécifique
  Future<Map<String, dynamic>?> getUserById(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  Stream<List<AnnonceModel>> getAnnonces() {
    return _db.collection('annonces')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AnnonceModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> publierAnnonce(AnnonceModel annonce) async {
    await _db.collection('annonces').add(annonce.toMap());
  }

  // --- NOUVELLES FONCTIONS ---
  Future<void> supprimerAnnonce(String id) async {
    await _db.collection('annonces').doc(id).delete();
  }

  Future<void> modifierStatut(String id, String nouveauStatut) async {
    await _db.collection('annonces').doc(id).update({'status': nouveauStatut});
  }
}
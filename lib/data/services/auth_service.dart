import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // INSCRIPTION + ENREGISTREMENT DU RÔLE
  Future<String?> signUp(String email, String password, String role, String name) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = result.user;

      if (user != null) {
        // Création du document utilisateur dans Firestore
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'nom': name,
          'email': email,
          'role': role, // 'shipper' ou 'driver'
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  // CONNEXION + RÉCUPÉRATION DU RÔLE
  Future<String?> getUserRole(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return doc.get('role');
    }
    return null;
  }

  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      return null;
    }
  }
}
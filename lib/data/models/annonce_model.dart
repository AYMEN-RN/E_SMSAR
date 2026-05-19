class AnnonceModel {
  final String id;
  final String publisherId; // <--- NOUVEAU
  final String marchandise;
  final String villeDepart;
  final String villeArrivee;
  final String typeCamion;
  final double poids;
  final int prix;
  final String telephone;
  final String status;
  final bool isUrgent;

  AnnonceModel({
    required this.id,
    required this.publisherId, // <--- NOUVEAU
    required this.marchandise,
    required this.villeDepart,
    required this.villeArrivee,
    required this.typeCamion,
    required this.poids,
    required this.prix,
    required this.telephone,
    this.status = 'Actif',
    this.isUrgent = false,
  });

  factory AnnonceModel.fromMap(Map<String, dynamic> map, String id) {
    return AnnonceModel(
      id: id,
      publisherId: map['publisherId'] ?? '', // <--- AJOUTÉ
      marchandise: map['marchandise'] ?? '',
      villeDepart: map['villeDepart'] ?? '',
      villeArrivee: map['villeArrivee'] ?? '',
      typeCamion: map['typeCamion'] ?? 'Plateau',
      poids: (map['poids'] ?? 0).toDouble(),
      prix: (map['prix'] ?? 0).toInt(),
      telephone: map['telephone'] ?? '',
      status: map['status'] ?? 'Actif',
      isUrgent: map['isUrgent'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'publisherId': publisherId, // <--- AJOUTÉ
      'marchandise': marchandise,
      'villeDepart': villeDepart,
      'villeArrivee': villeArrivee,
      'typeCamion': typeCamion,
      'poids': poids,
      'prix': prix,
      'telephone': telephone,
      'status': status,
      'isUrgent': isUrgent,
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    };
  }
}
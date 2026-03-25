class Hebergement {
  final String id, nom, categorie, description, ville, adresse, telephone;
  final List<String> photos, services;
  final int prixMin, prixMax;
  final double etoile;

  Hebergement({
    required this.id, required this.nom, required this.categorie,
    required this.description, required this.ville, required this.adresse,
    required this.photos, required this.prixMin, required this.prixMax,
    required this.etoile, required this.services, required this.telephone
  });

  factory Hebergement.fromFirestore(Map<String, dynamic> d, String id) {
    return Hebergement(
      id: id,
      nom: d['nom'] ?? '',
      categorie: d['categorie'] ?? 'hotel',
      description: d['description'] ?? '',
      ville: d['ville'] ?? '',
      adresse: d['adresse'] ?? '',
      photos: List<String>.from(d['photos'] ?? []),
      prixMin: (d['prix_min'] ?? 0).toInt(),
      prixMax: (d['prix_max'] ?? 0).toInt(),
      etoile: (d['etoiles'] ?? 0).toDouble(),
      services: List<String>.from(d['services'] ?? []),
      telephone: d['telephone'] ?? '',
    );
  }
}
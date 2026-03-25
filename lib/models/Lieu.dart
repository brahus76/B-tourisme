class Lieu {
  final String id, nom, description, categorie, ville, adresse, horaires, contact;
  final List<String> photos;
  final int prixEntree;
  final double note;

  Lieu({
    required this.id, required this.nom, required this.description,
    required this.categorie, required this.ville, required this.adresse,
    required this.photos, required this.horaires, required this.prixEntree,
    required this.note, required this.contact,
  });

  factory Lieu.fromFirestore(Map<String, dynamic> d, String id) {
    return Lieu(
      id: id,
      nom: d['nom'] ?? '',
      description: d['description'] ?? '',
      categorie: d['categorie'] ?? 'autre',
      ville: d['ville'] ?? '',
      adresse: d['adresse'] ?? '',
      photos: List<String>.from(d['photos'] ?? []),
      horaires: d['horaires'] ?? '',
      prixEntree: (d['prix_entree'] ?? 0).toInt(),
      note: (d['note'] ?? 0).toDouble(),
      contact: d['contact'] ?? '',
    );
  }
}
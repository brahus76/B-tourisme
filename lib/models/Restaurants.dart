class Restaurant {
  final String id, nom, cuisine, description, ville, adresse, horaires, telephone;
  final List<String> photos, specialites;
  final int prixMoyen;
  final double note;
  final Map<String, dynamic> menu;

  Restaurant({
    required this.id, required this.nom, required this.cuisine,
    required this.description, required this.ville, required this.adresse,
    required this.photos, required this.prixMoyen, required this.note,
    required this.horaires, required this.telephone, required this.specialites, required this.menu
  });

  factory Restaurant.fromFirestore(Map<String, dynamic> d, String id) {
    return Restaurant(
      id: id,
      nom: d['nom'] ?? '',
      cuisine: d['cuisine'] ?? 'locale',
      description: d['description'] ?? '',
      ville: d['ville'] ?? '',
      adresse: d['adresse'] ?? '',
      photos: List<String>.from(d['photos'] ?? []),
      prixMoyen: (d['prix_moyen'] ?? 0).toInt(),
      note: (d['note'] ?? 0).toDouble(),
      horaires: d['horaires'] ?? '',
      telephone: d['telephone'] ?? '',
      specialites: List<String>.from(d['specialites'] ?? []),
      menu: d['menu'] ?? {},
    );
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/Restaurants.dart';

class RestaurantDetailScreen extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantDetailScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    // On récupère le thème actuel (sera mis à jour automatiquement par le Provider)
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Définition des couleurs basées sur le thème
    final adaptiveTextColor = isDarkMode ? Colors.white : Colors.black87;
    final adaptiveSubTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      // On utilise la couleur de fond du thème actuel
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // 1. Header avec Slider d'images
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: theme.primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: restaurant.photos.isNotEmpty ? restaurant.photos.length : 1,
                    itemBuilder: (context, index) {
                      return Image.network(
                        restaurant.photos.isNotEmpty
                            ? restaurant.photos[index]
                            : 'https://via.placeholder.com/600x400',
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                  // Dégradé pour que les icônes du haut restent visibles
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                // Le bouton retour change aussi de couleur
                backgroundColor: isDarkMode ? Colors.black54 : Colors.white70,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: isDarkMode ? Colors.white : Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          // 2. Informations du Restaurant
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom et Type de Cuisine
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.nom,
                          style: GoogleFonts.nunito(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: adaptiveTextColor
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          restaurant.cuisine,
                          style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Ville et Adresse
                  Row(
                    children: [
                      const Icon(Icons.place, color: Colors.redAccent, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        "${restaurant.ville}, ${restaurant.adresse}",
                        style: GoogleFonts.nunito(fontSize: 16, color: adaptiveSubTextColor),
                      ),
                    ],
                  ),

                  const Divider(height: 40, thickness: 0.5),

                  // Horaires
                  Row(
                    children: [
                      const Icon(Icons.access_time_filled, color: Colors.orange, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        "Ouverture : ${restaurant.horaires ?? 'Consulter sur place'}",
                        style: GoogleFonts.nunito(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: adaptiveTextColor
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Description
                  Text(
                    "À propos du restaurant",
                    style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: adaptiveTextColor
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    restaurant.description ?? "Découvrez une expérience culinaire unique à ${restaurant.nom}.",
                    style: GoogleFonts.nunito(
                        fontSize: 15,
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                        height: 1.5
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Section Contact
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(isDarkMode ? 0.1 : 0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.orange.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.phone, color: Colors.orange),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                "Réservation",
                                style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: adaptiveTextColor)
                            ),
                            Text(restaurant.telephone, style: GoogleFonts.nunito(color: adaptiveSubTextColor)),
                          ],
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () => _makePhoneCall(restaurant.telephone),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                          ),
                          child: const Text("Appeler", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- SECTION MENU ---
                  Text(
                    "Menu & Tarifs",
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: adaptiveTextColor,
                    ),
                  ),
                  const SizedBox(height: 15),

                  if (restaurant.menu != null && restaurant.menu!.isNotEmpty)
                    ...restaurant.menu!.entries.map((entry) => Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 10),
                      // La carte prend la couleur 'cardColor' définie dans ton thème
                      color: theme.cardColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: isDarkMode ? Colors.white10 : Colors.grey.withOpacity(0.2)),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.restaurant, color: Colors.orange, size: 20),
                        title: Text(
                          entry.key,
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            color: adaptiveTextColor,
                          ),
                        ),
                        trailing: Text(
                          "${entry.value} ",
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    )).toList()
                  else
                    Text(
                      "Menu non disponible actuellement.",
                      style: TextStyle(color: adaptiveSubTextColor, fontStyle: FontStyle.italic),
                    ),

                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }
}
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/lieu.dart';

class LieuDetailScreen extends StatelessWidget {
  final Lieu lieu;

  const LieuDetailScreen({super.key, required this.lieu});

  @override
  Widget build(BuildContext context) {
    // Écoute le thème actuel pour réagir au changement de mode (Clair/Sombre)
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Variables de couleurs adaptatives
    final adaptiveTextColor = isDarkMode ? Colors.white : Colors.black87;
    final adaptiveSubTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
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
                    itemCount: lieu.photos.isNotEmpty ? lieu.photos.length : 1,
                    itemBuilder: (context, index) {
                      return Image.network(
                        lieu.photos.isNotEmpty
                            ? lieu.photos[index]
                            : 'https://via.placeholder.com/600x400',
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                  // Dégradé pour la lisibilité des icônes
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
                backgroundColor: isDarkMode ? Colors.black54 : Colors.white70,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: isDarkMode ? Colors.white : Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),

          // 2. Détails du lieu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom et Catégorie
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          lieu.nom,
                          style: GoogleFonts.nunito(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: adaptiveTextColor,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          lieu.categorie,
                          style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Localisation
                  Row(
                    children: [
                      const Icon(Icons.place, color: Colors.redAccent, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        "${lieu.ville}, ${lieu.adresse}",
                        style: GoogleFonts.nunito(fontSize: 16, color: adaptiveSubTextColor),
                      ),
                    ],
                  ),

                  const Divider(height: 40, thickness: 0.5),

                  // Description
                  Text(
                    "Découverte",
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: adaptiveTextColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lieu.description ?? "Aucune information disponible pour ce site.",
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      color: isDarkMode ? Colors.white70 : Colors.black87,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Section Contact/Infos - Couleur adaptative
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(isDarkMode ? 0.1 : 0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.blue.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.blue),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                "Plus d'infos",
                                style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: adaptiveTextColor)
                            ),
                            Text(lieu.contact, style: GoogleFonts.nunito(color: adaptiveSubTextColor)),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _makePhoneCall(lieu.contact),
                          icon: const Icon(Icons.call, color: Colors.blue),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 120), // Espace pour le bouton en bas
                ],
              ),
            ),
          ),
        ],
      ),

      // Bouton itinéraire adaptatif
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        color: theme.scaffoldBackgroundColor, // Fond adaptatif pour le bouton
        child: ElevatedButton.icon(
          onPressed: () async {
            final String query = Uri.encodeComponent("${lieu.nom}, ${lieu.ville}");
            final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');

            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Impossible d'ouvrir Google Maps")),
              );
            }
          },
          icon: const Icon(Icons.directions, color: Colors.white),
          label: Text(
            "Y aller maintenant",
            style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 2,
          ),
        ),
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
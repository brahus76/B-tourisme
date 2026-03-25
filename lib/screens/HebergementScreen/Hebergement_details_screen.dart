import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/Hebergements.dart';
import 'package:url_launcher/url_launcher.dart';

class HebergementDetailsScreen extends StatelessWidget {
  final Hebergement heberg;

  const HebergementDetailsScreen({super.key, required this.heberg});

  @override
  Widget build(BuildContext context) {
    // Récupération du thème actuel pour le mode dynamique
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Couleurs adaptatives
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
                    itemCount: heberg.photos.isNotEmpty ? heberg.photos.length : 1,
                    itemBuilder: (context, index) {
                      return Image.network(
                        heberg.photos.isNotEmpty
                            ? heberg.photos[index]
                            : 'https://via.placeholder.com/600x400',
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                  // Dégradé pour la visibilité des boutons du haut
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

          // 2. Contenu des détails
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nom et Prix
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          heberg.nom,
                          style: GoogleFonts.nunito(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: adaptiveTextColor,
                          ),
                        ),
                      ),
                      Text(
                        "${heberg.prixMax} F",
                        style: GoogleFonts.nunito(
                            fontSize: 22,
                            color: Colors.green,
                            fontWeight: FontWeight.bold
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
                        "${heberg.ville}, ${heberg.adresse}",
                        style: GoogleFonts.nunito(fontSize: 16, color: adaptiveSubTextColor),
                      ),
                    ],
                  ),

                  const Divider(height: 40, thickness: 0.5),

                  // Description
                  Text(
                    "À propos",
                    style: GoogleFonts.nunito(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: adaptiveTextColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    heberg.description ?? "Aucune description disponible pour cet établissement.",
                    style: GoogleFonts.nunito(
                        fontSize: 15,
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                        height: 1.5
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Section Contact harmonisée
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(15),
                      border: isDarkMode ? Border.all(color: Colors.white10) : null,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.phone, color: Colors.green),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                "Contact Direct",
                                style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: adaptiveTextColor)
                            ),
                            Text(heberg.telephone, style: GoogleFonts.nunito(color: adaptiveSubTextColor)),
                          ],
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () => _makePhoneCall(heberg.telephone),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                              "Appeler",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 100),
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
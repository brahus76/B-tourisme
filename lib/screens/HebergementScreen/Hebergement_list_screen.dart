import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/Hebergements.dart';
import '../../services/database_service.dart';
import 'Hebergement_details_screen.dart';

class HebergementListScreen extends StatefulWidget {
  const HebergementListScreen({super.key});

  @override
  State<HebergementListScreen> createState() => _HebergementListScreenState();
}

class _HebergementListScreenState extends State<HebergementListScreen> {
  String searchQuery = "";
  String selectedCity = "Toutes";
  String selectedCategory = "Toutes";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Couleurs adaptatives pour une lisibilité maximale
    final adaptiveTextColor = isDarkMode ? Colors.white : Colors.black87;
    final adaptiveSubTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: StreamBuilder<List<Hebergement>>(
        stream: DatabaseService().getHebergements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          }

          if (snapshot.hasError) return Center(child: Text("Erreur : ${snapshot.error}", style: TextStyle(color: adaptiveTextColor)));

          final allHotels = snapshot.data ?? [];

          List<Hebergement> filteredList = allHotels.where((hotel) {
            final matchesName = hotel.nom.toLowerCase().contains(searchQuery.toLowerCase());
            final matchesCity = selectedCity == "Toutes" || hotel.ville == selectedCity;
            final matchesCategory = selectedCategory == "Toutes" || hotel.categorie == selectedCategory;
            return matchesName && matchesCity && matchesCategory;
          }).toList();

          return NestedScrollView(
            headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  pinned: true,
                  floating: false,
                  backgroundColor: theme.appBarTheme.backgroundColor,
                  elevation: 0,
                  centerTitle: true,
                  title: Text(
                    "Hébergements",
                    style: GoogleFonts.nunito(
                      color: adaptiveTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(180),
                    child: Container(
                      color: theme.scaffoldBackgroundColor,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Column(
                        children: [
                          // BARRE DE RECHERCHE - STYLE HARMONISÉ
                          TextField(
                            style: TextStyle(color: adaptiveTextColor),
                            decoration: InputDecoration(
                              hintText: "Rechercher un hébergement...",
                              hintStyle: TextStyle(color: isDarkMode ? Colors.white60 : Colors.grey),
                              prefixIcon: const Icon(Icons.search, color: Colors.green),
                              filled: true,
                              fillColor: theme.cardColor,
                              contentPadding: const EdgeInsets.symmetric(vertical: 0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: isDarkMode ? BorderSide(color: Colors.grey.shade800) : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: isDarkMode ? BorderSide(color: Colors.grey.shade800) : BorderSide.none,
                              ),
                            ),
                            onChanged: (val) => setState(() => searchQuery = val),
                          ),
                          const SizedBox(height: 12),

                          // DROPDOWNS FILTRES
                          Row(
                            children: [
                              _buildDropdown(theme, isDarkMode, selectedCity,
                                  ["Toutes", "Ouagadougou", "Bobo", "Banfora", "Koudougou"],
                                      (val) => setState(() => selectedCity = val!)),
                              const SizedBox(width: 10),
                              _buildDropdown(theme, isDarkMode, selectedCategory,
                                  ["Toutes", "Hôtel", "Auberge", "Résidence", "Gîte"],
                                      (val) => setState(() => selectedCategory = val!)),
                            ],
                          ),

                          // COMPTEUR DE RÉSULTATS
                          Padding(
                            padding: const EdgeInsets.only(top: 15, bottom: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "${filteredList.length} établissement(s) trouvé(s)",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: adaptiveSubTextColor,
                                  ),
                                ),
                                const Icon(Icons.sort, color: Colors.green, size: 20),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ];
            },
            body: ListView.builder(
              padding: const EdgeInsets.only(top: 10),
              itemCount: filteredList.length,
              itemBuilder: (context, index) => HotelCard(heberg: filteredList[index]),
            ),
          );
        },
      ),
    );
  }

  // WIDGET DROPDOWN (Réutilisable et Propre)
  Widget _buildDropdown(ThemeData theme, bool isDarkMode, String value, List<String> items, Function(String?) onChanged) {
    final textColor = isDarkMode ? Colors.white : Colors.black87;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: isDarkMode ? Border.all(color: Colors.grey.shade800) : Border.all(color: Colors.grey.shade200),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            dropdownColor: theme.cardColor,
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.green),
            style: GoogleFonts.nunito(color: textColor, fontWeight: FontWeight.w600),
            items: items.map((e) => DropdownMenuItem(
                value: e,
                child: Text(e, style: TextStyle(color: textColor)))
            ).toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class HotelCard extends StatelessWidget {
  final Hebergement heberg;
  const HotelCard({super.key, required this.heberg});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HebergementDetailsScreen(heberg: heberg)),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
            color: theme.cardColor, // Changé pour supporter le mode sombre
            borderRadius: const BorderRadius.all(Radius.circular(18)),
            boxShadow: [
              BoxShadow(
                  color: isDarkMode ? Colors.black38 : Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 10,
                  offset: const Offset(0, 4)),
            ]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // IMAGE SECTION
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: Stack(
                children: [
                  Image.network(
                    heberg.photos.isNotEmpty ? heberg.photos[0] : 'https://via.placeholder.com/400x200',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(height: 180, color: Colors.grey),
                  ),
                  Positioned(
                      top: 10,
                      right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.black26,
                        child: IconButton(
                          icon: const Icon(Icons.favorite_border, color: Colors.white, size: 20),
                          onPressed: () {},
                        ),
                      ))
                ],
              ),
            ),

            // DETAILS SECTION
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          heberg.nom,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.nunito(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        "${heberg.prixMax} F",
                        style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.green),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.place, color: Colors.redAccent, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          "${heberg.ville} • ${heberg.adresse}",
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(thickness: 0.5),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(index < 4 ? Icons.star : Icons.star_border, color: Colors.orange, size: 16);
                        }),
                      ),
                      Text(
                        heberg.telephone,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
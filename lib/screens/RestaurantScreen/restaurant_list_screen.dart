import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/Restaurants.dart';
import '../../services/database_service.dart';
import 'Restaurant_details_screen.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  String searchQuery = "";
  String selectedCity = "Toutes";
  String selectedCuisine = "Toutes";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Couleurs adaptatives
    final adaptiveTextColor = isDarkMode ? Colors.white : Colors.black87;
    final adaptiveSubTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: StreamBuilder<List<Restaurant>>(
        stream: DatabaseService().getRestaurants(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }
          if (snapshot.hasError) return Center(child: Text("Erreur : ${snapshot.error}", style: TextStyle(color: adaptiveTextColor)));

          final allRestaurants = snapshot.data ?? [];
          List<Restaurant> filteredList = allRestaurants.where((r) {
            final matchesName = r.nom.toLowerCase().contains(searchQuery.toLowerCase());
            final matchesCity = selectedCity == "Toutes" || r.ville == selectedCity;
            final matchesCuisine = selectedCuisine == "Toutes" || r.cuisine == selectedCuisine;
            return matchesName && matchesCity && matchesCuisine;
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
                    'Gastronomie',
                    style: GoogleFonts.nunito(
                      color: adaptiveTextColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(180),
                    child: Container(
                      color: theme.scaffoldBackgroundColor,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Column(
                        children: [
                          // BARRE DE RECHERCHE - TEXTE BLANC EN SOMBRE
                          TextField(
                            style: TextStyle(color: adaptiveTextColor),
                            decoration: InputDecoration(
                              hintText: "Chercher un restaurant...",
                              hintStyle: TextStyle(color: isDarkMode ? Colors.white60 : Colors.grey),
                              prefixIcon: const Icon(Icons.restaurant_menu, color: Colors.orange),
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

                          // FILTRES DROPDOWN HARMONISÉS
                          Row(
                            children: [
                              _buildDropdown(theme, isDarkMode, selectedCity,
                                  ["Toutes", "Ouagadougou", "Bobo", "Banfora", "Koudougou"],
                                      (val) => setState(() => selectedCity = val!)),
                              const SizedBox(width: 10),
                              _buildDropdown(theme, isDarkMode, selectedCuisine,
                                  ["Toutes", "Africaine", "Européenne", "Fast Food", "Grillade"],
                                      (val) => setState(() => selectedCuisine = val!)),
                            ],
                          ),

                          // COMPTEUR
                          Padding(
                            padding: const EdgeInsets.only(top: 15, bottom: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "${filteredList.length} restaurant${filteredList.length > 1 ? 's' : ''} trouvé(s)",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: adaptiveSubTextColor,
                                  ),
                                ),
                                const Icon(Icons.sort, color: Colors.orange, size: 20),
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
              itemBuilder: (context, index) => RestaurantCard(restau: filteredList[index]),
            ),
          );
        },
      ),
    );
  }

  // WIDGET DROPDOWN (Identique à LieuListScreen)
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
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.orange),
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

class RestaurantCard extends StatelessWidget {
  final Restaurant restau;
  const RestaurantCard({super.key, required this.restau});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => RestaurantDetailScreen(restaurant: restau)
      )),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: isDarkMode ? Colors.black38 : Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: Stack(
                children: [
                  Image.network(
                    restau.photos.isNotEmpty ? restau.photos[0] : 'https://via.placeholder.com/400x200',
                    height: 180, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 180, color: Colors.grey, child: const Icon(Icons.broken_image),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        restau.cuisine,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      restau.nom,
                      style: GoogleFonts.nunito(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      )
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.place, color: Colors.redAccent, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          "${restau.ville} • ${restau.adresse}",
                          style: GoogleFonts.nunito(
                            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Colors.orange, size: 16),
                      const SizedBox(width: 5),
                      Text(
                        restau.horaires ?? "Horaires non spécifiés",
                        style: TextStyle(
                          color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
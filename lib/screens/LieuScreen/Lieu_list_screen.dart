import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/lieu.dart';
import '../../services/database_service.dart';
import 'Lieu_details_screen.dart';

class LieuListScreen extends StatefulWidget {
  const LieuListScreen({super.key});

  @override
  State<LieuListScreen> createState() => _LieuListScreenState();
}

class _LieuListScreenState extends State<LieuListScreen> {
  String searchQuery = "";
  String selectedCity = "Toutes";
  String selectedCategory = "Toutes";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Couleur de texte adaptative (Blanc en sombre, Noir en clair)
    final adaptiveTextColor = isDarkMode ? Colors.white : Colors.black87;
    final adaptiveSubTextColor = isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: StreamBuilder<List<Lieu>>(
        stream: DatabaseService().getLieux(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.blue));
          }
          if (snapshot.hasError) return Center(child: Text("Erreur : ${snapshot.error}", style: TextStyle(color: adaptiveTextColor)));

          final allLieux = snapshot.data ?? [];
          List<Lieu> filteredList = allLieux.where((l) {
            final matchesName = l.nom.toLowerCase().contains(searchQuery.toLowerCase());
            final matchesCity = selectedCity == "Toutes" || l.ville == selectedCity;
            final matchesCategory = selectedCategory == "Toutes" || l.categorie == selectedCategory;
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
                    'Sites Touristiques',
                    style: GoogleFonts.nunito(
                      color: adaptiveTextColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(180), // Ajusté pour les filtres
                    child: Container(
                      color: theme.scaffoldBackgroundColor,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: Column(
                        children: [
                          // BARRE DE RECHERCHE - TEXTE BLANC EN SOMBRE
                          TextField(
                            style: TextStyle(color: adaptiveTextColor),
                            decoration: InputDecoration(
                              hintText: "Où voulez-vous aller ?",
                              hintStyle: TextStyle(color: isDarkMode ? Colors.white60 : Colors.grey),
                              prefixIcon: const Icon(Icons.explore_outlined, color: Colors.blue),
                              filled: true,
                              fillColor: theme.cardColor,
                              contentPadding: const EdgeInsets.symmetric(vertical: 0),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: isDarkMode
                                    ? BorderSide(color: Colors.grey.shade800)
                                    : BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(15),
                                borderSide: isDarkMode ? BorderSide(color: Colors.grey.shade800) : BorderSide.none,
                              ),
                            ),
                            onChanged: (val) => setState(() => searchQuery = val),
                          ),
                          const SizedBox(height: 12),

                          // FILTRES DROPDOWN - MISE EN FORME IDENTIQUE
                          Row(
                            children: [
                              _buildDropdown(theme, isDarkMode, selectedCity,
                                  ["Toutes", "Ouagadougou", "Bobo", "Banfora", "Ziniaré"],
                                      (val) => setState(() => selectedCity = val!)),
                              const SizedBox(width: 10),
                              _buildDropdown(theme, isDarkMode, selectedCategory,
                                  ["Toutes", "Nature", "Culture", "Monument", "Loisir"],
                                      (val) => setState(() => selectedCategory = val!)),
                            ],
                          ),

                          // COMPTEUR DE LIEUX
                          Padding(
                            padding: const EdgeInsets.only(top: 15, bottom: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "${filteredList.length} lieux trouvés",
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: adaptiveSubTextColor,
                                  ),
                                ),
                                const Icon(Icons.filter_list, color: Colors.blue, size: 20),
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
              itemBuilder: (context, index) => LieuCard(lieu: filteredList[index]),
            ),
          );
        },
      ),
    );
  }

  // WIDGET DROPDOWN HARMONISÉ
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
            dropdownColor: theme.cardColor, // Fond du menu en sombre
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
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

class LieuCard extends StatelessWidget {
  final Lieu lieu;
  const LieuCard({super.key, required this.lieu});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => LieuDetailScreen(lieu: lieu)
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
            // IMAGE
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              child: Stack(
                children: [
                  Image.network(
                    lieu.photos.isNotEmpty ? lieu.photos[0] : 'https://via.placeholder.com/400x200',
                    height: 180, width: double.infinity, fit: BoxFit.cover,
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
                    ),
                  ),
                ],
              ),
            ),
            // INFOS
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      lieu.nom,
                      style: GoogleFonts.nunito(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      )
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.redAccent, size: 16),
                      const SizedBox(width: 5),
                      Text(
                          lieu.ville,
                          style: GoogleFonts.nunito(
                            color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          )
                      ),
                      const Spacer(),
                      // BADGE CATÉGORIE
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          lieu.categorie,
                          style: const TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold),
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
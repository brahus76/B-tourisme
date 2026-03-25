import 'package:bftourisme/services/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Paramètres", style: GoogleFonts.nunito(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // SECTION PERSONNALISATION
          _buildSectionTitle("Apparence"),
          ListTile(
            leading: const Icon(Icons.font_download_outlined),
            title: const Text("Changer la police"),
            subtitle: const Text("Actuellement : Nunito"),
            onTap: () {
              // Logique pour changer la police
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text("Mode Sombre"),
            value: Provider.of<ThemeProvider>(context).themeMode == ThemeMode.dark,
            onChanged: (val) {
              // On appelle la fonction du provider
              Provider.of<ThemeProvider>(context, listen: false).toggleTheme(val);
            },
          ),

          const Divider(height: 40),

          // SECTION À PROPOS
          _buildSectionTitle("À propos de B-Tourisme"),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text("Version de l'application"),
            subtitle: Text("1.0.0 (Bêta L3)"),
          ),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text("Développeur"),
            subtitle: Text("Ibrahim Drabo - Université Thomas Sankara"),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text("Licence & Références"),
            onTap: () {
              _showReferencesDialog(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: GoogleFonts.nunito(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.green[700],
        ),
      ),
    );
  }

  void _showReferencesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Références"),
        content: const Text(
          "Cette application utilise Flutter, Firebase Firestore pour la base de données, "
              "et les icônes Material Design. Projet réalisé dans le cadre de la Licence 3 "
              "Systèmes d'Information.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Fermer")),
        ],
      ),
    );
  }

}

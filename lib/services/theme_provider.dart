import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  String _fontFamily = 'Nunito';

  ThemeMode get themeMode => _themeMode;
  String get fontFamily => _fontFamily;

  // Changer le mode sombre/clair
  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // Informe toute l'app du changement
  }

  // Changer la police (Exemple: passage de Nunito à Roboto)
  void changeFont(String font) {
    _fontFamily = font;
    notifyListeners();
  }

  // Générateur de thème dynamique
  ThemeData getTheme(bool isDark) {
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primarySwatch: Colors.green,
      textTheme: GoogleFonts.getTextTheme(_fontFamily),
      scaffoldBackgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
      ),
    );
  }
}
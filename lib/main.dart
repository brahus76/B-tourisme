import 'package:bftourisme/services/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart'; // Nécessaire
import 'package:google_fonts/google_fonts.dart';

// Tes imports d'écrans
import 'package:bftourisme/screens/HebergementScreen/Hebergement_list_screen.dart';
import 'package:bftourisme/screens/LieuScreen/Lieu_list_screen.dart';
import 'package:bftourisme/screens/RestaurantScreen/restaurant_list_screen.dart';
import 'package:bftourisme/services/setting.dart';

void main() async {
  // 1. Indispensable pour l'async
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 2. Initialisation Firebase
    await Firebase.initializeApp();
  } catch (e) {
    print("Erreur Firebase: $e");
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // On récupère les réglages (thème et police) via le Provider
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BF Tourisme',
      // Utilisation dynamique du thème défini dans le Provider
      theme: themeProvider.getTheme(false),
      darkTheme: themeProvider.getTheme(true),
      themeMode: themeProvider.themeMode,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HebergementListScreen(),
    const RestaurantListScreen(),
    const LieuListScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.hotel), label: 'Hôtels'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: 'Restos'),
          BottomNavigationBarItem(icon: Icon(Icons.landscape), label: 'Lieux'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Réglages'),
        ],
      ),
    );
  }
}
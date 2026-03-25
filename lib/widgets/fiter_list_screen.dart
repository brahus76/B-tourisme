import 'package:flutter/material.dart';

class FilterListScreen<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final List<String> categories;
  final List<String> villes;
  final String Function(T) getNom;
  final String Function(T) getVille;
  final String Function(T) getCat;
  final Widget Function(T) buildCard;

  const FilterListScreen({
    super.key, required this.title, required this.items,
    required this.categories, required this.villes,
    required this.getNom, required this.getVille, required this.getCat,
    required this.buildCard,
  });

  @override
  State<FilterListScreen<T>> createState() => _FilterListScreenState<T>();
}

class _FilterListScreenState<T> extends State<FilterListScreen<T>> {
  String _search = '';
  String? _selectedCity;
  String? _selectedCat;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items.where((item) {
      final matchesSearch = widget.getNom(item).toLowerCase().contains(_search.toLowerCase());
      final matchesCity = _selectedCity == null || widget.getVille(item) == _selectedCity;
      final matchesCat = _selectedCat == null || widget.getCat(item) == _selectedCat;
      return matchesSearch && matchesCity && matchesCat;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: TextField(
                decoration: const InputDecoration(hintText: "Rechercher...", prefixIcon: Icon(Icons.search), filled: true, fillColor: Colors.white),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _buildFilterChip("Toutes les villes", _selectedCity, (v) => setState(() => _selectedCity = v), widget.villes),
                _buildFilterChip("Toutes les catégories", _selectedCat, (v) => setState(() => _selectedCat = v), widget.categories),
              ]),
            )
          ]),
        ),
      ),
      body: ListView.builder(
        itemCount: filtered.length,
        itemBuilder: (context, i) => widget.buildCard(filtered[i]),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? selected, Function(String?) onSelected, List<String> options) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: DropdownButton<String>(
        hint: Text(selected ?? label),
        items: [DropdownMenuItem<String>(value: null, child: Text(label)), ...options.map((o) => DropdownMenuItem(value: o, child: Text(o)))],
        onChanged: onSelected,
      ),
    );
  }
}
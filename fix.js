const fs = require('fs');
const path = 'lib/main.dart';
let content = fs.readFileSync(path, 'utf8');

// Corriger la fonction _filterSearch - ajouter l'accolade fermante
const oldPattern = `  void _filterSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredModeles = _allModeles;
      } else {
        _filteredModeles = _allModeles
            .where((item) => (item['nom_modele'] as String).toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }`;

const newPattern = `  void _filterSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredModeles = _allModeles;
      } else {
        _filteredModeles = _allModeles
            .where((item) => (item['nom_modele'] as String).toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }`;

if (content.includes(oldPattern)) {
  content = content.replace(oldPattern, newPattern);
  fs.writeFileSync(path, content, 'utf8');
  console.log('✓ Fixed _filterSearch function');
} else {
  console.log('✗ Pattern not found');
}

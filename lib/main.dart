import 'dart:convert';
import 'package:flutter/material.dart';
// Choix automatique de l'URL du backend suivant la plateforme
import 'src/server_url.dart';
// Package HTTP pour la communication avec le serveur Node.js
import 'package:http/http.dart' as http;

void main() => runApp(const AssetFixApp());

//  ═══════════════════════════════════════════════
//  CONFIGURATION DE L'URL SERVEUR
//  ═══════════════════════════════════════════════
final kServerUrl = getServerUrl();

//  ═══════════════════════════════════════════════
//  COULEURS
//  ═══════════════════════════════════════════════
const kPrimary = Color(0xFF1A3A6B);
const kAccent  = Color(0xFF2563EB);
const kFond    = Color(0xFFF0F4FA);
const kBlanc   = Colors.white;
const kVert    = Color(0xFF22C55E);
const kOrange  = Color(0xFFF97316);
const kRouge   = Color(0xFFEF4444);
const kRougeD  = Color(0xFFC0392B);

//  ═══════════════════════════════════════════════
//  APP ROOT
//  ═══════════════════════════════════════════════
class AssetFixApp extends StatelessWidget {
  const AssetFixApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Asset Fix Manager',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: 'Roboto',
          scaffoldBackgroundColor: kFond,
          appBarTheme: const AppBarTheme(
            backgroundColor: kPrimary,
            foregroundColor: kBlanc,
            elevation: 0,
            titleTextStyle: TextStyle(
              color: kBlanc,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/type': (_) => const TypeEquipScreen(),
          '/nom': (_) => const NomEquipScreen(),
          '/modele': (_) => const ModeleScreen(),
          '/symptomes': (_) => const SymptomsScreen(),
          '/solutions': (_) => const SolutionsScreen(),
          '/solution-detail': (_) => const DetailSolScreen(),
          '/gemini': (_) => const GeminiScreen(),
          '/creer-ticket': (_) => const CreerTicketScreen(),
          '/confirmation': (_) => const ConfirmationScreen(),
          '/tickets': (_) => const ListeTicketsScreen(),
          '/detail-ticket': (_) => const DetailTicketScreen(),
          '/modifier': (_) => const ModifierTicketScreen(),
          '/profil': (_) => const ProfilScreen(),
        },
      );
}

//  ═══════════════════════════════════════════════
//  WIDGETS RÉUTILISABLES
//  ═══════════════════════════════════════════════
class AppTextField extends StatelessWidget {
  final String label;
  final bool obscure;
  final int maxLines;
  final TextEditingController? controller;
  final bool readOnly;

  const AppTextField({
    super.key,
    required this.label,
    this.obscure = false,
    this.maxLines = 1,
    this.controller,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start, // CORRECTION : Ajout des deux-points ':' manquants
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: kPrimary,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: obscure,
            maxLines: maxLines,
            readOnly: readOnly,
            style: const TextStyle(fontSize: 14, color: kPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: kBlanc,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: kAccent.withOpacity(0.4), width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: kAccent.withOpacity(0.4), width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: kAccent, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      );
}

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final double radius;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = kAccent,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: kBlanc,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      );
}

class AppSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  const AppSearchBar({super.key, this.controller, this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: kBlanc,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kAccent.withOpacity(0.35), width: 1.5),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: const InputDecoration(
            hintText: 'Rechercher',
            hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
            prefixIcon: Icon(Icons.search, color: kAccent, size: 20),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      );
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, required this.currentIndex});

  static const _items = [
    {'icon': Icons.auto_fix_high,       'label': 'IA',       'route': '/gemini'},
    {'icon': Icons.build,               'label': 'Dépanner', 'route': '/symptomes'},
    {'icon': Icons.home,                'label': 'Accueil',  'route': '/type'},
    {'icon': Icons.confirmation_number, 'label': 'Ticket',   'route': '/tickets'},
    {'icon': Icons.person,              'label': 'PROFIL',   'route': '/profil'},
  ];

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: kBlanc,
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final sel = i == currentIndex;
              final color = i == 4 ? const Color(0xFFFFC107) : (sel ? kAccent : Colors.grey);
              return InkWell(
                onTap: () => Navigator.pushNamed(context, _items[i]['route'] as String),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_items[i]['icon'] as IconData, color: color, size: 22),
                      Text(
                        _items[i]['label'] as String,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      );
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: 7,
              height: 7,
              decoration: const BoxDecoration(color: kAccent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 13, color: kPrimary, height: 1.5),
              ),
            ),
          ],
        ),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 1 : CONNEXION
//  ═══════════════════════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _loading = false;
  String _errorMessage = '';

  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Veuillez remplir tous les champs.');
      return;
    }

    setState(() {
      _loading = true;
      _errorMessage = '';
    });

    try {
      final response = await http.post(
        Uri.parse('$kServerUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/type', (_) => false);
        }
      } else {
        String msg = 'Identifiants incorrects.';
        try {
          final body = jsonDecode(response.body);
          msg = body['message'] ?? msg;
        } catch (_) {}
        setState(() => _errorMessage = msg);
      }
    } on http.ClientException catch (e) {
      setState(() => _errorMessage = 'Impossible de joindre le serveur. ($e)');
    } catch (e) {
      setState(() => _errorMessage = 'Erreur : $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: kFond,
        body: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                color: kPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: const Text(
                  'Connexion',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kBlanc, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'logo.png',
                        width: 120,
                        height: 120,
                        errorBuilder: (_, __, ___) => Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: kPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(color: kAccent, width: 3),
                          ),
                          child: const Icon(Icons.shield, size: 64, color: kBlanc),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'ASSET FIX',
                        style: TextStyle(color: kPrimary, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 3),
                      ),
                      const Text(
                        'ASSET FIX MANAGER',
                        style: TextStyle(color: kAccent, fontSize: 11, letterSpacing: 2),
                      ),
                      const SizedBox(height: 28),
                      AppTextField(label: 'Email', controller: _emailCtrl),
                      AppTextField(label: 'Mot de passe', obscure: true, controller: _passCtrl),
                      if (_errorMessage.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: kRouge.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: kRouge.withOpacity(0.4)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline, color: kRouge, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_errorMessage, style: const TextStyle(color: kRouge, fontSize: 13)),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _loading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kAccent,
                            foregroundColor: kBlanc,
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: kBlanc, strokeWidth: 2.5),
                                )
                              : const Text('Connexion', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Mot de passe oublié?',
                          style: TextStyle(color: kAccent, decoration: TextDecoration.underline, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 2 — TYPE D'ÉQUIPEMENT
//  ═══════════════════════════════════════════════
class TypeEquipScreen extends StatefulWidget {
  const TypeEquipScreen({super.key});

  @override
  State<TypeEquipScreen> createState() => _TypeEquipScreenState();
}

class _TypeEquipScreenState extends State<TypeEquipScreen> {
  List<dynamic> _typesList = [];
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadTypesFromAPI();
  }

  Future<void> _loadTypesFromAPI() async {
    try {
      final response = await http.get(Uri.parse('$kServerUrl/api/types-equipement'));
      if (response.statusCode == 200) {
        setState(() {
          _typesList = jsonDecode(response.body);
          _isLoading = false;
          _errorMsg = null;
        });
      } else {
        setState(() {
          _errorMsg = "Erreur backend (${response.statusCode})";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = "Impossible de contacter le serveur backend.";
        _isLoading = false;
      });
    }
  }

  IconData _assignIcon(String typeName) {
    final lower = typeName.toLowerCase();
    if (lower.contains('informatique') || lower.contains('ordinateur') || lower.contains('serveur')) return Icons.computer;
    if (lower.contains('mecanique') || lower.contains('moteur') || lower.contains('vehicule')) return Icons.directions_car;
    if (lower.contains('reseau') || lower.contains('wifi')) return Icons.wifi;
    if (lower.contains('electricite') || lower.contains('courant')) return Icons.bolt;
    if (lower.contains('clim') || lower.contains('froid')) return Icons.ac_unit;
    if (lower.contains('securite') || lower.contains('camera')) return Icons.security;
    return Icons.build;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text("Type d'équipement"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pushNamed(context, '/login'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() => _isLoading = true);
                _loadTypesFromAPI();
              },
            )
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: kAccent))
            : _errorMsg != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(_errorMsg!, textAlign: TextAlign.center, style: const TextStyle(color: kRouge, fontWeight: FontWeight.bold)),
                    ),
                  )
                : _typesList.isEmpty
                    ? const Center(child: Text("Aucun type d'équipement enregistré en BDD."))
                    : Padding(
                        padding: const EdgeInsets.all(16),
                        child: GridView.count(
                          crossAxisCount: 3,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          children: _typesList.map((type) {
                            return _CatCard(
                              label: type['nom_type'] as String,
                              icon: _assignIcon(type['nom_type'] as String),
                              onTap: () {
                                Navigator.pushNamed(context, '/nom', arguments: {'id': type['id'], 'nom_type': type['nom_type']});
                              },
                            );
                          }).toList(),
                        ),
                      ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      );
}

class _CatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _CatCard({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: kBlanc,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kAccent.withOpacity(0.25)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: kPrimary),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kPrimary),
              ),
            ],
          ),
        ),
      );
}

//  ═══════════════════════════════════════════════
//  FILTRAGE AUTOMATIQUE — ÉCRAN 3 : NOM DE L'ÉQUIPEMENT
//  ═══════════════════════════════════════════════
class NomEquipScreen extends StatefulWidget {
  const NomEquipScreen({super.key});

  @override
  State<NomEquipScreen> createState() => _NomEquipScreenState();
}

class _NomEquipScreenState extends State<NomEquipScreen> {
  final _searchCtrl = TextEditingController();
  
  List<dynamic> _allEquipements = [];
  List<dynamic> _filteredEquipements = [];
  bool _isLoading = true;
  String? _errorMsg;
  int? _typeId;
  String _typeName = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _typeId == null) {
      _typeId = args['id'] as int?;
      _typeName = args['nom_type'] as String? ?? "";
      _loadEquipementsBDD();
    }
  }

  Future<void> _loadEquipementsBDD() async {
    if (_typeId == null) return;
    try {
      final response = await http.get(Uri.parse('$kServerUrl/api/equipements/filtres?type_id=$_typeId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _allEquipements = data;
          _filteredEquipements = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMsg = "Erreur de chargement (${response.statusCode})";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = "Erreur de connexion au serveur.";
        _isLoading = false;
      });
    }
  }

  void _filterSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredEquipements = _allEquipements;
      } else {
        _filteredEquipements = _allEquipements
            .where((item) =>
                (item['nom_equipement'] as String).toLowerCase().contains(query.toLowerCase()) ||
                (item['localisation'] as String).toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_typeName.isNotEmpty ? "Équipements : $_typeName" : "Nom de l'équipement")),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              AppSearchBar(
                controller: _searchCtrl,
                onChanged: _filterSearch,
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: kAccent))
                    : _errorMsg != null
                        ? Center(child: Text(_errorMsg!, style: const TextStyle(color: kRouge)))
                        : _filteredEquipements.isEmpty
                            ? const Center(child: Text("Aucun équipement disponible pour cette catégorie"))
                            : ListView.separated(
                                itemCount: _filteredEquipements.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (ctx, i) => _ListCard(
                                  title: _filteredEquipements[i]['nom_equipement'] as String,
                                  sub: _filteredEquipements[i]['localisation'] as String? ?? 'Pas de localisation',
                                  onTap: () => Navigator.pushNamed(
                                    ctx, 
                                    '/modele', 
                                    arguments: {
                                      'code_infrastructure': _filteredEquipements[i]['code_unique'],
                                      'nom_equipement': _filteredEquipements[i]['nom_equipement']
                                    }
                                  ),
                                ),
                              ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      );
}

class _ListCard extends StatelessWidget {
  final String title, sub;
  final VoidCallback onTap;
  const _ListCard({required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kBlanc,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kAccent.withOpacity(0.25)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 13)),
              const SizedBox(height: 3),
              Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      );
}

//  ═══════════════════════════════════════════════
//  FILTRAGE AUTOMATIQUE — ÉCRAN 4 : MODÈLE PRÉCIS
//  ═══════════════════════════════════════════════
class ModeleScreen extends StatefulWidget {
  const ModeleScreen({super.key});

  @override
  State<ModeleScreen> createState() => _ModeleScreenState();
}

class _ModeleScreenState extends State<ModeleScreen> {
  final _searchCtrl = TextEditingController();

  List<dynamic> _allModeles = [];
  List<dynamic> _filteredModeles = [];
  bool _isLoading = true;
  String? _errorMsg;
  String? _codeInfrastructure;
  String _equipementName = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _codeInfrastructure == null) {
      _codeInfrastructure = args['code_infrastructure'] as String?;
      _equipementName = args['nom_equipement'] as String? ?? "";
      _loadModelesBDD();
    }
  }

  Future<void> _loadModelesBDD() async {
    if (_codeInfrastructure == null) return;
    try {
      final response = await http.get(Uri.parse('$kServerUrl/api/modeles/filtres?code_infrastructure=$_codeInfrastructure'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _allModeles = data;
          _filteredModeles = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMsg = "Erreur de chargement (${response.statusCode})";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMsg = "Erreur de connexion au serveur.";
        _isLoading = false;
      });
    }
  }

  void _filterSearch(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredModeles = _allModeles;
      } else {
        _filteredModeles = _allModeles
            .where((item) =>
                (item['nom_modele'] as String).toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(_equipementName.isNotEmpty ? "Modèles : $_equipementName" : 'Modèle précis')),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              AppSearchBar(
                controller: _searchCtrl,
                onChanged: _filterSearch,
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: kAccent))
                    : _errorMsg != null
                        ? Center(child: Text(_errorMsg!, style: const TextStyle(color: kRouge)))
                        : _filteredModeles.isEmpty
                            ? const Center(child: Text("Aucun modèle trouvé pour cet équipement"))
                            : ListView.separated(
                                itemCount: _filteredModeles.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (ctx, i) => _ListCard(
                                  title: _filteredModeles[i]['nom_modele'] as String,
                                  sub: "N° Série: ${_filteredModeles[i]['numero_serie'] ?? 'Inconnu'}",
                                  onTap: () => Navigator.pushNamed(
                                    ctx, 
                                    '/symptomes',
                                    arguments: {
                                      'code_infrastructure': _codeInfrastructure,
                                      'nom_equipement': _equipementName,
                                      'nom_modele': _filteredModeles[i]['nom_modele']
                                    }
                                  ),
                                ),
                              ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 5 — SYMPTÔMES
//  ═══════════════════════════════════════════════
class SymptomsScreen extends StatefulWidget {
  const SymptomsScreen({super.key});

  @override
  State<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends State<SymptomsScreen> {
  final List<Map<String, dynamic>> _syms = [
    {'l': 'Bruit anormal', 'v': false},
    {'l': "Ne s'allume pas", 'v': false},
    {'l': 'Performance réduite', 'v': false},
    {'l': 'Surchauffe', 'v': false},
    {'l': "Code d'erreur affiché", 'v': false},
    {'l': 'Fuite', 'v': false},
    {'l': 'Vibration excessive', 'v': false},
  ];

  String? _codeInfrastructure;
  String _equipementName = "";
  String _modeleName = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _codeInfrastructure = args['code_infrastructure'] as String?;
      _equipementName = args['nom_equipement'] as String? ?? "";
      _modeleName = args['nom_modele'] as String? ?? "";
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Symptômes')),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                children: _syms.asMap().entries.map((e) {
                  final i = e.key;
                  final s = e.value;
                  return CheckboxListTile(
                    value: s['v'] as bool,
                    onChanged: (v) => setState(() => _syms[i]['v'] = v!),
                    title: Text(s['l'] as String, style: const TextStyle(fontSize: 14, color: kPrimary)),
                    activeColor: kAccent,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  AppButton(
                    label: 'Continuer',
                    radius: 30,
                    onPressed: () => Navigator.pushNamed(context, '/solutions'),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: 'CREER TICKET DE PANNE',
                    color: kPrimary,
                    onPressed: () => Navigator.pushNamed(
                      context, 
                      '/creer-ticket',
                      arguments: {
                        'code_infrastructure': _codeInfrastructure,
                        'nom_equipement': _equipementName,
                        'nom_modele': _modeleName,
                        'symptomes': _syms.where((s) => s['v'] == true).map((s) => s['l'] as String).join(', ')
                      }
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 6 — SOLUTIONS PROPOSÉES
//  ═══════════════════════════════════════════════
class SolutionsScreen extends StatelessWidget {
  const SolutionsScreen({super.key});

  static const List<Map<String, dynamic>> _solutions = [
    {
      'si': "Ne s'allume pas",
      'solution': "Vider l'électricité statique",
      'alors': [
        "Vérifier l'alimentation électrique et les fusibles",
        "Effectuer un redémarrage forcé (maintenir bouton power 10s)",
        "Vider l'électricité statique (débrancher batterie 30s)",
        "Vérifier les connexions du câble d'alimentation",
      ],
    },
    {
      'si': 'Surchauffe',
      'solution': 'Nettoyer les grilles de ventilation',
      'alors': [
        'Nettoyer les grilles de ventilation avec air comprimé',
        'Vérifier le ventilateur interne',
        'Appliquer une nouvelle pâte thermique',
        'Réduire la charge de travail',
      ],
    },
    {
      'si': 'Bruit anormal',
      'solution': 'Identifier la source du bruit',
      'alors': [
        'Identifier la source du bruit (ventilateur, disque dur)',
        'Vérifier les vis de fixation',
        'Lubrifier les pièces mécaniques',
        'Remplacer le composant défectueux si nécessaire',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Solutions proposées')),
        body: ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: _solutions.length,
          itemBuilder: (ctx, i) => _SolutionCard(
            data: _solutions[i],
            onTap: () => Navigator.pushNamed(ctx, '/solution-detail', arguments: _solutions[i]['solution'] as String),
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      );
}

class _SolutionCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onTap;
  const _SolutionCard({required this.data, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: kBlanc,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kAccent.withOpacity(0.25)),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  color: kPrimary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: const Column(
                  children: [
                    Text('SI - ALORS', textAlign: TextAlign.center, style: TextStyle(color: kBlanc, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
                    Text('Réglage Automatique', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SI', style: TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 13)),
                        SizedBox(height: 20),
                        Text('ALORS', style: TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Symptômes = ${data['si']}', style: const TextStyle(color: kPrimary, fontSize: 13)),
                          const SizedBox(height: 10),
                          ...(data['alors'] as List<String>).map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('• ', style: TextStyle(color: kPrimary, fontWeight: FontWeight.bold)),
                                    Expanded(child: Text(a, style: const TextStyle(color: kPrimary, fontSize: 12))),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 7 — DÉTAIL DE LA SOLUTION
//  ═══════════════════════════════════════════════
class DetailSolScreen extends StatelessWidget {
  const DetailSolScreen({super.key});

  static const Map<String, List<String>> _details = {
    "Vider l'électricité statique": [
      "Débranchez toute source d'énergie (batterie et chargeur)",
      "Maintenez le bouton d'allumage enfoncé pendant 60 secondes pour vider le condensateur",
      "Attendez 2 minutes avant de rebrancher",
      "Rebranchez uniquement le câble secteur (sans batterie) et tentez de démarrer",
      "Si l'appareil démarre, éteignez-le et rebranchez la batterie",
    ],
    'Nettoyer les grilles de ventilation': [
      "Éteignez complètement l'appareil",
      "Utilisez une bombe à air comprimé à 20 cm des grilles",
      "Soufflez par intervalles de 3 secondes",
      "Nettoyez l'extérieur avec un chiffon antistatique",
      "Vérifiez que toutes les grilles sont dégagées avant de rallumer",
    ],
    'Identifier la source du bruit': [
      "Allumez l'appareil et écoutez attentivement",
      "Approchez doucement votre main du ventilateur sans toucher",
      "Vérifiez si le bruit vient du disque dur (cliquetis = remplacement urgent)",
      "Vérifiez les vis de fixation du boîtier",
      "Testez en retirant temporairement les composants non essentiels",
    ],
  };

  @override
  Widget build(BuildContext context) {
    final solution = ModalRoute.of(context)!.settings.arguments as String;
    final etapes = _details[solution] ?? ["Aucun détail disponible pour cette solution."];
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la solution')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: kBlanc,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kAccent.withOpacity(0.5)),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Text(
                solution,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kPrimary, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: etapes.map((e) => _Bullet(e)).toList(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 8 — ASSISTANT GEMINI
//  ═══════════════════════════════════════════════
class GeminiScreen extends StatefulWidget {
  const GeminiScreen({super.key});

  @override
  State<GeminiScreen> createState() => _GeminiScreenState();
}

class _GeminiScreenState extends State<GeminiScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, String>> _msgs = [];
  bool _loading = false;

  static const _reps = [
    "Sur la base des symptômes décrits, vérifiez d'abord l'alimentation électrique et effectuez un redémarrage forcé.",
    "Ce type de problème est souvent lié à la surchauffe. Nettoyez les ventilateurs et vérifiez la pâte thermique.",
    "Je recommande un diagnostic complet du circuit d'alimentation. Consultez un technicien si le problème persiste.",
    "Vérifiez les connexions internes et l'état du câble d'alimentation. Un remplacement peut être nécessaire.",
  ];

  Future<void> _send() async {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;

    setState(() {
      _msgs.add({'r': 'user', 't': t});
      _ctrl.clear();
      _loading = true;
    });
    _scrollBas();
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _msgs.add({'r': 'gem', 't': _reps[_msgs.length % _reps.length]});
      _loading = false;
    });
    _scrollBas();
  }

  void _scrollBas() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        }
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Assistant Intelligent Gemini', style: TextStyle(fontSize: 15))),
        body: Column(
          children: [
            Expanded(
              child: _msgs.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Recherche de solution\navec Gemini', textAlign: TextAlign.center, style: TextStyle(color: kPrimary, fontSize: 20, fontWeight: FontWeight.bold, height: 1.4)),
                          const SizedBox(height: 28),
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(color: kAccent.withOpacity(0.12), shape: BoxShape.circle),
                            child: const Icon(Icons.psychology, size: 54, color: kAccent),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(14),
                      itemCount: _msgs.length + (_loading ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i == _msgs.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Row(children: [CircularProgressIndicator(strokeWidth: 2, color: kAccent), SizedBox(width: 12), Text('Gemini réfléchit...', style: TextStyle(color: Colors.grey))]),
                          );
                        }
                        final m = _msgs[i];
                        final isU = m['r'] == 'user';
                        return Align(
                          alignment: isU ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            decoration: BoxDecoration(
                              color: isU ? kAccent : kBlanc,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(12),
                                topRight: const Radius.circular(12),
                                bottomLeft: Radius.circular(isU ? 12 : 0),
                                bottomRight: Radius.circular(isU ? 0 : 12),
                              ),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
                            ),
                            child: Text(m['t']!, style: TextStyle(color: isU ? kBlanc : kPrimary, fontSize: 13, height: 1.4)),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              color: kBlanc,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.add, color: kAccent), onPressed: () {}),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: InputDecoration(
                        hintText: 'Demander à Gemini',
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                        filled: true,
                        fillColor: kFond,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('Rapide', style: TextStyle(color: Colors.grey, fontSize: 11)),
                  IconButton(icon: const Icon(Icons.mic, color: kAccent), onPressed: () {}),
                  InkWell(
                    onTap: _send,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(color: kAccent, shape: BoxShape.circle),
                      child: const Icon(Icons.send, color: kBlanc, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: AppButton(
                label: 'Créer un ticket',
                onPressed: () => Navigator.pushNamed(context, '/creer-ticket'),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRAN 9 : CRÉER TICKET
//  ═══════════════════════════════════════════════
class CreerTicketScreen extends StatefulWidget {
  const CreerTicketScreen({super.key});

  @override
  State<CreerTicketScreen> createState() => _CreerTicketScreenState();
}

class _CreerTicketScreenState extends State<CreerTicketScreen> {
  final _equipCtrl = TextEditingController();
  final _symptomeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  
  String? _codeInfrastructure;
  bool _isSending = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _codeInfrastructure == null) {
      _codeInfrastructure = args['code_infrastructure'] as String?;
      final nomEquip = args['nom_equipement'] as String? ?? "";
      final nomModele = args['nom_modele'] as String? ?? "";
      
      _equipCtrl.text = nomModele.isNotEmpty ? "$nomEquip ($nomModele)" : nomEquip;
      _symptomeCtrl.text = args['symptomes'] as String? ?? "";
    }
  }

  Future<void> _soumettreTicket() async {
    if (_codeInfrastructure == null || _symptomeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur : L\'équipement et le symptôme sont obligatoires.')),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      final response = await http.post(
        Uri.parse('$kServerUrl/api/tickets'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'code_infrastructure': _codeInfrastructure,
          'symptome': _symptomeCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
        }),
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/confirmation');
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Échec de l\'envoi du ticket : Code ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur réseau lors de l\'envoi : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  void dispose() {
    _equipCtrl.dispose();
    _symptomeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Créer un Ticket')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(label: 'Équipement rattaché', controller: _equipCtrl, readOnly: true),
              AppTextField(label: 'Symptôme de la panne', controller: _symptomeCtrl),
              AppTextField(label: 'Description / Précisions complémentaires', maxLines: 4, controller: _descCtrl),
              const SizedBox(height: 16),
              _isSending
                  ? const Center(child: CircularProgressIndicator(color: kAccent))
                  : AppButton(
                      label: 'Envoyer le ticket à l\'opérateur',
                      onPressed: _soumettreTicket,
                    ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
}

//  ═══════════════════════════════════════════════
//  ÉCRANS SECONDAIRES DYNAMIQUES
//  ═══════════════════════════════════════════════
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: kVert, size: 80),
                const SizedBox(height: 16),
                const Text('Ticket transmis avec succès !', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimary)),
                const SizedBox(height: 8),
                const Text('L\'opérateur a reçu votre alerte sur son dashboard.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 24),
                AppButton(label: 'Voir mes tickets', onPressed: () => Navigator.pushReplacementNamed(context, '/tickets')),
              ],
            ),
          ),
        ),
      );
}

// Changement en StatefulWidget pour charger en continu depuis le Backend
class ListeTicketsScreen extends StatefulWidget {
  const ListeTicketsScreen({super.key});

  @override
  State<ListeTicketsScreen> createState() => _ListeTicketsScreenState();
}

class _ListeTicketsScreenState extends State<ListeTicketsScreen> {
  List<dynamic> _tickets = [];
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _fetchTickets();
  }

  Future<void> _fetchTickets() async {
    try {
      final response = await http.get(Uri.parse('$kServerUrl/api/tickets'));
      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _tickets = jsonDecode(response.body);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _errorMsg = "Erreur serveur (${response.statusCode})";
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = "Erreur de chargement des tickets.";
          _isLoading = false;
        });
      }
    }
  }

  Color _getStatusColor(String? status) {
    final s = (status ?? '').toLowerCase();
    if (s.contains('ouvert')) return kRouge;
    if (s.contains('cours')) return kOrange;
    if (s.contains('resolu') || s.contains('traite')) return kVert;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Liste des Tickets'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() => _isLoading = true);
                _fetchTickets();
              },
            )
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: kAccent))
            : _errorMsg != null
                ? Center(child: Text(_errorMsg!, style: const TextStyle(color: kRouge, fontWeight: FontWeight.bold)))
                : _tickets.isEmpty
                    ? const Center(child: Text('Aucun ticket créé pour le moment.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: _tickets.length,
                        itemBuilder: (ctx, i) {
                          final ticket = _tickets[i];
                          final id = ticket['id'];
                          final title = ticket['titre'] ?? 'Sans titre';
                          final infraName = ticket['nom_equipement'] ?? ticket['code_infrastructure'] ?? 'Équipement inconnu';
                          final etat = ticket['etat'] ?? 'Ouvert';
                          final priorite = ticket['priorite'] != null ? " • Priorité: ${ticket['priorite']}" : "";

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            elevation: 2,
                            child: ListTile(
                              title: Text('Ticket #$id - $title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: kPrimary)),
                              subtitle: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '$infraName$priorite', 
                                      style: const TextStyle(fontSize: 12, color: Colors.grey), // CORRECTION : 'color:' ajouté et 'const' ajusté
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(etat).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(etat, style: TextStyle(color: _getStatusColor(etat), fontSize: 11, fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right, color: kAccent),
                              onTap: () async {
                                final refresh = await Navigator.pushNamed(context, '/detail-ticket', arguments: ticket);
                                if (refresh == true) {
                                  setState(() => _isLoading = true);
                                  _fetchTickets();
                                }
                              },
                            ),
                          );
                        },
                      ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
}

// Écran de détail rendu dynamique
class DetailTicketScreen extends StatelessWidget {
  const DetailTicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ticket = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final id = ticket['id'];
    final title = ticket['titre'] ?? 'Sans titre';
    final description = ticket['description'] ?? 'Aucune description fournie.';
    final codeInfra = ticket['code_infrastructure'] ?? '';
    final codeName = ticket['nom_equipement'] ?? '';
    final etat = ticket['etat'] ?? 'Ouvert';
    final priorite = ticket['priorite'] ?? 'Non définie';

    return Scaffold(
      appBar: AppBar(title: const Text('Détail du Ticket')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ticket #$id - $title', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimary)),
            const SizedBox(height: 8),
            Text('Équipement : $codeName ($codeInfra)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kAccent)),
            Text('Statut : $etat | Criticité : $priorite', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const Divider(height: 24),
            const Text('Description de la panne :', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: kPrimary)),
            const SizedBox(height: 6),
            Text(description, style: const TextStyle(fontSize: 14, height: 1.4)),
            const Spacer(),
            AppButton(
              label: 'Modifier le ticket', 
              onPressed: () async {
                final refresh = await Navigator.pushNamed(context, '/modifier', arguments: ticket);
                if (refresh == true) {
                  Navigator.pop(context, true);
                }
              }
            ),
          ],
        ),
      ),
    );
  }
}

// Modification dynamique du ticket sur la BDD via API PUT
class ModifierTicketScreen extends StatefulWidget {
  const ModifierTicketScreen({super.key});

  @override
  State<ModifierTicketScreen> createState() => _ModifierTicketScreenState();
}

class _ModifierTicketScreenState extends State<ModifierTicketScreen> {
  final _descCtrl = TextEditingController();
  Map<String, dynamic>? _ticket;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _ticket == null) {
      _ticket = args;
      _descCtrl.text = args['description'] ?? '';
    }
  }

  Future<void> _saveTicketUpdates() async {
    if (_ticket == null) return;
    setState(() => _isSaving = true);

    try {
      final response = await http.put(
        Uri.parse('$kServerUrl/api/tickets/${_ticket!['id']}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'etat': _ticket!['etat'] ?? 'Ouvert',
          'priorite': _ticket!['priorite'],
          'description': _descCtrl.text.trim()
        }),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la modification.')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Problème réseau.')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Modifier le Ticket')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              AppTextField(label: 'Description mise à jour', maxLines: 4, controller: _descCtrl),
              const SizedBox(height: 14),
              _isSaving 
                  ? const CircularProgressIndicator(color: kAccent)
                  : AppButton(label: 'Sauvegarder', onPressed: _saveTicketUpdates),
            ],
          ),
        ),
      );
}

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              const CircleAvatar(
                radius: 45,
                backgroundColor: kAccent,
                child: Icon(Icons.person, size: 54, color: kBlanc),
              ),
              const SizedBox(height: 12),
              const Text('Employé AFM', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimary)),
              const SizedBox(height: 28),
              // CORRECTION : Suppression de 'const' car 'StatusCodeLikeController' est un objet instancié dynamiquement
              AppTextField(label: 'ROLE', readOnly: true, controller: StatusCodeLikeController('Opérateur / Employé')),
              AppTextField(label: 'Email', readOnly: true, controller: StatusCodeLikeController('employe@afm.com')),
              const SizedBox(height: 4),
              AppButton(label: 'Paramètres', onPressed: () {}),
              const SizedBox(height: 12),
              AppButton(
                label: 'Déconnexion',
                color: kRougeD,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      );
}

// Contrôleur de commodité pour pré-remplir les valeurs statiques en lecture seule
class StatusCodeLikeController extends TextEditingController {
  StatusCodeLikeController(String val) { text = val; }
}

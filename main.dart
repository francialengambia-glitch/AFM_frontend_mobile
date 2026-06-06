import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const AssetFixApp());

// 🚀 CONFIGURATION POUR CHROME WEB LOCAL
const String kBackendUrl = "http://localhost:3000";

//  ═══════════════════════════════════════════════
// COULEURS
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
// APP ROOT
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
          '/login'          : (_) => const LoginScreen(),
          '/type'           : (_) => const TypeEquipScreen(),
          '/nom'            : (_) => const NomEquipScreen(),
          '/modele'         : (_) => const ModeleScreen(),
          '/symptomes'      : (_) => const SymptomsScreen(),
          '/solutions'      : (_) => const SolutionsScreen(),
          '/solution-detail': (_) => const DetailSolScreen(),
          '/gemini'         : (_) => const GeminiScreen(),
          '/creer-ticket'   : (_) => const CreerTicketScreen(),
          '/confirmation'   : (_) => const ConfirmationScreen(),
          '/tickets'        : (_) => const ListeTicketsScreen(),
          '/detail-ticket'  : (_) => const DetailTicketScreen(),
          '/modifier'       : (_) => const ModifierTicketScreen(),
          '/profil'         : (_) => const ProfilScreen(),
        },
      );
}

//  ═══════════════════════════════════════════════
// WIDGETS RÉUTILISABLES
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                    color: kAccent.withOpacity(0.4), width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                    color: kAccent.withOpacity(0.4), width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: kAccent, width: 2),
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius)),
          ),
          child: Text(
            label,
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      );
}

class AppSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  const AppSearchBar({super.key, this.controller});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: kBlanc,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: kAccent.withOpacity(0.35), width: 1.5),
        ),
        child: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Rechercher',
            hintStyle:
                TextStyle(color: Colors.grey, fontSize: 13),
            prefixIcon: Icon(Icons.search, color: kAccent, size: 20),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
                horizontal: 12, vertical: 12),
          ),
        ),
      );
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, required this.currentIndex});
  static const _items = [
    {'icon': Icons.auto_fix_high,         'label': 'IA',       'route': '/gemini'},
    {'icon': Icons.build,                 'label': 'Dépanner', 'route': '/symptomes'},
    {'icon': Icons.home,                  'label': 'Accueil',  'route': '/type'},
    {'icon': Icons.confirmation_number,   'label': 'Ticket',   'route': '/tickets'},
    {'icon': Icons.person,                'label': 'PROFIL',   'route': '/profil'},
  ];
  @override
  Widget build(context) => Container(
        decoration: const BoxDecoration(
          color: kBlanc,
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_items.length, (i) {
              final sel = i == currentIndex;
              final color = i == 4
                  ? const Color(0xFFFFC107)
                  : (sel ? kAccent : Colors.grey);
              return InkWell(
                onTap: () => Navigator.pushNamed(
                    context, _items[i]['route'] as String),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 8, horizontal: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_items[i]['icon'] as IconData,
                          color: color, size: 22),
                      Text(
                        _items[i]['label'] as String,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: sel
                              ? FontWeight.bold
                              : FontWeight.normal,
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
              decoration: const BoxDecoration(
                  color: kAccent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                    fontSize: 13, color: kPrimary, height: 1.5),
              ),
            ),
          ],
        ),
      );
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _PriorityChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.12) : kBlanc,
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 1 — CONNEXION
//  ═══════════════════════════════════════════════
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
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
                  style: TextStyle(
                    color: kBlanc,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 24),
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
                            border: Border.all(
                                color: kAccent, width: 3),
                          ),
                          child: const Icon(Icons.shield,
                              size: 64, color: kBlanc),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'ASSET  FIX',
                        style: TextStyle(
                          color: kPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                      const Text(
                        'ASSET FIX MANAGER',
                        style: TextStyle(
                          color: kAccent,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const AppTextField(label: 'Email'),
                      const AppTextField(
                          label: 'Mot de passe',
                          obscure: true),
                      const SizedBox(height: 8),
                      AppButton(
                        label: 'Connexion',
                        onPressed: () =>
                            Navigator.pushNamed(context, '/type'),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          'Mot de passe oublié?',
                          style: TextStyle(
                            color: kAccent,
                            decoration:
                                TextDecoration.underline,
                            fontSize: 13,
                          ),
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
// ÉCRAN 2 — TYPE D'ÉQUIPEMENT (Interroge la BDD PostgreSQL)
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
      debugPrint("==================================================");
      debugPrint("🛰️ TENTATIVE DE CONNEXION AU BACKEND...");
      debugPrint("🔗 URL appelée : $kBackendUrl/api/types-equipement");
      debugPrint("==================================================");

      try {
        final response = await http.get(Uri.parse('$kBackendUrl/api/types-equipement'));
        
        debugPrint("📥 RÉPONSE REÇUE ! Code Statut : ${response.statusCode}");
        debugPrint("📄 Contenu du JSON brut : ${response.body}");

        if (response.statusCode == 200) {
          setState(() {
            _typesList = jsonDecode(response.body);
            _isLoading = false;
            _errorMsg = null;
          });
          debugPrint("✅ Nombre d'éléments stockés dans _typesList : ${_typesList.length}");
        } else {
          setState(() {
            _errorMsg = "Erreur backend (${response.statusCode})";
            _isLoading = false;
          });
        }
      } catch (e) {
        debugPrint("❌ ERREUR CAPTURÉE PAR FLUTTER : $e");
        setState(() {
          _errorMsg = "Impossible de contacter le serveur backend.";
          _isLoading = false;
        });
      }
}

  IconData _assignIcon(String typeName) {
    final lower = typeName.toLowerCase();
    if (lower.contains('informatique') || lower.contains('ordinateur') || lower.contains('serveur')) return Icons.computer;
    if (lower.contains('mécanique') || lower.contains('moteur')) return Icons.settings;
    if (lower.contains('réseau') || lower.contains('wifi')) return Icons.wifi;
    if (lower.contains('électricité') || lower.contains('courant')) return Icons.bolt;
    if (lower.contains('clim') || lower.contains('froid')) return Icons.ac_unit;
    if (lower.contains('sécurité') || lower.contains('caméra')) return Icons.security;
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
                        child:GridView.count(
  crossAxisCount: 3, // 3 colonnes
  mainAxisSpacing: 14,
  crossAxisSpacing: 14,
  // 🌟 On boucle TRÈS EXACTEMENT sur la liste '_typesList' venant de PostgreSQL
  children: _typesList.map((type) {
    return _CatCard(
      label: type['nom_type'] as String, // Prend le nom de la BDD (ex: climatisation)
      icon: _assignIcon(type['nom_type'] as String), // Assigne le flocon, l'engrenage, etc.
      onTap: () {
        Navigator.pushNamed(
          context, 
          '/nom',
          arguments: {'id': type['id'], 'nom_type': type['nom_type']}
        );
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: kPrimary),
                ),
              ),
            ],
          ),
        ),
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 3 — NOM DE L'ÉQUIPEMENT (Ajusté pour afficher le titre dynamique)
//  ═══════════════════════════════════════════════
class NomEquipScreen extends StatelessWidget {
  const NomEquipScreen({super.key});
  static const _items = [
    ['Ordinateur Dell XPS',    'Salle serveur A'],
    ['Imprimante HP LaserJet', 'Bureau Direction'],
    ['Routeur Cisco 2900',     'Salle réseau B'],
    ['Switch TP-Link 24P',     'Armoire RJ45 C'],
    ['Écran Samsung 27"',      'Open Space D'],
  ];
  @override
  Widget build(BuildContext context) {
    // 🌟 Interception de la catégorie cliquée à l'écran d'avant
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String titreCategorie = args?['nom_type'] ?? "Équipements";

    return Scaffold(
      appBar: AppBar(title: Text(titreCategorie)),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            const AppSearchBar(),
            Expanded(
              child: ListView.separated(
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (ctx, i) => _ListCard(
                  title: _items[i][0],
                  sub: _items[i][1],
                  onTap: () => Navigator.pushNamed(ctx, '/modele'),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }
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
// ÉCRAN 4 — MODÈLE PRÉCIS
//  ═══════════════════════════════════════════════
class ModeleScreen extends StatelessWidget {
  const ModeleScreen({super.key});
  static const _items = [
    ['Dell XPS 15 9500',     'SN-00123456'],
    ['HP LaserJet Pro M404', 'SN-00234567'],
    ['Cisco ISR 2901',       'SN-00345678'],
    ['TP-Link TL-SG1024',    'SN-00456789'],
    ['Samsung LS27R750Q',    'SN-00567890'],
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Modèle précis')),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              const AppSearchBar(),
              Expanded(
                child: ListView.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) => _ListCard(
                    title: _items[i][0],
                    sub: _items[i][1],
                    onTap: () => Navigator.pushNamed(ctx, '/symptomes'),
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
// ÉCRAN 5 — SYMPTÔMES
//  ═══════════════════════════════════════════════
class SymptomsScreen extends StatefulWidget {
  const SymptomsScreen({super.key});
  @override
  State<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends State<SymptomsScreen> {
  final List<Map<String, dynamic>> _syms = [
    {'l': 'Bruit anormal',          'v': false},
    {'l': "Ne s'allume pas",        'v': false},
    {'l': 'Performance réduite',    'v': false},
    {'l': 'surchauffe',             'v': false},
    {'l': "code d'erreur affiché",  'v': false},
    {'l': 'Fuite',                  'v': false},
    {'l': 'vibration excessive',    'v': false},
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('symptomes')),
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
                    label: 'continuer',
                    radius: 30,
                    onPressed: () => Navigator.pushNamed(context, '/solutions'),
                  ),
                  const SizedBox(height: 10),
                  AppButton(
                    label: 'DIAGNOSTIC IA',
                    color: kPrimary,
                    onPressed: () => Navigator.pushNamed(context, '/gemini'),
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
// ÉCRAN 6 — SOLUTIONS PROPOSÉES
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
                    Text('SI - ALORS', style: TextStyle(color: kBlanc, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 0.5)),
                    Text('Réglage Automatique', style: TextStyle(color: Colors.white70, fontSize: 11)),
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
                          Text('symptômes = ${data['si']}', style: const TextStyle(color: kPrimary, fontSize: 13)),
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
// ÉCRAN 7 — DÉTAIL DE LA SOLUTION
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
            Expanded(child: ListView(children: etapes.map((e) => _Bullet(e)).toList())),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}

//  ═══════════════════════════════════════════════
// ÉCRAN 8 — ASSISTANT GEMINI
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
    "Sur la base des symptômes décrits, vérifiez d'abord l'alimentation électrique.",
    "Ce type de problème est souvent lié à la surchauffe. Nettoyez les ventilateurs.",
    "Je recommande un diagnostic complet du circuit d'alimentation.",
    "Vérifiez les connexions internes et l'état du câble d'alimentation.",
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
              child: AppButton(label: 'Créer un ticket', onPressed: () => Navigator.pushNamed(context, '/creer-ticket')),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 9 — CRÉER UN TICKET
//  ═══════════════════════════════════════════════
class CreerTicketScreen extends StatefulWidget {
  const CreerTicketScreen({super.key});
  @override
  State<CreerTicketScreen> createState() => _CreerTicketScreenState();
}

class _CreerTicketScreenState extends State<CreerTicketScreen> {
  final _nom = TextEditingController();
  final _equip = TextEditingController();
  final _desc = TextEditingController();
  String _prio = 'MOYENNE';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Créer un Ticket')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(label: 'Nom du Ticket', controller: _nom),
              AppTextField(label: "Nom & Modèle de l'équipement", controller: _equip),
              _DescField(controller: _desc),
              const SizedBox(height: 4),
              const Text('Priorité', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
              const SizedBox(height: 10),
              _buildPrioBtns(),
              const SizedBox(height: 18),
              const _PhotoRow(),
              const SizedBox(height: 24),
              AppButton(label: 'Envoyer', onPressed: () => Navigator.pushNamed(context, '/confirmation')),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
  Widget _buildPrioBtns() => Row(
        children: [
          _PriorityChip(label: 'FAIBLE', color: kVert, selected: _prio == 'FAIBLE', onTap: () => setState(() => _prio = 'FAIBLE')),
          const SizedBox(width: 10),
          _PriorityChip(label: 'MOYENNE', color: kOrange, selected: _prio == 'MOYENNE', onTap: () => setState(() => _prio = 'MOYENNE')),
          const SizedBox(width: 10),
          _PriorityChip(label: 'HAUTE', color: kRouge, selected: _prio == 'HAUTE', onTap: () => setState(() => _prio = 'HAUTE')),
        ],
      );
}

class _DescField extends StatelessWidget {
  final TextEditingController controller;
  const _DescField({required this.controller});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Description du problème', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLines: 5,
            style: const TextStyle(fontSize: 14, color: kPrimary),
            decoration: InputDecoration(
              filled: true,
              fillColor: kBlanc,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: kAccent.withOpacity(0.4), width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: kAccent.withOpacity(0.4), width: 1.5)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent, width: 2)),
            ),
          ),
          const SizedBox(height: 14),
        ],
      );
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow();
  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text('Photo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
          const SizedBox(width: 14),
          Container(
            decoration: BoxDecoration(color: kBlanc, borderRadius: BorderRadius.circular(8), border: Border.all(color: kAccent.withOpacity(0.4))),
            child: IconButton(icon: const Icon(Icons.camera_alt_outlined, color: kAccent, size: 26), onPressed: () {}),
          ),
        ],
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 10 — CONFIRMATION
//  ═══════════════════════════════════════════════
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Confirmation de ticket')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(color: kVert, shape: BoxShape.circle),
                  child: const Icon(Icons.check, color: kBlanc, size: 64),
                ),
                const SizedBox(height: 24),
                const Text('Ticket crée avec succès', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kPrimary, height: 1.3)),
                const SizedBox(height: 28),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: kBlanc,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kAccent.withOpacity(0.3)),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(color: kPrimary, fontSize: 14),
                          children: [TextSpan(text: 'Numéro de ticket : ', style: TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: 'TKT-0042')],
                        ),
                      ),
                      const SizedBox(height: 10),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(color: kPrimary, fontSize: 14),
                          children: [TextSpan(text: 'Date : ', style: TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: '27 Avr. 9h30')],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                AppButton(label: 'Voir mes tickets', onPressed: () => Navigator.pushNamed(context, '/tickets')),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 11 — LISTE DES TICKETS
//  ═══════════════════════════════════════════════
class ListeTicketsScreen extends StatefulWidget {
  const ListeTicketsScreen({super.key});
  @override
  State<ListeTicketsScreen> createState() => _ListeTicketsScreenState();
}

class _ListeTicketsScreenState extends State<ListeTicketsScreen> {
  final _q = TextEditingController();
  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
  }
  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }
  static final List<Map<String, dynamic>> _tickets = [
    {'titre': "Ne s'allume pas", 'num': 'TKT-0042', 'heure': '9h10', 'statut': 'En cours', 'color': kOrange},
    {'titre': 'surchauffe', 'num': 'TKT-0041', 'heure': '10h00', 'statut': 'En cours', 'color': kOrange},
    {'titre': 'Bruit anormal', 'num': 'TKT-0040', 'heure': '14h30', 'statut': 'Terminé', 'color': kVert},
    {'titre': 'Fuite détectée', 'num': 'TKT-0039', 'heure': '14h30', 'statut': 'Technicien', 'color': kAccent},
  ];
  List<Map<String, dynamic>> get _f {
    final q = _q.text.toLowerCase();
    if (q.isEmpty) return _tickets;
    return _tickets.where((t) => (t['titre'] as String).toLowerCase().contains(q) || (t['num'] as String).toLowerCase().contains(q)).toList();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Liste des tickets')),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              AppSearchBar(controller: _q),
              Expanded(
                child: ListView.separated(
                  itemCount: _f.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final t = _f[i];
                    return InkWell(
                      onTap: () => Navigator.pushNamed(ctx, '/detail-ticket'),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: kBlanc,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: kAccent.withOpacity(0.25)),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t['titre'] as String, style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 13)),
                                  const SizedBox(height: 3),
                                  Text(t['num'] as String, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: t['color'] as Color, borderRadius: BorderRadius.circular(12)),
                                  child: Text(t['statut'] as String, style: const TextStyle(color: kBlanc, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(height: 4),
                                Text(t['heure'] as String, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 12 — DÉTAIL DU TICKET
//  ═══════════════════════════════════════════════
class DetailTicketScreen extends StatelessWidget {
  const DetailTicketScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Détails du ticket'),
          actions: [IconButton(icon: const Icon(Icons.edit_note, size: 28), onPressed: () => Navigator.pushNamed(context, '/modifier'))],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TKT-0042', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimary)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: kOrange, borderRadius: BorderRadius.circular(12)),
                    child: const Text('En cours', style: TextStyle(color: kBlanc, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text("Ne s'allume pas", style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kPrimary)),
              const SizedBox(height: 18),
              const _InfoRow(label: "Équipement", val: "Ordinateur Dell XPS (SN-00123456)"),
              const _InfoRow(label: "Date", val: "27 Avr. 9h30"),
              const _InfoRow(label: "Déclarant", val: "Technicien A"),
              const _InfoRow(label: "Description", val: "L'ordinateur ne réagit plus après une coupure. Pas de voyant."),
              const SizedBox(height: 14),
              const Text('Photo jointe', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
              const SizedBox(height: 8),
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(color: kBlanc, borderRadius: BorderRadius.circular(8), border: Border.all(color: kAccent.withOpacity(0.3))),
                child: const Icon(Icons.image_outlined, size: 32, color: Colors.grey),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
}

class _InfoRow extends StatelessWidget {
  final String label, val;
  const _InfoRow({required this.label, required this.val});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(val, style: const TextStyle(fontSize: 14, color: kPrimary, height: 1.3)),
          ],
        ),
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 13 — MODIFIER LE TICKET
//  ═══════════════════════════════════════════════
class ModifierTicketScreen extends StatefulWidget {
  const ModifierTicketScreen({super.key});
  @override
  State<ModifierTicketScreen> createState() => _ModifierTicketScreenState();
}

class _ModifierTicketScreenState extends State<ModifierTicketScreen> {
  final _t = TextEditingController(text: "Ne s'allume pas");
  final _e = TextEditingController(text: "Ordinateur Dell XPS (SN-00123456)");
  final _d = TextEditingController(text: "L'ordinateur ne réagit plus après une coupure. Pas de voyant.");
  String _p = 'HAUTE';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Modifier Ticket')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(label: 'Nom du Ticket', controller: _t),
              AppTextField(label: "Nom & Modèle de l'équipement", controller: _e),
              _DescField(controller: _d),
              const SizedBox(height: 4),
              const Text('Priorité', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kPrimary)),
              const SizedBox(height: 10),
              _buildPrioBtns(),
              const SizedBox(height: 24),
              AppButton(label: 'Enregistrer', onPressed: () => Navigator.pop(context)),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      );
  Widget _buildPrioBtns() => Row(
        children: [
          _PriorityChip(label: 'FAIBLE', color: kVert, selected: _p == 'FAIBLE', onTap: () => setState(() => _p = 'FAIBLE')),
          const SizedBox(width: 10),
          _PriorityChip(label: 'MOYENNE', color: kOrange, selected: _p == 'MOYENNE', onTap: () => setState(() => _p = 'MOYENNE')),
          const SizedBox(width: 10),
          _PriorityChip(label: 'HAUTE', color: kRouge, selected: _p == 'HAUTE', onTap: () => setState(() => _p = 'HAUTE')),
        ],
      );
}

//  ═══════════════════════════════════════════════
// ÉCRAN 14 — PROFIL
//  ═══════════════════════════════════════════════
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
              const CircleAvatar(radius: 45, backgroundColor: kAccent, child: Icon(Icons.person, size: 54, color: kBlanc)),
              const SizedBox(height: 12),
              const Text('Nom', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kPrimary)),
              const SizedBox(height: 28),
              const AppTextField(label: 'ROLE', readOnly: true),
              const AppTextField(label: 'Email', readOnly: true),
              const SizedBox(height: 4),
              AppButton(label: 'paramètres', onPressed: () {}),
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

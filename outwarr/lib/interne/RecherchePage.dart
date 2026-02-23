import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:outwarr/interne/FormationsPage.dart';

class RecherchePage extends StatefulWidget {
  const RecherchePage({Key? key}) : super(key: key);

  @override
  State<RecherchePage> createState() => _RecherchePageState();
}

class _RecherchePageState extends State<RecherchePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedType = 'Tout';
  int _lastTabIndex = 0;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color navyLight = Color(0xFF2A5470);
  static const Color accent = Color(0xFFD4956A);

  final List<String> _filtresOffre = ['Tout', 'Stage', 'CDD', 'CDI'];
  final List<String> _filtresFormation = [
    'Tout',
    'Licence',
    'Master',
    'Doctorat',
    'BTS',
    'Formation pro',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      // Reset uniquement lors d'un vrai changement d'onglet.
      if (_tabController.index == _lastTabIndex) return;
      _lastTabIndex = _tabController.index;
      if (!mounted) return;
      setState(() {
        _selectedType = 'Tout';
        _searchQuery = '';
        _searchCtrl.clear();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: NestedScrollView(
        headerSliverBuilder: (ctx, _) => [
          // ── Header ──────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [navy, navyLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                left: 20,
                right: 20,
                bottom: 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rechercher',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Barre de recherche
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) =>
                          setState(() => _searchQuery = v.toLowerCase().trim()),
                      decoration: InputDecoration(
                        hintText: _tabController.index == 0
                            ? 'Rechercher un stage ou emploi...'
                            : 'Rechercher une formation...',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: navy,
                          size: 22,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.close,
                                  color: Colors.grey.shade400,
                                  size: 20,
                                ),
                                onPressed: () => setState(() {
                                  _searchCtrl.clear();
                                  _searchQuery = '';
                                }),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // TabBar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      labelColor: navy,
                      unselectedLabelColor: Colors.white,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.work_outline_rounded, size: 18),
                              SizedBox(width: 6),
                              Text('Offres'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.school_outlined, size: 18),
                              SizedBox(width: 6),
                              Text('Formations'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Filtres ──────────────────────────────────────────────────────────
          SliverPersistentHeader(
            pinned: true,
            delegate: _FilterBarDelegate(
              child: Container(
                color: cream,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children:
                        (_tabController.index == 0
                                ? _filtresOffre
                                : _filtresFormation)
                            .map((f) => _filterChip(f))
                            .toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _OffresTab(searchQuery: _searchQuery, selectedType: _selectedType),
            _FormationsTab(
              searchQuery: _searchQuery,
              selectedNiveau: _selectedType,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const FormationsPage()),
            );
          }
        },
        selectedItemColor: navy,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Rechercher',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_rounded),
            label: 'Formation',
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedType == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? navy : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? navy : Colors.grey.shade300,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: navy.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ─── Onglet Offres ────────────────────────────────────────────────────────────

class _OffresTab extends StatelessWidget {
  final String searchQuery;
  final String selectedType;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);

  const _OffresTab({required this.searchQuery, required this.selectedType});

  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('offres')
          .where('actif', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: navy));
        }
        final allDocs = snapshot.data?.docs ?? const [];
        if (snapshot.hasError && allDocs.isEmpty) {
          return _empty(
            Icons.wifi_off_rounded,
            'Erreur de chargement',
            '${snapshot.error}',
          );
        }
        if (allDocs.isEmpty) {
          return _empty(
            Icons.work_outline,
            'Aucune offre disponible',
            'Revenez plus tard',
          );
        }

        // Filtrage local
        var docs = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final titre = (data['titre'] ?? '').toString().toLowerCase();
          final desc = (data['description'] ?? '').toString().toLowerCase();
          final entreprise = (data['entrepriseNom'] ?? '')
              .toString()
              .toLowerCase();
          final type = data['type'] ?? '';
          final location = (data['location'] ?? '').toString().toLowerCase();

          final matchSearch =
              searchQuery.isEmpty ||
              titre.contains(searchQuery) ||
              desc.contains(searchQuery) ||
              entreprise.contains(searchQuery) ||
              location.contains(searchQuery);

          final matchType = selectedType == 'Tout' || type == selectedType;

          return matchSearch && matchType;
        }).toList();

        docs.sort((a, b) {
          final ad = (a.data() as Map<String, dynamic>)['publishedDate'];
          final bd = (b.data() as Map<String, dynamic>)['publishedDate'];
          return _readDate(bd).compareTo(_readDate(ad));
        });

        if (docs.isEmpty) {
          return _empty(
            Icons.search_off_rounded,
            'Aucun résultat',
            'Essayez d\'autres mots-clés',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _OffreCard(data: data, docId: docs[i].id);
          },
        );
      },
    );
  }
}

class _OffreCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color accent = Color(0xFFD4956A);

  const _OffreCard({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    final List competences = data['competences'] ?? [];
    final String type = data['type'] ?? '';
    final bool isStage = type == 'Stage';
    final String entreprisePhoto = data['entreprisePhoto'] ?? '';
    final String offreImageUrl = data['offreImageUrl'] ?? '';
    final bool hasEntreprisePhoto =
        entreprisePhoto.isNotEmpty &&
        (entreprisePhoto.startsWith('http://') ||
            entreprisePhoto.startsWith('https://'));
    final bool hasOfferImage =
        offreImageUrl.isNotEmpty &&
        (offreImageUrl.startsWith('http://') ||
            offreImageUrl.startsWith('https://'));

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── En-tête ────────────────────────────────────────────────────
          if (hasOfferImage)
            SizedBox(
              width: double.infinity,
              height: 170,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: Image.network(
                  offreImageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: cream,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: navy,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo entreprise
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: cream,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: hasEntreprisePhoto
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            entreprisePhoto,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.business,
                              color: navy,
                              size: 28,
                            ),
                          ),
                        )
                      : const Icon(Icons.business, color: navy, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['titre'] ?? 'Sans titre',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A2733),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        data['entrepriseNom'] ?? '—',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge type
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isStage
                        ? accent.withOpacity(0.15)
                        : navy.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isStage ? accent : navy,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Infos ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _pill(
                  Icons.location_on_outlined,
                  data['location'] ?? '—',
                  Colors.grey.shade600,
                ),
                const SizedBox(width: 10),
                if (data['niveauExp'] != null)
                  _pill(
                    Icons.signal_cellular_alt_outlined,
                    data['niveauExp'],
                    Colors.grey.shade600,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── Description ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              data['description'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ── Compétences ────────────────────────────────────────────────
          if (competences.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: competences
                    .take(4)
                    .map(
                      (c) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: cream,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          c.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: navy,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // ── Salaire + Bouton ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: [
                if (data['salaire'] != null && data['salaire'] != '')
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.attach_money_rounded,
                          size: 16,
                          color: navy,
                        ),
                        Text(
                          data['salaire'],
                          style: const TextStyle(
                            fontSize: 13,
                            color: navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Spacer(),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => _showDetailOffre(context, data, docId),
                  child: const Text(
                    'Postuler',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }

  void _showDetailOffre(
    BuildContext context,
    Map<String, dynamic> data,
    String docId,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DetailOffreSheet(data: data, docId: docId),
    );
  }
}

// ─── Onglet Formations ────────────────────────────────────────────────────────

class _FormationsTab extends StatelessWidget {
  final String searchQuery;
  final String selectedNiveau;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color accent = Color(0xFFD4956A);

  const _FormationsTab({
    required this.searchQuery,
    required this.selectedNiveau,
  });

  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('formations').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: navy));
        }
        final allDocs = snapshot.data?.docs ?? const [];
        if (snapshot.hasError && allDocs.isEmpty) {
          return _empty(
            Icons.wifi_off_rounded,
            'Erreur de chargement',
            '${snapshot.error}',
          );
        }
        if (allDocs.isEmpty) {
          return _empty(
            Icons.school_outlined,
            'Aucune formation disponible',
            'Revenez plus tard',
          );
        }

        var docs = allDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final titre = (data['titre'] ?? '').toString().toLowerCase();
          final desc = (data['description'] ?? '').toString().toLowerCase();
          final etabl = (data['etablissement'] ?? '').toString().toLowerCase();
          final niveau = data['niveau'] ?? '';

          final matchSearch =
              searchQuery.isEmpty ||
              titre.contains(searchQuery) ||
              desc.contains(searchQuery) ||
              etabl.contains(searchQuery);

          final matchNiveau =
              selectedNiveau == 'Tout' || niveau == selectedNiveau;

          return matchSearch && matchNiveau;
        }).toList();

        docs.sort((a, b) {
          final ad = (a.data() as Map<String, dynamic>)['dateAjout'];
          final bd = (b.data() as Map<String, dynamic>)['dateAjout'];
          return _readDate(bd).compareTo(_readDate(ad));
        });

        if (docs.isEmpty) {
          return _empty(
            Icons.search_off_rounded,
            'Aucun résultat',
            'Essayez d\'autres mots-clés',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final docId = docs[i].id;
            return _FormationCard(data: data, docId: docId);
          },
        );
      },
    );
  }
}

class _FormationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color accent = Color(0xFFD4956A);

  const _FormationCard({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: navy.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Bandeau supérieur coloré ────────────────────────────────────
          Container(
            height: 6,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [navy, Color(0xFF2A5470)]),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: navy.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: navy,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['titre'] ?? 'Sans titre',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A2733),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            data['etablissement'] ?? '—',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (data['niveau'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          data['niveau'],
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // Infos
                Row(
                  children: [
                    if (data['duree'] != null)
                      _pill(Icons.access_time_outlined, data['duree']),
                    if (data['duree'] != null && data['lieu'] != null)
                      const SizedBox(width: 12),
                    if (data['lieu'] != null)
                      _pill(Icons.location_on_outlined, data['lieu']),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  data['description'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                // Bouton
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () => _showDetailFormation(context, data, docId),
                    child: const Text(
                      'Voir les détails',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey.shade500),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      ],
    );
  }

  void _showDetailFormation(
    BuildContext context,
    Map<String, dynamic> data,
    String docId,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _DetailFormationSheet(data: data, docId: docId),
    );
  }
}

// ─── Detail Offre Sheet ───────────────────────────────────────────────────────

class _DetailOffreSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color accent = Color(0xFFD4956A);

  const _DetailOffreSheet({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    final List competences = data['competences'] ?? [];
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          controller: scrollCtrl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, Color(0xFF2A5470)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.business_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['titre'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data['entrepriseNom'] ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        data['type'] ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Infos rapides
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _infoChip(
                      Icons.location_on_outlined,
                      data['location'] ?? '—',
                    ),
                    const SizedBox(width: 10),
                    if (data['salaire'] != null && data['salaire'] != '')
                      _infoChip(Icons.attach_money_rounded, data['salaire']),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Description
              _section('Description du poste', cream),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Text(
                  data['description'] ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.6,
                  ),
                ),
              ),

              // Compétences
              if (competences.isNotEmpty) ...[
                _section('Compétences requises', cream),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: competences
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: navy.withOpacity(0.2)),
                            ),
                            child: Text(
                              c.toString(),
                              style: const TextStyle(
                                fontSize: 13,
                                color: navy,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],

              // Bouton postuler
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✅ Candidature envoyée !'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    child: const Text(
                      'Postuler à cette offre',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: navy),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: navy,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, Color bg) {
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }
}

// ─── Detail Formation Sheet ───────────────────────────────────────────────────

class _DetailFormationSheet extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color accent = Color(0xFFD4956A);

  const _DetailFormationSheet({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (ctx, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          controller: scrollCtrl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [navy, Color(0xFF2A5470)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['titre'] ?? '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data['etablissement'] ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (data['niveau'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          data['niveau'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    if (data['duree'] != null)
                      _infoChip(Icons.access_time_outlined, data['duree']),
                    if (data['lieu'] != null) ...[
                      const SizedBox(width: 10),
                      _infoChip(Icons.location_on_outlined, data['lieu']),
                    ],
                    if (data['cout'] != null) ...[
                      const SizedBox(width: 10),
                      _infoChip(Icons.attach_money_rounded, data['cout']),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _section('À propos de la formation', cream),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Text(
                  data['description'] ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.6,
                  ),
                ),
              ),
              if (data['prerequis'] != null) ...[
                _section('Prérequis', cream),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Text(
                    data['prerequis'],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () async {
                      // Enregistrer l'inscription dans Firestore
                      final uid = FirebaseAuth.instance.currentUser?.uid;
                      final candidatNom =
                          FirebaseAuth.instance.currentUser?.displayName ??
                          FirebaseAuth.instance.currentUser?.email ??
                          'Candidat';
                      try {
                        await FirebaseFirestore.instance
                            .collection('inscriptions')
                            .add({
                              'formationId': docId,
                              'formationTitre': data['titre'] ?? '',
                              'entrepriseId': data['entrepriseId'] ?? '',
                              'candidatId': uid,
                              'candidatNom': candidatNom,
                              'candidatEmail':
                                  FirebaseAuth.instance.currentUser?.email,
                              'message': '',
                              'statut': 'en attente',
                              'dateSoumission': FieldValue.serverTimestamp(),
                            });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✅ Inscription envoyée !'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Erreur: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: const Text(
                      "S'inscrire à la formation",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: navy),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: navy,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, Color bg) {
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }
}

// ─── Sticky filter delegate ───────────────────────────────────────────────────

class _FilterBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  _FilterBarDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  double get maxExtent => 52;
  @override
  double get minExtent => 52;
  @override
  bool shouldRebuild(_FilterBarDelegate old) => true;
}

// ─── Empty state ───────────────────────────────────────────────────────────────

Widget _empty(IconData icon, String title, String subtitle) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 72, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:outwarr/interne/RecherchePage.dart';

class FormationsPage extends StatefulWidget {
  const FormationsPage({Key? key}) : super(key: key);

  @override
  State<FormationsPage> createState() => _FormationsPageState();
}

class _FormationsPageState extends State<FormationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedNiveau = 'Tout';
  int _lastTabIndex = 0;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color navyLight = Color(0xFF2A5470);

  final List<String> _filtresNiveau = [
    'Tout',
    'Licence',
    'Master',
    'Doctorat',
    'BTS',
    'Formation pro'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.index == _lastTabIndex) return;
      _lastTabIndex = _tabController.index;
      if (!mounted) return;
      setState(() {
        _selectedNiveau = 'Tout';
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
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [navy, navyLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                left: 0,
                right: 0,
                bottom: 28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Formations',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(
                          () => _searchQuery = v.toLowerCase().trim()),
                      decoration: InputDecoration(
                        hintText: 'Rechercher une formation...',
                        hintStyle: TextStyle(
                            color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: navy, size: 22),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close,
                                    color: Colors.grey.shade400, size: 20),
                                onPressed: () => setState(() {
                                  _searchCtrl.clear();
                                  _searchQuery = '';
                                }),
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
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
                          fontWeight: FontWeight.w600, fontSize: 14),
                      unselectedLabelStyle:
                          const TextStyle(fontWeight: FontWeight.w500),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.school_outlined, size: 18),
                              SizedBox(width: 6),
                              Text('Disponibles'),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.bookmark_rounded, size: 18),
                              SizedBox(width: 6),
                              Text('Mes formations'),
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
          SliverToBoxAdapter(
            child: Container(
              color: cream,
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 0),
                      child: Row(
                        children: _filtresNiveau
                            .map((f) => _filterChip(f))
                            .toList(),
                      ),
                    ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _FormationsDisponiblesTab(
              searchQuery: _searchQuery,
              selectedNiveau: _selectedNiveau,
            ),
            _MesFormationsTab(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const RecherchePage()),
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
              icon: Icon(Icons.home_rounded), label: 'Accueil'),
          BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded), label: 'Rechercher'),
          BottomNavigationBarItem(
              icon: Icon(Icons.school_rounded), label: 'Formation'),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = _selectedNiveau == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedNiveau = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? navy : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? navy : Colors.grey.shade300, width: 1.2),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: navy.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ─── Formations Disponibles ───────────────────────────────────────────────

class _FormationsDisponiblesTab extends StatelessWidget {
  final String searchQuery;
  final String selectedNiveau;

  const _FormationsDisponiblesTab({
    required this.searchQuery,
    required this.selectedNiveau,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('formations')
          .where('actif', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        print('🔍 FormationsDisponibles - connectionState: ${snapshot.connectionState}');
        print('🔍 FormationsDisponibles - hasData: ${snapshot.hasData}');
        print('🔍 FormationsDisponibles - docs count: ${snapshot.data?.docs.length ?? 0}');
        if (snapshot.hasError) {
          print('❌ Erreur: ${snapshot.error}');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1B3C53)));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _emptyState(
            Icons.school_outlined,
            'Aucune formation disponible',
            'Les formations apparaîtront ici',
          );
        }

        var docs = snapshot.data!.docs;

        docs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final titre = (data['titre'] ?? '').toString().toLowerCase();
          final niveau = (data['niveau'] ?? '').toString();

          bool matchesSearch =
              searchQuery.isEmpty || titre.contains(searchQuery);
          bool matchesNiveau =
              selectedNiveau == 'Tout' || niveau == selectedNiveau;

          return matchesSearch && matchesNiveau;
        }).toList();

        if (docs.isEmpty) {
          return _emptyState(Icons.search_off_rounded,
              'Aucune formation trouvée', 'Modifiez votre recherche');
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _FormationCard(
              data: data,
              docId: docs[i].id,
              onInscribe: () => _showInscriptionSheet(context, data, docs[i].id),
            );
          },
        );
      },
    );
  }

  void _showInscriptionSheet(
      BuildContext context, Map<String, dynamic> formation, String formationId) {
    final messageCtrl = TextEditingController();
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF9F3EF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 28,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 28,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Demande d\'inscription',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B3C53),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formation['titre'] ?? 'Formation',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B3C53),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Entreprise: ${formation['entrepriseNom'] ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Message (optionnel)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF1B3C53),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: messageCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        'Dites-nous pourquoi vous êtes intéressé par cette formation...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    contentPadding: const EdgeInsets.all(15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                          color: Color(0xFFD3D3D3), width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                          color: Color(0xFFD3D3D3), width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: const BorderSide(
                          color: Color(0xFF1B3C53), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Color(0xFF1B3C53)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(15)),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Annuler',
                            style:
                                TextStyle(color: Color(0xFF1B3C53))),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B3C53),
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15)),
                        ),
                        onPressed: () async {
                          if (currentUid == null) return;

                          // Récupérer les infos du candidat
                          final userDoc = await FirebaseFirestore
                              .instance
                              .collection('users')
                              .doc(currentUid)
                              .get();
                          final userData = userDoc.data() ?? {};
                          final candidatNom =
                              '${userData['prenom'] ?? ''} ${userData['nom'] ?? ''}'
                                  .trim();
                          final candidatEmail =
                              userData['email'] ?? '';

                          // Créer l'inscription
                          await FirebaseFirestore.instance
                              .collection('inscriptions')
                              .add({
                            'formationId': formationId,
                            'formationTitre':
                                formation['titre'] ?? '',
                            'entrepriseId':
                                formation['entrepriseId'] ?? '',
                            'candidatId': currentUid,
                            'candidatNom': candidatNom,
                            'candidatEmail': candidatEmail,
                            'message': messageCtrl.text.trim(),
                            'statut': 'en attente',
                            'dateSoumission':
                                FieldValue.serverTimestamp(),
                          });

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                    '✅ Inscription soumise !'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                        child: const Text('S\'inscrire',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Mes Formations ───────────────────────────────────────────────────────

class _MesFormationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('inscriptions')
          .where('candidatId', isEqualTo: currentUid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1B3C53)));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _emptyState(
            Icons.bookmark_outline_rounded,
            'Aucune inscription',
            'Inscrivez-vous à une formation pour la voir ici',
          );
        }

        final docs = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _InscriptionCard(data: data);
          },
        );
      },
    );
  }
}

// ─── Formation Card ───────────────────────────────────────────────────────

class _FormationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  final VoidCallback onInscribe;

  const _FormationCard({
    required this.data,
    required this.docId,
    required this.onInscribe,
  });

  @override
  Widget build(BuildContext context) {
    final List competences = data['competences'] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(data['titre'] ?? 'Sans titre',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.business,
                    size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(data['entrepriseNom'] ?? 'Entreprise',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.schedule_outlined,
                    size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(data['duree'] ?? '',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade600)),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE8EEF1),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(data['niveau'] ?? '',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF1B3C53))),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(data['description'] ?? '',
                style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            if (competences.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: competences
                    .map((c) => Chip(
                          label: Text(c.toString(),
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF1B3C53))),
                          backgroundColor: const Color(0xFFE8EEF1),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B3C53),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onInscribe,
                child: const Text('S\'inscrire',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Inscription Card ─────────────────────────────────────────────────────

class _InscriptionCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const _InscriptionCard({required this.data});

  Color _statusColor(String status) {
    switch (status) {
      case 'accepté':
        return Colors.green;
      case 'refusé':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'accepté':
        return '✅ Accepté';
      case 'refusé':
        return '❌ Refusé';
      default:
        return '⏳ En attente';
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = data['statut'] ?? 'en attente';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(data['formationTitre'] ?? 'Formation',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(_statusLabel(status),
                      style: TextStyle(
                          color: _statusColor(status),
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Soumis le ${_formatDate(data['dateSoumission'])}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            if (data['message'] != null && data['message'].isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(data['message'],
                    style: TextStyle(
                        fontSize: 13, color: Colors.grey.shade700),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    try {
      final dt = (timestamp as dynamic).toDate() as DateTime;
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return 'N/A';
    }
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────

Widget _emptyState(IconData icon, String title, String subtitle) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 72, color: Colors.grey.shade300),
        const SizedBox(height: 16),
        Text(title,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black54)),
        const SizedBox(height: 8),
        Text(subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            textAlign: TextAlign.center),
      ],
    ),
  );
}

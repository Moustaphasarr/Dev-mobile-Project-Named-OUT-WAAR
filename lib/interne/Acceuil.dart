import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:outwarr/interne/ProfilPage.dart';
import 'package:outwarr/interne/RecherchePage.dart';

class Acceuil extends StatefulWidget {
  const Acceuil({Key? key}) : super(key: key);

  @override
  State<Acceuil> createState() => _AcceuilState();
}

class _AcceuilState extends State<Acceuil> {
  String selectedFilter = 'Tout';
  int _selectedIndex = 0;
  String _prenomNom = '';
  String _currentUserId = '';
  Map<String, dynamic> _currentUserData = {};

  static const Color navy = Color(0xFF1B3A4B);
  static const Color cream = Color(0xFFF9F3EF);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (mounted && doc.exists) {
      final data = doc.data()!;
      setState(() {
        _currentUserId = uid;
        _currentUserData = data;
        _prenomNom =
            '${data['prenom'] ?? ''} ${data['nom'] ?? ''}'.trim();
      });
    }
  }

  // ── Query Firestore selon filtre ──────────────────────────────────────────

  Query<Map<String, dynamic>> _buildQuery() {
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection('offres')
        .where('actif', isEqualTo: true);

    if (selectedFilter != 'Tout' && selectedFilter != 'Plus récent') {
      q = q.where('type', isEqualTo: selectedFilter);
    }

    q = q.orderBy('publishedDate', descending: true);
    return q;
  }

  // ── Postuler ──────────────────────────────────────────────────────────────

  Future<void> _postuler(
      Map<String, dynamic> offre, String offreId) async {
    if (_currentUserId.isEmpty) return;

    // Vérifier si déjà postulé
    final existing = await FirebaseFirestore.instance
        .collection('candidatures')
        .where('candidatId', isEqualTo: _currentUserId)
        .where('offreId', isEqualTo: offreId)
        .get();

    if (existing.docs.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Vous avez déjà postulé à cette offre'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    // Bottom sheet de candidature
    final TextEditingController msgCtrl = TextEditingController();
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: navy.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: navy, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Postuler à cette offre',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: navy)),
                      Text(offre['titre'] ?? '',
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Message à l\'entreprise (optionnel)',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: navy)),
            const SizedBox(height: 8),
            TextField(
              controller: msgCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    'Présentez-vous brièvement, vos motivations...',
                hintStyle:
                    TextStyle(color: Colors.grey.shade400),
                filled: true,
                fillColor: cream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: navy, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(
                          vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                    ),
                    onPressed: () =>
                        Navigator.pop(ctx, false),
                    child: const Text('Annuler',
                        style:
                            TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: () =>
                        Navigator.pop(ctx, true),
                    child: const Text('Envoyer',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;

    try {
      // ── Sauvegarde dans collection "candidatures" ──────────────────
      // AcceuilEntreprise filtre par entrepriseId → apparaît automatiquement
      await FirebaseFirestore.instance
          .collection('candidatures')
          .add({
        // Candidat
        'candidatId': _currentUserId,
        'candidatNom': _prenomNom,
        'candidatEmail': _currentUserData['email'] ?? '',
        'candidatTelephone':
            _currentUserData['telephone'] ?? '',

        // Offre
        'offreId': offreId,
        'offreTitre': offre['titre'] ?? '',
        'offreType': offre['type'] ?? '',

        // Entreprise (clé pour filtrage dans AcceuilEntreprise)
        'entrepriseId': offre['entrepriseId'] ?? '',
        'entrepriseNom': offre['entrepriseNom'] ?? '',

        // Message et statut
        'message': msgCtrl.text.trim(),
        'statut': 'en attente',
        'dateSoumission': FieldValue.serverTimestamp(),
      });
      // ──────────────────────────────────────────────────────────────

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('✅ Candidature envoyée avec succès !'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ── BUILD ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ProfilPage()),
            ),
            child: const CircleAvatar(
              backgroundColor: navy,
              child: Icon(Icons.person, color: Colors.white),
            ),
          ),
        ),
        title: Text(
          _prenomNom.isNotEmpty ? _prenomNom : 'Accueil',
          style: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w500),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline,
                color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filtres ──────────────────────────────────────────────────
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Tout'),
                const SizedBox(width: 8),
                _chip('Plus récent'),
                const SizedBox(width: 8),
                _chip('CDD'),
                const SizedBox(width: 8),
                _chip('CDI'),
                const SizedBox(width: 8),
                _chip('Stage'),
              ],
            ),
          ),

          // ── Liste StreamBuilder ───────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildQuery().snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: navy),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline,
                              size: 56,
                              color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Erreur de chargement.\nVérifiez les index Firestore dans la console Firebase.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(Icons.work_off_outlined,
                            size: 72,
                            color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text('Aucune offre disponible',
                            style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade500,
                                fontWeight:
                                    FontWeight.w500)),
                        const SizedBox(height: 8),
                        Text('Revenez plus tard',
                            style: TextStyle(
                                fontSize: 14,
                                color:
                                    Colors.grey.shade400)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data =
                        doc.data() as Map<String, dynamic>;
                    return _buildJobCard(data, doc.id);
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const RecherchePage()));
            return;
          }
          setState(() => _selectedIndex = index);
        },
        selectedItemColor: navy,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(
              icon: Icon(Icons.search), label: 'Rechercher'),
          BottomNavigationBarItem(
              icon: Icon(Icons.school), label: 'Formation'),
        ],
      ),
    );
  }

  // ── Filter chip ───────────────────────────────────────────────────────────

  Widget _chip(String label) {
    final isSelected = selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? navy : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? navy : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ── Carte offre ───────────────────────────────────────────────────────────

  Widget _buildJobCard(Map<String, dynamic> job, String docId) {
    final String photoUrl = job['entreprisePhoto'] ?? '';
    final String type = job['type'] ?? '';
    final bool isStage = type == 'Stage';
    final List competences = job['competences'] ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 12,
              offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Infos ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EEF1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: photoUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(12),
                              child: Image.network(
                                photoUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.business,
                                        color: navy),
                              ),
                            )
                          : const Icon(Icons.business,
                              color: navy),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(job['titre'] ?? 'Sans titre',
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(job['entrepriseNom'] ?? '—',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    // Badge type
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isStage
                            ? Colors.orange.withOpacity(0.12)
                            : navy.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(type,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isStage
                                  ? Colors.orange
                                  : navy)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Localisation + date
                Row(
                  children: [
                    Icon(Icons.location_on_outlined,
                        size: 14,
                        color: Colors.grey.shade500),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(job['location'] ?? '—',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600)),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.access_time,
                        size: 14,
                        color: Colors.grey.shade500),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                          _formatDate(job['publishedDate']),
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600)),
                    ),
                    if (job['duree'] != null &&
                        job['duree'] != '') ...[
                      const SizedBox(width: 10),
                      Icon(Icons.timelapse,
                          size: 14,
                          color: Colors.grey.shade500),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(job['duree'],
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),

                // Description
                Text(
                  job['description'] ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.4),
                ),

                // Compétences chips
                if (competences.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: competences
                        .take(3)
                        .map((c) => Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 3),
                              decoration: BoxDecoration(
                                color: cream,
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: Text(c.toString(),
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: navy,
                                      fontWeight:
                                          FontWeight.w500)),
                            ))
                        .toList(),
                  ),
                ],

                // Salaire
                if (job['salaire'] != null &&
                    job['salaire'] != '') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.attach_money_rounded,
                          size: 15, color: navy),
                      Text(job['salaire'],
                          style: const TextStyle(
                              fontSize: 13,
                              color: navy,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],

                // Voir plus
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        _showDetailOffre(context, job, docId),
                    child: const Text('Voir plus',
                        style: TextStyle(
                            color: navy,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),

          // ── Image entreprise ──────────────────────────────────────────
          if (photoUrl.isNotEmpty)
            ClipRRect(
              child: Image.network(
                photoUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (ctx, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    height: 180,
                    color: Colors.grey.shade100,
                    child: const Center(
                      child: CircularProgressIndicator(
                          color: navy, strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image,
                      size: 50, color: Colors.grey),
                ),
              ),
            )
          else
            Container(
              height: 100,
              color: const Color(0xFFE8EEF1),
              child: Center(
                child: Text(
                  job['entrepriseNom'] ?? '',
                  style: TextStyle(
                      color: navy.withOpacity(0.4),
                      fontWeight: FontWeight.w500,
                      fontSize: 15),
                ),
              ),
            ),

          // ── Bouton postuler ───────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _postuler(job, docId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.send_rounded,
                    color: Colors.white, size: 18),
                label: const Text("Postuler à l'offre",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Detail bottom sheet ───────────────────────────────────────────────────

  void _showDetailOffre(
      BuildContext context, Map<String, dynamic> job, String docId) {
    final List competences = job['competences'] ?? [];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (ctx, sc) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: sc,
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
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [navy, Color(0xFF2A5470)]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job['titre'] ?? '',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(job['entrepriseNom'] ?? '',
                          style: TextStyle(
                              color:
                                  Colors.white.withOpacity(0.8),
                              fontSize: 14)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _detailChip(Icons.location_on_outlined,
                              job['location'] ?? ''),
                          if (job['duree'] != null &&
                              job['duree'] != '') ...[
                            const SizedBox(width: 8),
                            _detailChip(Icons.timelapse,
                                job['duree']),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16),
                  child: Text(job['description'] ?? '',
                      style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.6)),
                ),
                if (competences.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Compétences requises',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: navy)),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: competences
                          .map((c) => Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6),
                                decoration: BoxDecoration(
                                  color: cream,
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(c.toString(),
                                    style: const TextStyle(
                                        fontSize: 13,
                                        color: navy)),
                              ))
                          .toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Padding(
                  padding:
                      const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navy,
                        shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _postuler(job, docId);
                      },
                      child: const Text('Postuler maintenant',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String text) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 4),
          Text(text,
              style: const TextStyle(
                  color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return '';
    try {
      final dt = (timestamp as dynamic).toDate() as DateTime;
      final diff = DateTime.now().difference(dt);
      if (diff.inDays == 0) return 'Aujourd\'hui';
      if (diff.inDays == 1) return 'Hier';
      if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';
      if (diff.inDays < 30)
        return 'Il y a ${(diff.inDays / 7).floor()} sem.';
      return 'Il y a ${(diff.inDays / 30).floor()} mois';
    } catch (_) {
      return '';
    }
  }
}

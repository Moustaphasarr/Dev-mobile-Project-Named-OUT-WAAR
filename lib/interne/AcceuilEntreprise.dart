import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:outwarr/Inscription/Home_Header.dart';
import 'package:outwarr/interne/ContactCandidatButton.dart';
import 'package:outwarr/interne/MessageriesPage.dart';

class AcceuilEntreprise extends StatefulWidget {
  const AcceuilEntreprise({Key? key}) : super(key: key);

  @override
  State<AcceuilEntreprise> createState() => _AcceuilEntrepriseState();
}

class _AcceuilEntrepriseState extends State<AcceuilEntreprise>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;
  String _nomEntreprise = 'Entreprise';
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadEntrepriseInfo();
  }

  Future<void> _loadEntrepriseInfo() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (mounted && doc.exists) {
      setState(() {
        _nomEntreprise = doc.data()?['nom'] ?? 'Entreprise';
        _photoUrl = doc.data()?['photoUrl'];
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.28;
    const double overlap = 60;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F3EF),
      body: _selectedIndex == 0
          ? _buildOffresPage(context)
          : _buildOtherPages(context),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFF1B3C53),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Offres'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Formation'),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Messages',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF1B3C53),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Publier une offre',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () => _showPublierOffreDialog(context),
            )
          : (_selectedIndex == 1
                ? FloatingActionButton.extended(
                    backgroundColor: const Color(0xFF1B3C53),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text(
                      'Ajouter une formation',
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: () => _showPublierFormationDialog(context),
                  )
                : null),
    );
  }

  Widget _buildOffresPage(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.28;
    const double overlap = 60;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              const HomeHeader(),
              Positioned(
                top: size.height * headerHeightFraction - overlap,
                left: 0,
                right: 0,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9F3EF),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // ── Profil entreprise ──────────────────────────────
                      Row(
                        children: [
                          // Photo cliquable
                          GestureDetector(
                            onTap: () => _showPhotoDialog(context),
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 36,
                                  backgroundColor: const Color(0xFFE8EEF1),
                                  backgroundImage:
                                      _photoUrl != null && _photoUrl!.isNotEmpty
                                      ? AssetImage(_photoUrl!)
                                      : null,
                                  child: _photoUrl == null || _photoUrl!.isEmpty
                                      ? const Icon(
                                          Icons.business,
                                          color: Color(0xFF1B3C53),
                                          size: 36,
                                        )
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1B3C53),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nomEntreprise,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B3C53),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  FirebaseAuth.instance.currentUser?.email ??
                                      '',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.logout,
                              color: Color(0xFF1B3C53),
                            ),
                            onPressed: () async {
                              await FirebaseAuth.instance.signOut();
                              if (mounted) {
                                Navigator.of(
                                  context,
                                ).popUntil((r) => r.isFirst);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // ── Stats rapides ──────────────────────────────────
                      if (_selectedIndex == 0)
                        _buildStatsRow()
                      else if (_selectedIndex == 1)
                        _buildStatsRowFormation(),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: size.height * headerHeightFraction - overlap + 190,
              ),
            ],
          ),
        ),
        // TabBar collante
        SliverPersistentHeader(
          pinned: true,
          delegate: _StickyTabBarDelegate(
            TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFF1B3C53),
              labelColor: const Color(0xFF1B3C53),
              unselectedLabelColor: Colors.grey,
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Candidatures reçues'),
                Tab(text: 'Mes offres'),
              ],
            ),
          ),
        ),
      ],
      body: TabBarView(
        controller: _tabController,
        children: [_CandidaturesTab(), _OffresTab()],
      ),
    );
  }

  Widget _buildOtherPages(BuildContext context) {
    // Pour la page Formation on n'ajoute pas de padding top supplémentaire
    // (la page possède déjà son propre header via NestedScrollView).
    if (_selectedIndex == 1) {
      return _buildFormationPage(context);
    }
    // Afficher la page Messages sans padding supplémentaire
    if (_selectedIndex == 2) {
      return _MessagesPage();
    }
    return const SizedBox.shrink();
  }

  Widget _buildFormationPage(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.28;
    const double overlap = 60;

    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                const HomeHeader(),
                Positioned(
                  top: size.height * headerHeightFraction - overlap,
                  left: 0,
                  right: 0,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 25),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F3EF),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // ── Profil entreprise ──────────────────────────────
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _showPhotoDialog(context),
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 36,
                                    backgroundColor: const Color(0xFFE8EEF1),
                                    backgroundImage:
                                        _photoUrl != null &&
                                            _photoUrl!.isNotEmpty
                                        ? AssetImage(_photoUrl!)
                                        : null,
                                    child:
                                        _photoUrl == null || _photoUrl!.isEmpty
                                        ? const Icon(
                                            Icons.business,
                                            color: Color(0xFF1B3C53),
                                            size: 36,
                                          )
                                        : null,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF1B3C53),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.edit,
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _nomEntreprise,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1B3C53),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    FirebaseAuth.instance.currentUser?.email ??
                                        '',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.logout,
                                color: Color(0xFF1B3C53),
                              ),
                              onPressed: () async {
                                await FirebaseAuth.instance.signOut();
                                if (mounted) {
                                  Navigator.of(
                                    context,
                                  ).popUntil((r) => r.isFirst);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildStatsRowFormation(),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: size.height * headerHeightFraction - overlap + 190,
                ),
              ],
            ),
          ),
          // TabBar collante
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              TabBar(
                indicatorColor: const Color(0xFF1B3C53),
                labelColor: const Color(0xFF1B3C53),
                unselectedLabelColor: Colors.grey,
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: 'Inscriptions reçues'),
                  Tab(text: 'Mes formations'),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(children: [_InscriptionsTab(), _MesFormationsTab()]),
      ),
    );
  }

  // ── Stats rapides ──────────────────────────────────────────────────────────

  Widget _buildStatsRow() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Row(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('candidatures')
                .where('entrepriseId', isEqualTo: uid)
                .where('statut', isEqualTo: 'en attente')
                .snapshots(),
            builder: (context, snap) => _StatCard(
              label: 'En attente',
              value: '${snap.data?.docs.length ?? 0}',
              icon: Icons.hourglass_empty,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('offres')
                .where('entrepriseId', isEqualTo: uid)
                .where('actif', isEqualTo: true)
                .snapshots(),
            builder: (context, snap) => _StatCard(
              label: 'Offres actives',
              value: '${snap.data?.docs.length ?? 0}',
              icon: Icons.work,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('candidatures')
                .where('entrepriseId', isEqualTo: uid)
                .where('statut', isEqualTo: 'accepté')
                .snapshots(),
            builder: (context, snap) => _StatCard(
              label: 'Acceptés',
              value: '${snap.data?.docs.length ?? 0}',
              icon: Icons.check_circle,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRowFormation() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return Row(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('inscriptions')
                .where('entrepriseId', isEqualTo: uid)
                .where('statut', isEqualTo: 'en attente')
                .snapshots(),
            builder: (context, snap) => _StatCard(
              label: 'En attente',
              value: '${snap.data?.docs.length ?? 0}',
              icon: Icons.hourglass_empty,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('formations')
                .where('entrepriseId', isEqualTo: uid)
                .where('actif', isEqualTo: true)
                .snapshots(),
            builder: (context, snap) => _StatCard(
              label: 'Formations actives',
              value: '${snap.data?.docs.length ?? 0}',
              icon: Icons.school,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('inscriptions')
                .where('entrepriseId', isEqualTo: uid)
                .where('statut', isEqualTo: 'accepté')
                .snapshots(),
            builder: (context, snap) => _StatCard(
              label: 'Acceptés',
              value: '${snap.data?.docs.length ?? 0}',
              icon: Icons.check_circle,
            ),
          ),
        ),
      ],
    );
  }

  // ── Dialog photo ───────────────────────────────────────────────────────────

  void _showPhotoDialog(BuildContext context) {
    final pathCtrl = TextEditingController(text: _photoUrl ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Photo de l'entreprise",
          style: TextStyle(
            color: Color(0xFF1B3C53),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Entrez le chemin de votre image (assets/...)',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: pathCtrl,
              decoration: InputDecoration(
                labelText: "Chemin de l'image",
                hintText: 'assets/images/logo.png',
                prefixIcon: const Icon(Icons.image, color: Color(0xFF1B3C53)),
                filled: true,
                fillColor: const Color(0xFFF9F3EF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF1B3C53),
                    width: 2,
                  ),
                ),
              ),
            ),
            // Prévisualisation
            const SizedBox(height: 12),
            if (_photoUrl != null && _photoUrl!.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    _photoUrl!,
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 80,
                      width: 80,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B3C53),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .update({'photoUrl': pathCtrl.text.trim()});
                if (mounted) {
                  setState(() => _photoUrl = pathCtrl.text.trim());
                }
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Enregistrer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ── Bottom sheet publier offre ─────────────────────────────────────────────

  void _showPublierOffreDialog(BuildContext context) {
    final titreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final salaireCtrl = TextEditingController();
    final competencesCtrl = TextEditingController();
    String typeOffre = 'Stage';
    String niveauExp = 'Débutant';
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    Uint8List? selectedOfferImageBytes;
    String? selectedOfferImageName;

    Future<String?> uploadOfferImage(String uid) async {
      if (selectedOfferImageBytes == null) return null;

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ext =
          (selectedOfferImageName?.split('.').last.toLowerCase() ?? 'jpg');
      final ref = FirebaseStorage.instance
          .ref()
          .child('offres')
          .child(uid)
          .child('offre_$timestamp.$ext');

      await ref.putData(
        selectedOfferImageBytes!,
        SettableMetadata(contentType: 'image/$ext'),
      );
      return ref.getDownloadURL();
    }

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
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // En-tête
                  Row(
                    children: const [
                      Icon(
                        Icons.work_outline,
                        color: Color(0xFF1B3C53),
                        size: 28,
                      ),
                      SizedBox(width: 10),
                      Text(
                        "Publier une offre d'emploi",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B3C53),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _sheetField(
                    'Titre du poste',
                    'Ex: Développeur Flutter',
                    Icons.title,
                    titreCtrl,
                  ),
                  const SizedBox(height: 16),

                  _sheetField(
                    'Entreprise',
                    _nomEntreprise,
                    Icons.business,
                    TextEditingController(text: _nomEntreprise),
                    readOnly: true,
                  ),
                  const SizedBox(height: 16),

                  _sheetField(
                    'Localisation',
                    'Ex: Dakar, Sénégal',
                    Icons.location_on,
                    locationCtrl,
                  ),
                  const SizedBox(height: 16),

                  _sheetDropdown(
                    'Type de contrat',
                    typeOffre,
                    ['Stage', 'CDD', 'CDI', 'Freelance'],
                    (v) => setModalState(() => typeOffre = v ?? 'Stage'),
                  ),
                  const SizedBox(height: 16),

                  _sheetDropdown(
                    "Niveau d'expérience",
                    niveauExp,
                    ['Débutant', 'Intermédiaire', 'Expérimenté'],
                    (v) => setModalState(() => niveauExp = v ?? 'Débutant'),
                  ),
                  const SizedBox(height: 16),

                  _sheetField(
                    'Salaire (optionnel)',
                    'Ex: 300 000 - 500 000 FCFA',
                    Icons.attach_money,
                    salaireCtrl,
                    required: false,
                  ),
                  const SizedBox(height: 16),

                  _sheetField(
                    'Compétences requises',
                    'Ex: Flutter, Firebase (séparées par virgule)',
                    Icons.stars,
                    competencesCtrl,
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Image de l\'offre (optionnel)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1B3C53),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      final file = await openFile(
                        acceptedTypeGroups: const [
                          XTypeGroup(
                            label: 'images',
                            extensions: ['jpg', 'jpeg', 'png', 'webp'],
                          ),
                        ],
                      );
                      if (file == null) return;
                      final bytes = await file.readAsBytes();
                      setModalState(() {
                        selectedOfferImageBytes = bytes;
                        selectedOfferImageName = file.name.isEmpty
                            ? 'image'
                            : file.name;
                      });
                    },
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      width: double.infinity,
                      height: 170,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: const Color(0xFFD3D3D3),
                          width: 1.5,
                        ),
                      ),
                      child: selectedOfferImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.memory(
                                selectedOfferImageBytes!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  color: Color(0xFF1B3C53),
                                  size: 36,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Selectionner une image locale',
                                  style: TextStyle(
                                    color: Color(0xFF1B3C53),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (selectedOfferImageName != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      selectedOfferImageName!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Description multiline
                  const Text(
                    'Description du poste',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1B3C53),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 5,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Champ requis' : null,
                    decoration: InputDecoration(
                      hintText: 'Décrivez les missions, responsabilités...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      contentPadding: const EdgeInsets.all(15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFD3D3D3),
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFFD3D3D3),
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: const BorderSide(
                          color: Color(0xFF1B3C53),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Boutons style PublishJobPage
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF1B3C53)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text(
                            'Annuler',
                            style: TextStyle(color: Color(0xFF1B3C53)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B3C53),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: isLoading
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isLoading = true);
                                  final uid =
                                      FirebaseAuth.instance.currentUser?.uid;
                                  if (uid == null) {
                                    setModalState(() => isLoading = false);
                                    return;
                                  }
                                  final skills = competencesCtrl.text
                                      .split(',')
                                      .map((s) => s.trim())
                                      .where((s) => s.isNotEmpty)
                                      .toList();
                                  final offerImageUrl = await uploadOfferImage(
                                    uid,
                                  );

                                  await FirebaseFirestore.instance
                                      .collection('offres')
                                      .add({
                                        'titre': titreCtrl.text.trim(),
                                        'location': locationCtrl.text.trim(),
                                        'type': typeOffre,
                                        'niveauExp': niveauExp,
                                        'salaire': salaireCtrl.text.trim(),
                                        'competences': skills,
                                        'description': descCtrl.text.trim(),
                                        'entrepriseId': uid,
                                        'entrepriseNom': _nomEntreprise,
                                        'entreprisePhoto': _photoUrl ?? '',
                                        'offreImageUrl': offerImageUrl ?? '',
                                        'publishedDate':
                                            FieldValue.serverTimestamp(),
                                        'actif': true,
                                      });
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✅ Offre publiée !'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                },
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Publier',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _sheetField(
    String label,
    String hint,
    IconData icon,
    TextEditingController ctrl, {
    bool required = true,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1B3C53),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          readOnly: readOnly,
          validator: required
              ? (v) => v == null || v.isEmpty ? 'Champ requis' : null
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            suffixIcon: Icon(icon, color: const Color(0xFF1B3C53)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFFD3D3D3),
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFFD3D3D3),
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFF1B3C53), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  void _showPublierFormationDialog(BuildContext context) {
    final titreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final durationCtrl = TextEditingController();
    final certiCtrl = TextEditingController();
    final competencesCtrl = TextEditingController();
    String niveau = 'Licence';
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;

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
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ajouter une formation',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B3C53),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sheetField(
                    'Titre de la formation',
                    'Ex: Développement Flutter',
                    Icons.school,
                    titreCtrl,
                  ),
                  const SizedBox(height: 16),
                  _sheetField(
                    'Description',
                    'Description détaillée',
                    Icons.description,
                    descCtrl,
                  ),
                  const SizedBox(height: 16),
                  _sheetField('Durée', 'Ex: 3 mois', Icons.timer, durationCtrl),
                  const SizedBox(height: 16),
                  _sheetDropdown(
                    'Niveau',
                    niveau,
                    ['Licence', 'Master', 'Doctorat', 'BTS', 'Formation pro'],
                    (val) => setModalState(() => niveau = val ?? 'Licence'),
                  ),
                  const SizedBox(height: 16),
                  _sheetField(
                    'Compétences (séparées par ,)',
                    'Ex: Flutter, Dart, Firebase',
                    Icons.code,
                    competencesCtrl,
                  ),
                  const SizedBox(height: 16),
                  _sheetField(
                    'Certification',
                    'Ex: Certificat délivré',
                    Icons.card_membership,
                    certiCtrl,
                    required: false,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B3C53),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setModalState(() => isLoading = true);
                              final uid =
                                  FirebaseAuth.instance.currentUser?.uid;
                              if (uid != null) {
                                final competences = competencesCtrl.text
                                    .split(',')
                                    .map((c) => c.trim())
                                    .toList();
                                await FirebaseFirestore.instance
                                    .collection('formations')
                                    .add({
                                      'entrepriseId': uid,
                                      'titre': titreCtrl.text.trim(),
                                      'description': descCtrl.text.trim(),
                                      'duree': durationCtrl.text.trim(),
                                      'niveau': niveau,
                                      'competences': competences,
                                      'certification': certiCtrl.text.trim(),
                                      'dateCreation':
                                          FieldValue.serverTimestamp(),
                                      'actif': true,
                                    });
                              }
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Publier la formation',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sheetDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1B3C53),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFFD3D3D3),
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: Color(0xFFD3D3D3),
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFF1B3C53), width: 2),
            ),
          ),
          items: items
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ─── Sticky TabBar delegate ──────────────────────────────────────────────────

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _StickyTabBarDelegate(this.tabBar);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Container(color: const Color(0xFFF9F3EF), child: tabBar);

  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  bool shouldRebuild(_StickyTabBarDelegate old) => false;
}

// ─── Stat Card ───────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF1B3C53), size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B3C53),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Onglet Candidatures ─────────────────────────────────────────────────────

class _CandidaturesTab extends StatelessWidget {
  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('candidatures')
          .where('entrepriseId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = (snapshot.data?.docs ?? []).toList();
        if (snapshot.hasError && docs.isEmpty) {
          return _emptyState(
            Icons.wifi_off_rounded,
            'Erreur de chargement',
            '${snapshot.error}',
          );
        }
        if (docs.isEmpty) {
          return _emptyState(
            Icons.inbox_outlined,
            'Aucune candidature reçue',
            'Les candidatures apparaîtront ici',
          );
        }
        docs.sort((a, b) {
          final ad = (a.data() as Map<String, dynamic>)['dateSoumission'];
          final bd = (b.data() as Map<String, dynamic>)['dateSoumission'];
          return _readDate(bd).compareTo(_readDate(ad));
        });
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return _CandidatureCard(data: data, docId: docs[index].id);
          },
        );
      },
    );
  }
}

class _CandidatureCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  const _CandidatureCard({required this.data, required this.docId});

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

  @override
  Widget build(BuildContext context) {
    final status = data['statut'] ?? 'en attente';
    final canContact =
        status == 'en attente' ||
        status == 'acceptÃ©' ||
        status == 'accepté' ||
        status == 'accepte';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE8EEF1),
                  radius: 22,
                  child: Text(
                    (data['candidatNom'] ?? 'C')[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF1B3C53),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['candidatNom'] ?? 'Candidat inconnu',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Pour : ${data['offreTitre'] ?? 'N/A'}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: _statusColor(status),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (data['message'] != null) ...[
              const SizedBox(height: 10),
              Text(
                data['message'],
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (status == 'en attente') ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => _updateStatut(docId, 'refusé'),
                    child: const Text('Refuser'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1B3C53),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => _updateStatut(docId, 'accepté'),
                    child: const Text(
                      'Accepter',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
            if (canContact) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [ContactCandidatButton(candidatureData: data)],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatut(String docId, String statut) async {
    await FirebaseFirestore.instance
        .collection('candidatures')
        .doc(docId)
        .update({'statut': statut});
  }
}

// ─── Onglet Offres ────────────────────────────────────────────────────────────

class _OffresTab extends StatelessWidget {
  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return _emptyState(
        Icons.warning_rounded,
        'Authentification requise',
        'Veuillez vous reconnecter',
      );
    }
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('offres')
          .where('entrepriseId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _emptyState(
            Icons.wifi_off_rounded,
            'Erreur de chargement',
            '${snapshot.error}',
          );
        }
        final docs = (snapshot.data?.docs ?? []).toList();
        if (docs.isEmpty) {
          return _emptyState(
            Icons.work_outline,
            'Aucune offre publiée',
            'Utilisez le bouton + pour publier votre première offre',
          );
        }
        docs.sort((a, b) {
          final ad = (a.data() as Map<String, dynamic>)['publishedDate'];
          final bd = (b.data() as Map<String, dynamic>)['publishedDate'];
          return _readDate(bd).compareTo(_readDate(ad));
        });
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return _OffreCard(data: data, docId: docs[index].id);
          },
        );
      },
    );
  }
}

class _OffreCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  const _OffreCard({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    final bool actif = data['actif'] ?? true;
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
            offset: const Offset(0, 3),
          ),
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
                  child: Text(
                    data['titre'] ?? 'Sans titre',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Switch(
                  value: actif,
                  activeColor: const Color(0xFF1B3C53),
                  onChanged: (val) => FirebaseFirestore.instance
                      .collection('offres')
                      .doc(docId)
                      .update({'actif': val}),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  data['location'] ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EEF1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    data['type'] ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1B3C53),
                    ),
                  ),
                ),
                if (data['niveauExp'] != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      data['niveauExp'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              data['description'] ?? '',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (competences.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: competences
                    .map(
                      (c) => Chip(
                        label: Text(
                          c.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF1B3C53),
                          ),
                        ),
                        backgroundColor: const Color(0xFFE8EEF1),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (data['salaire'] != null && data['salaire'] != '') ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.attach_money,
                    size: 14,
                    color: Color(0xFF1B3C53),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    data['salaire'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1B3C53),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  actif ? '🟢 Active' : '🔴 Inactive',
                  style: TextStyle(
                    fontSize: 12,
                    color: actif ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => _confirmerSuppression(context, docId),
                  child: const Text(
                    'Supprimer',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmerSuppression(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Supprimer l'offre ?"),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('offres')
                  .doc(docId)
                  .delete();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Inscriptions pour les formations ───────────────────────────────────────

class _InscriptionsTab extends StatefulWidget {
  const _InscriptionsTab({Key? key}) : super(key: key);

  @override
  State<_InscriptionsTab> createState() => _InscriptionsTabState();
}

class _InscriptionsTabState extends State<_InscriptionsTab> {
  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return _emptyState(
        Icons.warning_rounded,
        'Authentification requise',
        'Veuillez vous reconnecter',
      );
    }
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('inscriptions')
          .where('entrepriseId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _emptyState(
            Icons.wifi_off_rounded,
            'Erreur de chargement',
            '${snapshot.error}',
          );
        }
        final docs = (snapshot.data?.docs ?? []).toList();
        if (docs.isEmpty) {
          return _emptyState(
            Icons.inbox_outlined,
            'Aucune inscription',
            'Les demandes d\'inscription apparaîtront ici',
          );
        }
        docs.sort((a, b) {
          final ad = (a.data() as Map<String, dynamic>)['dateSoumission'];
          final bd = (b.data() as Map<String, dynamic>)['dateSoumission'];
          return _readDate(bd).compareTo(_readDate(ad));
        });
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final docId = docs[index].id;
            return _InscriptionCard(
              data: data,
              docId: docId,
              onUpdate: () => setState(() {}),
            );
          },
        );
      },
    );
  }
}

class _InscriptionCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;
  final VoidCallback? onUpdate;
  const _InscriptionCard({
    required this.data,
    required this.docId,
    this.onUpdate,
  });

  @override
  State<_InscriptionCard> createState() => _InscriptionCardState();
}

class _InscriptionCardState extends State<_InscriptionCard> {
  bool _isLoading = false;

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

  @override
  Widget build(BuildContext context) {
    final status = widget.data['statut'] ?? 'en attente';
    return Opacity(
      opacity: _isLoading ? 0.6 : 1.0,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFFE8EEF1),
                    radius: 22,
                    child: Text(
                      ((widget.data['candidatNom'] as String?)?.isNotEmpty ??
                              false)
                          ? (widget.data['candidatNom'] as String)[0]
                                .toUpperCase()
                          : 'C',
                      style: const TextStyle(
                        color: Color(0xFF1B3C53),
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.data['candidatNom'] ?? 'Participant inconnu',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Pour : ${widget.data['formationTitre'] ?? 'N/A'}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: _statusColor(status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (widget.data['message'] != null) ...[
                const SizedBox(height: 10),
                Text(
                  widget.data['message'],
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (status == 'en attente') ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _isLoading
                          ? null
                          : () => _updateStatut('refusé'),
                      child: const Text('Refuser'),
                    ),
                    const SizedBox(width: 8),
                    _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1B3C53),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _updateStatut('accepté'),
                            child: const Text(
                              'Accepter',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateStatut(String statut) async {
    setState(() => _isLoading = true);
    try {
      await FirebaseFirestore.instance
          .collection('inscriptions')
          .doc(widget.docId)
          .update({'statut': statut});

      if (statut == 'accepté' && mounted) {
        try {
          final doc = await FirebaseFirestore.instance
              .collection('inscriptions')
              .doc(widget.docId)
              .get();
          final data = doc.data();
          if (data == null) return;
          String? toEmail = data['candidatEmail'];
          if ((toEmail == null || toEmail.isEmpty) &&
              data['candidatId'] != null) {
            final userDoc = await FirebaseFirestore.instance
                .collection('users')
                .doc(data['candidatId'])
                .get();
            toEmail = userDoc.data()?['email'];
          }
          final formationTitre = data['formationTitre'] ?? 'votre formation';
          if (toEmail != null && toEmail.isNotEmpty) {
            await _sendAcceptanceEmail(toEmail, formationTitre);
          }
        } catch (e) {
          print('Erreur en envoyant l\'email: $e');
        }
      }

      if (mounted) {
        setState(() => _isLoading = false);
        widget.onUpdate?.call();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    }
  }
}

Future<void> _sendAcceptanceEmail(String toEmail, String formationTitre) async {
  // Lire la configuration SMTP depuis Firestore (document: config/smtp)
  final cfgDoc = await FirebaseFirestore.instance
      .collection('config')
      .doc('smtp')
      .get();
  if (!cfgDoc.exists) return;
  final cfg = cfgDoc.data();
  if (cfg == null) return;
  final host = cfg['host'] as String?;
  final port =
      (cfg['port'] as int?) ??
      (cfg['port'] is String ? int.tryParse(cfg['port']) : null) ??
      587;
  final username = cfg['username'] as String?;
  final password = cfg['password'] as String?;
  final from = cfg['from'] as String? ?? username;
  if (host == null || username == null || password == null || from == null)
    return;

  final smtpServer = SmtpServer(
    host,
    port: port,
    username: username,
    password: password,
    ignoreBadCertificate: true,
  );

  final message = Message()
    ..from = Address(from, cfg['fromName'] ?? 'Outwarr')
    ..recipients.add(toEmail)
    ..subject = 'Inscription acceptée — $formationTitre'
    ..text =
        'Votre inscription à "$formationTitre" a été acceptée. Nous vous contacterons avec les prochaines étapes.'
    ..html =
        '<p>Bonjour,</p><p>Votre inscription à "<strong>$formationTitre</strong>" a été <strong>acceptée</strong>.</p><p>Merci.</p>';

  try {
    final sendReport = await send(message, smtpServer);
    print('Message envoyé: ' + sendReport.toString());
  } on MailerException catch (e) {
    print('Erreur Mailer: $e');
  } catch (e) {
    print('Erreur en envoyant email: $e');
  }
}

class _MesFormationsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return _emptyState(
        Icons.warning_rounded,
        'Authentification requise',
        'Veuillez vous reconnecter',
      );
    }
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('formations')
          .where('entrepriseId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _emptyState(
            Icons.wifi_off_rounded,
            'Erreur de chargement',
            '${snapshot.error}',
          );
        }
        final docs = (snapshot.data?.docs ?? []).toList();
        if (docs.isEmpty) {
          return _emptyState(
            Icons.school_outlined,
            'Aucune formation publiée',
            'Utilisez le bouton + pour ajouter votre première formation',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return _FormationCard(data: data, docId: docs[index].id);
          },
        );
      },
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

Widget _emptyState(IconData icon, String title, String subtitle) {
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
          style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

// ─── Pages ────────────────────────────────────────────────────────────────────

class _FormationPage extends StatefulWidget {
  const _FormationPage();

  @override
  State<_FormationPage> createState() => _FormationPageState();
}

class _FormationPageState extends State<_FormationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: const Color(0xFFF9F3EF),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8.0,
                  horizontal: 16,
                ),
                child: Row(
                  children: const [
                    Icon(Icons.school, color: Color(0xFF1B3C53)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Formation — mêmes fonctionnalités que Offres',
                        style: TextStyle(
                          color: Color(0xFF1B3C53),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF1B3C53),
                labelColor: const Color(0xFF1B3C53),
                unselectedLabelColor: Colors.grey,
                indicatorWeight: 3,
                tabs: const [
                  Tab(text: 'Inscriptions reçues'),
                  Tab(text: 'Mes formations'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [_InscriptionsTab(), _MesFormationsTab()],
          ),
        ),
      ],
    );
  }
}

class _FormationCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;
  const _FormationCard({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    final bool actif = data['actif'] ?? true;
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
            offset: const Offset(0, 3),
          ),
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
                  child: Text(
                    data['titre'] ?? 'Sans titre',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Switch(
                  value: actif,
                  activeColor: const Color(0xFF1B3C53),
                  onChanged: (val) => FirebaseFirestore.instance
                      .collection('formations')
                      .doc(docId)
                      .update({'actif': val}),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                Text(
                  data['duree'] ?? '',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EEF1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    data['niveau'] ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1B3C53),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              data['description'] ?? '',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (competences.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: competences
                    .map(
                      (c) => Chip(
                        label: Text(
                          c.toString(),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF1B3C53),
                          ),
                        ),
                        backgroundColor: const Color(0xFFE8EEF1),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                    .toList(),
              ),
            ],
            if (data['certification'] != null &&
                data['certification'] != '') ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.card_membership,
                    size: 14,
                    color: Color(0xFF1B3C53),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    data['certification'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF1B3C53),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  actif ? '🟢 Active' : '🔴 Inactive',
                  style: TextStyle(
                    fontSize: 12,
                    color: actif ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () => _confirmerSuppression(context, docId),
                  child: const Text(
                    'Supprimer',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmerSuppression(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Supprimer la formation ?"),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              // Supprimer d'abord toutes les inscriptions pour cette formation
              final inscriptions = await FirebaseFirestore.instance
                  .collection('inscriptions')
                  .where('formationId', isEqualTo: docId)
                  .get();

              for (var doc in inscriptions.docs) {
                await doc.reference.delete();
              }

              // Puis supprimer la formation
              await FirebaseFirestore.instance
                  .collection('formations')
                  .doc(docId)
                  .delete();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const MessageriesPage();
  }
}

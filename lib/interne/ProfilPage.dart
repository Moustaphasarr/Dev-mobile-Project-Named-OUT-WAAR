import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:outwarr/interne/EditProfilPage.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({Key? key}) : super(key: key);

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage>
    with SingleTickerProviderStateMixin {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color navyLight = Color(0xFF2A5470);
  static const Color accent = Color(0xFFD4956A);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    if (mounted) {
      setState(() {
        _userData = doc.data();
        _isLoading = false;
      });
      _animController.forward();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // ── Ouvre EditProfilPage et recharge si modifié ──────────────────────────

  Future<void> _openEdit() async {
    if (_userData == null) return;
    final modified = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilPage(userData: _userData!),
      ),
    );
    if (modified == true) {
      // Recharge les données depuis Firestore
      setState(() => _isLoading = true);
      _animController.reset();
      await _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: navy))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 260,
                  pinned: true,
                  backgroundColor: navy,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.white),
                      onPressed: _openEdit,
                      tooltip: 'Modifier le profil',
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: _buildHeader(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTypeBadge(),
                            const SizedBox(height: 24),
                            _sectionTitle('Informations personnelles',
                                Icons.person_outline_rounded),
                            const SizedBox(height: 12),
                            _infoCard([
                              _infoRow(Icons.badge_outlined, 'Nom complet',
                                  '${_userData?['prenom'] ?? ''} ${_userData?['nom'] ?? ''}'),
                              _divider(),
                              _infoRow(Icons.email_outlined, 'Email',
                                  _userData?['email'] ?? '—'),
                              _divider(),
                              _infoRow(Icons.phone_outlined, 'Téléphone',
                                  _userData?['telephone'] ?? '—'),
                              _divider(),
                              _infoRow(
                                  Icons.location_city_outlined,
                                  'Ville',
                                  _userData?['ville'] ?? '—'),
                            ]),
                            const SizedBox(height: 24),
                            _sectionTitle(
                                'Formation', Icons.school_outlined),
                            const SizedBox(height: 12),
                            _infoCard([
                              _infoRow(
                                  Icons.account_balance_outlined,
                                  'Établissement',
                                  _userData?['etablissement'] ?? '—'),
                              _divider(),
                              _infoRow(
                                  Icons.workspace_premium_outlined,
                                  'Diplôme',
                                  _userData?['diplome'] ?? '—'),
                              _divider(),
                              _infoRow(Icons.info_outline_rounded,
                                  'Niveau / Info',
                                  _userData?['info'] ?? '—'),
                            ]),
                            const SizedBox(height: 24),
                            _sectionTitle('Compétences clés',
                                Icons.star_outline_rounded),
                            const SizedBox(height: 12),
                            _competencesCard(
                                _userData?['competencesCles'] ?? ''),
                            const SizedBox(height: 24),
                            _sectionTitle('Mon compte',
                                Icons.manage_accounts_outlined),
                            const SizedBox(height: 12),
                            _infoCard([
                              _infoRow(
                                Icons.calendar_today_outlined,
                                'Membre depuis',
                                _formatDate(_userData?['date_creer']),
                              ),
                              _divider(),
                              _infoRow(
                                Icons.verified_outlined,
                                'Profil complété',
                                (_userData?['profileComplete'] == true)
                                    ? 'Oui ✓'
                                    : 'Non',
                                valueColor:
                                    (_userData?['profileComplete'] == true)
                                        ? Colors.green
                                        : Colors.orange,
                              ),
                            ]),
                            const SizedBox(height: 24),

                            // ── Bouton modifier ──────────────────────────
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: navy,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(16)),
                                ),
                                icon: const Icon(Icons.edit_rounded,
                                    color: Colors.white),
                                label: const Text(
                                  'Modifier mon profil',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600),
                                ),
                                onPressed: _openEdit,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildLogoutButton(context),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    final prenom = _userData?['prenom'] ?? '';
    final nom = _userData?['nom'] ?? '';
    final initiales =
        '${prenom.isNotEmpty ? prenom[0] : ''}${nom.isNotEmpty ? nom[0] : ''}'
            .toUpperCase();
    final photoUrl = _userData?['photoUrl'];

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [navy, navyLight, Color(0xFF1A4A68)],
            ),
          ),
        ),
        Positioned(
          top: -40,
          right: -40,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05)),
          ),
        ),
        Positioned(
          bottom: 20,
          left: -30,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.04)),
          ),
        ),
        Positioned(
          bottom: 28,
          left: 0,
          right: 0,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 3),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.white.withOpacity(0.15),
                  backgroundImage:
                      (photoUrl != null && photoUrl.isNotEmpty)
                          ? AssetImage(photoUrl)
                          : null,
                  child: (photoUrl == null || photoUrl.isEmpty)
                      ? Text(initiales,
                          style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2))
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Text('$prenom $nom',
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5)),
              const SizedBox(height: 4),
              Text(_userData?['email'] ?? '',
                  style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.75))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeBadge() {
    final type = _userData?['entrepriseOuPersonnel'] ?? 'Personnel';
    final isEntreprise = type == 'Entreprise';
    return Center(
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isEntreprise
                ? [navy, navyLight]
                : [accent, const Color(0xFFC4845A)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
                color: (isEntreprise ? navy : accent).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                isEntreprise
                    ? Icons.business_rounded
                    : Icons.person_rounded,
                color: Colors.white,
                size: 18),
            const SizedBox(width: 8),
            Text(
              isEntreprise ? 'Compte Entreprise' : 'Compte Personnel',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: 0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: navy.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: navy, size: 20),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: navy,
                letterSpacing: 0.3)),
      ],
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: navy.withOpacity(0.07),
              blurRadius: 20,
              offset: const Offset(0, 6))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(children: children),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
                color: cream,
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: navy, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.5)),
                const SizedBox(height: 3),
                Text(value.isEmpty ? '—' : value,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color:
                            valueColor ?? const Color(0xFF1A2733))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(
      height: 1,
      indent: 58,
      endIndent: 18,
      color: Colors.grey.shade100);

  Widget _competencesCard(String competences) {
    final List<String> items = competences
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (items.isEmpty) {
      return _infoCard([
        _infoRow(Icons.star_border_rounded, 'Compétences', '—'),
      ]);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: navy.withOpacity(0.07),
              blurRadius: 20,
              offset: const Offset(0, 6))
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items.asMap().entries.map((entry) {
          final isFirst = entry.key == 0;
          return Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: isFirst
                  ? const LinearGradient(colors: [navy, navyLight])
                  : null,
              color: isFirst ? null : cream,
              borderRadius: BorderRadius.circular(30),
              border: isFirst
                  ? null
                  : Border.all(color: navy.withOpacity(0.2), width: 1),
            ),
            child: Text(entry.value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isFirst ? Colors.white : navy)),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red.shade400,
          side: BorderSide(color: Colors.red.shade200, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
        ),
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Se déconnecter',
            style:
                TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        onPressed: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('Déconnexion',
                  style: TextStyle(
                      color: navy, fontWeight: FontWeight.bold)),
              content: const Text(
                  'Êtes-vous sûr de vouloir vous déconnecter ?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Annuler')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Déconnecter',
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
          if (confirm == true) {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).popUntil((r) => r.isFirst);
            }
          }
        },
      ),
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return '—';
    try {
      final dt = (timestamp as dynamic).toDate() as DateTime;
      const mois = [
        '', 'jan', 'fév', 'mar', 'avr', 'mai', 'jun',
        'jul', 'aoû', 'sep', 'oct', 'nov', 'déc'
      ];
      return '${dt.day} ${mois[dt.month]} ${dt.year}';
    } catch (_) {
      return '—';
    }
  }
}
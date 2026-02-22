import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfilPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfilPage({Key? key, required this.userData}) : super(key: key);

  @override
  State<EditProfilPage> createState() => _EditProfilPageState();
}

class _EditProfilPageState extends State<EditProfilPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color navyLight = Color(0xFF2A5470);

  // Controllers
  late TextEditingController _prenomCtrl;
  late TextEditingController _nomCtrl;
  late TextEditingController _telephoneCtrl;
  late TextEditingController _villeCtrl;
  late TextEditingController _etablissementCtrl;
  late TextEditingController _diplomeCtrl;
  late TextEditingController _infoCtrl;
  late TextEditingController _competencesCtrl;
  late TextEditingController _photoUrlCtrl;

  @override
  void initState() {
    super.initState();
    final d = widget.userData;
    _prenomCtrl = TextEditingController(text: d['prenom'] ?? '');
    _nomCtrl = TextEditingController(text: d['nom'] ?? '');
    _telephoneCtrl = TextEditingController(text: d['telephone'] ?? '');
    _villeCtrl = TextEditingController(text: d['ville'] ?? '');
    _etablissementCtrl =
        TextEditingController(text: d['etablissement'] ?? '');
    _diplomeCtrl = TextEditingController(text: d['diplome'] ?? '');
    _infoCtrl = TextEditingController(text: d['info'] ?? '');
    _competencesCtrl =
        TextEditingController(text: d['competencesCles'] ?? '');
    _photoUrlCtrl = TextEditingController(text: d['photoUrl'] ?? '');
  }

  @override
  void dispose() {
    _prenomCtrl.dispose();
    _nomCtrl.dispose();
    _telephoneCtrl.dispose();
    _villeCtrl.dispose();
    _etablissementCtrl.dispose();
    _diplomeCtrl.dispose();
    _infoCtrl.dispose();
    _competencesCtrl.dispose();
    _photoUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'prenom': _prenomCtrl.text.trim(),
        'nom': _nomCtrl.text.trim(),
        'telephone': _telephoneCtrl.text.trim(),
        'ville': _villeCtrl.text.trim(),
        'etablissement': _etablissementCtrl.text.trim(),
        'diplome': _diplomeCtrl.text.trim(),
        'info': _infoCtrl.text.trim(),
        'competencesCles': _competencesCtrl.text.trim(),
        'photoUrl': _photoUrlCtrl.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Profil mis à jour avec succès !'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.pop(context, true); // true = données modifiées
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: CustomScrollView(
        slivers: [
          // ── AppBar ─────────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: navy,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Modifier le profil',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _isSaving
                    ? const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2),
                        ),
                      )
                    : TextButton(
                        onPressed: _save,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.5)),
                          ),
                          child: const Text(
                            'Sauvegarder',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),

          // ── Corps ──────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar preview
                    _buildAvatarPreview(),
                    const SizedBox(height: 28),

                    // ── Photo ──────────────────────────────────────────────
                    _sectionTitle('Photo de profil', Icons.photo_outlined),
                    const SizedBox(height: 12),
                    _buildCard([
                      _buildField(
                        controller: _photoUrlCtrl,
                        label: 'Chemin de l\'image',
                        hint: 'assets/images/photo.png',
                        icon: Icons.image_outlined,
                        required: false,
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ── Infos personnelles ─────────────────────────────────
                    _sectionTitle(
                        'Informations personnelles', Icons.person_outline),
                    const SizedBox(height: 12),
                    _buildCard([
                      _buildField(
                        controller: _prenomCtrl,
                        label: 'Prénom',
                        hint: 'Votre prénom',
                        icon: Icons.badge_outlined,
                      ),
                      _cardDivider(),
                      _buildField(
                        controller: _nomCtrl,
                        label: 'Nom',
                        hint: 'Votre nom',
                        icon: Icons.badge_outlined,
                      ),
                      _cardDivider(),
                      _buildField(
                        controller: _telephoneCtrl,
                        label: 'Téléphone',
                        hint: '7X XXX XX XX',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      _cardDivider(),
                      _buildField(
                        controller: _villeCtrl,
                        label: 'Ville',
                        hint: 'Ex: Dakar',
                        icon: Icons.location_city_outlined,
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ── Formation ──────────────────────────────────────────
                    _sectionTitle('Formation', Icons.school_outlined),
                    const SizedBox(height: 12),
                    _buildCard([
                      _buildField(
                        controller: _etablissementCtrl,
                        label: 'Établissement',
                        hint: 'Ex: UGB, UCAD...',
                        icon: Icons.account_balance_outlined,
                      ),
                      _cardDivider(),
                      _buildField(
                        controller: _diplomeCtrl,
                        label: 'Diplôme',
                        hint: 'Ex: Licence, Master...',
                        icon: Icons.workspace_premium_outlined,
                      ),
                      _cardDivider(),
                      _buildField(
                        controller: _infoCtrl,
                        label: 'Niveau / Info complémentaire',
                        hint: 'Ex: 3ème année, maîtres...',
                        icon: Icons.info_outline,
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // ── Compétences ────────────────────────────────────────
                    _sectionTitle(
                        'Compétences clés', Icons.star_outline_rounded),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 12),
                      child: Text(
                        'Séparez les compétences par des virgules',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ),
                    _buildCard([
                      _buildField(
                        controller: _competencesCtrl,
                        label: 'Compétences',
                        hint: 'Ex: Flutter, Firebase, Dart...',
                        icon: Icons.stars_outlined,
                        maxLines: 3,
                        required: false,
                      ),
                    ]),
                    const SizedBox(height: 32),

                    // ── Bouton save principal ──────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_rounded,
                                      color: Colors.white),
                                  SizedBox(width: 8),
                                  Text(
                                    'Enregistrer les modifications',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Avatar preview ─────────────────────────────────────────────────────────

  Widget _buildAvatarPreview() {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [navy, navyLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              boxShadow: [
                BoxShadow(
                    color: navy.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8))
              ],
            ),
            child: _photoUrlCtrl.text.isNotEmpty
                ? ClipOval(
                    child: Image.asset(
                      _photoUrlCtrl.text,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _defaultAvatar(),
                    ),
                  )
                : _defaultAvatar(),
          ),
        ],
      ),
    );
  }

  Widget _defaultAvatar() {
    final initiales =
        '${_prenomCtrl.text.isNotEmpty ? _prenomCtrl.text[0] : ''}${_nomCtrl.text.isNotEmpty ? _nomCtrl.text[0] : ''}'
            .toUpperCase();
    return Center(
      child: Text(
        initiales.isEmpty ? '?' : initiales,
        style: const TextStyle(
            fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  // ── Section title ──────────────────────────────────────────────────────────

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: navy.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: navy, size: 18),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ],
    );
  }

  // ── Card wrapper ───────────────────────────────────────────────────────────

  Widget _buildCard(List<Widget> children) {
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
      child: Column(children: children),
    );
  }

  Widget _cardDivider() => Divider(
      height: 1, indent: 54, endIndent: 18, color: Colors.grey.shade100);

  // ── Champ texte ────────────────────────────────────────────────────────────

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: required
            ? (v) => v == null || v.isEmpty ? 'Champ requis' : null
            : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle:
              TextStyle(color: navy.withOpacity(0.7), fontSize: 13),
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: Icon(icon, color: navy.withOpacity(0.6), size: 20),
          border: InputBorder.none,
          focusedBorder: UnderlineInputBorder(
            borderSide:
                BorderSide(color: navy.withOpacity(0.3), width: 1),
          ),
          enabledBorder: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        ),
      ),
    );
  }
}
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:outwarr/Inscription/Home_Header.dart';
import 'package:outwarr/Inscription/button.dart';

class PublishInternshipPage extends StatefulWidget {
  const PublishInternshipPage({super.key});

  @override
  State<PublishInternshipPage> createState() => _PublishInternshipPageState();
}

class _PublishInternshipPageState extends State<PublishInternshipPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _durationController = TextEditingController();
  final _stipendController = TextEditingController();
  final _skillsController = TextEditingController();

  String _selectedInternshipType = 'Stage académique';
  bool _isLoading = false;
  Uint8List? _selectedOfferImageBytes;
  String? _selectedOfferImageName;

  static const Color navy = Color(0xFF1B3C53);
  static const Color cream = Color(0xFFF9F3EF);

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _durationController.dispose();
    _stipendController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  Future<void> _publishInternship() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Utilisateur non connecté');

      // Récupérer les infos de l'utilisateur connecté
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;

      // Compétences → liste
      List<String> skills = _skillsController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      final uploadedOfferImageUrl = await _uploadOfferImage(user.uid);

      // ─── Sauvegarde dans la collection "offres" ──────────────────────────
      await FirebaseFirestore.instance.collection('offres').add({
        // Champs principaux (compatibles avec RecherchePage & AcceuilEntreprise)
        'titre': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'type': 'Stage', // Toujours "Stage" pour filtrer facilement
        'typeStage': _selectedInternshipType, // Sous-type précis
        'duree': _durationController.text.trim(),
        'salaire': _stipendController.text.trim(),
        'competences': skills,

        // Méta-données
        'entrepriseId': user.uid,
        'entrepriseEmail': userData['email'] ?? user.email ?? '',
        'entrepriseNom': _companyController.text.trim().isNotEmpty
            ? _companyController.text.trim()
            : '${userData['prenom'] ?? ''} ${userData['nom'] ?? ''}'.trim(),
        'entreprisePhoto': userData['photoUrl'] ?? '',
        'offreImageUrl': uploadedOfferImageUrl ?? '',

        // Timestamps & statut
        'publishedDate': FieldValue.serverTimestamp(),
        'actif': true,
        'niveauExp': 'Débutant', // valeur par défaut pour les stages
      });
      // ────────────────────────────────────────────────────────────────────

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Offre de stage publiée avec succès !'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur : $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickOfferImage() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'images', extensions: ['jpg', 'jpeg', 'png', 'webp']),
      ],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _selectedOfferImageBytes = bytes;
      _selectedOfferImageName = file.name.isEmpty ? 'image' : file.name;
    });
  }

  Future<String?> _uploadOfferImage(String uid) async {
    if (_selectedOfferImageBytes == null) return null;

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ext =
        (_selectedOfferImageName?.split('.').last.toLowerCase() ?? 'jpg');
    final ref = FirebaseStorage.instance
        .ref()
        .child('offres')
        .child(uid)
        .child('offre_$timestamp.$ext');

    await ref.putData(
      _selectedOfferImageBytes!,
      SettableMetadata(contentType: 'image/$ext'),
    );
    return ref.getDownloadURL();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.35;
    const double overlap = 60;

    return Scaffold(
      backgroundColor: cream,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: navy))
          : SingleChildScrollView(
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
                        color: cream,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Titre de la page ───────────────────────────
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: navy.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.school_rounded,
                                    color: navy,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    "Publier une offre de stage",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: navy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Text(
                                'Sera enregistrée dans la collection "offres"',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // ── Titre du stage ─────────────────────────────
                            _buildTextField(
                              'Titre du stage',
                              'Ex: Stage en développement web',
                              Icons.school,
                              _titleController,
                            ),
                            const SizedBox(height: 20),

                            // ── Entreprise ─────────────────────────────────
                            _buildTextField(
                              'Entreprise / Organisation',
                              'Nom de votre entreprise',
                              Icons.business,
                              _companyController,
                            ),
                            const SizedBox(height: 20),

                            // ── Description ────────────────────────────────
                            _buildMultilineTextField(
                              'Description du stage',
                              'Décrivez les missions, objectifs et contexte du stage...',
                              _descriptionController,
                            ),
                            const SizedBox(height: 20),

                            // ── Localisation ───────────────────────────────
                            _buildTextField(
                              'Localisation',
                              'Ex: Dakar, Sénégal',
                              Icons.location_on,
                              _locationController,
                            ),
                            const SizedBox(height: 20),

                            // ── Type de stage ──────────────────────────────
                            _buildDropdown(
                              'Type de stage',
                              _selectedInternshipType,
                              [
                                'Stage académique',
                                'Stage professionnel',
                                "Stage de fin d'études",
                                "Stage d'été",
                              ],
                              (value) => setState(
                                () => _selectedInternshipType = value!,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // ── Durée ──────────────────────────────────────
                            _buildTextField(
                              'Durée',
                              'Ex: 3 mois, 6 mois',
                              Icons.access_time,
                              _durationController,
                            ),
                            const SizedBox(height: 20),

                            // ── Indemnité ──────────────────────────────────
                            _buildTextField(
                              'Indemnité (optionnel)',
                              'Ex: 50 000 FCFA/mois ou Non rémunéré',
                              Icons.attach_money_rounded,
                              _stipendController,
                              required: false,
                            ),
                            const SizedBox(height: 20),

                            // ── Compétences ────────────────────────────────
                            _buildTextField(
                              'Compétences requises',
                              'Ex: HTML, CSS, JavaScript (séparées par des virgules)',
                              Icons.stars_rounded,
                              _skillsController,
                            ),
                            const SizedBox(height: 20),
                            _buildOfferImagePicker(),
                            const SizedBox(height: 32),

                            // ── Récapitulatif visuel ───────────────────────
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: navy.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: navy.withOpacity(0.15),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: navy,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'L\'offre sera publiée dans la collection "offres" avec le type "Stage" et sera visible dans la recherche.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: navy.withOpacity(0.8),
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),

                            // ── Boutons ────────────────────────────────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularNextButton(
                                  text: "Annuler",
                                  icon: Icons.close,
                                  onPressed: () => Navigator.pop(context),
                                  backgroundColor: const Color(0xFF283A4F),
                                  iconColor: Colors.white,
                                  textColor: const Color(0xFF283A4F),
                                ),
                                const SizedBox(width: 80),
                                CircularNextButton(
                                  text: "Publier",
                                  icon: Icons.check,
                                  onPressed: _publishInternship,
                                  backgroundColor: const Color(0xFF283A4F),
                                  iconColor: Colors.white,
                                  textColor: const Color(0xFF283A4F),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Espace minimum pour le Stack
                  SizedBox(
                    height: size.height * headerHeightFraction - overlap + 900,
                  ),
                ],
              ),
            ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _buildOfferImagePicker() {
    final hasImage = _selectedOfferImageBytes != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Image de l\'offre (optionnel)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickOfferImage,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: double.infinity,
            height: 170,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFD3D3D3), width: 1.5),
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      _selectedOfferImageBytes!,
                      fit: BoxFit.cover,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: navy,
                        size: 36,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Selectionner une image locale',
                        style: TextStyle(
                          color: navy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_selectedOfferImageName != null) ...[
          const SizedBox(height: 6),
          Text(
            _selectedOfferImageName!,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            suffixIcon: Icon(icon, color: navy),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.grey, width: 1),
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
              borderSide: const BorderSide(color: navy, width: 2),
            ),
          ),
          validator: required
              ? (v) => v == null || v.isEmpty ? 'Ce champ est requis' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildMultilineTextField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: navy,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.grey, width: 1),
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
              borderSide: const BorderSide(color: navy, width: 2),
            ),
          ),
          validator: (v) =>
              v == null || v.isEmpty ? 'Ce champ est requis' : null,
        ),
      ],
    );
  }

  Widget _buildDropdown(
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
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: navy,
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
              borderSide: const BorderSide(color: Colors.grey, width: 1),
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
              borderSide: const BorderSide(color: navy, width: 2),
            ),
          ),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

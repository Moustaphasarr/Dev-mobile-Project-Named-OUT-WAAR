import 'package:flutter/material.dart';
import 'Education.dart';
import 'Home_Header.dart';
import 'button.dart';
import '../services/save_data_service.dart';

class Status extends StatefulWidget {
  const Status({super.key});

  @override
  State<Status> createState() => _StatusState();
}

class _StatusState extends State<Status> {
  final _formKey = GlobalKey<FormState>();
  final _infoController = TextEditingController();
  String? _selectedType;

  @override
  void dispose() {
    _infoController.dispose();
    super.dispose();
  }

  void _navigateToNextPage() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    SaveDataService().saveStatusData(
      _selectedType ?? 'Personnel',
      _infoController.text.trim(),
    );

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const EducationPage()));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.35;
    const double overlap = 60;
    const double paddingHeight = 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F3EF),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            const HomeHeader(),
            Positioned(
              top: size.height * headerHeightFraction - overlap,
              left: 0,
              right: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 10,
                ),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F3EF),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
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
                      _buildTitleSection(),
                      const SizedBox(height: 30),
                      _buildDropdownField(hint: "Selectionner une option"),
                      const SizedBox(height: 50),
                      _buildMultilineTextField(
                        label: "Info",
                        hint: "Decrivez votre profil en quelques lignes...",
                      ),
                      const SizedBox(height: 60),
                      _buildNavigationButtons(context),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: size.height * headerHeightFraction + paddingHeight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitleSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            "Informations professionnel",
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B3C53),
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: 5),
        SizedBox(
          width: double.infinity,
          child: Text(
            "Status",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
              color: Color(0xFF1B3C53),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({required String hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Entreprise/Usage personnel",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedType,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 5,
            ),
          ),
          items: const [
            DropdownMenuItem(value: 'Entreprise', child: Text('Entreprise')),
            DropdownMenuItem(
              value: 'Personnel',
              child: Text('Usage personnel'),
            ),
          ],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Veuillez selectionner un statut";
            }
            return null;
          },
          onChanged: (String? newValue) {
            setState(() {
              _selectedType = newValue;
            });
          },
        ),
      ],
    );
  }

  Widget _buildMultilineTextField({
    required String label,
    required String hint,
  }) {
    return TextFormField(
      controller: _infoController,
      maxLines: 4,
      minLines: 4,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return "Ce champ est obligatoire";
        }
        if (value.trim().length < 10) {
          return "Veuillez ajouter plus de details";
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
      ),
    );
  }

  Widget _buildNavigationButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularNextButton(
          text: "Back",
          icon: Icons.arrow_back_outlined,
          onPressed: () => Navigator.of(context).pop(),
          backgroundColor: const Color(0xFF283A4F),
          iconColor: Colors.white,
          textColor: const Color(0xFF283A4F),
        ),
        const SizedBox(width: 80),
        CircularNextButton(
          text: "NEXT",
          icon: Icons.arrow_forward_outlined,
          onPressed: _navigateToNextPage,
          backgroundColor: const Color(0xFF283A4F),
          iconColor: Colors.white,
          textColor: const Color(0xFF283A4F),
        ),
      ],
    );
  }
}

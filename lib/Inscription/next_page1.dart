import 'package:flutter/material.dart';
import 'Home_Header.dart';
import 'Status.dart';
import 'button.dart';
import '../services/save_data_service.dart';

class NextPage1 extends StatefulWidget {
  const NextPage1({super.key});

  @override
  State<NextPage1> createState() => _NextPage1State();
}

class _NextPage1State extends State<NextPage1> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _navigateToNextPage() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    SaveDataService().saveNextPage1Data(
      _phoneController.text.trim(),
      _cityController.text.trim(),
    );

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const Status()));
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
                margin: const EdgeInsets.symmetric(horizontal: 25),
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
                      const Text(
                        "Informations personnelles",
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 50),
                      _buildLabeledField(
                        label: "Numero de telephone",
                        hint: "+221 77 XXX XX XX",
                        icon: Icons.ring_volume,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Le numero de telephone est obligatoire";
                          }
                          final digits = value.replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          );
                          if (digits.length < 9) {
                            return "Veuillez entrer un numero valide";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 40),
                      _buildLabeledField(
                        label: "Ville",
                        hint: "Dakar, Senegal",
                        icon: Icons.map,
                        controller: _cityController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "La ville est obligatoire";
                          }
                          if (value.trim().length < 2) {
                            return "Veuillez entrer une ville valide";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 25),
                      Row(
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
                          const SizedBox(width: 120),
                          CircularNextButton(
                            text: "Next",
                            icon: Icons.arrow_forward_outlined,
                            onPressed: _navigateToNextPage,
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
            SizedBox(
              height: size.height * headerHeightFraction + paddingHeight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabeledField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF283A4F),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          autovalidateMode: AutovalidateMode.onUserInteraction,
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
              borderSide: const BorderSide(color: Color(0xFF283A4F), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

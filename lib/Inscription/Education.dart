import 'package:flutter/material.dart';
import 'Home_Header.dart';
import 'Security.dart';
import 'button.dart';
import '../services/save_data_service.dart'; // AJOUTER

class EducationPage extends StatefulWidget {
  const EducationPage({super.key});

  @override
  State<EducationPage> createState() => _EducationPageState();
}

<<<<<<< HEAD
class _EducationPageState extends State<EducationPage> {
  final _formKey = GlobalKey<FormState>();
  final _diplomaController = TextEditingController();
  final _schoolController = TextEditingController();
  final _skillsController = TextEditingController();

  @override
  void dispose() {
    _diplomaController.dispose();
    _schoolController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _navigateToNextPage() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SecurityPage(),
      ),
    );
  }
=======

>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45

  @override
  Widget build(BuildContext context) {

    final diplomeController = TextEditingController();
    final etablissementController = TextEditingController();
    final competencesController = TextEditingController();
    final saveDataService = SaveDataService(); 

    void navigateToNextPage(BuildContext context) async{
        saveDataService.saveEducationData(
        diplomeController.text.trim(),
        etablissementController.text.trim(),
        competencesController.text.trim(),
      );

      await Future.delayed(Duration(milliseconds: 300));
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const SecurityPage(),
        ),
      );
  }

    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.35;
    const double overlap = 60;
    const double paddingHeight = 700;

<<<<<<< HEAD
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3EF),
      body: SingleChildScrollView(
        child: Stack(
=======
    const double paddingHeight = 1000; 

    return Scaffold (
      
      backgroundColor: const Color(0xFFF9F3EF), 

      body : SingleChildScrollView(
        child : Stack(
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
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
                    )
                  ],
                ),
<<<<<<< HEAD
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitleSection(),
                      const SizedBox(height: 50),
                      _buildLabeledField(
                        label: "Diplome/Certification",
                        hint: "Licence, BTS, Master...",
                        icon: Icons.grade_outlined,
                        controller: _diplomaController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Le diplome/certification est obligatoire";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 40),
                      _buildLabeledField(
                        label: "Etablissement",
                        hint: "Universite Gaston Berger",
                        icon: null,
                        controller: _schoolController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "L etablissement est obligatoire";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 40),
                      _buildLabeledField(
                        label: "Competences cles",
                        hint: "Flutter, UI/UX, API...",
                        icon: null,
                        controller: _skillsController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Les competences sont obligatoires";
                          }
                          if (value.trim().length < 3) {
                            return "Veuillez ajouter plus de details";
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
                          )
                        ],
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: size.height * headerHeightFraction + paddingHeight),
=======
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleSection(),
                    const SizedBox(height: 50),

                    buildLabeledField(
                      "Diplome/Certification", 
                      "Licence en ../BTS/..", 
                      Icons.grade_outlined,
                      diplomeController, 
                    ),

                    const SizedBox(height: 30),
                    
                    buildLabeledField(
                      "Etablissement", 
                      "Université Gaston Berger",
                      null ,
                      etablissementController 
                    ),

                    const SizedBox(height: 25),

                    buildLabeledField(
                      "Compétences clés", 
                      "Université Gaston Berger",
                      null,
                      competencesController, 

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
                          onPressed:()  => navigateToNextPage(context),
                          backgroundColor: const Color(0xFF283A4F),
                          iconColor: Colors.white,
                          textColor: const Color(0xFF283A4F), 
                        )
                      ],
                    ),
                    
                    const SizedBox(height: 30), 
                  ],
                ),
              ),
            ),

            SizedBox(height: size.height * headerHeightFraction + paddingHeight - 50), 
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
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
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Color(0xFF1B3C53)),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: 5),
        SizedBox(
          width: double.infinity,
          child: Text(
            "Education",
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

<<<<<<< HEAD
  Widget _buildLabeledField({
    required String label,
    required String hint,
    required IconData? icon,
    required TextEditingController controller,
    required String? Function(String?) validator,
  }) {
=======

  Widget buildLabeledField(String label, String hint, IconData? icon,TextEditingController controller, // AJOUTER CE PARAMÈTRE
) {
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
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
<<<<<<< HEAD
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
=======
        const SizedBox(height: 8), 

        //  Le champ de texte 
        TextField(
          controller: controller,
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            suffixIcon: icon != null ? Icon(icon, color: Colors.grey[400]) : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.grey, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Color(0xFFD3D3D3), width: 1.5),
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

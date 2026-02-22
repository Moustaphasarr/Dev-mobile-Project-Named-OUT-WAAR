import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'Education.dart';
import 'Home_Header.dart';
=======
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
import 'button.dart';
import '../services/save_data_service.dart'; 


<<<<<<< HEAD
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

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const EducationPage(),
      ),
    );
  }
=======
class Status extends StatelessWidget {

    final infoController = TextEditingController();
    String? selectedEntreprise; // Pour stocker la valeur du dropdown
    final saveDataService = SaveDataService();

    void navigateToNextPage(BuildContext context) async{
        saveDataService.saveStatusData(
        selectedEntreprise ?? '', // Si rien sélectionné, envoyer string vide
        infoController.text.trim(),
      );

      await Future.delayed(Duration(milliseconds: 300));
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const EducationPage(),
        ),
      );
    }
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45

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
<<<<<<< HEAD
              right: 0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitleSection(),
                      const SizedBox(height: 30),
                      _buildDropdownField(
                        label: "Entreprise/Usage personnel",
                        hint: "Selectionner une option",
                      ),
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
            SizedBox(height: size.height * headerHeightFraction + paddingHeight),
=======
              right: 0,  
              child :Container(
              margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Color(0xFFF9F3EF),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Titre de la section
                  _buildTitleSection(),
                  
                  const SizedBox(height: 30),

                  _buildDropdownField(
                    label: "Entreprise/Usage personnel",
                      hint: "Sélectionner une option",
                      onChanged: (value) {
                        selectedEntreprise = value; 
                      },
                  ),

                  const SizedBox(height: 50),

                  _buildMultilineTextField(
                    label: "INfo",
                    hint: "Consultant en cybersécurité, je suis passionné par ...",
                    controller: infoController, 
                  ),

                  const SizedBox(height: 60),

                  _buildNavigationButtons(context),
                ],
              ),
            ),
            ),
            SizedBox(height: size.height * headerHeightFraction + paddingHeight - 200), 

>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
          ],
        ),
      ),
    );
  }

<<<<<<< HEAD
=======

>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
  Widget _buildTitleSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            "Informations professionnel",
<<<<<<< HEAD
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Color(0xFF1B3C53)),
            textAlign: TextAlign.center,
=======
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold,color: Color(0xFF1B3C53)),
            textAlign: TextAlign.center, 
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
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
<<<<<<< HEAD
            textAlign: TextAlign.center,
=======
            textAlign: TextAlign.center, 
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({required String label, required String hint , required Function(String?) onChanged, 
}) {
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          ),
          items: const [
            DropdownMenuItem(value: 'Entreprise', child: Text('Entreprise')),
            DropdownMenuItem(value: 'Personnel', child: Text('Usage personnel')),
          ],
<<<<<<< HEAD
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
=======
          onChanged: onChanged, 
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
        ),
      ],
    );
  }

<<<<<<< HEAD
  Widget _buildMultilineTextField({required String label, required String hint}) {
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
=======
  Widget _buildMultilineTextField({required String label, required String hint,required TextEditingController controller, 
}) {
    return TextField(
      maxLines: 4, 
      minLines: 4,
      controller: controller,
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
<<<<<<< HEAD
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
=======
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15), 
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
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
<<<<<<< HEAD
        CircularNextButton(
          text: "NEXT",
          icon: Icons.arrow_forward_outlined,
          onPressed: _navigateToNextPage,
=======

        CircularNextButton(
          text: "NEXT",
          icon: Icons.arrow_forward_outlined,
          onPressed:()  => navigateToNextPage(context), 
>>>>>>> ed15af1f31544aed86457851b90b6422e163fa45
          backgroundColor: const Color(0xFF283A4F),
          iconColor: Colors.white,
          textColor: const Color(0xFF283A4F),
        ),
      ],
    );
  }
}

import 'Home_Header.dart';
import 'Education.dart';
import 'package:flutter/material.dart';
import 'button.dart';
import '../services/save_data_service.dart'; 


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
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold,color: Color(0xFF1B3C53)),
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

  Widget _buildDropdownField({required String label, required String hint , required Function(String?) onChanged, 
}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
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
          onChanged: onChanged, 
        ),
      ],
    );
  }

  Widget _buildMultilineTextField({required String label, required String hint,required TextEditingController controller, 
}) {
    return TextField(
      maxLines: 4, 
      minLines: 4,
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true, 
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15), 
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
          onPressed: () {
            Navigator.of(context).pop();
          },
          backgroundColor: const Color(0xFF283A4F),
          iconColor: Colors.white,
          textColor: const Color(0xFF283A4F),
        ),

        const SizedBox(width: 80),

        CircularNextButton(
          text: "NEXT",
          icon: Icons.arrow_forward_outlined,
          onPressed:()  => navigateToNextPage(context), 
          backgroundColor: const Color(0xFF283A4F),
          iconColor: Colors.white,
          textColor: const Color(0xFF283A4F),
        ),
      ],
    );
  }
}

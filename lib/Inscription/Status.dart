import 'Home_Header.dart';
import 'Education.dart';
import 'package:flutter/material.dart';
import 'button.dart';

class Status extends StatelessWidget {
  const Status({super.key});

  void navigateToNextPage(BuildContext context) async{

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
    const double overlap = 60; //c pour la mettre le deuxiéme image sur 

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
                  _TitredeSection(),
                  
                  const SizedBox(height: 30),

                  _buildDropdownField(
                    label: "Entreprise/Usage personnel",
                    hint: "Sélectionner une option",
                  ),

                  const SizedBox(height: 50),

                  _buildMultilineTextField(
                    label: "INfo",
                    hint: "Consultant en cybersécurité, je suis passionné par ...",
                  ),

                  const SizedBox(height: 60),

                  _NavigationButtons(context),
                ],
              ),
            ),
            ),
            SizedBox(height: size.height * headerHeightFraction + paddingHeight), 

          ],
        ),
      ),
    );
  }

  //  Widgets de construction  

  Widget _TitredeSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(
            "Informations professionnel",
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold,color: Color(0xFF1B3C53)),
            textAlign: TextAlign.center, // c pour Centrer le texte 1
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
            textAlign: TextAlign.center, // c pour Centrer le du texte 2
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({required String label, required String hint}) {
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
          onChanged: (String? newValue) {
          },
        ),
      ],
    );
  }

  Widget _buildMultilineTextField({required String label, required String hint}) {
    return TextField(
      maxLines: 4, //nb ligne maximale
      minLines: 4, //nb ligne minimal
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: true, 
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        // Rendre le champ plus grand pour correspondre à l'image
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15), 
      ),
    );
  }

  Widget _NavigationButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Bouton suivant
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

        // Bouton précedent
        CircularNextButton(
          text: "NEXT",
          icon: Icons.arrow_forward_outlined,
          onPressed: () => navigateToNextPage(context),
          backgroundColor: const Color(0xFF283A4F),
          iconColor: Colors.white,
          textColor: const Color(0xFF283A4F),
        ),
      ],
    );
  }
}

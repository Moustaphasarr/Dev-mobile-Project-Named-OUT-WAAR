import 'package:flutter/material.dart';
import 'button.dart';
import 'next_page1.dart';
import 'Home_Header.dart';

class InfoPage extends StatelessWidget {
  const InfoPage ({super.key});


  @override
  Widget build(BuildContext context) {

  
    void navigateToNextPage() async{

      await Future.delayed(Duration(milliseconds: 300));
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const NextPage1(), 
        ), 
      );
    }

    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.35; 
    const double overlap = 60; 

    const double paddingHeight = 700; 

    return Scaffold (

      backgroundColor: const Color(0xFFF9F3EF),

      body : SingleChildScrollView(
        child : Stack(
          children: [
            const HomeHeader(),

            Positioned(
              top: size.height * headerHeightFraction - overlap, 
              left: 0,
              right: 0,
              
              child :Container( 
                margin: const EdgeInsets.symmetric(horizontal: 25), 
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
                    const Text(
                      "Informations personnelles",
                      style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 50),

                    buildLabeledField(
                      "Nom", 
                      "Votre nom", 
                      Icons.account_circle,
                    ),

                    const SizedBox(height: 40),
                    
                    buildLabeledField(
                      "Prenom", // Label en haut
                      "Votre prenom", // Hint à l'intérieur
                      Icons.account_circle, 
                    ),

                    const SizedBox(height: 40),

                    buildLabeledField(
                      "Email", 
                      "Example@Gmail.com", // Hint à l'intérieur
                      Icons.mark_email_unread, 
                    ),

                    const SizedBox(height: 25),

                    // Boutons navigation
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularNextButton(
                          text: "Back",
                          icon: Icons.arrow_back_outlined, 
                          onPressed: () {},//=> Navigator.of(context).pop(),
                          backgroundColor: const Color(0xFF283A4F),
                          iconColor: Colors.white,
                          textColor: const Color(0xFF283A4F),
                        ),

                        // ESPACE HORIZONTAL
                        const SizedBox(width: 120),

                        CircularNextButton(
                          text: "Next",
                          icon: Icons.arrow_forward_outlined, 
                          onPressed: navigateToNextPage,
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

            SizedBox(height: size.height * headerHeightFraction + paddingHeight - 0), 
          ],
        ),
      ), 
    ); 
  }

  // NOUVELLE FONCTION POUR LE FORMAT ÉTIQUETTE + CHAMP
  Widget buildLabeledField(String label, String hint, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Le texte de l'étiquette (en haut)
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1B3C53), 
          ),
        ),
        const SizedBox(height: 8), 

        // 2. Le champ de texte (boîte stylisée)
        TextField(
          decoration: InputDecoration(
            hintText: hint, 
            hintStyle: TextStyle(color: Colors.grey[400]),
            suffixIcon: Icon(icon, color: Color(0xFF1B3C53)),
            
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
              borderSide: const BorderSide(color: Color(0xFF1B3C53), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}



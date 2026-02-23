import 'Home_Header.dart';
import 'package:flutter/material.dart';
import 'Info_perso.dart';
import 'package:outwarr/services/save_data_service.dart';

class EnregistrerInfo extends StatelessWidget {
  const EnregistrerInfo({super.key});

  void navigateToNextPage(BuildContext context) async{
    await Future.delayed(Duration(milliseconds: 300));
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const InfoPage(),
      ),
    );
  }

  Future<void> _handleSave(BuildContext context) async {
    final service = SaveDataService();
    final password = service.registrationData.password;
    if (password == null || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez définir un mot de passe sur la page Sécurité'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enregistrement en cours...')),
    );

    try {
      await service.finalizeRegistration(password);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil enregistré avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'enregistrement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handleReset(BuildContext context) {
    SaveDataService().reset();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const InfoPage()),
      (route) => false,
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                  "Vous etes sur le point de finaliser votre  \nprofil.Enregistrer vos information et \nenrechissez votre profil aprés création.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1B3C53),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                  ),
          
                  
                  const SizedBox(height: 30),

                  _buildProfileButton(
                      text: "Enregistrer le profil",
                      color: const Color(0xFF1B3C53), 
                      onPressed: () => _handleSave(context),
                    ),

                  const SizedBox(height: 30),

                  _buildProfileButton(
                      text: "Réinitialiser",
                      color: const Color(0xFFD2C1B6),
                      textColor: const Color(0xFF1B3C53),
                      onPressed: () => _handleReset(context),
                    ),

                    const SizedBox(height: 160),
                  ],
                ),
              ),
              ),

              SizedBox(height: size.height * headerHeightFraction + paddingHeight - 300), 

            ],
          ),
        ),
      );
  }

Widget _buildProfileButton({
    required String text,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      height: 55,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: color,
        boxShadow: color != const Color(0xFFD2C1B6) ? [ 
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ] : null,
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(

          backgroundColor: Colors.transparent, 
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
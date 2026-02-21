import 'package:outwarr/services/save_data_service.dart';

import 'Home_Header.dart';
import 'package:flutter/material.dart';
import 'button.dart'; 
import 'Enregistrer.dart'; 
import 'package:firebase_auth/firebase_auth.dart';

class SecurityPage extends StatefulWidget {
  const SecurityPage ({super.key});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final saveDataService = SaveDataService();
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void navigateToNextPage(BuildContext context) async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Les mots de passe ne correspondent pas'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un mot de passe'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le mot de passe doit contenir au moins 6 caractères'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _isLoading = true);

    try {
      await saveDataService.finalizeRegistration(
        _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inscription réussie ! 🎉'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const EnregistrerInfo(),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const double headerHeightFraction = 0.35; 
    const double overlap = 60; 

    const double paddingHeight = 2000; 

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _buildTitleSection(),

                    const SizedBox(height: 50),

                    _buildPasswordField(
                      label: "Password", 
                      hint: "DKSG5@3SDF8_F", 
                      isVisible: _isPasswordVisible,
                      controller: _passwordController, 
                      onToggle: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),

                    const SizedBox(height: 30),
                    
                    _buildPasswordField(
                      label: "Confirmer votre mot de passe", 
                      hint: "DKSG5@3SDF8_F", 
                      isVisible: _isConfirmPasswordVisible,
                      controller: _confirmPasswordController, 
                      onToggle: () {
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                    ),

                    const SizedBox(height: 60),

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
                          onPressed:() => navigateToNextPage(context),
                          backgroundColor: const Color(0xFF283A4F),
                          iconColor: Colors.white,
                          textColor: const Color(0xFF283A4F), 
                        )
                      ],
                    ),
                    
                    const SizedBox(height: 20), 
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
            "Sécurité",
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

  Widget _buildPasswordField({
    required String label,
    required String hint,
    required bool isVisible,
    required TextEditingController controller,
    required VoidCallback onToggle, 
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

        TextField(
          controller: controller,
          obscureText: !isVisible, 
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            
            suffixIcon: IconButton(
              icon: Icon(
                isVisible ? Icons.visibility : Icons.visibility_off,
                color: const Color(0xFF1B3C53),
              ),
              onPressed: onToggle,
            ),
            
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

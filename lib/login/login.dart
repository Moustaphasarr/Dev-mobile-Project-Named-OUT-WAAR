import 'package:flutter/material.dart';
import 'package:outwarr/login/formulaire.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          backgroundColors(), // La couleur de fond
          // L'image
          imagedelogin(),
          Positioned(
            left: 8,
            top: 10,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.arrow_back, size: 25),
            ),
          ),
          // ---------------------------------------
          elementsLogon(),
        ],
      ),
    );
  }

  //----------------Couleur de fond----------
  Container backgroundColors() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(color: Color(0xFFF9F3EF)),
    );
  }

  //----------------- L image
  Positioned imagedelogin() {
    return Positioned(
      top: 37,
      width: 247,
      height: 220,
      child: Image.asset(
        'assets/uimages/image_du_accueil.png',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFFD2C1B6),
          alignment: Alignment.center,
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Color(0xFF1B3C53),
            size: 30,
          ),
        ),
      ),
    );
  }

  //--------------------------- Les element---------------
  Positioned elementsLogon() {
    return Positioned(
      top: 47 + 235 - 27,
      height: MediaQuery.of(context).size.height - (47 + 235) + 27,
      child: Container(
        padding: EdgeInsets.all(5),
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          color: Color(0xFFD2C1B6),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(64),
            topRight: Radius.circular(64),
          ),
        ),
        child: ListView(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 0),
                  child: Text(
                    "Login",
                    style: TextStyle(
                      color: Color(0xFF1B3C53),
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(height: 5),
                Formulaireconnexion(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

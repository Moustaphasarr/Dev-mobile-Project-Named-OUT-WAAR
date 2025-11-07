import 'package:flutter/material.dart';
import 'package:outwarr/login/login.dart';
import '/Inscription/Info_perso.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
        backgroundColor(),
        imageAcceuil(),
         textAcceuil(),
         boutonSeConnecter(),
         boutonInscription()
        ],
      ),
    );
  }

  //--------------------- La couleur de fond----------------------
  Container backgroundColor(){
    return Container(
      width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
              color: Color(0xFFEFDFD5)
      ));
  }

  // ----------------------- L'image ---------------
  Positioned imageAcceuil(){
    return Positioned(
      top: 30,
      width: MediaQuery.of(context).size.width,
      height: 414,
      child: Image(
      image: AssetImage("assets/images/image_du_accueil.png"),
      fit: BoxFit.cover,
        
        ),
      );
  } 

  // ------------------- Le texte ----------
  Positioned textAcceuil(){
    return Positioned(
          top: 440,
          left: 0,
          right: 0,
          child: Column(
            children: [
              Center(
                child: Text(
                  "OUT WAAR",
                  style: TextStyle(
                    color: Color(0xFF1B3C53),
                    fontSize: 32,
                    fontWeight: FontWeight.w500
                  ),),
              ),
              Center(
                child: Text("Avec notre appli, le chômage ne dure pas  \net/ou trouvez les meilleurs talents \nsénégalais, simplement et rapidement.",
                style: TextStyle(
                  color: Color(0xFF1B3C53).withValues(alpha: 0.7),
                  fontSize: 16,
                  fontWeight: FontWeight.w500
                ),
                ),
              ),
            ],
          ));
  }
  // ------------------------ Bouton se  Connecter  ------------

  Positioned boutonSeConnecter(){
    return Positioned(
          top:580,
          left: 0,
          right: 0,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 10),
            height: 55,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Color(0xFF1B3C53)
            ),
            child: ElevatedButton(
              
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.transparent),
                elevation: WidgetStateProperty.all(0)
              ),
              onPressed:(){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context)=>LoginPage()) );
              } ,
               child: Text("Se Connecter",
               style: TextStyle(
                color: Color(0xFFEFDFD5),
                fontSize: 16,
                fontWeight: FontWeight.w500
               ),)),));
  }

  //-----------------------------Bouton s'inscrire

  Positioned boutonInscription(){
    return Positioned(
          top:650 ,
          left: 0,
          right: 0,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 10),
            height: 55,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Color(0xFFEFDFD5),
               border: Border.all(
                color: Color(0xFF1B3C53),
                width: 3
               )
            ),
            child: ElevatedButton(
              
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all(Colors.transparent),
                elevation: WidgetStateProperty.all(0)
              ),
              onPressed:(){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context)=>InfoPage()) );                
              } ,
               child: Text("Créer un compte",
               style: TextStyle(
                color: Color(0xFF1B3C53),
                fontSize: 16,
                fontWeight: FontWeight.w500
               ),)),));
  }

}
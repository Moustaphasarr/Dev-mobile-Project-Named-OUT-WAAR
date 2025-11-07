import 'package:flutter/material.dart';


class Formulaireconnexion extends StatefulWidget {
  const Formulaireconnexion({super.key});

  @override
  State<Formulaireconnexion> createState() => _FormulaireconnexionState();
}

class _FormulaireconnexionState extends State<Formulaireconnexion> {
  final _formKey = GlobalKey<FormState>();
  bool obscureText=true;
  IconData icon=Icons.visibility_off;
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Le texte du formulaire 
            Container(
              padding: const EdgeInsets.all(5.0),
              margin: EdgeInsets.symmetric(horizontal: 10),
              child: Text("Email",
              style: TextStyle(
                color: Color(0xFF1B3C53).withValues(alpha: 0.95),
                fontSize: 18,
                fontWeight: FontWeight.w400
              ),
              ),
            ),
            // Le premier champ
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              child: TextFormField(
                validator: (value) {
                  if(value==null || value.isEmpty)
                  {
                    return 'Le champ ne doit pas etre vide';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.email_rounded,
                    color: Color(0xFF1B3C53),
                    size: 35,),
                    hint: Text("Exemple@gmail.com",
                    style: TextStyle(
                      color: Color(0xFF1B3C53).withValues(alpha: 0.70)
                    ),
                    ),
                  filled: true,
                  fillColor: Color(0xFFF9F3EF),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
                    
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
                  )
                  
                ),
              ),
            ),
               // L e texte du champ 2 
            Container(
              padding: const EdgeInsets.all(5.0),
              margin: EdgeInsets.symmetric(horizontal: 10),
              child: Text("Password",
              style: TextStyle(
                  color: Color(0xFF1B3C53).withValues(alpha: 0.95),
                  fontSize: 18,
                  fontWeight: FontWeight.w400
                ),
              ),
            ),
            // le deuxieme champ 
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              child: TextFormField(
                validator:(value) {
                  if (value==null || value.isEmpty) {
                    return "Le champ ne doit pas etre vide";
                  }else if(value.length<6)
                          {
                            return "Au moins 6 caratére doive etre entrer";
                          }
                  return null;
                } ,
                obscureText: obscureText,
                decoration: InputDecoration(
                  hint: Text("Grmsqdnjqjqkjd",
                    style: TextStyle(
                      color: Color(0xFF1B3C53).withValues(alpha: 0.70)
                    ),
                    ),
                    suffixIcon: IconButton(onPressed: (){
                      setState(() {
                        if(obscureText)
                        {
                          obscureText=false;
                          icon=Icons.visibility;
                        }else
                        {
                          obscureText=true;
                          icon=Icons.visibility_off;
                        }
                         
                      });
                    },
                     icon:Icon(icon)),
                  filled: true,
                  fillColor: Color(0xFFF9F3EF),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
                    
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
                  )
                  
                ),
              ),
            ),
            // le bouton  
            SizedBox(height: 40,),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 10),
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color:Color(0xFF1B3C53) ,
                borderRadius: BorderRadius.circular(16),
                boxShadow:[
                  BoxShadow(
                    color: Color(0xFFF9F3EF),
                    blurRadius: 16.7,
                    spreadRadius: 6,
                    offset: Offset(0, 2)
                  )
                ]
              ),
              child: ElevatedButton(
                style: ButtonStyle(
                  elevation: WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(Colors.transparent),
                ),
                onPressed:(){
                  if(_formKey.currentState!.validate())
                  {
                    
                  }
                } , 
                child: Text("Soumettre",
                style: TextStyle(
                  color: Color(0xFFF9F3EF),
                  fontSize: 20,
                  fontWeight: FontWeight.w500
                ),
                )
                ),

            ),
            // Le lien vers la page inscrire
            Container(
              alignment: Alignment.centerRight,
              margin: EdgeInsets.symmetric(horizontal: 10),
              padding: EdgeInsets.symmetric(vertical: 5),
              child: TextButton(
                onPressed: (){
                  Navigator.pop(context);
                }, 
                child: Text("Créer un compte",
                style: TextStyle(
                  color:Color(0xFF1B3C53).withValues(alpha: 0.7),
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFF1B3C53).withValues(alpha: 0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w500
                ),
                )
                
                ),
            )
          ],
        ),
      )
      );
  }
}
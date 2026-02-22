import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:outwarr/interne/Acceuil.dart';
import 'package:outwarr/interne/AcceuilEntreprise.dart';

class Formulaireconnexion extends StatefulWidget {
  const Formulaireconnexion({super.key});

  @override
  State<Formulaireconnexion> createState() => _FormulaireconnexionState();
}

class _FormulaireconnexionState extends State<Formulaireconnexion> {
  final _formKey = GlobalKey<FormState>();
  bool obscureText = true;
  IconData icon = Icons.visibility_off;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Vérification du type de profil dans Firestore
      final uid = userCredential.user!.uid;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!mounted) return;

      final String type = doc.data()?['entrepriseOuPersonnel'] ?? 'Personnel';

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connexion réussie ! 🎉'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      if (type == 'Entreprise') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AcceuilEntreprise()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Acceuil()),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = '';
      switch (e.code) {
        case 'user-not-found':
          message = 'Aucun compte trouvé avec cet email';
          break;
        case 'wrong-password':
          message = 'Mot de passe incorrect';
          break;
        case 'invalid-email':
          message = 'Format d\'email invalide';
          break;
        case 'invalid-credential':
          message = 'Email ou mot de passe incorrect';
          break;
        case 'user-disabled':
          message = 'Ce compte a été désactivé';
          break;
        case 'too-many-requests':
          message = 'Trop de tentatives. Réessayez plus tard';
          break;
        case 'network-request-failed':
          message = 'Erreur de connexion. Vérifiez votre internet';
          break;
        default:
          message = 'Erreur: ${e.message}';
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur inattendue: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(5.0),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                "Email",
                style: TextStyle(
                  color: const Color(0xFF1B3C53).withValues(alpha: 0.95),
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le champ ne doit pas etre vide';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                      .hasMatch(value)) {
                    return 'Email invalide';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email_rounded,
                      color: Color(0xFF1B3C53), size: 35),
                  hint: Text(
                    "Exemple@gmail.com",
                    style: TextStyle(
                        color:
                            const Color(0xFF1B3C53).withValues(alpha: 0.70)),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF9F3EF),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFF9F3EF), width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFF9F3EF), width: 2),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(5.0),
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                "Password",
                style: TextStyle(
                  color: const Color(0xFF1B3C53).withValues(alpha: 0.95),
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              child: TextFormField(
                controller: _passwordController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Le champ ne doit pas etre vide";
                  } else if (value.length < 6) {
                    return "Au moins 6 caractères doivent être entrés";
                  }
                  return null;
                },
                obscureText: obscureText,
                decoration: InputDecoration(
                  hint: Text(
                    "••••••••",
                    style: TextStyle(
                        color:
                            const Color(0xFF1B3C53).withValues(alpha: 0.70)),
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        obscureText = !obscureText;
                        icon = obscureText
                            ? Icons.visibility_off
                            : Icons.visibility;
                      });
                    },
                    icon: Icon(icon),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF9F3EF),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFF9F3EF), width: 2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: Color(0xFFF9F3EF), width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                color: const Color(0xFF1B3C53),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFFF9F3EF),
                    blurRadius: 16.7,
                    spreadRadius: 6,
                    offset: Offset(0, 2),
                  )
                ],
              ),
              child: ElevatedButton(
                style: const ButtonStyle(
                  elevation: WidgetStatePropertyAll(0),
                  backgroundColor:
                      WidgetStatePropertyAll(Colors.transparent),
                ),
                onPressed: _isLoading ? null : _login,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Color(0xFFF9F3EF),
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Soumettre",
                        style: TextStyle(
                          color: Color(0xFFF9F3EF),
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
            Container(
              alignment: Alignment.centerRight,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  "Créer un compte",
                  style: TextStyle(
                    color: const Color(0xFF1B3C53).withValues(alpha: 0.7),
                    decoration: TextDecoration.underline,
                    decorationColor:
                        const Color(0xFF1B3C53).withValues(alpha: 0.7),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart'; 
// import 'package:outwarr/interne/Acceuil.dart'; 


// class Formulaireconnexion extends StatefulWidget {
//   const Formulaireconnexion({super.key});

//   @override
//   State<Formulaireconnexion> createState() => _FormulaireconnexionState();
// }

// class _FormulaireconnexionState extends State<Formulaireconnexion> {
//   final _formKey = GlobalKey<FormState>();
//   bool obscureText=true;
//   IconData icon=Icons.visibility_off;

//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
  

//   bool _isLoading = false;

//   Future<void> _login() async {
//     if (!_formKey.currentState!.validate()) {
//       return; 
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       print('🔄 Tentative de connexion...');
//       UserCredential userCredential = await FirebaseAuth.instance
//           .signInWithEmailAndPassword(
//         email: _emailController.text.trim(),
//         password: _passwordController.text.trim(),
//       );

//       print('✅ Connecté: ${userCredential.user?.email}');
      
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Connexion réussie ! 🎉'),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 2),
//           ),
//         );

//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const Acceuil()),
//         );
//       }
      
//     } on FirebaseAuthException catch (e) {
//       print('❌ Erreur Firebase: ${e.code}');
//       String message = '';
      
//       switch (e.code) {
//         case 'user-not-found':
//           message = 'Aucun compte trouvé avec cet email';
//           break;
//         case 'wrong-password':
//           message = 'Mot de passe incorrect';
//           break;
//         case 'invalid-email':
//           message = 'Format d\'email invalide';
//           break;
//         case 'invalid-credential':
//           message = 'Email ou mot de passe incorrect';
//           break;
//         case 'user-disabled':
//           message = 'Ce compte a été désactivé';
//           break;
//         case 'too-many-requests':
//           message = 'Trop de tentatives. Réessayez plus tard';
//           break;
//         case 'network-request-failed':
//           message = 'Erreur de connexion. Vérifiez votre internet';
//           break;
//         default:
//           message = 'Erreur: ${e.message}';
//       }
      
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(message),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 4),
//           ),
//         );
//       }
      
//     } catch (e) {
//       print('❌ Erreur générale: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur inattendue: $e'),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 4),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Form(
//       key: _formKey,
//       child: SingleChildScrollView(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.start,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Le texte du formulaire 
//             Container(
//               padding: const EdgeInsets.all(5.0),
//               margin: EdgeInsets.symmetric(horizontal: 10),
//               child: Text("Email",
//               style: TextStyle(
//                 color: Color(0xFF1B3C53).withValues(alpha: 0.95),
//                 fontSize: 18,
//                 fontWeight: FontWeight.w400
//               ),
//               ),
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 10),
//               child: TextFormField(
//                 controller: _emailController, 
//                 keyboardType: TextInputType.emailAddress, 
//                 validator: (value) {
//                   if(value==null || value.isEmpty)
//                   {
//                     return 'Le champ ne doit pas etre vide';
//                   }
//                   if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                     return 'Email invalide';
//                   }
//                   return null;
//                 },
//                 decoration: InputDecoration(
//                   prefixIcon: Icon(
//                     Icons.email_rounded,
//                     color: Color(0xFF1B3C53),
//                     size: 35,),
//                     hint: Text("Exemple@gmail.com",
//                     style: TextStyle(
//                       color: Color(0xFF1B3C53).withValues(alpha: 0.70)
//                     ),
//                     ),
//                   filled: true,
//                   fillColor: Color(0xFFF9F3EF),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
                    
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
//                   )
                  
//                 ),
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(5.0),
//               margin: EdgeInsets.symmetric(horizontal: 10),
//               child: Text("Password",
//               style: TextStyle(
//                   color: Color(0xFF1B3C53).withValues(alpha: 0.95),
//                   fontSize: 18,
//                   fontWeight: FontWeight.w400
//                 ),
//               ),
//             ),
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 10),
//               child: TextFormField(
//                 controller: _passwordController, 
//                 validator:(value) {
//                   if (value==null || value.isEmpty) {
//                     return "Le champ ne doit pas etre vide";
//                   }else if(value.length<6)
//                           {
//                             return "Au moins 6 caratére doive etre entrer";
//                           }
//                   return null;
//                 } ,
//                 obscureText: obscureText,
//                 decoration: InputDecoration(
//                   hint: Text("Grmsqdnjqjqkjd",
//                     style: TextStyle(
//                       color: Color(0xFF1B3C53).withValues(alpha: 0.70)
//                     ),
//                     ),
//                     suffixIcon: IconButton(onPressed: (){
//                       setState(() {
//                         if(obscureText)
//                         {
//                           obscureText=false;
//                           icon=Icons.visibility;
//                         }else
//                         {
//                           obscureText=true;
//                           icon=Icons.visibility_off;
//                         }
                         
//                       });
//                     },
//                      icon:Icon(icon)),
//                   filled: true,
//                   fillColor: Color(0xFFF9F3EF),
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
                    
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide(color: Color(0xFFF9F3EF), width: 2),
//                   )
                  
//                 ),
//               ),
//             ),
//             // le bouton  
//             SizedBox(height: 40,),

//             Container(
//               margin: EdgeInsets.symmetric(horizontal: 10),
//               height: 50,
//               width: MediaQuery.of(context).size.width,
//               decoration: BoxDecoration(
//                 color:Color(0xFF1B3C53) ,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow:[
//                   BoxShadow(
//                     color: Color(0xFFF9F3EF),
//                     blurRadius: 16.7,
//                     spreadRadius: 6,
//                     offset: Offset(0, 2)
//                   )
//                 ]
//               ),
//               child: ElevatedButton(
//                 style: ButtonStyle(
//                   elevation: WidgetStatePropertyAll(0),
//                   backgroundColor: WidgetStatePropertyAll(Colors.transparent),
//                 ),
//                 onPressed: _isLoading ? null : _login, 
//                 child: _isLoading
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           color: Color(0xFFF9F3EF),
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : const Text(
//                         "Soumettre",
//                         style: TextStyle(
//                           color: Color(0xFFF9F3EF),
//                           fontSize: 20,
//                           fontWeight: FontWeight.w500
//                         ),
//                       ),
//                 ),

//             ),
//             Container(
//               alignment: Alignment.centerRight,
//               margin: EdgeInsets.symmetric(horizontal: 10),
//               padding: EdgeInsets.symmetric(vertical: 5),
//               child: TextButton(
//                 onPressed: (){
//                   Navigator.pop(context);
//                 }, 
//                 child: Text("Créer un compte",
//                 style: TextStyle(
//                   color:Color(0xFF1B3C53).withValues(alpha: 0.7),
//                   decoration: TextDecoration.underline,
//                   decorationColor: Color(0xFF1B3C53).withValues(alpha: 0.7),
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500
//                 ),
//                 )
//                 ),
//             )
//           ],
//         ),
//       )
//       );
//   }
// }
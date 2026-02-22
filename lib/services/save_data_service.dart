import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:outwarr/models/save_data_users.dart';

class SaveDataService {
  static final SaveDataService _instance = SaveDataService._internal();
  factory SaveDataService() => _instance;
  SaveDataService._internal();

  final SaveDataUsers registrationData = SaveDataUsers();

  // Page InfoPage : nom, prenom, email
  void saveInfoPageData(String nom, String prenom, String email) {
    registrationData.nom = nom;
    registrationData.prenom = prenom;
    registrationData.email = email;
  }

  // Page NextPage1 : telephone, ville
  void saveNextPage1Data(String telephone, String ville) {
    registrationData.telephone = telephone;
    registrationData.ville = ville;
  }

  // Page Status : entreprise/personnel, info
  void saveStatusData(String entrepriseOuPersonnel, String info) {
    registrationData.entrepriseOuPersonnel = entrepriseOuPersonnel;
    registrationData.info = info;
  }

  // Page Education : diplome, etablissement, competences
  void saveEducationData(
    String diplome,
    String etablissement,
    String competencesCles,
  ) {
    registrationData.diplome = diplome;
    registrationData.etablissement = etablissement;
    registrationData.competencesCles = competencesCles;
  }

  // Page Security : finalisation avec password
  Future<User?> finalizeRegistration(String password) async {
    try {
      if (!registrationData.isComplete()) {
        throw Exception('Informations d\'inscription incomplètes.');
      }
      if ((registrationData.entrepriseOuPersonnel ?? '').isEmpty) {
        throw Exception('Veuillez préciser votre statut.');
      }
      registrationData.password = password;

      // 1. Créer l'utilisateur avec Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: registrationData.email!,
            password: password,
          );

      // 2. Créer le document Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(registrationData.toMap());

      // 3. Réinitialiser les données
      registrationData.clear();

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Erreur lors de l\'inscription: $e');
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Le mot de passe est trop faible.';
      case 'email-already-in-use':
        return 'Cet email est déjà utilisé.';
      case 'invalid-email':
        return 'L\'email est invalide.';
      default:
        return 'Erreur d\'authentification: ${e.message}';
    }
  }

  void reset() {
    registrationData.clear();
  }
}

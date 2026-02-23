import 'package:cloud_firestore/cloud_firestore.dart';
class SaveDataUsers {

  String? nom;
  String? prenom;
  String? email;
  String? telephone;
  String? ville;
  String? entrepriseOuPersonnel;
  String? info;
  String? diplome;
  String? etablissement;
  String? competencesCles;
  String? password;

  bool isComplete() {
    return nom != null &&
        prenom != null &&
        email != null &&
        telephone != null &&
        ville != null &&
        password != null;
  }

  void clear() {
    nom = null;
    prenom = null;
    email = null;
    telephone = null;
    ville = null;
    entrepriseOuPersonnel = null;
    info = null;
    diplome = null;
    etablissement = null;
    competencesCles = null;
    password = null;
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'ville': ville,
      'entrepriseOuPersonnel': entrepriseOuPersonnel,
      'info': info,
      'diplome': diplome,
      'etablissement': etablissement,
      'competencesCles': competencesCles,
      'profileComplete': true,
      'date_creer': FieldValue.serverTimestamp(),
    };
  }
}

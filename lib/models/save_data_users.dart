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
        ville != null;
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
    final normalizedType =
        (entrepriseOuPersonnel ?? '').toLowerCase() == 'entreprise'
        ? 'entreprise'
        : 'personnel';
    return {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'ville': ville,
      'entrepriseOuPersonnel': entrepriseOuPersonnel,
      'type': normalizedType,
      'info': info,
      'diplome': diplome,
      'etablissement': etablissement,
      'competencesCles': competencesCles,
      'profileComplete': true,
      'date_creer': FieldValue.serverTimestamp(),
    };
  }
}

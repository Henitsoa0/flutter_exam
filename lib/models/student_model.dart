import 'package:flutter/foundation.dart';

enum Level {
  primaire,
  college,
  lycee,
}

@immutable
class Student {
  final String id;
  final String nom;
  final String prenom;
  final String sexe;
  final String telephone;
  final Level niveau;
  final DateTime createdAt;
  final String createdBy;

  const Student({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.sexe,
    required this.telephone,
    required this.niveau,
    required this.createdAt,
    required this.createdBy,
  });

  factory Student.fromMap(String id, Map<String, dynamic> data) {
    return Student(
      id: id,
      nom: data['nom'] ?? '',
      prenom: data['prenom'] ?? '',
      sexe: data['sexe'] ?? '',
      telephone: data['telephone'] ?? '',
      niveau: _stringToLevel(data['niveau'] ?? 'primaire'),
      createdAt: (data['createdAt'] as dynamic).toDate(),
      createdBy: data['createdBy'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'prenom': prenom,
      'sexe': sexe,
      'telephone': telephone,
      'niveau': niveauToString(niveau),
      'createdAt': createdAt,
      'createdBy': createdBy,
    };
  }

  static Level _stringToLevel(String value) {
    switch (value) {
      case 'college':
        return Level.college;
      case 'lycee':
        return Level.lycee;
      default:
        return Level.primaire;
    }
  }

  static String niveauToString(Level level) {
    switch (level) {
      case Level.primaire:
        return 'primaire';
      case Level.college:
        return 'college';
      case Level.lycee:
        return 'lycee';
    }
  }

  static String niveauDisplay(Level level) {
    switch (level) {
      case Level.primaire:
        return 'Primaire';
      case Level.college:
        return 'Collège';
      case Level.lycee:
        return 'Lycée';
    }
  }

  static List<String> get niveauList => ['Primaire', 'Collège', 'Lycée'];
}
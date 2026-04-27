import 'package:flutter/foundation.dart';

@immutable
class AppUser {
  final String uid;
  final String username;
  final String email;
  final String role;
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.username,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'secretaire',
      createdAt: (data['createdAt'] as dynamic).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'email': email,
      'role': role,
      'createdAt': createdAt,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isSecretaire => role == 'secretaire';
}
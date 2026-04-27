import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/student_model.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== AUTHENTIFICATION ====================
  
  Future<User?> login(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ==================== GESTION DES UTILISATEURS ====================

  Future<AppUser?> getUserRole(String uid) async {
    try {
      print('🔍 getUserRole - UID: $uid');
      final doc = await _firestore.collection('users').doc(uid).get();
      
      if (doc.exists) {
        final data = doc.data()!;
        print('📊 Document trouvé - role: ${data['role']}');
        return AppUser.fromMap(uid, data);
      } else {
        print('❌ Document non trouvé pour UID: $uid');
        return null;
      }
    } catch (e) {
      print('❌ Erreur getUserRole: $e');
      return null;
    }
  }

  Stream<AppUser?> streamUserRole(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return AppUser.fromMap(uid, doc.data()!);
      }
      return null;
    });
  }

  // Créer un compte secrétaire (admin uniquement)
  Future<void> createSecretaire(String email, String password, String username) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'username': username,
        'email': email,
        'role': 'secretaire',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Secrétaire créé: $email');
    } catch (e) {
      print('❌ Erreur création secrétaire: $e');
      rethrow;
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
      print('✅ Utilisateur supprimé: $uid');
    } catch (e) {
      print('❌ Erreur suppression: $e');
      rethrow;
    }
  }

  Stream<List<AppUser>> streamSecretaireUsers() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'secretaire')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AppUser.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // ==================== GESTION DES ÉTUDIANTS ====================

  Future<void> addStudent(Student student) async {
    await _firestore.collection('students').add(student.toMap());
    print('✅ Étudiant ajouté: ${student.prenom} ${student.nom}');
  }

  Future<void> updateStudent(Student student) async {
    await _firestore.collection('students').doc(student.id).update(student.toMap());
    print('✅ Étudiant modifié: ${student.prenom} ${student.nom}');
  }

  Future<void> deleteStudent(String id) async {
    await _firestore.collection('students').doc(id).delete();
    print('✅ Étudiant supprimé');
  }

  Stream<List<Student>> streamAllStudents() {
    return _firestore
        .collection('students')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Student.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  Stream<List<Student>> searchStudents(String query) {
    if (query.isEmpty) {
      return streamAllStudents();
    }
    
    return _firestore
        .collection('students')
        .orderBy('nom')
        .startAt([query]).endAt([query + '\uf8ff'])
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Student.fromMap(doc.id, doc.data());
      }).toList();
    });
  }

  // ==================== STATISTIQUES ====================

  Stream<int> getTotalStudentsCount() {
    return _firestore.collection('students').snapshots().map((snapshot) {
      return snapshot.docs.length;
    });
  }

  Future<Map<String, int>> getStudentsByLevel() async {
    final snapshot = await _firestore.collection('students').get();
    int primaire = 0;
    int college = 0;
    int lycee = 0;

    for (var doc in snapshot.docs) {
      final niveau = doc.data()['niveau'] as String;
      switch (niveau) {
        case 'primaire':
          primaire++;
          break;
        case 'college':
          college++;
          break;
        case 'lycee':
          lycee++;
          break;
      }
    }

    return {
      'Primaire': primaire,
      'Collège': college,
      'Lycée': lycee,
    };
  }

  Stream<Map<String, int>> streamStudentsByLevel() {
    return _firestore.collection('students').snapshots().map((snapshot) {
      int primaire = 0;
      int college = 0;
      int lycee = 0;

      for (var doc in snapshot.docs) {
        final niveau = doc.data()['niveau'] as String;
        switch (niveau) {
          case 'primaire':
            primaire++;
            break;
          case 'college':
            college++;
            break;
          case 'lycee':
            lycee++;
            break;
        }
      }

      return {
        'Primaire': primaire,
        'Collège': college,
        'Lycée': lycee,
      };
    });
  }

  Stream<int> getTodayRegistrations() {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _firestore
        .collection('students')
        .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
        .where('createdAt', isLessThan: endOfDay)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
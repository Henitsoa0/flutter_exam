import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/secretaire_dashboard.dart';
import 'services/firebase_service.dart';
import 'models/user_model.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Vérifier et créer l'admin au démarrage
  await _ensureAdminExists();
  
  runApp(const SchoolManagerApp());
}

// Fonction pour s'assurer que l'admin existe avec le bon rôle
Future<void> _ensureAdminExists() async {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  
  const adminEmail = 'admin@schoolmanager.com';
  const adminPassword = 'admin123';
  
  try {
    // Essayer de connecter l'admin
    final userCredential = await auth.signInWithEmailAndPassword(
      email: adminEmail,
      password: adminPassword,
    );
    
    final uid = userCredential.user!.uid;
    print('📧 Admin trouvé avec UID: $uid');
    
    // Vérifier/créer le document Firestore
    final userDoc = await firestore.collection('users').doc(uid).get();
    
    if (!userDoc.exists) {
      print('📝 Création du document admin...');
      await firestore.collection('users').doc(uid).set({
        'username': 'Administrateur',
        'email': adminEmail,
        'role': 'admin',
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Document admin créé');
    } else {
      // Vérifier que le rôle est admin
      final currentRole = userDoc.data()?['role'];
      if (currentRole != 'admin') {
        print('🔧 Correction du rôle (était: $currentRole)');
        await firestore.collection('users').doc(uid).update({'role': 'admin'});
        print('✅ Rôle corrigé en admin');
      } else {
        print('✅ Document admin existe déjà avec le bon rôle');
      }
    }
    
    await auth.signOut();
    print('👋 Déconnexion de l\'admin');
    
  } on FirebaseAuthException catch (e) {
    if (e.code == 'user-not-found') {
      // Créer l'admin s'il n'existe pas
      print('📝 Création du compte admin...');
      try {
        final userCredential = await auth.createUserWithEmailAndPassword(
          email: adminEmail,
          password: adminPassword,
        );
        
        await firestore.collection('users').doc(userCredential.user!.uid).set({
          'username': 'Administrateur',
          'email': adminEmail,
          'role': 'admin',
          'createdAt': FieldValue.serverTimestamp(),
        });
        
        await auth.signOut();
        print('✅ Admin créé avec succès');
      } catch (createError) {
        print('❌ Erreur création admin: $createError');
      }
    } else {
      print('❌ Erreur: $e');
    }
  } catch (e) {
    print('❌ Erreur générale: $e');
  }
}

class SchoolManagerApp extends StatelessWidget {
  const SchoolManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SchoolManager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }
        
        // 🔥 FORCER LE RÔLE ADMIN POUR admin@schoolmanager.com
        // C'est une sécurité au cas où Firestore aurait une erreur
        if (user.email == 'admin@schoolmanager.com') {
          print('👑 FORCE MODE: ${user.email} est admin');
          return const AdminDashboard();
        }
        
        return FutureBuilder<AppUser?>(
          future: FirebaseService().getUserRole(user.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            
            final appUser = userSnapshot.data;
            print('📋 Rôle récupéré depuis Firestore: ${appUser?.role}');
            
            if (appUser?.role == 'admin') {
              return const AdminDashboard();
            } else {
              return const SecretaireDashboard();
            }
          },
        );
      },
    );
  }
}
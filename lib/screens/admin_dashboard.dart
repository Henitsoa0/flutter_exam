import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import 'user_management_screen.dart';
import 'students_list_screen.dart';
import 'levels_screen.dart';
import 'login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _firebaseService = FirebaseService();
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const AdminHomeScreen(),
    const StudentsListScreen(),
    const LevelsScreen(),
    const UserManagementScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blue.shade800,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _firebaseService.logout();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue.shade800,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Étudiants'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Niveaux'),
          BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'Utilisateurs'),
        ],
      ),
    );
  }
}

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirebaseService();
    final currentUser = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bienvenue', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Connecté en tant qu\'administrateur', style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Email: ${currentUser?.email ?? ''}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Statistiques', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          StreamBuilder<int>(
            stream: service.getTotalStudentsCount(),
            builder: (context, snapshot) {
              return Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.people, size: 48, color: Colors.blue),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.data?.toString() ?? '0',
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const Text('Total Étudiants', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          StreamBuilder<Map<String, int>>(
            stream: service.streamStudentsByLevel(),
            builder: (context, snapshot) {
              final data = snapshot.data ?? {'Primaire': 0, 'Collège': 0, 'Lycée': 0};
              return Row(
                children: [
                  Expanded(child: _buildLevelCard('Primaire', data['Primaire'] ?? 0, Colors.green)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildLevelCard('Collège', data['Collège'] ?? 0, Colors.orange)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildLevelCard('Lycée', data['Lycée'] ?? 0, Colors.purple)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLevelCard(String title, int count, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
              child: Icon(Icons.school, color: color),
            ),
            const SizedBox(height: 8),
            Text(count.toString(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
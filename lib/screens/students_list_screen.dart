import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../models/student_model.dart';
import '../widgets/student_card.dart';
import '../widgets/loading_widget.dart';
import 'add_edit_student_screen.dart';

class StudentsListScreen extends StatefulWidget {
  const StudentsListScreen({super.key});

  @override
  State<StudentsListScreen> createState() => _StudentsListScreenState();
}

class _StudentsListScreenState extends State<StudentsListScreen> {
  final _firebaseService = FirebaseService();
  String _searchQuery = '';

  Future<void> _deleteStudent(Student student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text('Supprimer ${student.prenom} ${student.nom} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );

    if (confirm == true) {
      await _firebaseService.deleteStudent(student.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Étudiant supprimé')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des étudiants'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(),
          ),
        ],
      ),
      body: StreamBuilder<List<Student>>(
        stream: _firebaseService.streamAllStudents(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const LoadingWidget();
          }

          var students = snapshot.data!;
          if (_searchQuery.isNotEmpty) {
            students = students.where((s) =>
              s.nom.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              s.prenom.toLowerCase().contains(_searchQuery.toLowerCase())
            ).toList();
          }

          if (students.isEmpty) {
            return const Center(child: Text('Aucun étudiant'));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              return StudentCard(
                student: student,
                onEdit: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditStudentScreen(
                        student: student,
                        onStudentSaved: () {},
                      ),
                    ),
                  );
                },
                onDelete: () => _deleteStudent(student),
              );
            },
          );
        },
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechercher un étudiant'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nom ou prénom'),
          onChanged: (value) {
            setState(() => _searchQuery = value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _searchQuery = '');
              Navigator.pop(ctx);
            },
            child: const Text('Effacer'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
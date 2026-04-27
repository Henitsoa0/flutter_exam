import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/student_model.dart';

class AddEditStudentScreen extends StatefulWidget {
  final Student? student;
  final VoidCallback onStudentSaved;

  const AddEditStudentScreen({
    super.key,
    this.student,
    required this.onStudentSaved,
  });

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firebaseService = FirebaseService();
  
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _telephoneController;
  late String _sexe;
  late Level _niveau;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.student?.nom ?? '');
    _prenomController = TextEditingController(text: widget.student?.prenom ?? '');
    _telephoneController = TextEditingController(text: widget.student?.telephone ?? '');
    _sexe = widget.student?.sexe ?? 'M';
    _niveau = widget.student?.niveau ?? Level.primaire;
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    if (widget.student == null) {
      // Ajout
      final student = Student(
        id: '',
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        sexe: _sexe,
        telephone: _telephoneController.text.trim(),
        niveau: _niveau,
        createdAt: DateTime.now(),
        createdBy: currentUser.uid,
      );
      await _firebaseService.addStudent(student);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Étudiant ajouté avec succès')),
      );
    } else {
      // Modification
      final updatedStudent = Student(
        id: widget.student!.id,
        nom: _nomController.text.trim(),
        prenom: _prenomController.text.trim(),
        sexe: _sexe,
        telephone: _telephoneController.text.trim(),
        niveau: _niveau,
        createdAt: widget.student!.createdAt,
        createdBy: widget.student!.createdBy,
      );
      await _firebaseService.updateStudent(updatedStudent);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Étudiant modifié avec succès')),
      );
    }

    widget.onStudentSaved();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier étudiant' : 'Ajouter étudiant'),
        backgroundColor: isEditing ? Colors.orange : Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _prenomController,
                decoration: const InputDecoration(
                  labelText: 'Prénom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v?.isNotEmpty == true ? null : 'Prénom requis',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v?.isNotEmpty == true ? null : 'Nom requis',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _sexe,
                      decoration: const InputDecoration(
                        labelText: 'Sexe',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'M', child: Text('Masculin')),
                        DropdownMenuItem(value: 'F', child: Text('Féminin')),
                      ],
                      onChanged: (value) => setState(() => _sexe = value!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<Level>(
                      value: _niveau,
                      decoration: const InputDecoration(
                        labelText: 'Niveau',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: Level.primaire, child: Text('Primaire')),
                        DropdownMenuItem(value: Level.college, child: Text('Collège')),
                        DropdownMenuItem(value: Level.lycee, child: Text('Lycée')),
                      ],
                      onChanged: (value) => setState(() => _niveau = value!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telephoneController,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => v?.isNotEmpty == true ? null : 'Téléphone requis',
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveStudent,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isEditing ? Colors.orange : Colors.blue,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEditing ? 'Modifier' : 'Ajouter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../widgets/loading_widget.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirebaseService();

    return Scaffold(
      body: StreamBuilder<Map<String, int>>(
        stream: service.streamStudentsByLevel(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const LoadingWidget();
          }

          final data = snapshot.data!;
          final total = data.values.reduce((a, b) => a + b);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 4,
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'Total des étudiants',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        total.toString(),
                        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Répartition par niveau',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildLevelTile('Primaire', data['Primaire'] ?? 0, total, Colors.green),
              const SizedBox(height: 8),
              _buildLevelTile('Collège', data['Collège'] ?? 0, total, Colors.orange),
              const SizedBox(height: 8),
              _buildLevelTile('Lycée', data['Lycée'] ?? 0, total, Colors.purple),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLevelTile(String title, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total) * 100 : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  ],
                ),
                Text('$count étudiants', style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
            // ✅ Version corrigée : utiliser minHeight au lieu de height
            LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey.shade200,
              color: color,
              minHeight: 8,  // ← Correction ici
            ),
            const SizedBox(height: 4),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}
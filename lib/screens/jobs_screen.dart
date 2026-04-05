import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/job_model.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('jobs').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF2196F3)));
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.work, size: 60, color: Colors.white24),
                const SizedBox(height: 16),
                const Text('Вакансий пока нет', style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => _addSampleJobs(),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2196F3)),
                  child: const Text('Добавить тестовые данные', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        }
        final items = docs.map((doc) => Job.fromFirestore(doc)).toList();
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A3A4A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(item.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                        ),
                        if (item.isRemote)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.green),
                            ),
                            child: const Text('Удалённо',
                                style: TextStyle(color: Colors.green, fontSize: 11)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(item.company,
                        style: const TextStyle(color: Color(0xFF2196F3), fontSize: 14)),
                    const SizedBox(height: 8),
                    Text(item.description, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.schedule, size: 14, color: Colors.white38),
                        const SizedBox(width: 4),
                        Text(item.schedule,
                            style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        const SizedBox(width: 16),
                        const Icon(Icons.attach_money, size: 14, color: Colors.white38),
                        const SizedBox(width: 4),
                        Text(item.salary,
                            style: const TextStyle(color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addSampleJobs() async {
    final samples = [
      {'title': 'Junior Flutter Developer', 'company': 'Tech Almaty', 'description': 'Разработка мобильных приложений', 'schedule': 'Гибкий график', 'salary': '150 000 тг', 'is_remote': true},
      {'title': 'Контент-менеджер', 'company': 'MediaGroup KZ', 'description': 'Ведение социальных сетей компании', 'schedule': 'Частичная занятость', 'salary': '80 000 тг', 'is_remote': true},
      {'title': 'Баристa', 'company': 'Coffee BOOM', 'description': 'Приготовление кофе и работа с клиентами', 'schedule': '2/2 график', 'salary': '100 000 тг', 'is_remote': false},
    ];
    for (final s in samples) {
      await FirebaseFirestore.instance.collection('jobs').add(s);
    }
  }
}
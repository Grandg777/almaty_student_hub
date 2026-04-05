import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('events').snapshots(),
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
                const Icon(Icons.event, size: 60, color: Colors.white24),
                const SizedBox(height: 16),
                const Text('Событий пока нет', style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => _addSampleEvents(),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2196F3)),
                  child: const Text('Добавить тестовые данные', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          );
        }
        final items = docs.map((doc) => Event.fromFirestore(doc)).toList();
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: item.isFree
                            ? [const Color(0xFF2196F3), const Color(0xFF00BCD4)]
                            : [const Color(0xFF9C27B0), const Color(0xFF673AB7)],
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(item.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.isFree ? 'БЕСПЛАТНО' : 'ПЛАТНОЕ',
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.description, style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: Colors.white38),
                            const SizedBox(width: 4),
                            Text(item.date, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                            const SizedBox(width: 16),
                            const Icon(Icons.location_on, size: 14, color: Colors.white38),
                            const SizedBox(width: 4),
                            Expanded(child: Text(item.location,
                                style: const TextStyle(color: Colors.white38, fontSize: 12))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addSampleEvents() async {
    final samples = [
      {'title': 'IT Хакатон Алматы 2026', 'description': 'Соревнование по программированию для студентов', 'date': '15 апреля 2026', 'location': 'Технопарк Алатау', 'is_free': true},
      {'title': 'Карьерная ярмарка', 'description': 'Встреча с работодателями города', 'date': '20 апреля 2026', 'location': 'КБТУ, главный корпус', 'is_free': true},
      {'title': 'Мастер-класс по Flutter', 'description': 'Разработка мобильных приложений с нуля', 'date': '25 апреля 2026', 'location': 'Google Dev Space', 'is_free': false},
    ];
    for (final s in samples) {
      await FirebaseFirestore.instance.collection('events').add(s);
    }
  }
}
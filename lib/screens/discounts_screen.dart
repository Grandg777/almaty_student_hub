import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/discount_model.dart';

class DiscountsScreen extends StatefulWidget {
  const DiscountsScreen({super.key});

  @override
  State<DiscountsScreen> createState() => _DiscountsScreenState();
}

class _DiscountsScreenState extends State<DiscountsScreen> {
  final _db = FirebaseFirestore.instance;
  String _selectedCategory = 'Все';
  final List<String> _categories = ['Все', 'Еда', 'Досуг', 'Образование', 'Одежда'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          color: const Color(0xFF1A3A4A),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _categories.map((cat) {
                final isSelected = cat == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    backgroundColor: const Color(0xFF0F2027),
                    selectedColor: const Color(0xFF2196F3),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.white54,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _selectedCategory == 'Все'
                ? _db.collection('discounts').snapshots()
                : _db.collection('discounts').where('category', isEqualTo: _selectedCategory).snapshots(),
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
                      const Icon(Icons.local_offer, size: 60, color: Colors.white24),
                      const SizedBox(height: 16),
                      const Text('Скидок пока нет', style: TextStyle(color: Colors.white54)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _addSampleDiscounts,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2196F3)),
                        child: const Text('Добавить тестовые данные', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                );
              }
              final items = docs.map((doc) => Discount.fromFirestore(doc)).toList();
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
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2196F3).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.discount,
                          style: const TextStyle(
                            color: Color(0xFF2196F3),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      title: Text(item.name,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(item.description, style: const TextStyle(color: Colors.white70)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 14, color: Colors.white38),
                              const SizedBox(width: 4),
                              Expanded(child: Text(item.address,
                                  style: const TextStyle(color: Colors.white38, fontSize: 12))),
                            ],
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00BCD4).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF00BCD4)),
                        ),
                        child: Text(item.category,
                            style: const TextStyle(color: Color(0xFF00BCD4), fontSize: 11)),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _addSampleDiscounts() async {
    final samples = [
      {'name': 'Coffee BOOM', 'category': 'Еда', 'description': 'Скидка на все напитки', 'discount': '-20%', 'address': 'ул. Абая 10', 'phone': '+7 727 123 45 67'},
      {'name': 'Кинотеатр Арман', 'category': 'Досуг', 'description': 'Скидка на утренние сеансы', 'discount': '-30%', 'address': 'пр. Достык 55', 'phone': '+7 727 234 56 78'},
      {'name': 'Спортзал FitLife', 'category': 'Досуг', 'description': 'Скидка на абонемент', 'discount': '-15%', 'address': 'ул. Толе би 20', 'phone': '+7 727 345 67 89'},
      {'name': 'Книжный мир', 'category': 'Образование', 'description': 'Скидка на учебники', 'discount': '-25%', 'address': 'ул. Панфилова 5', 'phone': '+7 727 456 78 90'},
    ];
    for (final s in samples) {
      await FirebaseFirestore.instance.collection('discounts').add(s);
    }
  }
}
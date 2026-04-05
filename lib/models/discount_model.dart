import 'package:cloud_firestore/cloud_firestore.dart';

class Discount {
  final String id;
  final String name;
  final String category;
  final String description;
  final String discount;
  final String address;
  final String phone;

  Discount({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.discount,
    required this.address,
    required this.phone,
  });

  factory Discount.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Discount(
      id: doc.id,
      name: d['name'] ?? '',
      category: d['category'] ?? '',
      description: d['description'] ?? '',
      discount: d['discount'] ?? '',
      address: d['address'] ?? '',
      phone: d['phone'] ?? '',
    );
  }
}
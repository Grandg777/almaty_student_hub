import 'package:cloud_firestore/cloud_firestore.dart';

class Job {
  final String id;
  final String title;
  final String company;
  final String description;
  final String schedule;
  final String salary;
  final bool isRemote;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.description,
    required this.schedule,
    required this.salary,
    required this.isRemote,
  });

  factory Job.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Job(
      id: doc.id,
      title: d['title'] ?? '',
      company: d['company'] ?? '',
      description: d['description'] ?? '',
      schedule: d['schedule'] ?? '',
      salary: d['salary'] ?? '',
      isRemote: d['is_remote'] ?? false,
    );
  }
}
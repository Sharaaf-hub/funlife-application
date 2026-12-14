
import 'package:cloud_firestore/cloud_firestore.dart';

class Activity {
  final String id;
  final String userId;
  final String name;
  final String description;
  final String category;
  final DateTime date;
  final bool isCompleted;

  Activity({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.category,
    required this.date,
    this.isCompleted = false,
  });

  // Convert activity data into a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'description': description,
      'category': category,
      'date': Timestamp.fromDate(date),
      'isCompleted': isCompleted,
    };
  }

  // Convert Firestore data into an Activity object
  factory Activity.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    final dateValue = map['date'];

    return Activity(
      id: id,
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      date: dateValue is Timestamp
          ? dateValue.toDate()
          : DateTime.parse(dateValue.toString()),
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}

// data/todo_model.dart
import 'dart:convert'; // For jsonEncode in toMap if needed, though usually not directly used here

class TodoModel {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime? dueDate;
  bool isCompleted;
  final String? dayOfWeek;

  TodoModel({
    required this.id,
    required this.name,
    required this.createdAt,
    this.dueDate,
    this.isCompleted = false,
    this.dayOfWeek,
  });

  TodoModel copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    DateTime? dueDate,
    bool? isCompleted,
    String? dayOfWeek,
  }) {
    return TodoModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    );
  }

  // Factory constructor for creating a new TodoModel instance from a map.
  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as String,
      name: json['name'] as String,
      // Dates are often stored as ISO 8601 strings in JSON
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
      isCompleted: json['isCompleted'] as bool? ?? false, // Handle potential null if API omits it
      dayOfWeek: json['dayOfWeek'] as String?,
    );
  }

  // Method for converting a TodoModel instance to a map.
  Map<String, dynamic> toMap() {
    return {
      'id': id, // Usually, you don't send the ID when creating a new item if the backend generates it.
      // For updates, the ID is often part of the URL. Adjust as needed.
      'name': name,
      'createdAt': createdAt.toIso8601String(), // Store dates as ISO 8601 strings
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'dayOfWeek': dayOfWeek,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TodoModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

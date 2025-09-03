import 'dart:convert';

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

  factory TodoModel.fromJson(Map<String, dynamic> json) {
    return TodoModel(
      id: json['id'] as String,
      name: json['name'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate'] as String) : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      dayOfWeek: json['dayOfWeek'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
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

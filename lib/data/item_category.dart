import 'package:equatable/equatable.dart';

class ItemCategoryResponse extends Equatable {
  final String result;
  final String message;
  final ItemCategoryContent content;

  const ItemCategoryResponse({
    required this.result,
    required this.message,
    required this.content,
  });

  factory ItemCategoryResponse.fromJson(Map<String, dynamic> json) {
    return ItemCategoryResponse(
      result: json['result'] as String,
      message: json['message'] as String,
      content: ItemCategoryContent.fromJson(json['content'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'result': result,
      'message': message,
      'content': content.toJson(),
    };
  }

  @override
  List<Object?> get props => [result, message, content];
}

class ItemCategoryContent extends Equatable {
  final int count;
  final String? next;
  final String? previous;
  final List<ItemCategory> results;

  const ItemCategoryContent({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory ItemCategoryContent.fromJson(Map<String, dynamic> json) {
    return ItemCategoryContent(
      count: json['count'] as int,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: (json['results'] as List<dynamic>)
          .map((e) => ItemCategory.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'next': next,
      'previous': previous,
      'results': results.map((e) => e.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [count, next, previous, results];
}

class ItemCategory extends Equatable {
  final String id;
  final String measurementName;
  final String name;
  final String description;
  final String color;
  final String measurement;
  final String icon;
  final int itemCount;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final String recordTime;

  const ItemCategory({
    required this.id,
    required this.measurementName,
    required this.name,
    required this.description,
    required this.color,
    required this.measurement,
    required this.icon,
    required this.itemCount,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
  });

  factory ItemCategory.fromJson(Map<String, dynamic> json) {
    return ItemCategory(
      id: json['_id'] as String,
      measurementName: json['measurement_name'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      color: json['color'] as String,
      measurement: json['measurement'] as String,
      icon: json['icon'] as String,
      itemCount: json['item_count'] as int,
      isDeleted: json['is_deleted'] as bool,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      recordTime: json['record_time'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'measurement_name': measurementName,
      'name': name,
      'description': description,
      'color': color,
      'measurement': measurement,
      'icon': icon,
      'item_count': itemCount,
      'is_deleted': isDeleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'record_time': recordTime,
    };
  }

  @override
  List<Object?> get props => [
    id,
    measurementName,
    name,
    description,
    color,
    measurement,
    icon,
    itemCount,
    isDeleted,
    createdAt,
    updatedAt,
    recordTime,
  ];
}

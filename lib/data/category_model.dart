// In yerase/lib/data/category_model.dart

class CategoryModel {
  final String id;
  final String name;
  final String description; // Non-nullable
  final String? color;
  final String icon;        // Non-nullable

  CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    this.color,
    required this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] as String? ?? '', // SAFE: Provides default if null
      name: json['name'] as String? ?? 'Uncategorized', // SAFE
      description: json['description'] as String? ?? '', // SAFE: Default for non-nullable description
      color: json['color'] as String?, // OK: Model field 'color' is nullable
      icon: json['icon'] as String? ?? '', // SAFE: Default for non-nullable icon (THIS IS LINE 18, char 15 in your snippet)
    );
  }
}

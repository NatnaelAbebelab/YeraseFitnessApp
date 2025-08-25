class ShopItemCategoryModel {
  final String id;
  final String measurementName;
  final String name;
  final String description;
  final String color;
  final String measurement;
  final String icon;
  final int itemCount;

  ShopItemCategoryModel({
    required this.id,
    required this.measurementName,
    required this.name,
    required this.description,
    required this.color,
    required this.measurement,
    required this.icon,
    required this.itemCount,
  });

  factory ShopItemCategoryModel.fromJson(Map<String, dynamic> json) {
    return ShopItemCategoryModel(
      id: json['_id'] as String? ?? '',
      measurementName: json['measurement_name'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      color: json['color'] as String? ?? '',
      measurement: json['measurement'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      itemCount: json['item_count'] is int
          ? json['item_count'] as int
          : int.tryParse(json['item_count'].toString()) ?? 0,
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
    };
  }
}

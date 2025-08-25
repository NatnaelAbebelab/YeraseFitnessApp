import 'dart:developer';

class PackagePlan {
  final String id;
  final String name;
  final double price;
  final int duration;
  final List<String> offers;
  final List<String> parsedEntities;
  final String overview;

  PackagePlan({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.offers,
    required this.parsedEntities,
    required this.overview,
  });

  factory PackagePlan.fromJson(Map<String, dynamic> json) {
    List<String> parseEntitiesList(dynamic entityData) {
      final List<String> result = [];
      if (entityData is List) {
        for (var item in entityData) {
          if (item is String) {
            result.addAll(item
                .split(',')
                .map((e) => e.toLowerCase().trim())
                .where((e) => e.isNotEmpty));
          }
        }
      } else if (entityData is String) {
        result.addAll(entityData
            .split(',')
            .map((e) => e.toLowerCase().trim())
            .where((e) => e.isNotEmpty));
      }
      return result.toSet().toList();
    }

    String parsedId = json['_id'] as String? ?? '';
    if (parsedId.isEmpty) {
      log("[ERROR] PackagePlan.fromJson: _id is missing or empty! Assigning a fallback ID.");
      parsedId = 'fallback_id_${DateTime.now().millisecondsSinceEpoch}_${json['name'] ?? 'unknown'}';
    }

    List<String> finalParsedEntities = parseEntitiesList(json['entity']);

    return PackagePlan(
      id: parsedId,
      name: json['name'] as String? ?? 'Unnamed Package',
      price: double.tryParse(json['price']?.toString() ?? '0.0') ?? 0.0,
      duration: json['duration'] is int
          ? json['duration']
          : int.tryParse(json['duration']?.toString() ?? '30') ?? 30,
      offers: (json['offers'] as List<dynamic>?)
          ?.map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList() ??
          [],
      parsedEntities: finalParsedEntities,
      overview: json['overview'] as String? ?? '',
    );
  }

  @override
  String toString() {
    return 'PackagePlan(id: $id, name: $name, price: $price, entities: $parsedEntities)';
  }
}
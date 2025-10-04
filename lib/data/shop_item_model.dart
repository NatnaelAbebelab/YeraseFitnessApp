class ShopItem {
  final String id;
  final String name;
  final String category;
  final String thumbnail;
  final String overview;
  final String price;
  final String quantity;
  final String totalPurchasedCount;
  final String? minValue;
  final String? maxValue;final List<String>? sizes; // Expects null or a list like ["XS", "S", "L"]
  final String? description;
  final List<String>? variationImg;
  final List<String>? variationColor;
  final List<int>? variationQty; // Parsed from strings like ["50", "50"]
  final bool? isDeleted;
  final String? createdAt;
  final String? updatedAt;
  final String? recordTime;

  ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.thumbnail,
    required this.overview,
    required this.price,
    required this.quantity,
    required this.totalPurchasedCount,
    this.minValue,
    this.maxValue,
    this.sizes,
    this.description,
    this.variationImg,
    this.variationColor,
    this.variationQty,
    this.isDeleted,
    this.createdAt,
    this.updatedAt,
    this.recordTime,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    List<String>? parsedSizes;
    final rawSizes = json['sizes'];

    if (rawSizes is List) {
      parsedSizes = rawSizes
          .map((item) => item.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (parsedSizes.isEmpty) {
        parsedSizes = null;
      }
    } else if (rawSizes is String) {
      final trimmedSizeString = rawSizes.trim();
      if (trimmedSizeString == "-" || trimmedSizeString.isEmpty) {
        parsedSizes = null;
      } else {
        parsedSizes = null;
      }
    } else {
      parsedSizes = null;
    }

    List<String>? parseStringList(dynamic rawList) {
      if (rawList is List) {
        var list = rawList
            .map((item) => item.toString().trim())
            .where((s) => s.isNotEmpty)
            .toList();
        return list.isNotEmpty ? list : null;
      }
      return null;
    }

    return ShopItem(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      price: json['price']?.toString() ?? '0',
      quantity: json['quantity']?.toString() ?? '0',
      totalPurchasedCount:
      json['total_purchase_count']?.toString() ?? '0',
      minValue: json['min_value'] as String?,
      maxValue: json['max_value'] as String?,
      sizes: parsedSizes,
      description: json['description'] as String?,
      variationImg: parseStringList(json['variation_img']),
      variationColor: parseStringList(json['variation_color']),
      variationQty: json['variation_qty'] != null &&
          json['variation_qty'] is List
          ? (json['variation_qty'] as List<dynamic>)
          .map<int>((qty) {
        if (qty is String) {
          return int.tryParse(qty.trim()) ?? 0;
        }
        if (qty is int) {
          return qty;
        }
        if (qty is num) {
          return qty.toInt();
        }
        return 0;
      })
          .toList()
          : null,
      isDeleted: json['is_deleted'] as bool?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      recordTime: json['record_time'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'category': category,
      'thumbnail': thumbnail,
      'overview': overview,
      'price': price,
      'quantity': quantity,
      'total_purchase_count': totalPurchasedCount,
      'min_value': minValue,
      'max_value': maxValue,
      'sizes': sizes,
      'description': description,
      'variation_img': variationImg,
      'variation_color': variationColor,
      'variation_qty': variationQty,
      'is_deleted': isDeleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'record_time': recordTime,
    }..removeWhere((key, value) =>
    value == null);
  }

  @override
  String toString() {
    return 'ShopItem(id: $id, name: $name, sizes: $sizes, price: $price)';
  }
}
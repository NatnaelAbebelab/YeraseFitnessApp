class ShopItem {
  final String id;
  final String name;
  final String category;
  final String thumbnail;
  final String overview;
  final String price;
  final String quantity;
  final String totalPurchasedCount;
  // Add other fields if needed

  ShopItem({
    required this.id,
    required this.name,
    required this.category,
    required this.thumbnail,
    required this.overview,
    required this.price,
    required this.quantity,
    required this.totalPurchasedCount
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      overview: json['overview'] as String? ?? '',
      price: json['price'] as String? ?? '0',
      quantity: json['quantity'] as String? ?? '0',
      totalPurchasedCount: json['total_purchase_count'] as String? ?? '0',
    );
  }
}

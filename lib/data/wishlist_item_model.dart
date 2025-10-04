import 'dart:developer';

class WishlistItem {
  final String id;
  final String name;
  final String thumbnail;
  final String price;

  WishlistItem({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.price,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    try {
      return WishlistItem(
        id: json['_id'] as String,
        name: json['name'] as String,
        thumbnail: json['thumbnail'] as String,
        price: json['price'] as String,
      );
    } catch (e, s) {
      log('Error parsing WishlistItem from JSON: $json', error: e, stackTrace: s, name: 'WishlistItem.fromJson');
      // Re-throw the error to be caught by the repository's error handling
      rethrow;
    }
  }
}
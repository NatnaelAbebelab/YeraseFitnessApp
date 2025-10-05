import 'dart:developer';

class Cart {
  final List<CartItem> items;
  final double totalPrice;

  Cart({required this.items, required this.totalPrice});

  factory Cart.fromJson(Map<String, dynamic> json) {
    try {
      var itemsList = (json['items'] as List)
          .map((itemJson) => CartItem.fromJson(itemJson as Map<String, dynamic>))
          .toList();

      return Cart(
        items: itemsList,
        totalPrice: double.tryParse(json['total_price'] as String? ?? '0.0') ?? 0.0,
      );
    } catch (e, s) {
      log('Error parsing Cart from JSON: $json', error: e, stackTrace: s, name: 'Cart.fromJson');
      rethrow;
    }
  }
}

class CartItem {
  final String id;
  final String name;
  final String thumbnail;
  final int quantity;
  final String? color;
  final String? measurement;
  final String price;

  CartItem({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.quantity,
    this.color,
    this.measurement,
    required this.price,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    try {
      return CartItem(
        id: json['_id'] as String,
        name: json['name'] as String,
        thumbnail: json['thumbnail'] as String,
        quantity: json['quantity'] as int,
        color: json['color'] as String?,
        measurement: json['measurement'] as String?,
        price: json['price'] as String,
      );
    } catch (e, s) {
      log('Error parsing CartItem from JSON: $json', error: e, stackTrace: s, name: 'CartItem.fromJson');
      rethrow;
    }
  }
}

import 'dart:developer';

class EcommercePayment {
  final String id;
  final String method;
  final List<EcommerceItemDetail> itemsDetail;
  final String orderId;
  final String userEmail;
  final String userPhone;
  final List<int> quantity;
  final String totalPrice;
  final String proof;
  final String status;
  final String createdAt;

  EcommercePayment({
    required this.id,
    required this.method,
    required this.itemsDetail,
    required this.orderId,
    required this.userEmail,
    required this.userPhone,
    required this.quantity,
    required this.totalPrice,
    required this.proof,
    required this.status,
    required this.createdAt,
  });

  factory EcommercePayment.fromJson(Map<String, dynamic> json) {
    try {
      return EcommercePayment(
        id: json['_id'] as String,
        method: json['method'] as String? ?? 'N/A',
        itemsDetail: (json['items_detail'] as List<dynamic>? ?? [])
            .map((item) => EcommerceItemDetail.fromJson(item as Map<String, dynamic>))
            .toList(),
        orderId: json['order_id'] as String? ?? 'N/A',
        userEmail: json['user_email'] as String? ?? 'N/A',
        userPhone: json['user_phone'] as String? ?? 'N/A',
        quantity: List<int>.from(json['quantity'] as List<dynamic>? ?? []),
        totalPrice: json['total_price'] as String? ?? '0.00',
        proof: json['proof'] as String? ?? '',
        status: json['status'] as String? ?? 'unknown',
        createdAt: json['created_at'] as String? ?? '',
      );
    } catch (e, s) {
      log('Error parsing EcommercePayment from JSON: $json', error: e, stackTrace: s, name: 'EcommercePayment.fromJson');
      rethrow;
    }
  }
}

class EcommerceItemDetail {
  final String id;
  final String name;
  final String price;

  EcommerceItemDetail({
    required this.id,
    required this.name,
    required this.price,
  });

  factory EcommerceItemDetail.fromJson(Map<String, dynamic> json) {
    return EcommerceItemDetail(
      id: json['_id'] as String,
      name: json['name'] as String? ?? 'Unknown Item',
      price: json['price'] as String? ?? '0',
    );
  }
}


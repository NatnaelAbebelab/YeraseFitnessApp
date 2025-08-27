class PackageInfo {
  final String id;
  final String name;
  final String price;
  final int duration;

  PackageInfo({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
  });

  factory PackageInfo.fromJson(Map<String, dynamic> json) {
    return PackageInfo(
      id: json['_id'] as String,
      name: json['name'] as String,
      price: json['price'] as String,
      duration: json['duration'] as int,
    );
  }
}

class PackagePaymentConfirmation {
  final String id;
  final PackageInfo package;
  final String price;
  final String method;
  final String status;
  final String createdAt;

  PackagePaymentConfirmation({
    required this.id,
    required this.package,
    required this.price,
    required this.method,
    required this.status,
    required this.createdAt,
  });

  factory PackagePaymentConfirmation.fromJson(Map<String, dynamic> json) {
    return PackagePaymentConfirmation(
      id: json['_id'] as String,
      package: PackageInfo.fromJson(json['package'] as Map<String, dynamic>),
      price: json['price'] as String,
      method: json['method'] as String,
      status: json['status'] as String,
      createdAt: json['created_at'] as String,
    );
  }

  String get formattedDate {
    try {
      final date = DateTime.parse(createdAt);
      return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    } catch (e) {
      return createdAt;
    }
  }
}

import 'package:flutter/foundation.dart';

@immutable
class PaymentMethodModel {
  final String id;
  final String name;
  final String accountHolder;
  final String accountNumber;
  final String? icon; // Icon can be part of the URL, handle accordingly
  final String createdAt;
  final String updatedAt;

  const PaymentMethodModel({
    required this.id,
    required this.name,
    required this.accountHolder,
    required this.accountNumber,
    this.icon,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      accountHolder: json['account_holder'] as String,
      accountNumber: json['account_num'] as String,
      icon: json['icon'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  // Optional: If you need to convert back to JSON for some reason
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'account_holder': accountHolder,
      'account_num': accountNumber,
      'icon': icon,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  // For debugging and logging
  @override
  String toString() {
    return 'PaymentMethodModel(id: $id, name: $name, accountHolder: $accountHolder, accountNumber: $accountNumber, icon: $icon, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

class SubscriptionPackageInfo {
  final String id;
  final String name;
  final String overview;
  final List<String> offers;
  final List<String> entity;
  final String price;
  final int duration;
  final String subscribers;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final String recordTime;

  SubscriptionPackageInfo({
    required this.id,
    required this.name,
    required this.overview,
    required this.offers,
    required this.entity,
    required this.price,
    required this.duration,
    required this.subscribers,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
  });

  factory SubscriptionPackageInfo.fromJson(Map<String, dynamic> json) {
    return SubscriptionPackageInfo(
      id: json['_id'] as String,
      name: json['name'] as String,
      overview: json['overview'] as String,
      offers: List<String>.from(json['offers'] as List),
      entity: (() {
        final List<String> result = [];
        final entityData = json['entity'];
        if (entityData is List) {
          for (var item in entityData) {
            if (item is String) {
              result.addAll(item.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
            }
          }
        } else if (entityData is String) {
          result.addAll(entityData.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty));
        }
        return result.toSet().toList();
      })(),
      price: json['price'] as String,
      duration: json['duration'] as int,
      subscribers: json['subscribers'] as String,
      isDeleted: json['is_deleted'] as bool,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      recordTime: json['record_time'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'overview': overview,
      'offers': offers,
      'entity': [entity.join(', ')],
      'price': price,
      'duration': duration,
      'subscribers': subscribers,
      'is_deleted': isDeleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'record_time': recordTime,
    };
  }
}

class SubscriptionUserInfo {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String role;

  SubscriptionUserInfo({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
  });

  factory SubscriptionUserInfo.fromJson(Map<String, dynamic> json) {
    return SubscriptionUserInfo(
      id: json['id'] as int,
      username: json['username'] as String,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'role': role,
    };
  }
}

class SubscriptionDetail {
  final String id;
  final SubscriptionPackageInfo package;
  final SubscriptionUserInfo user;
  final String price;
  final String proof;
  final String method;
  final String status;
  final bool isDeleted;
  final String createdAt;
  final String updatedAt;
  final String recordTime;

  SubscriptionDetail({
    required this.id,
    required this.package,
    required this.user,
    required this.price,
    required this.proof,
    required this.method,
    required this.status,
    required this.isDeleted,
    required this.createdAt,
    required this.updatedAt,
    required this.recordTime,
  });


  factory SubscriptionDetail.fromJson(Map<String, dynamic> json) {
    return SubscriptionDetail(
      id: json['_id'] as String,
      package: SubscriptionPackageInfo.fromJson(json['package'] as Map<String, dynamic>),
      user: SubscriptionUserInfo.fromJson(json['user'] as Map<String, dynamic>),
      price: json['price'] as String,
      proof: json['proof'] as String,
      method: json['method'] as String,
      status: json['status'] as String,
      isDeleted: json['is_deleted'] as bool,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      recordTime: json['record_time'] as String,
    );
  }

  bool get isConfirmed {
    final lowerStatus = status.toLowerCase();
    return lowerStatus == 'active' || lowerStatus == 'confirmed';
  }

  DateTime? get effectiveStartDate {
    if (!isConfirmed) return null;
    try {
      return DateTime.tryParse(updatedAt);
    } catch (e) {
      print("Error parsing updatedAt for SubscriptionDetail $id: $e");
      try {
        return DateTime.tryParse(createdAt);
      } catch (e2) {
        print("Error parsing createdAt for SubscriptionDetail $id: $e2");
        return null;
      }
    }
  }

  DateTime? get calculatedEndDate {
    if (!isConfirmed) return null;
    final start = effectiveStartDate;
    if (start == null) return null;
    return start.add(Duration(days: package.duration));
  }

  String get displayCurrency => "Br.";

  double? get parsedPrice {
    return double.tryParse(price);
  }

  bool get isEffectivelyActiveForDisplay {
    if (!isConfirmed) return false;
    final endDate = calculatedEndDate;
    return endDate != null && endDate.isAfter(DateTime.now());
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'package': package.toJson(),
      'user': user.toJson(),
      'price': price,
      'proof': proof,
      'method': method,
      'status': status,
      'is_deleted': isDeleted,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'record_time': recordTime,
    };
  }
}

class SubscriptionApiResponse {
  final String result;
  final String message;
  final SubscriptionDetail? content;

  SubscriptionApiResponse({
    required this.result,
    required this.message,
    this.content,
  });

  factory SubscriptionApiResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionApiResponse(
      result: json['result'] as String,
      message: json['message'] as String,
      content: json['content'] != null
          ? SubscriptionDetail.fromJson(json['content'] as Map<String, dynamic>)
          : null,
    );
  }
}

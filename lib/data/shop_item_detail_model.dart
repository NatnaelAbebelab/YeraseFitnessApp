class ShopItemDetailResponse {
  final String result;
  final String message;
  final ShopItemDetailData? content;

  ShopItemDetailResponse({
    required this.result,
    required this.message,
    this.content,
  });

  factory ShopItemDetailResponse.fromJson(Map<String, dynamic> json) {
    return ShopItemDetailResponse(
      result: json['result'] as String? ?? 'error',
      message: json['message'] as String? ?? 'Unknown error',
      content: json['result'] == 'success' && json['content'] != null
          ? ShopItemDetailData.fromJson(json['content'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ShopItemDetailData {
  final String id;
  final String name;
  final DetailCategoryInfo? category;
  final String? minValue;
  final String? maxValue;
  final String thumbnail;
  final String overview;
  final String? description;
  final Map<String, DetailVariation> variations;
  final DetailMeasurement? measurementInfo;
  final String price;
  final String totalPurchaseCount;
  final String quantity;
  final DetailReviewCounts? reviewCounts;
  final Map<String, dynamic>? reviews;
  final Map<String, dynamic>? userReview;

  ShopItemDetailData({
    required this.id,
    required this.name,
    this.category,
    this.minValue,
    this.maxValue,
    required this.thumbnail,
    required this.overview,
    this.description,
    required this.variations,
    this.measurementInfo,
    required this.price,
    required this.totalPurchaseCount,
    required this.quantity,
    this.reviewCounts,
    this.reviews,
    this.userReview,
  });

  factory ShopItemDetailData.fromJson(Map<String, dynamic> json) {
    String? parseNullableString(dynamic value) {
      if (value == null) return null;
      return value.toString();
    }

    String parseStringWithDefault(dynamic value, String defaultValue) {
      if (value == null) return defaultValue;
      return value.toString();
    }

    Map<String, DetailVariation> parsedVariations = {};
    final rawVariationData = json['variation'];
    if (rawVariationData is Map<String, dynamic>) {
      rawVariationData.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          parsedVariations[key] = DetailVariation.fromJson(value);
        }
      });
    }

    DetailCategoryInfo? parsedCategory;
    final rawCategoryData = json['category'];
    if (rawCategoryData is Map<String, dynamic>) {
      parsedCategory = DetailCategoryInfo.fromJson(rawCategoryData);
    }

    DetailMeasurement? parsedMeasurementInfo;
    final rawMeasurementData = json['measurement'];
    if (rawMeasurementData is Map<String, dynamic>) {
      parsedMeasurementInfo = DetailMeasurement.fromJson(rawMeasurementData);
    }

    DetailReviewCounts? parsedReviewCounts;
    final rawReviewCountsData = json['review_counts'];
    if (rawReviewCountsData is Map<String, dynamic>) {
      parsedReviewCounts = DetailReviewCounts.fromJson(rawReviewCountsData);
    }

    Map<String, dynamic>? parsedReviews;
    final rawReviewsData = json['reviews'];
    if (rawReviewsData is Map<String, dynamic>) {
      parsedReviews = rawReviewsData;
    }

    Map<String, dynamic>? parsedUserReview;
    final rawUserReviewData = json['user_review'];
    if (rawUserReviewData is Map<String, dynamic>) {
      parsedUserReview = rawUserReviewData;
    }

    return ShopItemDetailData(
      id: json['_id'] as String? ?? '',
      name: parseStringWithDefault(json['name'], ''),
      category: parsedCategory,
      minValue: parseNullableString(json['min_value']),
      maxValue: parseNullableString(json['max_value']),
      thumbnail: parseStringWithDefault(json['thumbnail'], ''),
      overview: parseStringWithDefault(json['overview'], ''),
      description: parseNullableString(json['description']),
      variations: parsedVariations,
      measurementInfo: parsedMeasurementInfo,
      price: parseStringWithDefault(json['price'], '0'),
      totalPurchaseCount:
      parseStringWithDefault(json['total_purchase_count'], '0'),
      quantity: parseStringWithDefault(json['quantity'], '0'),
      reviewCounts: parsedReviewCounts,
      reviews: parsedReviews,
      userReview: parsedUserReview,
    );
  }

  @override
  String toString() {
    return '''ShopItemDetailData(
      id: $id,
      name: $name,
      category: ${category?.name},
      price: $price,
      quantity: $quantity,
      userReview: $userReview,
      reviews: $reviews,
      reviewCounts: $reviewCounts,
      variations: $variations
    )''';
  }
}

class DetailCategoryInfo {
  final String id;
  final String name;
  final String? color;
  final String? measurement;

  DetailCategoryInfo({
    required this.id,
    required this.name,
    this.color,
    this.measurement,
  });

  factory DetailCategoryInfo.fromJson(Map<String, dynamic> json) {
    return DetailCategoryInfo(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      color: json['color'] as String?,
      measurement: json['measurement'] as String?,
    );
  }
}

class DetailVariation {
  final String? img;
  final String? color;
  final int? index;

  DetailVariation({this.img, this.color, this.index});

  factory DetailVariation.fromJson(Map<String, dynamic> json) {
    return DetailVariation(
      img: json['img'] as String?,
      color: json['color'] as String?,
      index: json['index'] as int?,
    );
  }
}

class DetailMeasurement {
  final bool? hasSize;
  final int? hasQuantity;
  final String? type;
  final String? min;
  final String? max;
  final List<String>? sizeOptions;
  final String? adjustableTypeLabel;

  DetailMeasurement({
    this.hasSize,
    this.hasQuantity,
    this.type,
    this.min,
    this.max,
    this.sizeOptions,
    this.adjustableTypeLabel,
  });

  factory DetailMeasurement.fromJson(Map<String, dynamic> json) {
    bool? parsedHasSize;
    final rawHasSize = json['has_size'];
    if (rawHasSize is bool) {
      parsedHasSize = rawHasSize;
    } else if (rawHasSize is int) {
      parsedHasSize = rawHasSize != 0;
    } else if (rawHasSize is String) {
      String lowerCaseRawHasSize = rawHasSize.toLowerCase().trim();
      if (lowerCaseRawHasSize == 'true' || lowerCaseRawHasSize == '1') {
        parsedHasSize = true;
      } else if (lowerCaseRawHasSize == 'false' || lowerCaseRawHasSize == '0') {
        parsedHasSize = false;
      }
    }

    List<String>? parsedSizeOptions;
    final rawApiSizes = json['sizes']; // as per your JSON: "sizes": ["XS", "S", "L"]
    if (rawApiSizes is List) {
      parsedSizeOptions = rawApiSizes
          .map((item) => item.toString().trim())
          .where((s) => s.isNotEmpty && s != "-")
          .toList();
      if (parsedSizeOptions.isEmpty) {
        parsedSizeOptions = null;
      }
    } else if (rawApiSizes is String) {
      final trimmedOptionString = rawApiSizes.trim();
      if (trimmedOptionString == "-" || trimmedOptionString.isEmpty) {
        parsedSizeOptions = null;
      } else {
        parsedSizeOptions = [trimmedOptionString];
      }
    }
    String? parseMinMaxString(dynamic value) {
      if (value == null) return null;
      String strValue = value.toString().trim();
      if (strValue.isEmpty || strValue == "-") return null;
      return strValue;
    }

    int? parsedHasQuantity;
    final rawHasQuantity = json['has_quantity'];
    if(rawHasQuantity is int){
      parsedHasQuantity = rawHasQuantity;
    } else if (rawHasQuantity is String){
      parsedHasQuantity = int.tryParse(rawHasQuantity.trim());
    } else if (rawHasQuantity is num){
      parsedHasQuantity = rawHasQuantity.toInt();
    }

    return DetailMeasurement(
      hasSize: parsedHasSize,
      hasQuantity: parsedHasQuantity,
      type: parseMinMaxString(json['type']),
      min: parseMinMaxString(json['min']),
      max: parseMinMaxString(json['max']),
      sizeOptions: parsedSizeOptions,
      adjustableTypeLabel: parseMinMaxString(json['adjustable_type_label']),
    );
  }
}

class DetailReviewCounts {
  final double? averageReview;
  final List<String>? fullstars;
  final List<dynamic>? halfstars;
  final int? totalReview;

  DetailReviewCounts({
    this.averageReview,
    this.fullstars,
    this.halfstars,
    this.totalReview,
  });

  factory DetailReviewCounts.fromJson(Map<String, dynamic> json) {
    return DetailReviewCounts(
      averageReview: (json['average_review'] as num?)?.toDouble(),
      fullstars: (json['fullstars'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      halfstars: json['halfstars'] as List<dynamic>?,
      totalReview: json['total_review'] as int?,
    );
  }
}


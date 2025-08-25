enum SubscriptionStatus { active, inactive, expired, none }

class SubscriptionDetail {
  final String packageName;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final String currency; // e.g. "USD"
  final double price;    // e.g. 29.99
  // You might have more fields like features, billingCycle (monthly/yearly), etc.

  SubscriptionDetail({
    required this.packageName,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.currency,
    required this.price,
  });

  // Helper to calculate remaining days
  int get remainingDays {
    if (status != SubscriptionStatus.active) return 0;
    final now = DateTime.now();
    if (now.isAfter(endDate)) return 0;
    return endDate.difference(now).inDays;
  }

  // Helper to calculate total duration in days
  int get totalDurationDays {
    return endDate.difference(startDate).inDays;
  }

  // Helper for progress (0.0 to 1.0)
  double get progress {
    if (status != SubscriptionStatus.active || totalDurationDays <= 0) return 0.0;
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0.0; // Not started yet
    if (now.isAfter(endDate)) return 1.0;   // Fully passed

    final daysPassed = now.difference(startDate).inDays;
    return (daysPassed / totalDurationDays).clamp(0.0, 1.0);
  }

  // Helper to format price
  String get formattedPrice {
    return "${price.toStringAsFixed(2)} $currency";
  }

  // Helper for status text
  String get statusText {
    switch (status) {
      case SubscriptionStatus.active:
        return "Active";
      case SubscriptionStatus.inactive:
        return "Inactive";
      case SubscriptionStatus.expired:
        return "Expired";
      case SubscriptionStatus.none:
        return "No Subscription";
    }
  }
}


part of 'subscription_bloc.dart';

abstract class SubscriptionEvent extends Equatable {
  const SubscriptionEvent();

  @override
  List<Object?> get props => [];
}

class CheckPackageSubscriptionStatus extends SubscriptionEvent {
  final String userId;
  final String packageId;

  const CheckPackageSubscriptionStatus({required this.userId, required this.packageId});

  @override
  List<Object?> get props => [userId, packageId];
}

class FetchUserActiveSubscription extends SubscriptionEvent {
  final String userId;

  const FetchUserActiveSubscription({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class UpgradeSubscriptionRequested extends SubscriptionEvent {
  final String userEmail;
  final String newPlanId;
  final String paymentMethodId;
  final File paymentProofImage;

  const UpgradeSubscriptionRequested({
    required this.userEmail,
    required this.newPlanId,
    required this.paymentMethodId,
    required this.paymentProofImage,
  });

  @override
  List<Object?> get props => [
    userEmail,
    newPlanId,
    paymentMethodId,
    paymentProofImage,
  ];
}
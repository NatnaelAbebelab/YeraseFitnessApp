part of 'package_subscription_bloc.dart'; // Will be created next

abstract class PackageSubscriptionEvent extends Equatable {
  const PackageSubscriptionEvent();

  @override
  List<Object?> get props => [];
}

class SubmitPackageSubscription extends PackageSubscriptionEvent {
  final String userEmail;
  final String planId;
  final String paymentMethodId;
  final File paymentProofImage;

  const SubmitPackageSubscription({
    required this.userEmail,
    required this.planId,
    required this.paymentMethodId,
    required this.paymentProofImage,
  });

  @override
  List<Object?> get props => [userEmail, planId, paymentMethodId, paymentProofImage];
}

// Optional: Event to reset the BLoC state if needed after a submission
class ResetPackageSubscriptionState extends PackageSubscriptionEvent {}
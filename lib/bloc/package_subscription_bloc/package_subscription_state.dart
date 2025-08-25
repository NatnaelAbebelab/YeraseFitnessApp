part of 'package_subscription_bloc.dart'; // Will be created next

abstract class PackageSubscriptionState extends Equatable {
  const PackageSubscriptionState();

  @override
  List<Object?> get props => [];
}

// Initial state, nothing has happened yet
class PackageSubscriptionInitial extends PackageSubscriptionState {}

// State when the subscription is being submitted to the backend
class PackageSubscriptionLoading extends PackageSubscriptionState {}

// State when the subscription was submitted successfully
class PackageSubscriptionSuccess extends PackageSubscriptionState {
  final String message; // Optional: to carry a success message from backend

  const PackageSubscriptionSuccess({this.message = "Subscription submitted successfully!"});

  @override
  List<Object?> get props => [message];
}

// State when there was an error during submission
class PackageSubscriptionFailure extends PackageSubscriptionState {
  final String errorMessage;

  const PackageSubscriptionFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
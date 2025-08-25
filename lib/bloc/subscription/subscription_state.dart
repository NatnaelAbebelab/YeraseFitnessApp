part of 'subscription_bloc.dart';

abstract class SubscriptionState extends Equatable {
  const SubscriptionState();

  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionUpgradeInProgress extends SubscriptionState {}

class PackageSubscriptionStatusChecked extends SubscriptionState {
  final SubscriptionDetail subscriptionDetail;
  final bool isSubscribed;

  const PackageSubscriptionStatusChecked({required this.subscriptionDetail, this.isSubscribed = true});

  @override
  List<Object?> get props => [subscriptionDetail, isSubscribed];
}

class UserSubscriptionLoaded extends SubscriptionState {
  final SubscriptionDetail subscriptionDetail;

  const UserSubscriptionLoaded({required this.subscriptionDetail});

  @override
  List<Object?> get props => [subscriptionDetail];
}

class NotSubscribed extends SubscriptionState {
  final String? message;
  const NotSubscribed({this.message});

  @override
  List<Object?> get props => [message];
}

class SubscriptionError extends SubscriptionState {
  final String message;
  final int? code;

  const SubscriptionError({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

class SubscriptionUpgradeSuccessful extends SubscriptionState {
  final String message;
  final SubscriptionDetail? updatedSubscriptionDetail;

  const SubscriptionUpgradeSuccessful({required this.message, this.updatedSubscriptionDetail});

  @override
  List<Object?> get props => [message, updatedSubscriptionDetail];
}

class SubscriptionUpgradeFailed extends SubscriptionState {
  final String errorMessage;

  const SubscriptionUpgradeFailed({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
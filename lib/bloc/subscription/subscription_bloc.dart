import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/subscription_models.dart';
import 'package:yerase/repositories/subscription_repository.dart';
part 'subscription_event.dart';
part 'subscription_state.dart';

class SubscriptionBloc extends Bloc<SubscriptionEvent, SubscriptionState> {
  final SubscriptionRepository subscriptionRepository;

  SubscriptionBloc({required this.subscriptionRepository}) : super(SubscriptionInitial()) {
    on<CheckPackageSubscriptionStatus>(_onCheckPackageSubscriptionStatus);
    on<FetchUserActiveSubscription>(_onFetchUserActiveSubscription);
    on<UpgradeSubscriptionRequested>(_onUpgradeSubscriptionRequested);
  }

  Future<void> _onCheckPackageSubscriptionStatus(
      CheckPackageSubscriptionStatus event,
      Emitter<SubscriptionState> emit,
      ) async {
    emit(SubscriptionLoading());
    final result = await subscriptionRepository.checkSubscriptionStatus(
      userId: event.userId,
      packageId: event.packageId,
    );
    result.fold(
          (failure) {
        if (failure.reason.toLowerCase().contains("no subscription is found")) {
          emit(NotSubscribed(message: failure.reason));
        } else {
          emit(SubscriptionError(message: failure.reason));
        }
      },
          (subscriptionDetail) => emit(PackageSubscriptionStatusChecked(subscriptionDetail: subscriptionDetail)),
    );
  }

  Future<void> _onFetchUserActiveSubscription(
      FetchUserActiveSubscription event,
      Emitter<SubscriptionState> emit,
      ) async {
    emit(SubscriptionLoading());
    final result = await subscriptionRepository.getUserSubscriptionInfo(
      userId: event.userId,
    );
    result.fold(
          (failure) {
        if (failure.reason == "NO_SUBSCRIPTION") {
          emit(const NotSubscribed(message: null));
        } else {
          emit(SubscriptionError(message: failure.reason));
        }
      },
          (subscriptionDetail) => emit(UserSubscriptionLoaded(subscriptionDetail: subscriptionDetail)),
    );
  }

  Future<void> _onUpgradeSubscriptionRequested(
      UpgradeSubscriptionRequested event,
      Emitter<SubscriptionState> emit,
      ) async {
    emit(SubscriptionUpgradeInProgress());
    final result = await subscriptionRepository.upgradeSubscription(
      userEmail: event.userEmail,
      newPlanId: event.newPlanId,
      paymentMethodId: event.paymentMethodId,
      paymentProofImage: event.paymentProofImage,
    );
    result.fold(
          (failure) {
        emit(SubscriptionUpgradeFailed(errorMessage: failure.reason));
      },
          (successResponse) {
        emit(SubscriptionUpgradeSuccessful(
            message: successResponse.message,
            updatedSubscriptionDetail: successResponse.content
        ));
      },
    );
  }
}

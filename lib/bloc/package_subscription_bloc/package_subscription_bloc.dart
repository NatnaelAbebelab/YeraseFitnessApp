import 'dart:async';
import 'dart:io';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/repositories/package_repository.dart';

import '../../core/exceptions/failure.dart';

part 'package_subscription_event.dart';
part 'package_subscription_state.dart';

class PackageSubscriptionBloc extends Bloc<PackageSubscriptionEvent, PackageSubscriptionState> {
  final PackageRepository _packageRepository;

  PackageSubscriptionBloc({required PackageRepository packageRepository})
      : _packageRepository = packageRepository,
        super(PackageSubscriptionInitial()) {
    on<SubmitPackageSubscription>(_onSubmitPackageSubscription);
    on<ResetPackageSubscriptionState>(_onResetPackageSubscriptionState);
  }


  Future<void> _onSubmitPackageSubscription(
      SubmitPackageSubscription event,
      Emitter<PackageSubscriptionState> emit,
      ) async {
    emit(PackageSubscriptionLoading());
    try {
      log('PackageSubscriptionBloc: Attempting to subscribe to package for user ${event.userEmail} to plan ${event.planId}.');
      final result = await _packageRepository.subscribeToPackage(
        userEmail: event.userEmail,
        planId: event.planId,
        paymentMethodId: event.paymentMethodId,
        paymentProofImage: event.paymentProofImage,
      );

      result.fold(
            (failure) { // 'failure' is an instance of YOUR Failure class
          log('PackageSubscriptionBloc: Subscription failed - ${failure.reason}');
          // Pass failure.reason to the PackageSubscriptionFailure state
          emit(PackageSubscriptionFailure(errorMessage: failure.reason));
        },
            (success) { // 'success' is whatever your Right side of Either returns (e.g., Success object or void)
          // If your Success class (from repository) has a message:
          // log('PackageSubscriptionBloc: Subscription successful - ${success.message}');
          // emit(PackageSubscriptionSuccess(message: success.message ?? 'Subscription successful!'));

          // Or a generic success message:
          log('PackageSubscriptionBloc: Subscription successful.');
          emit(const PackageSubscriptionSuccess(message: 'Subscription successfully submitted for review.'));
        },
      );
    } catch (e, stackTrace) {
      log('PackageSubscriptionBloc: Unexpected error during subscription logic - $e\n$stackTrace');
      // For unexpected errors in the BLoC itself, you might still use a generic message
      // or if e is also a Failure type, you could use e.reason
      String errorMessage = 'An unexpected client-side error occurred.';
      if (e is Failure) {
        errorMessage = e.reason;
      } else {
        errorMessage = '$errorMessage ${e.toString()}';
      }
      emit(PackageSubscriptionFailure(errorMessage: errorMessage));
    }
  }

  void _onResetPackageSubscriptionState(
      ResetPackageSubscriptionState event,
      Emitter<PackageSubscriptionState> emit,
      ) {
    emit(PackageSubscriptionInitial());
  }
}
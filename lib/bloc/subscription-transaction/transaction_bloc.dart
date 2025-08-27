import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/package_payment_confirmation_model.dart';
import 'package:yerase/repositories/subscription_transaction_repository.dart';
import '../../core/settings/settings.dart';
import '../../data/get_me_model.dart';
import '../../repositories/get_me_repository.dart';
part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final UserProfileRepository userProfileRepository;
  final TransactionRepository transactionRepository;

  TransactionBloc({required this.userProfileRepository, required this.transactionRepository}) : super(TransactionInitial()) {
    on<FetchUserProfileForTransaction>(_onFetchUserProfileForTransaction);
    on<FetchPackagePaymentHistory>(_onFetchPackagePaymentHistory);
  }

  Future<void> _onFetchUserProfileForTransaction(
      FetchUserProfileForTransaction event,
      Emitter<TransactionState> emit,
      ) async {
    if (emit.isDone) return;

    emit(UserProfileForTransactionLoading());
    log('[TransactionBloc] Fetching user profile for transaction context...');

    try {
      final String? userEmail = await Settings.getUserEmail();

      if (userEmail == null || userEmail.isEmpty) {
        log('[TransactionBloc] User email not found or empty in Settings. Cannot fetch profile.');
        if (!emit.isDone) {
          emit(UserProfileForTransactionError('User identification not available.'));
        }
        return;
      }

      log('[TransactionBloc] Using email from Settings: $userEmail');
      final result = await userProfileRepository.fetchUserProfile(userEmail);

      await result.fold<Future<void>>(
            (failure) async {
          String errorMessage;
          try {
            final String reasonMessage = failure.reason;
            errorMessage = reasonMessage ?? 'Unknown profile fetch error';
            log('[TransactionBloc] Failed to fetch user profile: $errorMessage');
          } catch (e) {
            log('[TransactionBloc] Error while retrieving failure reason: $e');
            errorMessage = 'Unknown profile fetch error (error in reason processing)';
          }
          if (!emit.isDone) {
            emit(UserProfileForTransactionError(errorMessage));
          }
        },
            (userProfileData) async {
          log('[TransactionBloc] Successfully fetched user profile: $userProfileData');
          if (!emit.isDone) {
            emit(UserProfileForTransactionLoaded(userProfileData));
          }
        },
      );
    } catch (e) {
      log('[TransactionBloc] Exception processing user profile fetch: $e');
      if (!emit.isDone) {
        emit(UserProfileForTransactionError('Failed to process user profile request: ${e.toString()}'));
      }
    }
  }

  Future<void> _onFetchPackagePaymentHistory(
      FetchPackagePaymentHistory event, Emitter<TransactionState> emit) async {
    emit(TransactionLoading());
    try {
      final result = await transactionRepository.getPackagePaymentHistory(event.userId);
      result.fold(
            (failure) => emit(TransactionError(failure.reason)),
            (transactions) => emit(PackagePaymentHistoryLoaded(transactions)),
      );
    } catch (e) {
      log('Error in TransactionBloc: $e');
      emit(TransactionError('Failed to fetch package payment history: ${e.toString()}'));
    }
  }
}
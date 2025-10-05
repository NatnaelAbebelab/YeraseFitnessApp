import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/ecommerce_payment_model.dart';
import 'package:yerase/repositories/subscription_transaction_repository.dart';

part 'ecommerce_payment_event.dart';
part 'ecommerce_payment_state.dart';

class EcommercePaymentBloc extends Bloc<EcommercePaymentEvent, EcommercePaymentState> {
  final TransactionRepository transactionRepository;

  EcommercePaymentBloc({required this.transactionRepository}) : super(EcommercePaymentInitial()) {
    on<FetchEcommercePayments>(_onFetchEcommercePayments);
  }

  Future<void> _onFetchEcommercePayments(
      FetchEcommercePayments event, Emitter<EcommercePaymentState> emit) async {
    emit(EcommercePaymentLoading());
    log('[EcommercePaymentBloc] Fetching e-commerce payment history for userId: ${event.userId}');

    try {
      final result = await transactionRepository.getEcommercePaymentHistory(event.userId);

      result.fold(
            (failure) {
          log('[EcommercePaymentBloc] Failed to fetch e-commerce history: ${failure.reason}');
          emit(EcommercePaymentError(failure.reason));
        },
            (transactions) {
          log('[EcommercePaymentBloc] Successfully fetched ${transactions.length} e-commerce transactions.');
          emit(EcommercePaymentLoaded(transactions));
        },
      );
    } catch (e) {
      log('[EcommercePaymentBloc] Exception occurred: $e');
      emit(EcommercePaymentError('An unexpected error occurred: ${e.toString()}'));
    }
  }
}

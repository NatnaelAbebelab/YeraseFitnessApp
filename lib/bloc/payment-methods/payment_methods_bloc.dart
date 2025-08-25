import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/payment_method_model.dart';
import 'package:yerase/repositories/package_repository.dart'; // Your repository
import 'dart:developer';

part 'payment_methods_event.dart';
part 'payment_methods_state.dart';

class PaymentMethodsBloc extends Bloc<PaymentMethodsEvent, PaymentMethodsState> {
  final PackageRepository packageRepository;

  PaymentMethodsBloc({required this.packageRepository}) : super(PaymentMethodsInitial()) {
    on<FetchPaymentMethods>(_onFetchPaymentMethods);
  }

  Future<void> _onFetchPaymentMethods(
      FetchPaymentMethods event, Emitter<PaymentMethodsState> emit) async {
    emit(PaymentMethodsLoading());
    try {
      final result = await packageRepository.fetchPaymentMethods();
      result.fold(
            (failure) => emit(PaymentMethodsError(failure.reason)),
            (methods) => emit(PaymentMethodsLoaded(methods)),
      );
    } catch (e) {
      log("PaymentMethodsBloc error: $e");
      emit(PaymentMethodsError("An unexpected error occurred: ${e.toString()}"));
    }
  }
}
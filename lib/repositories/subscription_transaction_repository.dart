import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http/intercepted_client.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/package_payment_confirmation_model.dart';
import '../core/exceptions/failure.dart';
import '../data/ecommerce_payment_model.dart';

class TransactionRepository {
  final InterceptedClient client;

  TransactionRepository({required this.client});

  Future<Either<Failure, List<PackagePaymentConfirmation>>> getPackagePaymentHistory(
      int userId) async {
    final uri = Uri.parse(getSubscriptionPayments).replace(queryParameters: {
      'id': userId.toString(),
    });

    log('[TransactionRepository] Getting package payment history for user $userId: $uri');

    try {
      final response = await client.get(uri, headers: {
        'Content-Type': 'application/json',
      });

      log('[TransactionRepository] GetPackagePaymentHistory Status: ${response.statusCode}');
      log('[TransactionRepository] GetPackagePaymentHistory Body: ${response.body}');

      Map<String, dynamic> responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (e) {
        log('[TransactionRepository] Error decoding JSON response: $e');
        return Left(Failure(
            'Failed to process server response (Invalid JSON). Status: ${response.statusCode}'));
      }

      if (response.statusCode == 200) {
        if (responseData['result'] == 'success') {
          if (responseData['content'] != null &&
              responseData['content'] is List) {
            final List<dynamic> contentList =
            responseData['content'] as List;
            final List<PackagePaymentConfirmation> transactions = contentList
                .map((item) => PackagePaymentConfirmation.fromJson(
                item as Map<String, dynamic>))
                .toList();
            return Right(transactions);
          } else {
            log('[TransactionRepository] Success response but content is missing or not a list. Body: ${response.body}');
            return Right([]);
          }
        } else {
          final String message = responseData['message'] as String? ??
              'Failed to fetch package payments: Server indicated failure.';
          return Left(Failure(message));
        }
      } else {
        final String message = responseData['message'] as String? ??
            'Failed to fetch package payments. Status: ${response.statusCode}';
        return Left(Failure(message));
      }
    } on SocketException catch (e, stackTrace) {
      log('[TransactionRepository] Network Error (SocketException) getting package payment history: $e',
          error: e, stackTrace: stackTrace);
      return Left(Failure(
          'Network error. Please check your connection and try again.'));
    } on TimeoutException catch (e, stackTrace) {
      log('[TransactionRepository] Timeout Error getting package payment history: $e',
          error: e, stackTrace: stackTrace);
      return Left(Failure(
          'The request timed out. Please check your connection and try again.'));
    } on ClientException catch (e, stackTrace) {
      log('[TransactionRepository] ClientException getting package payment history: ${e.message}',
          error: e, stackTrace: stackTrace);
      return Left(Failure(
          'Could not connect to the server. Please try again later. (${e.message})'));
    }
    catch (e, stackTrace) {
      log('[TransactionRepository] Unexpected error getting package payment history: $e',
          error: e, stackTrace: stackTrace);
      return Left(
          Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<Either<Failure, List<EcommercePayment>>> getEcommercePaymentHistory(int userId) async {
    final uri = Uri.parse(getEcommercePayments).replace(queryParameters: {
      'id': userId.toString(),
    });

    log('[TransactionRepository] Getting e-commerce payment history for user $userId: $uri');

    try {
      final response = await client.get(uri);

      log('[TransactionRepository] GetEcommercePaymentHistory Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;

        if (responseData['result'] == 'success') {
          if (responseData['content'] != null && responseData['content'] is List) {
            final List<dynamic> contentList = responseData['content'] as List;
            final List<EcommercePayment> transactions = contentList
                .map((item) => EcommercePayment.fromJson(item as Map<String, dynamic>))
                .toList();
            return Right(transactions);
          } else {
            log('[TransactionRepository] E-commerce history success but content is missing or not a list.');
            return Right([]);
          }
        } else {
          final String message = responseData['message'] as String? ?? 'Failed to fetch e-commerce payments: Server indicated failure.';
          return Left(Failure(message));
        }
      } else {
        final String message = 'Failed to fetch e-commerce payments. Status: ${response.statusCode}';
        return Left(Failure(message));
      }
    } catch (e, stackTrace) {
      log('[TransactionRepository] Unexpected error getting e-commerce payment history: $e', error: e, stackTrace: stackTrace);
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }
}

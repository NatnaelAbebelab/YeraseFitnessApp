import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:http_interceptor/http_interceptor.dart' as http;
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import '../core/constants/url_constants.dart' as UrlConstants;
import '../data/subscription_models.dart';

class SubscriptionRepository {
  final InterceptedClient client;

  SubscriptionRepository({required this.client});

  Future<Either<Failure, SubscriptionDetail>> checkSubscriptionStatus({
    required String userId,
    required String packageId,
  }) async {
    final uri = Uri.parse(checkSubscription).replace(queryParameters: {
      'customer': userId.toString(),
      'package': packageId,
    });

    log('[SubscriptionRepository] Checking subscription: $uri');

    try {
      final response = await client.get(uri, headers: {
        'Content-Type': 'application/json',
      });

      log('[SubscriptionRepository] CheckSubscription Status: ${response.statusCode}');
      log('[SubscriptionRepository] CheckSubscription Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['result'] == 'success') {
        final dynamic contentData = responseData['content'];
        if (contentData != null) {
          Map<String, dynamic>? subscriptionJson;
          if (contentData is Map<String, dynamic>) {
            subscriptionJson = contentData;
          } else if (contentData is List) {
            if (contentData.isNotEmpty && contentData.first is Map<String, dynamic>) {
              subscriptionJson = contentData.first as Map<String, dynamic>;
            }
          }
          if (subscriptionJson != null) {
            final subscriptionDetail = SubscriptionDetail.fromJson(subscriptionJson);
            return Right(subscriptionDetail);
          } else {
            log('[SubscriptionRepository] Subscription content was not in the expected format (Map or List with a Map). Content: $contentData');
            return Left(Failure("Subscription data is not in the expected format."));
          }
        } else {
          return Left(Failure("Subscription check successful, but no content found."));
        }
      } else {
        final String message = responseData['message'] as String? ?? 'Failed to check subscription status';
        return Left(Failure(message));
      }
    } catch (e, stackTrace) {
      log('[SubscriptionRepository] Error checking subscription: $e', error: e, stackTrace: stackTrace);
      return Left(Failure(Failure.userMessage('An unexpected error occurred while checking subscription: $e')));
    }
  }

  Future<Either<Failure, SubscriptionDetail>> getUserSubscriptionInfo({
    required String userId,
  }) async {
    final uri = Uri.parse(getUserSubscription).replace(queryParameters: {
      'customer': userId.toString(),
    });

    log('[SubscriptionRepository] Getting user subscription: $uri');

    try {
      final response = await client.get(uri, headers: {
        'Content-Type': 'application/json',
      });

      log('[SubscriptionRepository] GetUserSubscription Status: ${response.statusCode}');
      log('[SubscriptionRepository] GetUserSubscription Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['result'] == 'success') {
        if (responseData['content'] != null && responseData['content'] is Map<String, dynamic>) {
          final subscriptionDetail = SubscriptionDetail.fromJson(responseData['content'] as Map<String, dynamic>);
          return Right(subscriptionDetail);
        } else {
          return Left(Failure("NO_SUBSCRIPTION"));
        }
      } else {
        final String message = responseData['message'] as String? ?? 'Failed to get user subscription';
        return Left(Failure(message));
      }
    } catch (e, stackTrace) {
      log('[SubscriptionRepository] Error getting user subscription: $e', error: e, stackTrace: stackTrace);
      return Left(Failure(Failure.userMessage('An unexpected error occurred while getting user subscription: $e')));
    }
  }

  Future<Either<Failure, SubscriptionApiResponse>> upgradeSubscription({
    required String userEmail,
    required String newPlanId,
    required String paymentMethodId,
    required File paymentProofImage,
    String? currentSubscriptionId,
  }) async {
    final uri = Uri.parse(UrlConstants.upgradeSubscription);
    log('[SubscriptionRepository] Upgrading subscription: $uri');
    log('[SubscriptionRepository] Payload - Email: $userEmail, Plan: $newPlanId, Method: $paymentMethodId, Proof: ${paymentProofImage.path}');
    if (currentSubscriptionId != null) {
      log('[SubscriptionRepository] Current Subscription ID for upgrade: $currentSubscriptionId');
    }

    try {
      var request = http.MultipartRequest('PATCH', uri);

      request.fields['email'] = userEmail;
      request.fields['plan'] = newPlanId;
      request.fields['method'] = paymentMethodId;
      if (currentSubscriptionId != null) {
        request.fields['current_subscription_id'] = currentSubscriptionId;
      }

      if (await paymentProofImage.exists()) {
        String fileExtension = paymentProofImage.path.split('.').last.toLowerCase();
        String mimeType = (fileExtension == 'png') ? 'png' : 'jpeg';


        request.files.add(await http.MultipartFile.fromPath(
          'proof',
          paymentProofImage.path,
          contentType: MediaType('image', mimeType),
        ));
      } else {
        log('[SubscriptionRepository] Payment proof image does not exist at path: ${paymentProofImage.path}');
        return Left(Failure("Payment proof image not found."));
      }

      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      log('[SubscriptionRepository] UpgradeSubscription Status: ${response.statusCode}');
      log('[SubscriptionRepository] UpgradeSubscription Body: ${response.body}');

      Map<String, dynamic> responseData;
      try {
        responseData = jsonDecode(response.body);
      } catch (e) {
        log('[SubscriptionRepository] Error decoding JSON response: $e');
        return Left(Failure('Failed to process server response (Invalid JSON). Status: ${response.statusCode}'));
      }
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseData.containsKey('result') && responseData['result'] == 'success') {
          final apiResponse = SubscriptionApiResponse.fromJson(responseData);
          return Right(apiResponse);
        } else {
          final String message = responseData['message'] as String? ?? "Upgrade request processed but result was not 'success'.";
          return Left(Failure(message));
        }
      } else {
        final String message = responseData['message'] as String? ?? 'Failed to upgrade subscription. Status: ${response.statusCode}';
        return Left(Failure(message));
      }
    } on SocketException catch (e, stackTrace) {
      log('[SubscriptionRepository] Network Error upgrading subscription: $e', error: e, stackTrace: stackTrace);
      return Left(Failure('Network error. Please check your connection and try again.'));
    } on FileSystemException catch (e, stackTrace) {
      log('[SubscriptionRepository] FileSystem Error with proof image: $e', error: e, stackTrace: stackTrace);
      return Left(Failure('Error accessing payment proof image. Please try selecting it again.'));
    } on FormatException catch (e, stackTrace) {
      log('[SubscriptionRepository] Error decoding JSON response during upgrade: $e', error: e, stackTrace: stackTrace);
      return Left(Failure('Failed to process server response after upgrade.'));
    }
    catch (e, stackTrace) {
      log('[SubscriptionRepository] Error upgrading subscription: $e', error: e, stackTrace: stackTrace);
      return Left(Failure(Failure.userMessage('An unexpected error occurred during upgrade: $e')));
    }
  }
}

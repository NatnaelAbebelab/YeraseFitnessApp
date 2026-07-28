import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mime/mime.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/data/package_plan_model.dart';
import '../core/constants/url_constants.dart' as UrlConstants;
import '../data/payment_method_model.dart';

class PackageRepository {
  final InterceptedClient client;

  PackageRepository({required this.client});

  Future<Either<Failure, List<PackagePlan>>> fetchAllPackagePlans() async {
    try {
      log('Fetching all package plans from URL: $getPackagePlans');
      final response = await client.get(Uri.parse(getPackagePlans));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final content = data['content'] as Map<String, dynamic>?;

        if (content == null || content['results'] == null) {
          log('No package plan results found in response content for all plans. Response: $data');
          return const Right([]);
        }

        final List<dynamic> plansList = content['results'] as List<dynamic>;
        log('All Package plans received: $plansList');

        final packagePlans = plansList
            .map((planJson) =>
                PackagePlan.fromJson(planJson as Map<String, dynamic>))
            .toList();
        return Right(packagePlans);
      } else {
        log('Failed to get all package plans: status code ${response.statusCode}, body: ${response.body}');
        return Left(Failure(
            'Failed to get all package plans: Server error status ${response.statusCode}'));
      }
    } catch (e, stackTrace) {
      log('Failed to get all package plans: $e\nStackTrace: $stackTrace');
      return Left(Failure.userMessage(
          'Failed to get all package plans: $e. Please check your connection.'));
    }
  }

  Future<Either<Failure, PackagePlan>> fetchPackagePlanById(
      String packageId) async {
    final uri = Uri.parse(getPackagePlan).replace(
      queryParameters: {'id': packageId},
    );

    try {
      log('Fetching single package plan from URL: $uri');
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final planJson = data['content'] as Map<String, dynamic>?;

        if (planJson == null) {
          log('Package plan data (or content key) is null for ID $packageId. Response: $data');
          return Left(Failure(
              'Failed to parse package plan details for ID $packageId. Response format unexpected.'));
        }

        log('Single Package plan received: $planJson');
        final packagePlan = PackagePlan.fromJson(planJson);
        return Right(packagePlan);
      } else if (response.statusCode == 404) {
        log('Package plan not found (404) for ID $packageId. URL: $uri, Response: ${response.body}');
        return Left(Failure('Package plan not found.'));
      } else {
        log('Failed to get package plan by ID $packageId: status code ${response.statusCode}, body: ${response.body}');
        return Left(Failure(
            'Failed to get package plan details: Server error status ${response.statusCode}'));
      }
    } catch (e, stackTrace) {
      log('Failed to get package plan by ID $packageId: $e\nStackTrace: $stackTrace');
      return Left(Failure.userMessage(
          'Failed to get package plan details: $e. Please check your connection.'));
    }
  }

  Future<Either<Failure, List<PaymentMethodModel>>>
      fetchPaymentMethods() async {
    final Uri url = Uri.parse(UrlConstants.paymentMethods);
    log('PackageRepository (fetchPaymentMethods): Fetching from $url');

    try {
      final response = await client.get(url);

      log('PackageRepository (fetchPaymentMethods): Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> decodedJson =
              jsonDecode(response.body) as Map<String, dynamic>;

          if (decodedJson.containsKey('result') &&
              decodedJson['result'] == 'success' &&
              decodedJson.containsKey('content')) {
            final List<dynamic> jsonList =
                decodedJson['content'] as List<dynamic>;

            final List<PaymentMethodModel> paymentMethods = jsonList
                .map((jsonData) => PaymentMethodModel.fromJson(
                    jsonData as Map<String, dynamic>))
                .toList();

            log('PackageRepository (fetchPaymentMethods): Successfully parsed ${paymentMethods.length} payment methods.');
            return Right(paymentMethods);
          } else {
            log('PackageRepository (fetchPaymentMethods): Response format unexpected or "result" not "success". Body: ${response.body}');
            String message = decodedJson['message'] as String? ??
                'Failed to get payment methods due to unexpected server response format.';
            return Left(Failure(message));
          }
        } catch (e, stackTrace) {
          log('PackageRepository (fetchPaymentMethods): JSON Parsing error: $e\n$stackTrace');
          return Left(Failure(
              'Failed to parse payment methods data. Please try again.'));
        }
      } else if (response.statusCode == 401) {
        log('PackageRepository (fetchPaymentMethods): Unauthorized (401). Token might be invalid or expired.');
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        String detailMessage = responseData['detail'] ??
            responseData['message'] ??
            "Authentication error fetching payment methods.";
        return Left(Failure(detailMessage));
      } else {
        log('PackageRepository (fetchPaymentMethods): Failed with status ${response.statusCode}: ${response.body}');
        String errorMessage =
            'Failed to fetch payment methods (Status: ${response.statusCode}).';
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          errorMessage =
              errorData['message'] ?? errorData['detail'] ?? errorMessage;
        } catch (_) {}
        return Left(Failure('$errorMessage Please try again later.'));
      }
    } catch (e, stackTrace) {
      log('PackageRepository (fetchPaymentMethods): Unexpected error: $e\n$stackTrace');
      if (e is SocketException) {
        return Left(Failure(
            'Network error. Please check your internet connection and try again.'));
      } else if (e is ClientException ||
          e.toString().contains("HttpException")) {
        return Left(Failure(
            'Failed to communicate with the server. Please check your connection or try again later.'));
      }
      return Left(Failure.userMessage(
          'An unexpected error occurred while fetching payment methods: $e'));
    }
  }

  Future<Either<Failure, Unit>> subscribeToPackage({
    required String userEmail,
    required String planId,
    required String paymentMethodId,
    required File paymentProofImage,
    int retryCount = 1,
  }) async {
    Future<http.MultipartRequest> buildMultipartRequest() async {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(UrlConstants.subscribePackagePlan),
      );

      request.headers['Accept'] = 'application/json';

      request.fields['email'] = userEmail;
      request.fields['plan'] = planId;
      request.fields['method'] = paymentMethodId;

      List<int>? headerBytesValue = [20];
      String? resolvedMimeType =
          lookupMimeType(paymentProofImage.path, headerBytes: headerBytesValue);
      String mainType = 'application';
      String subType = 'octet-stream';

      final List<String>? partsList = resolvedMimeType?.split('/');
      if (partsList != null && partsList.length == 2) {
        mainType = partsList[0];
        subType = partsList[1];
      }

      log('PackageRepository (_buildMultipartRequest): Uploading ${paymentProofImage.path} as $mainType/$subType');

      request.files.add(
        await http.MultipartFile.fromPath(
          'proof',
          paymentProofImage.path,
          filename: paymentProofImage.path.split(Platform.pathSeparator).last,
          contentType: MediaType(mainType, subType),
        ),
      );
      return request;
    }

    try {
      int maxRetries = 1;
      log('PackageRepository (subscribeToPackage): Attempt ${maxRetries - retryCount + 1} for $userEmail, plan $planId');

      final request = await buildMultipartRequest();
      log('Request fields: ${request.fields}');
      for (var file in request.files) {
        log('Request file: field=${file.field}, filename=${file.filename}, length=${file.length}, contentType=${file.contentType}');
      }

      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      log('PackageRepository (subscribeToPackage): Response status: ${response.statusCode}, Body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}...');

      if (response.statusCode == 200 || response.statusCode == 201) {
        log('PackageRepository (subscribeToPackage): Subscription successful.');
        return const Right(unit);
      } else if (response.statusCode == 401 && retryCount > 0) {
        log('PackageRepository (subscribeToPackage): Received 401. AuthRetryPolicy should have handled token refresh. Retrying API call (${retryCount - 1} retries left)...');
        await Future.delayed(const Duration(milliseconds: 500));
        return subscribeToPackage(
          userEmail: userEmail,
          planId: planId,
          paymentMethodId: paymentMethodId,
          paymentProofImage: paymentProofImage,
          retryCount: retryCount - 1,
        );
      } else if (response.statusCode == 400) {
        log('PackageRepository (subscribeToPackage): Received 400 Bad Request. Full Body: ${response.body}');
        String userFriendlyErrorMessage =
            "Invalid data submitted. Please check your inputs and try again.";
        try {
          final decodedBody = jsonDecode(response.body);
          if (decodedBody is Map<String, dynamic>) {
            final Map<String, dynamic> responseData = decodedBody;
            if (responseData.containsKey('message')) {
              var messageContent = responseData['message'];
              if (messageContent is String) {
                userFriendlyErrorMessage = messageContent;
              } else if (messageContent is Map<String, dynamic>) {
                List<String> fieldErrorMessages = [];
                messageContent.forEach((field, errors) {
                  if (errors is List && errors.isNotEmpty) {
                    fieldErrorMessages.add("$field: ${errors.join(', ')}");
                  } else if (errors is String) {
                    fieldErrorMessages.add("$field: $errors");
                  }
                });
                if (fieldErrorMessages.isNotEmpty) {
                  userFriendlyErrorMessage = fieldErrorMessages.join('; ');
                } else {
                  userFriendlyErrorMessage =
                      "Validation failed with multiple details. Please review your input.";
                }
              }
            } else if (responseData.containsKey('detail') &&
                responseData['detail'] is String) {
              userFriendlyErrorMessage = responseData['detail'] as String;
            } else if (responseData.entries.isNotEmpty) {
              userFriendlyErrorMessage = responseData.entries
                  .where((entry) => entry.value is String)
                  .map((entry) => "${entry.key}: ${entry.value}")
                  .join('; ');
              if (userFriendlyErrorMessage.isEmpty) {
                userFriendlyErrorMessage = "Invalid data submitted (400).";
              }
            }
          } else if (decodedBody is String) {
            userFriendlyErrorMessage = decodedBody;
          }
        } catch (e) {
          log('PackageRepository (subscribeToPackage): Could not parse 400 error JSON: $e. Using raw body as message if not too long and not HTML.');
          if (response.body.isNotEmpty &&
              !response.body.trim().startsWith('<') &&
              response.body.length < 250) {
            userFriendlyErrorMessage = "Server error (400): ${response.body}";
          } else if (response.body.isNotEmpty &&
              !response.body.trim().startsWith('<')) {
            userFriendlyErrorMessage =
                "Invalid data submitted (400). Please verify your input. Server provided additional details.";
          } else {
            userFriendlyErrorMessage =
                "Invalid data submitted (400). Please verify your input.";
          }
        }
        log('PackageRepository (subscribeToPackage): Failed (400 - Bad Request). Parsed Error: "$userFriendlyErrorMessage".');
        return Left(Failure(userFriendlyErrorMessage));
      } else if (response.statusCode == 401) {
        log('PackageRepository (subscribeToPackage): Failed (401 - Unauthorized) after all retries. Body: ${response.body}');
        String detailMessage = "Authentication error. Please log in again.";
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;
          detailMessage = responseData['detail'] ??
              responseData['message'] ??
              detailMessage;
        } catch (e) {
          log('PackageRepository (subscribeToPackage): Could not parse 401 error JSON: $e.');
          if (response.body.isNotEmpty &&
              !response.body.trim().startsWith('<') &&
              response.body.length < 100) {
            detailMessage = response.body;
          }
        }
        return Left(Failure(detailMessage));
      } else if (response.statusCode == 403) {
        log('PackageRepository (subscribeToPackage): Failed (403 - Forbidden). Body: ${response.body}');
        String detailMessage =
            "You do not have permission to perform this action.";
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;
          detailMessage = responseData['detail'] ??
              responseData['message'] ??
              detailMessage;
        } catch (e) {
          log('PackageRepository (subscribeToPackage): Could not parse 403 error JSON: $e.');
          if (response.body.isNotEmpty &&
              !response.body.trim().startsWith('<') &&
              response.body.length < 150) {
            detailMessage = response.body;
          }
        }
        return Left(Failure(detailMessage));
      } else {
        log('PackageRepository (subscribeToPackage): Failed with status ${response.statusCode}. Body: ${response.body}');
        String errorMessage =
            'Subscription failed. Server error (Status: ${response.statusCode}).';
        try {
          final responseData =
              jsonDecode(response.body) as Map<String, dynamic>;
          errorMessage =
              responseData['message'] ?? responseData['detail'] ?? errorMessage;
        } catch (e) {
          log('PackageRepository (subscribeToPackage): Could not parse error JSON for status ${response.statusCode}: $e.');
          if (response.body.isNotEmpty &&
              !response.body.trim().startsWith('<') &&
              response.body.length < 250) {
            errorMessage = response.body;
          }
        }
        return Left(Failure('$errorMessage Please try again later.'));
      }
    } on SocketException catch (e, stackTrace) {
      log('PackageRepository (subscribeToPackage): SocketException (Network error): $e\nStackTrace: $stackTrace');
      return Left(
          Failure('Network error. Please check your internet connection.'));
    } on http.ClientException catch (e, stackTrace) {
      log('PackageRepository (subscribeToPackage): ClientException (Network/Server communication issue): $e\nStackTrace: $stackTrace');
      return Left(Failure(
          'Failed to communicate with the server. Please check your connection or try again later.'));
    } on TimeoutException catch (e, stackTrace) {
      log('PackageRepository (subscribeToPackage): TimeoutException: $e\nStackTrace: $stackTrace');
      return Left(Failure('The request timed out. Please try again.'));
    } catch (e, stackTrace) {
      log('PackageRepository (subscribeToPackage): Unexpected error: $e\nStackTrace: $stackTrace');
      return Left(Failure.userMessage(
          'An unexpected error occurred during subscription: $e'));
    }
  }
}

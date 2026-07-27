import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';

class ResetPasswordRepository {
  final InterceptedClient client;

  ResetPasswordRepository({required this.client});

  Future<Either<Failure, String>> requestPasswordReset({
    required String email,
  }) async {
    final uri = Uri.parse(resetUrl);

    log('[ResetPasswordRepository] Requesting password reset for email: $email at $uri');

    try {
      final response = await client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );

      log('[ResetPasswordRepository] RequestPasswordReset Status: ${response.statusCode}');
      log('[ResetPasswordRepository] RequestPasswordReset Body: ${response.body}');

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['result'] == 'success') {
        return Right(responseData['message'] as String? ?? "Password reset request successful. Please check your email.");
      } else {
        final String message = responseData['message'] as String? ?? 'Failed to request password reset.';
        return Left(Failure(message));
      }
    } catch (e, stackTrace) {
      log('[ResetPasswordRepository] Error requesting password reset: $e', error: e, stackTrace: stackTrace);
      return Left(Failure(Failure.userMessage('An unexpected error occurred: $e')));
    }
  }
}

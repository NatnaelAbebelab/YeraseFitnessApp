import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/core/settings/settings.dart';

class AuthRepository {
  final InterceptedClient client;

  AuthRepository({required this.client});

  Future<Either<Failure, Unit>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(loginUrl),
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
        headers: {
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        final String? accessToken = data['content']?['tokens']?['access'] as String?;
        final String? refreshToken = data['content']?['tokens']?['refresh'] as String?;

        final String? loggedUserEmail = data['content']?['logged_user'] as String?;

        if (accessToken != null && refreshToken != null && loggedUserEmail != null) {
          await Settings.setAccessToken(accessToken);
          await Settings.setRefreshToken(refreshToken);
          await Settings.setUserEmail(loggedUserEmail);
          await Settings.setUserRole('user');

          return Right(unit);
        } else {
          return Left(Failure('Login successful, but response data is incomplete.'));
        }
      } else if (response.statusCode == 400 || response.statusCode == 404 || response.statusCode == 401) {
        final data = jsonDecode(response.body) as Map;
        if (data.containsKey('message')) {
          final message = data['message'];
          if (message is Map) {
            if (message.containsKey('email')) {
              return Left(Failure(message['email'].toString()));
            } else if (message.containsKey('password')) {
              return Left(Failure(message['password'].toString()));
            }
          }
          return Left(Failure(message.toString()));
        }
        return Left(Failure('Failed to login'));
      } else {
        return Left(Failure('Failed to login (Status: ${response.statusCode})'));
      }
    } catch (e) {
      log("Login Error: $e");
      return Left(Failure('Failed to login: An unexpected error occurred.'));
    }
  }

  Future<Either<Failure, String>> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required double weight,
    required double height,
    required int age,
    required String gender,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(signupUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "fname": firstName,
          "lname": lastName,
          "email": email,
          "phone": phone,
          "password": password,
          "weight": weight,
          "height": height,
          "age": age,
          "gender": gender,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final returnedEmail = data['email'] as String? ?? email;
        return Right(returnedEmail);
      } else if (response.statusCode == 400 || response.statusCode == 404 || response.statusCode == 401 || response.statusCode == 409) {
        final data = jsonDecode(response.body) as Map;
        if (data.containsKey('message')) {
          final message = data['message'];
          if (message is Map) {
            if (message.containsKey('email')) {
              return Left(Failure(message['email']));
            } else if (message.containsKey('password')) {
              return Left(Failure(message['password']));
            } else if (message.containsKey('phone')) {
              return Left(Failure(message['phone']));
            } else if (message.containsKey('fname')) {
              return Left(Failure(message['fname']));
            } else if (message.containsKey('lname')) {
              return Left(Failure(message['lname']));
            } else if (message.containsKey('weight')) {
              return Left(Failure(message['weight']));
            } else if (message.containsKey('height')) {
              return Left(Failure(message['height']));
            } else if (message.containsKey('age')) {
              return Left(Failure(message['age']));
            } else if (message.containsKey('gender')) {
              return Left(Failure(message['gender']));
            }
          }
          return Left(Failure(message.toString()));
        }
        return Left(Failure('Failed to create account'));
      } else {
        return Left(Failure('Failed to create account'));
      }
    } catch (e) {
      return Left(Failure(Failure.userMessage('Failed to create account: $e')));
    }
  }

  Future<Either<Failure, Unit>> verifyActivationCode({
    required String code,
    required String email,
  }) async {
    try {
      final response = await client.post(
        Uri.parse(activateUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "otp_code": code,
          "email": email,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(unit);
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body) as Map;
        if (data.containsKey('message')) {
          final message = data['message'];
          if (message is Map && message.containsKey('code')) {
            return Left(Failure(message['code']));
          }
          return Left(Failure(message.toString()));
        }
        return Left(Failure('Invalid activation code'));
      } else {
        return Left(Failure('Failed to verify activation code'));
      }
    } catch (e) {
      return Left(Failure(Failure.userMessage('Verification failed: $e')));
    }
  }

  Future<Either<Failure, Unit>> resendActivationCode({
    required String email,
  }) async {
    try {
      final uri = Uri.parse(resendOTPCodeUrl).replace(queryParameters: {
        'email': email,
      });

      final response = await client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Right(unit);
      } else if (response.statusCode == 400) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic> && data.containsKey('message')) {
          final message = data['message'];
          if (message is Map<String, dynamic> && message.containsKey('email')) {
            return Left(Failure(message['email'].toString()));
          }
          return Left(Failure(message.toString()));
        }
        return Left(Failure('Failed to resend activation code'));
      } else {
        return Left(Failure('Failed to resend activation code (Status: ${response.statusCode})'));
      }
    } catch (e) {
      return Left(Failure(Failure.userMessage('Resend code failed: $e')));
    }
  }

  Future<Either<Failure, bool>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final Uri url = Uri.parse(changePasswordUrl);

      final response = await client.patch(
        url,
        body: json.encode({
          'current': currentPassword,
          'password': newPassword,
        }),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return Right(true);
      } else {
        final responseBody = json.decode(response.body);
        String errorMessage = "Failed to change password.";
        if (responseBody['message'] != null) {
          errorMessage = responseBody['message'];
        } else if (responseBody['detail'] != null) {
          errorMessage = responseBody['detail'];
        } else if (responseBody is Map) {
          var errors = [];
          responseBody.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errors.add(value.join(', '));
            } else if (value is String) {
              errors.add(value);
            }
          });
          if (errors.isNotEmpty) {
            errorMessage = errors.join(' ');
          }
        }
        return Left(Failure(errorMessage));
      }
    } catch (e) {
      return Left(Failure(Failure.userMessage('An unexpected error occurred: $e')));
    }
  }

  Future<Either<Failure, Unit>> logout() async {
    try {
      final refreshToken = await Settings.getRefreshToken();
      if (refreshToken == null) {
        await Settings.clearUserSettings();
        return Right(unit);
      }

      final uri = Uri.parse(logoutUrl).replace(queryParameters: {'refresh': refreshToken});
      final response = await client.post(
        uri,
      );

      if (response.statusCode == 200 || response.statusCode == 204 || response.statusCode == 205) {
        await Settings.clearUserSettings();
        log("Logout successful and local data cleared.");
        return Right(unit);
      } else {
        String errorMessage = "Logout failed on server.";
        try {
          final responseBody = json.decode(response.body);
          if (responseBody is Map) {
            if (responseBody['message'] != null) {
              errorMessage = responseBody['message'].toString();
            } else if (responseBody['detail'] != null) {
              errorMessage = responseBody['detail'].toString();
            } else {
              var errors = [];
              responseBody.forEach((key, value) {
                if (value is List && value.isNotEmpty) {
                  errors.add(value.join(', '));
                } else if (value is String) {
                  errors.add(value);
                }
              });
              if (errors.isNotEmpty) {
                errorMessage = errors.join(' ');
              } else if (response.reasonPhrase != null && response.reasonPhrase!.isNotEmpty) {
                errorMessage = response.reasonPhrase!;
              }
            }
          } else if (response.reasonPhrase != null && response.reasonPhrase!.isNotEmpty) {
            errorMessage = response.reasonPhrase!;
          }
        } catch (e) {
          if (response.reasonPhrase != null && response.reasonPhrase!.isNotEmpty) {
            errorMessage = response.reasonPhrase!;
          }
        }
        log("Logout API Error: ${response.statusCode} - $errorMessage");
        await Settings.clearUserSettings();
        return Left(Failure('$errorMessage (Status: ${response.statusCode})'));
      }
    } catch (e) {
      log("Logout Exception: $e");
      await Settings.clearUserSettings();
      return Left(Failure(Failure.userMessage('An unexpected error occurred during logout: $e')));
    }
  }

}

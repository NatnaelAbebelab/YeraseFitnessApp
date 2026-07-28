import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/core/settings/settings.dart';

import '../data/get_me_model.dart';

class ProfileRepository {
  final InterceptedClient client;

  ProfileRepository({required this.client});

  Future<Either<Failure, UserProfile>> fetchUserProfile() async {
    String? userEmail = await Settings.getUserEmail();
    if (userEmail == null || userEmail.isEmpty) {
      log('[ProfileRepository] Cannot fetch profile: User email not found in Settings.');
      return Left(Failure('User email not found. Please log in again.'));
    }
    final uri = Uri.parse(getMe).replace(queryParameters: {'email': userEmail});

    log('[ProfileRepository] Fetching user profile from $uri');

    try {
      final response = await client.get(uri);

      log('[ProfileRepository] FetchProfile Response Status: ${response.statusCode}');
      log('[ProfileRepository] FetchProfile Response Body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> responseData =
              jsonDecode(response.body) as Map<String, dynamic>;
          if (responseData.containsKey('content') &&
              responseData['content'] is Map<String, dynamic>) {
            final Map<String, dynamic> userProfileData =
                responseData['content'] as Map<String, dynamic>;
            final userProfile = UserProfile.fromJson(userProfileData);
            return Right(userProfile);
          } else {
            log('[ProfileRepository] "content" key not found or is not a map in the response.');
            return Left(Failure(
                'User profile data format in response is not as expected.'));
          }
        } catch (e, stackTrace) {
          log('[ProfileRepository] Error parsing fetch profile JSON: $e',
              error: e, stackTrace: stackTrace);
          log('[ProfileRepository] Failing JSON Body: ${response.body}');
          return Left(
              Failure('Error parsing user profile data: ${e.toString()}'));
        }
      } else {
        String errorMessage =
            'Failed to fetch profile. Status: ${response.statusCode}.';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['message'] is String) {
            errorMessage = errorData['message'];
          } else if (errorData['detail'] is String) {
            errorMessage = errorData['detail'];
          }
        } catch (_) {/* Ignore if error body isn't parsable JSON */}
        return Left(Failure(errorMessage));
      }
    } catch (e, stackTrace) {
      log('[ProfileRepository] Exception during fetch profile HTTP request: $e',
          error: e, stackTrace: stackTrace);
      return Left(Failure(
          'An unexpected error occurred while fetching your profile: ${e.toString()}'));
    }
  }

  Future<Either<Failure, String>> updateUserProfile({
    String? fname,
    String? lname,
    String? email,
    String? phone,
    String? weight,
    String? height,
    DateTime? birthday,
    String? gender,
    File? profileImage,
  }) async {
    final uri = Uri.parse(updateUserUrl);
    log('[ProfileRepository] Updating user profile. Update Endpoint: $uri');

    var request = http.MultipartRequest('PATCH', uri);

    if (fname != null) request.fields['fname'] = fname;
    if (lname != null) request.fields['lname'] = lname;
    if (email != null) request.fields['email'] = email;
    if (phone != null) request.fields['phone'] = phone;

    if (weight != null &&
        weight.isNotEmpty &&
        double.tryParse(weight) != null) {
      request.fields['weight'] = weight;
    }
    if (height != null &&
        height.isNotEmpty &&
        double.tryParse(height) != null) {
      request.fields['height'] = height;
    }

    if (birthday != null) {
      final now = DateTime.now();
      int ageValue = now.year - birthday.year;
      if (now.month < birthday.month ||
          (now.month == birthday.month && now.day < birthday.day)) {
        ageValue--;
      }
      if (ageValue < 0) ageValue = 0;
      request.fields['age'] = ageValue.toString();
    }

    if (gender != null) request.fields['gender'] = gender;

    if (profileImage != null && await profileImage.exists()) {
      try {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile',
            profileImage.path,
            contentType: MediaType(
                'image',
                profileImage.path
                    .split('.')
                    .lastWhere((e) => e.isNotEmpty, orElse: () => 'jpeg')),
          ),
        );
      } catch (e) {
        log("[ProfileRepository] Error adding profile image: $e", error: e);
        return Left(Failure("Error preparing profile image: ${e.toString()}"));
      }
    }

    log('[ProfileRepository] Final Request fields for update: ${request.fields}');
    if (request.files.isNotEmpty) {
      log('[ProfileRepository] Final Request files for update: ${request.files.map((f) => f.filename).join(', ')}');
    }

    try {
      final streamedResponse = await client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      log('[ProfileRepository] Update Response Status: ${response.statusCode}');
      log('[ProfileRepository] Update Response Body: ${response.body}');

      Map<String, dynamic>? responseData;
      String responseMessage = "Profile updated successfully.";

      try {
        if (response.body.isNotEmpty) {
          responseData = jsonDecode(response.body) as Map<String, dynamic>;
          if (responseData.containsKey('message') &&
              responseData['message'] is String) {
            responseMessage = responseData['message'];
          } else if (responseData.containsKey('detail') &&
              responseData['detail'] is String) {
            responseMessage = responseData['detail'];
          }
        }
      } catch (e) {
        log('[ProfileRepository] Update JSON Parse Error: "${response.body}"',
            error: e);
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return Right(responseMessage);
      } else {
        String errorMessage = 'Update failed. Status: ${response.statusCode}.';
        if (responseData != null) {
          if (responseData['message'] is String) {
            errorMessage = responseData['message'];
          } else if (responseData['detail'] is String)
            errorMessage = responseData['detail'];
        } else if (response.body.isNotEmpty) errorMessage = response.body;
        return Left(Failure(errorMessage));
      }
    } catch (e, stackTrace) {
      log('[ProfileRepository] Update HTTP Exception: $e',
          error: e, stackTrace: stackTrace);
      return Left(Failure(
          'Network or unexpected error during update: ${e.toString()}'));
    }
  }
}

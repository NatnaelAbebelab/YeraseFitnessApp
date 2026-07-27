import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/exceptions/failure.dart';
import '../data/get_me_model.dart';
import 'package:yerase/core/constants/url_constants.dart';

class UserProfileRepository {
  final InterceptedClient client;

  UserProfileRepository({required this.client});

  Future<Either<Failure, UserProfile>> fetchUserProfile(String email) async {
    try {
      final response = await client.get(Uri.parse(getMe).replace(queryParameters: {'email': email}));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['result'] == 'success' && data['content'] != null) {
          final userProfile = UserProfile.fromJson(data['content']);
          return Right(userProfile);
        } else {
          return Left(Failure('Failed to load user profile.'));
        }
      } else {
        return Left(Failure('Error fetching profile (code: ${response.statusCode})'));
      }
    } catch (e) {
      return Left(Failure(Failure.userMessage('Exception while fetching profile: $e')));
    }
  }
}

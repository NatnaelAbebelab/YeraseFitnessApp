// lib/core/connection/interceptors.dart

import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/settings/settings.dart';
// If you have UrlConstants.dart:
// import 'package:yerase/core/constants/url_constants.dart';

class AuthInterceptor implements InterceptorContract {
  final List<String> pathsWithoutToken = [
    '/api/v1/users/courses/get-course-categories/',
    '/api/v1/users/courses/get-courses/',
    '/api/v1/users/shop/get-items/',
    '/api/v1/users/meal-plans/get-meal-plans/',
    '/api/v1/users/audiobook/get-audio-books/',
    '/api/v1/users/package/get-package-plans/',
    // Crucially, exclude the refresh token path itself
    '/api/v1/users/api/token/refresh/',
  ];

  @override
  Future<BaseRequest> interceptRequest({required BaseRequest request}) async {
    bool shouldSkipToken() {
      final requestPath = request.url.path;
      // Ensure the comparison is robust, e.g. exact match or startsWith
      return pathsWithoutToken.any((excludedPath) =>
          requestPath == excludedPath || requestPath.startsWith(excludedPath));
    }

    if (!shouldSkipToken()) {
      final token = await Settings.getAccessToken();
      if (token != null) {
        // Only add if not already present (e.g., from a previous attempt by this interceptor on retry)
        if (!request.headers.containsKey('Authorization')) {
          log('AuthInterceptor: Adding token to Path: ${request.url.path}');
          request.headers['Authorization'] = 'Bearer $token';
        }
      } else {
        log('AuthInterceptor: No token found for path: ${request.url.path}. Request will proceed without token.');
      }
    }

    // Set Content-Type for JSON requests if not already set and not a MultipartRequest
    if (request is! MultipartRequest &&
        !request.headers.containsKey('Content-Type')) {
      if (request is Request &&
          request.body.isNotEmpty &&
          (request.body.startsWith('{') || request.body.startsWith('['))) {
        request.headers['Content-Type'] = 'application/json';
      }
    }
    log('AuthInterceptor: Request prepared for ${request.method} ${request.url}');
    log('AuthInterceptor: Request Headers: ${request.headers}');
    if (request is Request &&
        request.body.isNotEmpty &&
        request is! MultipartRequest) {
      log('AuthInterceptor: Request Body: ${request.body.substring(0, request.body.length > 500 ? 500 : request.body.length)}'); // Log truncated body
    }

    return request;
  }

  @override
  Future<BaseResponse> interceptResponse(
      {required BaseResponse response}) async {
    log("AuthInterceptor: Response Status: ${response.statusCode} for ${response.request?.method} ${response.request?.url}");
    if (response is Response) {
      try {
        log("AuthInterceptor: Response Body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}"); // Log truncated body
      } catch (e) {
        log("AuthInterceptor: Could not log response body. Error: $e");
      }
    } else if (response is StreamedResponse) {
      log("AuthInterceptor: Response is a StreamedResponse.");
      // Note: Logging body of StreamedResponse here would consume the stream.
    }
    return response;
  }

  @override
  Future<bool> shouldInterceptRequest() async => true;

  @override
  Future<bool> shouldInterceptResponse() async => true;
}

class AuthRetryPolicy extends RetryPolicy {
  static bool _isRefreshingToken = false;
  static Completer<bool>? _refreshCompleter;
  final Client _tokenRefreshClient = Client();

  // Define your refreshUrl directly or from constants
  final String refreshUrl =
      "https://dev.yerasefitness.com/api/v1/users/api/token/refresh/";
  // final String refreshUrl = UrlConstants.refreshTokenUrl;

  @override
  int get maxRetryAttempts => 1; // For non-Multipart requests

  @override
  Future<bool> shouldAttemptRetryOnResponse(BaseResponse response) async {
    log("AuthRetryPolicy: Checking response. Status: ${response.statusCode}, Path: ${response.request?.url.path}");

    final Uri refreshUri = Uri.parse(refreshUrl);
    if (response.request?.url.path == refreshUri.path) {
      log("AuthRetryPolicy: Request is for refresh token endpoint itself. Status: ${response.statusCode}. Not retrying.");
      if (_isRefreshingToken &&
          _refreshCompleter != null &&
          !_refreshCompleter!.isCompleted) {
        _refreshCompleter!.complete(
            false); // Signal failure to other awaiters if this was the refresh call
      }
      _isRefreshingToken = false; // Reset flag
      return false; // Never retry the refresh token call itself via this policy
    }

    if (response.statusCode == 401) {
      log("AuthRetryPolicy: Received 401 for ${response.request?.url.path}.");

      if (_isRefreshingToken) {
        log("AuthRetryPolicy: Token refresh already in progress for ${response.request?.url.path}, awaiting completion.");
        return await _refreshCompleter!.future.then((refreshedSuccessfully) {
          // If it's a multipart request, even if refresh was successful, repository must create a new request.
          // For non-multipart, if refresh was successful, the original request can be retried by the interceptor.
          return response.request is MultipartRequest
              ? false
              : refreshedSuccessfully;
        });
      }

      _isRefreshingToken = true;
      _refreshCompleter =
          Completer<bool>(); // New completer for this refresh cycle

      log("AuthRetryPolicy: Attempting token refresh.");
      final bool refreshedSuccessfully = await _refreshToken();
      _isRefreshingToken =
          false; // Reset flag *before* completing the completer
      _refreshCompleter!.complete(refreshedSuccessfully);

      if (refreshedSuccessfully) {
        log("AuthRetryPolicy: Token refresh successful.");
        // For MultipartRequest, DO NOT let InterceptedClient retry the *same* instance.
        // The repository will handle creating a new request.
        if (response.request is MultipartRequest) {
          log("AuthRetryPolicy: MultipartRequest detected. Token refreshed, but repository should initiate new request. Not retrying this instance.");
          return false;
        } else {
          log("AuthRetryPolicy: Non-MultipartRequest. Token refreshed. Will retry original request.");
          return true; // OK for InterceptedClient to retry this (non-multipart) request instance
        }
      } else {
        log("AuthRetryPolicy: Token refresh failed.");
        return false; // Token refresh failed, don't retry.
      }
    }
    return false; // Not a 401, or other condition not met.
  }

  Future<bool> _refreshToken() async {
    final currentRefreshToken = await Settings.getRefreshToken();
    if (currentRefreshToken == null) {
      log("AuthRetryPolicy (_refreshToken): No refresh token found. Cannot refresh.");
      return false;
    }

    log("AuthRetryPolicy (_refreshToken): Sending refresh token request to $refreshUrl");
    try {
      final response = await _tokenRefreshClient.post(
        Uri.parse(refreshUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {'refresh': currentRefreshToken}), // Common for Django SimpleJWT
      );

      log("AuthRetryPolicy (_refreshToken): Refresh response status: ${response.statusCode}");
      // log("AuthRetryPolicy (_refreshToken): Refresh response body: ${response.body}"); // Be careful with logging full tokens

      if (response.statusCode == 200 || response.statusCode == 201) {
        // 201 can also be success for token creation
        final data = jsonDecode(response.body);
        final newAccessToken = data['access']; // Common for Django SimpleJWT
        final newRefreshToken =
            data['refresh']; // Common if token rotation is on

        if (newAccessToken is String) {
          await Settings.setAccessToken(newAccessToken);
          log("AuthRetryPolicy (_refreshToken): New access token stored.");
        } else {
          log("AuthRetryPolicy (_refreshToken): New access token (key 'access') not found or not a string in refresh response.");
          return false;
        }

        if (newRefreshToken is String) {
          await Settings.setRefreshToken(newRefreshToken);
          log("AuthRetryPolicy (_refreshToken): New refresh token stored.");
        } else {
          log("AuthRetryPolicy (_refreshToken): New refresh token (key 'refresh') not returned/found or not a string. Existing refresh token will be used if still valid.");
          // This is often acceptable if the refresh token is long-lived.
        }
        return true;
      } else {
        log("AuthRetryPolicy (_refreshToken): Refresh token request failed. Status: ${response.statusCode}, Body: ${response.body}");
        if (response.statusCode == 401) {
          log("AuthRetryPolicy (_refreshToken): Refresh token itself is likely invalid or expired. Consider clearing tokens and forcing re-login.");
          // Potentially clear tokens here: await Settings.clearTokens();
          // And trigger global logout navigation.
        }
        return false;
      }
    } catch (e, stackTrace) {
      log("AuthRetryPolicy (_refreshToken): Error during token refresh: $e\n$stackTrace");
      return false;
    }
  }
}

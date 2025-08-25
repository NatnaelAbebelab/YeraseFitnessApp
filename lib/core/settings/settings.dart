import 'package:shared_preferences/shared_preferences.dart';

class Settings {
  static const _accessToken = 'access_token';
  static const _refreshToken = 'refresh_token';
  static const _userEmail = 'user_email';
  static const _userRole = 'user_role';

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessToken);
  }

  static Future<void> setAccessToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_accessToken, token);
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_refreshToken);
  }

  static Future<void> setRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshToken, token);
  }

  // --- User Email ---
  static Future<String?> getUserEmail() async { // New getter for email
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmail);
  }

  static Future<void> setUserEmail(String email) async { // New setter for email
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEmail, email);
  }

  // --- User Role ---
  static Future<String?> getUserRole() async { // New getter for role
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRole);
  }

  static Future<void> setUserRole(String role) async { // New setter for role
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userRole, role);
  }

  // --- Clear All User Settings (Optional - useful for logout) ---
  static Future<void> clearUserSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_accessToken);
    await prefs.remove(_refreshToken);
    await prefs.remove(_userEmail);
    await prefs.remove(_userRole);
  }
}

import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing secure local storage of authentication data
class StorageService {
  static const String _keyAccessToken = 'access_token';
  static const String _keyPhoneNumber = 'phone_number';
  static const String _keyCustomerId = 'customer_id';

  /// Save authentication data to local storage
  Future<void> saveAuthData({
    required String accessToken,
    String? phoneNumber,
    int? customerId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAccessToken, accessToken);
    if (phoneNumber != null) {
      await prefs.setString(_keyPhoneNumber, phoneNumber);
    }
    if (customerId != null) {
      await prefs.setInt(_keyCustomerId, customerId);
    }
  }

  /// Get saved access token
  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAccessToken);
  }

  /// Get saved phone number
  Future<String?> getPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhoneNumber);
  }

  /// Get saved customer ID
  Future<int?> getCustomerId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCustomerId);
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all authentication data (logout)
  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAccessToken);
    await prefs.remove(_keyPhoneNumber);
    await prefs.remove(_keyCustomerId);
  }

  /// Clear all stored data
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

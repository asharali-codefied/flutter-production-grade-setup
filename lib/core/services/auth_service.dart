import 'package:shared_preferences/shared_preferences.dart';
import 'package:relaxspa/core/utils/logger.dart';

class AuthService {
  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';

  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Get current access token
  String? getAccessToken() {
    return _prefs?.getString(_accessTokenKey);
  }

  /// Get current refresh token
  String? getRefreshToken() {
    return _prefs?.getString(_refreshTokenKey);
  }

  /// Get current user ID
  String? getUserId() {
    return _prefs?.getString(_userIdKey);
  }

  /// Get current user email
  String? getUserEmail() {
    return _prefs?.getString(_userEmailKey);
  }

  /// Check if user is logged in
  bool get isLoggedIn {
    final token = getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Save authentication data
  Future<void> saveAuthData({
    required String accessToken,
    required String refreshToken,
    required String userId,
    required String userEmail,
  }) async {
    await _prefs?.setString(_accessTokenKey, accessToken);
    await _prefs?.setString(_refreshTokenKey, refreshToken);
    await _prefs?.setString(_userIdKey, userId);
    await _prefs?.setString(_userEmailKey, userEmail);
    
    Logger.info('Auth data saved', {
      'userId': userId,
      'userEmail': userEmail,
    });
  }

  /// Update access token
  Future<void> updateAccessToken(String accessToken) async {
    await _prefs?.setString(_accessTokenKey, accessToken);
    Logger.debug('Access token updated');
  }

  /// Clear all authentication data
  Future<void> logout() async {
    await _prefs?.remove(_accessTokenKey);
    await _prefs?.remove(_refreshTokenKey);
    await _prefs?.remove(_userIdKey);
    await _prefs?.remove(_userEmailKey);
    
    Logger.info('User logged out');
  }

  /// Refresh access token using refresh token
  Future<bool> refreshToken() async {
    try {
      final refreshToken = getRefreshToken();
      if (refreshToken == null) {
        Logger.warning('No refresh token available');
        return false;
      }

      // TODO: Implement actual token refresh API call
      // For now, return false to simulate failed refresh
      Logger.info('Token refresh attempted');
      return false;
    } catch (e) {
      Logger.error('Token refresh failed', null, e);
      return false;
    }
  }

  /// Clear all stored data
  Future<void> clearAllData() async {
    await _prefs?.clear();
    Logger.info('All stored data cleared');
  }
}

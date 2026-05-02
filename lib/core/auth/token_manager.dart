import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class TokenManager {
  static final TokenManager _instance = TokenManager._internal();
  factory TokenManager() => _instance;
  TokenManager._internal();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  /// Initialize the token manager (call this in main.dart or splash screen)
  Future<void> init() async {
    if (!_isInitialized) {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
    }
  }

  /// Save token and expiration after successful login
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required DateTime accessTokenExpiry,
    required DateTime refreshTokenExpiry,
  }) async {
    await _ensureInitialized();

    // Save tokens securely
    await _secureStorage.write(key: AppConstants.keyAccessToken, value: accessToken);
    await _secureStorage.write(key: AppConstants.keyRefreshToken, value: refreshToken);

    // Save expirations and metadata
    await _prefs.setString(AppConstants.keyTokenExpiry, accessTokenExpiry.toIso8601String());
    await _prefs.setString(AppConstants.keyRefreshTokenExpiry, refreshTokenExpiry.toIso8601String());
    await _prefs.setString(AppConstants.keyLoginTimestamp, DateTime.now().toIso8601String());
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    await _ensureInitialized();
    return await _secureStorage.read(key: AppConstants.keyAccessToken);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    await _ensureInitialized();
    return await _secureStorage.read(key: AppConstants.keyRefreshToken);
  }

  /// Check if access token exists and is not expired
  Future<bool> isAccessTokenValid() async {
    await _ensureInitialized();

    final token = await getAccessToken();
    if (token == null) return false;

    final expiryStr = _prefs.getString(AppConstants.keyTokenExpiry);
    if (expiryStr == null) return false;

    try {
      final expiryDate = DateTime.parse(expiryStr);
      return expiryDate.isAfter(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  /// Check if refresh token exists and is not expired
  Future<bool> isRefreshTokenValid() async {
    await _ensureInitialized();

    final refreshToken = await getRefreshToken();
    if (refreshToken == null) return false;

    final expiryStr = _prefs.getString(AppConstants.keyRefreshTokenExpiry);
    if (expiryStr == null) return false;

    try {
      final expiryDate = DateTime.parse(expiryStr);
      return expiryDate.isAfter(DateTime.now());
    } catch (e) {
      return false;
    }
  }

  /// Get token expiration date
  Future<DateTime?> getAccessTokenExpiry() async {
    await _ensureInitialized();

    final expiryStr = _prefs.getString(AppConstants.keyTokenExpiry);
    if (expiryStr == null) return null;

    try {
      return DateTime.parse(expiryStr);
    } catch (e) {
      return null;
    }
  }

  /// Get remaining time until token expires (in seconds)
  Future<int?> getRemainingTokenTime() async {
    final expiry = await getAccessTokenExpiry();
    if (expiry == null) return null;

    final remaining = expiry.difference(DateTime.now());
    return remaining.inSeconds > 0 ? remaining.inSeconds : 0;
  }

  /// Check if token needs refresh (e.g., less than 5 minutes remaining)
  Future<bool> needsRefresh() async {
    final remaining = await getRemainingTokenTime();
    if (remaining == null) return true;

    // Refresh if less than 5 minutes remaining
    return remaining < 300; // 5 minutes in seconds
  }

  /// Clear all token data (logout)
  Future<void> clearTokens() async {
    await _ensureInitialized();

    // Clear secure storage
    await _secureStorage.delete(key: AppConstants.keyAccessToken);
    await _secureStorage.delete(key: AppConstants.keyRefreshToken);

    // Clear shared preferences
    await _prefs.remove(AppConstants.keyTokenExpiry);
    await _prefs.remove(AppConstants.keyRefreshTokenExpiry);
    await _prefs.remove(AppConstants.keyUserId);
    await _prefs.remove(AppConstants.keyUserEmail);
    await _prefs.remove(AppConstants.keyUserName);
    await _prefs.remove(AppConstants.keyUserRole);
    await _prefs.remove(AppConstants.keyLoginTimestamp);
  }

  /// Check if user is authenticated (token exists and not expired)
  Future<bool> isAuthenticated() async {
    await _ensureInitialized();
    return await isAccessTokenValid();
  }

  /// Get stored user info
  Future<Map<String, String?>> getUserInfo() async {
    await _ensureInitialized();

    return {
      'userId': _prefs.getString(AppConstants.keyUserId),
      'email': _prefs.getString(AppConstants.keyUserEmail),
      'name': _prefs.getString(AppConstants.keyUserName),
      'role': _prefs.getString(AppConstants.keyUserRole),
    };
  }

  /// Save user info after login
  Future<void> saveUserInfo({
    required String userId,
    required String email,
    required String name,
    String? role,
  }) async {
    await _ensureInitialized();

    await _prefs.setString(AppConstants.keyUserId, userId);
    await _prefs.setString(AppConstants.keyUserEmail, email);
    await _prefs.setString(AppConstants.keyUserName, name);
    if (role != null) {
      await _prefs.setString(AppConstants.keyUserRole, role);
    }
  }

  /// Refresh token (called by auth service)
  Future<String?> refreshAccessToken() async {
    final refreshToken = await getRefreshToken();
    if (refreshToken == null) return null;

    if (!await isRefreshTokenValid()) return null;

    // This would call your API to refresh the token
    // For now, we'll simulate
    try {
      // Simulate API call to refresh token
      await Future.delayed(const Duration(milliseconds: 500));

      final newAccessToken = _generateNewAccessToken();
      final newExpiry = DateTime.now().add(Duration(hours: AppConstants.tokenExpiryHours));

      await _secureStorage.write(key: AppConstants.keyAccessToken, value: newAccessToken);
      await _prefs.setString(AppConstants.keyTokenExpiry, newExpiry.toIso8601String());

      return newAccessToken;
    } catch (e) {
      return null;
    }
  }

  String _generateNewAccessToken() {
    // In production, this should come from your API
    final payload = {
      'email': _prefs.getString(AppConstants.keyUserEmail),
      'exp': DateTime.now().add(Duration(hours: AppConstants.tokenExpiryHours)).toIso8601String(),
      'iat': DateTime.now().toIso8601String(),
    };
    return Uri.encodeComponent(payload.toString());
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await init();
    }
  }

  /// Get login timestamp
  Future<DateTime?> getLoginTimestamp() async {
    await _ensureInitialized();

    final timestamp = _prefs.getString(AppConstants.keyLoginTimestamp);
    if (timestamp == null) return null;

    try {
      return DateTime.parse(timestamp);
    } catch (e) {
      return null;
    }
  }
}
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gradproject/core/auth/token_manager.dart';
import 'package:gradproject/core/constants/app_constants.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final TokenManager _tokenManager = TokenManager();

  static const String _keyAccessToken = AppConstants.keyAccessToken;
  static const String _keyRefreshToken = AppConstants.keyRefreshToken;
  static const String _keyTokenExpiry = AppConstants.keyTokenExpiry;
  static const String _keyUserId = AppConstants.keyUserId;
  static const String _keyUserEmail = AppConstants.keyUserEmail;
  static const String _keyUserName = AppConstants.keyUserName;
  static const String _keyUserRole = AppConstants.keyUserRole;

  Future<LoginResult> login(String email, String password) async {
    try {
      // Simulate API call - In real app, replace with actual HTTP request
      await Future.delayed(const Duration(seconds: 1));

      // In real app, these would come from API response
      final expiryTime = DateTime.now().add(const Duration(hours: 1)).toIso8601String();
      final refreshExpiryTime = DateTime.now().add(const Duration(days: 7)).toIso8601String();
      final mockAccessToken = _generateMockToken(email, expiryTime);
      final mockRefreshToken = _generateMockToken(email, refreshExpiryTime);
      final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
      final userName = email.split('@')[0];

      return LoginResult(
        success: true,
        accessToken: mockAccessToken,
        refreshToken: mockRefreshToken,
        userId: userId,
        userName: userName,
        userRole: 'doctor',
      );
    } catch (e) {
      return LoginResult(success: false, error: 'Network error: ${e.toString()}');
    }
  }

  Future<AuthStatus> checkAuthStatus() async {
    return await _tokenManager.isAuthenticated()
        ? AuthStatus.authenticated
        : AuthStatus.notLoggedIn;
  }

  String _generateMockToken(String email, String expiryTime) {
    final payload = {
      'email': email,
      'exp': expiryTime,
      'iat': DateTime.now().toIso8601String(),
    };
    return base64Url.encode(utf8.encode(jsonEncode(payload)));
  }

  Future<Map<String, String?>> getUserInfo() async {
    return {
      'userId': await _storage.read(key: _keyUserId),
      'email': await _storage.read(key: _keyUserEmail),
      'name': await _storage.read(key: _keyUserName),
      'role': await _storage.read(key: _keyUserRole),
    };
  }

  Future<RegisterResult> register(Map<String, dynamic> userData) async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      return RegisterResult(success: true);
    } catch (e) {
      return RegisterResult(success: false, error: 'Registration failed: ${e.toString()}');
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }
}

enum AuthStatus {
  authenticated,
  notLoggedIn,
  tokenExpired,
  invalidToken,
}

class LoginResult {
  final bool success;
  final String? error;
  final String? accessToken;
  final String? refreshToken;
  final String? userId;
  final String? userName;
  final String? userRole;

  LoginResult({
    required this.success,
    this.error,
    this.accessToken,
    this.refreshToken,
    this.userId,
    this.userName,
    this.userRole,
  });
}

class RegisterResult {
  final bool success;
  final String? error;
  final String? message;

  RegisterResult({
    required this.success,
    this.error,
    this.message,
  });
}
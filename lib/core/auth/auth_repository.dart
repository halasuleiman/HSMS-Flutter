import 'dart:convert';
import 'package:gradproject/core/auth/token_manager.dart';
import 'package:gradproject/services/auth_service.dart';
import 'package:gradproject/core/constants/app_constants.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  final TokenManager _tokenManager = TokenManager();
  final AuthService _authService = AuthService();

  /// Login user and save tokens
  Future<LoginResult> login(String email, String password) async {
    try {
      // Call actual login API
      final result = await _authService.login(email, password);

      if (result.success) {
        // In a real app, these would come from the API response
        final now = DateTime.now();
        final accessTokenExpiry = now.add(Duration(hours: AppConstants.tokenExpiryHours));
        final refreshTokenExpiry = now.add(Duration(days: AppConstants.refreshTokenExpiryDays));

        // Save tokens securely
        await _tokenManager.saveTokens(
          accessToken: result.accessToken!,
          refreshToken: result.refreshToken!,
          accessTokenExpiry: accessTokenExpiry,
          refreshTokenExpiry: refreshTokenExpiry,
        );

        // Save user info
        await _tokenManager.saveUserInfo(
          userId: result.userId!,
          email: email,
          name: result.userName!,
          role: result.userRole,
        );

        return LoginResult(success: true);
      }

      return result;
    } catch (e) {
      return LoginResult(success: false, error: e.toString());
    }
  }

  /// Register user
  Future<RegisterResult> register(Map<String, dynamic> userData) async {
    try {
      final result = await _authService.register(userData);

      if (result.success) {
        // Registration successful, user needs to verify email
        return RegisterResult(success: true, message: 'Verification email sent');
      }

      return result;
    } catch (e) {
      return RegisterResult(success: false, error: e.toString());
    }
  }

  /// Check authentication status
  Future<AuthStatus> checkAuthStatus() async {
    // Initialize token manager if needed
    await _tokenManager.init();

    final isValid = await _tokenManager.isAccessTokenValid();

    if (isValid) {
      // Check if token needs refresh
      if (await _tokenManager.needsRefresh()) {
        final newToken = await _tokenManager.refreshAccessToken();
        if (newToken != null) {
          return AuthStatus.authenticated;
        }
        return AuthStatus.tokenExpired;
      }
      return AuthStatus.authenticated;
    }

    // Check if refresh token is valid for renewal
    if (await _tokenManager.isRefreshTokenValid()) {
      final newToken = await _tokenManager.refreshAccessToken();
      if (newToken != null) {
        return AuthStatus.authenticated;
      }
      return AuthStatus.tokenExpired;
    }

    final hasToken = await _tokenManager.getAccessToken() != null;
    if (hasToken) {
      return AuthStatus.tokenExpired;
    }

    return AuthStatus.notLoggedIn;
  }

  /// Logout user
  Future<void> logout() async {
    await _tokenManager.clearTokens();
    await _authService.logout();
  }

  /// Check if user is authenticated (quick check)
  Future<bool> isAuthenticated() async {
    return await _tokenManager.isAuthenticated();
  }

  /// Get access token for API calls
  Future<String?> getAccessToken() async {
    return await _tokenManager.getAccessToken();
  }

  /// Get user info
  Future<Map<String, String?>> getUserInfo() async {
    return await _tokenManager.getUserInfo();
  }

  /// Get token expiration details
  Future<TokenInfo?> getTokenInfo() async {
    final expiry = await _tokenManager.getAccessTokenExpiry();
    if (expiry == null) return null;

    return TokenInfo(
      isValid: await _tokenManager.isAccessTokenValid(),
      expiresAt: expiry,
      remainingSeconds: await _tokenManager.getRemainingTokenTime() ?? 0,
    );
  }
}

/// Token information model
class TokenInfo {
  final bool isValid;
  final DateTime expiresAt;
  final int remainingSeconds;

  TokenInfo({
    required this.isValid,
    required this.expiresAt,
    required this.remainingSeconds,
  });

  String get formattedRemainingTime {
    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    final seconds = remainingSeconds % 60;

    if (hours > 0) return '$hours hour${hours > 1 ? 's' : ''}';
    if (minutes > 0) return '$minutes minute${minutes > 1 ? 's' : ''}';
    return '$seconds second${seconds > 1 ? 's' : ''}';
  }
}
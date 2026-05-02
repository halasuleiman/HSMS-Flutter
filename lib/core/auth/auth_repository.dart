import 'package:gradproject/core/auth/token_manager.dart';
import 'package:gradproject/services/auth_service.dart';
import 'package:gradproject/services/models/register_authorized_member_request.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthRepository {
  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  final TokenManager _tokenManager = TokenManager();
  final AuthService _authService = AuthService();

  /// Login user and save tokens
  Future<LoginResult> login(String email, String password) async {
    try {
      final result = await _authService.login(email, password);

      if (result.success) {
        final accessToken = result.accessToken;
        final userId = result.userId;
        final userName = result.userName;
        final userRole = result.userRole;

        if (accessToken == null || accessToken.isEmpty) {
          return LoginResult(
            success: false,
            error: 'Login succeeded but the API did not return a token.',
          );
        }

        if (userId == null || userName == null || userName.isEmpty) {
          return LoginResult(
            success: false,
            error: 'Login succeeded but the API response is incomplete.',
          );
        }

        await _tokenManager.saveTokens(
          accessToken: accessToken,
          accessTokenExpiry: _resolveAccessTokenExpiry(accessToken),
        );

        await _tokenManager.saveUserInfo(
          userId: userId,
          email: email,
          name: userName,
          role: userRole,
        );

        return result;
      }

      return result;
    } catch (e) {
      return LoginResult(success: false, error: e.toString());
    }
  }

  /// Register authorized member
  Future<RegisterResult> registerAuthorizedMember(
    RegisterAuthorizedMemberRequest request,
  ) async {
    try {
      return await _authService.registerAuthorizedMember(request);
    } catch (e) {
      return RegisterResult(success: false, error: e.toString());
    }
  }

  /// Check authentication status
  Future<AuthStatus> checkAuthStatus() async {
    await _tokenManager.init();

    if (await _tokenManager.isAccessTokenValid()) {
      return AuthStatus.authenticated;
    }

    if (await _tokenManager.hasStoredAccessToken()) {
      return AuthStatus.tokenExpired;
    }

    return AuthStatus.notLoggedIn;
  }

  /// Logout user
  Future<void> logout() async {
    await _tokenManager.clearTokens();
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

  DateTime _resolveAccessTokenExpiry(String token) {
    try {
      return JwtDecoder.getExpirationDate(token);
    } catch (_) {
      return DateTime.now().add(const Duration(hours: 1));
    }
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

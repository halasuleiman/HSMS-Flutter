import 'package:gradproject/services/models/auth_response.dart';
import 'package:gradproject/services/models/auth_user.dart';
import 'package:gradproject/services/models/login_request.dart';
import 'package:gradproject/services/models/register_authorized_member_request.dart';
import 'package:gradproject/shared/config/api_config.dart';
import 'package:gradproject/shared/network/api_client.dart';
import 'package:gradproject/shared/network/api_exception.dart';

class AuthService {
  AuthService._internal({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  static final AuthService _instance = AuthService._internal();

  factory AuthService() => _instance;

  final ApiClient _apiClient;

  Future<LoginResult> login(String email, String password) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.login,
        data: LoginRequest(email: email, password: password).toJson(),
      );
      final authResponse = AuthResponse.fromJson(response);

      if (!authResponse.success) {
        return LoginResult(success: false, error: authResponse.message);
      }

      if (authResponse.user == null) {
        return LoginResult(
          success: false,
          error: 'Login response is missing user information.',
        );
      }

      if (authResponse.token == null || authResponse.token!.isEmpty) {
        return LoginResult(
          success: false,
          error: 'Login response is missing an access token.',
        );
      }

      return LoginResult(
        success: true,
        message: authResponse.message,
        accessToken: authResponse.token,
        user: authResponse.user,
      );
    } on ApiException catch (e) {
      return LoginResult(success: false, error: e.message);
    } catch (_) {
      return LoginResult(success: false, error: 'Unexpected error while logging in.');
    }
  }

  Future<RegisterResult> registerAuthorizedMember(
    RegisterAuthorizedMemberRequest request,
  ) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.registerAuthorizedMember,
        data: request.toJson(),
      );
      final authResponse = AuthResponse.fromJson(response);

      if (!authResponse.success) {
        return RegisterResult(success: false, error: authResponse.message);
      }

      return RegisterResult(
        success: true,
        message: authResponse.message,
        accessToken: authResponse.token,
        user: authResponse.user,
      );
    } on ApiException catch (e) {
      return RegisterResult(success: false, error: e.message);
    } catch (_) {
      return RegisterResult(
        success: false,
        error: 'Unexpected error while creating the account.',
      );
    }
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
  final String? message;
  final String? accessToken;
  final AuthUser? user;

  LoginResult({
    required this.success,
    this.error,
    this.message,
    this.accessToken,
    this.user,
  });

  String? get userId => user?.userId;
  String? get userName => user?.name;
  String? get userRole => user?.role;
}

class RegisterResult {
  final bool success;
  final String? error;
  final String? message;
  final String? accessToken;
  final AuthUser? user;

  RegisterResult({
    required this.success,
    this.error,
    this.message,
    this.accessToken,
    this.user,
  });
}

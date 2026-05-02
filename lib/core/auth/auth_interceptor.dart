import 'package:gradproject/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:gradproject/core/auth/auth_repository.dart';

class AuthInterceptor {
  final AuthRepository _authRepository = AuthRepository();

  Future<http.Request> interceptRequest(http.Request request) async {
    final token = await _authRepository.getAccessToken();

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    return request;
  }

  Future<http.Response> handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      // Token expired or invalid
      final refreshed = await _authRepository.checkAuthStatus();
      if (refreshed == AuthStatus.authenticated) {
        // Retry with new token
        return response;
      } else {
        // Force logout
        await _authRepository.logout();
      }
    }

    return response;
  }
}
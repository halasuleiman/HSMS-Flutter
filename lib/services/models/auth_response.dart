import 'package:gradproject/services/models/auth_user.dart';

class AuthResponse {
  const AuthResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });

  final bool success;
  final String message;
  final AuthUser? user;
  final String? token;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      user: json['user'] is Map<String, dynamic>
          ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
          : json['user'] is Map
              ? AuthUser.fromJson(Map<String, dynamic>.from(json['user'] as Map))
              : null,
      token: json['token']?.toString(),
    );
  }
}

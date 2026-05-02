import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:gradproject/core/auth/token_manager.dart';
import 'package:gradproject/shared/config/api_config.dart';
import 'package:gradproject/shared/network/api_exception.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient._internal({
    http.Client? httpClient,
    TokenManager? tokenManager,
  })  : _httpClient = httpClient ?? http.Client(),
        _tokenManager = tokenManager ?? TokenManager();

  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  final http.Client _httpClient;
  final TokenManager _tokenManager;

  Future<Map<String, dynamic>> get(
    String path, {
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'GET',
      path: path,
      headers: headers,
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = false,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'POST',
      path: path,
      data: data,
      headers: headers,
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'PUT',
      path: path,
      data: data,
      headers: headers,
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = true,
    Map<String, String>? headers,
  }) {
    return _send(
      method: 'DELETE',
      path: path,
      data: data,
      headers: headers,
      requiresAuth: requiresAuth,
    );
  }

  Future<Map<String, dynamic>> _send({
    required String method,
    required String path,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    required bool requiresAuth,
  }) async {
    try {
      final requestHeaders = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ...?headers,
      };

      if (requiresAuth) {
        final token = await _tokenManager.getAccessToken();
        if (token != null && token.isNotEmpty) {
          requestHeaders['Authorization'] = 'Bearer $token';
        }
      }

      final uri = _buildUri(path);
      late http.Response response;

      switch (method) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: requestHeaders)
              .timeout(ApiConfig.requestTimeout);
          break;
        case 'POST':
          response = await _httpClient
              .post(
                uri,
                headers: requestHeaders,
                body: jsonEncode(data ?? const <String, dynamic>{}),
              )
              .timeout(ApiConfig.requestTimeout);
          break;
        case 'PUT':
          response = await _httpClient
              .put(
                uri,
                headers: requestHeaders,
                body: jsonEncode(data ?? const <String, dynamic>{}),
              )
              .timeout(ApiConfig.requestTimeout);
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(
                uri,
                headers: requestHeaders,
                body: jsonEncode(data ?? const <String, dynamic>{}),
              )
              .timeout(ApiConfig.requestTimeout);
          break;
        default:
          throw ApiException('Unsupported HTTP method: $method');
      }

      return _parseResponse(response);
    } on TimeoutException {
      throw ApiException('The request timed out. Please try again.');
    } on SocketException {
      throw ApiException('Unable to reach the server. Check your internet connection.');
    } on FormatException {
      throw ApiException('The server returned an unexpected response.');
    }
  }

  Uri _buildUri(String path) {
    final normalizedBaseUrl = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
        : ApiConfig.baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$normalizedBaseUrl$normalizedPath');
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    final hasContent = response.body.trim().isNotEmpty;
    final decodedBody = hasContent ? jsonDecode(response.body) : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decodedBody is Map<String, dynamic>) {
        return decodedBody;
      }

      if (decodedBody is Map) {
        return Map<String, dynamic>.from(decodedBody);
      }

      return <String, dynamic>{'data': decodedBody};
    }

    throw ApiException(
      _extractMessage(decodedBody) ?? 'Request failed with status code ${response.statusCode}.',
      statusCode: response.statusCode,
      data: decodedBody,
    );
  }

  String? _extractMessage(dynamic body) {
    if (body is Map<String, dynamic>) {
      final message = body['message'] ?? body['title'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      final errors = body['errors'];
      if (errors is Map) {
        final buffer = <String>[];
        for (final value in errors.values) {
          if (value is List) {
            buffer.addAll(value.map((item) => item.toString()));
          } else if (value != null) {
            buffer.add(value.toString());
          }
        }

        if (buffer.isNotEmpty) {
          return buffer.join('\n');
        }
      }
    }

    if (body is String && body.trim().isNotEmpty) {
      return body;
    }

    return null;
  }
}

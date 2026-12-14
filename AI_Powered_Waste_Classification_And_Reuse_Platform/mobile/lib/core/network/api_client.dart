import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env_config.dart';
import '../storage/secure_storage.dart';
import 'api_error.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (requiresAuth) {
      final token = await SecureStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('${EnvConfig.baseUrl}/health');
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 4));
      return response.statusCode == 200 || response.statusCode == 503;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> get(String endpoint, {bool requiresAuth = true}) async {
    final uri = Uri.parse('${EnvConfig.baseUrl}$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client
          .get(uri, headers: headers)
          .timeout(EnvConfig.requestTimeout);
      return _processResponse(response);
    } catch (e) {
      throw _handleNetworkError(e);
    }
  }

  Future<dynamic> post(
    String endpoint, {
    dynamic body,
    bool requiresAuth = true,
  }) async {
    final uri = Uri.parse('${EnvConfig.baseUrl}$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client
          .post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(EnvConfig.requestTimeout);
      return _processResponse(response);
    } catch (e) {
      throw _handleNetworkError(e);
    }
  }

  Future<dynamic> put(
    String endpoint, {
    dynamic body,
    bool requiresAuth = true,
  }) async {
    final uri = Uri.parse('${EnvConfig.baseUrl}$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client
          .put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(EnvConfig.requestTimeout);
      return _processResponse(response);
    } catch (e) {
      throw _handleNetworkError(e);
    }
  }

  Future<dynamic> delete(String endpoint, {bool requiresAuth = true}) async {
    final uri = Uri.parse('${EnvConfig.baseUrl}$endpoint');
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    try {
      final response = await _client
          .delete(uri, headers: headers)
          .timeout(EnvConfig.requestTimeout);
      return _processResponse(response);
    } catch (e) {
      throw _handleNetworkError(e);
    }
  }

  dynamic _processResponse(http.Response response) {
    dynamic jsonBody;
    try {
      jsonBody = jsonDecode(response.body);
    } catch (_) {
      jsonBody = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonBody;
    }

    if (jsonBody is Map<String, dynamic>) {
      throw ApiError.fromJson(jsonBody, response.statusCode);
    }

    throw ApiError(
      code: 'HTTP_ERROR_${response.statusCode}',
      message: 'Server error with status code ${response.statusCode}',
      statusCode: response.statusCode,
    );
  }

  ApiError _handleNetworkError(dynamic e) {
    if (e is ApiError) return e;
    return ApiError(
      code: 'NETWORK_ERROR',
      message:
          'Unable to connect to GreenGuardian server (${EnvConfig.baseUrl}). Please check backend status & network connection.',
      statusCode: 0,
    );
  }
}

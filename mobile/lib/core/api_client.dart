import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../app/config.dart';
import 'exceptions.dart';
import 'storage.dart';

class ApiClient {
  static final http.Client _client = http.Client();

  static Uri _buildUri(String path, [Map<String, dynamic>? queryParams]) {
    final base = AppConfig.baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    
    // Check if query params exist
    if (queryParams != null && queryParams.isNotEmpty) {
      final query = queryParams.map((k, v) => MapEntry(k, v.toString()));
      return Uri.parse('$base$normalizedPath').replace(queryParameters: query);
    }
    return Uri.parse('$base$normalizedPath');
  }

  static Future<Map<String, String>> _buildHeaders({bool requiresAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requiresAuth) {
      final token = await StorageService.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static dynamic _handleResponse(http.Response response) {
    dynamic body;
    try {
      if (response.body.isNotEmpty) {
        body = jsonDecode(response.body);
      }
    } catch (_) {
      // Body not valid JSON
      body = null;
    }

    if (kDebugMode) {
      debugPrint('[API] ${response.statusCode} ${response.request?.url}');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    // Extract error message
    String errorMessage = 'Terjadi kesalahan pada server (${response.statusCode})';
    if (body is Map<String, dynamic>) {
      if (body['message'] != null && body['message'].toString().trim().isNotEmpty) {
        errorMessage = body['message'].toString().trim();
      } else if (body['error'] != null && body['error'].toString().trim().isNotEmpty) {
        errorMessage = body['error'].toString().trim();
      }
    }

    if (response.statusCode == 401) {
      throw AuthException(errorMessage, 401);
    }

    throw ApiException(errorMessage, statusCode: response.statusCode, details: body);
  }

  /// GET request
  static Future<dynamic> get(String path, {Map<String, dynamic>? queryParams, bool requiresAuth = true}) async {
    final uri = _buildUri(path, queryParams);
    try {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      final response = await _client.get(uri, headers: headers).timeout(AppConfig.receiveTimeout);
      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw TimeoutException('Permintaan ke server melebihi batas waktu (timeout).');
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  /// POST request
  static Future<dynamic> post(String path, {dynamic body, bool requiresAuth = true}) async {
    final uri = _buildUri(path);
    try {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      final payload = body != null ? jsonEncode(body) : null;
      
      final response = await _client
          .post(uri, headers: headers, body: payload)
          .timeout(AppConfig.receiveTimeout);
      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw TimeoutException('Permintaan ke server melebihi batas waktu (timeout).');
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  /// PUT request
  static Future<dynamic> put(String path, {dynamic body, bool requiresAuth = true}) async {
    final uri = _buildUri(path);
    try {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      final payload = body != null ? jsonEncode(body) : null;
      final response = await _client
          .put(uri, headers: headers, body: payload)
          .timeout(AppConfig.receiveTimeout);
      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw TimeoutException('Permintaan ke server melebihi batas waktu (timeout).');
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  /// DELETE request
  static Future<dynamic> delete(String path, {bool requiresAuth = true}) async {
    final uri = _buildUri(path);
    try {
      final headers = await _buildHeaders(requiresAuth: requiresAuth);
      final response = await _client.delete(uri, headers: headers).timeout(AppConfig.receiveTimeout);
      return _handleResponse(response);
    } on SocketException {
      throw NetworkException();
    } on TimeoutException {
      throw TimeoutException('Permintaan ke server melebihi batas waktu (timeout).');
    } on AppException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}


import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://legalnepal-backend.onrender.com/api',
  );
  static String get baseUrl {
    if (kReleaseMode && !_configuredBaseUrl.startsWith('https://')) {
      throw StateError(
        'Release builds require an HTTPS API_BASE_URL. Set it with --dart-define.',
      );
    }
    return _configuredBaseUrl;
  }

  final http.Client _client;
  static String? _accessToken;
  static String? _refreshToken;

  static void setAccessToken(String? token) => _accessToken = token;
  static void setTokens(String? access, String? refresh) {
    _accessToken = access;
    _refreshToken = refresh;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      };

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> getJson(String path) async {
    return _decode(await _withRefresh(
        () => _client.get(Uri.parse('$baseUrl/$path'), headers: _headers)));
  }

  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body,
      {Duration timeout = const Duration(seconds: 15)}) async {
    return _decode(await _withRefresh(
      () => _client.post(
        Uri.parse('$baseUrl/$path'),
        headers: _headers,
        body: jsonEncode(body),
      ),
      timeout: timeout,
    ));
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _decode(await _withRefresh(() => _client.patch(
          Uri.parse('$baseUrl/$path'),
          headers: _headers,
          body: jsonEncode(body),
        )));
  }

  Future<void> deleteJson(String path,
      {Map<String, dynamic> body = const {}}) async {
    final response = await _withRefresh(() => _client.delete(
          Uri.parse('$baseUrl/$path'),
          headers: _headers,
          body: body.isEmpty ? null : jsonEncode(body),
        ));
    _decode(response);
  }

  Future<http.Response> _withRefresh(
    Future<http.Response> Function() request, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    var response = await request().timeout(timeout);
    if (response.statusCode == 401 && _refreshToken != null) {
      final refreshResponse = await _client
          .post(
            Uri.parse('$baseUrl/auth/token/refresh/'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh': _refreshToken}),
          )
          .timeout(const Duration(seconds: 15));
      if (refreshResponse.statusCode >= 200 &&
          refreshResponse.statusCode < 300) {
        final payload =
            jsonDecode(refreshResponse.body) as Map<String, dynamic>;
        _accessToken = payload['access']?.toString();
        response = await request().timeout(timeout);
      }
    }
    return response;
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Request failed (${response.statusCode})';
      if (response.body.isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map) {
            final detail = decoded['detail'];
            if (detail != null) {
              message = detail.toString();
            } else {
              final parts = decoded.entries.map((entry) {
                final value = entry.value;
                return value is List
                    ? '${entry.key}: ${value.join(', ')}'
                    : '${entry.key}: $value';
              }).join('\n');
              if (parts.isNotEmpty) message = parts;
            }
          } else {
            message = response.body;
          }
        } catch (_) {
          message = response.body;
        }
      }
      throw ApiException(message, statusCode: response.statusCode);
    }
    if (response.body.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'results': decoded};
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

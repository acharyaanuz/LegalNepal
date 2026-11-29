import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();
  static const _configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _tokenKey = 'legalnepal_access_token';

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl.replaceFirst(RegExp(r'/$'), '');
    }
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    final host = defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return 'http://$host:8000/api';
  }

  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    final uri =
        path.startsWith('http') ? Uri.parse(path) : Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (authenticated) {
      final token = await accessToken;
      if (token == null) throw ApiException('Please log in again.');
      headers['Authorization'] = 'Bearer $token';
    }

    late http.Response response;
    try {
      response = await _send(uri, method, headers, body).timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode == 401 &&
          authenticated &&
          await _refreshAccessToken()) {
        headers['Authorization'] = 'Bearer ${await accessToken}';
        response = await _send(uri, method, headers, body).timeout(
          const Duration(seconds: 20),
        );
      }
    } on TimeoutException {
      throw const ApiException(
          'The server took too long to respond. Try again.');
    } on http.ClientException {
      throw ApiException(
        'Could not connect to the server. Check your network and API address.',
      );
    }

    dynamic decoded;
    try {
      decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } on FormatException {
      throw const ApiException(
          'The server returned a response the app could not read.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(decoded, response.statusCode),
        statusCode: response.statusCode,
      );
    }
    if (decoded is Map<String, dynamic>) return decoded;
    return {'data': decoded};
  }

  Future<http.Response> _send(
    Uri uri,
    String method,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) {
    if (method == 'POST')
      return http.post(uri, headers: headers, body: jsonEncode(body));
    if (method == 'PATCH')
      return http.patch(uri, headers: headers, body: jsonEncode(body));
    if (method == 'DELETE') return http.delete(uri, headers: headers);
    return http.get(uri, headers: headers);
  }

  Future<bool> _refreshAccessToken() async {
    final preferences = await SharedPreferences.getInstance();
    final refresh = preferences.getString('legalnepal_refresh_token');
    if (refresh == null) return false;
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/auth/token/refresh/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh': refresh}),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return false;
      final access = (jsonDecode(response.body)
          as Map<String, dynamic>)['access'] as String?;
      if (access == null) return false;
      await preferences.setString(_tokenKey, access);
      return true;
    } on Object {
      return false;
    }
  }

  String _errorMessage(dynamic data, int statusCode) {
    if (data is Map) {
      if (data['detail'] != null) return data['detail'].toString();
      final messages = <String>[];
      data.forEach((key, value) {
        if (value is List) {
          messages.addAll(value.map((item) => item.toString()));
        } else {
          messages.add('$key: $value');
        }
      });
      if (messages.isNotEmpty) return messages.join('\n');
    }
    return 'Request failed ($statusCode).';
  }

  Future<String?> get accessToken async =>
      (await SharedPreferences.getInstance()).getString(_tokenKey);

  Future<void> login(String email, String password) async {
    final response = await _request(
      '/auth/token/',
      method: 'POST',
      body: {'email': email.trim(), 'password': password},
    );
    final token = response['access'] as String?;
    if (token == null)
      throw ApiException('The server did not return an access token.');
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_tokenKey, token);
    if (response['refresh'] case final String refresh) {
      await preferences.setString('legalnepal_refresh_token', refresh);
    }
  }

  Future<Map<String, dynamic>> loginAndGetUser(
    String email,
    String password,
  ) async {
    await login(email, password);
    return currentUser();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final names = name.trim().split(RegExp(r'\s+'));
    await _request(
      '/accounts/register/',
      method: 'POST',
      body: {
        'username': email.trim(),
        'email': email.trim(),
        'password': password,
        'first_name': names.first,
        'last_name': names.length > 1 ? names.skip(1).join(' ') : '',
        'role': role,
      },
    );
    await login(email, password);
  }

  Future<Map<String, dynamic>> currentUser() =>
      _request('/accounts/me/', authenticated: true);

  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> values) =>
      _request(
        '/accounts/me/',
        method: 'PATCH',
        body: values,
        authenticated: true,
      );

  List<Map<String, dynamic>> _results(Map<String, dynamic> response) {
    final values = response['results'] ?? response['data'];
    if (values is! List) return [];
    return values.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> _allPages(
    String path, {
    bool authenticated = false,
  }) async {
    final items = <Map<String, dynamic>>[];
    String? next = '$baseUrl$path';
    while (next != null) {
      final page = await _request(next, authenticated: authenticated);
      items.addAll(_results(page));
      next = page['next']?.toString();
    }
    return items;
  }

  Future<List<Lawyer>> lawyers({String? search, String? specialization}) async {
    final query = <String, String>{};
    if (search != null && search.trim().isNotEmpty)
      query['search'] = search.trim();
    if (specialization != null &&
        specialization.isNotEmpty &&
        specialization != 'All') {
      query['specialization'] = specialization;
    }
    final suffix = query.isEmpty ? '' : '?${Uri(queryParameters: query).query}';
    return (await _allPages('/lawyers/$suffix')).map(Lawyer.fromApi).toList();
  }

  Future<List<Category>> categories() async =>
      (await _allPages('/legal/categories/')).map(Category.fromApi).toList();

  Future<List<Guide>> articles({String? category}) async {
    final query = category == null
        ? ''
        : '?${Uri(queryParameters: {'category': category}).query}';
    return (await _allPages('/legal/articles/$query'))
        .map(Guide.fromApi)
        .toList();
  }

  Future<Guide> article(String slug) async =>
      Guide.fromApi(await _request('/legal/articles/$slug/'));

  Future<List<Map<String, dynamic>>> consultations() async =>
      _allPages('/consultations/', authenticated: true);

  Future<void> createConsultation({
    required String lawyerUserId,
    required String subject,
    required String description,
    required DateTime scheduledAt,
  }) async {
    await _request(
      '/consultations/',
      method: 'POST',
      authenticated: true,
      body: {
        'lawyer': lawyerUserId,
        'subject': subject,
        'description': description,
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
      },
    );
  }

  Future<void> updateConsultation(
    String id,
    Map<String, dynamic> values,
  ) async =>
      _request(
        '/consultations/$id/',
        method: 'PATCH',
        authenticated: true,
        body: values,
      );

  Future<List<Map<String, dynamic>>> favouriteLawyers() async =>
      _allPages('/favourites/lawyers/', authenticated: true);

  Future<void> addFavouriteLawyer(String lawyerId) async => _request(
        '/favourites/lawyers/',
        method: 'POST',
        authenticated: true,
        body: {'lawyer': lawyerId},
      );

  Future<void> removeFavouriteLawyer(String favouriteId) async => _request(
        '/favourites/lawyers/$favouriteId/',
        method: 'DELETE',
        authenticated: true,
      );

  Future<List<Map<String, dynamic>>> favouriteArticles() async =>
      _allPages('/favourites/articles/', authenticated: true);

  Future<void> addFavouriteArticle(String articleId) async => _request(
        '/favourites/articles/',
        method: 'POST',
        authenticated: true,
        body: {'article': articleId},
      );

  Future<void> removeFavouriteArticle(String favouriteId) async => _request(
        '/favourites/articles/$favouriteId/',
        method: 'DELETE',
        authenticated: true,
      );

  Future<Map<String, dynamic>?> myLawyerProfile() async {
    try {
      return await _request('/lawyers/me/', authenticated: true);
    } on ApiException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> saveLawyerProfile(
    Map<String, dynamic> values, {
    required bool create,
  }) =>
      _request(
        '/lawyers/me/',
        method: create ? 'POST' : 'PATCH',
        authenticated: true,
        body: values,
      );

  Future<void> logout() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tokenKey);
    await preferences.remove('legalnepal_refresh_token');
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

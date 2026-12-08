import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import 'api_service.dart';
import 'app_change_notifier.dart';

class AuthProvider extends AppChangeNotifier {
  static final AuthProvider instance = AuthProvider();

  final ApiService _api;

  AuthProvider({ApiService? api}) : _api = api ?? ApiService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  bool get isLawyer => _user?.role == 'lawyer';
  String? get error => _error;

  Future<void> restoreSession() async {
    final storage = await SharedPreferences.getInstance();
    final access = storage.getString('access_token');
    final refresh = storage.getString('refresh_token');
    if (access == null || refresh == null) return;
    ApiService.setTokens(access, refresh);
    final cachedUser = storage.getString('session_user');
    if (cachedUser != null) {
      try {
        _user = User.fromJson(jsonDecode(cachedUser) as Map<String, dynamic>);
        notifyListeners();
      } catch (_) {
        await storage.remove('session_user');
      }
    }
    try {
      final data = await _api.getJson('accounts/me/');
      _user = User.fromJson(data);
      await storage.setString('session_user', jsonEncode(_user!.toJson()));
      notifyListeners();
    } catch (error) {
      if (error is! ApiException || error.statusCode != 401) return;
      await storage.remove('access_token');
      await storage.remove('refresh_token');
      await storage.remove('session_user');
      ApiService.setTokens(null, null);
      _user = null;
      notifyListeners();
    }
  }

  Future<void> _storeSession(Map<String, dynamic> data) async {
    final access = data['access']?.toString();
    final refresh = data['refresh']?.toString();
    ApiService.setTokens(access, refresh);
    final storage = await SharedPreferences.getInstance();
    if (access != null) await storage.setString('access_token', access);
    if (refresh != null) await storage.setString('refresh_token', refresh);
    await storage.setString(
        'session_user', jsonEncode(User.fromJson(data).toJson()));
  }

  Future<bool> login(String emailOrPhone, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _api.postJson('accounts/login/', {
        'email_or_phone': emailOrPhone,
        'password': password,
        'role': role,
      });
      await _storeSession(data);
      _user = User.fromJson(data);
      if (_user!.role != role) {
        ApiService.setTokens(null, null);
        _user = null;
        throw const ApiException(
            'The selected role does not match this account.');
      }
      return true;
    } catch (error) {
      _error = error is ApiException ? error.message : 'Unable to sign in';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(
    String fullName,
    String emailOrPhone,
    String password,
    String role,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _api.postJson('accounts/register/', {
        'full_name': fullName,
        'email_or_phone': emailOrPhone,
        'password': password,
        'role': role,
      });
      // Registration returns the user record; log in once to obtain the JWT
      // needed by authenticated dashboard and profile endpoints.
      final data = await _api.postJson('accounts/login/', {
        'email_or_phone': emailOrPhone,
        'password': password,
        'role': role,
      });
      await _storeSession(data);
      _user = User.fromJson(data);
      if (_user!.role != role) {
        ApiService.setTokens(null, null);
        final storage = await SharedPreferences.getInstance();
        await storage.remove('access_token');
        await storage.remove('refresh_token');
        await storage.remove('session_user');
        _user = null;
        throw const ApiException(
            'The server created this account with a different role. Please contact support.');
      }
      return true;
    } catch (error) {
      _error =
          error is ApiException ? error.message : 'Unable to create account';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    ApiService.setTokens(null, null);
    final storage = await SharedPreferences.getInstance();
    await storage.remove('access_token');
    await storage.remove('refresh_token');
    await storage.remove('session_user');
    _user = null;
    notifyListeners();
  }

  Future<void> updateName(String fullName) async {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      throw const ApiException('Enter your name.');
    }
    final data = await _api.patchJson('accounts/me/', {
      'first_name': parts.first,
      'last_name': parts.skip(1).join(' '),
    });
    _user = User.fromJson(data);
    final storage = await SharedPreferences.getInstance();
    await storage.setString('session_user', jsonEncode(_user!.toJson()));
    notifyListeners();
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    await _api.postJson('accounts/change-password/', {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
  }

  Future<void> deleteAccount(String password) async {
    await _api.deleteJson('accounts/delete/', body: {'password': password});
    await logout();
  }
}

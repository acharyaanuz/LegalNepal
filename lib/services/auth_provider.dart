import 'package:flutter/foundation.dart';

import '../models.dart';
import 'api_service.dart';

class AuthProvider extends ChangeNotifier {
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
      ApiService.setAccessToken(data['access']?.toString());
      _user = User.fromJson(data);
      if (_user!.role != role) {
        ApiService.setAccessToken(null);
        _user = null;
        throw ApiException('The selected role does not match this account.');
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
      ApiService.setAccessToken(data['access']?.toString());
      _user = User.fromJson(data);
      if (_user!.role != role) {
        ApiService.setAccessToken(null);
        _user = null;
        throw ApiException('The server created this account with a different role. Please contact support.');
      }
      return true;
    } catch (error) {
      _error = error is ApiException ? error.message : 'Unable to create account';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    ApiService.setAccessToken(null);
    _user = null;
    notifyListeners();
  }
}

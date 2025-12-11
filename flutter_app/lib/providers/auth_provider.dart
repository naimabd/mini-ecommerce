import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._authRepository) {
    _setupTokenRefreshCallbacks();
  }

  void _setupTokenRefreshCallbacks() {
    // When tokens are refreshed, update the stored user
    _authRepository.apiService.setOnTokenRefreshed((newToken, newRefreshToken) async {
      if (_user != null) {
        _user = _user!.copyWith(
          token: newToken,
          refreshToken: newRefreshToken,
        );
        await _saveUser();
        if (kDebugMode) {
          print('AuthProvider: Tokens updated and saved');
        }
      }
    });

    // When refresh fails, logout the user
    _authRepository.apiService.setOnTokenRefreshFailed(() async {
      if (kDebugMode) {
        print('AuthProvider: Token refresh failed, logging out');
      }
      await logout();
    });
  }

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<void> loadStoredUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (kDebugMode) {
      print('AuthProvider: Loading stored user, found: ${userJson != null}');
    }
    if (userJson != null) {
      _user = User.fromJson(jsonDecode(userJson));
      if (_user?.token != null) {
        _authRepository.setTokens(_user!.token, _user!.refreshToken);
        if (kDebugMode) {
          print('AuthProvider: Tokens restored, refreshToken: ${_user!.refreshToken != null}');
        }
      }
      notifyListeners();
    }
  }

  Future<bool> register(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authRepository.register(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authRepository.login(email, password);
      await _saveUser();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _authRepository.logout();
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    notifyListeners();
  }

  Future<void> _saveUser() async {
    if (_user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(_user!.toJson()));
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

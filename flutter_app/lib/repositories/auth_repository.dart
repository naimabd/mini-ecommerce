import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository(this._apiService);

  /// Get the API service to set up callbacks
  ApiService get apiService => _apiService;

  Future<User> register(String email, String password) async {
    try {
      final response = await _apiService.post(
        ApiConfig.register,
        data: {'email': email, 'password': password},
      );
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<User> login(String email, String password) async {
    try {
      final response = await _apiService.post(
        ApiConfig.login,
        data: {'email': email, 'password': password},
      );
      final user = User.fromJson(response.data);
      _apiService.setTokens(user.token, user.refreshToken);
      return user;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  void logout() {
    _apiService.setTokens(null, null);
  }

  void setToken(String token) {
    _apiService.setToken(token);
  }

  void setTokens(String? token, String? refreshToken) {
    _apiService.setTokens(token, refreshToken);
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final data = e.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      }
      switch (e.response!.statusCode) {
        case 400:
          return 'Invalid request';
        case 401:
          return 'Invalid email or password';
        case 409:
          return 'Email already registered';
        default:
          return 'Something went wrong';
      }
    }
    return 'Network error. Please check your connection.';
  }
}

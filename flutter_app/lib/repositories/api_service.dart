import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';

/// Callback type for when tokens are refreshed
typedef TokenRefreshCallback = Future<void> Function(String token, String refreshToken);

/// Callback type for when refresh fails (user should be logged out)
typedef TokenRefreshFailedCallback = Future<void> Function();

class ApiService {
  late final Dio _dio;
  String? _token;
  String? _refreshToken;
  bool _isRefreshing = false;
  TokenRefreshCallback? _onTokenRefreshed;
  TokenRefreshFailedCallback? _onTokenRefreshFailed;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        if (kDebugMode) {
          print('REQUEST: ${options.method} ${options.uri}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          print('RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
        }
        return handler.next(response);
      },
      onError: (error, handler) async {
        if (kDebugMode) {
          print('ERROR: ${error.response?.statusCode} ${error.message}');
        }

        // Check if it's a 401 or 403 error and we have a refresh token
        final statusCode = error.response?.statusCode;
        if (kDebugMode) {
          print('ApiService: Error $statusCode, refreshToken available: ${_refreshToken != null}, isRefreshing: $_isRefreshing');
        }
        if ((statusCode == 401 || statusCode == 403) &&
            _refreshToken != null &&
            !_isRefreshing &&
            !error.requestOptions.path.contains('/auth/')) {

          // Try to refresh the token
          final refreshed = await _tryRefreshToken();

          if (refreshed) {
            // Retry the original request with new token
            try {
              final opts = error.requestOptions;
              opts.headers['Authorization'] = 'Bearer $_token';
              final response = await _dio.fetch(opts);
              return handler.resolve(response);
            } catch (e) {
              return handler.next(error);
            }
          } else {
            // Refresh failed, notify to logout
            if (_onTokenRefreshFailed != null) {
              await _onTokenRefreshFailed!();
            }
          }
        }

        return handler.next(error);
      },
    ));
  }

  /// Set callback for when tokens are refreshed
  void setOnTokenRefreshed(TokenRefreshCallback callback) {
    _onTokenRefreshed = callback;
  }

  /// Set callback for when token refresh fails
  void setOnTokenRefreshFailed(TokenRefreshFailedCallback callback) {
    _onTokenRefreshFailed = callback;
  }

  Future<bool> _tryRefreshToken() async {
    if (_refreshToken == null || _isRefreshing) return false;

    _isRefreshing = true;

    try {
      if (kDebugMode) {
        print('Attempting to refresh token...');
      }

      // Create a new Dio instance to avoid interceptor loops
      final refreshDio = Dio(BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ));

      final response = await refreshDio.post(
        ApiConfig.refresh,
        data: {'refreshToken': _refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['token'] as String;
        final newRefreshToken = response.data['refreshToken'] as String;

        _token = newToken;
        _refreshToken = newRefreshToken;

        if (kDebugMode) {
          print('Token refreshed successfully');
        }

        // Notify the auth provider to update stored tokens
        if (_onTokenRefreshed != null) {
          await _onTokenRefreshed!(newToken, newRefreshToken);
        }

        _isRefreshing = false;
        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Token refresh failed: $e');
      }
    }

    _isRefreshing = false;
    return false;
  }

  void setToken(String? token) {
    _token = token;
  }

  void setRefreshToken(String? refreshToken) {
    _refreshToken = refreshToken;
  }

  void setTokens(String? token, String? refreshToken) {
    _token = token;
    _refreshToken = refreshToken;
  }

  String? get token => _token;
  String? get refreshToken => _refreshToken;

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) async {
    return _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) async {
    return _dio.put(path, data: data);
  }

  Future<Response> delete(String path) async {
    return _dio.delete(path);
  }

  Future<Response> patch(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    return _dio.patch(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> uploadFile(String path, FormData formData) async {
    return _dio.post(
      path,
      data: formData,
      options: Options(
        contentType: 'multipart/form-data',
      ),
    );
  }
}

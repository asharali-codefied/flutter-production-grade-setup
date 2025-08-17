import 'package:dio/dio.dart';
import 'package:relaxspa/core/services/auth_service.dart';

class AuthInterceptor extends Interceptor {
  final AuthService _authService;

  AuthInterceptor(this._authService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add auth token if available
    final token = _authService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 Unauthorized - refresh token or logout
    if (err.response?.statusCode == 401) {
      _handleUnauthorized(err);
    }

    handler.next(err);
  }

  Future<void> _handleUnauthorized(DioException err) async {
    try {
      // Try to refresh token
      final refreshed = await _authService.refreshToken();
      if (!refreshed) {
        // If refresh fails, logout user
        await _authService.logout();
      }
    } catch (e) {
      // If refresh throws error, logout user
      await _authService.logout();
    }
  }
}

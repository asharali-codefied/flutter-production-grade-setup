import 'package:dio/dio.dart';
import 'package:relaxspa/core/config/environment_config.dart';
import 'package:relaxspa/core/error/failures.dart';

class RetryInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Check if request should be retried
    if (_shouldRetry(err)) {
      final retryCount = _getRetryCount(err.requestOptions);
      final maxRetries = EnvironmentConfig.maxRetryAttempts;

      if (retryCount < maxRetries) {
        // Increment retry count
        err.requestOptions.extra['retryCount'] = retryCount + 1;

        // Calculate delay with exponential backoff
        final delay = Duration(milliseconds: 1000 * (2 ^ retryCount));
        
        await Future.delayed(delay);

        try {
          // Retry the request
          final response = await Dio().fetch(err.requestOptions);
          handler.resolve(response);
          return;
        } catch (retryError) {
          // If retry fails, continue with original error
          handler.next(err);
          return;
        }
      }
    }

    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    // Only retry on network errors, timeouts, and 5xx server errors
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        return statusCode != null && statusCode >= 500;
      default:
        return false;
    }
  }

  int _getRetryCount(RequestOptions options) {
    return options.extra['retryCount'] as int? ?? 0;
  }
}

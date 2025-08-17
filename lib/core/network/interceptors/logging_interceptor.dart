import 'package:dio/dio.dart';
import 'package:relaxspa/core/config/environment_config.dart';
import 'package:relaxspa/core/utils/logger.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (EnvironmentConfig.enableDebugLogging) {
      Logger.debug(
        '🌐 API Request',
        {
          'method': options.method,
          'url': options.uri.toString(),
          'headers': options.headers,
          'data': options.data,
          'queryParameters': options.queryParameters,
        },
      );
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (EnvironmentConfig.enableDebugLogging) {
      Logger.debug(
        '✅ API Response',
        {
          'statusCode': response.statusCode,
          'url': response.requestOptions.uri.toString(),
          'data': response.data,
          'headers': response.headers.map,
        },
      );
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (EnvironmentConfig.enableDebugLogging) {
      Logger.error(
        '❌ API Error',
        {
          'type': err.type.name,
          'statusCode': err.response?.statusCode,
          'url': err.requestOptions.uri.toString(),
          'message': err.message,
          'data': err.response?.data,
        },
        err,
        err.stackTrace,
      );
    }
    handler.next(err);
  }
}

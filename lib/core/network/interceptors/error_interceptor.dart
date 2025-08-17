import 'package:dio/dio.dart';
import 'package:relaxspa/core/error/failures.dart';
import 'package:relaxspa/core/utils/logger.dart';
import 'package:relaxspa/core/network/api_client.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Convert DioException to Failure
    final failure = err.toFailure();
    
    // Log the failure for debugging
    Logger.error(
      'API Error Intercepted',
      {
        'type': failure.runtimeType.toString(),
        'message': failure.userMessage,
        'endpoint': err.requestOptions.path,
      },
      err,
      err.stackTrace,
    );

    // Add failure to request options for later use
    err.requestOptions.extra['failure'] = failure;

    handler.next(err);
  }
}

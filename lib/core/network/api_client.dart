import 'package:dio/dio.dart';
import 'package:relaxspa/core/services/auth_service.dart';
import 'package:retrofit/retrofit.dart';
import 'package:relaxspa/core/config/environment_config.dart';
import 'package:relaxspa/core/error/failures.dart';
import 'package:relaxspa/core/network/interceptors/auth_interceptor.dart';
import 'package:relaxspa/core/network/interceptors/logging_interceptor.dart';
import 'package:relaxspa/core/network/interceptors/retry_interceptor.dart';
import 'package:relaxspa/core/network/interceptors/error_interceptor.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: EnvironmentConfig.apiBaseUrl,
        connectTimeout: EnvironmentConfig.apiTimeout,
        receiveTimeout: EnvironmentConfig.apiTimeout,
        sendTimeout: EnvironmentConfig.apiTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors in order
    dio.interceptors.addAll([
      LoggingInterceptor(),
      AuthInterceptor(AuthService()),
      RetryInterceptor(),
      ErrorInterceptor(),
    ]);

    return dio;
  }

  // Example API endpoints - replace with your actual endpoints
  @GET('/health')
  Future<dynamic> healthCheck();

  @GET('/users/{id}')
  Future<dynamic> getUser(@Path('id') String id);

  @POST('/users')
  Future<dynamic> createUser(@Body() Map<String, dynamic> user);

  @PUT('/users/{id}')
  Future<dynamic> updateUser(
    @Path('id') String id,
    @Body() Map<String, dynamic> user,
  );

  @DELETE('/users/{id}')
  Future<void> deleteUser(@Path('id') String id);

  @GET('/users')
  Future<dynamic> getUsers({
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('search') String? search,
  });
}

/// Extension to convert DioError to Failure
extension DioErrorExtension on DioException {
  Failure toFailure() {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Failure.timeout(
          message: 'Request timed out',
          endpoint: requestOptions.path,
          timeout: Duration(milliseconds: (requestOptions.connectTimeout as int?) ?? 30000),
        );

      case DioExceptionType.badResponse:
        final statusCode = response?.statusCode;
        final message = response?.data?['message'] ?? 'Server error';
        final endpoint = requestOptions.path;

        switch (statusCode) {
          case 401:
            return Failure.unauthorized(
              message: message,
              endpoint: endpoint,
            );
          case 403:
            return Failure.forbidden(
              message: message,
              endpoint: endpoint,
            );
          case 404:
            return Failure.notFound(
              message: message,
              endpoint: endpoint,
            );
          case 422:
            return Failure.validation(
              message: message,
              fieldErrors: _extractFieldErrors(response?.data),
            );
          default:
            if (statusCode != null && statusCode >= 500) {
              return Failure.server(
                message: message,
                statusCode: statusCode,
                endpoint: endpoint,
              );
            } else {
              return Failure.server(
                message: message,
                statusCode: statusCode,
                endpoint: endpoint,
              );
            }
        }

      case DioExceptionType.cancel:
        return Failure.unknown(
          message: 'Request was cancelled',
          error: this,
        );

      case DioExceptionType.connectionError:
        return Failure.network(
          message: 'No internet connection',
          endpoint: requestOptions.path,
        );

      case DioExceptionType.badCertificate:
        return Failure.network(
          message: 'SSL certificate error',
          endpoint: requestOptions.path,
        );

      case DioExceptionType.unknown:
        return Failure.unknown(
          message: 'An unexpected error occurred',
          error: this,
        );
    }
  }

  Map<String, String>? _extractFieldErrors(dynamic data) {
    if (data is Map<String, dynamic> && data.containsKey('errors')) {
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        return errors.map((key, value) => MapEntry(key, value.toString()));
      }
    }
    return null;
  }
}

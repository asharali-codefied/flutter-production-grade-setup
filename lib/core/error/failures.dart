import 'package:freezed_annotation/freezed_annotation.dart';

part 'failures.freezed.dart';

/// Base failure class for all app errors
@freezed
abstract class Failure with _$Failure {
  const factory Failure.network({
    required String message,
    int? statusCode,
    String? endpoint,
  }) = NetworkFailure;

  const factory Failure.server({
    required String message,
    int? statusCode,
    String? endpoint,
  }) = ServerFailure;

  const factory Failure.cache({
    required String message,
    String? operation,
  }) = CacheFailure;

  const factory Failure.parsing({
    required String message,
    String? field,
    String? data,
  }) = ParsingFailure;

  const factory Failure.validation({
    required String message,
    Map<String, String>? fieldErrors,
  }) = ValidationFailure;

  const factory Failure.unauthorized({
    required String message,
    String? endpoint,
  }) = UnauthorizedFailure;

  const factory Failure.forbidden({
    required String message,
    String? endpoint,
  }) = ForbiddenFailure;

  const factory Failure.notFound({
    required String message,
    String? endpoint,
  }) = NotFoundFailure;

  const factory Failure.timeout({
    required String message,
    String? endpoint,
    Duration? timeout,
  }) = TimeoutFailure;

  const factory Failure.unknown({
    required String message,
    Object? error,
    StackTrace? stackTrace,
  }) = UnknownFailure;
}

/// Extension to get user-friendly messages
extension FailureExtension on Failure {
  String get userMessage {
    return when(
      network: (message, statusCode, endpoint) => 
        'Connection error. Please check your internet connection and try again.',
      server: (message, statusCode, endpoint) => 
        'Server error. Please try again later.',
      cache: (message, operation) => 
        'Data error. Please refresh and try again.',
      parsing: (message, field, data) => 
        'Data format error. Please contact support.',
      validation: (message, fieldErrors) => 
        message.isNotEmpty ? message : 'Please check your input and try again.',
      unauthorized: (message, endpoint) => 
        'Please log in to continue.',
      forbidden: (message, endpoint) => 
        'You don\'t have permission to access this resource.',
      notFound: (message, endpoint) => 
        'The requested resource was not found.',
      timeout: (message, endpoint, timeout) => 
        'Request timed out. Please try again.',
      unknown: (message, error, stackTrace) => 
        'An unexpected error occurred. Please try again.',
    );
  }

  bool get isRetryable {
    return when(
      network: (_, __, ___) => true,
      server: (_, statusCode, __) => statusCode != null && statusCode >= 500,
      cache: (_, __) => false,
      parsing: (_, __, ___) => false,
      validation: (_, __) => false,
      unauthorized: (_, __) => false,
      forbidden: (_, __) => false,
      notFound: (_, __) => false,
      timeout: (_, __, ___) => true,
      unknown: (_, __, ___) => false,
    );
  }
}

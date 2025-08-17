import 'dart:async';
import 'dart:math';
import 'package:relaxspa/core/config/environment_config.dart';
import 'package:relaxspa/core/utils/logger.dart';

class RetryPolicy {
  final int maxAttempts;
  final Duration baseDelay;
  final double backoffMultiplier;
  final Duration maxDelay;
  final bool Function(Exception)? shouldRetry;

  const RetryPolicy({
    this.maxAttempts = 3,
    this.baseDelay = const Duration(seconds: 1),
    this.backoffMultiplier = 2.0,
    this.maxDelay = const Duration(seconds: 30),
    this.shouldRetry,
  });

  /// Default retry policy for network requests
  factory RetryPolicy.network() {
    return RetryPolicy(
      maxAttempts: EnvironmentConfig.maxRetryAttempts,
      baseDelay: const Duration(seconds: 1),
      backoffMultiplier: 2.0,
      maxDelay: const Duration(seconds: 30),
      shouldRetry: (exception) {
        // Retry on network errors and 5xx server errors
        return exception.toString().contains('timeout') ||
               exception.toString().contains('network') ||
               exception.toString().contains('5');
      },
    );
  }

  /// Execute a function with retry logic
  Future<T> execute<T>(Future<T> Function() operation) async {
    int attempt = 0;
    Exception? lastException;

    while (attempt < maxAttempts) {
      try {
        return await operation();
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        attempt++;

        if (attempt >= maxAttempts) {
          Logger.warning(
            'Max retry attempts reached',
            {
              'attempts': attempt,
              'maxAttempts': maxAttempts,
              'error': e.toString(),
            },
          );
          break;
        }

        if (shouldRetry != null && !shouldRetry!(lastException)) {
          Logger.info('Retry condition not met, stopping retries', {
            'attempt': attempt,
            'error': e.toString(),
          });
          break;
        }

        final delay = _calculateDelay(attempt);
        Logger.info(
          'Retrying operation',
          {
            'attempt': attempt,
            'delay': delay.inMilliseconds,
            'error': e.toString(),
          },
        );

        await Future.delayed(delay);
      }
    }

    throw lastException ?? Exception('Operation failed after $maxAttempts attempts');
  }

  /// Calculate delay for the given attempt number
  Duration _calculateDelay(int attempt) {
    final delay = baseDelay * pow(backoffMultiplier, attempt - 1);
    return delay > maxDelay ? maxDelay : delay;
  }

  /// Execute with custom retry logic
  Future<T> executeWithCustomRetry<T>(
    Future<T> Function() operation,
    bool Function(Exception) customShouldRetry,
  ) async {
    return RetryPolicy(
      maxAttempts: maxAttempts,
      baseDelay: baseDelay,
      backoffMultiplier: backoffMultiplier,
      maxDelay: maxDelay,
      shouldRetry: customShouldRetry,
    ).execute(operation);
  }
}

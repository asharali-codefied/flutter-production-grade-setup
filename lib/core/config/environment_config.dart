import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Environment {
  dev,
  staging,
  prod,
}

class EnvironmentConfig {
  static Environment _environment = Environment.dev;
  static bool _initialized = false;

  static Environment get environment => _environment;
  static bool get isDev => _environment == Environment.dev;
  static bool get isStaging => _environment == Environment.staging;
  static bool get isProd => _environment == Environment.prod;
  static bool get isDebug => isDev || isStaging;

  /// Initialize environment configuration
  static Future<void> initialize(Environment env) async {
    if (_initialized) return;

    _environment = env;
    
    // Load appropriate .env file
    String envFile;
    switch (env) {
      case Environment.dev:
        envFile = '.env.dev';
        break;
      case Environment.staging:
        envFile = '.env.staging';
        break;
      case Environment.prod:
        envFile = '.env.prod';
        break;
    }

    try {
      await dotenv.load(fileName: envFile);
    } catch (e) {
      // Fallback to default .env if specific env file doesn't exist
      await dotenv.load(fileName: '.env');
    }

    _initialized = true;
  }

  /// Get API base URL for current environment
  static String get apiBaseUrl {
    _checkInitialized();
    return dotenv.env['API_BASE_URL'] ?? _getDefaultApiUrl();
  }

  /// Get API timeout duration
  static Duration get apiTimeout {
    _checkInitialized();
    final timeoutSeconds = int.tryParse(dotenv.env['API_TIMEOUT_SECONDS'] ?? '30');
    return Duration(seconds: timeoutSeconds ?? 30);
  }

  /// Get retry attempts for API calls
  static int get maxRetryAttempts {
    _checkInitialized();
    return int.tryParse(dotenv.env['MAX_RETRY_ATTEMPTS'] ?? '3') ?? 3;
  }

  /// Get Sentry DSN for error reporting
  static String? get sentryDsn {
    _checkInitialized();
    return dotenv.env['SENTRY_DSN'];
  }

  /// Get app name
  static String get appName {
    _checkInitialized();
    return dotenv.env['APP_NAME'] ?? 'RelaxSpa';
  }

  /// Get app version
  static String get appVersion {
    _checkInitialized();
    return dotenv.env['APP_VERSION'] ?? '1.0.0';
  }

  /// Get build number
  static String get buildNumber {
    _checkInitialized();
    return dotenv.env['BUILD_NUMBER'] ?? '1';
  }

  /// Get whether to enable debug logging
  static bool get enableDebugLogging {
    _checkInitialized();
    return dotenv.env['ENABLE_DEBUG_LOGGING'] == 'true' || isDebug;
  }

  /// Get cache TTL in seconds
  static int get cacheTtlSeconds {
    _checkInitialized();
    return int.tryParse(dotenv.env['CACHE_TTL_SECONDS'] ?? '3600') ?? 3600;
  }

  /// Get whether to enable offline mode
  static bool get enableOfflineMode {
    _checkInitialized();
    return dotenv.env['ENABLE_OFFLINE_MODE'] != 'false';
  }

  static void _checkInitialized() {
    if (!_initialized) {
      throw StateError('EnvironmentConfig not initialized. Call initialize() first.');
    }
  }

  static String _getDefaultApiUrl() {
    switch (_environment) {
      case Environment.dev:
        return 'https://api-dev.relaxspa.com';
      case Environment.staging:
        return 'https://api-staging.relaxspa.com';
      case Environment.prod:
        return 'https://api.relaxspa.com';
    }
  }

  /// Get all configuration as a map for debugging
  static Map<String, dynamic> get debugInfo {
    _checkInitialized();
    return {
      'environment': _environment.name,
      'apiBaseUrl': apiBaseUrl,
      'apiTimeout': apiTimeout.inSeconds,
      'maxRetryAttempts': maxRetryAttempts,
      'enableDebugLogging': enableDebugLogging,
      'cacheTtlSeconds': cacheTtlSeconds,
      'enableOfflineMode': enableOfflineMode,
      'appName': appName,
      'appVersion': appVersion,
      'buildNumber': buildNumber,
    };
  }
}

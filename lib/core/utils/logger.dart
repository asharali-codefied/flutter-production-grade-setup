import 'package:flutter/foundation.dart';
import 'package:relaxspa/core/config/environment_config.dart';

class Logger {
  static void debug(String message, [dynamic data]) {
    if (EnvironmentConfig.enableDebugLogging) {
      if (kDebugMode) {
        print('🐛 DEBUG: $message');
        if (data != null) {
          print('   Data: $data');
        }
      }
    }
  }

  static void info(String message, [dynamic data]) {
    if (kDebugMode) {
      print('ℹ️ INFO: $message');
      if (data != null) {
        print('   Data: $data');
      }
    }
  }

  static void warning(String message, [dynamic data]) {
    if (kDebugMode) {
      print('⚠️ WARNING: $message');
      if (data != null) {
        print('   Data: $data');
      }
    }
  }

  static void error(String message, [dynamic data, Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('❌ ERROR: $message');
      if (data != null) {
        print('   Data: $data');
      }
      if (error != null) {
        print('   Error: $error');
      }
      if (stackTrace != null) {
        print('   Stack Trace: $stackTrace');
      }
    }
  }

  static void fatal(String message, [dynamic data, Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('💀 FATAL: $message');
      if (data != null) {
        print('   Data: $data');
      }
      if (error != null) {
        print('   Error: $error');
      }
      if (stackTrace != null) {
        print('   Stack Trace: $stackTrace');
      }
    }
  }

  static void verbose(String message, [dynamic data]) {
    if (EnvironmentConfig.enableDebugLogging && kDebugMode) {
      print('🔍 VERBOSE: $message');
      if (data != null) {
        print('   Data: $data');
      }
    }
  }

  static void wtf(String message, [dynamic data, Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('🤯 WTF: $message');
      if (data != null) {
        print('   Data: $data');
      }
      if (error != null) {
        print('   Error: $error');
      }
      if (stackTrace != null) {
        print('   Stack Trace: $stackTrace');
      }
    }
  }
}

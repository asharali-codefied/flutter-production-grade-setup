import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:relaxspa/core/utils/logger.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _connectivityController = StreamController<bool>.broadcast();
  
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isInitialized = false;

  /// Stream of connectivity status changes
  Stream<bool> get connectivityStream => _connectivityController.stream;

  /// Current connectivity status
  bool _isConnected = true;
  bool get isConnected => _isConnected;

  /// Initialize the connectivity service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Get initial connectivity status
      final result = await _connectivity.checkConnectivity();
      _isConnected = result != ConnectivityResult.none;
      _connectivityController.add(_isConnected);

      // Listen to connectivity changes
      _subscription = _connectivity.onConnectivityChanged.listen((results) {
        final wasConnected = _isConnected;
        _isConnected = results.isNotEmpty && results.first != ConnectivityResult.none;
        
        if (wasConnected != _isConnected) {
          Logger.info(
            'Connectivity changed',
            {
              'wasConnected': wasConnected,
              'isConnected': _isConnected,
              'result': results.isNotEmpty ? results.first.name : 'none',
            },
          );
          
          _connectivityController.add(_isConnected);
        }
      });

      _isInitialized = true;
      Logger.info('ConnectivityService initialized', {'isConnected': _isConnected});
    } catch (e) {
      Logger.error('Failed to initialize ConnectivityService', null, e);
    }
  }

  /// Check current connectivity status
  Future<bool> checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _isConnected = result != ConnectivityResult.none;
      return _isConnected;
    } catch (e) {
      Logger.error('Failed to check connectivity', null, e);
      return false;
    }
  }

  /// Get detailed connectivity info
  Future<Map<String, dynamic>> getConnectivityInfo() async {
    try {
      final results = await _connectivity.checkConnectivity();
      final wifiName = await _getWifiName();
      
      return {
        'isConnected': results.isNotEmpty && results.first != ConnectivityResult.none,
        'connectionType': results.isNotEmpty ? results.first.name : 'none',
        'wifiName': wifiName,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      Logger.error('Failed to get connectivity info', null, e);
      return {
        'isConnected': false,
        'connectionType': 'unknown',
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  /// Get WiFi network name (if connected)
  Future<String?> _getWifiName() async {
    try {
      // Note: This is a simplified implementation
      // In a real app, you might need platform-specific code
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Dispose resources
  void dispose() {
    _subscription?.cancel();
    _connectivityController.close();
    _isInitialized = false;
  }
}

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class InternetService {
  static final StreamController<bool> _controller =
      StreamController<bool>.broadcast();

  static Stream<bool> get internetStatusStream => _controller.stream;

  static final Connectivity _connectivity = Connectivity();
  static StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Start listening
  static void startListening() {
    _subscription ??= _connectivity.onConnectivityChanged.listen((results) {
      final hasInternet = results.any((r) => r != ConnectivityResult.none);
      _controller.add(hasInternet);
    });
  }

  /// Stop listening
  static void stopListening() {
    _subscription?.cancel();
  }

  /// 🔥 Used for Retry button
  static Future<bool> checkConnection() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }
}

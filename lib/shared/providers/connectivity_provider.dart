import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityNotifier extends StateNotifier<bool> {
  StreamSubscription? _subscription;

  ConnectivityNotifier() : super(true) {
    _init();
  }

  Future<void> _init() async {
    // Listen for changes - handle dynamic type
    _subscription = Connectivity().onConnectivityChanged.listen((dynamic result) {
      state = _parseResult(result);
    });
  }

  bool _parseResult(dynamic result) {
    if (result == null) return true;

    if (result is List) {
      if (result.isEmpty) return false;
      return !result.every((r) => r == ConnectivityResult.none);
    } else if (result is ConnectivityResult) {
      return result != ConnectivityResult.none;
    }

    return true;
  }

  Future<bool> checkConnectivity() async {
    try {
      final result = await Connectivity().onConnectivityChanged.first;
      state = _parseResult(result);
    } catch (e) {
      state = true;
    }
    return state;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, bool>((ref) {
  return ConnectivityNotifier();
});

final isConnectedProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider);
});

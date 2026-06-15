import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  final _controller = StreamController<bool>.broadcast();
  
  bool _currentlyOnline = true;
  bool get currentlyOnline => _currentlyOnline;
  
  Stream<bool> get isOnline => _controller.stream;

  StreamSubscription? _sub;

  Future<void> init() async {
    final List<ConnectivityResult> results = await _connectivity.checkConnectivity();
    _updateState(results);

    _sub = _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _updateState(results);
    });
  }

  void _updateState(List<ConnectivityResult> results) {
    bool online = !results.contains(ConnectivityResult.none) && results.isNotEmpty;
    if (online != _currentlyOnline) {
      _currentlyOnline = online;
      _controller.add(online);
    }
  }

  void dispose() {
    _sub?.cancel();
    _controller.close();
  }
}

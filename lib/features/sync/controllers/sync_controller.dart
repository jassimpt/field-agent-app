import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/sync_service.dart';
import '../states/sync_status.dart';

class SyncController extends ChangeNotifier {
  SyncController(this._service) {
    for (final key in _service.pendingKeys) {
      _queue[key] = SyncStatus.pending;
    }
    _lifecycle = AppLifecycleListener(onResume: retry);
  }

  final SyncService _service;
  final _queue = <int, SyncStatus>{};
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _running = false;
  bool _disposed = false;
  int _delay = 5;

  SyncStatus statusFor(int key) => _queue[key] ?? SyncStatus.synced;
  bool get running => _running;
  int get remaining => _queue.length;

  void enqueue(int key) {
    _queue[key] = SyncStatus.pending;
    notifyListeners();
    retry();
  }

  Future<void> retry() async {
    if (_disposed || _running || _queue.isEmpty) return;
    _timer?.cancel();
    _running = true;
    final batch = _queue.keys.toList();
    for (final key in batch) {
      _queue[key] = SyncStatus.syncing;
      notifyListeners();
      try {
        await _service.sync(key);
        _queue.remove(key);
      } catch (_) {
        _queue[key] = SyncStatus.retrying;
      }
      if (_disposed) return;
    }
    _running = false;
    notifyListeners();

    if (_queue.isEmpty) {
      _delay = 5;
    } else if (_queue.containsValue(SyncStatus.pending)) {
      await retry();
    } else {
      _timer = Timer(Duration(seconds: _delay), retry);
      _delay = (_delay * 2).clamp(5, 60);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }
}

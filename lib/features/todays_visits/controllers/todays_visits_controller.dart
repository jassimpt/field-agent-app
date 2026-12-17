import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/todays_visits_service.dart';
import '../states/todays_visits_state.dart';

class TodaysVisitsController extends ChangeNotifier {
  TodaysVisitsController(this._service, {required this.openForm}) {
    _lifecycle = AppLifecycleListener(onResume: refresh);
    _load();
  }

  final TodaysVisitsService _service;
  final Future<void> Function() openForm;
  late final AppLifecycleListener _lifecycle;
  Timer? _midnight;
  late TodaysVisitsState _state;
  TodaysVisitsState get state => _state;

  void _load() {
    final now = DateTime.now();
    _state = TodaysVisitsState(now, _service.forDay(now));
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight?.cancel();
    _midnight = Timer(tomorrow.difference(now), refresh);
  }

  void refresh() {
    _load();
    notifyListeners();
  }

  Future<void> logVisit() async {
    await openForm();
    if (_midnight != null) refresh();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _midnight = null;
    _lifecycle.dispose();
    super.dispose();
  }
}

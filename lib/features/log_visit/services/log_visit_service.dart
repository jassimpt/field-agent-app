import 'package:hive_flutter/hive_flutter.dart';

import '../models/visit.dart';

class LogVisitService {
  LogVisitService(this._visits);

  final Box<String> _visits;

  Visit? get latest =>
      _visits.isEmpty ? null : Visit.decode(_visits.getAt(_visits.length - 1)!);

  Future<void> save(Visit visit) async {
    await _visits.add(visit.encode());
  }
}

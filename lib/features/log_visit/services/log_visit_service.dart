import 'package:hive_flutter/hive_flutter.dart';

import '../models/visit.dart';

class LogVisitService {
  LogVisitService(this._visits);

  final Box<String> _visits;

  Future<void> save(Visit visit) async {
    await _visits.add(visit.encode());
  }
}

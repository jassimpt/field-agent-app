import 'package:hive_flutter/hive_flutter.dart';

import '../../log_visit/models/visit.dart';

class TodaysVisitsService {
  TodaysVisitsService(this._box);

  final Box<String> _box;

  List<Visit> forDay(DateTime day) {
    final visits = _box.keys
        .cast<int>()
        .map((key) => Visit.decode(_box.get(key)!, key: key))
        .where((visit) {
          final time = visit.visitedAt;
          return time.year == day.year &&
              time.month == day.month &&
              time.day == day.day;
        })
        .toList();
    visits.sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
    return visits;
  }
}

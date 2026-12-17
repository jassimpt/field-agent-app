import '../../log_visit/models/visit.dart';

class TodaysVisitsState {
  TodaysVisitsState(this.date, List<Visit> visits)
    : visits = List.unmodifiable(visits);

  final DateTime date;
  final List<Visit> visits;
}

import 'package:flutter/widgets.dart';

import '../models/visit.dart';
import '../services/log_visit_service.dart';
import '../states/save_status.dart';

class LogVisitController extends ChangeNotifier {
  LogVisitController(this._service) : _latest = _service.latest;

  final LogVisitService _service;
  final shop = TextEditingController();
  final note = TextEditingController();
  Visit? _latest;
  VisitOutcome? _outcome;
  SaveStatus _status = SaveStatus.idle;
  bool _submitted = false;
  bool _disposed = false;

  Visit? get latest => _latest;
  VisitOutcome? get outcome => _outcome;
  bool get saving => _status == SaveStatus.saving;
  bool get failed => _status == SaveStatus.failed;
  bool get missingShop => _submitted && shop.text.trim().isEmpty;
  bool get missingOutcome => _submitted && _outcome == null;

  void shopChanged(String value) {
    if (_submitted) notifyListeners();
  }

  void selectOutcome(VisitOutcome? value) {
    _outcome = value;
    notifyListeners();
  }

  Future<void> save() async {
    if (saving) return;
    _submitted = true;
    if (missingShop || missingOutcome) {
      notifyListeners();
      return;
    }

    final visit = Visit(
      shop: shop.text.trim(),
      outcome: _outcome!,
      note: note.text.trim(),
      visitedAt: DateTime.now(),
    );
    _status = SaveStatus.saving;
    notifyListeners();
    try {
      await _service.save(visit);
    } catch (_) {
      _status = SaveStatus.failed;
      if (!_disposed) notifyListeners();
      return;
    }
    if (_disposed) return;
    _latest = visit;
    _submitted = false;
    _outcome = null;
    shop.clear();
    note.clear();
    _status = SaveStatus.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    shop.dispose();
    note.dispose();
    super.dispose();
  }
}

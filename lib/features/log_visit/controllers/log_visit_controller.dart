import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_text.dart';

import '../models/visit.dart';
import '../services/log_visit_service.dart';
import '../states/save_status.dart';

class LogVisitController extends ChangeNotifier {
  LogVisitController(this._service, {this.onSaved});

  final LogVisitService _service;
  final shop = TextEditingController();
  final note = TextEditingController();
  final ValueChanged<int>? onSaved;
  VisitOutcome? _outcome;
  SaveStatus _status = SaveStatus.idle;
  Uint8List? _photo;
  String? _photoError;
  bool _picking = false;
  bool _submitted = false;
  bool _disposed = false;

  VisitOutcome? get outcome => _outcome;
  bool get saving => _status == SaveStatus.saving;
  bool get failed => _status == SaveStatus.failed;
  bool get missingShop => _submitted && shop.text.trim().isEmpty;
  bool get missingOutcome => _submitted && _outcome == null;

  Uint8List? get photo => _photo;
  bool get picking => _picking;
  bool get busy => saving || picking;
  String? get photoError =>
      _photoError ??
      (_submitted && _photo == null ? AppText.missingPhoto : null);

  Future<void> takePhoto() => _pick(ImageSource.camera);
  Future<void> choosePhoto() => _pick(ImageSource.gallery);

  Future<void> _pick(ImageSource source) async {
    if (busy) return;
    _picking = true;
    _photoError = null;
    notifyListeners();
    try {
      final selected = await _service.photos.pick(source);
      if (selected != null) _photo = selected;
    } on PlatformException catch (error) {
      _photoError = switch (error.code) {
        'camera_access_denied' ||
        'camera_access_restricted' ||
        'photo_access_denied' ||
        'photo_access_restricted' => AppText.denied,
        'invalid_source' when source == ImageSource.camera => AppText.noCamera,
        'no_available_camera' || 'camera_unavailable' => AppText.noCamera,
        _ => AppText.photoFailed,
      };
    } catch (_) {
      _photoError = AppText.photoFailed;
    } finally {
      _picking = false;
      if (!_disposed) notifyListeners();
    }
  }

  void removePhoto() {
    if (busy) return;
    _photo = null;
    _photoError = null;
    notifyListeners();
  }

  void shopChanged(String value) {
    if (_submitted) notifyListeners();
  }

  void selectOutcome(VisitOutcome? value) {
    _outcome = value;
    notifyListeners();
  }

  Future<void> save() async {
    if (busy) return;
    _submitted = true;
    final photo = _photo;
    if (missingShop || missingOutcome || photo == null) {
      notifyListeners();
      return;
    }

    final now = DateTime.now();
    final visit = Visit(
      photoName: 'shop_${now.microsecondsSinceEpoch}',
      shop: shop.text.trim(),
      outcome: _outcome!,
      note: note.text.trim(),
      visitedAt: now,
    );
    _status = SaveStatus.saving;
    notifyListeners();
    final int key;
    try {
      key = await _service.save(visit, photo);
    } catch (_) {
      _status = SaveStatus.failed;
      if (!_disposed) notifyListeners();
      return;
    }
    if (_disposed) return;
    _photo = null;
    _photoError = null;
    _submitted = false;
    _outcome = null;
    shop.clear();
    note.clear();
    _status = SaveStatus.idle;
    notifyListeners();
    onSaved?.call(key);
  }

  @override
  void dispose() {
    _disposed = true;
    shop.dispose();
    note.dispose();
    super.dispose();
  }
}

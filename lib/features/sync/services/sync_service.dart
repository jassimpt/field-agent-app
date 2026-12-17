import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/network/visit_api.dart';
import '../../log_visit/services/shop_photo_service.dart';

class SyncService {
  SyncService(this._visits, this._photos, this._api);

  final Box<String> _visits;
  final ShopPhotoService _photos;
  final VisitApi _api;

  Map<String, dynamic> _read(int key) => jsonDecode(_visits.get(key)!);

  Iterable<int> get pendingKeys =>
      _visits.keys.cast<int>().where((key) => _read(key)['synced'] != true);

  Future<void> sync(int key) async {
    final record = _read(key);
    if (record['synced'] == true) return;
    final time = DateTime.parse(record['visitedAt']);
    final id = '${time.microsecondsSinceEpoch}-$key';
    final payload = Map<String, dynamic>.of(record);
    if (record['photoName'] case final String name) {
      final bytes = await _photos.file(name).readAsBytes();
      if (bytes.isEmpty) throw const FormatException('Empty visit photo');
      payload['photo'] = base64Encode(bytes);
    }
    await _api.upload(id, payload);
    record['synced'] = true;
    await _visits.put(key, jsonEncode(record));
  }
}

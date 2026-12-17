import 'dart:typed_data';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/visit.dart';
import 'shop_photo_service.dart';

class LogVisitService {
  LogVisitService(this._visits, this.photos);

  final Box<String> _visits;
  final ShopPhotoService photos;

  Future<int> save(Visit visit, Uint8List photo) async {
    final file = await photos.create(visit.photoName!);
    try {
      await file.writeAsBytes(photo, flush: true);
      return await _visits.add(visit.encode());
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'core/storage/visit_storage.dart';
import 'features/log_visit/services/shop_photo_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final visits = await VisitStorage.open();
  final root = await getApplicationSupportDirectory();
  final photos = ShopPhotoService(Directory('${root.path}/shop_photos'));
  runApp(FieldAgentApp(visits: visits, photos: photos));
}

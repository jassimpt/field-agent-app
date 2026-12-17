import 'package:hive_flutter/hive_flutter.dart';

abstract final class VisitStorage {
  static Future<Box<String>> open() async {
    await Hive.initFlutter();
    return Hive.openBox<String>('visits');
  }
}

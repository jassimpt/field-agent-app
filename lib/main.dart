import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/storage/visit_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final visits = await VisitStorage.open();
  runApp(FieldAgentApp(visits: visits));
}

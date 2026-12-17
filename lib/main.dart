import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/storage/visit_storage.dart';
import 'features/log_visit/services/log_visit_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final visits = await VisitStorage.open();
  runApp(FieldAgentApp(service: LogVisitService(visits)));
}

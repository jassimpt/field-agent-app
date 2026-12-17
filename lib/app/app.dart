import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_text.dart';
import '../core/theme/app_theme.dart';
import '../features/log_visit/controllers/log_visit_controller.dart';
import '../features/log_visit/screens/log_visit_screen.dart';
import '../features/log_visit/services/log_visit_service.dart';

class FieldAgentApp extends StatelessWidget {
  const FieldAgentApp({super.key, required this.service});

  final LogVisitService service;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LogVisitController(service),
      child: MaterialApp(
        title: AppText.title,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const LogVisitScreen(),
      ),
    );
  }
}

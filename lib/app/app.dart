import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import '../core/config/api_config.dart';
import '../core/constants/app_text.dart';
import '../core/network/visit_api.dart';
import '../core/theme/app_theme.dart';
import '../features/log_visit/controllers/log_visit_controller.dart';
import '../features/log_visit/screens/log_visit_screen.dart';
import '../features/log_visit/services/log_visit_service.dart';
import '../features/log_visit/services/shop_photo_service.dart';
import '../features/sync/controllers/sync_controller.dart';
import '../features/sync/services/sync_service.dart';
import '../features/todays_visits/controllers/todays_visits_controller.dart';
import '../features/todays_visits/screens/todays_visits_screen.dart';
import '../features/todays_visits/services/todays_visits_service.dart';

class FieldAgentApp extends StatelessWidget {
  const FieldAgentApp({
    super.key,
    required this.visits,
    required this.photos,
    this.api,
  });

  final VisitApi? api;

  final Box<String> visits;
  final ShopPhotoService photos;
  static const _logVisit = '/log-visit';

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: photos),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => SyncController(
            SyncService(visits, photos, api ?? VisitApi(ApiConfig.visits)),
          )..retry(),
        ),
      ],
      child: MaterialApp(
        title: AppText.title,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: ChangeNotifierProvider(
          create: (context) => TodaysVisitsController(
            TodaysVisitsService(visits),
            openForm: () => Navigator.pushNamed<void>(context, _logVisit),
          ),
          child: const TodaysVisitsScreen(),
        ),
        routes: {
          _logVisit: (context) => ChangeNotifierProvider(
            create: (_) => LogVisitController(
              LogVisitService(visits, photos),
              onSaved: (key) {
                context.read<SyncController>().enqueue(key);
                Navigator.pop(context);
              },
            ),
            child: const LogVisitScreen(),
          ),
        },
      ),
    );
  }
}

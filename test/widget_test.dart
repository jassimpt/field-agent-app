import 'dart:io';

import 'package:field_agent_logger/app/app.dart';
import 'package:field_agent_logger/core/constants/app_text.dart';
import 'package:field_agent_logger/features/log_visit/controllers/log_visit_controller.dart';
import 'package:field_agent_logger/features/log_visit/models/visit.dart';
import 'package:field_agent_logger/features/log_visit/services/log_visit_service.dart';
import 'package:field_agent_logger/features/todays_visits/services/todays_visits_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  late Directory directory;
  late Box<String> box;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('visits');
    Hive.init(directory.path);
    box = await Hive.openBox<String>('visits');
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test(
    'keeps both visits after reopening and ignores a duplicate tap',
    () async {
      final controller = LogVisitController(LogVisitService(box));
      addTearDown(controller.dispose);
      controller.shop.text = ' Market ';
      controller.note.text = 'Call Friday';
      controller.selectOutcome(VisitOutcome.followUp);
      await Future.wait([controller.save(), controller.save()]);
      expect(controller.shop.text, isEmpty);
      expect(controller.note.text, isEmpty);
      expect(controller.outcome, isNull);
      controller.shop.text = 'Bakery';
      controller.selectOutcome(VisitOutcome.closed);
      await controller.save();
      await box.close();
      box = await Hive.openBox<String>('visits');
      expect(box.length, 2);
      final first = Visit.decode(box.getAt(0)!);
      expect(first.shop, 'Market');
      expect(first.note, 'Call Friday');
      expect(first.outcome, VisitOutcome.followUp);
      expect(Visit.decode(box.getAt(1)!).shop, 'Bakery');
    },
  );

  test('failed write preserves the draft', () async {
    final controller = LogVisitController(LogVisitService(box));
    addTearDown(controller.dispose);
    controller.shop.text = 'Market';
    controller.note.text = 'Call Friday';
    controller.selectOutcome(VisitOutcome.followUp);
    await box.close();
    await controller.save();
    expect(controller.failed, isTrue);
    expect(controller.shop.text, 'Market');
    expect(controller.note.text, 'Call Friday');
    expect(controller.outcome, VisitOutcome.followUp);
  });

  testWidgets('requires shop and outcome before saving', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(FieldAgentApp(visits: box));
    await tester.tap(find.text(AppText.logVisit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '  ');
    await tester.tap(find.text(AppText.save));
    await tester.pumpAndSettle();
    expect(find.text(AppText.missingShop), findsOneWidget);
    expect(find.text(AppText.missingOutcome), findsOneWidget);
    expect(box.isEmpty, isTrue);
    await tester.enterText(find.byType(TextField).first, 'Market');
    await tester.tap(find.text(AppText.closed));
    await tester.pumpAndSettle();
    expect(find.text(AppText.missingShop), findsNothing);
    expect(find.text(AppText.missingOutcome), findsNothing);
  });
  test(
    'filters by local calendar day and sorts newest first after reopening',
    () async {
      final day = DateTime(2026, 12, 17);
      final service = LogVisitService(box);
      for (final minute in [-1, 1439, 1440, 0, 720]) {
        await service.save(
          Visit(
            shop: 'Shop $minute',
            outcome: VisitOutcome.order,
            note: '',
            visitedAt: day.add(Duration(minutes: minute)),
          ),
        );
      }
      await box.close();
      box = await Hive.openBox<String>('visits');
      final visits = TodaysVisitsService(box).forDay(day);
      expect(visits.map((visit) => visit.shop), [
        'Shop 1439',
        'Shop 720',
        'Shop 0',
      ]);
      expect(box.length, 5);
    },
  );

  testWidgets(
    'cancel leaves the list empty and saving returns to the visit list',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(FieldAgentApp(visits: box));
      expect(find.text(AppText.emptyTitle), findsOneWidget);
      await tester.tap(find.text(AppText.logVisit));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Cancelled');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(box.isEmpty, isTrue);
      await tester.tap(find.text(AppText.logVisit));
      await tester.pumpAndSettle();
      expect(find.text('Cancelled'), findsNothing);
      await tester.enterText(find.byType(TextField).first, 'Corner shop');
      await tester.tap(find.text(AppText.order));
      await tester.enterText(find.byType(TextField).last, 'Deliver Friday');
      await tester.ensureVisible(find.text(AppText.save));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(AppText.save));
        await box.flush();
      });
      await tester.pumpAndSettle();
      expect(find.text(AppText.today), findsOneWidget);
      expect(find.text(AppText.count(1)), findsOneWidget);
      expect(find.text('Corner shop'), findsOneWidget);
      expect(find.text('Deliver Friday'), findsOneWidget);
      expect(find.text(AppText.order), findsOneWidget);
      expect(find.text(AppText.localOnly), findsOneWidget);
    },
  );
}

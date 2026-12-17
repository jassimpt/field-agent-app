import 'dart:io';

import 'package:field_agent_logger/app/app.dart';
import 'package:field_agent_logger/core/constants/app_text.dart';
import 'package:field_agent_logger/features/log_visit/controllers/log_visit_controller.dart';
import 'package:field_agent_logger/features/log_visit/models/visit.dart';
import 'package:field_agent_logger/features/log_visit/services/log_visit_service.dart';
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
      expect(LogVisitService(box).latest!.shop, 'Bakery');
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
    await tester.pumpWidget(FieldAgentApp(service: LogVisitService(box)));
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
}

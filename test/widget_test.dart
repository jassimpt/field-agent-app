import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:field_agent_logger/app/app.dart';
import 'package:field_agent_logger/core/constants/app_text.dart';
import 'package:field_agent_logger/core/network/visit_api.dart';
import 'package:field_agent_logger/core/widgets/shop_photo.dart';
import 'package:field_agent_logger/features/log_visit/controllers/log_visit_controller.dart';
import 'package:field_agent_logger/features/log_visit/models/visit.dart';
import 'package:field_agent_logger/features/log_visit/services/log_visit_service.dart';
import 'package:field_agent_logger/features/todays_visits/services/todays_visits_service.dart';
import 'package:field_agent_logger/features/log_visit/services/shop_photo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

class OfflineApi extends VisitApi {
  OfflineApi() : super(Uri());
  late final attempted = Completer<void>();

  @override
  Future<void> upload(String id, Map<String, dynamic> payload) async {
    if (!attempted.isCompleted) attempted.complete();
    throw const SocketException('Offline');
  }
}

class TestPhotos extends ShopPhotoService {
  TestPhotos(super.directory, this.selection);

  Uint8List? selection;
  bool denied = false;

  @override
  Future<Uint8List?> pick(ImageSource source) async {
    if (denied) throw PlatformException(code: 'camera_access_denied');
    return selection;
  }
}

void main() {
  late TestPhotos photos;
  late Uint8List bytes;
  late Directory directory;
  late Box<String> box;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('visits');
    bytes = await File(
      'android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
    ).readAsBytes();
    photos = TestPhotos(Directory('${directory.path}/photos'), bytes);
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
      final controller = LogVisitController(LogVisitService(box, photos));
      addTearDown(controller.dispose);
      controller.shop.text = ' Market ';
      controller.note.text = 'Call Friday';
      controller.selectOutcome(VisitOutcome.followUp);
      photos.selection = await File(
        'android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
      ).readAsBytes();
      await controller.takePhoto();
      photos.selection = bytes;
      await controller.choosePhoto();
      await Future.wait([controller.save(), controller.save()]);
      expect(controller.shop.text, isEmpty);
      expect(controller.note.text, isEmpty);
      expect(controller.outcome, isNull);
      expect(controller.photo, isNull);
      await controller.choosePhoto();
      controller.shop.text = 'Bakery';
      controller.selectOutcome(VisitOutcome.closed);
      await controller.save();
      await box.close();
      box = await Hive.openBox<String>('visits');
      expect(box.length, 2);
      final first = Visit.decode(box.getAt(0)!);
      expect(await photos.file(first.photoName!).readAsBytes(), bytes);
      expect(first.photoName, isNot(Visit.decode(box.getAt(1)!).photoName));
      expect(first.shop, 'Market');
      expect(first.note, 'Call Friday');
      expect(first.outcome, VisitOutcome.followUp);
      expect(Visit.decode(box.getAt(1)!).shop, 'Bakery');
    },
  );

  test('failed write preserves the draft', () async {
    final controller = LogVisitController(LogVisitService(box, photos));
    addTearDown(controller.dispose);
    controller.shop.text = 'Market';
    controller.note.text = 'Call Friday';
    controller.selectOutcome(VisitOutcome.followUp);
    await controller.takePhoto();
    await box.close();
    await controller.save();
    expect(controller.photo, bytes);
    expect(await Directory('${directory.path}/photos').list().isEmpty, isTrue);
    expect(controller.failed, isTrue);
    expect(controller.shop.text, 'Market');
    expect(controller.note.text, 'Call Friday');
    expect(controller.outcome, VisitOutcome.followUp);
  });

  testWidgets('requires shop and outcome before saving', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      FieldAgentApp(visits: box, photos: photos, api: OfflineApi()),
    );
    await tester.tap(find.text(AppText.logVisit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '  ');
    await tester.ensureVisible(find.text(AppText.save));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppText.save));
    await tester.pumpAndSettle();
    expect(find.text(AppText.missingPhoto), findsOneWidget);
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

      for (final minute in [-1, 1439, 1440, 0, 720]) {
        await box.add(
          Visit(
            shop: 'Shop $minute',
            outcome: VisitOutcome.order,
            note: '',
            visitedAt: day.add(Duration(minutes: minute)),
          ).encode(),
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
      expect(visits.first.photoName, isNull);
      expect(box.length, 5);
    },
  );

  testWidgets(
    'cancel leaves the list empty and saving returns to the visit list',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = OfflineApi();
      await tester.pumpWidget(
        FieldAgentApp(visits: box, photos: photos, api: api),
      );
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
      await tester.ensureVisible(find.text(AppText.gallery));
      await tester.tap(find.text(AppText.gallery));
      await tester.pumpAndSettle();
      expect(find.byTooltip(AppText.remove), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(AppText.save));
        await api.attempted.future.timeout(const Duration(seconds: 3));
        await box.flush();
      });
      await tester.pumpAndSettle();
      expect(find.text(AppText.today), findsOneWidget);
      expect(find.text(AppText.count(1)), findsOneWidget);
      expect(find.text('Corner shop'), findsOneWidget);
      expect(find.text('Deliver Friday'), findsOneWidget);
      expect(find.text(AppText.order), findsOneWidget);
      expect(find.text(AppText.retrying), findsOneWidget);
      expect(find.byType(ShopPhoto), findsOneWidget);
      expect(find.text(AppText.retry), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'photo is required and cancellation or denial keeps the selection',
    () async {
      final controller = LogVisitController(LogVisitService(box, photos));
      addTearDown(controller.dispose);
      controller.shop.text = 'Bakery';
      controller.selectOutcome(VisitOutcome.order);
      await controller.save();
      expect(box.isEmpty, isTrue);
      expect(controller.photoError, AppText.missingPhoto);
      await controller.choosePhoto();
      photos.selection = null;
      await controller.takePhoto();
      expect(controller.photo, bytes);
      photos.denied = true;
      await controller.takePhoto();
      expect(controller.photo, bytes);
      expect(controller.photoError, AppText.denied);
      controller.removePhoto();
      expect(controller.photo, isNull);
    },
  );
}

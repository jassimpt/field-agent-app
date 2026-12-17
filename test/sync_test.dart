import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:field_agent_logger/core/network/visit_api.dart';
import 'package:field_agent_logger/features/log_visit/models/visit.dart';
import 'package:field_agent_logger/features/log_visit/services/shop_photo_service.dart';
import 'package:field_agent_logger/features/sync/controllers/sync_controller.dart';
import 'package:field_agent_logger/features/sync/services/sync_service.dart';
import 'package:field_agent_logger/features/sync/states/sync_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

class RecordingApi extends VisitApi {
  RecordingApi() : super(Uri());

  bool offline = false;
  final ids = <String>[];
  final payloads = <Map<String, dynamic>>[];

  @override
  Future<void> upload(String id, Map<String, dynamic> payload) async {
    ids.add(id);
    payloads.add(payload);
    if (offline) throw const SocketException('No connection');
  }
}

class DelayedService implements SyncService {
  final attempts = <int>[];
  final first = Completer<void>();
  bool offline = false;

  @override
  Iterable<int> get pendingKeys => [0];

  @override
  Future<void> sync(int key) async {
    attempts.add(key);
    if (offline) throw const SocketException('Offline');
    if (key == 0) await first.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('retries at 5, 10, 20, 40 and capped 60 seconds, then stops', (
    tester,
  ) async {
    final service = DelayedService()..offline = true;
    final controller = SyncController(service);
    addTearDown(controller.dispose);
    await controller.retry();
    expect(controller.statusFor(0), SyncStatus.retrying);
    for (final delay in [5, 10, 20, 40, 60, 60]) {
      final count = service.attempts.length;
      await tester.pump(Duration(seconds: delay - 1));
      expect(service.attempts.length, count);
      await tester.pump(const Duration(seconds: 1));
      expect(service.attempts.length, count + 1);
    }
    service.offline = false;
    service.first.complete();
    await tester.pump(const Duration(seconds: 60));
    expect(controller.statusFor(0), SyncStatus.synced);
    final count = service.attempts.length;
    await tester.pump(const Duration(minutes: 3));
    expect(service.attempts.length, count);
  });

  test(
    'overlapping retries share one upload and new visits are drained',
    () async {
      final service = DelayedService();
      final controller = SyncController(service);
      addTearDown(controller.dispose);
      final running = controller.retry();
      expect(controller.statusFor(0), SyncStatus.syncing);
      controller.enqueue(1);
      await controller.retry();
      expect(service.attempts, [0]);
      expect(controller.statusFor(1), SyncStatus.pending);
      service.first.complete();
      await running;
      expect(service.attempts, [0, 1]);
      expect(controller.remaining, 0);
    },
  );

  group('Hive queue', () {
    late Directory temp;
    late Box<String> box;
    late ShopPhotoService photos;
    late RecordingApi api;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('sync');
      Hive.init(temp.path);
      box = await Hive.openBox<String>('visits');
      photos = ShopPhotoService(temp);
      api = RecordingApi();
    });

    tearDown(() async {
      await Hive.close();
      await temp.delete(recursive: true);
    });

    Future<int> addVisit({String? photo}) => box.add(
      Visit(
        shop: 'Market',
        outcome: VisitOutcome.order,
        note: 'Tomorrow',
        visitedAt: DateTime.utc(2020),
        photoName: photo,
      ).encode(),
    );

    test(
      'offline visits from earlier days survive restart with photo and stable ID',
      () async {
        await photos.file('shop').writeAsBytes([1, 2, 3]);
        final key = await addVisit(photo: 'shop');
        api.offline = true;
        final first = SyncController(SyncService(box, photos, api));
        await first.retry();
        expect(first.statusFor(key), SyncStatus.retrying);
        first.dispose();
        await box.close();
        box = await Hive.openBox<String>('visits');
        api.offline = false;
        final next = SyncController(SyncService(box, photos, api));
        addTearDown(next.dispose);
        expect(next.remaining, 1);
        await next.retry();
        expect(next.statusFor(key), SyncStatus.synced);
        expect(api.ids.first, api.ids.last);
        expect(base64Decode(api.payloads.last['photo']), [1, 2, 3]);
        expect(api.payloads.last['note'], 'Tomorrow');
        await box.close();
        box = await Hive.openBox<String>('visits');
        expect(SyncService(box, photos, api).pendingKeys, isEmpty);
        expect(box.length, 1);
        expect(await photos.file('shop').readAsBytes(), [1, 2, 3]);
      },
    );

    test(
      'a missing photo stays pending while a legacy visit syncs once',
      () async {
        final failed = await addVisit(photo: 'missing');
        final legacy = await addVisit();
        final controller = SyncController(SyncService(box, photos, api));
        addTearDown(controller.dispose);
        await controller.retry();
        expect(controller.statusFor(failed), SyncStatus.retrying);
        expect(controller.statusFor(legacy), SyncStatus.synced);
        expect(api.payloads.single.containsKey('photo'), isFalse);
        await photos.file('missing').writeAsBytes([5]);
        await controller.retry();
        expect(controller.remaining, 0);
        expect(api.ids.toSet().length, 2);
        expect(api.payloads.length, 2);
      },
    );
  });
}

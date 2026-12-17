import 'dart:convert';
import 'dart:io';

import 'package:field_agent_logger/core/network/visit_api.dart';
import 'package:field_agent_logger/features/log_visit/models/visit.dart';
import 'package:field_agent_logger/features/log_visit/services/shop_photo_service.dart';
import 'package:field_agent_logger/features/sync/services/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../tool/services/visit_handler.dart';

class LostAcknowledgementApi extends VisitApi {
  LostAcknowledgementApi(super.endpoint);

  @override
  Future<void> upload(String id, Map<String, dynamic> payload) async {
    await super.upload(id, payload);
    throw const SocketException('Connection lost before acknowledgement');
  }
}

void main() {
  late HttpServer server;
  late VisitApi api;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    api = VisitApi(Uri.parse('http://127.0.0.1:${server.port}/visits'));
  });

  tearDown(() async {
    await server.close(force: true);
  });

  test(
    'repeating an upload stores one visit and preserves its photo',
    () async {
      final directory = await Directory.systemTemp.createTemp('mock');
      addTearDown(() => directory.delete(recursive: true));
      server.listen(VisitHandler(directory).handle);
      final payload = {
        'shop': 'Bakery',
        'outcome': 'order',
        'visitedAt': '2026-12-17T00:00:00Z',
        'photoName': 'shop',
        'photo': base64Encode([1, 2, 3]),
      };
      await api.upload('123-0', payload);
      await api.upload('123-0', payload);
      expect(await directory.list().length, 1);
      final saved = await File('${directory.path}/123-0.json').readAsString();
      expect(jsonDecode(saved), payload);
    },
  );

  test(
    'rejects a server failure or an acknowledgement for another visit',
    () async {
      server.listen((request) async {
        await request.drain<void>();
        request.response.statusCode = request.uri.path.endsWith('-0')
            ? 503
            : 200;
        request.response.write('{"id":"123-0"}');
        await request.response.close();
      });
      for (final id in ['123-0', '123-1']) {
        await expectLater(api.upload(id, {}), throwsA(isA<HttpException>()));
      }
    },
  );

  test(
    'retry after lost acknowledgement and restart leaves one server copy',
    () async {
      final temp = await Directory.systemTemp.createTemp('recovery');
      addTearDown(() async {
        await Hive.close();
        await temp.delete(recursive: true);
      });
      final remote = Directory('${temp.path}/remote');
      server.listen(VisitHandler(remote).handle);
      Hive.init(temp.path);
      final photos = ShopPhotoService(temp);
      await photos.file('shop').writeAsBytes([1, 2, 3]);
      final visits = await Hive.openBox<String>('visits');
      final key = await visits.add(
        Visit(
          shop: 'Corner shop',
          outcome: VisitOutcome.closed,
          note: '',
          visitedAt: DateTime.now(),
          photoName: 'shop',
        ).encode(),
      );
      final interrupted = SyncService(
        visits,
        photos,
        LostAcknowledgementApi(api.endpoint),
      );
      await expectLater(interrupted.sync(key), throwsA(isA<SocketException>()));
      expect(interrupted.pendingKeys, [key]);
      expect(await remote.list().length, 1);
      await visits.close();

      final reopened = await Hive.openBox<String>('visits');
      final recovered = SyncService(reopened, photos, api);
      await recovered.sync(key);
      expect(recovered.pendingKeys, isEmpty);
      expect(await remote.list().length, 1);
      expect(Visit.decode(reopened.get(key)!).shop, 'Corner shop');
      final record = await (await remote.list().single as File).readAsString();
      expect(jsonDecode(record)['photo'], base64Encode([1, 2, 3]));
    },
  );
}

import 'dart:io';

import 'services/visit_handler.dart';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8787);
  final handler = VisitHandler(Directory('.mock_api'));
  stdout.writeln('Listening on http://127.0.0.1:8787/visits');
  server.listen(handler.handle);
}

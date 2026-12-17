import 'dart:convert';
import 'dart:io';

import '../config/api_config.dart';

class VisitApi {
  VisitApi(this.endpoint);

  final Uri endpoint;

  Future<void> upload(String id, Map<String, dynamic> payload) async {
    final client = HttpClient()..connectionTimeout = ApiConfig.timeout;
    try {
      await _send(client, id, payload).timeout(ApiConfig.timeout);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _send(
    HttpClient client,
    String id,
    Map<String, dynamic> payload,
  ) async {
    final request = await client.putUrl(
      endpoint.replace(path: '${endpoint.path}/$id'),
    );
    request.followRedirects = false;
    request.headers.contentType = ContentType.json;
    request.add(utf8.encode(jsonEncode(payload)));
    final response = await request.close();
    final body = await utf8.decoder.bind(response).join();
    if (response.statusCode != HttpStatus.ok || jsonDecode(body)['id'] != id) {
      throw const HttpException('Visit upload was not acknowledged');
    }
  }
}

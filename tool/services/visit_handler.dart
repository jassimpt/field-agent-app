import 'dart:convert';
import 'dart:io';

class VisitHandler {
  VisitHandler(this.directory);

  final Directory directory;

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    try {
      final path = request.uri.pathSegments;
      if (request.method != 'PUT' ||
          path.length != 2 ||
          path.first != 'visits' ||
          !RegExp(r'^\d+-\d+$').hasMatch(path.last)) {
        response.statusCode = HttpStatus.notFound;
        return;
      }
      final id = path.last;
      final body = await utf8.decoder.bind(request).join();
      final data = jsonDecode(body) as Map<String, dynamic>;
      if (data['shop'] is! String ||
          data['outcome'] is! String ||
          data['visitedAt'] is! String ||
          (data['photoName'] != null && base64Decode(data['photo']).isEmpty)) {
        response.statusCode = HttpStatus.badRequest;
        return;
      }
      await directory.create(recursive: true);
      final file = File('${directory.path}/$id.json');
      if (await file.exists()) {
        if (await file.readAsString() != body) {
          response.statusCode = HttpStatus.conflict;
          return;
        }
      } else {
        final temp = File('${file.path}.tmp');
        await temp.writeAsString(body, flush: true);
        await temp.rename(file.path);
      }
      response.headers.contentType = ContentType.json;
      response.write(jsonEncode({'id': id}));
    } on FileSystemException {
      response.statusCode = HttpStatus.internalServerError;
    } catch (_) {
      response.statusCode = HttpStatus.badRequest;
    } finally {
      await response.close();
    }
  }
}

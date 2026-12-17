import 'dart:io';

abstract final class ApiConfig {
  static const timeout = Duration(seconds: 15);
  static const _host = String.fromEnvironment('VISIT_API');
  static Uri get visits {
    final host = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
    return Uri.parse(_host.isEmpty ? 'http://$host:8787/visits' : _host);
  }
}

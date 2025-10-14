import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String _host = '143.198.118.203:8100';
  static const String _user = 'test';
  static const String _pass = 'test2023';

  static Map<String, String> _headers() {
    final basic = base64Encode(utf8.encode('$_user:$_pass'));
    return {
      'Authorization': 'Basic $basic',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  static Uri _uri(String path) => Uri.http(_host, path);

  static Future<dynamic> getJson(String path) async {
    final resp = await http.get(_uri(path), headers: _headers());
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return resp.body.isEmpty ? null : json.decode(resp.body);
    }
    throw Exception('GET $path → ${resp.statusCode} ${resp.body}');
  }

  static Future<dynamic> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final resp = await http.post(
      _uri(path),
      headers: _headers(),
      body: json.encode(body),
    );
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      return resp.body.isEmpty ? null : json.decode(resp.body);
    }
    throw Exception('POST $path → ${resp.statusCode} ${resp.body}');
  }
}

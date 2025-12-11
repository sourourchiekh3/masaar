import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  ApiClient._();
  static final ApiClient I = ApiClient._();

  String get _base =>
      dotenv.env['API_BASE_URL']!.replaceFirst(RegExp(r'\/$'), '');

  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('admin_token');
  }

  Future<void> saveToken(String? token) async {
    final prefs = await SharedPreferences.getInstance();
    _token = token;
    if (token == null) {
      await prefs.remove('admin_token');
    } else {
      await prefs.setString('admin_token', token);
    }
  }

  Map<String, String> _headers({bool json = true}) {
    final h = <String, String>{};
    if (json) h['Content-Type'] = 'application/json';
    if (_token != null) h['Authorization'] = 'Bearer $_token';
    return h;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    return Uri.parse('$_base$path').replace(
      queryParameters: query?.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final res =
    await http.get(_uri(path, query), headers: _headers(json: false));
    return _handle(res);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final res = await http.post(
      _uri(path),
      headers: _headers(),
      body: jsonEncode(body ?? {}),
    );
    return _handle(res);
  }

  Future<dynamic> delete(String path) async {
    final res =
    await http.delete(_uri(path), headers: _headers(json: false));
    return _handle(res);
  }

  dynamic _handle(http.Response res) {
    if (res.statusCode == 204) return null;
    final data = res.body.isNotEmpty ? jsonDecode(res.body) : null;
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final msg = data is Map && data['error'] != null
        ? data['error'].toString()
        : 'HTTP ${res.statusCode}';
    throw Exception(msg);
  }
}

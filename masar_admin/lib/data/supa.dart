// lib/data/supa.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  static const _kToken = 'auth_token';
  static const _kRole = 'auth_role';

  static Future<void> save(String token, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kRole, role);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kToken);
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kRole);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kRole);
  }
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();
  factory ApiClient() => instance;

  /// Base URL de l’API (avec /api à la fin)
  String get _baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:4000/api';

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    // `path` doit commencer par /, ex: /auth/login, /admin/upload-video
    final full = '$base$path';
    return Uri.parse(full).replace(
      queryParameters:
      query?.map((k, v) => MapEntry(k, v == null ? '' : '$v')),
    );
  }

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final h = <String, String>{
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await AuthStorage.getToken();
      if (token != null && token.isNotEmpty) {
        h['Authorization'] = 'Bearer $token';
      }
    }
    return h;
  }

  Future<dynamic> get(
      String path, {
        Map<String, dynamic>? query,
        bool auth = true,
      }) async {
    final res =
    await http.get(_uri(path, query), headers: await _headers(auth: auth));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return res.body.isNotEmpty ? jsonDecode(res.body) : null;
    }
    throw Exception('GET $path failed: ${res.statusCode} ${res.body}');
  }

  Future<dynamic> post(
      String path, {
        Object? data,
        bool auth = true,
      }) async {
    final res = await http.post(
      _uri(path),
      headers: await _headers(auth: auth),
      body: data == null ? null : jsonEncode(data),
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return res.body.isNotEmpty ? jsonDecode(res.body) : null;
    }
    throw Exception('POST $path failed: ${res.statusCode} ${res.body}');
  }

  Future<void> delete(
      String path, {
        bool auth = true,
      }) async {
    final res =
    await http.delete(_uri(path), headers: await _headers(auth: auth));
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('DELETE $path failed: ${res.statusCode} ${res.body}');
    }
  }

  // -------- Upload image (catalog) --------
  Future<String> uploadImageToCatalog(
      File file, {
        required String prefix,
      }) async {
    // endpoint: POST /api/admin/upload/:prefix
    final uri = _uri('/admin/upload/$prefix');
    final req = http.MultipartRequest('POST', uri);

    final token = await AuthStorage.getToken();
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }

    final length = await file.length();
    final stream = http.ByteStream(file.openRead());
    final multipartFile = http.MultipartFile(
      'file',
      stream,
      length,
      filename: file.path.split(Platform.pathSeparator).last,
    );
    req.files.add(multipartFile);

    final resp = await req.send();
    final body = await resp.stream.bytesToString();
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final url = json['url'] as String?;
      if (url == null) throw Exception('No url returned from upload');
      return url;
    }
    throw Exception('Upload failed: ${resp.statusCode} $body');
  }

  // -------- Upload vidéo (workouts) --------
  Future<String> uploadVideo(File file) async {
    // endpoint: POST /api/admin/upload-video
    final uri = _uri('/admin/upload-video');
    final req = http.MultipartRequest('POST', uri);

    final token = await AuthStorage.getToken();
    if (token != null && token.isNotEmpty) {
      req.headers['Authorization'] = 'Bearer $token';
    }

    final length = await file.length();
    final stream = http.ByteStream(file.openRead());
    final multipartFile = http.MultipartFile(
      'file',
      stream,
      length,
      filename: file.path.split(Platform.pathSeparator).last,
    );
    req.files.add(multipartFile);

    final resp = await req.send();
    final body = await resp.stream.bytesToString();
    if (resp.statusCode >= 200 && resp.statusCode < 300) {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final url = json['url'] as String?;
      if (url == null) throw Exception('No url returned from upload');
      return url;
    }
    throw Exception('Upload video failed: ${resp.statusCode} $body');
  }
}

final api = ApiClient.instance;

// compatibilité avec l’ancien code pour les images
Future<String> uploadImageToCatalog(
    File file, {
      required String prefix,
    }) {
  return api.uploadImageToCatalog(file, prefix: prefix);
}

// helper global pour l’upload vidéo (pour ton VideoPickerUploader)
Future<String> uploadVideo(File file) {
  return api.uploadVideo(file);
}

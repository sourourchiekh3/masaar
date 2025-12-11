import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'token_store.dart';

Dio buildApi() {
  final base = dotenv.env['API_BASE_URL']?.trim() ?? 'http://10.0.2.2:4000';
  final dio = Dio(BaseOptions(
    baseUrl: '$base/api',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 20),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (opt, h) async {
      final t = await TokenStore.read();
      if (t != null && t.isNotEmpty) opt.headers['Authorization'] = 'Bearer $t';
      h.next(opt);
    },
    onError: (e, h) async {
      if (e.response?.statusCode == 401) await TokenStore.clear();
      h.next(e);
    },
  ));
  return dio;
}

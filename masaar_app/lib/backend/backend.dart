import 'package:dio/dio.dart' show Dio, Response, InterceptorsWrapper;
import 'api.dart';
import 'token_store.dart';

class Backend {
  static final Dio _dio = buildApi();

  // ===== Auth =====
  static Future<Map<String, dynamic>> register({
    required String email, required String password, required String fullName,
  }) async {
    final r = await _dio.post('/auth/register', data: {
      'email': email, 'password': password, 'fullName': fullName,
    });
    final token = r.data['token'] as String;
    await TokenStore.save(token);
    return Map<String, dynamic>.from(r.data['user']);
  }

  static Future<Map<String, dynamic>> login({
    required String email, required String password,
  }) async {
    final r = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final token = r.data['token'] as String;
    await TokenStore.save(token);
    return Map<String, dynamic>.from(r.data['user']);
  }


// lib/backend/backend.dart
  static Future<Map<String, dynamic>?> me() async {
    try {
      final r = await _dio.get('/me/profile'); // <-- كان /auth/me
      // نخليها ترجع نفس الـshape اللي يستنّاه AppState: user + profile
      final Map<String, dynamic> user =
      Map<String, dynamic>.from(r.data['user'] ?? {});
      final Map<String, dynamic> profile =
      Map<String, dynamic>.from(r.data['profile'] ?? {});
      final out = <String, dynamic>{...user, 'profile': profile};
      return out;
    } catch (_) {
      return null;
    }
  }
  static Future<void> logout() => TokenStore.clear();

  // ===== Plans =====
  static Future<List<Map<String, dynamic>>> plans() async {
    final r = await _dio.get('/plans');
    final List data = r.data['data'];
    return data.cast<Map<String, dynamic>>();
  }

  // ===== Subscriptions =====
  static Future<Map<String, dynamic>> createSubscription(String planId) async {
    final r = await _dio.post('/subscriptions', data: {'planId': planId});
    return Map<String, dynamic>.from(r.data['subscription']);
  }

  static Future<List<Map<String, dynamic>>> mySubscriptions() async {
    final r = await _dio.get('/subscriptions/my');
    final List data = r.data['data'];
    return data.cast<Map<String, dynamic>>();
  }

  // ===== Payments (mock) =====
  static Future<({Map<String, dynamic> payment, String paymentUrl})>
  checkout(String subscriptionId) async {
    final r = await _dio.post('/payments/checkout', data: {
      'subscriptionId': subscriptionId,
    });
    return (
    payment: Map<String, dynamic>.from(r.data['payment']),
    paymentUrl: r.data['paymentUrl'] as String
    );
  }

  static Future<void> webhookMock({
    required String paymentId,
    required String status,
  }) async {
    await _dio.post('/payments/webhook/mock', data: {
      'paymentId': paymentId,
      'status': status,
    });
  }

  // ===== Password reset (link) =====
  static Future<({bool ok, String? devToken})> forgot(String email) async {
    final r = await _dio.post('/auth/forgot', data: {'email': email});
    return (ok: r.data['ok'] == true, devToken: r.data['devToken'] as String?);
    // devToken seulement en dev
  }

  static Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final r =
    await _dio.post('/auth/reset', data: {'token': token, 'newPassword': newPassword});
    return r.data['ok'] == true;
  }

  // ===== OTP =====
  static Future<({bool ok, String? devCode})> otpRequest(
      String email, String purpose) async {
    final r = await _dio.post('/auth/otp/request', data: {
      'email': email,
      'purpose': purpose,
    });
    return (ok: r.data['ok'] == true, devCode: r.data['devCode'] as String?);
  }

  static Future<Map<String, dynamic>> otpVerifySignup({
    required String email,
    required String code,
    required String fullName,
    String? password,
  }) async {
    final r = await _dio.post('/auth/otp/verify', data: {
      'email': email,
      'purpose': 'signup',
      'code': code,
      'fullName': fullName,
      if (password != null) 'password': password,
    });
    final token = r.data['token'] as String;
    await TokenStore.save(token);
    return Map<String, dynamic>.from(r.data['user']);
  }
  static Future<Map<String, dynamic>> otpVerifyLogin({
    required String email,
    required String code,
  }) async {
    final r = await _dio.post('/auth/otp/verify', data: {
      'email': email,
      'purpose': 'login',
      'code': code,
    });
    final token = r.data['token'] as String;
    await TokenStore.save(token);
    return Map<String, dynamic>.from(r.data['user']);
  }
  static Future<bool> otpVerifyReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final r = await _dio.post('/auth/otp/verify', data: {
      'email': email,
      'purpose': 'reset',
      'code': code,
      'newPassword': newPassword,
    });
    return r.data['ok'] == true;
  }

  // --- JSON helpers (يرجّعوا Map بدل Response) ---
  static Future<Map<String, dynamic>> getJson(String path, {Map<String, dynamic>? query}) async {
    final res = await _dio.get(path, queryParameters: query);
    final data = res.data;
    return (data is Map<String, dynamic>) ? Map<String, dynamic>.from(data) : {'data': data};
  }

  static Future<Map<String, dynamic>> postJson(String path, Map body) async {
    final res = await _dio.post(path, data: body);
    final data = res.data;
    return (data is Map<String, dynamic>) ? Map<String, dynamic>.from(data) : {'data': data};
  }

  static Future<Map<String, dynamic>> patchJson(String path, Map body) async {
    final res = await _dio.patch(path, data: body);
    final data = res.data;
    return (data is Map<String, dynamic>) ? Map<String, dynamic>.from(data) : {'data': data};
  }
  // داخل class Backend

  static void init({
    required String baseUrl,
    required Future<String?> Function() getToken,
  }) {
    // اضبط الـ baseUrl
    _dio.options.baseUrl = baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 20);
    _dio.options.receiveTimeout = const Duration(seconds: 20);
    _dio.options.headers['Accept'] = 'application/json';
    _dio.options.headers['Content-Type'] = 'application/json';

    // أعد ضبط الـ interceptors وأضف هيدَر Authorization تلقائياً
    _dio.interceptors.clear();
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        } else {
          options.headers.remove('Authorization');
        }
        return handler.next(options);
      },
    ));
  }

  // أضف هذه الدالة في Backend class
  static Future<void> debugAuth() async {
    try {
      final token = await TokenStore.read();
      print('🔐 Token stored: ${token != null ? "YES (${token.substring(0, 20)}...)" : "NO"}');

      final me = await Backend.me();
      print('👤 User data: ${me != null ? "YES" : "NO"}');
      if (me != null) {
        print('   - Email: ${me['email']}');
        print('   - Onboarding done: ${me['profile']?['onboardingDone'] ?? false}');
      }
    } catch (e) {
      print('❌ Debug error: $e');
    }
  }



  // ===== Generic HTTP helpers (ONE set only) =====
  static Future<Response> get(String path, {Map<String, dynamic>? query}) =>
      _dio.get(path, queryParameters: query);

  static Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  static Future<Response> patch(String path, {dynamic data}) =>
      _dio.patch(path, data: data);
}

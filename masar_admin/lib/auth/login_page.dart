import 'package:flutter/material.dart';
import '../../data/supa.dart';
import '../../core/lang.dart'; // pour AppLang (ar/en)

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  bool busy = false;
  String? msg;

  bool get isArabic => AppLang.locale.languageCode == 'ar';

  /// Petit helper pour avoir les textes EN / AR
  String t(String key) {
    if (isArabic) {
      switch (key) {
        case 'empty_fields':
          return 'البريد الإلكتروني وكلمة المرور مطلوبان';
        case 'empty_response':
          return 'لا توجد استجابة من الخادم.';
        case 'invalid_credentials':
          return 'البريد الإلكتروني أو كلمة السر غير صحيحة';
        case 'login_failed':
          return 'حدثت مشكلة أثناء تسجيل الدخول. حاول مرة أخرى لاحقاً.';
        case 'invalid_response':
          return 'استجابة غير صالحة من الخادم.';
        case 'network_error':
          return 'خطأ في الاتصال. تأكد من اتصالك بالإنترنت وحاول مجدداً.';
        case 'unknown_error':
          return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
      }
    } else {
      switch (key) {
        case 'empty_fields':
          return 'Email and password are required';
        case 'empty_response':
          return 'Empty server response.';
        case 'invalid_credentials':
          return 'Incorrect email or password';
        case 'login_failed':
          return 'There was a problem while logging in. Please try again later.';
        case 'invalid_response':
          return 'Invalid server response.';
        case 'network_error':
          return 'Connection error. Check your internet and try again.';
        case 'unknown_error':
          return 'An unexpected error occurred. Please try again.';
      }
    }
    // fallback (ne devrait pas arriver)
    return isArabic ? 'خطأ غير متوقع.' : 'Unexpected error.';
  }

  /// Transforme les erreurs techniques en message EN/AR propre
  String friendlyError(Object e) {
    final raw = e.toString();

    if (raw.contains('Invalid credentials') ||
        raw.contains('invalid credentials') ||
        raw.contains('401')) {
      return t('invalid_credentials');
    }

    if (raw.contains('SocketException') ||
        raw.contains('Failed host lookup') ||
        raw.contains('Network') ||
        raw.contains('Connection closed')) {
      return t('network_error');
    }

    if (raw.contains('500') || raw.contains('Login failed')) {
      return t('login_failed');
    }

    return t('unknown_error');
  }

  Future<void> _signIn() async {
    final emailText = email.text.trim().toLowerCase();
    final passText  = pass.text;

    // ✅ validation côté client (EN/AR)
    if (emailText.isEmpty || passText.isEmpty) {
      setState(() {
        msg = t('empty_fields');
      });
      return;
    }

    setState(() {
      busy = true;
      msg = null;
    });

    try {
      final res = await api.post(
        '/auth/login',
        auth: false,
        data: {
          'email': emailText,
          'password': passText,
        },
      ) as Map<String, dynamic>?;

      if (res == null) {
        setState(() {
          msg = t('empty_response');
        });
        return;
      }

      // Si l’API renvoie { error: '...' }
      final errorFromApi = res['error'] as String?;
      if (errorFromApi != null) {
        String friendly;

        if (errorFromApi == 'Invalid credentials') {
          friendly = t('invalid_credentials');
        } else if (errorFromApi == 'Login failed') {
          friendly = t('login_failed');
        } else {
          // si backend renvoie un message déjà EN, tu peux le garder,
          // ou le remplacer par unknown_error si tu veux forcer
          friendly = errorFromApi;
        }

        setState(() {
          msg = friendly;
        });
        return;
      }

      final token = res['token'] as String?;
      final user  = res['user'] as Map<String, dynamic>?;

      if (token == null || user == null) {
        setState(() {
          msg = t('invalid_response');
        });
        return;
      }

      final role = (user['role'] as String?) ?? 'client';
      await AuthStorage.save(token, role);

      if (!mounted) return;

      // ✅ on repasse par '/' = SessionGate (qui va vérifier le rôle)
      Navigator.of(context).pushReplacementNamed('/');

    } catch (e) {
      // ❌ Exception réseau / Dio / autre
      setState(() {
        msg = friendlyError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Masaar Admin',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: email,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: pass,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: busy ? null : _signIn,
                        child: busy
                            ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                            : const Text('Sign in'),
                      ),
                    ),
                    if (msg != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        msg!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

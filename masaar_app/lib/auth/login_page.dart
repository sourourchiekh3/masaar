// lib/auth/login_page.dart
import 'dart:async';
import 'package:provider/provider.dart';
import '../core/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masaar_app/auth/reset_password_page.dart';
import '../services/client_main_page.dart';
import '../data/dashboard_service.dart';
import '../services/not_subscribed_page.dart';
import '../onaboarding/gender_page.dart' as gp;
import '../core/app_colors.dart';
import '../core/lang.dart';
import '../welcome_home.dart';

import '../backend/backend.dart'; // backend adapter

class LoginPage extends StatefulWidget {
  final Lang lang;
  const LoginPage({super.key, required this.lang});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // --- Controllers & form
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _name = TextEditingController(); // used only in sign up
  final _formKey = GlobalKey<FormState>();

  bool _isLogin = true;
  bool _obscure = true;
  bool _loading = false;

  bool get isRTL => widget.lang.isArabic;

  // ---- NAV GUARDS (avoid _debugLocked)
  bool _navigating = false;
  void _safeNav(VoidCallback fn) {
    if (!mounted || _navigating) return;
    _navigating = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) fn();
      Future.delayed(const Duration(milliseconds: 300), () {
        _navigating = false;
      });
    });
  }

  Future<String?> _askOtp({String? prefill}) {
    return showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final ctrl = TextEditingController(text: prefill ?? '');
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 18,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
            isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                isRTL ? 'أدخل رمز OTP' : 'Enter OTP code',
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  filled: true,
                  fillColor: Color(0xFFF8F9FB),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFE1E6EE)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                  child: Text(isRTL ? 'تأكيد' : 'Confirm'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _goHomeOnce() {
    _safeNav(() {
      if (Navigator.canPop(context)) {
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const WelcomeHome()),
              (r) => false,
        );
      }
    });
  }

  // ---------------- i18n ----------------
  Map<String, String> get t => widget.lang.isArabic
      ? {
    'title_login': 'تسجيل الدخول',
    'title_signup': 'إنشاء حساب',
    'full_name': 'الاسم الكامل',
    'email': 'البريد الإلكتروني',
    'password': 'كلمة السر',
    'forgot': 'نسيت كلمة السر؟',
    'no_account': 'ليس لديك حساب؟',
    'have_account': 'عندك حساب؟',
    'signup': 'إنشاء حساب',
    'login': 'تسجيل الدخول',
    'sending': 'جارٍ المعالجة…',
    'reset_sent': 'ميزة استرجاع كلمة السر غير مفعلة حالياً.',
    'check_email': 'تأكد من بريدك لتفعيل الحساب.',
    'invalid_email': 'بريد غير صالح',
    'min_pass': '6 أحرف على الأقل',
    'ok': 'حسناً',
    // error messages
    'wrong_credentials': 'البريد الإلكتروني أو كلمة السر غير صحيحة',
    'network_error':
    'مشكلة في الاتصال. تأكد من الاتصال بالإنترنت وحاول مجدداً.',
    'server_error': 'مشكلة في الخادم. حاول لاحقاً.',
    'unknown_error': 'حدث خطأ غير متوقع. حاول مرة أخرى.',
  }
      : {
    'title_login': 'Sign in',
    'title_signup': 'Create account',
    'full_name': 'Full name',
    'email': 'Email',
    'password': 'Password',
    'forgot': 'Forgot password?',
    'no_account': "Don't have an account?",
    'have_account': 'Already have an account?',
    'signup': 'Sign up',
    'login': 'Sign in',
    'sending': 'Processing…',
    'reset_sent': 'Password reset is not enabled yet.',
    'check_email': 'Check your email to confirm the account.',
    'invalid_email': 'Invalid email',
    'min_pass': 'Min 6 characters',
    'ok': 'OK',
    // error messages
    'wrong_credentials': 'Incorrect email or password',
    'network_error':
    'Connection problem. Check your internet and try again.',
    'server_error': 'Server error. Please try again later.',
    'unknown_error': 'An unexpected error occurred. Please try again.',
  };

  String? _validateEmail(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty || !value.contains('@')) return t['invalid_email'];
    return null;
  }

  String? _validatePassword(String? v) {
    final value = v ?? '';
    if (value.length < 6) return t['min_pass'];
    return null;
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // Translate backend errors to user-friendly messages
  String _friendlyError(Object e) {
    final raw = e.toString();

    // invalid credentials
    if (raw.contains('Invalid credentials') ||
        raw.contains('invalid credentials') ||
        raw.contains('401')) {
      return t['wrong_credentials']!;
    }

    // network issues
    if (raw.contains('SocketException') ||
        raw.contains('Failed host lookup') ||
        raw.contains('Network') ||
        raw.contains('Connection closed')) {
      return t['network_error']!;
    }

    // server error
    if (raw.contains('500') || raw.contains('Login failed')) {
      return t['server_error']!;
    }

    // default
    return t['unknown_error']!;
  }

  // ---------------- NAVIGATION AFTER LOGIN ----------------

  Future<void> navigateAfterLogin(BuildContext context) async {
    try {
      final dash = await DashboardService.I.getDashboard();
      final profile = dash.profile;
      final sub = dash.subscription;

      final hasActiveSub = sub != null && sub.status == 'active';
      final hasDoneOnboarding = profile?.onboardingDone == true;

      if (!hasDoneOnboarding) {
        // onboarding not completed → go back to onboarding flow
        final app = context.read<AppState>();
        _safeNav(() {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => gp.GenderPage(
                initialLang: app.lang,
                onLangChanged: app.setLang,
              ),
            ),
                (route) => false,
          );
        });
      } else if (hasActiveSub) {
        // onboarding OK + active subscription → main client dashboard
        _safeNav(() {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const ClientMainPage()),
                (route) => false,
          );
        });
      } else {
        // onboarding OK but no active sub → "not subscribed" screen
        _safeNav(() {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const NotSubscribedPage()),
                (route) => false,
          );
        });
      }
    } catch (e) {
      // safe fallback: at least send user to client main page
      _safeNav(() {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ClientMainPage()),
              (route) => false,
        );
      });
    }
  }

  // ---------------- Actions ----------------

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _loading = true);
    final email = _email.text.trim();
    final pass = _pass.text;
    final fullName =
    _name.text.trim().isEmpty ? 'User' : _name.text.trim();

    try {
      if (_isLogin) {
        // ===== LOGIN WITHOUT OTP =====
        await Backend.login(email: email, password: pass);
        await context.read<AppState>().bootstrap();
        await navigateAfterLogin(context);
      } else {
        // ===== SIGNUP WITH OTP =====
        final res = await Backend.otpRequest(email, 'signup');
        final code = await _askOtp(prefill: res.devCode);
        if (code == null || code.isEmpty) return;

        await Backend.otpVerifySignup(
          email: email,
          code: code,
          fullName: fullName,
          password: pass.isEmpty ? null : pass,
        );
        await context.read<AppState>().bootstrap();
        await navigateAfterLogin(context);
      }
    } catch (e) {
      _showSnack(_friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResetPasswordPage(lang: widget.lang),
      ),
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _name.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  color: Colors.white,
                  elevation: 3,
                  shadowColor: Colors.black.withOpacity(.06),
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      autovalidateMode:
                      AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: isRTL
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isLogin
                                ? t['title_login']!
                                : t['title_signup']!,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 18),

                          if (!_isLogin) ...[
                            // Full name (signup only)
                            TextFormField(
                              controller: _name,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: t['full_name'],
                                filled: true,
                                fillColor: const Color(0xFFF8F9FB),
                                border: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE1E6EE),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE1E6EE),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Email
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(
                                  RegExp(r"\s"))
                            ],
                            decoration: InputDecoration(
                              labelText: t['email'],
                              filled: true,
                              fillColor: const Color(0xFFF8F9FB),
                              border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE1E6EE),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE1E6EE),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 12),

                          // Password
                          TextFormField(
                            controller: _pass,
                            obscureText: _obscure,
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              labelText: t['password'],
                              filled: true,
                              fillColor: const Color(0xFFF8F9FB),
                              suffixIcon: IconButton(
                                onPressed: () => setState(
                                        () => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.textLight,
                                ),
                              ),
                              border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE1E6EE),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE1E6EE),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: AppColors.primary,
                                  width: 1.4,
                                ),
                              ),
                            ),
                            validator: _validatePassword,
                            onFieldSubmitted: (_) =>
                            _loading ? null : _submit(),
                          ),

                          // Forgot
                          Align(
                            alignment: isRTL
                                ? Alignment.centerLeft
                                : Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                              _loading ? null : _forgotPassword,
                              child: Text(
                                t['forgot']!,
                                style: const TextStyle(
                                    color: AppColors.primary),
                              ),
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Submit
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                AppColors.grayBorder
                                    .withOpacity(.55),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),
                              child: Text(
                                _loading
                                    ? t['sending']!
                                    : (_isLogin
                                    ? t['login']!
                                    : t['signup']!),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Toggle login/signup
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Text(
                                _isLogin
                                    ? t['no_account']!
                                    : t['have_account']!,
                                style: const TextStyle(
                                    color: AppColors.textLight),
                              ),
                              TextButton(
                                onPressed: _loading
                                    ? null
                                    : () => setState(
                                        () => _isLogin = !_isLogin),
                                child: Text(
                                  _isLogin
                                      ? t['signup']!
                                      : t['login']!,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

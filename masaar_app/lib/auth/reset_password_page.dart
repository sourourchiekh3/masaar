import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/lang.dart';
import '../backend/backend.dart';

class ResetPasswordPage extends StatefulWidget {
  final Lang lang;
  const ResetPasswordPage({super.key, required this.lang});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _email = TextEditingController();
  final _code  = TextEditingController();
  final _pass1 = TextEditingController();
  final _pass2 = TextEditingController();
  final _form  = GlobalKey<FormState>();
  bool _loading = false;

  bool get isRTL => widget.lang.isArabic;

  Map<String, String> get t => widget.lang.isArabic
      ? {
    'title': 'استرجاع كلمة السر (OTP)',
    'email': 'البريد الإلكتروني',
    'code': 'رمز OTP (6 أرقام)',
    'send': 'إرسال الرمز',
    'new_pass': 'كلمة سر جديدة',
    'confirm': 'تأكيد كلمة السر',
    'submit': 'تغيير',
    'mismatch': 'كلمتا السر غير متطابقتين',
    'weak': 'على الأقل 6 أحرف',
    'sent': 'تم إرسال الرمز لبريدك.',
  }
      : {
    'title': 'Reset password (OTP)',
    'email': 'Email',
    'code': 'OTP code (6 digits)',
    'send': 'Send code',
    'new_pass': 'New password',
    'confirm': 'Confirm password',
    'submit': 'Change',
    'mismatch': 'Passwords do not match',
    'weak': 'At least 6 chars',
    'sent': 'Code sent to your email.',
  };

  String? _vPass(String? v) => (v ?? '').length < 6 ? t['weak'] : null;

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _snack(isRTL ? 'بريد غير صالح' : 'Invalid email'); return;
    }
    try {
      final r = await Backend.otpRequest(email, 'reset');
      if (r.devCode != null) _code.text = r.devCode!;
      _snack(t['sent']!);
    } catch (e) {
      _snack(e.toString());
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_pass1.text != _pass2.text) { _snack(t['mismatch']!); return; }
    setState(() => _loading = true);
    try {
      final ok = await Backend.otpVerifyReset(
        email: _email.text.trim(),
        code: _code.text.trim(),
        newPassword: _pass1.text,
      );
      if (ok) {
        _snack(isRTL ? 'تم التغيير. يمكنك تسجيل الدخول الآن.' : 'Password changed. You can sign in now.');
        if (mounted) Navigator.pop(context);
      } else {
        _snack('Failed');
      }
    } catch (e) {
      _snack(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(t['title']!)),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: t['email'],
                        filled: true, fillColor: const Color(0xFFF8F9FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _code,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: t['code'],
                              filled: true, fillColor: const Color(0xFFF8F9FB),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(onPressed: _sendCode, child: Text(t['send']!)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _pass1,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: t['new_pass'],
                        filled: true, fillColor: const Color(0xFFF8F9FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
                        ),
                      ),
                      validator: _vPass,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _pass2,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: t['confirm'],
                        filled: true, fillColor: const Color(0xFFF8F9FB),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
                        ),
                      ),
                      validator: _vPass,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity, height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary, foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(_loading ? '...' : t['submit']!),
                      ),
                    )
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

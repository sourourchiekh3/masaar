// lib/welcome_home.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth/login_page.dart';
import 'core/lang.dart';
import 'core/app_colors.dart';
import 'core/app_state.dart';            // Provider state
import 'onaboarding/gender_page.dart' as gp show GenderPage;
import 'services/client_dashboard_page.dart';
import 'services/client_main_page.dart';

class WelcomeHome extends StatefulWidget {
  const WelcomeHome({super.key});
  @override
  State<WelcomeHome> createState() => _WelcomeHomeState();
}

class _WelcomeHomeState extends State<WelcomeHome> {
  // ---- mini i18n ----
  String _tr(Lang lang, String key) {
    const ar = {
      'title_big': 'مسار',
      'title_big_2': 'العافية',
      'subtitle': 'WELLNESS • FITNESS • HEALTH',
      'cta_get_started': 'ابدأ الآن',
      'cta_login': 'تسجيل الدخول',
      'welcome_back': 'تم تسجيل الدخول بنجاح',
    };
    const en = {
      'title_big': 'MASAAR',
      'title_big_2': 'AFIYA',
      'subtitle': 'WELLNESS • FITNESS • HEALTH',
      'cta_get_started': 'Get Started',
      'cta_login': 'Sign in',
      'welcome_back': 'Signed in successfully',
    };
    final map = lang.isArabic ? ar : en;
    return map[key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lang = app.lang;
    final isArabic = lang == Lang.ar;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: _AnimatedMesh()),

              // language toggle uses Provider
              Positioned(
                top: 12,
                right: isArabic ? null : 16,
                left: isArabic ? 16 : null,
                child: _LangSwitch(
                  lang: lang,
                  onChanged: (v) => context.read<AppState>().setLang(v),
                ),
              ),

              Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 56, left: 24, right: 24, bottom: 120),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/logo.png', height: 160),
                      const SizedBox(height: 40),

                      Text(
                        _tr(lang, 'title_big'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 64,
                          height: 0.98,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        _tr(lang, 'title_big_2'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontSize: 64,
                          height: 0.98,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),

                      const SizedBox(height: 14),
                      Opacity(
                        opacity: 0.9,
                        child: Text(
                          _tr(lang, 'subtitle'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      SizedBox(
                        width: 260,
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 3,
                          ),
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => gp.GenderPage(
                                  initialLang: lang,
                                  onLangChanged: context.read<AppState>().setLang,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            _tr(lang, 'cta_get_started'),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: () async {
                          final ok = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => LoginPage(lang: lang)),
                          );
                          if (ok == true && mounted) {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const ClientMainPage(),
                              ),
                            );
                          }
                        },
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                        child: Text(
                          _tr(lang, 'cta_login'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // decorative bottom bar
              Positioned(
                bottom: 14,
                left: 24,
                right: 24,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: const LinearProgressIndicator(
                    minHeight: 5,
                    value: 1.0,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.grayBorder),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangSwitch extends StatelessWidget {
  final Lang lang;
  final ValueChanged<Lang> onChanged;
  const _LangSwitch({required this.lang, required this.onChanged, super.key});

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, Lang value) {
      final isActive = lang == value;
      return GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? AppColors.primary : AppColors.grayBorder),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : AppColors.textLight,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip('العربية', Lang.ar),
        const SizedBox(width: 8),
        chip('EN', Lang.en),
      ],
    );
  }
}

/// Animated background (unchanged)
class _AnimatedMesh extends StatefulWidget {
  const _AnimatedMesh({super.key});
  @override
  State<_AnimatedMesh> createState() => _AnimatedMeshState();
}

class _AnimatedMeshState extends State<_AnimatedMesh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..repeat(reverse: true);
    _a = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _mix(double a, double b, double t) => a + (b - a) * t;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _a,
        builder: (context, _) {
          final t = _a.value;

          Alignment a1 = Alignment(_mix(-0.9, 0.7, t), _mix(-1.0, -0.2, 1 - t));
          Alignment a2 = Alignment(_mix(0.9, -0.6, t), _mix(1.0, 0.2, t));
          Alignment a3 = Alignment(_mix(-0.6, 0.6, 1 - t), _mix(0.7, -0.7, t));

          Widget orb(Alignment align, double size, List<Color> colors) {
            return Align(
              alignment: align,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 45, sigmaY: 45),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: colors, stops: const [0.0, 1.0]),
                  ),
                ),
              ),
            );
          }

          return SizedBox.expand(
            child: Stack(
              children: [
                orb(a1, 260, [
                  AppColors.primaryLight.withOpacity(.28),
                  AppColors.primaryLight.withOpacity(.0),
                ]),
                orb(a2, 300, [
                  AppColors.grayBorder.withOpacity(0.55),
                  AppColors.grayBorder.withOpacity(0.0),
                ]),
                orb(a3, 220, [
                  AppColors.accentBlue.withOpacity(.16),
                  AppColors.accentBlue.withOpacity(0.0),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }
}

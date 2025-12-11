// lib/onaboarding/gender_page.dart
import 'package:flutter/material.dart';

import '../backend/backend.dart';
import '../core/lang.dart';
import '../core/app_colors.dart';

// MODELS
import '../models/activity_level.dart' as activity_model;
import '../models/body_info.dart';
import '../models/fitness_level.dart' as fitness_model;
import '../models/weekly_goal.dart';

// PAGES (steps)
import 'target_zone_page.dart'; // returns Set<Zone>?
import 'goals_page.dart'; // returns Set<Goal>?
import 'motivation_page.dart'; // returns Set<Motivation>?
import 'fitness_level_page.dart'; // returns fitness_model.FitnessLevel?
import 'activity_level_page.dart'; // returns activity_model.ActivityLevel?
import 'body_info_page.dart'; // returns BodyInfo?
import 'health_check_page.dart'; // returns HealthInfo?
import 'weekly_goal_page.dart'; // returns WeeklyGoal?
import 'paywall_page.dart'; // returns Map<String, dynamic>?
import '../services/client_main_page.dart';
import '../services/not_subscribed_page.dart';

// Saving
import '../data/profiles_service.dart';

// dashboard / accueil
import 'package:masaar_app/welcome_home.dart';

class GenderPage extends StatefulWidget {
  final Lang initialLang;
  final ValueChanged<Lang>? onLangChanged;

  const GenderPage({
    super.key,
    required this.initialLang,
    this.onLangChanged,
  });

  @override
  State<GenderPage> createState() => _GenderPageState();
}

class _GenderPageState extends State<GenderPage> {
  late Lang lang = widget.initialLang;
  String? selected; // 'male' | 'female'

  int _startStep = 0;

  Map<String, String> _tr() {
    final ar = {
      'skip': 'تخطي',
      'title': 'ما جنسك؟',
      'subtitle': 'قل لنا المزيد عنك',
      'male': 'ذكر',
      'female': 'أنثى',
      'next': 'التالي',
      'choose': 'اختر واحدًا',
      'signin_required': 'الرجاء تسجيل الدخول قبل المتابعة',
      'save_failed': 'فشل الحفظ',
    };
    final en = {
      'skip': 'Skip',
      'title': 'What is your sex?',
      'subtitle': 'Tell us a bit more about you',
      'male': 'Male',
      'female': 'Female',
      'next': 'Next',
      'choose': 'Choose one',
      'signin_required': 'Please sign in to continue',
      'save_failed': 'Save failed',
    };
    return lang.isArabic ? ar : en;
  }

  void _setLang(Lang v) {
    setState(() => lang = v);
    widget.onLangChanged?.call(v);
  }

  @override
  void initState() {
    super.initState();
    _initFromProfile();
  }

  Future<void> _initFromProfile() async {
    try {
      final p = await ProfilesService.getMyProfile();
      final gender = p['gender'] as String?;
      final step = (p['onboardingStep'] ?? 0) as int;
      final done = p['onboardingDone'] == true;

      setState(() {
        if (gender == 'male' || gender == 'female') {
          selected = gender;
        }
        _startStep = step;
      });

      // Si l’onboarding n’est pas terminé et qu’un step existe, on reprend
      if (!done && step > 0 && selected != null) {
        await Future.delayed(const Duration(milliseconds: 120));
        if (mounted) {
          await _goNext();
        }
      }
    } catch (_) {
      // profil peut ne pas exister encore → on commence de zéro
    }
  }

  Future<void> _goNext() async {
    if (selected == null) return;
    final isMale = selected == 'male';
    final tr = _tr();

    // 0) Vérifier la session (JWT)
    final meUser = await Backend.me();
    if (meUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr['signin_required']!)),
      );
      return;
    }

    var step = _startStep;

    // === 1) Sauvegarde immédiate de la langue + genre (step 0 -> 1) ===
    if (step <= 0) {
      try {
        await ProfilesService.updateProfilePartial(
          gender: isMale ? 'male' : 'female',
          onboardingStep: 1,
          lang: lang.isArabic ? 'ar' : 'en',
        );
        step = 1;
        _startStep = 1;
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${tr['save_failed']!}: $e')),
        );
        return;
      }
    }

    // On va accumuler les nouvelles réponses (celles de cette session seulement)
    Set<Zone> zones = <Zone>{};
    Goal? goal;
    Set<Motivation> motivations = <Motivation>{};
    fitness_model.FitnessLevel? fitLevel;
    activity_model.ActivityLevel? activityLevel;
    BodyInfo? info;
    HealthInfo? health;
    WeeklyGoal? weekly;
    Map<String, dynamic>? paymentResult;

    // ===== 1) zones ciblées (step 1 -> 2) =====
    if (step <= 1) {
      zones = await Navigator.push<Set<Zone>?>(
        context,
        MaterialPageRoute(
          builder: (_) => TargetZonePage(lang: lang, isMale: isMale),
        ),
      ) ??
          <Zone>{};

      await ProfilesService.updateProfilePartial(onboardingStep: 2);
      step = 2;
      _startStep = 2;
    }

    // ===== 2) objectif global (step 2 -> 3) =====
    if (step <= 2) {
      final Set<Goal>? goalsRes =
      await Navigator.push<Set<Goal>?>(
        context,
        MaterialPageRoute(
          builder: (_) => GoalsPage(
            lang: lang,
            isMale: isMale,
          ),
        ),
      );
      goal = (goalsRes == null || goalsRes.isEmpty)
          ? null
          : goalsRes.first;

      await ProfilesService.updateProfilePartial(onboardingStep: 3);
      step = 3;
      _startStep = 3;
    }

    // ===== 3) motivations (step 3 -> 4) =====
    if (step <= 3) {
      motivations =
          await Navigator.push<Set<Motivation>?>(
            context,
            MaterialPageRoute(
                builder: (_) => MotivationPage(lang: lang)),
          ) ??
              <Motivation>{};

      await ProfilesService.updateProfilePartial(onboardingStep: 4);
      step = 4;
      _startStep = 4;
    }

    // ===== 4) niveau de forme (step 4 -> 5) =====
    if (step <= 4) {
      fitLevel =
      await Navigator.push<fitness_model.FitnessLevel?>(
        context,
        MaterialPageRoute(
            builder: (_) => FitnessLevelPage(lang: lang)),
      );

      await ProfilesService.updateProfilePartial(
        onboardingStep: 5,
        fitnessLevel: fitLevel?.asKey,
      );
      step = 5;
      _startStep = 5;
    }

    // ===== 5) niveau d’activité (step 5 -> 6) =====
    if (step <= 5) {
      activityLevel =
      await Navigator.push<activity_model.ActivityLevel?>(
        context,
        MaterialPageRoute(
            builder: (_) => ActivityLevelPage(lang: lang)),
      );

      await ProfilesService.updateProfilePartial(
        onboardingStep: 6,
        activityLevel: activityLevel?.asKey,
      );
      step = 6;
      _startStep = 6;
    }

    // ===== 6) infos corps (step 6 -> 7) =====
    if (step <= 6) {
      info = await Navigator.push<BodyInfo?>(
        context,
        MaterialPageRoute(builder: (_) => BodyInfoPage(lang: lang)),
      );

      await ProfilesService.updateProfilePartial(
        onboardingStep: 7,
        heightCm: info?.heightCm,
        weightKg: info?.weightKg,
      );
      step = 7;
      _startStep = 7;
    }

    // ===== 7) health check (step 7 -> 8) =====
    if (step <= 7) {
      health = await Navigator.push<HealthInfo?>(
        context,
        MaterialPageRoute(
          builder: (_) => HealthCheckPage(lang: lang, isMale: isMale),
        ),
      );

      await ProfilesService.updateProfilePartial(onboardingStep: 8);
      step = 8;
      _startStep = 8;
    }

    // ===== 8) weekly goal (step 8 -> 9) =====
    if (step <= 8) {
      weekly = await Navigator.push<WeeklyGoal?>(
        context,
        MaterialPageRoute(builder: (_) => WeeklyGoalPage(lang: lang)),
      );

      await ProfilesService.updateProfilePartial(
        onboardingStep: 9,
        weeklyGoal: weekly?.daysPerWeek,
      );
      step = 9;
      _startStep = 9;
    }

    // ===== 9) Paywall (step 9 -> 10) =====
    if (step <= 9) {
      paymentResult =
      await Navigator.push<Map<String, dynamic>?>(
        context,
        MaterialPageRoute(builder: (_) => PaywallPage(lang: lang)),
      );

      await ProfilesService.updateProfilePartial(onboardingStep: 10);
      step = 10;
      _startStep = 10;
    }

    // ===== Sauvegarde finale =====
    try {
      await ProfilesService.saveOnboardingAnswers({
        if (zones.isNotEmpty)
          'zones': zones.map((e) => e.name).toList(),
        if (goal != null) 'goal': goal.name,
        if (motivations.isNotEmpty)
          'motivations': motivations.map((m) => m.name).toList(),
        if (fitLevel != null) 'fitness_level': fitLevel.asKey,
        if (activityLevel != null)
          'activity_level': activityLevel.asKey,
        if (info != null) 'body_info': info.toJson(),
        if (health != null) 'health': health.toJson(),
        if (weekly != null) 'weekly_goal': weekly.toJson(),
      });

      await ProfilesService.updateProfilePartial(
        gender: isMale ? 'male' : 'female',
        fitnessLevel: fitLevel?.asKey,
        activityLevel: activityLevel?.asKey,
        heightCm: info?.heightCm,
        weightKg: info?.weightKg,
        weeklyGoal: weekly?.daysPerWeek,
        onboardingDone: true,
        onboardingStep: 999,
        lang: lang.isArabic ? 'ar' : 'en',
      );

      if (paymentResult != null) {
        await ProfilesService.savePaywallChoice({
          'plan': paymentResult['plan'],
          'method': paymentResult['method'],
          'allow_whatsapp': paymentResult['allowWhatsapp'],
          'whatsapp_number': paymentResult['whatsappNumber'],
          'free_consult_used':
          paymentResult['freeConsultUsed'] ?? false,
        });
      }

      if (!mounted) return;

      if (paymentResult != null) {
        // ✅ Paiement RÉUSSI → dashboard client
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ClientMainPage()),
              (r) => false,
        );
      } else {
        // ❌ Pas de paiement (skip / annulé / refusé) → écran non abonné
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const NotSubscribedPage()),
              (r) => false,
        );
      }

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tr['save_failed']!}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _tr();

    return Directionality(
      textDirection:
      lang.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar: Skip + Lang chips
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, null),
                      child: Text(t['skip']!),
                    ),
                    const Spacer(),
                    _LangChip(
                      label: 'العربية',
                      active: lang == Lang.ar,
                      onTap: () => _setLang(Lang.ar),
                    ),
                    const SizedBox(width: 8),
                    _LangChip(
                      label: 'EN',
                      active: lang == Lang.en,
                      onTap: () => _setLang(Lang.en),
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: const LinearProgressIndicator(
                    value: 0.25,
                    minHeight: 6,
                    backgroundColor: Color(0x336B7280),
                    valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Title
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      t['title']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t['subtitle']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // People area
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final w = c.maxWidth;
                    final personW =
                        w.clamp(320, 480) * 0.36;
                    final highlightW = personW * 0.92;
                    final highlightH = personW * 0.56;

                    const leftAlign =
                    Alignment(-0.55, -0.05);
                    const rightAlign =
                    Alignment(0.55, -0.05);

                    Color _hlColor() {
                      if (selected == 'male') {
                        return AppColors.accentBlue
                            .withOpacity(.18);
                      }
                      if (selected == 'female') {
                        return AppColors.primary
                            .withOpacity(.18);
                      }
                      return Colors.transparent;
                    }

                    double _hlAngle() =>
                        selected == 'male' ? -0.18 : 0.18;

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedAlign(
                          alignment: selected == 'male'
                              ? leftAlign
                              : selected == 'female'
                              ? rightAlign
                              : Alignment.center,
                          duration:
                          const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          child: AnimatedOpacity(
                            duration: const Duration(
                                milliseconds: 220),
                            opacity:
                            selected == null ? 0 : 1,
                            child: Transform.rotate(
                              angle: _hlAngle(),
                              child: Container(
                                width: highlightW,
                                height: highlightH,
                                decoration: BoxDecoration(
                                  color: _hlColor(),
                                  borderRadius:
                                  BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withOpacity(.06),
                                      blurRadius: 14,
                                      offset:
                                      const Offset(0, 6),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        _SelectablePerson(
                          alignment: leftAlign,
                          asset:
                          'assets/onaboarding/male.png',
                          width: personW,
                          selected: selected == 'male',
                          dimmed: selected == null
                              ? false
                              : selected != 'male',
                          onTap: () =>
                              setState(() => selected = 'male'),
                        ),
                        _SelectablePerson(
                          alignment: rightAlign,
                          asset:
                          'assets/onaboarding/female.png',
                          width: personW,
                          selected: selected == 'female',
                          dimmed: selected == null
                              ? false
                              : selected != 'female',
                          onTap: () => setState(
                                  () => selected = 'female'),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Selected label
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  selected == 'male'
                      ? _tr()['male']!
                      : selected == 'female'
                      ? _tr()['female']!
                      : _tr()['choose']!,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),

              // Next
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    20, 4, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed:
                    selected == null ? null : _goNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                      AppColors.grayBorder
                          .withOpacity(.6),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(28),
                      ),
                      elevation:
                      selected == null ? 0 : 2,
                    ),
                    child: Text(
                      _tr()['next']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

// === Person widget (no changes) ===
class _SelectablePerson extends StatelessWidget {
  final Alignment alignment;
  final String asset;
  final double width;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  const _SelectablePerson({
    required this.alignment,
    required this.asset,
    required this.width,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.translucent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              duration:
              const Duration(milliseconds: 180),
              scale: selected ? 1.06 : 0.98,
              child: AnimatedOpacity(
                duration:
                const Duration(milliseconds: 180),
                opacity: dimmed ? 0.32 : 1,
                child: Image.asset(
                  asset,
                  width: width,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration:
              const Duration(milliseconds: 220),
              width: width * 0.36,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(
                    selected ? 0.18 : 0.10),
                borderRadius:
                BorderRadius.circular(99),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
        const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? AppColors.primary
                : AppColors.grayBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active
                ? Colors.white
                : AppColors.textLight,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

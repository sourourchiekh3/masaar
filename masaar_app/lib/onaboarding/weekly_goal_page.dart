// lib/onboarding/weekly_goal_page.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart' show DioException;

import '../core/lang.dart';
import '../core/app_colors.dart';
import '../models/weekly_goal.dart';
import '../data/onboarding_answers_service.dart';
import '../data/profiles_service.dart';

class WeeklyGoalPage extends StatefulWidget {
  final Lang lang;
  final int? initialDays;                 // optional (default 4)
  final StartOfWeek? initialStartOfWeek;  // optional (default sunday)

  const WeeklyGoalPage({
    super.key,
    required this.lang,
    this.initialDays,
    this.initialStartOfWeek,
  });

  @override
  State<WeeklyGoalPage> createState() => _WeeklyGoalPageState();
}

class _WeeklyGoalPageState extends State<WeeklyGoalPage> {
  late int _days = widget.initialDays ?? 4;
  late StartOfWeek _start = widget.initialStartOfWeek ?? StartOfWeek.sunday;

  bool _saving = false;

  // ===== i18n =====
  Map<String, String> get _ar => {
    'skip': 'تخطي',
    'title': 'حدِّد هدفك الأسبوعي',
    'subtitle': 'ننصح بالتدرّب ٣ أيام على الأقل أسبوعيًا للحصول على نتائج أفضل.',
    'sectionDays': 'أيام التدريب في الأسبوع',
    'sectionFirstDay': 'أول يوم في الأسبوع',
    'next': 'التالي',
    'sun': 'الأحد',
    'mon': 'الإثنين',
    'sat': 'السبت',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => {
    'skip': 'Skip',
    'title': 'Set your weekly goal',
    'subtitle': 'We recommend training at least 3 days per week for better results.',
    'sectionDays': 'Training days per week',
    'sectionFirstDay': 'First day of the week',
    'next': 'NEXT',
    'sun': 'Sunday',
    'mon': 'Monday',
    'sat': 'Saturday',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  String _labelFor(StartOfWeek s) {
    switch (s) {
      case StartOfWeek.sunday:
        return t['sun']!;
      case StartOfWeek.monday:
        return t['mon']!;
      case StartOfWeek.saturday:
        return t['sat']!;
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// map تُخزَّن داخل onboarding_answers.weekly_goal (jsonb)
  Map<String, dynamic> _weeklyJson() {
    return {
      'days_per_week': _days,
      'start_of_week': _start.name, // "sunday" / "monday" / "saturday"
    };
  }

  Future<void> _finishStep() async {
    if (_days < 1 || _saving) return;

    setState(() => _saving = true);

    final weeklyGoal = WeeklyGoal(daysPerWeek: _days, startOfWeek: _start);

    try {
      // 1) Save in onboarding_answers.weekly_goal (jsonb)
      await OnboardingAnswersService.upsertPartial(
        weeklyGoal: _weeklyJson(),
      );

      // 2) Update profile:
      //    - weekly_goal (int)
      //    - onboarding_step = 9
      //    - onboarding_done = true
      await ProfilesService.updateProfilePartial(
        weeklyGoal: _days,
        onboardingStep: 9,
        onboardingDone: true,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        _toast(t['signin_required']!);
      } else {
        _toast(e.message ?? 'Failed to save');
      }
    } catch (e) {
      _toast(e.toString());
    }

    if (!mounted) return;
    Navigator.pop<WeeklyGoal>(context, weeklyGoal);

    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.pop<WeeklyGoal?>(context, null),
                      child: Text(t['skip']!, style: const TextStyle(color: Color(0xFF6F57D2))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.96,
                          minHeight: 6,
                          backgroundColor: AppColors.grayBorder.withOpacity(.25),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFF9AA0A6)),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Title + subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      t['title']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      t['subtitle']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: AppColors.textLight, height: 1.35),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Section: days per week
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text('🎯', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      t['sectionDays']!,
                      style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Number buttons 1..7
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: List.generate(7, (i) {
                    final n = i + 1;
                    final bool active = _days == n;
                    return _DayButton(
                      label: '$n',
                      active: active,
                      onTap: _saving ? null : () => setState(() => _days = n),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 28),

              // Section: first day of week
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text('🗓️', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 8),
                    Text(
                      t['sectionFirstDay']!,
                      style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Dropdown
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<StartOfWeek>(
                  value: _start,
                  items: [
                    DropdownMenuItem(value: StartOfWeek.sunday, child: Text(_labelFor(StartOfWeek.sunday))),
                    DropdownMenuItem(value: StartOfWeek.monday, child: Text(_labelFor(StartOfWeek.monday))),
                    DropdownMenuItem(value: StartOfWeek.saturday, child: Text(_labelFor(StartOfWeek.saturday))),
                  ],
                  onChanged: _saving ? null : (v) => setState(() => _start = v ?? _start),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Next / Finish
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_days >= 1 && !_saving) ? _finishStep : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.grayBorder.withOpacity(.25),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: Text(
                      t['next']!,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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

/// ----------- Small rounded number button -----------
class _DayButton extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _DayButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = active ? AppColors.primary : Colors.white;
    final border = active ? AppColors.primary : const Color(0xFFE1E6EE);
    final txt = active ? Colors.white : AppColors.textDark;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      elevation: active ? 3 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: 92,
          height: 78,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 1.4),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: txt),
          ),
        ),
      ),
    );
  }
}

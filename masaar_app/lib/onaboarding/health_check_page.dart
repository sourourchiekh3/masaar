// lib/onaboarding/health_check_page.dart
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/lang.dart';

// Services (NodeJS API via Dio)
import '../data/onboarding_answers_service.dart';
import '../data/profiles_service.dart';

/// =====================
/// Model
/// =====================
class HealthInfo {
  final bool hasChronicConditions;
  final List<String> chronicConditions;
  final bool hasAllergies;
  final List<String> allergies;
  final bool hasInjuries;
  final List<String> injuries;
  final bool? pregnant; // null if not answered / not applicable

  const HealthInfo({
    required this.hasChronicConditions,
    this.chronicConditions = const [],
    required this.hasAllergies,
    this.allergies = const [],
    required this.hasInjuries,
    this.injuries = const [],
    this.pregnant,
  });

  Map<String, dynamic> toJson() => {
    'has_chronic_conditions': hasChronicConditions,
    'chronic_conditions': chronicConditions,
    'has_allergies': hasAllergies,
    'allergies': allergies,
    'has_injuries': hasInjuries,
    'injuries': injuries,
    'pregnant': pregnant,
  };
}

/// =====================
/// Page
/// =====================
class HealthCheckPage extends StatefulWidget {
  final Lang lang;
  final bool isMale;

  const HealthCheckPage({
    super.key,
    required this.lang,
    required this.isMale,
  });

  @override
  State<HealthCheckPage> createState() => _HealthCheckPageState();
}

class _HealthCheckPageState extends State<HealthCheckPage> {
  bool _chronic = false;
  bool _allergy = false;
  bool _injury = false;
  bool? _pregnant; // only shown if !isMale

  final _chronicCtrl = TextEditingController();
  final _allergyCtrl = TextEditingController();
  final _injuryCtrl = TextEditingController();

  @override
  void dispose() {
    _chronicCtrl.dispose();
    _allergyCtrl.dispose();
    _injuryCtrl.dispose();
    super.dispose();
  }

  Map<String, String> get _ar => {
    'skip': 'تخطي',
    'title': 'معلومات صحية',
    'subtitle':
    'أخبرنا إذا كان لديك أمراض مزمنة أو حساسية أو إصابات لتخصيص برنامجك بأمان.',
    'chronic': 'أمراض مزمنة',
    'chronic_hint': 'مثال: سكري، ضغط...',
    'allergy': 'حساسية',
    'allergy_hint': 'مثال: الفول السوداني، البنسلين...',
    'injury': 'إصابات / آلام',
    'injury_hint': 'مثال: ألم الركبة، الظهر...',
    'pregnant': 'هل أنتِ حامل؟',
    'no': 'لا',
    'yes': 'نعم',
    'next': 'التالي',
    'fill_chronic': 'رجاءً اذكر الأمراض المزمنة أو أوقف الخيار.',
    'fill_allergy': 'رجاءً اذكر أنواع الحساسية أو أوقف الخيار.',
    'fill_injury': 'رجاءً اذكر الإصابات/الآلام أو أوقف الخيار.',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => {
    'skip': 'Skip',
    'title': 'Health Check',
    'subtitle':
    'Tell us if you have chronic conditions, allergies or injuries to keep training safe.',
    'chronic': 'Chronic conditions',
    'chronic_hint': 'e.g. diabetes, hypertension...',
    'allergy': 'Allergies',
    'allergy_hint': 'e.g. peanuts, penicillin...',
    'injury': 'Injuries / pains',
    'injury_hint': 'e.g. knee pain, back pain...',
    'pregnant': 'Are you pregnant?',
    'no': 'No',
    'yes': 'Yes',
    'next': 'NEXT',
    'fill_chronic': 'Please list your chronic conditions or turn it off.',
    'fill_allergy': 'Please list your allergies or turn it off.',
    'fill_injury': 'Please list your injuries/pains or turn it off.',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  List<String> _split(String s) {
    final list = s
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    // remove duplicates but keep order
    final seen = <String>{};
    return list.where((e) => seen.add(e.toLowerCase())).toList();
  }

  bool _validate() {
    if (_chronic && _chronicCtrl.text.trim().isEmpty) {
      _toast(t['fill_chronic']!);
      return false;
    }
    if (_allergy && _allergyCtrl.text.trim().isEmpty) {
      _toast(t['fill_allergy']!);
      return false;
    }
    if (_injury && _injuryCtrl.text.trim().isEmpty) {
      _toast(t['fill_injury']!);
      return false;
    }
    return true;
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// ========= SAVE (NodeJS backend via /me/...) =========
  Future<void> _finishStep() async {
    if (!_validate()) return;

    final info = HealthInfo(
      hasChronicConditions: _chronic,
      chronicConditions: _chronic ? _split(_chronicCtrl.text) : const [],
      hasAllergies: _allergy,
      allergies: _allergy ? _split(_allergyCtrl.text) : const [],
      hasInjuries: _injury,
      injuries: _injury ? _split(_injuryCtrl.text) : const [],
      pregnant: widget.isMale ? null : _pregnant,
    );

    final healthJson = info.toJson();

    try {
      // A) onboarding_answers.health
      await OnboardingAnswersService.upsertPartial(
        health: healthJson,
      );

      // B) avancer le step dans profiles
      await ProfilesService.updateProfilePartial(
        onboardingStep: 8,
      );
    } catch (e) {
      // 401 (no/expired token) or network error
      _toast(t['signin_required']!);
    }

    if (!mounted) return;
    Navigator.pop<HealthInfo>(context, info);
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
                      onPressed: () => Navigator.pop<HealthInfo?>(context, null),
                      child: Text(
                        t['skip']!,
                        style: const TextStyle(color: Color(0xFF6F57D2)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.90,
                          minHeight: 6,
                          backgroundColor: AppColors.grayBorder.withOpacity(.25),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.medical_services_outlined,
                      size: 18,
                      color: Color(0xFF9AA0A6),
                    ),
                  ],
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Column(
                  crossAxisAlignment:
                  isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      t['title']!,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t['subtitle']!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textLight,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  children: [
                    _ToggleCard(
                      title: t['chronic']!,
                      value: _chronic,
                      onChanged: (v) => setState(() => _chronic = v),
                      child: _chronic
                          ? _MultiLineField(
                        controller: _chronicCtrl,
                        hint: t['chronic_hint']!,
                      )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _ToggleCard(
                      title: t['allergy']!,
                      value: _allergy,
                      onChanged: (v) => setState(() => _allergy = v),
                      child: _allergy
                          ? _MultiLineField(
                        controller: _allergyCtrl,
                        hint: t['allergy_hint']!,
                      )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _ToggleCard(
                      title: t['injury']!,
                      value: _injury,
                      onChanged: (v) => setState(() => _injury = v),
                      child: _injury
                          ? _MultiLineField(
                        controller: _injuryCtrl,
                        hint: t['injury_hint']!,
                      )
                          : null,
                    ),
                    if (!widget.isMale) ...[
                      const SizedBox(height: 12),
                      _PregnancyRow(
                        label: t['pregnant']!,
                        yes: t['yes']!,
                        no: t['no']!,
                        value: _pregnant,
                        onChanged: (v) => setState(() => _pregnant = v),
                      ),
                    ],
                  ],
                ),
              ),

              // Next
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _finishStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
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

/// ====== UI helpers ======
class _ToggleCard extends StatelessWidget {
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? child;

  const _ToggleCard({
    required this.title,
    required this.value,
    required this.onChanged,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1.5,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                      fontSize: 16,
                    ),
                  ),
                ),
                Switch(
                  value: value,
                  activeThumbColor: AppColors.primary,
                  onChanged: onChanged,
                ),
              ],
            ),
            if (child != null) ...[
              const SizedBox(height: 8),
              child!,
            ]
          ],
        ),
      ),
    );
  }
}

class _MultiLineField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _MultiLineField({
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 2,
      maxLines: 4,
      textInputAction: TextInputAction.newline,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF8FAFD),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE1E6EE)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }
}

class _PregnancyRow extends StatelessWidget {
  final String label;
  final String yes;
  final String no;
  final bool? value;
  final ValueChanged<bool> onChanged;

  const _PregnancyRow({
    required this.label,
    required this.yes,
    required this.no,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = AppColors.primary;
    return Material(
      color: Colors.white,
      elevation: 1.5,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(no),
                  selected: value == false,
                  selectedColor: selectedColor,
                  labelStyle: TextStyle(
                    color: value == false ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => onChanged(false),
                ),
                ChoiceChip(
                  label: Text(yes),
                  selected: value == true,
                  selectedColor: selectedColor,
                  labelStyle: TextStyle(
                    color: value == true ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                  onSelected: (_) => onChanged(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

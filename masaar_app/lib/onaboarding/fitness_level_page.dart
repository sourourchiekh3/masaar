import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/onboarding_answers_service.dart';
import '../data/profiles_service.dart';
import '../backend/token_store.dart';        // ⬅️ use token to check login

import '../core/lang.dart';
import '../core/app_colors.dart';
import '../models/fitness_level.dart' as fitness_model;

/// Enum only for UI
enum UiFitnessLevel { veryLow, low, medium, mediumHigh, high, athlete }

class FitnessLevelPage extends StatefulWidget {
  final Lang lang;
  final fitness_model.FitnessLevel? initialLevel;

  const FitnessLevelPage({
    super.key,
    required this.lang,
    this.initialLevel,
  });

  @override
  State<FitnessLevelPage> createState() => _FitnessLevelPageState();
}

class _FitnessLevelPageState extends State<FitnessLevelPage> {
  UiFitnessLevel? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.initialLevel != null) {
      _selected = _toUi(widget.initialLevel!);
    }
  }

  // ===== i18n =====
  Map<String, String> get _ar => {
    'skip': 'تخطي',
    'title': 'حدّد مستوى لياقتك البدنية',
    'subtitle': 'اختر الوصف الأقرب لك. سنعدّ لك برنامجًا بمستوى شدّة مناسب.',
    'next': 'التالي',
    'hint': 'اختر مستوى من الأعمدة بالأعلى',
    'veryLow': 'يتسارع نبضي كثيرًا بعد تمارين بسيطة مثل قفزات الحبل.',
    'low': 'أتنفّس بسرعة بعد مجهود قصير وأحتاج استراحة سريعًا.',
    'medium': 'أستطيع أداء تمرين متوسط 20–30 دقيقة.',
    'mediumHigh': 'أتمرّن بانتظام وأتحمّل الجلسات الطويلة.',
    'high': 'لياقتي عالية وقادر على تمارين مكثّفة.',
    'athlete': 'أتمرّن بقوة مثل الرياضيين وأبحث عن تحدٍّ أعلى.',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => {
    'skip': 'Skip',
    'title': 'Select your fitness level',
    'subtitle': 'Pick the description that fits you best. Your plan will match the intensity.',
    'next': 'NEXT',
    'hint': 'Choose one level from the bars above',
    'veryLow': 'My heart rate spikes a lot after simple moves like jumping jacks.',
    'low': 'I breathe fast after short efforts and need quick breaks.',
    'medium': 'I can handle a moderate 20–30 minute workout.',
    'mediumHigh': 'I train regularly and tolerate longer sessions.',
    'high': 'My fitness is high and I can do intense training.',
    'athlete': 'I train like an athlete and want advanced challenges.',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  String _descFor(UiFitnessLevel l) => switch (l) {
    UiFitnessLevel.veryLow => t['veryLow']!,
    UiFitnessLevel.low => t['low']!,
    UiFitnessLevel.medium => t['medium']!,
    UiFitnessLevel.mediumHigh => t['mediumHigh']!,
    UiFitnessLevel.high => t['high']!,
    UiFitnessLevel.athlete => t['athlete']!,
  };

  String _emojiFor(UiFitnessLevel? l) => switch (l) {
    UiFitnessLevel.veryLow => '🐥',
    UiFitnessLevel.low => '🙂',
    UiFitnessLevel.medium => '💪',
    UiFitnessLevel.mediumHigh => '🏃',
    UiFitnessLevel.high => '🔥',
    UiFitnessLevel.athlete => '🏆',
    null => '🐥',
  };

  // Mapping UI <-> model (stored in DB)
  UiFitnessLevel _toUi(fitness_model.FitnessLevel m) => switch (m) {
    fitness_model.FitnessLevel.veryLow => UiFitnessLevel.veryLow,
    fitness_model.FitnessLevel.low => UiFitnessLevel.low,
    fitness_model.FitnessLevel.medium => UiFitnessLevel.medium,
    fitness_model.FitnessLevel.mediumHigh => UiFitnessLevel.mediumHigh,
    fitness_model.FitnessLevel.high => UiFitnessLevel.high,
    fitness_model.FitnessLevel.athlete => UiFitnessLevel.athlete,
  };

  fitness_model.FitnessLevel _toModel(UiFitnessLevel u) => switch (u) {
    UiFitnessLevel.veryLow => fitness_model.FitnessLevel.veryLow,
    UiFitnessLevel.low => fitness_model.FitnessLevel.low,
    UiFitnessLevel.medium => fitness_model.FitnessLevel.medium,
    UiFitnessLevel.mediumHigh => fitness_model.FitnessLevel.mediumHigh,
    UiFitnessLevel.high => fitness_model.FitnessLevel.high,
    UiFitnessLevel.athlete => fitness_model.FitnessLevel.athlete,
  };

  /// SAVE:
  /// - checks token (logged in)
  /// - writes onboarding_answers.fitness_level
  /// - updates profiles.fitness_level + onboarding_step=5
  /// - pop with model value
  Future<void> _finishStep() async {
    if (_selected == null) return;

    final token = await TokenStore.read();        // ⬅️ replaces Supabase session
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['signin_required']!)),
      );
      return;
    }

    final chosenModel = _toModel(_selected!);
    final chosenName = chosenModel.name;

    try {
      // No userId needed; backend reads it from JWT
      await OnboardingAnswersService.upsertPartial(fitnessLevel: chosenName);
      await ProfilesService.updateProfilePartial(
        fitnessLevel: chosenName,
        onboardingStep: 5,
      );
    } catch (_) {
      // don't block UX on network error
    }

    if (!mounted) return;
    Navigator.pop<fitness_model.FitnessLevel>(context, chosenModel);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;

    final screenH = MediaQuery.of(context).size.height;
    final gapXL = screenH > 820 ? 40.0 : (screenH > 720 ? 34.0 : 28.0);
    final gapL  = screenH > 820 ? 30.0 : (screenH > 720 ? 26.0 : 22.0);
    final gapM  = screenH > 820 ? 22.0 : (screenH > 720 ? 18.0 : 16.0);
    final gapS  = screenH > 820 ? 16.0 : (screenH > 720 ? 14.0 : 12.0);

    final n = UiFitnessLevel.values.length;
    const double minH = 44.0;
    const double step = 16.0;
    final barsHeights = List<double>.generate(n, (i) => minH + i * step);

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop<fitness_model.FitnessLevel?>(context, null),
                      child: Text(t['skip']!, style: const TextStyle(color: Color(0xFF6F57D2))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.84,
                          minHeight: 6,
                          backgroundColor: AppColors.grayBorder.withOpacity(.25),
                          valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: t['next'],
                      icon: const Icon(Icons.arrow_forward_ios, size: 18, color: Color(0xFF9AA0A6)),
                      onPressed: _selected == null ? null : _finishStep,
                    ),
                  ],
                ),
              ),

              SizedBox(height: gapL * 0.6),

              // Title + subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: isRTL ? Alignment.centerRight : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(t['title']!, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                      SizedBox(height: gapS),
                      Text(t['subtitle']!, style: const TextStyle(fontSize: 14, color: AppColors.textLight)),
                    ],
                  ),
                ),
              ),

              SizedBox(height: gapXL),

              // Bars
              SizedBox(
                height: 150,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final frameW = (c.maxWidth * 0.76).clamp(260.0, c.maxWidth - 24.0);
                    final spacing = screenH > 700 ? 16.0 : 14.0;
                    final totalSpacing = spacing * (n - 1);
                    final rawBarW = (frameW - totalSpacing) / n;
                    final double barW = rawBarW.floorToDouble().clamp(28.0, 52.0).toDouble();
                    final rowW = barW * n + totalSpacing;

                    return Center(
                      child: SizedBox(
                        width: rowW,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(n, (i) {
                            final l = UiFitnessLevel.values[i];
                            final isSelected = _selected == l;
                            final isBelowOrEqual = _selected != null && l.index <= _selected!.index;

                            final Color base = AppColors.primary;
                            final Color fill = isSelected
                                ? base
                                : (isBelowOrEqual ? base.withOpacity(.35) : AppColors.grayBorder.withOpacity(.55));
                            final border = isSelected ? base : AppColors.grayBorder;

                            return Padding(
                              padding: EdgeInsetsDirectional.only(end: i == n - 1 ? 0 : spacing),
                              child: Semantics(
                                button: true,
                                selected: isSelected,
                                label: l.name,
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selected = l);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeInOut,
                                    width: barW,
                                    height: barsHeights[i],
                                    decoration: BoxDecoration(
                                      gradient: isSelected
                                          ? LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [base, base.withOpacity(.85)],
                                      )
                                          : null,
                                      color: isSelected ? null : fill,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: border, width: 1.2),
                                      boxShadow: [
                                        if (isSelected)
                                          BoxShadow(color: base.withOpacity(.28), blurRadius: 12, offset: const Offset(0, 6)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: gapM),

              // Check badge
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: _selected == null ? 0 : 1,
                child: Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(.32), blurRadius: 10)],
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 20),
                ),
              ),

              SizedBox(height: gapM),

              // Emoji + description
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: gapS),
                child: Column(
                  children: [
                    Text(_emojiFor(_selected), style: const TextStyle(fontSize: 34)),
                    SizedBox(height: gapS),
                    Text(
                      _selected == null ? t['hint']! : _descFor(_selected!),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: AppColors.textDark, height: 1.45),
                    ),
                  ],
                ),
              ),

              SizedBox(height: gapXL * 0.6),

              // NEXT
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selected == null ? null : _finishStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: AppColors.grayBorder.withOpacity(.55),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: Text(t['next']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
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

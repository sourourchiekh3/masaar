// lib/onaboarding/activity_level_page.dart
import 'package:flutter/material.dart';

// 👇 pour savoir qui est connecté

// 👇 pour écrire dans onboarding_answers.activity_level
import '../backend/backend.dart';
import '../data/onboarding_answers_service.dart';

// 👇 pour mettre à jour profiles.activity_level + onboarding_step
import '../data/profiles_service.dart';

import '../core/lang.dart';
import '../core/app_colors.dart';
import '../models/activity_level.dart' as model;

class ActivityLevelPage extends StatefulWidget {
  final Lang lang;
  final model.ActivityLevel? initialLevel;

  const ActivityLevelPage({
    super.key,
    required this.lang,
    this.initialLevel,
  });

  @override
  State<ActivityLevelPage> createState() => _ActivityLevelPageState();
}

class _ActivityLevelPageState extends State<ActivityLevelPage> {
  model.ActivityLevel? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialLevel;
  }

  // -------- i18n --------
  Map<String, String> get _ar => {
    'title': 'ما مستوى نشاطك؟',
    'subtitle': 'اختر خيارًا واحدًا',
    'skip': 'تخطي',
    'next': 'التالي',
    'sedentary': 'قليل الحركة',
    'light': 'نشِط قليلًا',
    'moderate': 'نشِط باعتدال',
    'very': 'نشِط جدًا',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => {
    'title': 'What is your activity level?',
    'subtitle': 'Choose one option',
    'skip': 'Skip',
    'next': 'NEXT',
    'sedentary': 'Sedentary',
    'light': 'Lightly active',
    'moderate': 'Moderately active',
    'very': 'Very active',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  /// ====== SAUVEGARDE ======
  ///
  /// Quand l'utilisateur clique "NEXT":
  /// 1. Vérifie qu'il est connecté
  /// 2. Sauvegarde le niveau choisi (string) dans:
  ///    - onboarding_answers.activity_level
  ///    - profiles.activity_level
  ///    - profiles.onboarding_step = 6
  /// 3. pop() avec la valeur pour le parent (comme avant)
  Future<void> _finishStep() async {
    if (_selected == null) return;

    // 1) تحقّق من الجلسة عبر backend (موش Supabase)
    final me = await Backend.me(); // هذه ترجع user أو null حسب كودك الحالي
    if (me == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['signin_required']!)),
      );
      return;
    }

    final chosenName = _selected!.asKey; // 'sedentary' | 'lightlyActive' | ...

    try {
      // 2) سجّل في onboarding_answers
      await OnboardingAnswersService.upsertPartial(
        activityLevel: chosenName,
      );

      // 3) حدّث profiles + step
      await ProfilesService.updateProfilePartial(
        activityLevel: chosenName,
        onboardingStep: 6,
      );
    } catch (_) {
      // ما توقفش UX
    }

    if (!mounted) return;
    Navigator.pop(context, _selected);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;

    final items =
    <({String emoji, String label, model.ActivityLevel value})>[
      (
      emoji: '🧑‍💻',
      label: t['sedentary']!,
      value: model.ActivityLevel.sedentary
      ),
      (
      emoji: '🚶',
      label: t['light']!,
      value: model.ActivityLevel.lightlyActive
      ),
      (
      emoji: '🏃',
      label: t['moderate']!,
      value: model.ActivityLevel.moderatelyActive
      ),
      (
      emoji: '💪',
      label: t['very']!,
      value: model.ActivityLevel.veryActive
      ),
    ];

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding:
                const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        // skip = rien sauvegardé, on renvoie null
                        Navigator.pop<model.ActivityLevel?>(
                            context, null);
                      },
                      child: Text(
                        t['skip']!,
                        style: const TextStyle(
                          color: Color(0xFF6F57D2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius:
                        BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.92,
                          minHeight: 6,
                          backgroundColor: AppColors
                              .grayBorder
                              .withOpacity(.25),
                          valueColor:
                          const AlwaysStoppedAnimation(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      tooltip: t['next'],
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                        color: Color(0xFF9AA0A6),
                      ),
                      onPressed:
                      _selected == null ? null : _finishStep,
                    ),
                  ],
                ),
              ),

              // Title + subtitle
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    20, 10, 20, 0),
                child: Align(
                  alignment: isRTL
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: isRTL
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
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
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Options
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                      16, 12, 16, 12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 14),
                  itemBuilder: (_, i) {
                    final it = items[i];
                    final active = _selected == it.value;
                    return _ActivityTile(
                      emoji: it.emoji,
                      text: it.label,
                      active: active,
                      onTap: () {
                        setState(() {
                          _selected =
                          active ? null : it.value;
                        });
                      },
                    );
                  },
                ),
              ),

              // Next
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selected == null
                        ? null
                        : _finishStep,
                    style: ElevatedButton
                        .styleFrom(
                      backgroundColor:
                      AppColors.primary,
                      disabledBackgroundColor:
                      AppColors.grayBorder
                          .withOpacity(.55),
                      foregroundColor:
                      Colors.white,
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                            28),
                      ),
                    ),
                    child: Text(
                      t['next']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.w700,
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

class _ActivityTile extends StatelessWidget {
  final String emoji;
  final String text;
  final bool active;
  final VoidCallback onTap;

  const _ActivityTile({
    required this.emoji,
    required this.text,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: active ? 5 : 1,
      borderRadius: BorderRadius.circular(18),
      color: Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(
              horizontal: 18),
          decoration: BoxDecoration(
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? AppColors.primary
                  : const Color(0xFFE1E6EE),
              width: 1.3,
            ),
          ),
          child: Row(
            children: [
              Text(
                emoji,
                style: const TextStyle(
                  fontSize: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(
                    milliseconds: 160),
                height: 26,
                width: 26,
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.primary
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active
                        ? AppColors.primary
                        : const Color(
                        0xFFE1E6EE),
                    width: 1.4,
                  ),
                  boxShadow: [
                    if (active)
                      BoxShadow(
                        color: AppColors.primary
                            .withOpacity(.28),
                        blurRadius: 8,
                      ),
                  ],
                ),
                child: Icon(
                  active
                      ? Icons.check
                      : Icons.add,
                  size: 16,
                  color: active
                      ? Colors.white
                      : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

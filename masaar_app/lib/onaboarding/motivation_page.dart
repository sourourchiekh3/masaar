// lib/onaboarding/motivation_page.dart
import 'package:flutter/material.dart';

import '../data/onboarding_answers_service.dart';
import '../data/profiles_service.dart';
import '../backend/token_store.dart';      // ⬅️ nouveau

import '../core/lang.dart';
import '../core/app_colors.dart';

enum Motivation { confidence, stress, health, energy }

class MotivationPage extends StatefulWidget {
  final Lang lang;

  const MotivationPage({super.key, required this.lang});

  @override
  State<MotivationPage> createState() => _MotivationPageState();
}

class _MotivationPageState extends State<MotivationPage> {
  final Set<Motivation> _selected = {};

  // i18n (inchangé)
  Map<String, String> get _ar => const {
    'title': 'ما الذي يحفّزك أكثر؟',
    'subtitle': 'يمكنك اختيار أكثر من خيار',
    'skip': 'تخطي',
    'next': 'التالي',
    'confidence': 'زيادة الثقة بالنفس',
    'stress': 'تقليل التوتر',
    'health': 'تحسين صحتي',
    'energy': 'زيادة طاقتي',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => const {
    'title': 'What motivates you most?',
    'subtitle': 'You can pick multiple',
    'skip': 'Skip',
    'next': 'NEXT',
    'confidence': 'Gain confidence',
    'stress': 'Reduce stress',
    'health': 'Improve my health',
    'energy': 'Have more energy',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  void _toggle(Motivation m) {
    setState(() {
      _selected.contains(m) ? _selected.remove(m) : _selected.add(m);
    });
  }

  /// Sauvegarde motivations + avance l’onboarding (step=4)
  Future<void> _finishStep() async {
    if (_selected.isEmpty) return;

    // ⬅️ Remplace Supabase: on vérifie qu’il y a un token (donc connecté)
    final token = await TokenStore.read();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['signin_required']!)),
      );
      return;
    }

    final motivesList = _selected.map((m) => m.name).toList();

    try {
      // ⬅️ Sans userId: l’API /api/me/... lit l’utilisateur depuis le token
      await OnboardingAnswersService.upsertPartial(motivations: motivesList);
      await ProfilesService.updateProfilePartial(onboardingStep: 4);
    } catch (_) {
      // on laisse avancer l’utilisateur même si la sauvegarde échoue
    }

    if (!mounted) return;
    Navigator.pop<Set<Motivation>>(context, _selected);
  }

  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;

    final items = <({String emoji, String label, Motivation value})>[
      (emoji: '😁', label: t['confidence']!, value: Motivation.confidence),
      (emoji: '🎈', label: t['stress']!, value: Motivation.stress),
      (emoji: '💪', label: t['health']!, value: Motivation.health),
      (emoji: '🌞', label: t['energy']!, value: Motivation.energy),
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
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop<Set<Motivation>>(context, <Motivation>{}),
                      child: Text(t['skip']!, style: const TextStyle(color: Color(0xFF6F57D2))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.72,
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
                      onPressed: _selected.isEmpty ? null : _finishStep,
                    ),
                  ],
                ),
              ),

              // Title + subtitle
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Align(
                  alignment: isRTL ? Alignment.centerRight : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(t['title']!, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                      const SizedBox(height: 6),
                      Text(t['subtitle']!, style: const TextStyle(fontSize: 14, color: AppColors.textLight)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Options
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (_, i) {
                    final it = items[i];
                    final active = _selected.contains(it.value);
                    return _MotivationTile(
                      emoji: it.emoji,
                      text: it.label,
                      active: active,
                      onTap: () => _toggle(it.value),
                    );
                  },
                ),
              ),

              // Next
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selected.isEmpty ? null : _finishStep,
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

class _MotivationTile extends StatelessWidget {
  final String emoji;
  final String text;
  final bool active;
  final VoidCallback onTap;

  const _MotivationTile({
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
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? AppColors.primary : const Color(0xFFE1E6EE),
              width: 1.3,
            ),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 26,
                width: 26,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active ? AppColors.primary : const Color(0xFFE1E6EE),
                    width: 1.4,
                  ),
                  boxShadow: [if (active) BoxShadow(color: AppColors.primary.withOpacity(.28), blurRadius: 8)],
                ),
                child: Icon(active ? Icons.check : Icons.add, size: 16, color: active ? Colors.white : AppColors.textDark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

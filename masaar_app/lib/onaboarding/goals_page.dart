// lib/onaboarding/goals_page.dart
import 'package:flutter/material.dart';

import '../core/lang.dart';
import '../core/app_colors.dart';
import '../data/onboarding_answers_service.dart';
import '../data/profiles_service.dart';
import '../backend/token_store.dart';
/// -------- Model --------
enum Goal { loseWeight, buildMuscle, stayFit, toneUp }

/// Aides display
const double kCardHeightPhone = 150;
const double kCardHeightTablet = 170;
const double kCardWidthFactorPhone = 0.86;
const double kCardWidthFactorTablet = 0.92;

class GoalsPage extends StatefulWidget {
  final Lang lang;
  final bool isMale;
  final Goal? initialGoal; // choix initial éventuel

  const GoalsPage({
    super.key,
    required this.lang,
    required this.isMale,
    this.initialGoal,
  });

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  Goal? _selectedGoal;
  bool _saving = false;

  Map<String, String> get _ar => {
    'title': 'اختر هدفك',
    'subtitle': 'اختر هدفًا واحدًا فقط',
    'skip': 'تخطي',
    'next': 'التالي',
    'loseWeight': 'إنقاص الوزن',
    'buildMuscle': 'تقوية العضلات',
    'stayFit': 'الحفاظ على اللياقة',
    'toneUp': 'نحت الجسم',
    'signin_required': 'الرجاء تسجيل الدخول أولاً',
  };

  Map<String, String> get _en => {
    'title': 'Choose your goal',
    'subtitle': 'Pick one goal only',
    'skip': 'Skip',
    'next': 'NEXT',
    'loseWeight': 'Lose weight',
    'buildMuscle': 'Build muscle',
    'stayFit': 'Stay in shape',
    'toneUp': 'Tone up',
    'signin_required': 'Please sign in first',
  };

  Map<String, String> get t => widget.lang.isArabic ? _ar : _en;

  @override
  void initState() {
    super.initState();
    _selectedGoal = widget.initialGoal;
  }

  void _toggleSingle(Goal g) {
    setState(() => _selectedGoal = (_selectedGoal == g) ? null : g);
  }

  // Pour afficher la bonne image par but
  String _assetFor(Goal g) {
    switch (g) {
      case Goal.loseWeight:
        return widget.isMale
            ? 'assets/goals/goal_weight_loss_male.png'
            : 'assets/goals/goal_weight_loss_female.png';
      case Goal.buildMuscle:
        return widget.isMale
            ? 'assets/goals/goal_build_muscle_male.png'
            : 'assets/goals/goal_build_muscle_female.png';
      case Goal.stayFit:
        return 'assets/goals/goal_stay_fit.png';
      case Goal.toneUp:
        return 'assets/goals/goal_tone_up.png';
    }
  }

  // Label traduit par but
  String _labelFor(Goal g) {
    switch (g) {
      case Goal.loseWeight:
        return t['loseWeight']!;
      case Goal.buildMuscle:
        return t['buildMuscle']!;
      case Goal.stayFit:
        return t['stayFit']!;
      case Goal.toneUp:
        return t['toneUp']!;
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  /// BUT IMPORTANT :
  /// - écrire `goal` dans onboarding_answers (colonne goal TEXT)
  /// - avancer onboarding_step dans profiles
  /// - retourner la valeur pour l'écran parent
  Future<void> _saveAndExit() async {
    if (_selectedGoal == null || _saving) return;
    setState(() => _saving = true);

    // vérif: connecté = on a un token
    final token = await TokenStore.read();
    if (token == null || token.isEmpty) {
      _toast(t['signin_required']!);
      setState(() => _saving = false);
      return;
    }

    final goalStr = _selectedGoal!.name;

    try {
      // A) sauver le but dans onboarding_answers.goal
      await OnboardingAnswersService.upsertPartial(goal: goalStr);

      // B) avancer l’étape d’onboarding (ex: 3 pour Goals)
      await ProfilesService.updateProfilePartial(onboardingStep: 3);
    } catch (e) {
      _toast(e.toString()); // on n’empêche pas la navigation si la DB rate
    }

    if (!mounted) return;
    Navigator.pop<Set<Goal>>(context, {_selectedGoal!});
    setState(() => _saving = false);
  }
  @override
  Widget build(BuildContext context) {
    final isRTL = widget.lang.isArabic;

    // liste filtrée selon le sexe :
    // - homme: pas "toneUp"
    // - femme: pas "stayFit"
    final List<Goal> goals = widget.isMale
        ? const [Goal.loseWeight, Goal.buildMuscle, Goal.stayFit]
        : const [Goal.loseWeight, Goal.buildMuscle, Goal.toneUp];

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
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop<Set<Goal>>(context, {}),
                      child: Text(
                        t['skip']!,
                        style:
                        const TextStyle(color: Color(0xFF6F57D2)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: 0.55,
                          minHeight: 6,
                          backgroundColor:
                          AppColors.grayBorder.withOpacity(.25),
                          valueColor:
                          const AlwaysStoppedAnimation(
                              AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.arrow_forward_ios,
                        size: 18, color: Color(0xFF9AA0A6)),
                  ],
                ),
              ),

              // Title + subtitle
              Padding(
                padding:
                const EdgeInsets.fromLTRB(20, 10, 20, 0),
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

              // Cards grid
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final bool isTwoCols =
                        c.maxWidth >= 680; // tablette => 2 colonnes
                    final double mainExtent =
                    isTwoCols ? kCardHeightTablet : kCardHeightPhone;
                    final double widthFactor =
                    isTwoCols ? kCardWidthFactorTablet : kCardWidthFactorPhone;

                    return GridView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      gridDelegate:
                      SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isTwoCols ? 2 : 1,
                        mainAxisExtent: mainExtent,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: goals.length,
                      itemBuilder: (_, i) {
                        final g = goals[i];
                        final active = _selectedGoal == g;

                        return Align(
                          alignment: Alignment.center,
                          child: FractionallySizedBox(
                            widthFactor: widthFactor,
                            heightFactor: 1.0,
                            child: _GoalCard(
                              label: _labelFor(g),
                              asset: _assetFor(g),
                              active: active,
                              rtl: isRTL,
                              onTap: _saving
                                  ? null
                                  : () => _toggleSingle(g),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Next
              Padding(
                padding:
                const EdgeInsets.fromLTRB(20, 6, 20, 20),
                child: SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_selectedGoal == null || _saving)
                        ? null
                        : _saveAndExit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor:
                      AppColors.grayBorder.withOpacity(.55),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    child: Text(
                      t['next']!,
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

/// -------- Card widget --------
class _GoalCard extends StatelessWidget {
  final String label;
  final String asset;
  final bool active;
  final bool rtl;
  final VoidCallback? onTap;

  const _GoalCard({
    required this.label,
    required this.asset,
    required this.active,
    required this.rtl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: active ? 6 : 2,
      shadowColor: Colors.black.withOpacity(.12),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Image.asset(
              asset,
              fit: BoxFit.cover,
            ),

            // gradient foncé pour lisibilité du texte
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: rtl
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    end: rtl
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    colors: [
                      Colors.black.withOpacity(.45),
                      Colors.black.withOpacity(.10),
                    ],
                  ),
                ),
              ),
            ),

            // Titre de la carte
            PositionedDirectional(
              start: rtl ? null : 16,
              end: rtl ? 16 : null,
              bottom: 14,
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    Shadow(
                      color: Colors.black38,
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),

            // pastille check/add
            PositionedDirectional(
              end: rtl ? null : 12,
              start: rtl ? 12 : null,
              top: 12,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 160),
                scale: active ? 1 : 0.9,
                child: Container(
                  height: 26,
                  width: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                    active ? AppColors.primary : Colors.white,
                    border: Border.all(
                      color: active
                          ? AppColors.primary
                          : const Color(0xFFE1E6EE),
                      width: 1.4,
                    ),
                    boxShadow: [
                      if (active)
                        BoxShadow(
                          color: AppColors.primary
                              .withOpacity(.35),
                          blurRadius: 10,
                        ),
                    ],
                  ),
                  child: Icon(
                    active ? Icons.check : Icons.add,
                    size: 16,
                    color: active
                        ? Colors.white
                        : AppColors.textDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

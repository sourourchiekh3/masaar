import '../backend/backend.dart';

class OnboardingAnswersService {
  static Future<void> upsertPartial({
    List<String>? zones,
    String? goal,
    List<String>? motivations,
    String? fitnessLevel,
    String? activityLevel,
    Map<String, dynamic>? bodyInfo,
    Map<String, dynamic>? health,
    Map<String, dynamic>? weeklyGoal,
    Map<String, dynamic>? paywall,
  }) async {
    final part = <String, dynamic>{};
    if (zones != null) part['zones'] = zones;
    if (goal != null) part['goal'] = goal;
    if (motivations != null) part['motivations'] = motivations;
    if (fitnessLevel != null) part['fitness_level'] = fitnessLevel;
    if (activityLevel != null) part['activity_level'] = activityLevel;
    if (bodyInfo != null) part['body_info'] = bodyInfo;
    if (health != null) part['health'] = health;
    if (weeklyGoal != null) part['weekly_goal'] = weeklyGoal;
    if (paywall != null) part['paywall'] = paywall;

    await Backend.post(
      '/me/onboarding/answers',
      data: {'answers': part}, // ✅ named
    );
  }
}

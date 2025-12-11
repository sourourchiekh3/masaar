// lib/data/profiles_service.dart
import '../backend/backend.dart';

class ProfilesService {
  static Future<void> updateProfilePartial({
    String? lang,
    String? gender,
    String? fitnessLevel,
    String? activityLevel,
    double? heightCm,
    double? weightKg,
    int? weeklyGoal,
    bool? onboardingDone,
    int? onboardingStep,
  }) async {
    final body = <String, dynamic>{
      if (lang != null) 'lang': lang,
      if (gender != null) 'gender': gender,
      if (fitnessLevel != null) 'fitnessLevel': fitnessLevel,
      if (activityLevel != null) 'activityLevel': activityLevel,
      if (heightCm != null) 'heightCm': heightCm,
      if (weightKg != null) 'weightKg': weightKg,
      if (weeklyGoal != null) 'weeklyGoal': weeklyGoal,
      if (onboardingDone != null) 'onboardingDone': onboardingDone,
      if (onboardingStep != null) 'onboardingStep': onboardingStep,
    };

    await Backend.patch('/me/profile', data: body);
  }

  static Future<Map<String, dynamic>> getMyProfile() async {
    final res = await Backend.get('/me/profile');
    final data = (res.data as Map).cast<String, dynamic>();
    // data = { profile: {...} }
    return Map<String, dynamic>.from(
      data['profile'] as Map,
    );
  }

  static Future<void> saveOnboardingAnswers(
      Map<String, dynamic> payload) async {
    await Backend.post(
      '/me/onboarding/answers',
      data: {'answers': payload},
    );
  }

  static Future<void> savePaywallChoice(
      Map<String, dynamic> choice) async {
    await Backend.post(
      '/me/paywall-choice',
      data: {'choice': choice},
    );
  }
}

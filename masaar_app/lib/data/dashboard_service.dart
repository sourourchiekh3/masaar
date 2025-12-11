// lib/data/dashboard_service.dart
import 'package:dio/dio.dart';

import '../backend/api.dart';

class DashboardService {
  DashboardService._() {
    _dio = buildApi();
  }

  static final DashboardService I = DashboardService._();
  late final Dio _dio;

  // GET /me/dashboard
  Future<DashboardDto> getDashboard() async {
    final res = await _dio.get('/me/dashboard');
    return DashboardDto.fromJson(res.data as Map<String, dynamic>);
  }

  // GET /me/client-plans
  Future<List<ClientPlanDto>> getMyClientPlans() async {
    final res = await _dio.get('/me/client-plans');
    final list = (res.data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => ClientPlanDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // GET /me/workout-plan
  Future<WorkoutPlanDto?> getTodayWorkoutPlan() async {
    final res = await _dio.get('/me/workout-plan');
    if (res.data == null) return null;
    final map = res.data as Map<String, dynamic>;
    if (map['plan'] == null) return null;
    return WorkoutPlanDto.fromJson(map);
  }

  // GET /me/diet-plan
  Future<DietPlanDto?> getTodayDietPlan() async {
    final res = await _dio.get('/me/diet-plan');
    if (res.data == null) return null;
    final map = res.data as Map<String, dynamic>;
    if (map['plan'] == null) return null;
    return DietPlanDto.fromJson(map);
  }

  // POST /me/weights
  Future<void> addMyWeight({required double weightKg, DateTime? date}) async {
    final body = <String, dynamic>{'weightKg': weightKg};
    if (date != null) body['date'] = date.toIso8601String();
    await _dio.post('/me/weights', data: body);
  }

  // POST /me/workouts/:workoutId/log
  Future<void> logWorkout({
    required int workoutId,
    int? durationSec,
    bool completed = true,
  }) async {
    await _dio.post('/me/workouts/$workoutId/log', data: {
      if (durationSec != null) 'durationSec': durationSec,
      'completed': completed,
    });
  }
}

// ================= DTOs DASHBOARD =================

class DashboardDto {
  final ProfileDto? profile;
  final SubscriptionDto? subscription;
  final List<WeightEntryDto> weightHistory;
  final List<WorkoutLogDto> workoutLogs;

  DashboardDto({
    required this.profile,
    required this.subscription,
    required this.weightHistory,
    required this.workoutLogs,
  });

  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    return DashboardDto(
      profile: json['profile'] != null
          ? ProfileDto.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      subscription: json['subscription'] != null
          ? SubscriptionDto.fromJson(
        json['subscription'] as Map<String, dynamic>,
      )
          : null,
      weightHistory: (json['weightHistory'] as List<dynamic>? ?? [])
          .map(
            (e) => WeightEntryDto.fromJson(e as Map<String, dynamic>),
      )
          .toList(),
      workoutLogs: (json['workoutLogs'] as List<dynamic>? ?? [])
          .map(
            (e) => WorkoutLogDto.fromJson(e as Map<String, dynamic>),
      )
          .toList(),
    );
  }
}

class ProfileDto {
  final String id;
  final double? heightCm;
  final double? weightKg;
  final int? weeklyGoal;
  final String? gender;
  final String? fitnessLevel;
  final String? activityLevel;

  // 👇 nouveaux champs
  final bool onboardingDone;
  final int onboardingStep;

  ProfileDto({
    required this.id,
    required this.heightCm,
    required this.weightKg,
    required this.weeklyGoal,
    required this.gender,
    required this.fitnessLevel,
    required this.activityLevel,
    required this.onboardingDone,
    required this.onboardingStep,
  });

  factory ProfileDto.fromJson(Map<String, dynamic> json) {
    double? _toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return ProfileDto(
      id: json['id'].toString(),
      heightCm: _toDouble(json['heightCm']),
      weightKg: _toDouble(json['weightKg']),
      weeklyGoal: json['weeklyGoal'] as int?,
      gender: json['gender'] as String?,
      fitnessLevel: json['fitnessLevel'] as String?,
      activityLevel: json['activityLevel'] as String?,

      onboardingDone: json['onboardingDone'] == true,
      onboardingStep: (json['onboardingStep'] ?? 0) as int,
    );
  }
}


class SubscriptionDto {
  final String id;
  final String status;
  final DateTime? startAt;
  final DateTime? endAt;
  final SubscriptionPlanDto? plan;

  SubscriptionDto({
    required this.id,
    required this.status,
    required this.startAt,
    required this.endAt,
    required this.plan,
  });

  factory SubscriptionDto.fromJson(Map<String, dynamic> json) {
    DateTime? _toDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return SubscriptionDto(
      id: json['id'].toString(),
      status: (json['status'] as String?) ?? 'unpaid',
      startAt: _toDate(json['startAt']),
      endAt: _toDate(json['endAt']),
      plan: json['plan'] != null
          ? SubscriptionPlanDto.fromJson(
        json['plan'] as Map<String, dynamic>,
      )
          : null,
    );
  }
}

class SubscriptionPlanDto {
  final String id;
  final String name;
  final int durationMonths;
  final int priceCents;
  final String currency;

  SubscriptionPlanDto({
    required this.id,
    required this.name,
    required this.durationMonths,
    required this.priceCents,
    required this.currency,
  });

  factory SubscriptionPlanDto.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanDto(
      id: json['id'].toString(),
      name: (json['name'] as String?) ?? '',
      durationMonths: (json['durationMonths'] as int?) ?? 0,
      priceCents: (json['priceCents'] as int?) ?? 0,
      currency: (json['currency'] as String?) ?? 'SAR',
    );
  }
}

class WeightEntryDto {
  final String id;
  final DateTime date;
  final double weightKg;

  WeightEntryDto({
    required this.id,
    required this.date,
    required this.weightKg,
  });

  factory WeightEntryDto.fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic v) {
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return WeightEntryDto(
      id: json['id'].toString(),
      date: DateTime.parse(json['date'].toString()),
      weightKg: _toDouble(json['weightKg']),
    );
  }
}

class WorkoutLogDto {
  final String id;
  final DateTime doneAt;
  final int? durationSec;
  final bool completed;
  final String? workoutTitle;

  WorkoutLogDto({
    required this.id,
    required this.doneAt,
    required this.durationSec,
    required this.completed,
    required this.workoutTitle,
  });

  factory WorkoutLogDto.fromJson(Map<String, dynamic> json) {
    DateTime _toDate(dynamic v) =>
        DateTime.tryParse(v.toString()) ?? DateTime.now();

    return WorkoutLogDto(
      id: json['id'].toString(),
      doneAt: _toDate(json['doneAt']),
      durationSec: json['durationSec'] as int?,
      completed: (json['completed'] as bool?) ?? true,
      workoutTitle:
      (json['workout'] is Map<String, dynamic> && json['workout'] != null)
          ? ((json['workout'] as Map<String, dynamic>)['title'] as String?)
          : null,
    );
  }
}

// ================= DTOs CLIENT PLANS =================

class ClientPlanDto {
  final String id;
  final String type;
  final DateTime? startAt;
  final String? planTitle;
  final String? coachName;

  ClientPlanDto({
    required this.id,
    required this.type,
    required this.startAt,
    required this.planTitle,
    required this.coachName,
  });

  factory ClientPlanDto.fromJson(Map<String, dynamic> json) {
    DateTime? _toDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    final coach = json['coach'] as Map<String, dynamic>?;
    final coachName =
        (coach?['fullName'] as String?) ?? (coach?['email'] as String?);

    final coachPlan = json['coachPlan'] as Map<String, dynamic>?;

    return ClientPlanDto(
      id: json['id'].toString(),
      type: (json['type'] as String?) ?? 'workout',
      startAt: _toDate(json['startAt']),
      planTitle: coachPlan?['title'] as String?,
      coachName: coachName,
    );
  }
}

// ================= DTOs PLAN HEADER / WORKOUT / DIET =================

class WorkoutPlanHeader {
  final String clientPlanId;
  final String type;
  final DateTime? startAt;
  final int dayIndex;
  final int dayNumber;
  final String? title;
  final String? coachName;

  WorkoutPlanHeader({
    required this.clientPlanId,
    required this.type,
    required this.startAt,
    required this.dayIndex,
    required this.dayNumber,
    required this.title,
    required this.coachName,
  });

  factory WorkoutPlanHeader.fromJson(Map<String, dynamic> json) {
    DateTime? _toDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return WorkoutPlanHeader(
      clientPlanId: json['clientPlanId'].toString(),
      type: (json['type'] as String?) ?? 'workout',
      startAt: _toDate(json['startAt']),
      dayIndex: (json['dayIndex'] as int?) ?? 0,
      dayNumber: (json['dayNumber'] as int?) ?? 1,
      title: json['title'] as String?,
      coachName: json['coachName'] as String?,
    );
  }
}

// ----- workout plan from /me/workout-plan -----

class WorkoutPlanDto {
  final WorkoutPlanHeader? header;
  final List<WorkoutExerciseDto> items;

  WorkoutPlanDto({
    required this.header,
    required this.items,
  });

  factory WorkoutPlanDto.fromJson(Map<String, dynamic> json) {
    return WorkoutPlanDto(
      header: json['plan'] != null
          ? WorkoutPlanHeader.fromJson(
        json['plan'] as Map<String, dynamic>,
      )
          : null,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (e) => WorkoutExerciseDto.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}

class WorkoutExerciseDto {
  final int id;
  final int workoutId;
  final String title;
  final String? imageUrl;
  final int durationSec;
  final String? videoUrl; // 👈 NEW

  WorkoutExerciseDto({
    required this.id,
    required this.workoutId,
    required this.title,
    required this.imageUrl,
    required this.durationSec,
    required this.videoUrl,
  });

  factory WorkoutExerciseDto.fromJson(Map<String, dynamic> json) {
    return WorkoutExerciseDto(
      id: json['id'] as int,
      workoutId: json['workoutId'] as int,
      title: (json['title'] as String?) ?? 'Workout',
      imageUrl: json['imageUrl'] as String?,
      durationSec: (json['durationSec'] as int?) ?? 0,
      videoUrl: json['videoUrl'] as String?, // 👈 map depuis backend
    );
  }
}


// ----- diet plan from /me/diet-plan -----

class DietPlanDto {
  final WorkoutPlanHeader? header;
  final List<DietMealDto> items;

  DietPlanDto({
    required this.header,
    required this.items,
  });

  factory DietPlanDto.fromJson(Map<String, dynamic> json) {
    return DietPlanDto(
      header: json['plan'] != null
          ? WorkoutPlanHeader.fromJson(
        json['plan'] as Map<String, dynamic>,
      )
          : null,
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (e) => DietMealDto.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
    );
  }
}

class DietMealDto {
  final int id;
  final int mealId;
  final String title;
  final String? imageUrl;
  final int? calories;
  final double? protein;
  final double? carbs;
  final double? fat;

  DietMealDto({
    required this.id,
    required this.mealId,
    required this.title,
    required this.imageUrl,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory DietMealDto.fromJson(Map<String, dynamic> json) {
    double? _toDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return DietMealDto(
      id: json['id'] as int,
      mealId: json['mealId'] as int,
      title: (json['title'] as String?) ?? 'Meal',
      imageUrl: json['imageUrl'] as String?,
      calories: json['calories'] as int?,
      protein: _toDouble(json['protein']),
      carbs: _toDouble(json['carbs']),
      fat: _toDouble(json['fat']),
    );
  }
}

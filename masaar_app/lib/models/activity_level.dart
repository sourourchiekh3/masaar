// lib/models/activity_level.dart

/// Modèle partagé UI/Service
enum ActivityLevel { sedentary, lightlyActive, moderatelyActive, veryActive }

/// -> clé JSON
extension ActivityLevelX on ActivityLevel {
  String get asKey => switch (this) {
    ActivityLevel.sedentary => 'sedentary',
    ActivityLevel.lightlyActive => 'lightlyActive',
    ActivityLevel.moderatelyActive => 'moderatelyActive',
    ActivityLevel.veryActive => 'veryActive',
  };
}

/// <- depuis clé JSON
class ActivityLevelSer {
  static ActivityLevel fromKey(String key) => switch (key) {
    'sedentary' => ActivityLevel.sedentary,
    'lightlyActive' => ActivityLevel.lightlyActive,
    'moderatelyActive' => ActivityLevel.moderatelyActive,
    'veryActive' => ActivityLevel.veryActive,
    _ => throw ArgumentError('Unknown ActivityLevel key: $key'),
  };
}
